return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local objid = controller.taskparam.objid
    if not objid then
      return controller.fail()
    end
    local selfActor = controller.target.get()
    local targetActor = AIFunctionMgr:getActorByObjId(selfActor, objid)
    if not targetActor or targetActor:isDead() or targetActor:needClear() then
      return controller.fail()
    end
    return controller.success()
  end,
  send_debug_data = function()
    local param_keys = {"objid"}
    local objid = btget_subparam(controller, {1})
    controller.taskparam.objid = objid
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = objid or 0
        }
      }
      controller.sendValToDebug({data1})
    end
  end
}
