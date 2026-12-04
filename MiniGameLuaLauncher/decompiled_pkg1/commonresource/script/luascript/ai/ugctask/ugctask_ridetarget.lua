local TEST_TEST_TEST
return {
  send_debug_data = function()
    local targetObjId
    if TEST_TEST_TEST then
      targetObjId = 0
    else
      targetObjId = btget_subparam(controller, {1})
    end
    controller.taskparam.ugc_targetObjId = targetObjId
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = targetObjId or 0
        }
      }
      local send_data = {data1}
      controller.sendValToDebug(send_data)
    end
  end,
  will = function()
    local selfActor = controller.target.get("mob")
    if not selfActor or not selfActor:alive() then
      return false
    end
    local targetActor = AIFunctionMgr:getActorByObjId(selfActor, controller.taskparam.ugc_targetObjId)
    if not targetActor or not targetActor:alive() then
      return false
    end
    controller.taskparam.cache_targetActor = targetActor
    if ActorComponentCallModule(selfActor, "RiddenComponent", "isRiding") then
      if ActorComponentCallModule(selfActor, "RiddenComponent", "getRidingActorObjId") == controller.taskparam.ugc_targetObjId then
        controller.taskparam.cache_targetPos = nil
        return true
      else
        ActorComponentCallModule(selfActor, "RiddenComponent", "mountActor", 0, 0)
      end
    end
    controller.taskparam.cache_riddenIndex = ActorComponentCallModule(targetActor, "RiddenComponent", "findEmptyRiddenIndex")
    if type(controller.taskparam.cache_riddenIndex) ~= "number" or not (0 <= controller.taskparam.cache_riddenIndex) then
      return false
    end
    controller.taskparam.cache_distance = selfActor:getLocoMotion().m_BoundSize + targetActor:getLocoMotion().m_BoundSize + BLOCK_SIZE * 0.2
    local t_pos = targetActor:getPosition()
    if Pos3SquareDistToPos3(selfActor:getPosition(), t_pos) > math.pow(controller.taskparam.cache_distance, 2) then
      controller.taskparam.cache_targetPos = {
        x = t_pos.x,
        y = t_pos.y,
        z = t_pos.z
      }
      return selfActor:getNavigator():canMoveTo(t_pos.x, t_pos.y, t_pos.z, btget_path_range())
    else
      controller.taskparam.cache_targetPos = nil
      return true
    end
  end,
  onbeg = function()
    if controller.taskparam.cache_targetPos then
      local selfActor = controller.target.get("mob")
      local targetActor = controller.taskparam.cache_targetActor
      local t_pos = controller.taskparam.cache_targetPos
      selfActor:getNavigator():tryMoveTo(t_pos.x, t_pos.y, t_pos.z, 1, btget_path_range())
      selfActor:keepLookAt(targetActor, 10, 10)
    end
  end,
  run = function()
    local selfActor = controller.target.get("mob")
    local targetActor = controller.taskparam.cache_targetActor
    if controller.taskparam.cache_targetPos then
      local dis = controller.taskparam.cache_distance
      local checkTag = Pos3SquareDistToPos3(selfActor:getPosition(), controller.taskparam.cache_targetPos) <= math.pow(dis, 2) or selfActor:getNavigator():noPath()
      if not checkTag then
        controller.wait_until(function()
          return Pos3SquareDistToPos3(selfActor:getPosition(), controller.taskparam.cache_targetPos) <= math.pow(dis, 2) or selfActor:getNavigator():noPath()
        end)
        selfActor:getNavigator():clearPathEntity()
      end
    end
    if ActorComponentCallModule(selfActor, "RiddenComponent", "getRidingActorObjId") == controller.taskparam.ugc_targetObjId then
      return controller.success()
    end
    controller.taskparam.cache_riddenIndex = ActorComponentCallModule(targetActor, "RiddenComponent", "findEmptyRiddenIndex")
    if type(controller.taskparam.cache_riddenIndex) ~= "number" or not (controller.taskparam.cache_riddenIndex >= 0) then
      return controller.fail()
    end
    targetActor = tolua.cast(targetActor, "ClientMob")
    selfActor:mountActor_mob(targetActor)
    return controller.success()
  end,
  onwait = function()
    local selfActor = controller.target.get("mob")
    local targetActor = controller.taskparam.cache_targetActor
    if not targetActor or not targetActor:alive() then
      return false
    end
    selfActor:keepLookAt(targetActor, 10, 10)
    if controller.taskparam.cache_targetPos then
      local t_pos = controller.taskparam.cache_targetPos
      if Pos3SquareDistToPos3(targetActor:getPosition(), t_pos) > math.pow(BLOCK_SIZE, 2) then
        t_pos = targetActor:getPosition()
        if selfActor:getNavigator():tryMoveTo(t_pos.x, t_pos.y, t_pos.z, 1, btget_path_range()) then
          controller.taskparam.cache_targetPos = {
            x = t_pos.x,
            y = t_pos.y,
            z = t_pos.z
          }
        else
          return false
        end
      end
    end
    return true
  end,
  onend = function()
    controller.taskparam.cache_targetActor = nil
    controller.taskparam.cache_targetPos = nil
    controller.taskparam.cache_distance = nil
    controller.taskparam.cache_riddenIndex = nil
  end
}
