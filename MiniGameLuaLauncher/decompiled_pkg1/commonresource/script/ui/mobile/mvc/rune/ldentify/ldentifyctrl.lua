F12_RELOAD("Ldentify")
local LdentifyCtrl = Class("LdentifyCtrl", ClassList.UIBaseCtrl)

function LdentifyCtrl:Create(param)
  return ClassList.LdentifyCtrl.new(param)
end

function LdentifyCtrl:Init(param)
  self.runeDescNum = 0
  self.is_open = false
  self.define.LdentifySound = 10984
end

function LdentifyCtrl:Start()
  UITemplateBaseFuncMgr:registerFunc("LdentifyCloseBtn", function()
    self:CloseBtnClicked()
  end)
  self:AddGameEvent()
end

function LdentifyCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    self:OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.RuneResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RuneResult, context)
    arg1 = GameEventType.RuneResult
    self:OnEvent()
  end)
end

function LdentifyCtrl:OnEvent()
  if self.is_open == false then
    return
  end
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == "GE_BACKPACK_CHANGE" then
    if not RuneSubSystem then
      return
    end
    self:UpdateAllGrid()
    local grid_index = eventData.body.backpack.grid_index
    if grid_index >= RUNE_AUTH_CONTAINER_INDEX and grid_index <= RUNE_AUTH_CONTAINER_INDEX + 2 then
      local temp_index = self:GetAuthenticateIndex()
      if temp_index ~= -1 then
        local descNum = RuneSubSystem:generateRuneDesces(CurMainPlayer or nil, 47000, temp_index)
        if 0 < descNum then
          self.runeDescNum = descNum
          self:InitBoxItem()
          return
        end
      end
      self.view:ShowListview(false)
    end
  end
  if eventName == "GE_RUNE_RESULT" then
    local index = eventData.body.runeresult.gridindex
    local type = eventData.body.runeresult.type
    print("typetypetypetype", type)
    if type == 1 or type == 2 then
      self:UpdateAllGrid()
      self.view:ShowListview(false)
      GetInst("RuneManager"):PlaySoundEffect(self.define.LdentifySound)
    end
  end
end

function LdentifyCtrl:Refresh()
  self.is_open = true
  self.runeDescNum = 0
  self.view:Refresh()
  self:UpdateAllGrid()
end

function LdentifyCtrl:Reset()
  self.is_open = false
  self:MoveRuneToBackPack()
end

function LdentifyCtrl:_CheckRuneMergeOrAuthValid(gridIndex1, gridIndex2)
  local itemId1 = ClientBackpack:getGridItem(gridIndex1)
  local itemId2 = ClientBackpack:getGridItem(gridIndex2)
  if itemId1 == 0 and itemId2 == 0 then
    return -100
  end
  if itemId1 == 0 or itemId2 == 0 then
    local notNullId = itemId1
    if notNullId == 0 then
      notNullId = itemId2
    end
    if isRuneStone(notNullId) or isRuneAuthenticate(notNullId) then
      return 0
    end
    return -101
  end
  return RuneSubSystem:isThisCanBeMergeOrAuth(CurMainPlayer or nil, gridIndex1, gridIndex2)
end

function LdentifyCtrl:_CheckItemCanPutInRuneMerge(gridIndex)
  local itemId = ClientBackpack:getGridItem(gridIndex)
  if itemId == 0 then
    return -1000
  end
  local waitMergeGridIndex1 = RUNE_AUTH_CONTAINER_INDEX
  local itemId1 = ClientBackpack:getGridItem(waitMergeGridIndex1)
  if itemId1 ~= 0 then
    return -1001
  end
  return self:_CheckRuneMergeOrAuthValid(waitMergeGridIndex1, gridIndex)
end

function LdentifyCtrl:CloseBtnClicked()
  self:MoveRuneToBackPack()
  GetInst("UIManager"):Close("CraftSelectMenu")
  GetInst("UIManager"):Close(self.define.uiName)
end

function LdentifyCtrl:HideRuneGridBoxTex(data)
  for index, grid in ipairs(self.view.runeGrids) do
    grid.boxTex:Hide()
  end
end

function LdentifyCtrl:UpdateFurnaceLeftFrame(refresh)
  local t_furnaceStuff = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if isRuneStoneUnAuth(itemId) then
      table.insert(t_furnaceStuff, grid_index)
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if isRuneStoneUnAuth(itemId) then
      table.insert(t_furnaceStuff, grid_index)
    end
  end
  GetInst("RuneManager"):SortRune(t_furnaceStuff)
  for index, grid in pairs(self.view.runeGrids) do
    local icon, num, durbar, lack, unlock = grid.icon, grid.num, grid.durbar, grid.lack, grid.unlock
    local grid_index = 0
    if index <= #t_furnaceStuff then
      grid_index = t_furnaceStuff[index]
      grid.btn:SetClientID(grid_index + 1)
      UpdateItemIconCount(icon, num, durbar, grid_index)
    else
      grid.btn:SetClientID(0)
      icon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
      num:SetText("")
      durbar:Hide()
      lack:Hide()
    end
  end
  self:HideRuneGridBoxTex()
end

function LdentifyCtrl:GetRuneAuthenticate()
  local t_furnaceStuff = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if isRuneAuthenticate(itemId) then
      table.insert(t_furnaceStuff, grid_index)
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if isRuneAuthenticate(itemId) then
      table.insert(t_furnaceStuff, grid_index)
    end
  end
  return t_furnaceStuff
end

function LdentifyCtrl:GetAuthenticateIndex()
  local t_furnaceStuff = self:GetRuneAuthenticate()
  local index = -1
  if 0 < #t_furnaceStuff then
    index = t_furnaceStuff[1]
  end
  return index
end

function LdentifyCtrl:GetRuneAuthenticateNum()
  local t_furnaceStuff = self:GetRuneAuthenticate()
  local num = 0
  for k, v in pairs(t_furnaceStuff) do
    num = num + ClientBackpack:getGridNum(v)
  end
  return num
end

function LdentifyCtrl:OnMakeBtnClick()
  if not RuneSubSystem then
    return
  end
  local authGridIndex = self:GetAuthenticateIndex()
  if authGridIndex == -1 then
    ShowGameTips(GetS(2116))
    return
  end
  local type = self:_CheckRuneMergeOrAuthValid(RUNE_AUTH_CONTAINER_INDEX, authGridIndex)
  if type ~= 0 then
    return
  end
  local ret = RuneSubSystem:authenticateLua(CurMainPlayer or nil, authGridIndex, RUNE_AUTH_CONTAINER_INDEX, RUNE_AUTH_CONTAINER_INDEX)
  if ret ~= -1 then
  end
  print("OnMakeBtnClickOnMakeBtnClickOnMakeBtnClick", ret)
end

function LdentifyCtrl:UpdateAllGrid()
  self:UpdateFurnaceLeftFrame()
  self:RefreshMaterialGrid()
  self:UpdateStuffFiltrate()
end

function LdentifyCtrl:FindEmptyGridIndexToLeft(id, startIndex1, startIndex2)
  local toIndex = -1
  local temps = {}
  for i = 1, MAX_SHORTCUT do
    local index = i - 1 + ClientBackpack:getShortcutStartIndex()
    if startIndex1 <= index then
      local grid = ClientBackpack:index2Grid(index)
      local itemId = grid:getItemID()
      local num = grid:getNum()
      if id == itemId and grid:getNum() < grid:getMaxStack() then
        toIndex = index
        break
      elseif itemId == 0 then
        table.insert(temps, {idx = index})
      end
    end
  end
  if toIndex == -1 and 0 < #temps then
    if #temps == 1 then
      return temps[1].idx
    end
    table.sort(temps, function(a, b)
      return a.idx < b.idx
    end)
    return temps[1].idx
  end
  if toIndex == -1 then
    for i = 1, BACK_PACK_GRID_MAX do
      local index = i - 1 + BACKPACK_START_INDEX
      if startIndex2 <= index then
        local grid = ClientBackpack:index2Grid(index)
        local itemId = grid:getItemID()
        local num = grid:getNum()
        if id == itemId and num < grid:getMaxStack() then
          toIndex = index
          break
        elseif itemId == 0 then
          table.insert(temps, {idx = index})
        end
      end
    end
  end
  if toIndex == -1 and 0 < #temps then
    return temps[1].idx
  end
  return toIndex
end

function LdentifyCtrl:FindEmptyGridIndexToRight(startIndex, endIndex)
  local toIndex = -1
  for i = startIndex, endIndex do
    local index = i - 1 + RUNE_AUTH_CONTAINER_INDEX
    local grid = ClientBackpack:index2Grid(index)
    local itemId = grid:getItemID()
    if itemId == 0 then
      toIndex = index
      break
    end
  end
  return toIndex
end

function LdentifyCtrl:RuneListInfoItemOnClick(fromgrid)
  self.runeDescNum = 0
  local togird = self:FindEmptyGridIndexToRight(1, 1)
  print("RuneListInfoItemOnClick", togird)
  if togird == -1 then
    return
  end
  self.view:ShowListview(false)
  local itemId1 = ClientBackpack:getGridItem(fromgrid)
  local itemId2 = ClientBackpack:getGridItem(togird)
  if itemId1 < 1 then
    return
  end
  
  local function moveItem()
    local num = ClientBackpack:getGridNum(fromgrid)
    UpdateTipsFrame(ClientBackpack:getGridItemName(fromgrid), 0)
    CurMainPlayer:moveItem(fromgrid, togird, 1)
  end
  
  local type = self:_CheckItemCanPutInRuneMerge(fromgrid)
  print("_CheckItemCanPutInRuneMerge", type)
  if type == 0 then
    moveItem()
  end
end

function LdentifyCtrl:UpdateStuffFiltrate()
  local tempGrids = {}
  for index, grid in ipairs(self.view.runeGrids) do
    local id = grid.btn:GetClientID() - 1
    if 0 <= id then
      local type = self:_CheckItemCanPutInRuneMerge(id)
      if type == 0 then
        table.insert(tempGrids, {grid_index = id})
      end
    end
  end
  self.view:UpdateRuneInfo(tempGrids)
end

function LdentifyCtrl:RuneStuffItemOnClick(fromgrid)
  local itemid = ClientBackpack:getGridItem(fromgrid)
  local def = ItemDefCsv:get(itemid)
  if def then
    local fromIndex = fromgrid
    local toIndex = self:FindEmptyGridIndexToLeft(itemid, ClientBackpack:getShortcutStartIndex(), BACKPACK_START_INDEX)
    if toIndex ~= -1 then
      CurMainPlayer:moveItem(fromIndex, toIndex, 1)
    else
      ShowGameTips(GetS(2119))
      return toIndex
    end
  end
end

function LdentifyCtrl:RefreshMaterialGrid()
  for index, grid in pairs(self.view.materialGrids) do
    local gridIndex = RUNE_AUTH_CONTAINER_INDEX + index - 1
    UpdateCratingItemIconCount(grid.icon, grid.num, grid.durbar, gridIndex, grid.lack, grid.name, grid.desc)
    local itemid = ClientBackpack:getGridItem(gridIndex)
    print("itemiditemiditemiditemiditemid", itemid, gridIndex)
    local itemDef = ItemDefCsv:get(itemid)
    grid.name:Hide()
    grid.desc:Hide()
    if itemDef then
      local runeDesc = GetRuneDisplayName(gridIndex)
      if 0 < #runeDesc then
        grid.desc:SetText(runeDesc[1] or "")
        grid.desc:Show()
      end
      grid.name:SetText(itemDef.Name)
      grid.name:Show()
    end
  end
  local num = self:GetRuneAuthenticateNum()
  self.view:UpdateNum(num)
end

function LdentifyCtrl:MoveRuneToBackPack()
  for i = 1, 1 do
    local grid_index = RUNE_AUTH_CONTAINER_INDEX + i - 1
    local itemid = ClientBackpack:getGridItem(grid_index)
    if 0 < itemid then
      BackPackAddItem(grid_index, 1, 1)
    end
  end
end

function LdentifyCtrl:InitBoxItem()
  local list = self.view:GetListView()
  local w, h = self.view:GetListRealSize()
  list:initData(w, h, 1, 1)
  list:setCurOffsetY(0)
  list:Show()
end

function LdentifyCtrl:tableCellAtIndex(tableView, idx)
  local index = idx + 1
  local templateName = "LdentifyItemTemplate"
  local typeName = "Frame"
  local cell, uiidx = tableView:dequeueCell(0, templateName)
  cell = cell or UIFrameMgr:CreateFrameByTemplate(typeName, "LdentifyDescCreateBox" .. uiidx, templateName, self.view:GetListView():GetName())
  cell:Show()
  self.view:UpdateTableCell(cell, idx, self.runeDescNum)
  return cell
end

function LdentifyCtrl:numberOfCellsInTableView(tableView)
  return self.runeDescNum
end

function LdentifyCtrl:tableCellSizeForIndex(tableView, idx)
  return 0, 0, 169, 30
end

function LdentifyCtrl:tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function LdentifyDescCreateBox_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("Ldentify"):tableCellAtIndex(tableView, idx)
end

function LdentifyDescCreateBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("Ldentify"):numberOfCellsInTableView(tableView)
end

function LdentifyDescCreateBox_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("Ldentify"):tableCellSizeForIndex(tableView, idx)
end

function LdentifyDescCreateBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("Ldentify"):tableCellWillRecycle(tableView, cell)
end
