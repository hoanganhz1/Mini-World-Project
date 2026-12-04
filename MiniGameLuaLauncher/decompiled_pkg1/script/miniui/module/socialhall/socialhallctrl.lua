local SocialHallCtrl = Class("SocialHallCtrl", ClassList.UIBaseCtrl)
local SHOW_TYPE = {MIN = 0, MAX = 1}
local LIST_TYPE = {NO_FRIEND = 0, FRIEND = 1}
local LIST_NAMES = {
  miniChat = "chatMiniChatList",
  friend = "chatFriendList",
  maxChat = "chatChatList",
  allFriend = "allFriendList"
}

function SocialHallCtrl:Create(param)
  return ClassList.SocialHallCtrl.new(param)
end

function SocialHallCtrl:Init(param)
  self.super:Init(param)
  self.define.channleKeys = GetInst("SocialHallDataMgr"):GetChannleKeys()
  self.define.worldTipsDelayTime = 5
  self.define.resendDelayTime = 3
  self.define.PlayerInfoCard_LifeTag = "SocialHallCtrl"
  self.define.listNames = LIST_NAMES
  self.define.tabs = {
    {
      key = self.define.channleKeys.HALL,
      icons = {
        "ui://erw9tqitjxki1r",
        "ui://erw9tqitjxki1s"
      },
      title = GetS(28624),
      listType = LIST_TYPE.NO_FRIEND
    },
    {
      key = self.define.channleKeys.WORLD,
      icons = {
        "ui://erw9tqitjxki1k",
        "ui://erw9tqitjxki1l"
      },
      title = GetS(28625),
      listType = LIST_TYPE.NO_FRIEND
    },
    {
      key = self.define.channleKeys.FRIEND,
      icons = {
        "ui://erw9tqitjxki1t",
        "ui://erw9tqitjxki1u"
      },
      title = GetS(4710),
      listType = LIST_TYPE.FRIEND
    },
    {
      key = self.define.channleKeys.TEAM,
      icons = {
        "ui://erw9tqitjxki1m",
        "ui://erw9tqitjxki1n"
      },
      title = GetS(28626),
      listType = LIST_TYPE.NO_FRIEND
    }
  }
  self.define.tipBtns = {
    {
      back = "ui://erw9tqitodbyt",
      icon = "ui://erw9tqitodbys"
    },
    {
      back = "ui://erw9tqitodbyt",
      icon = "ui://erw9tqitodbyq"
    },
    {
      back = "ui://erw9tqitodbyt",
      icon = "ui://erw9tqitodbyr"
    },
    {
      back = "ui://erw9tqitodbyt",
      icon = "ui://erw9tqitodbyp"
    }
  }
  self.define.chatBottomBtns = {
    emojiBtn = {
      back = "ui://7uwrql3cbbr21k",
      icon = "ui://wxmku8b8mhvr1jc"
    },
    bubbleBtn = {
      back = "ui://7uwrql3cbbr21k",
      icon = "ui://erw9tqitodbyu"
    },
    translteBtn = {
      back = "ui://7uwrql3cbbr21k",
      icon = "ui://erw9tqitodbyr"
    },
    teamBtn = {
      back = "ui://7uwrql3cbbr21k",
      icon = "ui://erw9tqitodbyv"
    }
  }
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  self.event_list = {
    {
      eventName = "ON_CHANNLE_MSG_RECIVE",
      handler = function(context)
        self:SetMiniChatListContent()
        self:SetMaxChatListContent()
        self:SetTabsNewsCount()
        self:SetFriendList()
      end
    },
    {
      eventName = "ON_REPORT_SUCCESS",
      handler = function(context)
        self.model:SetReportState(false)
        self:SetMaxChatListContent()
      end
    },
    {
      eventName = infoCardMgr:CreateSandboxEvent(infoCardMgr.def_coreEvt.FuncBtn_Click, self.define.PlayerInfoCard_LifeTag),
      handler = function(context)
        local paramData = context:GetParamData()
        paramData = paramData or {}
        if paramData.lifeTag == self.define.PlayerInfoCard_LifeTag and paramData.btnType == GetInst("PlayerInfoCardMgr").def_funcBtn.PrivateChat then
          self:FastEnterFriendChat(paramData.uin)
        end
      end
    }
  }
  self.selectChannle_idx = -1
  self.reportTabName = {
    "hall",
    "world",
    "friend",
    "team"
  }
end

function SocialHallCtrl:RegisterEvents()
  self:UnregisterEvents()
  for k, v in pairs(self.event_list) do
    SandboxLua.eventDispatcher:CreateEvent(nil, v.eventName)
    local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, v.eventName, function(context)
      if v.handler then
        v.handler(context)
      end
    end)
    self.eventHandlers[v.eventName] = handler
  end
  self.chatTipKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    self:SetMiniChatTips()
  end, 1, -1, 0, false)
  print("\231\164\190\228\186\164\229\164\167\229\142\133-\229\174\154\230\151\182\229\153\168\231\155\145\229\144\172 chatTipKey=", self.chatTipKey)
end

function SocialHallCtrl:UnregisterEvents()
  for eventName, handler in pairs(self.eventHandlers or {}) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
  if self.teamTipsSched then
    print("\231\164\190\228\186\164\229\164\167\229\142\133-\230\137\139\229\138\168\231\167\187\233\153\164 teamTipsSched=", self.teamTipsSched)
    GetInst("MiniUIScheduler"):unreg(self.teamTipsSched)
    self.teamTipsSched = nil
  end
  if self.chatTipKey then
    print("\231\164\190\228\186\164\229\164\167\229\142\133-\230\137\139\229\138\168\231\167\187\233\153\164 chatTipKey=", self.chatTipKey)
    GetInst("MiniUIScheduler"):unreg(self.chatTipKey)
    self.chatTipKey = nil
  end
end

function SocialHallCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function SocialHallCtrl:Refresh()
  self.super:Refresh()
  self.view:SetSelfCtrl(self)
  self:RegisterEvents()
  self:OnChangeListType(0)
  self.model:ReqHttpWorldChatLeftCount()
end

function SocialHallCtrl:Reset()
  self.super:Reset()
  self:StopTimer()
  self:UnregisterEvents()
end

function SocialHallCtrl:FGUIHandleEvent(eventName)
end

function SocialHallCtrl:SetMiniChatMinX(value)
  self.view:SetMiniChatMinX(value)
end

function SocialHallCtrl:StartTimer(sender)
  self:StopTimer()
  self.timer = GetInst("MiniUIScheduler"):regGloabel(function()
    if self.model:AddLongPressTime() then
      self.view:OnCellReport(sender)
      self:StopTimer()
    end
  end, 1, -1, 0, false)
end

function SocialHallCtrl:StopTimer()
  if self.timer then
    self.model:ResetLongPressTime()
    GetInst("MiniUIScheduler"):unreg(self.timer)
    self.timer = nil
  end
end

function SocialHallCtrl:TopBtnClickFuc(id, sender)
  if id == 1 then
  elseif id == 2 then
  elseif id == 3 then
  elseif id == 4 then
    GetInst("MiniUIManager"):CloseUI("SocialHallAutoGen")
  end
end

function SocialHallCtrl:ChatBottomBtnClickFuc(id, sender)
  if id == "emojiBtn" then
    UIPackage:addPackage("miniui/miniworld/c_miniwork")
    UIPackage:addPackage("miniui/miniworld/common")
    local param = {
      tabs = {1, 2},
      aligment = sender,
      emojiClickCall = function(data, idx, content)
        self.view:AddInputContent(data.code)
        local eventTb = self:GetReportCommonTb()
        eventTb.cid = tostring(G_GetFromMapid())
        eventTb.extra_id = tostring(data.code)
        eventTb.extra_id_type = "Expression"
        GetInst("SocialHallDataMgr"):ReportEvent("SOCIA_HALL_CHAT", "ExpressionUse", "click", eventTb)
      end
    }
    GetInst("MiniUIManager"):OpenUI("ChatEmoji", "miniui/miniworld/ChatEmoji", "ChatEmojiAutoGen", param)
  elseif id == "bubbleBtn" then
    GetInst("ChatBubbleMgr"):OpenChatBubble(sender, cc.handler(self, self.PhraseBubbleSelect))
  elseif id == "translteBtn" then
  elseif id == "teamBtn" then
    GetInst("SocialHallDataMgr"):ReportEvent("SOCIA_HALL_CHAT", "LaunchTeamMessageButton", "click", eventTb)
    if not self.model:SendTeamUpEnable(false) then
      ShowGameTipsWithoutFilter(GetS(28627))
      return
    end
    local teamupSer = GetInst("TeamupService")
    local current = self.model:GetCurrentChannle()
    local targetUin = self.model:GetFriendChatUin()
    if current == self.define.channleKeys.FRIEND then
      if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
        GetInst("TeamupService"):reqTeamInvite(targetUin, nil, nil, true)
        self.model:SendTeamUpEnable(true)
      else
        local function creatTeampAfterCb()
          if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
            GetInst("TeamupService"):SetTeamUpMainViewOnShowMin(true)
            
            GetInst("TeamupService"):reqTeamInvite(targetUin, nil, nil, true)
            self.model:SendTeamUpEnable(true)
            local eventTb = self:GetReportCommonTb()
            eventTb.cid = tostring(G_GetFromMapid())
            eventTb.standby6 = teamupSer:GetTeamMemberMaxNum()
            eventTb.standby7 = teamupSer:GetGameTypeStr()
            GetInst("SocialHallDataMgr"):ReportEvent("SOCIA_HALL_CHAT", "TeamMessageSend", "click", eventTb)
          end
        end
        
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/common",
          "miniui/miniworld/c_hpm_common_big0",
          "miniui/miniworld/c_hpm_common",
          "miniui/miniworld/c_hpm_commonicon"
        })
        GetInst("MiniUIManager"):OpenUI("SimpleCreateTeamBox", "miniui/miniworld/SimpleCreateTeamBox", "SimpleCreateTeamBoxAutoGen", {callBack = creatTeampAfterCb, customLevel = 10})
      end
    elseif current == self.define.channleKeys.HALL then
      if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
        local teamid = teamupSer:GetTeamupData().id
        local gameTypeStr = teamupSer:GetGameTypeStr()
        local maxMember = teamupSer:GetTeamMemberMaxNum()
        GetInst("SocialHallDataMgr"):SendChannleHallTeamInvite(maxMember, gameTypeStr, teamid)
        self.model:SendTeamUpEnable(true)
        self:DispathTeamChatToFriends()
      else
        local function creatTeampAfterCb(maxMember, gameTypeStr)
          if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
            local teamid = teamupSer:GetTeamupData().id
            
            local gameTypeStr = teamupSer:GetGameTypeStr()
            local maxMember = teamupSer:GetTeamMemberMaxNum()
            GetInst("SocialHallDataMgr"):SendChannleHallTeamInvite(maxMember, gameTypeStr, teamid)
          else
            GetInst("SocialHallDataMgr"):SendChannleHallTeamOrganize(maxMember, gameTypeStr)
          end
          local eventTb = self:GetReportCommonTb()
          eventTb.cid = tostring(G_GetFromMapid())
          eventTb.standby6 = teamupSer:GetTeamMemberMaxNum()
          eventTb.standby7 = teamupSer:GetGameTypeStr()
          GetInst("SocialHallDataMgr"):ReportEvent("SOCIA_HALL_CHAT", "TeamMessageSend", "click", eventTb)
          self.model:SendTeamUpEnable(true)
        end
        
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/common",
          "miniui/miniworld/c_hpm_common_big0",
          "miniui/miniworld/c_hpm_common",
          "miniui/miniworld/c_hpm_commonicon"
        })
        GetInst("MiniUIManager"):OpenUI("SimpleCreateTeamBox", "miniui/miniworld/SimpleCreateTeamBox", "SimpleCreateTeamBoxAutoGen", {
          callBack = creatTeampAfterCb,
          customLevel = 10,
          preOrganize = true
        })
      end
    end
    local eventTb = self:GetReportCommonTb()
    eventTb.cid = tostring(G_GetFromMapid())
    GetInst("SocialHallDataMgr"):ReportEvent("SOCIA_HALL_CHAT", "TeamUp", "click", eventTb)
    if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    else
      GetInst("SocialHallDataMgr"):ReportEvent("SOCIA_HALL_CHAT", "LaunchTeamMessagePopup", "view", eventTb)
    end
  end
end

function SocialHallCtrl:DispathTeamChatToFriends()
  if GetInst("TeamupService"):IsInTeam(AccountManager:getUin()) and GetInst("TeamupService"):getIsPublicTeam() then
    local datas = GetFriendList()
    local desUins = {}
    if datas then
      for i = 1, #datas do
        if datas[i].is_online then
          table.insert(desUins, datas[i].uin)
        end
      end
    end
    if 0 < #desUins then
      local uinstr = table.concat(desUins, ",")
      AccountManager:routemore("SocialHallDataMgr.send_team_chat", uinstr, {
        cltVer = GetClientInfo():clientVersion()
      })
    end
  end
end

function SocialHallCtrl:ChatMiniChatListClick()
  if GetInst("MiniUIManager"):GetCtrl("OnlineFriend") then
    GetInst("MiniUIManager"):GetCtrl("OnlineFriend"):touchBackClick()
  end
  self.model:SetReportState(false)
  self:OnChangeShowType()
  self:SetMaxChatListContent()
  self:SetTabsNewsCount()
  self:SetFriendList()
  local worldPlayerCount = SurviveGame_GetCacheData("SocialWorldPlayerNum") or 0
  local curMemberCnt = ClientCurGame and ClientCurGame.getNumPlayerBriefInfo and ClientCurGame:getNumPlayerBriefInfo() + 1 or 1
  GetInst("SocialHallDataMgr"):ReportEvent("SOCIA_HALL_CONTAINER", "MessagePanel", "click", {
    cid = tostring(G_GetFromMapid()),
    standby1 = curMemberCnt,
    standby2 = worldPlayerCount
  })
  GetInst("MiniUIManager"):CloseUI("SocialRoomDetailAutoGen")
end

function SocialHallCtrl:closeMaxBtn()
  self.model:SetReportState(false)
  self:OnChangeShowType()
  if CurMainPlayer and not CurMainPlayer:isSightMode() then
    CurMainPlayer:setSightMode(true)
  end
end

function SocialHallCtrl:OnChangeShowType()
  local idx = self.view.widgets.showType_ctr:getSelectedIndex()
  local next_idx = SHOW_TYPE.MIN
  if idx == SHOW_TYPE.MIN then
    setCanShowTips_PC(false)
    next_idx = SHOW_TYPE.MAX
    self:SetTeamBtnTipsVisible()
  else
    setCanShowTips_PC(true)
  end
  self.view.widgets.showType_ctr:setSelectedIndex(next_idx)
  self:SetMiniChatListContent()
end

function SocialHallCtrl:ChatChannleClick()
  local channle_idx = self.view.widgets.channles_ctr:getSelectedIndex()
  local comp_ids = {
    [0] = "HallChatTab",
    [1] = "WorldChatTab",
    [2] = "FriendChatTab",
    [3] = "TeamChatTab"
  }
  local comp_tabs = {
    [0] = "hall",
    [1] = "world",
    [2] = "friend",
    [3] = "team"
  }
  GetInst("SocialHallDataMgr"):ReportEvent("SOCIA_HALL_CHAT", ChatTab, "click", {
    cid = tostring(G_GetFromMapid()),
    standby1 = comp_tabs[channle_idx]
  })
  self.model:SetReportState(false)
  self:OnChangeListType()
end

function SocialHallCtrl:FastEnterFriendChat(uin)
  if not uin then
    return
  end
  local friendUins, friends = self.model:GetFriends(IsMyFriend(uin), uin)
  if not friendUins[tonumber(uin)] then
    return
  end
  setCanShowTips_PC(false)
  self.view.widgets.showType_ctr:setSelectedIndex(SHOW_TYPE.MAX)
  self:OnChangeListType(2, uin)
end

function SocialHallCtrl:SetFriendList()
  local current = self.model:GetCurrentChannle()
  if current ~= self.define.channleKeys.FRIEND then
    return
  end
  local idxlist, uinlist = self.model:GetChannleFriend()
  self.view:SetChatCompVisible(1 < #idxlist)
  self.view:SetListCount(LIST_NAMES.friend, #idxlist)
  if self.model:GetFriendChatUin() == 0 and 1 < #idxlist then
    local friendUins, friends = self.model:GetFriends()
    self:OnFriendItemClick(friendUins[idxlist[1]])
  end
end

function SocialHallCtrl:OnChangeListType(argChannel, friendUin)
  if argChannel then
    self.view.widgets.channles_ctr:setSelectedIndex(argChannel)
  end
  local channle_idx = self.view.widgets.channles_ctr:getSelectedIndex()
  if self.selectChannle_idx == -1 then
    self.selectChannle_idx = channle_idx
  else
    if self.selectChannle_idx == channle_idx and not argChannel then
      return
    end
    self.selectChannle_idx = channle_idx
  end
  self.view:SetChannleTabClick(channle_idx)
  local listType = self.define.tabs[channle_idx + 1].listType
  self.view.widgets.listType_ctr:setSelectedIndex(listType)
  self.view:SetChatContentAligment()
  local channleKey = self.define.tabs[channle_idx + 1].key
  self.model:SetCurrentChannle(channleKey)
  self.model:SetFriendChatUin(0)
  self.view:SetTeamBtnVisible(channleKey)
  self.view:SetChatCompVisible(true)
  if listType == LIST_TYPE.NO_FRIEND then
    self:SetChatListContent(self.define.tabs[channle_idx + 1].key)
  else
    if friendUin then
      GetInst("SocialHallDataMgr"):GetChannleMsg(channleKey, friendUin, false, true)
    end
    local idxlist, uinlist = self.model:GetChannleFriend()
    self.view:SetChatCompVisible(1 < #idxlist)
    self.view:SetListCount(LIST_NAMES.friend, #idxlist)
    if 1 < #idxlist then
      local default_idx = 1
      if friendUin then
        for i = 1, #idxlist - 1 do
          local v = idxlist[i]
          if tonumber(v) == tonumber(friendUin) then
            default_idx = i
            break
          end
        end
      end
      local friendUins, friends = self.model:GetFriends()
      self:OnFriendItemClick(friendUins[idxlist[default_idx]])
    end
  end
  self.view:SetInputPromptText(channleKey, self.model:GetWorldChatLeftCount())
  self:SetTabsNewsCount()
  self.view:ClearInput()
  local eventTb = self:GetReportCommonTb()
  GetInst("SocialHallDataMgr"):ReportEvent("SOCIA_HALL_CHAT", "-", "view", eventTb)
end

function SocialHallCtrl:SetChatListContent(channle, friendInfo)
  friendInfo = friendInfo or {}
  local data = self.model:GetChatData(channle, friendInfo.uin, true)
  local worldPlayerCount = SurviveGame_GetCacheData("SocialWorldPlayerNum") or 0
  local curMemberCnt = ClientCurGame and ClientCurGame.getNumPlayerBriefInfo and ClientCurGame:getNumPlayerBriefInfo() + 1 or 1
  self.view:setChatListTitle(channle, friendInfo, math.max(worldPlayerCount, curMemberCnt))
  self.view:SetListCount(LIST_NAMES.maxChat, #data.msg)
  self.view:SetVirtualListRefresh(LIST_NAMES.maxChat)
  self.view:ListCountScrollBottom(LIST_NAMES.maxChat)
end

function SocialHallCtrl:FriendListItemRenderer(comp, idx, sender)
  sender = tolua.cast(sender, "miniui.GComponent")
  local friendUins, friends = self.model:GetFriends()
  local idxlist, uinlist = self.model:GetChannleFriend()
  if #idxlist == idx then
    self.view:OnAddFriendRenderer(sender)
  else
    self.view:FriendListItemRenderer(sender, idx, friendUins[idxlist[idx]], self.model:GetFriendChatUin())
  end
end

function SocialHallCtrl:OnAddFriendToChatFriendList()
  self:SetAllFriendListCount()
  self.view:SetAllFriendVisible(true)
  GetInst("SocialHallDataMgr"):ReportEvent("SOCIA_HALL_CHAT", "FriendChatAddButton", "click", {
    cid = tostring(G_GetFromMapid())
  })
end

function SocialHallCtrl:ChatFriendListClickItem(idx)
  local idxlist, uinlist = self.model:GetChannleFriend()
  if #idxlist == idx then
    self:OnAddFriendToChatFriendList()
  else
    local friendUins, friends = self.model:GetFriends()
    self:OnFriendItemClick(friendUins[idxlist[idx]], true)
  end
end

function SocialHallCtrl:OnFriendItemClick(friendInfo, justClick)
  self.model:SetFriendChatUin(friendInfo.uin)
  if not justClick then
    self.view:SetVirtualListRefresh(LIST_NAMES.friend)
  else
    self.view:RefreshSelectFriend(friendInfo.uin)
  end
  self:SetChatListContent(self.define.channleKeys.FRIEND, friendInfo)
end

function SocialHallCtrl:SetMiniChatListContent()
  local data = self.model:GetChatData(self.define.channleKeys.MINI, nil, true)
  self.view:SetListCount(LIST_NAMES.miniChat, #data.msg)
  self:SetMiniChatTips()
  self.view:SetVirtualListRefresh(LIST_NAMES.miniChat, true)
end

function SocialHallCtrl:SetMiniChatTips()
  self.view:SetMiniTips(0)
  local friendNewsCount = self.model:GetChannleNewsCount(self.define.channleKeys.FRIEND)
  if 0 < friendNewsCount then
    self.view:SetMiniTipsFriends(friendNewsCount)
  else
    local data = self.model:GetChannleNewsCount(self.define.channleKeys.WORLD)
    local msgCount = #data.msg
    if 0 < msgCount then
      local lastMsg = data.msg[msgCount]
      local now = getServerNow()
      if now - lastMsg.ts <= self.define.worldTipsDelayTime then
        self.view:SetMiniTipsWorld(lastMsg)
      end
    end
  end
  self.view:ListCountScrollBottom(LIST_NAMES.miniChat)
end

function SocialHallCtrl:MiniChatListItemRenderer(comp, idx, obj)
  local data = self.model:GetChatData(self.define.channleKeys.MINI, nil, true)
  self.view:MiniChatListItemRenderer(obj, idx, data.msg[idx])
end

function SocialHallCtrl:ChatListItemRenderer(comp, idx, sender)
  sender = tolua.cast(sender, "miniui.GComponent")
  local current = self.model:GetCurrentChannle()
  local data = self.model:GetChatData(current, self.model:GetFriendChatUin(), current ~= self.define.channleKeys.FRIEND)
  local itemMsg = data.msg[idx]
  local itemReport = sender:getChild("itemReport")
  local bisMe = tonumber(itemMsg.uin) == tonumber(AccountManager:getUin())
  itemReport:setVisible(self.model:GetReportState())
  if bisMe then
    itemReport:setVisible(false)
  end
  itemReport:setVisible(false)
  self:RigisterClickEvent(itemReport, nil, function()
    GetInst("ReportManager"):OpenReportView({
      tid = GetInst("ReportManager"):GetTidTypeTbl().chat,
      op_uin = itemMsg.uin,
      chatType = GetInst("ReportManager"):GetChatSubSelTypeTbl().friendChat,
      content = self.model:GetReportContent(data.msg, idx),
      chatTime = itemMsg.time or os.time()
    })
  end)
  local reSendBtn = sender:getChild("reSendBtn")
  self:RigisterClickEvent(reSendBtn, nil, function()
    local msglist = friendservice.chatMessages[itemMsg.des_uin]
    table.remove(msglist, idx)
    local sendText = MakeReSendChatMsgContent(itemMsg)
    ReqSendChatMessage(itemMsg.src_uin, itemMsg.des_uin, sendText, itemMsg.show_type)
  end)
  local btnTranslate = sender:getChild("btnTranslate")
  if btnTranslate then
    self:RigisterClickEvent(btnTranslate, nil, function(btnObj)
      self:OnClick_BtnTranslate(btnObj, itemMsg, idx)
    end)
  end
  local t_extend = GetInst("SocialHallDataMgr"):TryParseExtend(itemMsg.extend_data)
  if t_extend and next(t_extend) then
    local t_extendType = t_extend.Type or ""
    local joinBtn = sender:getChildByPath("contentInvite.JoinBtn")
    local call
    if t_extendType == "InviteJoinTeam" then
      itemReport:setVisible(false)
      
      function call()
        if bisMe then
          return
        end
        local parm = {}
        parm.inviteRspUin = t_extend.InviteRspUin
        parm.inviteTime = t_extend.InviteTime
        parm.teamVer = t_extend.TeamVer
        ChatMsgInviteJoinTeamJoinBtn_OnClick(parm)
      end
    elseif string.find(t_extendType, "InviteJoinRoom") then
      itemReport:setVisible(false)
      
      function call()
        if bisMe then
          return
        end
        local parm = {}
        parm.uin = t_extend.RoomUin
        parm.roomVer = t_extend.RoomVer
        if t_extend.RoomType and t_extend.RoomType == "Rent_Room" then
          parm.room_id = t_extend.RoomId
        elseif t_extend.RoomType == "Onekey_Rent_Room" then
          parm.room_id = -2
        else
          parm.room_id = -1
        end
        parm.pw = t_extend.Password
        parm.guestInCollaborationMode = t_extend.GuestInCollaborationMode and 1 or 0
        parm.msgTime = itemMsg.time
        parm.worldID = t_extend.WorldID
        parm.inMap = 1
        ChatMsgInviteJoinRoomJoinBtn_OnClick(parm)
      end
    end
    self:RigisterClickEvent(joinBtn, nil, call)
  end
  local t_extendShareType = itemMsg.extend and itemMsg.extend.shareType or ""
  if t_extendShareType == "link_joinTeam" then
    itemReport:setVisible(false)
    local contentText = sender:getChildByPath("content.content")
    self:RigisterClickEvent(contentText, UIEventType_ClickLink, function(obj, context)
      if bisMe then
        return
      end
      local param = {
        team_id = itemMsg.extend.team_id
      }
      GetInst("TeamupPreSetService"):ReqJoinTeamSync(param, 1, 3)
    end)
  elseif t_extendShareType == "link_organizeTeam" then
    itemReport:setVisible(false)
    local contentText = sender:getChildByPath("content.content")
    self:RigisterClickEvent(contentText, UIEventType_ClickLink, function(obj, context)
      if bisMe then
        return
      end
      if getServerTime() - itemMsg.time > 30 then
        ShowGameTipsWithoutFilter(GetS(28814))
        return
      end
      local num = ClientCurGame:getNumPlayerBriefInfo()
      for i = 1, num do
        local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
        if briefInfo.uin == itemMsg.uin then
          GetInst("SocialHallDataMgr"):ReqOrganizeTeam(itemMsg.uin, itemMsg.extend.token)
          return
        end
      end
      ShowGameTipsWithoutFilter(GetS(28814))
    end)
  end
  local head = sender:getChild("head")
  self:RigisterClickEvent(head, nil, function()
    self:OnClickHeadOpenInfoCard(itemMsg.uin, head)
  end)
  self.view:ChatListItemRenderer(sender, idx, current, itemMsg)
end

function SocialHallCtrl:SetMaxChatListContent(keepScrollPos)
  local current = self.model:GetCurrentChannle()
  local chatTargetUin = self.model:GetFriendChatUin()
  local idx = self.view.widgets.showType_ctr:getSelectedIndex()
  local bClear = false
  if idx == SHOW_TYPE.MAX then
    bClear = true
  end
  local data = self.model:GetChatData(current, chatTargetUin, bClear)
  self.view:SetListCount(LIST_NAMES.maxChat, #data.msg)
  self.view:SetVirtualListRefresh(LIST_NAMES.maxChat)
  if not keepScrollPos then
    self.view:ListCountScrollBottom(LIST_NAMES.maxChat)
  end
end

function SocialHallCtrl:OnEnterKeyPress()
  self:ChatSendBtn()
end

function SocialHallCtrl:ChatInput_OnFocusGain()
  print("SocialHallCtrl:ChatInput_OnFocusGain start")
  self.view:SetInputSizeModeAuto()
end

function SocialHallCtrl:ChatInput_OnFocusLost()
  print("SocialHallCtrl:ChatInput_OnFocusLost start")
  self.view:SetInputSizeModeShrink()
end

function SocialHallCtrl:setRoomMsgByUpAndDown(keyValue)
  if GetInst("MiniUIManager"):IsShown("TeamupMain") then
    return
  end
  if keyValue == InputKeyCode.SDLK_RETURN then
    local idx = self.view.widgets.showType_ctr:getSelectedIndex()
    if idx == SHOW_TYPE.MIN then
      self.model:SetReportState(false)
      self:OnChangeShowType()
    else
    end
    self.view:SetInputFocus(true)
  elseif keyValue == InputKeyCode.SDLK_UP then
    self.view:SetInputText(self.model:GetInputHistoryUp())
  elseif keyValue == InputKeyCode.SDLK_DOWN then
    self.view:SetInputText(self.model:GetInputHistoryDown())
  end
end

function SocialHallCtrl:onEscape()
  if not tolua.isnull(self.view.root) then
    local idx = self.view.widgets.showType_ctr:getSelectedIndex()
    if idx == SHOW_TYPE.MAX then
      self.model:SetReportState(false)
      SafeCallFunc(self.OnChangeShowType, self)
      return true
    end
  end
  return false
end

function SocialHallCtrl:ChatSendBtn(obj, context)
  self:DoChatSend(nil)
end

function SocialHallCtrl:DoChatSend(inputContent)
  if GetInst("CreditScoreService"):CheckLimitAction(GetInst("CreditScoreService"):GetTypeTbl().chat) then
    return
  end
  if ns_data.IsGameFunctionProhibited("ct2", 9789, 9802) then
    return
  end
  local current = self.model:GetCurrentChannle()
  local targetUin = self.model:GetFriendChatUin()
  local content = self.view:GetInputContent()
  inputContent = inputContent or content
  GetInst("SocialHallDataMgr"):SendChat(current, inputContent, targetUin, function(data)
    if current == self.define.channleKeys.WORLD then
      self.model:SetWorldChatLeftCount(data and data.lefttimes)
    end
    self.model:SaveInputHistory(inputContent)
    self.model:ResetHistoryID()
    self.view:ClearInput()
    self.view:SetInputPromptText(current, self.model:GetWorldChatLeftCount())
  end)
  local channle_idx = self.view.widgets.channles_ctr:getSelectedIndex()
  local eventTb = self:GetReportCommonTb()
  eventTb.cid = tostring(G_GetFromMapid())
  eventTb.extra_id = inputContent
  eventTb.extra_id_type = "ExpressionList"
  GetInst("SocialHallDataMgr"):ReportEvent("SOCIA_HALL_CHAT", "SendMessage", "click", eventTb)
end

function SocialHallCtrl:OnClickReportBtn()
  self.model:SetReportState(not self.model:GetReportState())
  self.view:SetVirtualListRefresh(LIST_NAMES.maxChat)
  local channle_idx = self.view.widgets.channles_ctr:getSelectedIndex()
  local eventTb = self:GetReportCommonTb()
  eventTb.cid = tostring(G_GetFromMapid())
  GetInst("SocialHallDataMgr"):ReportEvent("SOCIA_HALL_CHAT", "ReportButton", "click", eventTb)
end

function SocialHallCtrl:OnClickHeadOpenInfoCard(uin, sender)
  uin = tonumber(uin)
  if uin == tonumber(AccountManager:getUin()) then
    return
  end
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local current = self.model:GetCurrentChannle()
  local funcBtns = {
    {
      type = infoCardMgr.def_funcBtn.PlayerCenter,
      hock = false
    },
    {
      type = infoCardMgr.def_funcBtn.SendGift,
      hock = false
    }
  }
  local friendUins, friends = self.model:GetFriends()
  local friendInfo = friendUins[uin] or {}
  if current ~= self.define.channleKeys.FRIEND then
    if not next(friendInfo) then
      table.insert(funcBtns, {
        type = infoCardMgr.def_funcBtn.AddFriend,
        hock = false
      })
    else
      table.insert(funcBtns, {
        type = infoCardMgr.def_funcBtn.PrivateChat,
        hock = true
      })
    end
  end
  local teamupSer = GetInst("TeamupService")
  if teamupSer and not teamupSer:IsInTeam(AccountManager:getUin()) then
    table.insert(funcBtns, {
      type = infoCardMgr.def_funcBtn.TeamInvite,
      hock = false
    })
  end
  infoCardMgr:ShowByParamFguiObj({
    lifeTag = "SocialHallCtrl",
    uin = uin,
    nickName = friendInfo.name,
    showMode = infoCardMgr.def_mode.Whole,
    funcBtns = funcBtns,
    showRoleLabel = false,
    fromPage = infoCardMgr.def_fromPage.SocialCommon,
    supportSelf = true
  }, sender, infoCardMgr.def_direction.right, {x = 0, y = 0})
end

function SocialHallCtrl:SetTabsNewsCount()
  local friendNewsCount = self.model:GetChannleNewsCount(self.define.channleKeys.FRIEND)
  self.view:SetTabsNewsCount(friendNewsCount)
end

function SocialHallCtrl:SetTeamBtnTipsVisible()
  local bFirstTime = getkv("firstSocialHall")
  if bFirstTime then
    return
  end
  if self.teamTipsSched then
    return
  end
  setkv("firstSocialHall", true)
  self.view:SetTeamBtnTipsVisible(1)
  local key = -1
  self.teamTipsSched = GetInst("MiniUIScheduler"):regPrivate(self.root, function()
    self.view:SetTeamBtnTipsVisible(0)
  end, 3, 1, 0, false)
  print("\231\164\190\228\186\164\229\164\167\229\142\133-\229\174\154\230\151\182\229\153\168\231\155\145\229\144\172 teamTipsSched=", self.teamTipsSched)
end

function SocialHallCtrl:SetAllFriendListCount()
  local friendUins, friends = self.model:GetFriends()
  self.view:SetListCount(LIST_NAMES.allFriend, #friends)
end

function SocialHallCtrl:AllFriendListItemRenderer(comp, idx, obj)
  local friendUins, friends = self.model:GetFriends()
  self.view:AllFriendListItemRenderer(obj, idx, friends[idx])
end

function SocialHallCtrl:OnAddFriendToChatList(idx)
  local friendUins, friends = self.model:GetFriends()
  local friendInfo = friends[idx]
  GetInst("SocialHallDataMgr"):GetChannleMsg(self.define.channleKeys.FRIEND, friendInfo.uin, false, true)
  self:SetFriendList()
  self.view:SetAllFriendVisible(false)
  GetInst("SocialHallDataMgr"):ReportEvent("SOCIA_HALL_CHAT", "FriendChatAddUser", "click", {
    cid = tostring(G_GetFromMapid()),
    standby1 = friendInfo.uin
  })
end

function SocialHallCtrl:UpdateFriends()
  self.model:UpdateFriends()
end

function SocialHallCtrl:GetReportCommonTb()
  local worldPlayerCount = SurviveGame_GetCacheData("SocialWorldPlayerNum") or 0
  local idxlist, uinlist = self.model:GetChannleFriend()
  local teamupSer = GetInst("TeamupService")
  local teamPlayerCount = teamupSer:GetMemberNum()
  local curMemberCnt = ClientCurGame and ClientCurGame.getNumPlayerBriefInfo and ClientCurGame:getNumPlayerBriefInfo() + 1 or 1
  local channle_idx = self.view.widgets.channles_ctr:getSelectedIndex()
  local eventTb = {}
  eventTb.standby1 = self.reportTabName[channle_idx + 1]
  eventTb.standby2 = #idxlist - 1
  eventTb.standby3 = worldPlayerCount
  eventTb.standby4 = curMemberCnt
  eventTb.standby5 = teamPlayerCount
  return eventTb
end

function SocialHallCtrl:OnClick_BtnTranslate(btnObj, itemMsg, idx)
  print("SocialHallCtrl:OnClick_BtnTranslate", btnObj, table.tostring(itemMsg))
  self.view:PlayChatTranslateCircle(btnObj)
  local msgText = itemMsg.text or itemMsg.content
  if msgText and msgText ~= "" then
    if itemMsg.usingTranslate == true then
      itemMsg.usingTranslate = false
      self:RefreshChatList()
      self.view:StopChatTranslateCircle(btnObj)
    elseif itemMsg.usingTranslate == false and itemMsg.translateContent then
      itemMsg.usingTranslate = true
      self:RefreshChatList()
      self.view:StopChatTranslateCircle(btnObj)
    else
      self:TranslateChatMsg(msgText, idx, function(transText)
        self.view:StopChatTranslateCircle(btnObj)
        if not transText then
          print("SocialHallCtrl:OnClick_BtnTranslate trans callback not transText")
          return
        end
        local currentChannel = self.model:GetCurrentChannle()
        GetInst("SocialHallDataMgr"):ResetChatMsgTranslateData(transText, itemMsg, idx, currentChannel)
        itemMsg.usingTranslate = true
        self:RefreshChatList()
      end)
    end
  else
    print("SocialHallCtrl:OnClick_BtnTranslate msgText is empty", msgText)
  end
end

function SocialHallCtrl:TranslateChatMsg(msgText, idx, callback)
  threadpool:work(function()
    msgText = string.gsub(msgText, "\"", "")
    local currentLangId = get_game_lang()
    local text = gFunc_Language_Translate(msgText, currentLangId)
    if text and not string.find(text, "^[ ]*$") then
      if callback then
        callback(text)
      end
    elseif callback then
      callback(nil)
    end
  end)
end

function SocialHallCtrl:RefreshChatList()
  local index3 = self.view:GetListFirstChildInView(self.define.listNames.maxChat)
  self:SetMaxChatListContent(true)
  print("SocialHallCtrl:RefreshChatList index:", index3)
  self.view:SetListScrollToView(self.define.listNames.maxChat, index3)
end

function SocialHallCtrl:PhraseBubbleSelect(talkText)
  self:DoChatSend(talkText)
end
