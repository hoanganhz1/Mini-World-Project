local HomelandShopBlockView = Class("HomelandShopBlockView", ClassList.UIBaseView)
local BkgHeight_View = 0

function HomelandShopBlockView:Create(param)
  return ClassList.HomelandShopBlockView.new(param)
end

function HomelandShopBlockView:Init()
  self.contentNull = getglobal("HomelandShopBlockNull")
  self.contentNullTitle = getglobal("HomelandShopBlockNullTitle")
  self.listview = getglobal("HomelandShopBlockBox")
  for i = 1, self.define.subTypeMaxNum do
    self["subTypeBtn" .. i] = getglobal("HomelandShopBlockSubType" .. i)
    self["subTypeBtn" .. i .. "CheckedBG"] = getglobal("HomelandShopBlockSubType" .. i .. "CheckedBG")
    self["subTypeBtn" .. i .. "PushedBG"] = getglobal("HomelandShopBlockSubType" .. i .. "PushedBG")
    self["subTypeBtn" .. i .. "Title"] = getglobal("HomelandShopBlockSubType" .. i .. "Title")
  end
  self.detailPanel = getglobal("HomelandShopBlockDetail")
  self.detailPanelPic = getglobal("HomelandShopBlockDetailPic")
  self.detailPanelPicBkg = getglobal("HomelandShopBlockDetailPicBkg")
  self.detailPanelScoreIcon = getglobal("HomelandShopBlockDetailScoreIcon")
  self.detailPanelScore = getglobal("HomelandShopBlockDetailScore")
  self.detailPanelBrand = getglobal("HomelandShopBlockDetailBrand")
  self.detailPanelSizeIcon = getglobal("HomelandShopBlockDetailSizeIcon")
  self.detailPanelSize = getglobal("HomelandShopBlockDetailSize")
  self.detailPanelLine = getglobal("HomelandShopBlockDetailLine")
  self.detailPanelBaseinfo1 = getglobal("HomelandShopBlockDetailBaseInfo1")
  self.detailPanelBaseinfo2 = getglobal("HomelandShopBlockDetailBaseInfo2")
  self.detailPanelBaseinfo3 = getglobal("HomelandShopBlockDetailBaseInfo3")
  self.detailPanelMemo = getglobal("HomelandShopBlockDetailMemo")
  self.detailBuyLabel = getglobal("HomelandShopBlockDetailLable")
  self.detailEditBkg = getglobal("HomelandShopBlockDetailEditBkg")
  self.detailPanelEdit = getglobal("HomelandShopBlockDetailEdit")
  self.detailPanelEditFont = getglobal("HomelandShopBlockDetailEditFont")
  self.detailPanelEditDefault = getglobal("HomelandShopBlockDetailEditDefault")
  self.detailTotalPricePre = getglobal("HomelandShopBlockDetailTotalPricePre")
  self.detailTotalPriceIcon = getglobal("HomelandShopBlockDetailTotalPriceIcon")
  self.detailTotalPrice = getglobal("HomelandShopBlockDetailTotalPrice")
  self.detailBuyBtn = getglobal("HomelandShopBlockDetailBuyBtn")
  self.detailSubtractBtn = getglobal("HomelandShopBlockDetailSubtractBtn")
  self.detailAddBtn = getglobal("HomelandShopBlockDetailAddBtn")
  self.detailUnlockFrame = getglobal("HomelandShopBlockDetailUnlockFrame")
  self.ownNumLayer = getglobal("HomelandShopBlockDetailOwnNumLayer")
  self.ownNumText = getglobal("HomelandShopBlockDetailOwnNumLayerText")
  BkgHeight_View = getglobal("HomelandShopBlockBkg"):GetRealHeight2()
  getglobal("HomelandShopBlockBkgBlue"):SetWidth(getglobal("HomelandShopBlock"):GetRealWidth2() * 0.68)
  getglobal("HomelandShopBlockBkgBlue"):SetHeight(BkgHeight_View - 21 - 65)
  local offsetHeight = getglobal("HomelandShopBlockDetail"):GetRealHeight2()
  getglobal("HomelandShopBlockline"):SetHeight(offsetHeight - 10)
end

function HomelandShopBlockView:UpdateListview(data)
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

function HomelandShopBlockView:ListviewscrollTo(itemIdx)
  local cell = self.listview:cellAtIndex(itemIdx - 1)
  if cell then
    local OffsetY = cell:GetAnchorOffsetY()
    self.listview:scrollTo(-OffsetY + 10)
  else
    local Column = self.define.BoxColumn
    local startIdx = (itemIdx - 1) / Column * Column
    local endIdx = startIdx + 44
    for i = startIdx, endIdx do
      self.listview:updateCellAtIndex(i)
    end
    local cell = self.listview:cellAtIndex(itemIdx - 1)
    if cell then
      local OffsetY = cell:GetAnchorOffsetY()
      self.listview:scrollTo(-OffsetY + 10)
    end
  end
end

function HomelandShopBlockView:HomelandShopListview_UI(index, itemIdx, data)
  local index = index + 1
  local templateName = "HomelandShopBlockTemplate"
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

function HomelandShopBlockView:UpdateListviewPartCellInfo(index, data, itemIdx, cell)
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

function HomelandShopBlockView:UpdateViewAfterUnlockItem(itemID, cellIndex)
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

function HomelandShopBlockView:UpdateEditAndTotalPrice(changeValue, cellData, cellIndex)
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

function HomelandShopBlockView:UpdateTotalPrice(cellData, cellIndex)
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

function HomelandShopBlockView:GetCurEditNum()
  local curValue = tonumber(self.detailPanelEdit:GetText())
  if not curValue then
    return 0
  end
  return curValue
end

function HomelandShopBlockView:UpdateCellOnePrice(cellData, cellIndex, buyNum)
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

function HomelandShopBlockView:UpdateSelectItem(itemIdx, data)
  self:UpdateItemSelectState(itemIdx, true)
  self:UpdateDetail(data)
end

function HomelandShopBlockView:UpdateItemSelectState(itemIdx, show)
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

function HomelandShopBlockView:UpdateDetail(data)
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
  find, _, _, _, _ = GetInst("HomeLandConfig"):findFunctionInfoByHomeItemData(homeItemDef, functionIdCfgEnum.Unlock)
  if find and not isItemUnlockedById(data.ItemID) then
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

function HomelandShopBlockView:UpdateSubTypeSelectState(subType, subTypeNameList)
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

function HomelandShopBlockView:UpdateSubTypeSelectInfo(itemIdx, data)
  data = data or {}
  self.dataEx = data
  self:UpdateListview(data)
  self:UpdateSelectItem(itemIdx, data[itemIdx])
end

function HomelandShopBlockView:UpdateOwnNum(itemId)
  local ownNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(itemId)
  self.ownNumText:SetText(GetS(459) .. ownNum)
end

function HomelandShopBlockBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopBlock"):HomelandShopBlockBox_tableCellAtIndex(tableView, index)
end

function HomelandShopBlockBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandShopBlock"):HomelandShopBlockBox_numberOfCellsInTableView(tableView)
end

function HomelandShopBlockBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopBlock"):HomelandShopBlockBox_tableCellSizeForIndex(tableView, index)
end

function HomelandShopBlockBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomelandShopBlock"):HomelandShopBlockBox_tableCellWillRecycle(tableView, cell)
end

function HomelandShopBlockView:ScaleAdjust()
  if getglobal("HomelandShopBlockBkg"):GetRealHeight2() == BkgHeight_View then
    return
  end
  BkgHeight_View = getglobal("HomelandShopBlockBkg"):GetRealHeight2()
  getglobal("HomelandShopBlockBkgBlue"):SetWidth(getglobal("HomelandShopBlock"):GetRealWidth2() * 0.68)
  getglobal("HomelandShopBlockBkgBlue"):SetHeight(BkgHeight_View - 21 - 65)
  local offsetHeight = getglobal("HomelandShopBlockDetail"):GetRealHeight2()
  getglobal("HomelandShopBlockline"):SetHeight(offsetHeight - 10)
  local row = math.ceil(#(self.dataEx or {}) / self.define.BoxColumn)
  local listWidth = self.listview:GetRealWidth()
  local listHeight = self.listview:GetRealHeight()
  self.listview:initData(listWidth, listHeight, row, self.define.BoxColumn, false)
end
