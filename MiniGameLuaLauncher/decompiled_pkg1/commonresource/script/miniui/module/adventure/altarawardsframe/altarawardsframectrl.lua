local AltarAwardsFrameCtrl = Class("AltarAwardsFrameCtrl", ClassList.UIBaseCtrl)

function AltarAwardsFrameCtrl:Create(param)
  return ClassList.AltarAwardsFrameCtrl.new(param)
end

function AltarAwardsFrameCtrl:Init(param)
  self.super:Init(param)
end

function AltarAwardsFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function AltarAwardsFrameCtrl:Refresh()
  self.super:Refresh()
end

function AltarAwardsFrameCtrl:Reset()
  self.super:Reset()
end

function AltarAwardsFrameCtrl:Remove()
  self.super:Reset()
end

function AltarAwardsFrameCtrl:FGUIHandleEvent(eventName)
end
