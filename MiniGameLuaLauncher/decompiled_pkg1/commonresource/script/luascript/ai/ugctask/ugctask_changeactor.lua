local TEST_TEST_TEST = false
return {
  send_debug_data = function()
    local targetObjId, actorId, hpPercent
    if TEST_TEST_TEST then
      targetObjId, actorId, hpPercent = controller.target.get():getObjId(), controller.subparam.actorId, controller.subparam.hpPercent
    else
      targetObjId, actorId, hpPercent = btget_subparam(controller, {
        1,
        2,
        3
      })
      hpPercent = hpPercent == "==" and true or false
    end
    controller.taskparam.ugc_targetObjId = targetObjId
    controller.taskparam.ugc_actorId = actorId
    controller.taskparam.ugc_hpPercent = hpPercent
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = targetObjId or 0
        }
      }
      local data2 = {
        valtype = "val",
        val = actorId or 0
      }
      local data3 = {
        valtype = "val",
        val = hpPercent or false
      }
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
    local targetActor = AIFunctionMgr:getActorByObjId(selfActor, controller.taskparam.ugc_targetObjId)
    if not targetActor or not targetActor:alive() then
      return false
    end
    controller.taskparam.cache_targetActor = targetActor
    return true
  end,
  onbeg = function()
  end,
  run = function()
    local selfActor = controller.target.get()
    local targetActor = controller.taskparam.cache_targetActor
    local x, y, z = targetActor:getPosition(0, 0, 0)
    local locoMotion = targetActor:getLocoMotion()
    if not locoMotion then
      return controller.fail()
    end
    local newActor = AIFunctionMgr:spawnActorEx(selfActor, controller.taskparam.ugc_actorId, x, y, z, locoMotion.m_RotateYaw, locoMotion.m_RotationPitch)
    if not newActor then
      return controller.fail()
    end
    AIFunctionMgr:giveAllEquipment(targetActor, newActor)
    AIFunctionMgr:giveAllItem(targetActor, newActor)
    if controller.taskparam.ugc_hpPercent then
      if targetActor:getLivingAttrib() and newActor:getLivingAttrib() then
        local oldHpCur = targetActor:getLivingAttrib():getHP()
        local oldHpMax = targetActor:getLivingAttrib():getMaxHP()
        local newHpMax = newActor:getLivingAttrib():getMaxHP()
        newActor:getLivingAttrib():initHP(newHpMax * (oldHpCur / oldHpMax))
      else
        return controller.fail()
      end
    end
    threadpool:work(function()
      threadpool:wait(0)
      AIFunctionMgr:removeActor(selfActor, targetActor:getObjId())
    end)
    return controller.success()
  end,
  onend = function()
    controller.taskparam.cache_targetActor = nil
  end
}
