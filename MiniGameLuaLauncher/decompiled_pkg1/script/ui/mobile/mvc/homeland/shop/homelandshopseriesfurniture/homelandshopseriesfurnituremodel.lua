local HomelandShopSeriesFurnitureModel = Class("HomelandShopSeriesFurnitureModel", ClassList.UIBaseModel)

function HomelandShopSeriesFurnitureModel:Create(param)
  return ClassList.HomelandShopSeriesFurnitureModel.new(param)
end

function HomelandShopSeriesFurnitureModel:Init()
  self.data.curSelectItemIdx = 1
  self.data.curShowDetailData = {}
  self.data.hadSetDetail = false
  self.data.hadSetCheckAllDetail = false
  self.data.timesList = {}
  self.data.checkAllInfo = {}
end

function HomelandShopSeriesFurnitureModel:Reset()
  self.data.curSelectItemIdx = 1
  self.data.curShowDetailData = {}
  self.data.timesList = {}
  self.data.hadSetDetail = false
  self.data.hadSetCheckAllDetail = false
  self.data.checkAllInfo = {}
end

function HomelandShopSeriesFurnitureModel:GetCurShowData()
  return GetInst("HomeLandConfig"):GetHomeDrawDefByType(GetInst("HomeLandConfig").define.HomeDrawTypeCfg.SeriesType)
end

function HomelandShopSeriesFurnitureModel:SetTimesBySeriesID(seriesID, times)
  self.data.timesList[seriesID] = times
end

function HomelandShopSeriesFurnitureModel:GetTimesBySeriesID(seriesID)
  return self.data.timesList[seriesID]
end

function HomelandShopSeriesFurnitureModel:SetCheckAllInfoBySeriesID(seriesID, data)
  self.data.checkAllInfo[seriesID] = data
end

function HomelandShopSeriesFurnitureModel:GetCheckAllInfoBySeriesID(seriesID)
  return self.data.checkAllInfo[seriesID]
end
