local inductionFrameCtrl = Class("inductionFrameCtrl", ClassList.UIBaseCtrl)

function inductionFrameCtrl:Create(param)
  return ClassList.inductionFrameCtrl.new(param)
end

function inductionFrameCtrl:Init(param)
  self.super:Init(param)
end

function inductionFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function inductionFrameCtrl:Refresh()
  self.super:Refresh()
end

function inductionFrameCtrl:Reset()
  self.super:Reset()
end

function inductionFrameCtrl:FGUIHandleEvent(eventName)
end
