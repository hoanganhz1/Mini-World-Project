local newSleepNoticeFrameCtrl = Class("newSleepNoticeFrameCtrl", ClassList.UIBaseCtrl)

function newSleepNoticeFrameCtrl:Create(param)
  return ClassList.newSleepNoticeFrameCtrl.new(param)
end

function newSleepNoticeFrameCtrl:Init(param)
  self.super:Init(param)
end

function newSleepNoticeFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function newSleepNoticeFrameCtrl:Refresh()
  self.super:Refresh()
end

function newSleepNoticeFrameCtrl:Reset()
  self.super:Reset()
end

function newSleepNoticeFrameCtrl:FGUIHandleEvent(eventName)
end
