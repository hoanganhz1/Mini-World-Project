local TeamupMainCtrl = Class("TeamupMainCtrl", ClassList.UIBaseCtrl)

function TeamupMainCtrl:Create(param)
  return ClassList.TeamupMainCtrl.new(param)
end

function TeamupMainCtrl:Init(param)
  self.super:Init(param)
  self.define.callParnerTime = 0
  self.define.maxMsgDisplayItemNum = 5
  self.define.timeTick = 4
  self.define.effectlightcount = 3
  self.define.playerMax = 6
  self.define.nameLength = 18
  self.define.ChatBubbleFrame = {
    [1] = nil,
    [2] = nil,
    [3] = nil,
    [4] = nil,
    [5] = nil,
    [6] = nil
  }
  self.define.AllChatBubbleShowTime = {
    [1] = 0,
    [2] = 0,
    [3] = 0,
    [4] = 0,
    [5] = 0,
    [6] = 0
  }
  self.define.modelView = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraX = 0,
    cameraY = 0,
    cameraZ = 0,
    rotateDir = "",
    start_pos = {x = 0, y = 0},
    actorPosition = {
      0,
      0,
      0
    },
    actorRotateAngle = 155,
    actorScale = 1
  }
  self.msgDisplayFrameShowTime = 0
  self.alreadyReport = {}
  self.define.btn_call_controller = "btn_call"
  self.messageList = {}
  self.define.open = 1
  self.define.close = 0
  self:InitEvent()
end

function TeamupMainCtrl:InitEvent()
  self.team_kick_event = nil
  self.team_guide_complete_event = nil
  self.initPlayerInfoCardFuncClickCall = nil
  SandboxLua.eventDispatcher:CreateEvent(nil, "team_kick")
  self.team_kick_event = SandboxLua.eventDispatcher:SubscribeEvent(nil, "team_kick", function(context)
    local data = context:GetParamData()
    if data and data.member and tonumber(data.member) == AccountManager:getUin() and GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist") then
      GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist"):ChangeTab(1)
    end
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "teamup_guide_complete")
  self.team_guide_complete_event = SandboxLua.eventDispatcher:SubscribeEvent(nil, "teamup_guide_complete", function(context)
    local data = context:GetParamData()
    local GuideService = GetInst("TeamupGuideService")
    if GuideService and data and data.step then
      if data.step == GuideService.def_Step.Step_ArchiveSelect then
        if GuideService:TryGuide(GuideService.def_Step.Step_CallMember) then
          self.view:ShowGuide_Effect(GuideService.def_Step.Step_CallMember, true)
          self.view.widgets.btn_GuideStep5:setVisible(true)
          local worldPos = self.view.widgets.btn_CallPartner:localToGlobal({0, 0})
          local newpos = {
            x = worldPos.x,
            y = worldPos.y + self.view.widgets.btn_CallPartner:getHeight()
          }
          self.view.widgets.btncall_Root:setPosition(newpos.x, newpos.y)
        end
      elseif data.step == GuideService.def_Step.Step_CallMember and GuideService:TryGuide(GuideService.def_Step.Step_Minimize) then
        self.view:ShowGuide_Effect(GuideService.def_Step.Step_Minimize, true)
        self.view.widgets.btn_GuideStep6:setVisible(true)
        local worldPos = self.view.widgets.btn_min:localToGlobal({0, 0})
        local newpos = {
          x = worldPos.x,
          y = worldPos.y
        }
        self.view.widgets.btnmin_Root:setPosition(newpos.x, newpos.y)
      end
    end
  end)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  self.initPlayerInfoCardFuncClickEvent = infoCardMgr:CreateSandboxEvent(infoCardMgr.def_coreEvt.FuncBtn_Click, self:GetCurPlayerCardLifeTag())
  self.initPlayerInfoCardFuncClickCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, self.initPlayerInfoCardFuncClickEvent, function(context)
    local paramData = context:GetParamData() or {}
    if self.view and not tolua.isnull(self.view.root) and self.view.root:isVisible() and paramData.uin and paramData.btnType == infoCardMgr.def_funcBtn.PlayerCenter then
      self:GotoPlayerCenter(paramData.uin)
    end
  end)
end

function TeamupMainCtrl:RemoveEvent()
  if self.team_kick_event then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "team_kick", self.team_kick_event)
    self.team_kick_event = nil
  end
  if self.team_guide_complete_event then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "teamup_guide_complete", self.team_guide_complete_event)
    self.team_guide_complete_event = nil
  end
  if self.initPlayerInfoCardFuncClickCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, self.initPlayerInfoCardFuncClickEvent, self.initPlayerInfoCardFuncClickCall)
  end
  local curPlayerCardLifeTag = self:GetCurPlayerCardLifeTag()
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  infoCardMgr:DestroySandboxEvent(infoCardMgr.def_coreEvt.FuncBtn_Click, curPlayerCardLifeTag)
end

function TeamupMainCtrl:registerScheduler()
  self.schedHandler = GetInst("MiniUIScheduler"):regGloabel(function()
    self.view:ShowCallParnerTime()
    self:ShowAllChatBubble()
    self:UpdateMsgDisplayFrame()
  end, 1, -1, nil, false)
end

function TeamupMainCtrl:unRegisterScheduler()
  if self.schedHandler then
    GetInst("MiniUIScheduler"):unreg(self.schedHandler)
    self.schedHandler = nil
  end
end

function TeamupMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegEvent()
end

function TeamupMainCtrl:DeCodedata(str)
  local ret, senddata = pcall(JSON.decode, JSON, str)
  local result
  if ret then
    result = senddata
  end
  return result
end

function TeamupMainCtrl:RegEvent()
  self.TeamVocieEventHand = SandboxLua.eventDispatcher:SubscribeEvent(nil, "TeamVocieEvent", function(context)
    local paramData = context:GetParamData()
    local strdata = paramData.data
    self:DealTeamVocieEvent(strdata)
  end)
end

function TeamupMainCtrl:DealTeamVocieEvent(strdata)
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

function TeamupMainCtrl:UnRegEvent()
  if self.TeamVocieEventHand then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "TeamVocieEvent", self.TeamVocieEventHand)
  end
end

function TeamupMainCtrl:Refresh()
  self.super:Refresh()
  if GetInst("TeamupService"):GetTeamUpMainViewOnShowMin() then
    GetInst("TeamupService"):SetTeamUpMainViewOnShowMin(false)
    self:Btn_minClick()
    return
  end
  HideMiniLobby()
  HideLobby()
  CloseRoomFrame()
  getglobal("HomeChestFrame"):Hide()
  getglobal("MiniWorksFrame"):Hide()
  getglobal("PlayerExhibitionCenter"):Hide()
  getglobal("FriendFrame"):Hide()
  if getglobal("Shop"):IsShown() then
    GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
  end
  getglobal("FriendFrame"):Hide()
  getglobal("MapRoom"):Hide()
  if MiniUI_MessageCneter then
    MiniUI_MessageCneter.CloseUI()
  end
  getglobal("ActivityMainFrame"):Hide()
  getglobal("OfficialRewardCenter"):Hide()
  self.view:Refresh()
  GetInst("PlayerInfoCardMgr"):CloseUI()
  self:OpenFriendListFrame()
  self:UpdatePlayerMode(true)
  threadpool:notify("teamup.checkMinBtn")
  local teamReport = {
    TEAM_MATCH_TOP = {"QuitTeam", "Minimize"},
    TEAM_MATCH_CONTAINER = {
      "-",
      "InputBox",
      "MemberRecall",
      "MapSelection",
      "MapRecommendation",
      "ReadyButton",
      "GameStart",
      "ListUnfold"
    }
  }
  for cName, card in pairs(teamReport) do
    for _, comp in ipairs(card) do
      standReportEvent("1005", cName, comp, "view")
    end
  end
  local isPublicParam = 2
  if GetInst("TeamupService"):getIsPublicTeam() then
    isPublicParam = 1
  end
  local standby5 = 2
  if RoomInteractiveData:IsSocialHallRoom() then
    standby5 = 1
  end
  standReportEvent("1005", "TEAM_MATCH_TOP", "-", "view", {
    standby1 = isPublicParam,
    standby2 = tostring(GetInst("TeamupService"):GetTeamID()),
    standby3 = GetInst("TeamVocieManage"):GetCurrentTeamHavePurviewID(),
    standby4 = GetInst("TeamupService"):GetLeaderUin(),
    standby5 = standby5
  })
  self:DoReportSettingBtnView()
  self:updateLastMessage(true)
  ReportTraceidMgr:pushTraceid("team")
  GetInst("TeamupService"):starTeamPing()
  self:ShowGuideFrame()
  GetInst("TeamupPreSetService"):closeTeamupPreSet()
  GetInst("MiniUIManager"):CloseUI("CreateTeamUiAutoGen")
  self:registerScheduler()
  self.view:setMiscbtnType(0)
  local data = {}
  data.msicBan = GetInst("TeamVocieManage").msicBan
  data.micswitch = GetIWorldConfig():getGameData("micswitch")
  data.speakerswitch = GetIWorldConfig():getGameData("speakerswitch")
  data.isinTeamVocie = GetInst("TeamVocieManage"):isInTeamVocieRoom()
  self:TeamVocieJoinRoom(data)
  if self.TeamupMainOldLevel then
    self:SetTeamupMainLevel(self.TeamupMainOldLevel)
  end
end

function TeamupMainCtrl:ShowGuideFrame()
  local GuideService = GetInst("TeamupGuideService")
  if GuideService and GuideService:TryGuide(GuideService.def_Step.Step_Start) then
    self.view.widgets.btn_GuideStep1:setVisible(true)
  end
end

function TeamupMainCtrl:OpenFriendListFrame()
  threadpool:work(function()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/Teamup"
    })
    GetInst("MiniUIManager"):OpenUI("TeamupFriendlist", "miniui/miniworld/Teamup", "TeamupFriendlistAutoGen")
  end)
end

function TeamupMainCtrl:Reset()
  self.super:Reset()
  self:RemoveEvent()
  self:unRegisterScheduler()
  self:UnRegEvent()
  GetInst("MiniUIManager"):CloseUI("TeamupArchiveSelectorAutoGen")
  GetInst("MiniUIManager"):CloseUI("TeamupChatAutoGen")
  GetInst("MiniUIManager"):CloseUI("TeamupFriendlistAutoGen")
  GetInst("TeamupService"):ClearAddTeamUin()
  ReportTraceidMgr:popTraceid("team")
  self.view:HideChatBubble()
  RunTeamupFun()
end

function TeamupMainCtrl:FGUIHandleEvent(eventName)
end

function TeamupMainCtrl:GetCurPlayerCardLifeTag()
  return "TeamupMainCtrl"
end

function TeamupMainCtrl:GotoPlayerCenter(uin)
  GetInst("PlayerInfoCardMgr"):CloseUI()
  local uiCtrl = GetInst("UIManager"):GetCtrl("Shop")
  if uiCtrl then
    uiCtrl:Reset()
    uiCtrl:CloseBtnClicked()
  end
  if getglobal("PlayerExhibitionCenter"):IsShown() then
    PlayerExhibitionCenterClose_OnClick()
  end
  self.TeamupMainOldLevel = self.view.root:GetFrameLevel()
  self:SetTeamupMainLevel(1000)
  OpenNewPlayerCenter(uin)
  PEC_SetCloseCallBack(function()
    if GetInst("MiniUIManager"):IsShown("TeamupMain") then
      self:SetTeamupMainLevel(self.TeamupMainOldLevel)
      self:UpdatePlayerMode(true)
      self.TeamupMainOldLevel = nil
    end
  end)
end

function TeamupMainCtrl:SetTeamupMainLevel(level)
  self.view.root:SetFrameLevel(level)
  local chatctrl = GetInst("MiniUIManager"):GetCtrl("TeamupChat")
  if chatctrl then
    chatctrl.view.root:SetFrameLevel(level + 2)
  end
  local friendlistctrl = GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist")
  if friendlistctrl then
    friendlistctrl.view.root:SetFrameLevel(level + 2)
  end
end

function TeamupMainCtrl:IsRootEnable()
  return not tolua.isnull(self.view.root)
end

function TeamupMainCtrl:teamupZoneGetPlayer2Model(members)
  self.view:BindModelMember(members)
  for k, member in pairs(members) do
    local uin = member.uin
    local state = member.state
    if uin == AccountManager:getUin() then
      GetInst("TeamupService"):GetProfileByUin(uin, function(uin, playerInfo)
        if not self:IsRootEnable() or not self.view:CheckModelBindMember(k, uin) then
          return
        end
        if playerInfo and playerInfo.RoleInfo then
          local skinModel = AccountManager:getRoleSkinModel()
          local model = AccountManager:getRoleModel()
          local seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
          local playerDesc = {
            index = k,
            uin = uin,
            name = playerInfo.RoleInfo.NickName,
            gender = playerInfo.gender,
            token = "",
            state = state
          }
          local formatStr = "s_%d_%s"
          if seatInfo then
            playerDesc.kind = 3
            if "table" == type(seatInfo) then
              playerDesc.token = string.format(formatStr, playerDesc.kind, table_tostring(seatInfo))
              if not self.view:CheckModelBindToken(k, playerDesc.token) then
                playerDesc.actor = UIActorBodyManager:getAvatarBodyWithoutCache(0)
              end
            else
              playerDesc.actor = UIActorBodyManager:getAvatarBodyWithoutCache(0)
            end
            if playerDesc.actor then
              playerDesc.seatInfo = seatInfo
            end
          elseif 0 < skinModel then
            playerDesc.kind = 2
            playerDesc.token = string.format(formatStr, playerDesc.kind, tostring(skinModel))
            if not self.view:CheckModelBindToken(k, playerDesc.token) then
              playerDesc.actor = UIActorBodyManager:getSkinBodyWithoutCache(skinModel)
            end
          else
            playerDesc.kind = 1
            playerDesc.token = string.format(formatStr, playerDesc.kind, tostring(model))
            if not self.view:CheckModelBindToken(k, playerDesc.token) then
              playerDesc.actor = UIActorBodyManager:getRoleBodyWithoutCache(model - 1)
            end
          end
          self.view:ShowMode(playerDesc)
        end
      end)
    else
      GetInst("TeamupService"):GetProfileByUin(uin, function(uin, playerInfo)
        if not self:IsRootEnable() or not self.view:CheckModelBindMember(k, uin) then
          return
        end
        if playerInfo and playerInfo.RoleInfo then
          local playerDesc = {
            index = k,
            uin = uin,
            name = playerInfo.RoleInfo.NickName,
            gender = playerInfo.gender,
            token = "",
            state = state
          }
          local formatStr = "%d_%s"
          local roleInfo = playerInfo.RoleInfo
          local code, seatInfo = AccountManager:avatar_other_seat_info(uin, 0)
          if not self:IsRootEnable() or not self.view:CheckModelBindMember(k, uin) then
            return
          end
          if roleInfo.SkinID and 0 < roleInfo.SkinID then
            playerDesc.kind = 2
            playerDesc.token = string.format(formatStr, playerDesc.kind, tostring(roleInfo.SkinID))
            if not self.view:CheckModelBindToken(k, playerDesc.token) then
              playerDesc.actor = UIActorBodyManager:getSkinBodyWithoutCache(roleInfo.SkinID)
            end
          elseif code == ErrorCode.OK and seatInfo then
            playerDesc.kind = 3
            playerDesc.token = ""
            if "table" == type(seatInfo) then
              playerDesc.token = string.format(formatStr, playerDesc.kind, table_tostring(seatInfo))
              if not self.view:CheckModelBindToken(k, playerDesc.token) then
                playerDesc.actor = UIActorBodyManager:getAvatarBodyWithoutCache(0)
              end
            else
              playerDesc.actor = UIActorBodyManager:getAvatarBodyWithoutCache(0)
            end
            if playerDesc.actor then
              playerDesc.seatInfo = seatInfo
              if info and info.scale then
                playerDesc.actor:setScale(info.scale)
              end
            end
          else
            local model = 2
            if roleInfo and roleInfo.Model then
              model = roleInfo.Model
            end
            playerDesc.kind = 1
            playerDesc.token = string.format(formatStr, playerDesc.kind, tostring(model))
            if not self.view:CheckModelBindToken(k, playerDesc.token) then
              playerDesc.actor = UIActorBodyManager:getRoleBodyWithoutCache(model - 1)
            end
          end
          self.view:ShowMode(playerDesc)
        end
      end)
    end
    if not self.alreadyReport[member.uin] then
      self.alreadyReport[member.uin] = true
      standReportEvent("1005", "AVATAR_INTERACTION", "-", "view")
      standReportEvent("1005", "AVATAR_INTERACTION", "AvatarPit", "view", {
        standby1 = member.uin,
        slot = k
      })
    end
  end
end

function TeamupMainCtrl:UpdatePlayerMode(refreshCall)
  local service = GetInst("TeamupService")
  if refreshCall then
    self:DetachAllActorBody()
    self.view:Refresh()
    self.view:HideModelTitleName()
  end
  local data = service:GetTeamupData()
  local iamLeader = false
  if data and data.members and #data.members > 0 then
    local myuin = AccountManager:getUin()
    local bfind = false
    for k, v in ipairs(data.members) do
      if v.uin == myuin then
        bfind = true
        if v.role == 1 then
          iamLeader = true
        end
        break
      end
    end
    if not bfind then
      MessageBox(4, GetS(26066), function(btn)
        if btn == "center" then
          GetInst("MiniUIManager"):CloseUI("TeamupMainAutoGen")
        end
      end)
      return
    end
    local temp = self:SortTeamupData()
    self:teamupZoneGetPlayer2Model(temp.members)
    local friendlistCtrl = GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist")
    if friendlistCtrl then
      if #data.members > 1 and service:IsMapReady() then
        friendlistCtrl:SetGameStartBtnState(true)
      else
        friendlistCtrl:SetGameStartBtnState(false)
      end
    end
  else
    MessageBox(4, GetS(26066), function(btn)
      if btn == "center" then
        GetInst("MiniUIManager"):CloseUI("TeamupMainAutoGen")
      end
    end)
    return
  end
  self.view:UpdateReportEntry(not iamLeader)
  local showSettingEntry = self:CheckIsShowSettingEntry()
  self.view:UpdateSettingEntry(showSettingEntry)
  if GetInst("MiniUIManager"):IsShown("TeamupMin") and GetInst("MiniUIManager"):GetCtrl("TeamupMin") then
    GetInst("MiniUIManager"):GetCtrl("TeamupMin"):UpdateMessageNum()
  end
  local data = {}
  data.uin = AccountManager:getUin()
  data.msicBan = GetInst("TeamVocieManage").msicBan
  data.micswitch = GetIWorldConfig():getGameData("micswitch")
  data.speakerswitch = GetIWorldConfig():getGameData("speakerswitch")
  data.Status = data.micswitch == GetInst("TeamVocieManage").define.open
  data.isinTeamVocie = GetInst("TeamVocieManage"):isInTeamVocieRoom()
  self:TeamVoiceMiscChange(data)
end

function TeamupMainCtrl:CheckIsShowSettingEntry(ignoreCheckLeader)
  local service = GetInst("TeamupService")
  local iamLeader = service:IsLeader(AccountManager:getUin())
  local isFaceTeamup = service:IsFaceTeamup()
  return (ignoreCheckLeader or iamLeader) and not isFaceTeamup
end

function TeamupMainCtrl:DoReportSettingBtnView(ignoreCheckLeader)
  if self:CheckIsShowSettingEntry(ignoreCheckLeader) then
    standReportEvent("1005", "TEAM_MATCH_TOP", "TeamSettings", "view")
  end
end

function TeamupMainCtrl:DoAfterBecomeLeader()
  self:DoReportSettingBtnView(true)
end

function TeamupMainCtrl:DetachAllActorBody()
  for index = 1, self.define.playerMax do
    self.view:DetachActorBody(index)
  end
end

function TeamupMainCtrl:GetLockInfo()
  local errcode = 0
  local info
  if AccountManager.role_lock_info then
    if t_exhibition:isLookSelf() then
      info = AccountManager:role_lock_info()
    else
      errcode, info = AccountManager:other_role_lock_info(t_exhibition.uin)
    end
  end
  return errcode, info
end

function TeamupMainCtrl:SortTeamupData()
  local data = GetInst("TeamupService"):GetTeamupData()
  if data and data.members and #data.members > 0 then
    table.sort(data.members, function(a, b)
      return a.ts < b.ts
    end)
    
    local function returnLeader()
      for i, v in ipairs(data.members) do
        if v.role == 1 then
          return i
        end
      end
    end
    
    local function GetMyUinIndex()
      for k, v in pairs(data.members) do
        if v.uin == AccountManager:getUin() then
          return k
        end
      end
    end
    
    local tempTb = {}
    if #data.members == 1 then
      local temp = table.remove(data.members, 1)
      tempTb[3] = temp
    elseif #data.members == 2 then
      local leaderindex = returnLeader()
      local temp = table.remove(data.members, leaderindex)
      tempTb[3] = temp
      temp = table.remove(data.members, 1)
      tempTb[4] = temp
    elseif #data.members == 3 then
      local leaderindex = returnLeader()
      local temp = table.remove(data.members, leaderindex)
      tempTb[3] = temp
      local myIndex = GetMyUinIndex()
      if leaderindex == myIndex then
        temp = table.remove(data.members, 1)
      else
        temp = table.remove(data.members, myIndex)
      end
      tempTb[4] = temp
      temp = table.remove(data.members, 1)
      tempTb[2] = temp
    elseif #data.members == 4 then
      local leaderindex = returnLeader()
      local temp = table.remove(data.members, leaderindex)
      tempTb[3] = temp
      local myIndex = GetMyUinIndex()
      if leaderindex == myIndex then
        temp = table.remove(data.members, 1)
      else
        temp = table.remove(data.members, myIndex)
      end
      tempTb[4] = temp
      temp = table.remove(data.members, 1)
      tempTb[2] = temp
      temp = table.remove(data.members, 1)
      tempTb[5] = temp
    elseif #data.members == 5 then
      local leaderindex = returnLeader()
      local temp = table.remove(data.members, leaderindex)
      tempTb[3] = temp
      local myIndex = GetMyUinIndex()
      if leaderindex == myIndex then
        temp = table.remove(data.members, 1)
      else
        temp = table.remove(data.members, myIndex)
      end
      tempTb[4] = temp
      temp = table.remove(data.members, 1)
      tempTb[2] = temp
      temp = table.remove(data.members, 1)
      tempTb[5] = temp
      temp = table.remove(data.members, 1)
      tempTb[1] = temp
    elseif #data.members == self.define.playerMax then
      local leaderindex = returnLeader()
      local temp = table.remove(data.members, leaderindex)
      tempTb[3] = temp
      local myIndex = GetMyUinIndex()
      if leaderindex == myIndex then
        temp = table.remove(data.members, 1)
      else
        temp = table.remove(data.members, myIndex)
      end
      tempTb[4] = temp
      temp = table.remove(data.members, 1)
      tempTb[2] = temp
      temp = table.remove(data.members, 1)
      tempTb[5] = temp
      temp = table.remove(data.members, 1)
      tempTb[1] = temp
      temp = table.remove(data.members, 1)
      tempTb[6] = temp
    end
    data.members = tempTb
  end
  return data
end

function TeamupMainCtrl:Btn_closeClick(obj, context)
  standReportEvent("1005", "TEAM_MATCH_TOP", "QuitTeam", "click", {
    standby1 = tostring(GetInst("TeamupService"):GetTeamID())
  })
  
  local function okFun()
    threadpool:work(function()
      local teamServer = GetInst("TeamupService")
      if teamServer then
        teamServer:reqTeamQuit(function(bOk)
          if bOk then
            ReportTraceidMgr:popTraceid("team")
            if GetInst("MiniUIManager"):IsShown("TeamupMain") then
              if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
                GetInst("TeamupService"):ClearAllActorBody()
                self:DetachAllActorBody()
              end
              GetInst("MiniUIManager"):CloseUI("TeamupMainAutoGen")
              GetInst("TeamupPreSetService"):openTeamupPreSet()
            end
          end
        end)
      end
    end)
  end
  
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):OpenUI("TeamupMsgBox", "miniui/miniworld/Teamup", "TeamupMsgBoxAutoGen", {okFun = okFun})
end

function TeamupMainCtrl:Btn_minClick(obj, context)
  standReportEvent("1005", "TEAM_MATCH_TOP", "Minimize", "click")
  GetInst("TeamupGuideService"):TryCompleteStep(GetInst("TeamupGuideService").def_Step.Step_Minimize, self.view.widgets.btn_GuideStep6)
  self.view:ShowGuide_Effect(GetInst("TeamupGuideService").def_Step.Step_Minimize, false)
  if not ClientCurGame or not ClientCurGame:isInGame() then
    if IsRoomFrameShown() then
      CloseRoomFrame()
    end
    ShowMiniLobby()
    if HideLobby then
      HideLobby()
    end
  end
  threadpool:work(function()
    local teamServer = GetInst("TeamupService")
    if teamServer:IsLeader(AccountManager:getUin()) or teamServer:IsReady(AccountManager:getUin()) == false then
      GetInst("MiniUIManager"):CloseUI("TeamupMainAutoGen")
      threadpool:wait(gen_gid(), 0.1, {
        tick = function()
          threadpool:notify("teamup.checkMinBtn")
        end
      })
    else
      ShowGameTips(GetS(26044))
    end
  end)
end

function TeamupMainCtrl:Btn_settingClick(obj, context)
  standReportEvent("1005", "TEAM_MATCH_TOP", "TeamSettings", "click")
  GetInst("TeamupInterface"):OpenTeamupSettingPanel()
end

function TeamupMainCtrl:Btn_rewardClick(obj, context)
  standReportEvent("1005", "TEAM_MATCH_TOP", "TeamActivity", "click")
  if GetInst("TeamupTaskRewardService") then
    GetInst("TeamupTaskRewardService"):OpenRewardPanel(2)
  end
  self.view:setFaceRewardBubble(false)
end

function TeamupMainCtrl:Btn_moreClick(obj, context)
  local visible = self.view:IsReportPanelVisible()
  self.view:VisibleReportPanel(not visible)
end

function TeamupMainCtrl:ReportFrameBtn_ReportClick(obj, context)
  local data = GetInst("TeamupService"):GetTeamupData()
  if data and data.members and next(data.members) ~= nil then
    local leaderUin = 0
    for i, v in ipairs(data.members) do
      if v.role == 1 then
        leaderUin = v.uin
        break
      end
    end
    local tid = GetInst("ReportManager"):GetTidTypeTbl().teamup_name
    GetInst("ReportManager"):OpenReportView({
      tid = tid,
      op_uin = leaderUin,
      team_name = data.team_name,
      team_id = data.id
    })
  end
  self.view:VisibleReportPanel(false)
end

function TeamupMainCtrl:ShowPlayerCard(index, uin)
  local obj = self.view.root:getChildByPath("usermode" .. index .. ".lbl_TouchBox")
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  infoCardMgr:ShowByParamFguiObj({
    lifeTag = self:GetCurPlayerCardLifeTag(),
    uin = uin,
    showMode = infoCardMgr.def_mode.Whole,
    funcBtns = {
      {
        type = infoCardMgr.def_funcBtn.PlayerCenter,
        hock = true
      },
      {
        type = infoCardMgr.def_funcBtn.AddFriend,
        hock = false
      },
      {
        type = infoCardMgr.def_funcBtn.PrivateChat,
        hock = false
      },
      {
        type = infoCardMgr.def_funcBtn.TeamTransLeader,
        hock = false
      },
      {
        type = infoCardMgr.def_funcBtn.TeamKickMember,
        hock = false
      }
    },
    showRoleLabel = true,
    fromPage = infoCardMgr.def_fromPage.TeamMainAvator
  }, obj, infoCardMgr.def_direction.right, {x = 0, y = 0})
end

function TeamupMainCtrl:Usermode_rotateviewClick(obj, context, index)
  local modeview = self.view:GetModelView(index)
  local actor = modeview:getActorBody()
  if actor == nil then
    return
  end
  GetInst("PlayerInfoCardMgr"):CloseUI()
  local data = self:SortTeamupData()
  if data and data.members and next(data.members) ~= nil then
    data = data.members[index]
    if data and AccountManager:getUin() ~= tonumber(data.uin) then
      self:ShowPlayerCard(index, data.uin)
      standReportEvent("1005", "INTERACTIVE_POPUP", "-", "view")
      standReportEvent("1005", "INTERACTIVE_POPUP", "CaptainTransfer", "view")
      standReportEvent("1005", "INTERACTIVE_POPUP", "RemoveButton", "view")
      standReportEvent("1005", "INTERACTIVE_POPUP", "PersonalCenter", "view")
    end
  end
end

function TeamupMainCtrl:Btn_CallPartnerClick(obj, context)
  standReportEvent("1005", "TEAM_MATCH_CONTAINER", "MemberRecall", "click")
  GetInst("TeamupGuideService"):TryCompleteStep(GetInst("TeamupGuideService").def_Step.Step_CallMember, self.view.widgets.btn_GuideStep5)
  self.view:ShowGuide_Effect(GetInst("TeamupGuideService").def_Step.Step_CallMember, false)
  self.define.callParnerTime = os.time()
  threadpool:work(function()
    GetInst("TeamupService"):reqTeamRecall()
  end)
end

function TeamupMainCtrl:Btn_MicSwitchClick(obj, context)
  if GetClientInfo():isAndroid() then
    if MINIW__CheckHasPermission and MINIW__CheckHasPermission(DevicePermission_MicroPhone) then
      GetInst("TeamVocieManage"):TeamupMainBottomLeftMenuMicSwitchBtClick()
    else
      MessageBox(5, GetS(50125), function(btn)
        if btn == "left" and MINIW__OpenSystemSetting and GetClientInfo():isAndroid() then
          MINIW__OpenSystemSetting()
        end
      end)
      return
    end
  elseif GetClientInfo():isApple() then
    if SdkManager.CheckHasPermission and SdkManager:CheckHasPermission(DevicePermission_MicroPhone) then
      GetInst("TeamVocieManage"):TeamupMainBottomLeftMenuMicSwitchBtClick()
    else
      MessageBox(5, GetS(50125), function(btn)
        if btn == "left" and SdkManager.OpenSystemSetting and GetClientInfo():isApple() then
          SdkManager:OpenSystemSetting()
        end
      end)
      return
    end
  else
    GetInst("TeamVocieManage"):TeamupMainBottomLeftMenuMicSwitchBtClick()
  end
end

function TeamupMainCtrl:Btn_SpeakerSwitchClick(obj, context)
  GetInst("TeamVocieManage"):TeamupMainBottomLeftMenuSpeakerSwitchBtn()
end

function TeamupMainCtrl:Btn_ChatClick(obj, context)
  standReportEvent("1005", "TEAM_MATCH_CONTAINER", "InputBox", "click")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/Teamup",
    "miniui/miniworld/Chat",
    "miniui/miniworld/ChatBubble"
  })
  GetInst("MiniUIManager"):OpenUI("TeamupChat", "miniui/miniworld/Teamup", "TeamupChatAutoGen")
end

function TeamupMainCtrl:SetMessageList()
  self.messageList = {}
  local data = GetInst("TeamupService"):GetTeamupData()
  local msglist = GetInst("TeamupChatDataManager"):GetChatMessage(data.id) or {}
  local firstMsgIndex = math.max(#msglist - self.define.maxMsgDisplayItemNum + 1, 1)
  for i = 1, self.define.maxMsgDisplayItemNum do
    local msgIndex = firstMsgIndex + i - 1
    if msgIndex <= #msglist then
      local msgData = msglist[msgIndex]
      if msgData and not msgData.isSysMsg then
        table.insert(self.messageList, msgData)
      end
    end
  end
end

function TeamupMainCtrl:updateLastMessage(clickCall)
  self:SetMessageList()
  local needUpdate = false
  local count = #self.messageList or 0
  if 0 < count then
    needUpdate = true
  end
  if needUpdate and not clickCall then
    self.view:VisibleMsgDisplayFrame(0 < count)
    self.view.widgets.messagesList_chat:setNumItems(count)
    self.view.widgets.messagesList_chat:scrollToView(count - 1)
    self.msgDisplayFrameShowTime = os.time()
    local msgData = self.messageList[count]
    if msgData then
      local uin = msgData.uin
      local text = msgData.text
      local bubbleID = msgData.bubble
      if uin and text and bubbleID then
        self:ShowChatBubble(uin, text, bubbleID)
      end
    end
  end
end

function TeamupMainCtrl:MessagesList_chatItemRenderer(comp, idx, obj)
  local index = idx + 1
  obj = tolua.cast(obj, "miniui.GComponent")
  local text = obj:getChild("lbl_text")
  local msgData = self.messageList[index]
  local nickname = ""
  if msgData.uin == AccountManager:getUin() then
    nickname = AccountManager:getNickName()
  else
    nickname = GetInst("TeamupService"):GetNameFromUin(msgData.uin)
    nickname = nickname or msgData.uin
  end
  local isCaptain = msgData.uin == GetMiniCaptainUin()
  local showMsg = isCaptain and msgData.text or ReplaceFilterString(msgData.text) or ""
  local ret_str = string.format("%s:#cffffff%s", nickname, showMsg)
  local finalStr = TransferStrToEmoji(ret_str)
  text:setText(GenerateUBBStr(finalStr))
end

function TeamupMainCtrl:setTeamName(name)
  if self.view and self.view.setTeamName then
    self.view:setTeamName(name)
  end
end

function TeamupMainCtrl:GetTeamIndexByUin(uin)
  local data = self:SortTeamupData()
  if uin and data and data.members and next(data.members) ~= nil then
    for i, v in pairs(data.members) do
      if v.uin == uin then
        return i
      end
    end
  end
  return nil
end

function TeamupMainCtrl:ShowChatBubble(uin, text, bubbleID)
  local index = self:GetTeamIndexByUin(uin)
  if index then
    self.define.ChatBubbleFrame[index]:setVisible(true)
    self.define.AllChatBubbleShowTime[index] = os.time()
    local chatBubbleText = self.view:GetChatBubbleText(index)
    local chatBubbleBg = self.view:GetChatBubbleBkg(index)
    if not tolua.isnull(chatBubbleText) and not tolua.isnull(chatBubbleBg) then
      chatBubbleText:setText("")
      local len = Utf8StringLen(text)
      if len > self.define.nameLength then
        text = Utf8StringSub(text, self.define.nameLength) .. "..."
      end
      local finalStr = TransferStrToEmoji(text)
      chatBubbleText:setText(finalStr)
      chatBubbleText:setColor({
        r = 254,
        g = 126,
        b = 0
      })
      local textWidth = chatBubbleText:getTextSize().width
      if textWidth < 200 then
        chatBubbleText:setY(28)
      else
        chatBubbleText:setY(18)
      end
      GetInst("ChatBubbleMgr"):SetChatBubbleTextureByID(chatBubbleBg, bubbleID, chatBubbleText, text, {
        61,
        69,
        70
      })
    end
  end
end

function TeamupMainCtrl:ShowAllChatBubble()
  for i = 1, self.define.playerMax do
    if not tolua.isnull(self.define.ChatBubbleFrame[i]) and self.define.AllChatBubbleShowTime[i] and self.define.ChatBubbleFrame[i]:isVisible() and self.define.AllChatBubbleShowTime[i] ~= 0 and os.time() - self.define.AllChatBubbleShowTime[i] > self.define.timeTick then
      self.define.ChatBubbleFrame[i]:setVisible(false)
      self.define.AllChatBubbleShowTime[i] = 0
    end
  end
end

function TeamupMainCtrl:UpdateMsgDisplayFrame()
  if self.msgDisplayFrameShowTime > 0 and os.time() - self.msgDisplayFrameShowTime > self.define.timeTick then
    self.view:VisibleMsgDisplayFrame(false)
    self.msgDisplayFrameShowTime = 0
  end
end

function TeamupMainCtrl:UpdateTeamStatus(is_private)
  self.view:ShowTeamStatus(true, tostring(is_private) == "0")
end

local start_angle = 0
local start_pos = {x = 0, y = 0}

function TeamupMainCtrl:modelviewTouchBegin(obj, context, index)
  local viewUI = self.view:GetModelView(index)
  local actor = viewUI:getActorBody()
  if actor == nil then
    return
  end
  start_pos = context:getInput():getPosition()
  context:captureTouch()
  start_angle = viewUI:getRotateAngle(start_angle)
end

function TeamupMainCtrl:modelviewTouchMove(obj, context, index)
  local viewUI = self.view:GetModelView(index)
  local actor = viewUI:getActorBody()
  if actor == nil then
    return
  end
  local cur_pos = context:getInput():getPosition()
  local deltaX = cur_pos.x - start_pos.x
  local cur_angle = start_angle - deltaX
  viewUI:setRotateAngle(cur_angle)
end

function TeamupMainCtrl:GuideStepClick(obj, context)
  local key = obj:getCustomData()
  GetInst("TeamupGuideService"):GuideFrameOnClick(key, obj)
end

function TeamupMainCtrl:SetSpeekIconStatus(uin, status)
  local index = self:GetTeamIndexByUin(uin)
  if index then
    local stateindex = 0
    if status then
      stateindex = 1
    else
      stateindex = 0
    end
    self.view:setUserModelType(index, stateindex)
  end
end

function TeamupMainCtrl:SetSpeekStatus(uin, status)
  local index = self:GetTeamIndexByUin(uin)
  if index then
    local stateindex = 0
    if status then
      stateindex = 2
    else
      stateindex = 1
    end
    self.view:setUserModelType(index, stateindex)
  end
end

function TeamupMainCtrl:TeamVocieInitRoom(data)
end

function TeamupMainCtrl:TeamVocieJoinRoom(data)
  if data.isinTeamVocie then
    self.view:setSpeekType(1)
    self.view:setMiscbtnType(data.micswitch)
    self.view:setSpeekbtnType(data.speakerswitch)
    local typeid = GetInst("TeamVocieManage"):GetButtonTypeID(data.micswitch == GetInst("TeamVocieManage").define.open)
    standReportEvent("1005", "TEAM_MATCH_CONTAINER", "SpeakeButton", "view", {
      standby1 = tostring(typeid)
    })
    typeid = GetInst("TeamVocieManage"):GetButtonTypeID(data.speakerswitch == GetInst("TeamVocieManage").define.open)
    standReportEvent("1005", "TEAM_MATCH_CONTAINER", "MikeButton", "view", {
      standby1 = tostring(typeid)
    })
    local node = self.view.widgets.btn_MicSwitch
    GetInst("TeamVocieManage"):TeamVocieNewbieGuideCheckShow(node)
  else
    self.view:setSpeekType(0)
  end
  self:TeamVoiceMicCtrChange(data)
end

function TeamupMainCtrl:TeamVocieQuitRoom(data)
  self:TeamVocieJoinRoom(data)
end

function TeamupMainCtrl:TeamVoiceSpeakerChange(data)
  if data.isinTeamVocie then
    self.view:setTipIco(data.speakerswitch + 1, 2)
    self.view:setSpeekbtnType(data.speakerswitch)
  end
end

function TeamupMainCtrl:TeamVoiceMiscChange(data)
  if data.isinTeamVocie then
    if data.eventType then
      self.view:setTipIco(data.micswitch + 1, 1)
    end
    self.view:setMiscbtnType(data.micswitch)
    self:SetSpeekIconStatus(data.uin, data.Status)
  end
end

function TeamupMainCtrl:TeamVoiceOtherSpeakerChange(data)
end

function TeamupMainCtrl:TeamVoiceOtherVoiceChange(data)
  if data.isinTeamVocie then
    self:SetSpeekStatus(data.uin, data.Status)
  end
end

function TeamupMainCtrl:TeamVoiceMicCtrChange(data)
  if data.isinTeamVocie then
    if data.msicBan then
      self.view:setSpeekType(2)
    else
      self.view:setSpeekType(1)
    end
  end
end

function TeamupMainCtrl:TeamVoiceSpeakerCtrChange(data)
end

function TeamupMainCtrl:TeamVoiceListenOtherChange(data)
end

function TeamupMainCtrl:TeamVoiceOtherMiscChange(data)
  if data.isinTeamVocie then
    self:SetSpeekIconStatus(data.uin, data.Status)
  end
end

function TeamupMainCtrl:TeamVoiceMyMicLevelChange(data)
end
