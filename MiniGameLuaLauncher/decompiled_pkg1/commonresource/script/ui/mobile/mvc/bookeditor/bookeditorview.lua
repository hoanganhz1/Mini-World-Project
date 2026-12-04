local BookEditorView = Class("BookEditorView", ClassList.UIBaseView)

function BookEditorView:Create(param)
  return ClassList.BookEditorView.new(param)
end

function BookEditorView:Init()
  self.typeBtn1NormalImg = getglobal("BookEditorTypeBtn1Normal")
  self.typeBtn2NormalImg = getglobal("BookEditorTypeBtn2Normal")
  self.typeBtn1PushedImg = getglobal("BookEditorTypeBtn1PushedBG")
  self.typeBtn2PushedImg = getglobal("BookEditorTypeBtn2PushedBG")
  self.typeBtn1Name = getglobal("BookEditorTypeBtn1Name")
  self.typeBtn2Name = getglobal("BookEditorTypeBtn2Name")
  self.nameEditBox = getglobal("BookEditorLeftPanelBookNameEditBox")
  self.editorEditBox = getglobal("BookEditorLeftPanelBookEditorEditBox")
  self.detailEditBox = getglobal("BookEditorLeftPanelBookDetailEditBox")
  self.nameEditBoxBg = getglobal("BookEditorLeftPanelBookInfoNameBg")
  self.editorEditBoxBg = getglobal("BookEditorLeftPanelBookInfoEditorBg")
  self.detailEditBoxBg = getglobal("BookEditorLeftPanelBookInfoDetailBg")
  self.nameEditBoxCoverBg = getglobal("BookEditorLeftPanelBookInfoNameCoverBg")
  self.editorEditBoxCoverBg = getglobal("BookEditorLeftPanelBookInfoEditorCoverBg")
  self.detailEditBoxCoverBg = getglobal("BookEditorLeftPanelBookInfoDetailCoverBg")
  self.nameEditBoxCoverText = getglobal("BookEditorLeftPanelBookInfoNameCoverText")
  self.editorEditBoxCoverText = getglobal("BookEditorLeftPanelBookInfoEditorCoverText")
  self.detailEditBoxCoverText = getglobal("BookEditorLeftPanelBookInfoDetailCoverText")
  self.bookInfoIcon = getglobal("BookEditorLeftPanelBookInfoIcon")
  self.itemTitle = getglobal("BookEditorLeftPanelItemTitle")
  self.rightPanel1 = getglobal("BookEditorRightPanel1")
  self.rightPanel2 = getglobal("BookEditorRightPanel2")
  self:InitItemPos()
  getglobal("BookEditorRightPanel1Item13Bg"):Hide()
  getglobal("BookEditorRightPanel2Item13Bg"):Hide()
end

function BookEditorView:InitItemPos()
  local row = self.define.leftItemRow
  local col = self.define.leftItemCol
  for i = 1, row do
    for j = 1, col do
      local index = (i - 1) * col + j
      local item = getglobal("BookEditorLeftItem" .. index)
      item:SetPoint("topleft", "BookEditorLeftPanelItemListPlane", "topleft", (j - 1) * 85, (i - 1) * 90 + 10)
    end
  end
  local row = self.define.rightItemRow
  local col = self.define.rightItemCol
  for i = 1, row do
    for j = 1, col do
      local index = (i - 1) * col + j
      local item1 = getglobal("BookEditorRightPanel1Item" .. index)
      local item2 = getglobal("BookEditorRightPanel2Item" .. index)
      item1:SetPoint("topleft", "BookEditorRightPanel1ListBg", "topleft", (j - 1) * 85 + 10, (i - 1) * 90 + 10)
      item2:SetPoint("topleft", "BookEditorRightPanel2ListBg", "topleft", (j - 1) * 85 + 10, (i - 1) * 90 + 10)
    end
  end
  local item1 = getglobal("BookEditorRightPanel1Item13")
  local item2 = getglobal("BookEditorRightPanel2Item13")
  item1:SetPoint("center", "BookEditorRightPanel1BookBg", "center", 0, 0)
  item2:SetPoint("center", "BookEditorRightPanel2BookBg", "center", 0, 0)
  getglobal("BookEditorTypeBtn1Checked"):Checked()
  getglobal("BookEditorTypeBtn2Checked"):Checked()
  getglobal("BookEditorTypeBtn1Checked"):Disable()
  getglobal("BookEditorTypeBtn2Checked"):Disable()
end

function BookEditorView:UpdateHandleType(handleType)
  if handleType == self.define.handleType.edit then
    getglobal("BookEditorTypeBtn1Checked"):Show()
    getglobal("BookEditorTypeBtn2Checked"):Hide()
    self.typeBtn1Name:SetTextColor(98, 65, 48)
    self.typeBtn2Name:SetTextColor(205, 174, 129)
    self.itemTitle:SetText(GetS(21725))
  else
    getglobal("BookEditorTypeBtn1Checked"):Hide()
    getglobal("BookEditorTypeBtn2Checked"):Show()
    self.typeBtn1Name:SetTextColor(205, 174, 129)
    self.typeBtn2Name:SetTextColor(98, 65, 48)
    self.itemTitle:SetText(GetS(21726))
  end
end

function BookEditorView:UpdateLeftPanel(handleType, data)
  self:UpdateLeftPanelItemList(handleType, data)
  self:UpdateLeftPanelBookInfo(handleType, data)
end

function BookEditorView:UpdateLeftPanelItemList(handleType, data)
  getglobal("BookEditorLeftPanelItemList"):resetOffsetPos()
  local leftGrids
  if handleType == self.define.handleType.edit then
    leftGrids = data.editData.leftLetterGrids
  else
    leftGrids = data.splitData.leftBookGrids
  end
  local itemMaxCount = self.define.leftItemRow * self.define.leftItemCol
  for i = 1, itemMaxCount do
    local aItemIcon = getglobal("BookEditorLeftItem" .. i .. "Icon")
    local aItemIconNormal = getglobal("BookEditorLeftItem" .. i .. "IconNormal")
    local aItemIconPushed = getglobal("BookEditorLeftItem" .. i .. "IconPushedBG")
    local aItemIconName = getglobal("BookEditorLeftItem" .. i .. "Name")
    if i <= #leftGrids then
      aItemIcon:Show()
      aItemIconName:Show()
      g_SetItemTexture(aItemIconNormal, self:ConvertID(leftGrids[i]:getItemID()))
      g_SetItemTexture(aItemIconPushed, self:ConvertID(leftGrids[i]:getItemID()))
      local nameText = self:GetItemNameText(leftGrids[i], true)
      aItemIconName:SetText(nameText)
    else
      aItemIcon:Hide()
      aItemIconName:Hide()
    end
  end
end

function BookEditorView:UpdateLeftPanelBookInfo(handleType, data)
  local bookName = ""
  local editorName = ""
  local details = ""
  local bookId = self.define.bookId
  if handleType == self.define.handleType.edit then
    bookName = data.editData.bookName
    editorName = data.editData.editorName
    details = data.editData.details
    self:ChangeEditState(data.isEditable)
    if bookName == "" then
      self.nameEditBox:SetDefaultText(self.define.bookDefaultText)
      self.nameEditBox:SetText("")
    else
      self.nameEditBox:SetText(bookName)
    end
    if editorName == "" then
      self.editorEditBox:SetDefaultText(self.define.bookDefaultText)
      self.editorEditBox:SetText("")
    else
      self.editorEditBox:SetText(editorName)
    end
    if details == "" then
      self.detailEditBox:SetText("")
      getglobal("BookEditorLeftPanelBookDetailEditBoxDefault"):SetText(self.define.bookDefaultText)
    else
      self.detailEditBox:SetText(details)
    end
    self.nameEditBoxCoverText:SetText("")
    self.editorEditBoxCoverText:SetText("")
    self.detailEditBoxCoverText:SetText("")
  else
    bookName = data.splitData.bookName
    editorName = data.splitData.editorName
    details = data.splitData.details
    self:ChangeEditState(data.isEditable)
    if bookName == "" then
      self.nameEditBoxCoverText:SetText("")
    else
      self.nameEditBoxCoverText:SetText(bookName)
    end
    if editorName == "" then
      self.editorEditBoxCoverText:SetText("")
    else
      self.editorEditBoxCoverText:SetText(editorName)
    end
    if details == "" then
      self.detailEditBoxCoverText:SetText("")
    else
      self.detailEditBoxCoverText:SetText(details)
    end
  end
  g_SetItemTexture(self.bookInfoIcon, bookId)
end

function BookEditorView:ChangeEditState(isEditable)
  if isEditable then
    self.nameEditBox:Show()
    self.editorEditBox:Show()
    self.detailEditBox:Show()
    self.nameEditBoxCoverBg:Hide()
    self.editorEditBoxCoverBg:Hide()
    self.detailEditBoxCoverBg:Hide()
    self.nameEditBoxCoverText:Hide()
    self.editorEditBoxCoverText:Hide()
    self.detailEditBoxCoverText:Hide()
  else
    self.nameEditBox:Hide()
    self.editorEditBox:Hide()
    self.detailEditBox:Hide()
    self.nameEditBoxCoverBg:Show()
    self.editorEditBoxCoverBg:Show()
    self.detailEditBoxCoverBg:Show()
    self.nameEditBoxCoverText:Show()
    self.editorEditBoxCoverText:Show()
    self.detailEditBoxCoverText:Show()
  end
end

function BookEditorView:UpdateRightPanel(handleType, data)
  self:UpdateRightPanelShow(handleType)
  self:UpdateRightPanelItemList(handleType, data)
end

function BookEditorView:UpdateRightPanelShow(handleType)
  if handleType == self.define.handleType.edit then
    self.rightPanel1:Show()
    self.rightPanel2:Hide()
  else
    self.rightPanel1:Hide()
    self.rightPanel2:Show()
  end
end

function BookEditorView:UpdateRightPanelItemList(handleType, data)
  local rightLetterGrids, rightBookGrid
  if handleType == self.define.handleType.edit then
    rightLetterGrids = data.editData.rightLetterGrids
    rightBookGrid = data.editData.bookGrid
  else
    rightLetterGrids = data.splitData.rightLetterGrids
    rightBookGrid = data.splitData.bookGrid
  end
  
  local function showItem(isShow, isLimitLength, gird, itemIcon, itemIconName, itemIconNormal, itemIconPushed)
    if isShow then
      itemIcon:Show()
      itemIconName:Show()
      g_SetItemTexture(itemIconNormal, self:ConvertID(gird:getItemID()))
      g_SetItemTexture(itemIconPushed, self:ConvertID(gird:getItemID()))
      local nameText = self:GetItemNameText(gird, isLimitLength)
      itemIconName:SetText(nameText)
    else
      itemIcon:Hide()
      itemIconName:Hide()
    end
  end
  
  local itemMaxCount = self.define.rightItemRow * self.define.rightItemCol + 1
  for i = 1, itemMaxCount do
    local aItemIcon = getglobal("BookEditorRightPanel" .. handleType .. "Item" .. i .. "Icon")
    local aItemIconNormal = getglobal("BookEditorRightPanel" .. handleType .. "Item" .. i .. "IconNormal")
    local aItemIconPushed = getglobal("BookEditorRightPanel" .. handleType .. "Item" .. i .. "IconPushedBG")
    local aItemIconName = getglobal("BookEditorRightPanel" .. handleType .. "Item" .. i .. "Name")
    if i ~= itemMaxCount then
      if i <= #rightLetterGrids then
        showItem(true, true, rightLetterGrids[i], aItemIcon, aItemIconName, aItemIconNormal, aItemIconPushed)
      else
        showItem(false, true, rightLetterGrids[i], aItemIcon, aItemIconName, aItemIconNormal, aItemIconPushed)
      end
    elseif rightBookGrid then
      showItem(true, false, rightBookGrid, aItemIcon, aItemIconName, aItemIconNormal, aItemIconPushed)
    else
      showItem(false, false, rightBookGrid, aItemIcon, aItemIconName, aItemIconNormal, aItemIconPushed)
    end
  end
end

function BookEditorView:GetItemNameText(grid, isLimitLength)
  local itemId = grid:getItemID()
  local itemData = grid:getUserdataStr()
  local uin, author, title, context, changetime, oldtitle, oldcontext
  if itemId == self.define.bookId then
    local bookData = GetInst("UIManager"):GetCtrl("BookEditor"):ParseBookData(grid)
    if bookData and type(bookData) == "table" and bookData.title then
      title = bookData.title
    end
  elseif itemId == self.define.letterId then
    uin, author, title, context_, __, changetime, oldtitle, oldcontext = LettersParse(itemData)
    if not CheckEnableShow(changetime) then
      if oldtitle ~= "" then
        title = oldtitle
      else
        title = ""
      end
    end
  end
  isLimitLength = true
  if isLimitLength then
    local maxLen = 12
    if title and maxLen < string.len(title) then
      title = string.sub(title, 1, maxLen) .. "..."
    end
  end
  return title
end

function BookEditorView:GetBookNameText()
  return self.nameEditBox:GetText()
end

function BookEditorView:GetBookEditorText()
  return self.editorEditBox:GetText()
end

function BookEditorView:GetBookDetailText()
  return self.detailEditBox:GetText()
end

function BookEditorView:SetDefaultBookNameText()
  self.nameEditBox:SetDefaultText(self.define.bookDefaultText)
  self.nameEditBox:SetText("")
end

function BookEditorView:SetDefaultBookEditorText()
  self.editorEditBox:SetDefaultText(self.define.bookDefaultText)
  self.editorEditBox:SetText("")
end

function BookEditorView:SetDefaultBookDetailText(isSetRealText)
  if isSetRealText then
    self.detailEditBox:SetText("")
  end
  getglobal("BookEditorLeftPanelBookDetailEditBoxDefault"):SetText(self.define.bookDefaultText)
end

function BookEditorView:DeleteDefaultBookDetailText()
  getglobal("BookEditorLeftPanelBookDetailEditBoxDefault"):SetText("")
end

function BookEditorView:UpdateSingleItem(gridIndex, isLeft, itemIndex)
  local aItemIcon, aItemIconNormal, aItemIconPushed, aItemIconName
  local aGrid = ClientBackpack:index2Grid(gridIndex)
  if isLeft then
    aItemIcon = getglobal("BookEditorLeftItem" .. itemIndex .. "Icon")
    aItemIconNormal = getglobal("BookEditorLeftItem" .. itemIndex .. "IconNormal")
    aItemIconPushed = getglobal("BookEditorLeftItem" .. itemIndex .. "IconPushedBG")
    aItemIconName = getglobal("BookEditorLeftItem" .. itemIndex .. "Name")
  else
    local handleType = self.define.handleType.edit
    if itemIndex > self.define.gridBookStartIndex1 then
      itemIndex = itemIndex - self.define.gridBookStartIndex1
      handleType = self.define.handleType.split
    end
    aItemIcon = getglobal("BookEditorRightPanel" .. handleType .. "Item" .. itemIndex .. "Icon")
    aItemIconNormal = getglobal("BookEditorRightPanel" .. handleType .. "Item" .. itemIndex .. "IconNormal")
    aItemIconPushed = getglobal("BookEditorRightPanel" .. handleType .. "Item" .. itemIndex .. "IconPushedBG")
    aItemIconName = getglobal("BookEditorRightPanel" .. handleType .. "Item" .. itemIndex .. "Name")
  end
  if aGrid:getItemID() == 0 then
    aItemIcon:Hide()
    aItemIconName:Hide()
  else
    aItemIcon:Show()
    aItemIconName:Show()
    g_SetItemTexture(aItemIconNormal, self:ConvertID(aGrid:getItemID()))
    g_SetItemTexture(aItemIconPushed, self:ConvertID(aGrid:getItemID()))
    local isLimitNameLength = true
    if gridIndex == EDITBOOK_START_INDEX + self.define.gridBookStartIndex1 - 1 or gridIndex == EDITBOOK_START_INDEX + self.define.gridBookStartIndex2 - 1 then
      isLimitNameLength = false
    end
    local nameText = self:GetItemNameText(aGrid, isLimitNameLength)
    aItemIconName:SetText(nameText)
  end
end

function BookEditorView:ConvertID(itemID)
  local convertedItemID = 0
  if itemID == self.define.letterId then
    convertedItemID = self.define.writedLetterId
  else
    convertedItemID = itemID
  end
  return convertedItemID
end
