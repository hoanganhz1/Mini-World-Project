local HomelandShopDunHuangModel = Class("HomelandShopDunHuangModel", ClassList.UIBaseModel)

function HomelandShopDunHuangModel:Create(param)
  return ClassList.HomelandShopDunHuangModel.new(param)
end

function HomelandShopDunHuangModel:Init()
  self.data.curSelectItemIdx = 1
  self.data.curShowDetailData = {}
  self.data.hadSetDetail = false
  self.data.hadSetCheckAllDetail = false
  self.data.timesList = {}
  self.data.checkAllInfo = {}
end

function HomelandShopDunHuangModel:Reset()
  self.data.curSelectItemIdx = 1
  self.data.curShowDetailData = {}
  self.data.timesList = {}
  self.data.hadSetDetail = false
  self.data.hadSetCheckAllDetail = false
  self.data.checkAllInfo = {}
end

function HomelandShopDunHuangModel:GetCurShowData()
  return GetInst("HomeLandConfig"):GetHomeDrawDefByType(GetInst("HomeLandConfig").define.HomeDrawTypeCfg.DunHuang)
end

function HomelandShopDunHuangModel:SetTimesBySeriesID(seriesID, times)
  self.data.timesList[seriesID] = times
end

function HomelandShopDunHuangModel:GetTimesBySeriesID(seriesID)
  return self.data.timesList[seriesID]
end

function HomelandShopDunHuangModel:SetCheckAllInfoBySeriesID(seriesID, data)
  self.data.checkAllInfo[seriesID] = data
end

function HomelandShopDunHuangModel:GetCheckAllInfoBySeriesID(seriesID)
  return self.data.checkAllInfo[seriesID]
end
