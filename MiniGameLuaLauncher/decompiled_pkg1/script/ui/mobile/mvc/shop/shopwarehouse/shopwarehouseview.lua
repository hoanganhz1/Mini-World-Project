local ShopWarehouseView = Class("ShopWarehouseView", ClassList.UIBaseView)

function ShopWarehouseView:Create(param)
  return ClassList.ShopWarehouseView.new(param)
end

function ShopWarehouseView:Init()
  self.capacity = getglobal("ShopWarehouseCapacity")
  self.emptyBkg = getglobal("ShopWarehouseNoItemBkg")
  self.emptyTip = getglobal("ShopWarehouseNoItemTips")
  self.ShopWarehouseBox = getglobal("ShopWarehouseBox")
  self.filterList = {}
  self.filterList.frameUI = "ShopWarehouseFilter"
  self.filterList.btnname = getglobal(self.filterList.frameUI .. "BtnName")
  self.filterList.icon = getglobal(self.filterList.frameUI .. "BtnDownIcon")
  self.filterList.listUI = self.filterList.frameUI .. "List"
  self.filterList.listFrame = getglobal(self.filterList.listUI)
  self:CreateFilterList()
  self.searchEdit = getglobal("ShopWarehouseSearchEdit")
  self.searchTitle = getglobal("ShopWarehouseSearchTitle")
  self.backBtn = getglobal("ShopWarehouseBackBtn")
  self.functionBtnList = getglobal("ShopWarehouseFunctionBtnList")
  self.retrieveFrame = {}
  self.retrieveFrame.frameUI = "ShopWarehouseRetrieveFrame"
  self.retrieveFrame.frame = getglobal(self.retrieveFrame.frameUI)
  self.retrieveFrame.title = getglobal(self.retrieveFrame.frameUI .. "TitleName")
  self.retrieveFrame.title:SetText(GetS(387))
  self.retrieveFrame.boxUI = self.retrieveFrame.frameUI .. "Box"
  self.retrieveFrame.boxObj = getglobal(self.retrieveFrame.boxUI)
  self.retrieveFrame.planeUI = self.retrieveFrame.boxUI .. "Plane"
  self.retrieveFrame.planeObj = getglobal(self.retrieveFrame.planeUI)
  self.retrieveFrame.beanNum = getglobal("ShopWarehouseRetrieveFrameInfoNum1")
  self.retrieveFrame.expNum = getglobal("ShopWarehouseRetrieveFrameInfoNum2")
  self:CreateRetrieveItemList()
end

function ShopWarehouseView:UpdateRightBoxListView(isStatic)
  local offsetY = self.ShopWarehouseBox:getCurOffsetY()
  local isStatic = isStatic or false
  local listViewDef = self.define.RightBoxListView
  listViewDef.width = self.ShopWarehouseBox:GetRealWidth2()
  self.ShopWarehouseBox:initData(listViewDef.width, listViewDef.height, 0, listViewDef.cellCountOfRow, isStatic)
  self.ShopWarehouseBox:scrollTo(offsetY)
end

function ShopWarehouseView:GetRightBoxListView()
  return self.ShopWarehouseBox
end

function ShopWarehouseView:UpdateWarehouseCell(index, allItemData, isSearch, itemIndex)
  local index = index + 1
  local cell, uiIndex = self.ShopWarehouseBox:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.ShopWarehouseBox:GetName() .. "Item" .. uiIndex
    local templateName = "ShopWarehouse_ItemTemplate"
    local tableViewName = self.ShopWarehouseBox:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateWarehouseCellUI(index, cell, allItemData, isSearch, itemIndex)
  return cell
end

function ShopWarehouseView:ShowLayoutIsSearch(isSearch)
  if isSearch then
    self.ShopWarehouseBox:SetAnchorOffset(0, 50)
    self.define.RightBoxListView.height = 400
    self.ShopWarehouseBox:SetHeight(400)
  else
    self.ShopWarehouseBox:SetAnchorOffset(0, 17)
    self.define.RightBoxListView.height = 500
    self.ShopWarehouseBox:SetHeight(500)
  end
end

function ShopWarehouseView:UpdateWarehouseCellUI(index, cell, allItemData, isSearch, itemIndex)
  if not allItemData then
    return
  end
  local sum = allItemData and #allItemData or 0
  local filterIndex = itemIndex or 1
  local newAllItemData
  if filterIndex == 3 then
    newAllItemData = self:MoveRoleItemToBottom(allItemData)
  else
    newAllItemData = allItemData
  end
  if index <= #newAllItemData then
    if newAllItemData[index] then
      self:UpdateItem(cell, newAllItemData[index])
    end
  else
    cell:Hide()
  end
  self:ShowLayoutIsSearch(isSearch)
  if isSearch then
    self:ShowEmptyWarehouse(sum)
  else
    self.searchTitle:Hide()
    self.backBtn:Hide()
  end
  local capacity = self.capacity
  capacity:Hide()
  if AccountManager.is_iteminfo_full and AccountManager:is_iteminfo_full() then
    capacity:Show()
  end
  self.emptyBkg:Hide()
  self.emptyTip:Hide()
end

function ShopWarehouseView:ShowEmptyWarehouse(sum)
  local editText = self:GetSearchEditText()
  self.searchTitle:SetText(GetS(21737, editText))
  self.searchTitle:Show()
  self.backBtn:Show()
  if sum <= 0 then
    self.emptyBkg:Show()
    self.emptyTip:Show()
  end
end

function ShopWarehouseView:UpdateItem(item, newAllItemData)
  local accountItem = newAllItemData.accountItem
  local itemDef = newAllItemData.itemDef
  local name = self:GetChild("Name", item)
  local desc = self:GetChild("Desc", item)
  local num = self:GetChild("Num", item)
  local chip = self:GetChild("Chip", item)
  local icon = self:GetChild("Icon", item)
  local redtag = self:GetChild("RedTag", item)
  name:SetText(itemDef.Name)
  desc:SetText((ReplaceItemIdToItemName(itemDef.Desc)))
  num:SetText(accountItem.num)
  SetItemIcon(icon, accountItem.itemId)
  redtag:Hide()
  local involvedDef = ItemDefCsv:get(itemDef.InvolvedID)
  if involvedDef ~= nil and involvedDef.UnlockFlag > 0 and not isItemUnlockByItemId(involvedDef.ID) then
    local hasNum = AccountManager:getAccountData():getAccountItemNum(itemDef.ID)
    local needNum = involvedDef.ChipNum
    if hasNum >= needNum then
      redtag:Show()
    end
  end
  chip:Hide()
  if itemDef.Chip == self.define.ChipTypeEnum.chip then
    chip:Show()
  end
end

function ShopWarehouseView:CreateFilterList()
  local y = 0
  local itemH = 50
  for i = 1, #self.define.filterType do
    local itemUI = self.filterList.listUI .. "Item" .. i
    local item = getglobal(itemUI)
    local itemNode = {}
    itemNode.item = item
    itemNode.name = getglobal(itemUI .. "Name")
    itemNode.name:SetText(GetS(self.define.filterType[i].nameId))
    itemNode.name:SetFontSize(20)
    item:SetPoint("top", self.filterList.listUI, "top", 0, y)
    y = y + itemH
  end
end

function ShopWarehouseView:CreateRetrieveItemList()
  local max = self.define.retrieveItemMax
  local templateUI = "ShopWarehouseRetrieveFrame_ItemTemp"
  local boxUI = self.retrieveFrame.boxUI
  local planeUI = self.retrieveFrame.planeUI
  local x = 0
  local y = 10
  local offsetY = 0
  local itemH = self.define.retrieveItemH
  for i = 1, max do
    local itemUI = boxUI .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemUI, templateUI, boxUI)
    if item then
      local itemNode = {}
      item:SetClientID(i)
      itemNode.item = item
      itemNode.icon = getglobal(itemUI .. "Icon")
      itemNode.name = getglobal(itemUI .. "Name")
      itemNode.num = getglobal(itemUI .. "Num")
      table.insert(self.retrieveFrame, itemNode)
      item:SetPoint("top", planeUI, "top", 0, y)
      y = y + itemH + offsetY
    end
  end
end

function ShopWarehouseView:MoveRoleItemToBottom(allItemData)
  local roleChipArr = {}
  local i = 1
  while allItemData[i] do
    local accountItem = allItemData[i].accountItem
    if accountItem.itemId >= 12950 and accountItem.itemId <= 12959 then
      table.insert(roleChipArr, allItemData[i])
      table.remove(allItemData, i)
    else
      i = i + 1
    end
  end
  for key, value in pairs(roleChipArr) do
    table.insert(allItemData, value)
  end
  return allItemData
end

function ShopWarehouseView:UpdateFilterList(isFolder, itemIndex)
  local itemIndex = itemIndex or 1
  local nameId = self.define.filterType[itemIndex].nameId
  self.filterList.btnname:SetText(GetS(nameId))
  for i = 1, #self.define.filterType do
    local itemBkg = getglobal(self.filterList.listUI .. "Item" .. i .. "Bkg")
    local itemName = getglobal(self.filterList.listUI .. "Item" .. i .. "Name")
    if i == itemIndex then
      itemBkg:Show()
      itemName:SetTextColor(255, 255, 255)
      itemName:SetFontStyle(0)
    else
      itemBkg:Hide()
      itemName:SetTextColor(185, 185, 185)
      itemName:SetFontStyle(0)
    end
  end
  local itemLine = getglobal(self.filterList.listUI .. "Item" .. 4 .. "Line")
  itemLine:Hide()
  if isFolder then
    self.filterList.icon:setUvType(0)
    self.filterList.listFrame:Hide()
  else
    self.filterList.icon:setUvType(5)
    self.filterList.listFrame:Show()
  end
end

function ShopWarehouseView:UpdateRetrieveBtn(isFolder)
  if isFolder then
    self.functionBtnList:Hide()
  else
    self.functionBtnList:Show()
  end
end

function ShopWarehouseView:GetSearchEditText()
  local text = self.searchEdit:GetText() or ""
  return text
end

function ShopWarehouseView:OpenRetrieveFrame(bOpen)
  local frame = self.retrieveFrame.frame
  if bOpen then
    frame:Show()
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):PushUIViewToHistory(self.retrieveFrame.frameUI, {
        enableEscapeClose = true,
        onAccelKey_Escape = function()
          self:OpenRetrieveFrame(false)
        end
      }, true, true)
    end
  else
    frame:Hide()
  end
end

function ShopWarehouseView:UpdateRetrieveFrame(item_list, beanNum, expNum)
  local count = item_list and #item_list or 0
  for i = 1, #self.retrieveFrame do
    local itemNode = self.retrieveFrame[i]
    if i <= count then
      itemNode.item:Show()
      SetItemIcon(itemNode.icon, item_list[i][1])
      itemNode.num:SetText(item_list[i][2])
      local itemDef = ItemDefCsv:get(item_list[i][1])
      if itemDef then
        itemNode.name:SetText(itemDef.Name)
      end
      standReportEvent(22, "SHOP_STOREHOUSE_ALLRECOVERY", "RecoveryProp", "view", {
        standby1 = item_list[i][1],
        standby2 = item_list[i][2]
      })
    else
      itemNode.item:Hide()
    end
  end
  local planeH = 10 + count * self.define.retrieveItemH
  local boxH = self.retrieveFrame.boxObj:GetRealHeight()
  planeH = planeH > boxH and planeH or boxH
  self.retrieveFrame.planeObj:SetHeight(planeH)
  self.retrieveFrame.beanNum:SetText(beanNum)
  self.retrieveFrame.expNum:SetText(expNum)
end
