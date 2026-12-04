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
    local position = controller.taskparam.bbpos
    if not bbkey or not next(position) then
      return controller.fail()
    end
    if type(bbkey) == "table" then
      if bbkey.func and type(bbkey.func) == "function" then
        bbkey.func({value = position, controller = controller})
      end
    else
      controller.bb.set(bbkey, position)
    end
    return controller.success()
  end,
  send_debug_data = function()
    local bbkey, bbpos = btget_subparam(controller, {1, 2})
    controller.taskparam.bbkey = bbkey
    controller.taskparam.bbpos = bbpos or {}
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
      local data2 = {
        valtype = "pos",
        val = controller.taskparam.bbpos
      }
      controller.sendValToDebug({data1, data2})
    end
  end
}
