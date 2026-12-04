local EditBookFrameCtrl = Class("EditBookFrameCtrl", ClassList.UIBaseCtrl)

function EditBookFrameCtrl:Create(param)
  return ClassList.EditBookFrameCtrl.new(param)
end

function EditBookFrameCtrl:Init(param)
  self.super:Init(param)
end

function EditBookFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function EditBookFrameCtrl:Refresh()
  self.super:Refresh()
end

function EditBookFrameCtrl:Reset()
  self.super:Reset()
end

function EditBookFrameCtrl:Remove()
  self.super:Reset()
end

function EditBookFrameCtrl:FGUIHandleEvent(eventName)
end
