local main_weaponModel = Class("main_weaponModel", ClassList.UIBaseModel)

function main_weaponModel:Create(param)
  return ClassList.main_weaponModel.new(param)
end

function main_weaponModel:Init(param)
  self.super:Init(param)
  self.define.buyWeaponSkinType = {
    oneDay = 1,
    threeDay = 2,
    sevenDay = 3,
    thirtyDay = 4,
    forever = 5
  }
  self.data.curOwnerWeaponType = self.define.weapon.weaponTypes[1].weaponType
  self.data.ownerWeaponDefs = {}
  self.data.ownerWeaponTypeDefs = {}
  self.data.ownerWeaponTypeDefsByIndex = {}
end

function main_weaponModel:OrganizeOwnedWeaponInfo()
  local weaponSkinData = GetInst("ShopDataManager"):GetAllWeaponSkinData()
  local skinWeaponTypeDefs = ns_shop_forever_weaponskin_config
  local ownerWeaponSkinDef = {}
  for k1, v1 in pairs(weaponSkinData) do
    for k2, v2 in pairs(skinWeaponTypeDefs) do
      if v2.SkinID == k1 then
        table.insert(ownerWeaponSkinDef, v2)
      end
    end
  end
  table.sort(ownerWeaponSkinDef, function(a, b)
    return a.SkinID > b.SkinID
  end)
  self.data.ownerWeaponTypeDefs = {}
  self.data.ownerWeaponTypeDefsByIndex = {}
  for i = 1, #ownerWeaponSkinDef do
    local aDef = ownerWeaponSkinDef[i]
    if not self.data.ownerWeaponTypeDefs[aDef.EffectType] then
      self.data.ownerWeaponTypeDefs[aDef.EffectType] = {}
    end
    table.insert(self.data.ownerWeaponTypeDefs[aDef.EffectType], aDef)
  end
  local count = 0
  for key, value in pairs(self.data.ownerWeaponTypeDefs) do
    count = count + 1
    if not self.data.ownerWeaponTypeDefsByIndex[count] then
      self.data.ownerWeaponTypeDefsByIndex[count] = {}
    end
    self.data.ownerWeaponTypeDefsByIndex[count] = value
  end
  local ownerWeaponDefs = {}
  for i = 1, #ownerWeaponSkinDef do
    local aDef = ownerWeaponSkinDef[i]
    local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(aDef.SkinID)
    if weaponSkinTime <= 0 then
      table.insert(ownerWeaponDefs, aDef)
    end
  end
  self.data.ownerWeaponDefs = ownerWeaponDefs
end

function main_weaponModel:GetCurOwnerWeaponType()
  return self.data.curOwnerWeaponType
end

function main_weaponModel:SetCurOwnerWeaponType(weaponType)
  self.data.curOwnerWeaponType = weaponType
end

function main_weaponModel:GetOwnerWeaponSkinTypeDefs()
  return self.data.ownerWeaponTypeDefs
end

function main_weaponModel:GetOwnerWeaponSkinDefs()
  return self.data.ownerWeaponDefs
end

function main_weaponModel:GetOwnerWeaponSkinTypeDefsByIndex()
  return self.data.ownerWeaponTypeDefsByIndex
end

function main_weaponModel:GetWeaponSkinCurProficiency(type, curTag)
  local needValue = 0
  curTag = curTag and curTag + 1 or 1
  local weaponProficiencyDefs = ns_business_config.weaponProficiency
  for index, value in ipairs(weaponProficiencyDefs) do
    if value.type == type and value.tag == curTag then
      needValue = value.maxValue
      break
    end
  end
  return needValue
end
