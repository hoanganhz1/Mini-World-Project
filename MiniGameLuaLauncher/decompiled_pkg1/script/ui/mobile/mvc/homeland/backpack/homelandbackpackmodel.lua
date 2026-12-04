local HomelandBackpackModel = Class("HomelandBackpackModel", ClassList.UIBaseModel)

function HomelandBackpackModel:Create(param)
  return ClassList.HomelandBackpackModel.new(param)
end

function HomelandBackpackModel:Init()
  self.data.curSelectType = 1
  self.data.curSelectSubType = 1
  self.data.curSelectItemIdx = 1
  local backpackTypeEnum = GetInst("HomeLandDataManager").define.backpackType
  self.data.curBackpackType = backpackTypeEnum.CreateType
  self.data.curShowDetailData = {}
  self.data.curListData = {}
  self.data.isCurListDataDirty = true
  self.data.curBpMaterialData = {}
  self.data.isCurBpMaterialDataDirty = true
end

function HomelandBackpackModel:Reset()
  self.data.curSelectItemIdx = 1
  self.data.curShowDetailData = {}
  self.data.curListData = {}
  self.data.isCurListDataDirty = true
  self.data.curBpMaterialData = {}
  self.data.isCurBpMaterialDataDirty = true
end

function HomelandBackpackModel:GetCurBackpackType()
  return self.data.curBackpackType
end

function HomelandBackpackModel:SetCurBackpackType(backpackType)
  self.data.curBackpackType = backpackType
end

function HomelandBackpackModel:GetSubTypeIdListByType(backpackType, type, subType)
  local backpackTypeEnum = GetInst("HomeLandDataManager").define.backpackType
  local info = {}
  if backpackType == backpackTypeEnum.CreateType then
    info = self.define.BackpackCreateTypeInfo
  elseif backpackType == backpackTypeEnum.PlayType then
    info = self.define.BackpackPlayTypeInfo
  end
  return info.subTypeIdList[type][subType]
end

function HomelandBackpackModel:GetCurShowData()
  if not self.data.isCurListDataDirty then
    return self.data.curListData or {}
  end
  local subTypeIdList = self:GetSubTypeIdListByType(self.data.curBackpackType, self.data.curSelectType, self.data.curSelectSubType)
  local retData = GetInst("HomeLandDataManager"):GetBackpackShowData(subTypeIdList)
  if self.data.curBackpackType == GetInst("HomeLandDataManager").define.backpackType.CreateType then
    if #self.define.BackpackCreateTypeInfo.subTypeBtnNameList[self.data.curSelectType] == 0 then
      table.insert(retData, {showAddFlag = true})
    else
      local retDataFlag = {}
      for k, v in pairs(retData or {}) do
        retDataFlag[v.id] = true
      end
      for _, subType in pairs(subTypeIdList) do
        local list = GetInst("HomeLandConfig"):GetHomeItemDefUnlimitShowInBagByItemType(subType)
        for k, v in pairs(list or {}) do
          if not retDataFlag[v.ItemID] then
            local data = GetInst("HomeLandDataManager"):PackCreateBagData(v.ItemID, 1, 0, 0)
            table.insert(retData, data)
            retDataFlag[v.ItemID] = true
          end
        end
      end
    end
  end
  self.data.curListData = retData
  self.data.isCurListDataDirty = false
  return retData
end

function HomelandBackpackModel:GetCurBlueprintMaterialData()
  local backpackTypeEnum = GetInst("HomeLandDataManager").define.backpackType
  if self.data.curBackpackType == backpackTypeEnum.CreateType then
    if #self.define.BackpackCreateTypeInfo.subTypeBtnNameList[self.data.curSelectType] ~= 0 then
      return {}
    end
  elseif #self.define.BackpackPlayTypeInfo.subTypeBtnNameList[self.data.curSelectType] ~= 0 then
    return {}
  end
  if not self.data.isCurBpMaterialDataDirty then
    return self.data.curBpMaterialData or {}
  end
  local materialData = {}
  local data = self:GetCurShowData() or {}
  local curBlueprintData = data[self.data.curSelectItemIdx]
  if curBlueprintData then
    local find, filePath = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(curBlueprintData.id, GetInst("HomeLandConfig").define.functionIdCfg.Blueprint)
    if find and 0 < string.len(filePath) then
      local totalNum = BluePrintMgr:getMaterialNumByBP(filePath) or 0
      local material
      for i = 1, totalNum do
        material = BluePrintMgr:getMaterialInfoByBP(filePath, i - 1)
        if material then
          table.insert(materialData, {
            id = material.itemid,
            num = material.num
          })
        end
      end
      if totalNum > self.define.BlueprintMaterialMaxNum then
        materialData[self.define.BlueprintMaterialMaxNum] = {id = -1, num = 0}
      end
    end
  end
  self.data.curBpMaterialData = materialData
  self.data.isCurBpMaterialDataDirty = false
  return materialData
end

function HomelandBackpackModel:GetSellGoods()
  local backpackTypeEnum = GetInst("HomeLandDataManager").define.backpackType
  if self.data.curBackpackType ~= backpackTypeEnum.CreateType then
    return {}
  end
  local subTypeIdList = self:GetSubTypeIdListByType(self.data.curBackpackType, self.data.curSelectType, self.data.curSelectSubType)
  return GetInst("HomeLandDataManager"):GetBackpackShowData(subTypeIdList)
end
