local MiniUIGuideMgr = Class("MiniUIGuideMgr")
local instance
GuideReportSceneId = 3910

local function convertAndroidLog(...)
  local a = {
    ...
  }
  local paramCount = select("#", ...)
  do
    local info = debug.getinfo(2)
    if info then
      table.insert(a, 1, string.format("[%s:%d]", info.short_src or "", info.currentline or 0))
    end
  end
  local m = ""
  for i = 1, paramCount do
    local v = select(i, ...)
    if type(v) == "table" then
      local ss = table.tostring and table.tostring(v) or tostring(v)
      m = m .. ss .. " "
    else
      local ss = tostring(v)
      m = m .. ss .. " "
    end
  end
  return m
end

function DebugGuideLog(...)
  print("[newguide]", ...)
end

local function _DebugGuideLog(...)
  DebugGuideLog("MiniUIGuideMgr", ...)
end

function MiniUIGuideMgr:GetInst()
  if instance == nil then
    instance = ClassList.MiniUIGuideMgr.instance()
    instance:InitGuide()
  end
  return instance
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function MiniUIGuideMgr:InitGuide()
  self.isGotoLogin = false
  self.curGuideStep = nil
  self.hasLoadConfig = false
  self.IsGuideRunning = false
  self.entrance = nil
  self.bEnterFromMapPopup = false
  self.bEnterFromV2Maptype = false
  self.bEnterFromV3Maptype = false
  self.bEnterFromCreateRole = false
  self.eventTable = {}
  self.hasLoadABTest = false
  self.guideMapDataHandler = ClassList.GuideMapDataHandler.instance()
  self.guideMapDataHandler:InitRecommendMapData()
  self.guideDataHandler = ClassList.GuideDataHandler.instance()
  self:DisableOldGuide()
  self.isAutoCheckNextGuide = false
end

function MiniUIGuideMgr:ResetGuideData()
  _DebugGuideLog("[ResetGuideData]\233\135\141\231\189\174\230\149\176\230\141\174 traceback=", gDebugTraceback())
  self.isGotoLogin = true
  if self:IsU1GuideRunning() then
    self:SkipCurGuideStep()
  end
  GetInst("GuideStatus"):OnInit()
  self:InitGuide()
  self:CloseGuideRoom()
end

function MiniUIGuideMgr:IsSwitchAccountStatus()
  return self.isSwitchAccount or false
end

function MiniUIGuideMgr:SetSwitchAccountStatus(enable)
  self.isSwitchAccount = true
end

function MiniUIGuideMgr:IsGotoLogin()
  return self.isGotoLogin
end

function MiniUIGuideMgr:CloseGuideRoom()
  if self:IsU1GuideRunning() then
    local roomClient = AccountManager:getRoomClient()
    if roomClient and roomClient.reqCloseRoom then
      roomClient:reqCloseRoom()
    end
  end
end

function MiniUIGuideMgr:LoadGuideConfig(isCreateRole)
  _DebugGuideLog("LoadGuideConfig isCreateRole=", isCreateRole, ",uin=", AccountManager:getUin())
  self:DisableOldGuide()
  if GetInst("GuideStatus"):GetGuideFinished(GuideLogTag.LoadGuideConfig) then
    _DebugGuideLog("\229\188\149\229\175\188\229\183\178\229\174\140\230\136\144\239\188\140\230\151\160\233\156\128\230\137\167\232\161\140")
    return
  end
  if not LoginService:IsLoginStatus() then
    _DebugGuideLog("\233\157\158\231\153\187\229\189\149\231\138\182\230\128\129\228\184\141\229\164\132\231\144\134\229\188\149\229\175\188")
    return
  end
  if not self.hasLoadConfig then
    self.guideDataHandler:InitGuideData()
    self.hasLoadConfig = true
  end
  self.guideDataHandler:ProcessGuideConfig(isCreateRole)
end

function MiniUIGuideMgr:SetNewMachineAndUser(bNew)
  _DebugGuideLog("\232\174\190\231\189\174\230\150\176\232\128\129\232\174\190\229\164\135 bNew=", bNew)
  self.bNewMachineAndUser = bNew
end

function MiniUIGuideMgr:GetNewMachineAndUser()
  return self.bNewMachineAndUser
end

function MiniUIGuideMgr:UpdateGuideRecommendMaps(maps)
  self.guideMapDataHandler:UpdateGuideRecommendMaps(maps)
end

function MiniUIGuideMgr:DisableOldGuide()
  if SetGuideStep then
    SetGuideStep(nil)
  end
  if SetHasOldGuideDoing then
    SetHasOldGuideDoing()
  end
  if getglobal("MiniLobbyFrameCenterMultiplayerFinger") then
    getglobal("MiniLobbyFrameCenterMultiplayerFinger"):Hide()
  end
  if getglobal("MiniLobbyFrameGuideContent") then
    getglobal("MiniLobbyFrameGuideContent"):Hide()
  end
  if getglobal("MiniLobbyFrameGuide") then
    getglobal("MiniLobbyFrameGuide"):Hide()
  end
end

function MiniUIGuideMgr:DisableU1Guide()
  self:FinishCurGuideStep()
end

function MiniUIGuideMgr:U1CheckGuideWhenFinish(outerConditions, isPause, finishCallback)
  if self.curGuideStep then
    _DebugGuideLog("[U1CheckGuideWhenFinish]\232\174\190\231\189\174\232\175\165\229\188\149\229\175\188\229\174\140\230\136\144\230\151\182\230\163\128\230\181\139\230\160\135\232\174\176")
    self.isAutoCheckNextGuide = true
  end
end

function MiniUIGuideMgr:U1CheckGuide(outerConditions, isPause, finishCallback)
  if not GUIDE_ENABLE then
    return false
  end
  if self:IsU1GuideRunning() or self:HasGuide() then
    _DebugGuideLog("[U1CheckGuide]\229\189\147\229\137\141\230\156\137\229\188\149\229\175\188\229\156\168\230\137\167\232\161\140\230\136\150\232\128\133\229\135\134\229\164\135\230\137\167\232\161\140\239\188\140\228\184\141\229\190\128\228\184\139\230\163\128\230\181\139\229\144\142\233\157\162\231\154\132\229\188\149\229\175\188", self:IsU1GuideRunning(), self:HasGuide())
    return false
  end
  local stepData = self.guideDataHandler:SearchUnfinishStep(outerConditions)
  if stepData then
    _DebugGuideLog("[U1CheckGuide]\230\163\128\230\181\139\232\167\166\229\143\145\230\157\161\228\187\182 guideId=", stepData.GuideId, ",condition=", stepData.event)
    local isConform = GuideConditionIsConform(stepData.event)
    if not isConform then
      _DebugGuideLog("[U1CheckGuide]\230\163\128\230\181\139\232\167\166\229\143\145\230\157\161\228\187\182-\228\184\141\233\128\154\232\191\135")
      return false
    end
    _DebugGuideLog("[U1CheckGuide]\230\163\128\230\181\139\232\167\166\229\143\145\230\157\161\228\187\182-\233\128\154\232\191\135")
    self.curGuideStep = ClassList.GuideStep.instance()
    self.curGuideStep.cacheData = {stepData = stepData, outerConditions = outerConditions}
    self.curGuideStep.finishCallback = finishCallback
    if not isPause then
      self.curGuideStep:OnEnterGuide(stepData, outerConditions)
      self.IsGuideRunning = true
    end
    GetInst("GuideStatus"):SetU1GuideFlag()
    SetHasOldGuideDoing()
    if self.IsGuideRunning then
      _DebugGuideLog("[U1CheckGuide]\229\189\147\229\137\141\229\188\149\229\175\188GuideId=", stepData.GuideId)
    end
    if self.curGuideStep and self.curGuideStep:IsInvalidGuideTargetNode() then
      DebugGuideLog("\229\188\149\229\175\188\232\138\130\231\130\185\228\184\141\229\173\152\229\156\168-\232\183\179\232\191\135")
      local guideId, sceneId
      if stepData then
        guideId = stepData.GuideId
        sceneId = stepData.SceneId
      end
      self:SkipCurGuideStep({
        SceneId = stepData.SceneId
      })
      self:SkipMainV2MultiGuide(sceneId, guideId)
      return false
    end
    return true
  else
    return false
  end
end

function MiniUIGuideMgr:SkipMainV2MultiGuide(sceneId, guideId)
  if sceneId and guideId then
    local condition = GetInst("GuideCondition")
    if guideId == EGuideId.Multi_Focus_MapCard_V2 then
      DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133\230\137\190\228\184\141\229\136\176\230\136\191\233\151\180\229\133\156\229\186\149\229\164\132\231\144\134")
      condition:SetPlaySurvivalTimes()
      condition:SetLastEvent(EventType.ExitMultiSurvival)
    elseif guideId == EGuideId.Multi_Focus_SmallGame_V2 then
      DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133\230\137\190\228\184\141\229\136\176\229\176\143\230\184\184\230\136\143\229\133\156\229\186\149\229\164\132\231\144\134")
      condition:SetPlayMinigameTimes()
      condition:SetLastEvent(EventType.ExitMiniGame)
    end
    threadpool:work(function()
      threadpool:wait(0)
      if sceneId then
        DebugGuideLog("\229\133\156\229\186\149\229\164\132\231\144\134\229\144\142\230\163\128\230\181\139\230\150\176\229\188\149\229\175\188")
        self:U1CheckGuide({SceneId = sceneId})
      end
    end)
  end
end

function MiniUIGuideMgr:HasGuide()
  return #self:GetGuideUnFinishedStepList() > 0 and self.curGuideStep and true or false
end

function MiniUIGuideMgr:IsNeedWait()
  if GetClientInfo():isPC() then
    return false
  elseif GetClientInfo():isAndroid() then
    return false
  else
    return true
  end
end

function MiniUIGuideMgr:ContinueCurGuide()
  if self.curGuideStep and not self.IsGuideRunning then
    _DebugGuideLog("[ContinueCurGuide]\230\137\167\232\161\140\229\188\149\229\175\188")
    self.IsGuideRunning = true
    self.curGuideStep:OnEnterGuide(self.curGuideStep.cacheData.stepData, self.curGuideStep.cacheData.outerConditions)
    if self.curGuideStep then
      _DebugGuideLog("[ContinueCurGuide]\229\189\147\229\137\141\229\188\149\229\175\188GuideId=", self.curGuideStep.cacheData.stepData.GuideId)
    end
    if not self.curGuideStep or self.curGuideStep:IsInvalidGuideTargetNode() then
      DebugGuideLog("\229\188\149\229\175\188\232\138\130\231\130\185\228\184\141\229\173\152\229\156\168-\232\183\179\232\191\135")
      self:SkipCurGuideStep({
        SceneId = self.curGuideStep.cacheData.stepData.SceneId
      })
      return false
    end
  else
    if self.IsGuideRunning then
      _DebugGuideLog("[ContinueCurGuide]\229\188\149\229\175\188\229\156\168\230\137\167\232\161\140\239\188\140\228\184\141\233\135\141\229\164\141\232\167\166\229\143\145")
    else
    end
  end
end

function MiniUIGuideMgr:GetCurGuideData()
  if not self.curGuideStep then
    return nil
  end
  if not self.curGuideStep.stepData and self.curGuideStep.cacheData then
    return self.curGuideStep.cacheData.stepData
  end
  return self.curGuideStep.stepData
end

function MiniUIGuideMgr:FinishCurGuideStep(finishCondition, isSkipExitEvent)
  if nil == isSkipExitEvent then
    isSkipExitEvent = false
  end
  if self.curGuideStep then
    self:FinishGuideStep(self.curGuideStep.stepData or self.curGuideStep.cacheData.stepData, finishCondition, isSkipExitEvent)
  end
end

function MiniUIGuideMgr:FinishGuideStep(guideData, finishCondition, isSkipExitEvent)
  if not guideData then
    return
  end
  local ret = self.guideDataHandler:FinishGuideStep(guideData, finishCondition, false)
  if ret then
    local checkCondition
    if self.curGuideStep then
      checkCondition = deep_copy_table(self.curGuideStep.cacheData.outerConditions)
      self.curGuideStep:OnExitGuide(false, isSkipExitEvent)
      self.curGuideStep:Destroy()
      self.curGuideStep = nil
      if self.isAutoCheckNextGuide then
        _DebugGuideLog("[FinishGuideStep]\229\176\157\232\175\149\230\163\128\230\181\139\228\184\139\228\184\128\230\173\165\229\188\149\229\175\1881")
        self.IsGuideRunning = false
        local ret = self:U1CheckGuide(checkCondition)
        if ret then
          self.IsGuideRunning = true
          self.isAutoCheckNextGuide = false
        end
        return
      end
    end
    self.IsGuideRunning = false
    if guideData.NextId and guideData.NextId ~= 0 then
      self:U1CheckGuide(checkCondition)
    end
  else
    _DebugGuideLog("[FinishGuideStep]\230\151\160\230\179\149\229\174\140\230\136\144\232\175\165\229\188\149\229\175\188")
  end
end

function MiniUIGuideMgr:SkipCurGuideStep(outerConditions)
  if self.curGuideStep then
    self:SkipGuideStep(self.curGuideStep.stepData or self.curGuideStep.cacheData.stepData, outerConditions)
  end
end

function MiniUIGuideMgr:SkipGuideStep(guideData, outerConditions)
  local ret = self.guideDataHandler:SkipGuideStep(guideData, outerConditions)
  if ret then
    if self.curGuideStep then
      self.curGuideStep:OnExitGuide(true)
      self.curGuideStep:Destroy()
      self.curGuideStep = nil
    end
    self.IsGuideRunning = false
  end
end

function MiniUIGuideMgr:IsU1GuideRunning()
  return self.IsGuideRunning
end

function MiniUIGuideMgr:CheckCurGuideFinish()
  local entrance = self:GetEntrance()
  local curGuideStep = self.curGuideStep
  if curGuideStep and curGuideStep.stepData and curGuideStep.stepData.FinishConditions and curGuideStep.stepData.FinishConditions.Entrance then
    if curGuideStep.stepData.FinishConditions.Entrance == entrance then
      _DebugGuideLog("\229\164\132\231\144\134\230\184\184\230\136\143\229\134\133\230\156\170\229\174\140\230\136\144\231\154\132\229\188\149\229\175\188-\229\174\140\230\136\144")
      self:FinishCurGuideStep()
    else
      _DebugGuideLog("\229\164\132\231\144\134\230\184\184\230\136\143\229\134\133\230\156\170\229\174\140\230\136\144\231\154\132\229\188\149\229\175\188 \230\157\161\228\187\182:", curGuideStep.stepData.FinishConditions.Entrance, entrance)
      _DebugGuideLog("\229\164\132\231\144\134\230\184\184\230\136\143\229\134\133\230\156\170\229\174\140\230\136\144\231\154\132\229\188\149\229\175\188-\232\183\175\229\190\132\228\184\141\231\172\166-\232\183\179\232\191\135")
      self:SkipCurGuideStep()
    end
  else
    _DebugGuideLog("\229\164\132\231\144\134\230\184\184\230\136\143\229\134\133\230\156\170\229\174\140\230\136\144\231\154\132\229\188\149\229\175\188-\232\183\179\232\191\135")
    self:SkipCurGuideStep()
  end
end

function MiniUIGuideMgr:SaveConfigMapInfo(mapId)
  self.guideMapDataHandler:SaveConfigMapInfo(mapId)
end

function MiniUIGuideMgr:ReqConfigMapInfo(mapId, isSync, isDownload)
  return self.guideMapDataHandler:ReqConfigMapInfo(mapId, isSync, isDownload)
end

function MiniUIGuideMgr:GetCacheMapInfoByOption(mapId)
  if not mapId or mapId <= 0 then
    return nil
  end
  return self.guideMapDataHandler:GetConfigMapInfo(mapId)
end

function MiniUIGuideMgr:GetRandomMiniworkMapInfo()
  return self.guideMapDataHandler:GetRandomMiniworkMapInfo()
end

function MiniUIGuideMgr:ReqMiniworkMapInfo()
  return self.guideMapDataHandler:ReqRecommendMaps()
end

function MiniUIGuideMgr:IsU1GuideFinish()
  return self:CheckGuideIsFinished()
end

function MiniUIGuideMgr:IsU1PrimaryGuideFinish()
  if self:CheckGuideIsFinished() then
    return true
  end
  if self:HasGuide() then
    return false
  end
  if self:HasGuideBlock() then
    return false
  end
  return false
end

function MiniUIGuideMgr:HidePopupDialog()
  if not GetInst("MiniUIGuideMgr"):CheckGuideIsFinished() and IsUIFrameShown("GameNoticeFrame") then
    getglobal("GameNoticeFrame"):Hide()
  end
end

function MiniUIGuideMgr:IsNewOptimizeGuideAndFinished()
  if self.guideDataHandler:IsNewOptimizeGuide() and self:CheckGuideIsFinished() then
    return true
  end
  if GetHasOldGuideDoing() then
    return true
  end
  return false
end

function MiniUIGuideMgr:IsProcessFinish()
  return self.guideDataHandler:IsProcessFinish()
end

function MiniUIGuideMgr:LoadDefault()
  return self.guideDataHandler:LoadDefault()
end

function MiniUIGuideMgr:GetEnterFromMapPopup()
  return self.bEnterFromMapPopup
end

function MiniUIGuideMgr:SetEnterFromMapPopup(bIsEnter)
  _DebugGuideLog("[SetEnterFromMapPopup]bIsEnter=", bIsEnter)
  self.bEnterFromMapPopup = bIsEnter
end

function MiniUIGuideMgr:GetEnterFromV2Maptype()
  return self.bEnterFromV2Maptype
end

function MiniUIGuideMgr:SetEnterFromV2Maptype(bIsEnter)
  _DebugGuideLog("[SetEnterFromV2Maptype]bIsEnter=", bIsEnter)
  self.bEnterFromV2Maptype = bIsEnter
end

function MiniUIGuideMgr:GetEnterFromV3Maptype()
  return self.bEnterFromV3Maptype
end

function MiniUIGuideMgr:SetEnterFromV3Maptype(bIsEnter)
  _DebugGuideLog("[SetEnterFromV3Maptype]bIsEnter=", bIsEnter)
  self.bEnterFromV3Maptype = bIsEnter
end

function MiniUIGuideMgr:GetEnterFromCreateRole()
  return self.bEnterFromCreateRole
end

function MiniUIGuideMgr:SetEnterFromCreateRole(bIsEnter)
  _DebugGuideLog("[SetEnterFromCreateRole]bIsEnter=", bIsEnter)
  self.bEnterFromCreateRole = bIsEnter
end

function MiniUIGuideMgr:GetReportTable()
  return self.eventTable
end

function MiniUIGuideMgr:SetReportTable(eventTable)
  self.eventTable = deep_copy_table(eventTable)
end

function MiniUIGuideMgr:GetEntrance()
  return self.entrance
end

function MiniUIGuideMgr:SetEntrance(val)
  self.entrance = val
end

function ReportU1GuideEvent(cardId, compId, eventCode, extraData)
  _DebugGuideLog("\229\159\139\231\130\185 ", GuideReportSceneId, cardId, compId, eventCode, extraData)
  standReportEvent(GuideReportSceneId, cardId, compId, eventCode, extraData)
end

function standReportEventWithLog(sceneId, cardId, compId, eventCode, extraData)
  _DebugGuideLog("\229\159\139\231\130\185 ", sceneId, cardId, compId, eventCode, extraData)
  standReportEvent(sceneId, cardId, compId, eventCode, extraData)
end

function MiniUIGuideMgr:GetLocalCacheMaps()
  return self.guideMapDataHandler:GetLocalCacheMaps()
end

function MiniUIGuideMgr:GetLocalCacheFirstMap()
  return self.guideMapDataHandler:GetLocalCacheFirstMap()
end

function MiniUIGuideMgr:ReqLocalCacheMaps()
  self.guideMapDataHandler:ReqLocalCacheMaps()
end

function MiniUIGuideMgr:IsNeedLocalCacheMaps()
  return self.guideDataHandler:CheckNeedLocalMap()
end

function MiniUIGuideMgr:SetHasDeepLinkPopup(b)
  self.hasDeepLinkpopup = b
end

function MiniUIGuideMgr:GetHasDeepLinkPopup()
  return self.hasDeepLinkpopup
end

function MiniUIGuideMgr:CheckGuideIsFinished(isGroup, metaType)
  local isEmpty = #self:GetGuideUnFinishedStepList() == 0
  if isEmpty then
    return true
  end
  if self:HasGuide() then
    return false
  end
  local ret, isNoConfig = self.guideDataHandler:CheckGuideIsFinished(isGroup, metaType)
  return ret, isNoConfig
end

function MiniUIGuideMgr:DisplayGuide(isShow, isForce)
  if not self:IsU1GuideRunning() then
    return
  end
  if self.curGuideStep then
    self.curGuideStep:UpdateDisplay(isShow, isForce)
  end
end

function MiniUIGuideMgr:ReloadGuide(guideKey)
  _DebugGuideLog("[ReloadGuide]guideKey=", guideKey, ",uin=", AccountManager:getUin())
  local configList = GetInst("GuideConfig"):GetGuideConfigListByKey(guideKey, true)
  if configList then
    local stepList = GetInst("GuideConfig"):ParseConfigToStepList(configList)
    for i, v in ipairs(configList) do
      _DebugGuideLog("[ReloadGuide]\229\188\149\229\175\188\230\173\165\233\170\164-\232\175\187\229\143\150-\233\135\141\231\189\174 stepIdx=", v.stepIndex or i, ",type=", v.type)
    end
    GetInst("GuideStatus"):SetGuideFinished(false)
    GetInst("GuideStatus"):SetGuideKey(guideKey)
    GetInst("GuideStatus"):SetGuideConfigList(configList)
    GetInst("GuideStatus"):SetProcessGuideKey(guideKey)
    self.guideDataHandler:_DoSetupGuideSteps(stepList, true, true, false)
  else
    _DebugGuideLog("[ReloadGuide]configList is nil")
  end
end

function MiniUIGuideMgr:GetGuideUnFinishedStepList()
  if not self.guideDataHandler then
    _DebugGuideLog("guideDataHandler is nil")
    return {}
  end
  return self.guideDataHandler:GetGuideUnFinishedStepList() or {}
end

function MiniUIGuideMgr:HasGuideCreateRole()
  return self.guideDataHandler.hasCreteRole
end

function MiniUIGuideMgr:IsInterruptESC()
  if not GetInst("MiniUIGuideMgr"):IsU1GuideRunning() and not self.curGuideStep then
    return false
  end
  if IsUIFrameShown("MiniLobbyFrame") then
    return true
  end
  if IsUIFrameShown("lobbyMapArchiveList") then
    return true
  end
  if GetInst("MiniUIManager"):IsShown("GuideStepView_CreateRole") then
    return true
  end
  if IsUIFrameShown("RoomFrame") then
    return true
  end
  if GetInst("MiniUIManager"):IsShown("MapArchiveList") then
    return true
  end
  return false
end

function MiniUIGuideMgr:CheckEntrance(type)
  GetInst("MiniUIGuideMgr"):SetEnterFromCreateRole(false)
  local entrance = GetInst("MiniUIGuideMgr"):GetEntrance()
  if not entrance and entrance == "" then
    return
  end
  if type == "Exit" then
    if entrance == EEntrance.Miniwork_to_MultiGame or entrance == EEntrance.CreateRole_to_MultiGame then
      OpenRoomFrame(nil, true)
      if GetInst("MainV2Config"):isUseMainV2() then
      elseif GetInst("UIManager"):GetCtrl("lobbyMapArchiveList") then
        GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):CloseBtnClicked()
      end
    elseif entrance == EEntrance.CreateRole_to_SingleAdvGame or entrance == EEntrance.CreateRole_to_SingleCreateGame then
      if GetInst("MainV2Config"):isUseMainV2() then
      else
        MiniLobbyFrameCenterLocalMap_OnClick()
        GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):MyMapList_Btn()
      end
    elseif entrance ~= EEntrance.Single_to_SingleGame or GetInst("MainV2Config"):isUseMainV2() then
    else
      GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):MyMapList_Btn()
    end
  end
  GetInst("MiniUIGuideMgr"):SetEntrance(nil)
end

local blockName = "GuideLobbyMask"

function MiniUIGuideMgr:AddGuideBlock(timeout, callback)
  ShowLoadLoopFrame3(true, "GuideBlock")
  self:RemoveGuideBlock()
  GetInst("MiniUIManager"):OpenUI("GuideEffectLobbyMask", "miniui/miniworld/guideu1", blockName)
  local ret, failedMsg = threadpool:work(function()
    threadpool:wait(timeout or 4)
    local ret = self:RemoveGuideBlock(true)
    if ret then
      _DebugGuideLog("[GuideLobbyMask.AddGuideBlock]\232\182\133\230\151\182\231\167\187\233\153\164\229\188\149\229\175\188block")
      if callback then
        callback()
      end
    end
  end)
  if not ret then
    _DebugGuideLog("[GuideLobbyMask.AddGuideBlock]failed, failedMsg=", failedMsg)
    self:RemoveGuideBlock()
  end
end

function MiniUIGuideMgr:RemoveGuideBlock()
  local ui = GetInst("MiniUIManager"):GetUI(blockName)
  if not ui then
    return false
  end
  ShowLoadLoopFrame3(false, "GuideBlock")
  GetInst("MiniUIManager"):CloseUI(blockName)
  return true
end

function MiniUIGuideMgr:HasGuideBlock()
  local ui = GetInst("MiniUIManager"):GetUI(blockName)
  if not ui then
    return false
  end
  if not GetInst("MiniUIManager"):IsShown(blockName) then
    return false
  end
  return true
end

function MiniUIGuideMgr:BeforeOpenLobby()
  DebugGuideLog("\230\137\147\229\188\128\229\164\167\229\142\133\230\150\176\229\162\158block")
  self:AddGuideBlock(20)
  self:HidePopupDialog()
end

function MiniUIGuideMgr:SkipAllGuideStep(param)
  if self:HasGuide() then
    self:FinishCurGuideStep(param)
  end
  self.guideDataHandler:SetAllStepFinished()
end

function MiniUIGuideMgr:IsLoadOver()
  return self.guideDataHandler:IsProcessFinish()
end
