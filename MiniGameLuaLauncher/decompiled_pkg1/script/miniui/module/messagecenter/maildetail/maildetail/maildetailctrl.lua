local MailDetailCtrl = Class("MailDetailCtrl", ClassList.UIBaseCtrl)

function MailDetailCtrl:Create(param)
  return ClassList.MailDetailCtrl.new(param)
end

function MailDetailCtrl:Init(param)
  self.super:Init(param)
  self.define.VTFCODE_BUTTON_STATE = {
    SHOW_VFTCODE = GetS(4134),
    HIDE_VFTCODE = GetS(4135)
  }
  self.define.REWARD_STATE = {ALREADY_GET = 0, NOT_GET = 1}
  self.define.ATTR_BUTTON = {
    SIZE_W = 182,
    SIZE_H = 61,
    SIZE_INTERVAL_W = 20
  }
  self.define.COMP_MENU = {
    POSX1 = 400,
    POSX2 = 535,
    POSY_DOWN = 415,
    POSY_UP = 371
  }
end

function MailDetailCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegisterEvents()
end

function MailDetailCtrl:Refresh()
  self.super:Refresh()
  self.view:Refresh()
end

function MailDetailCtrl:Reset()
  self.super:Reset()
  self:UnregisterEvents()
end

function MailDetailCtrl:RegisterEvents()
  self.eventHandlers = {}
  self.define.EVENT_NAME_LIST = {
    "MsgCenter_Get_Title_Str",
    "MsgCenter_ChoosePreMsg",
    "MsgCenter_ChooseNextMsg",
    "MessageCenter_Mail_IsCheckboxSelected",
    "MessageCenter_MailDetail_Refresh"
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

function MailDetailCtrl:UnregisterEvents()
  for eventName, handler in pairs(self.eventHandlers) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
end

function MailDetailCtrl:FGUIHandleEvent(eventName)
end

function MailDetailCtrl:Listview_thumbnailClickItem(obj, context)
  local cell = tolua.cast(context:getData(), "miniui.GComponent")
  local idx = obj:childIndexToItemIndex(obj:getChildIndex(cell)) + 1
  local maildata = GetCurMail()
  if not (maildata and maildata.extraImages) or not next(maildata.extraImages) then
    return
  end
  MailDownloadIconPng(maildata.extraImages[idx], maildata.id, function(szFilepath)
    if not MiniUI_Mail.IsShown() then
      return
    end
    self.view:SetBigThumbnailVisible(true)
    self.view:SetBigThumbnailIcon(szFilepath)
  end)
end

function MailDetailCtrl:Listview_thumbnailItemRenderer(comp, idx, obj)
  idx = idx + 1
  self.view:ThumbnailTableCellAtIndex(comp, idx, obj, GetCurMail())
end

function MailDetailCtrl:Btn_bigThumbnail()
  self.view.widgets.btn_bigThumbnail:setVisible(false)
end

function MailDetailCtrl:Btn_gotoClick()
  threadpool:work(function()
    MailFrameMailContGotoBtn_OnClick()
  end)
  local maildata = GetCurMail()
  if not maildata then
    return
  end
  local gotoTitle, goto2Title = self.view:GetGoToButtonTitle(maildata)
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "JumpButton", "click", {
    standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType()),
    standby2 = nil,
    standby3 = nil,
    standby4 = GetMailTitle(maildata),
    standby5 = maildata.id,
    standby6 = gotoTitle
  })
end

function MailDetailCtrl:Btn_goto2Click()
  threadpool:work(function()
    MailFrameMailContGotoBtn2_OnClick()
  end)
  local maildata = GetCurMail()
  if not maildata then
    return
  end
  local gotoTitle, goto2Title = self.view:GetGoToButtonTitle(maildata)
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "JumpButton", "click", {
    standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType()),
    standby2 = nil,
    standby3 = nil,
    standby4 = GetMailTitle(maildata),
    standby5 = maildata.id,
    standby6 = goto2Title
  })
end

function MailDetailCtrl:Btn_takeClick()
  threadpool:work(function()
    MailFrameMailContTakeBtn_OnClick()
  end)
end

function MailDetailCtrl:Btn_vftCodeClick()
  self.view:RefreshVFTCodeVisible(GetCurMail())
end

function MailDetailCtrl:Listview_rewardItemRenderer(comp, idx, obj)
  idx = idx + 1
  self.view:RewardTableCellAtIndex(comp, idx, obj, GetCurMail())
end

function MailDetailCtrl:Listview_rewardClickItem(obj, context)
  local cell = tolua.cast(context:getData(), "miniui.GComponent")
  local idx = obj:childIndexToItemIndex(obj:getChildIndex(cell)) + 1
  local maildata = GetCurMail()
  if not maildata or not maildata.items then
    return
  end
  local item = maildata.items[idx]
  if item then
    SetMTipsInfo(-1, "", false, item.id)
  end
end

function MailDetailCtrl:MailContentClick(obj, context)
  self.view:OnViewMailContentClick()
end

function MailDetailCtrl:MsgCenter_ChoosePreMsg(obj, context)
  local mailIdx = GetCurMailIdx()
  local preMail = GetMailIndex(mailIdx - 1)
  if preMail then
    SetCurMailIdx(mailIdx - 1)
    self.view:Refresh()
    SetMailReaded(preMail)
    SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Mail_OnUpdateMailList", MNSandbox.SandboxContext())
  end
  local maildata = GetCurMail()
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_POP_2", "Last", "click", {
    standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType()),
    standby2 = GetSelectMailType(),
    standby3 = nil,
    standby4 = GetMailTitle(maildata),
    standby5 = maildata.id,
    standby6 = nil
  })
end

function MailDetailCtrl:MsgCenter_ChooseNextMsg(obj, context)
  local mailIdx = GetCurMailIdx()
  local nextMail = GetMailIndex(mailIdx + 1)
  if nextMail then
    SetCurMailIdx(mailIdx + 1)
    self.view:Refresh()
    SetMailReaded(nextMail)
    SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_Mail_OnUpdateMailList", MNSandbox.SandboxContext())
  end
  local maildata = GetCurMail()
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_POP_2", "Next", "click", {
    standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType()),
    standby2 = GetSelectMailType(),
    standby3 = nil,
    standby4 = GetMailTitle(maildata),
    standby5 = maildata.id,
    standby6 = nil
  })
end

function MailDetailCtrl:Btn_bigPicClick(obj, context)
  local maildata = GetCurMail()
  if not maildata then
    return
  end
  DoMailJump(maildata, 1)
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_CONTENT_2", "PicButton", "click", {
    standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(GetSelectMailType()),
    standby2 = nil,
    standby3 = nil,
    standby4 = GetMailTitle(maildata),
    standby5 = maildata.id
  })
end

function MailDetailCtrl:MessageCenter_Mail_IsCheckboxSelected()
  return MNSandbox.SandboxResult(nil, true):SetData_Bool("isSelected", self.view:IsCheckboxSelected())
end

function MailDetailCtrl:MessageCenter_MailDetail_Refresh()
  self:Refresh()
end
