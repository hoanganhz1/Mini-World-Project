local TimerAction = ClassEx("TimerAction", ClassList.TestCaseBase)

function TimerAction:deleteTimer()
  local delstate = GameVM.Trigger.Timer:deleteTimer(self.timerid)
  local flag = GameVM.MiniTimer:isExist(self.timerid)
  if delstate then
    if flag == 0 then
      self:Log("deleteTimerState: false")
      self:SetIsSuccessEx(false)
    else
      self:Log("deleteTimerState: true")
    end
  end
end

function TimerAction:isExist()
  local flag = GameVM.MiniTimer:isExist(self.timerid)
  if flag == 0 then
    self:Log("isExistState: true")
  else
    self:Log("isExistState: false")
    self:SetIsSuccessEx(false)
  end
end

function TimerAction:startBackwardTimer()
  local data = GameVM.Trigger.Timer:startBackwardTimer(self.timerid, 30, false)
  if data == 0 then
    self:Log("startBackwardTimerState: true")
  else
    self:Log("startBackwardTimerState: false")
    self:SetIsSuccessEx(false)
  end
end

function TimerAction:startForwardTimer()
  local ret, timerid = GameVM.Trigger.Timer:createTimer(44, self.owid)
  local flag = GameVM.MiniTimer:isExist(timerid)
  local data1 = GameVM.Trigger.Timer:startForwardTimer(timerid)
  if flag and data1 == 0 then
    local infoData1 = SSMgrMiniTimer:GetData(timerid)
    if infoData1.isbackward then
      self:Log("startForwardTimerState: false")
      self:SetIsSuccessEx(false)
    else
      self:Log("startForwardTimerState: true")
    end
  end
  local data2 = GameVM.Trigger.Timer:stopTimer(timerid)
  local infoData2 = SSMgrMiniTimer:GetData(timerid)
  if infoData2.runstate == 3 then
    self:Log("stopTimerState: true")
  else
    self:Log("stopTimerState: false")
    self:SetIsSuccessEx(false)
  end
end

function TimerAction:showTimerTips()
  GameVM.Trigger.Timer:showTimerTips(self.pgroupid, self.timerid)
  local GongNengFrameTimer = getglobal("GongNengFrameTimer")
  if GongNengFrameTimer then
    if GongNengFrameTimer:IsShown() then
      self:Log("showTimerTipsState: true")
    else
      self:Log("showTimerTipsState: false")
      self:SetIsSuccessEx(false)
    end
  end
end

function TimerAction:pauseTimer()
  local data = GameVM.Trigger.Timer:pauseTimer(self.timerid)
  if data == 0 then
    local infodata = SSMgrMiniTimer:GetData(self.timerid)
    if infodata.runstate == 2 then
      self:Log("pauseTimerState: true")
    else
      self:Log("pauseTimerState: false")
      self:SetIsSuccessEx(false)
    end
  end
end

function TimerAction:resumeTimer()
  local data = GameVM.Trigger.Timer:resumeTimer(self.timerid)
  if data == 0 then
    local infodata = SSMgrMiniTimer:GetData(self.timerid)
    if infodata.runstate == 1 then
      self:Log("resumeTimerState: true")
    else
      self:Log("resumeTimerState: false")
      self:SetIsSuccessEx(false)
    end
  end
end

function TimerAction:changeTimerTime()
  local data = GameVM.Trigger.Timer:changeTimerTime(self.timerid, 60)
  local infodata = SSMgrMiniTimer:GetData(self.timerid)
  if infodata.runtime == 60 then
    self:Log("changeTimerTimeState: true")
  else
    self:Log("changeTimerTimeState: false")
    self:SetIsSuccessEx(false)
  end
end

function TimerAction:getTimerTime()
  local data = GameVM.Trigger.Timer:getTimerTime(self.timerid)
  local content = getglobal("GongNengFrameTimerTips"):GetText()
  if tostring(data) == content then
    self:Log("getTimerTimeState: true")
  else
    self:Log("getTimerTimeState: false")
    self:SetIsSuccessEx(false)
  end
end

function TimerAction:hideTimerTips()
  GameVM.Trigger.Timer:hideTimerTips(self.pgroupid, self.timerid)
  local GongNengFrameTimer = getglobal("GongNengFrameTimer")
  if GongNengFrameTimer then
    if GongNengFrameTimer:IsShown() then
      self:Log("hideTimerTipsState: false")
      self:SetIsSuccessEx(false)
    else
      self:Log("hideTimerTipsState: true")
    end
  end
end

function TimerAction:OnStart()
  self.playerid = GameVM.Trigger.Player:getHost()
  self.pgroupid = GameVM.Trigger.PlayerGroupIns:createTempGroup()
  self.owid = tostring(G_GetFromMapid())
  GameVM.Trigger.PlayerGroupIns:addPlayerToGroup(self.playerid, self.pgroupid)
  self.ret, self.timerid = GameVM.Trigger.Timer:createTimer(33, self.owid)
  local flag = GameVM.MiniTimer:isExist(self.timerid)
  if flag then
    self:Log("createTimerState: true")
    self:isExist()
    self:startBackwardTimer()
    self:startForwardTimer()
    self:showTimerTips()
    self:pauseTimer()
    self:resumeTimer()
    self:changeTimerTime()
    self:getTimerTime()
  else
    self:Log("createTimerState: false")
    self:SetIsSuccessEx(false)
  end
  self:hideTimerTips()
  self:deleteTimer()
end
