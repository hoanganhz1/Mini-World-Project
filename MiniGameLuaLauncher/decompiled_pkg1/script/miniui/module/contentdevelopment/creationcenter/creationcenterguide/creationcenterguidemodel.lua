local CreationCenterGuideModel = Class("CreationCenterGuideModel", ClassList.UIBaseModel)

function CreationCenterGuideModel:Create(param)
  return ClassList.CreationCenterGuideModel.new(param)
end

function CreationCenterGuideModel:Init(param)
  self.super:Init(param)
end
