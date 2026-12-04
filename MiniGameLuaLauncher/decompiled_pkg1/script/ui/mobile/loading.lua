local TimeOut = 0
local IsStatistics = false
IsStatisticsEnterGame = false
StatisticsNewWorldType = 0
local CurLoadingProgress = 0
local RealLoadingProgress = 0
local loadingDelayTime = 3
local delayKey
educationLiteRotate = {
  180,
  75,
  1
}
math.randomseed(tostring(os.time()):reverse():sub(1, 7))
local env = GetIWorldConfig():getGameData("game_env")
LoadTexturePath = {
  "ui/mobile/texture0/bigtex/jzjm_beijing1",
  "ui/mobile/texture0/bigtex/jzjm_beijing2",
  "ui/mobile/texture0/bigtex/jzjm_beijing3",
  "ui/mobile/texture0/bigtex/jzjm_beijing4",
  "ui/mobile/texture0/bigtex/jzjm_beijing5",
  "ui/mobile/texture0/bigtex/jzjm_beijing6"
}

function LoadingFrame_OnLoad()
  LoadingFrame_AddGameEvent()
  this:setUpdateTime(0.05)
end

function LoadingFrame_OnUpdate()
  if 0 < TimeOut then
    TimeOut = TimeOut - arg1
    if TimeOut <= 0 then
      gb_HideLoadingFrame()
      if ClientCurGame and ClientCurGame:isInGame() then
        GetClientGameManagerPtr():gotoGame("MainMenuStage")
      end
    end
  end
end

function LoadingFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.LoadProgress, function(context)
    this = getglobal("LoadingFrame")
    NewEventBridgeOldEvent(GameEventType.LoadProgress, context)
    arg1 = GameEventType.LoadProgress
    LoadingFrame_OnEvent()
  end)
end

function LoadingFrame_OnEvent()
  local ge = GameEventQue:getCurEvent()
  if this:IsShown() and arg1 == "GE_LOAD_PROGRESS" and getglobal("LoadingFrame"):IsShown() then
    RealLoadingProgress = ge.body.loadprogress.progress
    local value = ge.body.loadprogress.progress / 100
    if 1 < value then
      value = 1
    end
    if ge.body.loadprogress.progress == -2 then
      gb_HideLoadingFrame()
      return
    end
    if StatisticsNewWorldType > 0 and not IsStatistics then
      if StatisticsNewWorldType == 1 then
      elseif StatisticsNewWorldType == 2 then
        StatisticsTools:gameEvent("G000032")
      end
      IsStatistics = true
    end
    if value < 0 then
      getglobal("LoadingFrameProgressBar"):SetValue(1)
      gb_HideLoadingFrame()
      return
    else
      local text = getglobal("LoadingFrameText")
      text:SetText(GetS(1000011))
      value = value / 2 + 0.5
      getglobal("LoadingFrameProgressBar"):SetValue(value)
    end
    if value == 1 and GameVmInterface and GameVmInterface:GetTransmitFlag() then
      local tb = GetInst("ReportGameDataManager"):GetGameLoadParam() or {}
      if type(tb) == "table" then
        if tb.sceneid == nil then
          tb.sceneid = ""
        end
        if tb.cardid == nil then
          tb.cardid = ""
        end
        if tb.compid == nil then
          tb.compid = ""
        end
      end
      tb.cid = WorldMgr and WorldMgr:getFromWorldID()
      if GetInst("ReportGameDataManager"):GetJoinSlot() ~= nil then
        tb.slot = GetInst("ReportGameDataManager"):GetJoinSlot()
      end
      if GetInst("ReportGameDataManager"):BolSpecialReason() == GetInst("ReportGameDataManager"):GetSpecialReasonDefine().isSpecial then
        tb.standby6 = 0
      end
      tb.standby7 = ScriptGameLogic:GetTransmitFlag()
      standReportEvent("5012", "MINI_ADVANCEDMODEDEPLAY_MAINSCENE", "TransferAPI", "game_start", tb)
    end
  end
end

function SetLoadingImg(uiTexture)
  if not uiTexture then
    return
  end
  local loadingDir = "data/http/loading/"
  if not gFunc_isStdioDirExist(loadingDir) then
    gFunc_makeStdioDir(loadingDir)
  end
  local loadingCache = getkv("loadingCache") or {}
  local isLoaded = false
  if EnterHomeLandInfo and EnterHomeLandInfo.step and EnterHomeLandInfo.step ~= HomeLandInterativeStep.DONE and EnterHomeLandInfo.loadTexturePath then
    isLoaded = true
    uiTexture:SetTexture(EnterHomeLandInfo.loadTexturePath)
  end
  if not isLoaded and loadingCache and 0 < #loadingCache then
    local random = math.random(1, #loadingCache)
    if not gFunc_isStdioFileExist(loadingCache[random].path) then
      table.remove(loadingCache, random)
    elseif gFunc_getSmallFileMd5(loadingCache[random].path) ~= loadingCache[random].md5 then
      gFunc_deleteStdioFile(loadingCache[random].path)
      table.remove(loadingCache, random)
    else
      isLoaded = true
      uiTexture:SetTexture(loadingCache[random].path)
      if EnterHomeLandInfo and EnterHomeLandInfo.step and EnterHomeLandInfo.step ~= HomeLandInterativeStep.DONE and not EnterHomeLandInfo.loadTexturePath then
        EnterHomeLandInfo.loadTexturePath = loadingCache[random].path
      end
    end
  end
  if not isLoaded then
    local textureCount = #LoadTexturePath
    local random = math.random(1, textureCount)
    local szMainlandPath = LoadTexturePath[1] .. "_chn.png"
    local szOverseasPath = LoadTexturePath[1] .. ".png"
    local index = random + 1
    index = (index - 1) % textureCount + 1
    local canSetTexture = false
    while index ~= random do
      szMainlandPath = LoadTexturePath[index] .. "_chn.png"
      szOverseasPath = LoadTexturePath[index] .. ".png"
      if 10 <= env then
        if uiTexture:SetTextureMainlandOrOverseas(szOverseasPath, szOverseasPath) then
          canSetTexture = true
          break
        end
      elseif uiTexture:SetTextureMainlandOrOverseas(szMainlandPath, szOverseasPath) then
        canSetTexture = true
        break
      elseif uiTexture:SetTextureMainlandOrOverseas(szOverseasPath, szOverseasPath) then
        canSetTexture = true
        break
      end
      index = index + 1
      index = (index - 1) % textureCount + 1
    end
    if isEducationalVersion then
      szMainlandPath = "ui/mobile/texture0/bigtex/edu_loading.png"
      szOverseasPath = "ui/mobile/texture0/bigtex/edu_loading.png"
    end
    if not canSetTexture then
      for i = 1, 6 do
        szMainlandPath = LoadTexturePath[i] .. ".png"
        szOverseasPath = LoadTexturePath[i] .. ".png"
        if uiTexture:SetTextureMainlandOrOverseas(szMainlandPath, szOverseasPath) then
          break
        end
      end
    end
  end
  for i = 1, #ns_loading_list do
    if ns_loading_state[ns_loading_list[i].md5] then
      if not gFunc_isStdioFileExist(ns_loading_state[ns_loading_list[i].md5].path) then
        ns_loading_state[ns_loading_list[i].md5] = nil
        setkv("ns_loading_state", ns_loading_state)
      else
        break
      end
    end
    local isExist = -1
    for j = 1, #loadingCache do
      if ns_loading_list[i].md5 == loadingCache[j].md5 then
        isExist = i
        break
      end
    end
    if isExist < 0 and ns_loading_state[ns_loading_list[i].md5] == nil then
      local filePath = string.format("data/http/loading/%s.png_", ns_loading_list[i].md5)
      local Md5 = ns_loading_list[i].md5
      
      local function downloadFinish()
        if loadingCache and filePath and Md5 then
          if gFunc_isStdioFileExist(filePath) then
            local fsize = gFunc_getStdioFileSize(filePath) / 1000
            local realMd5Str = gFunc_getSmallFileMd5(filePath)
            if 0 < fsize and Md5 == realMd5Str then
              table.insert(loadingCache, #loadingCache + 1, {path = filePath, md5 = Md5})
              setkv("loadingCache", loadingCache)
              ns_loading_state[Md5] = nil
              setkv("ns_loading_state", ns_loading_state)
            else
              gFunc_deleteStdioFile(filePath)
              ns_loading_state[Md5] = nil
              setkv("ns_loading_state", ns_loading_state)
            end
          else
            ns_loading_state[Md5] = nil
            setkv("ns_loading_state", ns_loading_state)
          end
        end
      end
      
      ns_loading_state[Md5] = {path = filePath, state = "loading"}
      setkv("ns_loading_state", ns_loading_state)
      if gFunc_isStdioFileExist(filePath) then
        gFunc_deleteStdioFile(filePath)
      end
      ns_http.func.downloadPng(ns_loading_list[i].path, filePath, nil, nil, downloadFinish)
      break
    end
  end
end

function GetLoadingRandomTip()
  local TipsStringIdList = {
    {start = 3202, over = 3239},
    {start = 21057, over = 21077}
  }
  local listPos = math.random(1, #TipsStringIdList)
  local stringId = math.random(TipsStringIdList[listPos].start, TipsStringIdList[listPos].over)
  return GetS(stringId)
end

function ShowLoadingFrame(tips, timeout)
  MiniLog("ShowLoadingFrame invoke", gDebugTraceback())
  pcall(function()
    if LobbyMusicPlayer then
      LobbyMusicPlayer:PausePlayingMusic()
    end
  end)
  GetInst("RoomMatchingManager"):StopMatch(true, true)
  pcall(function()
    AllRoomManager:CleanReqConnectRSRoom()
  end)
  pcall(function()
    GetInst("NSearchPlatformService"):HideSearchPlatform()
  end)
  pcall(function()
    CloseRoomFrame()
    GetInst("MiniUIManager"):CloseUI("TeamupMainAutoGen")
  end)
  pcall(function()
    GetInst("MiniUIManager"):CloseUI("RoomDetailAutoGen")
  end)
  pcall(function()
    GetInst("MiniUIManager"):CloseUI("ArchiveInfoDetailAutoGen")
  end)
  CurLoadingProgress = 0
  RealLoadingProgress = 0
  getglobal("LoadingFrameProgressBar"):SetValue(0.01)
  getglobal("LoadingFrameProgressBarCursorTex"):SetPoint("left", "LoadingFrameProgressBar", "left", 10.8, 0)
  local uiTexture = getglobal("LoadingFrameBkg")
  SetLoadingImg(uiTexture)
  if not getglobal("LoadingFrame"):IsShown() then
    MiniLog("ShowLoadingFrame doshow")
    getglobal("LoadingFrame"):Show()
  end
  local randTips = ""
  if tips then
    randTips = tips
  else
    randTips = GetLoadingRandomTip()
  end
  if timeout then
    TimeOut = timeout
  else
    TimeOut = 0
  end
  if randTips and 0 < #randTips then
    getglobal("LoadingFrameTips"):SetText(randTips)
  end
  getglobal("LoadingFrameResourceTips"):SetText("")
  getglobal("LoadingFrameAudioResourceTips"):SetText("")
  getglobal("LoadingFrameModPkgResourceTips"):SetText("")
  local blockCount = 0
  local actorCount = 0
  local itemCount = 0
  local craftCount = 0
  local modCount = 0
  local furnaceCount = 0
  local plotCount = 0
  local taskCount = 0
  local statusCount = 0
  Log("*** modCount = 0")
  for i = 1, ModMgr:getMapModCount() do
    local moddesc = ModMgr:getMapModDescByIndex(i - 1)
    Log("*** mod " .. moddesc.uuid)
    if moddesc.uuid == ModMgr:getMapDefaultModUUID() then
      local mod = ModMgr:getMapModByIndex(i - 1)
      blockCount = blockCount + ModMgr:getGameModBlockCount(mod)
      actorCount = actorCount + ModMgr:getGameModActorCount(mod)
      itemCount = itemCount + ModMgr:getGameModItemCount(mod)
      craftCount = craftCount + ModMgr:getGameModCraftCount(mod)
      furnaceCount = furnaceCount + ModMgr:getGameModFurnaceCount(mod)
      plotCount = plotCount + ModMgr:getGameModNpcPlotCount(mod)
      taskCount = taskCount + ModMgr:getGameModNpcTaskCount(mod)
      statusCount = statusCount + ModMgr:getGameModStatusCount(mod)
    elseif moddesc.modtype == 0 then
      modCount = modCount + 1
    elseif moddesc.modtype == 1 then
    end
  end
  local componentCount = blockCount + actorCount + itemCount + craftCount + furnaceCount + plotCount + taskCount + statusCount
  local modTips = getglobal("LoadingFrameModTips")
  if 0 < componentCount or 0 < modCount then
    if AccountManager:getCurWorldId() ~= 0 then
      local worldDesc = AccountManager:findWorldDesc(AccountManager:getCurWorldId())
      if worldDesc.owneruin == AccountManager:getUin() then
        modTips:SetText(GetS(4101))
        modTips:Show()
      else
        modTips:Hide()
      end
    else
      modTips:Hide()
    end
  else
    modTips:Hide()
  end
  LoadingFrame_SortTips()
  GetInst("MiniUIManager"):CloseUI("countryTreasureAutoGen")
  if ReportEnterGameToFirebase then
    ReportEnterGameToFirebase()
  end
end

function HideLoadingFrame()
  if IsUIFrameShown("LoadingFrame") then
    MiniLog("HideLoadingFrame dohide")
    getglobal("LoadingFrame"):Hide()
  end
end

function LoadingFrame_OnShow()
  ShowLoadLoopFrame3(false)
  Log("call LoadingFrame_OnShow")
  if EnterMapReport then
    InsertStandReportGameJoinParamArg(EnterMapReport)
    EnterMapReport = nil
  end
  getglobal("LoadingFrameProgressBarCursorTex"):Hide()
  getglobal("LoadingFrameProgressBar"):SetWidth(GetScreenWidth())
  getglobal("LoadingFrameProgressBarBkg"):SetWidth(GetScreenWidth())
end

function LoadingFrame_OnHide()
  if ScriptGameLogic and ScriptGameLogic.ResetTransmitFlag then
    ScriptGameLogic:ResetTransmitFlag()
  end
end

function LoadLoopFrame_OnLoad()
  this:setUpdateTime(0.05)
end

function LoadLoopFrame_OnUpdate()
  local LoadLoopFrameTex = getglobal("LoadLoopFrameTex")
  local angle = LoadLoopFrameTex:GetAngle()
  angle = angle + 36
  if 360 < angle then
    angle = 0
  end
  LoadLoopFrameTex:SetAngle(angle)
end

function LoadLoopFrame2_OnLoad()
  this:setUpdateTime(0.05)
end

function LoadLoopFrame2_OnUpdate()
  local tex = getglobal("LoadLoopFrame2Tex")
  local angle = tex:GetAngle()
  angle = angle + 10
  if 360 < angle then
    angle = 0
  end
  tex:SetAngle(angle)
end

function LoadLoopFrame2_OnHide()
  getglobal("LoadLoopFrame2Bkg"):Hide()
  getglobal("LoadLoopFrame2TexBg"):Hide()
  getglobal("LoadLoopFrame2Tex"):SetAnchorOffset(0, 0)
end

local loop2ClickStart = 0

function LoadLoopFrame2_OnClick()
  local current_time = os.time()
  if current_time - loop2ClickStart <= 1 then
    OpenNetWorkDebugUI()
  end
  loop2ClickStart = current_time
end

local function addLoadingDelay()
  if delayKey then
    GetInst("MiniUIScheduler"):unreg(delayKey)
    delayKey = nil
  end
  delayKey = GetInst("MiniUIScheduler"):regGloabel(function()
    getglobal("LoadLoopFrame2"):Hide()
    if delayKey then
      GetInst("MiniUIScheduler"):unreg(delayKey)
      delayKey = nil
    end
  end, loadingDelayTime, 0)
end

function ShowNoTransparentLoadLoop()
  if isEducationalVersion then
    return
  end
  if gIsSingleGame then
    return
  end
  if ns_data.login_alone_tips_show == true then
    return
  end
  if IsStandAloneMode("") then
    return
  end
  ShowLoadLoopFrame2(true, "auto")
end

function HideNoTransparentLoadLoop()
  if isEducationalVersion then
    return
  end
  HideLoadLoopFrame2()
end

function LoadLoopFrame3_OnLoad()
  this:setUpdateTime(0.05)
end

function LoadLoopFrame3_OnUpdate()
  local tex = getglobal("LoadLoopFrame3Tex")
  local angle = tex:GetAngle()
  angle = angle + 10
  if 360 < angle then
    angle = 0
  end
  tex:SetAngle(angle)
  if EnterMainMenuInfo.ReopenRoomInfo and EnterMainMenuInfo.ReopenRoomInfo.ReOpen then
    ReOpenRoom()
    EnterMainMenuInfo.ReopenRoomInfo.ReOpen = false
    HideLoadLoopFrame3()
  end
end

function ShowLoadingIndicator(title)
  ShowLoadLoopFrame3(true, "auto")
  if title ~= nil and title ~= "" then
    getglobal("LoadLoopFrame3Title"):SetText(title)
    getglobal("LoadLoopFrame3Title"):Show()
  else
    getglobal("LoadLoopFrame3Title"):Hide()
  end
end

function HideLoadingIndicator()
  HideLoadLoopFrame3()
end

local currentCustomModelNumber = -1

function FullyCustomModelProgress(number, maxNumber)
  print("FullyCustomModelProgress", number, maxNumber)
  local resourceTips = getglobal("LoadingFrameResourceTips")
  if 0 == maxNumber then
    resourceTips:SetText("")
  elseif currentCustomModelNumber ~= number then
    currentCustomModelNumber = number
    if maxNumber <= number then
      resourceTips:SetText(GetS(33352))
    else
      resourceTips:SetText(GetS(33351) .. number .. "/" .. maxNumber)
    end
  else
    resourceTips:SetText(GetS(33352))
  end
  LoadingFrame_SortTips()
end

local currentCustomAudioNumber = 0

function FullyCustomAudioProgress(number, maxNumber)
  print("FullyCustomAudioProgress", number, maxNumber)
  local resourceTips = getglobal("LoadingFrameAudioResourceTips")
  if 0 == maxNumber then
    resourceTips:SetText("")
  elseif currentCustomAudioNumber ~= number then
    currentCustomAudioNumber = number
    if maxNumber <= number then
      resourceTips:SetText(GetS(33356))
    else
      resourceTips:SetText(GetS(33355) .. number .. "/" .. maxNumber)
    end
  else
    resourceTips:SetText(GetS(33356))
  end
  LoadingFrame_SortTips()
end

local currentCustomPicNumber = 0

function FullyCustomPicProgress(number, maxNumber)
  print("FullyCustomPicProgress", number, maxNumber)
  local resourceTips = getglobal("LoadingFramePicResourceTips")
  if 0 == maxNumber then
    resourceTips:SetText("")
  elseif currentCustomPicNumber ~= number then
    currentCustomPicNumber = number
    if maxNumber <= number then
      resourceTips:SetText(GetS(33358))
    else
      resourceTips:SetText(GetS(33357) .. number .. "/" .. maxNumber)
    end
  else
    resourceTips:SetText(GetS(33358))
  end
  LoadingFrame_SortTips()
end

local currentModPkgCustomModelNumber = 0

function FullyModPkgCustomModelProgress(number, maxNumber)
  print("FullyModPkgCustomModelProgress", number, maxNumber)
  local resourceTips = getglobal("LoadingFrameModPkgResourceTips")
  if 0 == maxNumber then
    resourceTips:SetText("")
  elseif currentModPkgCustomModelNumber ~= number then
    currentModPkgCustomModelNumber = number
    if maxNumber <= number then
      resourceTips:SetText(GetS(33354))
    else
      resourceTips:SetText(GetS(33353) .. number .. "/" .. maxNumber)
    end
  else
    resourceTips:SetText(GetS(33354))
  end
  LoadingFrame_SortTips()
end

function LoadLoopFrame4_OnLoad()
  this:setUpdateTime(0.05)
end

function LoadLoopFrame4_OnUpdate()
  local tex = getglobal("LoadLoopFrame4Tex")
  local angle = tex:GetAngle()
  angle = angle + 10
  if 360 < angle then
    angle = 0
  end
  tex:SetAngle(angle)
end

function ShowLoadingMiniBase(title)
  getglobal("LoadLoopFrame4"):Show()
  if title ~= nil and title ~= "" then
    getglobal("LoadLoopFrame4Title"):SetText(title)
    getglobal("LoadLoopFrame4Title"):Show()
  else
    getglobal("LoadLoopFrame4Title"):Hide()
  end
  local uiTexture = getglobal("LoadLoopFrame4Bkg")
  SetLoadingImg(uiTexture)
  uiTexture:Show()
end

function HideLoadingMiniBase()
  getglobal("LoadLoopFrame4"):Hide()
end

function LoadingFrame_SortTips()
  local tipsTbl = {
    getglobal("LoadingFrameModTips"),
    getglobal("LoadingFrameResourceTips"),
    getglobal("LoadingFrameAudioResourceTips"),
    getglobal("LoadingFramePicResourceTips"),
    getglobal("LoadingFrameModPkgResourceTips")
  }
  local visibleTbl = {}
  for i, tip in ipairs(tipsTbl) do
    if tip and tip:IsShown() and tip:GetText() ~= "" then
      visibleTbl[#visibleTbl + 1] = tip
    end
    local board = getglobal("LoadingFrameSmallTipsBoard" .. i)
    if board then
      board:Hide()
    end
  end
  local height = 52
  local index = 0
  local posX = 0
  local posY = 0
  for i = #visibleTbl, 1, -1 do
    local tip = visibleTbl[i]
    posX = 241
    posY = -116 - index * height
    tip:SetPoint("center", "LoadingFrame", "bottomleft", posX, posY + 2)
    local board = getglobal("LoadingFrameSmallTipsBoard" .. i)
    if board then
      board:Show()
      board:SetPoint("center", "LoadingFrame", "bottomleft", posX, posY)
    end
    index = index + 1
  end
end
