local IndependentPageNewModel = Class("IndependentPageNewModel", ClassList.UIBaseModel)

function IndependentPageNewModel:Create(param)
  return ClassList.IndependentPageNewModel.new(param)
end

function IndependentPageNewModel:Init(param)
  self.super:Init(param)
end

function IndependentPageNewModel:GetArchiveMapDesc()
  return self.data.incomingParam.ArchiveWorldDesc
end
