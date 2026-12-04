local MailTipsCtrl = Class("MailTipsCtrl", ClassList.UIBaseCtrl)

function MailTipsCtrl:Create(param)
  return ClassList.MailTipsCtrl.new(param)
end

function MailTipsCtrl:Init(param)
  self.super:Init(param)
end

function MailTipsCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function MailTipsCtrl:Refresh()
  self.super:Refresh()
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_TIPS_2", "-", "view")
end

function MailTipsCtrl:Reset()
  self.super:Reset()
end

function MailTipsCtrl:FGUIHandleEvent(eventName)
end

function MailTipsCtrl:Btn_closeClick()
  MiniUI_MailTips.CloseUI()
end
