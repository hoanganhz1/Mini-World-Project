local VehicleAssemblyCtrl = Class("VehicleAssemblyCtrl", ClassList.UIBaseCtrl)

function VehicleAssemblyCtrl:Create(param)
  return ClassList.VehicleAssemblyCtrl.new(param)
end

function VehicleAssemblyCtrl:Init(param)
  self.super:Init(param)
end

function VehicleAssemblyCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.widgets = self.view.widgets
  self:RegisterEvents()
end

function VehicleAssemblyCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  if param then
    self.isLock = param.isLock
  end
  self:RefreshEdit()
end

function VehicleAssemblyCtrl:Reset()
  self.super:Reset()
  self:UnRegisterEnterUpdate()
  self.savedAttribinfo = nil
  ShowMainFrame()
end

function VehicleAssemblyCtrl:RefreshEdit()
  local isShownTips = GetInst("MiniUIManager"):IsShown("VehicleAssemblyTipsAutoGen")
  HideAllFrameMiniUI("VehicleAssemblyAutoGen", true)
  self.view:Refresh()
  self:UpdateAttribPanel()
  self:UpdatePageState(1)
  if isShownTips then
    GetInst("MiniUIManager"):ShowUI("VehicleAssemblyTipsAutoGen")
  end
end

function VehicleAssemblyCtrl:onRemove()
  self:UnRegisterEvents()
end

function VehicleAssemblyCtrl:GetEvents()
  local events = {}
  return events
end

function VehicleAssemblyCtrl:RegisterEvents()
  self.evKeyEditCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.editCloseBtn, UIEventType_Click, function(obj, context)
    if self.OnEditCloseBtnClicked then
      self:OnEditCloseBtnClicked()
    end
  end)
  self.evKeyHelpBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.helpBtn, UIEventType_Click, function(obj, context)
    if self.OnHelpBtnClick then
      self:OnHelpBtnClick()
    end
  end)
  self.evKeyHelpCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.helpCloseBtn, UIEventType_Click, function(obj, context)
    if self.OnHelpCloseBtnClick then
      self:OnHelpCloseBtnClick()
    end
  end)
  self.evKeyHelpBoxCompScroll = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.helpBoxComp, UIEventType_Scroll, function(obj, context)
    if self.OnHelpBoxCompScroll then
      self:OnHelpBoxCompScroll(obj, context)
    end
  end)
  self.evKeyConfirmBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.confirmBtn, UIEventType_Click, function(obj, context)
    if self.OnConfirmBtnClick then
      self:OnConfirmBtnClick()
    end
  end)
  self.evKeyLoadListItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.loadItemList, UIEventType_ClickItem, function(obj, context)
    if self.OnLoadListItemClicked then
      self:OnLoadListItemClicked(context)
    end
  end)
  self.evKeyLoadItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.loadItem, UIEventType_Click, function(obj, context)
    if self.OnLoadItemClicked then
      self:OnLoadItemClicked(obj)
    end
  end)
  self.evKeyLoadItemMouseEnter = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.loadItem, UIEventType_RollOver, function(obj, context)
    if self.OnLoadListItemMouseEnter then
      self:OnLoadListItemMouseEnter(obj)
    end
  end)
  self.evKeyLoadItemMouseLeave = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.loadItem, UIEventType_RollOut, function(obj, context)
    if self.OnLoadListItemMouseLeave then
      self:OnLoadListItemMouseLeave()
    end
  end)
  self.evKeyEditTabListItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.editTabList, UIEventType_ClickItem, function(obj, context)
    if self.OnEditTabListItemClicked then
      self:OnEditTabListItemClicked(context)
    end
  end)
  self:RegisterGameEvents()
end

function VehicleAssemblyCtrl:RegisterGameEvents()
  if not self.evKeyBackPackChange then
    self.evKeyBackPackChange = SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
      NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
      local arg1 = GameEventType.BackPackChange
      self:OnGameEvent(arg1)
    end)
  end
  if not self.evKeyBackPackChangeEdit then
    self.evKeyBackPackChangeEdit = SubscribeGameEvent(nil, GameEventType.BackPackChangeEdit, function(context)
      NewEventBridgeOldEvent(GameEventType.BackPackChangeEdit, context)
      local arg1 = GameEventType.BackPackChangeEdit
      self:OnGameEvent(arg1)
    end)
  end
end

function VehicleAssemblyCtrl:OnGameEvent(eventName)
  if eventName == "GE_BACKPACK_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local grid_index = ge.body.backpack.grid_index
    Log("VehicleFrame_OnEvent: grid_index = " .. grid_index)
    if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1008 then
      self:UpdateBackPackModels()
    elseif grid_index >= VEHICLE_START_INDEX and grid_index < VEHICLE_START_INDEX + 1 then
      self:UpdateChooseModel(grid_index)
    end
  elseif eventName == "GE_BACKPACK_CHANGE_EDIT" then
    local ge = GameEventQue:getCurEvent()
    local grid_index = ge.body.backpack.grid_index
    self:UpdateBackPackModels()
  end
end

function VehicleAssemblyCtrl:UnRegisterEvents()
  if self.evKeyLoadListItemClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.loadItemList, self.evKeyLoadListItemClicked)
    self.evKeyLoadListItemClicked = nil
  end
  if self.evKeyLoadItemMouseEnter then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.loadItem, self.evKeyLoadItemMouseEnter)
    self.evKeyLoadItemMouseEnter = nil
  end
  if self.evKeyLoadItemMouseLeave then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.loadItem, self.evKeyLoadItemMouseLeave)
    self.evKeyLoadItemMouseLeave = nil
  end
  if self.evKeyConfirmBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.confirmBtn, self.evKeyConfirmBtnClicked)
    self.evKeyConfirmBtnClicked = nil
  end
  if self.evKeyHelpBoxCompScroll then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.helpBoxComp, self.evKeyHelpBoxCompScroll)
    self.evKeyHelpBoxCompScroll = nil
  end
  if self.evKeyHelpCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.helpCloseBtn, self.evKeyHelpCloseBtnClicked)
    self.evKeyHelpCloseBtnClicked = nil
  end
  if self.evKeyHelpBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.helpBtn, self.evKeyHelpBtnClicked)
    self.evKeyHelpBtnClicked = nil
  end
  if self.evKeyEditCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.editCloseBtn, self.evKeyEditCloseBtnClicked)
    self.evKeyEditCloseBtnClicked = nil
  end
  for i = 1, self.model.VEHICLE_GRID_MAX do
    local vehicleItem = self.widgets.loadItemList:getChildAt(i - 1)
    local vehicleItemIcon = vehicleItem:getChild("loader_item")
    if GetClientInfo():isPC() then
      if vehicleItem.mouseEnterKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(vehicleItem, vehicleItem.mouseEnterKey)
        vehicleItem.mouseEnterKey = nil
      end
      if vehicleItem.mouseLeaveKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(vehicleItem, vehicleItem.mouseLeaveKey)
        vehicleItem.mouseLeaveKey = nil
      end
    end
  end
  self:UnRegisterGameEvents()
end

function VehicleAssemblyCtrl:UnRegisterGameEvents()
  if self.evKeyBackPackChange then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self.evKeyBackPackChange)
    self.evKeyBackPackChange = nil
  end
  if self.evKeyBackPackChangeEdit then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChangeEdit, self.evKeyBackPackChangeEdit)
    self.evKeyBackPackChangeEdit = nil
  end
end

function VehicleAssemblyCtrl:OnEditCloseBtnClicked()
  self.view:SetHelpFrameVisible(false)
  self.view:SetVisible(false)
  GetInst("MiniUIManager"):CloseUI("VehicleAssemblyAutoGen")
end

function VehicleAssemblyCtrl:UpdatePageState(index)
  if index < 1 or index > #self.model.labelInfo then
    return
  end
  if self.view.panelStateController then
    self.view.panelStateController:setSelectedIndex(index - 1)
    self.widgets.confirmBtn:setText(self.model.labelInfo[index])
  end
end

function VehicleAssemblyCtrl:UpdateAttribPanel()
  local CurSelectTypeIdx = self.view.panelStateController and self.view.panelStateController:getSelectedIndex() + 1 or -1
  if CurSelectTypeIdx == 1 then
    self.widgets.confirmBtn:setTouchable(true)
    self.widgets.confirmBtn:setGrayed(false)
    self.widgets.warnText:setVisible(false)
    if self.savedAttribinfo then
      self:ShowWorkshopVehicleInfo(self.savedAttribinfo)
    end
  elseif CurSelectTypeIdx == 2 then
    local name = self.widgets.loadItemName
    local grid = CurMainPlayer:getBackPack():index2Grid(VEHICLE_START_INDEX)
    name:setText("")
    if grid then
      local data = JSON:decode(grid:getUserdataStr())
      if data and data.itemname and data.itemname ~= "" then
        name:setText(data.itemname)
      end
    end
    self:UpdateBackPackModels()
    if OpenContainer then
      OpenContainer:preVehicleBlock()
    end
  end
end

function VehicleAssemblyCtrl:UpdateBackPackModels(...)
  local t_vehicle = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local itemdef = ItemDefCsv:get(itemId)
    if itemdef and itemdef.Type == ITEM_TYPE_VEHICLE then
      table.insert(t_vehicle, grid_index)
    end
  end
  local shortcutNum = 8
  if IsUGCEditing() then
    shortcutNum = 24
  end
  for i = 1, shortcutNum do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local itemdef = ItemDefCsv:get(itemId)
    if itemdef and itemdef.Type == ITEM_TYPE_VEHICLE then
      table.insert(t_vehicle, grid_index)
    end
  end
  for i = 1, self.model.VEHICLE_GRID_MAX do
    local vehicleItem = self.widgets.loadItemList:getChildAt(i - 1)
    local vehicleItemIcon = vehicleItem:getChild("loader_item")
    if i <= #t_vehicle then
      vehicleItem:setCustomData({
        grid_index = t_vehicle[i]
      })
      local itemid = ClientBackpack:getGridItem(t_vehicle[i])
      local gridUserDataStr = ClientBackpack:getGridUserdataStr(t_vehicle[i])
      if 0 < itemid then
        vehicleItemIcon:setVisible(true)
        MiniuiSetItemIcon(itemid, vehicleItemIcon, gridUserDataStr)
        if GetClientInfo():isPC() then
          if vehicleItem.mouseEnterKey then
            GetInst("MiniUIEventDispatcher"):removeEventListener(vehicleItem, vehicleItem.mouseEnterKey)
            vehicleItem.mouseEnterKey = nil
          end
          if vehicleItem.mouseLeaveKey then
            GetInst("MiniUIEventDispatcher"):removeEventListener(vehicleItem, vehicleItem.mouseLeaveKey)
            vehicleItem.mouseLeaveKey = nil
          end
          vehicleItem.mouseEnterKey = GetInst("MiniUIEventDispatcher"):addEventListener(vehicleItem, UIEventType_RollOver, function(obj, context)
            self:OnLoadListItemMouseEnter(obj)
          end)
          vehicleItem.mouseLeaveKey = GetInst("MiniUIEventDispatcher"):addEventListener(vehicleItem, UIEventType_RollOut, function(obj, context)
            self:OnLoadListItemMouseLeave()
          end)
        end
      else
        vehicleItemIcon:setVisible(false)
      end
    else
      vehicleItemIcon:setVisible(false)
      vehicleItem:setCustomData({grid_index = 0})
    end
  end
end

function VehicleAssemblyCtrl:UpdateChooseModel(grid_index)
  local vehicleItem = self.widgets.loadItem
  local vehicleItemIcon = vehicleItem:getChild("loader_item")
  local itemid = ClientBackpack:getGridItem(grid_index)
  local gridUserDataStr = ClientBackpack:getGridUserdataStr(grid_index)
  if 0 < itemid then
    vehicleItemIcon:setVisible(true)
    MiniuiSetItemIcon(itemid, vehicleItemIcon, gridUserDataStr)
  else
    vehicleItemIcon:setVisible(false)
  end
end

function VehicleAssemblyCtrl:OnHelpBtnClick(...)
  self.view:SetHelpFrameVisible(true)
  local scroll = self.widgets.helpBoxComp:getScrollPane()
  scroll:scrollTop()
  self.widgets.helpTipsTex:setVisible(true)
end

function VehicleAssemblyCtrl:OnHelpCloseBtnClick()
  self.view:SetHelpFrameVisible(false)
end

function VehicleAssemblyCtrl:OnHelpBoxCompScroll(obj, context)
  local visible = false
  local scroll = self.widgets.helpBoxComp:getScrollPane()
  local height = scroll:getContentSize().height - scroll:getViewSize().height
  if height < 0 then
    visible = false
  end
  local space = height - scroll:getPosY()
  if 0 < space then
    visible = true
  else
    visible = false
  end
  if self.widgets.helpTipsTex:isVisible() ~= visible then
    self.widgets.helpTipsTex:setVisible(visible)
  end
end

function VehicleAssemblyCtrl:ShowPreVehicleAttrib(attinfo)
  if not attinfo then
    return
  end
  local hp = self.widgets.hpText
  local elec = self.widgets.elecText
  local weight = self.widgets.weightText
  local block = self.widgets.blockText
  local attinfolist = split(attinfo, "|")
  if #attinfolist < 6 then
    return
  end
  print("enter here ShowPreVehicleAttrib " .. attinfo)
  hp:setText(attinfolist[1])
  block:setText(attinfolist[2])
  local weight_show = tostring(tonumber(attinfolist[3]) * _G.vehicle_config.mass_display_ratio)
  weight:setText(weight_show .. GetS(12016))
  elec:setText(attinfolist[5] .. "/" .. attinfolist[4])
  local isCanPort = tonumber(attinfolist[6]) == 0 and true or false
  print("isCanPort", isCanPort)
  if isCanPort then
    self.widgets.confirmBtn:setTouchable(true)
    self.widgets.confirmBtn:setGrayed(false)
    self.widgets.warnText:setVisible(false)
  else
    self.widgets.confirmBtn:setTouchable(false)
    self.widgets.confirmBtn:setGrayed(true)
    self.widgets.warnText:setVisible(true)
  end
end

function VehicleAssemblyCtrl:OnConfirmBtnClick()
  local CurSelectTypeIdx = self.view.panelStateController and self.view.panelStateController:getSelectedIndex() + 1 or -1
  if CurSelectTypeIdx == 1 then
    local worldType = 0
    if ClientCurGame:isInGame() then
      local desc = AccountManager:getCurWorldDesc()
      if desc then
        worldType = desc.worldtype
      end
    end
    if self.isLock == true then
      ShowGameTips(GetS(12027))
      statisticsInGameToStr(52002, worldType, "0")
      return
    end
    local name = self.widgets.buildNameInput:getText()
    if CheckFilterString(name) then
      statisticsInGameToStr(52002, worldType, "2")
      ShowGameTips(GetS(121), 3)
      return
    end
    if 0 >= string.len(name) then
      name = ""
    end
    local desc = self.widgets.buildDescInput:getText()
    if CheckFilterString(desc) then
      statisticsInGameToStr(52002, worldType, "3")
      ShowGameTips(GetS(121), 3)
      return
    end
    if OpenContainer then
      local corenum = OpenContainer:getMachineAttribute(5, true)
      if corenum ~= 1 then
        if corenum < 1 then
          statisticsInGameToStr(52002, worldType, "4")
          ShowGameTips(GetS(12021), 3)
        elseif 1 < corenum then
          statisticsInGameToStr(52002, worldType, "5")
          ShowGameTips(GetS(12022), 3)
        end
        return
      end
      local iRet = OpenContainer:checkIfCanGenVehicle()
      if 0 <= iRet then
        local iType = math.floor(iRet / 1000)
        local iSubType = math.floor(iRet % 1000 / 10)
        local typeDef = DefMgr:getPhysicsPartsTypeDef(iType, iSubType)
        local str = ""
        if typeDef then
          str = GetS(typeDef.iStringId)
        end
        statisticsInGameToStr(52002, worldType, "6", tostring(typeDef.iStringId))
        ShowGameTips(str .. GetS(12026), 3)
        return
      end
    end
    if 0 >= string.len(desc) then
      desc = ""
    end
    local t_json = {name = name, desc = desc}
    local dataStr = JSON:encode(t_json)
    print("dataStr:", dataStr)
    if OpenContainer and CurMainPlayer then
      OpenContainer:MakeCustoModel(CurMainPlayer:getUin(), name, desc, 5)
      self.widgets.buildNameInput:setText("")
      self.widgets.buildDescInput:setText("")
      self:OnEditCloseBtnClicked()
    else
      if not OpenContainer then
        statisticsInGameToStr(52002, worldType, "7")
      end
      if not CurMainPlayer then
        statisticsInGameToStr(52002, worldType, "8")
      end
      Log("Error: OpenContainer or CurMainPlayer is nil")
    end
  elseif CurSelectTypeIdx == 2 then
    if self.isLock == true then
      ShowGameTips(GetS(12027))
      return
    end
    local itemId = ClientBackpack:getGridItem(VEHICLE_START_INDEX)
    if 0 < itemId and ItemDefCsv:get(itemId) then
      OpenContainer:buildVehicleBlock()
      self:OnEditCloseBtnClicked()
    else
      ShowGameTips(GetS(12024))
    end
  end
end

function VehicleAssemblyCtrl:OnLoadListItemClicked(context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  if not item then
    return
  end
  local data = item:getCustomData()
  if not data or not data.grid_index then
    return
  end
  local grid_index = data.grid_index
  if OpenContainer:getVehicleBuildInfo() then
    ShowGameTips(GetS(12027))
    return
  end
  if self.isLock == true then
    ShowGameTips(GetS(12027))
    return
  end
  local grid = CurMainPlayer:getBackPack():index2Grid(grid_index)
  local data = JSON:decode(grid:getUserdataStr())
  if data then
    print("vehicle data:", data)
    if data.itemname and data.itemname ~= "" then
      self.widgets.loadItemName:setText(data.itemname)
    else
      local itemDef = ItemDefCsv:get(10112)
      self.widgets.loadItemName:setText(itemDef.Name)
    end
  else
    self.widgets.loadItemName:setText("")
  end
  CurMainPlayer:swapItem(grid_index, VEHICLE_START_INDEX)
  OpenContainer:preVehicleBlock()
end

function VehicleAssemblyCtrl:OnLoadItemClicked(obj)
  local grid_index = VEHICLE_START_INDEX
  if OpenContainer:getVehicleBuildInfo() then
    ShowGameTips(GetS(12027))
    return
  end
  if self.isLock == true then
    ShowGameTips(GetS(12027))
    return
  end
  local itemId = ClientBackpack:getGridItem(grid_index)
  local num = ClientBackpack:getGridNum(grid_index)
  if itemId < 1 then
    return
  end
  if CurWorld:isGodMode() then
    local isFull = true
    local shortcutNum = 8
    if IsUGCEditing() then
      shortcutNum = 24
    end
    for i = 1, shortcutNum do
      local shortcut_index = ClientBackpack:getShortcutStartIndex() + i - 1
      if ClientBackpack:getGridItem(shortcut_index) == 0 then
        CurMainPlayer:moveItem(grid_index, shortcut_index, 1)
        SandboxLua.eventDispatcher:Emit(CurMainPlayer, "AddItem_SceneEditor", MNSandbox.SandboxContext():SetData_Number("itemId", itemId))
        isFull = false
        break
      end
    end
    if isFull == true then
      ShowGameTips(GetS(3245), 3)
      return
    end
  else
    BackPackAddItem(grid_index, 1, 1)
  end
  self.widgets.hpText:setText("0")
  self.widgets.elecText:setText("0/0")
  self.widgets.weightText:setText("0" .. GetS(12016))
  self.widgets.blockText:setText("0")
  self.widgets.loadItemName:setText("")
  OpenContainer:preVehicleBlock()
end

function VehicleAssemblyCtrl:OnEditTabListItemClicked()
  local idx = self.widgets.editTabList:getSelectedIndex() + 1
  self:UpdateAttribPanel()
  self:UpdatePageState(idx)
end

function VehicleAssemblyCtrl:SetBuildName(name)
  self.widgets.buildNameInput:setText(name)
end

function VehicleAssemblyCtrl:SetBuildDesc(desc)
  self.widgets.buildDescInput:setText(desc)
end

function VehicleAssemblyCtrl:ShowWorkshopVehicleInfo(attribinfo)
  if not self.savedAttribinfo or self.savedAttribinfo ~= attribinfo then
    self.savedAttribinfo = attribinfo
  end
  local attinfolist = split(attribinfo, "|")
  local vBlock = attinfolist[1]
  local vMass = tostring(tonumber(attinfolist[2]) * _G.vehicle_config.mass_display_ratio)
  local vPowerAdd = attinfolist[3]
  local vPowerUse = attinfolist[4]
  local vLife = attinfolist[5]
  local bCentroidShow = tonumber(attinfolist[6])
  self.widgets.hpText:setText(vLife)
  self.widgets.elecText:setText(vPowerUse .. "/" .. vPowerAdd)
  self.widgets.weightText:setText(vMass .. GetS(12016))
  self.widgets.blockText:setText(vBlock)
end

function VehicleAssemblyCtrl:OnLoadListItemMouseEnter(obj)
  local item = obj
  if not item then
    return
  end
  self:RegisterEnterUpdate(item)
end

function VehicleAssemblyCtrl:OnLoadListItemMouseLeave()
  self:UnRegisterEnterUpdate()
  self:HideMTipsInfo()
end

function VehicleAssemblyCtrl:UnRegisterEnterUpdate()
  if self.enterUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.enterUpdateHandle)
  end
  self.enterUpdateHandle = nil
end

function VehicleAssemblyCtrl:RegisterEnterUpdate(uiNode)
  if not uiNode then
    return
  end
  self:UnRegisterEnterUpdate()
  local dtime = 0
  self.enterUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    if not uiNode then
      self:UnRegisterEnterUpdate()
      return
    end
    dtime = dtime + 0.1
    if self.enterUpdateHandle then
      self:OnEnterUdpate_PC(dtime, uiNode)
    end
  end, 0.1, -1, 0.1, false)
end

function VehicleAssemblyCtrl:OnEnterUdpate_PC(dtime, uiNode)
  if 0.4 < dtime then
    if uiNode then
      local data = uiNode:getCustomData()
      if not data or not data.grid_index then
        return
      end
      local itemid = ClientBackpack:getGridItem(data.grid_index)
      self:SetMTipsInfo(data.grid_index, itemid)
    end
    self:UnRegisterEnterUpdate()
  end
end

function VehicleAssemblyCtrl:SetMTipsInfo(grid_index, itemId)
  local param = {
    id = itemId,
    index = grid_index,
    isOutSideCall = false,
    mousePx = 0,
    mousePy = 0,
    disableOperateUI = true
  }
  SetNewTips(param)
end

function VehicleAssemblyCtrl:HideMTipsInfo()
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
  end
end
