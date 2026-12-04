local MiniUIRuneInlayMain = Class("MiniUIRuneInlayMain", ClassList.MiniUICommonNodeClass)

function MiniUIRuneInlayMain:init(param)
  self:UpdateInlayEquip()
end

function MiniUIRuneInlayMain:InitData()
  self.propsDataList = {}
  self.furnaceFuelList = {}
  self.itemList = {}
  self.InlayGridNum = 5
  self.curSelectFuelItem = nil
  self.lastSelectFueItem = nil
  self.curSelectGridIndex = nil
  self.curSelectPropsItem = nil
  self.lastSelectPropsItem = nil
  self.curSelectPropsGridIndex = nil
  self.lastSelectPropsGridIndex = nil
  self.InlaySound = 10984
end

function MiniUIRuneInlayMain:onLoad()
  self:InitData()
  if not self.rootNode then
    return
  end
  local name = self.rootNode:getName()
  local rightTitle = self.rootNode:getChildByPath("contentArea_right.title")
  rightTitle:setText(GetS(2091))
  local leftTitle1 = self.rootNode:getChildByPath("contentArea_left.title")
  leftTitle1:setText(GetS(3128))
  local leftTitle2 = self.rootNode:getChildByPath("contentArea_left2.title")
  leftTitle2:setText(GetS(2096))
  self.equipIcon = self.rootNode:getChild("n46")
  self.equipIcon:setVisible(false)
  self.drag_materials = self.rootNode:getChild("n50")
  self.propsList = self.rootNode:getChild("list_props")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.propsList, UIEventType_ClickItem, function(obj, context)
    self:onClickPropsItem(context)
  end)
  GetInst("MiniUIComponents"):setCallback(self.propsList, "GList.itemRenderer", function(comp, idx, obj)
    self:renderPropsListItem(comp, idx, obj)
  end)
  self.furnaceList = self.rootNode:getChild("list_materials_3")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.furnaceList, UIEventType_ClickItem, function(obj, context)
    self:onClickFurnaceItem(context)
  end)
  GetInst("MiniUIComponents"):setCallback(self.furnaceList, "GList.itemRenderer", function(comp, idx, obj)
    self:renderFurnaceListItem(comp, idx, obj)
  end)
  local index = 0
  for i = 1, self.InlayGridNum do
    index = RUNE_INLAY_CONTAINER_INDEX + i - 1
    local InlayItem = self.rootNode:getChild("runestone" .. i)
    local runstone = InlayItem:getChild("item_runestone")
    local icon = runstone:getChild("icon")
    local num = runstone:getChild("text")
    local bancontroller = runstone:getController("isBan")
    GetInst("MiniUIEventDispatcher"):addEventListener(InlayItem, UIEventType_Drop, function(obj, context)
      self:onDragDrop(obj, context)
    end)
    local desc = InlayItem:getChild("text_runestoneattr")
    InlayItem:setVisible(false)
    local table = {}
    table.InlayItem = InlayItem
    table.icon = icon
    table.num = num
    table.desc = desc
    table.bancontroller = bancontroller
    InlayItem:setCustomData(index)
    self.itemList[index] = table
  end
  self:RegistEvent()
end

function MiniUIRuneInlayMain:onRemove()
  self:UnRegistEvent()
end

function MiniUIRuneInlayMain:UnRegistEvent()
  GetInst("MiniUIEventDispatcher"):removeGameEventListener(self.rootNode, "GE_BACKPACK_CHANGE")
  UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self.backPackChangeCallback)
  GetInst("MiniUIEventDispatcher"):removeGameEventListener(self.rootNode, "GE_REPAIR_RESULT")
  GetInst("MiniUIComponents"):clearCallback(self.propsList, "GList.itemRenderer", nil)
  GetInst("MiniUIComponents"):clearCallback(self.furnaceList, "GList.itemRenderer", nil)
  UnsubscribeGameEvent(nil, GameEventType.RuneResult, self.runeResultCallback)
end

function MiniUIRuneInlayMain:RegistEvent()
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.rootNode, "GE_RUNE_RESULT", function(obj, eventName)
    self:RuneResult_Event()
  end)
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.rootNode, "GE_BACKPACK_CHANGE", function(obj, eventName)
    local ComposeMain = GetInst("MiniUIManager"):GetUI("MiniUIComposeMain")
    if not ComposeMain or not ComposeMain.rootNode then
      return
    end
    if not ComposeMain.rootNode:isVisible() then
      return
    end
    self:BackpackChange_Event()
  end)
  self.backPackChangeCallback = SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    local ComposeMain = GetInst("MiniUIManager"):GetUI("MiniUIComposeMain")
    if not ComposeMain or not ComposeMain.rootNode then
      return
    end
    if not ComposeMain.rootNode:isVisible() then
      return
    end
    self:BackpackChange_Event()
  end)
  self.runeResultCallback = SubscribeGameEvent(nil, GameEventType.RuneResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RuneResult, context)
    arg1 = GameEventType.RuneResult
    self:RuneResult_Event()
  end)
end

function MiniUIRuneInlayMain:RuneResult_Event()
  local eventData = GameEventQue:getCurEvent()
  local grid_index = eventData.body.runeresult.gridindex
  local type = eventData.body.runeresult.type
  print("eventDataeventData", grid_index, type)
  if type == 3 or type == 4 then
    self:UpdateInlayEquip()
    self:UpdateItemInfo(grid_index)
    GetInst("RuneManager"):PlaySoundEffect(self.InlaySound)
  end
end

function MiniUIRuneInlayMain:BackpackChange_Event()
  local ge = GameEventQue:getCurEvent()
  local grid_index = ge.body.backpack.grid_index
  print("grid_indexgrid_indexgrid_index", grid_index)
  if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1008 then
    self:UpdateInlayEquip()
    self:UpdateItemCanRune(grid_index)
    if self.curSelectGridIndex ~= grid_index or self.curSelectFuelItem then
    end
  end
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

function MiniUIRuneInlayMain:InitPropsList()
  local len = #self.propsDataList
  if len < 16 then
    len = 16
  elseif len % 4 ~= 0 then
    len = len + 4 - len % 4
  end
  self.propsList:setNumItems(len)
end

function MiniUIRuneInlayMain:renderPropsListItem(comp, idx, obj)
  local gird = self.propsDataList[idx + 1]
  local item = tolua.cast(obj, "miniui.GButton")
  local icon = tolua.cast(obj:getChild("loader_icon"), "miniui.GLoader")
  local effect = item:getChild("loader_effect")
  local num = item:getChild("text")
  local _ShowSelectController = item:getController("isSelect")
  local _ShowEffectController = item:getController("isEnchantment")
  local _ShowdurabilityController = item:getController("isDurability")
  _ShowSelectController:setSelectedIndex(0)
  _ShowEffectController:setSelectedIndex(0)
  _ShowdurabilityController:setSelectedIndex(1)
  obj:setTouchable(false)
  obj:setCustomData(gird)
  icon:setVisible(false)
  num:setText("")
  effect:setIcon("ui/mobile/effect/juese_gezi05.png")
  local itemid = -1
  if idx + 1 <= #self.propsDataList then
    local itemProgress = tolua.cast(obj:getChild("Progbar"), "miniui.GProgressBar")
    if self.curSelectPropsGridIndex == gird then
      _ShowSelectController:setSelectedIndex(1)
    end
    obj:setTouchable(true)
    GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_RollOver, function(obj, context)
      if obj then
        local o = context:getSender()
        if o then
          local item = tolua.cast(o, "miniui.GObject")
          local gird = obj:getCustomData()
          SetMTipsInfo(gird, "", false)
          getglobal("TipsBkgFrame"):Hide()
          UpdateMTipsPosForMiniUINode(obj)
        end
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_RollOut, function(obj, context)
      HideMTipsInfo()
    end)
    itemid = ClientBackpack:getGridItem(gird)
    if IsShowRuneOrEnchantGridEffect(gird, itemid) then
      _ShowEffectController:setSelectedIndex(1)
    end
    icon:setTexture(MiniuiGetItemIconTexture(itemid))
    icon:setVisible(true)
    local count = ClientBackpack:getGridNum(gird)
    if 1 < count then
      num:setText(count)
    end
    local maxdur = ClientBackpack:getGridMaxDuration(gird)
    if 0 < maxdur then
      local durVal = ClientBackpack:getGridDuration(gird) or 0
      itemProgress:setMax(maxdur)
      itemProgress:setValue(durVal)
    end
    itemProgress:setVisible(0 < maxdur)
  end
end

function MiniUIRuneInlayMain:onClickPropsItem(content)
  local item = tolua.cast(content:getData(), "miniui.GObject")
  local gird = item:getCustomData()
  local _ShowSelectController = tolua.cast(item, "miniui.GButton"):getController("isSelect")
  if not gird then
    return
  end
  _ShowSelectController:setSelectedIndex(1)
  if ClientBackpack:getGridItem(gird) > 0 and not GetClientInfo():isPC() then
    SetMTipsInfo(gird, "", false)
    getglobal("TipsBkgFrame"):Hide()
    UpdateMTipsPosForMiniUINode(item)
  else
    getglobal("MItemTipsFrame"):Hide()
  end
  self:ShowListItemInfo(item, gird)
end

function MiniUIRuneInlayMain:ShowListItemInfo(propsItem, grid_index)
  if self.curSelectPropsGridIndex ~= grid_index then
    self.lastSelectPropsItem = self.curSelectPropsItem
    self.curSelectPropsItem = propsItem
    self.curSelectPropsGridIndex = grid_index
    if self.lastSelectPropsItem then
      local _ShowSelectController = tolua.cast(self.lastSelectPropsItem, "miniui.GButton"):getController("isSelect")
      _ShowSelectController:setSelectedIndex(0)
    end
    self:UpdateItemInfo(grid_index)
    self:UpdateFurnaceFuel(true)
  end
end

function MiniUIRuneInlayMain:InitFurnaceFue()
  local len = #self.furnaceFuelList
  if len < 16 then
    len = 16
  elseif len % 4 ~= 0 then
    len = len + 4 - len % 4
  end
  self.furnaceList:setNumItems(len)
end

function MiniUIRuneInlayMain:renderFurnaceListItem(comp, idx, obj)
  local gird = self.furnaceFuelList[idx + 1]
  local item_material = tolua.cast(obj, "miniui.GButton"):getChild("item")
  local item = tolua.cast(item_material, "miniui.GButton")
  local icon = item:getChild("icon")
  local num = item:getChild("text")
  item:setCustomData(gird)
  icon:setDraggable(false)
  icon:setVisible(false)
  num:setText("")
  if idx + 1 <= #self.furnaceFuelList then
    icon:setDraggable(true)
    GetInst("MiniUIEventDispatcher"):addEventListener(icon, UIEventType_DragStart, function(obj, context)
      self:onDragDropFurnaceDragStart(obj, context)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_RollOver, function(obj, context)
      if obj then
        local o = context:getSender()
        if o then
          local item = tolua.cast(o, "miniui.GObject")
          local gird = obj:getCustomData()
          SetMTipsInfo(gird, "", false)
          getglobal("TipsBkgFrame"):Hide()
          UpdateMTipsPosForMiniUINode(obj)
        end
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_RollOut, function(obj, context)
      HideMTipsInfo()
    end)
    local itemid = ClientBackpack:getGridItem(gird)
    local itemDef = getitemdef(itemid)
    icon:setVisible(true)
    if itemDef == nil then
      icon:setIcon("items/unknown.png")
    else
      icon:setIcon("items/" .. itemDef.Icon .. ".png")
    end
    local count = ClientBackpack:getGridNum(gird)
    if 1 < count then
      num:setText(count)
    end
  end
end

function MiniUIRuneInlayMain:onClickFurnaceItem(content)
end

function MiniUIRuneInlayMain:UpdateItemInfo(grid_index)
  local itemid = ClientBackpack:getGridItem(grid_index)
  local itemDef = getitemdef(itemid)
  if not itemDef then
    return
  end
  self.equipIcon:setTexture(MiniuiGetItemIconTexture(itemid))
  self.equipIcon:setVisible(true)
  local stuffNum = getNumOfItemCanAddRune(itemDef.StuffType) or 0
  for k, v in pairs(self.itemList) do
    v.desc:setText("")
    v.num:setText("")
    v.icon:setIcon("")
    v.icon:setVisible(false)
    v.bancontroller:setSelectedIndex(1)
    if stuffNum > k - RUNE_INLAY_CONTAINER_INDEX then
      v.InlayItem:setVisible(true)
    else
      v.InlayItem:setVisible(false)
    end
  end
  self:UpdateItemCanRune(grid_index)
end

function MiniUIRuneInlayMain:UpdateItemCanRune(grid_index)
  local itemid = ClientBackpack:getGridItem(grid_index)
  if itemid == 0 then
    return
  end
  local itemDef = getitemdef(itemid)
  local stuffNum = getNumOfItemCanAddRune(itemDef.StuffType) or 0
  local runeNum = ClientBackpack:getRuneNum(grid_index) or 0
  local maxNum = math.min(stuffNum, runeNum + 1)
  print("maxNummaxNummaxNummaxNum", maxNum)
  for i = 1, maxNum do
    local index = RUNE_INLAY_CONTAINER_INDEX + i - 1
    local lt = self.itemList[index]
    local id = 0
    local gridRuneItemData
    if i <= runeNum then
      gridRuneItemData = ClientBackpack:getRuneItem(grid_index, i - 1)
      if gridRuneItemData then
        id = gridRuneItemData:getRuneItemId()
      end
    end
    local runeDesc = GetRuneDisplayName(grid_index)
    if 0 < id then
      lt.icon:setTexture(MiniuiGetItemIconTexture(id))
      lt.icon:setVisible(true)
      lt.desc:setText(runeDesc[i] or "")
      lt.desc:setVisible(true)
    end
    lt.bancontroller:setSelectedIndex(0)
  end
end

function MiniUIRuneInlayMain:onDragDropFurnaceDragStart(obj, context)
  context:preventDefault()
  local _input = context:getInput()
  if _input.getTouchId then
    self.curSelectFuelItem = obj:findParent()
    self.curSelectGridIndex = self.curSelectFuelItem:getCustomData()
    local icon = obj:getIcon()
    local touchId = _input:getTouchId()
    DragDropManager:getInstance():startDrag(icon, icon, touchId)
  end
end

function MiniUIRuneInlayMain:onDragDrop(obj, context)
  if not RuneSubSystem then
    return
  end
  local icon = context:getDataValue()
  local index = obj:getCustomData()
  if not index then
    return
  end
  local grid_index = self.curSelectPropsGridIndex
  local frontIndex = self.curSelectGridIndex
  local pickitem = ClientBackpack:getGridItem(frontIndex)
  if 0 < pickitem then
    index = index - RUNE_INLAY_CONTAINER_INDEX
    local runeNum = ClientBackpack:getRuneNum(grid_index) or 0
    if index <= runeNum then
      local ret = -1
      local type = RuneSubSystem:isThisRuneCanBeInlay(CurMainPlayer or nil, frontIndex, grid_index, index)
      if type == 0 then
        local function callback()
        end
        
        local toitem = 0
        local gridRuneItemData = ClientBackpack:getRuneItem(grid_index, index)
        if gridRuneItemData then
          toitem = gridRuneItemData:getRuneItemId()
        end
        if 0 < toitem then
          ret = RuneSubSystem:inlayReplaceLua(CurMainPlayer or nil, frontIndex, grid_index, index)
        else
          ret = RuneSubSystem:inlayAddLua(CurMainPlayer or nil, frontIndex, grid_index)
        end
        if ret ~= -1 then
        else
          callback()
        end
      elseif type == -7 then
        ShowGameTips(GetS(2090))
      elseif type == -9 then
        ShowGameTips(GetS(2085))
      end
    else
      ShowGameTips(GetS(2086))
    end
  end
end

function MiniUIRuneInlayMain:UpdateInlayEquip()
  if not RuneSubSystem then
    return
  end
  local t_furnaceStuff = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    if RuneSubSystem:isCanBeInlay(CurMainPlayer or nil, grid_index) then
      table.insert(t_furnaceStuff, grid_index)
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    if RuneSubSystem:isCanBeInlay(CurMainPlayer or nil, grid_index) then
      table.insert(t_furnaceStuff, grid_index)
    end
  end
  for i = 1, EQUIP_GRID_MAX do
    local grid_index = EQUIP_START_INDEX + i - 1
    if RuneSubSystem:isCanBeInlay(CurMainPlayer or nil, grid_index) then
      table.insert(t_furnaceStuff, grid_index)
    end
  end
  self:_sortInlayItem(t_furnaceStuff)
  self.propsDataList = t_furnaceStuff
  self:InitPropsList()
  self:UpdateFurnaceFuel()
end

function MiniUIRuneInlayMain:UpdateFurnaceFuel()
  if not RuneSubSystem then
    return
  end
  local t_furnaceFuel = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if isRuneStoneAuthed(itemId) then
      if self.curSelectPropsGridIndex then
        local type = RuneSubSystem:isThisRuneCanBeInlay(CurMainPlayer or nil, grid_index, self.curSelectPropsGridIndex)
        if type == 0 or type == -8 then
          table.insert(t_furnaceFuel, grid_index)
        end
      else
        table.insert(t_furnaceFuel, grid_index)
      end
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if isRuneStoneAuthed(itemId) then
      if self.curSelectPropsGridIndex then
        local type = RuneSubSystem:isThisRuneCanBeInlay(CurMainPlayer or nil, grid_index, self.curSelectPropsGridIndex)
        if type == 0 or type == -8 then
          table.insert(t_furnaceFuel, grid_index)
        end
      else
        table.insert(t_furnaceFuel, grid_index)
      end
    end
  end
  self:_sortRune(t_furnaceFuel)
  self.furnaceFuelList = t_furnaceFuel
  self:InitFurnaceFue()
end

function MiniUIRuneInlayMain:_sortInlayItem(list)
  table.sort(list, function(index1, index2)
    local itemId1 = ClientBackpack:getGridItem(index1)
    local itemId2 = ClientBackpack:getGridItem(index2)
    local itemDef1 = ItemDefCsv:get(itemId1)
    local itemDef2 = ItemDefCsv:get(itemId2)
    if itemDef1.StuffType ~= itemDef2.StuffType then
      return itemDef1.StuffType > itemDef2.StuffType
    end
    local c1 = ClientBackpack:getRuneNum(index1)
    local c2 = ClientBackpack:getRuneNum(index2)
    if c1 ~= c2 then
      return c1 > c2
    end
    return itemId1 > itemId2
  end)
end

function MiniUIRuneInlayMain:_sortRune(list)
  table.sort(list, function(index1, index2)
    local itemId1 = ClientBackpack:getGridItem(index1)
    local itemId2 = ClientBackpack:getGridItem(index2)
    local c1 = getRuneStoneCategory(itemId1)
    local c2 = getRuneStoneCategory(itemId2)
    if c1 ~= c2 then
      return c1 < c2
    end
    local l1 = getRuneStoneLevel(itemId1)
    local l2 = getRuneStoneLevel(itemId2)
    return l1 > l2
  end)
end
