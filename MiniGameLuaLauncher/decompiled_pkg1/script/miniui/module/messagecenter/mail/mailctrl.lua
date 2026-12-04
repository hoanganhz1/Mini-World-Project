local MailCtrl = Class("MailCtrl", ClassList.UIBaseCtrl)

function MailCtrl:Create(param)
  return ClassList.MailCtrl.new(param)
end

function MailCtrl:Init(param)
  self.super:Init(param)
  self.define.MAILBOX_STATE = {EMPTY = 0, MAIL_LIST = 1}
  self.define.strHLFontColor = "#cFA7A0F"
  self.define.MAX_TITLE_LENGTH = 15
  self.define.MAIL_ALPHA = {READED = 0.5, NOT_READ = 1}
  self.define.MAIL_LIST_STYLE = {TEXT = 0, ATTACH = 1}
  self.define.TAB_STATE = {UNSEL = 0, SEL = 1}
end

function MailCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function MailCtrl:Refresh()
  self.super:Refresh()
  self:RegisterEvents()
  self:MessageCenter_MsgDetalList_Refresh()
  self.view:AdaptParrentNodeSize()
end

function MailCtrl:Reset()
  self.super:Reset()
  self:UnregisterEvents()
end

function MailCtrl:RegisterEvents()
  self.eventHandlers = {}
  self.define.EVENT_NAME_LIST = {
    "MessageCenter_Mail_OnUpdateMailList",
    "MessageCenter_Mail_OnTakeMailItems",
    "MessageCenter_Mail_OnUpdateOneKeyTakeState",
    "MessageCenter_MsgDetalList_Refresh",
    "MessageCenter_Msg_UpdateTabs",
    "MessageCenter_Mail_OnUpdateOneKeyReadState"
  }
  for k, eventName in pairs(self.define.EVENT_NAME_LIST) do
    SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
    local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
      local param = context:GetParamData()
      if self[eventName] then
        return self[eventName](self, param)
      end
    end)
    self.eventHandlers[eventName] = handler
  end
end

function MailCtrl:UnregisterEvents()
  for eventName, handler in pairs(self.eventHandlers) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
end

function MailCtrl:Listview_mailItemRenderer(comp, idx, obj)
  idx = idx + 1
  local maildata = self.model:GetMailData(idx)
  self.view:TableCellAtIndex(comp, idx, obj, maildata)
end

function MailCtrl:Btn_oneKeyTakeClick()
  threadpool:work(function()
    MailFrameMailOneKeyTakeBtn_OnClick()
  end)
  GetInst("MessageCenterDataMgr"):ReportEvent("COMMEN_FEATURE_2", "AllRead", "click", {
    standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType())
  })
end

function MailCtrl:Btn_oneKeyReadClick()
  local mails = GetMailList()
  for k, v in pairs(mails) do
    if v.have_read == false then
      SetMailReaded(v)
    end
  end
  self.view:UpdateMailList()
end

function MailCtrl:Btn_oneKeyDelClick()
  threadpool:work(function()
    MailFrameMailOneKeyDeleteBtn_OnClick()
  end)
end

function MailCtrl:Listview_mailTabOnItemClick(obj, context)
  local cell = tolua.cast(context:getData(), "miniui.GComponent")
  local idx = obj:childIndexToItemIndex(obj:getChildIndex(cell)) + 1
  self.view:SetMailTabListReportEnabled(false)
  self.view:SelectMailByIdx(idx)
  self.view:SetMailTabListReportEnabled(true)
  if mailservice.USE_DEBUG_DATA then
    return
  end
  local maildata = GetCurMail()
  if not maildata then
    return
  end
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "MailCard", "click", {
    standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(5),
    standby2 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType()),
    standby3 = nil,
    standby4 = GetMailTitle(maildata),
    standby5 = maildata.id
  })
end

function MailCtrl:MessageCenter_Mail_OnUpdateMailList()
  self.view:RefreshMailTab()
  self.view:UpdateMailList()
  UpdateMiniLobbyFrameMailRedTag()
end

function MailCtrl:MessageCenter_Mail_OnTakeMailItems()
  self.view:SetMailTabListReportEnabled(false)
  self:MessageCenter_Mail_OnUpdateMailList()
  self.view:SetMailTabListReportEnabled(true)
end

function MailCtrl:MessageCenter_Mail_OnUpdateOneKeyTakeState(params)
  self.view:UpdateOneKeyTakeState(params.isEnabled)
end

function MailCtrl:MessageCenter_Mail_OnUpdateOneKeyReadState(params)
  self.view:UpdateOneKeyReadState(params.isEnabled)
end

function MailCtrl:MessageCenter_MsgDetalList_Refresh()
  if mailservice.USE_DEBUG_DATA then
    mailservice.mails = self.model:GetMailDatas()
  else
    TransferMsgToMailDataList()
  end
  SortListMail()
  ClassifyMailList()
  self:MessageCenter_Mail_OnUpdateMailList()
end

function MailCtrl:MailListPullUpRelease()
  local msglist = GetInst("MessageCenterDataMgr"):GetChannelMsgList(GetSelectMailType())
  if not msglist or #msglist <= 0 then
    return
  end
  local lastPullDataTime = msglist[#msglist].createtime or 0
  GetInst("MessageCenterDataMgr"):RequestChannelHistoryMsgIDList(GetSelectMailType(), lastPullDataTime, function()
    self:MessageCenter_MsgDetalList_Refresh()
  end)
end

function MailCtrl:MailListPullDownRelease()
  GetInst("MessageCenterDataMgr"):RequestChannelMsgIDList(GetSelectMailType(), function()
    self:MessageCenter_MsgDetalList_Refresh()
  end)
end

function MailCtrl:Btn_tabSystemClick(obj, context)
  SetSelectMailType(mailservice.MAIL_TYPE.MAIL_SYSTEM)
  self:MessageCenter_MsgDetalList_Refresh()
  GetInst("MessageCenterDataMgr"):ReportEvent("TAB_CONTENT_2", "SndLevTab", "click", {
    standby1 = GetS(4080),
    standby2 = GetS(181001)
  })
end

function MailCtrl:Btn_tabFriendClick(obj, context)
  SetSelectMailType(mailservice.MAIL_TYPE.MAIL_FRIEND)
  self:MessageCenter_MsgDetalList_Refresh()
  GetInst("MessageCenterDataMgr"):ReportEvent("TAB_CONTENT_2", "SndLevTab", "click", {
    standby1 = GetS(4080),
    standby2 = GetS(181002)
  })
end

function MailCtrl:MessageCenter_Msg_UpdateTabs()
  self.view:RefreshMailTab()
end
