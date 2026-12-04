local newSleepNoticeFrameView = Class("newSleepNoticeFrameView", ClassList.UIBaseView)

function newSleepNoticeFrameView:Create(param)
  return ClassList.newSleepNoticeFrameView.new(param)
end

function newSleepNoticeFrameView:Init(param)
  self.super:Init(param)
end

function newSleepNoticeFrameView:InitView()
  local num = CurrentSleepingNums()
  local totalNum = TotalSleepingNums()
  self.sleepnum = self.root:getChild("text")
  self.sleepnum:setText(tostring(num) .. "/" .. tostring(totalNum))
end
