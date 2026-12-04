local plotFrameCtrl = Class("plotFrameCtrl", ClassList.UIBaseCtrl)

function plotFrameCtrl:Create(param)
  return ClassList.plotFrameCtrl.new(param)
end

function plotFrameCtrl:Init(param)
  self.super:Init(param)
end

function plotFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function plotFrameCtrl:Refresh()
  self.super:Refresh()
end

function plotFrameCtrl:Reset()
  self.super:Reset()
end

function plotFrameCtrl:FGUIHandleEvent(eventName)
end
