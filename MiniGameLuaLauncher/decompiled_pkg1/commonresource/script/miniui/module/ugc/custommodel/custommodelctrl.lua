local CustomModelCtrl = Class("CustomModelCtrl", ClassList.UIBaseCtrl)

function CustomModelCtrl:Create(param)
  return ClassList.CustomModelCtrl.new(param)
end

function CustomModelCtrl:Init(param)
  self.super:Init(param)
end

function CustomModelCtrl:Start()
  self.itemEventKeys = {}
  self:RegisterEvents()
  self:RegisterGameEvent()
  self.currentTabIdx = 1
  self.currentPluginIdx = 1
  self.customModelType = self.model.customModelType.noTab
  self.PLUGIN_NUM = 30
  self.pluginListData = nil
  self.cGrid_index = nil
  self.cItem = nil
end

function CustomModelCtrl:Refresh()
  self.super:Refresh()
  if self.model:GetIncomingParam().blockID and self.model:GetIncomingParam().blockID == ITEM_ITEMMODELCRAFT then
    self.customModelType = self.model.customModelType.tab
  else
    self.customModelType = self.model.customModelType.noTab
  end
  self:OnShow()
end

function CustomModelCtrl:Reset()
  self.super:Reset()
  self.model:ResetData()
end

function CustomModelCtrl:onRemove()
  self:UnRegisterGameEvent()
  self:UnRegisterEvents()
  self.model:ResetData()
  self.currentTabIdx = 1
  self.currentPluginIdx = 1
end

function CustomModelCtrl:RegisterEvents()
  if self.view.widgets.tabList then
    GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
      if self.TabListCellRenderer then
        self:TabListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_tablist_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tabList, UIEventType_ClickItem, function(obj, context)
      if self.TablistClickItem then
        self:TablistClickItem(obj, context)
      end
      context:stopPropagation()
    end)
  end
  if self.view.widgets.pluginList then
    GetInst("MiniUIComponents"):setCallback(self.view.widgets.pluginList, "GList.itemRenderer", function(comp, idx, obj)
      if self.PluginListCellRenderer then
        self:PluginListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_pluginList_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.pluginList, UIEventType_ClickItem, function(obj, context)
      if self.PluginListClickItem then
        self:PluginListClickItem(obj, context)
      end
      context:stopPropagation()
    end)
  end
  if self.view.widgets.closeBtn then
    self.click_closeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseUIWithCallBack()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.makeBtn then
    self.click_makeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.makeBtn, UIEventType_Click, function(obj, context)
      self:OnMakeBtnClick()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.outputItem then
    self.click_outputItem_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.outputItem, UIEventType_Click, function(obj, context)
      self:OnCreatedItemClick()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.inputName then
    self.click_inputName_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.inputName, UIEventType_LostFocus, function(obj, context)
      self:FilterString(self.view.widgets.inputName)
    end)
  end
  if self.view.widgets.inputDesc then
    self.click_inputDesc_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.inputDesc, UIEventType_LostFocus, function(obj, context)
      self:FilterString(self.view.widgets.inputDesc)
    end)
  end
  self:RegisterItemEvent(self.view.widgets.inputItem)
  self:RegisterItemEvent(self.view.widgets.outputItem)
end

function CustomModelCtrl:UnRegisterEvents()
  if self.view.widgets.closeBtn and self.click_closeBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.closeBtn, self.click_closeBtn_key)
    self.click_closeBtn_key = nil
  end
  if self.view.widgets.tabList and self.click_tablist_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.tabList, self.click_tablist_key)
    self.click_tablist_key = nil
  end
  if self.view.widgets.pluginList and self.click_pluginList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.pluginList, self.click_pluginList_key)
    self.click_pluginList_key = nil
  end
  if self.view.widgets.makeBtn and self.click_makeBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.makeBtn, self.click_makeBtn_key)
    self.click_makeBtn_key = nil
  end
  if self.view.widgets.inputName and self.click_inputName_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.inputName, self.click_inputName_key)
    self.click_inputName_key = nil
  end
  if self.view.widgets.inputDesc and self.click_inputDesc_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.inputDesc, self.click_inputDesc_key)
    self.click_inputDesc_key = nil
  end
  for key, value in pairs(self.itemEventKeys) do
    if value.rolloverKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(key, value.rolloverKey)
    end
    if value.rolloutKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(key, value.rolloutKey)
    end
    if value.touchBeginKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(key, value.touchBeginKey)
    end
    if value.touchEndKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(key, value.touchEndKey)
    end
  end
  self.itemEventKeys = {}
end

function CustomModelCtrl:RegisterGameEvent()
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
  if not self.evKeyBackPackAttribChange then
    self.evKeyBackPackAttribChange = SubscribeGameEvent(nil, GameEventType.BackPackAttribChange, function(context)
      NewEventBridgeOldEvent(GameEventType.BackPackAttribChange, context)
      local arg1 = GameEventType.BackPackAttribChange
      self:FGUIHandleEvent(arg1)
    end)
  end
end

function CustomModelCtrl:UnRegisterGameEvent()
  if self.evKeyBackPackChange then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self.evKeyBackPackChange)
    self.evKeyBackPackChange = nil
  end
  if self.evKeyBackPackChangeEdit then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChangeEdit, self.evKeyBackPackChangeEdit)
    self.evKeyBackPackChangeEdit = nil
  end
  if self.evKeyBackPackAttribChange then
    UnsubscribeGameEvent(nil, GameEventType.BackPackAttribChange, self.evKeyBackPackAttribChange)
    self.evKeyBackPackAttribChange = nil
  end
end

function CustomModelCtrl:FGUIHandleEvent(eventName)
  if eventName == "GE_BACKPACK_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local grid_index = ge.body.backpack.grid_index
    if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1008 then
      self:RefreshPluginList()
    elseif grid_index >= CUSTOMMODEL_START_INDEX and grid_index < CUSTOMMODEL_START_INDEX + 2 then
      self:RefreshMaterialItem(grid_index)
      self:RefreshCreatedItem(grid_index)
      self:SetMakeBtnEnable()
    end
  elseif eventName == "GE_BACKPACK_CHANGE_EDIT" then
    self:RefreshPluginList()
  elseif eventName == "GE_BACKPACK_ATTRIB_CHANGE" then
  end
end

function CustomModelCtrl:CloseUI()
  GetInst("MiniUIManager"):CloseUI("CustomModelAutoGen")
  self:OnHide()
end

function CustomModelCtrl:CloseUIWithCallBack()
  local cancelCallBack = self.model:GetIncomingParam().cancelCallBack
  if cancelCallBack then
    cancelCallBack()
  end
  self:CloseUI()
end

function CustomModelCtrl:OnMakeBtnClick()
  statisticsUIInGame(30021, EnterRoomType)
  local name = ""
  local desc = ""
  if self.view.widgets.inputName then
    name = self.view.widgets.inputName:getText()
  end
  if self.view.widgets.inputDesc then
    desc = self.view.widgets.inputDesc:getText()
  end
  local CurCustomType = 0
  if self.customModelType == self.model.customModelType.noTab then
    CurCustomType = 0
  elseif self.customModelType == self.model.customModelType.tab then
    CurCustomType = self.currentTabIdx
  end
  if OpenContainer and CurMainPlayer then
    OpenContainer:MakeCustoModel(CurMainPlayer:getUin(), name, desc, CurCustomType)
    reLoadBackPackDevDef = true
  end
  OnChangeResourceData()
end

function CustomModelCtrl:SetFrameStrataAndLevel(param)
  self.view:SetFrameStrataAndLevel(param)
end

function CustomModelCtrl:OnShow()
  HideAllFrameMiniUI("CustomModelAutoGen", true)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.blueprint_update_material)
  self:RefreshTabList()
  self:RefreshPluginList()
  self:RefreshMaterialItem(nil)
  self:RefreshCreatedItem(nil)
  self:SetMakeBtnEnable()
end

function CustomModelCtrl:OnHide()
  ShowMainFrame()
  UIFrameMgr:setCurEditBox(nil)
  CurMainPlayer:closeContainer()
end

function CustomModelCtrl:RefreshTabList()
  if self.customModelType == self.model.customModelType.noTab then
    if self.view.widgets.tabList then
      self.view.widgets.tabList:setVisible(false)
    end
  elseif self.customModelType == self.model.customModelType.tab then
    local tabListData = self.model.tabListData
    if self.view.widgets.tabList then
      self.view.widgets.tabList:setVisible(true)
      self.view.widgets.tabList:setNumItems(#tabListData)
      self.view.widgets.tabList:setSelectedIndex(0)
      self.currentTabIdx = 1
    end
  end
end

function CustomModelCtrl:TabListCellRenderer(comp, idx, obj)
  local cell = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local data = self.model.tabListData[index]
  if cell then
    local nameText = cell:getChild("lbl_name")
    if nameText and data and data.nameID then
      nameText:setText(GetS(data.nameID))
    end
    local nameSelectedText = cell:getChild("lbl_name_select")
    if nameSelectedText and data and data.nameID then
      nameSelectedText:setText(GetS(data.nameID))
    end
  end
end

function CustomModelCtrl:TablistClickItem(obj, context)
  if self.view.widgets.tabList then
    self.currentTabIdx = self.view.widgets.tabList:getSelectedIndex() + 1
  end
end

function CustomModelCtrl:RefreshPluginList()
  self.pluginListData = self.model:GetPluginListData()
  if self.view.widgets.pluginList then
    self.view.widgets.pluginList:setNumItems(self.PLUGIN_NUM)
    self.view.widgets.pluginList:setSelectedIndex(0)
  end
end

function CustomModelCtrl:PluginListCellRenderer(comp, idx, obj)
  local cell = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local grid_index
  if self.pluginListData and self.pluginListData[index] then
    grid_index = self.pluginListData[index]
    self:UpdateItem(cell, grid_index)
    cell:setCustomData(grid_index)
  elseif cell then
    local icon = cell:getChild("icon")
    local countText = cell:getChild("lbl_count")
    if icon and countText then
      countText:setVisible(false)
      icon:setVisible(false)
    end
    cell:setCustomData(-1)
  end
  self:RegisterItemEvent(cell)
end

function CustomModelCtrl:UpdateItem(cell, grid_index)
  if cell then
    local icon = cell:getChild("icon")
    local countText = cell:getChild("lbl_count")
    if icon and countText then
      countText:setVisible(false)
      icon:setVisible(false)
      if grid_index then
        local itemid = ClientBackpack:getGridItem(grid_index)
        if itemid and 0 < itemid then
          icon:setVisible(true)
          MiniuiSetItemIcon(itemid, icon)
        end
        local count = ClientBackpack:getGridNum(grid_index)
        if count and 1 < count then
          countText:setVisible(true)
          countText:setText(tostring(count))
        end
      end
    end
  end
end

function CustomModelCtrl:PluginListClickItem(obj, context)
  if self.view.widgets.pluginList then
    self.currentPluginIdx = self.view.widgets.pluginList:getSelectedIndex() + 1
    if self.pluginListData and self.pluginListData[self.currentPluginIdx] and CurMainPlayer and CurMainPlayer.swapItem then
      CurMainPlayer:swapItem(self.pluginListData[self.currentPluginIdx], CUSTOMMODEL_START_INDEX)
    end
  end
end

function CustomModelCtrl:RefreshMaterialItem(grid_index)
  if grid_index then
    if grid_index == 29000 then
      self:UpdateItem(self.view.widgets.inputItem, grid_index)
      self.view.widgets.inputItem:setCustomData(grid_index)
    end
  else
    self:UpdateItem(self.view.widgets.inputItem, CUSTOMMODEL_START_INDEX)
    self.view.widgets.inputItem:setCustomData(CUSTOMMODEL_START_INDEX)
  end
end

function CustomModelCtrl:RefreshCreatedItem(grid_index)
  if grid_index then
    if grid_index == 29001 then
      self:UpdateItem(self.view.widgets.outputItem, grid_index)
      self.view.widgets.outputItem:setCustomData(grid_index)
    end
  else
    self:UpdateItem(self.view.widgets.outputItem, CUSTOMMODEL_START_INDEX + 1)
    self.view.widgets.outputItem:setCustomData(CUSTOMMODEL_START_INDEX + 1)
  end
end

function CustomModelCtrl:OnCreatedItemClick()
  local grid_index = self.view.widgets.outputItem:getCustomData()
  if not grid_index then
    return
  end
  local itemId = ClientBackpack:getGridItem(grid_index)
  local num = ClientBackpack:getGridNum(grid_index)
  if itemId < 1 then
    return
  end
  if CurWorld and CurWorld:isGodMode() then
    local index = ClientBackpack:getEmptyShortcutIndex()
    if index ~= -1 then
      CurMainPlayer:moveItem(grid_index, index, 1)
      SandboxLua.eventDispatcher:Emit(CurMainPlayer, "AddItem_SceneEditor", MNSandbox.SandboxContext():SetData_Number("itemId", itemId))
      return
    end
    ShowGameTips(GetS(3245), 3)
  else
    BackPackAddItem(grid_index, num, 1)
  end
end

function CustomModelCtrl:FilterString(textComponent)
  if not textComponent then
    return
  end
  local text = DefMgr:filterString(textComponent:getText(), false)
  textComponent:setText(text)
end

function CustomModelCtrl:SetMakeBtnEnable()
  local itemid1 = ClientBackpack:getGridItem(CUSTOMMODEL_START_INDEX)
  local itemid2 = ClientBackpack:getGridItem(CUSTOMMODEL_START_INDEX + 1)
  if self.view.widgets.makeBtn then
    local name = self.view.widgets.makeBtn:getChild("lbl_name")
    if 0 ~= itemid1 and 0 == itemid2 then
      self.view.widgets.makeBtn:setGrayed(false)
      self.view.widgets.makeBtn:setTouchable(true)
      if name then
        name:setAlpha(1)
      end
    else
      self.view.widgets.makeBtn:setGrayed(true)
      self.view.widgets.makeBtn:setTouchable(false)
      if name then
        name:setAlpha(0.5)
      end
    end
  end
end

function CustomModelCtrl:RegisterItemEvent(node)
  if not node then
    return
  end
  if GetClientInfo():isPC() then
    if not self.itemEventKeys[node] then
      self.itemEventKeys[node] = {}
      self.itemEventKeys[node].rolloverKey = GetInst("MiniUIEventDispatcher"):addEventListener(node, UIEventType_RollOver, function(obj, context)
        self.MouseEnter = true
        self:OnMouseEnter_PC(context, node)
      end)
      self.itemEventKeys[node].rolloutKey = GetInst("MiniUIEventDispatcher"):addEventListener(node, UIEventType_RollOut, function(obj, context)
        self.MouseEnter = false
        self:OnMouseLeave_PC(context, node)
      end)
    else
      if not self.itemEventKeys[node].rolloverKey then
        self.itemEventKeys[node].rolloverKey = GetInst("MiniUIEventDispatcher"):addEventListener(node, UIEventType_RollOver, function(obj, context)
          self.MouseEnter = true
          self:OnMouseEnter_PC(context, node)
        end)
      end
      if not self.itemEventKeys[node].rolloutKey then
        self.itemEventKeys[node].rolloutKey = GetInst("MiniUIEventDispatcher"):addEventListener(node, UIEventType_RollOut, function(obj, context)
          self.MouseEnter = false
          self:OnMouseLeave_PC(context, node)
        end)
      end
    end
  elseif not self.itemEventKeys[node] then
    self.itemEventKeys[node] = {}
    self.itemEventKeys[node].touchBeginKey = GetInst("MiniUIEventDispatcher"):addEventListener(node, UIEventType_TouchBegin, function(obj, context)
      self:OnTouchBegin_Mobile(context, node)
    end)
    self.itemEventKeys[node].touchEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(node, UIEventType_TouchEnd, function(obj, context)
      self:OnTouchEnd_Mobile(context, node)
    end)
  else
    if not self.itemEventKeys[node].touchBeginKey then
      self.itemEventKeys[node].touchBeginKey = GetInst("MiniUIEventDispatcher"):addEventListener(node, UIEventType_TouchBegin, function(obj, context)
        self:OnTouchBegin_Mobile(context, node)
      end)
    end
    if not self.itemEventKeys[node].touchEndKey then
      self.itemEventKeys[node].touchEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(node, UIEventType_TouchEnd, function(obj, context)
        self:OnTouchEnd_Mobile(context, node)
      end)
    end
  end
end

function CustomModelCtrl:OnMouseEnter_PC(context, node)
  if getglobal("MItemTipsFrame"):GetClientID() > 0 then
    return
  end
  local grid_index
  if node then
    grid_index = node:getCustomData()
    self.cItem = node
    local OldUiTipsHackItem = getglobal("OldUITipsHackItem")
    if OldUiTipsHackItem then
      self:SetupOldUIAttribute(OldUiTipsHackItem)
    end
  end
  if grid_index and 0 <= grid_index then
    self.cGrid_index = grid_index
    self:RegisterEnterUpdate()
  end
end

function CustomModelCtrl:OnMouseLeave_PC(context, node)
  self:UnRegisterEnterUpdate()
  if getglobal("MItemTipsFrame"):GetClientID() > 0 then
    return
  end
  self.cGrid_index = nil
  self.cItem = nil
  HideMTipsInfo()
end

function CustomModelCtrl:OnEnterUdpate_PC(dtime)
  if 0.4 < dtime then
    if getglobal("MItemTipsFrame"):GetClientID() > 0 then
      return
    end
    local grid_index = self.cGrid_index
    if not grid_index or grid_index < 0 then
      return
    end
    self:SetMTipsInfo(grid_index, true, nil, 1)
    self:UnRegisterEnterUpdate()
  end
end

function CustomModelCtrl:OnTouchBegin_Mobile(context, node)
  local grid_index
  if node then
    grid_index = node:getCustomData()
    self.cItem = node
    local OldUiTipsHackItem = getglobal("OldUITipsHackItem")
    if OldUiTipsHackItem then
      self:SetupOldUIAttribute(OldUiTipsHackItem)
    end
  end
  if grid_index and 0 <= grid_index then
    self.cGrid_index = grid_index
    self:RegisterEnterUpdate()
  end
end

function CustomModelCtrl:OnTouchEnd_Mobile(context, node)
  self:UnRegisterEnterUpdate()
  self.cGrid_index = nil
  self.cItem = nil
end

function CustomModelCtrl:OnTouchUpdate_Mobile(dtime)
  local grid_index = self.cGrid_index
  if not grid_index or grid_index < 0 then
    return
  end
  local itemId = ClientBackpack:getGridItem(grid_index)
  if itemId <= 0 then
    return
  end
  if 0.6 < dtime then
    local tipsContent = GetS(652, ClientBackpack:getGridItemName(grid_index), ClientBackpack:getGridNum(grid_index))
    UpdateSimpleTipsFrame(tipsContent, 0)
    CurMainPlayer:discardItem(grid_index, ClientBackpack:getGridNum(grid_index))
    self.IsLongPressGrid = true
    self:UnRegisterEnterUpdate()
  end
end

function CustomModelCtrl:UnRegisterEnterUpdate()
  if self.enterUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.enterUpdateHandle)
  end
  self.enterUpdateHandle = nil
end

function CustomModelCtrl:RegisterEnterUpdate()
  if self.cItem == nil then
    return
  end
  self:UnRegisterEnterUpdate()
  local dtime = 0
  self.enterUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    self:OnEnterUdpate_PC(dtime)
  end, 0.1, -1, 0.1, false)
end

function CustomModelCtrl:SetMTipsInfo(grid_index, isLong, itemId, inttype)
  local OldUiTipsHackItem = getglobal("OldUITipsHackItem")
  if OldUiTipsHackItem then
    OldUiTipsHackItem:Show()
    self:SetupOldUIAttribute(OldUiTipsHackItem)
    OldUiTipsHackItem:SetClientID(-self.cGrid_index)
  end
  threadpool:work(function()
    threadpool:wait(0.01)
    getglobal("MItemTipsFrame"):SetClientUserData(0, inttype)
    SetMTipsInfo(grid_index, "OldUITipsHackItem", isLong, itemId)
  end)
end

function CustomModelCtrl:SetupOldUIAttribute(oldUI)
  if self.cItem == nil then
    return
  end
  local node_pos = self.cItem:localToGlobal({x = 0, y = 0})
  local x = node_pos.x
  local y = node_pos.y
  local width = self.cItem:getWidth()
  local height = self.cItem:getHeight()
  oldUI:SetPoint("topleft", "$parent", "topleft", x, y)
  oldUI:SetWidth(width)
  oldUI:SetHeight(height)
end
