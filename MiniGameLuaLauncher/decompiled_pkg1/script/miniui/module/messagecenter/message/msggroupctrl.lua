local MsgGroupCtrl = Class("MsgGroupCtrl", ClassList.UIBaseCtrl)

function MsgGroupCtrl:Create(param)
  return ClassList.MsgGroupCtrl.new(param)
end

function MsgGroupCtrl:Init(param)
  self.super:Init(param)
  self.define.pageType = {SYS_MSG = 3, INTER_MSG = 4}
  self.define.templateCfg = {
    [self.define.pageType.SYS_MSG] = {
      common = "ui://777hd5uqp0yua"
    },
    [self.define.pageType.INTER_MSG] = {
      common = "ui://777hd5uqd3m3r",
      receiveGift = "ui://777hd5uqeu7s2c"
    }
  }
  self.define.channels = {receiveGift = 10005}
  self.define.PlayerInfoCard_LifeTag = "MsgGroupCtrl"
  self.define.EVENT_NAME_LIST = {
    {
      eventName = "MessageCenter_Msg_UpdateTabs",
      handler = function()
        self:SetMsgGroupTabList()
      end
    }
  }
  self.eventHandlers = {}
end

function MsgGroupCtrl:Start()
  self.super:Start()
  self.eventHandlers = {}
  self.view:InitView()
end

function MsgGroupCtrl:Refresh()
  self.super:Refresh()
  self:RegisterEvents()
  self.view:SetMsgListVirtual()
end

function MsgGroupCtrl:Reset()
  self.super:Reset()
  self:UnregisterEvents()
end

function MsgGroupCtrl:RegisterEvents()
  self:UnregisterEvents()
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local eventNameList = {
    {
      eventName = "MessageCenter_Msg_UpdateTabs",
      handler = function()
        self:SetMsgGroupTabList()
      end
    },
    {
      eventName = infoCardMgr and infoCardMgr:CreateSandboxEvent(infoCardMgr.def_coreEvt.FuncBtn_Click, self.define.PlayerInfoCard_LifeTag) or "",
      handler = function(context)
        if self.view and not tolua.isnull(self.view.root) and context then
          local paramData = context:GetParamData()
          self:SandboxHandler_PlayerInfoCard_FuncBtnClick(paramData)
        end
      end
    },
    {
      eventName = "MessageCenter_MsgDetalList_Refresh",
      handler = function()
        self:SetMsgList()
      end
    }
  }
  for k, eventItem in pairs(eventNameList) do
    local eventName = eventItem.eventName
    local eventCall = eventItem.handler
    SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
    local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
      if eventCall then
        eventCall(context)
      end
    end)
    self.eventHandlers[eventName] = handler
  end
end

function MsgGroupCtrl:UnregisterEvents()
  for eventName, handler in pairs(self.eventHandlers) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  if infoCardMgr then
    infoCardMgr:DestroySandboxEvent(infoCardMgr.def_coreEvt.FuncBtn_Click, self.define.PlayerInfoCard_LifeTag)
  end
end

function MsgGroupCtrl:SandboxHandler_PlayerInfoCard_FuncBtnClick(paramData)
  paramData = paramData or {}
  if paramData.btnType == GetInst("PlayerInfoCardMgr").def_funcBtn.PlayerCenter then
    self:Jump2PlayerCenter(paramData.uin)
  end
end

function MsgGroupCtrl:Jump2PlayerCenter(uin)
  OpenNewPlayerCenter(uin)
  GetInst("MiniUIManager"):GetCtrl("MessageCenter"):CloseBtnClick()
end

function MsgGroupCtrl:FGUIHandleEvent(eventName)
end

function MsgGroupCtrl:ReadAllBtnClick()
  local channle_id = self.model:GetCurPageID()
  GetInst("MessageCenterDataMgr"):SetChannelMsgAllRead(channle_id)
  SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_MsgDetalList_Refresh", MNSandbox.SandboxContext())
  GetInst("MessageCenterDataMgr"):DispatcherEventUpdateTabs()
  local standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetTopTabIdx())
  local standby2 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetCurPageID())
  GetInst("MessageCenterDataMgr"):ReportEvent("COMMEN_FEATURE_2", "AllRead", "click", {standby1 = standby1, standby2 = standby2})
end

function MsgGroupCtrl:DelReadBtnClick()
  local tips = string.format(GetS(9310018), GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetCurPageID()))
  MessageBox(28, tips, function(btn)
    if btn == "left" then
      local channle_id = self.model:GetCurPageID()
      local channle_read_ids = GetInst("MessageCenterDataMgr"):GetChannelAllReadIds(channle_id)
      self:OnDeleteMsgs(channle_id, channle_read_ids)
      local standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetTopTabIdx())
      local standby2 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetCurPageID())
      local standby3, standby4
      GetInst("MessageCenterDataMgr"):ReportEvent("COMMEN_FEATURE_2", "DeleteHasRead", "click", {
        standby1 = standby1,
        standby2 = standby2,
        standby3 = standby3,
        standby4 = standby4
      })
    elseif btn == "right" then
    end
  end)
end

function MsgGroupCtrl:SetMsgGroupTabList()
  local count = self.model:GetMsgTitleCount()
  self.view:SetMsgGroupTabList(count)
end

function MsgGroupCtrl:MsgGroupTabListItemRenderer(comp, idx, obj)
  local luaIdx = idx + 1
  local itemData = self.model:GetPageTabItemDataByIndex(luaIdx)
  if not itemData then
    return
  end
  self.view:OnMsgGroupTabListItemRenderer(luaIdx, obj, itemData, self.model:GetCurPageIdx())
  local standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetTopTabIdx())
  local standby2 = GetInst("MessageCenterDataMgr"):GetTabTitle(itemData.title_id)
  GetInst("MessageCenterDataMgr"):ReportEvent("TAB_CONTENT_2", "SndLevTab", "view", {standby1 = standby1, standby2 = standby2})
end

function MsgGroupCtrl:MsgGroupTabListItemClickEvent(idx)
  local nType = self.model:GetTopTabIdx()
  self.view:SetMsgListItemTemplate(self.define.templateCfg[nType].common)
  local itemData = self.model:GetPageTabItemDataByIndex(idx)
  if nType == self.define.pageType.INTER_MSG and itemData.title_id == self.define.channels.receiveGift then
    self.view:SetMsgListItemTemplate(self.define.templateCfg[nType].receiveGift)
  end
  self.model:SetCurPageIdx(idx)
  SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Msg_UpdateTabs", MNSandbox.SandboxContext())
  self.model:SetCurPageID(itemData.title_id)
  self:SetMsgList(true)
  local standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetTopTabIdx())
  local standby2 = GetInst("MessageCenterDataMgr"):GetTabTitle(itemData.title_id)
  GetInst("MessageCenterDataMgr"):ReportEvent("TAB_CONTENT_2", "SndLevTab", "click", {standby1 = standby1, standby2 = standby2})
end

function MsgGroupCtrl:MsgListPullUpRelease()
  local page = self.model:GetCurPageID()
  local msglist = GetInst("MessageCenterDataMgr"):GetChannelMsgList(page)
  if #msglist <= 0 then
    return
  end
  GetInst("MessageCenterDataMgr"):RequestChannelHistoryMsgIDList(page, msglist[#msglist].ts, function()
  end)
end

function MsgGroupCtrl:MsgListPullDownRelease()
  local page = self.model:GetCurPageID()
  GetInst("MessageCenterDataMgr"):RequestChannelMsgIDList(page, function()
  end)
end

function MsgGroupCtrl:SetMsgListItemTemplate(nType, nPage)
  if self.define.templateCfg[nType] then
    self:RegisterEvents()
    self.model:SetTopTabIdx(nType)
    self.model:SetreSortValue(true)
    self:MsgGroupTabListItemClickEvent(nPage or 1)
    UpdateMiniLobbyFrameMailRedTag()
  end
end

function MsgGroupCtrl:SetMsgList(bScrollTop)
  local page = self.model:GetCurPageID()
  local msglist = GetInst("MessageCenterDataMgr"):GetChannelMsgList(page)
  self.view:SetMsgList(#msglist, bScrollTop)
  local ret, jsonStr = pcall(JSON.encode, JSON, {
    2,
    #msglist <= 0 and 1 or 0
  })
  SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Mail_NoMails", MNSandbox.SandboxContext():SetData_String("data", jsonStr))
end

function MsgGroupCtrl:MsgListItemRenderer(comp, idx, obj)
  local luaIdx = idx + 1
  local msgData = self.model:GetPageListMsgItemIndex(luaIdx)
  if not msgData then
    return
  end
  local pageType = self.model:GetTopTabIdx()
  if pageType == self.define.pageType.SYS_MSG then
    self:MsgListSysItemRender(luaIdx, obj, msgData)
  elseif pageType == self.define.pageType.INTER_MSG then
    self:MsgListInterItemRender(luaIdx, obj, msgData)
  end
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "MailCard", "view", self:GetMsgDetailReportParams(msgData))
end

function MsgGroupCtrl:MsgListSysItemRender(idx, sender, msgData)
  sender = tolua.cast(sender, "miniui.GComponent")
  if not msgData.title and msgData.extra and msgData.extra.loadstringId then
    ParseMailMultiLangContent(msgData, msgData.extra.loadstringId)
  end
  local bReadState = GetInst("MessageCenterDataMgr"):GetChannelMsgRead(self.model:GetCurPageID(), msgData.id)
  self.view:OnMsgListItemRenderer(idx, sender, msgData, bReadState)
  local backBtn = sender:getChild("backBtn")
  self:RigisterClickEvent(backBtn, nil, function()
    local param = {
      channel = self.model:GetCurPageID(),
      index = idx,
      data = msgData,
      deleteCall = function(channel, id)
        self:OnDeleteMsgs(channel, {id})
      end,
      updatelistCall = function()
        SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_MsgDetalList_Refresh", MNSandbox.SandboxContext())
      end,
      reportParam = self:GetMsgDetailReportParams(msgData)
    }
    MiniUI_MsgDetailFrame.ShowUI("message", param)
    self:SetMsgRead(sender, msgData.id)
    GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "MailCard", "click", self:GetMsgDetailReportParams(msgData))
  end)
end

function MsgGroupCtrl:MsgListInterItemRender(idx, sender, msgData)
  sender = tolua.cast(sender, "miniui.GComponent")
  local nType = self.model:GetTopTabIdx()
  local itemData = self.model:GetPageTabItemDataByIndex(self.model:GetCurPageIdx())
  if nType == self.define.pageType.INTER_MSG and itemData and itemData.title_id == 10005 then
    self:InterMsgReceiveGiftItemRender(idx, sender, msgData)
  else
    self:InterMsgCommonItemRender(idx, sender, msgData)
  end
end

function MsgGroupCtrl:InterMsgReceiveGiftItemRender(idx, sender, msgData)
  local bReadState = GetInst("MessageCenterDataMgr"):GetChannelMsgRead(self.model:GetCurPageID(), msgData.id)
  self.view:OnMsgListInterGiftItemRenderer(idx, sender, msgData, bReadState)
  local backBtn = sender:getChild("backBtn")
  self:RigisterClickEvent(backBtn, nil, function()
    self:SetMsgRead(sender, msgData.id)
    local sender_uin = tonumber(msgData.extra.sender)
    InteractiveBtn_OnClick()
    local fridsData = friendservice.myfriends
    for k, v in pairs(fridsData) do
      if v.uin == tonumber(sender_uin) then
        FriendChat_OpenFrame(false, FriendMgr.ChatFrame_Tab_Friend, v)
        MiniUI_MessageCneter.CloseUI()
        break
      end
    end
    if msgData.extra then
      GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "MailCard", "click", {
        standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetTopTabIdx()),
        standby2 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetCurPageID()),
        standby3 = msgData.tag and GetInst("MessageCenterDataMgr"):GetTabTitle(msgData.tag),
        standby4 = msgData.title,
        standby5 = msgData.id,
        standby6 = msgData.extra and msgData.extra.template_id
      })
    end
  end)
  local headBtn = sender:getChild("headBtn")
  self:RigisterClickEvent(headBtn, nil, function()
    self:HeadBtnObjOnClick(headBtn, tonumber(msgData.extra.sender))
  end)
  local moreBtn = sender:getChild("moreBtn")
  self:RigisterClickEvent(moreBtn, nil, function()
    local moreCtrl = sender:getController("moreCtrl")
    local curIdx = moreCtrl:getSelectedIndex()
    local nextIdx = curIdx == 0 and 1 or 0
    moreCtrl:setSelectedIndex(nextIdx)
    GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "ThreePointsButton", "click", {
      standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetTopTabIdx()),
      standby2 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetCurPageID()),
      standby3 = msgData.tag and GetInst("MessageCenterDataMgr"):GetTabTitle(msgData.tag),
      standby4 = msgData.title,
      standby5 = msgData.id,
      standby6 = msgData.extra and msgData.extra.template_id
    })
  end)
  local moreComp = sender:getChild("moreComp")
  local deleteBtn = moreComp:getChild("deleteBtn")
  self:RigisterClickEvent(deleteBtn, nil, function()
    MessageBox(28, GetS(9310020), function(btn)
      if btn == "left" then
        local moreCtrl = sender:getController("moreCtrl")
        moreCtrl:setSelectedIndex(0)
        self:OnDeleteMsgs(self.model:GetCurPageID(), {
          msgData.id
        })
      elseif btn == "right" then
      end
    end)
  end)
end

function MsgGroupCtrl:InterMsgCommonItemRender(idx, sender, msgData)
  local bReadState = GetInst("MessageCenterDataMgr"):GetChannelMsgRead(self.model:GetCurPageID(), msgData.id)
  self.view:OnMsgListInterCommonItemRenderer(idx, sender, msgData, bReadState)
  local backBtn = sender:getChild("backBtn")
  self:RigisterClickEvent(backBtn, nil, function()
    self:SetMsgRead(sender, msgData.id)
    if msgData.extra then
      local extType = msgData.extra.type
      local map_id = msgData.extra.map_id
      local tComment_id = {
        comment1_id = msgData.extra.comment1_id,
        comment2_id = msgData.extra.comment2_id
      }
      if extType then
        if extType == 1 then
          if map_id then
            ShowMiniWorksMapDetailByMapID(map_id, {msgParam = tComment_id})
          end
        elseif extType == 2 then
          if map_id then
            ShowMiniWorksMapDetailByMapID(map_id, {msgParam = tComment_id})
          end
        elseif extType == 3 then
          if map_id then
            ShowMiniWorksMapDetailByMapID(map_id, {msgParam = tComment_id})
          end
        elseif extType == 4 then
          if map_id then
            ShowMiniWorksMapDetailByMapID(map_id, {msgParam = tComment_id})
          end
        elseif extType == 5 then
          if map_id then
            ShowMiniWorksMapDetailByMapID(map_id, {msgParam = tComment_id})
          end
        elseif extType == 6 then
          if map_id then
            ShowMiniWorksMapDetailByMapID(map_id, {msgParam = tComment_id})
          end
        elseif extType == 100 and map_id then
          ShowMiniWorksMapDetailByMapID(map_id, {msgParam = tComment_id})
        end
        GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "MailCard", "click", {
          standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetTopTabIdx()),
          standby2 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetCurPageID()),
          standby3 = msgData.tag and GetInst("MessageCenterDataMgr"):GetTabTitle(msgData.tag),
          standby4 = msgData.title,
          standby5 = msgData.id,
          standby6 = msgData.extra and msgData.extra.template_id
        })
      end
    end
  end)
  local headBtn = sender:getChild("headBtn")
  self:RigisterClickEvent(headBtn, nil, function()
    self:HeadBtnObjOnClick(headBtn, msgData.send)
  end)
  local moreBtn = sender:getChild("moreBtn")
  self:RigisterClickEvent(moreBtn, nil, function()
    local moreCtrl = sender:getController("moreCtrl")
    local curIdx = moreCtrl:getSelectedIndex()
    local nextIdx = curIdx == 0 and 1 or 0
    moreCtrl:setSelectedIndex(nextIdx)
    GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "ThreePointsButton", "click", {
      standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetTopTabIdx()),
      standby2 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetCurPageID()),
      standby3 = msgData.tag and GetInst("MessageCenterDataMgr"):GetTabTitle(msgData.tag),
      standby4 = msgData.title,
      standby5 = msgData.id,
      standby6 = msgData.extra and msgData.extra.template_id
    })
  end)
  local moreComp = sender:getChild("moreComp")
  local deleteBtn = moreComp:getChild("deleteBtn")
  local deleteText = deleteBtn:getChild("title")
  local str = "<img src='ui://wxmku8b8efqjff'>   %s"
  deleteText:setText(string.format(str, GetS(55609)))
  self:RigisterClickEvent(deleteBtn, nil, function()
    MessageBox(28, GetS(9310020), function(btn)
      if btn == "left" then
        local moreCtrl = sender:getController("moreCtrl")
        moreCtrl:setSelectedIndex(0)
        self:OnDeleteMsgs(self.model:GetCurPageID(), {
          msgData.id
        })
      elseif btn == "right" then
      end
    end)
  end)
end

function MsgGroupCtrl:HeadBtnObjOnClick(headBtn, uin)
  if uin and 0 < uin and headBtn then
    local infoCardMgr = GetInst("PlayerInfoCardMgr")
    infoCardMgr:ShowByParamFguiObj({
      lifeTag = self.define.PlayerInfoCard_LifeTag,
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
          type = infoCardMgr.def_funcBtn.SendGift,
          hock = false
        }
      },
      showRoleLabel = true,
      fromPage = infoCardMgr.def_fromPage.MessageGroup
    }, headBtn, infoCardMgr.def_direction.right, {x = 0, y = 0})
  end
end

function MsgGroupCtrl:ToPlayerInfoDetail(uin, aligPos, rect)
  local sendInfo = GetInst("MessageCenterDataMgr"):GetUserinfo(uin)
  local profile = sendInfo.profile
  if profile and next(profile) then
    local userinfo = {}
    userinfo.name = profile.RoleInfo and profile.RoleInfo.NickName
    userinfo.uin = profile.uin
    userinfo.model = profile.RoleInfo and profile.RoleInfo.Model
    userinfo.skin = profile.RoleInfo and profile.RoleInfo.SkinID or 0
    userinfo.hasAvatar = profile.RoleInfo and profile.RoleInfo.HasAvatar or 0
    userinfo.frameid = profile.head_frame_id
    userinfo.aligPos = aligPos
    userinfo.rangeRect = rect
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/userInfoInteract"
    })
    GetInst("MiniUIManager"):OpenUI("main_userinfocard", "miniui/miniworld/userInfoInteract", "main_userinfocardAutoGen", userinfo)
  end
end

function MsgGroupCtrl:SetMsgRead(node, id)
  GetInst("MessageCenterDataMgr"):SetChannelMsgRead(self.model:GetCurPageID(), id)
  self.view:SetMsgReadUi(node, true)
end

function MsgGroupCtrl:OnDeleteMsgs(channle_id, ids, call)
  local deleteCount = #ids
  local copm_id = "Delete"
  if 1 < deleteCount then
    copm_id = "AllDelete"
  end
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", copm_id, "click", {
    standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetTopTabIdx()),
    standby2 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetCurPageID())
  })
  GetInst("MessageCenterDataMgr"):RequestChannelMsgDelete(channle_id, ids, function()
    SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_MsgDetalList_Refresh", MNSandbox.SandboxContext())
    GetInst("MessageCenterDataMgr"):DispatcherEventUpdateTabs()
    if call then
      call()
    end
  end, function(result)
    local state = result and "success" or "failed"
    GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", copm_id, state, {
      standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetTopTabIdx()),
      standby2 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetCurPageID())
    })
  end)
end

function MsgGroupCtrl:GetMsgDetailReportParams(msgData)
  return {
    standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetTopTabIdx()),
    standby2 = GetInst("MessageCenterDataMgr"):GetTabTitle(self.model:GetCurPageID()),
    standby3 = msgData.tag and GetInst("MessageCenterDataMgr"):GetTabTitle(msgData.tag),
    standby4 = msgData.title,
    standby5 = msgData.id,
    standby6 = msgData.extra and msgData.extra.template_id
  }
end
