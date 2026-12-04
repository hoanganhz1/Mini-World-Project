local ParentsGuardFrameModel = Class("ParentsGuardFrameModel", ClassList.UIBaseModel)

function ParentsGuardFrameModel:Create(param)
  return ClassList.ParentsGuardFrameModel.new(param)
end

function ParentsGuardFrameModel:Init(param)
  self:Reset()
end

function ParentsGuardFrameModel:Reset()
end
