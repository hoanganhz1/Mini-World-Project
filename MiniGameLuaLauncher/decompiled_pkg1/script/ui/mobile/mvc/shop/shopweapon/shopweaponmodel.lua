local ShopWeaponModel = Class("ShopWeaponModel", ClassList.UIBaseModel)

function ShopWeaponModel:Create(param)
  return ClassList.ShopWeaponModel.new(param)
end

function ShopWeaponModel:Init()
  self.data.tabOpenList = {}
  self.data.curTabType = self.define.tabType.weaponSkinLib
  self.data.curWeaponType = self.define.weapon.weaponTypes[1].weaponType
  self.data.weaponDefs = {}
  self.data.weaponTypeDefs = {}
  self.data.curWeaponSortType = self.define.weaponSort.sortType.default
  self.data.curSelectWeaponDef = {}
  self.data.curOwnerWeaponType = self.define.weapon.weaponTypes[1].weaponType
  self.data.ownerWeaponTypeDefs = {}
  self.data.skinSeatInfo = {}
end

function ShopWeaponModel:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function ShopWeaponModel:GetTabOpenList()
  return self.data.tabOpenList
end

function ShopWeaponModel:ClearTabOpenList()
  self.data.tabOpenList = {}
end

function ShopWeaponModel:GetCurTabType()
  return self.data.curTabType
end

function ShopWeaponModel:SetCurTabType(tabType)
  self.data.curTabType = tabType
end

function ShopWeaponModel:GetCurWeaponType()
  return self.data.curWeaponType
end

function ShopWeaponModel:SetCurWeaponType(weaponType)
  self.data.curWeaponType = weaponType
end

function ShopWeaponModel:SortWeaponDefs(sortType)
  local function calDefaultSortWeight(weaponDef1, weaponDef2)
    local weight1 = 0
    
    local weight2 = 0
    if weaponDef1 and weaponDef2 then
      if self:IsLimitSaleWeapon(weaponDef1) and weaponDef1.Tag == self.define.weaponTag.limit then
        weight1 = weight1 + self.define.weaponSort.sortBase1
      end
      if self:IsLimitSaleWeapon(weaponDef2) and weaponDef2.Tag == self.define.weaponTag.limit then
        weight2 = weight2 + self.define.weaponSort.sortBase1
      end
      if weaponDef1.Tag == self.define.weaponTag.hot then
        weight1 = weight1 + self.define.weaponSort.sortBase2
      end
      if weaponDef2.Tag == self.define.weaponTag.hot then
        weight2 = weight2 + self.define.weaponSort.sortBase2
      end
      weight1 = weight1 + weaponDef1.SkinID
      weight2 = weight2 + weaponDef2.SkinID
    end
    return weight1, weight2
  end
  
  local function defaultSortFuc(weaponDef1, weaponDef2)
    local weight1, weight2 = calDefaultSortWeight(weaponDef1, weaponDef2)
    if weight2 < weight1 then
      return true
    elseif weight1 == weight2 then
      return false
    else
      return false
    end
  end
  
  local function timeSortFuc(weaponDef1, weaponDef2)
    local weight1, weight2 = calDefaultSortWeight(weaponDef1, weaponDef2)
    if weight1 < weight2 then
      return true
    elseif weight1 == weight2 then
      return false
    else
      return false
    end
  end
  
  local function getPriceWeight(weaponDef1, weaponDef2)
    local weight1 = 0
    local weight2 = 0
    if weaponDef1.CostType == self.define.weaponSort.costType.prop then
      weight1 = weight1 + self.define.weaponSort.sortBase2
      weight1 = weight1 + weaponDef1.Num
    end
    if weaponDef2.CostType == self.define.weaponSort.costType.prop then
      weight2 = weight2 + self.define.weaponSort.sortBase2
      weight2 = weight2 + weaponDef2.Num
    end
    if weaponDef1.CostType == self.define.weaponSort.costType.coin then
      if weaponDef1.CostID == self.define.weaponSort.coinType.coin then
        weight1 = weight1 + self.define.weaponSort.sortBase1
        weight1 = weight1 + weaponDef1.Cost
      end
      if weaponDef1.CostID == self.define.weaponSort.coinType.bean then
        weight1 = weight1 + weaponDef1.Cost
      end
    end
    if weaponDef2.CostType == self.define.weaponSort.costType.coin then
      if weaponDef2.CostID == self.define.weaponSort.coinType.coin then
        weight2 = weight2 + self.define.weaponSort.sortBase1
        weight2 = weight2 + weaponDef2.Cost
      end
      if weaponDef2.CostID == self.define.weaponSort.coinType.bean then
        weight2 = weight2 + weaponDef2.Cost
      end
    end
    return weight1, weight2
  end
  
  local function priceRiseSortFuc(weaponDef1, weaponDef2)
    local weight1, weight2 = getPriceWeight(weaponDef1, weaponDef2)
    if weight1 < weight2 then
      return true
    elseif weight1 == weight2 then
      return false
    else
      return false
    end
  end
  
  local function priceDropSortFuc(weaponDef1, weaponDef2)
    local weight1, weight2 = getPriceWeight(weaponDef1, weaponDef2)
    if weight2 < weight1 then
      return true
    elseif weight1 == weight2 then
      return false
    else
      return false
    end
  end
  
  if sortType == self.define.weaponSort.sortType.default then
    table.sort(self.data.weaponDefs, defaultSortFuc)
  elseif sortType == self.define.weaponSort.sortType.time then
    table.sort(self.data.weaponDefs, timeSortFuc)
  elseif sortType == self.define.weaponSort.sortType.priceRise then
    table.sort(self.data.weaponDefs, priceRiseSortFuc)
  elseif sortType == self.define.weaponSort.sortType.priceDrop then
    table.sort(self.data.weaponDefs, priceDropSortFuc)
  end
  self:SetWeaponTypeDefs()
end

function ShopWeaponModel:IsLimitSaleWeapon(weaponDef)
  if weaponDef and weaponDef.SellBeginTime and weaponDef.SellEndTime and weaponDef.SellBeginTime > 0 and weaponDef.SellEndTime > 0 then
    local curTime = AccountManager:getSvrTime()
    if curTime > weaponDef.SellBeginTime and curTime < weaponDef.SellEndTime then
      return true
    end
  end
  return false
end

function ShopWeaponModel:IsInSaleWeapon(weaponDef)
  local BeginTime = weaponDef.BeginTime or 0
  local EndTime = weaponDef.EndTime and weaponDef.EndTime ~= 0 and weaponDef.EndTime or math.huge
  local curTime = AccountManager:getSvrTime()
  if BeginTime > curTime or EndTime < curTime then
    return false
  end
  return true
end

function ShopWeaponModel:IsInCloseEnv(CloseEnv)
  local env = GetIWorldConfig():getGameData("game_env") or 0
  if type(CloseEnv) == "string" and CloseEnv ~= "" then
    if string.find(CloseEnv, ",") then
      local CloseEnvList = string.split(CloseEnv, ",")
      if next(CloseEnvList) then
        for _, Env in ipairs(CloseEnvList) do
          if tostring(env) == Env then
            return false
          end
        end
      end
    end
  elseif type(CloseEnv) == "number" and env == CloseEnv then
    return false
  end
  return true
end

function ShopWeaponModel:IsOpenMinVersion(version_min)
  if type(version_min) == "string" and version_min ~= "" then
    local version_min_ = GetClientInfo():clientVersionFromStr(version_min)
    local version_now_ = GetClientInfo():GetClientVersion()
    if version_min_ > version_now_ then
      return false
    end
  end
  return true
end

function ShopWeaponModel:SetWeaponTypeDefs()
  self.data.weaponTypeDefs = {}
  for i = 1, #self.data.weaponDefs do
    local aDef = self.data.weaponDefs[i]
    if not self.data.weaponTypeDefs[aDef.EffectType] then
      self.data.weaponTypeDefs[aDef.EffectType] = {}
    end
    table.insert(self.data.weaponTypeDefs[aDef.EffectType], aDef)
  end
  self.data.weaponTypeDefs[10] = self.data.weaponDefs
end

function ShopWeaponModel:GetCurWeaponSortType()
  return self.data.curWeaponSortType
end

function ShopWeaponModel:SetCurWeaponSortType(curWeaponSortType)
  self.data.curWeaponSortType = curWeaponSortType
end

function ShopWeaponModel:SetWeaponSearchKey(key)
  self.data.weaponSearchKey = key
end

function ShopWeaponModel:GetWeaponSkinTypeDefs(weaponType)
  if weaponType ~= self.define.searchWeaponType then
    return self.data.weaponTypeDefs[weaponType] or {}
  else
    local searchWeaponTypeDefs = {}
    for i = 1, #self.data.weaponTypeDefs[10] do
      local aWeaponDef = self.data.weaponTypeDefs[10][i]
      local aWeaponName = ""
      if aWeaponDef and aWeaponDef.Name ~= "" then
        aWeaponName = aWeaponDef.Name
      end
      if string.find(aWeaponName, self.data.weaponSearchKey) then
        table.insert(searchWeaponTypeDefs, aWeaponDef)
      end
    end
    return searchWeaponTypeDefs
  end
end

function ShopWeaponModel:GetWeaponIndex(SkinID)
  local weaponIndex = 0
  for i = 1, #self.data.weaponTypeDefs[10] do
    local aWeaponDef = self.data.weaponTypeDefs[10][i]
    if aWeaponDef and aWeaponDef.SkinID == SkinID then
      weaponIndex = i
      break
    end
  end
  return weaponIndex
end

function ShopWeaponModel:OrganizeSkinWeaponDefs()
  self.data.weaponDefs = {}
  if next(ns_shop_forever_weaponskin_config) then
    for key, value in pairs(ns_shop_forever_weaponskin_config) do
      if self:IsInSaleWeapon(value) and self:IsOpenMinVersion(value.CltVersion) and self:IsInCloseEnv(value.CloseEnv) then
        table.insert(self.data.weaponDefs, value)
      end
    end
  end
  self:SortWeaponDefs(self.data.curWeaponSortType)
end

function ShopWeaponModel:GetCurSelectWeapon()
  return self.data.curSelectWeaponDef
end

function ShopWeaponModel:SetCurSelectWeapon(weaponIndex)
  local curWeaponType = self:GetCurWeaponType()
  local skinWeaponTypeDefs = self:GetWeaponSkinTypeDefs(curWeaponType)
  if skinWeaponTypeDefs[weaponIndex] then
    self.data.curSelectWeaponDef = skinWeaponTypeDefs[weaponIndex]
  else
    self.data.curSelectWeaponDef = {}
  end
end

function ShopWeaponModel:OrganizeOwnedWeaponInfo()
  local weaponSkinData = GetInst("ShopDataManager"):GetAllWeaponSkinData()
  local skinWeaponTypeDefs = self.data.weaponDefs
  local ownerWeaponSkinDef = {}
  for k1, v1 in pairs(weaponSkinData) do
    for k2, v2 in pairs(skinWeaponTypeDefs) do
      if v2.SkinID == k1 then
        table.insert(ownerWeaponSkinDef, v2)
      end
    end
  end
  self.data.ownerWeaponTypeDefs = {}
  for i = 1, #ownerWeaponSkinDef do
    local aDef = ownerWeaponSkinDef[i]
    if not self.data.ownerWeaponTypeDefs[aDef.EffectType] then
      self.data.ownerWeaponTypeDefs[aDef.EffectType] = {}
    end
    table.insert(self.data.ownerWeaponTypeDefs[aDef.EffectType], aDef)
  end
  self.data.ownerWeaponTypeDefs[10] = ownerWeaponSkinDef
end

function ShopWeaponModel:GetCurOwnerWeaponType()
  return self.data.curOwnerWeaponType
end

function ShopWeaponModel:SetCurOwnerWeaponType(weaponType)
  self.data.curOwnerWeaponType = weaponType
end

function ShopWeaponModel:GetOwnerWeaponSkinTypeDefs(weaponType)
  return self.data.ownerWeaponTypeDefs[weaponType] or {}
end
