local ModsLibOptionModel = Class("ModsLibOptionModel", ClassList.UIBaseModel)

function ModsLibOptionModel:Create(param)
  return ClassList.ModsLibOptionModel.new(param)
end

function ModsLibOptionModel:Init()
  self.curOptionIndex = 0
end
