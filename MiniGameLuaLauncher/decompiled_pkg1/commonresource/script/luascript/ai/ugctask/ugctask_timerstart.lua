return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local timerId = controller.taskparam.timerId
    local ss_miniTimer = BTService:GetSSObj("MiniTimer")
    if ss_miniTimer then
      local ret = ss_miniTimer:startForwardTimer(timerId)
      ss_miniTimer:showTimerTips({1000051626}, timerId, "", true)
      if ret == ErrorCode.OK then
        return controller.success()
      end
    end
    return controller.fail()
  end,
  send_debug_data = function()
    local param_keys = {"timerId", "reset"}
    local timerId, reset = btget_subparam(controller, {1, 2})
    controller.taskparam.timerId = timerId
    local newreset = reset == "==" and true or false
    controller.taskparam.reset = newreset
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "timer",
        val = {timerid = timerId}
      }
      controller.sendValToDebug({data1})
    end
  end
}
