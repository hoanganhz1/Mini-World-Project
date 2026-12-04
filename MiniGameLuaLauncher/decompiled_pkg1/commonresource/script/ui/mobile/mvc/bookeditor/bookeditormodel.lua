local BookEditorModel = Class("BookEditorModel", ClassList.UIBaseModel)

function BookEditorModel:Create(param)
  return ClassList.BookEditorModel.new(param)
end

function BookEditorModel:Init()
  self.data.isCreateData = false
end

function BookEditorModel:InitData(isInitBookData)
  self.data.curHandleType = 0
  self.data.isEditable = false
  self.data.resetCountMax = 0
  self.data.resetCount = 0
  if isInitBookData then
    self.data.editData = {}
  end
  if isInitBookData then
    self.data.editData.bookName = GetS(6984, AccountManager:getNickName())
    self.data.editData.editorName = AccountManager:getNickName()
    self.data.editData.details = ""
  end
  self:UpdateGridData(self.define.handleType.edit)
  if isInitBookData then
    self.data.splitData = {}
  end
  if isInitBookData then
    self.data.splitData.bookName = ""
    self.data.splitData.editorName = ""
    self.data.splitData.details = ""
  end
  self:UpdateGridData(self.define.handleType.split)
  self.data.isCreateData = true
end

function BookEditorModel:UpdateGridData(handleType)
  if handleType == self.define.handleType.edit then
    self.data.editData.leftLetterGrids = {}
    for i = 1, MAX_SHORTCUT do
      local index = i - 1 + ClientBackpack:getShortcutStartIndex()
      local grid = ClientBackpack:index2Grid(index)
      local itemId = grid:getItemID()
      if itemId == self.define.letterId and GetInst("UIManager"):GetCtrl("BookEditor"):IsWritedLetter(index) then
        table.insert(self.data.editData.leftLetterGrids, grid)
      end
    end
    for i = 1, BACK_PACK_GRID_MAX do
      local index = i - 1 + BACKPACK_START_INDEX
      local grid = ClientBackpack:index2Grid(index)
      local itemId = grid:getItemID()
      if itemId == self.define.letterId and GetInst("UIManager"):GetCtrl("BookEditor"):IsWritedLetter(index) then
        table.insert(self.data.editData.leftLetterGrids, grid)
      end
    end
    self.data.editData.rightLetterGrids = {}
    for i = 1, self.define.gridMaxCount do
      if i >= self.define.gridLetterStartIndex1 and i < self.define.gridBookStartIndex1 then
        local index = i - 1 + EDITBOOK_START_INDEX
        local grid = ClientBackpack:index2Grid(index)
        local itemId = grid:getItemID()
        if itemId == self.define.letterId then
          table.insert(self.data.editData.rightLetterGrids, grid)
        end
      end
    end
    local bookIndex1 = self.define.gridBookStartIndex1 - 1 + EDITBOOK_START_INDEX
    local grid1 = ClientBackpack:index2Grid(bookIndex1)
    local itemId = grid1:getItemID()
    if itemId == self.define.bookId then
      self.data.editData.bookGrid = grid1
    elseif itemId == 0 then
      self.data.editData.bookGrid = nil
    end
  else
    self.data.splitData.leftBookGrids = {}
    for i = 1, MAX_SHORTCUT do
      local index = i - 1 + ClientBackpack:getShortcutStartIndex()
      local grid = ClientBackpack:index2Grid(index)
      local itemId = grid:getItemID()
      if itemId == self.define.bookId then
        table.insert(self.data.splitData.leftBookGrids, grid)
      end
    end
    for i = 1, BACK_PACK_GRID_MAX do
      local index = i - 1 + BACKPACK_START_INDEX
      local grid = ClientBackpack:index2Grid(index)
      local itemId = grid:getItemID()
      if itemId == self.define.bookId then
        table.insert(self.data.splitData.leftBookGrids, grid)
      end
    end
    self.data.splitData.rightLetterGrids = {}
    for i = 1, self.define.gridMaxCount do
      if i >= self.define.gridLetterStartIndex2 and i < self.define.gridBookStartIndex2 then
        local index = i - 1 + EDITBOOK_START_INDEX
        local grid = ClientBackpack:index2Grid(index)
        local itemId = grid:getItemID()
        if itemId == self.define.letterId then
          table.insert(self.data.splitData.rightLetterGrids, grid)
        end
      end
    end
    local bookIndex2 = self.define.gridBookStartIndex2 - 1 + EDITBOOK_START_INDEX
    local grid2 = ClientBackpack:index2Grid(bookIndex2)
    local itemId = grid2:getItemID()
    if itemId == self.define.bookId then
      self.data.splitData.bookGrid = grid2
      GetInst("UIManager"):GetCtrl("BookEditor"):ResetBookShow(self.define.handleType.split)
    elseif itemId == 0 then
      self.data.splitData.bookGrid = nil
      GetInst("UIManager"):GetCtrl("BookEditor"):ClearBookShow(handleType)
    end
  end
end

function BookEditorModel:GetSelectHandleType()
  return self.data.curHandleType
end

function BookEditorModel:SetSelectHandleType(selectHandleType)
  self.data.curHandleType = selectHandleType
end

function BookEditorModel:GetIsCreateData()
  return self.data.isCreateData
end

function BookEditorModel:SetIsCreateData(isCreateData)
  self.data.isCreateData = isCreateData
end

function BookEditorModel:GetIsEditable()
  return self.data.isEditable
end

function BookEditorModel:SetIsEditable(isEditable)
  self.data.isEditable = isEditable
end

function BookEditorModel:SetEditBookName(bookName)
  self.data.editData.bookName = bookName
end

function BookEditorModel:SetEditEditorName(editorName)
  self.data.editData.editorName = editorName
end

function BookEditorModel:SetEditDetail(details)
  self.data.editData.details = details
end

function BookEditorModel:SetSplitBookName(bookName)
  self.data.splitData.bookName = bookName
end

function BookEditorModel:SetSplitEditorName(editorName)
  self.data.splitData.editorName = editorName
end

function BookEditorModel:SetSplitDetail(details)
  self.data.splitData.details = details
end

function BookEditorModel:SetEditBookInfo(bookGrid, bookName, editorName, details)
  self.data.editData.bookGrid = bookGrid
  self.data.editData.bookName = bookName
  self.data.editData.editorName = editorName
  self.data.editData.details = details
end

function BookEditorModel:SetSplitBookInfo(bookGrid, bookName, editorName, details)
  self.data.splitData.bookGrid = bookGrid
  self.data.splitData.bookName = bookName
  self.data.splitData.editorName = editorName
  self.data.splitData.details = details
end

function BookEditorModel:SetRightLetterGrids(newGrids)
  if self.data.curHandleType == self.define.handleType.edit then
    self.data.editData.rightLetterGrids = newGrids
  else
    self.data.splitData.rightLetterGrids = newGrids
  end
end
