local ShopItemBuyView = Class("ShopItemBuyView", ClassList.UIBaseView)

function ShopItemBuyView:Create(param)
  return ClassList.ShopItemBuyView.new(param)
end

function ShopItemBuyView:Init()
  self.ShopBuyItemFrame = getglobal("ShopItemBuy")
  self.ItemIcon = getglobal("ShopItemBuyIcon")
  self.ItemNum = getglobal("ShopItemBuyNum")
  self.ItemName = getglobal("ShopItemBuyName")
  self.CurrencyIcon = getglobal("ShopItemBuyCurrencyIcon")
  self.Cost = getglobal("ShopItemBuyCost")
  self.CostTips = getglobal("ShopItemBuyCostTips")
  self.ItemDesc = getglobal("ShopItemBuyDesc")
end

function ShopItemBuyView:UpdateBuyItemFrame(propDef)
  SetItemIcon(self.ItemIcon, propDef.ID)
  self.ItemNum:SetText(propDef.Num)
  self.Cost:SetText(propDef.Cost)
  SetItemIcon(self.CurrencyIcon, propDef.PriceID)
  local itemDef = DefMgr:getItemDef(propDef.ID)
  if itemDef ~= nil then
    self.ItemName:SetText(itemDef.Name)
    self.ItemDesc:SetText(itemDef.Desc, 224, 220, 202)
  end
end

function ShopItemBuyView:UpdateBtnState(propDef, btnInfo)
  if not propDef or not btnInfo then
    return
  end
  getglobal("ShopItemBuyWatchAdBtn"):Hide()
  for i = 1, #btnInfo do
    if btnInfo[i].btnType and btnInfo[i].btnType == "buy" then
      local btn = getglobal("ShopItemBuyBuyGoodBtn")
      local icon = self:GetChild("PriceIcon", btn)
      local price = self:GetChild("Price", btn)
      if icon and propDef.PriceID then
        SetItemIcon(icon, propDef.PriceID)
        icon:Show()
      end
      if price and propDef.Cost then
        price:SetText(propDef.Cost)
        price:Show()
      end
      btn:Show()
    elseif btnInfo[i].btnType and btnInfo[i].btnType == "ad" then
      local btn = getglobal("ShopItemBuyWatchAdBtn")
      local icon = self:GetChild("PriceIcon", btn)
      local price = self:GetChild("Price", btn)
      if icon and propDef.PriceID then
        icon:SetTexUV("icon_tv")
        icon:Show()
      end
      if price then
        price:SetText(GetS(362))
        price:Show()
      end
      btn:Show()
    end
  end
  if getglobal("ShopItemBuyWatchAdBtn"):IsShown() then
    getglobal("ShopItemBuyBuyGoodBtn"):SetPoint("bottom", "ShopItemBuyChenDi", "bottom", -122, -7)
  else
    getglobal("ShopItemBuyBuyGoodBtn"):SetPoint("bottom", "ShopItemBuyChenDi", "bottom", 0, -7)
  end
end
