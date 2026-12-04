local lightSensorFrameView = Class("lightSensorFrameView", ClassList.UIBaseView)

function lightSensorFrameView:Create(param)
  return ClassList.lightSensorFrameView.new(param)
end

function lightSensorFrameView:Init(param)
  self.super:Init(param)
end

function lightSensorFrameView:InitView()
end
