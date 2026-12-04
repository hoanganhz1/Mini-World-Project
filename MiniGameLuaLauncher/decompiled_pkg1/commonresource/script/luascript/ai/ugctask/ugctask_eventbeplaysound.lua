return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  send_debug_data = function()
    local obj, dist, soundid, bbkey = btget_subparam(controller, {
      1,
      2,
      3,
      4
    })
    controller.taskparam.obj = obj
    controller.taskparam.dist = dist
    controller.taskparam.soundid = soundid
    controller.taskparam.bbkey = bbkey
    if controller:isNeedSendDebug() then
      local bbval = controller.bb.get(bbkey)
      local data = {
        {
          valtype = "actor",
          val = {
            actor = obj or 0
          }
        },
        {
          valtype = "val",
          val = dist or 0
        },
        {
          valtype = "sound",
          val = {
            sounid = soundid or 0
          }
        },
        {valtype = "getName"}
      }
      controller.sendValToDebug(data)
    end
  end,
  run = function()
    if not (controller.taskparam.obj and controller.taskparam.dist and controller.taskparam.soundid and controller.taskparam.bbkey) or type(controller.taskparam.bbkey) == "number" then
      return controller.fail()
    end
    local selfActor = controller.target.get()
    if AIFunctionMgr and AIFunctionMgr.getSoundPos then
      local result
      local x = 0
      local y = 0
      local z = 0
      result, x, y, z = AIFunctionMgr:getSoundPos(selfActor, controller.taskparam.obj, controller.taskparam.soundid, controller.taskparam.dist, x, y, z)
      local bbkey = controller.taskparam.bbkey
      if result then
        if type(bbkey) == "table" then
          if bbkey.func and type(bbkey.func) == "function" then
            bbkey.func({
              value = {
                x = x,
                y = y,
                z = z
              },
              controller = controller
            })
          end
        else
          local settype = controller.bb.set(controller.taskparam.bbkey, {
            x = x,
            y = y,
            z = z
          })
        end
        return controller.success()
      end
    end
    return controller.fail()
  end
}
