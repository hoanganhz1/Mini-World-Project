g_IsShowVideMessageBox = false

function PackingCMAccelKeyHandle(key)
  if GetInst("MiniUIManager"):GetCtrl("PackingCM") then
    GetInst("MiniUIManager"):GetCtrl("PackingCM"):AccelKeyHandle(key)
  end
end

function PackingConfirmStartPosTips(mode)
  if mode == PACKING_CM_MODE_BLOCK then
    ShowGameHUD(GetS(16003))
  elseif mode == PACKING_CM_MODE_CM then
    ShowGameHUD(GetS(16004))
  end
end

function OpenPackingCMAJustFrame(mode, idx)
  if idx < 0 then
    ShowGameTips(GetS(16012))
    return
  elseif idx == 0 then
    if GetInst("MiniUIManager"):GetCtrl("PackingCM") then
      GetInst("MiniUIManager"):GetCtrl("PackingCM"):Renew()
    end
    return
  end
  local param = {packingMode = mode}
  if GetInst("MiniUIManager"):GetCtrl("PackingCM") then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("PackingCM")
    ctrl:ShowAdjustPanel(param)
  else
    GetInst("MiniUIManager"):OpenUI("PackingCMMain", "miniui/miniworld/ugc_packingCM", "PackingCMAutoGen")
    local ctrl = GetInst("MiniUIManager"):GetCtrl("PackingCM")
    ctrl:ShowAdjustPanel(param)
  end
end

function OpenPackingCMCreateFrame()
  GetInst("UIManager"):Open("PackingCMCreate")
end

function CreatePackingCMResultHandle(result)
  if GetInst("MiniUIManager"):GetCtrl("PackingCM") then
    GetInst("MiniUIManager"):GetCtrl("PackingCM"):CreatePackingCMResultHandle(result)
  end
end

function RecordQuitOtherMapShowCommentFrame()
  Log("RecordQuitOtherMapShowCommentFrame:")
  local worldDesc = AccountManager:getCurWorldDesc()
  if GetRecordPkgManager():isRecordVideo() then
    MessageBox(5, GetS(7586), function(btn)
      if btn == "left" then
        g_IsShowVideMessageBox = false
        GetRecordPkgManager():stopRecordVedio(true)
        MainMenuBtn_OnClick()
        if GetInst("MiniUIManager"):GetUI("ReplayTheaterAutoGen") then
          GetInst("MiniUIManager"):HideUI("ReplayTheaterAutoGen")
        end
        getglobal("PlayMainFrame"):Hide()
        getglobal("LoadingFrame"):SetFrameStrataInt(9)
        getglobal("LoadingFrame"):Hide()
      elseif btn == "right" then
        g_IsShowVideMessageBox = false
      end
    end)
  elseif not IsCommended then
    getglobal("SetMenuFrame"):Hide()
    MessageBox(23, GetS(3860), nil, nil, true, nil, true)
    GetInst("MessageBoxFrameMgr"):SetClientString("\231\166\187\229\188\128\229\156\176\229\155\190\230\151\182\232\175\132\229\136\134")
  elseif MapRewardClass:IsOpen() and worldDesc and worldDesc.fromowid and MapRewardClass:GetRewardState(worldDesc.fromowid) == 0 then
    getglobal("SetMenuFrame"):Hide()
    MessageBox(33, GetS(21786), nil, nil, true, nil, true)
    GetInst("MessageBoxFrameMgr"):SetClientString("\230\148\175\230\140\129\228\184\128\228\184\139")
  else
    GoToMainMenu()
  end
end

function ChangeString2Second(in_str)
  Log("ChangeString2Second:")
  local flag = string.find(in_str, ":")
  local m = 0
  local s = 0
  if flag then
    m = tonumber(string.sub(in_str, 1, flag - 1))
    s = tonumber(string.sub(in_str, flag + 1, -1))
  else
    return tonumber(in_str)
  end
  local sumSecond = 60 * m + s
  Log("m = " .. m .. ", s = " .. s .. ", sumSecond = " .. sumSecond)
  return sumSecond
end

function GameSurviveRecord_Enter()
  Log("GameSurviveRecord_Enter:")
  getglobal("PlayMainFrame"):Hide()
  PixelMapInterface:HideCompass()
  PixelMapInterface:HideMiniMap()
  GetInst("UGCEnvInterface"):OnEnterWorld()
  if GetRecordPkgManager():isEdit() then
    GetRecordPkgManager():setEdit(true)
    GetRecordPkgManager():setPreRecord(false)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_common"
    })
    if GetInst("MiniUIManager"):GetUI("ReplayTheaterAutoGen") then
      GetInst("MiniUIManager"):ShowUI("ReplayTheaterAutoGen")
    else
      GetInst("MiniUIManager"):OpenUI("ReplayTheater", "miniui/miniworld/ugc_replayTheaterFrame", "ReplayTheaterAutoGen")
    end
  else
    GetRecordPkgManager():setEdit(false)
    GetIWorldConfig():setGameData("hideui", 1)
    if GetRecordPkgManager():isPreRecord() then
      GetRecordPkgManager():setPreRecord(false)
      GetRecordPkgManager():executePkgToTick(0)
      local worldDesc = AccountManager:getCurWorldDesc()
      GetRecordPkgManager():startRecordVedio(worldDesc.worldid)
      VideoFrameScreenShow(worldDesc)
    else
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ugc_common"
      })
      if GetInst("MiniUIManager"):GetUI("ReplayTheaterAutoGen") then
        GetInst("MiniUIManager"):ShowUI("ReplayTheaterAutoGen")
      else
        GetInst("MiniUIManager"):OpenUI("ReplayTheater", "miniui/miniworld/ugc_replayTheaterFrame", "ReplayTheaterAutoGen")
      end
      getglobal("GongNengFrame"):Show()
      InteractiveBtn_ShowOrHide(false)
      getglobal("GongNengFrameMenu"):Hide()
      getglobal("GongNengFrameMenuArrow"):Hide()
      getglobal("GongNengFrameRuleSetGNBtn"):Hide()
      getglobal("GongNengFrameStartRecordBtn"):Hide()
    end
  end
end

function GameSurviveRecord_Quit()
  if GetInst("MiniUIManager"):GetUI("ReplayTheaterAutoGen") then
    GetInst("MiniUIManager"):CloseUI("ReplayTheaterAutoGen")
  end
  getglobal("PlayMainFrame"):Hide()
  GetInst("UGCEnvInterface"):QuitWorld()
end

local isRecordComplete = false
local m_VideoRecodParam = {
  bIsRecording = false,
  recordingTime = 0,
  curSpeed = 1,
  Init = function(self)
    self.bIsRecording = GetRecordPkgManager():isRecordStarted()
    self.recordingTime = 0
    self.curSpeed = 1
  end,
  Start = function(self)
    self:Init()
    self.bIsRecording = true
  end,
  Stop = function(self)
    self.bIsRecording = false
  end
}

function GongNengFrameVideoRecordBtn_OnClick()
  Log("GongNengFrameVideoRecordBtn_OnClick:")
  local stopTexture = getglobal("GongNengFrameStartRecordBtnStop")
  local startTexture = getglobal("GongNengFrameStartRecordBtnStart")
  local bkgTexture = getglobal("GongNengFrameStartRecordBtnBk")
  local timeRecord = getglobal("GongNengFrameStartRecordBtnRecordTime")
  isRecordComplete = false
  if startTexture:IsShown() then
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc.canrecord == 0 and worldDesc.owneruin ~= worldDesc.realowneruin then
      ShowGameTips(GetS(7566), 3)
      return
    end
    local curNum = GetCreateArchiveNum()
    local sumNum = CreateArchiveMaxNum()
    Log("curNum = " .. curNum .. ", sumNum = " .. sumNum)
    if curNum >= sumNum then
      if CanShowNotEnoughArchiveWithOperate(function()
        GongNengFrameVideoRecordBtn_OnClick()
      end) then
        return
      end
      ShowGameTips(GetS(7504), 3)
      return
    end
    if AccountManager:getMultiPlayer() == 0 or IsRoomOwner() then
      ShowGameTips(GetS(7522), 3)
      startTexture:Hide()
      stopTexture:Show()
      bkgTexture:Show()
      timeRecord:Show()
      OWorldList:getInstance():createWorldRecord()
      m_VideoRecodParam:Start()
    else
      ShowGameTips(GetS(7501), 3)
      return
    end
  else
    local contentStr = GetS(7523)
    if not isAbroadEvn() then
      contentStr = GetS(7592)
    end
    MessageBox(5, contentStr, function(btn)
      if btn == "left" then
        getglobal("GongNengFrameStartRecordBtnRecordTime"):SetText("00:00")
        ShowGameTips(GetS(7503), 3)
        if not isAbroadEvn() then
          SafeCallFunc(GetInst("ArchiveLobbyDataManager").worldListChangeCallback, GetInst("ArchiveLobbyDataManager"))
        end
        OWorldList:getInstance():stopGameRecord()
        m_VideoRecodParam:Stop()
        startTexture:Show()
        stopTexture:Hide()
        timeRecord:Hide()
        bkgTexture:Hide()
      else
      end
    end)
  end
end

function VideoRecordStop()
  local stopTexture = getglobal("GongNengFrameStartRecordBtnStop")
  local startTexture = getglobal("GongNengFrameStartRecordBtnStart")
  local bkgTexture = getglobal("GongNengFrameStartRecordBtnBk")
  local timeRecord = getglobal("GongNengFrameStartRecordBtnRecordTime")
  getglobal("GongNengFrameStartRecordBtnRecordTime"):SetText("00:00")
  OWorldList:getInstance():stopGameRecord()
  m_VideoRecodParam:Stop()
  startTexture:Show()
  stopTexture:Hide()
  timeRecord:Hide()
  bkgTexture:Hide()
end

function ShowVideoRecordBtn()
  local isRecording = GetRecordPkgManager():isRecordStarted()
  m_VideoRecodParam:Init()
  m_VideoRecodParam.bIsRecording = isRecording
  local roomType = AccountManager:getMultiPlayer()
  local recordState = AccountManager:getCurWorldRecordButton()
  if recordState == true and 2 ~= roomType and not isEducationalVersion then
    if isRecording then
      getglobal("GongNengFrameStartRecordBtn"):Show()
      getglobal("GongNengFrameStartRecordBtnStop"):Show()
      getglobal("GongNengFrameStartRecordBtnStart"):Hide()
      getglobal("GongNengFrameStartRecordBtnBk"):Show()
      getglobal("GongNengFrameStartRecordBtnRecordTime"):Show()
    else
      getglobal("GongNengFrameStartRecordBtn"):Show()
      getglobal("GongNengFrameStartRecordBtnStop"):Hide()
      getglobal("GongNengFrameStartRecordBtnStart"):Show()
      getglobal("GongNengFrameStartRecordBtnBk"):Hide()
      getglobal("GongNengFrameStartRecordBtnRecordTime"):Hide()
      getglobal("GongNengFrameStartRecordBtnRecordTime"):SetText("00:00")
    end
  else
    Log("recordingInterface_state = false")
    Log("multi = " .. AccountManager:getMultiPlayer())
    getglobal("GongNengFrameStartRecordBtn"):Hide()
  end
end

function IsVideoRecording()
  if ClientCurGame and ClientCurGame:isInGame() and m_VideoRecodParam.bIsRecording then
    return true
  else
    return false
  end
end

function UpdateVideoRecordTime()
  m_VideoRecodParam.recordingTime = GetRecordPkgManager():getCurrentTime()
  local time = m_VideoRecodParam.recordingTime
  local timeUI = getglobal("GongNengFrameStartRecordBtnRecordTime")
  local text = os.date("%M:%S", time / 1000)
  timeUI:SetText(text)
  if 900000 <= time and not isRecordComplete then
    ShowGameTips(GetS(7535), 3)
    isRecordComplete = true
  end
end

function VideoFrameScreenShow(worldDesc, doNotShowReplayTheater)
  if worldDesc then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_common"
    })
    if GetInst("MiniUIManager"):GetCtrl("VideoExportLogoFrame") then
      local ctrl = GetInst("MiniUIManager"):GetCtrl("VideoExportLogoFrame")
      ctrl:OnShow(worldDesc)
    else
      GetInst("MiniUIManager"):OpenUI("VideoExportLogoFrame", "miniui/miniworld/ugc_replayTheaterFrame", "VideoExportLogoFrameAutoGen")
      local ctrl = GetInst("MiniUIManager"):GetCtrl("VideoExportLogoFrame")
      if ctrl then
        ctrl:OnShow(worldDesc)
      end
    end
  else
    Log("VideoFrameScreenShow worldDesc is nil")
  end
  getglobal("PlayMainFrame"):Hide()
  PixelMapInterface:HideCompass()
  PixelMapInterface:HideMiniMap()
  if not doNotShowReplayTheater then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_common"
    })
    if GetInst("MiniUIManager"):GetUI("ReplayTheaterAutoGen") then
      GetInst("MiniUIManager"):ShowUI("ReplayTheaterAutoGen")
    else
      GetInst("MiniUIManager"):OpenUI("ReplayTheater", "miniui/miniworld/ugc_replayTheaterFrame", "ReplayTheaterAutoGen")
    end
  end
  if GetRecordPkgManager():isRecordVideo() then
  end
end

function VideoRecordEscCloseFrame()
  if GetInst("MiniUIManager"):IsShown("VideoConversionFrameAutoGen") then
    GetInst("MiniUIManager"):HideUI("VideoConversionFrameAutoGen")
  end
  if GetInst("MiniUIManager"):IsShown("ReplayTheaterAutoGen") then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ReplayTheater")
    if ctrl then
      ctrl:OnEscapeKeyPressed()
    end
  end
end

function formatTime(time)
  local minute = math.fmod(math.floor(time / 60), 60)
  local second = math.fmod(time, 60)
  local rtTime = string.format("%d:%d", minute, second)
  return rtTime
end

function ShowPreVehicleAttrib(attinfo)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("VehicleAssembly")
  if ctrl and ctrl.ShowPreVehicleAttrib then
    ctrl:ShowPreVehicleAttrib(attinfo)
  end
end

function ShowWorkshopVehicleInfo(attribinfo)
  local tipsCtrl = GetInst("MiniUIManager"):GetCtrl("VehicleAssemblyTips")
  if not tipsCtrl then
    GetInst("MiniUIManager"):OpenUI("vehicleTipsFrame", "miniui/miniworld/ugc_vehicleAssembly", "VehicleAssemblyTipsAutoGen", {disableOperateUI = true})
    GetInst("MiniUIManager"):HideUI("VehicleAssemblyTipsAutoGen")
    tipsCtrl = GetInst("MiniUIManager"):GetCtrl("VehicleAssemblyTips")
  end
  if tipsCtrl and tipsCtrl.ShowWorkshopVehicleInfo then
    tipsCtrl:ShowWorkshopVehicleInfo(attribinfo)
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("VehicleAssembly")
  if ctrl and ctrl.ShowWorkshopVehicleInfo then
    ctrl:ShowWorkshopVehicleInfo(attribinfo)
  end
end

function OpenVehicleContainerWithItemInfo(vehiclename, vehicledesc, isstart)
  print("OpenVehicleContainerWithItemInfo", vehiclename, vehicledesc, isstart)
  if IsRoomOwner() and OpenContainer then
    OpenContainer:getMachineAttribute(1, true)
  end
  if not GetInst("MiniUIManager"):IsShown("VehicleAssemblyAutoGen") then
    GetInst("MiniUIManager"):OpenUI("vehicleAssemblyMain", "miniui/miniworld/ugc_vehicleAssembly", "VehicleAssemblyAutoGen", {disableOperateUI = false, isLock = isstart})
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("VehicleAssembly")
  if vehiclename ~= "" and ctrl then
    ctrl:SetBuildName(vehiclename)
  end
  if vehicledesc ~= "" and ctrl then
    ctrl:SetBuildDesc(vehicledesc)
  end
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

function HideVehicleTips()
  if GetInst("MiniUIManager"):IsShown("VehicleAssemblyTipsAutoGen") then
    GetInst("MiniUIManager"):HideUI("VehicleAssemblyTipsAutoGen")
  end
end

function BagSetItem(itemid, grid_index, num, itemdata)
  local new_blockid, new_blockdata
  local itemDef = ItemDefCsv:get(itemid)
  local realNum = num
  if itemDef then
    realNum = math.min(num, itemDef.StackMax)
  end
  if CurMainPlayer and IsDyeableBlockLua(itemid) then
    local color = 0
    if itemdata and itemdata.colorValue then
      color = itemdata.colorValue
    else
      color = GetInst("ResourceLibDataManager"):GetBlockCacheColor(itemid)
    end
    new_blockid, new_blockdata = Color2BlockInfo(color, itemid)
    CurMainPlayer:setItemWithoutLimit(new_blockid, grid_index, realNum, tostring(new_blockdata))
  else
    CurMainPlayer:setItem(itemid, grid_index, realNum)
  end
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
