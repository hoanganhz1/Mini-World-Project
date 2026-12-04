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
    local moveType = controller.taskparam.moveType
    if objid <= 0 then
      return controller.fail()
    end
    local selfObj = controller.target.get()
    local targetActor = AIFunctionMgr:getActorByObjId(selfObj, objid)
    if not targetActor or targetActor:isDead() or targetActor:needClear() then
      return controller.fail()
    end
    if targetActor.setFlying then
      targetActor:setFlying(moveType == MOVETYPE.FLY)
      return controller.success()
    end
    return controller.fail()
  end,
  send_debug_data = function()
    local param_keys = {"objid", "moveType"}
    local objid, moveType = btget_subparam(controller, {1, 2})
    controller.taskparam.objid = objid
    moveType = BTService:GetFactorType(moveType)
    controller.taskparam.moveType = moveType
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {
          actor = objid or 0
        }
      }
      local data2 = {valtype = "enum", val = moveType}
      controller.sendValToDebug({data1, data2})
    end
  end
}
