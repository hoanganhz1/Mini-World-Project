local PlayerInfoCardCtrl = ClassEx("PlayerInfoCardCtrl", ClassList.UIBaseCtrl)

function PlayerInfoCardCtrl:Create(param)
  return ClassList.PlayerInfoCardCtrl.new(param)
end

function PlayerInfoCardCtrl:Init(param)
  self.super:Init(param)
  self.def_reqKeys = {
    headInfo = 0,
    gender = 1,
    nickName = 2,
    roleLabel = 3,
    recommendDesc = 4,
    roleLabelWait = -1
  }
  self.def_optionalKeys = {}
  self.def_optionalKeys[self.def_reqKeys.roleLabel] = true
  self.def_optionalKeys[self.def_reqKeys.recommendDesc] = true
  self.needReqKeys = {}
  self.rptCache = {}
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  self.funcBtnRptCfg = {
    [infoCardMgr.def_funcBtn.PlayerCenter] = {
      oID = "InformationCenter",
      eventTb = self.GetFuncBtnRptEventTb
    },
    [infoCardMgr.def_funcBtn.AddFriend] = {
      oID = "AddFriend",
      eventTb = self.GetFuncBtnRptEventTb
    },
    [infoCardMgr.def_funcBtn.PrivateChat] = {
      oID = "PrivateChat"
    },
    [infoCardMgr.def_funcBtn.SwitchTop] = {
      oID = self.GetFuncBtnRptOID
    },
    [infoCardMgr.def_funcBtn.Remark] = {oID = "Remark"},
    [infoCardMgr.def_funcBtn.TeamTransLeader] = {
      oID = "CaptainTransfer"
    },
    [infoCardMgr.def_funcBtn.TeamKickMember] = {oID = "KicOut"},
    [infoCardMgr.def_funcBtn.NearbyTrack] = {
      oID = self.GetFuncBtnRptOID,
      eventTb = self.GetFuncBtnRptEventTb
    },
    [infoCardMgr.def_funcBtn.FriendTrack] = {
      oID = self.GetFuncBtnRptOID,
      eventTb = self.GetFuncBtnRptEventTb
    },
    [infoCardMgr.def_funcBtn.SendGift] = {oID = "GiveGift"},
    [infoCardMgr.def_funcBtn.TeamInvite] = {
      oID = "UserInpoTeam"
    },
    [infoCardMgr.def_funcBtn.Focus] = {oID = "Focus"}
  }
  self.exBtnRptCfg = {
    [infoCardMgr.def_exBtn.DelFriend] = {
      oID = "DeleteFriend"
    }
  }
end

function PlayerInfoCardCtrl:Start()
  self.super:Start()
  self:GetView():InitView()
end

function PlayerInfoCardCtrl:Refresh()
  self.super:Refresh()
  self:GetView():Refresh()
  self:GetModel():Refresh()
  if not self:InitData() then
    return
  end
  self:RegisterScheduler()
  GetInst("PlayerInfoCardMgr"):SetOldUIMaskVisible(true)
  self:GetModel():CheckInitBestPartnerInfo(function(BestPartner)
    self:GetView():setBestPartnerInfo(BestPartner)
  end)
end

function PlayerInfoCardCtrl:Reset()
  GetInst("PlayerInfoCardMgr"):SetOldUIMaskVisible(false)
  self:UnRegisterScheduler()
  self:GenToken()
  self.super:Reset()
end

function PlayerInfoCardCtrl:Remove()
  GetInst("PlayerInfoCardMgr"):SetOldUIMaskVisible(false)
  self.super:Reset()
end

function PlayerInfoCardCtrl:FGUIHandleEvent(eventName)
end

function PlayerInfoCardCtrl:RegisterScheduler()
  self:UnRegisterScheduler()
  self.schedHandler = GetInst("MiniUIScheduler"):regPrivate(self:GetView().root, function()
    self:Tick()
  end, 1, -1, 1, false)
end

function PlayerInfoCardCtrl:UnRegisterScheduler()
  if not self.schedHandler then
    return
  end
  GetInst("MiniUIScheduler"):unreg(self.schedHandler)
  self.schedHandler = nil
end

function PlayerInfoCardCtrl:GenToken()
  self.token = gen_gid()
end

function PlayerInfoCardCtrl:GetToken()
  return self.token
end

function PlayerInfoCardCtrl:GetView()
  return self.view
end

function PlayerInfoCardCtrl:GetModel()
  return self.model
end

function PlayerInfoCardCtrl:CleanNeedReqKeys()
  self.needReqKeys = {}
end

function PlayerInfoCardCtrl:AddNeedReqKey(key)
  if key then
    self.needReqKeys[key] = true
  end
end

function PlayerInfoCardCtrl:RemoveReqKeys(key)
  if key then
    self.needReqKeys[key] = nil
  end
end

function PlayerInfoCardCtrl:HasReqKey(key)
  return self.needReqKeys[key]
end

function PlayerInfoCardCtrl:CheckMustReqKeysClear()
  local optionalKeys = self.def_optionalKeys or {}
  for key, value in pairs(self.needReqKeys) do
    if value and not optionalKeys[key] then
      return false
    end
  end
  return true
end

function PlayerInfoCardCtrl:InitData()
  if not self:GetModel():CheckParam() then
    self:CloseSelf()
    return false
  end
  self:GenToken()
  local param = copy_table(self:GetModel():GetIncomingParam())
  self:GetModel():SetUin(param.uin)
  self:GetModel():SetShowMode(param.showMode)
  self:GetView():SetIsWholeMode(self:GetModel():IsWholeMode())
  self:StandReport("-", "view", {
    object_uin = param.uin,
    game_session_id = g_game_session_id,
    cid = tostring(G_GetFromMapid()),
    standby1 = IsMyFriend(param.uin)
  })
  local showedFuncBtnTypes = self:GetView():SetFuncBtns(self:GetModel():SetFuncBtns(param.funcBtns), self:GetUin())
  self:StandReportFuncBtns(showedFuncBtnTypes, "view")
  local showedExBtnTypes = self:GetView():SetExBtns(self:GetModel():SetExBtns(param.exBtns), self:GetUin())
  self:StandReportExBtns(showedExBtnTypes, "view")
  if self:GetModel():ShowRoleLabel() and self:GetModel():IsWholeMode() then
    self:AddNeedReqKey(self.def_reqKeys.roleLabel)
  end
  if self:GetModel():IsWholeMode() and if_show_gender and if_show_gender() then
    self:GetModel():SetGender(param.gender)
    if not self:GetModel():GetGender() then
      self:AddNeedReqKey(self.def_reqKeys.gender)
    end
  end
  if param.nickName then
    self:GetModel():SetNickName(param.nickName)
    self:GetView():SetNickName(self:GetModel():GetNickName(), self:GetUin())
  else
    self:AddNeedReqKey(self.def_reqKeys.nickName)
  end
  if param.headInfo and self:GetModel():IsWholeMode() then
    self:GetView():SetHead(param.headInfo, self:GetUin())
  elseif self:GetModel():IsWholeMode() then
    self:AddNeedReqKey(self.def_reqKeys.headInfo)
  end
  self:GetModel():SetDescType(nil)
  self:GetView():SetRoleDesc("")
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  if param.descInfo then
    self:GetModel():SetDescType(param.descInfo.type)
    if self:GetModel():GetDescType() == infoCardMgr.def_descType.Custom then
      self:GetView():SetRoleDesc(param.descInfo.content or "")
    elseif self:GetModel():GetDescType() == infoCardMgr.def_descType.FridOnlineStatus then
      self:GetView():SetRoleDesc(self:GetModel():GetFriendStateDesc())
    elseif self:GetModel():GetDescType() == infoCardMgr.def_descType.Recommend then
      self:GetView():SetRoleDesc("")
      self:AddNeedReqKey(self.def_reqKeys.recommendDesc)
    end
  end
  self:InitAchieve()
  self:InitBattlePass()
  self:ProcessNeedReqKeys()
  return true
end

function PlayerInfoCardCtrl:ProcessNeedReqKeys()
  local uin = self:GetUin()
  local cacheToken = self:GetToken()
  local gid = gen_gid()
  local waitTime = 3
  local iswaiting = false
  
  local function checkClearCb()
    if self:CheckMustReqKeysClear() and iswaiting then
      iswaiting = false
      threadpool:notify(gid, ErrorCode.OK)
    end
  end
  
  if self:HasReqKey(self.def_reqKeys.roleLabel) then
    self:AddNeedReqKey(self.def_reqKeys.roleLabelWait)
    local delayFuncId = threadpool:delay(0.2, function()
      if self:IsEnable(cacheToken) then
        self:RemoveReqKeys(self.def_reqKeys.roleLabelWait)
        checkClearCb()
      end
    end)
    self:GetModel():ReqRoleLabels(uin, function(labels)
      threadpool:kick(delayFuncId)
      if self:IsEnable(cacheToken) then
        self:GetModel():SetRoleLabels(labels)
        self:GetView():SetRoleLabels(self:GetModel():GetRoleLabels())
        self:StandReport("UserTag", "view")
        self:RemoveReqKeys(self.def_reqKeys.roleLabel)
        self:RemoveReqKeys(self.def_reqKeys.roleLabelWait)
        checkClearCb()
      end
    end)
  end
  if self:HasReqKey(self.def_reqKeys.recommendDesc) then
    self:GetModel():ReqRoleRoleDesc(uin, function(desc)
      if self:IsEnable(cacheToken) then
        self:GetView():SetRoleDesc(desc)
        self:RemoveReqKeys(self.def_reqKeys.recommendDesc)
        checkClearCb()
      end
    end)
  end
  self:GetModel():ReqRoleProfile(uin, function(tempCache)
    tempCache = tempCache or {}
    if self:IsEnable(cacheToken) then
      if self:HasReqKey(self.def_reqKeys.gender) then
        self:GetModel():SetGender(tempCache.gender)
        self:RemoveReqKeys(self.def_reqKeys.gender)
      end
      if self:HasReqKey(self.def_reqKeys.nickName) then
        if not tempCache.nickName then
          tempCache.nickName = "-"
        end
        self:GetModel():SetNickName(tempCache.nickName)
        self:RemoveReqKeys(self.def_reqKeys.nickName)
      end
      if self:HasReqKey(self.def_reqKeys.headInfo) then
        self:GetModel():SetHeadInfo(tempCache.headInfo)
        self:GetView():SetHead(self:GetModel():GetHeadInfo(), self:GetUin())
        self:RemoveReqKeys(self.def_reqKeys.headInfo)
      end
      self:GetView():SetExpert(tempCache.expert)
      self:GetView():SetNickName(self:GetModel():GetNickName(), self:GetUin(), self:GetModel():GetGender())
      checkClearCb()
      do return end
      self:ReqDataFailed(cacheToken)
    end
  end)
  threadpool:work(function()
    if not self:CheckMustReqKeysClear() and self:IsEnable(cacheToken) then
      iswaiting = true
      threadpool:wait(gid, waitTime)
    end
    if self:IsEnable(cacheToken) then
      if self:CheckMustReqKeysClear() then
        self:ShowCardContent(true, true)
        self:StandReport()
      else
        self:ReqDataFailed(cacheToken)
      end
    end
  end)
end

function PlayerInfoCardCtrl:ShowCardContent(visible, delay)
  self:GetView():ResetCardBaseObjPos(self:GetModel():GetPosCfg())
  self:GetView():ShowCardContent(visible, delay)
end

function PlayerInfoCardCtrl:InitAchieve()
  if self:GetModel():IsWholeMode() then
    local uin = self:GetUin()
    local cacheToken = self:GetToken()
    self:GetModel():ReqRoleRoleAchieve(uin, function(achieveData, retuin)
      if retuin == uin and self:IsEnable(cacheToken) then
        self:GetView():SetAchieve(achieveData)
      end
    end)
  end
end

function PlayerInfoCardCtrl:InitBattlePass()
  if self:GetModel():IsWholeMode() then
    local uin = self:GetUin()
    local cacheToken = self:GetToken()
    self:GetModel():ReqRoleBattlePass(uin, function(level, retuin)
      if retuin == uin and self:IsEnable(cacheToken) then
        self:GetModel():SetBattlePass(level)
        self:GetView():SetBattlePass(self:GetModel():GetBattlePass())
        self:StandReport("BPbadge", "view")
      end
    end)
  end
end

function PlayerInfoCardCtrl:CloseSelf()
  self:GenToken()
  GetInst("MiniUIManager"):CloseUI("PlayerInfoCardAutoGen")
  if GetInst("MiniUIManager"):GetCtrl("OnlineFriend") then
    GetInst("MiniUIManager"):GetCtrl("OnlineFriend"):RefreshFoldList()
  end
end

function PlayerInfoCardCtrl:CloseByNodeLifeTag(lifeTag, uin)
  if self:GetModel():MatchNodeLifeTag(lifeTag) then
    uin = uin or self:GetUin()
    if uin == self:GetUin() then
      self:CloseSelf()
    end
  end
end

function PlayerInfoCardCtrl:GetNodeLifeTag()
  return self:GetModel():GetNodeLifeTag()
end

function PlayerInfoCardCtrl:GetUin()
  return self:GetModel():GetUin()
end

function PlayerInfoCardCtrl:test()
end

function PlayerInfoCardCtrl:ReqDataFailed(token)
  if self:IsEnable(token) then
    ShowGameTipsWithoutFilter(GetS(3752))
    self:CloseSelf()
  end
end

function PlayerInfoCardCtrl:IsEnable(token)
  if token and token ~= self:GetToken() then
    return false
  end
  return not tolua.isnull(self:GetView().root)
end

function PlayerInfoCardCtrl:IsShown(token)
  if token and token ~= self:GetToken() then
    return false
  end
  return not tolua.isnull(self:GetView().root) and self:GetView().root:isVisible()
end

function PlayerInfoCardCtrl:IsCardNodeShown(token)
  return self:IsShown(token) and self:GetView():IsCardNodeShown()
end

function PlayerInfoCardCtrl:Tick()
  for index, funcBtnType in ipairs(self:GetModel():GetFuncBtns()) do
    self:GetView():CheckFuncBtnShowState(funcBtnType, self:GetUin())
  end
  self:GetView():SetNickName(self:GetModel():GetNickName(), self:GetUin())
end

function PlayerInfoCardCtrl:CheckFuncBtnHock(funcBtnType, dispatchClick, rptData)
  if self:GetModel():IsFuncBtnHock(funcBtnType) then
    if dispatchClick then
      self:DispatchFuncClickEvt(funcBtnType, rptData)
    end
    return true
  end
  return false
end

function PlayerInfoCardCtrl:DispatchFuncClickEvt(funcBtnType, rptData)
  if funcBtnType and self:GetModel():GetNodeLifeTag() then
    local context = MNSandbox.SandboxContext()
    context:SetData_Number("btnType", funcBtnType)
    context:SetData_Number("uin", self:GetUin())
    context:SetData_String("lifeTag", self:GetModel():GetNodeLifeTag())
    if "table" ~= type(rptData) then
      rptData = {}
    end
    context:SetData_String("rptDataStr", table_tostring(rptData))
    local userDataStr = self:GetModel():GetUserDataStr()
    if userDataStr then
      context:SetData_String("userDataStr", userDataStr)
    end
    local infoCardMgr = GetInst("PlayerInfoCardMgr")
    SandboxLua.eventDispatcher:Emit(nil, infoCardMgr:FormatSandboxEvent(infoCardMgr.def_coreEvt.FuncBtn_Click, self:GetModel():GetNodeLifeTag()), context)
  end
end

function PlayerInfoCardCtrl:RootOnClick(obj, context)
  self:CloseSelf()
end

function PlayerInfoCardCtrl:SizeGroupSizeChange(obj, context)
  self:GetView():ResetCardBaseObjPos(self:GetModel():GetPosCfg())
end

function PlayerInfoCardCtrl:wholeInfoCompBtnHead(obj, context)
end

function PlayerInfoCardCtrl:WholeInfoCompLabelListClickItem(obj, context)
end

function PlayerInfoCardCtrl:WholeInfoCompLabelListItemRenderer(comp, idx, obj)
end

function PlayerInfoCardCtrl:BattlePassIconLoaderOnClick(obj, context)
  self:StandReport("BPbadge", "click")
  local curHeadData = self:GetModel():GetHeadInfo()
  local headInfo = {
    frame = curHeadData.frame,
    model = curHeadData.model,
    skin = curHeadData.skinID,
    hasAvatar = curHeadData.hasAvatar
  }
  NewBattlepass_OpenMainPopup(self:GetModel():GetUin(), headInfo, self:GetModel():GetNickName(), function()
    self:CloseSelf()
  end)
end

function PlayerInfoCardCtrl:ExBtnDelFridClick(obj, context)
  self:StandReportExBtns(GetInst("PlayerInfoCardMgr").def_exBtn.DelFriend, "click")
  MyFriend_DeleteFriendByUin(self:GetUin())
  self:CloseSelf()
end

function PlayerInfoCardCtrl:ExBtnReportClick(obj, context)
  self:StandReportExBtns(GetInst("PlayerInfoCardMgr").def_exBtn.Report, "click")
  GetInst("ReportManager"):OpenReportView({
    tid = GetInst("ReportManager"):GetTidTypeTbl().player_center_only,
    op_uin = self:GetUin(),
    nickname = self:GetModel():GetRealNickName()
  })
  self:CloseSelf()
end

function PlayerInfoCardCtrl:FuncBtnPlayerCenterClick(obj, context)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local rptData = self:StandReportOneFuncBtn(infoCardMgr.def_funcBtn.PlayerCenter, "click")
  if self:CheckFuncBtnHock(infoCardMgr.def_funcBtn.PlayerCenter, true, rptData) then
    self:CloseSelf()
    return
  end
  OpenNewPlayerCenter(self:GetUin())
  self:CloseSelf()
end

function PlayerInfoCardCtrl:FuncBtnTrackClick(obj, context)
  local uin = self:GetUin()
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local rptData
  if self:GetModel():IsFriendTrackMode() then
    rptData = self:StandReportOneFuncBtn(infoCardMgr.def_funcBtn.FriendTrack, "click")
    if self:CheckFuncBtnHock(infoCardMgr.def_funcBtn.FriendTrack, true, rptData) then
      self:GetView():CheckFuncBtnShowState(infoCardMgr.def_funcBtn.FriendTrack, self:GetUin())
      return
    end
  else
    rptData = self:StandReportOneFuncBtn(infoCardMgr.def_funcBtn.NearbyTrack, "click")
    if self:CheckFuncBtnHock(infoCardMgr.def_funcBtn.NearbyTrack, true, rptData) then
      self:GetView():CheckFuncBtnShowState(infoCardMgr.def_funcBtn.NearbyTrack, self:GetUin())
      return
    end
  end
  local traceRpt = {bolReport = true}
  if rptData then
    traceRpt.sceneid = rptData.sID
    traceRpt.cardid = rptData.cID
    traceRpt.compid = rptData.oID
    InsertStandReportGameJoinParamArg({
      sceneid = rptData.sID,
      cardid = rptData.cID,
      compid = rptData.oID
    })
    GetInst("ReportGameDataManager"):NewGameJoinParam(rptData.sID, rptData.cID, rptData.oID)
  end
  local ingameExdata
  if IsMyFriend(uin) or self:GetModel():IsFriendTrackMode() then
    local _, _, temp = FriendTraceMgr:GetFridTrackState(uin)
    ingameExdata = temp
  else
    local _, _, temp = FriendTraceMgr:GetTrackStatebyInGameExData(uin, self:GetModel():GetFuncBtnData(infoCardMgr.def_funcBtn.NearbyTrack))
    ingameExdata = temp
  end
  if not ingameExdata then
    ShowGameTipsWithoutFilter(GetS(28979))
    return
  else
    local btnTraceState, _, tipsTxt = FriendMgr:CheckBtnTraceStateCondition(ingameExdata)
    if btnTraceState ~= FriendMgr.define.defineBtnTraceStateType.normal then
      ShowGameTipsWithoutFilter(tipsTxt)
      return
    end
  end
  if self:GetModel():IsFriendTrackMode() then
    threadpool:work(function()
      FriendTraceMgr:ReqTrace(uin, traceRpt)
      self:GetView():CheckFuncBtnShowState(infoCardMgr.def_funcBtn.FriendTrack, self:GetUin())
    end)
  else
    threadpool:work(function()
      if IsMyFriend(uin) then
        FriendTraceMgr:ReqTrace(uin, traceRpt)
      elseif FriendTraceMgr.CommReqTrace then
        FriendTraceMgr:CommReqTrace(uin, self:GetModel():GetFuncBtnData(infoCardMgr.def_funcBtn.NearbyTrack))
      end
      self:GetView():CheckFuncBtnShowState(infoCardMgr.def_funcBtn.NearbyTrack, self:GetUin())
    end)
  end
end

function PlayerInfoCardCtrl:FuncBtnSwitchTopClick(obj, context)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local rptData = self:StandReportOneFuncBtn(infoCardMgr.def_funcBtn.SwitchTop, "click")
  if self:CheckFuncBtnHock(infoCardMgr.def_funcBtn.SwitchTop, true, rptData) then
    self:CloseSelf()
    return
  end
  infoCardMgr:SwitchFriendStick(self:GetUin())
  self:CloseSelf()
end

function PlayerInfoCardCtrl:FuncBtnRemarkClick(obj, context)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local rptData = self:StandReportOneFuncBtn(infoCardMgr.def_funcBtn.Remark, "click")
  if self:CheckFuncBtnHock(infoCardMgr.def_funcBtn.Remark, true, rptData) then
    self:CloseSelf()
    return
  end
  local uin = self:GetUin()
  local nickName = self:GetModel():GetRealNickName()
  infoCardMgr:ShowModifyNoteFrame(uin, nickName)
end

function PlayerInfoCardCtrl:FuncBtnAddFriendClick(obj, context)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local rptData = self:StandReportOneFuncBtn(infoCardMgr.def_funcBtn.AddFriend, "click")
  if self:CheckFuncBtnHock(infoCardMgr.def_funcBtn.AddFriend, true, rptData) then
    return
  end
  local uin = self:GetUin()
  threadpool:work(function()
    local rptData = {
      sID = "59",
      cID = "USER_INFO_CARD_2",
      oID = "AddFriend",
      event = "friend_add",
      eventTb = {
        object_uin = uin,
        game_session_id = g_game_session_id,
        cid = tostring(G_GetFromMapid()),
        standby1 = IsMyFriend(uin) and 1 or 2
      }
    }
    addFriendLogic(uin, function()
    end, rptData)
  end)
end

function PlayerInfoCardCtrl:FuncBtnPrivateChatClick(obj, context)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local rptData = self:StandReportOneFuncBtn(infoCardMgr.def_funcBtn.PrivateChat, "click")
  if self:CheckFuncBtnHock(infoCardMgr.def_funcBtn.PrivateChat, true, rptData) then
    self:CloseSelf()
    return
  end
  local uin = self:GetUin()
  local fridData = GetFriendDataByUin(uin, false, true)
  if fridData and fridData.uin == uin then
    threadpool:work(function()
      FriendChat_OpenFrameByUin(5100, FriendMgr.ChatFrame_Tab_Friend, uin)
    end)
    self:CloseSelf()
  end
end

function PlayerInfoCardCtrl:FuncBtnTeamTransLeader(obj, context)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local rptData = self:StandReportOneFuncBtn(infoCardMgr.def_funcBtn.TeamTransLeader, "click")
  if self:CheckFuncBtnHock(infoCardMgr.def_funcBtn.TeamTransLeader, true, rptData) then
    self:CloseSelf()
    return
  end
  local teamService = GetInst("TeamupService")
  local myuin = AccountManager:getUin()
  local desuin = self:GetUin()
  if teamService and teamService:IsInTeam(myuin) and teamService:IsInTeam(desuin) then
    local isLeader = teamService:IsLeader(myuin)
    if isLeader then
      self:CloseSelf()
      GetInst("MessageBoxInterface"):dualBtnBox(GetS(26031, self:GetModel():GetNickName()), nil, nil, function(userData, btnType)
        if btnType == 1 then
          teamService:reqTeamTransferLeader(desuin)
        end
      end)
    end
  end
end

function PlayerInfoCardCtrl:FuncBtnTeamKickMember(obj, context)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local rptData = self:StandReportOneFuncBtn(infoCardMgr.def_funcBtn.TeamKickMember, "click")
  if self:CheckFuncBtnHock(infoCardMgr.def_funcBtn.TeamKickMember, true, rptData) then
    self:CloseSelf()
    return
  end
  local teamService = GetInst("TeamupService")
  local myuin = AccountManager:getUin()
  local desuin = self:GetUin()
  if teamService and teamService:IsInTeam(myuin) and teamService:IsInTeam(desuin) then
    local isLeader = teamService:IsLeader(myuin)
    if isLeader then
      self:CloseSelf()
      GetInst("MessageBoxInterface"):dualBtnBox(GetS(26032, self:GetModel():GetNickName()), nil, nil, function(userData, btnType)
        if btnType == 1 then
          teamService:reqTeamKick(desuin)
        end
      end)
    end
  end
end

function PlayerInfoCardCtrl:FuncBtnSendGift(obj, context)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local rptData = self:StandReportOneFuncBtn(infoCardMgr.def_funcBtn.SendGift, "click")
  if self:CheckFuncBtnHock(infoCardMgr.def_funcBtn.SendGift, true, rptData) then
    self:CloseSelf()
    return
  end
  self:CloseSelf()
  local uin = self:GetUin()
  local inst = GetInst("FriendGiftDataMgr")
  inst:OpenGiftUI(uin, 1, 5)
end

function PlayerInfoCardCtrl:FuncBtnTeamInvite(obj, context)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local rptData = self:StandReportOneFuncBtn(infoCardMgr.def_funcBtn.TeamInvite, "click")
  if self:CheckFuncBtnHock(infoCardMgr.def_funcBtn.TeamInvite, true, rptData) then
    self:CloseSelf()
    return
  end
  local desuin = self:GetUin()
  local bInvited = FriendMgr:IsMemberInvitedToTeam(desuin)
  if not bInvited then
    local teamupSer = GetInst("TeamupService")
    if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
      local members = teamupSer:GetTeamupData()
      local maxNumber = tonumber(teamupSer:GetTeamMemberMaxNum()) or 6
      if not members or maxNumber <= #members then
        ShowGameTips(GetS(26037))
        return
      end
      teamupSer:reqTeamInvite(desuin)
      FriendMgr:SetFriendInvitedUin(desuin)
    else
      GetInst("TeamupInterface"):CreateTeamAndInviteFriend(desuin, true)
    end
  end
end

function PlayerInfoCardCtrl:FuncBtnFocus(obj, context)
  local uin = self:GetUin()
  local bCanFollow = CanFollowPlayer(uin)
  if bCanFollow then
    ReqFollowPlayer(uin, true)
  elseif GetFlowingPlayerData(uin) then
    ReqFollowPlayer(uin, false)
  end
end

function PlayerInfoCardCtrl:GetCommonRptEventTb(withoutRoleLabel)
  local tb = {}
  tb.standby1 = self:GetUin()
  tb.standby2 = IsMyFriend(self:GetUin()) and 1 or 2
  tb.standby3 = self:GetModel():GetFromPage()
  if not withoutRoleLabel then
    tb.standby4, tb.standby5, tb.standby6 = self:GetRoleLabelRptValue()
  end
  return tb
end

function PlayerInfoCardCtrl:GetRoleLabelRptValue()
  local roleLabels = self:GetModel():GetRoleLabels()
  local typeTb = {}
  local idTb = {}
  local strTb = {}
  for index, lable in ipairs(roleLabels) do
    table.insert(typeTb, tostring(lable.label_type))
    table.insert(idTb, tostring(lable.label_id))
    table.insert(strTb, tostring(lable.label))
  end
  return table.concat(typeTb, ";"), table.concat(idTb, ";"), table.concat(strTb, ";")
end

function PlayerInfoCardCtrl:StandReportFuncBtns(funcBtnTypes, event, eventTb, sID, cID)
  if "table" ~= type(funcBtnTypes) then
    funcBtnTypes = {funcBtnTypes}
  end
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  for index, funcBtnType in ipairs(funcBtnTypes) do
    if funcBtnType ~= infoCardMgr.def_funcBtn.SendGift then
      self:StandReportOneFuncBtn(funcBtnType, event, eventTb, sID, cID)
    end
  end
end

function PlayerInfoCardCtrl:StandReportOneFuncBtn(funcBtnType, event, eventTb, sID, cID)
  local cfg = self.funcBtnRptCfg[funcBtnType]
  if "table" == type(cfg) then
    local oID = cfg.oID
    if "function" == type(oID) then
      oID = oID(self, funcBtnType)
    end
    local eventTb = cfg.eventTb
    if "function" == type(eventTb) then
      eventTb = eventTb(self, funcBtnType, event)
    end
    if oID then
      return self:StandReport(oID, event, eventTb, sID, cID) or {}
    end
  end
  return {}
end

function PlayerInfoCardCtrl:StandReportExBtns(exBtnTypes, event, eventTb, sID, cID)
  if "table" ~= type(exBtnTypes) then
    exBtnTypes = {exBtnTypes}
  end
  for index, exBtnType in ipairs(exBtnTypes) do
    local cfg = self.exBtnRptCfg[exBtnType]
    if "table" == type(cfg) then
      local oID = cfg.oID
      if "function" == type(oID) then
        oID = oID(self, exBtnType)
      end
      if oID then
        self:StandReport(oID, event, eventTb, sID, cID)
      end
    end
  end
end

function PlayerInfoCardCtrl:GetFuncBtnRptOID(funcBtnType)
  local uin = self:GetUin()
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  if funcBtnType == infoCardMgr.def_funcBtn.SwitchTop then
    if infoCardMgr:IsFriendSticked(uin) then
      return "StickCancel"
    else
      return "Stick"
    end
  elseif funcBtnType == infoCardMgr.def_funcBtn.FriendTrack or funcBtnType == infoCardMgr.def_funcBtn.NearbyTrack and IsMyFriend(uin) then
    local trackState, confirmStep = FriendTraceMgr:GetFridTrackState(uin)
    if trackState == FriendTraceMgr.define.trackType.Confirm and confirmStep ~= FriendTraceMgr.define.traceConfirmStep.Allow then
      return "FollowRequestButton"
    else
      return "Card"
    end
  elseif funcBtnType == infoCardMgr.def_funcBtn.NearbyTrack then
    local trackState, confirmStep = FriendTraceMgr:GetTrackStatebyInGameExData(uin, self:GetModel():GetFuncBtnData(funcBtnType))
    if trackState == FriendTraceMgr.define.trackType.Confirm and confirmStep ~= FriendTraceMgr.define.traceConfirmStep.Allow then
      return "FollowRequestButton"
    else
      return "Card"
    end
  end
  return nil
end

function PlayerInfoCardCtrl:GetFuncBtnRptEventTb(funcBtnType, event)
  local uin = self:GetUin()
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  if funcBtnType == infoCardMgr.def_funcBtn.FriendTrack or funcBtnType == infoCardMgr.def_funcBtn.NearbyTrack then
    local trackState, confirmStep, ingameExdata
    if IsMyFriend(uin) or funcBtnType == infoCardMgr.def_funcBtn.FriendTrack then
      trackState, confirmStep, ingameExdata = FriendTraceMgr:GetFridTrackState(uin)
    else
      trackState, confirmStep, ingameExdata = FriendTraceMgr:GetTrackStatebyInGameExData(uin, self:GetModel():GetFuncBtnData(funcBtnType))
    end
    local eventTb = self:GetCommonRptEventTb()
    eventTb.button_state = 1
    if trackState == FriendTraceMgr.define.trackType.Direct or trackState == FriendTraceMgr.define.trackType.Confirm then
      local btnTraceState = FriendMgr:CheckBtnTraceStateCondition(ingameExdata)
      if btnTraceState == FriendMgr.define.defineBtnTraceStateType.normal then
        eventTb.button_state = 0
      end
    end
    if self:GetFuncBtnRptOID(funcBtnType) == "FollowRequestButton" then
      if confirmStep == FriendTraceMgr.define.traceConfirmStep.Allow then
        eventTb.standby2 = nil
      elseif confirmStep == FriendTraceMgr.define.traceConfirmStep.Reject then
        eventTb.standby2 = 2
      elseif confirmStep == FriendTraceMgr.define.traceConfirmStep.Req then
        eventTb.standby2 = 1
      elseif confirmStep == FriendTraceMgr.define.traceConfirmStep.Allow then
        eventTb.standby2 = 0
      end
      eventTb.standby7 = ClientCurGame:isInGame() and 0 or 1
    else
      eventTb.standby2 = ClientCurGame:isInGame() and 0 or 1
    end
    return eventTb
  elseif funcBtnType == infoCardMgr.def_funcBtn.PlayerCenter or funcBtnType == infoCardMgr.def_funcBtn.AddFriend then
    local eventTb = {
      object_uin = uin,
      game_session_id = g_game_session_id,
      cid = tostring(G_GetFromMapid()),
      standby1 = IsMyFriend(uin) and 1 or 2
    }
    return eventTb
  end
  return nil
end

function PlayerInfoCardCtrl:StandReport(oID, event, eventTb, sID, cID)
  if not self:IsEnable() then
    return {}
  end
  local sID = sID or "59"
  local cID = cID or "USER_INFO_CARD_2"
  if not self:IsCardNodeShown() and oID then
    local cache = {
      data = {
        sID = sID,
        cID = cID,
        oID = oID,
        event = event,
        eventTb = eventTb
      },
      token = self:GetToken()
    }
    table.insert(self.rptCache, cache)
    if oID then
      local rpt = copy_table(cache.data)
      rpt.eventTb = rpt.eventTb or self:GetCommonRptEventTb()
      return rpt
    end
  else
    if #self.rptCache > 0 then
      local commonRptEventTb = self:GetCommonRptEventTb()
      for index, cache in ipairs(self.rptCache) do
        if self:GetToken() == cache.token and cache.data then
          local data = cache.data
          standReportEvent(data.sID, data.cID, data.oID, data.event, data.eventTb or commonRptEventTb)
        end
      end
      self.rptCache = {}
    end
    if oID then
      eventTb = eventTb or self:GetCommonRptEventTb()
      standReportEvent(sID, cID, oID, event, eventTb)
      local rpt = {
        sID = sID,
        cID = cID,
        oID = oID,
        event = event,
        eventTb = eventTb
      }
      return rpt
    end
  end
  return {}
end
