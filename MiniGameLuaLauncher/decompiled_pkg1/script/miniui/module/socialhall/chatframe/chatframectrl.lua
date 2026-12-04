local ChatFrameCtrl = Class("ChatFrameCtrl", ClassList.UIBaseCtrl)

function ChatFrameCtrl:Create(param)
  return ClassList.ChatFrameCtrl.new(param)
end

function ChatFrameCtrl:Init(param)
  self.super:Init(param)
end

function ChatFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function ChatFrameCtrl:Refresh()
  self.super:Refresh()
end

function ChatFrameCtrl:Reset()
  self.super:Reset()
end

function ChatFrameCtrl:FGUIHandleEvent(eventName)
end
