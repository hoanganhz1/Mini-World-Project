local cmdDelay = ClassEx("cmdDelay", ClassList.cmdBase)

function cmdDelay:onInit()
  self.mDelayTime = 10
  self.mDt = 0
  self.schedulerKey = nil
end

function cmdDelay:onEnter()
  self.mDelayTime = self.mParam.delayTime or self.mDelayTime
  local cdTime = 0.5
  local repeatCount = 9999999999999
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self.mDt = self.mDt + cdTime
    if self.mDt >= self.mDelayTime then
      self:endSelf()
    end
  end, cdTime, repeatCount, nil, false)
end

function cmdDelay:onExit()
  self:_stopSchedule()
end

function cmdDelay:_stopSchedule()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end
