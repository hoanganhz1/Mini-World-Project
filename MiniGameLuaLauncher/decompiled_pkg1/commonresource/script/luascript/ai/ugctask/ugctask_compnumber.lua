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
    if type(param_left) ~= "number" or type(param_right) ~= "number" then
      return controller.fail()
    end
    if cmpEnumType == "==" then
      if param_left == param_right then
        return controller.success()
      end
    elseif cmpEnumType == "~=" then
      if param_left ~= param_right then
        return controller.success()
      end
    elseif cmpEnumType == ">" then
      if param_left > param_right then
        return controller.success()
      end
    elseif cmpEnumType == ">=" then
      if param_left >= param_right then
        return controller.success()
      end
    elseif cmpEnumType == "<" then
      if param_left < param_right then
        return controller.success()
      end
    elseif cmpEnumType == "<=" and param_left <= param_right then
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
    local param_left, cmpEnumType, param_right = btget_subparam(controller, {
      1,
      2,
      3
    })
    param_left = BTService:dotShort(param_left, 2)
    param_right = BTService:dotShort(param_right, 2)
    controller.taskparam.param_left = param_left
    controller.taskparam.cmpEnumType = cmpEnumType
    controller.taskparam.param_right = param_right
    if controller:isNeedSendDebug() then
      local data1 = {valtype = "val", val = param_left}
      local data2 = {valtype = "val", val = cmpEnumType}
      local data3 = {valtype = "val", val = param_right}
      local send_data = {
        data1,
        data2,
        data3
      }
      controller.sendValToDebug(send_data)
    end
  end
}
