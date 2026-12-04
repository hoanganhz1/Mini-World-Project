local PotFrameModel = Class("PotFrameModel", ClassList.UIBaseModel)

function PotFrameModel:Create(param)
  return ClassList.PotFrameModel.new(param)
end

function PotFrameModel:Init(param)
  self.super:Init(param)
end
