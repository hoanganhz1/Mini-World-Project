local IndependentPageModel = Class("IndependentPageModel", ClassList.UIBaseModel)

function IndependentPageModel:Create(param)
  return ClassList.IndependentPageModel.new(param)
end

function IndependentPageModel:Init(param)
  self.super:Init(param)
end

function IndependentPageModel:GetArchiveMapDesc()
  return self.data.incomingParam.ArchiveWorldDesc
end
