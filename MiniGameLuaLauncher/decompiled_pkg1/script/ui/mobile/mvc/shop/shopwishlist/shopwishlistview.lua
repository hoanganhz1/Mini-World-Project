local ShopWishListView = Class("ShopWishListView", ClassList.UIBaseView)

function ShopWishListView:Create(param)
  return ClassList.ShopWishListView.new(param)
end

function ShopWishListView:Init()
  self.numText = getglobal("ShopWishListPagePlaneNum")
  self.page = getglobal("ShopWishListPage")
end

function ShopWishListView:SetWishListNum(curNum, maxNum)
  local text = "" .. curNum .. "/" .. maxNum
  self.numText:SetText(text)
end

function ShopWishListView:SetWishList(wishList, maxNum)
  local x = self.define.wishList.x
  local y = self.define.wishList.y
  local row = self.define.wishList.row
  local col = self.define.wishList.col
  local width = self.define.wishList.width
  local height = self.define.wishList.height
  local totalY = self.define.wishList.totalY
  local topOffset = self.define.wishList.topOffset
  local leftOffset = self.define.wishList.leftOffset
  local planeWidth = self.define.wishList.planeWidth
  local rowCount = self.define.wishList.rowCount
  local planeWidget = self:GetChild("Plane", self.page)
  for i = 1, maxNum do
    local cell = self:GetChild("Item" .. i, self.page)
    if i <= #wishList then
      local partId = wishList[i]
      row = math.floor((i - 1) / rowCount)
      col = (i - 1) % rowCount
      x = col * width + leftOffset
      y = row * height + topOffset
      local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
      self:UpdatePartCellUI(cell, partDef)
      cell:SetPoint("topleft", planeWidget:GetName(), "topleft", x, y)
      cell:Show()
    else
      cell:Hide()
    end
  end
  totalY = totalY + y + height
  local boxHeight = self.page:GetRealHeight()
  if totalY < boxHeight then
    totalY = boxHeight
  end
  planeWidget:SetSize(planeWidth, totalY)
end

function ShopWishListView:UpdatePartCellUI(cell, partDef)
  if not partDef then
    return
  end
  local customSkinLibCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinLib")
  if customSkinLibCtrl then
    customSkinLibCtrl.view:UpdatePartCellIcon(cell, partDef)
    customSkinLibCtrl.view:UpdatePartCellExperienceState(cell, partDef)
    customSkinLibCtrl.view:UpdatePartCellTag(cell, partDef)
  end
  self:UpdatePartCellBottomBtn(cell, partDef)
  self:UpdatePartCellCheckState(cell, partDef)
  self:UpdatePartCellDeleteBtn(cell, partDef)
end

function ShopWishListView:UpdatePartCellBottomBtn(cell, partDef)
  local useBtn = self:GetChild("UseBtn", cell)
  local buyBtn = self:GetChild("BuyBtn", cell)
  local buyLimitTips = self:GetChild("BuyLimit", cell)
  if partDef.ownedTime ~= -1 then
    useBtn:Hide()
    buyBtn:Show()
    buyLimitTips:Hide()
    self:UpdatePartCellCost(buyBtn, partDef)
    standReportEvent("22", "SHOP_AVATAR_WISHLIST", "BuyOne", "view", {
      standby1 = partDef.ModelID
    })
  else
    useBtn:Hide()
    buyBtn:Hide()
    buyLimitTips:Hide()
  end
end

function ShopWishListView:UpdatePartCellCost(buyBtn, partDef)
  local customSkinLibCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinLib")
  if customSkinLibCtrl then
    customSkinLibCtrl.view:UpdatePartCellCost(buyBtn, partDef)
  end
end

function ShopWishListView:UpdatePartCellCheckState(cell, partDef)
  local check = self:GetChild("Check", cell)
  check:Hide()
end

function ShopWishListView:UpdatePartCellDeleteBtn(cell, partDef)
  local deleteBtn = self:GetChild("DeleteBtn", cell)
  if partDef.ownedTime ~= -1 then
    deleteBtn:Show()
    standReportEvent("22", "SHOP_AVATAR_WISHLIST", "DeleteAvatar", "view", {
      standby1 = partDef.ModelID
    })
  else
    deleteBtn:Hide()
  end
end
