local TEST_TEST_TEST, once = false, false
return {
  send_debug_data = function()
    local targetObjId, particleId
    if TEST_TEST_TEST then
      targetObjId, particleId = CurMainPlayer:getObjId(), 1232
    else
      targetObjId, particleId = btget_subparam(controller, {1, 2})
    end
    controller.taskparam.ugc_targetObjId = targetObjId
    controller.taskparam.ugc_particleId = particleId
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = targetObjId or 0
        }
      }
      local data2 = {
        valtype = "effecttype",
        val = {effectid = particleId}
      }
      controller.sendValToDebug({data1, data2})
    end
  end,
  will = function()
    if TEST_TEST_TEST then
      if once then
        return false
      end
      once = true
    end
    local selfActor = controller.target.get()
    if not selfActor or not selfActor:alive() then
      return false
    end
    local targetActor = AIFunctionMgr:getActorByObjId(selfActor, controller.taskparam.ugc_targetObjId)
    if not targetActor or not targetActor:alive() then
      return false
    end
    return true
  end,
  onbeg = function()
  end,
  run = function()
    local particleId = controller.taskparam.ugc_particleId
    local ret = ErrorCode.FAILED
    local ss_actor = BTService:GetSSObj("Actor")
    if ss_actor then
      ret = ss_actor:stopBodyEffectById(controller.taskparam.ugc_targetObjId, particleId)
    end
    if ret == ErrorCode.OK then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  onend = function()
  end
}
