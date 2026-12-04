UseNew_BaseAttrFrame = true
PlayerBaseAttrSetter = {}
local particles = "particles/hand2.ent"
BACK_PACK_GRID_MAX = BACK_PACK_GRID_MAX or 40
local t_ExtractPropTag = {}
local RoleFrame_NeedEndDrag = true

function AddExtractPropTag(id)
  if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
    GetInst("RoleAttrManager"):AddExtractPropTag(id)
  else
    t_ExtractPropTag[id] = true
    CheckBackpackBtnRedTag()
    print("kekeke AddExtractPropTag", t_ExtractPropTag)
  end
end

function ClearExtractPropTag()
  if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
    GetInst("RoleAttrManager"):ClearExtractPropTag()
  else
    t_ExtractPropTag = {}
  end
end

function CheckItemIsBan(grid_index, ban, icon)
  local itemId = ClientBackpack:getGridItem(grid_index)
  ban:Hide()
  if 0 < itemId and CheckAllServerBan(itemId) and 0 < AccountManager:getMultiPlayer() then
    ban:Show()
    icon:SetGray(true)
  end
end

function CheckAllServerBan(itemId)
  if RentPermitCtrl:IsRentRoom() then
    local myAuthority = PermitsCallModuleScript("getCSAuthority", AccountManager:getUin())
    if myAuthority.Type == CS_AUTHORITY_ROOM_OWNER or myAuthority.Type == CS_AUTHORITY_SUPER_MANAGER then
      return false
    end
    if PermitsCallModuleScript("getCSPlayerPermits", 0, CS_PERMIT_DANGER) == 1 and PermitsCallModuleScript("isItemBan", itemId) then
      return true
    else
      return false
    end
  elseif PermitsCallModuleScript("getPlayerPermits", 0, CS_PERMIT_DANGER) == 1 and PermitsCallModuleScript("isItemBan", itemId) then
    return true
  else
    return false
  end
end

function CheckAllServerBanByIdNumber(itemId)
  if type(itemId) ~= "number" then
    return false
  end
  return CheckAllServerBan(itemId)
end

function CheckExtractPropTag(grid_index, redTag, type)
  if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
    GetInst("RoleAttrManager"):CheckExtractPropTag(grid_index, redTag, type)
  else
    local itemId = ClientBackpack:getGridItem(grid_index)
    if type == "show" then
      if 0 < itemId and t_ExtractPropTag[itemId] then
        redTag:Show()
      else
        redTag:Hide()
      end
    elseif type == "hide" and 0 < itemId and t_ExtractPropTag[itemId] then
      t_ExtractPropTag[itemId] = nil
      redTag:Hide()
    end
  end
end

function CheckBackpackBtnRedTag()
  if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
    GetInst("RoleAttrManager"):CheckBackpackBtnRedTag()
  else
    if not ClientBackpack then
      return
    end
    for i = 1, BACK_PACK_GRID_MAX do
      local grid_index = i + BACKPACK_START_INDEX - 1
      local itemId = ClientBackpack:getGridItem(grid_index)
      if t_ExtractPropTag[itemId] then
        getglobal("PlayMainFrameBackpackRedTag"):Show()
        return
      end
    end
    getglobal("PlayMainFrameBackpackRedTag"):Hide()
  end
end

function RoleAttrFrameCloseBtn_OnClick()
  if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
    GetInst("MiniUIManager"):CloseUI("RoleAttrFrameAutoGen")
    GetInst("MiniUIManager"):CloseUI("RoleFrameAutoGen")
  else
    if IsUIFrameShown("RoleAttrFrame") then
      getglobal("RoleAttrFrame"):Hide()
    end
    getglobal("RoleFrame"):Hide()
  end
  getglobal("BackpackFrameMakeFrame"):Hide()
  if IsUIFrameShown("MItemTipsFrame") then
    getglobal("MItemTipsFrame"):Hide()
  end
  GetInst("MiniUIManager"):CloseUI("TaskMainCtrl")
  GetInst("MiniUIManager"):CloseUI("TaskSelectCtrl")
  GetInst("MiniUIManager"):CloseUI("ItemProcessingFrameAutoGen")
  if isAbroadEvn() then
    LuaGameEventTb.event("closebackpack", {})
  end
end

function RoleAttrFrameStashBtn_OnClick()
  if IsStandAloneMode() then
    return
  end
  RoleAttrFrameCloseBtn_OnClick()
  if isAbroadEvn() then
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.warehouse)
  else
    ShopJumpTabView(8)
  end
  standReportEvent("1003", "MINI_TOOL_BAR_BAG", "StorageButton", "click")
end

local m_RoleAttrTabBtnInfo = {
  preUIName = "RoleAttrFrameLabelBtn",
  {nameID = 807, uiPage = "RoleFrame"},
  {
    nameID = 808,
    uiPage = "BackpackFrameMakeFrame"
  },
  {
    nameID = 90014,
    uiPage = "TaskSystemFrame"
  }
}

function RoleattrTabBtnTemplate_OnClick(id)
  print("RoleAttrFrameLabelBtn_OnClick:")
  id = id or this:GetClientID()
  print("id = ", id)
  TemplateTabBtn2_SetState(m_RoleAttrTabBtnInfo, id)
  if id == 0 then
    return
  end
  GetInst("MiniUIManager"):CloseUI("ItemProcessingFrameAutoGen")
  for i = 1, #m_RoleAttrTabBtnInfo do
    local uiPage = m_RoleAttrTabBtnInfo[i].uiPage
    if i == id then
      getglobal(uiPage):Show()
    else
      GetInst("MiniUIManager"):CloseUI("TaskMainCtrl")
      GetInst("TaskSystemManager"):HideTaskSelectView()
      GetInst("MiniUIManager"):CloseUI("ItemProcessingFrameAutoGen")
    end
  end
  if id == 2 then
    getglobal(m_RoleAttrTabBtnInfo[2].uiPage):Hide()
    getglobal(m_RoleAttrTabBtnInfo[1].uiPage):Hide()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/adventure",
      "miniui/miniworld/compose"
    })
    GetInst("MiniUIManager"):OpenUI("ItemProcessingFrame", "miniui/miniworld/adventure", "ItemProcessingFrameAutoGen")
  end
  if id == 3 then
    getglobal(m_RoleAttrTabBtnInfo[2].uiPage):Hide()
    getglobal(m_RoleAttrTabBtnInfo[1].uiPage):Hide()
    UIPackage:addPackage("miniui/miniworld/common_comp")
    UIPackage:addPackage("miniui/miniworld/common")
    UIPackage:addPackage("miniui/miniworld/c_ingame")
    UIPackage:addPackage("miniui/miniworld/ArchiveInfoDetail")
    UIPackage:addPackage("miniui/miniworld/common_universe")
    GetInst("MiniUIManager"):OpenUI("task_main", "miniui/miniworld/newTaskSystem", "TaskMainCtrl", {tab = 1})
  end
end

function RoleAttrFrame_OnShow()
  if ClientCurGame:isInGame() and ClientCurGame:getGameStage() == 4 then
    RoleAttrFrameCloseBtn_OnClick()
  end
  HideAllFrame("RoleAttrFrame", true)
  PlayerBaseAttrSetter:Close()
  if not getglobal("RoleAttrFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  getglobal("PlayMainFrameBackpackRedTag"):Hide()
  getglobal("RoleAttrFrameLabelBtn1"):Show()
  getglobal("RoleAttrFrameLabelBtn2"):Show()
  getglobal("RoleAttrFrameStashBtn"):Show()
  RoleattrTabBtnTemplate_OnClick(0)
  press_btn("RoleAttrFrameLabelBtn1")
  if CurWorld:getOWID() == NewbieWorldId then
    getglobal("RoleAttrFrameLabelBtn2"):Hide()
  else
    getglobal("RoleAttrFrameLabelBtn2"):Show()
  end
  if gIsSingleGame then
    getglobal("RoleAttrFrameStashBtn"):Hide()
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    getglobal("RoleAttrFrameLabelBtn1"):Hide()
    getglobal("RoleAttrFrameLabelBtn2"):Hide()
    getglobal("RoleAttrFrameStashBtn"):Hide()
    getglobal("RoleFrameArmor"):Hide()
  end
  if not CheckPlayerActionState(ENABLE_STORAGE) then
    getglobal("RoleAttrFrameStashBtn"):Hide()
  end
  if not CheckPlayerActionState(ENABLE_BACKPACKCRAFT) then
    getglobal("RoleAttrFrameLabelBtn2"):Hide()
  end
  if GetInst("SceneEditorMsgHandler") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.frame.show, {
      name = "RoleAttrFrame"
    })
  end
  if not getkv("roleattrroleclick") and (not RoomInteractiveData or not RoomInteractiveData:IsSocialHallRoom()) and gFunc_isFileExist(particles) then
    getglobal("RoleFrameBkgEffect"):addBackgroundEffect(particles, 0, 150, 50, 3)
  end
  if WorldMgr and WorldMgr:isSurviveMode() then
    getglobal("RoleAttrFrameLabelBtn3"):Show()
  else
    getglobal("RoleAttrFrameLabelBtn3"):Hide()
  end
  if isAbroadEvn() and IsOpenWikiBtnShow(WikiConfigEnum.ComposePopup) then
    getglobal("BackpackFrameMakeFrameOpenWikiBtn"):Show()
  end
end

function RoleAttrFrame_OnHide()
  if RoleFrame_NeedEndDrag then
    UIEndDrag("MousePickItem")
  else
    RoleFrame_NeedEndDrag = true
  end
  ShowMainFrame()
  if not getglobal("RoleAttrFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  if EquipViewCurActor ~= nil and MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    EquipViewCurActor:detachUIModelView()
    EquipViewCurActor = nil
  end
  if gFunc_isFileExist(particles) then
    getglobal("RoleFrameBkgEffect"):deleteBackgroundEffect(particles)
  end
  if GetInst("SceneEditorMsgHandler") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.frame.hide, {
      name = "RoleAttrFrame"
    })
  end
  AdventureMode_OperCtrlPanel(0, "")
  GetInst("MiniUIManager"):CloseUI("TaskMainCtrl")
  GetInst("MiniUIManager"):CloseUI("ItemProcessingFrameAutoGen")
  GetInst("MiniUIManager"):CloseUI("TaskSelectCtrl")
end

function RoleAttrFrame_OnMouseDown()
  UIEndDrag("MousePickItem")
end

local EquipViewCurActor
local CurCategoryType = 0
local Max_Num_CategoryType = 5
local Max_Num_Equip = 6

function RoleFrame_OnLoad()
  this:setUpdateTime(0.05)
  PlayerBaseAttrSetter:Init()
  for i = 1, Max_Num_Equip / 3 do
    for j = 1, 3 do
      local index = 3 * (i - 1) + j
      local grid = getglobal("RoleFrameEquipGrid" .. index)
      grid:SetPoint("topleft", "RoleFrameEquip", "topleft", (i - 1) * 391 + 30, (j - 1) * 122 + 77)
    end
  end
  for i = 1, BACK_PACK_GRID_MAX / 6 do
    for j = 1, 6 do
      local index = 6 * (i - 1) + j
      local grid = getglobal("RoleFrameBackpackGrid" .. index)
      grid:SetPoint("topleft", "RoleFrameBackpackBkg", "topleft", (j - 1) * 83 + 9, (i - 1) * 83 + 8)
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid = getglobal("RoleFrameShortcutGrid" .. i)
    grid:SetPoint("topleft", "RoleFrameShortcut", "topleft", (i - 1) * 104 + 117, 8)
    getglobal("RoleFrameShortcutGrid" .. i .. "Num"):SetText(i)
  end
  RoleFrame_AddGameEvent()
  UpdadeCategoryBtn()
  RoleFrame_GeniusSubscibeEvents()
end

function RoleFrame_UpdateGenius(doReport)
  local geniusBtn = getglobal("RoleFrameGeniusBtn")
  if not GetInst("GeniusMgr"):IsOpenGeniusSys() then
    geniusBtn:Hide()
    return
  end
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    geniusBtn:Hide()
    return
  end
  geniusBtn:Show()
  local geniusBtnNormalBkg = getglobal("RoleFrameGeniusBtnNormalBkg")
  local geniusBtnPushedBkg = getglobal("RoleFrameGeniusBtnPushedBkg")
  local iconPath = GetInst("GeniusMgr"):GetCurEquipGeniusIcon()
  geniusBtnNormalBkg:SetTexture(iconPath)
  geniusBtnPushedBkg:SetTexture(iconPath)
  local enable = GetInst("GeniusMgr"):IsEnableSpecialProp()
  geniusBtn:SetGray(not enable)
  if doReport then
    RoleFrame_ReportGeniusBtnRef("view")
  end
end

function RoleFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    RoleFrame_OnEvent()
  end)
end

function UpdadeCategoryBtn()
  local t_CategoryInfo = {
    {
      nameId = 813,
      uvname = "icon_sort_all.png",
      w = 22,
      h = 22
    },
    {
      nameId = 814,
      uvname = "icon_sort_equip.png",
      w = 21,
      h = 21
    },
    {
      nameId = 815,
      uvname = "icon_sort_tool.png",
      w = 22,
      h = 22
    },
    {
      nameId = 816,
      uvname = "icon_sort_block.png",
      w = 22,
      h = 22
    },
    {
      nameId = 817,
      uvname = "icon_sort_material.png",
      w = 21,
      h = 17
    }
  }
  for i = 1, Max_Num_CategoryType do
    local type = getglobal("RoleFrameCategoryFrameType" .. i)
    local icon1 = getglobal(type:GetName() .. "Icon1")
    local icon2 = getglobal(type:GetName() .. "Icon2")
    local name = getglobal(type:GetName() .. "Name")
    type:SetPoint("top", "RoleFrameCategoryFrameBkg", "top", 0, (i - 1) * 46)
    name:SetText(GetS(t_CategoryInfo[i].nameId))
    if t_CategoryInfo[i].uvname == "" then
      icon1:Hide()
    else
      icon1:Show()
      icon1:SetTexUV(t_CategoryInfo[i].uvname)
      icon1:SetSize(t_CategoryInfo[i].w, t_CategoryInfo[i].h)
    end
  end
end

function RoleFrame_OnEvent()
  local ge = GameEventQue:getCurEvent()
  if arg1 == "GE_BACKPACK_CHANGE" and getglobal("RoleFrame"):IsShown() then
    local grid_index = ge.body.backpack.grid_index
    if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1000 then
      UpdateBackpackOneGrids(grid_index, 0)
    elseif grid_index < 0 then
      UpdateBackpackAllGrids()
    elseif grid_index >= EQUIP_START_INDEX and grid_index < EQUIP_START_INDEX + 1000 then
      UpdateOneEquipGrid(grid_index)
      UpdateRoleFrameDefenseBar()
    end
  end
end

SwapBlinkBtnName = nil
SwapBlinkTime = 4

function RoleFrame_OnUpdate()
  if SwapBlinkBtnName ~= nil then
    local blinkTexture = getglobal(SwapBlinkBtnName .. "Check")
    if SwapBlinkTime > 0 then
      SwapBlinkTime = SwapBlinkTime - 1
      if blinkTexture:IsShown() then
        blinkTexture:Hide()
      else
        blinkTexture:Show()
      end
    else
      if blinkTexture:IsShown() then
        blinkTexture:Hide()
      end
      SwapBlinkBtnName = nil
      SwapBlinkTime = 4
    end
  end
end

function SetEquipCheckGrid(gridName)
  for i = 1, Max_Num_Equip do
    local check = getglobal("RoleFrameEquipGrid" .. i .. "Check")
    check:Hide()
  end
  if gridName ~= nil then
    local check = getglobal(gridName .. "Check")
    check:Show()
  end
end

local mouseMove = false
local isclick = false
local rotateAngle = 0

function RoleFrameRotateView_OnMouseDown()
  InitModelViewAngle = getglobal("RoleFrameEquipActorView"):getRotateAngle()
  mouseMove = false
  local posX = getglobal("RoleFrameEquipActorView"):getActorPosX()
  local posY = getglobal("RoleFrameEquipActorView"):getActorPosY()
  if arg3 > posX - 100 and arg3 < posX + 100 then
    isclick = true
  else
    isclick = false
  end
  rotateAngle = InitModelViewAngle
end

function RoleFrameRotateView_OnMouseMove()
  local angle = (arg1 - arg3) * 1
  if 360 < angle then
    angle = angle - 360
  end
  if angle < -360 then
    angle = angle + 360
  end
  angle = angle + InitModelViewAngle
  getglobal("RoleFrameEquipActorView"):setRotateAngle(angle)
  if angle ~= rotateAngle then
    mouseMove = true
  end
end

function RoleFrameRotateView_OnMouseUp()
  if not mouseMove and isclick then
    if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
      return
    end
    if not getkv("roleattrroleclick") and gFunc_isFileExist(particles) then
      getglobal("RoleFrameBkgEffect"):deleteBackgroundEffect(particles)
    end
    setkv("roleattrroleclick", true)
    GetPlayer2Model()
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
      if lobbyIsAvtModel then
        local inst = GetInst("SkinShopRecommendConfig")
        local tabData = inst:getTabData()
        local shoptabDta = GetInst("ShopDataManager"):getTabData()
        ShopJumpTabView(shoptabDta.customSkinLib, nil, {
          tabType = tabData.ownedCustomSkinLib.index,
          callback = refreshFunc
        })
        standby1 = 2
      elseif lobbyIsSkinModel or skinid and 0 < skinid then
        local shoptabDta = GetInst("ShopDataManager"):getTabData()
        ShopJumpTabView(shoptabDta.skinLib, nil, {tabType = 2, callback = refreshFunc})
        standby1 = 1
      else
        local shoptabDta = GetInst("ShopDataManager"):getTabData()
        ShopJumpTabView(shoptabDta.role, nil, {callback = refreshFunc})
        standby1 = 3
      end
    elseif lobbyIsAvtModel and btnState then
      ShopJumpTabView(3, nil, {tabType = 2, callback = refreshFunc})
      standby1 = 2
    elseif lobbyIsSkinModel or skinid and 0 < skinid then
      ShopJumpTabView(2, nil, {tabType = 2, callback = refreshFunc})
      standby1 = 1
    else
      ShopJumpTabView(5, nil, {callback = refreshFunc})
      standby1 = 3
    end
    standReportEvent("1003", "MINI_TOOL_BAR_BAG", "RoleButton", "click", {
      standby1 = tostring(standby1),
      standby2 = tostring(WorldMgr:getGameMode())
    })
  end
end

function UpdateRideGrid()
  local ride = CurMainPlayer:getRidingHorse()
  if ride ~= nil then
    local icon = getglobal("RoleFrameEquipGrid6Icon")
    local horseDef = ride:getHorseDef()
    if horseDef ~= nil and isShapeShiftHorse(horseDef.ID) ~= true then
      icon:SetTexture("ui/rideicons/" .. horseDef.ID .. ".png")
    else
      SetNullGrid("RoleFrameEquipGrid6")
    end
  else
    SetNullGrid("RoleFrameEquipGrid6")
  end
end

function UpdateEquipAllGrid()
  for i = 1, 5 do
    local grid_index = EQUIP_START_INDEX + i - 1
    UpdateOneEquipGrid(grid_index)
  end
end

function UpdateOneEquipGrid(grid_index)
  local n = grid_index + 1 - EQUIP_START_INDEX
  local icon = getglobal("RoleFrameEquipGrid" .. n .. "Icon")
  local num = getglobal("RoleFrameEquipGrid" .. n .. "Count")
  local durBkg = getglobal("RoleFrameEquipGrid" .. n .. "DurBkg")
  local dur = getglobal("RoleFrameEquipGrid" .. n .. "Duration")
  UpdateGridContent(icon, num, durBkg, dur, grid_index)
end

function SetBackpackCheckGrid(gridName, frameName, gridNum)
  frameName = frameName or "RoleFrameBackpackGrid"
  gridNum = gridNum or BACK_PACK_GRID_MAX
  for i = 1, gridNum do
    local check = getglobal(frameName .. i .. "Check")
    check:Hide()
  end
  if gridName ~= nil then
    local check = getglobal(gridName .. "Check")
    check:Show()
  end
end

function UpdateBackpackAllGrids()
  if CurCategoryType == 0 then
    for i = 1, BACK_PACK_GRID_MAX do
      local gridName = "RoleFrameBackpackGrid" .. i
      local grid_index = getglobal(gridName):GetClientID() - 1
      local itemId = ClientBackpack:getGridItem(grid_index)
      if itemId == 0 then
        SetNullGrid(gridName)
      else
        UpdateBackpackOneGrids(grid_index, i)
      end
    end
    return
  end
  local t_GridShowItemIdx = {}
  local t_GridNoShowItemIdx = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = i + BACKPACK_START_INDEX - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local itemDef = ItemDefCsv:get(itemId)
    if itemId ~= 0 and itemDef ~= nil then
      if CurCategoryType == 0 or itemDef.FilterType == CurCategoryType then
        table.insert(t_GridShowItemIdx, grid_index)
      else
        table.insert(t_GridNoShowItemIdx, grid_index)
      end
    else
      table.insert(t_GridNoShowItemIdx, grid_index)
    end
  end
  for i = 1, #t_GridShowItemIdx do
    UpdateBackpackOneGrids(t_GridShowItemIdx[i], i)
  end
  local idx = 1
  for i = #t_GridShowItemIdx + 1, BACK_PACK_GRID_MAX do
    local gridName = "RoleFrameBackpackGrid" .. i
    SetNullGrid(gridName)
    local grid_index = t_GridNoShowItemIdx[idx]
    getglobal("RoleFrameBackpackGrid" .. i):SetClientID(grid_index + 1)
    idx = idx + 1
  end
end

function FindIdx2GridIndex(grid_index)
  for i = 1, BACK_PACK_GRID_MAX do
    local grid = getglobal("RoleFrameBackpackGrid" .. i)
    if grid:GetClientID() == grid_index + 1 then
      return i
    end
  end
  return 0
end

function UpdateBackpackOneGrids(grid_index, idx)
  if idx == 0 then
    idx = FindIdx2GridIndex(grid_index)
  end
  if 0 < idx and idx <= BACK_PACK_GRID_MAX then
    local grid = getglobal("RoleFrameBackpackGrid" .. idx)
    grid:SetClientID(grid_index + 1)
    local icon = getglobal("RoleFrameBackpackGrid" .. idx .. "Icon")
    local num = getglobal("RoleFrameBackpackGrid" .. idx .. "Count")
    local durBkg = getglobal("RoleFrameBackpackGrid" .. idx .. "DurBkg")
    local dur = getglobal("RoleFrameBackpackGrid" .. idx .. "Duration")
    local redTag = getglobal("RoleFrameBackpackGrid" .. idx .. "RedTag")
    local ban = getglobal("RoleFrameBackpackGrid" .. idx .. "Ban")
    CheckItemIsBan(grid_index, ban, icon)
    UpdateGridContent(icon, num, durBkg, dur, grid_index)
    CheckExtractPropTag(grid_index, redTag, "show")
  end
end

function SetShortcutCheckGrid(gridName, frameName)
  frameName = frameName or "RoleFrameShortcutGrid"
  for i = 1, MAX_SHORTCUT do
    local check = getglobal(frameName .. i .. "Check")
    check:Hide()
  end
  if gridName ~= nil then
    local check = getglobal(gridName .. "Check")
    check:Show()
  end
end

function UpdateRoleFrameShortcutAllGrid()
  for i = 1, MAX_SHORTCUT do
    UpdateRoleFrameShortcutOneGrid(ClientBackpack:getShortcutStartIndex() + i - 1)
  end
end

function UpdateRoleFrameShortcutOneGrid(grid_index)
  local idx = grid_index + 1 - ClientBackpack:getShortcutStartIndex()
  if 0 < idx and idx <= 8 then
    local icon = getglobal("RoleFrameShortcutGrid" .. idx .. "Icon")
    local num = getglobal("RoleFrameShortcutGrid" .. idx .. "Count")
    local durBkg = getglobal("RoleFrameShortcutGrid" .. idx .. "DurBkg")
    local dur = getglobal("RoleFrameShortcutGrid" .. idx .. "Duration")
    UpdateGridContent(icon, num, durBkg, dur, grid_index)
    local ban = getglobal("RoleFrameShortcutGrid" .. idx .. "Ban")
    CheckItemIsBan(grid_index, ban, icon)
  end
end

function RoleFrame_OnShow()
  local player = ClientCurGame:getMainPlayer()
  local modelView = getglobal("RoleFrameEquipActorView")
  EquipViewCurActor = player
  player:attachUIModelView(modelView)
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
    ClientGetRoleAvatarInfo(AccountManager:getUin(), AccountManager:avatar_seat_current())
  end
  modelView:setRotateAngle(-25)
  getglobal("RoleFrameName"):SetText(AccountManager:getNickName())
  local uiVipIcon1 = getglobal("RoleFrameVipIcon1")
  local uiVipIcon2 = getglobal("RoleFrameVipIcon2")
  UpdateAccountVipIcons(uiVipIcon1, uiVipIcon2)
  if EquipViewCurActor and EquipViewCurActor:isFishNeedUp() then
    getglobal("RoleFrameEquipActorView"):playActorAnim(100502, 0)
  else
    getglobal("RoleFrameEquipActorView"):stopActorAnim(100502, 0)
  end
  local headIndex = AccountManager:getRoleModel()
  getglobal("RoleFrameHeadIcon"):SetTexture("ui/roleicons/" .. headIndex .. ".png")
  UpdateEquipAllGrid()
  UpdateRideGrid()
  UpdateRoleFrameDefenseBar()
  SetCurCategoryType(0)
  UpdateBackpackAllGrids()
  UpdateRoleFrameShortcutAllGrid()
  getglobal("RoleFrameStarBkg"):Show()
  getglobal("RoleFrameStarNum"):Show()
  getglobal("RoleFrameStarNumBkg"):Show()
  getglobal("RoleFrameStarNumPro"):Show()
  if CurWorld:isCreateRunMode() then
    getglobal("RoleFrameStarBkg"):SetTexUV("juese_xingxing03.png")
  elseif CurWorld:isExtremityMode() then
    getglobal("RoleFrameStarBkg"):SetTexUV("juese_xingxing02.png")
  elseif CurWorld:isFreeMode() then
    getglobal("RoleFrameStarBkg"):SetTexUV("juese_xingxing06.png")
  elseif CurWorld:isGameMakerRunMode() then
    getglobal("RoleFrameStarBkg"):SetTexUV("juese_xingxing04.png")
  elseif CurWorld:isSurviveMode() then
    getglobal("RoleFrameStarBkg"):SetTexUV("juese_xingxing05.png")
  elseif CurWorld:isCreativeMode() or CurWorld:isGameMakerMode() then
    getglobal("RoleFrameStarBkg"):Hide()
    getglobal("RoleFrameStarNum"):Hide()
    getglobal("RoleFrameStarNumBkg"):Hide()
    getglobal("RoleFrameStarNumPro"):Hide()
  end
  getglobal("RoleFrameEquip"):Show()
  getglobal("RoleFrameHeadTitle"):SetText(GetS(16289))
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    getglobal("RoleFrameStarBkg"):Hide()
    getglobal("RoleFrameStarNum"):Hide()
    getglobal("RoleFrameStarNumBkg"):Hide()
    getglobal("RoleFrameStarNumPro"):Hide()
    getglobal("RoleFrameEquip"):Hide()
    getglobal("RoleFrameHeadTitle"):SetText(GetS(294))
  end
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  getglobal("RoleFrameStarNum"):SetText(starNum)
  if CurWorld:isGodMode() then
    getglobal("RoleFrameCreateBackPackBtn"):Show()
  else
    getglobal("RoleFrameCreateBackPackBtn"):Hide()
  end
  if SingleEditorFrame_Switch_New then
    GetInst("ModsLibEditorItemPartMgr"):InitAvatorBtnInfo(false)
  end
  SetItemIcon(getglobal("RoleFramePaintGridIcon"), ITEM_PAINTTANK)
  SetBackpackCheckPaintGrid(false)
  Paint_ReportEvent("MINI_TOOL_BAR_BAG", "GraffitiTool", "view")
  if HasUIFrame("RoleFramePaintGridRedTag") then
    local uin = AccountManager:getUin()
    if getkv("BackPackPaint_Onlick" .. uin) then
      getglobal("RoleFramePaintGridRedTag"):Hide()
    else
      getglobal("RoleFramePaintGridRedTag"):Show()
    end
  end
  if AccountManager:getMultiPlayer() == 0 or IsRoomOwner() then
    standReportEvent("1003", "MINI_TOOL_BAR_BAG", "-", "view")
  else
    standReportEvent("1001", "MINI_TOOL_BAR_BAG", "-", "view")
  end
  RoleFrame_UpdateGenius(true)
  getglobal("RoleFrameHeadIcon"):Hide()
end

function RoleFrame_OnHide()
  if EquipViewCurActor ~= nil then
    EquipViewCurActor:detachUIModelView()
    EquipViewCurActor = nil
  end
  getglobal("RoleFrameCategoryFrame"):Hide()
  SetEquipCheckGrid(nil)
  SetShortcutCheckGrid(nil)
  SetBackpackCheckGrid(nil)
  selectBackpackGrid = -1
  getglobal("RoleFrameArmorTips"):Hide()
  if SwapBlinkBtnName ~= nil then
    local blinkTexture = getglobal(SwapBlinkBtnName .. "Check")
    blinkTexture:Hide()
    SwapBlinkBtnName = nil
    SwapBlinkTime = 4
  end
end

function RoleFrameBackpack_OnMouseDown()
  UIEndDrag("MousePickItem")
end

function RoleFrameBackpackSortBtn_OnClick()
  CurMainPlayer:sortPack(BACKPACK_START_INDEX)
  SetBackpackCheckGrid(nil)
end

function GetNullGridIndex()
  for i = 1, MAX_SHORTCUT do
    local grid_index = i + ClientBackpack:getShortcutStartIndex() - 1
    local itemid = ClientBackpack:getGridItem(grid_index)
    if itemid == 0 then
      return grid_index
    end
  end
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = i + BACKPACK_START_INDEX - 1
    local itemid = ClientBackpack:getGridItem(grid_index)
    if itemid == 0 and i <= 30 then
      return grid_index
    end
  end
  return -1
end

function GetGridBtnName2GridIndex(grid_index)
  for i = 1, MAX_SHORTCUT do
    local grid = getglobal("RoleFrameShortcutGrid" .. i)
    if grid:GetClientID() == grid_index + 1 then
      return grid:GetName()
    end
  end
  for i = 1, BACK_PACK_GRID_MAX do
    local grid = getglobal("RoleFrameBackpackGrid" .. i)
    if grid:GetClientID() == grid_index + 1 then
      return grid:GetName()
    end
  end
  return nil
end

function WearEquip2Grid(grid_index)
  local equipSlot = ToolType2EquipSlot(ClientBackpack:getGridToolType(grid_index))
  if 0 < equipSlot then
    CurMainPlayer:swapItem(grid_index, equipSlot)
    local index = equipSlot - EQUIP_START_INDEX + 1
    SwapBlinkBtnName = "RoleFrameEquipGrid" .. index
    HideCurSelectGridCheck()
    selectBackpackGrid = -1
  end
end

function DeEquip2Grid(grid_index)
  local togrid_index = GetNullGridIndex()
  if togrid_index ~= -1 then
    CurMainPlayer:swapItem(grid_index, togrid_index)
    SwapBlinkBtnName = GetGridBtnName2GridIndex(togrid_index)
    SetEquipCheckGrid(nil)
  end
end

function CategoryBtnTemplate_OnClick()
  getglobal("RoleFrameCategoryFrame"):Hide()
  SetCurCategoryType(this:GetClientID() - 1)
  UpdateBackpackAllGrids()
  SetGategoryBtnNameColor()
  getglobal("RoleFrameBackpackCategoryBtnArrow"):MirrorVertically()
end

function RoleFrameBackpackCategoryBtn_OnClick()
  local ui = getglobal("RoleFrameCategoryFrame")
  if ui:IsShown() then
    ui:Hide()
  else
    ui:Show()
  end
  getglobal("RoleFrameBackpackCategoryBtnArrow"):MirrorVertically()
end

function RoleFrameCategoryFrameBtn_OnClick()
  getglobal("RoleFrameCategoryFrame"):Hide()
end

function RoleFrameCategoryFrame_OnShow()
  SetGategoryBtnNameColor()
end

function SetCurCategoryType(type)
  CurCategoryType = type
  local t_TypeNameId = {
    813,
    814,
    815,
    816,
    817
  }
  getglobal("RoleFrameBackpackCategoryBtnName"):SetText(GetS(t_TypeNameId[type + 1]))
end

function SetGategoryBtnNameColor()
  for i = 1, Max_Num_CategoryType do
    local type = getglobal("RoleFrameCategoryFrameType" .. i)
    local name = getglobal("RoleFrameCategoryFrameType" .. i .. "Name")
    local bkg = getglobal("RoleFrameCategoryFrameType" .. i .. "Bkg")
    if 0 < CurCategoryType and type:GetClientID() - 1 == CurCategoryType then
      name:SetTextColor(255, 255, 255)
      bkg:Show()
    else
      if isAbroadEvn() then
      else
        name:SetTextColor(185, 185, 185)
      end
      bkg:Hide()
    end
  end
end

function RoleFrameCategoryFrame_OnClick()
  getglobal("RoleFrameCategoryFrame"):Hide()
end

function RoleFrameCreateBackPackBtn_OnClick()
  RoleFrame_NeedEndDrag = false
  RoleAttrFrameCloseBtn_OnClick()
  if selectBackpackGrid ~= -1 then
    local index = 0
    local boxTexture
    if selectBackpackGrid >= ClientBackpack:getShortcutStartIndex() and selectBackpackGrid < ClientBackpack:getShortcutStartIndex() + 1000 then
      index = selectBackpackGrid - ClientBackpack:getShortcutStartIndex() + 1
      boxTexture = getglobal("RoleFrameShortcutGrid" .. index .. "Check")
    else
      index = selectBackpackGrid - BACKPACK_START_INDEX + 1
      boxTexture = getglobal("RoleFrameBackpackGrid" .. index .. "Check")
    end
    if boxTexture ~= nil then
      boxTexture:Hide()
    end
    selectBackpackGrid = -1
  end
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_bag)
  else
    getglobal("CreateBackpackFrame"):Show()
  end
end

function UpdateRoleFrameDefenseBar()
  local point = MainPlayerAttrib:getArmorPointLua(0)
  local value = point / 100 > 1 and 1 or point / 100
  if UseNew_BaseAttrFrame then
    UpdateRoleFrameArmorTips()
  else
    getglobal("RoleFrameArmorVal"):SetText("\195\151" .. math.floor(point + 0.5))
    local tips = getglobal("RoleFrameArmorTips")
    if tips:IsShown() then
      UpdateRoleFrameArmorTips()
    end
  end
end

function GetCurEquipArmorPoint(type)
  local point = 0
  for i = 1, 5 do
    local grid_index = EQUIP_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local dur = ClientBackpack:getGridDuration(grid_index)
    local toolDef = ToolDefCsv:get(itemId)
    if toolDef then
      local maxDur = toolDef.Duration
      if type == "armorrange" then
        point = point + toolDef.Armors[1] * (dur / maxDur)
      elseif type == "armormagic" then
        point = point + toolDef.Armors[9] * (dur / maxDur)
      end
    end
  end
  return point
end

PlayerBaseAttrSetter = {
  Init = function(self)
    if self.hasInit then
      return
    end
    self.rootui = "RoleFrameBaseAttr"
    self.groupHeight = 110
    self.itemHeight = 36
    self.curGroupIndex = 0
    self.curItemIndex = 0
    self.GroupList = {
      {
        titleName = GetS(34179),
        itemList = {
          {
            PATTR = PATTR_ATTACKPHY,
            icon = {
              uvName = "icon_atk",
              w = "17",
              h = "17"
            },
            title = GetS(34180),
            basePoint = 100,
            detailList = {
              {
                title = GetS(34233),
                basePoint = 100,
                increment = 10,
                nAttackType = ATTACK_PUNCH
              },
              {
                title = GetS(34234),
                basePoint = 100,
                increment = 10,
                nAttackType = ATTACK_RANGE
              },
              {
                title = GetS(34235),
                basePoint = 100,
                increment = 10,
                nAttackType = ATTACK_EXPLODE
              }
            }
          },
          {
            PATTR = PATTR_ATTACKELEM,
            icon = {
              uvName = "icon_matk",
              w = "12",
              h = "17"
            },
            title = GetS(34181),
            basePoint = 50,
            detailList = {
              {
                title = GetS(34236),
                basePoint = 50,
                increment = 5,
                nAttackType = ATTACK_FIRE
              },
              {
                title = GetS(34237),
                basePoint = 50,
                increment = 5,
                nAttackType = ATTACK_POISON
              },
              {
                title = GetS(34238),
                basePoint = 50,
                increment = 5,
                nAttackType = ATTACK_WITHER
              }
            }
          }
        }
      },
      {
        titleName = GetS(34182),
        itemList = {
          {
            PATTR = PATTR_DEFPHY,
            icon = {
              uvName = "icon_def",
              w = "15",
              h = "17"
            },
            title = GetS(34183),
            basePoint = 100,
            detailList = {
              {
                title = GetS(34239),
                basePoint = 100,
                increment = 10,
                nDefenseType = ATTACK_PUNCH
              },
              {
                title = GetS(34240),
                basePoint = 100,
                increment = 10,
                nDefenseType = ATTACK_RANGE
              },
              {
                title = GetS(34241),
                basePoint = 100,
                increment = 10,
                nDefenseType = ATTACK_EXPLODE
              }
            }
          },
          {
            PATTR = PATTR_DEFELEM,
            icon = {
              uvName = "icon_mdef",
              w = "15",
              h = "17"
            },
            title = GetS(34184),
            basePoint = 40,
            detailList = {
              {
                title = GetS(34242),
                basePoint = 40,
                increment = 8,
                nDefenseType = ATTACK_FIRE
              },
              {
                title = GetS(34243),
                basePoint = 40,
                increment = 8,
                nDefenseType = ATTACK_POISON
              },
              {
                title = GetS(34244),
                basePoint = 40,
                increment = 8,
                nDefenseType = ATTACK_WITHER
              },
              {
                title = GetS(33060),
                basePoint = 40,
                increment = 8,
                nDefenseType = ATTACK_ICE
              }
            }
          }
        }
      },
      {
        titleName = GetS(34185),
        itemList = {
          {
            PATTR = PATTR_SPEED,
            icon = {
              uvName = "icon_dex",
              w = "14",
              h = "14"
            },
            title = GetS(34186),
            basePoint = 10
          }
        }
      }
    }
    self.hasInit = true
  end,
  EntryBtnClick = function(self)
    self:Init()
    local frame = getglobal(self.rootui)
    if frame:IsShown() then
      self:Close()
    else
      self:Open()
    end
  end,
  Open = function(self)
    self:Init()
    local frame = getglobal(self.rootui)
    if frame:IsShown() then
      frame:Hide()
    else
      frame:Show()
      self:Update()
    end
  end,
  Close = function(self)
    self:Init()
    local frame = getglobal(self.rootui)
    if frame:IsShown() then
      frame:Hide()
    end
  end,
  Update = function(self)
    self:Init()
    self:load()
    self:updateView()
  end,
  load = function(self)
    for i = 1, #self.GroupList do
      for j = 1, #self.GroupList[i].itemList do
        local itemCfg = self.GroupList[i].itemList[j]
        local basePoint = 0
        if itemCfg.PATTR then
          basePoint = self:GetBaseAttr(itemCfg.PATTR)
        end
        itemCfg.basePoint = basePoint
        if itemCfg.detailList then
          for k = 1, #itemCfg.detailList do
            itemCfg.detailList[k].basePoint = basePoint
            local increment = 0
            if itemCfg.detailList[k].nAttackType then
              increment = self:GetAttactIncrement(itemCfg.detailList[k].nAttackType, basePoint)
            elseif itemCfg.detailList[k].nDefenseType then
              increment = self:GetDefenseIncrement(itemCfg.detailList[k].nDefenseType, basePoint)
            end
            increment = string.format("%.1f", increment)
            increment = tonumber(increment)
            itemCfg.detailList[k].increment = increment
          end
        end
      end
    end
  end,
  GetPlayerAttr = function(self)
    if CurMainPlayer then
      local playerAttr = CurMainPlayer:getPlayerAttrib()
      if playerAttr then
        return playerAttr
      end
    end
    return nil
  end,
  GetBaseAttr = function(self, PATTR, DefenseType)
    local point = 0
    local playerAttr = self:GetPlayerAttr()
    if playerAttr then
      if PATTR == PATTR_DEFPHY then
        if DefenseType then
          point = playerAttr:getArmorPoint(DefenseType)
        else
          point = playerAttr:getArmorPoint(PHYSICS_ATTACK)
        end
      elseif PATTR == PATTR_DEFELEM then
        if DefenseType then
          point = playerAttr:getArmorPoint(DefenseType)
        else
          point = playerAttr:getArmorPoint(MAX_MAGIC_ATTACK)
        end
      else
        point = playerAttr:getPlayerBaseAttr(PATTR)
      end
    end
    if PATTR == PATTR_SPEED then
      point = playerAttr:getMoveSpeed()
      point = string.format("%.1f", point)
    end
    point = string.format("%.1f", point)
    return point
  end,
  GetAttactIncrement = function(self, nType, basePoint)
    local sumPoint = 0
    local increment = 0
    local playerAttr = self:GetPlayerAttr()
    if playerAttr then
      sumPoint = playerAttr:getAttackPoint(nType)
      sumPoint = playerAttr:getAttackPointWithStatus(nType, sumPoint)
    end
    increment = sumPoint - basePoint
    return increment
  end,
  GetDefenseIncrement = function(self, nType, basePoint)
    local sumPoint = 0
    local increment = 0
    local playerAttr = self:GetPlayerAttr()
    if playerAttr then
      sumPoint = playerAttr:getArmorPoint(nType)
      sumPoint = playerAttr:getAromrPointWithStatus(nType, sumPoint)
    end
    increment = sumPoint - basePoint
    return increment
  end,
  updateView = function(self)
    local y = 0
    for i = 1, #self.GroupList do
      local groupUI = self.rootui .. "Group" .. i
      local group = getglobal(groupUI)
      local itemY = 30
      group:SetPoint("top", self.rootui, "top", 0, y)
      group:SetClientID(i)
      getglobal(groupUI .. "Title"):SetText(self.GroupList[i].titleName)
      y = y + self.groupHeight
      for j = 1, 4 do
        local itemUI = self.rootui .. "Group" .. i .. "Item" .. j
        local item = getglobal(itemUI)
        getglobal(itemUI .. "Icon"):Hide()
        if j <= #self.GroupList[i].itemList then
          local itemCfg = self.GroupList[i].itemList[j]
          local icon = getglobal(itemUI .. "Icon")
          local title = getglobal(itemUI .. "Title")
          local value = getglobal(itemUI .. "Value")
          local itemChecked = getglobal(itemUI .. "Checked")
          local ArrayIcon = getglobal(itemUI .. "ArrayIcon")
          item:Show()
          item:SetPoint("top", groupUI, "top", 0, itemY)
          item:SetClientID(j)
          icon:SetTexUV(itemCfg.icon.uvName)
          icon:SetSize(itemCfg.icon.w, itemCfg.icon.h)
          icon:Show()
          title:SetText(itemCfg.title)
          value:SetText(itemCfg.basePoint)
          itemY = itemY + self.itemHeight
          if itemCfg.detailList and 0 < #itemCfg.detailList then
            ArrayIcon:Show()
          else
            ArrayIcon:Hide()
          end
          if self.curGroupIndex == i and self.curItemIndex == j then
            itemChecked:Show()
          else
            itemChecked:Hide()
          end
        else
          item:Hide()
        end
      end
    end
    if getglobal(self.rootui .. "DetailFrame"):IsShown() then
      self:updateDetailView()
    end
  end,
  updateItemChecked = function(self)
    for i = 1, #self.GroupList do
      local groupUI = self.rootui .. "Group" .. i
      for j = 1, 3 do
        local itemUI = self.rootui .. "Group" .. i .. "Item" .. j
        if j <= #self.GroupList[i].itemList then
          local itemChecked = getglobal(itemUI .. "Checked")
          if self.curGroupIndex == i and self.curItemIndex == j then
            itemChecked:Show()
          else
            itemChecked:Hide()
          end
        end
      end
    end
  end,
  updateDetailView = function(self)
    local curGroupIndex = self.curGroupIndex
    local curItemIndex = self.curItemIndex
    if curGroupIndex <= 0 or curItemIndex <= 0 then
      return
    end
    local detailList = self.GroupList[curGroupIndex].itemList[curItemIndex].detailList
    local detailFrameUI = self.rootui .. "DetailFrame"
    local parentItemUI = self.rootui .. "Group" .. curGroupIndex .. "Item" .. curItemIndex
    local y = 30
    local itemHeight = 36
    getglobal(detailFrameUI):SetPoint("left", parentItemUI, "right", 8, 0)
    getglobal(detailFrameUI .. "Title"):SetText("\232\175\166\230\131\133")
    for i = 1, 4 do
      local itemUI = detailFrameUI .. "Item" .. i
      local item = getglobal(itemUI)
      if item then
        if i <= #detailList then
          local title = getglobal(itemUI .. "Title")
          local icon = getglobal(itemUI .. "Icon")
          local arrayIcon = getglobal(itemUI .. "ArrayIcon")
          local value = getglobal(itemUI .. "Value")
          local txtValue = "#cdfdbc9" .. detailList[i].basePoint .. "#n" .. "#c01c10f"
          if 0 <= detailList[i].increment then
            txtValue = txtValue .. " +" .. detailList[i].increment .. "#n"
          else
            txtValue = txtValue .. " " .. detailList[i].increment .. "#n"
          end
          item:Show()
          item:SetPoint("topleft", detailFrameUI, "topleft", 0, y)
          title:SetText(detailList[i].title)
          title:SetAnchorOffset(8, 0)
          value:SetText(txtValue)
          icon:Hide()
          arrayIcon:Hide()
          y = y + itemHeight
        else
          item:Hide()
        end
      end
    end
  end,
  OnItemClick = function(self)
    local detailFrameUI = self.rootui .. "DetailFrame"
    local detailFrame = getglobal(detailFrameUI)
    local itemIndex = this:GetClientID()
    local groupIndex = this:GetParentFrame():GetClientID()
    if itemIndex <= 0 or groupIndex <= 0 then
      return
    end
    if detailFrame:IsShown() and groupIndex == self.curGroupIndex and itemIndex == self.curItemIndex then
      detailFrame:Hide()
      self.curGroupIndex = 0
      self.curItemIndex = 0
    elseif self.GroupList[groupIndex].itemList[itemIndex].detailList then
      detailFrame:Show()
      self.curGroupIndex = groupIndex
      self.curItemIndex = itemIndex
      self:updateItemChecked()
      self:updateDetailView()
    end
  end
}

function RoleFrameArmor_OnClick()
  if UseNew_BaseAttrFrame then
    PlayerBaseAttrSetter:EntryBtnClick()
  else
    local tips = getglobal("RoleFrameArmorTips")
    if not tips:IsShown() then
      tips:Show()
      UpdateRoleFrameArmorTips()
    else
      tips:Hide()
      getglobal("RoleFrameArmorTipsDesc"):Clear()
    end
  end
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("RoleFrameBaseAttr", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        PlayerBaseAttrSetter:EntryBtnClick()
      end
    }, true, true)
  end
end

function UpdateRoleFrameArmorTips()
  if UseNew_BaseAttrFrame then
    if PlayerBaseAttrSetter then
      PlayerBaseAttrSetter:Update()
      return
    end
  else
    local point = string.format("%.1f", MainPlayerAttrib:getArmorPointLua(0))
    local subInjury = string.format("%.1f", point / (point + 20) * 100)
    local text = GetS(441, point, subInjury) .. "\n"
    point = string.format("%.1f", GetCurEquipArmorPoint("armorrange"))
    subInjury = string.format("%.1f", point / (point + 20) * 100)
    text = text .. GetS(4894, point, subInjury) .. "\n"
    point = string.format("%.1f", GetCurEquipArmorPoint("armormagic"))
    subInjury = string.format("%.1f", point / (point + 20) * 100)
    text = text .. GetS(4895, point, subInjury) .. [[


]]
    text = text .. GetS(444) .. "\n" .. GetS(445)
    getglobal("RoleFrameArmorTipsDesc"):SetText(text, 255, 255, 255)
  end
end

function RoleFrameArmorTips_OnClick()
  getglobal("RoleFrameArmorTips"):Hide()
  getglobal("RoleFrameArmorTipsDesc"):Clear()
end

function RoleFrame_GeniusBtn_OnClick()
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

function RoleFrame_ReportGeniusBtnRef(eventName)
  local enableSpecialProp = GetInst("GeniusMgr"):IsEnableSpecialProp()
  local stb1 = 0
  local gType = GetInst("GeniusMgr"):GetCurGeniusType()
  if gType then
    local gLv = GetInst("GeniusMgr"):GetGeniusLvByType(gType)
    stb1 = gType .. "_" .. gLv
  end
  local stb2 = enableSpecialProp and 2 or 1
  if AccountManager:getMultiPlayer() == 0 or IsRoomOwner() then
    standReportEvent("1003", "MINI_TOOL_BAR_BAG", "Skill", eventName, {standby1 = stb1, standby2 = stb2})
  else
    standReportEvent("1001", "MINI_TOOL_BAR_BAG", "Skill", eventName, {standby1 = stb1, standby2 = stb2})
  end
end

function SetBackpackCheckPaintGrid(bl)
  bSelectPaintGrid = bl
  local roleFrameCtrl
  if GetInst("MiniUIManager"):IsShown("RoleFrame") then
    roleFrameCtrl = GetInst("MiniUIManager"):GetCtrl("RoleFrame")
  end
  if bl then
    if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
      if roleFrameCtrl then
        roleFrameCtrl:VisiblePaintCheck(true)
      end
    else
      getglobal("RoleFramePaintGridCheck"):Show()
    end
  else
    if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
      if roleFrameCtrl then
        roleFrameCtrl:VisiblePaintCheck(false)
      end
    else
      getglobal("RoleFramePaintGridCheck"):Hide()
    end
    if getglobal("MItemTipsFrame"):IsShown() then
      getglobal("MItemTipsFrame"):Hide()
    end
  end
end

function GetMax_Num_CategoryType()
  return Max_Num_CategoryType
end

function GetCurCategoryType()
  return CurCategoryType
end

function RoleFrame_GeniusSubscibeEvents()
  local eventsTab = {
    {
      name = "RespUpgradeGenius",
      callback = RoleFrame_GeniusEquipCallback
    },
    {
      name = "RespEquipGenius",
      callback = RoleFrame_GeniusDemoutCallback
    },
    {
      name = "RespDemountGenius",
      callback = RoleFrame_GeniusUpgradeCallback
    }
  }
  for _, eventInfo in pairs(eventsTab) do
    local eventName = eventInfo.name
    local callback = eventInfo.callback
    if not eventName or not callback then
      return
    end
    SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
    SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
      local param = context:GetParamData()
      if not param then
        return
      end
      if not getglobal("RoleFrame"):IsShown() then
        return
      end
      return callback(param)
    end)
  end
end

function RoleFrame_GeniusEquipCallback(param)
  local code = param.code
  if code == ErrorCode.OK then
    RoleFrame_UpdateGenius()
  end
end

function RoleFrame_GeniusDemoutCallback(param)
  local code = param.code
  if code == ErrorCode.OK then
    RoleFrame_UpdateGenius()
  end
end

function RoleFrame_GeniusUpgradeCallback(param)
  local code = param.code
  if code == ErrorCode.OK then
    RoleFrame_UpdateGenius()
  end
end

function BackpackFrameMakeFrameOpenWikiBtn_OnClick()
  OpenWiki(WikiConfigEnum.ComposePopup)
end
