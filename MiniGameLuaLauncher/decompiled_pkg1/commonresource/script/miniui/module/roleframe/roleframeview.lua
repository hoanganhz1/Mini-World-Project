local RoleFrameView = Class("RoleFrameView", ClassList.UIBaseView)

function RoleFrameView:Create(param)
  return ClassList.RoleFrameView.new(param)
end

function RoleFrameView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(501)
end

function RoleFrameView:InitView(ctrl, model)
  self.ctrl = ctrl
  self.model = model
  self.actor = nil
  self.actorviewMidX = self.widgets.ld_equipActorView:getX() + self.widgets.ld_equipActorView:getWidth() / 2
  self.actorviewTop = self.widgets.ld_equipActorView:getY()
  self.actorviewBottom = self.actorviewTop + self.widgets.ld_equipActorView:getHeight()
  self:InitBaseAttr()
  self:InitEquip()
  self:InitBackpackGrid()
  self:InitShortcuts()
  self:InitCategory()
  self:InitStar()
  self:InitOtherComp()
end

function RoleFrameView:DoHide()
  if ClientCurGame then
    ClientCurGame:getMainPlayer():detachUIModelView()
  end
  local particles = GetInst("RoleAttrManager"):GetParticles()
  if gFunc_isFileExist(particles) and self.widgets.ld_bkgEffect then
    self.widgets.ld_bkgEffect:getOrInitModelView():deleteBackgroundEffect(particles)
  end
end

function RoleFrameView:DoShow()
  self:UpdateBodyModelview()
  self:UpdateNickname(AccountManager:getNickName())
  self:UpdateVip()
  self:UpdateBaseAttr()
  self:UpdateShortcuts()
  self:UpdateStarRef()
  self:UpdateEquip()
  self:UpdateTitle()
  self:UpdateCreateBackPackBtn()
  self:InitAvatorBtnInfo()
  self:UpdatePaint()
  self:RefreshGeniusBtn()
  if AccountManager:getMultiPlayer() == 0 or IsRoomOwner() then
    standReportEvent("1003", "MINI_TOOL_BAR_BAG", "-", "view")
  else
    standReportEvent("1001", "MINI_TOOL_BAR_BAG", "-", "view")
  end
end

function RoleFrameView:UpdateTitle()
  self.widgets.title_top_title:setText(GetS(16289))
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    self.widgets.title_top_title:setText(GetS(294))
  end
end

function RoleFrameView:DoUpdateBodyModelview()
  self:DetachActorBodyUI()
  local modelView = self.widgets.ld_equipActorView:getOrInitModelView()
  local player = ClientCurGame:getMainPlayer()
  local roleBody = player:getUIViewBody()
  self.actor = roleBody
  modelView:attachActorBody(roleBody)
  local skinid = player:getSkinID()
  if skinid and 0 < skinid then
    local skindef = RoleSkinCsv:get(skinid)
    if skindef and skindef.Effect then
      modelView:playEffect(skindef.Effect, 0)
    end
  end
  if skinid == 90 or skinid == 96 then
    local body = modelView:getActorBody()
    body = tolua.cast(body, "ActorBody")
    if body then
      body:setRealScale(0.8)
    end
  end
  local playerCustomModel = CurMainPlayer:getCustomModel()
  if playerCustomModel and 0 < string.len(playerCustomModel) then
  else
    local btnState = GetInst("ModsLibEditorItemPartMgr"):getBtnState()
    if isAbroadEvn() and btnState then
      ClientGetRoleAvatarInfo(AccountManager:getUin(), AccountManager:avatar_seat_current())
    else
      local curSeatID = AccountManager:avatar_seat_current()
      if btnState and 0 < curSeatID then
        ClientGetRoleAvatarInfo(AccountManager:getUin(), AccountManager:avatar_seat_current())
      end
    end
  end
  modelView:setRotateAngle(-25)
  if player and player.isFishNeedUp and player:isFishNeedUp() then
    modelView:getActorBody():playAnimBySeqId(100502)
  else
    modelView:getActorBody():stopAnimBySeqId(100502)
  end
  local particles = GetInst("RoleAttrManager"):GetParticles()
  if not getkv("roleattrroleclick") and (not RoomInteractiveData or not RoomInteractiveData:IsSocialHallRoom()) and gFunc_isFileExist(particles) and self.widgets.ld_bkgEffect.getOrInitModelView then
    self.widgets.ld_bkgEffect:getOrInitModelView():addBackgroundEffect(particles, 0, 150, 50)
  end
  self:RegisterTouchEvent()
end

function RoleFrameView:UpdateBodyModelview()
  if not ClientCurGame then
    return
  end
  local player = ClientCurGame:getMainPlayer()
  player:attachUIModelView(nil, 0, 1)
end

function RoleFrameView:DetachActorBodyUI()
  if self.actor then
    self.widgets.ld_equipActorView:getOrInitModelView():detachActorBody(self.actor)
    self.actor = nil
  end
end

function RoleFrameView:RegisterTouchEvent()
  self._start_pos = {x = 0, y = 0}
  self._yawAngle = 0
  if self.widgets.ld_touchView.touchBeginKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.ld_touchView, self.widgets.ld_touchView.touchBeginKey)
  end
  self.widgets.ld_touchView.touchBeginKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.ld_touchView, UIEventType_TouchBegin, function(obj, context)
    self:ModelViewLoaderTouchBegin(obj, context)
  end)
  if self.widgets.ld_touchView.touchMoveKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.ld_touchView, self.widgets.ld_touchView.touchMoveKey)
  end
  self.widgets.ld_touchView.touchMoveKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.ld_touchView, UIEventType_TouchMove, function(obj, context)
    self:ModelViewLoaderTouchMove(obj, context)
  end)
  if self.widgets.ld_touchView.touchEndKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.ld_touchView, self.widgets.ld_touchView.touchEndKey)
  end
  self.widgets.ld_touchView.touchEndKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.ld_touchView, UIEventType_TouchEnd, function(obj, context)
    self:ModelViewLoaderTouchEnd(obj, context)
  end)
end

function RoleFrameView:ModelViewLoaderTouchBegin(obj, context)
  local loader = self.widgets.ld_equipActorView
  if loader and loader.getOrInitModelView then
    self._yawAngle = loader:getOrInitModelView():getCameraYaw()
    self._start_pos = context:getInput():getPosition()
    context:captureTouch()
  end
end

function RoleFrameView:ModelViewLoaderTouchMove(obj, context)
  local loader = self.widgets.ld_equipActorView
  if loader and loader.getOrInitModelView then
    local cur_pos = context:getInput():getPosition()
    local deltaX = cur_pos.x - self._start_pos.x
    local angleX = self._yawAngle + deltaX
    loader:getOrInitModelView():setRotateAngle(-angleX)
  end
end

function RoleFrameView:ModelViewLoaderTouchEnd(obj, context)
  local loader = self.widgets.ld_equipActorView
  if loader and loader.getOrInitModelView then
    local cur_pos = context:getInput():getPosition()
    local gPos = context:getInput():getPosition()
    local locationInputPos = self.widgets.ld_touchView:globalToLocal(gPos)
    local width = self.widgets.ld_touchView:getWidth()
    local deltaX = cur_pos.x - self._start_pos.x
    if locationInputPos.x > 40 and locationInputPos.x < width - 40 and cur_pos.y > self.actorviewTop and cur_pos.y < self.actorviewBottom and math.abs(deltaX) < 5 then
      self:DoActorViewClick(obj, context)
    end
  end
end

function RoleFrameView:DoActorViewClick(obj, context)
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    return
  end
  if not getkv("roleattrroleclick") then
    local particles = GetInst("RoleAttrManager"):GetParticles()
    if gFunc_isFileExist(particles) and self.widgets.ld_bkgEffect.getOrInitModelView then
      self.widgets.ld_bkgEffect:getOrInitModelView():deleteBackgroundEffect(particles)
    end
  end
  setkv("roleattrroleclick", true)
  local player = ClientCurGame:getMainPlayer()
  local skinid = player:getSkinID()
  
  local function refreshFunc()
    if SingleEditorFrame_Switch_New then
      local btnState = GetInst("ModsLibEditorItemPartMgr"):getBtnState()
      GetInst("ModsLibEditorItemPartMgr"):UpdateAvatorByState(btnState)
    end
  end
  
  local btnState = GetInst("ModsLibEditorItemPartMgr"):getBtnState()
  local standby1
  if isAbroadEvn() then
    CheckLobbyAvtMode()
    local shoptabData = GetInst("ShopDataManager"):getTabData()
    if lobbyIsAvtModel then
      ShopJumpTabView(shoptabData.customSkinLibSub, nil, {callback = refreshFunc})
      standby1 = 2
    elseif lobbyIsSkinModel or skinid and 0 < skinid then
      ShopJumpTabView(shoptabData.skinLib, nil, {callback = refreshFunc})
      standby1 = 1
    else
      ShopJumpTabView(shoptabData.role, nil, {callback = refreshFunc})
      standby1 = 3
    end
  elseif lobbyIsAvtModel and btnState then
    if IsStoreOpen and IsStoreOpen() then
      ShopJumpTabView(28, nil, {callback = refreshFunc})
    else
      ShopJumpTabView(3, nil, {tabType = 2, callback = refreshFunc})
    end
    standby1 = 2
  elseif lobbyIsSkinModel or skinid and 0 < skinid then
    if IsStoreOpen and IsStoreOpen() then
      ShopJumpTabView(28, nil, {callback = refreshFunc})
    else
      ShopJumpTabView(2, nil, {tabType = 2, callback = refreshFunc})
    end
    standby1 = 1
  else
    ShopJumpTabView(5, nil, {callback = refreshFunc})
    standby1 = 3
    if IsStoreOpen and IsStoreOpen() then
      ShopJumpTabView(28, nil, {callback = refreshFunc})
    else
      ShopJumpTabView(5, nil, {callback = refreshFunc})
    end
    standby1 = 3
  end
  standReportEvent("1003", "MINI_TOOL_BAR_BAG", "RoleButton", "click", {
    standby1 = tostring(standby1),
    standby2 = tostring(WorldMgr:getGameMode())
  })
end

function RoleFrameView:InitBaseAttr()
  self.widgets.node_baseAttr:setVisible(false)
  self.widgets.node_DetailFrame:setVisible(false)
end

function RoleFrameView:UpdateBaseAttr()
  GetInst("RoleAttrManager"):UpdateBaseAttr()
  local BaseAttrGroupList = GetInst("RoleAttrManager"):GetBaseAttrGroupList()
  local curGroupIndex = self.model:GetCurBaseAttrGroupIndex()
  local curItemIndex = self.model:GetCurBaseAttrItemIndex()
  local bkgHeight = 0
  for i = 1, #BaseAttrGroupList do
    local group = self.widgets["node_baseAttr_node_Group" .. i]
    local title = self.widgets["node_baseAttr_node_Group" .. i .. "_title"]
    if group and title then
      group:setCustomData({idx = i})
      title:setText(BaseAttrGroupList[i].titleName)
      local groupCtrl = group:getController("ItemNumCtrl")
      local itemNum = #BaseAttrGroupList[i].itemList
      groupCtrl:setSelectedIndex(itemNum - 1)
      local gHelper = self.widgets["node_baseAttr_node_Group" .. i .. "_ghelper"]
      local gHelperHeight = gHelper:getHeight()
      bkgHeight = bkgHeight + gHelperHeight
      group:setHeight(gHelperHeight)
      for j = 1, itemNum do
        if j <= BaseAttrGroupList[i].itemListMaxNum then
          local item = self.widgets["node_baseAttrNode_Group" .. i .. "Btn_item" .. j]
          local itemCfg = BaseAttrGroupList[i].itemList[j]
          local icon = item:getChild("icon")
          local title = item:getChild("title")
          local value = item:getChild("value")
          local itemChecked = item:getChild("img_checked")
          local arrayIcon = item:getChild("arrayIcon")
          item:setVisible(true)
          item:setCustomData({idx = j})
          icon:setURL("ui://RoleAttrFrame/images/" .. itemCfg.icon.uvName)
          icon:setSize(itemCfg.icon.w, itemCfg.icon.h)
          icon:setVisible(true)
          title:setText(itemCfg.title)
          value:setText(itemCfg.basePoint)
          if itemCfg.detailList and 0 < #itemCfg.detailList then
            arrayIcon:setVisible(true)
          else
            arrayIcon:setVisible(false)
          end
          if curGroupIndex == i and curItemIndex == j then
            itemChecked:setVisible(true)
          else
            itemChecked:setVisible(false)
          end
        end
      end
    end
  end
  self.widgets.node_baseAttr_imgBkg:setHeight(bkgHeight)
  if self.widgets.node_DetailFrame:isVisible() then
    self:UpdateBaseAttrDetail()
  end
end

function RoleFrameView:UpdateBaseAttrDetail()
  local curGroupIndex = self.model:GetCurBaseAttrGroupIndex()
  local curItemIndex = self.model:GetCurBaseAttrItemIndex()
  if curGroupIndex <= 0 or curItemIndex <= 0 then
    self.widgets.node_DetailFrame:setVisible(false)
    return
  end
  local BaseAttrGroupList = GetInst("RoleAttrManager"):GetBaseAttrGroupList()
  local detailList = BaseAttrGroupList[curGroupIndex].itemList[curItemIndex].detailList
  self.widgets.node_DetailFrame_title:setText(GetS(34232))
  local detailItemMaxNum = BaseAttrGroupList[curGroupIndex].itemList[curItemIndex].detailItemMaxNum
  for i = 1, detailItemMaxNum do
    local item = self.widgets["node_baseAttrNode_DetailFrameBtn_Item" .. i]
    if item then
      if i <= #detailList then
        local icon = item:getChild("icon")
        local title = item:getChild("title")
        local value = item:getChild("value")
        local itemChecked = item:getChild("img_checked")
        local arrayIcon = item:getChild("arrayIcon")
        local txtValue = "#cdfdbc9" .. detailList[i].basePoint .. "#n" .. "#c01c10f"
        if 0 <= detailList[i].increment then
          txtValue = txtValue .. " +" .. detailList[i].increment .. "#n"
        else
          txtValue = txtValue .. " " .. detailList[i].increment .. "#n"
        end
        item:setVisible(true)
        icon:setVisible(false)
        itemChecked:setVisible(false)
        arrayIcon:setVisible(false)
        title:setText(detailList[i].title)
        value:setText(GenerateUBBStr(txtValue))
      else
        item:setVisible(false)
      end
    end
  end
end

function RoleFrameView:ChangeBaseAttrVisible()
  local isVisible = self.widgets.node_baseAttr:isVisible()
  if not isVisible then
    self:UpdateBaseAttr()
  end
  self.widgets.node_baseAttr:setVisible(not isVisible)
end

function RoleFrameView:ChangeBaseAttrItemCheckedState(oldGroupIdx, oldItemIdx)
  local oldItem = self.widgets["node_baseAttrNode_Group" .. oldGroupIdx .. "Btn_item" .. oldItemIdx]
  if oldItem then
    local itemChecked = oldItem:getChild("img_checked")
    itemChecked:setVisible(false)
  end
  local curGroupIndex = self.model:GetCurBaseAttrGroupIndex()
  local curItemIndex = self.model:GetCurBaseAttrItemIndex()
  local newItem = self.widgets["node_baseAttrNode_Group" .. curGroupIndex .. "Btn_item" .. curItemIndex]
  if newItem then
    local itemChecked = newItem:getChild("img_checked")
    itemChecked:setVisible(true)
  end
end

function RoleFrameView:ChangeBaseAttrDetailShow()
  local curGroupIndex = self.model:GetCurBaseAttrGroupIndex()
  local curItemIndex = self.model:GetCurBaseAttrItemIndex()
  if curGroupIndex == 0 or curItemIndex == 0 then
    self.widgets.node_DetailFrame:setVisible(false)
  else
    self.widgets.node_DetailFrame:setVisible(true)
    self:UpdateBaseAttrDetail()
    local posY = 0
    for i = 1, self.define.BaseAttrGroupMaxNum do
      if i < curGroupIndex then
        local group = self.widgets["node_baseAttr_node_Group" .. i]
        if group then
          posY = posY + group:getHeight()
        end
      else
        break
      end
    end
    local detailHeight = self.widgets.node_DetailFrame:getHeight()
    posY = posY + curItemIndex * 40 - detailHeight / 2
    self.widgets.node_DetailFrame:setY(posY)
  end
end

function RoleFrameView:DoGroupItemClicked(oldGroupIdx, oldItemIdx)
  self:ChangeBaseAttrItemCheckedState(oldGroupIdx, oldItemIdx)
  self:ChangeBaseAttrDetailShow()
end

function RoleFrameView:HideBaseAttr()
  self.widgets.node_baseAttr:setVisible(false)
end

function RoleFrameView:InitEquip()
  local grid_index_tab = {
    8000,
    8001,
    8002,
    8003,
    8004,
    8006
  }
  for i = 1, self.define.EquipMaxNum do
    local grid = self.widgets["node_equipRoleFrameEquipGrid" .. i]
    local bkgIcon = grid:getChild("bkgIcon")
    local config = self.define.EquipConfig[i]
    if config then
      bkgIcon:setSize(config.w, config.h)
      bkgIcon:setURL(config.icon)
    end
    self:SetNullEquipGrid(grid)
    grid:setCustomData(grid_index_tab[i])
  end
end

function RoleFrameView:UpdateEquip()
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    self.widgets.node_equip:setVisible(false)
  else
    self.widgets.node_equip:setVisible(true)
    self:UpdateEquipGrid()
  end
end

function RoleFrameView:SetEquipCheckGrid(idx)
  for i = 1, self.define.EquipMaxNum do
    local grid = self.widgets["node_equipRoleFrameEquipGrid" .. i]
    local img_Check = grid:getChild("img_Check")
    img_Check:setVisible(i == idx)
  end
end

function RoleFrameView:UpdateEquipGrid()
  self:UpdateRealEquip()
  self:UpdateRideGrid()
end

function RoleFrameView:UpdateRealEquip()
  for i = 1, 5 do
    local grid = self.widgets["node_equipRoleFrameEquipGrid" .. i]
    local grid_index = EQUIP_START_INDEX + i - 1
    self:UpdateOneEquipGrid(grid, grid_index)
  end
end

function RoleFrameView:UpdateOneEquipGrid(grid, grid_index)
  self:UpdateOneGrid(grid, grid_index)
  local bkgIcon = grid:getChild("bkgIcon")
  bkgIcon:setVisible(true)
end

function RoleFrameView:UpdateOneGrid(grid, grid_index)
  if not grid then
    return
  end
  local fumo_effect1 = grid:getChild("img_FumoEffect1")
  local fumo_effect2 = grid:getChild("img_FumoEffect2")
  local lbl_count = grid:getChild("lbl_Count")
  local bar_duration = grid:getChild("bar_Duration")
  local icon = grid:getChild("icon")
  local img_Check = grid:getChild("img_Check")
  img_Check:setVisible(false)
  local itemid = ClientBackpack:getGridItem(grid_index)
  if itemid == 0 then
    fumo_effect1:setVisible(false)
    fumo_effect2:setVisible(false)
    lbl_count:setVisible(false)
    bar_duration:setVisible(false)
    icon:setVisible(false)
    return
  end
  if itemid == ITEM_LETTERS and 0 <= grid_index and 0 < string.len(ClientBackpack:getGridUserdataStr(grid_index)) then
    itemid = ITEM_LETTERS_USED
  end
  local userdata_str = ClientBackpack:getGridUserdataStr(grid_index)
  MiniuiSetItemIcon(itemid, icon, userdata_str)
  icon:setVisible(true)
  fumo_effect2:setVisible(false)
  if IsShowRuneOrEnchantGridEffect(grid_index, itemid) then
    fumo_effect1:setVisible(true)
  else
    fumo_effect1:setVisible(false)
  end
  lbl_count:setVisible(true)
  local count = ClientBackpack:getGridNum(grid_index)
  if 1 < count then
    lbl_count:setText(count)
  else
    lbl_count:setText("")
  end
  local maxdurVal = 0
  if IsInHomeLandMap and IsInHomeLandMap() then
    if maxDuration then
      maxdurVal = maxDuration
    end
  else
    maxdurVal = ClientBackpack:getGridMaxDuration(grid_index)
  end
  icon:setGrayed(false)
  if CheckAllServerBan(itemid) and 0 < AccountManager:getMultiPlayer() then
    icon:setGrayed(true)
  end
  if 0 < maxdurVal then
    local durVal = ClientBackpack:getGridDuration(grid_index)
    local durPercent = durVal / maxdurVal
    if 1 < durPercent then
      durPercent = 1
    end
    if durPercent < 0 then
      durPercent = 0
    end
    if durPercent == 0 then
      icon:setGrayed(true)
    end
    local durBar = bar_duration:getChild("bar")
    if 0.8 < durPercent then
      durBar:setColor({
        r = 0,
        g = 144,
        b = 0
      })
    elseif 0.6 < durPercent then
      durBar:setColor({
        r = 1,
        g = 72,
        b = 1
      })
    elseif 0.4 < durPercent then
      durBar:setColor({
        r = 128,
        g = 72,
        b = 0
      })
    elseif 0.2 < durPercent then
      durBar:setColor({
        r = 255,
        g = 144,
        b = 0
      })
    else
      durBar:setColor({
        r = 255,
        g = 0,
        b = 0
      })
    end
    bar_duration:setMax(maxdurVal)
    bar_duration:setMin(0)
    bar_duration:setValue(durVal)
    if durVal == maxdurVal then
      bar_duration:setVisible(false)
    else
      bar_duration:setVisible(true)
    end
  else
    bar_duration:setVisible(false)
  end
end

function RoleFrameView:UpdateRideGrid()
  local ride = CurMainPlayer:getRidingHorse()
  local rideGrid = self.widgets.node_equipRoleFrameEquipGrid6
  if ride then
    local horseDef = ride:getHorseDef()
    if horseDef and not isShapeShiftHorse(horseDef.ID) then
      local icon = rideGrid:getChild("icon")
      icon:setURL("ui/rideicons/" .. horseDef.ID .. ".png")
      icon:setVisible(true)
    else
      self:SetNullEquipGrid(rideGrid)
    end
  else
    self:SetNullEquipGrid(rideGrid)
  end
end

function RoleFrameView:SetNullEquipGrid(grid)
  self:SetNullGrid(grid)
  local bkgIcon = grid:getChild("bkgIcon")
  bkgIcon:setVisible(true)
end

function RoleFrameView:SetNullGrid(grid)
  if not grid then
    return
  end
  local fumo_effect1 = grid:getChild("img_FumoEffect1")
  local fumo_effect2 = grid:getChild("img_FumoEffect2")
  local lbl_count = grid:getChild("lbl_Count")
  local bar_duration = grid:getChild("bar_Duration")
  local icon = grid:getChild("icon")
  local img_Check = grid:getChild("img_Check")
  fumo_effect1:setVisible(false)
  fumo_effect2:setVisible(false)
  lbl_count:setVisible(false)
  bar_duration:setVisible(false)
  icon:setVisible(false)
  img_Check:setVisible(false)
end

function RoleFrameView:InitBackpackGrid()
  self.widgets.node_backpackList_backpack:getScrollPane():setTouchable(false)
  self:UpdateBackpackAllGrids()
end

function RoleFrameView:UpdateBackpackAllGrids()
  self.widgets.node_backpackList_backpack:setNumItems(self.define.BackpackGridMaxNum)
end

function RoleFrameView:UpdateOneBackpackGrid(grid, grid_index, itemId)
  if itemId == 0 then
    self:SetNullBackpackGrid(grid)
    return
  end
  self:UpdateOneGrid(grid, grid_index)
  local icon = grid:getChild("icon")
  local node_Unlock = grid:getChild("node_Unlock")
  local img_Ban = grid:getChild("img_Ban")
  local img_RedTag = grid:getChild("img_RedTag")
  local img_NewTagBG = grid:getChild("img_NewTagBG")
  local lbl_NewTag = grid:getChild("lbl_NewTag")
  node_Unlock:setVisible(false)
  img_Ban:setVisible(false)
  img_RedTag:setVisible(false)
  img_NewTagBG:setVisible(false)
  lbl_NewTag:setVisible(false)
  if GetInst("RoleAttrManager"):IsItemBan(itemId) then
    img_Ban:setVisible(true)
    icon:setGrayed(true)
  end
  GetInst("RoleAttrManager"):CheckExtractPropTag(grid_index, img_RedTag, "show")
end

function RoleFrameView:SetNullBackpackGrid(grid)
  if not grid then
    return
  end
  local fumo_effect1 = grid:getChild("img_FumoEffect1")
  local fumo_effect2 = grid:getChild("img_FumoEffect2")
  local icon = grid:getChild("icon")
  local bar_duration = grid:getChild("bar_Duration")
  local lbl_Count = grid:getChild("lbl_Count")
  local node_Unlock = grid:getChild("node_Unlock")
  local img_Ban = grid:getChild("img_Ban")
  local img_Check = grid:getChild("img_Check")
  local img_RedTag = grid:getChild("img_RedTag")
  local img_NewTagBG = grid:getChild("img_NewTagBG")
  local lbl_NewTag = grid:getChild("lbl_NewTag")
  fumo_effect1:setVisible(false)
  fumo_effect2:setVisible(false)
  icon:setVisible(false)
  bar_duration:setVisible(false)
  lbl_Count:setVisible(false)
  node_Unlock:setVisible(false)
  img_Ban:setVisible(false)
  img_Check:setVisible(false)
  img_RedTag:setVisible(false)
  img_NewTagBG:setVisible(false)
  lbl_NewTag:setVisible(false)
end

function RoleFrameView:BackpackGridsRenderer(grid, idx, itemId)
  grid:setCustomData(idx)
  self:UpdateOneBackpackGrid(grid, idx, itemId)
end

function RoleFrameView:InitShortcuts()
  for i = 1, self.define.ShortcutMaxNum do
    local shortcut = self.widgets["node_shortcutRoleFrameShortcutGrid" .. i]
    local fumoEffect1 = shortcut:getChild("img_FumoEffect1")
    local fumoEffect2 = shortcut:getChild("img_FumoEffect2")
    local icon = shortcut:getChild("icon")
    local bar_duration = shortcut:getChild("bar_Duration")
    local lbl_count = shortcut:getChild("lbl_Count")
    local img_Check = shortcut:getChild("img_Check")
    local lbl_CoolingPercent = shortcut:getChild("lbl_CoolingPercent")
    local img_Ban = shortcut:getChild("img_Ban")
    local lbl_Num = shortcut:getChild("lbl_Num")
    fumoEffect1:setVisible(false)
    fumoEffect2:setVisible(false)
    icon:setVisible(false)
    bar_duration:setVisible(false)
    lbl_count:setVisible(false)
    img_Check:setVisible(false)
    lbl_CoolingPercent:setVisible(false)
    img_Ban:setVisible(false)
    lbl_Num:setVisible(false)
    lbl_Num:setText(i)
  end
end

function RoleFrameView:UpdateShortcuts()
  for i = 1, self.define.ShortcutMaxNum do
    local grid = self.widgets["node_shortcutRoleFrameShortcutGrid" .. i]
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    grid:setCustomData(grid_index)
    self:UpdateOneShortcutsGrid(grid, grid_index)
  end
end

function RoleFrameView:SetShortcutCheckGrid(idx)
  for i = 1, self.define.ShortcutMaxNum do
    local grid = self.widgets["node_shortcutRoleFrameShortcutGrid" .. i]
    local img_Check = grid:getChild("img_Check")
    img_Check:setVisible(i == idx)
  end
end

function RoleFrameView:SetBackpackCheckGrid(targetGridIndex)
  local allNum = self.widgets.node_backpackList_backpack:numChildren()
  for i = 1, allNum do
    local item = self.widgets.node_backpackList_backpack:getChildAt(i - 1)
    if item then
      local grid_index = item:getCustomData() or 0
      local img_Check = item:getChild("img_Check")
      img_Check:setVisible(targetGridIndex == grid_index)
    end
  end
end

function RoleFrameView:UpdateOneShortcutsGrid(grid, grid_index)
  if not grid then
    return
  end
  self:UpdateOneGrid(grid, grid_index)
  local icon = grid:getChild("icon")
  local lbl_CoolingPercent = grid:getChild("lbl_CoolingPercent")
  local img_Ban = grid:getChild("img_Ban")
  lbl_CoolingPercent:setVisible(false)
  img_Ban:setVisible(false)
  if GetInst("RoleAttrManager"):IsItemBanByGridIndex(grid_index) then
    img_Ban:setVisible(true)
    icon:setGrayed(true)
  end
end

function RoleFrameView:InitCategory()
  self.widgets.node_backpackBtn_CategoryBtn:setVisible(false)
  self.widgets.node_categoryFrame:setVisible(false)
  do return end
  local curCategoryType = self.model:GetCurCategoryType()
  self.widgets.node_backpackBtn_CategoryBtnTitle:setText(GetS(self.define.CateageTypeConfig[curCategoryType].nameId))
  self.widgets.node_backpackBtn_CategoryBtnArrow:setScaleY(1)
  self.widgets.node_categoryFrame:setVisible(false)
  self.widgets.node_categoryFrameList_type:getScrollPane():setTouchable(false)
  self.widgets.node_categoryFrameList_type:setNumItems(self.define.CategoryTypeMaxNum)
end

function RoleFrameView:UpdateCategory()
end

function RoleFrameView:CategoryTypeRenderer(obj, idx)
  local config = self.define.CateageTypeConfig[idx + 1]
  if not config then
    return
  end
  local item = tolua.cast(obj, "miniui.GComponent")
  local img_icon1 = item:getChild("img_icon1")
  local img_icon2 = item:getChild("img_icon2")
  local lbl_title = item:getChild("lbl_title")
  img_icon1:setVisible(true)
  img_icon1:setURL(config.icon)
  img_icon1:setSize(config.w, config.h)
  img_icon2:setVisible(false)
  lbl_title:setText(GetS(config.nameId))
  local curCategoryType = self.model:GetCurCategoryType()
  local control = item:getController("c1")
  if idx + 1 == curCategoryType and curCategoryType ~= 1 then
    control:setSelectedIndex(1)
    lbl_title:setColor({
      r = 255,
      g = 255,
      b = 255
    })
  else
    control:setSelectedIndex(0)
    lbl_title:setColor({
      r = 185,
      g = 185,
      b = 185
    })
  end
end

function RoleFrameView:ChangeCategoryFrameVisible()
  do return end
  local isVisible = self.widgets.node_categoryFrame:isVisible()
  if isVisible then
    self.widgets.node_categoryFrame:setVisible(false)
    self.widgets.node_backpackBtn_CategoryBtnArrow:setScaleY(1)
  else
    self.widgets.node_categoryFrame:setVisible(true)
    self.widgets.node_backpackBtn_CategoryBtnArrow:setScaleY(-1)
  end
end

function RoleFrameView:DoCategoryBtnClicked()
  self:ChangeCategoryFrameVisible()
end

function RoleFrameView:DoCategoryTypeClicked(idx)
  local list = self.widgets.node_categoryFrameList_type
  local allNum = list:numChildren()
  for i = 1, allNum do
    local item = list:getChildAt(i - 1)
    if item then
      local ctrl = item:getController("c1")
      local lbl_title = item:getChild("lbl_title")
      if idx == i and i ~= 1 then
        ctrl:setSelectedIndex(1)
        lbl_title:setColor({
          r = 255,
          g = 255,
          b = 255
        })
      else
        ctrl:setSelectedIndex(0)
        lbl_title:setColor({
          r = 185,
          g = 185,
          b = 185
        })
      end
    end
  end
  local curCategoryType = self.model:GetCurCategoryType()
  self.widgets.node_backpackBtn_CategoryBtnTitle:setText(GetS(self.define.CateageTypeConfig[curCategoryType].nameId))
  self:ChangeCategoryFrameVisible()
end

function RoleFrameView:InitStar()
  self.widgets.node_star:setVisible(false)
  self.widgets.node_star_prog_starNumPro:setMax(100)
  self.widgets.node_star_prog_starNumPro:setMin(0)
  self.widgets.node_star_prog_starNumPro:setValue(0)
  self.widgets.node_star_lbl_starNum:setText(0)
end

function RoleFrameView:UpdateVip()
  UpdateAccountVipIcons(self.widgets.icon_vipIcon1, self.widgets.icon_vipIcon2)
end

function RoleFrameView:UpdateStarRef()
  if CurWorld:isCreativeMode() or CurWorld:isGameMakerMode() then
    self.widgets.node_star:setVisible(false)
  else
    self.widgets.node_star:setVisible(true)
    if CurWorld:isCreateRunMode() then
      self.widgets.node_star_img_starBkg:setURL("ui://c_ingame/operate0/juese_xingxing03")
    elseif CurWorld:isExtremityMode() then
      self.widgets.node_star_img_starBkg:setURL("ui://c_ingame/operate0/juese_xingxing02")
    elseif CurWorld:isFreeMode() then
      self.widgets.node_star_img_starBkg:setURL("ui://c_ingame/operate0/juese_xingxing06")
    elseif CurWorld:isGameMakerRunMode() then
      self.widgets.node_star_img_starBkg:setURL("ui://c_ingame/operate0/juese_xingxing04")
    elseif CurWorld:isSurviveMode() then
      self.widgets.node_star_img_starBkg:setURL("ui://c_ingame/operate0/juese_xingxing05")
    end
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    self.widgets.node_star:setVisible(false)
  end
  local exp = MainPlayerAttrib:getExp()
  local starNum = math.floor(exp / EXP_STAR_RATIO)
  self.widgets.node_star_lbl_starNum:setText(starNum)
  local expBarVal = (exp - starNum * EXP_STAR_RATIO) / EXP_STAR_RATIO
  self.widgets.node_star_prog_starNumPro:setValue(100 * expBarVal)
end

function RoleFrameView:SetRoleFrameStarNum(expBarVal, starNum)
  if expBarVal < 0 then
    expBarVal = 0
  end
  if 1 < expBarVal then
    expBarVal = 1
  end
  self.widgets.node_star_prog_starNumPro:setValue(100 * expBarVal)
  self.widgets.node_star_lbl_starNum:setText(starNum)
end

function RoleFrameView:InitOtherComp()
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    self:VisibleArmor(false)
  else
    self:VisibleArmor(true)
  end
  self:RefreshGeniusBtn()
  if GetInst("GeniusMgr"):IsOpenGeniusSys() and self.widgets.btn_geniusBtn:isVisible() then
    RoleFrame_ReportGeniusBtnRef("view")
  end
end

function RoleFrameView:UpdateNickname(name)
  self.widgets.lbl_name:setText(name)
end

function RoleFrameView:VisibleArmor(show)
  self.widgets.btn_armor:setVisible(show)
end

function RoleFrameView:RefreshGeniusBtn()
  if not GetInst("GeniusMgr"):IsOpenGeniusSys() then
    self.widgets.btn_geniusBtn:setVisible(false)
    return
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    self.widgets.btn_geniusBtn:setVisible(false)
    return
  end
  local icon = self.widgets.btn_geniusBtn:getChild("icon")
  local iconPath = GetInst("GeniusMgr"):GetCurEquipGeniusIcon()
  icon:setURL(iconPath)
  self.widgets.btn_geniusBtn:setVisible(true)
  local enable = GetInst("GeniusMgr"):IsEnableSpecialProp()
  self.widgets.btn_geniusBtn:setGrayed(not enable)
end

function RoleFrameView:UpdatePaint()
  self.widgets.btn_paintGrid_redPoint:setVisible(true)
  self.widgets.btn_paintGrid_icon:setTexture(MiniuiGetItemIconTexture(ITEM_PAINTTANK))
  SetBackpackCheckPaintGrid(false)
  local uin = AccountManager:getUin()
  if getkv("BackPackPaint_Onlick" .. uin) then
    self.widgets.btn_paintGrid_redPoint:setVisible(false)
  else
    self.widgets.btn_paintGrid_redPoint:setVisible(true)
  end
  Paint_ReportEvent("MINI_TOOL_BAR_BAG", "GraffitiTool", "view")
end

function RoleFrameView:VisibleBtnPaintGridRedPoint(show)
  self.widgets.btn_paintGrid_redPoint:setVisible(show)
end

function RoleFrameView:VisiblePaintCheck(show)
  self.widgets.btn_paintGrid_check:setVisible(show)
end

function RoleFrameView:UpdateCreateBackPackBtn()
  if CurWorld:isGodMode() then
    self.widgets.btn_createBackPackBtn:setVisible(true)
  else
    self.widgets.btn_createBackPackBtn:setVisible(false)
  end
end

function RoleFrameView:InitAvatorBtnInfo()
  if SingleEditorFrame_Switch_New then
    GetInst("ModsLibEditorItemPartMgr"):InitAvatorBtnInfo(false)
  end
end

function RoleFrameView:UpdateAvatorBtnState(bNeedChangeModel, avatorBtnInfo)
  local worldSid
  local body = CurMainPlayer:getBody()
  local bodytype = body:getBodyType()
  local playerCustomModel = CurMainPlayer:getCustomModel()
  if playerCustomModel and string.len(playerCustomModel) > 0 then
    self:VisibleAvatorBtn(false)
  elseif 0 < avatorBtnInfo.curSeatID then
    self:VisibleAvatorBtn(true)
    if avatorBtnInfo.BtnState then
      self.widgets.btn_avatorBtn:setGrayed(false)
      worldSid = tostring(avatorBtnInfo.curSeatID)
    else
      self.widgets.btn_avatorBtn:setGrayed(true)
    end
    if ClientCurGame:isInGame() and bNeedChangeModel then
      local model = AccountManager:getRoleModel()
      local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), 0)
      local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
      if player then
        CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob(), worldSid)
      end
    end
  end
end

function RoleFrameView:UpdateAvatorByState(btnState, avatorBtnInfo)
  local body = CurMainPlayer and CurMainPlayer:getBody()
  avatorBtnInfo.curSeatID = AccountManager:avatar_seat_current()
  self:VisibleAvatorBtn(avatorBtnInfo.curSeatID > 0)
  avatorBtnInfo.BtnState = btnState
  if body then
    local bodytype = body:getBodyType()
    if bodytype == 3 and avatorBtnInfo.curSeatID > 0 then
      avatorBtnInfo.BtnState = true
    end
  end
  if avatorBtnInfo.BtnState then
    self.widgets.btn_avatorBtn:setGrayed(false)
  else
    self.widgets.btn_avatorBtn:setGrayed(true)
  end
end

function RoleFrameView:VisibleAvatorBtn(show)
  self.widgets.btn_avatorBtn:setVisible(show)
end

function RoleFrameView:UpdateGrid2Ban(itemId, state)
  local allNum = self.widgets.node_backpackList_backpack:numChildren()
  for i = 1, allNum do
    local grid_index = i + BACKPACK_START_INDEX - 1
    local gridItemId = ClientBackpack:getGridItem(grid_index)
    if gridItemId == itemId then
      local item = self.widgets.node_backpackList_backpack:getChildAt(i - 1)
      if item then
        local icon = item:getChild("icon")
        local img_Ban = item:getChild("img_Ban")
        img_Ban:setVisible(state)
        icon:setGrayed(state)
      end
    end
  end
  for i = 1, self.define.ShortcutMaxNum do
    local grid_index = i + ClientBackpack:getShortcutStartIndex() - 1
    local gridItemId = ClientBackpack:getGridItem(grid_index)
    if gridItemId == itemId then
      local shortcut = self.widgets["node_shortcutRoleFrameShortcutGrid" .. i]
      if shortcut then
        local icon = shortcut:getChild("icon")
        local img_Ban = shortcut:getChild("img_Ban")
        img_Ban:setVisible(state)
        icon:setGrayed(state)
      end
    end
  end
end

function RoleFrameView:isBanIconShow(itemId)
  local allNum = self.widgets.node_backpackList_backpack:numChildren()
  for i = 1, allNum do
    local grid_index = i + BACKPACK_START_INDEX - 1
    local gridItemId = ClientBackpack:getGridItem(grid_index)
    if gridItemId == itemId then
      local item = self.widgets.node_backpackList_backpack:getChildAt(i - 1)
      if item then
        local img_Ban = item:getChild("img_Ban")
        return img_Ban:isVisible()
      end
    end
  end
  for i = 1, self.define.ShortcutMaxNum do
    local grid_index = i + ClientBackpack:getShortcutStartIndex() - 1
    local gridItemId = ClientBackpack:getGridItem(grid_index)
    if gridItemId == itemId then
      local shortcut = self.widgets["node_shortcutRoleFrameShortcutGrid" .. i]
      if shortcut then
        local img_Ban = shortcut:getChild("img_Ban")
        return img_Ban:setVisible(state)
      end
    end
  end
  return false
end

function RoleFrameView:HideCurSelectGridCheck()
  local selectBackpackGrid = GetInst("RoleAttrManager"):GetSelectBackpackGrid()
  if selectBackpackGrid == -1 then
    return nil
  end
  if not ClientBackpack:isHomeLandGameMakerMode() and selectBackpackGrid >= BACKPACK_START_INDEX and selectBackpackGrid < SHORTCUT_START_INDEX + 1000 then
    local allNum = self.widgets.node_backpackList_backpack:numChildren()
    for i = 1, allNum do
      local item = self.widgets.node_backpackList_backpack:getChildAt(i - 1)
      local grid_index = item:getCustomData() or 0
      if grid_index == selectBackpackGrid then
        local img_Check = item:getChild("img_Check")
        img_Check:setVisible(false)
        break
      end
    end
  elseif selectBackpackGrid >= ClientBackpack:getShortcutStartIndex() and selectBackpackGrid < ClientBackpack:getShortcutStartIndex() + 1000 then
    for i = 1, self.define.ShortcutMaxNum do
      local shortcut = self.widgets["node_shortcutRoleFrameShortcutGrid" .. i]
      local grid_index = shortcut:getCustomData() or 0
      if grid_index == selectBackpackGrid then
        local img_Check = item:getChild("img_Check")
        img_Check:setVisible(false)
        break
      end
    end
  end
end

return RoleFrameView
