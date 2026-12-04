local MiniUICraftMain = Class("MiniUICraftMain", ClassList.MiniUICommonNodeClass)

function MiniUICraftMain:init(param)
  local kvName = "craft_new_item"
  t_UnlockCraftItemVersionTag = getkv(kvName) or {}
  self.canRefreshTabData = {
    true,
    true,
    true,
    true,
    true
  }
  self.select_tab = 0
  self.select_grid_index = 0
  self.makeNum = 1
  self.makeId = 0
  self:resetParam(param)
  self.searchKey = ""
  self.searchItemIndexList = {}
  self.isLoadingData = false
  self:onTabClick(1, true)
  self:updateMakeNum()
  self:updateCraftGrid()
  self:clickItemCallback(self.select_grid_index)
end

function MiniUICraftMain:resetParam(param)
  self.showLevel = param.level or 1
  local blockId = param.fromId or 800
  self.isIncomplete = blockId == 800
  self.view:setIsIncomplete(self.isIncomplete)
end

function MiniUICraftMain:onShow()
  GetInst("MiniUIScheduler"):regGloabel(function()
    self:undoSearch()
  end, 0, 0, 0.05, false)
end

function MiniUICraftMain:setRefreshTab(index, value)
  if index == -1 then
    self.canRefreshTabData = {
      value,
      value,
      value,
      value,
      value
    }
  elseif 1 <= index and index <= 5 then
    self.canRefreshTabData[index] = value
  end
end

function MiniUICraftMain:checkCanRefresh()
  return self.canRefreshTabData[self.select_tab]
end

function MiniUICraftMain:onLoad()
  if not self.rootNode then
    return
  end
  self.view = ClassList.MiniUICraftMainView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self.view:setSearchNodeList(self.searchNodeList)
  self:registerEventCallbacks()
end

function MiniUICraftMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btnSearch, UIEventType_Click, function(obj, context)
    self:doSearch()
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btnSearchReturn, UIEventType_Click, function(obj, context)
    self:undoSearch()
  end, true)
  GetInst("MiniUIComponents"):setCallback(self.view.searchResultList, "GList.itemRenderer", function(comp, idx, obj)
    self:renderSearchResultListItem(comp, idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.searchResultList, UIEventType_ClickItem, function(obj, context)
    self:onSearchListItemClick(obj, context)
  end, true)
  for index, value in ipairs(self.view.tabList) do
    GetInst("MiniUIEventDispatcher"):addEventListener(value.node, UIEventType_Click, function(obj, context)
      self:onTabClick(index, obj, context)
    end, true)
  end
  GetInst("MiniUIComponents"):setCallback(self.view.itemList, "GList.itemRenderer", function(comp, idx, obj)
    self:renderTabListItem(comp, idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.itemList, UIEventType_ClickItem, function(obj, context)
    self:onTabListItemClick(obj, context)
  end, true)
  for index, value in ipairs(self.view.materialGrids) do
    local obj = value:getChild("n40")
    local key = 0
    key = GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Click, function(obj, context)
      if self.isIncomplete == false then
        if not GetClientInfo():isPC() and GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
          return
        end
        local item = self:getCurCraftItem(self.select_grid_index)
        if item and item.materials and item.materials[index] then
          local itemId = item.materials[index].id
          for i = 0, 6 do
            local isCurrentTab = DefMgr:isCraftingType(itemId, i)
            if isCurrentTab == true then
              self.select_tab = -1
              self:onTabClick(i + 1, obj)
              self.view:refreshUnfoldItems(i + 1)
              for j, itemValue in ipairs(self.view.curItemData) do
                if itemValue.resultID == itemId then
                  self.select_grid_index = j - 1
                  self:refreshLeftTabList(obj)
                  self:refreshResultGrid(itemValue)
                  return
                end
              end
            end
          end
          itemId = item.resultID
          for i = 0, 6 do
            local isCurrentTab = DefMgr:isCraftingType(itemId, i)
            if isCurrentTab == true then
              self.select_tab = -1
              self:onTabClick(i + 1, obj)
              self.view:refreshUnfoldItems(i + 1)
              for j, itemValue in ipairs(self.view.curItemData) do
                if itemValue.resultID == itemId then
                  self.select_grid_index = j - 1
                  self:refreshLeftTabList(obj)
                  self:refreshResultGrid(itemValue)
                  return
                end
              end
            end
          end
        end
      end
    end)
  end
  for index, value in pairs(self.view.materialGrids) do
    GetInst("MiniUIEventDispatcher"):addEventListener(value, UIEventType_Click, function(obj, context)
      print("ascascs")
    end)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btnLess, UIEventType_Click, function(obj, context)
    self:onLessClick(obj, context)
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btnMore, UIEventType_Click, function(obj, context)
    self:onMoreClick(obj, context)
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btnMax, UIEventType_Click, function(obj, context)
    self:onMaxClick(obj, context)
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.textNum, UIEventType_LostFocus, function(obj, context)
    self:onInputTextExit(obj, context)
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btnCompound, UIEventType_Click, function(obj, context)
    self:onMakeBtnClick(obj, context)
  end, true)
  
  local function eventFun()
    if not self:isVisible() and not self.isLoadingData then
      return
    end
    self.isLoadingData = true
    GetInst("MiniUIScheduler"):regPrivate(self.rootNode, function()
      self:setRefreshTab(-1, true)
      self:updateLeftListData()
      self:refreshLeftTabList()
      self.isLoadingData = false
      local index = self:getGridIndexByItemId(self.makeId)
      if index < 0 then
        index = 0
      end
      self:clickItemCallback(index)
    end, 0, 0, 0.01, false)
  end
  
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.rootNode, "GE_BACKPACK_CHANGE", function(obj, eventName)
    eventFun()
  end)
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    eventFun()
  end)
  SubscribeGameEvent(nil, GameEventType.RefreshCraftView, function(context)
    eventFun()
  end)
  SubscribeGameEvent(nil, GameEventType.PCKeyEvent, function(context)
    self:onKeyEvent(context:GetParamData())
  end)
  SubscribeGameEvent(nil, GameEventType.LostFocus, function(context)
    self:onKeyEvent({result = 18, isKeyDown = false})
  end)
end

function MiniUICraftMain:onHide()
end

function MiniUICraftMain:onKeyEvent(param)
  if param.result == 18 then
    self.view:setAllkeyDown(param.isKeyDown)
  end
end

function MiniUICraftMain:doSearch()
  local skey = self.view.searchTextInput:getText()
  if skey == "" then
    return
  end
  if skey == self.searchKey then
    return
  end
  skey = skey:gsub("\n", "")
  skey = skey:gsub("\r", "")
  self.searchKey = skey
  self.select_grid_index = 0
  self.view.searchResultTitle:setText(GenerateUBBStr(GetS(21737, skey)))
  self.view.searchController:setSelectedIndex(1)
  self:refreshSearchList()
end

function MiniUICraftMain:refreshSearchList()
  self.searchItemIndexList = {}
  LuaCraftMgr:resetSavaData()
  for index, value in ipairs(self.view.tabList) do
    ClientBackpack:updateProductContainer(value.baseIndex, 1, false, -1)
  end
  self.searchSaveList = self:getCurCraftList()
  local lowerKey = string.lower(self.searchKey)
  for index, value in ipairs(self.searchSaveList) do
    local itemDef = ItemDefCsv:get(value.resultID)
    if itemDef and itemDef.Name and itemDef.Desc then
      local lowername = string.lower(itemDef.Name)
      local lowerdesc = string.lower(itemDef.Desc)
      if lowername:find(lowerKey) or lowerdesc:find(lowerKey) then
        table.insert(self.searchItemIndexList, value)
      end
    end
  end
  local count = #self.searchItemIndexList
  self.view:setSearchItemIndexList(self.searchItemIndexList)
  self.view:refreshSearchList()
  self.view:refreshSelectFlag(self.select_grid_index, true)
  self:updateCraftGrid()
  self.makeNum = count == 0 and 0 or 1
  self:updateMakeNum()
end

function MiniUICraftMain:setSearchNodeList(list)
  self.searchNodeList = list
end

function MiniUICraftMain:undoSearch()
  self.view.searchController:setSelectedIndex(0)
  self.view.searchTextInput:setText("")
  self.searchKey = ""
  self.searchItemIndexList = {}
  self.view:setSearchItemIndexList({})
  self.view:refreshSearchList()
  self.select_grid_index = 0
  self:updateLeftListData()
  self:refreshLeftTabList()
end

function MiniUICraftMain:renderSearchResultListItem(comp, idx, obj)
  self.view:renderTabListItem(comp, idx, obj, nil, self.select_grid_index, true)
end

function MiniUICraftMain:onSearchListItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if not item then
    return
  end
  local grid_index = tonumber(item:getName())
  if self.select_grid_index ~= grid_index then
    self.select_grid_index = grid_index
    self.view:refreshSelectFlag(self.select_grid_index, true)
    self.makeNum = 1
    local itemData = self:getCurCraftItem(self.select_grid_index)
    if not itemData then
      return
    end
    local itemId = itemData.resultID
    local craftingId = itemData.craftID
    local enough = itemData.minNum > 0 and 1 or 0
    local num = ClientBackpack:updateCraftContainer(craftingId, CRAFT_START_INDEX, enough, self.makeNum)
    if 0 < itemId and not GetClientInfo():isPC() then
      SetMTipsInfo(-1, "", false, itemData.resultID)
      UpdateMTipsPosForMiniUINode(obj)
    else
      HideMTipsInfo()
    end
    t_UnlockCraftItemVersionTag[itemId] = 1
    local kvName = "craft_new_item"
    setkv(kvName, t_UnlockCraftItemVersionTag)
    item:getChild("img_new"):setVisible(false)
    item:getChild("text2"):setVisible(false)
    self:updateMakeNum()
    self:updateCraftGrid()
  end
end

function MiniUICraftMain:resetLeftListData()
  for _, value in ipairs(self.view.tabList) do
    value.nodeCnt = 0
    value.canCompoundCnt = 0
    value.newCnt = 0
  end
end

function MiniUICraftMain:updateLeftListData()
  if self.view:isSearchShowing() then
    self:refreshSearchList()
    return
  end
  if not (self.select_tab and self.select_tab >= 1) or not (self.select_tab <= 7) then
    return
  end
  LuaCraftMgr:resetSavaData()
  local value = self.view.tabList[self.select_tab]
  self:setRefreshTab(self.select_tab, false)
  ClientBackpack:updateProductContainer(value.baseIndex, 1, false, -1)
end

function MiniUICraftMain:refreshLeftTabList(isinit)
  if isinit then
    GetInst("MiniUIScheduler"):regGloabel(function()
      self:refreshLeftTabListFunc()
    end, 0, 0, 0.01, false)
  else
    self:refreshLeftTabListFunc()
  end
end

function MiniUICraftMain:refreshLeftTabListFunc()
  self.view:refreshTabChildList(self.select_tab)
  if self.select_grid_index then
    self:clickItemCallback(self.select_grid_index)
  end
end

function MiniUICraftMain:onTabClick(index, isinit)
  if self.select_tab == index then
    return
  end
  self:undoSearch()
  self.select_tab = index
  self:resetResultAndSelect()
  self:updateLeftListData()
  self.select_grid_index = 0
  self:refreshLeftTabList(isinit)
end

function MiniUICraftMain:renderTabListItem(comp, idx, obj)
  local grid_index = self.view.tabList[self.select_tab].baseIndex + idx
  self.view:renderTabListItem(comp, idx, obj, grid_index, self.select_grid_index)
end

function MiniUICraftMain:getCurCraftList()
  return self.view:getCurCraftList()
end

function MiniUICraftMain:getCurCraftItem(idx)
  return self.view:getCurCraftItem(idx)
end

function MiniUICraftMain:resetResultAndSelect()
  self.select_grid_index = nil
  self.view:refreshSelectFlag(self.select_grid_index)
  self:updateMakeNum()
  self:updateCraftGrid()
end

function MiniUICraftMain:onTabListItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  if not item then
    return
  end
  local grid_index = tonumber(item:getName())
  if self.select_grid_index ~= grid_index then
    self:clickItemCallback(grid_index)
  end
end

function MiniUICraftMain:clickItemCallback(grid_index)
  self.select_grid_index = grid_index
  self.view:refreshSelectFlag(self.select_grid_index)
  self.makeNum = 1
  local itemData = self:getCurCraftItem(self.select_grid_index)
  self:updateMakeNum()
  self:updateCraftGrid()
  if not itemData then
    return
  end
  local itemId = itemData.resultID
  local craftingId = itemData.craftID
  local enough = itemData.minNum > 0 and 1 or 0
  local num = ClientBackpack:updateCraftContainer(craftingId, CRAFT_START_INDEX, enough, self.makeNum)
  if not t_UnlockCraftItemVersionTag[itemId] then
    self.view:refreshUnlockItem(itemId)
  end
end

function MiniUICraftMain:updateCraftGrid()
  local item = self:getCurCraftItem(self.select_grid_index)
  for index, grid in ipairs(self.view.materialGrids) do
    self.view:refreshSingleMaterialGrid(item, grid, index)
  end
  self:refreshResultGrid(item)
end

function MiniUICraftMain:refreshResultGrid(item)
  self.view:refreshResultGrid(self.select_grid_index, item)
end

function MiniUICraftMain:onLessClick(obj, context)
  self:setMakeNum(self.makeNum - 1)
end

function MiniUICraftMain:onMoreClick(obj, context)
  self:setMakeNum(self.makeNum + 1)
end

function MiniUICraftMain:onMaxClick(obj, context)
  if not self.select_grid_index then
    return
  end
  local item = self:getCurCraftItem(self.select_grid_index)
  local craftingId = item and item.craftID or 0
  local num = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
  self:setMakeNum(num)
end

function MiniUICraftMain:onInputTextExit()
  local num = tonumber(self.view.textNum:getText()) or 1
  self:setMakeNum(num)
end

function MiniUICraftMain:onMakeBtnClick(obj, context)
  if not self.select_grid_index then
    return
  end
  local item = self:getCurCraftItem(self.select_grid_index)
  if not item then
    return
  end
  local craftingId = item.craftID
  local itemId = item.resultID
  local crafDef = DefMgr:getCraftingDef(craftingId, false, false)
  if not crafDef then
    return
  end
  local isUnlock, _, strID = isItemUnlockByItemId(crafDef.ResultID, true)
  if not isUnlock then
    ShowGameTips(GetS(strID), 1)
    return
  end
  local canMake, lackItem = self:CheckEnoughItem(item)
  if not canMake then
    local text = GetS(61, lackItem)
    ShowGameTips(text, 2)
    GetMusicManager():PlaySound2D("sounds/ui/info/crafting_error.ogg", 1)
    return
  end
  local result_index = CRAFT_START_INDEX + CRAFT_GRID_MAX - 1
  local id = item.resultID
  if id == 0 then
    return
  end
  self.lastCraftingId = craftingId
  CurMainPlayer:craftItem(craftingId, self.makeNum)
  local item = ItemDefCsv:get(itemId)
  self.makeId = itemId
  local itemName = item.Name
  local itemNum = crafDef.ResultCount * self.makeNum
  local text = GetS(62, itemName, itemNum)
  ShowGameTips(text, 1)
  GetMusicManager():PlaySound2D("sounds/ui/info/crafting_success.ogg", 1)
  if IsKeyPropComposeItem and IsKeyPropComposeItem(itemId) then
    local param = {}
    local ret, standby1, standby2, standby3 = userTaskReportGetWorldParam2(nil, param)
    local tb = {}
    tb.standby1 = standby1
    tb.standby2 = standby2
    tb.standby3 = standby3
    tb.game_session_id = get_game_session_id()
    tb.cid = param.tureWorldId
    tb.ctype = param.ctype
    tb.extra_id_type = "prop"
    tb.extra_id = tostring(itemId)
    standReportEvent("1003", "SURVIVAL_MODE_INFO", "KeyPropCompose", "success", tb)
  end
end

function MiniUICraftMain:GetMakeBtn()
  return self.view.btnCompound
end

function MiniUICraftMain:updateMakeNum()
  self.view.textNum:setText(tostring(self.makeNum))
  self.view:refreshResultNum(self.makeNum, self:getCurCraftItem(self.select_grid_index))
end

function MiniUICraftMain:setMakeNum(num)
  if not self.select_grid_index then
    return
  end
  local item = self:getCurCraftItem(self.select_grid_index)
  local craftingId = item.craftID
  local canMakeNum = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
  if num > canMakeNum then
    num = canMakeNum
  end
  if num <= 0 then
    num = 1
  end
  self.makeNum = num
  self:updateMakeNum()
  self:updateCraftGrid()
end

function MiniUICraftMain:CheckEnoughItem(item)
  if item.minNum <= 0 then
    local list = item.materials
    for index, value in ipairs(list) do
      local bagCount = ClientBackpack:getItemCountInNormalPack(value.id)
      if bagCount < value.count then
        local item = ItemDefCsv:get(value.id)
        local name = item.Name
        return false, name
      end
    end
  end
  return true
end

function MiniUICraftMain:replaceMaterialGroupItem()
  if not self.select_grid_index then
    return
  end
  if not ClientBackpack then
    return
  end
  local item = self:getCurCraftItem(self.select_grid_index)
  if not item then
    print("replaceMaterialGroupItem item is nil")
    return
  end
  local craftingId = item.craftID
  for index, grid in ipairs(self.view.materialGrids) do
    local def = DefMgr:getCraftingDef(craftingId)
    if def.IsGroup then
      local gridIndex = CRAFT_START_INDEX + index - 1
      local itemid = ClientBackpack:getGridItem(gridIndex)
      local itemDef = ItemDefCsv:get(itemid)
      local n = self.replaceItemIndex[index]
      if itemDef then
        local groupNum = LuaCraftMgr and LuaCraftMgr:getSameGroupItemNum(itemDef.ItemGroup) or CraftHelper:GetSameGroupItemNum(itemDef.ItemGroup)
        local replaceItemID
        for i = n + 1, groupNum do
          local tempId = LuaCraftMgr and LuaCraftMgr:getSameGroupItemID(itemDef.ItemGroup, i - 1) or CraftHelper:GetSameGroupItemID(itemDef.ItemGroup, i - 1)
          if ClientBackpack:getItemCountInNormalPack(tempId) > 0 then
            n = i
            replaceItemID = tempId
            break
          end
        end
        if not replaceItemID then
          for i = 1, n do
            local tempId = LuaCraftMgr and LuaCraftMgr:getSameGroupItemID(itemDef.ItemGroup, i - 1) or CraftHelper:GetSameGroupItemID(itemDef.ItemGroup, i - 1)
            if ClientBackpack:getItemCountInNormalPack(tempId) > 0 then
              n = i
              replaceItemID = tempId
              break
            end
          end
        end
        if replaceItemID then
          local gridIndex = CRAFT_START_INDEX + index - 1
        end
      end
      self.replaceItemIndex[index] = n
    end
  end
end

function MiniUICraftMain:isVisible()
  local ComposeMain = GetInst("MiniUIManager"):GetUI("MiniUIComposeMain")
  if not ComposeMain or not ComposeMain.rootNode then
    return false
  end
  if not ComposeMain.rootNode:isVisible() then
    return false
  end
  if self.rootNode == ComposeMain:getCurrentShowPageNode() then
    return true
  end
  return false
end

function MiniUICraftMain:onRemove()
  self.view:onRemove()
end

function MiniUICraftMain:getGridIndexByItemId(itemId)
  return self.view:getGridIndexByItemId(itemId)
end
