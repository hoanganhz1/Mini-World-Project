MyTimer = {}
MyTimer.__index = MyTimer
local TimerManager = {}
TimerManager.sharedTimer = {}
local timerPool = {}
local unusedTimerIdPool = {}

local function _GetCurDayMillSecond()
  return Director:getInstance():getMillSecond()
end

local sharedScheduler = Director:getInstance():getScheduler()

local function _AddAndStartSharedTimer(func, nInterval, bOnlyOnce)
  return sharedScheduler:scheduleScriptFunc(func, nInterval, bOnlyOnce)
end

local function _StopAndRemoveSharedTimer(sharedTimer)
  sharedScheduler:unscheduleScriptEntry(sharedTimer)
end

local timerType = {
  "millSecond",
  "second",
  "minute",
  "hour",
  "day"
}
local timerTypeMap = {
  millSecond = 1,
  second = 2,
  minute = 3,
  hour = 4,
  day = 5
}
local sharedTimerInterval = {
  [timerType[1]] = 0,
  [timerType[2]] = 1,
  [timerType[3]] = 60,
  [timerType[4]] = 3600,
  [timerType[5]] = 86400
}
local rateOfMs2TypeInterval = {
  [timerType[1]] = 1,
  [timerType[2]] = 1000,
  [timerType[3]] = 60000,
  [timerType[4]] = 3600000,
  [timerType[5]] = 86400000
}
local getTimerFirstTickTime = {
  [timerType[1]] = function(nInterval)
    return _GetCurDayMillSecond() + (nInterval or 0)
  end,
  [timerType[2]] = function(nInterval)
    return _GetCurDayMillSecond() + (nInterval or 0) * rateOfMs2TypeInterval[timerType[2]]
  end,
  [timerType[3]] = function(nInterval)
    return _GetCurDayMillSecond() + (nInterval or 0) * rateOfMs2TypeInterval[timerType[3]]
  end,
  [timerType[4]] = function(nInterval)
    return _GetCurDayMillSecond() + (nInterval or 0) * rateOfMs2TypeInterval[timerType[4]]
  end,
  [timerType[5]] = function(nInterval)
    return _GetCurDayMillSecond() + (nInterval or 0) * rateOfMs2TypeInterval[timerType[5]]
  end
}

function MyTimer:new(o)
  o = o or {}
  setmetatable(o, self)
  return o
end

local function _GetTimerRealTypeAndInterval(sTimerType, nInterval, nNextTickTime)
  if nInterval == 0 then
    nInterval = (nNextTickTime - _GetCurDayMillSecond()) / rateOfMs2TypeInterval[sTimerType]
  end
  if sTimerType == timerType[1] and 1000 < nInterval then
    return _GetTimerRealTypeAndInterval(timerType[2], nInterval / 1000)
  elseif sTimerType == timerType[5] and nInterval < 1 then
    return _GetTimerRealTypeAndInterval(timerType[4], nInterval * 24)
  else
    local nTimerTypeIdx = timerTypeMap[sTimerType]
    if nTimerTypeIdx > timerTypeMap.millSecond and nTimerTypeIdx < timerTypeMap.day then
      if nTimerTypeIdx == timerTypeMap.hour and 24 < nInterval then
        return _GetTimerRealTypeAndInterval(timerType[5], nInterval / 24)
      elseif nTimerTypeIdx == timerTypeMap.second and nInterval < 1 then
        return _GetTimerRealTypeAndInterval(timerType[1], nInterval * 1000)
      elseif 60 < nInterval then
        return _GetTimerRealTypeAndInterval(timerType[nTimerTypeIdx + 1], nInterval / 60)
      elseif nInterval < 1 then
        return _GetTimerRealTypeAndInterval(timerType[nTimerTypeIdx - 1], nInterval * 60)
      end
    end
    return sTimerType, nInterval
  end
end

function MyTimer:change(tIntervalData)
  if not tIntervalData then
    TimerManager:RemoveTimer(self)
  else
    assert(type(tIntervalData) == "table", "The params should be a table!")
    local dueType = tIntervalData.dueType
    local dueTime = tIntervalData.dueTime
    local perType = tIntervalData.perType
    local period = tIntervalData.period
    assert(dueTime and dueType or period and perType, "A timer must set dueTime or period!")
    assert(not dueTime or 0 < dueTime, "Invalid params dueTime: ", dueTime)
    assert(not dueTime and not dueType or sharedTimerInterval[dueType], "Invalid params dueType: ", dueType)
    assert(not period or 0 < period, "Invalid params period: ", period)
    assert(not period and not perType or sharedTimerInterval[perType], "Invalid params perType: ", perType)
    assert(dueTime and not self.dueTime or period and not self.period, "It is invalid to change dueTime or period of a running timer!")
    self.dueType = dueType
    self.dueTime = dueTime
    self.perType = perType
    self.period = period
    if dueType and dueTime then
      self.curType, self.curInterval = _GetTimerRealTypeAndInterval(dueType, dueTime)
      self.bDueType = true
    else
      self.curType, self.curInterval = _GetTimerRealTypeAndInterval(perType, period)
      self.bDueType = false
    end
    self.nextTickInterval = self.curInterval
    self.tickTime = getTimerFirstTickTime[self.curType](self.curInterval)
    TimerManager:AddTimer(self)
  end
end

local function _Activate(timer)
  assert(timer.callbackFunc and type(timer.callbackFunc) == "function", "Invalid params callbackFunc!")
  timer:callbackFunc()
end

local function _Tick(curMs, timer)
  if timer.tickTime - curMs <= 0 then
    _Activate(timer)
    if timer.bDueType and not timer.period then
      TimerManager:RemoveTimer(timer)
    else
      local perType, period = timer.perType, timer.period
      timer.msInterval = timer.msInterval or rateOfMs2TypeInterval[perType] * period
      timer.tickTime = timer.tickTime + timer.msInterval
      local curType, curInterval = _GetTimerRealTypeAndInterval(perType, period)
      if curType ~= timer.curType then
        TimerManager:RemoveTimer(timer)
        timer.curType, timer.nextTickInterval = curType, curInterval
        TimerManager:AddTimer(timer)
      end
      timer.nextTickInterval = timer.curInterval
    end
  else
    timer.nextTickInterval = timer.nextTickInterval - 1
    if timer.nextTickInterval < 1 then
      TimerManager:RemoveTimer(timer)
      timer.curType, timer.nextTickInterval = _GetTimerRealTypeAndInterval(timer.curType, timer.nextTickInterval, timer.tickTime)
      TimerManager:AddTimer(timer)
    end
  end
end

function TimerManager:Init()
  for k, v in ipairs(timerType) do
    self["On" .. v .. "Timer"] = function()
      local curMs = _GetCurDayMillSecond()
      for id, timer in pairs(timerPool[v]) do
        _Tick(curMs, timer)
      end
    end
  end
end

TimerManager:Init()
local nextTimerId = 0

local function _GetNextTimerId()
  if next(unusedTimerIdPool) then
    local timerId = unusedTimerIdPool[1]
    table.remove(unusedTimerIdPool, 1)
    return timerId
  else
    nextTimerId = nextTimerId + 1
    return nextTimerId
  end
end

function TimerManager:AddTimer(timer)
  local timerType = timer.curType
  timer.id = _GetNextTimerId()
  if timerPool[timerType] then
    timerPool[timerType][timer.id] = timer
  else
    timerPool[timerType] = {}
    timerPool[timerType][timer.id] = timer
    self:Start(timerType)
  end
end

function TimerManager:Start(timerType)
  self.sharedTimer[timerType] = _AddAndStartSharedTimer(self["On" .. timerType .. "Timer"], sharedTimerInterval[timerType], false)
end

function TimerManager:RemoveTimer(timer)
  local timerType = timer.curType
  local timerId = timer.id
  if timerPool[timerType] and timerPool[timerType][timerId] then
    unusedTimerIdPool[#unusedTimerIdPool + 1] = timerId
    timerPool[timerType][timerId] = nil
    if not next(timerPool[timerType]) then
      timerPool[timerType] = nil
      self:Stop(timerType)
    end
  end
end

function TimerManager:Stop(timerType)
  _StopAndRemoveSharedTimer(self.sharedTimer[timerType])
  self.sharedTimer[timerType] = nil
end

return MyTimer
