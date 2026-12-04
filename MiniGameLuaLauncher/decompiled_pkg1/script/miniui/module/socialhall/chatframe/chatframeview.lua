local ChatFrameView = Class("ChatFrameView", ClassList.UIBaseView)

function ChatFrameView:Create(param)
  return ClassList.ChatFrameView.new(param)
end

function ChatFrameView:Init(param)
  self.super:Init(param)
end

function ChatFrameView:InitView()
end
