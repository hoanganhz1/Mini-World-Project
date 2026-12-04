local lightSensorFrameCtrl = Class("lightSensorFrameCtrl", ClassList.UIBaseCtrl)

function lightSensorFrameCtrl:Create(param)
  return ClassList.lightSensorFrameCtrl.new(param)
end

function lightSensorFrameCtrl:Init(param)
  self.super:Init(param)
end

function lightSensorFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function lightSensorFrameCtrl:Refresh()
  self.super:Refresh()
end

function lightSensorFrameCtrl:Reset()
  self.super:Reset()
end

function lightSensorFrameCtrl:FGUIHandleEvent(eventName)
end
