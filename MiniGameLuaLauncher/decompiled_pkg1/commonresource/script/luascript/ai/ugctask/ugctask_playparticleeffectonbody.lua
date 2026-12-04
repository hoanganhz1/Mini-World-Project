local TEST_TEST_TEST, once = false, false
return {
  send_debug_data = function()
    local targetObjId, particleId, scale
    if TEST_TEST_TEST then
      targetObjId, particleId, scale = CurMainPlayer:getObjId(), 1232, 1
    else
      targetObjId, particleId, scale = btget_subparam(controller, {
        1,
        2,
        3
      })
    end
    controller.taskparam.ugc_targetObjId = targetObjId
    controller.taskparam.ugc_particleId = particleId
    controller.taskparam.ugc_scale = scale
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
      local data3 = {valtype = "val", val = scale}
      controller.sendValToDebug({
        data1,
        data2,
        data3
      })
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
    local scale = controller.taskparam.ugc_scale
    local ret = ErrorCode.FAILED
    local ss_actor = BTService:GetSSObj("Actor")
    if ss_actor then
      ret = ss_actor:playBodyEffectById(controller.taskparam.ugc_targetObjId, particleId, scale)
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
