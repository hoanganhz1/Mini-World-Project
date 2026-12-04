local CurSelectTypeIdx = 1
local VEHICLE_GRID_MAX = 30
local isLock = false
local t_labelInfo = {
  {
    btn = "VehicleEditFrameBuildBtn",
    page = "VehicleEditFrameBuild",
    desc = GetS(12003)
  },
  {
    btn = "VehicleEditFrameLoadBtn",
    page = "VehicleEditFrameLoad",
    desc = GetS(12004)
  }
}

function VehicleEditFrame_OnLoad(...)
  VehicleEditFrame_AddGame()
  for i = 1, 5 do
    for j = 1, 6 do
      local itembtn = getglobal("VehicleEditFrameLoadTopBoxItem" .. (i - 1) * 6 + j)
      itembtn:SetPoint("topleft", "VehicleEditFrameLoadTopBoxPlane", "topleft", (j - 1) * 85, (i - 1) * 83)
    end
  end
  getglobal("VehicleEditFrameTitleFrameName"):SetText(GetS(12001))
end

function VehicleEditFrame_AddGame()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    VehicleEditFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.BackPackChangeEdit, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChangeEdit, context)
    arg1 = GameEventType.BackPackChangeEdit
    VehicleEditFrame_OnEvent()
  end)
end

function VehicleEditFrame_OnEvent(...)
  if arg1 == "GE_BACKPACK_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local grid_index = ge.body.backpack.grid_index
    Log("VehicleFrame_OnEvent: grid_index = " .. grid_index)
    if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1008 then
      Vehicle_UpdateBackPackModels()
    elseif grid_index >= VEHICLE_START_INDEX and grid_index < VEHICLE_START_INDEX + 1 then
      Vehicle_UpdateChooseModel(grid_index)
    end
  elseif arg1 == "GE_BACKPACK_CHANGE_EDIT" then
    local ge = GameEventQue:getCurEvent()
    local grid_index = ge.body.backpack.grid_index
    Log("VehicleFrame_OnEvent: grid_index = " .. grid_index)
    Vehicle_UpdateBackPackModels()
  end
end

function VehicleEditFrame_OnShow(...)
  HideAllFrame("VehicleEditFrame", true)
  if not getglobal("VehicleEditFrame"):IsReshow() then
    UpdateVehicleEditTypePageState(1)
    UpdateVehicleAttrib()
    ClientCurGame:setOperateUI(true)
  end
  UpdateVehicleEditTypePageState(CurSelectTypeIdx)
  getglobal(t_labelInfo[CurSelectTypeIdx].btn):Checked()
  if isAbroadEvn() and IsOpenWikiBtnShow(WikiConfigEnum.VehicleEditFrame) then
    getglobal("VehicleEditFrameOpenWikiBtn"):Show()
  end
end

function VehicleEditFrame_OnHide(...)
  ShowMainFrame()
  if not getglobal("VehicleEditFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function VehicleEditFrameHelpBtn_OnClick(...)
  getglobal("VehicleEditHelpFrame"):Show()
  getglobal("VehicleEditHelpFrameBoxContent"):SetText(GetS(12002), 140, 103, 84)
end

function VehicleEditFrameCloseBtn_OnClick(...)
  getglobal("VehicleEditFrame"):Hide()
end

function VehicleEditFrameTypeBtn_OnClick(...)
  local index = this:GetClientID()
  UpdateVehicleEditTypePageState(index)
  UpdateVehicleAttrib()
end

function UpdateVehicleEditTypePageState(index)
  CurCustomType = index
  if index <= #t_labelInfo then
    CurSelectTypeIdx = index
    getglobal("VehicleEditFrameConfirmBtnTitle"):SetText(t_labelInfo[index].desc)
  end
  for i = 1, #t_labelInfo do
    local btnName = t_labelInfo[i].btn
    local btn = getglobal(btnName)
    local page = getglobal(t_labelInfo[i].page)
    local nameFont = getglobal(btnName .. "Name")
    btn:SetChecked(false)
    if i == index then
      nameFont:SetTextColor(255, 135, 28)
      nameFont:SetPoint("center", btnName .. "CheckedBG", "center", 0, 5)
      nameFont:SetFontSize(28)
      page:Show()
    else
      nameFont:SetTextColor(142, 135, 119)
      nameFont:SetPoint("center", btnName .. "Normal", "center", 0, 5)
      nameFont:SetFontType("BlackFont24")
      page:Hide()
    end
  end
end

function VehicleEditFrameAttrib_OnLoad(...)
end

function VehicleEditFrameAttrib_OnUpdate(...)
end

function UpdateVehicleAttrib(...)
  local hp = getglobal("VehicleEditFrameAttribhp")
  local elec = getglobal("VehicleEditFrameAttribelec")
  local weight = getglobal("VehicleEditFrameAttribweight")
  local block = getglobal("VehicleEditFrameAttribblock")
  if CurSelectTypeIdx == 1 then
    getglobal("VehicleEditFrameConfirmBtn"):Enable()
    getglobal("VehicleEditFrameConfirmBtnNormal"):SetGray(false)
    getglobal("VehicleEditFramewarn"):Hide()
  elseif CurSelectTypeIdx == 2 then
    local name = getglobal("VehicleEditFrameLoadBottomName")
    local grid = CurMainPlayer:getBackPack():index2Grid(VEHICLE_START_INDEX)
    name:SetText("")
    if grid then
      local data = JSON:decode(grid:getUserdataStr())
      if data and data.itemname and data.itemname ~= "" then
        name:SetText(data.itemname)
      end
    end
    Vehicle_UpdateBackPackModels()
    OpenContainer:preVehicleBlock()
  end
end

function ShowPreVehicleAttrib(attinfo)
  if not attinfo then
    return
  end
  local hp = getglobal("VehicleEditFrameAttribhp")
  local elec = getglobal("VehicleEditFrameAttribelec")
  local weight = getglobal("VehicleEditFrameAttribweight")
  local block = getglobal("VehicleEditFrameAttribblock")
  local attinfolist = split(attinfo, "|")
  if #attinfolist < 6 then
    return
  end
  print("enter here ShowPreVehicleAttrib " .. attinfo)
  hp:SetText(attinfolist[1])
  block:SetText(attinfolist[2])
  local weight_show = tostring(tonumber(attinfolist[3]) * _G.vehicle_config.mass_display_ratio)
  weight:SetText(weight_show .. GetS(12016))
  elec:SetText(attinfolist[5] .. "/" .. attinfolist[4])
  local isCanPort = tonumber(attinfolist[6]) == 0 and true or false
  print("isCanPort", isCanPort)
  if isCanPort then
    getglobal("VehicleEditFrameConfirmBtnNormal"):SetGray(false)
    getglobal("VehicleEditFrameConfirmBtn"):Enable()
    getglobal("VehicleEditFramewarn"):Hide()
  else
    getglobal("VehicleEditFrameConfirmBtnNormal"):SetGray(true)
    getglobal("VehicleEditFrameConfirmBtn"):Disable()
    getglobal("VehicleEditFramewarn"):Show()
  end
end

function VehicleEditFrameBuildDescEdit_OnFocusLost(...)
  local text = getglobal("VehicleEditFrameBuildDescEdit"):GetText()
  if text == "" then
    getglobal("VehicleEditFrameBuildDescDefaultTxt"):Show()
  else
    getglobal("VehicleEditFrameBuildDescDefaultTxt"):Hide()
  end
end

function VehicleEditFrameBuildDescEdit_OnFocusGained(...)
  getglobal("VehicleEditFrameBuildDescDefaultTxt"):Hide()
end

function Vehicle_UpdateBackPackModels(...)
  local t_vehicle = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local itemdef = ItemDefCsv:get(itemId)
    if itemdef and itemdef.Type == ITEM_TYPE_VEHICLE then
      table.insert(t_vehicle, grid_index)
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local itemdef = ItemDefCsv:get(itemId)
    if itemdef and itemdef.Type == ITEM_TYPE_VEHICLE then
      table.insert(t_vehicle, grid_index)
    end
  end
  print("kekeke t_vehicle:", t_vehicle)
  for i = 1, VEHICLE_GRID_MAX do
    local vehicleItem = getglobal("VehicleEditFrameLoadTopBoxItem" .. i)
    local vehicleItemIcon = getglobal("VehicleEditFrameLoadTopBoxItem" .. i .. "Icon")
    local vehicleItemNum = getglobal("VehicleEditFrameLoadTopBoxItem" .. i .. "Count")
    local vehicleItemDurbkg = getglobal("VehicleEditFrameLoadTopBoxItem" .. i .. "DurBkg")
    local vehicleItemDurbar = getglobal("VehicleEditFrameLoadTopBoxItem" .. i .. "Duration")
    if i <= #t_vehicle then
      vehicleItem:SetClientID(t_vehicle[i] + 1)
      UpdateGridContent(vehicleItemIcon, vehicleItemNum, vehicleItemDurbkg, vehicleItemDurbar, t_vehicle[i])
    else
      vehicleItem:SetClientID(0)
      vehicleItemIcon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
      vehicleItemNum:SetText("")
      vehicleItemDurbar:Hide()
      vehicleItemDurbkg:Hide()
    end
  end
end

function Vehicle_UpdateChooseModel(grid_index)
  print("vehicle update choose model:", grid_index)
  local resultItem = getglobal("VehicleEditFrameLoadBottomItem")
  local icon = getglobal(resultItem:GetName() .. "Icon")
  local num = getglobal(resultItem:GetName() .. "Count")
  local durbkg = getglobal(resultItem:GetName() .. "DurBkg")
  local durbar = getglobal(resultItem:GetName() .. "Duration")
  local lack = getglobal(resultItem:GetName() .. "Lack")
  if resultItem:GetClientID() - 1 == grid_index then
    UpdateGridContent(icon, num, durbkg, durbar, grid_index)
  end
end

function Vehicle_EnableMakeBtn(...)
end

function VehicleEditFrameMakeBtn_OnClick()
  if CurSelectTypeIdx == 1 then
    local worldType = 0
    if ClientCurGame:isInGame() then
      local desc = AccountManager:getCurWorldDesc()
      if desc then
        worldType = desc.worldtype
      end
    end
    if isLock == true then
      ShowGameTips(GetS(12027))
      statisticsInGameToStr(52002, worldType, "0")
      return
    end
    local name = getglobal("VehicleEditFrameBuildNameEdit"):GetText()
    if CheckFilterString(name) then
      statisticsInGameToStr(52002, worldType, "2")
      ShowGameTips(GetS(121), 3)
      return
    end
    if 0 >= string.len(name) then
      name = ""
    end
    local desc = getglobal("VehicleEditFrameBuildDescEdit"):GetText()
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
      getglobal("VehicleEditFrameBuildNameEdit"):Clear()
      getglobal("VehicleEditFrameBuildDescEdit"):Clear()
      getglobal("VehicleEditFrameBuildDescDefaultTxt"):Show()
      getglobal("VehicleEditFrame"):Hide()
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
    if isLock == true then
      ShowGameTips(GetS(12027))
      return
    end
    local itemId = ClientBackpack:getGridItem(VEHICLE_START_INDEX)
    if 0 < itemId and ItemDefCsv:get(itemId) then
      OpenContainer:buildVehicleBlock()
      getglobal("VehicleEditFrame"):Hide()
    else
      ShowGameTips(GetS(12024))
    end
  end
end

function VehicleEditFrameTopItemOnClick(grid_index)
  if OpenContainer:getVehicleBuildInfo() then
    ShowGameTips(GetS(12027))
    return
  end
  if isLock == true then
    ShowGameTips(GetS(12027))
    return
  end
  local grid = CurMainPlayer:getBackPack():index2Grid(grid_index)
  local data = JSON:decode(grid:getUserdataStr())
  if data then
    print("vehicle data:", data)
    if data.itemname and data.itemname ~= "" then
      getglobal("VehicleEditFrameLoadBottomName"):SetText(data.itemname)
    else
      local itemDef = ItemDefCsv:get(10112)
      getglobal("VehicleEditFrameLoadBottomName"):SetText(itemDef.Name)
    end
  else
    getglobal("VehicleEditFrameLoadBottomName"):SetText("")
  end
  CurMainPlayer:swapItem(grid_index, VEHICLE_START_INDEX)
  OpenContainer:preVehicleBlock()
end

function UpdateLoadItemName()
end

function VehicleEditFrameBottomItemOnClick(grid_index)
  if OpenContainer:getVehicleBuildInfo() then
    ShowGameTips(GetS(12027))
    return
  end
  if isLock == true then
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
    for i = 1, 8 do
      if ClientBackpack:getGridItem(999 + i) == 0 then
        CurMainPlayer:moveItem(grid_index, 999 + i, 1)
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
  getglobal("VehicleEditFrameAttribhp"):SetText("0")
  getglobal("VehicleEditFrameAttribelec"):SetText("0/0")
  getglobal("VehicleEditFrameAttribweight"):SetText("0" .. GetS(12016))
  getglobal("VehicleEditFrameAttribblock"):SetText("0")
  getglobal("VehicleEditFrameLoadBottomName"):SetText("")
  OpenContainer:preVehicleBlock()
end

function VehicleTipsFrameOpenBtn_OnClick(...)
  VehicleTips = getglobal("VehicleTipsFrameInfo")
  if VehicleTips:IsShown() then
    VehicleTips:Hide()
  else
    VehicleTips:Show()
  end
end

function VehicleShowCentroid_OnMouseDown(...)
  local name = this:GetName()
  local point = getglobal(name .. "Point")
  local bkg = getglobal(name .. "Bkg")
  if getglobal(name .. "Name"):GetText() == GetS(21742) then
    getglobal(name .. "Name"):SetText(GetS(21743))
    point:SetPoint("left", name, "left", 0, 0)
    VehicleMgr:VehicleCentroidDisplay(false)
  else
    getglobal(name .. "Name"):SetText(GetS(21742))
    point:SetPoint("right", name, "right", 0, 0)
    VehicleMgr:VehicleCentroidDisplay(true)
  end
end

function VehicleTipsFrame_OnLoad(...)
  this:setUpdateTime(1.5)
  VehicleTipsFrame_AddGameEvent()
end

function VehicleTipsFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.PhysicsInoutNotify, function(context)
    NewEventBridgeOldEvent(GameEventType.PhysicsInoutNotify, context)
    arg1 = GameEventType.PhysicsInoutNotify
    VehicleTipsFrame_OnEvent()
  end)
end

function VehicleTipsFrame_OnEvent(...)
  if arg1 == "GE_PHYSICS_INOUT_NOTIFY" then
    local ge = GameEventQue:getCurEvent()
    if ge.body.gameevent.result == 1 then
      getglobal("VehicleTipsFrame"):Show()
      getglobal("VehicleTipsFrameInfo"):Show()
    elseif ge.body.gameevent.result == 0 then
      getglobal("VehicleTipsFrame"):Hide()
    end
  end
end

local bCalConnect = true

function VehicleTipsFrame_OnShow()
  bCalConnect = true
end

function ShowWorkshopVehicleInfo(attribinfo)
  local attinfolist = split(attribinfo, "|")
  vBlock = attinfolist[1]
  vMass = tostring(tonumber(attinfolist[2]) * _G.vehicle_config.mass_display_ratio)
  vPowerAdd = attinfolist[3]
  vPowerUse = attinfolist[4]
  vLife = attinfolist[5]
  bCentroidShow = tonumber(attinfolist[6])
  if bCentroidShow == 1 then
    getglobal("VehicleTipsFrameInfoBtnPoint"):SetPoint("right", "VehicleTipsFrameInfoBtn", "right", 0, 0)
    getglobal("VehicleTipsFrameInfoBtnName"):SetText(GetS(21742))
  else
    getglobal("VehicleTipsFrameInfoBtnPoint"):SetPoint("left", "VehicleTipsFrameInfoBtn", "left", 0, 0)
    getglobal("VehicleTipsFrameInfoBtnName"):SetText(GetS(21743))
  end
  getglobal("VehicleTipsFrameInfohp"):SetText(vLife)
  getglobal("VehicleTipsFrameInfoelec"):SetText(vPowerUse .. "/" .. vPowerAdd)
  getglobal("VehicleTipsFrameInfoweight"):SetText(vMass .. GetS(12016))
  getglobal("VehicleTipsFrameInfoblock"):SetText(vBlock)
  local hp = getglobal("VehicleEditFrameAttribhp")
  local elec = getglobal("VehicleEditFrameAttribelec")
  local weight = getglobal("VehicleEditFrameAttribweight")
  local block = getglobal("VehicleEditFrameAttribblock")
  if CurSelectTypeIdx == 1 then
    hp:SetText(vLife)
    elec:SetText(vPowerUse .. "/" .. vPowerAdd)
    weight:SetText(vMass .. GetS(12016))
    block:SetText(vBlock)
  end
end

function VehicleTipsFrame_OnUpdate(...)
end

function HideVehicleTips(...)
  getglobal("VehicleTipsFrame"):Hide()
end

function OpenVehicleContainerWithItemInfo(vehiclename, vehicledesc, isstart)
  print("OpenVehicleContainerWithItemInfo", vehiclename, vehicledesc, isstart)
  if IsRoomOwner() and OpenContainer then
    OpenContainer:getMachineAttribute(1, true)
  end
  UIFrameMgr:frameShow(getglobal("VehicleEditFrame"))
  if vehiclename ~= "" then
    getglobal("VehicleEditFrameBuildDescDefaultTxt"):Hide()
    getglobal("VehicleEditFrameBuildNameEdit"):SetText(vehiclename)
  end
  if vehicledesc ~= "" then
    getglobal("VehicleEditFrameBuildDescEdit"):SetText(vehicledesc)
  end
  isLock = isstart
end

function VehicleEditHelpFrame_OnLoad(...)
  getglobal("VehicleEditHelpFrameBoxPlane"):SetHeight(830)
  getglobal("VehicleEditHelpFrameBox"):setTipsTex("VehicleEditHelpFrameBoxTipsTex")
end

function VehicleGameTips(stringid, params)
  local tipsstring
  if params then
    tipsstring = GetS(stringid, params)
  else
    tipsstring = GetS(stringid)
  end
  ShowGameTips(tipsstring, 3)
end

function SendVehicleStatisticData(id, data1, data2)
  local worldtype = 0
  if ClientCurGame:isInGame() then
    local desc = AccountManager:getCurWorldDesc()
    if desc then
      worldtype = desc.worldtype
    end
  end
  local hasRevolute = "0"
  local hasPrismatic = "0"
  local hasSwitch = "0"
  local hasActioner = "0"
  local hasThruster = "0"
  local hasEmitter = "0"
  local hasSensordistance = "0"
  local hasSensorvalue = "0"
  local hasJointArmPrismatic = "0"
  local hasWing = "0"
  local hasTailPlane = "0"
  local hasSpaceThruster = "0"
  local hasRadioReceiver = "0"
  local hasIronSpring = "0"
  local hasCatapult = "0"
  local hasLuker = "0"
  local hasPressureWood = "0"
  local hasFunnel = "0"
  local hasWoodDoor = "0"
  local hasGoal = "0"
  local hasTransfer = "0"
  local hasTransferScore = "0"
  local hasSuspension = "0"
  local hasWoodButton = "0"
  local hasHinge = "0"
  local hasClaw = "0"
  if 0 < LuaInterface:band(data2, 2) then
    hasRevolute = "1"
  end
  if 0 < LuaInterface:band(data2, 4) then
    hasPrismatic = "1"
  end
  if 0 < LuaInterface:band(data2, 8) then
    hasSwitch = "1"
  end
  if 0 < LuaInterface:band(data2, 16) then
    hasActioner = "1"
  end
  if 0 < LuaInterface:band(data2, 32) then
    hasThruster = "1"
  end
  if 0 < LuaInterface:band(data2, 64) then
    hasEmitter = "1"
  end
  if 0 < LuaInterface:band(data2, 128) then
    hasSensordistance = "1"
  end
  if 0 < LuaInterface:band(data2, 256) then
    hasSensorvalue = "1"
  end
  if 0 < LuaInterface:band(data2, 512) then
    hasJointArmPrismatic = "1"
  end
  if 0 < LuaInterface:band(data2, 1024) then
    hasWing = "1"
  end
  if 0 < LuaInterface:band(data2, 2048) then
    hasTailPlane = "1"
  end
  if 0 < LuaInterface:band(data2, 4096) then
    hasSpaceThruster = "1"
  end
  if 0 < LuaInterface:band(data2, 8192) then
    hasRadioReceiver = "1"
  end
  if 0 < LuaInterface:band(data2, 16384) then
    hasIronSpring = "1"
  end
  if 0 < LuaInterface:band(data2, 32768) then
    hasCatapult = "1"
  end
  if 0 < LuaInterface:band(data2, 65536) then
    hasLuker = "1"
  end
  if 0 < LuaInterface:band(data2, 131072) then
    hasPressureWood = "1"
  end
  if 0 < LuaInterface:band(data2, 262144) then
    hasFunnel = "1"
  end
  if 0 < LuaInterface:band(data2, 524288) then
    hasWoodDoor = "1"
  end
  if 0 < LuaInterface:band(data2, 1048576) then
    hasGoal = "1"
  end
  if 0 < LuaInterface:band(data2, 2097152) then
    hasTransfer = "1"
  end
  if 0 < LuaInterface:band(data2, 4194304) then
    hasTransferScore = "1"
  end
  if 0 < LuaInterface:band(data2, 8388608) then
    hasSuspension = "1"
  end
  if 0 < LuaInterface:band(data2, 16777216) then
    hasWoodButton = "1"
  end
  if 0 < LuaInterface:band(data2, 33554432) then
    hasHinge = "1"
  end
  if 0 < LuaInterface:band(data2, 67108864) then
    hasClaw = "1"
  end
  if 0 <= worldtype then
    print("wwworldtype", worldtype)
    local activeDays = 0
    if AccountManager.get_active_days then
      activeDays = AccountManager:get_active_days()
      if 15 <= activeDays then
        activeDays = 3
      elseif 8 <= activeDays then
        activeDays = 2
      elseif 2 <= activeDays then
        activeDays = 1
      else
        activeDays = 0
      end
    end
    local gameType = 0 < AccountManager:getMultiPlayer() and "multi" or "single"
    local ownMap = 0
    local worldDesc = AccountManager:getCurWorldDesc()
    if (AccountManager:getMultiPlayer() == 0 or IsRoomOwner()) and worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
      ownMap = 1
    end
  end
end

function VehicleEditFrameOpenWikiBtn_OnClick()
  OpenWiki(WikiConfigEnum.VehicleEditFrame)
end
