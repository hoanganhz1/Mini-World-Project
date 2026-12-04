local deleteFunctionTipModel = Class("deleteFunctionTipModel", ClassList.UIBaseModel)

function deleteFunctionTipModel:Create(param)
  return ClassList.deleteFunctionTipModel.new(param)
end

function deleteFunctionTipModel:Init(param)
  self.super:Init(param)
end

function deleteFunctionTipModel:SetIncomingParam(param)
  param = param or {}
  self.data.info = param.info
  self.data.callBack = param.callBack
end
