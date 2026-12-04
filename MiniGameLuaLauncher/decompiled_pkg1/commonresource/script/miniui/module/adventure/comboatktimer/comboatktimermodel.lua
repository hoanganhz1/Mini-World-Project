local ComboAtkTimerModel = Class("ComboAtkTimerModel", ClassList.UIBaseModel)

function ComboAtkTimerModel:Create(param)
  return ClassList.ComboAtkTimerModel.new(param)
end

function ComboAtkTimerModel:Init(param)
  self.super:Init(param)
end

return ComboAtkTimerModel
