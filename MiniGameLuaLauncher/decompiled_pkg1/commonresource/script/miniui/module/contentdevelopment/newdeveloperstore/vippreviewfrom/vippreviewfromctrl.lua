local VipPreviewFromCtrl = Class("VipPreviewFromCtrl", ClassList.UIBaseCtrl)

function VipPreviewFromCtrl:Create(param)
  return ClassList.VipPreviewFromCtrl.new(param)
end

function VipPreviewFromCtrl:Init(param)
  self.super:Init(param)
end

function VipPreviewFromCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view:SetParam(self.model:GetVipInfo(), self.model:GetAuthorUin(), self.model:GetOneMonthCustnum())
end

function VipPreviewFromCtrl:Refresh()
  self.super:Refresh()
end

function VipPreviewFromCtrl:Reset()
  self.super:Reset()
end

function VipPreviewFromCtrl:Remove()
  self.super:Reset()
end

function VipPreviewFromCtrl:FGUIHandleEvent(eventName)
end

function VipPreviewFromCtrl:FeedBackClick(obj, context)
  GetInst("UIManager"):Open("Feedback")
end

function VipPreviewFromCtrl:CloseClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("VipPreviewFromAutoGen")
end

function VipPreviewFromCtrl:BuybttonClick(obj, context)
end
