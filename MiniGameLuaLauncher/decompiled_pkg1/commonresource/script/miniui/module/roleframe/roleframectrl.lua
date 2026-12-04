local RoleFrameCtrl = Class("RoleFrameCtrl", ClassList.UIBaseCtrl)

function RoleFrameCtrl:Create(param)
  return ClassList.RoleFrameCtrl.new(param)
end

function RoleFrameCtrl:Init(param)
  self.super:Init(param)
  self.define.BackpackGridMaxNum = 30
  self.define.ShortcutMaxNum = 8
  self.define.EquipMaxNum = 6
  self.define.BaseAttrGroupMaxNum = 3
  self.define.BaseAttrGroupItemMaxNum = 4
  self.define.BaseAttrDetailItemMaxNum = 4
  self.define.EquipConfig = {
    {
      icon = "ui://RoleAttrFrame/images/icon_hat",
      w = 68,
      h = 66
    },
    {
      icon = "ui://RoleAttrFrame/images/icon_cloth",
      w = 59,
      h = 58
    },
    {
      icon = "ui://RoleAttrFrame/images/icon_hands",
      w = 66,
      h = 65
    },
    {
      icon = "ui://RoleAttrFrame/images/icon_shoes",
      w = 58,
      h = 50
    },
    {
      icon = "ui://RoleAttrFrame/images/icon_cloak",
      w = 56,
      h = 57
    },
    {
      icon = "ui://RoleAttrFrame/images/icon_pets",
      w = 58,
      h = 71
    }
  }
  self.define.CategoryTypeMaxNum = 5
  self.define.CateageTypeConfig = {
    {
      nameId = 813,
      icon = "ui://RoleAttrFrame/images/icon_sort_all",
      w = 22,
      h = 22
    },
    {
      nameId = 814,
      icon = "ui://RoleAttrFrame/images/icon_sort_equip",
      w = 21,
      h = 21
    },
    {
      nameId = 815,
      icon = "ui://RoleAttrFrame/images/icon_sort_tool",
      w = 22,
      h = 22
    },
    {
      nameId = 816,
      icon = "ui://RoleAttrFrame/images/icon_sort_block",
      w = 22,
      h = 22
    },
    {
      nameId = 817,
      icon = "ui://RoleAttrFrame/images/icon_sort_material",
      w = 21,
      h = 17
    }
  }
end

function RoleFrameCtrl:Start()
  self.super:Start()
  self.model:InitData()
  self.view:InitView(self, self.model)
  self:RegisterEvents()
end

function RoleFrameCtrl:RegisterEvents()
  self:UnregisterEvents()
  local eventsTab = {
    {
      name = "RespGetCurGenius",
      callback = cc.handler(self, self.GetCurGeniusCallback)
    },
    {
      name = "RespUpgradeGenius",
      callback = cc.handler(self, self.GeniusEquipCallback)
    },
    {
      name = "RespEquipGenius",
      callback = cc.handler(self, self.GeniusDemoutCallback)
    },
    {
      name = "RespDemountGenius",
      callback = cc.handler(self, self.GeniusUpgradeCallback)
    }
  }
  self.eventHandlers = {}
  for _, eventInfo in pairs(eventsTab) do
    local eventName = eventInfo.name
    local callback = eventInfo.callback
    if not eventName or not callback then
      return
    end
    SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
    local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
      local param = context:GetParamData() or {}
      if not GetInst("MiniUIManager"):IsShown("RoleFrame") then
        return
      end
      return callback(param)
    end)
    self.eventHandlers[eventName] = handler
  end
  self.backPackChange = SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    self:BackpackChange_Event()
  end)
end

function RoleFrameCtrl:UnregisterEvents()
  for eventName, handler in pairs(self.eventHandlers or {}) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
  if self.backPackChange then
    UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self.backPackChange)
    self.backPackChange = nil
  end
end

function RoleFrameCtrl:showStarNoteFrame(obj, context)
  local Revive_Need_Star_New = 1
  if WorldMgr and WorldMgr:isAdvNewStarConsumMode() then
    local StarDebuffTime = MainPlayerAttrib:getStarDebuffTime()
    local tick2sec = 20
    local unitSec = LuaConstants:get().revive_in_place_consume_buff_clear_unit * tick2sec
    local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    if WorldMgr and WorldMgr:isAdvNewStarConsumMode() then
      local StarDebuffStage = MainPlayerAttrib:getStarDebuffStage()
      local tick2sec = 20
      if StarDebuffStage < LuaConstants:get().revive_in_place_consume_buff_num_stage1 then
        Revive_Need_Star_New = Revive_Need_Star_New + StarDebuffStage * LuaConstants:get().revive_in_place_consume_buff_star_extra1
      elseif StarDebuffStage <= LuaConstants:get().revive_in_place_consume_buff_num_stage2 then
        Revive_Need_Star_New = (StarDebuffStage - LuaConstants:get().revive_in_place_consume_buff_num_stage1 + 2) * LuaConstants:get().revive_in_place_consume_buff_star_extra2
      else
        Revive_Need_Star_New = (LuaConstants:get().revive_in_place_consume_buff_num_stage2 - LuaConstants:get().revive_in_place_consume_buff_num_stage1 + 2) * LuaConstants:get().revive_in_place_consume_buff_star_extra2
      end
    end
    self.view.widgets.richtext_note:setText(GenerateUBBStr(GetS(86049, Revive_Need_Star_New)))
    self.view.widgets.text_remove:setText(GetS(86050))
  end
end

function RemoveStarPunishLackStar()
  local StarDebuffTime = MainPlayerAttrib:getStarDebuffTime()
  local tick2sec = 20
  local unitSec = LuaConstants:get().revive_in_place_consume_buff_clear_unit * tick2sec
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  local Remove_Need_Star_New = math.ceil(LuaConstants:get().revive_in_place_consume_buff_clear_consume * math.ceil(StarDebuffTime) / unitSec)
  if starNum < Remove_Need_Star_New then
    local needNum = math.ceil((Remove_Need_Star_New - starNum) / MiniCoin_Star_Ratio)
    local hasNum = AccountManager:getAccountData():getMiniCoin()
    if needNum <= hasNum then
      local function callback(success)
        if not success then
          return
        end
        if CurWorld and CurWorld:isRemoteMode() then
          local params = {
            type = 0,
            uin = CurMainPlayer:getObjId()
          }
          SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.GLOBAL.SET_STAR_PINISH, params)
        else
          MainPlayerAttrib:addExp(-Remove_Need_Star_New * EXP_STAR_RATIO)
        end
        MainPlayerAttrib:setStarDebuffTime(0)
        MainPlayerAttrib:setStarDebuffStage(0)
      end
      
      AccountManager:getAccountData():coinConvertStar(needNum, callback)
    else
      local lackNum = needNum - hasNum
      local cost, buyNum = GetPayRealCost(lackNum)
      local text = GetS(453, cost, buyNum)
      StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
    end
  else
    if CurWorld and CurWorld:isRemoteMode() then
      local params = {
        type = 0,
        uin = CurMainPlayer:getObjId()
      }
      SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.GLOBAL.SET_STAR_PINISH, params)
    else
      MainPlayerAttrib:addExp(-Remove_Need_Star_New * EXP_STAR_RATIO)
    end
    MainPlayerAttrib:setStarDebuffTime(0)
    MainPlayerAttrib:setStarDebuffStage(0)
  end
end

function RoleFrameCtrl:RemoveStarPunish(obj, context)
  local Remove_Need_Star_New = 1
  if WorldMgr and WorldMgr:isAdvNewStarConsumMode() then
    local StarDebuffTime = MainPlayerAttrib:getStarDebuffTime()
    local tick2sec = 20
    local unitSec = LuaConstants:get().revive_in_place_consume_buff_clear_unit * tick2sec
    local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    Remove_Need_Star_New = math.ceil(LuaConstants:get().revive_in_place_consume_buff_clear_consume * math.ceil(StarDebuffTime) / unitSec)
    if starNum < Remove_Need_Star_New then
      if IsStandAloneMode() then
        ShowGameTips(GetS(25832), 3)
        return
      end
      local needNum = Remove_Need_Star_New - starNum
      local lackNum = math.ceil(needNum / MiniCoin_Star_Ratio)
      local text = GetS(466, needNum, lackNum)
      StoreMsgBox(5, text, GetS(469), -2, lackNum, Remove_Need_Star_New, nil)
      GetInst("UGCCommon"):DispatchStoreMsgBoxUI("\230\182\136\233\153\164\230\152\159\230\152\159\230\131\169\231\189\154\231\154\132\230\152\159\230\152\159\228\184\141\232\182\179")
    else
      local function callback(success)
        if not success or success ~= "right" or MainPlayerAttrib == nil or MainPlayerAttrib:getStarDebuffStage() == 0 then
          return
        end
        if CurWorld and CurWorld:isRemoteMode() then
          local params = {
            type = 0,
            uin = CurMainPlayer:getObjId()
          }
          SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.GLOBAL.SET_STAR_PINISH, params)
        else
          MainPlayerAttrib:addExp(-Remove_Need_Star_New * EXP_STAR_RATIO)
        end
        MainPlayerAttrib:setStarDebuffTime(0)
        MainPlayerAttrib:setStarDebuffStage(0)
      end
      
      StoreMsgBox(22, GetS(86051, Remove_Need_Star_New), GetS(34617), -8, Remove_Need_Star_New, Remove_Need_Star_New, nil, callback)
    end
  end
end

function RoleFrameCtrl:checkShowStarPunishClock()
  if MainPlayerAttrib == nil then
    if self.schId then
      GetInst("MiniUIScheduler"):unreg(self.schId)
      self.schId = nil
    end
    return
  end
  local StarDebuffTime = MainPlayerAttrib:getStarDebuffTime()
  if self.view ~= nil and self.view.widgets ~= nil and self.view.widgets.frame_StarPunishClock ~= nil and GetInst("MiniUIManager"):IsShown("RoleFrameAutoGen") then
    if 0 < StarDebuffTime then
      self.view.widgets.frame_StarPunishClock:setVisible(true)
      local seconds = math.floor(StarDebuffTime / 20)
      local hours = math.floor(seconds / 3600)
      local minutes = math.floor(seconds % 3600 / 60)
      local remainingSeconds = seconds % 60
      local h = ""
      local m = ""
      local s = ""
      if remainingSeconds < 10 then
        s = "0"
      end
      if minutes < 10 then
        m = "0"
      end
      if hours < 10 then
        h = "0"
      end
      self.view.widgets.text_starTime:setText(h .. hours .. ":" .. m .. minutes .. ":" .. s .. remainingSeconds .. "")
    else
      self.view.widgets.frame_StarPunishClock:setVisible(false)
    end
  elseif self.schId then
    GetInst("MiniUIScheduler"):unreg(self.schId)
    self.schId = nil
  end
end

function RoleFrameCtrl:Refresh()
  self.super:Refresh()
  if self.schId then
    GetInst("MiniUIScheduler"):unreg(self.schId)
    self.schId = nil
  end
  self:checkShowStarPunishClock()
  self.schId = GetInst("MiniUIScheduler"):regGloabel(function()
    self:checkShowStarPunishClock()
  end, 0.25, -1)
  self:DoShow()
end

function RoleFrameCtrl:Reset()
  self.view.widgets.frame_StarPunishClock:setVisible(false)
  if self.schId then
    GetInst("MiniUIScheduler"):unreg(self.schId)
    self.schId = nil
  end
  UnsubscribeGameEvent(nil, GameEventType.LostFocus, self.LostFocus)
  self.super:Reset()
  self.view:DoHide()
  self:UnregisterEvents()
end

function RoleFrameCtrl:Remove()
  self:Reset()
end

function RoleFrameCtrl:CloseSelf()
  GetInst("MiniUIManager"):CloseUI("RoleFrameAutoGen")
end

function RoleFrameCtrl:FGUIHandleEvent(eventName)
end

function RoleFrameCtrl:Title_topBtn_closeClick(obj, context)
  RoleAttrFrameCloseBtn_OnClick()
end

function RoleFrameCtrl:DoShow()
  self.view:DoShow()
end

function RoleFrameCtrl:BackpackChange_Event()
  if not GetInst("MiniUIManager"):IsShown("RoleFrame") then
    return
  end
  local ge = GameEventQue:getCurEvent()
  local grid_index = ge.body.backpack.grid_index
  if grid_index >= ClientBackpack:getShortcutStartIndex() and grid_index < ClientBackpack:getShortcutStartIndex() + 1000 then
    local i = grid_index - ClientBackpack:getShortcutStartIndex() + 1
    local grid = self.view.widgets["node_shortcutRoleFrameShortcutGrid" .. i]
    grid:setCustomData(grid_index)
    self.view:UpdateOneShortcutsGrid(grid, grid_index)
  elseif grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1000 then
    local realIdx = grid_index - BACKPACK_START_INDEX
    local grid = self.view.widgets.node_backpackList_backpack:getChildAt(realIdx)
    local itemId = ClientBackpack:getGridItem(grid_index)
    self.view:UpdateOneBackpackGrid(grid, grid_index, itemId)
  elseif grid_index < 0 then
    self.view:UpdateBackpackAllGrids()
    self.view:UpdateShortcuts()
  elseif grid_index >= EQUIP_START_INDEX and grid_index < EQUIP_START_INDEX + 1000 then
    local i = grid_index - EQUIP_START_INDEX + 1
    local grid = self.view.widgets["node_equipRoleFrameEquipGrid" .. i]
    self.view:UpdateOneEquipGrid(grid, grid_index)
    self.view:UpdateBaseAttr()
  end
end

function RoleFrameCtrl:Node_equipRoleFrameEquipGridClick(obj, context, idx, isRightClick)
  local grid = tolua.cast(obj, "miniui.GButton")
  local grid_index = grid:getCustomData() or 0
  local data = context:getDataValue()
  local shiftPress = data.shift
  local clickItemId = ClientBackpack:getGridItem(grid_index)
  local clickItemNum = 0
  if 0 < clickItemId then
    clickItemNum = ClientBackpack:getGridNum(grid_index)
  end
  local MaxStack = ClientBackpack:getGridMaxStack(grid_index)
  local mouseItemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if shiftPress then
    if clickItemId == 0 then
      return
    end
    if self:ShiftMoveEquip(grid_index) then
      return
    end
    return
  end
  if mouseItemId == 0 then
    if clickItemId == 0 then
      return
    end
    if isRightClick then
      clickItemNum = math.ceil(clickItemNum / 2)
    end
    CurMainPlayer:moveItem(grid_index, MOUSE_PICKITEM_INDEX, clickItemNum)
    self.view:UpdateOneEquipGrid(grid, grid_index)
    return
  else
    if IsGridIndexType(grid_index, EQUIP_START_INDEX) and not CanPutEquipItem(MOUSE_PICKITEM_INDEX, grid_index) then
      return
    end
    local movenum = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
    if isRightClick then
      movenum = 1
    end
    if clickItemId == 0 then
      CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, movenum)
      self.view:UpdateOneEquipGrid(grid, grid_index)
    else
      CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, grid_index)
      self.view:UpdateOneEquipGrid(grid, grid_index)
    end
  end
end

function RoleFrameCtrl:Node_equipRoleFrameEquipGridClick_Mobile(obj, context, idx)
  local grid = tolua.cast(obj, "miniui.GButton")
  local grid_index = grid:getCustomData() or 0
  if grid_index == 8006 then
    if 0 < AccountManager:getAccountData():getHorseNum() then
      AccRideCallBtn_OnClick()
    end
  else
    self:HideCurSelectGridCheck()
    GetInst("RoleAttrManager"):SetSelectBackpackGrid(-1)
    self:SetEquipCheckGrid(idx)
    local itemId = ClientBackpack:getGridItem(grid_index)
    if 0 < itemId then
      local ScreenWidth = GetScreenWidth() or 0
      local ScreenHeight = GetScreenHeight() or 0
      local param = {
        id = itemId,
        index = grid_index,
        isOutSideCall = true,
        mousePx = ScreenWidth / 4 - 50,
        mousePy = 3 * ScreenHeight / 4 + 50
      }
      SetNewTips(param)
    end
  end
end

function RoleFrameCtrl:HideCurSelectGridCheck()
  self.view:HideCurSelectGridCheck()
end

function RoleFrameCtrl:SetEquipCheckGrid(idx)
  self.view:SetEquipCheckGrid(idx)
end

function RoleFrameCtrl:SetShortcutCheckGrid(idx)
  self.view:SetShortcutCheckGrid(idx)
end

function RoleFrameCtrl:SetBackpackCheckGrid(grid_index)
  self.view:SetBackpackCheckGrid(grid_index)
end

function RoleFrameCtrl:Node_shortcutRoleFrameShortcutGridClick(obj, context, idx, isRightClick)
  local grid = tolua.cast(obj, "miniui.GButton")
  local grid_index = grid:getCustomData() or 0
  local data = context:getDataValue()
  local shiftPress = data.shift
  local clickItemId = ClientBackpack:getGridItem(grid_index)
  local clickItemNum = 0
  if 0 < clickItemId then
    clickItemNum = ClientBackpack:getGridNum(grid_index)
  end
  local MaxStack = ClientBackpack:getGridMaxStack(grid_index)
  local mouseItemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if shiftPress then
    if clickItemId == 0 then
      return
    end
    if self:ShiftMoveEquip(grid_index) then
      return
    end
    local haveEmptyGrid = false
    local findSameItem = false
    for i = 1, self.define.BackpackGridMaxNum do
      local idx = BACKPACK_START_INDEX + i - 1
      local itemId = ClientBackpack:getGridItem(idx)
      if clickItemId == itemId then
        CurMainPlayer:moveItem(grid_index, BACKPACK_START_INDEX, 0)
        findSameItem = true
        break
      elseif not haveEmptyGrid and itemId == 0 then
        haveEmptyGrid = true
      end
    end
    if not findSameItem and haveEmptyGrid then
      CurMainPlayer:moveItem(grid_index, BACKPACK_START_INDEX, 0)
    end
    if findSameItem or haveEmptyGrid then
      self.view:UpdateBackpackAllGrids()
      self.view:UpdateShortcuts()
    end
    return
  end
  if mouseItemId == 0 then
    if clickItemId == 0 then
      return
    end
    if isRightClick then
      clickItemNum = math.ceil(clickItemNum / 2)
    end
    CurMainPlayer:moveItem(grid_index, MOUSE_PICKITEM_INDEX, clickItemNum)
    self.view:UpdateOneShortcutsGrid(grid, grid_index)
    return
  else
    local movenum = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
    if isRightClick then
      movenum = 1
    end
    if clickItemId == 0 then
      CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, movenum)
      self.view:UpdateOneShortcutsGrid(grid, grid_index)
    elseif clickItemId == mouseItemId then
      local tNum = movenum + clickItemNum
      if MaxStack >= tNum then
        CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, movenum)
      elseif MaxStack < tNum then
        local tmp_movenum = MaxStack - clickItemNum
        if 0 < tmp_movenum then
          CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, tmp_movenum)
        else
          CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, grid_index)
        end
      end
      self.view:UpdateOneShortcutsGrid(grid, grid_index)
    else
      CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, grid_index)
      self.view:UpdateOneShortcutsGrid(grid, grid_index)
    end
  end
end

function RoleFrameCtrl:Node_shortcutRoleFrameShortcutGridClick_Mobile(obj, context, idx)
  local grid = tolua.cast(obj, "miniui.GButton")
  local grid_index = grid:getCustomData() or 0
  local selectCreateItemId = GetInst("RoleAttrManager"):GetSelectCreateItemId()
  local bSelectPaintGrid = GetInst("RoleAttrManager"):GetBSelectPaintGrid()
  local selectBackpackGrid = GetInst("RoleAttrManager"):GetSelectBackpackGrid()
  if 0 < selectCreateItemId and CurWorld:isGodMode() then
    local itemDef = ItemDefCsv:get(selectCreateItemId)
    if 0 < itemDef.UnlockFlag then
      local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
      if not unlock then
        ShowItemUnLockTips(hasUnlockInfo)
        return
      end
    end
    CurMainPlayer:setItem(selectCreateItemId, grid_index)
    CurMainPlayer:setCurShortcut(grid_index - ClientBackpack:getShortcutStartIndex())
    GetInst("RoleAttrManager"):SetSelectCreateItemId(-1)
    HideCreateBoxItemBoxTexture()
  elseif bSelectPaintGrid then
    if ClientBackpack:getGridItem(grid_index) == 0 then
      CurMainPlayer:setItem(ITEM_PAINTTANK, grid_index, 1)
      SetBackpackCheckPaintGrid(false)
    else
      local bFindEmpty = false
      for i = 1, self.define.BackpackGridMaxNum do
        local toIndex = BACKPACK_START_INDEX + i - 1
        local itemId = ClientBackpack:getGridItem(toIndex)
        if itemId == 0 then
          bFindEmpty = true
          local toNum = ClientBackpack:getGridNum(grid_index)
          CurMainPlayer:moveItem(grid_index, toIndex, toNum)
          CurMainPlayer:setItem(ITEM_PAINTTANK, grid_index, 1)
          self:SetEquipCheckGrid()
          self:SetShortcutCheckGrid()
          SetBackpackCheckPaintGrid(false)
          break
        end
      end
      if not bFindEmpty then
        ShowGameTips(GetS(2119))
      end
    end
  elseif not SwapGridItem(selectBackpackGrid, grid_index) then
    self:SetEquipCheckGrid()
    self:SetShortcutCheckGrid(idx)
    local itemId = ClientBackpack:getGridItem(grid_index)
    GetInst("RoleAttrManager"):SetSelectBackpackGrid(grid_index)
    if 0 < itemId then
      local itemDef = ItemDefCsv:get(itemId)
      if itemDef and itemDef.OriginEditType and itemDef.OriginEditType == 31 then
        local ScreenWidth = GetScreenWidth() or 0
        local ScreenHeight = GetScreenHeight() or 0
        local param = {
          id = itemId,
          index = grid_index,
          isOutSideCall = true,
          mousePx = ScreenWidth / 4 - 50,
          mousePy = 3 * ScreenHeight / 4 + 50
        }
        SetNewTips(param)
      else
        UpdateTipsFrame(itemDef.Name, 1, itemId, grid_index)
      end
    end
  end
end

function RoleFrameCtrl:LongPressShortcutGrid(grid, idx)
  if not grid or not CurWorld then
    return
  end
  if CurWorld:getOWID() == NewbieWorldId then
    return
  end
  local grid_index = grid:getCustomData() or 0
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
    return
  end
  local guideControl = GetInst("ForceGuideStepControl")
  if guideControl and guideControl:IsGuiding() then
    return
  end
  if 0 < ClientBackpack:getGridItem(grid_index) then
    local tipsContent = GetS(652, ClientBackpack:getGridItemName(grid_index), ClientBackpack:getGridNum(grid_index))
    UpdateSimpleTipsFrame(tipsContent, 0)
  end
  CurMainPlayer:discardItem(grid_index, ClientBackpack:getGridNum(grid_index))
end

function RoleFrameCtrl:LongPressBackpackGrid(grid, idx)
  if not grid or not CurWorld then
    return
  end
  if not CurWorld:isGodMode() then
    if CurWorld:getOWID() == NewbieWorldId then
      return
    end
    local grid_index = grid:getCustomData() or 0
    local itemId = ClientBackpack:getGridItem(grid_index)
    if 0 < itemId then
      local tipsContent = GetS(652, ClientBackpack:getGridItemName(grid_index), ClientBackpack:getGridNum(grid_index))
      UpdateSimpleTipsFrame(tipsContent, 0)
    end
    CurMainPlayer:discardItem(grid_index, ClientBackpack:getGridNum(grid_index))
  end
end

function RoleFrameCtrl:VisibleArmor(show)
  self.view:VisibleArmor(show)
end

function RoleFrameCtrl:Btn_geniusClick()
  threadpool:work(function()
    if not GetInst("GeniusMgr"):IsOpenGeniusSys() then
      return
    end
    local guide = GetInst("GeniusMgr"):CheckCanGuide(3)
    GetInst("GeniusMgr"):OpenGenius({showGuide = guide, from = 3})
  end)
end

function RoleFrameCtrl:GetCurGeniusCallback(param)
  local code = param.code
  if code ~= ErrorCode.OK then
    return
  end
  local uin = param.uin
  if uin ~= AccountManager:getUin() then
    return
  end
  self:RefreshGeniusShow()
end

function RoleFrameCtrl:GeniusEquipCallback(param)
  local code = param.code
  if code == ErrorCode.OK then
    self:RefreshGeniusShow()
  end
end

function RoleFrameCtrl:GeniusDemoutCallback(param)
  local code = param.code
  if code == ErrorCode.OK then
    self:RefreshGeniusShow()
  end
end

function RoleFrameCtrl:GeniusUpgradeCallback(param)
  local code = param.code
  if code == ErrorCode.OK then
    self:RefreshGeniusShow()
  end
end

function RoleFrameCtrl:RefreshGeniusShow()
  self.view:RefreshGeniusBtn()
end

function RoleFrameCtrl:Btn_geniusBtnClick(obj, context)
  if not GetInst("GeniusMgr"):IsOpenGeniusSys() then
    return
  end
  RoleFrame_ReportGeniusBtnRef("click")
  if not GetInst("GeniusMgr"):IsEnableSpecialProp() then
    ShowGameTipsWithoutFilter(GetS(111349))
    return
  end
  GetInst("GeniusMgr"):OpenGenius({from = 3})
end

function RoleFrameCtrl:VisiblePaintCheck(show)
  self.view:VisiblePaintCheck(show)
end

function RoleFrameCtrl:Node_backpackList_backpackClickItem(obj, context, isRightClick)
  local grid = tolua.cast(context:getData(), "miniui.GComponent")
  local grid_index = grid:getCustomData() or 0
  local data = context:getDataValue()
  local shiftPress = data.shift
  local clickItemId = ClientBackpack:getGridItem(grid_index)
  local clickItemNum = 0
  if 0 < clickItemId then
    clickItemNum = ClientBackpack:getGridNum(grid_index)
  end
  local MaxStack = ClientBackpack:getGridMaxStack(grid_index)
  local mouseItemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if shiftPress then
    if clickItemId == 0 then
      return
    end
    if self:ShiftMoveEquip(grid_index) then
      return
    end
    local shortcutStarIndex = ClientBackpack:getShortcutStartIndex()
    local haveEmptyShortcut = false
    local findSameItem = false
    for i = 1, self.define.ShortcutMaxNum do
      local idx = shortcutStarIndex + i - 1
      local shortcutItemId = ClientBackpack:getGridItem(idx)
      if clickItemId == shortcutItemId then
        CurMainPlayer:moveItem(grid_index, shortcutStarIndex, 0)
        findSameItem = true
        break
      elseif not haveEmptyShortcut and shortcutItemId == 0 then
        haveEmptyShortcut = true
      end
    end
    if not findSameItem and haveEmptyShortcut then
      CurMainPlayer:moveItem(grid_index, shortcutStarIndex, 0)
    end
    if findSameItem or haveEmptyShortcut then
      self.view:UpdateBackpackAllGrids()
      self.view:UpdateShortcuts()
    end
    return
  end
  if mouseItemId == 0 then
    if clickItemId == 0 then
      return
    end
    if isRightClick then
      clickItemNum = math.ceil(clickItemNum / 2)
    end
    CurMainPlayer:moveItem(grid_index, MOUSE_PICKITEM_INDEX, clickItemNum)
    local curItemId = ClientBackpack:getGridItem(grid_index)
    self.view:UpdateOneBackpackGrid(grid, grid_index, curItemId)
    return
  else
    local movenum = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
    if isRightClick then
      movenum = 1
    end
    if clickItemId == 0 then
      CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, movenum)
      local curItemId = ClientBackpack:getGridItem(grid_index)
      self.view:UpdateOneBackpackGrid(grid, grid_index, curItemId)
    elseif clickItemId == mouseItemId then
      local tNum = movenum + clickItemNum
      if MaxStack >= tNum then
        CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, movenum)
      elseif MaxStack < tNum then
        local tmp_movenum = MaxStack - clickItemNum
        if 0 < tmp_movenum then
          CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, tmp_movenum)
        else
          CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, grid_index)
        end
      end
      self.view:UpdateOneBackpackGrid(grid, grid_index, clickItemId)
    else
      CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, grid_index)
      self.view:UpdateOneBackpackGrid(grid, grid_index, mouseItemId)
    end
  end
end

function RoleFrameCtrl:Node_backpackList_backpackClickItem_Mobile(obj, context)
  local grid = tolua.cast(context:getData(), "miniui.GComponent")
  local grid_index = grid:getCustomData() or 0
  local selectCreateItemId = GetInst("RoleAttrManager"):GetSelectCreateItemId()
  local bSelectPaintGrid = GetInst("RoleAttrManager"):GetBSelectPaintGrid()
  local selectBackpackGrid = GetInst("RoleAttrManager"):GetSelectBackpackGrid()
  if 0 < selectCreateItemId and CurWorld:isGodMode() then
    local itemDef = ItemDefCsv:get(selectCreateItemId)
    if 0 < itemDef.UnlockFlag then
      local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
      if not unlock then
        ShowItemUnLockTips(hasUnlockInfo)
        return
      end
    end
    CurMainPlayer:setItem(selectCreateItemId, grid_index)
    CurMainPlayer:setCurShortcut(grid_index - ClientBackpack:getShortcutStartIndex())
    GetInst("RoleAttrManager"):SetSelectCreateItemId(-1)
    HideCreateBoxItemBoxTexture()
  elseif bSelectPaintGrid then
    if ClientBackpack:getGridItem(grid_index) == 0 then
      CurMainPlayer:setItem(ITEM_PAINTTANK, grid_index, 1)
    else
      self:SetEquipCheckGrid()
      self:SetBackpackCheckGrid(grid_index)
      local itemId = ClientBackpack:getGridItem(grid_index)
      GetInst("RoleAttrManager"):SetSelectBackpackGrid(grid_index)
      local itemDef = ItemDefCsv:get(itemId)
      if 0 < itemId and itemDef then
        UpdateTipsFrame(itemDef.Name, 1, itemId, grid_index)
      end
    end
    SetBackpackCheckPaintGrid(false)
  elseif not SwapGridItem(selectBackpackGrid, grid_index) then
    self:SetEquipCheckGrid(nil)
    self:SetBackpackCheckGrid(grid_index)
    local itemId = ClientBackpack:getGridItem(grid_index)
    GetInst("RoleAttrManager"):SetSelectBackpackGrid(grid_index)
    local itemDef = ItemDefCsv:get(itemId)
    if 0 < itemId and itemDef then
      if itemDef.OriginEditType and itemDef.OriginEditType == 31 then
        local ScreenWidth = GetScreenWidth() or 0
        local ScreenHeight = GetScreenHeight() or 0
        local param = {
          id = itemId,
          index = grid_index,
          isOutSideCall = true,
          mousePx = ScreenWidth / 4 - 50,
          mousePy = 3 * ScreenHeight / 4 + 50
        }
        SetNewTips(param)
      else
        UpdateTipsFrame(itemDef.Name, 1, itemId, grid_index)
      end
    end
  end
  local img_RedTag = grid:getChild("img_RedTag")
  GetInst("RoleAttrManager"):CheckExtractPropTag(grid_index, img_RedTag, "show")
end

function RoleFrameCtrl:Node_backpackList_backpackItemRenderer(comp, idx, obj)
  local grid_index = self.model:GetBackpackGridIndex(idx)
  local itemId = 0
  if grid_index then
    itemId = ClientBackpack:getGridItem(grid_index)
  end
  local grid = tolua.cast(obj, "miniui.GComponent")
  self.view:BackpackGridsRenderer(grid, grid_index, itemId)
  if GetClientInfo():isPC() then
    grid:setCustomData(grid_index)
    self:BindGridEvent(grid)
  else
    if grid.touchBeginKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(grid, grid.touchBeginKey)
    end
    grid.touchBeginKey = GetInst("MiniUIEventDispatcher"):addEventListener(grid, UIEventType_TouchBegin, function(obj, context)
      if self.mouseDownscheduler then
        GetInst("MiniUIScheduler"):unreg(self.mouseDownscheduler)
        self.mouseDownscheduler = nil
      end
      self.mouseDownscheduler = GetInst("MiniUIScheduler"):regPrivate(self.view.widgets.node_backpackList_backpack, function()
        self:LongPressBackpackGrid(grid, idx)
      end, 0.6, 0, nil, false)
    end)
    if grid.touchEndKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(grid, grid.touchEndKey)
    end
    grid.touchEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(grid, UIEventType_TouchEnd, function(obj, context)
      if self.mouseDownscheduler then
        GetInst("MiniUIScheduler"):unreg(self.mouseDownscheduler)
        self.mouseDownscheduler = nil
      end
    end)
  end
end

function RoleFrameCtrl:BindGridEvent(grid)
  if GetClientInfo():isMobile() then
  else
    if grid.rollOverKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(grid, grid.rollOverKey)
    end
    grid.rollOverKey = GetInst("MiniUIEventDispatcher"):addEventListener(grid, UIEventType_RollOver, function(obj, context)
      local grid_index = obj:getCustomData()
      self:MouseRollOver(grid_index, obj)
    end)
    if grid.rollOutKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(grid, grid.rollOutKey)
    end
    grid.rollOutKey = GetInst("MiniUIEventDispatcher"):addEventListener(grid, UIEventType_RollOut, function(obj, context)
      self:MouseRollOut()
    end)
  end
end

function RoleFrameCtrl:MouseRollOver(grid_index, obj)
  if GetClientInfo():isPC() then
    self.schId = GetInst("MiniUIScheduler"):regPrivate(obj, function()
      if obj then
        local itemId = ClientBackpack:getGridItem(grid_index)
        if itemId ~= 0 then
          local param = {
            id = itemId,
            index = grid_index,
            isOutSideCall = false,
            mousePx = 0,
            mousePy = 0
          }
          SetNewTips(param)
        end
        GetInst("RoleAttrManager"):SetCurSelectGridIndex(grid_index)
      end
    end, 0.5, 0)
  end
end

function RoleFrameCtrl:MouseRollOut()
  if GetClientInfo():isPC() then
    if self.schId then
      GetInst("MiniUIScheduler"):unreg(self.schId)
      self.schId = nil
    end
    if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
      GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
    end
    GetInst("RoleAttrManager"):SetCurSelectGridIndex(-1)
  end
end

function RoleFrameCtrl:Btn_armorClick(obj, context)
  self.view:ChangeBaseAttrVisible()
end

function RoleFrameCtrl:Node_baseAttrNode_GroupBtn_itemClick(obj, context, groupIdx, itemIdx)
  local BaseAttrGroupList = GetInst("RoleAttrManager"):GetBaseAttrGroupList()
  local itemCfg = BaseAttrGroupList[groupIdx].itemList[itemIdx]
  if not itemCfg.detailList or #itemCfg.detailList <= 0 then
    return
  end
  local curGroupIndex = self.model:GetCurBaseAttrGroupIndex()
  local curItemIndex = self.model:GetCurBaseAttrItemIndex()
  local isSameItem = groupIdx == curGroupIndex and itemIdx == curItemIndex
  local oldGroupIdx = curGroupIndex
  local oldItemIdx = curItemIndex
  if isSameItem then
    self.model:SetCurBaseAttrGroupIndex(0)
    self.model:SetCurBaseAttrItemIndex(0)
  else
    self.model:SetCurBaseAttrGroupIndex(groupIdx)
    self.model:SetCurBaseAttrItemIndex(itemIdx)
  end
  self.view:DoGroupItemClicked(oldGroupIdx, oldItemIdx)
end

function RoleFrameCtrl:Node_categoryFrame_ghelp_Click(obj, context)
  self.view:ChangeCategoryFrameVisible()
end

function RoleFrameCtrl:Node_backpackBtn_CategoryBtnClick(obj, context)
  do return end
  self.view:DoCategoryBtnClicked()
end

function RoleFrameCtrl:Node_categoryFrameList_typeClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local idx = tablist:getChildIndex(item) + 1
  local itemIndex = self.view.widgets.node_categoryFrameList_type:childIndexToItemIndex(idx) or 1
  self.model:SetCurCategorytype(itemIndex)
  self.model:UpdateBackpackGridIndex()
  self.view:DoCategoryTypeClicked(itemIndex)
  self.view:UpdateBackpackAllGrids()
end

function RoleFrameCtrl:Node_categoryFrameList_typeItemRenderer(comp, idx, obj)
  self.view:CategoryTypeRenderer(obj, idx)
end

function RoleFrameCtrl:Node_backpackBtn_SortBtnClick(obj, context)
  CurMainPlayer:sortPack(BACKPACK_START_INDEX)
  self.view:UpdateBackpackAllGrids()
end

function RoleFrameCtrl:Btn_createBackPackBtnClick(obj, context)
  GetInst("RoleAttrManager"):SetRoleFrameNeedEndDrag(false)
  RoleAttrFrameCloseBtn_OnClick()
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_bag)
  else
    getglobal("CreateBackpackFrame"):Show()
  end
end

function RoleFrameCtrl:Btn_paintGridClick(obj, context)
  if not ClientBackpack then
    return
  end
  if GetClientInfo():isPC() then
    if ClientBackpack:getItemCountInNormalPack(ITEM_PAINTTANK) > 0 then
      ShowGameTipsWithoutFilter(GetS(30623), 3)
      return
    end
    if ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX) ~= 0 then
      return
    end
    CurMainPlayer:setItem(ITEM_PAINTTANK, MOUSE_PICKITEM_INDEX, 1)
  else
    if ClientBackpack:getItemCountInNormalPack(ITEM_PAINTTANK) > 0 then
      ShowGameTipsWithoutFilter(GetS(30623), 3)
      return
    end
    self:SetEquipCheckGrid()
    self:SetBackpackCheckGrid()
    self:SetShortcutCheckGrid()
    SetBackpackCheckPaintGrid(true)
    local param = {
      id = ITEM_PAINTTANK,
      index = 0,
      isOutSideCall = true,
      mousePx = 0,
      mousePy = 0
    }
    SetNewTips(param)
    GetInst("RoleAttrManager"):SetSelectBackpackGrid(-1)
  end
  Paint_ReportEvent("MINI_TOOL_BAR_BAG", "GraffitiTool", "click")
  self.view:VisibleBtnPaintGridRedPoint(false)
  local uin = AccountManager:getUin()
  setkv("BackPackPaint_Onlick" .. uin, tostring(1))
end

function RoleFrameCtrl:ShiftMoveEquip(grid_index)
  local toolslot = ToolType2EquipSlot(ClientBackpack:getGridToolType(grid_index))
  if 0 <= toolslot then
    local itemid = ClientBackpack:getGridItem(grid_index)
    local itemDef = ItemDefCsv:get(itemid)
    if itemDef and 0 < itemDef.UnlockFlag then
      local unlock, hasUnlockInfo = isItemUnlockByItemId(itemDef.ID)
      if not unlock then
        ShowItemUnLockTips(hasUnlockInfo)
        return true
      end
    end
    local needRefresh = false
    if IsGridIndexType(grid_index, BACKPACK_START_INDEX) or IsGridIndexType(grid_index, ClientBackpack:getShortcutStartIndex()) then
      CurMainPlayer:swapItem(grid_index, toolslot)
      needRefresh = true
    elseif IsGridIndexType(grid_index, EQUIP_START_INDEX) then
      needRefresh = self:DeEquip2Grid(grid_index)
    end
    if needRefresh then
      self.view:UpdateRealEquip()
      self.view:UpdateBackpackAllGrids()
      self.view:UpdateShortcuts()
    end
    return true
  end
  return false
end

function RoleFrameCtrl:GetNullGridIndex()
  for i = 1, self.define.ShortcutMaxNum do
    local grid_index = i + ClientBackpack:getShortcutStartIndex() - 1
    local itemid = ClientBackpack:getGridItem(grid_index)
    if itemid == 0 then
      return grid_index
    end
  end
  for i = 1, self.define.BackpackGridMaxNum do
    local grid_index = i + BACKPACK_START_INDEX - 1
    local itemid = ClientBackpack:getGridItem(grid_index)
    if itemid == 0 then
      return grid_index
    end
  end
  return -1
end

function RoleFrameCtrl:WearEquip2Grid(grid_index)
  local needRefresh = false
  local equipSlot = ToolType2EquipSlot(ClientBackpack:getGridToolType(grid_index))
  if 0 < equipSlot then
    CurMainPlayer:swapItem(grid_index, equipSlot)
    self:HideCurSelectGridCheck()
    GetInst("RoleAttrManager"):SetSelectBackpackGrid(-1)
    needRefresh = true
  end
  return needRefresh
end

function RoleFrameCtrl:DeEquip2Grid(grid_index)
  local needRefresh = false
  local togrid_index = self:GetNullGridIndex()
  if togrid_index ~= -1 then
    CurMainPlayer:swapItem(grid_index, togrid_index)
    self:SetEquipCheckGrid(nil)
    needRefresh = true
  end
  return needRefresh
end

function RoleFrameCtrl:Btn_avatorBtnClick(obj, context)
  GetInst("ModsLibEditorItemPartMgr"):AvatorBtnOnClick()
end

function RoleFrameCtrl:VisibleAvatorBtn(show)
  self.view:VisibleAvatorBtn(show)
end

function RoleFrameCtrl:UpdateAvatorBtnState(bNeedChangeModel, avatorBtnInfo)
  self.view:UpdateAvatorBtnState(bNeedChangeModel, avatorBtnInfo)
end

function RoleFrameCtrl:UpdateAvatorByState(btnState, avatorBtnInfo)
  self.view:UpdateAvatorByState(btnState, avatorBtnInfo)
end

function RoleFrameCtrl:RefreshAttachActorUI()
  self.view:DoUpdateBodyModelview()
end

function RoleFrameCtrl:DetachActorBodyUI()
  self.view:DetachActorBodyUI()
end

function RoleFrameCtrl:UpdateGrid2Ban(itemId, state)
  self.view:UpdateGrid2Ban(itemId, state)
end

function RoleFrameCtrl:isBanIconShow(itemId)
  local isBan = self.view:isBanIconShow(itemId)
  return isBan
end

function RoleFrameCtrl:SetRoleFrameStarNum(expBarVal, starNum)
  self.view:SetRoleFrameStarNum(expBarVal, starNum)
end

return RoleFrameCtrl
