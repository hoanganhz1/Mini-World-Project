local MoreRewardExhibitionModel = Class("MoreRewardExhibitionModel", ClassList.UIBaseModel)

function MoreRewardExhibitionModel:Create(param)
  return ClassList.MoreRewardExhibitionModel.new(param)
end

function MoreRewardExhibitionModel:Init()
  self.data.itemInfo = {}
end

function MoreRewardExhibitionModel:InitRewardItemInfo()
  local param = self:GetIncomingParam()
  self.data.itemInfo = param.reward
  self.data.titleName = param.titleText
  print("MoreRewardExhibitionModel:InitRewardItemInfo", self.data.itemInfo)
end

function MoreRewardExhibitionModel:GetRewardItemInfo()
  return self.data.itemInfo
end

function MoreRewardExhibitionModel:GetRewardItemNum()
  return #self.data.itemInfo
end

function MoreRewardExhibitionModel:IndexGetRewardItemInfo(index)
  return self.data.itemInfo[index]
end
