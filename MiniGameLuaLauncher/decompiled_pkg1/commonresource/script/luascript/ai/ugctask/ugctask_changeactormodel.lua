local TEST_TEST_TEST = false
return {
  send_debug_data = function()
    local targetObjId, modelName
    if TEST_TEST_TEST then
      targetObjId, modelName = controller.target.get():getObjId(), controller.subparam.modelName
    else
      targetObjId, modelName = btget_subparam(controller, {1, 2})
    end
    controller.taskparam.ugc_targetObjId = targetObjId
    controller.taskparam.ugc_modelName = modelName
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = targetObjId or 0
        }
      }
      local data2 = {
        valtype = "val",
        val = modelName or ""
      }
      local send_data = {data1, data2}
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
    return true
  end,
  onbeg = function()
  end,
  run = function()
    local ss_actor = BTService:GetSSObj("Actor")
    local ret = ss_actor:changeCustomModel(controller.taskparam.ugc_targetObjId, controller.taskparam.ugc_modelName)
    if ret == ErrorCode.OK then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  onend = function()
  end
}
