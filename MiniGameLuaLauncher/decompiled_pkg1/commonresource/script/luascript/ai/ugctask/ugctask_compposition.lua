return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local param_left = controller.taskparam.param_left
    local cmpEnumType = controller.taskparam.cmpEnumType
    local param_right = controller.taskparam.param_right
    if not cmpEnumType then
      return controller.fail()
    end
    if type(param_left) ~= "table" or type(param_right) ~= "table" then
      return controller.fail()
    end
    if cmpEnumType == "==" then
      if IsTableEqual(param_left, param_right) then
        return controller.success()
      end
    elseif cmpEnumType == "~=" and not IsTableEqual(param_left, param_right) then
      return controller.success()
    end
    return controller.fail()
  end,
  send_debug_data = function()
    local param_keys = {
      "param_left",
      "compareType",
      "param_right"
    }
    local pos_left, cmpEnumType, pos_right = btget_subparam(controller, {
      1,
      2,
      3
    })
    controller.taskparam.param_left = pos_left
    controller.taskparam.cmpEnumType = cmpEnumType
    controller.taskparam.param_right = pos_right
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "pos", val = pos_left}
      local data2 = {valtype = "val", val = cmpEnumType}
      local data3 = {valtype = "pos", val = pos_right}
      local send_data = {
        data1,
        data2,
        data3
      }
      controller.sendValToDebug(send_data)
    end
  end
}
