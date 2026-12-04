local GoldenFruitDetailModel = Class("GoldenFruitDetailModel", ClassList.UIBaseModel)

function GoldenFruitDetailModel:Create(param)
  return ClassList.GoldenFruitDetailModel.new(param)
end

function GoldenFruitDetailModel:Init()
  self.data.previewPrizeList = {}
  self.data.goldenfruitConfig = {}
end

function GoldenFruitDetailModel:OrganizePrizeData()
  self.data.goldenfruitConfig = GoldenFruitDetailInterface:GetGoldenFruitConfig()
  self.data.previewPrizeList = GoldenFruitDetailInterface:GetPreviewPrizeList()
end

function GoldenFruitDetailModel:GetGoldenFruitConfig()
  return self.data.goldenfruitConfig
end

function GoldenFruitDetailModel:GetPrice()
  local price = {}
  price.price = self.data.goldenfruitConfig.price
  price.price10 = self.data.goldenfruitConfig.price10
  return price
end

function GoldenFruitDetailModel:GetPreviewPrizeList()
  return self.data.previewPrizeList
end

function GoldenFruitDetailModel:GetProbabilityInfo()
  return GoldenFruitDetailInterface:GetProbabilityInfo()
end
