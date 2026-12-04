local TipsDialogModel = Class("TipsDialogModel", ClassList.UIBaseModel)

function TipsDialogModel:Create(param)
  return ClassList.TipsDialogModel.new(param)
end

function TipsDialogModel:Init(param)
  self.super:Init(param)
end
