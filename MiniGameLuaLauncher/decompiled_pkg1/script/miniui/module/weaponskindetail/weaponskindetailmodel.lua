local weaponSkinDetailModel = Class("weaponSkinDetailModel", ClassList.UIBaseModel)

function weaponSkinDetailModel:Create(param)
  return ClassList.weaponSkinDetailModel.new(param)
end

function weaponSkinDetailModel:Init(param)
  self.super:Init(param)
  self.data.weaponDetail = nil
end

function weaponSkinDetailModel:GetWeaponDetail()
  return self.data.weaponDetail
end

function weaponSkinDetailModel:SetWeaponDetail(val)
  self.data.weaponDetail = val
end

function weaponSkinDetailModel:GetShowType()
  return self.data.showType
end

function weaponSkinDetailModel:SetShowType(showType)
  self.data.showType = showType or 0
end
