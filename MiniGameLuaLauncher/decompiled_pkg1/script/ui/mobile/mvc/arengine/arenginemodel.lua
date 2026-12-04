local AbsAREngineModel = {
  data = {
    skinPartDefs = {},
    skinPartTypeDefs = {},
    tryOnSkinParts = {},
    curPartIndex = 1,
    curPartType = 1
  }
}
_G.AbsAREngineModel = AbsAREngineModel

function AbsAREngineModel:init()
  self.__index = self
end

function AbsAREngineModel:onGameEvent(arg1)
end

function AbsAREngineModel:requestOrganizeSkinPartDefs()
  print("requestOrganizeSkinPartDefs(): ")
  local skinPartDefs = self.data.skinPartDefs
  if not skinPartDefs then
    skinPartDefs = {}
    self.data.skinPartDefs = skinPartDefs
  end
  if 0 < #skinPartDefs then
    return
  end
  local ShopDataManager = GetInst("ShopDataManager")
  local srcSkinPartDefs = ShopDataManager:GetSkinPartDefs()
  print("requestOrganizeSkinPartDefs(): #srcSkinPartDefs = ", #srcSkinPartDefs)
  if not srcSkinPartDefs or #srcSkinPartDefs <= 0 then
    ShopDataManager:InitSkinPartDefs()
    srcSkinPartDefs = ShopDataManager:GetSkinPartDefs()
  end
  print("requestOrganizeSkinPartDefs(): #srcSkinPartDefs = ", #srcSkinPartDefs)
  for i = 1, #srcSkinPartDefs do
    if not GetInst("ShopDataManager"):IsBasePart(srcSkinPartDefs[i].ModelID) then
      table.insert(skinPartDefs, srcSkinPartDefs[i])
    end
  end
end

function AbsAREngineModel:requestGetSkinPartTypeDefs(partType)
  return self.data.skinPartTypeDefs[partType]
end

function AbsAREngineModel:requestSetSkinPartTypeDefs()
  self.data.skinPartTypeDefs = {}
  local skinPartDefs = self.data.skinPartDefs
  print("requestSetSkinPartTypeDefs(): #skinPartDefs = ", #skinPartDefs)
  for i = 1, #skinPartDefs do
    local aDef = skinPartDefs[i]
    if not self.data.skinPartTypeDefs[aDef.Part] then
      self.data.skinPartTypeDefs[aDef.Part] = {}
    end
    table.insert(self.data.skinPartTypeDefs[aDef.Part], aDef)
  end
  self.data.skinPartTypeDefs[10] = skinPartDefs
  self:GetPartHistory()
end

function AbsAREngineModel:GetPartHistory()
  self.data.skinPartTypeDefs[11] = {}
  local historyPartDefs = GetInst("ShopDataManager"):GetPartHistory()
  print("GetPartHistory(): #historyPartDefs = ", #historyPartDefs)
  for i = 1, #historyPartDefs do
    local aDef = historyPartDefs[i]
    for j = 1, #self.data.skinPartDefs do
      local bDef = self.data.skinPartDefs[j]
      if aDef.ModelID == bDef.ModelID then
        table.insert(self.data.skinPartTypeDefs[11], aDef)
        break
      end
    end
  end
end

function AbsAREngineModel:requestGetTryOnSkinPart(partType)
  return self.data.tryOnSkinParts[partType]
end

function AbsAREngineModel:requestGetTryOnSkinParts()
  return self.data.tryOnSkinParts
end

function AbsAREngineModel:requestSetCurPartType(partType)
  self.data.curPartType = partType
end

function AbsAREngineModel:requestGetCurPartType()
  return self.data.curPartType
end

function AbsAREngineModel:requestSetCurPartIndex(curPartIndex)
  self.data.curPartIndex = curPartIndex
end

function AbsAREngineModel:requestSetTryOnSkinPart(isTryOn, partType, partId)
  local shieldPartIndexs = {}
  if isTryOn then
    local aShildPartIndex = self:GetShieldPartIndex(partType)
    if aShildPartIndex then
      table.insert(shieldPartIndexs, aShildPartIndex)
    end
    self.data.tryOnSkinParts[partType] = nil
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    if partDef then
      for k, v in pairs(self.data.tryOnSkinParts) do
        local shieldTypes = loadstring("return " .. v.ShieldID)()
        if shieldTypes and 0 < #shieldTypes then
          for c = 1, #shieldTypes do
            local aShieldType = shieldTypes[c]
            if aShieldType == partDef.Part then
              self.data.tryOnSkinParts[k] = nil
            end
          end
        end
      end
      local shieldPartTypes = loadstring("return " .. partDef.ShieldID)()
      if shieldPartTypes and 0 < #shieldPartTypes then
        for i = 1, #shieldPartTypes do
          local aShieldPartType = shieldPartTypes[i]
          local aShildPartIndex = self:GetShieldPartIndex(aShieldPartType)
          if aShildPartIndex then
            table.insert(shieldPartIndexs, aShildPartIndex)
          end
          self.data.tryOnSkinParts[aShieldPartType] = nil
        end
      end
      self.data.tryOnSkinParts[partType] = partDef
    end
  elseif partType and partId then
    self.data.tryOnSkinParts[partType] = nil
  else
    self.data.tryOnSkinParts = {}
  end
  return shieldPartIndexs
end

function AbsAREngineModel:GetShieldPartIndex(shieldPartType)
  if self.data.tryOnSkinParts[shieldPartType] then
    local shieldPartId = self.data.tryOnSkinParts[shieldPartType].ModelID
    if shieldPartId then
      local skinPartTypeDefs = self:requestGetSkinPartTypeDefs(self.data.curPartType)
      for i = 1, #skinPartTypeDefs do
        local aDef = skinPartTypeDefs[i]
        if aDef.Part == shieldPartType and aDef.ModelID == shieldPartId then
          return i
        end
      end
    end
  end
  return nil
end

function AbsAREngineModel:requestInitTryOnSkinParts()
  self.data.tryOnSkinParts = {}
  local defaultSkinParts = {
    {partId = 2, partType = 1},
    {partId = 3, partType = 4},
    {partId = 4, partType = 6}
  }
  for i = 1, #defaultSkinParts do
    local partType = defaultSkinParts[i].partType
    local partId = defaultSkinParts[i].partId
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    self.data.tryOnSkinParts[partType] = partDef
  end
end
