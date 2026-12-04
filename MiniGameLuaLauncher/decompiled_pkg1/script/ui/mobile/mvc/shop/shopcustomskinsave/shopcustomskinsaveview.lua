local ShopCustomSkinSaveView = Class("ShopCustomSkinSaveView", ClassList.UIBaseView)

function ShopCustomSkinSaveView:Create(param)
  return ClassList.ShopCustomSkinSaveView.new(param)
end

function ShopCustomSkinSaveView:Init()
  self.bean = getglobal("ShopCustomSkinSaveMiniBean")
  self.coin = getglobal("ShopCustomSkinSaveMiniCoin")
  self.page = getglobal("ShopCustomSkinSavePage")
  self.saveUseBtn = getglobal("ShopCustomSkinSaveSaveUseBtn")
  self.savePage = getglobal("ShopCustomSkinSavePage")
  self.ShopCustomSkinSaveBodyDesc = getglobal("ShopCustomSkinSaveBodyDesc")
  self.ShopCustomSkinSaveAvatarVIP = getglobal("ShopCustomSkinSaveAvatarVIP")
  self.ShopCustomSkinSaveAvatarVIPText = self:GetChild("Text", self.ShopCustomSkinSaveAvatarVIP)
end

function ShopCustomSkinSaveView:SetCoinAndBean()
  self:GetChild("Font", self.bean):SetText(AccountManager:getAccountData():getMiniBean())
  self:GetChild("Font", self.coin):SetText(AccountManager:getAccountData():getMiniCoin())
end

function ShopCustomSkinSaveView:SetSkinParts(skinParts)
  self:UpdateByAvatarVIP(skinParts)
  local x = self.define.sliding.x
  local y = self.define.sliding.y
  local row = self.define.sliding.row
  local col = self.define.sliding.col
  local width = self.define.sliding.width
  local height = self.define.sliding.height
  local totalY = self.define.sliding.totalY
  local topOffset = self.define.sliding.topOffset
  local leftOffset = self.define.sliding.leftOffset
  local groupWidth = self.define.sliding.groupWidth
  local rowCount = self.define.sliding.rowCount
  for i = 1, #self.define.parts do
    local planeWidget = self:GetChild("Plane", self.page)
    local groupWidget = self:GetChild("Group" .. i, self.page)
    local parts = skinParts[i]
    if 0 < #parts then
      for j = 1, self.define.maxItemNum do
        local cell = self:GetChild("Item" .. j, groupWidget)
        if j <= #parts then
          row = math.floor((j - 1) / rowCount)
          col = (j - 1) % rowCount
          x = col * width + leftOffset
          y = row * height + topOffset
          local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(parts[j].ModelID)
          self:UpdatePartCellUI(cell, partDef)
          cell:SetPoint("topleft", groupWidget:GetName(), "topleft", x, y)
          cell:Show()
        else
          cell:Hide()
        end
      end
      local groupHeight = y + height
      self:GetChild("Title", groupWidget):SetText(self.define.parts[i].title)
      groupWidget:SetSize(groupWidth, groupHeight)
      groupWidget:SetPoint("top", planeWidget:GetName(), "top", -6, totalY)
      totalY = totalY + groupHeight
      groupWidget:Show()
    else
      groupWidget:Hide()
    end
  end
end

function ShopCustomSkinSaveView:UpdatePartCellUI(cell, partDef)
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

function ShopCustomSkinSaveView:UpdatePartCellBottomBtn(cell, partDef)
  local useBtn = self:GetChild("UseBtn", cell)
  local buyBtn = self:GetChild("BuyBtn", cell)
  local buyLimitTips = self:GetChild("BuyLimit", cell)
  local advertTips = self:GetChild("Advert", cell)
  if partDef.ownedTime == 0 then
    useBtn:Hide()
    buyBtn:Show()
    buyLimitTips:Hide()
    self:UpdatePartCellCost(buyBtn, partDef)
    standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "BuyOne", "view", {
      standby1 = partDef.ModelID
    })
  elseif GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(partDef.ModelID) == 0 then
    useBtn:Hide()
    buyBtn:Hide()
    buyLimitTips:Hide()
  else
    useBtn:Hide()
    buyBtn:Show()
    buyLimitTips:Hide()
    self:UpdatePartCellCost(buyBtn, partDef)
    standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "BuyOne", "view", {
      standby1 = partDef.ModelID
    })
  end
  if partDef.CostType == self.define.costType.advert then
    advertTips:Show()
    buyBtn:Hide()
  elseif partDef.ownedTime == 0 then
    advertTips:Hide()
    buyBtn:Show()
  end
end

function ShopCustomSkinSaveView:UpdatePartCellCost(buyBtn, partDef)
  local customSkinLibCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinLib")
  if customSkinLibCtrl then
    customSkinLibCtrl.view:UpdatePartCellCost(buyBtn, partDef)
  end
end

function ShopCustomSkinSaveView:UpdatePartCellCheckState(cell, partDef)
  local check = self:GetChild("Check", cell)
  check:Hide()
end

function ShopCustomSkinSaveView:UpdatePartCellDeleteBtn(cell, partDef)
  local deleteBtn = self:GetChild("DeleteBtn", cell)
  if partDef.ownedTime == 0 then
    deleteBtn:Show()
    standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "DeleteAvatar", "view", {
      standby1 = partDef.ModelID
    })
  elseif GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(partDef.ModelID) == 0 then
    deleteBtn:Hide()
  else
    deleteBtn:Show()
  end
end

function ShopCustomSkinSaveView:UpdateByAvatarVIP(skinParts)
  local avatarVIP = GetInst("ShopDataManager"):GetAvatarVIP()
  if avatarVIP and skinParts[1] and #skinParts[1] > 0 then
    self.ShopCustomSkinSaveBodyDesc:Hide()
    self.ShopCustomSkinSaveAvatarVIP:Show()
    self.saveUseBtn:Show()
    self.ShopCustomSkinSaveAvatarVIPText:SetText(GetS(30254, GetInst("ShopDataManager"):GetAvatarVIPLeftDay()))
    self.savePage:SetSize(800, 430)
    self.savePage:SetPoint("top", "ShopCustomSkinSaveBg", "top", 9, 135)
    standReportEvent("22", "SHOP_AVATAR_PRESERVE_3", "SaveTryOn", "view")
  else
    self.ShopCustomSkinSaveBodyDesc:Show()
    self.ShopCustomSkinSaveAvatarVIP:Hide()
    self.saveUseBtn:Hide()
    self.savePage:SetSize(800, 470)
    self.savePage:SetPoint("top", "ShopCustomSkinSaveBg", "top", 9, 95)
  end
end

function ShopCustomSkinSaveView:SetTotalPrice(priceData)
  local uiParentKey = "ShopCustomSkinSave"
  local uiKey = "ShopCustomSkinSaveTotalPrice"
  self.coinIcon = getglobal(uiKey .. "Coin")
  self.beanIcon = getglobal(uiKey .. "Bean")
  self.pointIcon = getglobal(uiKey .. "Point")
  self.coinPrice = getglobal(uiKey .. "CoinPrice")
  self.beanPrice = getglobal(uiKey .. "BeanPrice")
  self.pointPrice = getglobal(uiKey .. "PointPrice")
  local priceTarget = {
    {
      name = "coin",
      iconNode = self.coinIcon,
      textNode = self.coinPrice,
      value = priceData[1].value
    },
    {
      name = "bean",
      iconNode = self.beanIcon,
      textNode = self.beanPrice,
      value = priceData[2].value
    },
    {
      name = "point",
      iconNode = self.pointIcon,
      textNode = self.pointPrice,
      value = priceData[3].value
    }
  }
  for index, target in ipairs(priceTarget) do
    local value = priceData[index] and priceData[index].value or 0
    if target.textNode then
      target.textNode:SetText(value)
    end
    if value <= 0 then
      target.textNode:Hide()
      target.iconNode:Hide()
    else
      target.textNode:Show()
      target.iconNode:Show()
    end
  end
  local xStart = 110
  local gap = 60
  local posIndex = 0
  for index, target in ipairs(priceTarget) do
    local value = priceData[index] and priceData[index].value or 0
    target.iconNode:SetPoint("center", uiKey .. "Title", "left", xStart + posIndex * gap, 0)
    print("ShopCustomSkinSaveView:SetTotalPrice", target.name, xStart + posIndex * gap)
    if 0 < value then
      posIndex = posIndex + 1
    end
  end
  local fatherX = -20
  if posIndex == 1 then
    fatherX = 35
  elseif posIndex == 2 then
    fatherX = 0
  elseif posIndex == 3 then
    fatherX = -20
  end
  getglobal(uiKey):SetPoint("center", uiParentKey .. "OneKeyBuyBtn", "center", fatherX, -50)
end
