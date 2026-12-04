local PotFrameCtrl = Class("PotFrameCtrl", ClassList.UIBaseCtrl)

function PotFrameCtrl:Create(param)
  return ClassList.PotFrameCtrl.new(param)
end

function PotFrameCtrl:Init(param)
  self.super:Init(param)
end

function PotFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function PotFrameCtrl:Refresh()
  self.super:Refresh()
end

function PotFrameCtrl:Reset()
  self.super:Reset()
end

function PotFrameCtrl:Remove()
  self.super:Reset()
end

function PotFrameCtrl:FGUIHandleEvent(eventName)
end
