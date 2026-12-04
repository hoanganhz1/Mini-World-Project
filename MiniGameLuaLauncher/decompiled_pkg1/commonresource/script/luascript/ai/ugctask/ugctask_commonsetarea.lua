return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local bbkey = controller.taskparam.bbkey
    local areaId = controller.taskparam.bbareaId
    if not (bbkey and areaId) or areaId < 0 then
      return controller.fail()
    end
    local result = false
    if type(bbkey) == "table" then
      if bbkey.func and type(bbkey.func) == "function" then
        result = bbkey.func({value = areaId, controller = controller})
      end
    else
      result = controller.bb.set(bbkey, {areaid = areaId})
    end
    if result then
      return controller.success()
    else
      return controller.fail()
    end
  end,
  send_debug_data = function()
    local bbkey, areaId = btget_subparam(controller, {1, 2})
    controller.taskparam.bbkey = bbkey
    controller.taskparam.bbareaId = areaId
    if controller:isNeedSendDebug() then
      local data1
      if type(bbkey) == "string" then
        data1 = {
          valtype = "val",
          val = controller.bb.getName(bbkey)
        }
      else
        data1 = {valtype = "getName"}
      end
      local data2 = {valtype = "area"}
      controller.sendValToDebug({data1, data2})
    end
  end
}
