local KeyDescriptionFramePageCtrl = Class("KeyDescriptionFramePageCtrl", ClassList.UIBaseCtrl)

function KeyDescriptionFramePageCtrl:Create(param)
  return ClassList.KeyDescriptionFramePageCtrl.new(param)
end

function KeyDescriptionFramePageCtrl:Init(param)
  self.super:Init(param)
end

function KeyDescriptionFramePageCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function KeyDescriptionFramePageCtrl:Refresh()
  self.super:Refresh()
end

function KeyDescriptionFramePageCtrl:Reset()
  self.super:Reset()
end

function KeyDescriptionFramePageCtrl:Remove()
  self.super:Reset()
end

function KeyDescriptionFramePageCtrl:FGUIHandleEvent(eventName)
end
