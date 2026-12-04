local OnlineFriendCtrl = Class("OnlineFriendCtrl", ClassList.UIBaseCtrl)

function OnlineFriendCtrl:Create(param)
  return ClassList.OnlineFriendCtrl.new(param)
end

function OnlineFriendCtrl:Init(param)
  self.super:Init(param)
  self.define = {}
  self.define.PlayerInfoCard_LifeTag = "OnlineFriendCtrl"
  self.define.pageSelectIndex = {
    foldListView = 0,
    unfoldListView = 1,
    foldView = 2,
    noFriendView = 3
  }
  self.onlineFriendNum = 0
end

function OnlineFriendCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.friendsExpand = {}
end

function OnlineFriendCtrl:Refresh()
  self.super:Refresh()
  self.view.widgets.list_fold:setVisible(false)
  self:RefreshView()
  self:RegisterEvents()
  self.arrBubbles = {}
end

function OnlineFriendCtrl:RegisterEvents()
  self:UnregisterEvents()
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local eventsTab = {
    {
      name = "OnlineFriend_RefreshFriendInfo",
      callback = cc.handler(self, self.RefreshFriendInfo)
    },
    {
      name = "TeamUpService_DataChanged",
      callback = cc.handler(self, self.OnMyTeamDataChanged)
    },
    {
      name = infoCardMgr:CreateSandboxEvent(infoCardMgr.def_coreEvt.FuncBtn_Click, self.define.PlayerInfoCard_LifeTag),
      callback = function(paramData)
        if paramData.lifeTag == self.define.PlayerInfoCard_LifeTag and paramData.btnType == GetInst("PlayerInfoCardMgr").def_funcBtn.PrivateChat then
          GetInst("MiniUIManager"):GetCtrl("SocialHall"):FastEnterFriendChat(paramData.uin)
        end
      end
    }
  }
  self.eventHandlers = {}
  for _, eventInfo in pairs(eventsTab) do
    local eventName = eventInfo.name
    local callback = eventInfo.callback
    if not eventName or not callback then
      return
    end
    SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
    local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
      local param = context:GetParamData() or {}
      if not GetInst("MiniUIManager"):IsShown("OnlineFriend") then
        return
      end
      return callback(param)
    end)
    self.eventHandlers[eventName] = handler
  end
end

function OnlineFriendCtrl:UnregisterEvents()
  for eventName, handler in pairs(self.eventHandlers or {}) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
end

function OnlineFriendCtrl:RefreshFriendInfo(param)
  local socialDataMgr = GetInst("SocialHallDataMgr")
  local bubbleSt, bubbleSw = socialDataMgr:GetBubbleSwitch()
  if bubbleSt or bubbleSw == socialDataMgr.BubbleSwType.open then
    if #self.arrBubbles == 0 then
      self.view.widgets.node_bubble:setVisible(true)
      self.view.widgets.lbl_bubble:setText(param.tips)
    else
      table.insert(self.arrBubbles, param.tips)
    end
    if self.schedulerKey == nil then
      self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
        self:UpdateBubbles()
      end, 6, nil, 0, false)
    end
  end
end

function OnlineFriendCtrl:OnMyTeamDataChanged(param)
  local teamService = GetInst("TeamupService")
  local myuin = AccountManager:getUin()
  if teamService and param.oldIsInTeam ~= teamService:IsInTeam(myuin) then
    local items = self.view.widgets.list_expand:getChildren()
    for index, obj in ipairs(items or {}) do
      self:ExpandItem_TrackRender(obj, self.friendsExpand[index])
    end
  end
end

function OnlineFriendCtrl:UnregScheduler()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function OnlineFriendCtrl:UpdateBubbles()
  if tolua.isnull(self.view.root) then
    self:UnregScheduler()
    return
  end
  if #self.arrBubbles > 0 then
    local bubble = table.remove(self.arrBubbles, 1)
    self.view.widgets.node_bubble:setVisible(true)
    self.view.widgets.lbl_bubble:setText(bubble)
  else
    self.view.widgets.node_bubble:setVisible(false)
  end
end

function OnlineFriendCtrl:RefreshView(bolUpdate)
  self.numFriends = 0
  if bolUpdate == nil then
    self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.foldListView)
    self:initFoldList()
    self.traceUin = 0
  else
    self.refreshData = true
    self:RefreshFoldList()
  end
end

function OnlineFriendCtrl:RefreshFoldList()
  if GetInst("MiniUIManager"):IsShown("PlayerInfoCardAutoGen") or self.view.root:getController("online"):getSelectedIndex() == self.define.pageSelectIndex.unfoldListView then
    return
  end
  if self.refreshData then
    local friends = self.model:GetFriends()
    local len = #friends
    self.friends = friends
    self.friendsExpand = deep_copy_table(friends)
    self.onlineFriendNum = len
    if 0 < len then
      if 3 < len then
        len = 3
      end
      self.view.widgets.list_fold:setVisible(true)
      self.view.widgets.list_fold:setNumItems(len)
      self.view.widgets.list_expand:setNumItems(#self.friendsExpand)
      self.numFriends = #friends
      if self.view.root:getController("online"):getSelectedIndex() == self.define.pageSelectIndex.foldView then
        self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.foldListView)
      end
    else
      self.view.widgets.list_fold:setNumItems(0)
      self.view.widgets.list_expand:setNumItems(0)
      self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.foldView)
    end
    self.refreshData = false
  end
end

function OnlineFriendCtrl:Reset()
  self.super:Reset()
  self:UnregisterEvents()
  self:UnregScheduler()
end

function OnlineFriendCtrl:Remove()
  self.super:Reset()
  self.traceUin = 0
  self.refreshData = false
  self.onlineFriendNum = 0
end

function OnlineFriendCtrl:FGUIHandleEvent(eventName)
end

function OnlineFriendCtrl:touchBackClick()
  if self.onlineFriendNum > 0 then
    self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.foldListView)
  else
    self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.foldView)
  end
  self:RefreshFoldList()
end

function OnlineFriendCtrl:initFoldList()
  local friends, friendNum, friendTotalNum = self.model:GetFriends()
  if 0 < friendNum then
    self.view.root:setVisible(true)
    local len = #friends
    self.friends = friends
    self.friendsExpand = deep_copy_table(friends)
    self.onlineFriendNum = len
    if 0 < len then
      if 3 < len then
        len = 3
      end
      self.view.widgets.list_fold:setVisible(true)
      self.view.widgets.list_fold:setNumItems(len)
      self.view.widgets.list_expand:setNumItems(#self.friendsExpand)
      self.numFriends = #friends
    else
      self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.foldView)
    end
  elseif friendTotalNum == 0 then
    self.view.root:setVisible(false)
  else
    self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.foldView)
  end
end

function OnlineFriendCtrl:List_foldItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local headIcon = item:getChild("headIcon")
  local headFrame = item:getChild("headFrame")
  local index = idx + 1
  item:setVisible(false)
  local frid = self.friends[index]
  if not frid then
    return
  end
  local uin = frid.uin
  item:setCustomData(uin)
  threadpool:work(function()
    local fridData = GetFriendDataByUin(uin, false, true)
    if not (not tolua.isnull(self.view.root) and fridData) or item:getCustomData() ~= fridData.uin then
      return
    end
    item:setVisible(true)
    self.friends[index] = fridData
    self.view:AddHeadToPool(headIcon)
    headIcon:setCustomData(tonumber(fridData.uin) or 0)
    if not self.view:SetHeadFromPool(headIcon, fridData.uin) then
      HeadCtrl:SetPlayerHeadByUin(headIcon, fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
    end
    HeadFrameCtrl:SetPlayerheadFrame_FGUI(headFrame, fridData.headframe)
    self:RegisterUIEventOnce(headFrame, UIEventType_Click, function()
      self:ShowInfoCard(item, fridData.uin)
    end)
  end)
end

function OnlineFriendCtrl:ExpandItem_TrackRender(obj, fridData)
  if tolua.isnull(obj) or not fridData then
    return
  end
  local item = tolua.cast(obj, "miniui.GComponent")
  local lbl_map = item:getChild("lbl_map")
  local lbl_desc = item:getChild("lbl_desc")
  local lbl_tips = item:getChild("lbl_tips")
  local lbl_state = item:getChild("lbl_state")
  local btn_trackRoom = item:getChild("btn_trackRoom")
  local btn_trackTeam = item:getChild("btn_trackTeam")
  local btn_team = item:getChild("btn_team")
  local bInGaming = fridData.is_ingame or false
  local bInteam = fridData.is_inteam or false
  if fridData.inteam_exdata and fridData.inteam_exdata.teamId then
    bInteam = true
  end
  local ingame_exdata = fridData.ingame_exdata
  self:ShowTrackRoom(bInGaming, ingame_exdata, btn_trackRoom, fridData, lbl_map, lbl_desc, lbl_tips, lbl_state)
  self:ShowTrackTeam(bInteam, btn_trackTeam, fridData, btn_trackRoom, lbl_map, lbl_desc, lbl_tips, lbl_state)
  self:ShowTeamBtn(bInteam, btn_team, fridData)
end

function OnlineFriendCtrl:List_expandItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local headIcon = item:getChildByPath("compHead.headIcon")
  local headFrame = item:getChildByPath("compHead.headFrame")
  local lbl_name = item:getChild("m1_playerNameRichText")
  local wholeInfoCompAchievementIcon = item:getChild("m1_achievementIcon")
  local wholeInfoCompExpertIconLoader = item:getChild("m1_expertIconLoader")
  local wholeInfoCompBattlePassIconLoader = item:getChild("m1_battlePassIconLoader")
  local bestPartner = item:getChild("bestPartner")
  local btn_chat = item:getChild("btn_chat")
  local btn_transfer = item:getChild("btn_transfer")
  local btn_team = item:getChild("btn_team")
  local lbl_map = item:getChild("lbl_map")
  local lbl_desc = item:getChild("lbl_desc")
  local lbl_tips = item:getChild("lbl_tips")
  local lbl_state = item:getChild("lbl_state")
  local btn_trackRoom = item:getChild("btn_trackRoom")
  local btn_trackTeam = item:getChild("btn_trackTeam")
  wholeInfoCompAchievementIcon:setVisible(false)
  wholeInfoCompExpertIconLoader:setVisible(false)
  wholeInfoCompBattlePassIconLoader:setVisible(false)
  bestPartner:setVisible(false)
  local index = idx + 1
  local fridData = self.friendsExpand[index]
  if not fridData then
    item:setVisible(false)
    return
  end
  local uin = fridData.uin
  item:setCustomData(fridData.uin)
  if fridData._removed then
    item:setVisible(false)
    return
  end
  threadpool:work(function()
    local fridData = GetFriendDataByUin(uin, true, true)
    if not (not tolua.isnull(self.view.root) and fridData) or item:getCustomData() ~= fridData.uin then
      return
    end
    item:setVisible(true)
    self:ExpandItem_TrackRender(item, fridData)
    local sDesName = fridData.name
    lbl_name:setText(sDesName)
    self.view:AddHeadToPool(headIcon)
    headIcon:setCustomData(tonumber(fridData.uin) or 0)
    if not self.view:SetHeadFromPool(headIcon, fridData.uin) then
      HeadCtrl:SetPlayerHeadByUin(headIcon, fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
    end
    HeadFrameCtrl:SetPlayerheadFrame_FGUI(headFrame, fridData.headframe)
    self:RegisterUIEventOnce(headFrame, UIEventType_Click, function()
      self:ShowInfoCard(item, fridData.uin)
    end)
    self:RegisterUIEventOnce(btn_chat, UIEventType_Click, function()
      self:ReportEvent("ChatButton", "click", {
        cid = tostring(G_GetFromMapid()),
        standby1 = fridData.uin
      })
      self:touchBackClick()
      GetInst("MiniUIManager"):GetCtrl("SocialHall"):FastEnterFriendChat(fridData.uin)
    end)
    if fridData.achieveData == nil then
      self.model:ReqRoleRoleAchieve(fridData.uin, function(achieveData, retuin)
        if tolua.isnull(self.view.root) then
          return
        end
        if retuin == fridData.uin then
          fridData.achieveData = achieveData
          self.view:SetAchieve(wholeInfoCompAchievementIcon, achieveData)
        end
      end)
    else
      self.view:SetAchieve(wholeInfoCompAchievementIcon, fridData.achieveData)
    end
    if fridData.expert == nil then
      self.model:ReqRoleProfile(fridData.uin, function(tempCache)
        if tolua.isnull(self.view.root) then
          return
        end
        tempCache = tempCache or {}
        if tempCache.expert ~= nil then
          fridData.expert = tempCache.expert
          self.view:SetExpert(wholeInfoCompExpertIconLoader, tempCache.expert)
        end
      end)
    else
      self.view:SetExpert(wholeInfoCompExpertIconLoader, fridData.expert)
    end
    if fridData.roleBattlePassLevel == nil or fridData.roleBattlePassLevel == 0 then
      self.model:ReqRoleBattlePass(fridData.uin, function(level, retuin)
        if tolua.isnull(self.view.root) then
          return
        end
        if retuin == fridData.uin then
          fridData.roleBattlePassLevel = level
          self.view:SetBattlePass(wholeInfoCompBattlePassIconLoader, fridData.roleBattlePassLevel)
        end
      end)
    else
      self.view:SetBattlePass(wholeInfoCompBattlePassIconLoader, fridData.roleBattlePassLevel)
    end
    if fridData.BestPartner == nil then
      self.model:CheckInitBestPartnerInfo(fridData.uin, function(BestPartner)
        if tolua.isnull(self.view.root) then
          return
        end
        fridData.BestPartner = BestPartner
        self.view:setBestPartnerInfo(bestPartner, BestPartner)
      end)
    else
      self.view:setBestPartnerInfo(bestPartner, fridData.BestPartner)
    end
  end)
end

function OnlineFriendCtrl:ShowTrackRoom(bInGaming, ingame_exdata, btn_state, fridData, lbl_map, lbl_desc, lbl_tips, lbl_state)
  lbl_tips:setVisible(false)
  lbl_map:setVisible(true)
  lbl_desc:setVisible(true)
  if bInGaming and ingame_exdata and type(ingame_exdata) == "table" then
    btn_state:setVisible(true)
    local selectPage, bolTrace, contentTxt, contentTip = self.view:CheckState_FuncBtn_FriendTrack(btn_state, fridData.uin)
    if bolTrace then
      local maxPlayerNum = ingame_exdata.maxPlayerNum or 1
      local curPlayerNum = ingame_exdata.curPlayerNum or 1
      if ingame_exdata.roomname then
        roomInfo = ingame_exdata.roomname .. " (" .. curPlayerNum .. "/" .. maxPlayerNum .. ")"
        lbl_desc:setText(roomInfo)
      end
      local retDesc = ""
      if ingame_exdata.roomlabel then
        local labelStr = GetInst("MapKindMgr"):GetKindName(tonumber(ingame_exdata.roomlabel) or 0, GetLabel2Owtype(ingame_exdata.roomtype or 0))
        if labelStr then
          retDesc = string.format(GetS(1112920), labelStr or "")
        else
          retDesc = GetS(1112919)
        end
      else
        retDesc = GetS(1112919)
      end
      lbl_map:setText(retDesc)
      local isSoical, mapid, roomid = RoomInteractiveData:IsSocialHallRoom()
      if ingame_exdata.isSocialHallRoom then
        lbl_state:setText(GetS(111386))
        lbl_tips:setVisible(true)
        lbl_map:setVisible(false)
        lbl_desc:setVisible(false)
        lbl_tips:setText(GetS(28850) .. " (" .. curPlayerNum .. "/" .. maxPlayerNum .. ")")
      else
        lbl_state:setText(GetS(111387))
      end
      btn_state:setVisible(true)
      btn_state:setGrayed(false)
      btn_state:setTouchable(true)
      if isSoical and ingame_exdata.isSocialHallRoom and roomid == ingame_exdata.roomID then
        btn_state:setGrayed(true)
        self:RegisterUIEventOnce(btn_state, UIEventType_Click, function()
          ShowGameTips(GetS(111388))
        end)
      elseif selectPage == "track" or selectPage == "apply" then
        self:RegisterUIEventOnce(btn_state, UIEventType_Click, function()
          self.traceUin = fridData.uin
          self:traceRoom()
        end)
      else
        self:RegisterUIEventOnce(btn_state, UIEventType_Click, function()
          ShowGameTips(contentTip)
        end)
      end
    else
      self:RegisterUIEventOnce(btn_state, UIEventType_Click, function()
        ShowGameTips(contentTip)
      end)
      lbl_state:setText(GetS(4712))
      lbl_tips:setVisible(true)
      lbl_map:setVisible(false)
      lbl_desc:setVisible(false)
      lbl_tips:setText(contentTxt)
    end
  else
    btn_state:setVisible(false)
    lbl_state:setText(GetS(4712))
    lbl_map:setVisible(false)
    lbl_desc:setVisible(false)
  end
end

function OnlineFriendCtrl:ShowTrackTeam(bInteam, btn_state, fridData, btn_trackRoom, lbl_map, lbl_desc, lbl_tips, lbl_state)
  if bInteam and fridData.inteam_exdata and type(fridData.inteam_exdata) == "table" and fridData.inteam_exdata.isPublicTeam then
    lbl_tips:setVisible(false)
    lbl_map:setVisible(true)
    lbl_desc:setVisible(true)
    lbl_state:setText(GetS(26059))
    local teamName = fridData.inteam_exdata.teamName or ""
    local curMembersNum = tonumber(fridData.inteam_exdata.curMembersNum) or 1
    local teamNum = tonumber(fridData.inteam_exdata.teamNum) or 4
    local teamDesc = teamName .. "(" .. curMembersNum .. "/" .. teamNum .. ")"
    self:RemoveUIEventOnce(btn_state, UIEventType_Click)
    local bolCanTeamup, info, tips = GetInst("OnlineFriendDataMgr"):GetFriendTeamTraceCondition(fridData)
    btn_state:setVisible(true)
    btn_trackRoom:setVisible(false)
    btn_state:setTouchable(true)
    if bolCanTeamup == false then
      btn_state:setGrayed(true)
      lbl_tips:setVisible(true)
      lbl_map:setVisible(false)
      lbl_desc:setVisible(false)
      lbl_tips:setText(info)
      self:RegisterUIEventOnce(btn_state, UIEventType_Click, function()
        ShowGameTips(tips)
      end)
    else
      btn_state:setGrayed(false)
      lbl_map:setText(GetS(26059))
      lbl_desc:setText(teamDesc)
      if GetInst("OnlineFriendDataMgr"):IsInTeamupMode() then
        btn_state:setGrayed(true)
        self:RegisterUIEventOnce(btn_state, UIEventType_Click, function()
          ShowGameTips(GetS(111393))
        end)
      else
        btn_state:setGrayed(false)
        self:RegisterUIEventOnce(btn_state, UIEventType_Click, function()
          local teamId = 0
          if fridData.inteam_exdata and fridData.inteam_exdata.teamId then
            teamId = fridData.inteam_exdata.teamId
          end
          self.traceUin = fridData.uin
          self:traceTeam(teamId)
        end)
      end
    end
  else
    btn_state:setVisible(false)
  end
end

function OnlineFriendCtrl:ShowTeamBtn(bInteam, btn_team, fridData)
  if bInteam then
    btn_team:setGrayed(true)
    self:RegisterUIEventOnce(btn_team, UIEventType_Click, function()
      ShowGameTips(GetS(111369))
    end)
  else
    local bolCanTeamup, info, tips = GetInst("OnlineFriendDataMgr"):GetFriendTeamTraceCondition(fridData)
    if bolCanTeamup then
      btn_team:setGrayed(false)
      self:RegisterUIEventOnce(btn_team, UIEventType_Click, function()
        self:ReportEvent("TeamButton", "click", {
          cid = tostring(G_GetFromMapid()),
          standby1 = fridData.uin
        })
        self:inviteTeam(fridData.uin)
      end)
    else
      btn_team:setGrayed(true)
      self:RegisterUIEventOnce(btn_team, UIEventType_Click, function()
        ShowGameTips(tips)
      end)
    end
  end
end

function OnlineFriendCtrl:ShowInfoCard(item, uin)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  infoCardMgr:ShowByParamFguiObj({
    lifeTag = "OnlineFriendCtrl",
    uin = tonumber(uin),
    showMode = infoCardMgr.def_mode.Whole,
    funcBtns = {
      {
        type = infoCardMgr.def_funcBtn.PrivateChat,
        hock = true
      },
      {
        type = infoCardMgr.def_funcBtn.PlayerCenter,
        hock = false
      },
      {
        type = infoCardMgr.def_funcBtn.SendGift,
        hock = false
      }
    },
    showRoleLabel = true,
    fromPage = infoCardMgr.def_fromPage.SocialCommon,
    supportSelf = true
  }, item, infoCardMgr.def_direction.right, {x = 0, y = 0})
end

function OnlineFriendCtrl:btn_expandClick(obj, context)
  standReportEvent("1003", "SOCIA_HALL_TOP", "OnlineFriendsSidebarButton", "click", {
    cid = tostring(G_GetFromMapid()),
    standby1 = self.numFriends
  })
  self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.unfoldListView)
  self:UnregScheduler()
  self.arrBubbles = {}
  self.view.widgets.node_bubble:setVisible(false)
  self:ReportEvent("-", "view", {
    cid = tostring(G_GetFromMapid()),
    standby1 = self.numFriends
  })
end

function OnlineFriendCtrl:btn_expand2Click(obj, context)
  standReportEvent("1003", "SOCIA_HALL_TOP", "OnlineFriendsSidebarButton", "click", {
    cid = tostring(G_GetFromMapid()),
    standby1 = self.numFriends
  })
  if self.onlineFriendNum > 0 then
    self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.foldListView)
  else
    self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.noFriendView)
  end
end

function OnlineFriendCtrl:btn_foldClick(obj, context)
  if self.onlineFriendNum > 0 then
    self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.foldListView)
    self:RefreshFoldList()
  else
    self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.foldView)
  end
end

function OnlineFriendCtrl:btn_hallClick(obj, context)
  self:ReportEvent("LookHallWhoButton", "click", {
    cid = tostring(G_GetFromMapid())
  })
  self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.foldView)
  GetInst("MiniUIManager"):GetCtrl("SocialRoomSimple"):SetDetailViewShow(true)
end

function OnlineFriendCtrl:SetFoldView()
  self.view.root:getController("online"):setSelectedIndex(self.define.pageSelectIndex.foldView)
end

function OnlineFriendCtrl:RegisterUIEventOnce(sender, event, call)
  if tolua.isnull(sender) then
    return
  end
  local keydata = sender:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(sender, keydata.eventKey)
    sender:setCustomData({eventKey = nil})
  end
  if call then
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(sender, event, function(obj, context)
      if call then
        call(obj, context)
      end
    end)
    sender:setCustomData({
      eventKey = tonumber(key)
    })
  end
end

function OnlineFriendCtrl:RemoveUIEventOnce(sender, event)
  if tolua.isnull(sender) then
    return
  end
  local keydata = sender:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(sender, keydata.eventKey)
    sender:setCustomData({eventKey = nil})
  end
end

function OnlineFriendCtrl:inviteTeam(desuin)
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
      GetInst("TeamupService"):SetTeamUpMainViewOnShowMin(true)
      GetInst("TeamupInterface"):CreateTeamAndInviteFriend(desuin)
    end
    ShowGameTips(GetS(20636))
  else
    ShowGameTipsWithoutFilter(GetS(111389))
  end
end

function OnlineFriendCtrl:traceRoom()
  self:ReportEvent("FollowTheButton", "click", {
    cid = tostring(G_GetFromMapid()),
    standby1 = self.traceUin
  })
  threadpool:work(function()
    local rptInfo = {
      sceneid = 1003,
      cardid = "ONLINE_FRIENDS_SIDEBAR_LIST",
      compid = "FollowTheButton",
      extraData = {
        object_uin = self.traceUin
      }
    }
    FriendTraceMgr:ReqTrace(self.traceUin, rptInfo)
  end)
end

function OnlineFriendCtrl:traceTeam(teamId)
  self:ReportEvent("FollowTheButton", "click", {
    cid = tostring(G_GetFromMapid()),
    standby1 = self.traceUin
  })
  local joinType = 1
  local from = 3
  local param = {team_id = teamId}
  GetInst("TeamupPreSetService"):ReqJoinTeamSync(param, joinType, from)
end

function OnlineFriendCtrl:ReportEvent(comp_id, event_code, extend)
  local scene_id = 1003
  local card_id = "ONLINE_FRIENDS_SIDEBAR_LIST"
  standReportEvent(scene_id, card_id, comp_id, event_code, extend)
end

function OnlineFriendCtrl:UpdateFriendsItemData(friData, state)
  self:UpdateExpandFriendsItemData(friData, state)
  self.model:UpdateFriendsItemData(friData, state)
end

function OnlineFriendCtrl:UpdateExpandFriendsItemData(friData, state)
  if friData then
    local fridUpdateUin
    if state == GetInst("OnlineFriendDataMgr"):GetFriendDataOperate().remove then
      fridUpdateUin = friData
    elseif state ~= GetInst("OnlineFriendDataMgr"):GetFriendDataOperate().add then
      fridUpdateUin = friData.uin
    end
    for index, itemData in ipairs(self.friendsExpand) do
      if itemData.uin == fridUpdateUin then
        if state == GetInst("OnlineFriendDataMgr"):GetFriendDataOperate().remove then
          itemData._removed = true
          break
        end
        if state ~= GetInst("OnlineFriendDataMgr"):GetFriendDataOperate().add then
          self.friendsExpand[index] = deep_copy_table(friData)
        end
        break
      end
    end
    local items = self.view.widgets.list_expand:getChildren()
    for index, obj in ipairs(items or {}) do
      if obj:getCustomData() == fridUpdateUin then
        if state == GetInst("OnlineFriendDataMgr"):GetFriendDataOperate().remove then
          obj:setVisible(false)
          break
        end
        if state ~= GetInst("OnlineFriendDataMgr"):GetFriendDataOperate().add then
          self.friendsExpand[index] = deep_copy_table(friData)
          self:ExpandItem_TrackRender(obj, self.friendsExpand[index])
        end
        break
      end
    end
  end
end
