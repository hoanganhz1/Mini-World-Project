return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  send_debug_data = function()
    local bbkey = btget_subparam(controller, {1})
    local taskpram = controller.taskparam
    local targetObj = controller.target.get()
    local actor = targetObj:getBeAtk()
    taskpram.bbkey = bbkey
    if actor then
      local objid = actor:getObjId()
      taskpram.obj = objid
    end
    if controller:isNeedSendDebug() then
      local senddata = {}
      local sendval = {}
      if taskpram.bbkey then
        sendval.valtype = "getName"
      end
      table.insert(senddata, sendval)
      controller.sendValToDebug(senddata)
    end
  end,
  run = function()
    local targetObj = controller.target.get()
    local actor = targetObj:getBeAtk()
    local taskpram = controller.taskparam
    if not actor or not taskpram.bbkey then
      return controller.fail()
    end
    local Time = targetObj:getBeAtkTimer()
    if taskpram.lastBeHurtTimer ~= nil and taskpram.lastBeHurtTimer == Time then
      return controller.fail()
    end
    local Objliveticks = targetObj:getLiveTicks()
    if 100 < Objliveticks - Time then
      return controller.fail()
    end
    local bbkey = controller.taskparam.bbkey
    taskpram.lastBeHurtTimer = Time
    taskpram.obj = actor:getObjId()
    if type(bbkey) == "table" then
      if bbkey.func and type(bbkey.func) == "function" then
        bbkey.func({
          value = taskpram.obj,
          controller = controller
        })
      end
    else
      local settype = controller.bb.set(taskpram.bbkey, {
        actor = taskpram.obj
      })
    end
    return controller.success()
  end
}
