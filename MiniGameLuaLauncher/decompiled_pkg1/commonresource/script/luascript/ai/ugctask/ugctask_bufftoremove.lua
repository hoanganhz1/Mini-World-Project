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
    local buff = controller.taskparam.buff
    if not objid or not buff then
      return controller.fail()
    end
    local buffid, bufflv = BTService:getBuffData(buff)
    if not buffid then
      return controller.fail()
    end
    local ret = BTService:GetSSObj("Buff"):removeBuff(objid, buffid)
    if ret == ErrorCode.OK then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  send_debug_data = function()
    local objid, buff = btget_subparam(controller, {1, 2})
    controller.taskparam.objid = objid
    controller.taskparam.buff = buff
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {actor = objid}
      }
      local data2 = {
        valtype = "effecttype",
        val = {effectid = buff}
      }
      controller.sendValToDebug({
        data1,
        data2,
        data3,
        data4
      })
    end
  end
}
