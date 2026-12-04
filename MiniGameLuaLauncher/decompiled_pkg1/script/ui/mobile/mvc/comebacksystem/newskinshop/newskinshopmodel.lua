local NewSkinShopModel = Class("NewSkinShopModel", ClassList.UIBaseModel)

function NewSkinShopModel:Create(param)
  return ClassList.NewSkinShopModel.new(param)
end

function NewSkinShopModel:Init()
  self.data.listinfoSize = 0
  self.data.groupCommendSkins = {}
  self.data.curSeatName = ""
  self.data.curGroupIndex = 0
  self.data.curSeatIndex = 0
end

function NewSkinShopModel:Refresh()
  self.data.isScrolling = false
  self.data.scrollTime = 1
end

function NewSkinShopModel:SetGroupCommendSkins(skins)
  self.data.groupCommendSkins = skins
end

function NewSkinShopModel:GetCurGroupSkins(index)
  return self.data.groupCommendSkins[index] or nil
end

function NewSkinShopModel:GetAllGroupCommendSkins()
  return self.data.groupCommendSkins
end

function NewSkinShopModel:GetCurGroupIndex()
  return self.data.curGroupIndex
end

function NewSkinShopModel:SetCurGroupIndex(groupIndex)
  self.data.curGroupIndex = groupIndex
end

function NewSkinShopModel:GetCurSeatIndex()
  return self.data.curSeatIndex
end

function NewSkinShopModel:SetCurSeatIndex(seatIndex)
  self.data.curSeatIndex = seatIndex
end

function NewSkinShopModel:GetCommendAutoPlayUploadInfo()
  return self.data.otherInfo or {}
end

function NewSkinShopModel:SetCommendAutoPlayUploadInfo(param)
  self.data.otherInfo = param or {}
end

function NewSkinShopModel:SetScroll(b)
  self.data.isScrolling = b
  self.data.scrollTime = b and 1 or 0
end

function NewSkinShopModel:IsScroll()
  return self.data.isScrolling
end

function NewSkinShopModel:CheckTime(nowtime)
  if self.data.scrollTime > 0 then
    self.data.scrollTime = self.data.scrollTime - 1
  else
    self.data.isScrolling = false
  end
end

function NewSkinShopModel:SetListSize(size)
  self.data.listinfoSize = size
end

function NewSkinShopModel:GetListSize()
  return self.data.listinfoSize
end
