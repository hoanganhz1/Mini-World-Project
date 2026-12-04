local BuffFramePageCtrl = Class("BuffFramePageCtrl", ClassList.UIBaseCtrl)

function BuffFramePageCtrl:Create(param)
  return ClassList.BuffFramePageCtrl.new(param)
end

function BuffFramePageCtrl:Init(param)
  self.super:Init(param)
end

function BuffFramePageCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function BuffFramePageCtrl:Refresh()
  self.super:Refresh()
end

function BuffFramePageCtrl:Reset()
  self.super:Reset()
end

function BuffFramePageCtrl:Remove()
  self.super:Reset()
end

function BuffFramePageCtrl:FGUIHandleEvent(eventName)
end
