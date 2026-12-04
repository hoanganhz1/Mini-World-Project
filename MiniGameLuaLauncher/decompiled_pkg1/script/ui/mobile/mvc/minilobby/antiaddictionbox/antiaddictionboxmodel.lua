local AntiAddictionBoxModel = Class("AntiAddictionBoxModel", ClassList.UIBaseModel)

function AntiAddictionBoxModel:Create(param)
  return ClassList.AntiAddictionBoxModel.new(param)
end

function AntiAddictionBoxModel:Init(param)
  self:Reset()
end

function AntiAddictionBoxModel:Reset()
end
