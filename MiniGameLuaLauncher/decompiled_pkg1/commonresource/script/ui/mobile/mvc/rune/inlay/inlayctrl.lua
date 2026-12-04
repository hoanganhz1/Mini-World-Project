local InlayCtrl = Class("InlayCtrl", ClassList.UIBaseCtrl)
F12_RELOAD("Inlay")

function InlayCtrl:Create(param)
  return ClassList.InlayCtrl.new(param)
end

function InlayCtrl:Init(param)
  self.define.InlayGridNum = 5
  self.define.MaterialGridNum = 28
  self.is_open = false
  self.define.VIEW_RADIUS = 3000
  self.curSelectFuelItem = nil
  self.curSelectGridIndex = nil
  self.curSelectStuffItem = nil
  self.curSelectStuffGridIndex = nil
  self.define.InlaySound = 10984
end

function InlayCtrl:Start()
  UITemplateBaseFuncMgr:registerFunc("InlayCloseBtn", function()
    self:CloseBtnClicked()
  end)
  self.view:Init()
  self:AddgameEvent()
end

function InlayCtrl:AddgameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.RuneResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RuneResult, context)
    arg1 = GameEventType.RuneResult
    self:HandleEvent()
  end)
end

function InlayCtrl:Refresh()
  self.is_open = true
  self:setCurSelectFuelItem(nil)
  self.curSelectGridIndex = nil
  self.curSelectStuffItem = nil
  self.curSelectStuffGridIndex = nil
  self.view:Refresh()
  self:UpdateInlayLeftFrame(true)
end

function InlayCtrl:Reset()
  self.is_open = false
  self:MoveFuelAddBack()
end

function InlayCtrl:_sortRune(list)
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

function InlayCtrl:_sortInlayItem(list)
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

function InlayCtrl:CloseBtnClicked()
  self:MoveFuelAddBack()
  GetInst("UIManager"):Close("CraftSelectMenu")
  GetInst("UIManager"):Close(self.define.uiName)
end

function InlayCtrl:HandleEvent()
  if self.is_open == false then
    return
  end
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == "GE_RUNE_RESULT" then
    local grid_index = eventData.body.runeresult.gridindex
    local type = eventData.body.runeresult.type
    print("eventDataeventData", grid_index, type)
    if type == 3 or type == 4 then
      self:UpdateInlayLeftFrame(true)
      self.view:UpdateItemInfo(grid_index)
      GetInst("RuneManager"):PlaySoundEffect(self.define.InlaySound)
    end
  end
  if eventName == "GE_BACKPACK_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local grid_index = ge.body.backpack.grid_index
    print("grid_indexgrid_indexgrid_index", grid_index)
    if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1008 then
      self:UpdateInlayLeftFrame()
      self.view:UpdateItemCanRune(grid_index)
      if self.curSelectGridIndex == grid_index and self.curSelectFuelItem then
        local ft = self.curSelectFuelItem
        UpdateGridContent(ft.fuelItemIcon, ft.fuelItemNum, ft.fuelItemDurbkg, ft.fuelItemDurbar, grid_index)
      end
    end
  end
end

function InlayCtrl:UpdateFurnaceItemFrame(grid_index)
  local item = self.view:GetFurnaceItemList()[grid_index]
  if item then
    UpdateGridContent(item.icon, item.num, item.durbkg, item.durbar, grid_index)
  end
end

function InlayCtrl:RotateBtnMouseDown()
  local modelViewData = self.model:GetModelViewData() or {}
  local viewUI = self.view:GetModelView()
  modelViewData.yawAngle = viewUI:getCameraYaw()
  modelViewData.pitchAngle = viewUI:getCameraPitch()
  modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ = viewUI:getCameraPosition(modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ)
  modelViewData.rotateDir = ""
  self.model:SetModelViewData(modelViewData)
end

function InlayCtrl:RotateBtnMouseMove()
  local viewUI = self.view:GetModelView()
  if not viewUI then
    return
  end
  if arg5 == 0 then
    local viewData = self.model:GetModelViewData()
    if viewData.rotateDir == "" and math.abs(arg4 - arg2) < math.abs(arg3 - arg1) then
      viewData.rotateDir = "horizontal"
    end
    if viewData.rotateDir == "horizontal" then
      local angleX = viewData.yawAngle + (arg3 - arg1)
      viewUI:setCameraAngle(angleX, viewData.pitchAngle, 0)
      local r = self.define.VIEW_RADIUS
      local tmpR = math.cos(math.rad(viewData.pitchAngle)) * r
      local z = math.cos(math.rad(angleX)) * tmpR
      local x = math.sin(math.rad(angleX)) * tmpR
      viewUI:setCameraPosition(-x, viewData.cameraY, -z)
    end
  end
end

function InlayCtrl:UpdateInlayLeftFrame(refresh)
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
  local stuffTable = self.view:GetStuffList()
  for i = 1, self.define.MaterialGridNum do
    local st = stuffTable[i]
    st.stuffItemTexture:Hide()
    if i <= #t_furnaceStuff then
      st.stuffItem:SetClientID(t_furnaceStuff[i] + 1)
      UpdateGridContent(st.stuffItemIcon, st.stuffItemNum, st.stuffItemDurbkg, st.stuffItemDurbar, t_furnaceStuff[i])
      if self.curSelectStuffGridIndex == t_furnaceStuff[i] and self.curSelectStuffItem then
        st.stuffItemTexture:Show()
      end
    else
      st.stuffItem:SetClientID(0)
      st.stuffItemIcon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
      st.stuffItemNum:SetText("")
      st.stuffItemDurbar:Hide()
      st.stuffItemFumoEffect1:Hide()
      st.stuffItemFumoEffect2:Hide()
      st.stuffItemDurbkg:Hide()
    end
  end
  self:UpdateFurnaceFuel(refresh)
end

function InlayCtrl:UpdateFurnaceFuel(refresh)
  if not refresh or not RuneSubSystem then
    return
  end
  local t_furnaceFuel = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if isRuneStoneAuthed(itemId) then
      if self.curSelectStuffGridIndex then
        local type = RuneSubSystem:isThisRuneCanBeInlay(CurMainPlayer or nil, grid_index, self.curSelectStuffGridIndex)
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
      if self.curSelectStuffGridIndex then
        local type = RuneSubSystem:isThisRuneCanBeInlay(CurMainPlayer or nil, grid_index, self.curSelectStuffGridIndex)
        if type == 0 or type == -8 then
          table.insert(t_furnaceFuel, grid_index)
        end
      else
        table.insert(t_furnaceFuel, grid_index)
      end
    end
  end
  self:_sortRune(t_furnaceFuel)
  local fuelTabele = self.view:GetFuelList()
  local fuelLen = #t_furnaceFuel
  for i = 1, self.define.MaterialGridNum do
    local ft = fuelTabele[i]
    if i <= fuelLen then
      ft.fuelItem:SetClientID(t_furnaceFuel[i] + 1)
      UpdateGridContent(ft.fuelItemIcon, ft.fuelItemNum, ft.fuelItemDurbkg, ft.fuelItemDurbar, t_furnaceFuel[i])
    else
      ft.fuelItem:SetClientID(0)
      ft.fuelItemIcon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
      ft.fuelItemNum:SetText("")
      ft.fuelItemDurbar:Hide()
      ft.fuelItemDurbkg:Hide()
    end
    if self.curSelectFuelItem and self.curSelectFuelItem == ft then
      ft.fuelItemTexture:Show()
    else
      ft.fuelItemTexture:Hide()
    end
  end
end

function InlayCtrl:ShowListItemInfo(stuff, grid_index)
  self:HideStuffItemGridBoxTex()
  local boxTexture = getglobal(stuff:GetName() .. "BoxTexture")
  boxTexture:Show()
  self.curSelectStuffItem = stuff
  self.curSelectStuffGridIndex = grid_index
  self.view:UpdateItemInfo(grid_index)
  self:UpdateFurnaceFuel(true)
end

function InlayCtrl:HideStuffItemGridBoxTex()
  local stuff = self.view:GetStuffList()
  for i = 1, self.define.MaterialGridNum do
    local ft = stuff[i]
    ft.stuffItemTexture:Hide()
  end
end

function InlayCtrl:InlayFuelListBoxItem_OnClickMobile(clientId, btnName)
  local grid_index = clientId - 1
  local desces = GetRuneDisplayName(grid_index)
  if desces and #desces == 1 then
    ShowGameTips(desces[1])
  else
    return
  end
  local ft = self.view:GetFuelList2()[btnName]
  print("InlayFuelListBoxItem_OnClickMobile", clientId)
  if ft == nil then
    return
  end
  self:setCurSelectFuelItem(ft)
  self.curSelectGridIndex = clientId - 1
end

function InlayCtrl:InlayItemGrid_OnClickMobile(clientId, btnName)
  self:InlayItemGrid_OnClick(clientId, btnName, self.curSelectGridIndex)
  self:setCurSelectFuelItem(nil)
  self.curSelectGridIndex = nil
end

function InlayCtrl:setCurSelectFuelItem(ft)
  if self.curSelectFuelItem then
    self.curSelectFuelItem.fuelItemTexture:Hide()
  end
  self.curSelectFuelItem = ft
  if self.curSelectFuelItem then
    self.curSelectFuelItem.fuelItemTexture:Show()
  end
end

function InlayCtrl:InlayItemGrid_OnClick(clientId, btnName, index)
  if not RuneSubSystem then
    return
  end
  local id = clientId - 1
  local grid_index = self.curSelectStuffGridIndex
  local fromIndex = index or MOUSE_PICKITEM_INDEX
  local pickitem = ClientBackpack:getGridItem(fromIndex)
  print("InlayItemGrid_OnClickInlayItemGrid_OnClick", clientId)
  if 0 < pickitem then
    local index = id - RUNE_INLAY_CONTAINER_INDEX
    local runeNum = ClientBackpack:getRuneNum(grid_index) or 0
    if index <= runeNum then
      local ret = -1
      local type = RuneSubSystem:isThisRuneCanBeInlay(CurMainPlayer or nil, fromIndex, grid_index, index)
      if type == 0 then
        local function callback()
          if fromIndex ~= self.curSelectGridIndex then
            local movenum = ClientBackpack:getGridNum(fromIndex)
            
            CurMainPlayer:moveItem(fromIndex, self.curSelectGridIndex, movenum)
            local ft = self.curSelectFuelItem
            UpdateGridContent(ft.fuelItemIcon, ft.fuelItemNum, ft.fuelItemDurbkg, ft.fuelItemDurbar, self.curSelectGridIndex)
            ft.fuelItem:SetClientID(self.curSelectGridIndex + 1)
          end
          self.curSelectFuelItem = nil
          self.curSelectGridIndex = nil
        end
        
        local toitem = 0
        local gridRuneItemData = ClientBackpack:getRuneItem(grid_index, index)
        if gridRuneItemData then
          toitem = gridRuneItemData:getRuneItemId()
        end
        if 0 < toitem then
          ret = RuneSubSystem:inlayReplaceLua(CurMainPlayer or nil, fromIndex, grid_index, index)
        else
          ret = RuneSubSystem:inlayAddLua(CurMainPlayer or nil, fromIndex, grid_index)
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

function InlayCtrl:InlayStuffItemOnClick()
  local itemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if 0 < itemId then
    return
  end
  local clientId = this:GetClientID()
  if clientId == 0 then
    return
  end
  local lt = self.view.itemList[clientId]
  if lt and lt.forbid:IsShow() then
    return
  end
  local grid_index = clientId - 1
  if ClientBackpack:getGridItem(grid_index) > 0 and not GetClientInfo():isPC() then
    SetMTipsInfo(grid_index, this:GetName(), false)
  else
    getglobal("MItemTipsFrame"):Hide()
  end
  self:ShowListItemInfo(this, grid_index)
end

function InlayCtrl:MoveFuelAddBack()
  if self.curSelectFuelItem then
    local movenum = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
    if 0 < movenum then
      BackPackAddItem(MOUSE_PICKITEM_INDEX, movenum, 1)
      CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0)
    end
  end
  self:setCurSelectFuelItem(nil)
  self.curSelectGridIndex = nil
end

function InlayCtrl:InlayStuffItem_OnClick(clientId, btnName)
  local grid_index = clientId - 1
  local itemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  local itemDef = ItemDefCsv:get(itemId)
  local ft = self.view:GetFuelList2()[btnName]
  print("InlayStuffItem_OnClick", clientId)
  if ft == nil then
    return
  end
  self.curSelectFuelItem = ft
  if itemId == 0 and clientId ~= 0 then
    if ft then
      self.curSelectGridIndex = clientId - 1
      PickGridItem(clientId - 1, arg1 == VK_RBUTTON)
      if arg1 ~= VK_RBUTTON then
        ft.fuelItem:SetClientID(0)
      end
    end
    return
  end
  if clientId ~= 0 then
    self.curSelectGridIndex = clientId - 1
    PutGridItem(clientId - 1)
    ft.fuelItem:SetClientID(clientId)
  else
    for i = 1, MAX_SHORTCUT do
      local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
      local itemId = ClientBackpack:getGridItem(grid_index)
      if itemId == 0 then
        self.curSelectGridIndex = grid_index
        PutGridItem(grid_index)
        ft.fuelItem:SetClientID(grid_index + 1)
        return
      end
    end
    for i = 1, BACK_PACK_GRID_MAX do
      local grid_index = BACKPACK_START_INDEX + i - 1
      local itemId = ClientBackpack:getGridItem(grid_index)
      if itemId == 0 then
        self.curSelectGridIndex = grid_index
        PutGridItem(grid_index)
        ft.fuelItem:SetClientID(grid_index + 1)
        return
      end
    end
  end
end
