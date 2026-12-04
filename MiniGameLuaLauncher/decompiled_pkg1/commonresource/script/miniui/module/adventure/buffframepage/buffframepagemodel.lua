local BuffFramePageModel = Class("BuffFramePageModel", ClassList.UIBaseModel)

function BuffFramePageModel:Create(param)
  return ClassList.BuffFramePageModel.new(param)
end

function BuffFramePageModel:Init(param)
  self.super:Init(param)
end
