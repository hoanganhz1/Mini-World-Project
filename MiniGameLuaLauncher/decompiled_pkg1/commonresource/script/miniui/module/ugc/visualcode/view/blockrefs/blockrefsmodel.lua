local BlockRefsModel = Class("BlockRefsModel", ClassList.UIBaseModel)

function BlockRefsModel:Create(param)
  return ClassList.BlockRefsModel.new(param)
end

function BlockRefsModel:Init(param)
  self.super:Init(param)
end

function BlockRefsModel:SetIncomingParam(param)
  param = param or {}
  self.jumpArry = param.jumpArry
  self.title = param.title
  self.pageIdx = 1
  self.pageMax = #self.jumpArry
end
