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
    local bbvalue = controller.taskparam.bbvalue
    if type(bbvalue) ~= "boolean" then
      return controller.fail()
    end
    if type(bbkey) == "table" then
      if bbkey.func and type(bbkey.func) == "function" then
        bbkey.func({value = bbvalue, controller = controller})
      end
    else
      controller.bb.set(bbkey, bbvalue)
    end
    return controller.success()
  end,
  send_debug_data = function()
    local bbkey, bbvalue = btget_subparam(controller, {1, 2})
    controller.taskparam.bbkey = bbkey
    controller.taskparam.bbvalue = BTService:GetBoolVal(bbvalue)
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
      local data2 = {valtype = "val", val = bbvalue}
      controller.sendValToDebug({data1, data2})
    end
  end
}
