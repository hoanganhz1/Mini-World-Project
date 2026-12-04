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
    local actorId = controller.taskparam.bbvalue
    if not bbkey or actorId <= 0 then
      return controller.fail()
    end
    if type(bbkey) == "table" then
      if bbkey.func and type(bbkey.func) == "function" then
        bbkey.func({value = actorId, controller = controller})
      end
    else
      controller.bb.set(bbkey, {actor = actorId})
    end
    return controller.success()
  end,
  send_debug_data = function()
    local bbkey, actorId = btget_subparam(controller, {1, 2})
    controller.taskparam.bbkey = bbkey
    controller.taskparam.bbvalue = actorId or 0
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
        valtype = "actor",
        val = {actor = actorId}
      }
      controller.sendValToDebug({data1, data2})
    end
  end
}
