local TombStoneFramePageCtrl = Class("TombStoneFramePageCtrl", ClassList.UIBaseCtrl)

function TombStoneFramePageCtrl:Create(param)
  return ClassList.TombStoneFramePageCtrl.new(param)
end

function TombStoneFramePageCtrl:Init(param)
  self.super:Init(param)
end

function TombStoneFramePageCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function TombStoneFramePageCtrl:Refresh()
  self.super:Refresh()
end

function TombStoneFramePageCtrl:Reset()
  self.super:Reset()
end

function TombStoneFramePageCtrl:Remove()
  self.super:Reset()
end

function TombStoneFramePageCtrl:FGUIHandleEvent(eventName)
end
