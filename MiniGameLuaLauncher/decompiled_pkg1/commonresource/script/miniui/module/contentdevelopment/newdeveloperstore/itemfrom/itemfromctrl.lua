local ItemFromCtrl = Class("ItemFromCtrl", ClassList.UIBaseCtrl)

function ItemFromCtrl:Create(param)
  return ClassList.ItemFromCtrl.new(param)
end

function ItemFromCtrl:Init(param)
  self.super:Init(param)
end

function ItemFromCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ItemFromCtrl:Refresh()
  self.super:Refresh()
  self.view:SetParam(self.model:GetItemId())
end

function ItemFromCtrl:Reset()
  self.super:Reset()
end

function ItemFromCtrl:Remove()
  self.super:Reset()
end

function ItemFromCtrl:FGUIHandleEvent(eventName)
end

function ItemFromCtrl:CloseClick(obj, context)
  GetInst("MiniUIManager"):HideUI("ItemFromAutoGen")
end
