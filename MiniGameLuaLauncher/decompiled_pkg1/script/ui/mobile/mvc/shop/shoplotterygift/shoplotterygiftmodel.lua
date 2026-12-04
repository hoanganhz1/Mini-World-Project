local ShopLotteryGiftModel = Class("ShopLotteryGiftModel", ClassList.UIBaseModel)

function ShopLotteryGiftModel:Create(param)
  return ClassList.ShopLotteryGiftModel.new(param)
end

function ShopLotteryGiftModel:Init()
  self.data.awardData = {}
end

function ShopLotteryGiftModel:SetLotteryAwardData(data)
  if data then
    self.data.awardData = data
  else
    self.data.awardData = {}
  end
end

function ShopLotteryGiftModel:GetLotteryAwardData()
  return self.data.awardData
end

function ShopLotteryGiftModel:GetLotteryAwardCount()
  return #self.data.awardData
end
