local ShopItemView = Class("ShopItemView", ClassList.UIBaseView)

function ShopItemView:Create(param)
  return ClassList.ShopItemView.new(param)
end

function ShopItemView:Init()
  self.shopItemPropBox = getglobal("ShopItemPropBox")
  self.shopItemPropBoxPlane = getglobal("ShopItemPropBoxPlane")
  self.shopItemChargeVipBtn = getglobal("ShopItemChargeVipBtn")
  self.shopItemDescTips = getglobal("ShopItemDescTips")
  self.shopBuyItemFrame = getglobal("ShopItemBuyItemFrame")
  self:ItemLayout()
end

function ShopItemView:ItemLayout()
  for i = 1, self.define.propBoxMaxNum / 2 do
    for j = 1, 2 do
      local prop = self:GetChild("Item" .. (i - 1) * 2 + j, self.shopItemPropBox)
      if j == 1 then
        prop:SetPoint("topright", "ShopItemPropBoxPlane", "top", -7, (i - 1) * 140 + 10)
      else
        prop:SetPoint("topleft", "ShopItemPropBoxPlane", "top", 7, (i - 1) * 140 + 10)
      end
    end
  end
  self.propBoxRealHeight = self.shopItemPropBox:GetRealHeight2()
  self.propBoxRealWidth = self.shopItemPropBox:GetRealWidth2()
  self.shopItemPropBoxPlane:SetSize(self.propBoxRealWidth, self.propBoxRealHeight)
end

function ShopItemView:UpdateShopItemPropBoxPlaneHeight(num)
  local plane = self.shopItemPropBoxPlane
  if num == 0 then
    plane:SetSize(self.propBoxRealWidth, self.propBoxRealHeight)
    return
  end
  local row = math.ceil(num / 2)
  if row <= 4 then
    row = 4
  end
  if plane ~= nil and num ~= 0 then
    plane:SetSize(self.propBoxRealWidth, row * 140)
  end
  self.shopItemPropBox:resetOffsetPos()
end

function ShopItemView:UpdateShopItemPropBox(propList)
  if not propList then
    return
  end
  self:UpdateShopItemPropBoxPlaneHeight(#propList)
  if not propList and #propList == 0 then
    return
  end
  local t_PropList = propList
  for i = 1, self.define.propBoxMaxNum do
    local item = self:GetChild("Item" .. i, self.shopItemPropBox)
    if i <= #t_PropList then
      item:Show()
      item:SetClientUserData(0, i)
      local bkg = self:GetChild("Bkg", item)
      local icon = self:GetChild("Icon", item)
      local rightNum = self:GetChild("RightNum", item)
      local name = self:GetChild("Name", item)
      local currencyIcon = self:GetChild("CurrencyIcon", item)
      local cost = self:GetChild("Cost", item)
      local desc = self:GetChild("Desc", item)
      local tag = self:GetChild("Tag", item)
      local tagName = self:GetChild("TagName", item)
      local iconBkg = self:GetChild("IconBkg", item)
      local vipIcon = self:GetChild("VipIcon", item)
      local vipCost = self:GetChild("VipCost", item)
      local miniIcon = self:GetChild("MiniIcon", item)
      local chip = self:GetChild("Chip", item)
      local redTag = self:GetChild("RedTag", item)
      icon:Show()
      rightNum:Show()
      name:Show()
      currencyIcon:Show()
      cost:Show()
      desc:Show()
      tag:Show()
      tagName:Show()
      vipIcon:Hide()
      vipCost:Hide()
      miniIcon:Hide()
      chip:Hide()
      redTag:Hide()
      local itemDef = ItemDefCsv:get(t_PropList[i].ID)
      if itemDef then
        SetItemIcon(icon, t_PropList[i].ID)
        name:SetText(itemDef.Name)
      end
      rightNum:SetText("\195\151" .. t_PropList[i].Num)
      cost:SetText(t_PropList[i].Cost)
      local scale = UIFrameMgr:GetScreenScaleY()
      local offsetX = name:GetTextExtentWidth(t_PropList[i].Cost) / scale + 3
      currencyIcon:SetPoint("right", cost:GetName(), "right", -offsetX, 0)
      desc:SetText(t_PropList[i].Desc, 254, 249, 209)
      if 0 < t_PropList[i].Tag then
        tag:Show()
        if t_PropList[i].Tag == 1 then
          tagName:SetText(GetS(191))
        elseif t_PropList[i].Tag == 2 then
          tagName:SetText(GetS(626))
        end
        bkg:SetTextureHuiresXml("ui/mobile/texture0/homechest.xml")
        bkg:SetTexUV("board_shop_recharge_p.png")
      else
        tag:Hide()
        tagName:SetText("")
        bkg:SetTextureHuiresXml("ui/mobile/texture0/homechest.xml")
        bkg:SetTexUV("board_shop_recharge_y.png")
      end
      standReportEvent("22", "SHOP_PREFERENCE_PRON", "PronShow", "view", {
        slot = i,
        standby1 = itemDef.ID
      })
    else
      item:Hide()
    end
  end
end

function ShopItemView:UpdateShopItemUIShowInfo()
  self.shopItemDescTips:SetText(GetS(128))
  local apiId = GetClientInfo():getApiId()
  if isQQGame() then
    self.shopItemChargeVipBtn:Show()
    self:GetChild("Normal", self.shopItemChargeVipBtn):SetTexUV("gztq_xflz")
    self:GetChild("PushedBG", self.shopItemChargeVipBtn):SetTexUV("gztq_xflz")
  elseif apiId == 109 then
    self.shopItemChargeVipBtn:Show()
    self:GetChild("Normal", self.shopItemChargeVipBtn):SetTexUV("gztq_xfhz")
    self:GetChild("PushedBG", self.shopItemChargeVipBtn):SetTexUV("gztq_xfhz")
  else
    self.shopItemChargeVipBtn:Hide()
  end
end

function ShopItemView:ShowBuyItemFrame(isShow)
  if isShow then
    self.shopBuyItemFrame:Show()
  else
    self.shopBuyItemFrame:Hide()
  end
end

function ShopItemView:UpdateBuyItemFrame(propDef)
  local icon = self:GetChild("Icon", self.shopBuyItemFrame)
  local num = self:GetChild("Num", self.shopBuyItemFrame)
  local name = self:GetChild("Name", self.shopBuyItemFrame)
  local cost = self:GetChild("Cost", self.shopBuyItemFrame)
  local desc = self:GetChild("Desc", self.shopBuyItemFrame)
  SetItemIcon(icon, propDef.ID)
  num:SetText(propDef.Num)
  local itemDef = ItemDefCsv:get(propDef.ID)
  if itemDef ~= nil then
    name:SetText(itemDef.Name)
    desc:SetText(itemDef.Desc, 224, 220, 202)
  end
  cost:SetText(propDef.Cost)
end

function ShopItemView:UpdateSendBtnFrame(isShow)
  local buyBtn = self:GetChild("BuyBtn", self.shopBuyItemFrame)
  local sendBtn = self:GetChild("SendBtn", self.shopBuyItemFrame)
  if isShow then
    sendBtn:Show()
    buyBtn:SetPoint("bottom", "ShopItemBuyItemFrameChenDi", "bottom", -122, -7)
  else
    sendBtn:Hide()
    buyBtn:SetPoint("bottom", "ShopItemBuyItemFrameChenDi", "bottom", 0, -7)
  end
end
