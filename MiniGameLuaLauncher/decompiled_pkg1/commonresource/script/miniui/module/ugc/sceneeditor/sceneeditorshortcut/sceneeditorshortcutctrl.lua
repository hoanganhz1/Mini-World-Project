local SceneEditorShortcutCtrl = Class("SceneEditorShortcutCtrl")

function SceneEditorShortcutCtrl:Create(param)
  return ClassList.SceneEditorShortcutCtrl.new(param)
end

function SceneEditorShortcutCtrl:Init(param)
end

function SceneEditorShortcutCtrl:Start()
  self.view:InitView()
  self:InitEventListener()
  self:RegisterGameEvent()
  self:InitShortcutList()
  self:RefreshAll()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
end

function SceneEditorShortcutCtrl:Refresh()
  self.pagePanelHoldStartPos = {x = 0, y = 0}
  self.pagePanelHoldStartPageNum = 0
  self.BlinkCount = 0
  self.enterUpdateHandle = nil
  self.model.data.pagePanelCurState = self.model.data.pagePanelStateEnum.MOUSE_UP
  self.model.data.curShortcutState = self.model.data.shortcutState.SS_NORMAL
  self.model.data.resourcePoolMouseEnterItemID = nil
  self.model.data.resourcePoolMouseEnterParam = nil
  self.view.btnStateController:setSelectedIndex(0)
  self.view.radioGroupHoldController:setSelectedIndex(0)
  self.ShouldReturnPlaceBlock = false
  local scrollPane = self.view.widgets.shortcutList:getScrollPane()
  if scrollPane then
    scrollPane:cancelDragging()
  end
  self:OnListScrollEnd()
end

function SceneEditorShortcutCtrl:OnRemove()
  self:UnRegisterEvent()
  self:UnRegisterGameEvent()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function SceneEditorShortcutCtrl:Reset()
end

function SceneEditorShortcutCtrl:InitShortcutList()
  self.view.widgets.shortcutList:setNumItems(self.model:GetNum())
  local scrollPane = self.view.widgets.shortcutList:getScrollPane()
  if scrollPane then
    scrollPane:setMouseWheelEnabled(false)
    scrollPane:cancelDragging()
    if GetClientInfo():isPC() then
      scrollPane:setDecelerationRate(1.934)
    else
      scrollPane:setDecelerationRate(0.4835)
    end
  end
end

function SceneEditorShortcutCtrl:shortcutListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    item:setName(string.format("shortcut_%d", idx))
    self.view:ListShortcutItemRenderer(item, idx)
  end
end

function SceneEditorShortcutCtrl:backPackBtnClick()
  if GetInst("SceneEditorUIDataCenter"):GetMode() == UGCGAMETYPE_HIGH then
    return
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_bag)
end

function SceneEditorShortcutCtrl:emojiBtnClick()
  AccelKey_X()
end

function SceneEditorShortcutCtrl:CheckOneItem(itemIndex)
  if 0 <= itemIndex and itemIndex < self.model.data.girdSize then
    self.view:CheckOneItem(itemIndex, self.model.data.curCheckedItemId, self.shouldBlinkItem, self.afterBlinkHideCheck)
    self.model.data.curCheckedItemId = itemIndex
  end
  if self.HideNextCheck and not self.shouldBlinkItem and not self.afterBlinkHideCheck then
    self.view:UpdateCheckState(false)
  elseif self.showCheckState then
    self.view:UpdateCheckState(true)
  end
  self.showCheckState = false
  self.HideNextCheck = false
  if not self.BlinkCount then
    self.BlinkCount = 0
  else
    self.BlinkCount = self.BlinkCount - 1
    if 0 >= self.BlinkCount then
      self.BlinkCount = 0
      self.shouldBlinkItem = false
      self.afterBlinkHideCheck = false
    end
  end
end

function SceneEditorShortcutCtrl:PagePanel_PageChanged(obj, context)
  local pageIndex = self.view.pageController:getSelectedIndex()
  local curIdx = self.model.data.onePageItemNum * pageIndex
  self.view.listController:setSelectedIndex(pageIndex, true)
end

function SceneEditorShortcutCtrl:ListShortcut_PageChanged(obj, context)
  self.view:SetListRollingState(true)
  local pageIndex = self.view.listController:getSelectedIndex()
  local curIdx = self.model.data.onePageItemNum * pageIndex
  if pageIndex ~= self.view.pageController:getSelectedIndex() then
    self.view.pageController:setSelectedIndex(pageIndex, false)
  end
  if not self.ResourcePoolOpenOrClose then
    self:UpdateShortcut(curIdx)
    local idx = self:GetCurAddEmptyItemIndex()
    if idx and idx ~= curIdx then
      self.view:AddEmptyItem(nil, self.model.data.curShowAddEmptyItemIndex)
      self.model.data.curShowAddEmptyItemIndex = nil
    end
  end
end

function SceneEditorShortcutCtrl:UnRegisterGameEvent()
  if self.evKeyBackPackChange then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self.evKeyBackPackChange)
    self.evKeyBackPackChange = nil
  end
  if self.evKeyBackPackChangeEdit then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChangeEdit, self.evKeyBackPackChangeEdit)
    self.evKeyBackPackChangeEdit = nil
  end
  if self.evKeyShortcutSelected then
    UnsubscribeGameEvent(nil, GameEventType.ShortcoutSelected, self.evKeyShortcutSelected)
    self.evKeyShortcutSelected = nil
  end
end

function SceneEditorShortcutCtrl:UnRegisterEvent()
  if self.evKeyPCChanged then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.pageController, self.evKeyPCChanged)
    self.evKeyPCChanged = nil
  end
  if self.evKeyLCChanged then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.listController, self.evKeyLCChanged)
    self.evKeyLCChanged = nil
  end
  if self.evKeyPagePanelTouchBegin then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.pagePanel, self.evKeyPagePanelTouchBegin)
    self.evKeyPagePanelTouchBegin = nil
  end
  if self.evKeyPagePanelTouchEnd then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.pagePanel, self.evKeyPagePanelTouchEnd)
    self.evKeyPagePanelTouchEnd = nil
  end
  if self.evKeyShortListWheel then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.shortcutList, self.evKeyShortListWheel)
    self.evKeyShortListWheel = nil
  end
  if self.evKeyShortListTouchBegin then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.shortcutList, self.evKeyShortListTouchBegin)
    self.evKeyShortListTouchBegin = nil
  end
  if self.evKeyShortListTouchMove then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.shortcutList, self.evKeyShortListTouchMove)
    self.evKeyShortListTouchMove = nil
  end
  if self.evKeyBackPackClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.backPackBtn, self.evKeyBackPackClick)
    self.evKeyBackPackClick = nil
  end
  if self.evKeyEmojiClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.emojiBtn, self.evKeyEmojiClick)
    self.evKeyEmojiClick = nil
  end
  if self.evKeySurviveClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.surviveBtn, self.evKeySurviveClick)
    self.evKeySurviveClick = nil
  end
  if self.evKeyStorageBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.storageBtn, self.evKeyStorageBtnClick)
    self.evKeyStorageBtnClick = nil
  end
  if self.evKeyLeftPageClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.leftPageBtn, self.evKeyLeftPageClick)
    self.evKeyLeftPageClick = nil
  end
  if self.evKeyRightPageClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.contentM2_PagePanelBtn_rightPage, self.evKeyRightPageClick)
    self.evKeyRightPageClick = nil
  end
  if self.evKeyMaskClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.mask, self.evKeyMaskClick)
    self.evKeyMaskClick = nil
  end
  if self.evKeyShortListScroll then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.shortcutList, self.evKeyShortListScroll)
    self.evKeyShortListScroll = nil
  end
  if self.evKeyShortListScrollEnd then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.shortcutList, self.evKeyShortListScrollEnd)
    self.evKeyShortListScrollEnd = nil
  end
  SandboxLua.eventDispatcher:UnsubscribeEvent(CurMainPlayer, "AddItem_SceneEditor", self.AddItem_SceneEditor_key)
end

function SceneEditorShortcutCtrl:RegisterGameEvent()
  if not self.evKeyBackPackChange then
    self.evKeyBackPackChange = SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
      NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
      local arg1 = GameEventType.BackPackChange
      self:FGUIHandleEvent(arg1)
    end)
  end
  if not self.evKeyBackPackChangeEdit then
    self.evKeyBackPackChangeEdit = SubscribeGameEvent(nil, GameEventType.BackPackChangeEdit, function(context)
      NewEventBridgeOldEvent(GameEventType.BackPackChangeEdit, context)
      local arg1 = GameEventType.BackPackChangeEdit
      self:FGUIHandleEvent(arg1)
    end)
  end
  if not self.evKeyShortcutSelected then
    self.evKeyShortcutSelected = SubscribeGameEvent(nil, GameEventType.ShortcoutSelected, function(context)
      NewEventBridgeOldEvent(GameEventType.ShortcoutSelected, context)
      local arg1 = GameEventType.ShortcoutSelected
      self:FGUIHandleEvent(arg1)
    end)
  end
end

function SceneEditorShortcutCtrl:InitEventListener()
  self.evKeyPCChanged = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.pageController, UIEventType_Changed, function(obj, context)
    if self.PagePanel_PageChanged then
      self:PagePanel_PageChanged(obj, context)
    end
  end)
  self.evKeyLCChanged = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.listController, UIEventType_Changed, function(obj, context)
    if self.ListShortcut_PageChanged then
      self:ListShortcut_PageChanged(obj, context)
    end
  end)
  self.evKeyPagePanelTouchEnd = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.radioGroup, UIEventType_TouchEnd, function(obj, context)
    if self.OnPagePanelTouchEnd then
      self:OnPagePanelTouchEnd(obj, context)
    end
  end)
  self.evKeyShortListWheel = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shortcutList, UIEventType_MouseWheel, function(obj, context)
    if self.OnMouseWheelUI then
      local delta = context:getInput():getMouseWheelDelta()
      self:OnMouseWheelUI(delta)
    end
  end)
  self.evKeyShortListScroll = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shortcutList, UIEventType_Scroll, function(obj, context)
    if self.OnListScroll then
      self:OnListScroll(obj, context)
    end
  end)
  self.evKeyShortListScrollEnd = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shortcutList, UIEventType_ScrollEnd, function(obj, context)
    if self.OnListScrollEnd then
      self:OnListScrollEnd(obj, context)
    end
  end)
  self.evKeyShortListTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shortcutList, UIEventType_TouchBegin, function(obj, context)
    if self.OnShortcutListTouchBeign then
      self:OnShortcutListTouchBeign(obj, context)
    end
  end)
  self.evKeyShortListTouchMove = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.shortcutList, UIEventType_TouchMove, function(obj, context)
    if self.OnShortcutListTouchMove then
      self:OnShortcutListTouchMove(obj, context)
    end
  end)
  SandboxLua.eventDispatcher:CreateEvent(CurMainPlayer, "AddItem_SceneEditor")
  self.AddItem_SceneEditor_key = SandboxLua.eventDispatcher:SubscribeEvent(CurMainPlayer, "AddItem_SceneEditor", CurMainPlayer, function(pContent)
    local param = pContent:GetParamData()
    MiniLog("AddItem_SceneEditor", param.itemId)
    if param.itemId and param.itemId > 0 then
      for i = SHORTCUT_START_INDEX_EDIT + self.model.data.girdSize - 1, SHORTCUT_START_INDEX_EDIT, -1 do
        local itemId = ClientBackpack:getGridItem(i)
        MiniLog("AddItem_SceneEditor:id", itemId)
        if itemId == param.itemId then
          local curIdx = i - SHORTCUT_START_INDEX_EDIT
          self.view.widgets.shortcutList:scrollToView(curIdx, false)
          self.view:SetListRollingState(false)
          self:UpdateShortcut(curIdx)
          break
        end
      end
    elseif param.index and param.index >= SHORTCUT_START_INDEX_EDIT and param.index < SHORTCUT_START_INDEX_EDIT + self.model.data.girdSize - 1 then
      local curIdx = param.index - SHORTCUT_START_INDEX_EDIT
      self.view.widgets.shortcutList:scrollToView(curIdx, false)
      self.view:SetListRollingState(false)
      self:UpdateShortcut(curIdx)
    end
  end)
  if self.view.widgets.sceneEditorMultipleBtnSelect then
    self.evKeyMultipleBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sceneEditorMultipleBtnSelect, UIEventType_Click, function(obj, context)
      if self.SceneEditorMultipleBtnClick then
        self:SceneEditorMultipleBtnClick(obj, context)
      end
    end)
  end
  if self.view.widgets.sceneEditorMultipleBtnDelete then
    self.evKeyMultipleBtnDeleteClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sceneEditorMultipleBtnDelete, UIEventType_Click, function(obj, context)
      if self.SceneEditorMultipleBtnDeleteClick then
        self:SceneEditorMultipleBtnDeleteClick(obj, context)
      end
    end)
  end
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.shortcutList, "GList.itemRenderer", function(comp, idx, obj)
    if self.shortcutListItemRenderer then
      self:shortcutListItemRenderer(comp, idx, obj)
    end
  end)
  self.evKeyBackPackClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.backPackBtn, UIEventType_Click, function(obj, context)
    if self.backPackBtnClick then
      self:backPackBtnClick(obj, context)
    end
  end)
  self.evKeyEmojiClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.emojiBtn, UIEventType_Click, function(obj, context)
    if self.emojiBtnClick then
      self:emojiBtnClick(obj, context)
    end
  end)
  self.evKeySurviveClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.surviveBtn, UIEventType_Click, function(obj, context)
    if self.surviveBtnClick then
      self:surviveBtnClick(obj, context)
    end
  end)
  self.evKeyStorageBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.storageBtn, UIEventType_Click, function(obj, context)
    if self.storageBtnClick then
      self:storageBtnClick(obj, context)
    end
  end)
  self.evKeyLeftPageClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.leftPageBtn, UIEventType_Click, function(obj, context)
    if self.leftPageBtnClick then
      self:leftPageBtnClick(obj, context)
    end
  end)
  self.evKeyRightPageClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rightPageBtn, UIEventType_Click, function(obj, context)
    if self.rightPageBtnClick then
      self:rightPageBtnClick(obj, context)
    end
  end)
  self.evKeyMaskClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mask, UIEventType_Click, function(obj, context)
    if self.OnMaskDown then
      self:OnMaskDown()
    end
  end)
end

function SceneEditorShortcutCtrl:FGUIHandleEvent(eventName)
  if eventName == "GE_BACKPACK_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local grid_index = ge.body.backpack.grid_index
    if grid_index >= SHORTCUT_START_INDEX_EDIT and grid_index < SHORTCUT_START_INDEX_EDIT + 1000 then
      self.view:RefreshItemBtn(grid_index)
    elseif grid_index < 0 then
      self:RefreshAll()
    end
  elseif eventName == "GE_BACKPACK_CHANGE_EDIT" then
    local ge = GameEventQue:getCurEvent()
    local grid_index = ge.body.backpack.grid_index
    if grid_index >= SHORTCUT_START_INDEX_EDIT and grid_index < SHORTCUT_START_INDEX_EDIT + 1000 then
      self.view:RefreshItemBtn(grid_index, true)
    end
  elseif eventName == "GE_SHORTCUT_SELECTED" and UGCModeMgr and UGCModeMgr:IsEditing() then
    local ge = GameEventQue:getCurEvent()
    local idx = ge.body.shortcut.selectgrid
    self:CheckOneItem(idx)
  end
end

function SceneEditorShortcutCtrl:leftPageBtnClick(obj, context)
  self:ScrollList(-1)
  local standby2 = self:GetStandbySceneParam()
  GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "ShortcutPage", "click", {standby1 = 3, standby2 = standby2})
end

function SceneEditorShortcutCtrl:LeftPageQClick(obj, context)
  self:ScrollList(-1)
  local standby2 = self:GetStandbySceneParam()
  GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "ShortcutPage", "click", {standby1 = 3, standby2 = standby2})
end

function SceneEditorShortcutCtrl:rightPageBtnClick(obj, context)
  self:ScrollList(1)
  local standby2 = self:GetStandbySceneParam()
  GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "ShortcutPage", "click", {standby1 = 4, standby2 = standby2})
end

function SceneEditorShortcutCtrl:rightPageEClick(obj, context)
  self:ScrollList(1)
  local standby2 = self:GetStandbySceneParam()
  GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "ShortcutPage", "click", {standby1 = 4, standby2 = standby2})
end

function SceneEditorShortcutCtrl:OnMouseWheel(delta)
  self:OnMouseWheelUI(delta)
end

function SceneEditorShortcutCtrl:OnMouseWheelUI(delta)
  if self.view.rolling then
    return
  end
  local moveDelta = delta
  local pageIndex = self.view.pageController:getSelectedIndex()
  local nextCheckedItemId = self.model.data.curCheckedItemId
  local curPageFirstItemId = self.model.data.onePageItemNum * pageIndex
  local curPageLastItemID = curPageFirstItemId + self.model.data.onePageItemNum - 1
  print("SceneEditorShortcutCtrl OnMouseWheel " .. curPageFirstItemId .. " " .. curPageLastItemID .. " " .. nextCheckedItemId)
  if 0 < moveDelta then
    if curPageFirstItemId >= self.model.data.curCheckedItemId then
      self:ScrollList(-1)
      local newPageIndex = self.view.pageController:getSelectedIndex()
      nextCheckedItemId = self.model.data.onePageItemNum * newPageIndex + self.model.data.onePageItemNum - 1
    else
      nextCheckedItemId = self.model.data.curCheckedItemId - 1
    end
  elseif curPageLastItemID <= self.model.data.curCheckedItemId then
    self:ScrollList(1)
    local newPageIndex = self.view.pageController:getSelectedIndex()
    nextCheckedItemId = self.model.data.onePageItemNum * newPageIndex
  else
    nextCheckedItemId = self.model.data.curCheckedItemId + 1
  end
  if nextCheckedItemId ~= self.model.data.curCheckedItemId then
    self:UpdateShortcut(nextCheckedItemId)
  end
end

function SceneEditorShortcutCtrl:OnPagePanelTouchEnd(obj, context)
  self:UnRegisterEnterUpdate()
  self.model.data.pagePanelCurState = self.model.data.pagePanelStateEnum.MOUSE_UP
  self.view.radioGroupHoldController:setSelectedIndex(0)
  self.view:SetListRollingState(false)
end

function SceneEditorShortcutCtrl:UnRegisterEnterUpdate()
  if self.enterUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.enterUpdateHandle)
  end
  self.enterUpdateHandle = nil
end

function SceneEditorShortcutCtrl:RegisterEnterUpdate()
  self:UnRegisterEnterUpdate()
  local dtime = 0
  self.enterUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    self:OnMouseDownUpdate(dtime)
  end, 0.1, -1, 0.1, false)
end

function SceneEditorShortcutCtrl:OnMouseDownUpdate(dtime)
  if dtime >= self.model.data.mouseHoldTime then
    self.model.data.pagePanelCurState = self.model.data.pagePanelStateEnum.MOUSE_DOWN_HOLD
    self.view.radioGroupHoldController:setSelectedIndex(1)
    self:UnRegisterEnterUpdate()
  end
end

function SceneEditorShortcutCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.common.open_resource_bag] = function()
      self.model.data.curShortcutState = self.model.data.shortcutState.SS_BACKPACK
      self.ResourcePoolOpenOrClose = true
      self.view:OnResourcePoolOpen()
      self.ResourcePoolOpenOrClose = false
      self:ClearState()
      if getglobal("CharacterActionFrame"):IsShown() then
        AccelKey_X()
      end
      if GetInst("UGCCommon") then
        GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_SHORTCUTBAR", "-", "view")
      end
    end,
    [SceneEditorUIDef.common.hide_resource_bag] = function()
      self.model.data.curShortcutState = self.model.data.shortcutState.SS_NORMAL
      self.ResourcePoolOpenOrClose = true
      self.view:OnResourcePoolClose()
      self.ResourcePoolOpenOrClose = false
    end,
    [SceneEditorUIDef.common.hide_all_failygui] = function()
      self.view:HideBkg()
    end,
    [SceneEditorUIDef.shortcut.click_item] = function(eventName, param)
      local curIdx = param.index - SHORTCUT_START_INDEX_EDIT - 1
      self:OnItemClicked(curIdx)
      if GetClientInfo():isMobile() and self.model.data.curShortcutState == self.model.data.shortcutState.SS_BACKPACK then
        self:ProcessItemSwap(param.index - 1)
      end
    end,
    [SceneEditorUIDef.ResourceBagEvent.clear_shortcut_check_item] = function(eventName, param)
      if self.model.data.curShortcutState == self.model.data.shortcutState.SS_BACKPACK then
        self:ClearState()
      end
    end,
    [SceneEditorUIDef.shortcut.show_add_empty_item] = function(eventName, param)
      if getglobal("StorageBoxFrame") and getglobal("StorageBoxFrame"):IsShown() or IsUIFrameShown("MobInteractBackpack") or GetInst("MiniUIManager"):IsShown("storageBoxFrameAutoGen") then
        self.view:AddEmptyItem(nil, self.model.data.curShowAddEmptyItemIndex)
        self.model.data.curShowAddEmptyItemIndex = nil
        return
      end
      if param.index == nil or param.index - SHORTCUT_START_INDEX_EDIT <= 0 then
        if param.backpack then
          self.view:AddEmptyItem(nil, self.model.data.curShowAddEmptyItemIndex)
          self.view:RegisterItemBlink(self.model.data.curShowAddEmptyItemIndex)
          self.view:RegisterFlyItem(param, self.model.data.curShowAddEmptyItemIndex)
          self.model.data.curShowAddEmptyItemIndex = nil
          GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "ShortcutAdd", "click", {standby1 = 2})
        elseif param.mouse then
          self.view:AddEmptyItem(nil, self.model.data.curShowAddEmptyItemIndex)
          self.model.data.curShowAddEmptyItemIndex = nil
        else
          self.view:AddEmptyItem(nil, self.model.data.curShowAddEmptyItemIndex)
          self.model.data.curShowAddEmptyItemIndex = nil
        end
        return
      end
      local curIdx = param.index - SHORTCUT_START_INDEX_EDIT - 1
      if self.model.data.curShowAddEmptyItemIndex == curIdx then
        if not self:IsBackpackShown() then
          GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_bag)
          GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "ShortcutAdd", "click", {standby1 = 1})
        end
        ShowGameTips(GetS(300061), 3)
      else
        self.view:AddEmptyItem(curIdx, self.model.data.curShowAddEmptyItemIndex)
        self.model.data.curShowAddEmptyItemIndex = curIdx
      end
    end,
    [SceneEditorUIDef.shortcut.select_backpack_item] = function(eventName, param)
      local itemId = param.itemId
      self.model.data.curSelectBackpackItemId = itemId
      if not param.itemData or not param.startPos then
        self.model.data.curSelectBackpackItemParam = nil
      else
        self.model.data.curSelectBackpackItemParam = param
      end
    end,
    [SceneEditorResourceDef.event.mouse_enter_item] = function(eventName, param)
      self.model.data.resourcePoolMouseEnterItemID = param.itemID
      self.model.data.resourcePoolMouseEnterParam = param
    end,
    [SceneEditorResourceDef.event.open_manager_model] = function()
      self.view.root:setVisible(false)
    end,
    [SceneEditorResourceDef.event.close_manager_model] = function()
      self.view.root:setVisible(true)
    end,
    [SceneEditorUIDef.common.close_model_introduction] = function(eventName, param)
      local id = param and param.id
      if id then
        local grid_idx = self:PutItems2CurShotcutEdit({id})
        if grid_idx then
          local curIdx = grid_idx - SHORTCUT_START_INDEX_EDIT
          self:UpdateShortcut(curIdx)
        end
      end
    end,
    [SceneEditorUIDef.shortcut.backpack_click_item] = function(eventName, param)
      if param.clientId then
        local curIdx = param.clientId - SHORTCUT_START_INDEX_EDIT - 1
        self:UpdateShortcut(curIdx)
        self.view.afterBlinkHideCheck = true
        self.view:RegisterItemBlink(curIdx)
        self.view:RegisterFlyItem(self.model.data.curSelectBackpackItemParam, curIdx)
      end
    end,
    [SceneEditorResourceDef.event.refresh_listview_red] = function(eventName, param)
      self.view:RefreshBackPackBtnRedTag()
    end,
    [SceneEditorUIDef.shortcut.show_check_state] = function(eventName, param)
      self.showCheckState = true
    end
  }
  return switch
end

function SceneEditorShortcutCtrl:surviveBtnClick(obj, context)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_survive)
end

function SceneEditorShortcutCtrl:storageBtnClick(obj, context)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_storage)
end

function SceneEditorShortcutCtrl:OnListScroll(obj, context)
  if not self.listTouchScrolling then
    self.listTouchScrolling = true
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.list_scroll_start)
  end
end

function SceneEditorShortcutCtrl:OnListScrollEnd(obj, context)
  self.view:SetListRollingState(false)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.list_scroll_end)
  if self.listTouchScrolling then
    self.listTouchScrolling = false
  end
end

function SceneEditorShortcutCtrl:OnShortcutListTouchBeign(obj, context)
  self.listTouchBeginX = context:getInput():getX()
  self.listPrevTouchPosX = self.listTouchBeginX
  self.listTouchBeginPage = self.view.listController:getSelectedIndex()
  print("shortcutList Touch Begin " .. self.listTouchBeginPage .. " " .. self.listTouchBeginX)
  context:captureTouch()
end

function SceneEditorShortcutCtrl:OnShortcutListTouchMove(obj, context)
  local curTouchPosX = context:getInput():getX()
  local curPage = self.view.listController:getSelectedIndex()
  local totalMoveX = curTouchPosX - self.listTouchBeginX
  local deltaMoveX = curTouchPosX - self.listPrevTouchPosX
  local listWidth = self.view.widgets.shortcutList:getWidth()
  self.listPrevTouchPosX = curTouchPosX
  if self.listTouchBeginPage ~= curPage then
    self.listTouchBeginPage = curPage
    self.listTouchBeginX = curTouchPosX
    print("shortcutList Touch Move " .. curPage .. " " .. curTouchPosX)
    return
  end
  print("shortcutList Touch Move deltaX " .. deltaMoveX)
  local rate = 0.3
  if GetClientInfo():isMobile() then
    rate = 0.1
  end
  if math.abs(deltaMoveX) > 100 then
    rate = 0.6
  end
  local XPosMax = listWidth * rate
  local isChanged = false
  local deltaPage = 1
  local restorePage = 0
  if curPage <= 0 and totalMoveX >= XPosMax then
    isChanged = true
    deltaPage = -1
    restorePage = 0
  elseif curPage >= self.model.data.maxPageNum - 1 and totalMoveX <= -XPosMax then
    isChanged = true
    deltaPage = 1
    restorePage = 2
  end
  if isChanged then
    print("shortcutList Touch Move " .. curPage .. " " .. curTouchPosX)
    local scrollPane = self.view.widgets.shortcutList:getScrollPane()
    if scrollPane then
      scrollPane:cancelDragging()
      scrollPane:restoreContainer(restorePage)
    end
    context:uncaptureTouch()
    self:ScrollList(deltaPage)
    local standby2 = self:GetStandbySceneParam()
    if deltaPage < 0 then
      GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "ShortcutPage", "click", {standby1 = 1, standby2 = standby2})
    else
      GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "ShortcutPage", "click", {standby1 = 2, standby2 = standby2})
    end
    self.listTouchBeginPage = curPage
    self.listTouchBeginX = curTouchPosX
    print("shortcut touchmove changed try uncpature")
  end
end

function SceneEditorShortcutCtrl:UpdateShortcut(curIdx)
  print("SceneEditorShortcutCtrl:UpdateShortcut", curIdx)
  if CurMainPlayer then
    CurMainPlayer:setCurShortcut(curIdx)
  end
end

function SceneEditorShortcutCtrl:ToggleGameMode(isEditing)
  if not isEditing then
    self:UpdateShortcut(self.model.data.curCheckedItemId % 8)
    if ClientBackpack then
      local grid_idx = self.model.data.onePageItemNum * self.view.listController:getSelectedIndex()
      grid_idx = grid_idx + SHORTCUT_START_INDEX_EDIT
      ClientBackpack:copyCurShotcutToOldEdit(grid_idx, grid_idx + self.model.data.onePageItemNum - 1)
    end
  end
end

function SceneEditorShortcutCtrl:RefreshAll()
  local curIdx = 0
  if CurMainPlayer then
    curIdx = CurMainPlayer:getCurShortcut()
  end
  self.view:RefreshItemBtnAll(self.model:GetNum())
  local pageIndex = math.floor(curIdx / self.model.data.onePageItemNum)
  self.view.widgets.shortcutList:scrollToView(self.model.data.onePageItemNum * pageIndex, false)
  self:UpdateShortcut(curIdx)
  self.view:SetListRollingState(false)
end

function SceneEditorShortcutCtrl:UpdateShorcutForResourcePoolAccelKey(curIdx)
  if self.model.data.curShortcutState ~= self.model.data.shortcutState.SS_BACKPACK then
    return
  end
  local srcindex = curIdx + SHORTCUT_START_INDEX_EDIT
  local itemId = self.model.data.resourcePoolMouseEnterItemID
  local param = self.model.data.resourcePoolMouseEnterParam
  if not itemId then
    return
  end
  local itemDef = ItemDefCsv:get(itemId)
  if not itemDef then
    return
  end
  if itemDef.UnlockFlag > 0 then
    local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
    if not unlock then
      ShowItemUnLockTips(hasUnlockInfo)
      return
    end
  end
  if CurMainPlayer then
    local new_blockid, new_blockdata
    if IsDyeableBlockLua(itemId) then
      color = GetInst("ResourceLibDataManager"):GetBlockCacheColor(itemId)
      new_blockid, new_blockdata = Color2BlockInfo(color, itemId)
      CurMainPlayer:setItemWithoutLimit(new_blockid, srcindex, 1, tostring(new_blockdata))
    else
      CurMainPlayer:setItem(itemId, srcindex)
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ResourceBagEvent.clear_check_item)
    self.prevSelectedGrid = -1
  end
  if param and param.itemData and param.startPos then
    self.view:RegisterFlyItem(param, curIdx)
  end
  self.shouldBlinkItem = true
  self.afterBlinkHideCheck = true
  if not self.BlinkCount then
    self.BlinkCount = 2
  else
    self.BlinkCount = self.BlinkCount + 2
  end
end

function SceneEditorShortcutCtrl:PutItems2CurShotcutEdit(items)
  if type(items) ~= "table" or #items <= 0 or 8 < #items then
    return
  end
  local vectorItems = std.vector_int_()
  for index, value in ipairs(items) do
    vectorItems:push_back(value)
  end
  if ClientBackpack then
    local grid_idx = self.model.data.onePageItemNum * self.view.listController:getSelectedIndex()
    grid_idx = grid_idx + SHORTCUT_START_INDEX_EDIT
    local toIndex = grid_idx + self.model.data.onePageItemNum - 1
    ClientBackpack:insertItemsToCurShotcutEdit(grid_idx, toIndex, vectorItems)
    return grid_idx
  end
end

function SceneEditorShortcutCtrl:OnItemClicked(curIdx)
  self:UpdateShortcut(curIdx)
end

function SceneEditorShortcutCtrl:ProcessItemSwap(gridIndex)
  if self.prevSelectedGrid and self.prevSelectedGrid >= 0 then
    local prevItemId = ClientBackpack:getGridItem(self.prevSelectedGrid)
    local curItemId = ClientBackpack:getGridItem(gridIndex)
    if prevItemId <= 0 and curItemId <= 0 then
      self.prevSelectedGrid = gridIndex
      return
    else
      CurMainPlayer:swapItem(self.prevSelectedGrid, gridIndex)
      if 0 < prevItemId and self.prevSelectedGrid ~= gridIndex then
        self.view:RegisterFlyItemShortcut(self.prevSelectedGrid - SHORTCUT_START_INDEX_EDIT, gridIndex - SHORTCUT_START_INDEX_EDIT)
      end
      self:ClearState()
      self.HideNextCheck = true
    end
  else
    self.prevSelectedGrid = gridIndex
    self.view:UpdateCheckState(true)
  end
end

function SceneEditorShortcutCtrl:GetCurAddEmptyItemIndex()
  return self.model.data.curShowAddEmptyItemIndex
end

function SceneEditorShortcutCtrl:SetCurAddEmptyItemIndex(idx)
  self.model.data.curShowAddEmptyItemIndex = idx
end

function SceneEditorShortcutCtrl:GetCurSelectBackpackItemId()
  local itemId = self.model.data.curSelectBackpackItemId
  self.model.data.curSelectBackpackItemId = nil
  return itemId
end

function SceneEditorShortcutCtrl:OnKeyboardNumberPressed(code, isCtrl)
  if isCtrl then
    local curToolType = UGCModeMgr:GetToolType()
    if curToolType == UGCTOOLTYPE_SELECTSINGLE or curToolType == UGCTOOLTYPE_SELECTMULTIPLE then
      return
    end
    local curIdx = self.model:PageNumClamp(code - 1)
    local tempIdx = curIdx
    local pageIndex = self.view.pageController:getSelectedIndex()
    self:ScrollList(curIdx - pageIndex)
    self.view:SetListRollingState(false)
    standReportEvent(5003, "MAIN_EDITING_PLACEMENT_SHORTCUTBAR", "Slider", "click", {
      slot = tempIdx + 1,
      standby1 = 2
    })
  else
    local curIdx = self.view.pageController:getSelectedIndex() * self.model.data.onePageItemNum
    curIdx = curIdx + code - 1
    self:OnItemClicked(curIdx)
    self:UpdateShorcutForResourcePoolAccelKey(curIdx)
    local isBackpackShown = 1
    if self.model.data.curShortcutState == self.model.data.shortcutState.SS_BACKPACK then
      isBackpackShown = 2
    end
    standReportEvent(5003, "MAIN_EDITING_PLACEMENT_SHORTCUTBAR", "Shortcut", "click", {
      slot = curIdx + 1,
      standby1 = 2,
      standby2 = isBackpackShown
    })
    local grid_index = curIdx + SHORTCUT_START_INDEX_EDIT
    local index
    if ClientBackpack:getGridNum(grid_index) == 0 then
      index = grid_index + 1
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.show_add_empty_item, {index = index})
  end
end

function SceneEditorShortcutCtrl:IsBackpackShown()
  local bagMainCtrl = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
  if bagMainCtrl and bagMainCtrl:IsBagShown() then
    return true
  end
  return false
end

function SceneEditorShortcutCtrl:OnKeyDown(keyCode, isDown, isCtrlDown)
  local curToolType = UGCModeMgr:GetToolType()
  if curToolType == UGCTOOLTYPE_TERRAINBRUSH or curToolType == UGCTOOLTYPE_TERRAINAREA or curToolType == UGCTOOLTYPE_OBJECT then
    return
  end
  if GetInst("MiniUIManager"):IsShown("main_player_free") then
    return
  end
  if not self.view.root:isVisible() then
    return
  end
  local leftCode = GetGameInfo():GetGameHotkey("ShortcutLeftKey")
  if leftCode < 0 then
    leftCode = InputKeyCode.SDLK_q
  end
  local rightCode = GetGameInfo():GetGameHotkey("ShortcutRightKey")
  if rightCode < 0 then
    rightCode = InputKeyCode.SDLK_e
  end
  local pageIndex = self.view.listController:getSelectedIndex()
  local isQEDown = false
  if keyCode == leftCode then
    pageIndex = pageIndex - 1
    if pageIndex < 0 then
      pageIndex = self.model.data.maxPageNum - 1
    end
    isQEDown = true
    local standby2 = self:GetStandbySceneParam()
    GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "ShortcutPage", "click", {standby1 = 1, standby2 = standby2})
  elseif keyCode == rightCode then
    pageIndex = pageIndex + 1
    if pageIndex >= self.model.data.maxPageNum then
      pageIndex = 0
    end
    isQEDown = true
    local standby2 = self:GetStandbySceneParam()
    GetInst("UGCCommon"):UGCStandReportEvent("5005", "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE", "ShortcutPage", "click", {standby1 = 2, standby2 = standby2})
  end
  if isQEDown then
    self.view.listController:setSelectedIndex(pageIndex, true)
    local clampCheckedItemId = self.model.data.curCheckedItemId % self.model.data.onePageItemNum
    local curIdx = pageIndex * self.model.data.onePageItemNum + clampCheckedItemId
    self:OnItemClicked(curIdx)
  end
  if keyCode >= InputKeyCode.SDLK_1 and keyCode <= InputKeyCode.SDLK_8 then
    self:OnKeyboardNumberPressed(keyCode - InputKeyCode.SDLK_0, isCtrlDown)
  elseif keyCode >= InputKeyCode.SDLK_KP1 and keyCode <= InputKeyCode.SDLK_KP8 then
    self:OnKeyboardNumberPressed(keyCode - InputKeyCode.SDLK_KP0, isCtrlDown)
  elseif InputKeyCode.SDLK_c == keyCode then
  end
end

function SceneEditorShortcutCtrl:SetFlyItem(flyItem)
  self.view:SetFlyItem(flyItem)
end

function SceneEditorShortcutCtrl:RegisterKeyDownUpdate()
  self:UnRegisterKeyDownUpdate()
  local dtime = 0
  self.keyDownHandle = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    dtime = dtime + 0.05
    self:OnKeyDownUpdate(dtime)
  end, 0.05, -1, 0.05, false)
end

function SceneEditorShortcutCtrl:UnRegisterKeyDownUpdate()
  if self.keyDownHandle then
    GetInst("MiniUIScheduler"):unreg(self.keyDownHandle)
  end
  self.keyDownHandle = nil
end

function SceneEditorShortcutCtrl:OnKeyDownUpdate(dtime)
  if 0.01 <= dtime then
    self:UnRegisterKeyDownUpdate()
  end
end

function SceneEditorShortcutCtrl:ClearState()
  self.prevSelectedGrid = -1
  self.view:UpdateCheckState(false)
  self.model.data.curSelectBackpackItemParam = nil
end

function SceneEditorShortcutCtrl:GetStandbySceneParam()
  local standby = 1
  if self.model.data.curShortcutState == self.model.data.shortcutState.SS_BACKPACK then
    standby = 2
  end
  return standby
end

function SceneEditorShortcutCtrl:ScrollList(deltaPage)
  self.view:ScrollList(deltaPage, self.model.data.maxPageNum, true)
  local pageIndex = self.view.pageController:getSelectedIndex()
  local clampCheckedItemId = self.model.data.curCheckedItemId % self.model.data.onePageItemNum
  local curItemId = self.model.data.onePageItemNum * pageIndex + clampCheckedItemId
  self:OnItemClicked(curItemId)
end

function SceneEditorShortcutCtrl:RestoreOpenBagState()
  self.model.data.curShortcutState = self.model.data.shortcutState.SS_BACKPACK
end
