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
    local num = GetInst("BTEventManager"):GetEventCustomParamNum(msgid)
    controller.taskparam.msgid = msgid
    controller.taskparam.num = num
    local paramids = {}
    for i = 1, num do
      table.insert(paramids, i)
    end
    controller.taskparam.paramids = paramids
    local customparams = GetInst("BTEventManager"):GetEventCustomParam(msgid)
    controller.taskparam.customparams = customparams
    if controller:isNeedSendDebug() then
      local data = {}
      table.insert(data, {valtype = "msg"})
      if customparams then
        for i = 1, #customparams do
          if type(customparams[i]) == "string" or type(customparams[i]) == "number" then
            table.insert(data, {
              valtype = "val",
              val = customparams[i]
            })
          else
            table.insert(data, {
              valtype = "val",
              val = customparams[i].get()
            })
          end
        end
      end
      controller.sendValToDebug(data)
    end
  end,
  run = function()
    local actor = controller.target.get()
    if not controller.taskparam.msgid then
      return controller.fail()
    end
    local time = GetInst("BTEventManager"):GetEventTime(controller.taskparam.msgid)
    if time < 0 then
      return controller.fail()
    end
    if WorldMgr and WorldMgr.getWorldTime then
      local gametime = WorldMgr:getWorldTime()
      if 3 < gametime - time then
        return controller.fail()
      end
    end
    local val
    local vals = {}
    if time < 0 then
      return controller.fail()
    end
    for i = 1, controller.taskparam.num do
      if type(controller.taskparam.customparams[i]) == "string" or type(controller.taskparam.customparams[i]) == "number" then
        val = controller.taskparam.customparams[i]
      else
        val = customparams[i].get()
      end
      table.insert(vals, val)
    end
    if 0 < #vals then
      if controller.taskparam.fronttime and controller.taskparam.frontmsgid and time == controller.taskparam.fronttime and controller.taskparam.msgid == controller.taskparam.frontmsgid and GetInst("BTEventManager"):CheckVals(controller.taskparam.msgid, vals) then
        return controller.fail()
      end
    elseif controller.taskparam.fronttime and controller.taskparam.frontmsgid and time == controller.taskparam.fronttime and controller.taskparam.msgid == controller.taskparam.frontmsgid then
      return controller.fail()
    end
    for index, value in ipairs(vals) do
      GetInst("BTEventManager"):AddEventParam(controller.taskparam.msgid, index, value)
    end
    controller.taskparam.fronttime = time
    controller.taskparam.frontmsgid = controller.taskparam.msgid
    return controller.success()
  end
}
