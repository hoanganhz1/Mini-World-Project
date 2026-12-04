local plotFrameView = Class("plotFrameView", ClassList.UIBaseView)

function plotFrameView:Create(param)
  return ClassList.plotFrameView.new(param)
end

function plotFrameView:Init(param)
  self.super:Init(param)
end

function plotFrameView:InitView()
end
