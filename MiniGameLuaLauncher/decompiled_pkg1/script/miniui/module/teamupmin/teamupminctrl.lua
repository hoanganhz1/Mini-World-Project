local TeamupMinCtrl = Class("TeamupMinCtrl", ClassList.UIBaseCtrl)

function TeamupMinCtrl:Create(param)
  return ClassList.TeamupMinCtrl.new(param)
end

function TeamupMinCtrl:Init(param)
  self.super:Init(param)
  self.define.MemberStatus = {
    None = 1,
    NotReady = 2,
    Ready = 3
  }
  self.define.MemberStatusIcon = {
    "ui://Teamup/Image/ico_team_roleash",
    "ui://Teamup/Image/ico_team_roleyellow",
    "ui://Teamup/Image/ico_team_rolegreen"
  }
  self.define.MemberIconNum = 6
  self.define.MemberIconWidth = 24
  self.define.MemberIconMaxPosX = 568
end

function TeamupMinCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.teamupService = GetInst("TeamupService")
  self:registerScheduler()
  self:RegEvent()
end

function TeamupMinCtrl:Refresh()
  self.super:Refresh()
  self:TryGuide()
  self:DoTeamupMinFrameUpdate()
  standReportEvent("1005", "MINIMIZE_HOOVER_BOARD", "-", "view")
  standReportEvent("1005", "MINIMIZE_HOOVER_BOARD", "TeamReturn", "view")
  if (not ClientCurGame or not ClientCurGame:isInGame()) and self.teamupService and self.teamupService:IsLeader(AccountManager:getUin()) and self.teamupService:IsTeamPlaying() then
    self.teamupService:GameQuit()
  end
  local data = {}
  data.msicBan = GetInst("TeamVocieManage").msicBan
  data.micswitch = GetIWorldConfig():getGameData("micswitch")
  data.speakerswitch = GetIWorldConfig():getGameData("speakerswitch")
  data.isinTeamVocie = GetInst("TeamVocieManage"):isInTeamVocieRoom()
  data.Status = data.micswitch == GetInst("TeamVocieManage").define.open
  data.uin = AccountManager:getUin()
  self:TeamVoiceMiscChange(data)
end

function TeamupMinCtrl:Reset()
  self.super:Reset()
end

function TeamupMinCtrl:Remove()
  self:unRegisterScheduler()
  self:UnRegEvent()
end

function TeamupMinCtrl:FGUIHandleEvent(eventName)
end

function TeamupMinCtrl:registerScheduler()
  self.schedHandler = GetInst("MiniUIScheduler"):regGloabel(function()
    self.view:ShowMovie()
  end, 1, -1, nil, false)
end

function TeamupMinCtrl:unRegisterScheduler()
  if self.schedHandler then
    GetInst("MiniUIScheduler"):unreg(self.schedHandler)
    self.schedHandler = nil
  end
end

function TeamupMinCtrl:DoTeamupMinFrameUpdate()
  self:UpdateMemberDisplay()
  self:UpdateMessageNum()
end

function TeamupMinCtrl:UpdateMemberDisplay()
  if not self.teamupService then
    return
  end
  local memberMaxNum = tonumber(self.teamupService:GetTeamMemberMaxNum())
  local statusList = self:GetMemberStatusList()
  self.view:UpdateMemberDisplay(memberMaxNum, statusList)
end

function TeamupMinCtrl:UpdateMessageNum()
  local newMessageNum = GetInst("TeamupChatDataManager"):GetNewMessageNum()
  self.view:UpdateMessageNum(newMessageNum)
end

function TeamupMinCtrl:GetMemberStatusList()
  if not self.teamupService then
    return {}
  end
  local statusList = {}
  local membersData = self.teamupService:GetTeamupMemersData()
  for k, data in pairs(membersData) do
    if data.role == 1 or data.state == 2 then
      table.insert(statusList, self.define.MemberStatus.Ready)
    else
      table.insert(statusList, self.define.MemberStatus.NotReady)
    end
  end
  table.sort(statusList, function(a, b)
    return b < a
  end)
  return statusList
end

function TeamupMinCtrl:Btn_MinClick(obj, context)
  threadpool:work(function()
    local guideServer = GetInst("TeamupGuideService")
    guideServer:TryCompleteStep(guideServer.def_Step.Step_Maximize, self.view.widgets.guideStep7)
    standReportEvent("1005", "MINIMIZE_HOOVER_BOARD", "TeamReturn", "click")
    if self.teamupService then
      self.teamupService:reqTeamDetail(function(bOk, ret)
        if bOk and ret.data then
          if IsUIFrameShown("PlayerExhibitionCenter") then
            getglobal("WorkSpaceDetail"):Hide()
            getglobal("PlayerExhibitionCenter"):Hide()
          end
          self.teamupService:OpenTeamupFrame()
          GetInst("MiniUIManager"):GetCtrl("TeamupMain"):UpdatePlayerMode(true)
          GetInst("MiniUIManager"):CloseUI("TeamupMinAutoGen")
          GetInst("TeamupPreSetService"):closeTeamupPreSet()
        end
      end)
    end
  end)
end

function TeamupMinCtrl:TryGuide()
  local GuideService = GetInst("TeamupGuideService")
  if GuideService and GuideService:TryGuide(GuideService.def_Step.Step_Maximize) then
    self.view.widgets.guideStep7:setVisible(true)
  end
end

function TeamupMinCtrl:DeCodedata(str)
  local ret, senddata = pcall(JSON.decode, JSON, str)
  local result
  if ret then
    result = senddata
  end
  return result
end

function TeamupMinCtrl:RegEvent()
  self.TeamVocieEventHand = SandboxLua.eventDispatcher:SubscribeEvent(nil, "TeamVocieEvent", function(context)
    local paramData = context:GetParamData()
    local strdata = paramData.data
    self:DealTeamVocieEvent(strdata)
  end)
end

function TeamupMinCtrl:DealTeamVocieEvent(strdata)
  local tdata = self:DeCodedata(strdata)
  local definefuncation = {
    self.TeamVocieInitRoom,
    self.TeamVocieJoinRoom,
    self.TeamVocieQuitRoom,
    self.TeamVoiceSpeakerChange,
    self.TeamVoiceMiscChange,
    self.TeamVoiceOtherSpeakerChange,
    self.TeamVoiceOtherVoiceChange,
    self.TeamVoiceMicCtrChange,
    self.TeamVoiceSpeakerCtrChange,
    self.TeamVoiceListenOtherChange,
    self.TeamVoiceOtherMiscChange,
    self.TeamVoiceMyMicLevelChange
  }
  if tdata and tdata.eventType and definefuncation[tdata.eventType] then
    definefuncation[tdata.eventType](self, tdata)
  end
end

function TeamupMinCtrl:UnRegEvent()
  if self.TeamVocieEventHand then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "TeamVocieEvent", self.TeamVocieEventHand)
  end
end

function TeamupMinCtrl:TeamVoiceOtherVoiceChange(data)
  if data.Status then
    self.view:SoundCtrl(2)
  else
    self.view:SoundCtrl(1)
  end
end

function TeamupMinCtrl:TeamVoiceOtherMiscChange(data)
  if data.Status then
    self.view:SoundCtrl(1)
  else
    self.view:SoundCtrl(0)
  end
end

function TeamupMinCtrl:TeamVoiceMiscChange(data)
  if data.Status then
    self.view:SoundCtrl(1)
  else
    self.view:SoundCtrl(0)
  end
end
