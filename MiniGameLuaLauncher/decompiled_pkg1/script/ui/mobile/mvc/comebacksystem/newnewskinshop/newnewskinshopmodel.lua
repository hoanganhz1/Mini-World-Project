local NewNewSkinShopModel = Class("NewNewSkinShopModel", ClassList.UIBaseModel)

function NewNewSkinShopModel:Create(param)
  return ClassList.NewNewSkinShopModel.new(param)
end

function NewNewSkinShopModel:Init()
  self.data.listinfoSize = 0
  self.data.groupCommendSkins = {}
  self.data.curSeatName = ""
  self.data.curGroupIndex = 0
  self.data.curSeatIndex = 0
end

function NewNewSkinShopModel:Refresh()
  self.data.isScrolling = false
  self.data.scrollTime = 1
end

function NewNewSkinShopModel:SetGroupCommendSkins(skins)
  self.data.groupCommendSkins = skins
end

function NewNewSkinShopModel:GetCurGroupSkins(index)
  return self.data.groupCommendSkins[index] or nil
end

function NewNewSkinShopModel:GetAllGroupCommendSkins()
  return self.data.groupCommendSkins
end

function NewNewSkinShopModel:GetCurGroupIndex()
  return self.data.curGroupIndex
end

function NewNewSkinShopModel:SetCurGroupIndex(groupIndex)
  self.data.curGroupIndex = groupIndex
end

function NewNewSkinShopModel:GetCurSeatIndex()
  return self.data.curSeatIndex
end

function NewNewSkinShopModel:SetCurSeatIndex(seatIndex)
  self.data.curSeatIndex = seatIndex
end

function NewNewSkinShopModel:GetCommendAutoPlayUploadInfo()
  return self.data.otherInfo or {}
end

function NewNewSkinShopModel:SetCommendAutoPlayUploadInfo(param)
  self.data.otherInfo = param or {}
end

function NewNewSkinShopModel:SetScroll(b)
  self.data.isScrolling = b
  self.data.scrollTime = b and 1 or 0
end

function NewNewSkinShopModel:IsScroll()
  return self.data.isScrolling
end

function NewNewSkinShopModel:CheckTime(nowtime)
  if self.data.scrollTime > 0 then
    self.data.scrollTime = self.data.scrollTime - 1
  else
    self.data.isScrolling = false
  end
end

function NewNewSkinShopModel:SetListSize(size)
  self.data.listinfoSize = size
end

function NewNewSkinShopModel:GetListSize()
  return self.data.listinfoSize
end
