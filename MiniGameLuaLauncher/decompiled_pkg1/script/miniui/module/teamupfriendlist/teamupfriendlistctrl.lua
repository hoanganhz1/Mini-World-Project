local TeamupFriendlistCtrl = Class("TeamupFriendlistCtrl", ClassList.UIBaseCtrl)

function TeamupFriendlistCtrl:Create(param)
  return ClassList.TeamupFriendlistCtrl.new(param)
end

function TeamupFriendlistCtrl:Init(param)
  self.super:Init(param)
  self.define.tab = {friend = 1, lately = 2}
  self.m_updateCostTime = 0
  self.define.listview_controller = "nofriend"
  self.define.tab_controller = "tab"
  self.define.expand_controller = "btn_expand"
  self.define.ani_controller = "showframe"
  self.guide_btnInvite = nil
  self.guide_btnInvite_uin = nil
  self.define.effectlightcount = 3
  self:InitEvent()
end

function TeamupFriendlistCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.repull = true
  if not friendservice.myfriendsPulled then
    ReqMyFriendList(true)
  end
  self:UpdateInviteTimes()
end

function TeamupFriendlistCtrl:Refresh(isNoNeedCheckExpand)
  self.super:Refresh()
  pcall(function()
    self.model:OrganizData()
  end)
  local datas = self.model:GetData()
  local friendListRefreshed = false
  if self.repull then
    self.repull = false
    threadpool:work(function()
      self._lockRefresh = true
      for key, value in pairs(datas[self.define.tab.friend]) do
        GetFriendDataByUin(value.uin, true)
      end
      self._lockRefresh = false
      if tolua.isnull(self.view.root) then
        return
      end
      self:ChangeTab(self.model:GetType())
      friendListRefreshed = true
    end)
  end
  local friendInviteCountDownTime, friendInviteTimeStamp = FriendMgr:GetFriendInviteTickInfo()
  self.model:SetFriendInviteTickInfo(friendInviteCountDownTime, friendInviteTimeStamp)
  if not friendListRefreshed then
    self:ChangeTab(self.model:GetType(), true)
  end
  self.view:refreshTeamWidgets()
  if not isNoNeedCheckExpand then
    local teamService = GetInst("TeamupService")
    local teamMenberNum = teamService:GetTeamMemberMaxNum()
    self.model:SetExpand(not (teamService:GetMemberNum() >= tonumber(teamMenberNum)))
    self.view:SetExpand(self.model:GetExpand())
  end
end

function TeamupFriendlistCtrl:Reset()
  self.super:Reset()
  self.model.timestampDirty = false
  self.guide_btnInvite = nil
  self.guide_btnInvite_uin = nil
  self.repull = true
  self:RemoveEvent()
  self:UnRegScheduler()
end

function TeamupFriendlistCtrl:UpdateTeamupFriendList()
  if tolua.isnull(self.view.root) then
    return
  end
  if self.model:GetType() == self.define.tab.friend then
    self:ChangeTab(self.model:GetType())
  end
end

function TeamupFriendlistCtrl:InitEvent()
  self:RemoveEvent()
  self.friendlistexpand_event = nil
  self.friendlistcleantime_event = nil
  self.team_guide_complete_event = nil
  SandboxLua.eventDispatcher:CreateEvent(nil, "teamup.friendlistexpand")
  self.friendlistexpand_event = SandboxLua.eventDispatcher:SubscribeEvent(nil, "teamup.friendlistexpand", function(context)
    if tolua.isnull(self.view.root) then
      return
    end
    local data = context:GetParamData()
    if data and data.bopen then
      self.model:SetExpand(data.bopen)
      self.view:SetExpand(self.model:GetExpand())
    end
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "teamup.friendlistcleantime")
  self.friendlistcleantime_event = SandboxLua.eventDispatcher:SubscribeEvent(nil, "teamup.friendlistcleantime", function(context)
    if tolua.isnull(self.view.root) then
      return
    end
    local preCk = next(self.model:GetInviteCountDownTime())
    if preCk then
      self.model:ClearCountDown()
      FriendMgr:ClearFriendInvitedCountDown()
    end
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "teamup_guide_complete")
  self.team_guide_complete_event = SandboxLua.eventDispatcher:SubscribeEvent(nil, "teamup_guide_complete", function(context)
    if tolua.isnull(self.view.root) then
      return
    end
    local data = context:GetParamData()
    local GuideService = GetInst("TeamupGuideService")
    if GuideService and data and data.step then
      if data.step == GuideService.def_Step.Step_Start then
        if GuideService:TryGuide(GuideService.def_Step.Step_Invite) then
          if not self.model:GetExpand() then
            self.model:SetExpand(true)
            self.view:SetExpand(self.model:GetExpand())
          end
          self:ChangeTab(1)
        end
      elseif data.step == GuideService.def_Step.Step_Invite and GuideService:TryGuide(GuideService.def_Step.Step_ArchiveEnter) then
        self.view:ShowGuide_Effect(GuideService.def_Step.Step_ArchiveEnter, true)
        self.view.widgets.guideStep3:setVisible(true)
        local worldPos = self.view.widgets.mapshowBtn:localToGlobal({0, 0})
        local newpos = {
          x = worldPos.x + self.view.widgets.mapshowBtn:getWidth(),
          y = worldPos.y
        }
        self.view.widgets.MapRoot:setPosition(newpos.x, newpos.y)
      end
    end
  end)
end

function TeamupFriendlistCtrl:RemoveEvent()
  if self.friendlistexpand_event then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "teamup.friendlistexpand", self.friendlistexpand_event)
    self.friendlistexpand_event = nil
  end
  if self.friendlistcleantime_event then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "teamup.friendlistcleantime", self.friendlistcleantime_event)
    self.friendlistcleantime_event = nil
  end
  if self.team_guide_complete_event then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "teamup_guide_complete", self.team_guide_complete_event)
    self.team_guide_complete_event = nil
  end
end

function TeamupFriendlistCtrl:UpdateInviteTimes()
  self.schedHandler = GetInst("MiniUIScheduler"):regGloabel(function()
    self.model:UpdateCountDown()
  end, 1, -1, nil, false)
end

function TeamupFriendlistCtrl:UnRegScheduler()
  if self.schedHandler then
    GetInst("MiniUIScheduler"):unreg(self.schedHandler)
  end
end

function TeamupFriendlistCtrl:SetGameStartBtnState(val)
  self.view.widgets.btn_GameStart:setTouchable(val)
  self.view.widgets.btn_GameStart:setGrayed(not val)
end

function TeamupFriendlistCtrl:UpdateFriendInviteTickInfo()
  local friendInviteCountDownTime, friendInviteTimeStamp = FriendMgr:GetFriendInviteTickInfo()
  self.model:SetFriendInviteTickInfo(friendInviteCountDownTime, friendInviteTimeStamp)
end

function TeamupFriendlistCtrl:EmptyBtn_GotoOnlineClick(obj, context)
  MessageBox(5, GetS(26033), function(btn)
    if btn == "left" then
      local teamServer = GetInst("TeamupService")
      if teamServer then
        teamServer:reqTeamQuit(function(bOk)
          if GetInst("MiniUIManager"):IsShown("TeamupMain") then
            GetInst("MiniUIManager"):CloseUI("TeamupMainAutoGen")
            MiniLobbyFrameCenterMultiplayer_OnClick()
          end
        end)
      end
    end
  end)
end

function TeamupFriendlistCtrl:RefreshListFrame(force)
  local datas = self.model:GetDatas()
  local teamService = GetInst("TeamupService")
  if #datas <= 0 then
    self.view:ShowEmptyFrame(true, teamService:IsLeader(AccountManager:getUin()) and teamService:GetMemberNum() <= 1)
  elseif not self._lockRefresh or force then
    self.view.widgets.list_friend:setNumItems(#datas)
    self.view:ShowEmptyFrame(false)
  end
end

function TeamupFriendlistCtrl:List_friendItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local btn_invite = item:getChild("btn_Invite")
  local index = idx + 1
  local data = self.model:GetDatas()[index]
  if not data then
    item:setVisible(false)
    return
  end
  item:setVisible(true)
  local times = self.model:GetInviteCountDownTime()
  local uin = data.uin
  local leftTime = -1
  if times and times[uin] and uin then
    leftTime = times[uin]
  end
  local tabType = self.model:GetType()
  if obj.schedHandler then
    GetInst("MiniUIScheduler"):unreg(obj.schedHandler)
    obj.schedHandler = nil
  end
  obj.schedHandler = GetInst("MiniUIScheduler"):regPrivate(obj, function()
    local invitetime = -1
    local times = self.model:GetInviteCountDownTime()
    if times and times[uin] and uin then
      invitetime = times[uin]
    end
    self.view:ShowInviteBtnState(obj, invitetime)
  end, 1, leftTime, nil, false)
  self.view:List_friendItemRenderer(obj, data, leftTime, tabType)
  if not tolua.isnull(btn_invite) then
    if index == 1 then
      local guideServer = GetInst("TeamupGuideService")
      local step = guideServer.def_Step.Step_Invite
      if guideServer:TryGuide(step) then
        self.view:ShowGuide_Effect(step, true)
        self.view.widgets.guideStep2:setVisible(true)
        local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
        local worldPos = btn_invite:localToGlobal({0, 0})
        if worldPos.y > scence:getHeight() then
          worldPos.y = worldPos.y - scence:getHeight()
        end
        local newpos = {
          x = worldPos.x + btn_invite:getWidth(),
          y = worldPos.y
        }
        self.view.widgets.InviteRoot:setPosition(newpos.x, newpos.y)
        self.view.widgets.InviteRoot:relations():clearAll()
        self.view.widgets.InviteRoot:addRelation(self.view.widgets.list_friend, Right_Right_RelationType)
        self.view.widgets.InviteRoot:addRelation(self.view.widgets.list_friend, Top_Top_RelationType)
        self.guide_btnInvite = obj
        self.guide_btnInvite_uin = uin
      end
    end
    self:RemoveListener(btn_invite)
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_invite, UIEventType_Click, function(obj, context)
      local members = GetInst("TeamupService"):GetTeamupData().members
      local team_max_members = GetInst("TeamupService"):GetTeamMemberMaxNum()
      if not members or #members >= tonumber(team_max_members) then
        ShowGameTips(GetS(26037))
        return
      end
      self.model:SetInvitedUin(uin)
      FriendMgr:SetFriendInvitedUin(uin)
      local item = obj:getParent()
      if not tolua.isnull(item) then
        if item.schedHandler then
          GetInst("MiniUIScheduler"):unreg(item.schedHandler)
          item.schedHandler = nil
        end
        item.schedHandler = GetInst("MiniUIScheduler"):regPrivate(item, function()
          local invitetime = -1
          local times = self.model:GetInviteCountDownTime()
          if times and times[uin] and uin then
            invitetime = times[uin]
          end
          self.view:ShowInviteBtnState(item, invitetime)
        end, 1, 60, nil, false)
      end
      if self.model:GetType() == 1 then
        standReportEvent("1005", "FRIENDS_INVITE_LIST", "InvitationButton", "click", {slot = index, standby1 = uin})
      else
        standReportEvent("1005", "RECENT_INVITE_LIST", "InvitationButton", "click", {slot = index, standby1 = uin})
      end
      threadpool:work(function()
        GetInst("TeamupService"):reqTeamInvite(uin)
      end)
    end)
    btn_invite:setCustomData({
      key = tonumber(key)
    })
  end
end

function TeamupFriendlistCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function TeamupFriendlistCtrl:Btn_ExpandClick(obj, context)
  local expand = not self.model:GetExpand()
  standReportEvent("1005", "TEAM_MATCH_CONTAINER", "ListUnfold", "click", {
    standby1 = expand and 0 or 1
  })
  self.model:SetExpand(expand)
  self.view:SetExpand(self.model:GetExpand())
end

function TeamupFriendlistCtrl:ChangeTab(index, force)
  if tolua.isnull(self.view.root) then
    return
  end
  if index == 1 then
    self.model:SetType(self.define.tab.friend)
  else
    self.model:SetType(self.define.tab.lately)
  end
  self.view:RefreshTabState(self.model:GetType())
  self:RefreshListFrame(force)
end

function TeamupFriendlistCtrl:Btn_tab1Click(obj, context)
  standReportEvent("1005", "INVITATION_LIST_CONTAINER", "Friends", "click")
  self:ChangeTab(1)
end

function TeamupFriendlistCtrl:Btn_tab2Click(obj, context)
  standReportEvent("1005", "INVITATION_LIST_CONTAINER", "Recent", "click")
  self:ChangeTab(2)
end

function TeamupFriendlistCtrl:Btn_CopyInviteCodeClick(obj, context)
  standReportEvent("1005", "INVITATION_LIST_CONTAINER", "ExternalInvitation", "click")
  threadpool:work(function()
    GetInst("TeamupService"):ShareTeamInviteInfo()
  end)
end

function TeamupFriendlistCtrl:MapshowBtnClick(obj, context)
  standReportEvent("1005", "TEAM_MATCH_CONTAINER", "MapSelection", "click")
  local teamService = GetInst("TeamupService")
  if teamService and teamService:IsLeader(AccountManager:getUin()) then
    teamService:OpenArchiveSelectorView()
  else
    local teamMapInfo = teamService:GetTeamMapInfo()
    if next(teamMapInfo) then
      if not teamMapInfo.islocal and teamMapInfo.fromowid then
        ShowMiniWorksMapDetailByMapID(teamMapInfo.fromowid, {fromSocialHallTeamup = true})
      else
        ShowGameTips(GetS(26040))
      end
    else
      ShowGameTips(GetS(26022))
    end
  end
end

function TeamupFriendlistCtrl:MapshowMapRecommendClick(obj, context)
  standReportEvent("1005", "TEAM_MATCH_CONTAINER", "MapRecommendation", "click")
  GetInst("TeamupService"):OpenArchiveSelectorView()
end

function TeamupFriendlistCtrl:Btn_GameStartClick(obj, context)
  threadpool:work(function()
    if GetInst("TeamupService"):CreateRoom() and GetInst("TeamupTaskRewardService") then
      GetInst("TeamupTaskRewardService"):ReqActive({
        team_id = GetInst("TeamupService"):GetTeamID()
      }, function(ret)
      end)
    end
  end)
end

function TeamupFriendlistCtrl:Btn_GameReadyClick(obj, context)
  threadpool:work(function()
    if GetInst("TeamupService"):IsTeamPlaying() then
      GetInst("TeamupService"):ManualLinkTeamRoom()
    else
      standReportEvent("1005", "TEAM_MATCH_CONTAINER", "ReadyButton", "click")
      GetInst("TeamupService"):SwitchReadyStatus()
    end
  end)
end

function TeamupFriendlistCtrl:RefreshMap()
  self.view:refreshTeamWidgets()
end

function TeamupFriendlistCtrl:LatelyFriendChanged()
  if self.model:GetType() == self.define.tab.lately then
    self.view.widgets.list_friend:refreshVirtualList()
  end
end

function TeamupFriendlistCtrl:GuideStepClick(obj, context)
  local key = obj:getCustomData()
  GetInst("TeamupGuideService"):GuideFrameOnClick(key, obj)
end

function TeamupFriendlistCtrl:btnInvite_GuideStepClick(obj, context)
  if self.guide_btnInvite and self.guide_btnInvite_uin then
    local uin = self.guide_btnInvite_uin
    GetInst("TeamupGuideService"):TryCompleteStep(GetInst("TeamupGuideService").def_Step.Step_Invite, self.view.widgets.guideStep2)
    self.view:ShowGuide_Effect(GetInst("TeamupGuideService").def_Step.Step_Invite, false)
    local members = GetInst("TeamupService"):GetTeamupData().members
    local team_max_members = GetInst("TeamupService"):GetTeamMemberMaxNum()
    if not members or #members >= tonumber(team_max_members) then
      ShowGameTips(GetS(26037))
      return
    end
    self.model:SetInvitedUin(uin)
    FriendMgr:SetFriendInvitedUin(uin)
    local item = self.guide_btnInvite
    if not tolua.isnull(item) then
      if item.schedHandler then
        GetInst("MiniUIScheduler"):unreg(item.schedHandler)
        item.schedHandler = nil
      end
      item.schedHandler = GetInst("MiniUIScheduler"):regPrivate(item, function()
        local invitetime = -1
        local times = self.model:GetInviteCountDownTime()
        if times and times[uin] and uin then
          invitetime = times[uin]
        end
        self.view:ShowInviteBtnState(item, invitetime)
      end, 1, 60, nil, false)
    end
    if self.model:GetType() == 1 then
      standReportEvent("1005", "FRIENDS_INVITE_LIST", "InvitationButton", "click", {slot = 1, standby1 = uin})
    else
      standReportEvent("1005", "RECENT_INVITE_LIST", "InvitationButton", "click", {slot = 1, standby1 = uin})
    end
    threadpool:work(function()
      GetInst("TeamupService"):reqTeamInvite(uin)
    end)
  end
end

function TeamupFriendlistCtrl:btnMap_GuideStepClick(obj, context)
  GetInst("TeamupGuideService"):TryCompleteStep(GetInst("TeamupGuideService").def_Step.Step_ArchiveEnter, self.view.widgets.guideStep3)
  self.view:ShowGuide_Effect(GetInst("TeamupGuideService").def_Step.Step_ArchiveEnter, false)
  self:MapshowBtnClick()
end
