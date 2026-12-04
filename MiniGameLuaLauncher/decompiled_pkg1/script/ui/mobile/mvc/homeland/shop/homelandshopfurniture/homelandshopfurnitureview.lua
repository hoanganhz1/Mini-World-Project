local HomelandShopFurnitureView = Class("HomelandShopFurnitureView", ClassList.UIBaseView)
local BkgHeight_View = 0

function HomelandShopFurnitureView:Create(param)
  return ClassList.HomelandShopFurnitureView.new(param)
end

function HomelandShopFurnitureView:Init()
  self.contentNull = getglobal("HomelandShopFurnitureNull")
  self.contentNullTitle = getglobal("HomelandShopFurnitureNullTitle")
  self.listview = getglobal("HomelandShopFurnitureBox")
  for i = 1, self.define.subTypeMaxNum do
    self["subTypeBtn" .. i] = getglobal("HomelandShopFurnitureSubType" .. i)
    self["subTypeBtn" .. i .. "CheckedBG"] = getglobal("HomelandShopFurnitureSubType" .. i .. "CheckedBG")
    self["subTypeBtn" .. i .. "PushedBG"] = getglobal("HomelandShopFurnitureSubType" .. i .. "PushedBG")
    self["subTypeBtn" .. i .. "Title"] = getglobal("HomelandShopFurnitureSubType" .. i .. "Title")
  end
  self.detailPanel = getglobal("HomelandShopFurnitureDetail")
  self.detailPanelPic = getglobal("HomelandShopFurnitureDetailPic")
  self.detailPanelPicBkg = getglobal("HomelandShopFurnitureDetailPicBkg")
  self.detailPanelScoreIcon = getglobal("HomelandShopFurnitureDetailScoreIcon")
  self.detailPanelScore = getglobal("HomelandShopFurnitureDetailScore")
  self.detailPanelBrand = getglobal("HomelandShopFurnitureDetailBrand")
  self.detailPanelSizeIcon = getglobal("HomelandShopFurnitureDetailSizeIcon")
  self.detailPanelSize = getglobal("HomelandShopFurnitureDetailSize")
  self.detailPanelLine = getglobal("HomelandShopFurnitureDetailLine")
  self.detailPanelBaseinfo1 = getglobal("HomelandShopFurnitureDetailBaseInfo1")
  self.detailPanelBaseinfo2 = getglobal("HomelandShopFurnitureDetailBaseInfo2")
  self.detailPanelBaseinfo3 = getglobal("HomelandShopFurnitureDetailBaseInfo3")
  self.detailPanelMemo = getglobal("HomelandShopFurnitureDetailMemo")
  self.detailBuyLabel = getglobal("HomelandShopFurnitureDetailLable")
  self.detailEditBkg = getglobal("HomelandShopFurnitureDetailEditBkg")
  self.detailHomeLvUnlockTips = getglobal("HomelandShopFurnitureDetailHomeLvUnlockTips")
  self.detailPanelEdit = getglobal("HomelandShopFurnitureDetailEdit")
  self.detailPanelEditFont = getglobal("HomelandShopFurnitureDetailEditFont")
  self.detailPanelEditDefault = getglobal("HomelandShopFurnitureDetailEditDefault")
  self.detailTotalPricePre = getglobal("HomelandShopFurnitureDetailTotalPricePre")
  self.detailTotalPriceIcon = getglobal("HomelandShopFurnitureDetailTotalPriceIcon")
  self.detailTotalPrice = getglobal("HomelandShopFurnitureDetailTotalPrice")
  self.detailBuyBtn = getglobal("HomelandShopFurnitureDetailBuyBtn")
  self.detailSubtractBtn = getglobal("HomelandShopFurnitureDetailSubtractBtn")
  self.detailAddBtn = getglobal("HomelandShopFurnitureDetailAddBtn")
  self.detailUnlockFrame = getglobal("HomelandShopFurnitureDetailUnlockFrame")
  self.ownNumLayer = getglobal("HomelandShopFurnitureDetailOwnNumLayer")
  self.ownNumText = getglobal("HomelandShopFurnitureDetailOwnNumLayerText")
  BkgHeight_View = getglobal("HomelandShopFurnitureBkg"):GetRealHeight2()
  getglobal("HomelandShopFurnitureBkgBlue"):SetWidth(getglobal("HomelandShopFurniture"):GetRealWidth2() * 0.68)
  getglobal("HomelandShopFurnitureBkgBlue"):SetHeight(BkgHeight_View - 21 - 65)
  local offsetHeight = getglobal("HomelandShopFurnitureDetail"):GetRealHeight2()
  getglobal("HomelandShopFurnitureline"):SetHeight(offsetHeight - 10)
end

function HomelandShopFurnitureView:UpdateListview(data)
  if not data or not next(data) then
    self.contentNull:Show()
    self.contentNullTitle:Show()
    self.detailPanel:Hide()
  else
    self.contentNull:Hide()
    self.contentNullTitle:Hide()
  end
  self.detailPanelEdit:SetEditMethod(2)
  self.detailPanelEditFont:Hide()
  self.detailPanelEditDefault:Hide()
  local row = math.ceil(#(data or {}) / self.define.BoxColumn)
  local listWidth = self.listview:GetRealWidth2()
  local listHeight = self.listview:GetRealHeight2()
  self.listview:initData(listWidth, listHeight, row, self.define.BoxColumn, false)
end

function HomelandShopFurnitureView:HomelandShopListview_UI(index, itemIdx, data)
  local index = index + 1
  local templateName = "HomelandShopFurnitureTemplate"
  local cell, uiIndex = self.listview:dequeueCell(0)
  if cell == nil then
    local tableViewName = self.listview:GetName()
    local itemName = tableViewName .. "Btn" .. uiIndex
    cell = UIFrameMgr:CreateFrameByTemplate("Button", itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateListviewPartCellInfo(index, data, itemIdx, cell)
  return cell
end

function HomelandShopFurnitureView:UpdateListviewPartCellInfo(index, data, itemIdx, cell)
  if not data then
    cell:Hide()
    return
  end
  local iconBkg = self:GetChild("IconBkg", cell)
  local icon = self:GetChild("Icon", cell)
  local name = self:GetChild("Name", cell)
  local brand = self:GetChild("Brand", cell)
  local sizeIcon = self:GetChild("SizeIcon", cell)
  local size = self:GetChild("Size", cell)
  local check = self:GetChild("Check", cell)
  local mskBg = self:GetChild("Msk", cell)
  local lockIcon = self:GetChild("LockIcon", cell)
  local unlockLv = self:GetChild("UnlockLv", cell)
  local buyBtn = self:GetChild("BuyBtn", cell)
  local priceIcon = self:GetChild("BuyBtnPriceIcon", cell)
  local priceNum = self:GetChild("BuyBtnPriceNum", cell)
  size:SetBlendAlpha(0.7)
  sizeIcon:SetBlendAlpha(0.7)
  if index == itemIdx then
    check:Show()
  else
    check:Hide()
  end
  SetItemIcon(icon, data.ItemID)
  local serverCellData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeTraderDef", data.ItemID)
  if serverCellData then
    homelandFrameCostIconDeal(priceIcon, serverCellData.CostType or data.CostType, serverCellData.CostItemID or data.CostItemID)
    priceNum:SetText(serverCellData.CostNum or data.CostNum)
  else
    homelandFrameCostIconDeal(priceIcon, data.CostType, data.CostItemID)
    priceNum:SetText(data.CostNum)
  end
  local textw = priceNum:GetTextExtentWidth(priceNum:GetText())
  priceIcon:SetPoint("center", buyBtn:GetName(), "center", -textw / 2 - 1, 0)
  local itemDef = ItemDefCsv:get(data.ItemID)
  local homeItemDef = DefMgr:getHomeItemDef(data.ItemID)
  if itemDef and homeItemDef then
    name:SetText(itemDef.Name)
    if homeItemDef.Quality == 3 then
      iconBkg:SetTexture("ui/mobile/texture5/bigtex/img_icon_man_o.png", true)
    elseif homeItemDef.Quality == 2 then
      iconBkg:SetTexture("ui/mobile/texture5/bigtex/img_icon_man_v.png", true)
    elseif homeItemDef.Quality == 1 then
      iconBkg:SetTexture("ui/mobile/texture5/bigtex/img_icon_man_b.png", true)
    else
      iconBkg:SetTexture("ui/mobile/texture5/bigtex/img_icon_man_s.png", true)
    end
    if 0 < string.len(homeItemDef.Brand) then
      brand:Show()
      brand:SetTexture(getHomeLandRelTexturePath(homeItemDef.Brand))
    else
      brand:Hide()
    end
    local functionIdCfgEnum = GetInst("HomeLandConfig").define.functionIdCfg
    local find, v1, _, _ = GetInst("HomeLandConfig"):findFunctionInfoByHomeItemData(homeItemDef, functionIdCfgEnum.Mineral)
    if find then
      sizeIcon:Show()
      size:Show()
      size:SetText(v1)
    else
      sizeIcon:Hide()
      size:Hide()
    end
    local myHomeLv = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
    if myHomeLv < homeItemDef.HomeLv then
      buyBtn:SetGray(true)
      buyBtn:Disable()
      mskBg:Show()
      lockIcon:Show()
      unlockLv:Show()
      unlockLv:SetText(GetS(41110, homeItemDef.HomeLv))
    else
      unlockLv:Hide()
      find, _, _, _, _ = GetInst("HomeLandConfig"):findFunctionInfoByHomeItemData(homeItemDef, functionIdCfgEnum.Unlock)
      if find and not isItemUnlockedById(data.ItemID) then
        buyBtn:SetGray(true)
        buyBtn:Disable()
        mskBg:Show()
        lockIcon:Show()
      else
        buyBtn:SetGray(false)
        buyBtn:Enable()
        mskBg:Hide()
        lockIcon:Hide()
      end
    end
  end
end

function HomelandShopFurnitureView:UpdateViewAfterUnlockItem(itemID, cellIndex)
  if not cellIndex or cellIndex < 0 then
    return
  end
  local homeItemDef = DefMgr:getHomeItemDef(itemID)
  if not homeItemDef then
    return
  end
  local find, v1, _, _ = GetInst("HomeLandConfig"):findFunctionInfoByHomeItemData(homeItemDef, GetInst("HomeLandConfig").define.functionIdCfg.Unlock)
  local cell = self.listview:cellAtIndex(cellIndex - 1)
  if cell then
    local mskBg = self:GetChild("Msk", cell)
    local lockIcon = self:GetChild("LockIcon", cell)
    local buyBtn = self:GetChild("BuyBtn", cell)
    if find and not isItemUnlockedById(itemID) then
      buyBtn:SetGray(true)
      buyBtn:Disable()
      mskBg:Show()
      lockIcon:Show()
    else
      buyBtn:SetGray(false)
      buyBtn:Enable()
      mskBg:Hide()
      lockIcon:Hide()
    end
  end
  if find and not isItemUnlockedById(itemID) then
    self.detailBuyLabel:Hide()
    self.detailEditBkg:Hide()
    self.detailPanelEdit:Hide()
    self.detailTotalPricePre:Hide()
    self.detailTotalPriceIcon:Hide()
    self.detailTotalPrice:Hide()
    self.detailBuyBtn:Hide()
    self.detailSubtractBtn:Hide()
    self.detailAddBtn:Hide()
    self.detailUnlockFrame:Show()
  else
    self.detailBuyLabel:Show()
    self.detailEditBkg:Show()
    self.detailPanelEdit:Show()
    self.detailTotalPricePre:Show()
    self.detailTotalPriceIcon:Show()
    self.detailTotalPrice:Show()
    self.detailBuyBtn:Show()
    self.detailSubtractBtn:Show()
    self.detailAddBtn:Show()
    self.detailUnlockFrame:Hide()
  end
end

function HomelandShopFurnitureView:UpdateEditAndTotalPrice(changeValue, cellData, cellIndex)
  local curValue = tonumber(self.detailPanelEdit:GetText())
  curValue = curValue or 0
  curValue = curValue + changeValue
  if curValue < 1 then
    curValue = 1
  end
  if 100 < curValue then
    curValue = 100
  end
  self.detailPanelEdit:SetText(curValue)
  self:UpdateTotalPrice(cellData, cellIndex)
end

function HomelandShopFurnitureView:UpdateTotalPrice(cellData, cellIndex)
  local singlePrice = 0
  if cellData.CostType == 0 then
    singlePrice = 0
    self.detailTotalPriceIcon:SetTexture("items/minihomecoin.png", true)
  else
    local serverCellData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeTraderDef", cellData.ItemID)
    if serverCellData then
      singlePrice = serverCellData.CostNum or cellData.CostNum
      homelandFrameCostIconDeal(self.detailTotalPriceIcon, serverCellData.CostType or cellData.CostType, serverCellData.CostItemID or cellData.CostItemID)
    else
      singlePrice = cellData.CostNum
      homelandFrameCostIconDeal(self.detailTotalPriceIcon, cellData.CostType, cellData.CostItemID)
    end
  end
  local num = tonumber(self.detailPanelEdit:GetText())
  self.detailTotalPrice:SetText(num * singlePrice)
end

function HomelandShopFurnitureView:GetCurEditNum()
  local curValue = tonumber(self.detailPanelEdit:GetText())
  if not curValue then
    return 0
  end
  return curValue
end

function HomelandShopFurnitureView:UpdateCellOnePrice(cellData, cellIndex, buyNum)
  if not cellData or not cellIndex then
    return
  end
  buyNum = buyNum or 1
  local cell = self.listview:cellAtIndex(cellIndex - 1)
  if cell then
    local priceNum = self:GetChild("BuyBtnPriceNum", cell)
    local serverCellData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeTraderDef", cellData.ItemID)
    local singlePrice = cellData.CostNum
    if serverCellData and serverCellData.CostNum then
      singlePrice = serverCellData.CostNum
    end
    priceNum:SetText(singlePrice * buyNum)
  end
end

function HomelandShopFurnitureView:UpdateSelectItem(itemIdx, data)
  self:UpdateItemSelectState(itemIdx, true)
  self:UpdateDetail(data)
end

function HomelandShopFurnitureView:UpdateItemSelectState(itemIdx, show)
  local cell = self.listview:cellAtIndex(itemIdx - 1)
  if cell then
    local check = self:GetChild("Check", cell)
    if show then
      check:Show()
    else
      check:Hide()
    end
  end
end

function HomelandShopFurnitureView:UpdateDetail(data)
  if not data then
    self.detailPanel:Hide()
    return
  end
  self.detailPanel:Show()
  SetItemIcon(self.detailPanelPic, data.ItemID)
  local itemDef = ItemDefCsv:get(data.ItemID)
  local homeItemDef = DefMgr:getHomeItemDef(data.ItemID)
  if not itemDef or not homeItemDef then
    return
  end
  self.detailPanelPicBkg:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
  if homeItemDef.Quality == 3 then
    self.detailPanelPicBkg:SetTexUV("board_tips_icon_o")
  elseif homeItemDef.Quality == 2 then
    self.detailPanelPicBkg:SetTexUV("board_tips_icon_v")
  elseif homeItemDef.Quality == 1 then
    self.detailPanelPicBkg:SetTexUV("board_tips_icon_b")
  else
    self.detailPanelPicBkg:SetTexUV("board_tips_icon_brown")
  end
  if homeItemDef.HomeScore and homeItemDef.HomeScore > 0 then
    self.detailPanelScoreIcon:Show()
    self.detailPanelScore:Show()
    self.detailPanelScore:SetText(homeItemDef.HomeScore)
  else
    self.detailPanelScoreIcon:Hide()
    self.detailPanelScore:Hide()
  end
  local functionIdCfgEnum = GetInst("HomeLandConfig").define.functionIdCfg
  local find, v1, _, _ = GetInst("HomeLandConfig"):findFunctionInfoByHomeItemData(homeItemDef, functionIdCfgEnum.Mineral)
  if find then
    self.detailPanelSizeIcon:Show()
    self.detailPanelSize:Show()
    self.detailPanelSize:SetText(v1)
  else
    self.detailPanelSizeIcon:Hide()
    self.detailPanelSize:Hide()
  end
  local infoList = {}
  table.insert(infoList, GetS(41082) .. "#c3d4546" .. itemDef.Name .. "#n")
  local qualityColor = GetInst("HomeLandConfig"):GetQualityColor(homeItemDef.Quality)
  local qualityName = GetInst("HomeLandConfig"):GetQualityName(homeItemDef.Quality)
  table.insert(infoList, GetS(41083) .. "" .. qualityColor .. qualityName .. "#n")
  if homeItemDef.Series ~= 0 then
    table.insert(infoList, GetS(41084) .. "#c3d4546" .. GetS(homeItemDef.Series) .. "#n")
  end
  for i = 1, 3 do
    if infoList[i] then
      self["detailPanelBaseinfo" .. i]:Show()
      self["detailPanelBaseinfo" .. i]:SetText(infoList[i], 77, 112, 117)
    else
      self["detailPanelBaseinfo" .. i]:Hide()
    end
  end
  if 0 < string.len(homeItemDef.Brand) then
    self.detailPanelBrand:Show()
    self.detailPanelBrand:SetTexture(getHomeLandRelTexturePath(homeItemDef.Brand))
  else
    self.detailPanelBrand:Hide()
  end
  self.detailPanelMemo:SetText(ReplaceItemIdToItemName(itemDef.Desc))
  local singlePrice = 0
  if data.CostType == 0 then
    singlePrice = 0
    self.detailTotalPriceIcon:SetTexture("items/minihomecoin.png", true)
  else
    local serverCellData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeTraderDef", data.ItemID)
    if serverCellData then
      singlePrice = serverCellData.CostNum or data.CostNum
      homelandFrameCostIconDeal(self.detailTotalPriceIcon, serverCellData.CostType or data.CostType, serverCellData.CostItemID or data.CostItemID)
    else
      singlePrice = data.CostNum
      homelandFrameCostIconDeal(self.detailTotalPriceIcon, data.CostType, data.CostItemID)
    end
  end
  self.detailPanelEdit:SetText(1)
  self.detailTotalPrice:SetText(singlePrice)
  self:UpdateOwnNum(data.ItemID)
  local myHomeLv = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
  if myHomeLv < homeItemDef.HomeLv then
    self.detailHomeLvUnlockTips:Show()
    self.detailHomeLvUnlockTips:SetText(GetS(41587, homeItemDef.HomeLv))
    self.detailUnlockFrame:Hide()
    self.detailBuyLabel:Hide()
    self.detailEditBkg:Hide()
    self.detailPanelEdit:Hide()
    self.detailTotalPricePre:Hide()
    self.detailTotalPriceIcon:Hide()
    self.detailTotalPrice:Hide()
    self.detailBuyBtn:Hide()
    self.detailSubtractBtn:Hide()
    self.detailAddBtn:Hide()
  else
    self.detailHomeLvUnlockTips:Hide()
    find, _, _, _, _ = GetInst("HomeLandConfig"):findFunctionInfoByHomeItemData(homeItemDef, functionIdCfgEnum.Unlock)
    if find and not isItemUnlockedById(data.ItemID) then
      self.detailUnlockFrame:Show()
      local itemUnlockData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemUnlockDef", data.ItemID) or {}
      local costId = itemUnlockData.CostItemID or 0
      local costNum = itemUnlockData.CostNum or 0
      local costType = itemUnlockData.CostType or 0
      local costPlace = itemUnlockData.CostPlace or 0
      local mIcon = self:GetChild("UnlockBtnMaterialIcon", self.detailUnlockFrame)
      local mNum = self:GetChild("UnlockBtnMaterialNum", self.detailUnlockFrame)
      homelandFrameCostIconDeal(mIcon, costType, costId)
      local hasNum = GetInst("HomeLandDataManager"):GetUnlockCostHasNum(costType, costId, costPlace)
      local numTxt = hasNum .. "/" .. costNum
      mNum:SetText(numTxt)
      self.detailBuyLabel:Hide()
      self.detailEditBkg:Hide()
      self.detailPanelEdit:Hide()
      self.detailTotalPricePre:Hide()
      self.detailTotalPriceIcon:Hide()
      self.detailTotalPrice:Hide()
      self.detailBuyBtn:Hide()
      self.detailSubtractBtn:Hide()
      self.detailAddBtn:Hide()
    else
      self.detailUnlockFrame:Hide()
      self.detailBuyLabel:Show()
      self.detailEditBkg:Show()
      self.detailPanelEdit:Show()
      self.detailTotalPricePre:Show()
      self.detailTotalPriceIcon:Show()
      self.detailTotalPrice:Show()
      self.detailBuyBtn:Show()
      self.detailSubtractBtn:Show()
      self.detailAddBtn:Show()
    end
  end
end

function HomelandShopFurnitureView:UpdateSubTypeSelectState(subType, subTypeNameList)
  for i = 1, self.define.subTypeMaxNum do
    if subTypeNameList and subTypeNameList[i] then
      self["subTypeBtn" .. i]:Show()
      self["subTypeBtn" .. i .. "Title"]:SetText(subTypeNameList[i])
      if i == subType then
        self["subTypeBtn" .. i .. "Title"]:SetTextColor(76, 76, 76)
        self["subTypeBtn" .. i .. "CheckedBG"]:Show()
        self["subTypeBtn" .. i .. "PushedBG"]:Hide()
      else
        self["subTypeBtn" .. i .. "Title"]:SetTextColor(191, 228, 227)
        self["subTypeBtn" .. i .. "CheckedBG"]:Hide()
        self["subTypeBtn" .. i .. "PushedBG"]:Show()
      end
    else
      self["subTypeBtn" .. i]:Hide()
    end
  end
end

function HomelandShopFurnitureView:UpdateSubTypeSelectInfo(itemIdx, data)
  data = data or {}
  self.dataEx = data
  self:UpdateListview(data)
  self:UpdateSelectItem(itemIdx, data[itemIdx])
end

function HomelandShopFurnitureView:UpdateOwnNum(itemId)
  local ownNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(itemId)
  self.ownNumText:SetText(GetS(459) .. ownNum)
end

function HomelandShopFurnitureBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopFurniture"):HomelandShopFurnitureBox_tableCellAtIndex(tableView, index)
end

function HomelandShopFurnitureBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandShopFurniture"):HomelandShopFurnitureBox_numberOfCellsInTableView(tableView)
end

function HomelandShopFurnitureBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopFurniture"):HomelandShopFurnitureBox_tableCellSizeForIndex(tableView, index)
end

function HomelandShopFurnitureBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomelandShopFurniture"):HomelandShopFurnitureBox_tableCellWillRecycle(tableView, cell)
end

function HomelandShopFurnitureView:ScaleAdjust()
  if getglobal("HomelandShopFurnitureBkg"):GetRealHeight2() == BkgHeight_View then
    return
  end
  BkgHeight_View = getglobal("HomelandShopFurnitureBkg"):GetRealHeight2()
  getglobal("HomelandShopFurnitureBkgBlue"):SetWidth(getglobal("HomelandShopFurniture"):GetRealWidth2() * 0.68)
  getglobal("HomelandShopFurnitureBkgBlue"):SetHeight(BkgHeight_View - 21 - 65)
  local offsetHeight = getglobal("HomelandShopFurnitureDetail"):GetRealHeight2()
  getglobal("HomelandShopFurnitureline"):SetHeight(offsetHeight - 10)
  local row = math.ceil(#(self.dataEx or {}) / self.define.BoxColumn)
  local listWidth = self.listview:GetRealWidth()
  local listHeight = self.listview:GetRealHeight()
  self.listview:initData(listWidth, listHeight, row, self.define.BoxColumn, false)
end
