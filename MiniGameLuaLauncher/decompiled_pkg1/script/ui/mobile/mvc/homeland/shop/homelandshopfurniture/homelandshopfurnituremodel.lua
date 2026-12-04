local HomelandShopFurnitureModel = Class("HomelandShopFurnitureModel", ClassList.UIBaseModel)

function HomelandShopFurnitureModel:Create(param)
  return ClassList.HomelandShopFurnitureModel.new(param)
end

function HomelandShopFurnitureModel:Init()
  self.data.curSelectSubType = 1
  self.data.curSelectItemIdx = 1
  self.data.curSortType = 1
  self.data.curShowDetailData = {}
  self.data.subTypeIdList = {}
  self.data.subTypeNameList = {}
  self.data.allShowData = {}
  self.data.sortShowData = {}
  self.data.sortShowData[1] = {}
  self.data.sortShowData[2] = {}
end

function HomelandShopFurnitureModel:Reset()
  self.data.curSelectSubType = 1
  self.data.curSelectItemIdx = 1
  self.data.curSortType = 0
  self.data.curShowDetailData = {}
end

function HomelandShopFurnitureModel:GetCurShowData()
  if self.data.allShowData[self.data.curSelectSubType] and next(self.data.allShowData[self.data.curSelectSubType]) then
    return self.data.allShowData[self.data.curSelectSubType]
  end
  local data = GetInst("HomeLandConfig"):GetHomeTraderData(GetInst("HomeLandConfig").define.TraderTypeCfg.Furniture, 0)
  if not data then
    return {}
  end
  self.data.allShowData[self.data.curSelectSubType] = {}
  if not self.data.subTypeIdList[self.data.curSelectSubType] or not next(self.data.subTypeIdList[self.data.curSelectSubType]) then
    self.data.allShowData[self.data.curSelectSubType] = data
    return data
  end
  local retData = {}
  for _, subType in pairs(self.data.subTypeIdList[self.data.curSelectSubType]) do
    if math.mod(subType, 1000) == 0 then
      for k, v in pairs(data) do
        local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", v.ItemID)
        if homeItemDef.UiType and homeItemDef.UiType ~= "" then
          local UiType = string.split(homeItemDef.UiType or "", "|")
          for _, st in pairs(UiType) do
            st = tonumber(st)
            if st - math.mod(st, 1000) == subType then
              table.insert(retData, v)
            end
          end
        end
      end
    else
      for k, v in pairs(data) do
        local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", v.ItemID)
        if homeItemDef.UiType and homeItemDef.UiType ~= "" then
          local UiType = string.split(homeItemDef.UiType or "", "|")
          for _, st in pairs(UiType) do
            st = tonumber(st)
            if st == subType then
              table.insert(retData, v)
            end
          end
        end
      end
    end
  end
  self.data.allShowData[self.data.curSelectSubType] = retData
  return retData
end

function HomelandShopFurnitureModel:getShowDataAfterSort()
  if self.data.sortShowData[self.data.curSortType][self.data.curSelectSubType] then
    return self.data.sortShowData[self.data.curSortType][self.data.curSelectSubType]
  end
  local showData = self:GetCurShowData() or {}
  
  local function cmp(a, b)
    local aDef = DefMgr:getHomeItemDef(a.ItemID)
    local bDef = DefMgr:getHomeItemDef(b.ItemID)
    if not aDef or not bDef then
      return true
    end
    if self.data.curSortType == 1 then
      if aDef.Quality == bDef.Quality then
        return aDef.HomeLv < bDef.HomeLv
      else
        return aDef.Quality > bDef.Quality
      end
    elseif aDef.Series == bDef.Series then
      return aDef.HomeLv < bDef.HomeLv
    else
      return aDef.Series > bDef.Series
    end
  end
  
  table.sort(showData, cmp)
  self.data.sortShowData[self.data.curSortType][self.data.curSelectSubType] = deep_copy_table(showData)
  return showData
end
