local HomelandShopBlueprintModel = Class("HomelandShopBlueprintModel", ClassList.UIBaseModel)

function HomelandShopBlueprintModel:Create(param)
  return ClassList.HomelandShopBlueprintModel.new(param)
end

function HomelandShopBlueprintModel:Init()
  self.data.curSelectItemIdx = 1
  self.data.curShowDetailData = {}
  self.data.subTypeIdList = {}
  self.data.allShowData = {}
end

function HomelandShopBlueprintModel:Reset()
  self.data.curSelectItemIdx = 1
  self.data.curShowDetailData = {}
end

function HomelandShopBlueprintModel:GetCurShowData()
  if next(self.data.allShowData) then
    return self.data.allShowData
  end
  local data = GetInst("HomeLandConfig"):GetHomeTraderData(GetInst("HomeLandConfig").define.TraderTypeCfg.Blueprint, 0)
  if not data then
    return {}
  end
  if not self.data.subTypeIdList or not next(self.data.subTypeIdList) then
    self.data.allShowData = data
    return data
  end
  local retData = {}
  for _, subType in pairs(self.data.subTypeIdList) do
    if math.mod(subType, 1000) == 0 then
      for k, v in pairs(data) do
        if v.ItemType - math.mod(v.ItemType, 1000) == subType then
          table.insert(retData, v)
        end
      end
    else
      for k, v in pairs(data) do
        if v.ItemType == subType then
          table.insert(retData, v)
        end
      end
    end
  end
  self.data.allShowData = retData
  return retData
end
