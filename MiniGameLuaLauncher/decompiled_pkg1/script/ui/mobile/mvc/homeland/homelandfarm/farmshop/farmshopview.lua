local FarmShopView = Class("FarmShopView", ClassList.UIBaseView)
local ScreenHeight_View = 0

function FarmShopView:Create(param)
  return ClassList.FarmShopView.new(param)
end

function FarmShopView:Init()
  self.titleText = getglobal("FarmShopTopPanelName")
  self.top = getglobal("FarmShopTopPanel")
  self.miniCoin = self:GetChild("MyMiniCoin", self.top)
  self.miniCoinText = self:GetChild("Font", self.miniCoin)
  self.miniCoinAnim = self:GetChild("UvA", self.miniCoin)
  self.manorCoin = self:GetChild("MyManorCoin", self.top)
  self.manorCoinText = self:GetChild("Font", self.manorCoin)
  self.manorCoinAnim = self:GetChild("UvA", self.manorCoin)
  self.firstTab = getglobal("FarmShopFirstTabPanel")
  self.firstTabBtnList = {}
  for i = 1, 5 do
    table.insert(self.firstTabBtnList, self:GetChild("Btn" .. i, self.firstTab))
  end
  self.secondTab = getglobal("FarmShopSecondTabPanel")
  self.secondTabBtnList = {}
  for i = 1, 5 do
    table.insert(self.secondTabBtnList, self:GetChild("Btn" .. i, self.secondTab))
  end
  self.emptyView = getglobal("FarmShopNull")
  self.emptyTitle = getglobal("FarmShopNullTitle")
  self.DetailPanel = getglobal("FarmShopDetailPanel")
  self.DetailIcon = self:GetChild("Icon", self.DetailPanel)
  self.DetailQuality = self:GetChild("Quality", self.DetailPanel)
  self.DetailLevel = self:GetChild("Level", self.DetailPanel)
  self.DetailName = self:GetChild("Name", self.DetailPanel)
  self.DetailOwnNum = self:GetChild("OwnNum", self.DetailPanel)
  self.DetailPricePre = self:GetChild("PricePre", self.DetailPanel)
  self.DetailUpPrice = self:GetChild("UpPrice", self.DetailPanel)
  self.DetailPriceIcon = self:GetChild("PriceIcon", self.DetailPanel)
  self.DetailPrice = self:GetChild("Price", self.DetailPanel)
  self.DetailGrowthTime = self:GetChild("GrowthTime", self.DetailPanel)
  self.DetailHarvestNum = self:GetChild("HarvestNum", self.DetailPanel)
  self.DetailDesc = self:GetChild("Desc", self.DetailPanel)
  self.DetailLable = self:GetChild("Lable", self.DetailPanel)
  self.DetailEdit = self:GetChild("Edit", self.DetailPanel)
  self.DetailTotalPrice = self:GetChild("TotalPrice", self.DetailPanel)
  self.DetailTotalPriceIcon = self:GetChild("TotalPriceIcon", self.DetailPanel)
  self.DetailSaleBtn = self:GetChild("SaleBtn", self.DetailPanel)
  self.DetailBuyBtn = self:GetChild("BuyBtn", self.DetailPanel)
  self.listView = getglobal("FarmShopListView")
  self.listViewPlane = self:GetChild("Plane", self.listView)
  self.desText = getglobal("FarmShopBubbleText")
  self.headIcon = getglobal("FarmShopIcon")
  self:ScaleAdjust()
end

function FarmShopView:GetItemListView()
  return self.listView
end

function FarmShopView:InitItemListView(data)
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

function FarmShopView:UpdateIcon(id)
  local iconPath = "ui/roleicons/" .. id .. ".png"
  self.headIcon:SetTexture(iconPath, true)
end

function FarmShopView:UpdateDesText(subType, ID, listData, firstType, specialList)
  if self.desText then
    if firstType == self.define.firstTab.sellTab and ID == GetInst("HomeLandConfig").define.interfaceIdCfg.CookStore then
      local isUp = self:CheckUpPrice(listData)
      if isUp then
        local str = ""
        for k, v in pairs(specialList) do
          if DefMgr:getItemDef(v.ItemID).Name then
            str = str .. DefMgr:getItemDef(v.ItemID).Name .. ","
          end
        end
        self.desText:SetText(GetS(43023, str))
      else
        self.desText:SetText(GetS(43024))
      end
    else
      local desId = GetInst("HomeLandConfig").define.shopDesCfg[subType]
      self.desText:SetText(GetS(desId))
    end
  end
end

function FarmShopView:CheckUpPrice(listData)
  local isUp = false
  for key, value in pairs(listData) do
    if value.up_price and value.up_price_limit_num ~= 0 then
      isUp = true
    end
  end
  return isUp
end

function FarmShopView:SetNullTitle(nulltitle)
  self.emptyTitle:SetText(nulltitle)
end

function FarmShopView:SetTitleText(id)
  self.titleText:SetAnchorOffset(30, 0)
  self.titleText:SetText(GetS(id))
end

function FarmShopView:InitFirstTab(tabInfo)
  local planeHeight = 0
  for i, btn in ipairs(self.firstTabBtnList) do
    if tabInfo[i] then
      btn:SetClientID(tabInfo[i].id)
      btn:Show()
      self:GetChild("CheckedName", btn):SetText(GetS(tabInfo[i].nameid))
      self:GetChild("Name", btn):SetText(GetS(tabInfo[i].nameid))
      btn:SetPoint("topleft", "FarmShopFirstTabPanel", "topleft", 0, planeHeight)
      planeHeight = planeHeight + 72
    else
      btn:Hide()
    end
  end
end

function FarmShopView:GetFirstTabFirstBtn()
  if self.firstTabBtnList and #self.firstTabBtnList > 0 then
    return self.firstTabBtnList[1]
  end
end

function FarmShopView:InitSecondTab(tabInfo)
  local planeWidth = 0
  for i, btn in ipairs(self.secondTabBtnList) do
    if tabInfo[i] then
      btn:SetClientID(tabInfo[i].id)
      btn:Show()
      self:GetChild("Name", btn):SetText(GetS(tabInfo[i].nameid))
      btn:SetPoint("topleft", "FarmShopSecondTabPanel", "topleft", planeWidth, 0)
      planeWidth = planeWidth + 160
    else
      btn:Hide()
    end
  end
end

function FarmShopView:GetSecondTabFirstBtn()
  if self.secondTabBtnList and #self.secondTabBtnList > 0 then
    return self.secondTabBtnList[1]
  end
end

function FarmShopView:ShowMiniCoinAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.miniCoinText:GetText())
    local curNum = AccountManager:getAccountData():getMiniCoin()
    if lastNum < curNum then
      self.miniCoinAnim:SetUVAnimation(60, false)
    end
  end
end

function FarmShopView:SetMiniCoinText(coinNum)
  self.miniCoinText:SetText(coinNum)
end

function FarmShopView:ShowManorCoinAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.manorCoinText:GetText())
    local curNum = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    if lastNum < curNum then
      self.manorCoinAnim:SetUVAnimation(60, false)
    end
  end
end

function FarmShopView:SetManorCoinText(manorCoinNum)
  self.manorCoinText:SetText(manorCoinNum)
end

function FarmShopView:UpdateFirstTab(curTabType, tabData)
  local name, checkName, normal, checked
  for i, btn in ipairs(self.firstTabBtnList) do
    checkName = self:GetChild("CheckedName", btn)
    name = self:GetChild("Name", btn)
    normal = self:GetChild("Normal", btn)
    checked = self:GetChild("CheckedBG", btn)
    if btn:GetClientID() == curTabType then
      normal:Hide()
      checked:Show()
      name:Hide()
      checkName:Show()
    else
      normal:Show()
      checked:Hide()
      name:Show()
      checkName:Hide()
    end
  end
  self.DetailLable:SetText(GetS(tabData.nameid))
  if curTabType == 1 then
    self.DetailSaleBtn:Hide()
    self.DetailBuyBtn:Show()
  else
    self.DetailSaleBtn:Show()
    self.DetailBuyBtn:Hide()
  end
end

function FarmShopView:UpdateSecondTab(curTabType)
  local name, normal, checked
  for i, btn in ipairs(self.secondTabBtnList) do
    name = self:GetChild("Name", btn)
    normal = self:GetChild("Normal", btn)
    checked = self:GetChild("Checked", btn)
    if btn:GetClientID() == curTabType then
      normal:Hide()
      checked:Show()
      name:SetTextColor(self.define.secondTabTextColor.cColor[1], self.define.secondTabTextColor.cColor[2], self.define.secondTabTextColor.cColor[3])
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(self.define.secondTabTextColor.nColor[1], self.define.secondTabTextColor.nColor[2], self.define.secondTabTextColor.nColor[3])
    end
  end
end

function FarmShopView:UpdateItemCell(curFirstTab, index, itemList, curCellIndex)
  local index = index + 1
  local cell, uiIndex = self.listView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = "FarmShopItemList" .. "Item" .. uiIndex
    local templateName = "ItemListCell"
    local tableViewName = self.listView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateItemCellUI(curFirstTab, index, itemList, cell, curCellIndex)
  return cell
end

function FarmShopView:UpdateItemCellUI(curFirstTab, index, itemList, cell, curCellIndex)
  local data = itemList[index]
  if data then
    cell:SetClientUserData(4, 0)
    local def = data.Def
    if def then
      local icon = self:GetChild("Icon", cell)
      local quality = self:GetChild("Quality", cell)
      SetItemIcon(icon, data.ItemID)
      cell:SetClientUserData(4, data.ItemID)
      if data.up_price and data.up_price_limit_num ~= 0 then
        self:GetChild("Hot", cell):Show()
      else
        self:GetChild("Hot", cell):Hide()
      end
      local quality = self:GetChild("Quality", cell)
      self:GetChild("Name", cell):SetText(def.Name)
      local homeItemDef = data.homeDef or GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", data.ItemID)
      if homeItemDef then
        quality:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
        if homeItemDef.Quality == 3 then
          quality:SetTexUV("img_icon_lignt_o")
        elseif homeItemDef.Quality == 2 then
          quality:SetTexUV("img_icon_lignt_v")
        elseif homeItemDef.Quality == 1 then
          quality:SetTexUV("img_icon_lignt_b")
        else
          quality:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
          quality:SetTexUV("img_icon_lignt")
        end
      end
      if homeItemDef and homeItemDef.HomeLv and 0 < homeItemDef.HomeLv then
        if get_game_lang() == gb_enumLang.LANGUAGE_EN then
          self:GetChild("Level", cell):SetText(string.format(GetS(479) .. " %d", homeItemDef.HomeLv))
        else
          self:GetChild("Level", cell):SetText(string.format("%d" .. GetS(479), homeItemDef.HomeLv))
        end
        if curFirstTab == self.define.firstTab.buyTab then
          local myLevel = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
          if myLevel < homeItemDef.HomeLv then
            icon:SetGray(true)
            quality:SetGray(false)
          else
            icon:SetGray(false)
            quality:SetGray(false)
          end
        elseif data.up_price and data.goods_num and data.goods_num == 0 then
          icon:SetGray(true)
          quality:SetGray(true)
        else
          icon:SetGray(false)
          quality:SetGray(false)
        end
      else
        self:GetChild("Level", cell):SetText("")
        if data.up_price and data.goods_num and data.goods_num == 0 then
          icon:SetGray(true)
          quality:SetGray(true)
        else
          icon:SetGray(false)
          quality:SetGray(false)
        end
      end
      if curFirstTab == self.define.firstTab.buyTab then
        self:GetChild("OwnNum", cell):SetText("")
      else
        local ownNum = data.goods_num or 0
        self:GetChild("OwnNum", cell):SetText(ownNum)
      end
      cell:SetClientID(index)
      self:SetItemCellSelect(index, index == curCellIndex, cell)
    end
  end
end

function FarmShopView:SetItemCellSelect(index, isSelected, curCell)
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

function FarmShopView:UpdateDetailFrame(cellData, ownNum, curFirstTab, curSecondType)
  local def = cellData.Def
  if def then
    SetItemIcon(self.DetailIcon, cellData.ItemID)
    local homeItemDef = cellData.homeDef or GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", cellData.ItemID)
    if homeItemDef then
      self.DetailQuality:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
      if homeItemDef.Quality == 3 then
        self.DetailQuality:SetTexUV("img_icon_lignt_o")
      elseif homeItemDef.Quality == 2 then
        self.DetailQuality:SetTexUV("img_icon_lignt_v")
      elseif homeItemDef.Quality == 1 then
        self.DetailQuality:SetTexUV("img_icon_lignt_b")
      else
        self.DetailQuality:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
        self.DetailQuality:SetTexUV("img_icon_lignt")
      end
    end
    if homeItemDef and homeItemDef.HomeLv and homeItemDef.HomeLv > 0 then
      self.DetailLevel:SetText(string.format("%d" .. GetS(479), homeItemDef.HomeLv))
      if curFirstTab == self.define.firstTab.buyTab then
        local myLevel = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
        if myLevel < homeItemDef.HomeLv then
          self.DetailIcon:SetGray(true)
          self.DetailBuyBtn:Disable()
          self.DetailBuyBtn:SetGray(true)
        else
          self.DetailIcon:SetGray(false)
          self.DetailBuyBtn:Enable()
          self.DetailBuyBtn:SetGray(false)
        end
      else
        self.DetailIcon:SetGray(false)
      end
    else
      self.DetailLevel:SetText("")
      self.DetailIcon:SetGray(false)
      if curFirstTab == self.define.firstTab.buyTab then
        self.DetailBuyBtn:Enable()
        self.DetailBuyBtn:SetGray(false)
      end
    end
    self.DetailName:SetText(def.Name)
    self.DetailOwnNum:SetText(GetS(4868) .. string.format("#c3D4546%d", ownNum), 101, 116, 118)
    self.DetailDesc:SetText(def.Desc, 101, 116, 118)
    if curFirstTab == self.define.firstTab.sellTab then
      self.DetailEdit:SetText(cellData.goods_num)
      self.DetailPriceIcon:Show()
      self.DetailPricePre:SetText(GetS(41145) .. "\239\188\154")
      if cellData.up_price and cellData.up_price_limit_num ~= 0 then
        self.DetailPrice:SetText(cellData.CostNum)
        self.DetailUpPrice:SetText("(+" .. cellData.up_price .. ")")
      else
        self.DetailPrice:SetText(cellData.CostNum)
        self.DetailUpPrice:SetText("")
      end
      self.DetailGrowthTime:SetText("")
      self.DetailHarvestNum:SetText("")
      homelandFrameCostIconDeal(self.DetailPriceIcon, cellData.CostType, cellData.CostItemID)
    else
      self.DetailEdit:SetText(1)
      self.DetailUpPrice:SetText("")
      self.DetailPriceIcon:Hide()
      self.DetailPricePre:SetText("")
      self.DetailPrice:SetText("")
      if curSecondType == self.define.secondTab.manure or curSecondType == self.define.secondTab.resource or curSecondType == self.define.secondTab.seasoning or curSecondType == self.define.secondTab.material or curSecondType == self.define.secondTab.forage then
        self.DetailGrowthTime:SetText("")
        self.DetailHarvestNum:SetText("")
      else
        local growthTime, harvestNum = 0, 0
        if curSecondType == self.define.secondTab.cropsSeed then
          local cropsSeedDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeCropsSeedDef", cellData.ItemID)
          if cropsSeedDef then
            growthTime = cropsSeedDef.GrowthTime
            harvestNum = cropsSeedDef.HarvestItemNum
          else
            ShowGameTipsWithoutFilter("\233\133\141\231\189\174\232\161\168\230\178\161\230\156\137\231\167\141\229\173\144\228\191\161\230\129\175")
          end
        else
          local animalEggDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeAnimalDef", cellData.ItemID)
          if animalEggDef then
            growthTime = animalEggDef.GrowthTime
            harvestNum = animalEggDef.HarvestItem1_Num + animalEggDef.HarvestItem2_Num
          else
            ShowGameTipsWithoutFilter("\233\133\141\231\189\174\232\161\168\230\178\161\230\156\137\231\148\159\231\137\169\232\155\139\228\191\161\230\129\175")
          end
        end
        local growthTimeS = ""
        local hour, min
        if 3600 <= growthTime then
          hour = math.floor(growthTime / 3600)
          growthTime = growthTime - hour * 3600
          growthTimeS = growthTimeS .. string.format("%dh", hour)
        end
        if 60 <= growthTime then
          min = math.floor(growthTime / 60)
          growthTime = growthTime - min * 60
          growthTimeS = growthTimeS .. string.format("%dm", min)
        end
        growthTimeS = growthTimeS .. string.format("%ds", growthTime)
        self.DetailGrowthTime:SetText(GetS(41325) .. string.format("#c3D4546%s", growthTimeS), 101, 116, 118)
        self.DetailHarvestNum:SetText(GetS(41326) .. string.format("#c3D4546%d", harvestNum), 101, 116, 118)
      end
    end
    self:UpdateTotalPrice(cellData)
  end
end

function FarmShopView:UpdateEdit(changeValue, curFirstType, cellData)
  if not (changeValue and curFirstType) or not cellData then
    return
  end
  local curValue = tonumber(self.DetailEdit:GetText())
  curValue = curValue or 0
  curValue = curValue + changeValue
  if curValue < 1 then
    curValue = 1
  end
  if curFirstType == self.define.firstTab.sellTab then
    local ownNum = cellData.goods_num or 0
    if curValue > ownNum then
      curValue = ownNum
    end
  elseif curFirstType == self.define.firstTab.buyTab and curValue > self.define.inputLimit then
    curValue = self.define.inputLimit
  end
  self.DetailEdit:SetText(curValue)
  self:UpdateTotalPrice(cellData)
end

function FarmShopView:SetCurEditNum(num, curFirstType, cellData)
  self.DetailEdit:SetText(num)
  self:UpdateEdit(0, curFirstType, cellData)
end

function FarmShopView:UpdateTotalPrice(cellData)
  local singlePrice = 0
  if cellData then
    if cellData.CostType == 0 then
      singlePrice = 0
      self.DetailTotalPriceIcon:SetTexture("items/minihomecoin.png", true)
    else
      singlePrice = cellData.CostNum
      homelandFrameCostIconDeal(self.DetailTotalPriceIcon, cellData.CostType, cellData.CostItemID)
    end
    local num = tonumber(self.DetailEdit:GetText())
    if num ~= 0 and cellData.up_price and cellData.up_price_limit_num ~= 0 then
      if cellData.up_price_limit_num ~= 0 then
        if num < cellData.up_price_limit_num then
          self.DetailTotalPrice:SetText("#c3D4546" .. num * singlePrice .. "#n#cFA7A0F(+" .. num * cellData.up_price .. ")#n")
        else
          self.DetailTotalPrice:SetText("#c3D4546" .. num * singlePrice .. "#n#cFA7A0F(+" .. cellData.up_price_limit_num * cellData.up_price .. ")#n")
        end
      else
        self.DetailTotalPrice:SetText("#c3D4546" .. num * singlePrice)
      end
    else
      self.DetailTotalPrice:SetText("#c3D4546" .. num * singlePrice)
    end
  end
end

function FarmShopView:GetCurEditNum()
  local curValue = tonumber(self.DetailEdit:GetText())
  if not curValue then
    return 0
  end
  return curValue
end

function FarmShopView:UpdateItemNum(ownNum, index, curFirstTab, itemData)
  if not (ownNum and index) or not curFirstTab then
    return
  end
  ownNum = ownNum or 0
  local cell = self.listView:cellAtIndex(index - 1)
  if cell then
    if curFirstTab == self.define.firstTab.sellTab then
      self:GetChild("OwnNum", cell):SetText(ownNum)
    end
    local icon = self:GetChild("Icon", cell)
    local quality = self:GetChild("Quality", cell)
    if ownNum == 0 then
      icon:SetGray(true)
      quality:SetGray(true)
    else
      icon:SetGray(false)
      quality:SetGray(false)
    end
    self.DetailOwnNum:SetText(GetS(4868) .. string.format("#c3D4546%d", ownNum), 101, 116, 118)
    if itemData and itemData.up_price and itemData.up_price_limit_num ~= 0 then
      self:GetChild("Hot", cell):Show()
    else
      self:GetChild("Hot", cell):Hide()
    end
  end
end

function FarmShopView:ScaleAdjust()
  local fScale = UIFrameMgr:GetScreenScale()
  if ScreenHeight_View == GetScreenHeight() / fScale then
    return
  end
  ScreenHeight_View = GetScreenHeight() / fScale
  local offsetHeight = getglobal("FarmShopBoard"):GetRealHeight2() + self.top:GetRealHeight2() - 10
  self.top:SetPoint("top", self.top:GetParent(), "top", 60, (ScreenHeight_View - offsetHeight) / 2)
end
