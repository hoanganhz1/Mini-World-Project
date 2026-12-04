local MessageCenterCtrl = Class("MessageCenterCtrl", ClassList.UIBaseCtrl)

function MessageCenterCtrl:Create(param)
  return ClassList.MessageCenterCtrl.new(param)
end

function MessageCenterCtrl:Init(param)
  self.super:Init(param)
  self.define.pageType = {
    SYS_MSG = 3,
    INTER_MSG = 4,
    MAIL = 5
  }
  self.define.EVENT_NAME_LIST = {
    {
      eventName = "MessageCenter_Mail_NoMails",
      handler = function(context)
        local paramData = context:GetParamData()
        local strdata = paramData.data
        local ret, data = pcall(JSON.decode, JSON, strdata)
        if ret then
          self:SetNoneMessage(data[1], data[2])
        end
      end
    },
    {
      eventName = "MessageCenter_Mail_UpdateTabs",
      handler = function()
        self:UpdateTabReds()
      end
    },
    {
      eventName = "ON_ENTER_SURVIVE_GAME",
      handler = function()
        self:CloseBtnClick()
      end
    }
  }
  self.eventHandlers = {}
end

function MessageCenterCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.rootNode = self.view.root
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.rootNode:SetFrameStrata(FS_MEDIUM)
  self.rootNode:SetFrameLevel(699)
end

function MessageCenterCtrl:RegisterEvents()
  self:UnregisterEvents()
  for k, eventItem in pairs(self.define.EVENT_NAME_LIST) do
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

function MessageCenterCtrl:UnregisterEvents()
  for eventName, handler in pairs(self.eventHandlers) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
end

function MessageCenterCtrl:Refresh()
  self.super:Refresh()
  self.view:FitEdgeScreen()
  self:InitSubNode()
  self:SetTabListCount()
  self:RegisterEvents()
  self:ChangeSubPage(1)
  self:MsgRequestSecTabMsgList()
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_TOP_2", "-", "view")
end

function MessageCenterCtrl:Reset()
  self.super:Reset()
  if self.msgCtrl then
    self.msgCtrl:Reset()
  end
  self:UnregisterEvents()
  MiniUI_Mail.CloseUI()
  MiniUI_MailTips.CloseUI()
  MiniUI_MsgDetailFrame.CloseUI()
  UpdateMiniLobbyFrameMailRedTag()
  GetInst("MessageCenterDataMgr"):WriteFile()
end

function MessageCenterCtrl:CloseBtnClick()
  GetInst("MiniUIManager"):CloseUI("MessageCenterAutoGen", true)
end

function MessageCenterCtrl:FGUIHandleEvent(eventName)
  if eventName == "MSG_CENTER_NONE_MAIL" then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("MessageCenter")
    if ctrl then
      ctrl:SetNoneMessage(1, 1)
    end
  end
end

function MessageCenterCtrl:InitSubNode()
  if not self.msgCtrl then
    self.msgCtrl = self:CreateCtrl("MsgGroupAutoGen", self.view.widgets.msgGroup)
    self.msgCtrl:Refresh()
  end
end

function MessageCenterCtrl:SettingBtnClick()
  GetInst("MiniUIManager"):OpenUI("MessageOption", "miniui/miniworld/MessageCenter", "MessageOptionAutoGen", {
    fullScreen = {Type = "IgnoreEdge"}
  })
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_TOP_2", "MessageSetup", "click")
end

function MessageCenterCtrl:SetTabListCount()
  local list = self.model:GetTabListItem()
  self.view:SetMapTags(#list)
end

function MessageCenterCtrl:TabListItemRenderer(comp, idx, obj)
  local luaIdx = idx + 1
  local itemData = self.model:GetTabListItemByIndex(luaIdx)
  if not itemData then
    return
  end
  self.view:OnTabListItemRenderer(luaIdx, obj, itemData, self.model:GetTabListSelIdx())
  if not self.model:CheckTabReport(itemData.typeIdx) then
    GetInst("MessageCenterDataMgr"):ReportEvent("TAB_CONTENT_2", "OneLevTab", "view", {
      standby1 = itemData.title
    })
  end
end

function MessageCenterCtrl:ChangeSubPage(idx)
  if self.model:GetTabListSelIdx() == idx then
    return
  end
  local itemData = self.model:GetTabListItemByIndex(idx)
  self.view:SetGroupShow(itemData.group)
  self.model:SetTabListSelIdx(idx)
  self:UpdateTabReds()
  local nType = itemData.typeIdx
  GetInst("MessageCenterDataMgr"):ReportEvent("TAB_CONTENT_2", "OneLevTab", "click", {
    standby1 = itemData.title
  })
  self:SetNoneMessage(2, 0)
  MiniUI_Mail.CloseUI()
  if self.msgCtrl then
    self.msgCtrl:UnregisterEvents()
  end
  if nType == self.define.pageType.MAIL then
    MiniUI_Mail.ShowUI(self.view.widgets.mailGroup)
  elseif nType == self.define.pageType.SYS_MSG then
    if self.msgCtrl then
      self.msgCtrl:SetMsgListItemTemplate(nType)
    end
  elseif nType == self.define.pageType.INTER_MSG and self.msgCtrl then
    self.msgCtrl:SetMsgListItemTemplate(nType)
  end
end

function MessageCenterCtrl:BtnTipsClick()
  if ns_version and check_apiid_ver_conditions(ns_version.lua_crash_test_cfg) then
    local player = UIActorBodyManager:getAvatarBody(97, false)
    threadpool:delay(1, function()
      player:resetPos()
    end)
    return
  end
  MiniUI_MailTips.ShowUI()
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_TOP_2", "MessageTips", "click")
end

function MessageCenterCtrl:SetNoneMessage(nType, idx)
  local tContent = {
    GetS(4092),
    GetS(9310001)
  }
  self.view:SetNoMsgShow(idx)
  self.view:SetNoneTitle(tContent[nType])
end

function MessageCenterCtrl:MsgRequestSecTabMsgList()
  threadpool:work(function()
    GetInst("MessageCenterDataMgr"):RequestTabMsgNewsCount(nil, function()
      local channels = GetInst("MessageCenterDataMgr"):GetEnableTabMsgNewsChannel(true)
      for i, v in ipairs(channels) do
        local channel_newsCount = GetInst("MessageCenterDataMgr"):GetChannelNewsCount(v)
        if 0 < channel_newsCount then
          GetInst("MessageCenterDataMgr"):RequestChannelMsgIDList(v, function()
          end)
        else
          GetInst("MessageCenterDataMgr"):RequestChannelHistoryMsgIDList(v, getServerTime(), function()
          end)
        end
      end
    end)
  end)
end

function MessageCenterCtrl:UpdateTabReds()
  self:SetTabListCount()
end
