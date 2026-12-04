local MiniUIFurnaceMain = Class("MiniUIFurnaceMain", ClassList.MiniUICommonNodeClass)

function MiniUIFurnaceMain:onLoad()
  if not self.rootNode then
    return
  end
  self.model = ClassList.MiniUIFurnaceModel:new()
  self.view = ClassList.MiniUIFurnaceView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self.define = {}
  self.define.quality = {
    stone = 802,
    copper = 799,
    iron = 798
  }
  self.define.furnaceGridNum = 12
  self.define.MaterialGridNum = 36
  self.alphaV = 0
  self.isShowFire = false
  self.is_open = false
  self.fireScheduler = nil
  self.curAllProvideHeat = 0
  self.curSelectFuelItem = nil
  self.curSelectGridIndex = nil
  self.heatV1 = 0
  self.heatV2 = 0
  self.heatV3 = 0
  self.quality = self.define.quality.stone
  self.selectStuffGridIndex = {
    [9000] = 0,
    [9010] = 0,
    [9011] = 0
  }
  self.selectFuelGridIndex = {
    [9001] = 0,
    [9003] = 0,
    [9004] = 0
  }
  self.clickData = nil
  self:GetStuffItemsData()
  self:registerEventCallbacks()
  self.rootNode:SetFrameLevel(10)
  self.rootNode:setClickPass(false)
end

function MiniUIFurnaceMain:init(param)
  print("testtest MiniUIFurnaceMain init")
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.enableEscapeClose = true
end

function MiniUIFurnaceMain:unRegister()
  UnsubscribeGameEvent(nil, GameEventType.BackPackAttribChange, self.backPackAttribChange)
  UnsubscribeGameEvent(nil, GameEventType.BackPackChange, self.backPackChange)
end

function MiniUIFurnaceMain:registerEventCallbacks()
  self.backPackAttribChange = SubscribeGameEvent(nil, GameEventType.BackPackAttribChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackAttribChange, context)
    arg1 = GameEventType.BackPackAttribChange
    self:BackpackAttribChange_Event()
  end)
  self.backPackChange = SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    self:BackpackChange_Event()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_close, UIEventType_Click, function(obj, context)
    self:OnCloseFurnace()
  end, true)
  GetInst("MiniUIComponents"):setCallback(self.view.fuelBox, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderFuelItemNode(idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.fuelBox, UIEventType_ClickItem, function(obj, context)
    self:OnClickFuelListItem(context, true, false)
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.fuelBox, UIEventType_RightClickItem, function(obj, context)
    self:OnClickFuelListItem(context, false, true)
  end, true)
  self.view.fuelBox:setNumItems(self.view.fuelBox:numChildren())
  GetInst("MiniUIComponents"):setCallback(self.view.stuffBox, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderStuffItemNode(idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.stuffBox, UIEventType_ClickItem, function(obj, context)
    self:OnClickStuffListItem(context, true, false)
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.stuffBox, UIEventType_RightClickItem, function(obj, context)
    self:OnClickStuffListItem(context, false, true)
  end, true)
  self.view.stuffBox:setNumItems(self.view.stuffBox:numChildren())
  for k, item in pairs(self.view:GetFurnaceCopperItemList()) do
    if item then
      GetInst("MiniUIEventDispatcher"):addEventListener(item.furnaceItem, UIEventType_Click, function(obj, context)
        self:FurnaceItemOnclick(obj, context, true, false)
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(item.furnaceItem, UIEventType_RightClick, function(obj, context)
        self:FurnaceItemOnclick(obj, context, false, true)
      end)
    end
  end
  for k, item in pairs(self.view:GetFurnaceIronItemList()) do
    if item then
      GetInst("MiniUIEventDispatcher"):addEventListener(item.furnaceItem, UIEventType_Click, function(obj, context)
        self:FurnaceItemOnclick(obj, context, true, false)
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(item.furnaceItem, UIEventType_RightClick, function(obj, context)
        self:FurnaceItemOnclick(obj, context, false, true)
      end)
    end
  end
  for k, item in pairs(self.view:GetFurnaceStoneItemList()) do
    if item then
      GetInst("MiniUIEventDispatcher"):addEventListener(item.furnaceItem, UIEventType_Click, function(obj, context)
        self:FurnaceItemOnclick(obj, context, true, false)
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(item.furnaceItem, UIEventType_RightClick, function(obj, context)
        self:FurnaceItemOnclick(obj, context, false, true)
      end)
    end
  end
end

function MiniUIFurnaceMain:onShow()
  self:setOperateUI(true)
  self:Refresh()
  self:BackpackAttribChange_Event()
end

function MiniUIFurnaceMain:onHide()
  self.is_open = false
  local itemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if 0 < itemId then
    CurMainPlayer:discardItem(MOUSE_PICKITEM_INDEX, ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX))
  end
  self:setOperateUI(false)
end

function MiniUIFurnaceMain:onRemove()
  self.is_open = false
  local itemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  if 0 < itemId then
    CurMainPlayer:discardItem(MOUSE_PICKITEM_INDEX, ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX))
  end
  self:unRegister()
  self:setOperateUI(false)
end

function MiniUIFurnaceMain:Refresh()
  if CurWorld:getOWID() == NewbieWorldId then
    local taskId = AccountManager:getCurNoviceGuideTask()
    if taskId == 18 then
      HideGuideFingerFrame()
    end
  end
  self.furnaceStuff = {}
  self.furnaceFuel = {}
  self.is_open = true
  self.curSelectFuelItem = nil
  self.curSelectGridIndex = nil
  local param = self.model:getIncomingParam()
  self.quality = self.define.quality.stone
  if param and param.itemId and (param.itemId == self.define.quality.copper or param.itemId == self.define.quality.iron) then
    self.quality = param.itemId
  end
  self.view:Refresh(self.quality, param.itemId)
  self.view:SetFireAlpha(self.quality, self.alphaV)
  self.view:ChangeFireSpriteRes(self.quality, self.isShowFire, self.curAllProvideHeat)
  self.view:UpdateBarStatus(self.quality, 1, 0, false)
  self.view:UpdateBarStatus(self.quality, 2, 0, false)
  self.view:UpdateBarStatus(self.quality, 4, 0, false)
  self.view:UpdateBarStatus(self.quality, 5, 0, false)
  self.view:UpdateBarStatus(self.quality, 11, 0, false)
  self.view:UpdateBarStatus(self.quality, 12, 0, false)
  local itemList
  if self.quality == self.define.quality.copper then
    itemList = self.view:GetFurnaceCopperItemList()
  elseif self.quality == self.define.quality.iron then
    itemList = self.view:GetFurnaceIronItemList()
  else
    itemList = self.view:GetFurnaceStoneItemList()
  end
  for k, item in pairs(itemList) do
    if item then
      self:UpdateItemContent(item.icon, item.num, item.furnaceItem:getCustomData() or 0)
    end
  end
  self:UpdateResultItemShow()
  self:UpdateFurnaceLeftFrame()
end

function MiniUIFurnaceMain:BackpackAttribChange_Event()
  if self.is_open == false then
    return
  end
  local mtlV = OpenContainer:getAttrib(0)
  local mtlV2 = OpenContainer:getAttrib(6)
  local mtlV3 = OpenContainer:getAttrib(7)
  local heatV1 = OpenContainer:getAttrib(1)
  local heatV2 = OpenContainer:getAttrib(2)
  local heatV3 = OpenContainer:getAttrib(3)
  self.isShowFire = OpenContainer:getAttrib(5) == 1
  local allProvideHeat = OpenContainer:getAttrib(8)
  self.heatV1 = heatV1
  self.heatV2 = heatV2
  self.heatV3 = heatV3
  if self.curAllProvideHeat ~= allProvideHeat then
    self.curAllProvideHeat = allProvideHeat
    self.view:ChangeFireSpriteRes(self.quality, self.isShowFire, allProvideHeat)
  end
  if not self.isShowFire then
    self.alphaV = 0
    self.curAllProvideHeat = 0
    self.view:SetFireAlpha(self.quality, 0)
  end
  if self.isShowFire and 1 > self.alphaV then
    self.alphaV = self.alphaV + 0.04
    if 1 < self.alphaV then
      self.alphaV = 1
    end
    self.view:SetFireAlpha(self.quality, self.alphaV)
  end
  self.view:UpdateBarStatus(self.quality, 1, mtlV, self.isShowFire)
  self.view:UpdateBarStatus(self.quality, 11, mtlV2, self.isShowFire)
  self.view:UpdateBarStatus(self.quality, 12, mtlV3, self.isShowFire)
  self.view:UpdateBarStatus(self.quality, 2, heatV1, self.isShowFire)
  self.view:UpdateBarStatus(self.quality, 4, heatV2, self.isShowFire)
  self.view:UpdateBarStatus(self.quality, 5, heatV3, self.isShowFire)
end

function MiniUIFurnaceMain:BackpackChange_Event()
  if self.is_open == false then
    return
  end
  local ge = GameEventQue:getCurEvent()
  local grid_index = ge.body.backpack.grid_index
  if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1008 then
    self:UpdateFurnaceLeftFrame()
  elseif grid_index >= FURNACE_START_INDEX and grid_index < FURNACE_START_INDEX + self.define.furnaceGridNum then
    self:UpdateFurnaceItemsFrame(grid_index)
  end
end

function MiniUIFurnaceMain:UpdateItemContent(icon, numtext, grid_index)
  local itemid = ClientBackpack:getGridItem(grid_index)
  local count = ClientBackpack:getGridNum(grid_index)
  if numtext then
    if 1 < count then
      numtext:setText(count)
    else
      numtext:setText("")
    end
  end
  if itemid == 0 or count <= 0 then
    icon:setVisible(false)
    return
  end
  if icon then
    icon:setVisible(true)
    local tex = MiniuiGetModelIconParams(itemid)
    if tex then
      icon:setTexture(tex)
    else
      tex = MiniuiGetItemIconTexture(itemid)
      if tex then
        icon:setTexture(tex)
      end
    end
  end
end

function MiniUIFurnaceMain:UpdateFurnaceItemsFrame(grid_index)
  local item
  if self.quality == self.define.quality.copper then
    item = self.view:GetFurnaceCopperItemList()[grid_index]
  elseif self.quality == self.define.quality.iron then
    item = self.view:GetFurnaceIronItemList()[grid_index]
  else
    item = self.view:GetFurnaceStoneItemList()[grid_index]
  end
  if item then
    self:UpdateItemContent(item.icon, item.num, grid_index)
  end
  self:UpdateResultItemShow()
end

function MiniUIFurnaceMain:UpdateResultItemShow()
  local itemList
  if self.quality == self.define.quality.copper then
    itemList = self.view:GetFurnaceCopperItemList()
  elseif self.quality == self.define.quality.iron then
    itemList = self.view:GetFurnaceIronItemList()
  else
    itemList = self.view:GetFurnaceStoneItemList()
  end
  if itemList == nil then
    return
  end
  local resultItemShow = {
    [9002] = false,
    [9005] = false,
    [9006] = false
  }
  local hadResultItem = {
    [9002] = 0,
    [9005] = 0,
    [9006] = 0
  }
  for i = 9002, 9006 do
    if i ~= 9003 and i ~= 9004 then
      hadResultItem[i] = ClientBackpack:getGridItem(i)
    end
  end
  
  local function hadResultItemFunc(result)
    for i = 9002, 9006 do
      if i ~= 9003 and i ~= 9004 and ClientBackpack:getGridItem(i) == result then
        return true
      end
    end
    return false
  end
  
  local function showResultItem(grid_index)
    local itemId = ClientBackpack:getGridItem(grid_index)
    local def = DefMgr:getFurnaceDefByMaterialID(itemId)
    for i = 9002, 9006 do
      if i ~= 9003 and i ~= 9004 then
        local item = itemList[i]
        if item and not resultItemShow[i] then
          if ClientBackpack:getGridItem(i) == 0 then
            if def then
              local result = def.Result
              local isHadResult = hadResultItemFunc(result)
              if result ~= 0 and hadResultItem[i] <= 0 and not isHadResult then
                local tex = MiniuiGetModelIconParams(result)
                if tex then
                  item.icon:setTexture(tex)
                else
                  tex = MiniuiGetItemIconTexture(result)
                  if tex then
                    item.icon:setTexture(tex)
                  end
                end
                item.icon:setGrayed(true)
                item.icon:setVisible(true)
                if item.mask then
                  item.mask:setVisible(true)
                end
                resultItemShow[i] = true
                return
              else
                item.icon:setVisible(false)
                if item.mask then
                  item.mask:setVisible(false)
                end
              end
            else
              item.icon:setVisible(false)
              if item.mask then
                item.mask:setVisible(false)
              end
            end
          else
            item.icon:setGrayed(false)
            item.icon:setVisible(true)
            if item.mask then
              item.mask:setVisible(false)
            end
          end
        end
      end
    end
  end
  
  local itemList
  if self.quality == self.define.quality.copper then
    itemList = self.view:GetFurnaceCopperItemList()
    showResultItem(9000)
    showResultItem(9010)
  elseif self.quality == self.define.quality.iron then
    itemList = self.view:GetFurnaceIronItemList()
    showResultItem(9000)
    showResultItem(9010)
    showResultItem(9011)
  else
    itemList = self.view:GetFurnaceStoneItemList()
    showResultItem(9000)
  end
end

function MiniUIFurnaceMain:UpdateFurnaceLeftFrame()
  self:GetStuffItemsData()
  local t_furnaceStuff = self.furnaceStuff
  local t_furnaceFuel = self.furnaceFuel
  local stuffTable = self.view:GetStuffList()
  local fuelTabele = self.view:GetFuelList()
  for i = 1, self.define.MaterialGridNum do
    local st = stuffTable[i]
    if i <= #t_furnaceStuff then
      self:UpdateItemContent(st.stuffItemIcon, st.stuffItemNum, t_furnaceStuff[i])
    else
      st.stuffItemIcon:setVisible(false)
      st.stuffItemNum:setText("")
    end
    local ft = fuelTabele[i]
    if i <= #t_furnaceFuel then
      self:UpdateItemContent(ft.fuelItemIcon, ft.fuelItemNum, t_furnaceFuel[i])
    else
      ft.fuelItemIcon:setVisible(false)
      ft.fuelItemNum:setText("")
    end
  end
  self.view.fuelBox:setNumItems(self.view.fuelBox:numChildren())
  self.view.stuffBox:setNumItems(self.view.stuffBox:numChildren())
end

function MiniUIFurnaceMain:FurnaceStuffItemOnClick(fromgrid, togird, isLeft, isRight)
  local itemId1 = ClientBackpack:getGridItem(fromgrid)
  local itemId2 = ClientBackpack:getGridItem(togird)
  if itemId1 < 1 then
    return
  end
  if itemId1 ~= itemId2 then
    if togird == 9001 then
      if self.quality == self.define.quality.stone and 0 < itemId2 then
        self:GoBackFuelFurnaceLeft(togird, isLeft, isRight)
      end
      if 0 < itemId2 then
        if self.quality == self.define.quality.copper then
          togird = 9003
          itemId2 = ClientBackpack:getGridItem(togird)
          if itemId1 ~= itemId2 and 0 < itemId2 then
            self:GoBackFuelFurnaceLeft(togird, isLeft, isRight)
          end
        elseif self.quality == self.define.quality.iron then
          togird = 9003
          itemId2 = ClientBackpack:getGridItem(togird)
          if itemId1 ~= itemId2 and 0 < itemId2 then
            togird = 9004
            itemId2 = ClientBackpack:getGridItem(togird)
            if itemId1 ~= itemId2 and 0 < itemId2 then
              self:GoBackFuelFurnaceLeft(togird, isLeft, isRight)
            end
          end
        end
      elseif self.quality == self.define.quality.copper then
        if 0 < self.heatV1 then
          togird = 9003
          itemId2 = ClientBackpack:getGridItem(togird)
          if itemId1 ~= itemId2 and 0 < itemId2 then
            self:GoBackFuelFurnaceLeft(togird, isLeft, isRight)
          else
          end
        end
      elseif self.quality == self.define.quality.iron and 0 < self.heatV1 then
        togird = 9003
        itemId2 = ClientBackpack:getGridItem(togird)
        if itemId1 ~= itemId2 then
          if 0 < itemId2 then
            togird = 9004
            itemId2 = ClientBackpack:getGridItem(togird)
            if itemId1 ~= itemId2 and 0 < itemId2 then
              self:GoBackFuelFurnaceLeft(togird, isLeft, isRight)
            else
            end
          elseif 0 < self.heatV2 then
            togird = 9004
            itemId2 = ClientBackpack:getGridItem(togird)
            if itemId1 ~= itemId2 and 0 < itemId2 then
              self:GoBackFuelFurnaceLeft(togird, isLeft, isRight)
            else
            end
          end
        end
      end
    elseif togird == 9000 then
      if self.quality == self.define.quality.stone and 0 < itemId2 then
        self:GoBackStuffFurnaceLeft(togird, isLeft, isRight)
      end
      if 0 < itemId2 then
        if self.quality == self.define.quality.copper then
          togird = 9010
          itemId2 = ClientBackpack:getGridItem(togird)
          if itemId1 ~= itemId2 and 0 < itemId2 then
            self:GoBackStuffFurnaceLeft(togird, isLeft, isRight)
          end
        elseif self.quality == self.define.quality.iron then
          togird = 9010
          itemId2 = ClientBackpack:getGridItem(togird)
          if itemId1 ~= itemId2 and 0 < itemId2 then
            togird = 9011
            itemId2 = ClientBackpack:getGridItem(togird)
            if itemId1 ~= itemId2 and 0 < itemId2 then
              self:GoBackStuffFurnaceLeft(togird, isLeft, isRight)
            end
          end
        end
      end
      UpdateTipsFrame(ClientBackpack:getGridItemName(togird), 0)
    end
  end
  local num1 = ClientBackpack:getGridNum(fromgrid)
  local num2 = self:FurnaceFrame_getPutNum(num1, isLeft, isRight)
  if num2 == nil then
    return
  end
  UpdateTipsFrame(ClientBackpack:getGridItemName(fromgrid), 0)
  CurMainPlayer:moveItem(fromgrid, togird, num2)
end

function MiniUIFurnaceMain:FurnaceFuelItemOnClick(fromgrid, togird, isLeft, isRight)
  local itemId = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  print("fromgridfromgridfromgridfromgrid===", fromgrid)
  if itemId == 0 and type(fromgrid) == "number" and 0 <= fromgrid then
    local num = ClientBackpack:getGridNum(fromgrid)
    local movenum = self:FurnaceFrame_getPutNum2(num, isLeft, isRight)
    CurMainPlayer:moveItem(fromgrid, MOUSE_PICKITEM_INDEX, movenum)
    return
  end
  if type(fromgrid) == "number" and 0 <= fromgrid then
    local itemId2 = ClientBackpack:getGridItem(fromgrid)
    if itemId == itemId2 then
      local num = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
      CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, fromgrid, num)
    else
      local num = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
      for i = 1, MAX_SHORTCUT do
        local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
        local itemId1 = ClientBackpack:getGridItem(grid_index)
        if itemId1 == itemId then
          CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, num)
        end
      end
      for i = 1, BACK_PACK_GRID_MAX do
        local grid_index = BACKPACK_START_INDEX + i - 1
        local itemId1 = ClientBackpack:getGridItem(grid_index)
        if itemId1 == itemId then
          CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, num)
        end
      end
      CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, fromgrid)
    end
  else
    local num = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
    local movenum = self:FurnaceFrame_getPutNum2(num, isLeft, isRight)
    for i = 1, MAX_SHORTCUT do
      local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
      local itemId1 = ClientBackpack:getGridItem(grid_index)
      if itemId1 == itemId then
        CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, num)
      elseif itemId1 == 0 and itemId ~= 0 then
        CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, movenum)
        return
      end
    end
    for i = 1, BACK_PACK_GRID_MAX do
      local grid_index = BACKPACK_START_INDEX + i - 1
      local itemId1 = ClientBackpack:getGridItem(grid_index)
      if itemId1 == itemId then
        CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, num)
      elseif itemId1 == 0 and itemId ~= 0 then
        CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, movenum)
        return
      end
    end
  end
end

function MiniUIFurnaceMain:PutFurnaceFuelItem(grid_index, isLeft, isRight)
  local itemId = ClientBackpack:getGridItem(grid_index)
  local itemId2 = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  local furnaceDef = DefMgr:getFurnaceDefByMaterialID(itemId2)
  if furnaceDef ~= nil and furnaceDef.Type == 0 and 0 < furnaceDef.Result and 0 >= furnaceDef.Heat then
    GetMusicManager():PlaySound2D("sounds/ui/info/crafting_error.ogg", 1)
    return
  end
  GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
  if itemId == 0 and itemId2 ~= 0 then
    local num = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
    local movenum = self:FurnaceFrame_getPutNum2(num, isLeft, isRight)
    CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, movenum)
  elseif itemId ~= 0 and itemId2 == 0 then
    local num = ClientBackpack:getGridNum(grid_index)
    local movenum = self:FurnaceFrame_getPutNum2(num, isLeft, isRight)
    CurMainPlayer:moveItem(grid_index, MOUSE_PICKITEM_INDEX, movenum)
  elseif itemId ~= 0 and itemId2 ~= 0 then
    if itemId == itemId2 then
      local num = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
      CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, num)
    else
      CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, grid_index)
    end
  end
end

function MiniUIFurnaceMain:PutFurnaceStuffItem(grid_index, isLeft, isRight)
  local itemId = ClientBackpack:getGridItem(grid_index)
  local itemId2 = ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX)
  local furnaceDef = DefMgr:getFurnaceDefByMaterialID(itemId2)
  if furnaceDef ~= nil and furnaceDef.Type == 0 and 0 < furnaceDef.Heat and 0 >= furnaceDef.Result then
    GetMusicManager():PlaySound2D("sounds/ui/info/crafting_error.ogg", 1)
    return
  end
  GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
  if itemId == 0 and itemId2 ~= 0 then
    local num = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
    local movenum = self:FurnaceFrame_getPutNum2(num, isLeft, isRight)
    CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, movenum)
  elseif itemId ~= 0 and itemId2 == 0 then
    local num = ClientBackpack:getGridNum(grid_index)
    local movenum = self:FurnaceFrame_getPutNum2(num, isLeft, isRight)
    CurMainPlayer:moveItem(grid_index, MOUSE_PICKITEM_INDEX, movenum)
  elseif itemId ~= 0 and itemId2 ~= 0 then
    if itemId == itemId2 then
      local num = ClientBackpack:getGridNum(MOUSE_PICKITEM_INDEX)
      CurMainPlayer:moveItem(MOUSE_PICKITEM_INDEX, grid_index, num)
    else
      CurMainPlayer:swapItem(MOUSE_PICKITEM_INDEX, grid_index)
    end
  end
end

function MiniUIFurnaceMain:FurnaceFrame_getPutNum(num, isLeft, isRight)
  local calNum
  local data = self.clickData
  if data and data.shift and isLeft then
    calNum = num
  elseif isRight then
    calNum = math.ceil(num / 2)
  else
    calNum = 1
  end
  return calNum
end

function MiniUIFurnaceMain:FurnaceFrame_getPutNum2(num, isLeft, isRight)
  local calNum
  if isLeft then
    calNum = num
  elseif isRight then
    calNum = math.ceil(num / 2)
  else
    calNum = 1
  end
  return calNum
end

function MiniUIFurnaceMain:GoBackFuelFurnaceLeft(grid_index, isLeft, isRight)
  local itemId = ClientBackpack:getGridItem(grid_index)
  local num = ClientBackpack:getGridNum(grid_index)
  local movenum = self:FurnaceFrame_getPutNum(num, isLeft, isRight)
  if GetClientInfo():isMobile() then
    movenum = num
  end
  for i = 1, self.define.MaterialGridNum do
    local item = self.view.fuelBox:getChildAt(i - 1)
    local togrid = item:getCustomData() or 0
    if type(togrid) == "number" and -1 < togrid then
      local itemId2 = ClientBackpack:getGridItem(togrid)
      if itemId2 == itemId then
        CurMainPlayer:moveItem(grid_index, togrid, movenum)
      end
    else
      for i = 1, MAX_SHORTCUT do
        local togrid = ClientBackpack:getShortcutStartIndex() + i - 1
        local itemId1 = ClientBackpack:getGridItem(togrid)
        if itemId1 == 0 and itemId ~= 0 then
          CurMainPlayer:moveItem(grid_index, togrid, movenum)
          self:GetStuffItemsData()
          self.view.fuelBox:setNumItems(self.view.fuelBox:numChildren())
          self.view.stuffBox:setNumItems(self.view.stuffBox:numChildren())
          return
        end
      end
      for i = 1, BACK_PACK_GRID_MAX do
        local togrid = BACKPACK_START_INDEX + i - 1
        local itemId1 = ClientBackpack:getGridItem(togrid)
        if itemId1 == 0 and itemId ~= 0 then
          CurMainPlayer:moveItem(grid_index, togrid, movenum)
          self:GetStuffItemsData()
          self.view.fuelBox:setNumItems(self.view.fuelBox:numChildren())
          self.view.stuffBox:setNumItems(self.view.stuffBox:numChildren())
          return
        end
      end
    end
  end
end

function MiniUIFurnaceMain:GoBackStuffFurnaceLeft(grid_index, isLeft, isRight)
  local itemId = ClientBackpack:getGridItem(grid_index)
  local num = ClientBackpack:getGridNum(grid_index)
  local movenum = self:FurnaceFrame_getPutNum(num, isLeft, isRight)
  if GetClientInfo():isMobile() then
    movenum = num
  end
  for i = 1, self.define.MaterialGridNum do
    local item = self.view.stuffBox:getChildAt(i - 1)
    local togrid = item:getCustomData() or 0
    if type(togrid) == "number" and -1 < togrid then
      local itemId2 = ClientBackpack:getGridItem(togrid)
      if itemId2 == itemId then
        CurMainPlayer:moveItem(grid_index, togrid, movenum)
        self:UpdateResultItemShow()
      end
    else
      for i = 1, MAX_SHORTCUT do
        local togrid = ClientBackpack:getShortcutStartIndex() + i - 1
        local itemId1 = ClientBackpack:getGridItem(togrid)
        if itemId1 == 0 and itemId ~= 0 then
          CurMainPlayer:moveItem(grid_index, togrid, movenum)
          self:GetStuffItemsData()
          self.view.fuelBox:setNumItems(self.view.fuelBox:numChildren())
          self.view.stuffBox:setNumItems(self.view.stuffBox:numChildren())
          self:UpdateResultItemShow()
          return
        end
      end
      for i = 1, BACK_PACK_GRID_MAX do
        local togrid = BACKPACK_START_INDEX + i - 1
        local itemId1 = ClientBackpack:getGridItem(togrid)
        if itemId1 == 0 and itemId ~= 0 then
          CurMainPlayer:moveItem(grid_index, togrid, movenum)
          self:GetStuffItemsData()
          self.view.fuelBox:setNumItems(self.view.fuelBox:numChildren())
          self.view.stuffBox:setNumItems(self.view.stuffBox:numChildren())
          self:UpdateResultItemShow()
          return
        end
      end
    end
  end
end

function MiniUIFurnaceMain:FurnaceItemOnclick(obj, context, isLeft, isRight)
  local data = context:getDataValue()
  self.clickData = data
  local grid_index = obj:getCustomData() or 0
  local itemId = ClientBackpack:getGridItem(grid_index)
  local num = ClientBackpack:getGridNum(grid_index)
  if GetClientInfo():isMobile() then
    GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
    if grid_index == 9002 or grid_index == 9005 or grid_index == 9006 then
      if ClientBackpack:getGridEnough(grid_index) == 0 or itemId == 0 then
        print("result is null")
      else
        local name = ClientBackpack:getGridItemName(grid_index)
        local itemId = ClientBackpack:getGridItem(grid_index)
        local tipsContent = GetS(487, num, name)
        ShowGameTips(tipsContent, 1)
        BackPackAddItem(grid_index, num, 1)
        CurMainPlayer:addAchievement(1, ACHIEVEMENT_FURNACEITEM, itemId, num)
        self:UpdateResultItemShow()
      end
    elseif grid_index == 9001 or grid_index == 9003 or grid_index == 9004 then
      self:GoBackFuelFurnaceLeft(grid_index, isLeft, isRight)
    elseif grid_index == 9000 or grid_index == 9010 or grid_index == 9011 then
      self:GoBackStuffFurnaceLeft(grid_index, isLeft, isRight)
    end
    if 0 <= self:GetFuelSelectGridIndex() then
      if grid_index == 9001 or grid_index == 9003 or grid_index == 9004 then
        local fromgrid = self:GetFuelSelectGridIndex()
        local num1 = ClientBackpack:getGridNum(fromgrid)
        if num1 == nil or num1 < 1 then
          return
        end
        CurMainPlayer:moveItem(fromgrid, grid_index, num1)
        self:SetFuelSelectGridIndex(-1)
        self.view:RefreshFuelSelectFlag()
      else
        GetMusicManager():PlaySound2D("sounds/ui/info/crafting_error.ogg", 1)
      end
    end
    if 0 <= self:GetStuffSelectGridIndex() then
      if grid_index == 9000 or grid_index == 9010 or grid_index == 9011 then
        local fromgrid = self:GetStuffSelectGridIndex()
        local num1 = ClientBackpack:getGridNum(fromgrid)
        if num1 == nil or num1 < 1 then
          return
        end
        CurMainPlayer:moveItem(fromgrid, grid_index, num1)
        self:SetStuffSelectGridIndex(-1)
        self.view:RefreshStuffSelectFlag()
      else
        GetMusicManager():PlaySound2D("sounds/ui/info/crafting_error.ogg", 1)
      end
    end
  elseif grid_index == 9002 or grid_index == 9005 or grid_index == 9006 then
    GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
    if ClientBackpack:getGridEnough(grid_index) == 0 or itemId == 0 then
      return
    end
    local name = ClientBackpack:getGridItemName(grid_index)
    local itemId = ClientBackpack:getGridItem(grid_index)
    local tipsContent = GetS(487, num, name)
    ShowGameTips(tipsContent, 1)
    BackPackAddItem(grid_index, num, 1)
    CurMainPlayer:addAchievement(1, ACHIEVEMENT_FURNACEITEM, itemId, num)
    self:UpdateResultItemShow()
  elseif grid_index == 9001 or grid_index == 9003 or grid_index == 9004 then
    if data and data.shift and isLeft then
      GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
      self:GoBackFuelFurnaceLeft(grid_index, isLeft, isRight)
    else
      self:PutFurnaceFuelItem(grid_index, isLeft, isRight)
    end
  elseif grid_index == 9000 or grid_index == 9010 or grid_index == 9011 then
    if data and data.shift and isLeft then
      GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
      self:GoBackStuffFurnaceLeft(grid_index, isLeft, isRight)
    else
      self:PutFurnaceStuffItem(grid_index, isLeft, isRight)
    end
  end
end

function MiniUIFurnaceMain:OnClickFuelListItem(context, isLeft, isRight)
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local clickIndex = itemNode:getCustomData() or 0
  local data = context:getDataValue()
  self.clickData = data
  if GetClientInfo():isMobile() then
    self:SetStuffSelectGridIndex(-1)
    self.view:RefreshStuffSelectFlag()
    self:SelectFuelGridItem(clickIndex, FURNACE_START_INDEX + 1, itemNode)
  else
    if data and data.shift and isLeft then
      self:FurnaceStuffItemOnClick(clickIndex, FURNACE_START_INDEX + 1, isLeft, isRight)
    else
      self:FurnaceFuelItemOnClick(clickIndex, FURNACE_START_INDEX + 1, isLeft, isRight)
    end
    self:UpdateFurnaceLeftFrame()
  end
end

function MiniUIFurnaceMain:RenderFuelItemNode(idx, obj)
  obj = tolua.cast(obj, "miniui.GObject")
  if #self.furnaceFuel >= idx + 1 then
    obj:setCustomData(self.furnaceFuel[idx + 1])
  else
    obj:setCustomData(-1)
  end
end

function MiniUIFurnaceMain:OnClickStuffListItem(context, isLeft, isRight)
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local clickIndex = itemNode:getCustomData() or 0
  local data = context:getDataValue()
  self.clickData = data
  if GetClientInfo():isMobile() then
    self:SetFuelSelectGridIndex(-1)
    self.view:RefreshFuelSelectFlag()
    self:SelectStuffGridItem(clickIndex, FURNACE_START_INDEX, itemNode)
  else
    if data and data.shift and isLeft then
      self:FurnaceStuffItemOnClick(clickIndex, FURNACE_START_INDEX, isLeft, isRight)
    else
      self:FurnaceFuelItemOnClick(clickIndex, FURNACE_START_INDEX, isLeft, isRight)
    end
    self:UpdateFurnaceLeftFrame()
  end
end

function MiniUIFurnaceMain:RenderStuffItemNode(idx, obj)
  obj = tolua.cast(obj, "miniui.GObject")
  if #self.furnaceStuff >= idx + 1 then
    obj:setCustomData(self.furnaceStuff[idx + 1])
  else
    obj:setCustomData(-1)
  end
end

function MiniUIFurnaceMain:GetStuffItemsData()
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
      if 0 < furnaceDef.Result then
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
      if 0 < furnaceDef.Result then
        table.insert(t_furnaceStuff, grid_index)
      end
    end
  end
  self.furnaceStuff = t_furnaceStuff
  self.furnaceFuel = t_furnaceFuel
  print("refresh GetStuffItemsData= ", self.furnaceStuff, self.furnaceFuel)
end

function MiniUIFurnaceMain:OnCloseFurnace()
  self.is_open = false
  self.fireScheduler = nil
  self.curAllProvideHeat = 0
  self.alphaV = 0
  CurMainPlayer:closeContainer()
  GetInst("MiniUIManager"):CloseUI("MiniUIFurnaceMain")
  if CurWorld:getOWID() == NewbieWorldId then
    local taskId = AccountManager:getCurNoviceGuideTask()
    if taskId == 18 then
      ShowCurNoviceGuideTask()
    end
  end
end

function MiniUIFurnaceMain:SelectFuelGridItem(fromgrid, togird, obj)
  if togird ~= 9001 then
    return
  end
  self.view:RefreshFuelSelectFlag()
  local num = ClientBackpack:getGridNum(fromgrid)
  if 0 < num then
    self:SetFuelSelectGridIndex(fromgrid)
    UpdateTipsFrame(ClientBackpack:getGridItemName(fromgrid), 0)
    obj = tolua.cast(obj, "miniui.GObject")
    local item = obj:getChild("item")
    if item then
      local selectcontroller = item:getController("isSelect")
      selectcontroller:setSelectedIndex(1)
    end
  end
end

local selectFuelGridIndex = -1

function MiniUIFurnaceMain:SetFuelSelectGridIndex(index)
  selectFuelGridIndex = index
end

function MiniUIFurnaceMain:GetFuelSelectGridIndex()
  return selectFuelGridIndex
end

function MiniUIFurnaceMain:SelectStuffGridItem(fromgrid, togird, obj)
  if togird ~= 9000 then
    return
  end
  self.view:RefreshStuffSelectFlag()
  local num = ClientBackpack:getGridNum(fromgrid)
  if 0 < num then
    self:SetStuffSelectGridIndex(fromgrid)
    UpdateTipsFrame(ClientBackpack:getGridItemName(fromgrid), 0)
    obj = tolua.cast(obj, "miniui.GObject")
    local item = obj:getChild("item")
    if item then
      local selectcontroller = item:getController("isSelect")
      selectcontroller:setSelectedIndex(1)
    end
  end
end

local selectStuffGridIndex = -1

function MiniUIFurnaceMain:SetStuffSelectGridIndex(index)
  selectStuffGridIndex = index
end

function MiniUIFurnaceMain:GetStuffSelectGridIndex()
  return selectStuffGridIndex
end
