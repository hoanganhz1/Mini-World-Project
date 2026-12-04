local SceneEditorShortcutItem = ClassEx("SceneEditorShortcutItem", ClassList.SceneEditorItem)

function SceneEditorShortcutItem:Init(param)
  self.touchBeginX = nil
  self.touchBeginY = nil
  self.touchEndX = nil
  self.touchEndY = nil
  self.isEmpty = true
  self.isBan = false
  self.isScrolling = false
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
end

function SceneEditorShortcutItem:OnExit()
  self.super.OnExit(self)
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function SceneEditorShortcutItem:Refresh(grid_index, fromEditEvent)
  if self.fuiNode == nil then
    return
  end
  local ShortcutBtn = self.fuiNode
  local enChantTexture1 = ShortcutBtn:getChild("itemIconFumoEffect1")
  local enChantTexture2 = ShortcutBtn:getChild("itemAnimFumoEffect2")
  local ShortcutIcon = ShortcutBtn:getChild("icon_item")
  local ShortcutNum = ShortcutBtn:getChild("Count")
  local ShortcutIdx = ShortcutBtn:getChild("title_num")
  ShortcutIdx:setText(grid_index % 8 + 1)
  local BanIcon = ShortcutBtn:getChild("Ban")
  local ShortDur = ShortcutBtn:getChild("Duration")
  local itemid = ClientBackpack:getGridItem(grid_index)
  BanIcon:setVisible(false)
  ShortcutIcon:setGrayed(false)
  if 0 < itemid and CheckAllServerBan(itemid) and 0 < AccountManager:getMultiPlayer() then
    self.isBan = true
    BanIcon:setVisible(true)
    ShortcutIcon:setGrayed(true)
  end
  if itemid == 0 then
    self.isBan = false
    self.isEmpty = true
    ShortcutIcon:setVisible(false)
    ShortcutNum:setText("")
    ShortDur:setVisible(false)
    if enChantTexture1 then
      enChantTexture1:setVisible(false)
    end
    if enChantTexture2 then
      enChantTexture2:setVisible(false)
    end
    return
  end
  local curIdx = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain"):GetCurAddEmptyItemIndex()
  if curIdx and curIdx + SHORTCUT_START_INDEX_EDIT == grid_index then
    GetInst("MiniUIManager"):GetCtrl("ResourceBagMain"):SetCurAddEmptyItemIndex(nil)
    local addEmptyIcon = ShortcutBtn:getChild("img_add")
    if addEmptyIcon then
      addEmptyIcon:setVisible(false)
    end
  end
  self.isEmpty = false
  ShortcutIcon:setVisible(true)
  if itemid == ITEM_LETTERS and 0 <= grid_index and 0 < string.len(ClientBackpack:getGridUserdataStr(grid_index)) then
    itemid = ITEM_LETTERS_USED
  end
  local gridIndex = self:GetClientID() - 1
  local userdata_str = ClientBackpack:getGridUserdataStr(gridIndex) or ""
  if IsDyeableBlockLua(itemid) then
    local defaultid = GetDefaultBlockId2(itemid)
    MiniuiSetItemIcon(defaultid, ShortcutIcon, userdata_str)
    local tempr = 255
    local tempg = 255
    local tempb = 255
    local new_blockid, new_blockdata = GetInst("ResourceLibDataManager"):GetRealBlockColorID(defaultid)
    local color = userdata_str ~= "" and GetColorFromBlockInfo(itemid, userdata_str) or -1
    if not fromEditEvent and color <= -1 then
      color = new_blockdata
      new_blockid, new_blockdata = Color2BlockInfo(color, itemid)
      local bp = CurMainPlayer:getBackPack()
      local data = GridCopyData()
      data.resid = new_blockid
      data.num = bp:getGridNum(grid_index)
      data.userdata_str = tostring(new_blockdata)
      bp:replaceItem_byGridCopyData(data, grid_index)
    end
    if -1 < color then
      tempb = color % 256
      tempg = color / 256 % 256
      tempr = color / 65536 % 256
    end
    ShortcutIcon:setColor({
      r = tempr,
      g = tempg,
      b = tempb
    })
  else
    MiniuiSetItemIcon(itemid, ShortcutIcon, userdata_str)
    ShortcutIcon:setColor({
      r = 255,
      g = 255,
      b = 255
    })
  end
  if IsShowRuneOrEnchantGridEffect(grid_index, itemid) then
    if enChantTexture1 then
      enChantTexture1:setVisible(true)
    end
  elseif enChantTexture1 then
    enChantTexture1:setVisible(false)
  end
  local count = ClientBackpack:getGridNum(grid_index)
  if 1 < count then
    ShortcutNum:setText(count)
  else
    ShortcutNum:setText("")
  end
  local maxdurVal = ClientBackpack:getGridMaxDuration(grid_index)
  if 0 < maxdurVal and not IsUGCEditing() then
    local durVal = ClientBackpack:getGridDuration(grid_index)
    if durVal < 0 then
      durVal = 0
    end
    durVal = durVal / maxdurVal
    if 1 < durVal then
      durVal = 1
    end
    local durController = ShortDur:getController("TpDegree")
    if 0.8 < durVal then
      durController:setSelectedIndex(0)
    elseif 0.6 < durVal then
      durController:setSelectedIndex(1)
    elseif 0.4 < durVal then
      durController:setSelectedIndex(2)
    elseif 0.2 < durVal then
      durController:setSelectedIndex(3)
    else
      durController:setSelectedIndex(4)
    end
    if durVal == 1 then
      ShortDur:setVisible(false)
    else
      ShortDur:setVisible(true)
    end
  else
    ShortDur:setVisible(false)
  end
end

function SceneEditorShortcutItem:OnTouchBegin_PC(obj, context)
  self.touchBeginX = context:getInput():getX()
  self.touchBeginY = context:getInput():getY()
  self.touchEndX = nil
  self.touchEndY = nil
end

function SceneEditorShortcutItem:OnTouchEnd_PC(obj, context)
  self.touchEndX = context:getInput():getX()
  self.touchEndY = context:getInput():getY()
  local isRightButtonDown = self:GetMouseButton(context) == 1
  local clientId = self:GetClientID()
  if clientId <= 0 then
    return
  end
  if self.touchBeginX == nil then
    self.touchBeginX = self.touchEndX
  end
  local detaX = math.abs(self.touchEndX - self.touchBeginX)
  if 20 < detaX then
    return
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.click_item, {index = clientId})
  local isBackpackShown = 1
  if self:IsBackpackShown() then
    isBackpackShown = 2
  end
  local grid_index = clientId - 1
  if not self:IsMouseDownCanPickItem() then
    local index
    if ClientBackpack:getGridNum(grid_index) == 0 then
      index = clientId
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.show_add_empty_item, {index = index})
    return
  end
  local pcCtrl = CurMainPlayer:getPCControl()
  local shiftpressed = false
  if pcCtrl then
    shiftpressed = pcCtrl:GetKey(InputKeyCode.SDLK_SHIFT)
  end
  if shiftpressed then
    ShiftMoveItem(grid_index)
    return
  end
  if ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX) == 0 then
    local index
    local isPick = false
    if ClientBackpack:getGridNum(grid_index) == 0 then
      index = clientId
    else
      PickGridItem(grid_index, isRightButtonDown)
      isPick = true
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.show_add_empty_item, {index = index})
    if isPick then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.show_check_state)
    end
  else
    local selectCreateItemId = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain"):GetCurSelectBackpackItemId()
    if type(selectCreateItemId) == "number" and 0 < selectCreateItemId then
      GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_BACKPACK", "BackPackChoose", "click", {standby1 = selectCreateItemId})
    end
    PutGridItem(grid_index, isRightButtonDown)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_check_item)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_shortcut_check_item)
    local curIdx = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain"):GetCurAddEmptyItemIndex()
    if curIdx and curIdx + SHORTCUT_START_INDEX_EDIT == grid_index then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.show_add_empty_item, {mouse = true})
    end
  end
  self.touchBeginX = nil
  self.touchBeginY = nil
  self.touchEndX = nil
  self.touchEndY = nil
end

function SceneEditorShortcutItem:OnMouseEnter_PC(obj, context)
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    return
  end
  self:RegisterEnterUpdate()
  local clientId = self:GetClientID()
  if clientId <= 0 then
    return
  end
  local grid_index = clientId - 1
  CurSelectGridIndex = -1
end

function SceneEditorShortcutItem:OnMouseLeave_PC(obj, context)
  self:UnRegisterEnterUpdate()
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    return
  end
  CurSelectGridIndex = -1
  self:HideMTipsInfo()
end

function SceneEditorShortcutItem:OnEnterUdpate_PC(dtime)
  if 0.4 < dtime then
    if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
      return
    end
    self:UnRegisterEnterUpdate()
    self:HideMTipsInfo()
    local clientId = self:GetClientID()
    local grid_index = clientId - 1
    if grid_index < 0 then
      return
    end
    local itemId = ClientBackpack:getGridItem(grid_index)
    if itemId <= 0 then
      return
    end
    self:SetMTipsInfo(grid_index, itemId)
    self:UnRegisterEnterUpdate()
  end
end

function SceneEditorShortcutItem:OnTouchBegin_Mobile(obj, context)
  self:RegisterTouchBeginUpdate()
  self.IsLongPressGrid = false
  self.IsMoveFinish = false
  self.longPressTime = 0
  if getglobal("BluePrintDrawingFrame"):IsShown() then
    BF_SetDrawingBtnClickSign(true)
  end
  local node_pos = self.fuiNode:localToGlobal({x = 0, y = 0})
  local x = node_pos.x
  local y = node_pos.y
  local width = self.fuiNode:getWidth()
  local height = self.fuiNode:getHeight()
  local OldUITipsHackItem = getglobal("OldUITipsHackItem")
  if OldUITipsHackItem then
    OldUITipsHackItem:SetPoint("topleft", "$parent", "topleft", x, y)
    OldUITipsHackItem:SetWidth(width)
    OldUITipsHackItem:SetHeight(height)
  end
end

function SceneEditorShortcutItem:OnTouchEnd_Mobile(obj, context)
  self:UnRegisterTouchBeginUpdate()
  if GetInst("MiniUIManager"):IsShown("storageBoxFrame") and self.IsLongPressGrid then
    getglobal("MoveProgressBarFrame"):Hide()
    self.longPressTime = 0
  elseif getglobal("BluePrintDrawingFrame"):IsShown() and self.IsLongPressGrid then
    getglobal("MoveProgressBarFrame"):Hide()
    self.longPressTime = 0
  end
end

function SceneEditorShortcutItem:OnClick_Mobile(obj, context)
  if self.IsLongPressGrid then
    return
  end
  local clientId = self:GetClientID()
  local grid_index = clientId - 1
  local isBackpackShown = 1
  local backpackShownBool = self:IsBackpackShown()
  if backpackShownBool then
    isBackpackShown = 2
  end
  local itemId = ClientBackpack:getGridItem(grid_index)
  local StorageBoxFrame_Shown = GetInst("MiniUIManager"):IsShown("storageBoxFrame")
  local BluePrintDrawingFrame_Shown = getglobal("BluePrintDrawingFrame"):IsShown()
  local AltarAwardsEdit_Shown = getglobal("AltarAwardsEdit"):IsShown()
  if StorageBoxFrame_Shown or BluePrintDrawingFrame_Shown or AltarAwardsEdit_Shown then
    if 0 < itemId then
      local enchantNum = ClientBackpack:getGridEnchantNum(grid_index)
      if 0 < enchantNum then
        self:SetMTipsInfo(grid_index, itemId)
      else
        self:HideMTipsInfo()
        if StorageBoxFrame_Shown then
          CurMainPlayer:storeItem(grid_index, 1)
        elseif BluePrintDrawingFrame_Shown then
          BF_PutinGridMobile(grid_index, 1)
        else
          GetInst("UIManager"):GetCtrl("AltarAwardsEdit"):PutinGridMobile(grid_index)
        end
      end
    end
  elseif backpackShownBool then
    local selectCreateItemId = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain"):GetCurSelectBackpackItemId()
    if type(selectCreateItemId) == "number" and 0 < selectCreateItemId then
      local itemDef = ItemDefCsv:get(selectCreateItemId)
      if 0 < itemDef.UnlockFlag then
        local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
        if not unlock then
          ShowItemUnLockTips(hasUnlockInfo)
          return
        end
      end
      BagSetItem(selectCreateItemId, grid_index, self:ClampItemNum(selectCreateItemId, 64), nil)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.backpack_click_item, {clientId = clientId})
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_check_item)
      GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_BACKPACK", "BackPackChoose", "click", {standby1 = selectCreateItemId})
    else
      getglobal("MItemTipsFrame"):Hide()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.click_item, {index = clientId})
      local index
      if 0 < itemId then
        getglobal("MItemTipsFrame"):SetClientUserData(0, 1)
        UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 1, itemId, grid_index, "OldUITipsHackItem")
      else
        index = clientId
      end
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.show_add_empty_item, {index = index})
    end
  else
    getglobal("MItemTipsFrame"):Hide()
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.click_item, {index = clientId})
    local index
    if 0 < itemId then
      getglobal("MItemTipsFrame"):SetClientUserData(0, 1)
      UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 1, itemId, grid_index, "OldUITipsHackItem")
    else
      index = clientId
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.show_add_empty_item, {index = index})
  end
end

function SceneEditorShortcutItem:OnTouchUpdate_Mobile(dtime)
  if self.isScrolling then
    self:UnRegisterTouchBeginUpdate()
  end
  local clientId = self:GetClientID()
  local grid_index = clientId - 1
  if grid_index < 0 then
    return
  end
  local itemId = ClientBackpack:getGridItem(grid_index)
  if itemId <= 0 then
    return
  end
  if GetInst("MiniUIManager"):IsShown("storageBoxFrame") or getglobal("BluePrintDrawingFrame"):IsShown() then
    if not self.IsMoveFinish and 0.2 < dtime then
      local MoveProgressBarFrame = getglobal("MoveProgressBarFrame")
      local MoveProgressBar = getglobal("MoveProgressBar")
      local MoveProgressBarFrameDesc = getglobal("MoveProgressBarFrameDesc")
      local itemName = ClientBackpack:getGridItemName(grid_index)
      local itemNum = ClientBackpack:getGridMaxStack(grid_index)
      if not self.IsLongPressGrid then
        self.IsLongPressGrid = true
        SetMoveStorageItemIndex(grid_index)
        MoveProgressBarFrame:Show()
        MoveProgressBarFrame:SetPoint("bottom", "OldUITipsHackItem", "top", 0, 0)
        self.longPressTime = dtime
      end
      if 1 < dtime - self.longPressTime then
        MoveProgressBar:SetValue(1)
        MoveProgressBarFrameDesc:SetText(GetS(651, itemNum, itemName))
        MoveProgressBarFrame:Hide()
        self.longPressTime = 0
        self.IsMoveFinish = true
        self:UnRegisterTouchBeginUpdate()
      else
        MoveProgressBar:SetValue(dtime - self.longPressTime)
        local num = math.floor(itemNum * (dtime - self.longPressTime))
        MoveProgressBarFrameDesc:SetText(GetS(651, num, itemName))
      end
    end
  elseif 0.6 < dtime then
    local tipsContent = GetS(652, ClientBackpack:getGridItemName(grid_index), ClientBackpack:getGridNum(grid_index))
    UpdateSimpleTipsFrame(tipsContent, 0)
    CurMainPlayer:discardItem(grid_index, ClientBackpack:getGridNum(grid_index))
    self.IsLongPressGrid = true
    self:UnRegisterTouchBeginUpdate()
  end
end

function SceneEditorShortcutItem:EventTab()
  local switch = {
    [SceneEditorResourceDef.event.resource_item_tips_close] = function()
      local OldUiItem = getglobal("OldUITipsHackItem")
      if OldUiItem and OldUiItem:GetClientID() == -self:GetClientID() and self.enterUpdateHandle then
        self:UnRegisterEnterUpdate()
      end
    end,
    [SceneEditorUIDef.common.clear_shortcut_enter_event] = function()
      self:UnRegisterEnterUpdate()
    end,
    [SceneEditorUIDef.shortcut.list_scroll_start] = function()
      self.isScrolling = true
    end,
    [SceneEditorUIDef.shortcut.list_scroll_end] = function()
      self.isScrolling = false
    end,
    [SceneEditorResourceDef.event.refresh_itemview_banstate] = function(eventName, data)
      local clientId = self:GetClientID()
      if clientId <= 0 then
        return
      end
      local grid_index = clientId - 1
      local itemId = ClientBackpack:getGridItem(grid_index)
      if data == itemId then
        self:RefreshBanState(itemId)
      end
    end
  }
  return switch
end

function SceneEditorShortcutItem:IsMouseDownCanPickItem()
  return true
end

function SceneEditorShortcutItem:RefreshBanState(itemId)
  if not self.fuiNode then
    return
  end
  local ShortcutBtn = self.fuiNode
  local ShortcutIcon = ShortcutBtn:getChild("icon_item")
  local BanIcon = ShortcutBtn:getChild("Ban")
  BanIcon:setVisible(false)
  ShortcutIcon:setGrayed(false)
  if 0 < itemId and CheckAllServerBan(itemId) and 0 < AccountManager:getMultiPlayer() then
    self.isBan = true
    BanIcon:setVisible(true)
    ShortcutIcon:setGrayed(true)
  end
end

function SceneEditorShortcutItem:IsBackpackShown()
  local bagMainCtrl = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
  if bagMainCtrl and bagMainCtrl:IsBagShown() then
    return true
  end
  return false
end

function SceneEditorShortcutItem:ClampItemNum(itemId, num)
  local itemDef = ItemDefCsv:get(itemId)
  local realNum = num
  if itemDef then
    realNum = math.min(num, itemDef.StackMax)
  end
  return realNum
end
