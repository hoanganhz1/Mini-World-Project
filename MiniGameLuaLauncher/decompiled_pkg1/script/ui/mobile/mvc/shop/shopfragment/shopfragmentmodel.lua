local ShopFragMentModel = Class("ShopFragMentModel", ClassList.UIBaseModel)

function ShopFragMentModel:Create(param)
  return ClassList.ShopFragMentModel.new(param)
end

function ShopFragMentModel:Init()
  self.data.index = 0
  self.data.prizeDrawConfig = GetInst("ShopConfig"):GetCfgByKey("prizeDraw")
end

function ShopFragMentModel:SetCellIndex(index)
  self.data.index = index
end

function ShopFragMentModel:GetCellIndex()
  return self.data.index
end
