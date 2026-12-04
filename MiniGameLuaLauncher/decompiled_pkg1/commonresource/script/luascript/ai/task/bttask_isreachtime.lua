return {
  onbeg = function()
  end,
  onend = function()
  end,
  decorator = function()
    return controller.success()
  end,
  run = function()
    local obj = controller.target.get()
    local timeType = controller.subparam.timeType or 0
    local timeTypeEnum = AIFunctionDefsGetDefByKey("timeType")
    local curTime = AIFunctionMgr:GetTime()
    local startTime, endTime = 0, 0
    local wakeUpTime = AIFunctionMgr:getWakeupTime(obj)
    local workTime = wakeUpTime
    local offWorkTime = AIFunctionMgr:getSleepTime(obj) - 2
    if offWorkTime < 0 then
      offWorkTime = 24 + offWorkTime
    end
    local sleepTime = AIFunctionMgr:getSleepTime(obj)
    local stayUpTime = AIFunctionMgr:getStayupTime(obj)
    if timeType == timeTypeEnum.wakeUp then
      startTime, endTime = wakeUpTime, sleepTime
    elseif timeType == timeTypeEnum.offWork then
      startTime, endTime = offWorkTime, sleepTime
    elseif timeType == timeTypeEnum.sleep then
      startTime, endTime = sleepTime, wakeUpTime
    elseif timeType == timeTypeEnum.stayUpLate then
      startTime, endTime = stayUpTime, wakeUpTime
    elseif timeType == timeTypeEnum.work then
      startTime, endTime = workTime, offWorkTime
    end
    if startTime < endTime then
      if curTime >= startTime and curTime < endTime then
        return controller.success()
      end
    elseif startTime > endTime and (curTime >= startTime or curTime < endTime) then
      return controller.success()
    end
    return controller.fail()
  end
}
