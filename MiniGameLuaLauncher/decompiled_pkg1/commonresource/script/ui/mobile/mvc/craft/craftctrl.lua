local CraftCtrl = Class("CraftCtrl", ClassList.UIBaseCtrl)
t_UnlockCraftItemVersionTag = nil
local kvName = "craft_new_item"

function CraftCtrl:Create(param)
  return ClassList.CraftCtrl.new(param)
end

function CraftCtrl:Init(param)
  local m_CraftingTabBtnInfo = {
    {nameID = 3820},
    {nameID = 291},
    {nameID = 3013},
    {nameID = 292},
    {nameID = 293},
    {nameID = 263}
  }
  self.define.TabBtnInfo = m_CraftingTabBtnInfo
  self.define.Cur_Product_Type = 1
  self.define.product_base_indexes = {
    COMMON_PRODUCT_LIST_INDEX,
    EQUIP_PRODUCT_LIST_INDEX,
    BUILD_PRODUCT_LIST_INDEX,
    MACHINE_PRODUCT_LIST_INDEX,
    RECIPE_PRODUCT_LIST_INDEX
  }
  self.define.craftDescs = {
    [11000] = 2101,
    [11613] = 2102,
    [11614] = 2103,
    [11615] = 2104,
    [11616] = 2105,
    [794] = 2106,
    [795] = 2107
  }
end

function CraftCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  UITemplateBaseFuncMgr:registerFunc("CraftCloseBtn", function()
    self:CloseBtnClicked()
  end)
  self:AddGameEvent()
  getglobal("CraftTitleName"):SetText(GetS(41355))
end

function CraftCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    self:OnEvent()
  end)
end

function CraftCtrl:Refresh()
  print("\230\175\143\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  self.define.Cur_Product_Type = 1
  getglobal("CraftTypeBtnName"):SetText(GetS(self.define.TabBtnInfo[self.define.Cur_Product_Type].nameID))
  self:UpdateType()
  self:UpdateAllGrid()
  local replaceItemIndex = {}
  for index, grid in ipairs(self.view.materialGrids) do
    replaceItemIndex[index] = 1
  end
  self.reset = false
  if CurWorld and CurWorld:getOWID() == NewbieWorldId2 then
    for i = 11000, 11007 do
      local itemId = ClientBackpack:getGridItem(i)
      if itemId == 724 then
        LuaGameEventTb.event("RookieGuide", {
          param = {
            msgStr = "guide3",
            index = i - 11000
          }
        })
      end
    end
  end
  threadpool:work(function()
    while true do
      if self.reset then
        return
      end
      threadpool:wait(1.5)
      if not ClientBackpack then
        return
      end
      if normalProductSortId then
        for index, grid in ipairs(self.view.materialGrids) do
          local def = DefMgr:getCraftingDef(normalProductSortId)
          if def.IsGroup then
            local gridIndex = CRAFT_START_INDEX + index - 1
            local itemid = ClientBackpack:getGridItem(gridIndex)
            local itemDef = ItemDefCsv:get(itemid)
            local n = replaceItemIndex[index]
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
                UpdateCratingItemIconCount(grid.icon, grid.num, grid.durbar, gridIndex, grid.lack, grid.name, grid.desc, replaceItemID)
                self:UpdateCraftItemNameAndCraftDesc(gridIndex, grid.name, grid.craftDesc, replaceItemID)
                if isAbroadEvn() then
                  self:UpdateCraftItemDesc(gridIndex, grid.btn:GetName(), true, replaceItemID)
                end
              end
            end
            replaceItemIndex[index] = n
          end
        end
      end
    end
  end)
end

function CraftCtrl:Reset()
  self.reset = true
  normalProductSortId = 0
  ClientBackpack:updateCraftContainer(-1, CRAFT_START_INDEX, -1)
  local list = getglobal("CraftTypeList")
  local icon = getglobal("CraftTypeBtnDownIcon")
  if list:IsShown() then
    list:Hide()
    icon:Rotate180()
  end
  if t_UnlockCraftItemVersionTag then
    setkv(kvName, t_UnlockCraftItemVersionTag)
  end
  if IsUIFrameShown("MItemTipsFrame") then
    getglobal("MItemTipsFrame"):Hide()
  end
  ShowMainFrame()
end

function CraftCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close("CraftSelectMenu")
  GetInst("UIManager"):Close(self.define.uiName)
end

function CraftCtrl:UpdateAllGrid()
  ClientBackpack:updateCraftContainer(-1, CRAFT_START_INDEX, -1)
  self:RefreshMaterialGrid()
end

function CraftCtrl:UpdateType()
  self.model.base_index = COMMON_PRODUCT_LIST_INDEX
  local level = self.model:GetIncomingParam() and self.model:GetIncomingParam().level or 1
  local cnt = 0
  if self.define.Cur_Product_Type == 1 then
    self.model.base_index = COMMON_PRODUCT_LIST_INDEX
    cnt = ClientBackpack:updateProductContainer(self.model.base_index, level, true, 1)
  elseif self.define.Cur_Product_Type == 2 then
    self.model.base_index = COMMON_PRODUCT_LIST_INDEX
    cnt = ClientBackpack:updateProductContainer(self.model.base_index, level, false, 1)
  elseif self.define.Cur_Product_Type == 3 then
    self.model.base_index = EQUIP_PRODUCT_LIST_INDEX
    cnt = ClientBackpack:updateProductContainer(self.model.base_index, level, false, 1)
  elseif self.define.Cur_Product_Type == 4 then
    self.model.base_index = BUILD_PRODUCT_LIST_INDEX
    cnt = ClientBackpack:updateProductContainer(self.model.base_index, level, false, 1)
  elseif self.define.Cur_Product_Type == 5 then
    self.model.base_index = MACHINE_PRODUCT_LIST_INDEX
    cnt = ClientBackpack:updateProductContainer(self.model.base_index, level, false, 1)
  elseif self.define.Cur_Product_Type == 6 then
    self.model.base_index = RECIPE_PRODUCT_LIST_INDEX
    cnt = ClientBackpack:updateProductContainer(self.model.base_index, level, false, 1)
  end
  self.model:SetShowCnt(cnt)
  self.view:UpdateListview(cnt)
end

function CraftCtrl:UpdateCraftItemNameAndCraftDesc(grid_index, name, craftDesc, replaceItemID)
  local itemid = ClientBackpack:getGridItem(grid_index)
  if replaceItemID and ClientBackpack:getItemCountInNormalPack(replaceItemID) > 0 then
    itemid = replaceItemID
  end
  local itemDef = ItemDefCsv:get(itemid)
  if name then
    name:Hide()
  end
  if craftDesc then
    craftDesc:Hide()
  end
  if itemid == 0 or itemDef == nil then
    return
  end
  if name then
    name:Show()
    name:SetText(itemDef.Name)
  end
  if craftDesc then
    local def = DefMgr:getCraftingDef(itemid)
    if def and self.define.craftDescs[def.CraftingItemID] then
      craftDesc:Show()
      craftDesc:SetText(GetS(self.define.craftDescs[def.CraftingItemID]))
    end
  end
end

function CraftCtrl:RefreshMaterialGrid()
  print("---------------RefreshMaterialGrid --------------------")
  for index, grid in ipairs(self.view.materialGrids) do
    local gridIndex = CRAFT_START_INDEX + index - 1
    UpdateCratingItemIconCount(grid.icon, grid.num, grid.durbar, gridIndex, grid.lack, grid.name, grid.desc)
    self:UpdateCraftItemNameAndCraftDesc(gridIndex, grid.name, grid.craftDesc)
  end
  local grid_index = CRAFT_START_INDEX + CRAFT_GRID_MAX - 1
  local id = ClientBackpack:getGridItem(grid_index)
  UpdateCratingItemIconCount(self.view.makeResultGrid.icon, self.view.makeResultGrid.num, self.view.makeResultGrid.durbar, grid_index, self.view.makeResultGrid.lack, self.view.makeResultGrid.name, self.view.makeResultGrid.desc)
end

function CraftCtrl:HideCraftGridBoxTex()
  for index, grid in ipairs(self.view.craftGrids) do
    local boxTex = getglobal(grid:GetName() .. "BoxTexture")
    if boxTex then
      boxTex:Hide()
    end
  end
end

function CraftCtrl:OnMakeBtnClick()
  local crafDef = DefMgr:getCraftingDef(normalProductSortId, false, false)
  if not crafDef then
    return
  end
  local isUnlock, _, strID = isItemUnlockByItemId(crafDef.ResultID)
  print("CraftCtrl:OnMakeBtnClick() ", isUnlock, strID, crafDef.ResultID)
  if not isUnlock then
    ShowGameTips(GetS(strID), 1)
    return
  end
  local canMake, lackItem = self:CheckEnoughItem()
  if not canMake then
    local text = GetS(61, lackItem)
    ShowGameTips(text, 2)
    GetMusicManager():PlaySound2D("sounds/ui/info/crafting_error.ogg", 1)
    return
  end
  local result_index = CRAFT_START_INDEX + CRAFT_GRID_MAX - 1
  local id = ClientBackpack:getGridItem(result_index)
  if id == 0 then
    return
  end
  CurMainPlayer:craftItem(normalProductSortId, self:GetMakeNum())
  itemName = ClientBackpack:getGridItemName(result_index)
  local itemNum = crafDef.ResultCount * self:GetMakeNum()
  local text = GetS(62, itemName, itemNum)
  ShowGameTips(text, 1)
  local effect = getglobal("CraftingTableFrameCraftingFrameEffect")
  effect:SetUVAnimation(100, false)
  GetMusicManager():PlaySound2D("sounds/ui/info/crafting_success.ogg", 1)
  if CurWorld:getOWID() == NewbieWorldId and AccountManager:getCurNoviceGuideTask() == 15 and ClientBackpack:getGridItem(grid_index) == 11011 then
    AddGuideTaskCurNum(12, 1)
    HideGuideFingerFrame()
    AccountManager:setNoviceGuideState("makeWP", true)
    AccountManager:setCurNoviceGuideTask(16)
    ShowCurNoviceGuideTask()
  end
end

function CraftCtrl:OnEvent()
  local ge = GameEventQue:getCurEvent()
  local index = ge.body.backpack.grid_index
  if arg1 == "GE_BACKPACK_CHANGE" then
    if self.reset then
      return
    end
    self:UpdateType()
    self:UpdateCraftGrid()
  end
end

function CraftCtrl:OnCraftDropdownBtnClick()
  local y = 0
  local itemH = 50
  local name = this:GetName()
  local list = getglobal("CraftTypeList")
  local icon = getglobal("CraftTypeBtnDownIcon")
  if list:IsShown() then
    list:Hide()
    icon:Rotate180()
  else
    list:Show()
    icon:Rotate180()
    for i = 1, #self.define.TabBtnInfo do
      local itemBkg = getglobal("CraftTypeListItem" .. i .. "Bkg")
      local itemName = getglobal("CraftTypeListItem" .. i .. "Name")
      itemName:SetText(GetS(self.define.TabBtnInfo[i].nameID))
      if i == self.define.Cur_Product_Type then
        itemBkg:Show()
        itemName:SetTextColor(255, 255, 255)
      else
        itemBkg:Hide()
        if isAbroadEvn() then
          itemName:SetTextColor(37, 84, 85)
        else
          itemName:SetTextColor(185, 185, 185)
        end
      end
    end
  end
  for index = 1, #self.define.TabBtnInfo do
    local item = getglobal("CraftTypeListItem" .. index)
    item:SetPoint("top", "CraftTypeList", "top", 0, y)
    y = y + itemH
  end
end

function CraftCtrl:OnCraftTypeBtnClick()
  self:HideCraftGridBoxTex()
  local id = this:GetClientID()
  getglobal("CraftTypeBtnName"):SetText(GetS(self.define.TabBtnInfo[id].nameID))
  self.define.Cur_Product_Type = id
  for i = 1, #self.define.TabBtnInfo do
    local itemBkg = getglobal("CraftTypeListItem" .. i .. "Bkg")
    local itemName = getglobal("CraftTypeListItem" .. i .. "Name")
    if i == id then
      itemBkg:Show()
      itemName:SetTextColor(255, 255, 255)
    else
      itemBkg:Hide()
      itemName:SetTextColor(185, 185, 185)
    end
  end
  self:UpdateType()
  self:UpdateAllGrid()
  self:OnCraftDropdownBtnClick()
end

function CraftCtrl:CheckEnoughItem()
  for i = 1, 6 do
    local grid_index = CRAFT_START_INDEX + i - 1
    if ClientBackpack:getGridEnough(grid_index) == -1 then
      local name = ClientBackpack:getGridItemName(grid_index)
      return false, name
    end
  end
  return true
end

function CraftCtrl:OnDecreaseNum()
  if self.model.makeNum > 1 then
    self:SetMakeNum(self.model.makeNum - 1)
  end
end

function CraftCtrl:OnIncreaseNum()
  local craftingId = ClientBackpack:getGridSortId(self.model.selectCraftIndex)
  local num = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
  if num < self.model.makeNum + 1 then
    return
  end
  self:SetMakeNum(self.model.makeNum + 1)
end

function CraftCtrl:SetMakeNum(num)
  if not self.model.selectCraftIndex then
    return
  end
  local craftingId = ClientBackpack:getGridSortId(self.model.selectCraftIndex)
  local canMakeNum = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
  if num > canMakeNum then
    num = canMakeNum
  end
  if num <= 0 then
    num = 1
  end
  self.model.makeNum = num
  self.view.makeResultNum:SetText(tostring(self.model.makeNum))
  self:UpdateCraftGrid()
  self.view:UpdateEditNum(self.model.makeNum)
end

function CraftCtrl:GetMakeNum()
  return self.model.makeNum
end

function CraftCtrl:SetSelectCraftID(id)
  self.model.selectCraftIndex = id
  local num = 1
  self.model.makeNum = num
  self.view:UpdateEditNum(self.model.makeNum)
end

function CraftCtrl:UpdateCraftGrid()
  if not self.model.selectCraftIndex then
    ClientBackpack:updateCraftContainer(0, CRAFT_START_INDEX, -1)
  else
    local craftingId = ClientBackpack:getGridSortId(self.model.selectCraftIndex)
    if normalProductSortId and craftingId == normalProductSortId then
      local num = ClientBackpack:updateCraftContainer(craftingId, CRAFT_START_INDEX, -1, self.model.makeNum)
    else
      ClientBackpack:updateCraftContainer(0, CRAFT_START_INDEX, -1)
    end
  end
  self:RefreshMaterialGrid()
end

function CraftCtrl:Edit_OnFocusLost()
  local nowNum = self.view:GetEditNum()
  self:SetMakeNum(nowNum)
end

function CraftCtrl:OnSetMaxNumClick()
  if not self.model.selectCraftIndex then
    return
  end
  local craftingId = ClientBackpack:getGridSortId(self.model.selectCraftIndex)
  local num = CraftHelper:GetPlayerCanCraftNum(CurMainPlayer, craftingId)
  if num <= 0 then
    num = 1
  end
  self:SetMakeNum(num)
end

function CraftCtrl:CraftNormalProductBox_tableCellAtIndex(tableView, index)
  local level = self.model:GetIncomingParam() and self.model:GetIncomingParam().level or 1
  if self.define.Cur_Product_Type == 1 then
    self.model.base_index = COMMON_PRODUCT_LIST_INDEX
  elseif self.define.Cur_Product_Type == 2 then
    self.model.base_index = COMMON_PRODUCT_LIST_INDEX
  elseif self.define.Cur_Product_Type == 3 then
    self.model.base_index = EQUIP_PRODUCT_LIST_INDEX
  elseif self.define.Cur_Product_Type == 4 then
    self.model.base_index = BUILD_PRODUCT_LIST_INDEX
  elseif self.define.Cur_Product_Type == 5 then
    self.model.base_index = MACHINE_PRODUCT_LIST_INDEX
  elseif self.define.Cur_Product_Type == 6 then
    self.model.base_index = RECIPE_PRODUCT_LIST_INDEX
  end
  local selectIndex = -1
  if self.model.selectCraftIndex then
    selectIndex = self.model.selectCraftIndex - self.model.base_index
  end
  return self.view:UpdateListview_UI(index, self.model.base_index, selectIndex)
end

function CraftCtrl:OnProductItemClick(clientId)
  local name = this:GetName()
  local clientID = clientId or this:GetClientID()
  SetOnclikItemBoxTexture(this:GetName())
  self:SetMakeNum(1)
  local grid_index = clientID + self.model.base_index
  local itemId = ClientBackpack:getGridItem(grid_index)
  local craftingId = ClientBackpack:getGridSortId(grid_index)
  local enough = ClientBackpack:getGridEnough(grid_index)
  normalProductSortId = craftingId
  selectNormalProductId = itemId
  local makeNum = 1
  self:SetSelectCraftID(grid_index)
  makeNum = self:GetMakeNum()
  local num = ClientBackpack:updateCraftContainer(craftingId, CRAFT_START_INDEX, enough, makeNum)
  self:RefreshMaterialGrid()
  if ClientBackpack:getGridItem(grid_index) > 0 and not GetClientInfo():isPC() then
    SetMTipsInfo(grid_index, this:GetName(), false)
  else
    getglobal("MItemTipsFrame"):Hide()
  end
  if not t_UnlockCraftItemVersionTag then
    t_UnlockCraftItemVersionTag = getkv(kvName) or {}
  end
  t_UnlockCraftItemVersionTag[itemId] = 1
  local redTag = self.view:GetChild("RedTag", this)
  if redTag then
    redTag:Hide()
  end
end

function CraftCtrl:GetBaseIndex()
  return self.model.base_index
end

function CraftCtrl:RefreshCraftGrid()
  local cnt = self.model:GetShowCnt()
  for index = 1, cnt do
    local cell = self.view.listview:cellAtIndex(index)
    if cell then
      self.view:UpdateListviewPartCellInfo(index + self.model.base_index, cell)
    end
  end
end

function CraftCtrl:CraftNormalProductBox_numberOfCellsInTableView(tableView)
  return self.model:GetShowCnt()
end

function CraftCtrl:CraftNormalProductBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, 4)
  return 12 + colidx * 80, 9, 83, 80
end

function CraftCtrl:CraftNormalProductBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function CraftNormalProductBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("Craft"):CraftNormalProductBox_tableCellAtIndex(tableView, index)
end

function CraftNormalProductBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("Craft"):CraftNormalProductBox_numberOfCellsInTableView(tableView)
end

function CraftNormalProductBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("Craft"):CraftNormalProductBox_tableCellSizeForIndex(tableView, index)
end

function CraftNormalProductBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("Craft"):CraftNormalProductBox_tableCellWillRecycle(tableView, cell)
end

function CraftCtrl:UpdateCraftItemDesc(grid_index, btnName, isLong, itemId)
  if not IsUIFrameShown("MItemTipsFrame") then
    return
  end
  local curbtnName = getglobal("MItemTipsFrame"):GetClientString()
  if curbtnName == btnName then
    SetMTipsInfo(-1, btnName, isLong, itemId)
  end
end
