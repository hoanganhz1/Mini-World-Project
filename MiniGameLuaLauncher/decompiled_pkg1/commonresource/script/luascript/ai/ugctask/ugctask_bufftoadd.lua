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
    local keeps = controller.taskparam.keeps
    local repeat_ = controller.taskparam.repeat_
    if type(repeat_) == "nil" then
      return controller.fail()
    end
    keeps = tonumber(keeps) or -1
    if repeat_ then
      keeps = 0
    elseif 0 < keeps then
      keeps = keeps * 20
    end
    local ret = BTService:GetSSObj("Buff"):addBuff(objid, buffid, bufflv, keeps)
    if ret == ErrorCode.OK then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  send_debug_data = function()
    local objid, buff, repeat_, keeps = btget_subparam(controller, {
      1,
      2,
      3,
      4
    })
    controller.taskparam.objid = objid
    controller.taskparam.buff = buff
    controller.taskparam.repeat_ = BTService:GetBoolVal(repeat_)
    controller.taskparam.keeps = keeps
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "actor",
        val = {actor = objid}
      }
      local data2 = {
        valtype = "effecttype",
        val = {effectid = buff}
      }
      local data3 = {valtype = "val", val = repeat_}
      local data4 = {valtype = "val", val = keeps}
      controller.sendValToDebug({
        data1,
        data2,
        data3,
        data4
      })
    end
  end
}
