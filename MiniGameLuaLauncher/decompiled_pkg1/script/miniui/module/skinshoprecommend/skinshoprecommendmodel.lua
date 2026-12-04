local SkinShopRecommendModel = Class("SkinShopRecommendModel")

function SkinShopRecommendModel:onLoad(_param)
end

function SkinShopRecommendModel:init(_param)
end

function SkinShopRecommendModel:SetRecommendList(list)
  self.recommendList = list
end

function SkinShopRecommendModel:GetRecommendList()
  return self.recommendList
end

function SkinShopRecommendModel:GetRecommendDataByIndex(index)
  if index <= #self.recommendList then
    return self.recommendList[index]
  end
  return nil
end
