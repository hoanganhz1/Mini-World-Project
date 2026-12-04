return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  send_debug_data = function()
    local msgid = btget_subparam(controller, {1})
    local num = #controller.subparam - 1
    local param = {}
    local data = {}
    table.insert(data, {valtype = "msg"})
    for i = 1, num do
      local val = btget_subparam(controller, {
        i + 1
      })
      table.insert(param, val)
      table.insert(data, {valtype = "val", val = val})
    end
    controller.taskparam.msgid = msgid
    controller.taskparam.param = param
    if controller:isNeedSendDebug() then
      controller.sendValToDebug(data)
    end
  end,
  run = function()
    if not controller.taskparam.msgid or not controller.taskparam.param then
      return controller.fail()
    end
    local customdata = {}
    customdata.CustomEventParams = controller.taskparam.param
    local data = {
      customdata = _G.table2json(customdata)
    }
    local ss_Game = BTService:GetSSObj("Game")
    local result = ss_Game:dispatchEvent(controller.taskparam.msgid, data)
    if result == ErrorCode.OK then
      return controller.success()
    end
    return controller.fail()
  end
}
