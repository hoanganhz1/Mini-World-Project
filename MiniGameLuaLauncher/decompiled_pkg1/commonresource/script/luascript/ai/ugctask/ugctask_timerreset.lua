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
      local ret = ss_miniTimer:stopTimer(timerId)
      if ret == ErrorCode.OK then
        ret = ss_miniTimer:startForwardTimer(timerId)
        if ret == ErrorCode.OK then
          return controller.success()
        end
      end
    end
    return controller.fail()
  end,
  send_debug_data = function()
    local param_keys = {"timerId"}
    local timerId = btget_subparam(controller, 1)
    controller.taskparam.timerId = timerId
    if controller:isNeedSendDebug() then
      local data1 = {
        valtype = "timer",
        val = {timerid = timerId}
      }
      controller.sendValToDebug({data1})
    end
  end
}
