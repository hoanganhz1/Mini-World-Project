local LazyTimer = {
  m_szClassName = "LazyTimer",
  time = _G.os.time
}

function LazyTimer:onRecycle()
  self.m_bIsRunning = false
  self.m_bHasStarted = false
  self.m_fSecond = 0
  self.m_iCountSeconds = 0
  local aTime = self.m_aResumeTime
  if not aTime then
    aTime = {}
    self.m_aResumeTime = aTime
  end
  local length = #aTime
  for i = length, 1, -1 do
    aTime[i] = nil
  end
  aTime = self.m_aPauseTime
  if not aTime then
    aTime = {}
    self.m_aPauseTime = aTime
  end
  length = #aTime
  for i = length, 1, -1 do
    aTime[i] = nil
  end
end

function LazyTimer:start(fSeconds)
  self:onRecycle()
  self.m_bIsRunning = true
  self.m_bHasStarted = true
  self.m_fSecond = fSeconds
  self.m_iCountSeconds = 0
  local t = self.time()
  self.m_aResumeTime[#self.m_aResumeTime + 1] = t
  print("LazyTimer:start(): fSeconds = ", fSeconds)
  print("LazyTimer:start(): t = ", t)
  print("LazyTimer:start(): self = ", self)
end

function LazyTimer:stop()
  self.m_bIsRunning = false
  self.m_bHasStarted = false
  local t = self.time()
  local aResumeTime = self.m_aResumeTime
  if 0 < #aResumeTime then
    self.m_iCountSeconds = self.m_iCountSeconds + t - aResumeTime[#aResumeTime]
  end
  self.m_aPauseTime[#self.m_aPauseTime + 1] = t
  print("LazyTimer:stop(): t = ", t)
  print("LazyTimer:stop(): self = ", self)
end

function LazyTimer:resume()
  if self.m_bIsRunning then
    return
  end
  self.m_bIsRunning = true
  local t = self.time()
  self.m_aResumeTime[#self.m_aResumeTime + 1] = t
  print("LazyTimer:resume(): t = ", t)
  print("LazyTimer:resume(): self = ", self)
end

function LazyTimer:pause()
  if not self.m_bIsRunning then
    return
  end
  self.m_bIsRunning = false
  local t = self.time()
  self.m_iCountSeconds = self.m_iCountSeconds + t - self.m_aResumeTime[#self.m_aResumeTime]
  self.m_aPauseTime[#self.m_aPauseTime + 1] = t
  print("LazyTimer:pause(): t = ", t)
  print("LazyTimer:pause(): self = ", self)
end

function LazyTimer:getCountSeconds()
  if self.m_bIsRunning then
    return self.m_iCountSeconds + self.time() - self.m_aResumeTime[#self.m_aResumeTime]
  else
    return self.m_iCountSeconds
  end
end

function LazyTimer:hasStarted()
  return self.m_bHasStarted
end

function LazyTimer:getResidualSeconds()
  return self.m_fSecond - self:getCountSeconds()
end

local UIUpdateTimer = {REAL_WORLD_TIME_FACTOR = 0.8}

function UIUpdateTimer:onRecycle()
  self.m_bDebug = false
  self.m_bIsRunning = false
  self.m_bHasStarted = false
  self.m_fCurTime = 0
  self.m_fNextUpdateSecond = 0
  self.m_fTotalSeconds = 0
  self.m_clsOnTimerListener = nil
  self.m_bIsRealWorldTimeMode = false
  self.m_fDelayTime = 0
  self.m_bIsDelayFinished = true
end

function UIUpdateTimer:onUpdate(interval)
  if not self.m_bIsRunning then
    return
  end
  local fCurTime = self.m_fCurTime
  if self.m_fDelayTime > 0 and not self.m_bIsDelayFinished then
    if fCurTime <= self.m_fDelayTime then
      fCurTime = fCurTime + interval
      self.m_fCurTime = fCurTime
      return
    end
    self.m_bIsDelayFinished = true
  end
  local listener = self.m_clsOnTimerListener
  if listener.onTimerStart then
    listener:onTimerStart(self)
  end
  self.m_bHasStarted = true
  if self.m_bIsRealWorldTimeMode then
    interval = interval * self.REAL_WORLD_TIME_FACTOR
  end
  fCurTime = fCurTime + interval
  local fTrueCurTime = fCurTime - self.m_fDelayTime
  if listener then
    if listener.onTimerUpdate then
      local percentage = fTrueCurTime / self.m_fTotalSeconds
      if 1 < percentage then
        percentage = 1
      end
      listener:onTimerUpdate(self, percentage)
    end
    if listener.onTimerUpdateSecond and fTrueCurTime > self.m_fNextUpdateSecond then
      listener:onTimerUpdateSecond(self, self.m_fNextUpdateSecond)
      self.m_fNextUpdateSecond = self.m_fNextUpdateSecond + 1
    end
  end
  if fTrueCurTime >= self.m_fTotalSeconds then
    self:stop()
    return
  end
  self.m_fCurTime = fCurTime
end

function UIUpdateTimer:debug(enable)
  self.m_bDebug = enable
  return self
end

function UIUpdateTimer:setOnTimerListener(onTimerListener)
  self.m_clsOnTimerListener = onTimerListener
  return self
end

function UIUpdateTimer:delay(fSeconds)
  self.m_fDelayTime = fSeconds
  return self
end

function UIUpdateTimer:start(fSeconds)
  self.m_fTotalSeconds = fSeconds
  self.m_fCurTime = 0
  self.m_fNextUpdateSecond = 0
  self.m_bIsRunning = true
  self.m_bIsDelayFinished = 0 >= self.m_fDelayTime and true or false
end

function UIUpdateTimer:stop()
  self.m_bHasStarted = false
  self.m_bIsRunning = false
  local listener = self.m_clsOnTimerListener
  if listener and listener.onTimerFinish then
    listener:onTimerFinish(self)
  end
end

function UIUpdateTimer:pause()
  self.m_bIsRunning = false
end

function UIUpdateTimer:resume()
  self.m_bIsRunning = true
end

function UIUpdateTimer:cancel()
  self.m_bHasStarted = false
  self.m_bIsRunning = false
  local listener = self.m_clsOnTimerListener
  if listener and listener.onTimerCancel then
    listener:onTimerCancel(self)
  end
end

function UIUpdateTimer:getTime()
  return self.m_fCurTime - self.m_fDelayTime
end

function UIUpdateTimer:hasStarted()
  return self.m_bHasStarted
end

function UIUpdateTimer:getGameTime()
  local fCurTime = self.m_fCurTime
  if self.m_bIsRealWorldTimeMode then
    fCurTime = fCurTime / self.REAL_WORLD_TIME_FACTOR
  end
  return fCurTime
end

function UIUpdateTimer:setRealWorldTimeMode(isRealWorldTimeMode)
  self.m_bIsRealWorldTimeMode = isRealWorldTimeMode
  return self
end

local UIUpdateTicker = {}

function UIUpdateTicker:onRecycle()
  self.m_bDebug = false
  self.m_bIsRunning = false
  self.m_bHasStarted = false
  self.m_iCurTick = 0
  self.m_iTotalTicks = 0
  self.m_clsOnTickListener = nil
  self.m_iDelayTick = 0
  self.m_bIsDelayFinished = true
end

function UIUpdateTicker:onUpdate()
  if not self.m_bIsRunning then
    return
  end
  local iCurTick = self.m_iCurTick
  if self.m_iDelayTick > 0 and not self.m_bIsDelayFinished then
    if iCurTick <= self.m_iDelayTick then
      iCurTick = iCurTick + 1
      self.m_iCurTick = iCurTick
      return
    end
    self.m_bIsDelayFinished = true
  end
  local listener = self.m_clsOnTickListener
  if listener.onTickStart then
    listener:onTickStart(self)
  end
  self.m_bHasStarted = true
  local iTrueCurTick = iCurTick - self.m_iDelayTick
  if listener and listener.onTickUpdate then
    local percentage = iTrueCurTick / self.m_iTotalTicks
    if 1 < percentage then
      percentage = 1
    end
    listener:onTickUpdate(self, percentage)
  end
  iCurTick = iCurTick + 1
  iTrueCurTick = iTrueCurTick + 1
  if iTrueCurTick >= self.m_iTotalTicks then
    self:stop()
    return
  end
  self.m_iCurTick = iCurTick
end

function UIUpdateTicker:debug(enable)
  self.m_bDebug = enable
  return self
end

function UIUpdateTicker:setOnTickListener(onTickListener)
  self.m_clsOnTickListener = onTickListener
  return self
end

function UIUpdateTicker:delay(iTicks)
  self.m_iDelayTick = iTicks
  return self
end

function UIUpdateTicker:start(iTicks)
  self.m_iTotalTicks = iTicks
  self.m_iCurTick = 0
  self.m_bIsRunning = true
  self.m_bIsDelayFinished = 0 >= self.m_iDelayTick and true or false
end

function UIUpdateTicker:stop()
  self.m_bHasStarted = false
  self.m_bIsRunning = false
  if self.m_clsOnTickListener then
    self.m_clsOnTickListener:onTickFinish(self)
  end
end

function UIUpdateTicker:pause()
  self.m_bIsRunning = false
end

function UIUpdateTicker:resume()
  self.m_bIsRunning = true
end

function UIUpdateTicker:cancel()
  self.m_bHasStarted = false
  self.m_bIsRunning = false
end

function UIUpdateTicker:getTick()
  return self.m_iCurTick - self.m_iDelayTick
end

function UIUpdateTicker:hasStarted()
  return self.m_bHasStarted
end

local ThreadPoolTimer = {REAL_WORLD_TIME_FACTOR = 0.8}

function ThreadPoolTimer:onRecycle()
  self.m_bIsRunning = false
  self.m_bHasStarted = false
  self.m_fCurTime = 0
  self.m_fTotalSeconds = 0
  self.m_fNextUpdateSecond = 1
  self.m_clsOnTimerListener = nil
  self.m_bIsRealWorldTimeMode = false
  self.m_fIntervalSecond = 0.1
end

function ThreadPoolTimer:loop()
  local listener = self.m_clsOnTimerListener
  local interval = self.m_fIntervalSecond
  local totalTime = self.m_fTotalSeconds
  local waitTime = interval
  if self.m_bIsRealWorldTimeMode then
    interval = interval * self.REAL_WORLD_TIME_FACTOR
  end
  while true do
    threadpool:wait(waitTime)
    if not self.m_bHasStarted then
      return
    end
    if self.m_bIsRunning then
      local fCurTime = self.m_fCurTime
      fCurTime = fCurTime + interval
      if totalTime <= fCurTime then
        self:stop()
        return
      end
      if listener then
        if listener.onTimerUpdate then
          local percentage = fCurTime / totalTime
          listener:onTimerUpdate(self, percentage)
        end
        if listener.onTimerUpdateSecond and fCurTime > self.m_fNextUpdateSecond then
          listener:onTimerUpdateSecond(self, self.m_fNextUpdateSecond)
          self.m_fNextUpdateSecond = self.m_fNextUpdateSecond + 1
        end
      end
      self.m_fCurTime = fCurTime
    end
  end
end

function ThreadPoolTimer:setInterval(fSecondInterval)
  self.m_fIntervalSecond = fSecondInterval
  return self
end

function ThreadPoolTimer:setOnTimerListener(onTimerListener)
  self.m_clsOnTimerListener = onTimerListener
  return self
end

function ThreadPoolTimer:start(fSeconds)
  self.m_fTotalSeconds = fSeconds
  self.m_fCurTime = 0
  self.m_fNextUpdateSecond = 0
  self.m_bHasStarted = true
  self.m_bIsRunning = true
  threadpool:work(self.loop, self)
end

function ThreadPoolTimer:stop()
  self.m_bHasStarted = false
  self.m_bIsRunning = false
  if self.m_clsOnTimerListener then
    self.m_clsOnTimerListener:onTimerFinish(self)
  end
end

function ThreadPoolTimer:cancel()
  self.m_bHasStarted = false
  self.m_bIsRunning = false
end

function ThreadPoolTimer:pause()
  self.m_bIsRunning = false
end

function ThreadPoolTimer:resume()
  self.m_bIsRunning = true
end

function ThreadPoolTimer:getTime()
  return self.m_fCurTime
end

function ThreadPoolTimer:hasStarted()
  return self.m_bHasStarted
end

function ThreadPoolTimer:setRealWorldTimeMode(isRealWorldTimeMode)
  self.m_bIsRealWorldTimeMode = isRealWorldTimeMode
  return self
end

local TimerFactory = {
  REAL_WORLD_TIME_FACTOR = UIUpdateTimer.REAL_WORLD_TIME_FACTOR
}
_G.TimerFactory = TimerFactory

function TimerFactory:newLazyTimer()
  return ClassesCache:obtain("LazyTimer", LazyTimer)
end

function TimerFactory:newUIUpdateTimer()
  return ClassesCache:obtain("UIUpdateTimer", UIUpdateTimer)
end

function TimerFactory:newUIUpdateTicker()
  return ClassesCache:obtain("UIUpdateTicker", UIUpdateTicker)
end

function TimerFactory:newThreadPoolTimer()
  return ClassesCache:obtain("ThreadPoolTimer", ThreadPoolTimer)
end
