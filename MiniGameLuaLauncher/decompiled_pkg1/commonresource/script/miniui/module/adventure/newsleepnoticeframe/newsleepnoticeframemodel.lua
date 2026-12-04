local newSleepNoticeFrameModel = Class("newSleepNoticeFrameModel", ClassList.UIBaseModel)

function newSleepNoticeFrameModel:Create(param)
  return ClassList.newSleepNoticeFrameModel.new(param)
end

function newSleepNoticeFrameModel:Init(param)
  self.super:Init(param)
end
