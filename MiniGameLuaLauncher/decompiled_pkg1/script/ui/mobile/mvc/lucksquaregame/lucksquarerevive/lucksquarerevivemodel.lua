local LuckSquareReviveModel = Class("LuckSquareReviveModel", ClassList.UIBaseModel)

function LuckSquareReviveModel:Create(param)
  return ClassList.LuckSquareReviveModel.new(param)
end

function LuckSquareReviveModel:Init()
end

function LuckSquareReviveModel:SetIncomingParam(param)
  self.data.incomingParam = param
  self.itemdataTbl = param.items
end

function LuckSquareReviveModel:getItemDataTbl()
  return self.itemdataTbl
end

return LuckSquareReviveModel
