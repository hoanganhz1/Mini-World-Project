local WeaponSkin_Data = Class("WeaponSkin_Data")
local instance

function WeaponSkin_Data:GetInst()
  if instance == nil then
    instance = ClassList.WeaponSkin_Data.instance()
  end
  return instance
end

function WeaponSkin_Data:Init()
  self.skinInfos = {}
  self.washDatas = {}
end

function WeaponSkin_Data:GetStrKey(val)
  if not val then
    return ""
  end
  return val .. ""
end

function WeaponSkin_Data:UpdateUserWeapnSkinData(skinList)
  for uin, skinIdList in pairs(skinList) do
    self:ResetUserWeaponSkinInfo(uin, skinIdList)
  end
  print("UpdateUserWeapnSkinData", self.skinInfos)
end

function WeaponSkin_Data:ResetUserWeaponSkinInfo(uin, list)
  uin = self:GetStrKey(uin)
  self.skinInfos[uin] = {}
  for toolType, skinId in pairs(list) do
    self.skinInfos[uin][toolType] = skinId
  end
end

function WeaponSkin_Data:GetUserWeaponSkinInfo(uin)
  uin = self:GetStrKey(uin)
  return self.skinInfos[uin]
end

function WeaponSkin_Data:GetAllUserSkinDatasCopy()
  return table.clone(self.skinInfos)
end

function WeaponSkin_Data:ClearUserSkinWashData()
  self.washDatas = {}
end

function WeaponSkin_Data:GetUserSkinWashData(uin)
  uin = self:GetStrKey(uin)
  return self.washDatas[uin]
end

function WeaponSkin_Data:UpdateUserSkinWashData(uin, retdata)
  uin = self:GetStrKey(uin)
  local washdata = retdata and retdata.data or {}
  self.washDatas[uin] = {data = washdata}
end
