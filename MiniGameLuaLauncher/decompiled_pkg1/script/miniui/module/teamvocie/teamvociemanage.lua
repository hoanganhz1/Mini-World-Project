local TeamVocieManage = ClassEx("TeamVocieManage")
local instance

function TeamVocieManage:GetInst()
  if instance == nil then
    instance = ClassList.TeamVocieManage.instance()
  end
  instance:RegServer()
  return instance
end

function TeamVocieManage:Init()
  self.currentTeamSyncData = {}
  self.datadefine = {purview = 1, nopurview = 0}
  self.define = {open = 1, close = 0}
  self.definebutton = {vocie = 1, speek = 2}
  self.Events = {
    "VoiceInit",
    "VoiceJoinRoom",
    "VoiceQuitRoom",
    "VoiceLocalSpeakerChange",
    "VoiceLocalMiscChange",
    "VoiceOtherSpeakerChange",
    "VoiceOthersVoiceChange",
    "VoiceReportAudioEnd",
    "VoiceePauseResult",
    "VoiceeResumeResult",
    "VoiceMicCtrChange",
    "VoiceSpeakerCtrChange",
    "VoiceListenOtherChange",
    "VoiceOtherMiscChange",
    "VoiceMyMicLevelChange",
    "TeamVoiceSendMsg",
    "VoiceShowRecordAlertResult",
    "TeamVocieEvent"
  }
  self.defineEvent = {
    VoiceInit = "VoiceInit",
    VoiceJoinRoom = "VoiceJoinRoom",
    VoiceQuitRoom = "VoiceQuitRoom",
    VoiceLocalSpeakerChange = "VoiceLocalSpeakerChange",
    VoiceLocalMiscChange = "VoiceLocalMiscChange",
    VoiceOtherSpeakerChange = "VoiceOtherSpeakerChange",
    VoiceOthersVoiceChange = "VoiceOthersVoiceChange",
    VoiceReportAudioEnd = "VoiceReportAudioEnd",
    VoiceePauseResult = "VoiceePauseResult",
    VoiceeResumeResult = "VoiceeResumeResult",
    VoiceMicCtrChange = "VoiceMicCtrChange",
    VoiceSpeakerCtrChange = "VoiceSpeakerCtrChange",
    VoiceListenOtherChange = "VoiceListenOtherChange",
    VoiceOtherMiscChange = "VoiceOtherMiscChange",
    VoiceMyMicLevelChange = "VoiceMyMicLevelChange",
    TeamVoiceSendMsg = "TeamVoiceSendMsg",
    VoiceShowRecordAlertResult = "VoiceShowRecordAlertResult"
  }
  for key, value in pairs(self.Events) do
    SandboxLua.eventDispatcher:CreateEvent(nil, value)
  end
  self:RegEvent()
  self.msicBan = false
  self.msicBanOpenClose = false
  self.vocieAllOpen = true
  self.teammisc = {}
  self.maskvoic = {}
  self.isBanAllMisc = false
  self.isBanSigMisc = false
  self.MicCtr = false
  self.MicCtrPreType = false
  self.beginJoinVocieTime = 0
  self.sperkallTime = 0
  self.sperkbeginTime = 0
  self.voiceallTime = 0
  self.voicebeiginTime = 0
  self.isReqInfo = false
  self.requin = 0
  self.EmitEvents = {
    TeamVocieInitRoom = 1,
    TeamVocieJoinRoom = 2,
    TeamVocieQuitRoom = 3,
    TeamVoiceSpeakerChange = 4,
    TeamVoiceMiscChange = 5,
    TeamVoiceOtherSpeakerChange = 6,
    TeamVoiceOtherVoiceChange = 7,
    TeamVoiceMicCtrChange = 8,
    TeamVoiceSpeakerCtrChange = 9,
    TeamVoiceListenOtherChange = 10,
    TeamVoiceOtherMiscChange = 11,
    TeamVoiceMyMicLevelChange = 12
  }
  for key, value in pairs(self.EmitEvents) do
    SandboxLua.eventDispatcher:CreateEvent(nil, value)
  end
end

function TeamVocieManage:MsicIsBan()
  return self.msicBan
end

function TeamVocieManage:GetVocieAllOpen()
  return self.vocieAllOpen
end

function TeamVocieManage:RegEvent()
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceInit, function(context)
    if not GetInst("TeamVocieManage"):GetCurrentTeamHavePurview() then
      return
    end
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VocieInitCall(param.status)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceJoinRoom, function(context)
    local param = context:GetParamData()
    if OnVoiceJoinRoom then
      OnVoiceJoinRoom(param.code)
    end
    self:TeamButtonInit()
    if getglobal("RoomUIFrameSet"):IsShown() then
      UpdateRoomSetVoiceInfo()
      RoomUIFrameSetLayout()
    end
    if RoomInteractiveData.waitSwitchVoiceRoom then
      RoomInteractiveData.waitSwitchVoiceRoom = false
    end
    if not GetInst("TeamVocieManage"):GetCurrentTeamHavePurview() then
      return
    end
    if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
      YouMeVoiceMgr:setSpeakerMute(false)
    end
    GetInst("TeamVocieManage"):VoiceJoinRoomCall(param.status)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceQuitRoom, function(context)
    self:TeamButtonInit()
    if not GetInst("TeamVocieManage"):GetCurrentTeamHavePurview() then
      return
    end
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VoiceQuitRoomCall(param.status)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceLocalSpeakerChange, function(context)
    local param = context:GetParamData()
    if OnSetSpeakerMute then
      OnSetSpeakerMute(param.code)
    end
    GetInst("TeamVocieManage"):VoiceLocalSpeakerChangeCall(param.status, param.code)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceLocalMiscChange, function(context)
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VoiceLocalMiscChangeCall(param.status, param.code)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceOtherSpeakerChange, function(context)
    if not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
      return
    end
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VoiceOtherSpeakerChangeCall(param.uin, param.status)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceOthersVoiceChange, function(context)
    if not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
      return
    end
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VoiceOthersVoiceChangeCall(param.uin, param.status)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceePauseResult, function(context)
    if not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
      return
    end
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VoiceePauseResultCall(param.Code)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceeResumeResult, function(context)
    if not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
      return
    end
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VoiceeResumeResultCall(param.Code)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceMicCtrChange, function(context)
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VoiceMicCtrChangeCall(param.status)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceSpeakerCtrChange, function(context)
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VoiceSpeakerCtrChangeCall(param.status)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceListenOtherChange, function(context)
    if not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
      return
    end
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VoiceListenOtherChangeCall(param.status, param.Code, param.uin)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceReportAudioEnd, function(context)
    if not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
      return
    end
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VoiceReportAudioEndCall(param.path, param.voiceId)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceOtherMiscChange, function(context)
    if not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
      return
    end
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VoiceOtherMiscChangeCall(param.status, param.uin)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceMyMicLevelChange, function(context)
    if not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
      return
    end
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VoiceMyMicLevelChangeCall(param.level)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.TeamVoiceSendMsg, function(context)
    if not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
      return
    end
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):TeamVoiceSendMsgCall(param.uin, param.urldir, param.urlnode, param.voiceid)
  end)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, self.defineEvent.VoiceShowRecordAlertResult, function(context)
    if not GetInst("TeamVocieManage"):isInTeamVocieRoom() then
      return
    end
    local param = context:GetParamData()
    GetInst("TeamVocieManage"):VoiceShowRecordAlertResultCall(param.code)
  end)
end

function TeamVocieManage:RegServer()
  if self.HasRegServer then
    return
  end
  if AccountManager and AccountManager.service and type(AccountManager.service) ~= "function" then
    AccountManager.service:listento("TeamVocieManage.TeamVociceReport", function(uin, param)
      GetInst("TeamVocieManage"):TeamVociceDealRevice(uin, param)
    end)
    AccountManager.service:listento("TeamVocieManage.TeamVocieOption", function(uin, param)
      GetInst("TeamVocieManage"):TeamVociceDealOption(uin, param)
    end)
    AccountManager.service:listento("TeamVocieManage.TeamVocieReqToTeamLead", function(uin, param)
      GetInst("TeamVocieManage"):TeamVociceDealReqToTeamLead(uin, param)
    end)
    self.HasRegServer = true
  end
end

function TeamVocieManage:TeamVoiceSendMsgCall(suin, urldir, urlnode, voiceid)
  if suin then
    local param = {
      urldir = urldir,
      urlnode = urlnode,
      voiceid = voiceid,
      report = 2,
      uin = AccountManager:getUin()
    }
    if type(suin) == "number" then
      AccountManager:routemore("TeamVocieManage.TeamVociceReport", tostring(suin), param)
    elseif type(suin) == "string" then
      local result, uins = pcall(JSON.decode, JSON, suin)
      if uins then
        local str = self:UinsToStrUins(uins)
        AccountManager:routemore("TeamVocieManage.TeamVociceReport", str, param)
      end
    end
  end
end

function TeamVocieManage:UinsToStrUins(uins)
  local str = ""
  for index, uin in pairs(uins) do
    str = str .. uin
    if index + 1 <= #uins then
      str = str .. ","
    end
  end
  return str
end

function TeamVocieManage:TeamVociceDealOption(uin, param)
  local result = ""
  if ClientCurGame and ClientCurGame:isInGame() then
    if param.isBanAllMisc then
      if not param.status then
        result = GetS(111275)
      else
        result = GetS(111276)
      end
    elseif param.isBanSigMisc then
      if not param.status then
        result = GetS(111273)
      else
        result = GetS(111274)
      end
    end
    if result ~= "" then
      ChatContentFrameEvent(nil, 1, "", result)
      RoomInteractiveData:AddRoomChat({
        type = "sys_msg",
        content = result,
        id = RoomInteractiveData.msgId
      })
      RoomInteractiveData:UpdateRoomChat()
    end
  end
end

function TeamVocieManage:TeamVociceDealReqToTeamLead(uin, param)
  if GetInst("TeamupService"):IsLeader(AccountManager:getUin()) then
    local puin = param.uin
    if not self.vocieAllOpen or not self:GetTeamMiscByUin(puin) then
      self:MiscCtrlByUin(puin, true)
    end
  end
end

function TeamVocieManage:VoiceShowRecordAlertResultCall(code)
  if code == YOUME_SUCCESS then
    MINIW__setSoundState(1)
    self:VoiceOnJoinTeam()
    standReportEvent("1005", "TEAM_MATCH_TOP", "Permission", "click", {standby1 = "1"})
  else
    standReportEvent("1005", "TEAM_MATCH_TOP", "Permission", "click", {standby1 = "3"})
  end
end

function TeamVocieManage:VocieInitCall(issuccess)
  if issuccess and YouMeVoiceMgr:isInit() then
    self:dealVoiceJoinRoom()
  end
end

function TeamVocieManage:VoiceMyMicLevelChangeCall(level)
  if level < 1 then
    self:VoiceOthersVoiceChangeCall(AccountManager:getUin(), false)
  else
    self:VoiceOthersVoiceChangeCall(AccountManager:getUin(), true)
  end
end

function TeamVocieManage:VoiceOtherMiscChangeCall(status, uin)
  local teamupmainctr = GetInst("UIManager"):GetCtrl("TeamupMain")
  local teamupminframectr = GetInst("UIManager"):GetCtrl("TeamupMinFrame")
  local data = {}
  data.InitState = true
  data.uin = uin
  data.Status = status
  self:SendInfo(self.EmitEvents.TeamVoiceOtherMiscChange, data)
  if teamupmainctr then
    teamupmainctr:SetSpeekIconStatus(uin, status)
  end
  if teamupminframectr then
    teamupminframectr:SetVoiceIconStatus(uin, status)
  end
end

function TeamVocieManage:GetVoiceOtherMiscSendStr(status)
  local result = ""
  if self.isBanAllMisc then
    if not status then
      result = GetS(111275)
    else
      result = GetS(111276)
    end
  elseif self.isBanSigMisc then
    if not status then
      result = GetS(111273)
    else
      result = GetS(111274)
    end
  end
  return result
end

function TeamVocieManage:VoiceJoinRoomCall(issuccess)
  if issuccess and YouMeVoiceMgr:GetIsTeam() then
    if YouMeVoiceMgr and YouMeVoiceMgr.setAutoSendStatus then
      YouMeVoiceMgr:setAutoSendStatus(true)
    end
    local data = {}
    data.InitState = true
    self:SendInfo(self.EmitEvents.TeamVocieJoinRoom, data)
    self:DealTeamupMainButtonShow()
    self.beginJoinVocieTime = getServerNow()
    if self.isReqInfo and tonumber(self.requin) > 0 then
      local param = {
        uin = AccountManager:getUin()
      }
      AccountManager:routemore("TeamVocieManage.TeamVocieReqToTeamLead", tostring(self.requin), param)
      self.isReqInfo = false
      self.requin = 0
    end
  end
end

function TeamVocieManage:VoiceQuitRoomCall(issuccess)
  self.beginJoinVocieTime = 0
  local data = {}
  data.InitState = true
  self:SendInfo(self.EmitEvents.TeamVocieQuitRoom, data)
  self:DealTeamupMainButtonShow()
end

function TeamVocieManage:VoiceLocalSpeakerChangeCall(Status, code)
  if Status then
    self.sperkbeginTime = getServerNow()
    GetIWorldConfig():setGameData("speakerswitch", 1)
  else
    if self.sperkbeginTime > 0 then
      local time = getServerNow()
      self.sperkallTime = self.sperkallTime + time - self.sperkbeginTime
      self.sperkbeginTime = 0
    end
    GetIWorldConfig():setGameData("speakerswitch", 0)
  end
  local data = {}
  data.Status = Status
  self:SendInfo(self.EmitEvents.TeamVoiceSpeakerChange, data)
  SetSwitchBtnState("SpeakerTeamSwitch", GetIWorldConfig():getGameData("speakerswitch"))
  self:ButtonIconChange("TeamSpeakerSwitchBtn", Status)
  self:TeamupMainBottomLeftMenuIconChange("TeamupMainBottomLeftMenuSpeakerSwitchBtn", Status)
  if Status then
    SetVoiceTipsInfo("icon_horn")
  else
    SetVoiceTipsInfo("icon_horn_no")
  end
  local teamupmainctr = GetInst("UIManager"):GetCtrl("TeamupMain")
  if teamupmainctr then
    if Status then
      teamupmainctr:SetVoiceTipsInfo("icon_horn")
    else
      teamupmainctr:SetVoiceTipsInfo("icon_horn_no")
    end
  end
  if Status then
    ShowGameTips(GetS(3791), 3)
  else
    ShowGameTips(GetS(3792), 3)
  end
end

function TeamVocieManage:VoiceLocalMiscChangeCall(Status, code)
  if not self.MicCtr then
    if self.msicBanOpenClose then
      self.msicBanOpenClose = false
      return
    end
    self.MicCtrPreType = Status
  else
    self.MicCtr = false
    if not self.msicBan and Status then
      return
    end
  end
  if Status then
    GetIWorldConfig():setGameData("micswitch", 1)
    if not isAbroadEvn() then
      OpenFilterVoice()
    end
    self.voicebeiginTime = getServerNow()
  else
    if self.voicebeiginTime > 0 then
      local time = getServerNow()
      self.voiceallTime = self.voiceallTime + time - self.voicebeiginTime
      self.voicebeiginTime = 0
    end
    GetIWorldConfig():setGameData("micswitch", 0)
  end
  local data = {}
  data.Status = Status
  data.uin = AccountManager:getUin()
  self:SendInfo(self.EmitEvents.TeamVoiceMiscChange, data)
  local teamupmainctr = GetInst("UIManager"):GetCtrl("TeamupMain")
  local teamupminframectr = GetInst("UIManager"):GetCtrl("TeamupMinFrame")
  if teamupmainctr then
    teamupmainctr:SetSpeekIconStatus(AccountManager:getUin(), Status)
  end
  if teamupminframectr then
    teamupminframectr:SetVoiceIconStatus(AccountManager:getUin(), Status)
  end
  SetSwitchBtnState("MicTeamSwitch", GetIWorldConfig():getGameData("micswitch"))
  self:ButtonIconChange("TeamMicSwitchBtn", Status)
  if Status then
    SetVoiceTipsInfo("icon_voice")
  else
    SetVoiceTipsInfo("icon_voice_no")
  end
  self:TeamupMainBottomLeftMenuIconChange("TeamupMainBottomLeftMenuMicSwitchBtn", Status)
  local teamupmainctr = GetInst("UIManager"):GetCtrl("TeamupMain")
  if teamupmainctr then
    if Status then
      teamupmainctr:SetVoiceTipsInfo("icon_voice")
    else
      teamupmainctr:SetVoiceTipsInfo("icon_voice_no")
    end
  end
  if Status then
    ShowGameTips(GetS(3789), 3)
  else
    ShowGameTips(GetS(3790), 3)
  end
end

function TeamVocieManage:VoiceOtherSpeakerChangeCall(uin, Status)
end

function TeamVocieManage:VoiceOthersVoiceChangeCall(uin, Status)
  local teamupmainctr = GetInst("UIManager"):GetCtrl("TeamupMain")
  local teamupminframectr = GetInst("UIManager"):GetCtrl("TeamupMinFrame")
  local data = {}
  data.Status = Status
  data.uin = uin
  self:SendInfo(self.EmitEvents.TeamVoiceOtherVoiceChange, data)
  if teamupmainctr then
    teamupmainctr:SetSpeekStatus(uin, Status)
  end
  if teamupminframectr then
    teamupminframectr:SetVoiceStatus(uin, Status)
  end
end

function TeamVocieManage:VoiceReportAudioEndCall(path, voiceId)
  self:UpLoadReportVoiceFile(path, voiceId)
end

function TeamVocieManage:VoiceePauseResultCall(code)
end

function TeamVocieManage:VoiceeResumeResultCall(code)
end

function TeamVocieManage:VoiceMicCtrChangeCall(status)
  self.MicCtr = true
  self.msicBan = status ~= self.define.open
  local switch = getglobal("MicTeamSwitch")
  local TeamMicSwitchBtn = getglobal("TeamMicSwitchBtn")
  local TeamupMainBottomLeftMenuMicSwitchBtn
  if IsUIFrameShown("TeamupMain") then
    TeamupMainBottomLeftMenuMicSwitchBtn = getglobal("TeamupMainBottomLeftMenuMicSwitchBtn")
    TeamupMainBottomLeftMenuMicSwitchBtn:SetGray(self.msicBan)
  end
  if self.msicBan then
    if switch then
      switch:Disable()
    end
    if TeamMicSwitchBtn then
      TeamMicSwitchBtn:Disable()
    end
    if TeamupMainBottomLeftMenuMicSwitchBtn then
      TeamupMainBottomLeftMenuMicSwitchBtn:Disable()
    end
    if GetIWorldConfig():getGameData("micswitch") == self.define.open and self.voicebeiginTime > 0 then
      local time = getServerNow()
      self.voiceallTime = self.voiceallTime + time - self.voicebeiginTime
      self.voicebeiginTime = 0
    end
  else
    self.msicBanOpenClose = true
    YouMeVoiceMgr:setMicrophoneMute(true)
    if switch then
      switch:Enable()
    end
    if TeamMicSwitchBtn then
      TeamMicSwitchBtn:Enable()
    end
    if TeamupMainBottomLeftMenuMicSwitchBtn then
      TeamupMainBottomLeftMenuMicSwitchBtn:Enable()
    end
  end
  local data = {}
  self:SendInfo(self.EmitEvents.TeamVoiceMicCtrChange, data)
  if TeamMicSwitchBtn then
    TeamMicSwitchBtn:SetGray(self.msicBan)
  end
  if switch then
    switch:SetGray(self.msicBan)
  end
end

function TeamVocieManage:UpdateTeamMicState(State)
  self:TeamupMainBottomLeftMenuMicSwitchBtClick(true)
end

function TeamVocieManage:UpdateTeamSpeakerState(State)
  self:TeamupMainBottomLeftMenuSpeakerSwitchBtn(true)
end

function TeamVocieManage:TeamAllVoiceSwitch(State)
  if 0 < State then
    self.vocieAllOpen = false
  else
    self.vocieAllOpen = true
  end
  self:GetCurrentAllVoiceResh()
  self:MiscAllCtr(self.vocieAllOpen)
end

function TeamVocieManage:VoiceListenOtherChangeCall(status, code, uin)
  local isopen = false
  if 0 < status then
    isopen = true
  end
  self.maskvoic[uin] = isopen
  local data = {}
  data.Status = status
  data.uin = uin
  self:SendInfo(self.EmitEvents.TeamVoiceListenOtherChange, data)
  if RoomInteractiveData.curOptionFuncBriefInfo then
    RoomUIFrameFuncOptionTeamVoiceChange(RoomInteractiveData.curOptionFuncBriefInfo)
  end
end

function TeamVocieManage:GetTeamMaskVoicByUin(uin)
  local nuin = tonumber(uin)
  if self.maskvoic[nuin] ~= nil then
    return self.maskvoic[nuin]
  else
    return true
  end
end

function TeamVocieManage:GetTeamMiscByUin(uin)
  local nuin = tonumber(uin)
  if self.teammisc[nuin] ~= nil then
    return self.teammisc[nuin]
  else
    return true
  end
end

function TeamVocieManage:MaskVoiceByUin(uin)
  local nuin = tonumber(uin)
  local opentype = true
  if self.maskvoic[nuin] ~= nil then
    opentype = self.maskvoic[nuin]
  end
  if YouMeVoiceMgr and YouMeVoiceMgr.teamVocieSetListenOtherVoice then
    YouMeVoiceMgr:teamVocieSetListenOtherVoice(tostring(uin), not opentype)
  end
end

function TeamVocieManage:CloseOrOPenOtherMiscByUin(uin)
  self.isBanAllMisc = false
  self.isBanSigMisc = true
  local nuin = tonumber(uin)
  local opentype = true
  if self.teammisc[nuin] ~= nil then
    opentype = self.teammisc[nuin]
  end
  if YouMeVoiceMgr and YouMeVoiceMgr.setOtherMicMute then
    local code = YouMeVoiceMgr:setOtherMicMute(tostring(uin), opentype)
    if code == YOUME_SUCCESS then
      local param = {
        isBanAllMisc = self.isBanAllMisc,
        isBanSigMisc = self.isBanSigMisc,
        status = not opentype
      }
      AccountManager:routemore("TeamVocieManage.TeamVocieOption", tostring(uin), param)
      self.teammisc[tonumber(uin)] = not opentype
      if RoomInteractiveData.curOptionFuncBriefInfo then
        RoomUIFrameFuncOptionTeamVoiceChange(RoomInteractiveData.curOptionFuncBriefInfo)
      end
    end
  end
end

function TeamVocieManage:VoiceSpeakerCtrChangeCall(status)
end

function TeamVocieManage:HavePurview()
  local purview = false
  if not isAbroadEvn() then
    if self:CheckTeamVocieTeamswitch() and ABTestMgr.IsABHitExpAccount and ABTestMgr.IsABHitExpAccount("exp_game_voice") then
      purview = true
    end
  else
    purview = true
  end
  return purview
end

function TeamVocieManage:HavePurviewNum()
  if self:HavePurview() then
    return self.datadefine.purview
  end
  return self.datadefine.nopurview
end

function TeamVocieManage:SetCurentTeamSysn(data)
  MiniLog("hx SetCurentTeamSysn 1")
  if data then
    local ischange = false
    local isquit = false
    local isjoin = false
    if "string" == type(data.members) then
      data.members = JSON:decode(ns_http.func.base64_decode(data.members))
    end
    if self.currentTeamSyncData.havepurview ~= nil then
      if self.currentTeamSyncData.havepurview ~= tonumber(data.havepurview) and data.havepurview ~= nil then
        ischange = true
        if tonumber(data.havepurview) ~= self.datadefine.purview then
          isquit = true
        else
          isjoin = true
        end
      end
    else
      if data.havepurview ~= nil then
        ischange = true
        if tonumber(data.havepurview) == self.datadefine.purview then
          isjoin = true
        end
      end
      if tonumber(data.leader_uin) ~= tonumber(AccountManager:getUin()) then
        self.isReqInfo = true
        self.requin = data.leader_uin
      end
    end
    self.currentTeamSyncData = data
    if self.currentTeamSyncData.havepurview ~= nil then
      self.currentTeamSyncData.havepurview = tonumber(self.currentTeamSyncData.havepurview)
    end
    if isjoin then
      self:VoiceOnJoinTeam()
      GetInst("TeamupService"):JoinTeamSuccessCallBack()
    end
    if isquit then
      self.currentTeamSyncData = {}
      self:VoiceOnQuitTeam()
      GetInst("TeamupService"):QuitTeamSuccessCallBack()
    end
    if ischange then
      self:DealTeamupMainButtonShow()
    end
  elseif next(self.currentTeamSyncData) ~= nil then
    self:VoiceOnQuitTeam()
    GetInst("TeamupService"):QuitTeamSuccessCallBack()
    self:DealTeamupMainButtonShow()
  end
end

function TeamVocieManage:TeamupMainBottomLeftMenuMicSwitchBtClick(State)
  local standby1 = "0"
  local standby2 = ""
  if GetIWorldConfig():getGameData("micswitch") == self.define.open then
    YouMeVoiceMgr:setMicrophoneMute(true)
  else
    local result, code = self:CheckMiscAbleOPen()
    if not result then
      SetSwitchBtnState("MicTeamSwitch", 0)
      standby2 = code
      standby1 = "2"
    else
      standby1 = "1"
      YouMeVoiceMgr:setMicrophoneMute(false)
      if GetIWorldConfig():getGameData("speakerswitch") == self.define.close then
        YouMeVoiceMgr:setSpeakerMute(false)
      end
    end
  end
  if State == nil then
    standReportEvent("1005", "TEAM_MATCH_CONTAINER", "MikeButton", "click", {standby1 = standby1, standby2 = standby2})
  elseif not State then
    standReportEvent("1003", "MINI_VOICE_CHAT", "MicButton", "click", {standby1 = standby1, standby2 = standby2})
  end
end

function TeamVocieManage:CheckMiscAbleOPen()
  local result = true
  local code = ""
  if isAbroadEvn() then
    return result, code
  end
  if not CheckVoiceMuteStatus() then
    result = false
    code = "3"
    self:CloseMisc()
    return result, code
  end
  if GetInst("CreditScoreService"):CheckLimitAction(GetInst("CreditScoreService"):GetTypeTbl().team_voice) then
    result = false
    code = "1"
    self:CloseMisc()
    return result, code
  end
  if not self:CheckRegDay() then
    result = false
    code = "2"
    self:CloseMisc()
    return result, code
  end
  if IsProtectMode() or not self:checkCanOpenMicAndSpeaker() then
    result = false
    code = "4"
    self:CloseMisc()
    return result, code
  end
  return result, code
end

function TeamVocieManage:CloseMisc()
  if YouMeVoiceMgr and GetIWorldConfig():getGameData("micswitch") ~= self.define.close then
    SetSwitchBtnState("MicTeamSwitch", 0)
    YouMeVoiceMgr:setMicrophoneMute(true)
  end
end

function TeamVocieManage:LeveGameGame()
  if GetInst("TeamupService"):IsLeader(AccountManager:getUin()) and self:isInTeamVocieRoom() then
    if not self.vocieAllOpen then
      self.vocieAllOpen = true
      self:MiscAllCtr(self.vocieAllOpen)
    else
      local uins = self:GetCurrentRoomMenbers()
      for index, value in ipairs(uins) do
        if not self:GetTeamMiscByUin(value) then
          self:CloseOrOPenOtherMiscByUin(value)
        end
      end
    end
  end
end

function TeamVocieManage:ExitGame()
  self:VoiceOnQuitTeam()
end

function TeamVocieManage:CheckTeamVocieTeamswitch()
  if isAbroadEvn() then
    return true
  end
  if ns_version and ns_version.team_voice_switch and check_apiid_ver_conditions(ns_version.team_voice_switch) then
    return true
  end
  return false
end

function TeamVocieManage:CheckRegDay()
  if ns_version and ns_version.team_voice_switch and ns_version.team_voice_switch.register_time_limit then
    local time = AccountManager:get_account_create_time()
    if getServerTime() - time >= ns_version.team_voice_switch.register_time_limit * 86400 then
      return true
    else
      MessageBox(4, GetS(111282))
    end
  else
    print("\230\178\161\230\156\137\233\133\141\231\189\174 ns_version.team_voice_switch")
  end
  return false
end

function TeamVocieManage:checkCanOpenMicAndSpeaker()
  local code, info = AccountManager:realname_get_age()
  if code ~= ErrorCode.OK then
    return false
  end
  local age = 0
  if info.status == "authed" then
    age = info.age or 1
  elseif info.status == "not_auth_yet" then
    return false
  end
  local ApiID = LuaInterface:getApiId()
  local curTime = AccountManager:getSvrTime() or os.time()
  local tb = os.date("*t", curTime)
  local wday = AccountManager:get_week_day(tonumber(tb.wday))
  local cdate = os.date("%Y-%m-%d", curTime)
  local curT = tonumber(tb.hour) * 3600 + tonumber(tb.min) * 60 + tonumber(tb.sec)
  local limit_rule_list = ns_version.limit_rule_login.limit_rule
  for irule = 1, #limit_rule_list do
    local login_min_age = limit_rule_list[irule]["login_min_age_" .. ApiID]
    if login_min_age and age <= login_min_age then
      return false
    end
    if age >= limit_rule_list[irule].age.min and age <= limit_rule_list[irule].age.max then
      local allow_login_flag = false
      for iallow_week_day = 1, #limit_rule_list[irule].allow_week_day do
        if wday == limit_rule_list[irule].allow_week_day[iallow_week_day] then
          allow_login_flag = true
          break
        end
      end
      for iallow_day = 1, #limit_rule_list[irule].allow_day do
        if limit_rule_list[irule].allow_day[iallow_day] == cdate then
          allow_login_flag = true
          break
        end
      end
      for inot_allow_day = 1, #limit_rule_list[irule].not_allow_day do
        if limit_rule_list[irule].not_allow_day[inot_allow_day] == cdate then
          allow_login_flag = false
          break
        end
      end
      if not allow_login_flag then
        return false
      end
      for iallow_time = 1, #limit_rule_list[irule].allow_time do
        local allow_time_list = limit_rule_list[irule].allow_time[iallow_time]
        local minT = string.sub(allow_time_list.min, 1, 2) * 3600 + string.sub(allow_time_list.min, 4, 5) * 60
        local maxT = string.sub(allow_time_list.max, 1, 2) * 3600 + string.sub(allow_time_list.max, 4, 5) * 60
        if curT >= minT and curT <= maxT then
          return true
        end
      end
      return false
    end
  end
  return true
end

function TeamVocieManage:ButtonIconChange(buttonname, status)
  if not IsUIFrameShown("PlayMainFrame") then
    return
  end
  local disicon = getglobal(buttonname .. "Disable")
  local enableicon = getglobal(buttonname .. "Enable")
  if status then
    enableicon:Show()
    disicon:Hide()
  else
    enableicon:Hide()
    disicon:Show()
  end
end

function TeamVocieManage:TeamupMainBottomLeftMenuIconChange(buttonname, status)
  if not IsUIFrameShown("TeamupMain") then
    return
  end
  local disicon = getglobal(buttonname .. "Disable")
  local enableicon = getglobal(buttonname .. "Enable")
  if status then
    enableicon:Show()
    disicon:Hide()
  else
    enableicon:Hide()
    disicon:Show()
  end
end

function TeamVocieManage:TeamupMainBottomLeftMenuSpeakerSwitchBtn(state)
  if state == nil then
    local typeid = self:GetButtonTypeID(GetIWorldConfig():getGameData("speakerswitch") == self.define.open)
    standReportEvent("1005", "TEAM_MATCH_CONTAINER", "SpeakeButton", "click", {
      standby1 = tostring(typeid)
    })
  elseif not state then
    local typeid = self:GetButtonTypeID(GetIWorldConfig():getGameData("speakerswitch") == self.define.open)
    standReportEvent("1003", "MINI_VOICE_CHAT", "SpeakerButton", "click", {
      standby1 = tostring(typeid)
    })
  end
  if GetIWorldConfig():getGameData("speakerswitch") == self.define.open then
    YouMeVoiceMgr:setSpeakerMute(true)
    if GetIWorldConfig():getGameData("micswitch") == self.define.open then
      YouMeVoiceMgr:setMicrophoneMute(true)
    end
  else
    YouMeVoiceMgr:setSpeakerMute(false)
  end
end

function TeamVocieManage:GetCurrentTeamHavePurview()
  if self.currentTeamSyncData and self.currentTeamSyncData.havepurview ~= nil then
    return self.currentTeamSyncData.havepurview == self.datadefine.purview
  end
  return false
end

function TeamVocieManage:GetCurrentTeamHavePurviewID()
  local result = "2"
  if self.currentTeamSyncData and self.currentTeamSyncData.havepurview ~= nil and self.currentTeamSyncData.havepurview == self.datadefine.purview then
    result = "1"
  end
  return result
end

function TeamVocieManage:GetButtonTypeID(State)
  local result = 2
  if State then
    result = 1
  end
  return result
end

function TeamVocieManage:isInTeamVocieRoom()
  local result = false
  if self:GetCurrentTeamHavePurview() and YouMeVoiceMgr and YouMeVoiceMgr.isJoinRoom and YouMeVoiceMgr:isJoinRoom() then
    result = true
  end
  return result
end

function TeamVocieManage:GetCurrentAllVoiceResh()
  SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionTeamAllVoiceTitle", self.vocieAllOpen and 111276 or 111275)
end

function TeamVocieManage:VoiceOnQuitTeam()
  if YouMeVoiceMgr and YouMeVoiceMgr.isJoinRoom and YouMeVoiceMgr:isJoinRoom() then
    standReportEvent("1005", "TEAM_MATCH_TOP", "team_exit", "_", {
      cid = self:GetCurrentTeamId(),
      standby1 = tostring(GetInst("TeamVocieManage"):GetVoiceAllTime()),
      standby2 = tostring(GetInst("TeamVocieManage"):GetSperkAllTime()),
      standby3 = tostring(GetInst("TeamVocieManage"):GetJoinTeamVocieTime())
    })
    YouMeVoiceMgr:QuitAllRoom()
    if YouMeVoiceMgr.clearVoiceInformData then
      YouMeVoiceMgr:clearVoiceInformData()
    end
    GetIWorldConfig():setGameData("speakerswitch", 1)
    GetIWorldConfig():setGameData("micswitch", 0)
  end
  self.currentTeamSyncData = {}
  self.msicBan = false
  self.vocieAllOpen = true
  self.teammisc = {}
  self.maskvoic = {}
  self.beginJoinVocieTime = 0
  self.sperkallTime = 0
  self.sperkbeginTime = 0
  self.voiceallTime = 0
  self.voicebeiginTime = 0
  self.isReqInfo = false
  self.requin = 0
end

function TeamVocieManage:VoiceOnJoinTeam()
  if not self:GetCurrentTeamHavePurview() or not self:CheckTeamVocieTeamswitch() then
    return
  end
  if YouMeVoiceMgr and YouMeVoiceMgr.setReportBufferTime then
    YouMeVoiceMgr:setReportBufferTime(30)
  end
  self:VoiceJoinRoom()
end

function GTeamVoiceGetTeamId()
  return GetInst("TeamVocieManage"):GetCurrentTeamId()
end

function TeamVocieManage:GetCurrentRoomMenbers()
  local uins = {}
  if next(self.currentTeamSyncData) ~= nil and self.currentTeamSyncData.members then
    for _, v in ipairs(self.currentTeamSyncData.members) do
      if v.uin ~= AccountManager:getUin() then
        table.insert(uins, v.uin)
      end
    end
  end
  return uins
end

function TeamVocieManage:MiscAllCtr(status)
  self.isBanAllMisc = true
  self.isBanSigMisc = false
  local uins = self:GetCurrentRoomMenbers()
  local nendsendsuin = {}
  for index, value in ipairs(uins) do
    if YouMeVoiceMgr.setOtherMicMute then
      local code = YouMeVoiceMgr:setOtherMicMute(tostring(value), not status)
      if code == YOUME_SUCCESS then
        table.insert(nendsendsuin, value)
      end
    end
  end
  local str = self:UinsToStrUins(nendsendsuin)
  if str ~= "" then
    local param = {
      isBanAllMisc = self.isBanAllMisc,
      isBanSigMisc = self.isBanSigMisc,
      status = status
    }
    AccountManager:routemore("TeamVocieManage.TeamVocieOption", str, param)
  end
end

function TeamVocieManage:MiscCtrlByUin(uin, status)
  self.isBanAllMisc = false
  self.isBanSigMisc = true
  if YouMeVoiceMgr.setOtherMicMute then
    local code = YouMeVoiceMgr:setOtherMicMute(tostring(uin), status)
    if code == YOUME_SUCCESS then
    end
  end
end

function TeamVocieManage:VoiceJoinRoom(func)
  YouMeVoiceMgr:setCheckDistanceEnable(false)
  if YouMeVoiceMgr and YouMeVoiceMgr.setReportBufferTime then
    YouMeVoiceMgr:setReportBufferTime(30)
  end
  if YouMeVoiceMgr:isInit() then
    self:dealVoiceJoinRoom(func)
  end
end

function TeamVocieManage:dealVoiceJoinRoom(func)
  local ret = -1
  if YouMeVoiceMgr:isInit() then
    GetIWorldConfig():setGameData("speakerswitch", 1)
    GetIWorldConfig():setGameData("micswitch", 0)
    self.msicBan = false
    YouMeVoiceMgr:QuitAllRoom()
    ret = YouMeVoiceMgr:joinTeamVoiceRoom()
    if ret == YOUME_SUCCESS or GetClientInfo():isAndroid() and ret == YOUME_ERROR_REC_NO_PERMISSION_SHOW_RECORD_ALERT then
    else
      ShowGameTips(GetS(3675, ret))
    end
  else
    ShowGameTips(GetS(3675, -1))
  end
  local data = {}
  data.InitState = true
  self:SendInfo(self.EmitEvents.TeamVocieInitRoom, data)
  self:DealTeamupMainButtonShow()
  if func then
    func(ret)
  end
end

function TeamVocieManage:InitSendData(data)
end

function TeamVocieManage:SendInfo(event, data)
  MiniLog("hx SendInfo info", gDebugTraceback())
  data.eventType = event
  data.msicBan = self.msicBan
  data.micswitch = GetIWorldConfig():getGameData("micswitch")
  data.speakerswitch = GetIWorldConfig():getGameData("speakerswitch")
  data.isinTeamVocie = self:isInTeamVocieRoom()
  local ret, senddata = pcall(JSON.encode, JSON, data)
  if ret then
    SandboxLua.eventDispatcher:Emit(nil, "TeamVocieEvent", MNSandbox.SandboxContext():SetData_String("data", senddata))
  end
end

function TeamVocieManage:GetCurrentTeamId()
  return tonumber(self.currentTeamSyncData.id)
end

function TeamVocieManage:DealTeamupMainButtonShow()
  if not IsUIFrameShown("TeamupMain") then
    return
  end
  if self:isInTeamVocieRoom() then
    local switch = getglobal("TeamupMainBottomLeftMenuMicSwitchBtn")
    getglobal("TeamupMainBottomLeftMenuSpeakerSwitchBtn"):Show()
    local typeid = self:GetButtonTypeID(GetIWorldConfig():getGameData("speakerswitch") == self.define.open)
    standReportEvent("1005", "TEAM_MATCH_CONTAINER", "SpeakeButton", "view", {
      standby1 = tostring(typeid)
    })
    self:TeamupMainBottomLeftMenuIconChange("TeamupMainBottomLeftMenuSpeakerSwitchBtn", GetIWorldConfig():getGameData("speakerswitch") == self.define.open)
    switch:Show()
    typeid = self:GetButtonTypeID(GetIWorldConfig():getGameData("micswitch") == self.define.open)
    standReportEvent("1005", "TEAM_MATCH_CONTAINER", "MikeButton", "view", {
      standby1 = tostring(typeid)
    })
    self:TeamupMainBottomLeftMenuIconChange("TeamupMainBottomLeftMenuMicSwitchBtn", GetIWorldConfig():getGameData("micswitch") == self.define.open)
    if self.msicBan then
      switch:Disable()
    else
      switch:Enable()
    end
  else
    getglobal("TeamupMainBottomLeftMenuSpeakerSwitchBtn"):Hide()
    getglobal("TeamupMainBottomLeftMenuMicSwitchBtn"):Hide()
  end
  self:TeamMainButtonResh()
  self:oldTeamVocieNewbieGuideCheckShow()
end

function TeamVocieManage:TeamMainButtonResh()
  local buttons = {
    "TeamupMainBottomLeftMenuMicSwitchBtn",
    "TeamupMainBottomLeftMenuSpeakerSwitchBtn",
    "TeamupMainBottomLeftMenuCallPartnerBtn"
  }
  local x = 17
  local temp = 59
  for index, value in ipairs(buttons) do
    local button = getglobal(value)
    if button and button.IsShown and button:IsShown() then
      getglobal(value):SetPoint("left", "TeamupMainBottomLeftMenuChat", "right", x, 0)
      x = x + temp
    end
  end
end

function TeamVocieManage:TeamButtonInit()
  if not (GetInst("TeamVocieManage"):isInTeamVocieRoom() or RoomInteractiveData:IsSocialHallRoom()) or not YouMeVoiceMgr:isJoinRoom() then
    getglobal("TeamMicSwitchBtn"):Hide()
    getglobal("TeamSpeakerSwitchBtn"):Hide()
  else
    local switch = getglobal("MicTeamSwitch")
    local TeamMicSwitchBtn = getglobal("TeamMicSwitchBtn")
    TeamMicSwitchBtn:Show()
    getglobal("TeamSpeakerSwitchBtn"):Show()
    self:ButtonIconChange("TeamSpeakerSwitchBtn", GetIWorldConfig():getGameData("speakerswitch") == self.define.open)
    self:ButtonIconChange("TeamMicSwitchBtn", GetIWorldConfig():getGameData("micswitch") == self.define.open)
    if not self.msicBan then
      TeamMicSwitchBtn:Enable()
      TeamMicSwitchBtn:SetGray(false)
      if switch then
        switch:Enable()
        switch:SetGray(false)
      end
    end
  end
end

function TeamVocieManage:TeamVocieNewbieGuideCheckShow(node)
  if not GetInst("MiniUIManager"):IsShown("TeamupMain") then
    return
  end
  if GetInst("TeamupGuideService"):IsTeamupGuiding() then
    return
  end
  if node and NewbieGuideManagerExt and not NewbieGuideManagerExt:GetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_TEAM_VOICE) then
    UIPackage:addPackage("miniui/miniworld/common")
    local para = {}
    para.node = node
    para.fullScreen = {Type = "IgnoreEdge"}
    para.isNew = true
    GetInst("MiniUIManager"):OpenUI("TeamVocieNewbieGuide", "miniui/miniworld/TeamupPreSet", "TeamVocieNewbieGuideAutoGen", para)
  end
end

function TeamVocieManage:oldTeamVocieNewbieGuideCheckShow()
  if not IsUIFrameShown("TeamupMain") then
    return
  end
  if GetInst("TeamupGuideService"):IsTeamupGuiding() then
    return
  end
  if getglobal("TeamupMainBottomLeftMenuMicSwitchBtn"):IsShown() and NewbieGuideManagerExt and not NewbieGuideManagerExt:GetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_TEAM_VOICE) then
    UIPackage:addPackage("miniui/miniworld/common")
    local para = {}
    para.node = getglobal("TeamupMainBottomLeftMenuMicSwitchBtn")
    para.fullScreen = {Type = "IgnoreEdge"}
    para.isNew = false
    GetInst("MiniUIManager"):OpenUI("TeamVocieNewbieGuide", "miniui/miniworld/TeamupPreSet", "TeamVocieNewbieGuideAutoGen", para)
  end
end

function TeamVocieManage:TeamVociceReport(uin)
  local param = {}
  param.report = 1
  param.uin = AccountManager:getUin()
  AccountManager:routemore("TeamVocieManage.TeamVociceReport", tostring(uin), param)
end

function TeamVocieManage:TeamVociceDealRevice(desuin, param)
  local uin = param.uin
  if param.report == 1 then
    self:TeamVociceDealReport(uin)
  else
    self:TeamVociceReportCall(desuin, param)
  end
end

function TeamVocieManage:TeamVociceDealReport(uin)
  local curvoiceid = YouMeVoiceMgr and YouMeVoiceMgr.reportAudio and YouMeVoiceMgr:reportAudio(uin)
end

function TeamVocieManage:TeamVociceReportCall(uin, param)
  if not GetInst("MiniUIManager"):IsShown("Report") then
    return
  end
  if uin and param.voiceid and param.urlnode and param.urldir then
    if param.voiceid ~= "" then
      local data = GetInst("ReportManager"):GetReportData()
      data.voiceId = param.voiceid
      data.node = param.urlnode
      data.dir = param.urldir
      if GetInst("MiniUIManager"):GetCtrl("Report") then
        GetInst("MiniUIManager"):GetCtrl("Report"):SendReport()
      end
      InformFrameRecordPlayerUin(tonumber(uin))
    else
      if GetInst("MiniUIManager"):GetCtrl("Report") then
        GetInst("MiniUIManager"):GetCtrl("Report"):Btn_closeClick()
      end
      ShowGameTips(GetS(10726))
    end
  else
    if GetInst("MiniUIManager"):GetCtrl("Report") then
      GetInst("MiniUIManager"):GetCtrl("Report"):Btn_closeClick()
    end
    ShowGameTips(GetS(10726))
  end
end

function TeamVocieManage:UpLoadReportVoiceFile(path, voiceId)
  if path and path ~= "" then
    print("path-----------" .. path)
    
    local function callback_pos(ret_)
      if ret_ and string.sub(ret_, 1, 3) == "ok:" then
        local upload_url_ = string.sub(ret_, 4)
        upload_url_ = string_trim(upload_url_)
        print("[" .. upload_url_ .. "]")
        
        local function callback_up(ret, token_)
          print("callback_up: 300")
          print(ret)
          print(token_)
          if ret == 200 then
          elseif ret == nil or ret < 0 then
          end
        end
        
        local filename = path
        upload_url_ = upload_url_ .. "&voiceid=" .. voiceId
        ns_http.func.upload_md5_absolute_file(filename, upload_url_, callback_up)
        local urlList = parseUrl(upload_url_)
        print(urlList)
        print(urlList.node)
        print(urlList.dir)
        YouMeVoiceMgr:setUploadVoiceParam(urlList.node, urlList.dir)
      else
      end
    end
    
    UploadVoicePre(callback_pos)
  end
end

function TeamVocieManage:GetJoinTeamVocieTime()
  if self.beginJoinVocieTime > 0 then
    local endTime = getServerNow()
    return endTime - self.beginJoinVocieTime
  else
    return 0
  end
end

function TeamVocieManage:GetSperkAllTime()
  if self.sperkallTime > 0 or 0 < self.sperkbeginTime then
    if 0 < self.sperkbeginTime then
      local endTime = getServerNow()
      return self.sperkallTime + endTime - self.sperkbeginTime
    else
      return self.sperkallTime
    end
  else
    return 0
  end
end

function TeamVocieManage:GetVoiceAllTime()
  if self.voiceallTime > 0 or 0 < self.voicebeiginTime then
    if 0 < self.voicebeiginTime then
      local endTime = getServerNow()
      return self.voiceallTime + endTime - self.voicebeiginTime
    else
      return self.voiceallTime
    end
  else
    return 0
  end
end

function TeamVocieManage:GameExitReport()
  local cid = "0"
  if DeveloperFromOwid then
    cid = DeveloperFromOwid
  elseif standReportGameExitParam and standReportGameExitParam.cid then
    cid = standReportGameExitParam.cid
  end
  local sceneid = "1003"
  local cardid = "MINI_GAMEOPEN_GAME_1"
  local compid = "Exit"
  local eventType = "click"
  local standby1 = tostring(self:GetJoinTeamVocieTime())
  local standby2 = tostring(self:GetVoiceAllTime())
  local standby3 = tostring(self:GetSperkAllTime())
  standReportEvent(sceneid, cardid, compid, eventType, {
    cid = tostring(cid),
    standby1 = standby1,
    standby2 = standby2,
    standby3 = standby3
  })
end
