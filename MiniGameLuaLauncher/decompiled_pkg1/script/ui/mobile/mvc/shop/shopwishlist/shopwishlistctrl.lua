local ShopWishListCtrl = Class("ShopWishListCtrl", ClassList.UIBaseCtrl)

function ShopWishListCtrl:Create(param)
  return ClassList.ShopWishListCtrl.new(param)
end

function ShopWishListCtrl:Init(param)
  self.define.wishList = {
    w = 0,
    y = 0,
    row = 1,
    col = 1,
    width = 190,
    height = 190,
    totalY = 30,
    topOffset = 40,
    leftOffset = 40,
    planeWidth = 800,
    rowCount = 4,
    empty = 9280
  }
end

function ShopWishListCtrl:Start()
end

function ShopWishListCtrl:Refresh()
  local wishListCurNum = GetInst("ShopDataManager"):GetWishListCurNum()
  local wishListMaxNum = GetInst("ShopDataManager"):GetWishListMaxNum()
  self.view:SetWishListNum(wishListCurNum, wishListMaxNum)
  local wishList = GetInst("ShopDataManager"):GetWishList()
  self.view:SetWishList(wishList, wishListMaxNum)
  self:ReportViewEvent(wishList)
end

function ShopWishListCtrl:ReportViewEvent(wishList)
  local standby1 = ""
  for key, value in pairs(wishList) do
    if standby1 ~= "" then
      standby1 = standby1 .. ","
    end
    standby1 = standby1 .. value
  end
  standReportEvent("22", "SHOP_AVATAR_WISHLIST", "-", "view", {standby1 = standby1})
  standReportEvent("22", "SHOP_AVATAR_WISHLIST", "Close", "view")
end

function ShopWishListCtrl:Reset()
end

function ShopWishListCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  standReportEvent("22", "SHOP_AVATAR_WISHLIST", "Close", "click")
end

function ShopWishListCtrl:DeleteSkinPart(partIndex)
  local wishList = GetInst("ShopDataManager"):GetWishList()
  local partId = wishList[partIndex]
  
  local function callback()
    local wishList = GetInst("ShopDataManager"):GetWishList()
    local wishListCurNum = GetInst("ShopDataManager"):GetWishListCurNum()
    local wishListMaxNum = GetInst("ShopDataManager"):GetWishListMaxNum()
    if wishListCurNum == 0 then
      self:CloseBtnClicked()
      ShowGameTips(GetS(self.define.wishList.empty))
    else
      self.view:SetWishListNum(wishListCurNum, wishListMaxNum)
      self.view:SetWishList(wishList, wishListMaxNum)
    end
  end
  
  GetInst("ShopDataManager"):DelPartFromWishList(partId, callback)
  standReportEvent("22", "SHOP_AVATAR_WISHLIST", "DeleteAvatar", "click", {standby1 = partId})
end

function ShopWishListCtrl:BuySkinPart(partIndex)
  self.model:SetCurPartIndex(partIndex)
  local wishList = GetInst("ShopDataManager"):GetWishList()
  local partId = wishList[partIndex]
  GetInst("UIManager"):GetCtrl("Shop"):BuySkin(2, {partId})
  standReportEvent("22", "SHOP_AVATAR_WISHLIST", "BuyOne", "click", {standby1 = partId})
end

function ShopWishListCtrl:GetPartDefByIndex(partIndex)
  local partDef
  if partIndex then
    local wishList = GetInst("ShopDataManager"):GetWishList()
    if wishList then
      local partId = wishList[partIndex]
      partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    end
  end
  return partDef
end

function ShopWishListCtrl:RefreshForBuySkin()
  local wishList = GetInst("ShopDataManager"):GetWishList()
  local wishListCurNum = GetInst("ShopDataManager"):GetWishListCurNum()
  local wishListMaxNum = GetInst("ShopDataManager"):GetWishListMaxNum()
  if wishListCurNum == 0 then
    self:CloseBtnClicked()
    ShowGameTips(GetS(self.define.wishList.empty))
  else
    self.view:SetWishListNum(wishListCurNum, wishListMaxNum)
    self.view:SetWishList(wishList, wishListMaxNum)
  end
end
