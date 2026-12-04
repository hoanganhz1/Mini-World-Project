local TransferMainModel = Class("TransferMainModel", ClassList.UIBaseModel)

function TransferMainModel:Create(param)
  return ClassList.TransferMainModel.new(param)
end

function TransferMainModel:Init(param)
  self.super:Init(param)
end
