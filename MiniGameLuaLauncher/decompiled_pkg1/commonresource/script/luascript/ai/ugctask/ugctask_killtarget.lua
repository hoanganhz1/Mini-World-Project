local TEST_TEST_TEST = false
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
    local targetActor = controller.taskparam.cache_targetActor
    targetActor:kill()
    return controller.success()
  end,
  onend = function()
  end
}
