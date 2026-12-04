STORAGEBOX_GRID_MAX = 60
FUNNEL_GRID_MAX = 5
EMITTER_GRID_MAX = 10
SENSOR_GRID_MAX = 5
COLLIDER_GRID_MAX = 5
INTERPRETER_GRID_MAX = 8
CurAttachedStorage = nil
MoveStorageItemIndex = -1

function SetBoxContainerInfo(baseindex, blockId, blockpos, openOldUI)
  local boxFrame = getglobal("StorageBoxFrame")
  if baseindex == STORAGE_START_INDEX then
    if openOldUI then
      boxFrame:SetClientString("storage")
    end
  elseif baseindex == FUNNEL_START_INDEX then
    if openOldUI then
      boxFrame:SetClientString("funnel")
    end
  elseif baseindex == EMITTER_START_INDEX then
    if openOldUI then
      boxFrame:SetClientString("emitter")
    end
  elseif baseindex == SENSOR_START_INDEX then
    boxFrame:SetClientString("sensor")
  elseif baseindex == INTERPRETER_START_INDEX then
    boxFrame:SetClientString("rediointerpreter")
  elseif baseindex == COLLIDER_START_INDEX then
    boxFrame:SetClientString("collider")
  end
  for i = 1, STORAGEBOX_GRID_MAX do
    local itembtn = getglobal("StorageRightBoxStorageItem" .. i)
    itembtn:SetClientID(baseindex + i)
  end
  if openOldUI then
    boxFrame:SetClientUserData(0, blockId)
    UIFrameMgr:frameShow(boxFrame)
  end
  if blockId == 1168 then
    getglobal("SensorDistanceFrame"):Show()
  end
  print("SetBoxContainerInfo: blockId = ", blockId)
  if baseindex == STORAGE_START_INDEX and CurWorld:isSurviveMode() then
    if isAbroadEvn and isAbroadEvn() then
      if blockId ~= 730 and blockId ~= 734 and blockId ~= 757 and blockId ~= 758 and blockId ~= 759 then
        return
      end
    elseif blockId ~= 734 then
      return
    end
    print("OpenDungeonChest:")
    print("blockpos:", blockpos)
    if blockpos and blockpos.x and blockpos.y and blockpos.z then
      local _pos = (blockpos.x * 1000 + blockpos.y * 100 + blockpos.z * 10) % 10000
      local _param = {pos = _pos}
      if ArchievementGetInstance().func:canChestReport(_pos) then
        ArchievementGetInstance().func:Report2Server(1002, _param)
      end
    end
  end
end

function StorageBoxFrame_Onload()
  StorageBoxFrame_AddGameEvent()
  for i = 1, 5 do
    for j = 1, 6 do
      local itembtn = getglobal("StorageLeftBoxItem" .. (i - 1) * 6 + j)
      itembtn:SetPoint("topleft", "StorageLeftBoxPlane", "topleft", (j - 1) * 85, (i - 1) * 83)
    end
  end
  for i = 1, 10 do
    for j = 1, 6 do
      local itembtn = getglobal("StorageRightBoxStorageItem" .. (i - 1) * 6 + j)
      itembtn:SetPoint("topleft", "StorageRightBoxPlane", "topleft", (j - 1) * 85, (i - 1) * 83)
    end
  end
  local leftTitle = getglobal("StorageBoxFrameLeftTitle")
  leftTitle:SetText(GetS(294))
  local rightTitle = getglobal("StorageBoxFrameRightTitle")
  rightTitle:SetText(GetS(3004))
end

function StorageBoxFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    StorageBoxFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.UpdateStorageBoxPoint, function(context)
    NewEventBridgeOldEvent(GameEventType.UpdateStorageBoxPoint, context)
    arg1 = GameEventType.UpdateStorageBoxPoint
    StorageBoxFrame_OnEvent()
  end)
end

function StorageBoxFrame_OnEvent()
  local ge = GameEventQue:getCurEvent()
  local grid_index = ge.body.backpack.grid_index
  if arg1 == "GE_BACKPACK_CHANGE" and getglobal("StorageBoxFrame"):IsShown() then
    if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1000 then
      UpdateLeftBoxOneItem(grid_index)
    end
    if grid_index == -1 then
      UpdateRightBoxAllStorageItem()
      return
    end
    local n = 0
    if grid_index >= STORAGE_START_INDEX and grid_index < STORAGE_START_INDEX + 1000 then
      n = grid_index - STORAGE_START_INDEX + 1
    elseif grid_index >= FUNNEL_START_INDEX and grid_index < FUNNEL_START_INDEX + 1000 then
      n = grid_index - FUNNEL_START_INDEX + 1
    elseif grid_index >= EMITTER_START_INDEX and grid_index < EMITTER_START_INDEX + 1000 then
      n = grid_index - EMITTER_START_INDEX + 1
    elseif grid_index >= SENSOR_START_INDEX and grid_index < SENSOR_START_INDEX + 1000 then
      n = grid_index - SENSOR_START_INDEX + 1
    elseif grid_index >= COLLIDER_START_INDEX and grid_index < COLLIDER_START_INDEX + 1000 then
      n = grid_index - COLLIDER_START_INDEX + 1
    end
    if 0 < n then
      UpdateRightBoxOneStorageItem(grid_index, n)
    end
  end
  if arg1 == "GE_UPDATE_STORAGEBOX_POINT" and getglobal("StorageBoxFrame"):IsShown() and not getglobal("SensorDistanceFrame"):IsShown() then
    UpdateRightBoxPoint(grid_index)
  end
end

function UpdateLeftBoxAllItem()
  for i = 1, BACK_PACK_GRID_MAX do
    if i <= 30 then
      UpdateLeftBoxOneItem(BACKPACK_START_INDEX + i - 1)
    end
  end
end

function UpdateLeftBoxOneItem(grid_index)
  local n = grid_index + 1
  if grid_index >= BACKPACK_START_INDEX then
    n = n - BACKPACK_START_INDEX
  end
  local icon = getglobal("StorageLeftBoxItem" .. n .. "Icon")
  local num = getglobal("StorageLeftBoxItem" .. n .. "Count")
  local durbkg = getglobal("StorageLeftBoxItem" .. n .. "DurBkg")
  local durbar = getglobal("StorageLeftBoxItem" .. n .. "Duration")
  UpdateGridContent(icon, num, durbkg, durbar, grid_index)
end

function GetStorageBoxInfo(boxframe)
  local containerName = boxframe:GetClientString()
  local grid_num = 0
  local baseindex = 0
  if string.find(containerName, "storage") then
    grid_num = ClientBackpack:getGridCount(STORAGE_START_INDEX)
    baseindex = STORAGE_START_INDEX
  elseif string.find(containerName, "funnel") then
    grid_num = FUNNEL_GRID_MAX
    baseindex = FUNNEL_START_INDEX
  elseif string.find(containerName, "emitter") then
    grid_num = EMITTER_GRID_MAX
    baseindex = EMITTER_START_INDEX
  elseif string.find(containerName, "sensor") then
    grid_num = SENSOR_GRID_MAX
    baseindex = SENSOR_START_INDEX
  elseif string.find(containerName, "rediointerpreter") then
    grid_num = INTERPRETER_GRID_MAX
    baseindex = INTERPRETER_START_INDEX
  elseif string.find(containerName, "collider") then
    grid_num = COLLIDER_GRID_MAX
    baseindex = COLLIDER_START_INDEX
  end
  return baseindex, grid_num
end

local hasItemNum = 0

function UpdateRightBoxAllStorageItem()
  local baseindex, grid_num = GetStorageBoxInfo(getglobal("StorageBoxFrame"))
  for i = 1, grid_num do
    UpdateRightBoxOneStorageItem(baseindex + i - 1, i)
  end
end

function UpdateRightBoxPoint(grid_index)
  Log("kekeke UpdateRightBoxPoint:" .. grid_index)
  local grid_num = ClientBackpack:getGridCount(STORAGE_START_INDEX)
  local rows = 5
  if 30 < grid_num then
    rows = 10
  end
  if grid_index >= STORAGE_START_INDEX and grid_index < STORAGE_START_INDEX + grid_num then
    local index = grid_index - STORAGE_START_INDEX + 1
    if 30 < index then
      offsetY = math.ceil((index - 30) / 6) * 83
    else
      offsetY = 0
    end
    getglobal("StorageRightBoxPlane"):SetPoint("topleft", "StorageRightBox", "topleft", 0, -offsetY)
    getglobal("StorageRightBox"):setCurOffsetY(-offsetY)
  end
end

function UpdateRightBoxOneStorageItem(grid_index, n)
  local icon = getglobal("StorageRightBoxStorageItem" .. n .. "Icon")
  local num = getglobal("StorageRightBoxStorageItem" .. n .. "Count")
  local durbkg = getglobal("StorageRightBoxStorageItem" .. n .. "DurBkg")
  local durbar = getglobal("StorageRightBoxStorageItem" .. n .. "Duration")
  UpdateGridContent(icon, num, durbkg, durbar, grid_index)
end

function StorageBoxFrameUpdateBg(bigStyle)
  local bkg = getglobal("StorageBoxFrameBkg")
  local leftBkg = getglobal("StorageBoxFrameLeftBkg")
  local rightBkg = getglobal("StorageBoxFrameRightBkg")
  local divider = getglobal("StorageBoxFrameDivider")
  local slidingPlane = getglobal("StorageRightBox")
  if bigStyle then
    bkg:SetHeight(600)
    if IsUGCEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD and GetClientInfo():isPC() then
      bkg:SetPoint("bottom", "PlayShortcut", "top", 0, -20)
    else
      bkg:SetPoint("bottom", "PlayShortcut", "top", 0, 0)
    end
    leftBkg:SetHeight(454)
    rightBkg:SetHeight(454)
    divider:SetHeight(535)
    slidingPlane:SetHeight(434)
  else
    bkg:SetHeight(575)
    if IsUGCEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD and GetClientInfo():isPC() then
      bkg:SetPoint("bottom", "PlayShortcut", "top", 0, -35)
    else
      bkg:SetPoint("bottom", "PlayShortcut", "top", 0, -15)
    end
    leftBkg:SetHeight(434)
    rightBkg:SetHeight(434)
    divider:SetHeight(515)
    slidingPlane:SetHeight(414)
  end
end

function StorageBoxFrame_OnShow()
  local StorageRightBoxPlane = getglobal("StorageRightBoxPlane")
  local gridNum = 0
  local containerName = getglobal("StorageBoxFrame"):GetClientString()
  local title = getglobal("StorageBoxFrameHeadTitle")
  local rightTitle = getglobal("StorageBoxFrameRightTitle")
  getglobal("StorageBoxFrameDesc"):SetText("")
  StorageBoxFrameUpdateBg(false)
  if string.find(containerName, "storage") then
    if IsUGCEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.shortcut.show_add_empty_item)
    end
    title:SetPoint("left", "StorageBoxFrameHead", "left", 33, 0)
    title:SetText(GetS(3004))
    local blockId = getglobal("StorageBoxFrame"):GetClientUserData(0)
    if blockId ~= nil then
      local itemdef = ItemDefCsv:get(blockId)
      if itemdef then
        rightTitle:SetText(itemdef.Name)
      end
    end
    if blockId == 998 then
      getglobal("StorageBoxFrameDesc"):SetText(GetS(744))
    elseif blockId == 999 then
      getglobal("StorageBoxFrameDesc"):SetText(GetS(745))
    end
    if blockId == 801 or blockId == 974 or blockId == 979 or blockId == 1180 or blockId == 1181 then
      StorageBoxFrameUpdateBg(blockId == 1180 or blockId == 1181)
      rightTitle:SetText(GetS(3004))
    elseif blockId == 998 then
      rightTitle:SetText(GetS(742))
      getglobal("StorageBoxFrameDesc"):SetText(GetS(744))
    elseif blockId == 999 then
      rightTitle:SetText(GetS(743))
      getglobal("StorageBoxFrameDesc"):SetText(GetS(745))
    elseif blockId == 1035 then
      rightTitle:SetText(GetS(1241))
      getglobal("StorageBoxFrameDesc"):SetText(GetS(1242))
    elseif OpenContainer:needSetPassword() then
      rightTitle:SetText(GetS(3004))
      getglobal("StorageBoxFrameEncryptBtn"):Show()
    end
    getglobal("StorageBoxFrameTidyBtn"):Show()
    gridNum = ClientBackpack:getGridCount(STORAGE_START_INDEX)
    if CurWorld and CurWorld:getOWID() == NewbieWorldId2 then
      local num = ClientBackpack:getGridNum(3000)
      local name = ClientBackpack:getGridItemName(3000)
      if num == 1 and name == "\233\187\132\233\147\156\230\150\167" then
        LuaGameEventTb.event("RookieGuide", {
          param = {msgStr = "guide1"}
        })
      elseif num == 1 and name == "\232\131\189\233\135\143\229\137\145" then
        num = ClientBackpack:getGridNum(3001)
        name = ClientBackpack:getGridItemName(3001)
        if num == 1 and name == "\232\147\157\233\146\187\232\131\184\231\148\178" then
          LuaGameEventTb.event("RookieGuide", {
            param = {msgStr = "guide2"}
          })
        end
      end
    end
  elseif string.find(containerName, "funnel") then
    title:SetPoint("left", "StorageBoxFrameHead", "left", 33, 0)
    title:SetText(GetS(3188))
    rightTitle:SetText(GetS(3188))
    getglobal("StorageBoxFrameTidyBtn"):Hide()
    gridNum = ClientBackpack:getGridCount(FUNNEL_START_INDEX)
    gridNum = FUNNEL_GRID_MAX
  elseif string.find(containerName, "emitter") then
    title:SetPoint("left", "StorageBoxFrameHead", "left", 33, 0)
    title:SetText(GetS(3189))
    if bUpdateEmitterStorageBoxRightTitle == true then
      rightTitle:SetText(GetS(1349))
    else
      rightTitle:SetText(GetS(3189))
    end
    getglobal("StorageBoxFrameTidyBtn"):Hide()
    gridNum = ClientBackpack:getGridCount(EMITTER_START_INDEX)
    gridNum = EMITTER_GRID_MAX
  elseif string.find(containerName, "sensor") then
    title:SetText(GetS(1067))
    rightTitle:SetText(GetS(1067))
    title:SetPoint("left", "StorageBoxFrameHead", "left", 33, 0)
    getglobal("StorageBoxFrameTidyBtn"):Hide()
    gridNum = ClientBackpack:getGridCount(SENSOR_START_INDEX)
    gridNum = SENSOR_GRID_MAX
  elseif string.find(containerName, "rediointerpreter") then
    title:SetText(GetS(1067))
    rightTitle:SetText(GetS(1067))
    title:SetPoint("left", "StorageBoxFrameHead", "left", 33, 0)
    getglobal("StorageBoxFrameTidyBtn"):Hide()
    gridNum = ClientBackpack:getGridCount(INTERPRETER_START_INDEX)
    gridNum = INTERPRETER_GRID_MAX
  elseif string.find(containerName, "collider") then
    title:SetText(GetS(6586))
    rightTitle:SetText(GetS(6586))
    title:SetPoint("left", "StorageBoxFrameHead", "left", 33, 0)
    getglobal("StorageBoxFrameTidyBtn"):Hide()
    gridNum = ClientBackpack:getGridCount(COLLIDER_START_INDEX)
    gridNum = COLLIDER_GRID_MAX
  end
  if 30 < gridNum then
    local rows = math.ceil(gridNum / 6)
    StorageRightBoxPlane:SetSize(503, rows * 83)
  else
    StorageRightBoxPlane:SetSize(503, 414)
  end
  for i = 1, STORAGEBOX_GRID_MAX do
    local itembtn = getglobal("StorageRightBoxStorageItem" .. i)
    if gridNum >= i then
      itembtn:Show()
    else
      itembtn:Hide()
    end
  end
  UpdateLeftBoxAllItem()
  UpdateRightBoxAllStorageItem()
  if 0 <= ShortCut_SelectedIndex then
    local selbox = getglobal("ToolShortcut" .. ShortCut_SelectedIndex + 1 .. "Check")
    selbox:Hide()
  end
  if CurWorld:getOWID() == NewbieWorldId then
    local taskId = AccountManager:getCurNoviceGuideTask()
    if taskId == 18 then
      HideGuideFingerFrame()
    end
  end
  if not getglobal("StorageBoxFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  if isEducationalVersion then
    getglobal("StorageBoxFrameStashBtn"):Hide()
  end
end

function StorageBoxFrame_OnHide()
  getglobal("StorageBoxFrame"):SetClientString("")
  CurAttachedStorage = nil
  getglobal("StorageRightBox"):resetOffsetPos()
  getglobal("StorageLeftBox"):resetOffsetPos()
  if not getglobal("StorageBoxFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  if getglobal("SensorDistanceFrame"):IsShown() then
    getglobal("SensorDistanceFrame"):Hide()
  end
  CurMainPlayer:closeContainer()
  HideShortCutAllItemBoxTexture()
  if ShortCut_SelectedIndex >= 0 then
    local selbox = getglobal("ToolShortcut" .. ShortCut_SelectedIndex + 1 .. "Check")
    selbox:Show()
  end
  if getglobal("MItemTipsFrame"):IsShown() then
    getglobal("MItemTipsFrame"):Hide()
    SetStorageBoxTexture(nil)
  end
  if CurWorld:getOWID() == NewbieWorldId then
    local taskId = AccountManager:getCurNoviceGuideTask()
    if taskId == 18 then
      ShowCurNoviceGuideTask()
    end
  end
  getglobal("MoveProgressBarFrame"):Hide()
end

bUpdateEmitterStorageBoxRightTitle = false

function updateStorageBoxFrameRightTitle(bflag)
  local rightTitle = getglobal("StorageBoxFrameRightTitle")
  if rightTitle ~= nil then
    if tonumber(bflag) == 1 then
      bUpdateEmitterStorageBoxRightTitle = true
    else
      bUpdateEmitterStorageBoxRightTitle = false
    end
  end
end

function StorageBoxFrameCloseBtn_OnClick()
  getglobal("StorageBoxFrame"):Hide()
  getglobal("StorageBoxFrameEncryptBtn"):Hide()
  if getglobal("EncryptFrame"):IsShown() then
    EncryptFrameCloseBtn_OnClick()
  end
end

function StorageBoxFrameStashBtn_OnClick()
  StorageBoxFrameCloseBtn_OnClick()
  if isAbroadEvn() then
    local shoptabDta = GetInst("ShopDataManager"):getTabData()
    ShopJumpTabView(shoptabDta.warehouse)
  else
    ShopJumpTabView(8)
  end
end

function StorageBoxFrameTidyBtn_OnClick()
  CurMainPlayer:sortStorageBox()
  UpdateRightBoxAllStorageItem()
end

function StorageBoxFrameEncryptBtn_OnClick()
  getglobal("EncryptFrame"):Show()
end

function SetMoveStorageItemIndex(grid_index)
  MoveStorageItemIndex = grid_index
end

function StorageLeftBoxPlace(grid_index)
  local itemId = ClientBackpack:getGridItem(grid_index)
  if 0 < itemId then
    CurMainPlayer:storeItem(grid_index, 1)
    SetStorageBoxTexture(nil)
  end
end

function StorageRightBoxPlace(grid_index)
  local itemId = ClientBackpack:getGridItem(grid_index)
  if 0 < itemId then
    BackPackAddItem(grid_index, 1, 2)
    SetStorageBoxTexture(nil)
  end
end

function SetStorageBoxTexture(btnName)
  if GetClientInfo():isMobile() then
    for i = 1, BACK_PACK_GRID_MAX do
      if i <= 30 then
        local texture = getglobal("StorageLeftBoxItem" .. i .. "BoxTexture")
        texture:Hide()
      end
    end
    for i = 1, STORAGEBOX_GRID_MAX do
      local texture = getglobal("StorageRightBoxStorageItem" .. i .. "BoxTexture")
      texture:Hide()
    end
    if btnName ~= nil then
      local texture = getglobal(btnName .. "BoxTexture")
      texture:Show()
    end
  end
end

function MoveProgressBarFrame_OnHide()
  if MoveStorageItemIndex < 0 then
    return
  end
  if not ClientCurGame:isInGame() then
    return
  end
  local num = math.floor(ClientBackpack:getGridNum(MoveStorageItemIndex) * getglobal("MoveProgressBar"):GetValue())
  local durable = ClientBackpack:getGridDuration(MoveStorageItemIndex)
  if FF_GetFurnaceBtnClickSign() then
    if getFurnaceGridIndex() == -1 then
      GetInst("UIManager"):GetCtrl("Furnace"):FurnaceItemOnclick(MoveStorageItemIndex, num)
    elseif getFurnaceGridIndex() == 9001 then
      GetInst("UIManager"):GetCtrl("Furnace"):PutGridBeforeClearSameGrid(MoveStorageItemIndex, FURNACE_START_INDEX, num)
    elseif getFurnaceGridIndex() == 9002 then
      GetInst("UIManager"):GetCtrl("Furnace"):PutGridBeforeClearSameGrid(MoveStorageItemIndex, FURNACE_START_INDEX + 1, num)
    end
    setFurnaceGridIndex(-1)
    FF_SetFurnaceBtnClickSign(false)
  end
  if not ClientBackpack:isHomeLandGameMakerMode() and (MoveStorageItemIndex >= BACKPACK_START_INDEX and MoveStorageItemIndex < SHORTCUT_START_INDEX + 1000 or MoveStorageItemIndex >= SHORTCUT_START_INDEX_EDIT and MoveStorageItemIndex < SHORTCUT_START_INDEX_EDIT + 1000) then
    if BF_GetDrawingBtnClickSign() then
      BF_PutinGridMobile(MoveStorageItemIndex, num)
      BF_SetDrawingBtnClickSign(false)
    else
      if CurWorld:isGodMode() then
        num = math.floor(ClientBackpack:getGridMaxStack(MoveStorageItemIndex) * getglobal("MoveProgressBar"):GetValue())
      end
      if 0 < num then
        CurMainPlayer:storeItem(MoveStorageItemIndex, num)
      end
    end
  elseif ClientBackpack:isHomeLandGameMakerMode() and (MoveStorageItemIndex >= BACKPACK_START_INDEX and MoveStorageItemIndex < SHORTCUT_START_INDEX or MoveStorageItemIndex >= SHORTCUTEX_START_INDEX and MoveStorageItemIndex < SHORTCUTEX_START_INDEX + 1000) then
    if BF_GetDrawingBtnClickSign() then
      BF_PutinGridMobile(MoveStorageItemIndex, num)
      BF_SetDrawingBtnClickSign(false)
    else
      if CurWorld:isGodMode() then
        num = math.floor(ClientBackpack:getGridMaxStack(MoveStorageItemIndex) * getglobal("MoveProgressBar"):GetValue())
      end
      if 0 < num then
        CurMainPlayer:storeItem(MoveStorageItemIndex, num)
      end
    end
  elseif 0 < num and (MoveStorageItemIndex >= STORAGE_START_INDEX and MoveStorageItemIndex < STORAGE_START_INDEX + 1000 or MoveStorageItemIndex >= FUNNEL_START_INDEX and MoveStorageItemIndex < FUNNEL_START_INDEX + 1000 or MoveStorageItemIndex >= EMITTER_START_INDEX and MoveStorageItemIndex < EMITTER_START_INDEX + 1000 or MoveStorageItemIndex >= SENSOR_START_INDEX and MoveStorageItemIndex < SENSOR_START_INDEX + 1000 or MoveStorageItemIndex >= COLLIDER_START_INDEX and MoveStorageItemIndex < COLLIDER_START_INDEX + 1000) then
    if WorldMgr and WorldMgr:isGodMode() and MoveStorageItemIndex >= STORAGE_START_INDEX and MoveStorageItemIndex < CRAFT_START_INDEX then
      local toindex = -1
      local start = ClientBackpack and ClientBackpack:getShortcutStartIndex() or SHORTCUT_START_INDEX
      for i = start, start + 7 do
        local num = ClientBackpack:getGridNum(i)
        if num <= 0 then
          toindex = i
          break
        end
      end
      if toindex <= -1 then
        for i = 1, 30 do
          local num = ClientBackpack:getGridNum(BACKPACK_START_INDEX + i - 1)
          if num <= 0 then
            toindex = BACKPACK_START_INDEX + i - 1
            break
          end
        end
      end
      if -1 < toindex then
        CurMainPlayer:moveItem(MoveStorageItemIndex, toindex, num)
      else
        ShowGameTips(GetS(2119))
      end
    else
      BackPackAddItem(MoveStorageItemIndex, num, 2)
    end
  end
  MoveStorageItemIndex = -1
  getglobal("MoveProgressBarFrameDesc"):SetText("")
  if getglobal("MItemTipsFrame"):IsShown() then
    getglobal("MItemTipsFrame"):Hide()
    SetStorageBoxTexture(nil)
    SetToolShortcutTexture(nil)
  end
end

local ismove = true
local PasswordBoxState = 0
local EncryptPassword = {
  99,
  99,
  99,
  99
}
local ComparedPassword = {
  99,
  99,
  99,
  99
}
local EnterPassword = {
  99,
  99,
  99,
  99
}
local UesrPassword = {
  99,
  99,
  99,
  99
}

function EncryptFrame_Load()
  for i = 1, 4 do
    for j = 0, 9 do
      local item = getglobal("EncryptNumber" .. i .. "Item" .. j)
      local number = getglobal("EncryptNumber" .. i .. "Item" .. j .. "N")
      number:SetTexUV("font_pd_" .. j .. ".png")
      item:SetPoint("topleft", "EncryptNumber" .. i .. "Plane", "topleft", 23, j * 67 + 12)
      item:SetSize(54, 54)
    end
  end
  ClearNumberBkg()
end

function EncryptFrameCloseBtn_OnClick()
  ClearNumberBkg()
  ClearPassword()
  if PasswordBoxState == 1 then
    PasswordBoxState = 0
  elseif PasswordBoxState == 2 then
    PasswordBoxState = 2
  else
    PasswordBoxState = 0
  end
  getglobal("EncryptFrame"):Hide()
end

function NumberOfDigits(number)
  if number == -1 then
    return number
  end
  local n = string.len(number)
  local password
  if n == 1 then
    password = "1" .. "000" .. number
  elseif n == 2 then
    password = "1" .. "00" .. number
  elseif n == 3 then
    password = "1" .. "0" .. number
  elseif n == 4 then
    password = "1" .. number
  end
  return password
end

function AirlinerOpenPasswordBox(state)
  if state == 0 then
    ShowGameTips(GetS(1048), 3)
    return
  elseif state == 1 then
    PasswordBoxState = 2
    getglobal("EncryptFrame"):Show()
  elseif state == 2 then
    ShowGameTips(GetS(1049), 3)
  end
end

function EncryptFrame_OnShow()
  getglobal("EncryptFrameTitle"):SetText(GetS(1044))
  if PasswordBoxState == 2 then
    getglobal("EncryptFrameTitle"):SetText(GetS(1046))
    if not getglobal("EncryptFrame"):IsReshow() then
      ClientCurGame:setOperateUI(true)
    end
    return
  end
  local value = NumberOfDigits(OpenContainer:getPassword())
  if tonumber(value) == -1 then
    ClearNumberBkg()
    for i = 1, 4 do
      getglobal("EncryptNumber" .. i):setCurOffsetY(0)
    end
  elseif tonumber(value) >= 10000 then
    local password = StringSplit(OpenContainer:getPassword(), "")
    local _, _, a, one, two, three, four = string.find(value, "(%d)(%d)(%d)(%d)(%d)")
    local password = {
      tonumber(one),
      tonumber(two),
      tonumber(three),
      tonumber(four)
    }
    if next(password) ~= nil then
      for i = 1, 4 do
        UesrPassword[i] = password[i]
      end
    end
    MoveNumBerBTN()
  end
end

function EncryptFrame_OnHide()
  if PasswordBoxState == 2 and not getglobal("EncryptFrame"):IsRehide() and ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
end

function EncryptLabelBtn_OnClick()
  local digit = tonumber(string.sub(this:GetName(), -6, -6))
  local number = tonumber(string.sub(this:GetName(), -1, -1))
  print(getglobal("EncryptNumber1"):getCurOffsetY())
  for i = 0, 9 do
    getglobal("EncryptNumber" .. digit .. "Item" .. i .. "D"):Hide()
    if i == number then
      getglobal("EncryptNumber" .. digit .. "Item" .. i .. "D"):Show()
    end
  end
  if PasswordBoxState == 0 then
    ComparedPassword[digit] = number
  elseif PasswordBoxState == 1 then
    EncryptPassword[digit] = number
  elseif PasswordBoxState == 2 then
    EnterPassword[digit] = number
  end
end

function EncryptFrameConfirmtBtn_OnClick()
  if PasswordBoxState == 0 then
    for k, v in ipairs(ComparedPassword) do
      if v == 99 then
        ShowGameTips(GetS(1128), 3)
        return
      end
    end
    for i = 1, 4 do
      getglobal("EncryptNumber" .. i):setCurOffsetY(0)
    end
    getglobal("EncryptFrameTitle"):SetText(GetS(1045))
    PasswordBoxState = 1
    ClearNumberBkg()
    return
  elseif PasswordBoxState == 1 then
    for k, v in ipairs(EncryptPassword) do
      if v == 99 then
        ShowGameTips(GetS(1128), 3)
        return
      end
    end
    for i = 1, 4 do
      if EncryptPassword[i] ~= ComparedPassword[i] then
        ShowGameTips(GetS(1126), 3)
        return
      end
    end
    for i = 1, 4 do
      getglobal("EncryptNumber" .. i):setCurOffsetY(0)
    end
    OpenContainer:setPassword(table.concat(EncryptPassword))
    for i = 1, 4 do
      EncryptPassword[i] = 99
    end
    PasswordBoxState = 0
    ClearNumberBkg()
    getglobal("EncryptFrame"):Hide()
    return
  elseif PasswordBoxState == 2 then
    for k, v in ipairs(EnterPassword) do
      if v == 99 then
        ShowGameTips(GetS(1128), 3)
        return
      end
    end
    for i = 1, 4 do
      getglobal("EncryptNumber" .. i):setCurOffsetY(0)
    end
    OpenContainer:setPassword(table.concat(EnterPassword))
    ClearNumberBkg()
    PasswordBoxState = 0
    getglobal("EncryptFrame"):Hide()
    if not getglobal("EncryptFrame"):IsRehide() then
      ClientCurGame:setOperateUI(false)
    end
    return
  end
  ConfirmPassword()
end

function MoveNumBerBTN()
  for k, v in ipairs(UesrPassword) do
    local move = getglobal("EncryptNumber" .. k .. "Item" .. v .. "D"):Show()
    getglobal("EncryptNumber" .. k):setCurOffsetY(-(68 * v - 68))
    ComparedPassword[k] = UesrPassword[k]
  end
end

function ClearPassword()
  for i = 1, 4 do
    EncryptPassword[i] = 99
    ComparedPassword[i] = 99
    EnterPassword[i] = 99
  end
end

function ClearNumberBkg()
  for i = 1, 4 do
    for j = 0, 9 do
      getglobal("EncryptNumber" .. i .. "Item" .. j .. "D"):Hide()
    end
  end
end

function ConfirmPassword()
end

function EncryptFrameZeroBtn_OnClick()
  for i = 1, 4 do
    getglobal("EncryptNumber" .. i):setCurOffsetY(0)
  end
  ClearNumberBkg()
  if PasswordBoxState == 1 then
    for i = 1, 4 do
      EncryptPassword[i] = 99
      EnterPassword[i] = 99
    end
    return
  end
  ClearPassword()
end

function EncryptFrame_OnEvent()
end

function EncryptFrame_OnUpdate()
end

function getSensorDistanceDefaultValue()
  return 8
end

function BuildSensorDistanceFrame(isShow)
  local rightBkg = getglobal("StorageBoxFrameRightBkg")
  local StorageRightBoxPlane = getglobal("StorageRightBoxPlane")
  local StorageRightBox = getglobal("StorageRightBox")
  if isShow then
    rightBkg:SetSize(512, 177)
    StorageRightBoxPlane:SetSize(503, 157)
    StorageRightBox:SetSize(503, 157)
    StorageRightBoxPlane:SetPoint("topleft", "StorageRightBox", "topleft", 0, 0)
  else
    rightBkg:SetSize(527, 434)
    StorageRightBox:SetSize(503, 414)
  end
end

function SensorDistanceFrame_OnShow()
  BuildSensorDistanceFrame(true)
  getglobal("SensorDistanceFrameBar"):SetMinValue(1)
  getglobal("SensorDistanceFrameBar"):SetMaxValue(32)
  getglobal("SensorDistanceFrameBar"):SetValueStep(1)
  getglobal("StorageBoxFrameRightTitle"):SetText(GetS(12315))
  getglobal("SensorDistanceFrameTitle"):SetText(GetS(12316))
  if OpenContainer and OpenContainer.getSensorValue then
    local curvalue = OpenContainer:getSensorValue()
    getglobal("SensorDistanceFrameBar"):SetValue(curvalue)
    getglobal("SensorDistanceFrameVal"):SetText(curvalue)
  end
end

function SensorDistanceFrame_OnHide()
  BuildSensorDistanceFrame(false)
  local curvalue = getglobal("SensorDistanceFrameBar"):GetValue()
  if OpenContainer and OpenContainer.setSensorValue then
    OpenContainer:setSensorValue(curvalue)
  end
end

function SensorDistanceFrame_SingleSliderTemplateBarOnValueChanged()
  local barview = getglobal("SensorDistanceFrameBar")
  local value = barview:GetValue()
  local ratio = (value - barview:GetMinValue()) / (barview:GetMaxValue() - barview:GetMinValue())
  if 1 < ratio then
    ratio = 1
  end
  if ratio < 0 then
    ratio = 0
  end
  local width = math.floor(262 * ratio)
  local valPro = getglobal("SensorDistanceFrameBarPro")
  local valFont = getglobal("SensorDistanceFrameVal")
  if valPro ~= nil then
    valPro:ChangeTexUVWidth(width)
    valPro:SetWidth(width)
  end
  if valFont ~= nil then
    valFont:SetText(string.format("%d", value))
  end
end

function SensorDistanceFrame_SingleSliderTemplateBtnOnClick(leftOrRight)
  local bar = getglobal("SensorDistanceFrameBar")
  local curvalue = bar:GetValue()
  local maxvalue = bar:GetMaxValue()
  local minvalue = bar:GetMinValue()
  local valueStep = bar:GetValueStep()
  if leftOrRight == 0 then
    curvalue = curvalue - valueStep
  else
    curvalue = curvalue + valueStep
  end
  if maxvalue < curvalue or minvalue > curvalue then
    return
  end
  bar:SetValue(curvalue)
  getglobal("SensorDistanceFrameVal"):SetText(curvalue)
end
