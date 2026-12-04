local MailView = Class("MailView", ClassList.UIBaseView)

function MailView:Create(param)
  return ClassList.MailView.new(param)
end

function MailView:Init(param)
  self.super:Init(param)
end

function MailView:InitView()
  self.ctrl_mailbox = self.root:getController("mailbox_state")
  self.widgets.lbl_noMailText = self.root:getChild("lbl_noMailText")
  self.widgets.btn_oneKeyTake:setTitle(GetS(21211))
  self.widgets.btn_oneKeyDel:setTitle(GetS(181012))
  self.widgets.btn_oneKeyRead:setTitle(GetS(55601))
  self:SetMailTabListReportEnabled(true)
  self.widgets.listview_mail:setVirtual()
  self.ctrl_tabSys = self.widgets.btn_tabSystem:getController("selStatus")
  self.ctrl_tabFriend = self.widgets.btn_tabFriend:getController("selStatus")
end

function MailView:SetMailTabListReportEnabled(bool)
  self.can_report_maillist_view = bool
end

function MailView:SetMailboxState(state)
  self.ctrl_mailbox:setSelectedIndex(state)
end

function MailView:Refresh()
  standReportEvent("30", "MAIL_TOP", "-", "view")
end

function MailView:SelectMailByIdx(idx)
  SetCurMailIdx(idx)
  SetMailReaded(GetCurMail())
  self:UpdateMailList()
  local param = {
    channel = GetSelectMailType()
  }
  MiniUI_MsgDetailFrame.ShowUI("mail", param)
  SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Mail_UpdateTabs", MNSandbox.SandboxContext())
end

function MailView:TableCellAtIndex(comp, idx, obj, maildata)
  if not maildata then
    return
  end
  local cell = tolua.cast(obj, "miniui.GComponent")
  if not cell or tolua.isnull(cell) then
    return
  end
  self:UpdateOneMail(cell, idx)
end

function MailView:UpdateOneMail(mailObj, idx)
  local cell = mailObj
  local maildata = GetMailIndex(idx)
  local ctrl_style = cell:getController("msgType")
  if maildata.items and #maildata.items > 0 then
    local img_icon = cell:getChild("img_itemIcon")
    MiniuiSetItemIcon(maildata.items[1].id, img_icon)
    ctrl_style:setSelectedIndex(self.define.MAIL_LIST_STYLE.ATTACH)
  else
    ctrl_style:setSelectedIndex(self.define.MAIL_LIST_STYLE.TEXT)
  end
  local lbl_title = cell:getChild("lbl_title")
  local strTitle = GetMailTitle(maildata)
  lbl_title:setText(strTitle)
  local desc = GetMailDesc(maildata)
  local lbl_from = cell:getChild("lbl_from")
  lbl_from:setText(desc.strSource)
  local lbl_time = cell:getChild("lbl_sendTime")
  local create_time_str = GetInst("MessageCenterDataMgr"):convertTime(maildata.create_time or 0)
  lbl_time:setText(create_time_str)
  if not maildata.have_read then
    print("")
  end
  local img_dot = cell:getChild("img_dot")
  img_dot:setVisible(not maildata.have_read)
  local bg = cell:getChild("img_bg2")
  if maildata.have_read then
    bg:setColor({
      r = 192,
      g = 192,
      b = 192
    })
  else
    bg:setColor({
      r = 255,
      g = 255,
      b = 255
    })
  end
  local group_received = cell:getChild("group_received")
  group_received:setVisible(maildata.items and #maildata.items > 0 and maildata.have_taken)
  local lbl_validTime = cell:getChild("lbl_validTime")
  lbl_validTime:setText(self:GetCurMailTimeStr(maildata))
  if self.can_report_maillist_view then
    GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "MailCard", "view", {
      standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType()),
      standby2 = nil,
      standby3 = nil,
      standby4 = strTitle,
      standby5 = maildata.id
    })
  end
end

function MailView:RefreshMailTab()
  local mailType = GetSelectMailType()
  self:RefreshTypeMailTab(mailservice.MAIL_TYPE.MAIL_SYSTEM)
  self:RefreshTypeMailTab(mailservice.MAIL_TYPE.MAIL_FRIEND)
  if mailType == mailservice.MAIL_TYPE.MAIL_SYSTEM then
    self:SetTabSysSelected(true)
    self:SetTabFriendSelected(false)
  elseif mailType == mailservice.MAIL_TYPE.MAIL_FRIEND then
    self:SetTabSysSelected(false)
    self:SetTabFriendSelected(true)
  end
  GetInst("MessageCenterDataMgr"):ReportEvent("TAB_CONTENT_2", "SndLevTab", "view", {
    standby1 = GetS(4080),
    standby2 = GetS(181001)
  })
  GetInst("MessageCenterDataMgr"):ReportEvent("TAB_CONTENT_2", "SndLevTab", "view", {
    standby1 = GetS(4080),
    standby2 = GetS(181002)
  })
end

function MailView:RefreshTypeMailTab(mailType)
  local btns = {
    [mailservice.MAIL_TYPE.MAIL_SYSTEM] = self.widgets.btn_tabSystem,
    [mailservice.MAIL_TYPE.MAIL_FRIEND] = self.widgets.btn_tabFriend
  }
  local total1 = 0
  local dataType
  if mailType == mailservice.MAIL_TYPE.MAIL_SYSTEM then
    dataType = NewRedDotConst.E_DataType["MsgCenterC" .. 1]
  elseif mailType == mailservice.MAIL_TYPE.MAIL_FRIEND then
    dataType = NewRedDotConst.E_DataType["MsgCenterC" .. 2]
  end
  if dataType then
    local redDotData = NewRedDotMgr:GetRedDotData(dataType)
    total1 = total1 + redDotData.redDotNum
  end
  local total2 = GetInst("MessageCenterDataMgr"):GetChannelMsgUnReadCount(mailType)
  NewRedDotMgr:UpdateUI(btns[mailType], NewRedDotConst.E_RedDotType.Bubble, total2)
  LogRedDot("\230\182\136\230\129\175\228\184\173\229\191\131-\233\130\174\228\187\182-\230\184\178\230\159\147\228\186\140\231\186\167\233\161\181\231\173\190 mailType=", mailType, ",total1=", total1, ",total2=", total2)
end

function MailView:SetTabSysSelected(bSel)
  self.ctrl_tabSys:setSelectedIndex(bSel and self.define.TAB_STATE.SEL or self.define.TAB_STATE.UNSEL)
end

function MailView:SetTabFriendSelected(bSel)
  self.ctrl_tabFriend:setSelectedIndex(bSel and self.define.TAB_STATE.SEL or self.define.TAB_STATE.UNSEL)
end

function MailView:UpdateMailList()
  if #GetCurMailList() == 0 then
    self:SetMailboxState(self.define.MAILBOX_STATE.EMPTY)
    return
  end
  self:SetMailboxState(self.define.MAILBOX_STATE.MAIL_LIST)
  self.widgets.listview_mail:setNumItems(#GetCurMailList())
  updateOneKeyTakeBtnState()
end

function MailView:UpdateOneKeyTakeState(isEnabled)
  self.widgets.btn_oneKeyTake:setGrayed(not isEnabled)
  self.widgets.btn_oneKeyTake:setTouchable(isEnabled)
  NewRedDotMgr:UpdateUI(self.widgets.btn_oneKeyTake, NewRedDotConst.E_RedDotType.RedDot, isEnabled and 1 or 0)
end

function MailView:UpdateOneKeyReadState(isEnabled)
  self.widgets.btn_oneKeyRead:setGrayed(not isEnabled)
  self.widgets.btn_oneKeyRead:setTouchable(isEnabled)
end

function MailView:GetCurMailTimeStr(maildata)
  if maildata.end_time > 0 then
    local curtime = os.time()
    local remining_hours = (maildata.end_time - curtime) / 3600
    if 0 < remining_hours then
      local days = math.floor(remining_hours / 24)
      local hours = math.floor(remining_hours - days * 24)
      if 30000 < days then
        return GetS(30170)
      else
        return GetS(4086) .. days .. GetS(4087) .. hours .. GetS(4088)
      end
    else
      return GetS(4086) .. GetS(1057)
    end
  else
    return GetS(4086) .. GetS(611)
  end
  return ""
end

function MailView:SetCurMailTimeStr(maildata)
  if maildata.end_time > 0 then
    local curtime = os.time()
    local remining_hours = (maildata.end_time - curtime) / 3600
    if 0 < remining_hours then
      local days = math.floor(remining_hours / 24)
      local hours = math.floor(remining_hours - days * 24)
      if 30000 < days then
        self.widgets.lbl_time:setText(GetS(30170))
      else
        self.widgets.lbl_time:setText(GetS(4086) .. days .. GetS(4087) .. hours .. GetS(4088))
      end
    else
      self.widgets.lbl_time:setText(GetS(4086) .. GetS(1057))
    end
    self.widgets.lbl_time:setVisible(true)
    if isAbroadEvn() == false and IsOverseasVer() == false and g_enum_comm.email_comm_type.renameresult == tonumber(maildata.type) then
      self.widgets.lbl_time:setVisible(false)
    end
  else
    self.widgets.lbl_time:setVisible(false)
  end
end

function MailView:AdaptParrentNodeSize()
  local parent = self.root:getParent()
  local size_parent = parent:getSize()
  self.root:setWidth(size_parent.width)
  self.root:setHeight(size_parent.height)
end
