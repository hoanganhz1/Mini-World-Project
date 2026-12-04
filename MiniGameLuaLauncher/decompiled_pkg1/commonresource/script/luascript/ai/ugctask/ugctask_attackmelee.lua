local TEST_TEST_TEST = false
return {
  send_debug_data = function()
    local targetObjId, frequency, distance
    if TEST_TEST_TEST then
      targetObjId, frequency, distance = CurMainPlayer:getObjId(), 1, 0
    else
      targetObjId, frequency, distance = btget_subparam(controller, {
        1,
        2,
        3
      })
    end
    controller.taskparam.targetObjId = targetObjId
    controller.taskparam.frequency = frequency
    controller.taskparam.distance = distance
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = targetObjId or 0
        }
      }
      local data2 = {valtype = "val", val = frequency}
      local data3 = {valtype = "val", val = distance}
      local send_data = {
        data1,
        data2,
        data3
      }
      controller.sendValToDebug(send_data)
    end
  end,
  will = function()
    local selfActor = controller.target.get()
    if not selfActor or not selfActor:alive() then
      return false
    end
    local targetObjId = controller.taskparam.targetObjId
    local targetActor = AIFunctionMgr:getActorByObjId(selfActor, targetObjId)
    if not targetActor or not targetActor:alive() then
      return false
    end
    local dis_min = selfActor:getLocoMotion().m_BoundSize + targetActor:getLocoMotion().m_BoundSize + BLOCK_SIZE * 0.2
    local dis_max = selfActor:getViewDist()
    local distance = controller.taskparam.distance
    local attack_dis = math.clamp(distance * BLOCK_SIZE, dis_min, dis_max)
    controller.taskparam.attackDis = attack_dis
    controller.taskparam.targetActor = targetActor
    local t_pos = targetActor:getPosition()
    if Pos3SquareDistToPos3(selfActor:getPosition(), t_pos) > math.pow(attack_dis, 2) then
      controller.taskparam.targetPos = {
        x = t_pos.x,
        y = t_pos.y,
        z = t_pos.z
      }
      local path_range = btget_path_range()
      return selfActor:getNavigator():canMoveTo(t_pos.x, t_pos.y, t_pos.z, path_range)
    else
      controller.taskparam.targetPos = nil
      return true
    end
  end,
  onbeg = function()
    if controller.taskparam.targetPos then
      local selfActor = controller.target.get()
      local targetObjId = controller.taskparam.targetObjId
      local targetActor = AIFunctionMgr:getActorByObjId(selfActor, targetObjId)
      local t_pos = controller.taskparam.targetPos
      local path_range = btget_path_range()
      if targetActor then
        selfActor:getNavigator():tryMoveTo(t_pos.x, t_pos.y, t_pos.z, 1.3, path_range)
        selfActor:keepLookAt(targetActor, 10, 10)
      end
    end
  end,
  run = function()
    local selfActor = controller.target.get()
    local targetObjId = controller.taskparam.targetObjId
    local attack_dis = controller.taskparam.attackDis
    if controller.taskparam.targetPos then
      local t_pos = controller.taskparam.targetPos
      local checkTag = Pos3SquareDistToPos3(selfActor:getPosition(), t_pos) <= math.pow(attack_dis, 2) or selfActor:getNavigator():noPath()
      if not checkTag then
        controller.wait_until(function()
          local targetActor = AIFunctionMgr:getActorByObjId(selfActor, targetObjId)
          if not targetActor then
            return true
          end
          return Pos3SquareDistToPos3(selfActor:getPosition(), targetActor:getPosition()) <= math.pow(attack_dis, 2) or selfActor:getNavigator():noPath()
        end)
        selfActor:getNavigator():clearPathEntity()
      end
    end
    local targetActor = AIFunctionMgr:getActorByObjId(selfActor, targetObjId)
    if not targetActor then
      return controller.fail()
    end
    AIFunctionMgr:rotateBodyToActor(selfActor, targetActor)
    controller.wait()
    if Pos3SquareDistToPos3(selfActor:getPosition(), targetActor:getPosition()) > math.pow(attack_dis, 2) then
      return controller.fail()
    end
    if not ActorComponentCallModule(selfActor, "ActorVision", "canSeeInAICache", targetActor) then
      return controller.fail()
    end
    if not selfActor:isAttacking() then
      selfActor:attackActor(targetActor)
    end
    if selfActor:getDefID() == 3915 then
      local itemId = selfActor:getEquipItem(EQUIP_WEAPON)
      if itemId == 0 then
        ActorComponentCallModule(selfActor, "SoundComponent", "playSound", "ent.3915.attack1", selfActor:getSoundVolume(), selfActor:getSoundPitch())
      elseif itemId == 12069 then
        ActorComponentCallModule(selfActor, "SoundComponent", "playSound", "ent.3915.attack2", selfActor:getSoundVolume(), selfActor:getSoundPitch())
      elseif itemId == 12316 then
        ActorComponentCallModule(selfActor, "SoundComponent", "playSound", "ent.3915.attack3", selfActor:getSoundVolume(), selfActor:getSoundPitch())
      end
    end
    local frequency = controller.taskparam.frequency
    controller.wait(frequency)
    return controller.success()
  end,
  onwait = function()
    local selfActor = controller.target.get()
    local targetObjId = controller.taskparam.targetObjId
    local targetActor = AIFunctionMgr:getActorByObjId(selfActor, targetObjId)
    if not targetActor then
      return false
    end
    if not targetActor or tolua.isnull(targetActor) or targetActor:isDead() or targetActor:needClear() then
      return false
    end
    selfActor:keepLookAt(targetActor, 30, 30)
    if controller.taskparam.targetPos then
      local t_pos = controller.taskparam.targetPos
      if Pos3SquareDistToPos3(targetActor:getPosition(), t_pos) > math.pow(BLOCK_SIZE, 2) then
        t_pos = targetActor:getPosition()
        local path_range = btget_path_range()
        if selfActor:getNavigator():tryMoveTo(t_pos.x, t_pos.y, t_pos.z, 1, path_range) then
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
    end
    return true
  end,
  onend = function()
    local selfActor = controller.target.get()
    selfActor:getNavigator():clearPathEntity()
    selfActor:stopLookAt()
    controller.taskparam.targetActor = nil
    controller.taskparam.targetPos = nil
    controller.taskparam.attackDis = nil
  end
}
