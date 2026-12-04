local cmdJumpNewPlayerTask = ClassEx("cmdJumpNewPlayerTask", ClassList.cmdBase)

function cmdJumpNewPlayerTask:onInit()
  self.waitTime = 0
  self.schedulerKey = nil
end

function cmdJumpNewPlayerTask:onEnter()
  if GetInst("UserTaskDataManager").data and GetInst("UserTaskDataManager").data.NewNoviceTaskData and GetInst("UserTaskDataManager").data.NewNoviceTaskData.init ~= nil then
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

function cmdJumpNewPlayerTask:onExit()
  self:_stopSchedule()
end

function cmdJumpNewPlayerTask:_doLogic()
  if self.waitTime >= GameEnum.DeeplinkCfg.maxWaitTime then
    self:_stopSchedule()
    self:endSelf()
    ShowGameTips(GetS(3752), 3)
    return
  end
  if GetInst("UserTaskDataManager").data and GetInst("UserTaskDataManager").data.NewNoviceTaskData and GetInst("UserTaskDataManager").data.NewNoviceTaskData.init ~= nil then
    self.mParam.callBack(self.mParam.param)
    self:_stopSchedule()
    self:endSelf()
  end
end

function cmdJumpNewPlayerTask:_stopSchedule()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  end
end
