local LuckSquareGetRewardModel = Class("LuckSquareGetRewardModel", ClassList.UIBaseModel)

function LuckSquareGetRewardModel:Create(param)
  return ClassList.LuckSquareGetRewardModel.new(param)
end

function LuckSquareGetRewardModel:Init()
end

function LuckSquareGetRewardModel:SetIncomingParam(param)
  self.data.incomingParam = param
  self.itemdataTbl = param.items
end

function LuckSquareGetRewardModel:getItemDataTbl()
  return self.itemdataTbl
end

return LuckSquareGetRewardModel
