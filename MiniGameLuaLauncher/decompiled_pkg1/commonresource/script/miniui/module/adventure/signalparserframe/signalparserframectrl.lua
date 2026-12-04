local signalParserFrameCtrl = Class("signalParserFrameCtrl", ClassList.UIBaseCtrl)

function signalParserFrameCtrl:Create(param)
  return ClassList.signalParserFrameCtrl.new(param)
end

function signalParserFrameCtrl:Init(param)
  self.super:Init(param)
end

function signalParserFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function signalParserFrameCtrl:Refresh()
  self.super:Refresh()
end

function signalParserFrameCtrl:Reset()
  self.super:Reset()
end

function signalParserFrameCtrl:FGUIHandleEvent(eventName)
end
