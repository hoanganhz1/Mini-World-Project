return {
  will = function()
    local selfActor = controller.target.get()
    if not selfActor or selfActor:isDead() or selfActor:needClear() then
      return false
    end
    local targetObjId = controller.taskparam.targetObjId
    if not targetObjId then
      return false
    end
    local targetActor = AIFunctionMgr:getActorByObjId(selfActor, targetObjId)
    if not targetActor or targetActor:isDead() or targetActor:needClear() then
      return false
    end
    local t_pos = targetActor:getPosition()
    local distance = controller.taskparam.distance
    if PosSquareDistanceToPos(selfActor:getPosition(), t_pos) > math.pow(distance * BLOCK_SIZE, 2) then
      controller.taskparam.targetActor = targetActor
      controller.taskparam.targetPos = {
        x = t_pos.x,
        y = t_pos.y,
        z = t_pos.z
      }
      local path_range = btget_path_range()
      return selfActor:getNavigator():canMoveTo(t_pos.x, t_pos.y, t_pos.z, path_range)
    else
      controller.taskparam.targetPos = nil
      local changeToward = controller.taskparam.changeToward
      if changeToward then
        AIFunctionMgr:rotateBodyToActor(selfActor, targetActor)
      end
      return true
    end
  end,
  onbeg = function()
    local t_pos = controller.taskparam.targetPos
    if not t_pos then
      return
    end
    local selfActor = controller.target.get()
    controller.taskparam.lastStopState = selfActor.IsStopBodyRotation
    local changeToward = controller.taskparam.changeToward
    selfActor.IsStopBodyRotation = not changeToward
    local speed = controller.taskparam.speed
    local path_range = btget_path_range()
    selfActor:getNavigator():tryMoveTo(t_pos.x, t_pos.y, t_pos.z, speed, path_range)
  end,
  run = function()
    local t_pos = controller.taskparam.targetPos
    if not t_pos then
      return controller.success()
    end
    local selfActor = controller.target.get()
    local targetObjId = controller.taskparam.targetObjId
    local distance = controller.taskparam.distance
    local dis = distance * BLOCK_SIZE
    local checkTag = PosSquareDistanceToPos(selfActor:getPosition(), t_pos) <= math.pow(dis, 2) or selfActor:getNavigator():noPath()
    if not checkTag then
      controller.wait_until(function()
        local targetActor = AIFunctionMgr:getActorByObjId(selfActor, targetObjId)
        if not targetActor then
          return true
        end
        return PosSquareDistanceToPos(selfActor:getPosition(), targetActor:getPosition()) <= math.pow(dis, 2) or selfActor:getNavigator():noPath()
      end)
    end
    return controller.success()
  end,
  onwait = function()
    local selfActor = controller.target.get()
    local targetObjId = controller.taskparam.targetObjId
    local targetActor = AIFunctionMgr:getActorByObjId(selfActor, targetObjId)
    if not targetActor then
      return false
    end
    local t_pos = controller.taskparam.targetPos
    if PosSquareDistanceToPos(targetActor:getPosition(), t_pos) > math.pow(BLOCK_SIZE, 2) then
      t_pos = targetActor:getPosition()
      local speed = controller.taskparam.speed
      local path_range = btget_path_range()
      if selfActor:getNavigator():tryMoveTo(t_pos.x, t_pos.y, t_pos.z, speed, path_range) then
        controller.taskparam.targetPos = {
          x = t_pos.x,
          y = t_pos.y,
          z = t_pos.z
        }
        return true
      else
        return false
      end
    end
    return true
  end,
  onend = function()
    local selfActor = controller.target.get()
    selfActor:getNavigator():clearPathEntity()
    local lastStopState = controller.taskparam.lastStopState
    if lastStopState ~= nil then
      selfActor.IsStopBodyRotation = lastStopState
    end
    controller.taskparam.targetActor = nil
    controller.taskparam.targetPos = nil
  end,
  send_debug_data = function()
    local targetObjId, distance, speed, changeToward = btget_subparam(controller, {
      1,
      2,
      3,
      4
    })
    changeToward = changeToward == "==" and true or false
    controller.taskparam.targetObjId = targetObjId
    controller.taskparam.distance = distance
    controller.taskparam.speed = speed
    controller.taskparam.changeToward = changeToward
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = targetObjId or 0
        }
      }
      local data2 = {valtype = "val", val = distance}
      local data3 = {valtype = "val", val = speed}
      local data4 = {valtype = "val", val = changeToward}
      local send_data = {
        data1,
        data2,
        data3,
        data4
      }
      controller.sendValToDebug(send_data)
    end
  end
}
