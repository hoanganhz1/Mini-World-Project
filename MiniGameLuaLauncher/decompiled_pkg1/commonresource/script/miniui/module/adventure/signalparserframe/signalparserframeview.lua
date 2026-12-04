local signalParserFrameView = Class("signalParserFrameView", ClassList.UIBaseView)

function signalParserFrameView:Create(param)
  return ClassList.signalParserFrameView.new(param)
end

function signalParserFrameView:Init(param)
  self.super:Init(param)
end

function signalParserFrameView:InitView()
end
