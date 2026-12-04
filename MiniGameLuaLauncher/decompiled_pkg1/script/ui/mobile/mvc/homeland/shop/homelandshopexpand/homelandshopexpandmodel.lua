local HomelandShopExpandModel = Class("HomelandShopExpandModel", ClassList.UIBaseModel)

function HomelandShopExpandModel:Create(param)
  return ClassList.HomelandShopExpandModel.new(param)
end

function HomelandShopExpandModel:Init()
  self.data.nextLvData = {}
end

function HomelandShopExpandModel:Reset()
  self.data.nextLvData = {}
end
