local HomelandShopBlueprintView = Class("HomelandShopBlueprintView", ClassList.UIBaseView)

function HomelandShopBlueprintView:Create(param)
  return ClassList.HomelandShopBlueprintView.new(param)
end

function HomelandShopBlueprintView:Init()
  self.contentNull = getglobal("HomelandShopBlueprintNull")
  self.contentNullTitle = getglobal("HomelandShopBlueprintNullTitle")
  self.listview = getglobal("HomelandShopBlueprintBox")
  self.detailPanel = getglobal("HomelandShopBlueprintDetail")
  self.detailPanelSize = getglobal("HomelandShopBlueprintDetailSize")
  self.detailPanelBaseinfo1 = getglobal("HomelandShopBlueprintDetailBaseInfo1")
  self.detailPanelMemo = getglobal("HomelandShopBlueprintDetailMemo")
  self.detailPanelModelView = getglobal("HomelandShopBlueprintDetailModelView")
  self.actorBody = nil
end

function HomelandShopBlueprintView:UpdateListview(data)
  if not data or not next(data) then
    self.contentNull:Show()
    self.contentNullTitle:Show()
    self.detailPanel:Hide()
  else
    self.contentNull:Hide()
    self.contentNullTitle:Hide()
  end
  local row = math.ceil(#(data or {}) / self.define.BoxColumn)
  local listWidth = self.listview:GetRealWidth2()
  local listHeight = self.listview:GetRealHeight2()
  self.listview:initData(listWidth, listHeight, row, self.define.BoxColumn, false)
end

function HomelandShopBlueprintView:HomelandShopListview_UI(index, itemIdx, data)
  local index = index + 1
  local templateName = "HomelandShopBlueprintTemplate"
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

function HomelandShopBlueprintView:UpdateBtnStatus(index, itemId)
  local cell = self.listview:cellAtIndex(index)
  if not cell then
    return
  end
  local ownedBg = self:GetChild("OwnedBg", cell)
  local owned = self:GetChild("Owned", cell)
  local buyBtn = self:GetChild("BuyBtn", cell)
  local hasNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(itemId)
  if 0 < hasNum then
    ownedBg:Show()
    owned:Show()
    buyBtn:Hide()
  else
    ownedBg:Hide()
    owned:Hide()
    buyBtn:Show()
  end
end

function HomelandShopBlueprintView:UpdateListviewPartCellInfo(index, data, itemIdx, cell)
  if not data then
    cell:Hide()
    return
  end
  local iconBkg = self:GetChild("IconBkg", cell)
  local icon = self:GetChild("Icon", cell)
  local name = self:GetChild("Name", cell)
  local size = self:GetChild("Size", cell)
  local check = self:GetChild("Check", cell)
  local ownedBg = self:GetChild("OwnedBg", cell)
  local owned = self:GetChild("Owned", cell)
  local sizeIcon = self:GetChild("SizeIcon", cell)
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
  end
  local hasNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(data.ItemID)
  if 0 < hasNum then
    ownedBg:Show()
    owned:Show()
    buyBtn:Hide()
  else
    ownedBg:Hide()
    owned:Hide()
    buyBtn:Show()
  end
  local find, filePath = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.ItemID, GetInst("HomeLandConfig").define.functionIdCfg.Blueprint)
  if find then
    local info = BluePrintMgr:getBluePrintInfo(filePath)
    local authname = info.authname
    local bpname = info.bpname
    local x = info.dimX
    local y = info.dimY
    local z = info.dimZ
    size:SetText(x .. "x" .. y .. "x" .. z)
  else
    size:SetText("0x0x0")
  end
end

function HomelandShopBlueprintView:UpdateSelectItem(itemIdx, data)
  self:UpdateItemSelectState(itemIdx, true)
  self:UpdateDetail(data)
end

function HomelandShopBlueprintView:UpdateItemSelectState(itemIdx, show)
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

function HomelandShopBlueprintView:UpdateDetail(data)
  if not data then
    self.detailPanel:Hide()
    return
  end
  self.detailPanel:Show()
  local find, filePath = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.ItemID, GetInst("HomeLandConfig").define.functionIdCfg.Blueprint)
  if find and string.len(filePath) > 0 then
    if self.actorBody then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.detailPanelModelView:detachActorBody(self.actorBody)
      else
        self.actorBody:detachUIModelView(self.detailPanelModelView)
      end
    end
    self.actorBody = BluePrintMgr:getUIActorBodyForModelView(filePath)
    if self.actorBody then
      self.detailPanelModelView:Show()
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.detailPanelModelView:attachActorBody(self.actorBody)
      else
        self.actorBody:attachUIModelView(self.detailPanelModelView)
      end
      self.actorBody:setScale(5)
    else
      self.detailPanelModelView:Hide()
    end
    local info = BluePrintMgr:getBluePrintInfo(filePath)
    local authname = info.authname
    local bpname = info.bpname
    local x = info.dimX
    local y = info.dimY
    local z = info.dimZ
    self.detailPanelSize:SetText(x .. "x" .. y .. "x" .. z)
  else
    self.detailPanelModelView:Hide()
    self.detailPanelSize:SetText("0x0x0")
  end
  local itemDef = ItemDefCsv:get(data.ItemID)
  if itemDef then
    self.detailPanelBaseinfo1:SetText(GetS(41082) .. "#c3d4546" .. itemDef.Name .. "#n", 77, 112, 117)
    self.detailPanelMemo:SetText(ReplaceItemIdToItemName(itemDef.Desc))
  end
end

function HomelandShopBlueprintBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopBlueprint"):HomelandShopBlueprintBox_tableCellAtIndex(tableView, index)
end

function HomelandShopBlueprintBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandShopBlueprint"):HomelandShopBlueprintBox_numberOfCellsInTableView(tableView)
end

function HomelandShopBlueprintBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandShopBlueprint"):HomelandShopBlueprintBox_tableCellSizeForIndex(tableView, index)
end

function HomelandShopBlueprintBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomelandShopBlueprint"):HomelandShopBlueprintBox_tableCellWillRecycle(tableView, cell)
end
