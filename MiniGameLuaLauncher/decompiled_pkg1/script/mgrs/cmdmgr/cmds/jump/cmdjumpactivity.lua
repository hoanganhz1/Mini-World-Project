local cmdJumpActivity = ClassEx("cmdJumpActivity", ClassList.cmdBase)

function cmdJumpActivity:onInit()
  self.waitTime = 0
  self.schedulerKey = nil
end

function cmdJumpActivity:onEnter()
  if ActivityMainCtrl.def then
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

function cmdJumpActivity:onExit()
  self:_stopSchedule()
end

function cmdJumpActivity:_doLogic()
  if self.waitTime >= GameEnum.DeeplinkCfg.maxWaitTime then
    self:_stopSchedule()
    self:endSelf()
    ShowGameTips(GetS(3752), 3)
    return
  end
  if ActivityMainCtrl.def then
    self.mParam.callBack(self.mParam.param)
    self:_stopSchedule()
    self:endSelf()
  end
end

function cmdJumpActivity:_stopSchedule()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end
