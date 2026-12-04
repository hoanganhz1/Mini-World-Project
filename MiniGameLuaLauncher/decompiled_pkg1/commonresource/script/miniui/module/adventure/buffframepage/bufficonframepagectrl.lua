local BuffIconFramePageCtrl = Class("BuffIconFramePageCtrl", ClassList.UIBaseCtrl)

function BuffIconFramePageCtrl:Create(param)
  return ClassList.BuffIconFramePageCtrl.new(param)
end

function BuffIconFramePageCtrl:Init(param)
  self.super:Init(param)
end

function BuffIconFramePageCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function BuffIconFramePageCtrl:Refresh()
  self.super:Refresh()
end

function BuffIconFramePageCtrl:Reset()
  self.super:Reset()
end

function BuffIconFramePageCtrl:Remove()
  self.super:Reset()
end

function BuffIconFramePageCtrl:FGUIHandleEvent(eventName)
end
