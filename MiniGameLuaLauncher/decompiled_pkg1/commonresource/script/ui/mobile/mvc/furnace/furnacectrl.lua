local FurnaceCtrl = Class("FurnaceCtrl", ClassList.UIBaseCtrl)

function FurnaceCtrl:Create(param)
  return ClassList.FurnaceCtrl.new(param)
end

function FurnaceCtrl:Init(param)
  self.define.quality = {
    stone = 802,
    copper = 799,
    iron = 798
  }
  self.define.furnaceGridNum = 10
  self.define.MaterialGridNum = 28
  self.alphaV = 0
  self.isShowFire = false
  self.temLev = 1
  self.is_open = false
  self.curSelectFuelItem = nil
  self.curSelectGridIndex = nil
  self.quality = self.define.quality.stone
end

function FurnaceCtrl:Start()
  self.view:Init()
  self:AddGameEvent()
end

function FurnaceCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.BackPackChangeEdit, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChangeEdit, context)
    arg1 = GameEventType.BackPackChangeEdit
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.BackPackAttribChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackAttribChange, context)
    arg1 = GameEventType.BackPackAttribChange
    self:HandleEvent()
  end)
end

function FurnaceCtrl:Refresh()
  HideAllFrame("Furnace", true)
  if CurWorld:getOWID() == NewbieWorldId then
    local taskId = AccountManager:getCurNoviceGuideTask()
    if taskId == 18 then
      HideGuideFingerFrame()
    end
  end
  self.is_open = true
  self.alphaV = 0
  self.isShowFire = false
  self.view:SetFireAlpha(self.alphaV)
  self.view:UpdateBarStatus(1, 0)
  self.view:UpdateBarStatus(2, 0)
  self.view:UpdateBarStatus(4, 0)
  self.view:UpdateBarStatus(5, 0)
  self.curSelectFuelItem = nil
  self.curSelectGridIndex = nil
  local param = self.model:GetIncomingParam()
  self.quality = self.define.quality.stone
  if param and param.itemId and (param.itemId == self.define.quality.copper or param.itemId == self.define.quality.iron) then
    self.quality = param.itemId
  end
  self.view:Refresh(self.quality, param.itemId)
  self.temLev = OpenContainer:getAttrib(4) or 1
  self.view:SetThermometerLevByLev(self.temLev)
  self:UpdateResultItemShow(9000)
  self:UpdateFurnaceLeftFrame(true)
end

function FurnaceCtrl:Reset()
  self.is_open = false
  ShowMainFrame()
  CurMainPlayer:closeContainer()
  if not getglobal("EnchantFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  if CurWorld:getOWID() == NewbieWorldId then
    local taskId = AccountManager:getCurNoviceGuideTask()
    if taskId == 18 then
      ShowCurNoviceGuideTask()
    end
  end
end

function FurnaceCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function FurnaceCtrl:HandleEvent()
  if self.is_open == false then
    return
  end
  if arg1 == "GE_BACKPACK_ATTRIB_CHANGE" then
    local mtlV = OpenContainer:getAttrib(0)
    local heatV1 = OpenContainer:getAttrib(1)
    local heatV2 = OpenContainer:getAttrib(2)
    local heatV3 = OpenContainer:getAttrib(3)
    local temLev = OpenContainer:getAttrib(4)
    self.isShowFire = OpenContainer:getAttrib(5) == 1
    self.view:UpdateBarStatus(1, mtlV)
    self.view:UpdateBarStatus(2, heatV1)
    self.view:UpdateBarStatus(4, heatV2)
    self.view:UpdateBarStatus(5, heatV3)
    if self.temLev ~= temLev then
      self.temLev = temLev
      self.view:SetThermometerLevByLev(temLev)
    end
  end
  if arg1 == "GE_BACKPACK_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local grid_index = ge.body.backpack.grid_index
    if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1008 then
      self:UpdateFurnaceLeftFrame()
      if self.curSelectGridIndex == grid_index and self.curSelectFuelItem then
        local ft = self.curSelectFuelItem
        UpdateGridContent(ft.fuelItemIcon, ft.fuelItemNum, ft.fuelItemDurbkg, ft.fuelItemDurbar, grid_index)
        self.curSelectFuelItem = nil
        self.curSelectGridIndex = 0
      else
        self:UpdateFuelItemList(grid_index)
      end
    elseif grid_index >= FURNACE_START_INDEX and grid_index < FURNACE_START_INDEX + self.define.furnaceGridNum then
      self:UpdateFurnaceItemFrame(grid_index)
    end
  end
  if arg1 == "GE_BACKPACK_CHANGE_EDIT" then
    local ge = GameEventQue:getCurEvent()
    local grid_index = ge.body.backpack.grid_index
    local shortcutStartIdx = ClientBackpack:getShortcutStartIndex()
    if grid_index >= shortcutStartIdx and grid_index < shortcutStartIdx + 1000 then
      self:UpdateFurnaceLeftFrame()
      if self.curSelectGridIndex == grid_index and self.curSelectFuelItem then
        local ft = self.curSelectFuelItem
        UpdateGridContent(ft.fuelItemIcon, ft.fuelItemNum, ft.fuelItemDurbkg, ft.fuelItemDurbar, grid_index)
        self.curSelectFuelItem = nil
        self.curSelectGridIndex = 0
      else
        self:UpdateFuelItemList(grid_index)
      end
    end
  end
end

function FurnaceCtrl:UpdateFurnaceItemFrame(grid_index)
  local item = self.view:GetFurnaceItemList()[grid_index]
  if item then
    UpdateGridContent(item.icon, item.num, item.durbkg, item.durbar, grid_index)
  end
  self:UpdateResultItemShow(grid_index)
end

function FurnaceCtrl:UpdateResultItemShow(grid_index)
  if grid_index == 9000 then
    local itemId = ClientBackpack:getGridItem(grid_index)
    local def = DefMgr:getFurnaceDefByMaterialID(itemId)
    self.view:SetResultTxt(def)
    local hasResult = 0
    for i = 9002, 9009 do
      if i ~= 9003 and i ~= 9004 then
        local furnaceItem = self.view:GetFurnaceItemList()[i]
        if ClientBackpack:getGridItem(i) == 0 then
          if def then
            local result = def.Result
            if self.temLev == 2 then
              result = def.Result2
            elseif self.temLev == 3 then
              result = def.Result3
            end
            if result ~= 0 and result ~= hasResult then
              SetItemIcon(furnaceItem.icon, result)
              furnaceItem.icon:SetGray(true)
              furnaceItem.lack:Show()
            else
              furnaceItem.icon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
              furnaceItem.num:SetText("")
              furnaceItem.durbar:Hide()
              furnaceItem.lack:Hide()
            end
          else
            furnaceItem.icon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
            furnaceItem.num:SetText("")
            furnaceItem.durbar:Hide()
            furnaceItem.lack:Hide()
          end
          return
        else
          if def then
            local result = def.Result
            if self.temLev == 2 then
              result = def.Result2
            elseif self.temLev == 3 then
              result = def.Result3
            end
            if ClientBackpack:getGridItem(i) == result then
              hasResult = result
            end
          end
          furnaceItem.icon:SetGray(false)
          furnaceItem.lack:Hide()
        end
      end
    end
  end
end

function FurnaceCtrl:FurnaceThermometerBtn_OnClick()
  local value = 100 - this:GetValue()
  local lev = 1
  if self.quality == self.define.quality.stone then
    lev = 1
    if 45 < value then
      ShowGameTips(GetS(2081))
    end
  elseif self.quality == self.define.quality.copper then
    if value < 55 then
      lev = 1
    elseif value < 90 and 55 <= value then
      lev = 2
    else
      ShowGameTips(GetS(2081))
    end
  elseif self.quality == self.define.quality.iron then
    if value < 55 then
      lev = 1
    elseif value < 90 and 55 <= value then
      lev = 2
    elseif 90 <= value then
      lev = 3
    end
  end
  self.view:SetThermometerLevByLev(lev)
  if self.temLev == lev then
    return
  end
  self.temLev = lev
  local num1 = ClientBackpack:getGridItem(9001) > 0 and 1 or 0
  local num2 = 0 < ClientBackpack:getGridItem(9003) and 1 or 0
  local num3 = 0 < ClientBackpack:getGridItem(9004) and 1 or 0
  local itemId = ClientBackpack:getGridItem(9000)
  local def = DefMgr:getFurnaceDefByMaterialID(itemId)
  if lev == 2 then
    if def then
      if 0 < def.Result2 then
        if num1 + num2 + num3 < 2 then
          ShowGameTips(GetS(2082))
        end
      else
        ShowGameTips(GetS(2126))
      end
    end
  elseif lev == 3 and def then
    if 0 < def.Result3 then
      if num1 + num2 + num3 < 3 then
        ShowGameTips(GetS(2083))
      end
    else
      ShowGameTips(GetS(2126))
    end
  end
  OpenContainer:setTemperatureLev(lev)
end

function FurnaceCtrl:FurnaceThermometerBtn_OnValueChanged()
  local value = 100 - this:GetValue()
  self.view:UpdateThermometerLevByLev(value)
end

function FurnaceCtrl:FurnaceStuffItemOnClick(fromgrid, togird)
  local itemId1 = ClientBackpack:getGridItem(fromgrid)
  local itemId2 = ClientBackpack:getGridItem(togird)
  if itemId1 < 1 then
    return
  end
  if itemId1 ~= itemId2 then
    local num = ClientBackpack:getGridNum(togird)
    if togird == 9002 or 9004 < togird and togird < 9010 then
      if ClientBackpack:getGridEnough(togird) == 0 then
        return
      end
      local name = ClientBackpack:getGridItemName(togird)
      local tipsContent = GetS(487, num, name)
      ShowGameTips(tipsContent, 1)
      BackPackAddItem(togird, num, 1)
    elseif togird == 9001 then
    elseif togird == 9000 then
      UpdateTipsFrame(ClientBackpack:getGridItemName(togird), 0)
      local durable = ClientBackpack:getGridDuration(togird)
      BackPackAddItem(togird, num, 1)
    end
  end
  local num1 = ClientBackpack:getGridNum(fromgrid)
  num1 = self:FurnaceFrame_getPutNum(num1)
  if num1 == nil then
    Log("the num is worrng :FurnaceStuffItemOnClick()")
    return
  end
  UpdateTipsFrame(ClientBackpack:getGridItemName(fromgrid), 0)
  CurMainPlayer:moveItem(fromgrid, togird, num1)
end

function FurnaceCtrl:FurnaceFuelItemOnClick(fromgrid, togird, btnName)
  if togird ~= 9001 then
    return
  end
  SetOnclikItemBoxTexture(btnName)
  self:FurnaceSetSelectGridIndex(fromgrid)
end

function FurnaceCtrl:PutGridBeforeClearSameGrid(fromgrid, togird, number)
  local itemId1 = ClientBackpack:getGridItem(fromgrid)
  local itemId2 = ClientBackpack:getGridItem(togird)
  if itemId1 < 1 then
    return
  end
  local num = ClientBackpack:getGridNum(togird)
  local itemDef = ItemDefCsv:get(itemId2)
  if itemId1 ~= itemId2 or itemDef and num >= itemDef.StackMax then
    local num = ClientBackpack:getGridNum(togird)
    if togird == 9001 then
      if self.quality == self.define.quality.stone then
        UpdateTipsFrame(ClientBackpack:getGridItemName(togird), 0)
        local durable = ClientBackpack:getGridDuration(togird)
        BackPackAddItem(togird, num, 1)
      end
      if 0 < itemId2 then
        if self.quality == self.define.quality.copper then
          togird = 9003
          itemId2 = ClientBackpack:getGridItem(togird)
          if itemId1 ~= itemId2 and 0 < itemId2 then
            return
          end
        elseif self.quality == self.define.quality.iron then
          togird = 9003
          itemId2 = ClientBackpack:getGridItem(togird)
          if itemId1 ~= itemId2 then
            if 0 < itemId2 then
              togird = 9004
              itemId2 = ClientBackpack:getGridItem(togird)
              if itemId1 ~= itemId2 and 0 < itemId2 then
                return
              end
            end
          else
            num = ClientBackpack:getGridNum(togird)
            itemDef = ItemDefCsv:get(itemId2)
            if itemDef and num >= itemDef.StackMax then
              togird = 9004
              itemId2 = ClientBackpack:getGridItem(togird)
              if itemId1 ~= itemId2 and 0 < itemId2 then
                return
              end
            end
          end
        end
      end
      CurMainPlayer:moveItem(fromgrid, togird, number)
    else
      UpdateTipsFrame(ClientBackpack:getGridItemName(togird), 0)
      local durable = ClientBackpack:getGridDuration(togird)
      BackPackAddItem(togird, num, 1)
      CurMainPlayer:moveItem(fromgrid, togird, number)
    end
  else
    CurMainPlayer:moveItem(fromgrid, togird, number)
  end
end

function FurnaceCtrl:FurnaceItemOnclick(grid_index, needNum)
  local itemId = ClientBackpack:getGridItem(grid_index)
  local num = ClientBackpack:getGridNum(grid_index)
  if self:FurnaceGetSelectGridIndex() > 0 and (grid_index == 9001 or grid_index == 9003 or grid_index == 9004) then
    local fromgrid = self:FurnaceGetSelectGridIndex()
    local itemId2 = ClientBackpack:getGridItem(fromgrid)
    if 0 < itemId and 0 < num and itemId2 ~= itemId then
      UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
      local durable = ClientBackpack:getGridDuration(grid_index)
      BackPackAddItem(grid_index, num, 1)
    end
    UpdateTipsFrame(ClientBackpack:getGridItemName(fromgrid), 0)
    CurMainPlayer:moveItem(fromgrid, grid_index, 1)
    self:FurnaceSetSelectGridIndex(0)
    self:HideRuneGridBoxTex()
    return
  end
  if itemId < 1 or num < 1 then
    return
  end
  if needNum ~= nil and 1 < needNum then
    num = needNum
  else
    num = self:FurnaceFrame_getPutNum(num)
    if num == nil then
      Log("the num is worrng :FurnaceItemOnclick(grid_index)")
      return
    end
  end
  if grid_index == 9002 or 9005 <= grid_index and grid_index <= 9009 then
    if ClientBackpack:getGridEnough(grid_index) == 0 then
      return
    end
    local name = ClientBackpack:getGridItemName(grid_index)
    local itemId = ClientBackpack:getGridItem(grid_index)
    local tipsContent = GetS(487, num, name)
    ShowGameTips(tipsContent, 1)
    BackPackAddItem(grid_index, num, 1)
    CurMainPlayer:addAchievement(1, ACHIEVEMENT_FURNACEITEM, itemId, num)
  else
    UpdateTipsFrame(ClientBackpack:getGridItemName(grid_index), 0)
    local durable = ClientBackpack:getGridDuration(grid_index)
    BackPackAddItem(grid_index, num, 1)
  end
end

function FurnaceCtrl:UpdateFurnaceLeftFrame(refresh)
  local t_furnaceStuff = {}
  local t_furnaceFuel = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local furnaceDef = DefMgr:getFurnaceDefByMaterialID(itemId)
    if furnaceDef ~= nil and furnaceDef.Type == 0 then
      if 0 < furnaceDef.Heat then
        table.insert(t_furnaceFuel, grid_index)
      end
      if 0 < furnaceDef.Result or 0 < furnaceDef.Result2 or 0 < furnaceDef.Result3 then
        table.insert(t_furnaceStuff, grid_index)
      end
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local furnaceDef = DefMgr:getFurnaceDefByMaterialID(itemId)
    if furnaceDef ~= nil and furnaceDef.Type == 0 then
      if 0 < furnaceDef.Heat then
        table.insert(t_furnaceFuel, grid_index)
      end
      if 0 < furnaceDef.Result or 0 < furnaceDef.Result2 or 0 < furnaceDef.Result3 then
        table.insert(t_furnaceStuff, grid_index)
      end
    end
  end
  local stuffTable = self.view:GetStuffList()
  local fuelTabele = self.view:GetFuelList()
  local fuelLen = #t_furnaceFuel
  for i = 1, self.define.MaterialGridNum do
    local st = stuffTable[i]
    if i <= #t_furnaceStuff then
      st.stuffItem:SetClientID(t_furnaceStuff[i] + 1)
      UpdateGridContent(st.stuffItemIcon, st.stuffItemNum, st.stuffItemDurbkg, st.stuffItemDurbar, t_furnaceStuff[i])
    else
      st.stuffItem:SetClientID(0)
      st.stuffItemIcon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
      st.stuffItemNum:SetText("")
      st.stuffItemDurbar:Hide()
      st.stuffItemDurbkg:Hide()
    end
    local ft = fuelTabele[i]
    if refresh then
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
    end
  end
end

function FurnaceCtrl:UpdateFuelItemList(grid_index)
  if grid_index == nil then
    for i = 1, self.define.MaterialGridNum do
      local ft = self.view:GetFuelList()[i]
      if ft.fuelItem:GetClientID() ~= 0 then
        UpdateGridContent(ft.fuelItemIcon, ft.fuelItemNum, ft.fuelItemDurbkg, ft.fuelItemDurbar, ft.fuelItem:GetClientID() - 1)
      end
    end
  else
    local itemId = ClientBackpack:getGridItem(grid_index)
    local def = DefMgr:getFurnaceDefByMaterialID(itemId)
    local num = ClientBackpack:getGridNum(grid_index)
    local fuelTable
    for i = 1, self.define.MaterialGridNum do
      local ft = self.view:GetFuelList()[i]
      if ft.fuelItem:GetClientID() == 0 and fuelTable == nil then
        if def and def.Type == 0 and 0 < def.Heat then
          fuelTable = ft
        end
      elseif ft.fuelItem:GetClientID() == grid_index + 1 then
        if def and def.Type == 0 and 0 < def.Heat then
          UpdateGridContent(ft.fuelItemIcon, ft.fuelItemNum, ft.fuelItemDurbkg, ft.fuelItemDurbar, grid_index)
        elseif 0 < num then
          ft.fuelItem:SetClientID(0)
        else
          UpdateGridContent(ft.fuelItemIcon, ft.fuelItemNum, ft.fuelItemDurbkg, ft.fuelItemDurbar, grid_index)
        end
        return
      end
    end
    if fuelTable ~= nil then
      fuelTable.fuelItem:SetClientID(grid_index + 1)
      UpdateGridContent(fuelTable.fuelItemIcon, fuelTable.fuelItemNum, fuelTable.fuelItemDurbkg, fuelTable.fuelItemDurbar, grid_index)
    end
  end
end

function FurnaceCtrl:FurnaceFrame_getPutNum(num)
  local calNum
  if arg1 == 1 and string.find(arg2, "S") then
    calNum = num
  elseif arg1 == 1 then
    calNum = 1
  elseif arg1 == 2 then
    calNum = math.ceil(num / 2)
  end
  return calNum
end

function FurnaceCtrl:Furnace_OnUpdate()
  if self.isShowFire and self.alphaV < 1 then
    self.alphaV = self.alphaV + 0.04
    if self.alphaV > 1 then
      self.alphaV = 1
    end
    self.view:SetFireAlpha(self.alphaV)
  elseif not self.isShowFire and self.alphaV > 0 then
    self.alphaV = self.alphaV - 0.04
    if self.alphaV <= 0 then
      self.alphaV = 0
    end
    self.view:SetFireAlpha(self.alphaV)
  end
end

function FurnaceCtrl:FurnaceFuelBoxItem_OnClick(clientId, btnName)
  self.curSelectGridIndex = 0
  self.curSelectFuelItem = nil
  local itemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  local itemDef = ItemDefCsv:get(itemId)
  local ft = self.view:GetFuelList2()[btnName]
  if ft == nil then
    return
  end
  self.curSelectFuelItem = ft
  if itemId == 0 and clientId ~= 0 then
    self.curSelectGridIndex = clientId - 1
    local num = ClientBackpack:getGridNum(clientId - 1)
    PickGridItem(clientId - 1, arg1 == VK_RBUTTON)
    if arg1 ~= VK_RBUTTON or num == 1 then
      ft.fuelItem:SetClientID(0)
    end
    return
  end
  if itemId == 0 and clientId == 0 then
    self.curSelectGridIndex = 0
    self.curSelectFuelItem = nil
    return
  end
  if clientId ~= 0 then
    self.curSelectGridIndex = clientId - 1
    PutGridItem(clientId - 1)
    ft.fuelItem:SetClientID(clientId)
  else
    for i = 1, MAX_SHORTCUT do
      local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
      local itemId1 = ClientBackpack:getGridItem(grid_index)
      if itemId1 == 0 and itemId ~= 0 then
        self.curSelectGridIndex = grid_index
        PutGridItem(grid_index)
        ft.fuelItem:SetClientID(grid_index + 1)
        return
      end
    end
    for i = 1, BACK_PACK_GRID_MAX do
      local grid_index = BACKPACK_START_INDEX + i - 1
      local itemId1 = ClientBackpack:getGridItem(grid_index)
      if itemId1 == 0 and itemId ~= 0 then
        self.curSelectGridIndex = grid_index
        PutGridItem(grid_index)
        ft.fuelItem:SetClientID(grid_index + 1)
        return
      end
    end
    ShowGameTips(GetS(2119))
  end
end

function FurnaceCtrl:CheckInputFuelGrid(clientId)
  if self.quality == self.define.quality.copper then
    if clientId == 9005 then
      ShowGameTips(GetS(2081))
      return false
    end
  elseif self.quality == self.define.quality.stone and (clientId == 9005 or clientId == 9004) then
    ShowGameTips(GetS(2081))
    return false
  end
  return true
end

local IsFurnaceFrameBtnClick = false

function FF_GetFurnaceBtnClickSign()
  return IsFurnaceFrameBtnClick
end

function FF_SetFurnaceBtnClickSign(isClick)
  if IsFurnaceFrameBtnClick == isClick then
    return
  end
  IsFurnaceFrameBtnClick = isClick
end

local furnaceGridIndex = -1

function setFurnaceGridIndex(index)
  if index == 9001 or index == 9002 or index == -1 then
    furnaceGridIndex = index
  end
end

function getFurnaceGridIndex()
  return furnaceGridIndex
end

function FurnaceCtrl:HideRuneGridBoxTex()
  for index, grid in pairs(self.view:GetFuelList()) do
    grid.fuelBoxTex:Hide()
  end
end

local selectGridIndex = 0

function FurnaceCtrl:FurnaceSetSelectGridIndex(index)
  selectGridIndex = index
end

function FurnaceCtrl:FurnaceGetSelectGridIndex()
  return selectGridIndex
end
