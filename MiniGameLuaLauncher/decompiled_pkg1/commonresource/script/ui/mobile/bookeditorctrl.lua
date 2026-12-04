BookEditorCtrl = {}
BookEditorCtrl.Def = {}
BookEditorCtrl.Data = {}

function BookEditorCtrl.InitDef()
  BookEditorCtrl.Def.bookId = 11803
  BookEditorCtrl.Def.writedLetterId = 11804
  BookEditorCtrl.Def.letterId = 11806
  BookEditorCtrl.Def.minEditLetterCount = 2
  BookEditorCtrl.Def.gridMaxCount = 26
  BookEditorCtrl.Def.gridLetterStartIndex1 = 1
  BookEditorCtrl.Def.gridBookStartIndex1 = 13
  BookEditorCtrl.Def.gridLetterStartIndex2 = 14
  BookEditorCtrl.Def.gridBookStartIndex2 = 26
  BookEditorCtrl.Def.handleType = {edit = 1, split = 2}
  BookEditorCtrl.Def.handleItemType = {
    click = 1,
    mouseEnter = 2,
    mouseLeave = 3
  }
  BookEditorCtrl.Def.handleEditBoxObj = {
    name = 1,
    editor = 2,
    detail = 3
  }
  BookEditorCtrl.Def.handleEditBoxType = {
    focusGained = 1,
    focusLost = 2,
    textSet = 3
  }
  BookEditorCtrl.Def.leftItemRow = 6
  BookEditorCtrl.Def.leftItemCol = 6
  BookEditorCtrl.Def.rightItemRow = 2
  BookEditorCtrl.Def.rightItemCol = 6
  BookEditorCtrl.Def.bookDefaultText = GetS(10646)
  BookEditorCtrl.Def.bookDefaultText2 = GetS(6984)
  BookEditorCtrl.Def.tips1 = GetS(7000)
  BookEditorCtrl.Def.tips2 = GetS(6997)
  BookEditorCtrl.Def.tips3 = GetS(6999)
  BookEditorCtrl.Def.tips4 = GetS(6998)
  BookEditorCtrl.Def.tips5 = GetS(6996)
  BookEditorCtrl.Def.tips6 = GetS(6995)
  BookEditorCtrl.Def.tips7 = GetS(21684)
  BookEditorCtrl.Def.tips8 = GetS(21685)
  BookEditorCtrl.Def.tips9 = GetS(6994)
  BookEditorCtrl.Def.tips10 = GetS(6993)
  BookEditorCtrl.Def.tips11 = GetS(21694)
  BookEditorCtrl.Def.tips12 = GetS(21695)
end

function BookEditorCtrl.InitListener()
  BookEditorCtrl.AddGameEvent()
end

function BookEditorCtrl.AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    BookEditorCtrl.HandleEvent(GameEventType.BackPackChange, GameEventQue:getCurEvent())
  end)
  SubscribeGameEvent(nil, GameEventType.BackPackChangeEdit, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChangeEdit, context)
    BookEditorCtrl.HandleEvent(GameEventType.BackPackChangeEdit, GameEventQue:getCurEvent())
  end)
  SubscribeGameEvent(nil, GameEventType.LeaveWorld, function(context)
    NewEventBridgeOldEvent(GameEventType.LeaveWorld, context)
    BookEditorCtrl.HandleEvent(GameEventType.LeaveWorld, GameEventQue:getCurEvent())
  end)
end

function BookEditorCtrl.Load()
  BookEditorCtrl.InitListener()
end

function BookEditorCtrl.Active()
  if ClientCurGame then
    ClientCurGame:setOperateUI(true)
  end
  if not BookEditorCtrl.Data.isCreateData then
    BookEditorCtrl.InitDef()
    BookEditorFrame.Init()
    BookEditorCtrl.InitData(true)
  else
    BookEditorCtrl.InitData(false)
  end
  BookEditorCtrl.SelectHandleType(BookEditorCtrl.Def.handleType.edit)
end

function BookEditorCtrl.AntiActive()
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
  BookEditorCtrl.Data.curHandleType = 0
  BookEditorCtrl.HideItemTips()
  BookEditorFrame.Close()
end

function BookEditorCtrl.HandleEvent(eventName, data)
  if eventName == "GIE_LEAVE_WORLD" then
    BookEditorCtrl.Data.isCreateData = false
    BookEditorCtrl.Data.curHandleType = 0
    if BookEditorFrame and BookEditorFrame.frame then
      BookEditorFrame.frame:Hide()
    end
  elseif eventName == "GE_BACKPACK_CHANGE" then
    if BookEditorFrame.frame and BookEditorFrame.frame:IsShown() and BookEditorCtrl.Data.isCreateData then
      local gridIndex = data.body.backpack.grid_index
      local index = 0
      local shortcutStartIdx = ClientBackpack:getShortcutStartIndex()
      if gridIndex >= BACKPACK_START_INDEX and gridIndex < SHORTCUT_START_INDEX or gridIndex >= shortcutStartIdx and gridIndex < shortcutStartIdx + 1000 then
        BookEditorCtrl.UpdateItem(gridIndex, true)
      elseif gridIndex >= EDITBOOK_START_INDEX and gridIndex < EDITBOOK_START_INDEX + 1000 then
        BookEditorCtrl.UpdateItem(gridIndex, false)
      end
    end
  elseif eventName == "GE_BACKPACK_CHANGE_EDIT" and BookEditorFrame.frame and BookEditorFrame.frame:IsShown() and BookEditorCtrl.Data.isCreateData then
    local gridIndex = data.body.backpack.grid_index
    local index = 0
    local shortcutStartIdx = ClientBackpack:getShortcutStartIndex()
    if gridIndex >= shortcutStartIdx and gridIndex < shortcutStartIdx + 1000 then
      BookEditorCtrl.UpdateItem(gridIndex, true)
    end
  end
end

function BookEditorCtrl.SelectHandleType(handleType)
  if handleType ~= BookEditorCtrl.Data.curHandleType then
    BookEditorCtrl.Data.curHandleType = handleType
    BookEditorCtrl.CheckBookInfoEditState()
    BookEditorFrame.UpdateHandleType(BookEditorCtrl.Data.curHandleType)
    BookEditorFrame.UpdateLeftPanel(BookEditorCtrl.Data.curHandleType, BookEditorCtrl.Data)
    BookEditorFrame.UpdateRightPanel(BookEditorCtrl.Data.curHandleType, BookEditorCtrl.Data)
  end
end

function BookEditorCtrl.CheckBookInfoEditState()
  if BookEditorCtrl.Data.curHandleType == BookEditorCtrl.Def.handleType.edit then
    BookEditorCtrl.Data.isEditable = true
  else
    BookEditorCtrl.Data.isEditable = false
  end
end

function BookEditorCtrl.SortItem()
  local function sortFuc(aItem, bItem)
    local aWeight = 0
    
    local bWeight = 0
    if aItem:getIndex() < ClientBackpack:getShortcutStartIndex() then
      aWeight = aWeight + ClientBackpack:getShortcutStartIndex()
    end
    if bItem:getIndex() < ClientBackpack:getShortcutStartIndex() then
      bWeight = bWeight + ClientBackpack:getShortcutStartIndex()
    end
    aWeight = aWeight + aItem:getIndex() % ClientBackpack:getShortcutStartIndex()
    bWeight = bWeight + bItem:getIndex() % ClientBackpack:getShortcutStartIndex()
    if aWeight < bWeight then
      return true
    else
      return false
    end
  end
  
  local sortGrids
  if BookEditorCtrl.Data.curHandleType == BookEditorCtrl.Def.handleType.edit then
    sortGrids = BookEditorCtrl.Data.editData.leftLetterGrids
  else
    sortGrids = BookEditorCtrl.Data.splitData.leftBookGrids
  end
  table.sort(sortGrids, sortFuc)
  BookEditorFrame.UpdateLeftPanel(BookEditorCtrl.Data.curHandleType, BookEditorCtrl.Data)
end

function BookEditorCtrl.HandleItem(handleType, obj)
  local index = obj:GetParentFrame():GetClientID()
  local name1 = obj:GetParentFrame():GetName()
  local name = getglobal(name1 .. "Name"):GetText()
  local base = math.floor(index / 100)
  local mor = index % 100
  if handleType == BookEditorCtrl.Def.handleItemType.click then
    if not GetClientInfo():isPC() then
      BookEditorCtrl.ShowItemTips(name1, mor, base, name)
    end
    if base == 1 then
      BookEditorCtrl.AddItemToContainer(mor)
    elseif base == 2 then
      BookEditorCtrl.RemoveItemFromContainer(mor)
    elseif base == 3 then
      BookEditorCtrl.RemoveItemFromContainer(mor)
    end
  elseif handleType == BookEditorCtrl.Def.handleItemType.mouseEnter then
    BookEditorCtrl.ShowItemTips(name1, mor, base, name)
  elseif handleType == BookEditorCtrl.Def.handleItemType.mouseLeave then
    BookEditorCtrl.HideItemTips()
  end
end

function BookEditorCtrl.UpdateItem(gridIndex, isLeft)
  if BookEditorCtrl.Data.resetCountMax > 0 then
    BookEditorCtrl.Data.resetCount = BookEditorCtrl.Data.resetCount + 1
    if BookEditorCtrl.Data.resetCount >= BookEditorCtrl.Data.resetCountMax then
      BookEditorCtrl.UpdateGridData(BookEditorCtrl.Def.handleType.edit)
      BookEditorCtrl.UpdateGridData(BookEditorCtrl.Def.handleType.split)
      BookEditorCtrl.CheckBookInfoEditState()
      BookEditorFrame.UpdateLeftPanel(BookEditorCtrl.Data.curHandleType, BookEditorCtrl.Data)
      BookEditorFrame.UpdateRightPanel(BookEditorCtrl.Data.curHandleType, BookEditorCtrl.Data)
      BookEditorCtrl.Data.resetCountMax = 0
      BookEditorCtrl.Data.resetCount = 0
    end
  else
    BookEditorCtrl.UpdateGridData(BookEditorCtrl.Def.handleType.edit)
    BookEditorCtrl.UpdateGridData(BookEditorCtrl.Def.handleType.split)
    BookEditorCtrl.CheckBookInfoEditState()
    BookEditorFrame.UpdateLeftPanel(BookEditorCtrl.Data.curHandleType, BookEditorCtrl.Data)
    BookEditorFrame.UpdateRightPanel(BookEditorCtrl.Data.curHandleType, BookEditorCtrl.Data)
  end
end

function BookEditorCtrl.HandleEditBox(handleType, index)
  if handleType == BookEditorCtrl.Def.handleEditBoxType.focusGained then
  elseif handleType == BookEditorCtrl.Def.handleEditBoxType.focusLost then
    if not BookEditorCtrl.IsFilterString(index) then
      if index == BookEditorCtrl.Def.handleEditBoxObj.name then
        BookEditorCtrl.SetBookName()
      elseif index == BookEditorCtrl.Def.handleEditBoxObj.editor then
        BookEditorCtrl.SetBookEditor()
      elseif index == BookEditorCtrl.Def.handleEditBoxObj.detail then
        BookEditorCtrl.SetBookDetail()
      end
    end
  elseif handleType == BookEditorCtrl.Def.handleEditBoxType.textSet and index == BookEditorCtrl.Def.handleEditBoxObj.detail then
    if BookEditorFrame.GetBookDetailText() ~= "" then
      BookEditorFrame.DeleteDefaultBookDetailText()
    else
      BookEditorFrame.SetDefaultBookDetailText()
    end
  end
end

function BookEditorCtrl.InitData(isInitBookData)
  BookEditorCtrl.Data.curHandleType = 0
  BookEditorCtrl.Data.isEditable = false
  BookEditorCtrl.Data.resetCountMax = 0
  BookEditorCtrl.Data.resetCount = 0
  if isInitBookData then
    BookEditorCtrl.Data.editData = {}
  end
  if isInitBookData then
    BookEditorCtrl.Data.editData.bookName = GetS(6984, AccountManager:getNickName())
    BookEditorCtrl.Data.editData.multiLangName = ""
    BookEditorCtrl.Data.editData.editorName = AccountManager:getNickName()
    BookEditorCtrl.Data.editData.multiLangEditor = ""
    BookEditorCtrl.Data.editData.details = ""
    BookEditorCtrl.Data.editData.multiLangDetails = ""
  end
  BookEditorCtrl.UpdateGridData(BookEditorCtrl.Def.handleType.edit)
  if isInitBookData then
    BookEditorCtrl.Data.splitData = {}
  end
  if isInitBookData then
    BookEditorCtrl.Data.splitData.bookName = ""
    BookEditorCtrl.Data.editData.multiLangName = ""
    BookEditorCtrl.Data.splitData.editorName = ""
    BookEditorCtrl.Data.editData.multiLangEditor = ""
    BookEditorCtrl.Data.splitData.details = ""
    BookEditorCtrl.Data.editData.multiLangDetails = ""
  end
  BookEditorCtrl.UpdateGridData(BookEditorCtrl.Def.handleType.split)
  BookEditorCtrl.Data.isCreateData = true
end

function BookEditorCtrl.UpdateGridData(handleType)
  if handleType == BookEditorCtrl.Def.handleType.edit then
    BookEditorCtrl.Data.editData.leftLetterGrids = {}
    local maxCount = ClientBackpack:getShortcutGridCount()
    for i = 1, maxCount do
      local index = i - 1 + ClientBackpack:getShortcutStartIndex()
      local grid = ClientBackpack:index2Grid(index)
      local itemId = grid:getItemID()
      if itemId == BookEditorCtrl.Def.letterId and BookEditorCtrl.IsWritedLetter(index) then
        table.insert(BookEditorCtrl.Data.editData.leftLetterGrids, grid)
      end
    end
    for i = 1, BACK_PACK_GRID_MAX do
      local index = i - 1 + BACKPACK_START_INDEX
      local grid = ClientBackpack:index2Grid(index)
      local itemId = grid:getItemID()
      if itemId == BookEditorCtrl.Def.letterId and BookEditorCtrl.IsWritedLetter(index) then
        table.insert(BookEditorCtrl.Data.editData.leftLetterGrids, grid)
      end
    end
    BookEditorCtrl.Data.editData.rightLetterGrids = {}
    for i = 1, BookEditorCtrl.Def.gridMaxCount do
      if i >= BookEditorCtrl.Def.gridLetterStartIndex1 and i < BookEditorCtrl.Def.gridBookStartIndex1 then
        local index = i - 1 + EDITBOOK_START_INDEX
        local grid = ClientBackpack:index2Grid(index)
        local itemId = grid:getItemID()
        if itemId == BookEditorCtrl.Def.letterId then
          table.insert(BookEditorCtrl.Data.editData.rightLetterGrids, grid)
        end
      end
    end
    local bookIndex1 = BookEditorCtrl.Def.gridBookStartIndex1 - 1 + EDITBOOK_START_INDEX
    local grid1 = ClientBackpack:index2Grid(bookIndex1)
    local itemId = grid1:getItemID()
    if itemId == BookEditorCtrl.Def.bookId then
      BookEditorCtrl.Data.editData.bookGrid = grid1
    elseif itemId == 0 then
      BookEditorCtrl.Data.editData.bookGrid = nil
    end
  else
    local maxCount = ClientBackpack:getShortcutGridCount()
    BookEditorCtrl.Data.splitData.leftBookGrids = {}
    for i = 1, maxCount do
      local index = i - 1 + ClientBackpack:getShortcutStartIndex()
      local grid = ClientBackpack:index2Grid(index)
      local itemId = grid:getItemID()
      if itemId == BookEditorCtrl.Def.bookId then
        table.insert(BookEditorCtrl.Data.splitData.leftBookGrids, grid)
      end
    end
    for i = 1, BACK_PACK_GRID_MAX do
      local index = i - 1 + BACKPACK_START_INDEX
      local grid = ClientBackpack:index2Grid(index)
      local itemId = grid:getItemID()
      if itemId == BookEditorCtrl.Def.bookId then
        table.insert(BookEditorCtrl.Data.splitData.leftBookGrids, grid)
      end
    end
    BookEditorCtrl.Data.splitData.rightLetterGrids = {}
    for i = 1, BookEditorCtrl.Def.gridMaxCount do
      if i >= BookEditorCtrl.Def.gridLetterStartIndex2 and i < BookEditorCtrl.Def.gridBookStartIndex2 then
        local index = i - 1 + EDITBOOK_START_INDEX
        local grid = ClientBackpack:index2Grid(index)
        local itemId = grid:getItemID()
        if itemId == BookEditorCtrl.Def.letterId then
          table.insert(BookEditorCtrl.Data.splitData.rightLetterGrids, grid)
        end
      end
    end
    local bookIndex2 = BookEditorCtrl.Def.gridBookStartIndex2 - 1 + EDITBOOK_START_INDEX
    local grid2 = ClientBackpack:index2Grid(bookIndex2)
    local itemId = grid2:getItemID()
    if itemId == BookEditorCtrl.Def.bookId then
      BookEditorCtrl.Data.splitData.bookGrid = grid2
      BookEditorCtrl.ResetBookShow(BookEditorCtrl.Def.handleType.split)
    elseif itemId == 0 then
      BookEditorCtrl.Data.splitData.bookGrid = nil
      BookEditorCtrl.ClearBookShow(handleType)
    end
  end
end

function BookEditorCtrl.UpdateData()
  local newLeftLetterGrids = {}
  local newLeftBookGrids = {}
  for i = 1, #BookEditorCtrl.Data.editData.leftLetterGrids do
    local grid = BookEditorCtrl.Data.editData.leftLetterGrids[i]
    if grid and grid:getItemID() == BookEditorCtrl.Def.letterId then
      table.insert(newLeftLetterGrids, grid)
    end
  end
  for i = 1, #BookEditorCtrl.Data.splitData.leftBookGrids do
    local grid = BookEditorCtrl.Data.splitData.leftBookGrids[i]
    if grid and grid:getItemID() == BookEditorCtrl.Def.bookId then
      table.insert(newLeftBookGrids, grid)
    end
  end
  BookEditorCtrl.Data.editData.leftLetterGrids = newLeftLetterGrids
  BookEditorCtrl.Data.splitData.leftBookGrids = newLeftBookGrids
  local maxCount = ClientBackpack:getShortcutGridCount()
  for i = 1, maxCount do
    local index = i - 1 + ClientBackpack:getShortcutStartIndex()
    local grid = ClientBackpack:index2Grid(index)
    local itemId = grid:getItemID()
    if itemId == BookEditorCtrl.Def.letterId and BookEditorCtrl.IsWritedLetter(index) and BookEditorCtrl.IsNewLetter(grid:getIndex()) then
      table.insert(BookEditorCtrl.Data.editData.leftLetterGrids, grid)
    elseif itemId == BookEditorCtrl.Def.bookId and BookEditorCtrl.IsNewBook(grid:getIndex()) then
      table.insert(BookEditorCtrl.Data.splitData.leftBookGrids, grid)
    end
  end
  for i = 1, BACK_PACK_GRID_MAX do
    local index = i - 1 + BACKPACK_START_INDEX
    local grid = ClientBackpack:index2Grid(index)
    local itemId = grid:getItemID()
    if itemId == BookEditorCtrl.Def.letterId and BookEditorCtrl.IsWritedLetter(index) and BookEditorCtrl.IsNewLetter(grid:getIndex()) then
      table.insert(BookEditorCtrl.Data.editData.leftLetterGrids, grid)
    elseif itemId == BookEditorCtrl.Def.bookId and BookEditorCtrl.IsNewBook(grid:getIndex()) then
      table.insert(BookEditorCtrl.Data.splitData.leftBookGrids, grid)
    end
  end
end

function BookEditorCtrl.ShowItemTips(itemName, itemIndex, itemBase, textName)
  local gridIndex = 0
  local itemId = 0
  if BookEditorCtrl.Data.curHandleType == BookEditorCtrl.Def.handleType.edit then
    if itemBase == 1 then
      gridIndex = BookEditorCtrl.Data.editData.leftLetterGrids[itemIndex]:getIndex()
      itemId = BookEditorCtrl.Def.letterId
    elseif itemIndex == BookEditorCtrl.Def.gridBookStartIndex1 then
      gridIndex = BookEditorCtrl.Data.editData.bookGrid:getIndex()
      itemId = BookEditorCtrl.Def.bookId
    else
      gridIndex = BookEditorCtrl.Data.editData.rightLetterGrids[itemIndex]:getIndex()
      itemId = BookEditorCtrl.Def.letterId
    end
  elseif itemBase == 1 then
    gridIndex = BookEditorCtrl.Data.splitData.leftBookGrids[itemIndex]:getIndex()
    itemId = BookEditorCtrl.Def.bookId
  elseif itemIndex == BookEditorCtrl.Def.gridBookStartIndex1 then
    gridIndex = BookEditorCtrl.Data.splitData.bookGrid:getIndex()
    itemId = BookEditorCtrl.Def.bookId
  else
    gridIndex = BookEditorCtrl.Data.splitData.rightLetterGrids[itemIndex]:getIndex()
    itemId = BookEditorCtrl.Def.letterId
  end
  if not GetClientInfo():isPC() then
    UpdateTipsFrame(textName, 1, itemId, gridIndex)
  else
    SetMTipsInfo(gridIndex, itemName, true, itemId)
  end
end

function BookEditorCtrl.HideItemTips()
  HideMTipsInfo()
end

function BookEditorCtrl.IsFilterString(index)
  local text = ""
  if index == BookEditorCtrl.Def.handleEditBoxObj.name then
    text = BookEditorFrame.GetBookNameText()
    if CheckFilterString(text) then
      BookEditorCtrl.SetBookName()
      return true
    end
  elseif index == BookEditorCtrl.Def.handleEditBoxObj.editor then
    text = BookEditorFrame.GetBookEditorText()
    if CheckFilterString(text) then
      BookEditorCtrl.SetBookEditor()
      return true
    end
  elseif index == BookEditorCtrl.Def.handleEditBoxObj.detail then
    text = BookEditorFrame.GetBookDetailText()
    if CheckFilterString(text) then
      BookEditorCtrl.SetBookDetail()
      return true
    end
  end
  return false
end

function BookEditorCtrl.IsWritedLetter(index)
  local letterData = ClientBackpack:getGridUserdataStr(index)
  if letterData == nil or string.len(letterData) == 0 then
    return false
  end
  local uin, authorname, title, context = LettersParse(letterData)
  if title == "" and context == "" then
    return false
  end
  return true
end

function BookEditorCtrl.IsNewLetter(index)
  local isNew = true
  for i = 1, #BookEditorCtrl.Data.editData.leftLetterGrids do
    local aLetterGrid = BookEditorCtrl.Data.editData.leftLetterGrids[i]
    if aLetterGrid:getIndex() == index then
      isNew = false
      break
    end
  end
  return isNew
end

function BookEditorCtrl.IsNewBook(index)
  local isNew = true
  for i = 1, #BookEditorCtrl.Data.splitData.leftBookGrids do
    local aLetterGrid = BookEditorCtrl.Data.splitData.leftBookGrids[i]
    if aLetterGrid:getIndex() == index then
      isNew = false
      break
    end
  end
  return isNew
end

function BookEditorCtrl.OrganizeBookData(grids)
  local bookData = {}
  bookData.uin = CurMainPlayer:getUin()
  bookData.authorname = BookEditorCtrl.Data.editData.editorName
  bookData.title = BookEditorCtrl.Data.editData.bookName
  bookData.context = BookEditorCtrl.Data.editData.details
  bookData.multiLangName = BookEditorCtrl.Data.multiLangName
  bookData.multiLangEditor = BookEditorCtrl.Data.multiLangEditor
  bookData.multiLangDetails = BookEditorCtrl.Data.multiLangDetails
  bookData.letters = {}
  local rightGrids = grids or BookEditorCtrl.Data.editData.rightLetterGrids
  for i = 1, #rightGrids do
    local aGridData = rightGrids[i]:getUserdataStr()
    local aLetter = {}
    aLetter.uin, aLetter.authorname, aLetter.title, aLetter.context, aLetter.ntype, _, aLetter.changetime, aLetter.oldtitle, aLetter.oldcontext, aLetter.key = LettersParse(aGridData)
    local t = JSON:decode(aGridData)
    if t and type(t) == "table" and t.ntype and 1 == t.ntype then
      aLetter.titleMul = JSON:decode(t.title)
      aLetter.contextMul = JSON:decode(t.context)
    end
    table.insert(bookData.letters, aLetter)
  end
  bookData = JSON:encode(bookData)
  return bookData
end

function BookEditorCtrl.ParseBookData(grid)
  local bookData = JSON:decode(grid:getUserdataStr())
  return bookData
end

function BookEditorCtrl.EditLettersToBook()
  statisticsUIInGame(61012, EnterRoomType)
  if BookEditorCtrl.CanEditLettersToBook() then
    local bookId = BookEditorCtrl.Def.bookId
    local bookData = BookEditorCtrl.OrganizeBookData()
    CurMainPlayer:setItemWithoutLimit(bookId, EDITBOOK_START_INDEX + 12, 1, bookData)
    for i = 1, #BookEditorCtrl.Data.editData.rightLetterGrids do
      local aGrid = BookEditorCtrl.Data.editData.rightLetterGrids[i]
      CurMainPlayer:setItemWithoutLimit(0, aGrid:getIndex(), 0, "")
    end
    BookEditorCtrl.ClearBookShow(BookEditorCtrl.Def.handleType.edit)
    ShowGameTips(BookEditorCtrl.Def.tips11, 3)
    statisticsUIInGame(61013, EnterRoomType)
    CurMainPlayer:updateTaskSysProcess(TASKSYS_BOOKMAKING)
  end
end

function BookEditorCtrl.CanEditLettersToBook()
  local rightGrids = BookEditorCtrl.Data.editData.rightLetterGrids
  if #rightGrids < BookEditorCtrl.Def.minEditLetterCount then
    ShowGameTips(BookEditorCtrl.Def.tips1, 3)
    return false
  end
  if BookEditorCtrl.Data.editData.bookName == "" and BookEditorCtrl.Data.editData.editorName == "" then
    ShowGameTips(BookEditorCtrl.Def.tips2, 3)
    return false
  end
  if BookEditorCtrl.Data.editData.bookName == "" and BookEditorCtrl.Data.editData.editorName ~= "" then
    ShowGameTips(BookEditorCtrl.Def.tips3, 3)
    return false
  end
  if BookEditorCtrl.Data.editData.bookName ~= "" and BookEditorCtrl.Data.editData.editorName == "" then
    ShowGameTips(BookEditorCtrl.Def.tips4, 3)
    return false
  end
  if BookEditorCtrl.Data.editData.bookGrid then
    ShowGameTips(BookEditorCtrl.Def.tips5, 3)
    return false
  end
  if BookEditorCtrl.IsFilterString(BookEditorCtrl.Def.handleEditBoxObj.name) or BookEditorCtrl.IsFilterString(BookEditorCtrl.Def.handleEditBoxObj.editor) or BookEditorCtrl.IsFilterString(BookEditorCtrl.Def.handleEditBoxObj.detail) then
    ShowGameTips(GetS(121), 3)
    return false
  end
  return true
end

function BookEditorCtrl.SplitBookToLetters()
  if BookEditorCtrl.CanSplitBookToLetters() then
    local bookGrid = BookEditorCtrl.Data.splitData.bookGrid
    local bookData = BookEditorCtrl.ParseBookData(bookGrid)
    local letterId = BookEditorCtrl.Def.letterId
    local letterCount = #bookData.letters
    local lettersData = bookData.letters
    local findIndex = BookEditorCtrl.Def.gridLetterStartIndex2
    for i = 1, letterCount do
      local gridIndex = BookEditorCtrl.FindEmptyGridIndexInRight(findIndex, BookEditorCtrl.Def.gridBookStartIndex2 - 1)
      local temp = lettersData[i]
      if temp.titleMul then
        temp.title = JSON:encode(temp.titleMul)
        temp.titleMul = nil
        temp.ntyp = 1
      end
      if temp.contextMul then
        temp.context = JSON:encode(temp.contextMul)
        temp.contextMul = nil
        temp.ntyp = 1
      end
      print("BookEditorCtrl.SplitBookToLetters", temp)
      CurMainPlayer:setItemWithoutLimit(letterId, gridIndex, 1, JSON:encode(temp))
      findIndex = gridIndex - EDITBOOK_START_INDEX + 2
    end
    CurMainPlayer:setItemWithoutLimit(0, EDITBOOK_START_INDEX + 25, 0, "")
    if bookData and bookData.key then
      CurMainPlayer:removeWorldStringByKey(bookData.key, BOOK)
    end
    ShowGameTips(BookEditorCtrl.Def.tips12, 3)
    statisticsUIInGame(61014, EnterRoomType)
    CurMainPlayer:updateTaskSysProcess(TASKSYS_BOOKOVERLY)
  end
end

function BookEditorCtrl.CanSplitBookToLetters()
  local bookGrid = BookEditorCtrl.Data.splitData.bookGrid
  if bookGrid == nil then
    ShowGameTips(BookEditorCtrl.Def.tips9, 3)
    return false
  end
  local bookData = BookEditorCtrl.ParseBookData(bookGrid)
  if #bookData.letters > BookEditorCtrl.GetEmptyGridCountInRight(BookEditorCtrl.Def.gridLetterStartIndex2, BookEditorCtrl.Def.gridBookStartIndex2 - 1) then
    ShowGameTips(BookEditorCtrl.Def.tips10, 3)
    return false
  end
  return true
end

function BookEditorCtrl.SetBookName()
  local bookName = BookEditorFrame.GetBookNameText()
  if BookEditorCtrl.Data.curHandleType == BookEditorCtrl.Def.handleType.edit then
    BookEditorCtrl.Data.editData.bookName = bookName
  else
    BookEditorCtrl.Data.splitData.bookName = bookName
  end
end

function BookEditorCtrl.SetBookEditor()
  local bookEditor = BookEditorFrame.GetBookEditorText()
  if BookEditorCtrl.Data.curHandleType == BookEditorCtrl.Def.handleType.edit then
    BookEditorCtrl.Data.editData.editorName = bookEditor
  else
    BookEditorCtrl.Data.splitData.editorName = bookEditor
  end
end

function BookEditorCtrl.SetBookDetail()
  local bookDetail = BookEditorFrame.GetBookDetailText()
  if BookEditorCtrl.Data.curHandleType == BookEditorCtrl.Def.handleType.edit then
    BookEditorCtrl.Data.editData.details = bookDetail
  else
    BookEditorCtrl.Data.splitData.details = bookDetail
  end
end

function BookEditorCtrl.AddItemToContainer(itemIndex)
  local grid
  if BookEditorCtrl.Data.curHandleType == BookEditorCtrl.Def.handleType.edit then
    local leftGrids = BookEditorCtrl.Data.editData.leftLetterGrids
    local rightGrids = BookEditorCtrl.Data.editData.rightLetterGrids
    local errorTips = BookEditorCtrl.Def.tips7
    grid = leftGrids[itemIndex]
    local fromIndex = grid:getIndex()
    local toIndex = BookEditorCtrl.FindEmptyGridIndexInRight(1, BookEditorCtrl.Def.gridBookStartIndex1 - 1)
    if toIndex ~= -1 then
      CurMainPlayer:moveItem(fromIndex, toIndex, 1)
      statisticsUIInGame(61011, EnterRoomType)
    else
      ShowGameTips(errorTips, 3)
    end
  else
    local leftGrids = BookEditorCtrl.Data.splitData.leftBookGrids
    local errorTips = BookEditorCtrl.Def.tips8
    grid = leftGrids[itemIndex]
    local fromIndex = grid:getIndex()
    local toIndex = BookEditorCtrl.FindEmptyGridIndexInRight(BookEditorCtrl.Def.gridBookStartIndex2, BookEditorCtrl.Def.gridBookStartIndex2)
    if toIndex ~= -1 then
      CurMainPlayer:moveItem(fromIndex, toIndex, 1)
    else
      ShowGameTips(errorTips, 3)
    end
  end
end

function BookEditorCtrl.RemoveItemFromContainer(itemIndex, isArray)
  local grid
  if itemIndex ~= BookEditorCtrl.Def.gridBookStartIndex1 and itemIndex ~= BookEditorCtrl.Def.gridBookStartIndex2 then
    local leftGrids, rightGrids
    BookEditorCtrl.Data.resetCountMax = 0
    BookEditorCtrl.Data.resetCount = 0
    if BookEditorCtrl.Data.curHandleType == BookEditorCtrl.Def.handleType.edit then
      leftGrids = BookEditorCtrl.Data.editData.leftLetterGrids
      rightGrids = BookEditorCtrl.Data.editData.rightLetterGrids
    else
      leftGrids = BookEditorCtrl.Data.editData.leftLetterGrids
      rightGrids = BookEditorCtrl.Data.splitData.rightLetterGrids
    end
    grid = rightGrids[itemIndex]
    local fromIndex = grid:getIndex()
    local toIndex = BookEditorCtrl.FindEmptyGridIndexInLeft(ClientBackpack:getShortcutStartIndex(), BACKPACK_START_INDEX)
    if toIndex ~= -1 then
      CurMainPlayer:moveItem(fromIndex, toIndex, 1)
      SandboxLua.eventDispatcher:Emit(CurMainPlayer, "AddItem_SceneEditor", MNSandbox.SandboxContext():SetData_Number("index", toIndex))
      BookEditorCtrl.Data.resetCountMax = BookEditorCtrl.Data.resetCountMax + 2
      for i = fromIndex, fromIndex + BookEditorCtrl.Def.rightItemRow * BookEditorCtrl.Def.rightItemCol do
        if i ~= EDITBOOK_START_INDEX + BookEditorCtrl.Def.gridBookStartIndex1 - 1 and i ~= EDITBOOK_START_INDEX + BookEditorCtrl.Def.gridBookStartIndex2 - 1 then
          local checkGrid = ClientBackpack:index2Grid(i)
          if checkGrid and checkGrid:getItemID() ~= 0 then
            BookEditorCtrl.Data.resetCountMax = BookEditorCtrl.Data.resetCountMax + 2
          end
          CurMainPlayer:moveItem(i, i - 1, 1)
        else
          break
        end
      end
    else
      ShowGameTips(BookEditorCtrl.Def.tips6, 3)
      return toIndex
    end
  else
    local leftGrids = BookEditorCtrl.Data.splitData.leftBookGrids
    local bookGrid
    if BookEditorCtrl.Data.curHandleType == BookEditorCtrl.Def.handleType.edit then
      bookGrid = BookEditorCtrl.Data.editData.bookGrid
    else
      bookGrid = BookEditorCtrl.Data.splitData.bookGrid
    end
    local fromIndex = bookGrid:getIndex()
    local toIndex = BookEditorCtrl.FindEmptyGridIndexInLeft(ClientBackpack:getShortcutStartIndex(), BACKPACK_START_INDEX)
    if toIndex ~= -1 then
      CurMainPlayer:moveItem(fromIndex, toIndex, 1)
      SandboxLua.eventDispatcher:Emit(CurMainPlayer, "AddItem_SceneEditor", MNSandbox.SandboxContext():SetData_Number("index", toIndex))
    else
      ShowGameTips(BookEditorCtrl.Def.tips6, 3)
      return toIndex
    end
  end
end

function BookEditorCtrl.ClearBookShow(curHandleType)
  local curHandleType = curHandleType or BookEditorCtrl.Data.curHandleType
  if curHandleType == BookEditorCtrl.Def.handleType.edit then
    BookEditorCtrl.Data.editData.bookGrid = nil
    BookEditorCtrl.Data.editData.bookName = GetS(6984, AccountManager:getNickName())
    BookEditorCtrl.Data.editData.editorName = AccountManager:getNickName()
    BookEditorCtrl.Data.editData.details = ""
  else
    BookEditorCtrl.Data.splitData.bookGrid = nil
    BookEditorCtrl.Data.splitData.bookName = ""
    BookEditorCtrl.Data.splitData.editorName = ""
    BookEditorCtrl.Data.splitData.details = ""
  end
end

function BookEditorCtrl.ResetBookShow(curHandleType)
  local bookGrid, bookData
  local curHandleType = curHandleType or BookEditorCtrl.Data.curHandleType
  if curHandleType == BookEditorCtrl.Def.handleType.edit then
    bookGrid = BookEditorCtrl.Data.editData.bookGrid
    bookData = BookEditorCtrl.ParseBookData(bookGrid)
    BookEditorCtrl.Data.editData.bookName = bookData.title
    BookEditorCtrl.Data.editData.editorName = bookData.authorname
    BookEditorCtrl.Data.editData.details = bookData.context
  else
    bookGrid = BookEditorCtrl.Data.splitData.bookGrid
    bookData = BookEditorCtrl.ParseBookData(bookGrid)
    BookEditorCtrl.Data.splitData.bookName = bookData.title
    BookEditorCtrl.Data.splitData.editorName = bookData.authorname
    BookEditorCtrl.Data.splitData.details = bookData.context
  end
end

function BookEditorCtrl.IsValidGridIndex(index, isLeft)
  local isValid = false
  if isLeft then
    if 0 <= index then
      isValid = true
    end
  else
    local maxSize = BookEditorCtrl.Def.rightItemRow * BookEditorCtrl.Def.rightItemCol * 2 + 2
    if 0 <= index and index < EDITBOOK_START_INDEX + maxSize then
      isValid = true
    end
  end
  return isValid
end

function BookEditorCtrl.FindEmptyGridIndexInRight(startIndex, endIndex)
  local toIndex = -1
  for i = startIndex, endIndex do
    local index = i - 1 + EDITBOOK_START_INDEX
    local grid = ClientBackpack:index2Grid(index)
    local itemId = grid:getItemID()
    if itemId == 0 then
      toIndex = index
      break
    end
  end
  if not BookEditorCtrl.IsValidGridIndex(toIndex, false) then
    toIndex = -1
  end
  return toIndex
end

function BookEditorCtrl.GetEmptyGridCountInRight(startIndex, endIndex)
  local count = 0
  for i = startIndex, endIndex do
    local index = i - 1 + EDITBOOK_START_INDEX
    local grid = ClientBackpack:index2Grid(index)
    local itemId = grid:getItemID()
    if itemId == 0 and BookEditorCtrl.IsValidGridIndex(index, false) then
      count = count + 1
    end
  end
  return count
end

function BookEditorCtrl.FindEmptyGridIndexInLeft(startIndex1, startIndex2)
  local toIndex = ClientBackpack:getEmptyShortcutIndex()
  if toIndex == -1 then
    toIndex = ClientBackpack:getEmptyBagIndex()
  end
  if not BookEditorCtrl.IsValidGridIndex(toIndex, true) then
    toIndex = -1
  end
  return toIndex
end

function BookEditorCtrl.RestoreAllItem()
  BookEditorCtrl.Data.resetCountMax = 0
  BookEditorCtrl.Data.resetCount = 0
  local rightGrids, bookGrid
  local endIndex = 0
  local moveCount = 0
  local shortcutStartIdx = ClientBackpack:getShortcutStartIndex()
  local shortcutCount = ClientBackpack:getShortcutGridCount()
  local findIndex1 = shortcutStartIdx
  local findIndex2 = BACKPACK_START_INDEX
  if BookEditorCtrl.Data.curHandleType == BookEditorCtrl.Def.handleType.edit then
    rightGrids = BookEditorCtrl.Data.editData.rightLetterGrids
    bookGrid = BookEditorCtrl.Data.editData.bookGrid
  else
    rightGrids = BookEditorCtrl.Data.splitData.rightLetterGrids
    bookGrid = BookEditorCtrl.Data.splitData.bookGrid
  end
  for i = 1, #rightGrids do
    local fromIndex = rightGrids[i]:getIndex()
    local toIndex = BookEditorCtrl.FindEmptyGridIndexInLeft(findIndex1, findIndex2)
    if toIndex ~= -1 then
      CurMainPlayer:moveItem(fromIndex, toIndex, 1)
      BookEditorCtrl.Data.resetCountMax = BookEditorCtrl.Data.resetCountMax + 1
      moveCount = moveCount + 1
      if findIndex1 <= shortcutStartIdx + shortcutCount - 1 then
        findIndex1 = toIndex + 1
      else
        findIndex2 = toIndex + 1
      end
    else
      endIndex = i
      break
    end
  end
  if endIndex ~= 0 and endIndex ~= #rightGrids then
    ShowGameTips(BookEditorCtrl.Def.tips6, 3)
  end
  if moveCount == 0 then
    ShowGameTips(BookEditorCtrl.Def.tips6, 3)
  end
  local newGrids = {}
  for i = 1, #rightGrids do
    if i >= endIndex then
      local aIndex = rightGrids[i]:getIndex()
      CurMainPlayer:moveItem(aIndex, aIndex - endIndex + 1, 1)
      BookEditorCtrl.Data.resetCountMax = BookEditorCtrl.Data.resetCountMax + 1
      table.insert(newGrids, rightGrids[i])
    end
  end
  if BookEditorCtrl.Data.curHandleType == BookEditorCtrl.Def.handleType.edit then
    BookEditorCtrl.Data.editData.rightLetterGrids = newGrids
  else
    BookEditorCtrl.Data.splitData.rightLetterGrids = newGrids
  end
  if bookGrid then
    BookEditorCtrl.RemoveItemFromContainer(bookGrid:getIndex() - EDITBOOK_START_INDEX + 1)
    BookEditorCtrl.Data.resetCountMax = BookEditorCtrl.Data.resetCountMax + 1
  end
end

function BookEditorFrameRemoveLineBreak()
  local text = this:GetText()
  if text and 1 <= #text then
    local hasBreak = false
    text = string.gsub(text, "\n", function(str)
      hasBreak = true
      return ""
    end)
    if hasBreak then
      this:SetText(text)
    end
  end
end

function BookEditorCtrl.SetMultiLangName(langs)
  BookEditorCtrl.Data.multiLangName = langs
end

function BookEditorCtrl.GetMultiLangName()
  return BookEditorCtrl.Data.multiLangName
end

function BookEditorCtrl.SetMultiLangEditor(langs)
  BookEditorCtrl.Data.multiLangEditor = langs
end

function BookEditorCtrl.GetMultiLangEditor()
  return BookEditorCtrl.Data.multiLangEditor
end

function BookEditorCtrl.SetMultiLangDetails(langs)
  BookEditorCtrl.Data.multiLangDetails = langs
end

function BookEditorCtrl.GetMultiLangDetails()
  return BookEditorCtrl.Data.multiLangDetails
end
