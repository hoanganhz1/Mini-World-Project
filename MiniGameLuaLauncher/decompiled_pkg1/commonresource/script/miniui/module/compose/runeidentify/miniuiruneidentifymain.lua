local MiniUIRuneIdentifyMain = Class("MiniUIRuneIdentifyMain", ClassList.MiniUICommonNodeClass)

function MiniUIRuneIdentifyMain:init(param)
  self:UpdateAllGrid()
end

function MiniUIRuneIdentifyMain:initCtrl()
  self.runeDescNum = 0
  self.LdentifySound = 10984
  self.listview = tolua.cast(self.rootNode:getChild("list_materials_3"), "miniui.GList")
  self.item_runestone = tolua.cast(self.rootNode:getChild("item_runestone"), "miniui.GButton")
  self.list04 = self.rootNode:getChild("contentArea_attri"):getChild("list04")
  local lefttitle = tolua.cast(self.rootNode:getChild("contentArea_left"):getChild("title"), "miniui.GLabel")
  local righttitle = tolua.cast(self.rootNode:getChild("contentArea_right"):getChild("title"), "miniui.GLabel")
  lefttitle:setText(GetS(2096))
  righttitle:setText(GetS(2115))
  self.rootNode:getChild("btn_main"):setTitle(GetS(2117))
  self.rootNode:getChildByPath("contentArea_attri.text03"):setText(GetS(203))
end

function MiniUIRuneIdentifyMain:onLoad()
  if not self.rootNode then
    return
  end
  self:initCtrl()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.listview, UIEventType_ClickItem, function(obj, context)
    local item = tolua.cast(context:getData(), "miniui.GComponent")
    local itemname = item:getName()
    local grid_index = tonumber(itemname) - 1
    if ClientBackpack:getGridItem(grid_index) > 0 and not GetClientInfo():isPC() then
      SetMTipsInfo(grid_index, "", false)
      UpdateMTipsPosForMiniUINode(obj)
    else
      HideMTipsInfo()
    end
    self:RuneListInfoItemOnClick(grid_index)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.item_runestone, UIEventType_Click, function(obj, context)
    local itemname = self.item_runestone:getName()
    local grid_index = tonumber(itemname) - 1
    local itemid = ClientBackpack:getGridItem(grid_index)
    local def = ItemDefCsv:get(itemid)
    if def then
      local fromIndex = grid_index
      local toIndex = self:FindEmptyGridIndexToLeft(itemid, ClientBackpack:getShortcutStartIndex(), BACKPACK_START_INDEX)
      if toIndex ~= -1 then
        self.list04:setNumItems(0)
        self:ShowListview(true)
        CurMainPlayer:moveItem(fromIndex, toIndex, 1)
      else
        ShowGameTips(GetS(2119))
        return toIndex
      end
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.item_runestone, UIEventType_RollOver, function(obj, context)
    local itemname = obj:getName()
    local grid_index = tonumber(itemname) - 1
    SetMTipsInfo(grid_index, "", false)
    UpdateMTipsPosForMiniUINode(obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.item_runestone, UIEventType_RollOut, function(obj, context)
    HideMTipsInfo()
  end)
  GetInst("MiniUIComponents"):setCallback(self.listview, "GList.itemRenderer", function(comp, idx, obj)
    self:renderListItem(idx, obj)
  end)
  
  local function backpackChange()
    local ComposeMain = GetInst("MiniUIManager"):GetUI("MiniUIComposeMain")
    if not ComposeMain or not ComposeMain.rootNode then
      return
    end
    if not ComposeMain.rootNode:isVisible() then
      return
    end
    local eventData = GameEventQue:getCurEvent()
    local eventName = arg1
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
    end
  end
  
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.rootNode, "GE_BACKPACK_CHANGE", function(obj, eventName)
    print("-------------------------- miniui gameEvent .. " .. obj:getName() .. eventName)
    backpackChange()
  end)
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    backpackChange()
  end)
  
  local function runeResult()
    local eventData = GameEventQue:getCurEvent()
    local eventName = arg1
    local index = eventData.body.runeresult.gridindex
    local type = eventData.body.runeresult.type
    print("typetypetypetype", type)
    if type == 1 or type == 2 then
      self:UpdateAllGrid()
      self:ShowListview(false)
      GetInst("RuneManager"):PlaySoundEffect(self.LdentifySound)
    end
  end
  
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.rootNode, "GE_RUNE_RESULT", function(obj, eventName)
    print("-------------------------- miniui gameEvent .. " .. obj:getName() .. eventName)
    runeResult()
  end)
  SubscribeGameEvent(nil, GameEventType.RuneResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RuneResult, context)
    arg1 = GameEventType.RuneResult
    runeResult()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode:getChild("btn_main"), UIEventType_Click, function(obj, context)
    self:OnMakeBtnClick()
  end)
end

function MiniUIRuneIdentifyMain:onShow()
end

function MiniUIRuneIdentifyMain:onHide()
  if not self.rootNode then
    return
  end
end

function MiniUIRuneIdentifyMain:onRemove()
  self:MoveRuneToBackPack()
  self.runeGrids = {}
  self.runeDescNum = 0
end

function MiniUIRuneIdentifyMain:OnMakeBtnClick()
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

function MiniUIRuneIdentifyMain:GetAuthenticateIndex()
  local t_furnaceStuff = self:GetRuneAuthenticate()
  local index = -1
  if 0 < #t_furnaceStuff then
    index = t_furnaceStuff[1]
  end
  return index
end

function MiniUIRuneIdentifyMain:GetRuneAuthenticate()
  local t_furnaceStuff = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if isRuneAuthenticate(itemId) then
      table.insert(t_furnaceStuff, grid_index)
    end
  end
  local maxCount = ClientBackpack:getShortcutGridCount()
  for i = 1, maxCount do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if isRuneAuthenticate(itemId) then
      table.insert(t_furnaceStuff, grid_index)
    end
  end
  return t_furnaceStuff
end

function MiniUIRuneIdentifyMain:_CheckRuneMergeOrAuthValid(gridIndex1, gridIndex2)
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

function MiniUIRuneIdentifyMain:MoveRuneToBackPack()
  for i = 1, 1 do
    local grid_index = RUNE_AUTH_CONTAINER_INDEX + i - 1
    local itemid = ClientBackpack:getGridItem(grid_index)
    if 0 < itemid then
      BackPackAddItem(grid_index, 1, 1)
    end
  end
end

function MiniUIRuneIdentifyMain:renderListItem(index, obj)
  index = index or arg1
  obj = obj or tolua.cast(arg2, "miniui.GComponent")
  local itemname = obj:getName()
  local id = tonumber(itemname) - 1
  local itemid = ClientBackpack:getGridItem(id)
  local loader_icon = tolua.cast(obj:getChild("icon"), "miniui.GLoader")
  local text = tolua.cast(obj:getChild("text"), "miniui.GLabel")
  local itemDef = getitemdef(itemid)
  if itemDef == nil then
    loader_icon:setIcon("items/unknown.png")
  else
    loader_icon:setTexture(MiniuiGetItemIconTexture(itemid))
  end
  local count = ClientBackpack:getGridNum(id)
  if 1 < count then
    text:setText(count)
  else
    text:setText("")
  end
end

function MiniUIRuneIdentifyMain:UpdateAllGrid()
  self:UpdateFurnaceLeftFrame()
  self:RefreshMaterialGrid()
  self:UpdateStuffFiltrate()
end

local function getitemdef(Id)
  if not Id or Id <= 0 then
    return nil
  end
  local def = ModEditorMgr:getBlockItemDefById(Id)
  if def == nil then
    def = ModEditorMgr:getItemDefById(Id)
  end
  if def == nil then
    def = ItemDefCsv:get(Id)
  end
  return def
end

function MiniUIRuneIdentifyMain:UpdateFurnaceLeftFrame(refresh)
  local t_furnaceStuff = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if isRuneStoneUnAuth(itemId) then
      table.insert(t_furnaceStuff, grid_index)
    end
  end
  local maxCount = ClientBackpack:getShortcutGridCount()
  for i = 1, maxCount do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if isRuneStoneUnAuth(itemId) then
      table.insert(t_furnaceStuff, grid_index)
    end
  end
  GetInst("RuneManager"):SortRune(t_furnaceStuff)
  self.runeGrids = {}
  self.listview:setNumItems(0)
  for i = 1, #t_furnaceStuff do
    local itemid = ClientBackpack:getGridItem(t_furnaceStuff[i])
    local listviewitem = tolua.cast(self.listview:addItemFromPool(), "miniui.GButton")
    local grid_index = t_furnaceStuff[i]
    listviewitem:setName(grid_index + 1)
    local component = listviewitem
    local loader_icon = tolua.cast(component:getChild("icon"), "miniui.GLoader")
    local text = tolua.cast(component:getChild("text"), "miniui.GLabel")
    local mask = tolua.cast(component:getChild("mask"), "miniui.GImage")
    local itemDef = getitemdef(itemid)
    if itemDef == nil then
      loader_icon:setIcon("items/unknown.png")
    else
      loader_icon:setTexture(MiniuiGetItemIconTexture(itemid))
    end
    local count = ClientBackpack:getGridNum(t_furnaceStuff[i])
    if 1 < count then
      text:setText(count)
    else
      text:setText("")
    end
    local grid = {}
    grid.icon = loader_icon
    grid.name = grid_index + 1
    grid.mask = mask
    table.insert(self.runeGrids, grid)
    GetInst("MiniUIEventDispatcher"):addEventListener(listviewitem, UIEventType_RollOver, function(obj, context)
      local itemname = obj:getName()
      local grid_index = tonumber(itemname) - 1
      SetMTipsInfo(grid_index, "", false)
      UpdateMTipsPosForMiniUINode(obj)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(listviewitem, UIEventType_RollOut, function(obj, context)
      HideMTipsInfo()
    end)
  end
end

function MiniUIRuneIdentifyMain:RefreshMaterialGrid()
  if not RuneSubSystem then
    return
  end
  local gridIndex = RUNE_AUTH_CONTAINER_INDEX
  local itemid = ClientBackpack:getGridItem(gridIndex)
  local itemDef = ItemDefCsv:get(itemid)
  local name = tolua.cast(self.rootNode:getChild("text_runestonename"), "miniui.GLabel")
  local desc = tolua.cast(self.rootNode:getChild("text_runestoneattr"), "miniui.GLabel")
  self.item_runestone:setName(gridIndex + 1)
  local loader_icon = tolua.cast(self.item_runestone:getChild("loader_icon"), "miniui.GLoader")
  local text = tolua.cast(self.item_runestone:getChild("text"), "miniui.GLabel")
  local img_ban = tolua.cast(self.item_runestone:getChild("img_ban"), "miniui.GImage")
  local mask = tolua.cast(self.item_runestone:getChild("mask"), "miniui.GImage")
  local list04 = tolua.cast(self.rootNode:getChild("contentArea_attri"):getChild("list04"), "miniui.GList")
  if itemDef and itemid ~= 0 then
    local runeDesc = GetRuneDisplayName(gridIndex)
    if 0 < #runeDesc then
      desc:setText(runeDesc[1] or "")
    end
    name:setText(itemDef.Name)
    loader_icon:setVisible(true)
    loader_icon:setTexture(MiniuiGetItemIconTexture(itemid))
    local count = ClientBackpack:getGridNum(itemid)
    if 1 < count then
      text:setText(count)
    else
      text:setText("")
    end
    local num = self:GetRuneAuthenticateNum()
    self:UpdateNum(num)
    local des = RuneSubSystem:getCurRuneDescByIndex(0)
  else
    name:setText("")
    desc:setText("")
    loader_icon:setVisible(false)
    img_ban:setVisible(false)
    mask:setVisible(false)
    text:setText("")
    self:UpdateNum(0)
  end
end

function MiniUIRuneIdentifyMain:UpdateStuffFiltrate()
  local tempGrids = {}
  for i = 1, self.listview:getNumItems() do
    local listviewitem = self.listview:getChildAt(i - 1)
    local itemname = listviewitem:getName()
    local id = tonumber(itemname) - 1
    if 0 <= id then
      local type = self:_CheckItemCanPutInRuneMerge(id)
      if type == 0 then
        table.insert(tempGrids, {grid_index = id})
      end
    end
  end
  self:UpdateRuneInfo(tempGrids)
end

function MiniUIRuneIdentifyMain:ShowListview(b)
  self.list04:setVisible(b)
end

function MiniUIRuneIdentifyMain:UpdateNum(num)
  local text_btntop = tolua.cast(self.rootNode:getChild("text_btntop"), "miniui.GLabel")
  if text_btntop then
    text_btntop:setText(GetS(2118) .. ":" .. num)
  end
end

function MiniUIRuneIdentifyMain:GetRuneAuthenticateNum()
  local t_furnaceStuff = self:GetRuneAuthenticate()
  local num = 0
  for k, v in pairs(t_furnaceStuff) do
    num = num + ClientBackpack:getGridNum(v)
  end
  return num
end

function MiniUIRuneIdentifyMain:_CheckItemCanPutInRuneMerge(gridIndex)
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

function MiniUIRuneIdentifyMain:UpdateRuneInfo(data)
  for index, grid in ipairs(self.runeGrids) do
    local gridIndex = grid.name - 1
    if 0 <= gridIndex then
      grid.mask:setVisible(true)
    end
    if 0 < #data then
      for _, v in pairs(data) do
        if v.grid_index == gridIndex then
          grid.mask:setVisible(false)
          break
        end
      end
    end
  end
end

function MiniUIRuneIdentifyMain:FindEmptyGridIndexToRight(startIndex, endIndex)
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

function MiniUIRuneIdentifyMain:RuneListInfoItemOnClick(fromgrid)
  self.runeDescNum = 0
  local togird = self:FindEmptyGridIndexToRight(1, 1)
  print("RuneListInfoItemOnClick", togird)
  if togird == -1 then
    return
  end
  self:ShowListview(false)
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

function MiniUIRuneIdentifyMain:FindEmptyGridIndexToLeft(id, startIndex1, startIndex2)
  local toIndex = -1
  local temps = {}
  local maxCount = ClientBackpack:getShortcutGridCount()
  for i = 1, maxCount do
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

local function _UpdateRuneAndEnchant(tipsGridIndex)
  local runeDesces = GetRuneDisplayName(tipsGridIndex)
  local num = #runeDesces
  print("grid runenum:", num, tipsGridIndex)
  if num == 0 then
    if ClientCurGame:isInGame() and not CurWorld:isGodMode() and tipsGridIndex ~= -1 then
      num = ClientBackpack:getGridEnchantNum(tipsGridIndex)
    end
    for i = 0, num - 1 do
      local id = ClientBackpack:getGridEnchantId(tipsGridIndex, i)
      local enchantDef = DefMgr:getEnchantDef(id)
      if enchantDef then
        table.insert(runeDesces, enchantDef.Name .. enchantDef.EnchantLevel)
      end
    end
  end
  num = #runeDesces
  for i = 1, 5 do
    local enchant = getglobal("MItemTipsFrameEnchant" .. i)
    if i <= num then
      enchant:Show()
      print("show index:", i, " content:", runeDesces[i])
      enchant:SetText(runeDesces[i])
    else
      enchant:Hide()
      enchant:SetText("")
    end
  end
  return num
end

function MiniUIRuneIdentifyMain:ShowMItemTipsFrame(obj)
  local itemname = obj:getName()
  local grid_index = tonumber(itemname) - 1
  local itemid = ClientBackpack:getGridItem(grid_index)
  if itemid == 0 or not getitemdef(itemid) then
    return
  end
  self:UpdateMItemTipsFrameInfoEx(itemid, grid_index)
end

function MiniUIRuneIdentifyMain:HideMItemTipsFrame()
  getglobal("MItemTipsFrame"):Hide()
end

function MiniUIRuneIdentifyMain:UpdateMItemTipsFrameInfoEx(itemid, grid_index)
  local MItemTipsFrame = getglobal("MItemTipsFrame")
  local itemDef = ItemDefCsv:get(itemid)
  local itemName = itemDef.Name
  local itemDesc = itemDef.Desc
  MItemTipsFrame:Show()
  local richTextQuality = getglobal("MItemTipsFrameQuality")
  richTextQuality:Hide()
  getglobal("MItemTipsFrameName"):SetText(itemName)
  local frameH = 118
  local frameW = 797
  local enchantH = 28
  local num = _UpdateRuneAndEnchant(grid_index)
  frameH = frameH + num * enchantH
  local MItemTipsFrameDesc = getglobal("MItemTipsFrameDesc")
  local descLines = 1
  local textH = 28
  local lineOffsetY = 0
  local itemGetWay = itemDef.GetWay
  MItemTipsFrameDesc:SetText(itemDesc .. "\n" .. itemGetWay, 224, 220, 202)
  descLines = MItemTipsFrameDesc:GetTextLines()
  if 10 < descLines then
    descLines = 10
  end
  MItemTipsFrameDesc:SetHeight(textH * descLines + 1)
  MItemTipsFrameDesc:SetPoint("topleft", "MItemTipsFrame", "topleft", 30, frameH)
  frameH = frameH + descLines * textH
  if frameH < 185 then
    frameH = 185
  end
  lineOffsetY = frameH + 2
  if lineOffsetY < 140 then
    lineOffsetY = 140
  end
  local gird_userdatastr = ""
  SetItemIcon(getglobal("MItemTipsFrameIcon"), itemid, gird_userdatastr)
  local packType = getglobal("MItemTipsFramePackType")
  local packDesc = getglobal("MItemTipsFramePackDesc")
  local packTitle = getglobal("MItemTipsFramePackTitle")
  local packNeed = getglobal("MItemTipsFramePackNeed1")
  packType:Hide()
  packDesc:Hide()
  packTitle:Hide()
  packNeed:Hide()
  local MItemTipsFrameGetTitle = getglobal("MItemTipsFrameGetTitle")
  local MItemTipsFrameGetDesc = getglobal("MItemTipsFrameGetDesc")
  for i = 1, 9 do
    local needBtn = getglobal("MItemTipsFrameCraftingNeed" .. i)
    needBtn:Hide()
  end
  MItemTipsFrameGetTitle:Hide()
  MItemTipsFrameGetDesc:Hide()
  getglobal("MItemTipsFrameCloseBtn"):Hide()
  local typeDesc = getglobal("MItemTipsFrameTypeDesc")
  typeDesc:SetText(itemDef.TypeDesc)
  getglobal("MItemTipsFrameModName"):Hide()
  typeDesc:SetPoint("topleft", "MItemTipsFrameName", "bottomleft", 0, 19)
  local MItemTipsFrameBanBtn = getglobal("MItemTipsFrameBanBtn")
  MItemTipsFrameBanBtn:Hide()
  local MItemTipsFrameUnlockDesc = getglobal("MItemTipsFrameUnlockDesc")
  local MItemTipsFrameUnLockBtn = getglobal("MItemTipsFrameUnLockBtn")
  local MItemTipsFrameUnlockTitle = getglobal("MItemTipsFrameUnlockTitle")
  local MItemTipsFrameUnlockNeed1 = getglobal("MItemTipsFrameUnlockNeed1")
  MItemTipsFrameUnLockBtn:Hide()
  MItemTipsFrameUnlockTitle:Hide()
  MItemTipsFrameUnlockDesc:Hide()
  for i = 1, Max_Recycle_Get do
    local need = getglobal("MItemTipsFrameUnlockNeed" .. i)
    need:Hide()
  end
  local MItemTipsFramePlaceBtn = getglobal("MItemTipsFramePlaceBtn")
  MItemTipsFramePlaceBtn:Hide()
  getglobal("MItemTipsFrameAltTitle"):Hide()
  MItemTipsFrame:SetHeight(frameH)
  local bodyBkg = getglobal("MItemTipsFrameBodyBkg")
  bodyBkg:SetHeight(frameH - 118)
  getglobal("PhysicsPartTipsFrame"):Hide()
end

function MiniUIRuneIdentifyMain:InitBoxItem()
  self.list04:setNumItems(0)
  self:ShowListview(true)
  if not RuneSubSystem then
    return
  end
  for i = 1, self.runeDescNum do
    local text04 = tolua.cast(self.list04:addItemFromPool(), "miniui.GComponent")
    local title = tolua.cast(text04:getChild("title"), "miniui.GLabel")
    local des = RuneSubSystem:getCurRuneDescByIndex(i - 1)
    if des and title then
      title:setText(des or "")
    end
  end
end
