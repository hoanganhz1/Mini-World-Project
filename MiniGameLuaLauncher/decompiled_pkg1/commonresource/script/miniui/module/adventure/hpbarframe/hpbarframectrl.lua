local HpBarFrameCtrl = Class("HpBarFrameCtrl", ClassList.UIBaseCtrl)

function HpBarFrameCtrl:Create(param)
  return ClassList.HpBarFrameCtrl.new(param)
end

function HpBarFrameCtrl:Init(param)
  self.super:Init(param)
end

function HpBarFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function HpBarFrameCtrl:Refresh()
  self.super:Refresh()
end

function HpBarFrameCtrl:Reset()
  self.super:Reset()
end

function HpBarFrameCtrl:Remove()
  self.super:Reset()
end

function HpBarFrameCtrl:FGUIHandleEvent(eventName)
end
