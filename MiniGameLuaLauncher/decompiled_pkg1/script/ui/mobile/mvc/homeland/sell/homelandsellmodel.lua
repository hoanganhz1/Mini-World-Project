local HomelandSellModel = Class("HomelandSellModel", ClassList.UIBaseModel)

function HomelandSellModel:Create(param)
  return ClassList.HomelandSellModel.new(param)
end

function HomelandSellModel:Init()
  self.data.selectedList = {}
  self.data.priceNum = 0
  self.data.curData = {}
end

function HomelandSellModel:Reset()
  self.data.selectedList = {}
  self.data.priceNum = 0
  self.data.curData = {}
end
