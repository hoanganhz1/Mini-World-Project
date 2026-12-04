local HomelandShopBlockModel = Class("HomelandShopBlockModel", ClassList.UIBaseModel)

function HomelandShopBlockModel:Create(param)
  return ClassList.HomelandShopBlockModel.new(param)
end

function HomelandShopBlockModel:Init()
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

function HomelandShopBlockModel:Reset()
  self.data.curSelectSubType = 1
  self.data.curSelectItemIdx = 1
  self.data.curSortType = 0
  self.data.curShowDetailData = {}
end

function HomelandShopBlockModel:GetCurShowData()
  if self.data.allShowData[self.data.curSelectSubType] and next(self.data.allShowData[self.data.curSelectSubType]) then
    return self.data.allShowData[self.data.curSelectSubType]
  end
  local data = GetInst("HomeLandConfig"):GetHomeTraderData(GetInst("HomeLandConfig").define.TraderTypeCfg.Block, 0)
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

function HomelandShopBlockModel:getShowDataAfterSort()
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
      return aDef.Quality > bDef.Quality
    else
      return aDef.Series > bDef.Series
    end
  end
  
  table.sort(showData, cmp)
  self.data.sortShowData[self.data.curSortType][self.data.curSelectSubType] = deep_copy_table(showData)
  return showData
end
