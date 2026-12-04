local MysticalShopView = Class("MysticalShopView", ClassList.UIBaseView)
local ScreenHeight_View = 0

function MysticalShopView:Create(param)
  return ClassList.MysticalShopView.new(param)
end

function MysticalShopView:Init()
  self.titleText = getglobal("MysticalShopTopPanelName")
  self.top = getglobal("MysticalShopTopPanel")
  self.miniCoin = self:GetChild("MyMiniCoin", self.top)
  self.miniCoinText = self:GetChild("Font", self.miniCoin)
  self.miniCoinAnim = self:GetChild("UvA", self.miniCoin)
  self.manorCoin = self:GetChild("MyManorCoin", self.top)
  self.manorCoinText = self:GetChild("Font", self.manorCoin)
  self.manorCoinAnim = self:GetChild("UvA", self.manorCoin)
  self.emptyView = getglobal("MysticalShopNull")
  self.emptyTitle = getglobal("MysticalShopNullTitle")
  self.DetailPanel = getglobal("MysticalShopDetailPanel")
  self.DetailIcon = self:GetChild("Icon", self.DetailPanel)
  self.DetailLevel = self:GetChild("Level", self.DetailPanel)
  self.DetailName = self:GetChild("Name", self.DetailPanel)
  self.DetailOwnNum = self:GetChild("OwnNum", self.DetailPanel)
  self.DetailPricePre = self:GetChild("PricePre", self.DetailPanel)
  self.DetailPrice = self:GetChild("Price", self.DetailPanel)
  self.DetailPriceIcon = self:GetChild("PriceIcon", self.DetailPanel)
  self.DetailDesc = self:GetChild("Desc", self.DetailPanel)
  self.DetailLable = self:GetChild("Lable", self.DetailPanel)
  self.DetailEdit = self:GetChild("Edit", self.DetailPanel)
  self.DetailTotalPrice = self:GetChild("TotalPrice", self.DetailPanel)
  self.DetailTotalPriceIcon = self:GetChild("TotalPriceIcon", self.DetailPanel)
  self.DetailSaleBtn = self:GetChild("SaleBtn", self.DetailPanel)
  self.DetailBuyBtn = self:GetChild("BuyBtn", self.DetailPanel)
  self.DetailAddBtn = self:GetChild("AddBtn", self.DetailPanel)
  self.listView = getglobal("MysticalShopListView")
  self.listViewPlane = self:GetChild("Plane", self.listView)
  self.priceTips = getglobal("MysticalShopPriceTips")
  self.topNpcIcon = getglobal("MysticalShopTopPanelRoleIcon")
  self.npcIcon = getglobal("MysticalShopRoleIcon")
  self:ScaleAdjust()
end

function MysticalShopView:GetItemListView()
  return self.listView
end

function MysticalShopView:InitItemListView(data)
  if not data or not next(data) then
    self.emptyView:Show()
    self.emptyTitle:Show()
    self.DetailPanel:Hide()
  else
    self.emptyView:Hide()
    self.emptyTitle:Hide()
    self.DetailPanel:Show()
  end
  local listViewCfg = self.define.listViewCfg
  self.listView:initData(listViewCfg.width, listViewCfg.height, 0, listViewCfg.cellCountOfRow)
end

function MysticalShopView:SetBusinessInfo(businessInfo)
  self.titleText:SetAnchorOffset(90, 0)
  self.titleText:SetText(GetS(41258))
  if businessInfo then
    local mysticalDef = DefMgr:getHomeMystiaclDef(businessInfo.MysticalLv)
    if mysticalDef then
      self.priceTips:SetText(GetS(mysticalDef.Desc), 61, 69, 70)
      self.topNpcIcon:SetTexture(string.format("ui/roleicons/%d.png", mysticalDef.Icon), true)
      self.npcIcon:SetTexture(string.format("ui/roleicons/%d.png", mysticalDef.Icon), true)
    end
  end
end

function MysticalShopView:ShowMiniCoinAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.miniCoinText:GetText())
    local curNum = AccountManager:getAccountData():getMiniCoin()
    if lastNum < curNum then
      self.miniCoinAnim:SetUVAnimation(60, false)
    end
  end
end

function MysticalShopView:SetMiniCoinText(coinNum)
  self.miniCoinText:SetText(coinNum)
end

function MysticalShopView:ShowManorCoinAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.manorCoinText:GetText())
    local curNum = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    if lastNum < curNum then
      self.manorCoinAnim:SetUVAnimation(60, false)
    end
  end
end

function MysticalShopView:SetManorCoinText(manorCoinNum)
  self.manorCoinText:SetText(manorCoinNum)
end

function MysticalShopView:UpdateItemCell(index, itemList, curCellIndex)
  local index = index + 1
  local cell, uiIndex = self.listView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = "MysticalShopItemList" .. "Item" .. uiIndex
    local templateName = "MysticalShopCell"
    local tableViewName = self.listView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateItemCellUI(index, itemList, cell, curCellIndex)
  return cell
end

function MysticalShopView:UpdateItemCellUI(index, itemList, cell, curCellIndex)
  if itemList[index] then
    local def = itemList[index].Def
    if def then
      local icon = self:GetChild("Icon", cell)
      SetItemIcon(icon, itemList[index].ItemID)
      self:GetChild("Name", cell):SetText(def.Name)
      local homeItemDef = itemList[index].homeDef or GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemList[index].ItemID)
      if homeItemDef and homeItemDef.HomeLv and homeItemDef.HomeLv > 0 then
        self:GetChild("Level", cell):SetText(string.format("%d" .. GetS(479), homeItemDef.HomeLv))
      else
        self:GetChild("Level", cell):SetText("")
      end
      local can_sell_num = itemList[index].can_sell_num or 0
      self:GetChild("CanSellNum", cell):SetText(GetS(41573, can_sell_num))
      local ownNum = itemList[index].goods_num
      self:GetChild("OwnNum", cell):SetText(ownNum)
      if ownNum < 1 or can_sell_num < 1 then
        icon:SetGray(true)
      else
        icon:SetGray(false)
      end
      cell:SetClientID(index)
      self:SetItemCellSelect(index, index == curCellIndex, cell)
    end
  end
end

function MysticalShopView:SetItemCellSelect(index, isSelected, curCell)
  if not index then
    return
  end
  local cell = self.listView:cellAtIndex(index - 1)
  cell = cell or curCell
  if cell then
    if isSelected then
      self:GetChild("Selected", cell):Show()
    else
      self:GetChild("Selected", cell):Hide()
    end
  end
end

function MysticalShopView:UpdateDetailFrame(cellData, ownNum, priceRatio)
  local def = cellData.Def
  if def then
    SetItemIcon(self.DetailIcon, cellData.ItemID)
    local homeItemDef = cellData.homeDef or GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", cellData.ItemID)
    if homeItemDef and homeItemDef.HomeLv and homeItemDef.HomeLv > 0 then
      self.DetailLevel:SetText(string.format("%d" .. GetS(479), homeItemDef.HomeLv))
    else
      self.DetailLevel:SetText("")
    end
    self.DetailName:SetText(def.Name)
    self.DetailOwnNum:SetText(GetS(4868) .. string.format("#c3D4546%d", ownNum), 101, 116, 118)
    self.DetailPricePre:SetText(GetS(41145) .. "\239\188\154")
    self.DetailPrice:SetText(string.format("#c657476%d#n#cFA7A0F(+%d)#n", cellData.CostNum, math.floor(cellData.CostNum * priceRatio / 100)))
    self.DetailEdit:SetText(cellData.can_sell_num <= cellData.goods_num and cellData.can_sell_num or cellData.goods_num)
    self.DetailAddBtn:SetGray(0 < cellData.goods_num and cellData.goods_num >= cellData.can_sell_num)
    self.DetailTotalPrice:SetText(string.format("#c3d4546%d#n", 0))
    self.DetailDesc:SetText(def.Desc, 101, 116, 118)
    homelandFrameCostIconDeal(self.DetailPriceIcon, cellData.CostType, cellData.CostItemID)
    self:UpdateTotalPrice(cellData, priceRatio)
  end
end

function MysticalShopView:UpdateEdit(changeValue, cellData, priceRatio)
  if not changeValue or not cellData then
    return
  end
  local curValue = tonumber(self.DetailEdit:GetText())
  curValue = curValue or 1
  curValue = curValue + changeValue
  if curValue < 1 then
    curValue = 1
  end
  local canSellNum = cellData.can_sell_num <= cellData.goods_num and cellData.can_sell_num or cellData.goods_num
  if curValue > canSellNum then
    curValue = canSellNum
  end
  self.DetailAddBtn:SetGray(0 < canSellNum and canSellNum <= curValue)
  self.DetailEdit:SetText(curValue)
  self:UpdateTotalPrice(cellData, priceRatio)
end

function MysticalShopView:UpdateTotalPrice(cellData, priceRatio)
  homelandFrameCostIconDeal(self.DetailTotalPriceIcon, cellData.CostType, cellData.CostItemID)
  local num = tonumber(self.DetailEdit:GetText())
  self.DetailTotalPrice:SetText(string.format("#c3d4546%d#n#cFA7A0F(+%d)#n", num * cellData.CostNum, num * math.floor(cellData.CostNum * priceRatio / 100)))
end

function MysticalShopView:GetCurEditNum()
  local curValue = tonumber(self.DetailEdit:GetText())
  if not curValue then
    return 0
  end
  return curValue
end

function MysticalShopView:UpdateItemRefInfo(cellData, priceRatio, index)
  if not (cellData and priceRatio) or not index then
    return
  end
  local cell = self.listView:cellAtIndex(index - 1)
  if cell then
    self:GetChild("CanSellNum", cell):SetText(GetS(41573, cellData.can_sell_num))
    self:GetChild("OwnNum", cell):SetText(cellData.goods_num)
    self.DetailOwnNum:SetText(GetS(4868) .. string.format("#c3D4546%d", cellData.goods_num), 101, 116, 118)
    local sell_num = cellData.can_sell_num <= cellData.goods_num and cellData.can_sell_num or cellData.goods_num
    self.DetailEdit:SetText(sell_num)
    self.DetailTotalPrice:SetText(string.format("#c3d4546%d#n#cFA7A0F(+%d)#n", sell_num * cellData.CostNum, sell_num * math.floor(cellData.CostNum * priceRatio / 100)))
  end
end

function MysticalShopView:ScaleAdjust()
  local fScale = UIFrameMgr:GetScreenScale()
  if ScreenHeight_View == GetScreenHeight() / fScale then
    return
  end
  ScreenHeight_View = GetScreenHeight() / fScale
  local offsetHeight = getglobal("MysticalShopBoard"):GetRealHeight2() + self.top:GetRealHeight2() - 10
  self.top:SetPoint("top", self.top:GetParent(), "top", 0, (ScreenHeight_View - offsetHeight) / 2)
end
