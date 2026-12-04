local MailTipsView = Class("MailTipsView", ClassList.UIBaseView)

function MailTipsView:Create(param)
  return ClassList.MailTipsView.new(param)
end

function MailTipsView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2000)
end

function MailTipsView:InitView()
end
