local cmdJumpFastJoin = ClassEx("cmdJumpFastJoin", ClassList.cmdBase)

function cmdJumpFastJoin:onInit()
  self.waitTime = 0
  self.schedulerKey = nil
end

function cmdJumpFastJoin:onEnter()
  local minWaitTime = 1
  if mapservice.thumbnailServers[1] and minWaitTime <= self.waitTime then
    self:_doLogic()
  else
    local cdTime = 0.5
    local repeatCount = 9999999999999
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self.waitTime = self.waitTime + cdTime
      self:_doLogic()
    end, cdTime, repeatCount, nil, false)
  end
end

function cmdJumpFastJoin:onExit()
  self:_stopSchedule()
end

function cmdJumpFastJoin:_doLogic()
  local maxWaitTime = 3
  local minWaitTime = 1
  if (mapservice.thumbnailServers[1] or maxWaitTime <= self.waitTime) and minWaitTime <= self.waitTime then
    self.mParam.callBack(self.mParam.param)
    self:_stopSchedule()
    self:endSelf()
    if maxWaitTime < self.waitTime then
      ShowGameTips(GetS(3752), 3)
    end
  end
end

function cmdJumpFastJoin:_stopSchedule()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end
