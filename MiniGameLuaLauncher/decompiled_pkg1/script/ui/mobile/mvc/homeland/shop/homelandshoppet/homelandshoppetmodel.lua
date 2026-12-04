local HomelandShopPetModel = Class("HomelandShopPetModel", ClassList.UIBaseModel)

function HomelandShopPetModel:Create(param)
  return ClassList.HomelandShopPetModel.new(param)
end

function HomelandShopPetModel:Init()
  self.data.curSelectItemIdx = 1
  self.data.curShowDetailData = {}
  self.data.hadSetDetail = false
  self.data.hadSetCheckAllDetail = false
  self.data.checkAllInfo = {}
  self.data.timesList = {}
end

function HomelandShopPetModel:Reset()
  self.data.curSelectItemIdx = 1
  self.data.curShowDetailData = {}
  self.data.hadSetDetail = false
  self.data.hadSetCheckAllDetail = false
  self.data.checkAllInfo = {}
end

function HomelandShopPetModel:GetCurShowData()
  return GetInst("HomeLandConfig"):GetHomeDrawDefByType(GetInst("HomeLandConfig").define.HomeDrawTypeCfg.PetType)
end

function HomelandShopPetModel:SetTimesBySeriesID(seriesID, times)
  self.data.timesList[seriesID] = times
end

function HomelandShopPetModel:GetTimesBySeriesID(seriesID)
  return self.data.timesList[seriesID]
end

function HomelandShopPetModel:SetCheckAllInfoBySeriesID(seriesID, data)
  self.data.checkAllInfo[seriesID] = data
end

function HomelandShopPetModel:GetCheckAllInfoBySeriesID(seriesID)
  return self.data.checkAllInfo[seriesID]
end
