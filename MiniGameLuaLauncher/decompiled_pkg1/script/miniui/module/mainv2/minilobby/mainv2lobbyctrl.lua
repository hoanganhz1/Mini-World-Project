local MainV2LobbyCtrl = Class("MainV2LobbyCtrl", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MainV2LobbyCtrl")

function DebugV2LobbyLog(...)
  print("[newlobby]", ...)
end

local function _DebugV2LobbyLog(...)
  DebugV2LobbyLog("lobbyCtrl-", ...)
end

local timer
local timerTask_M = {}
local _AvatarHeadStartId = 1000
local _curAvatarSaveId = -1
local _initAvatarHeadUpdateTimer, _removeAvatarHeadUpdateTimer, _waitSetAvatarIcon, _runAvatarHeadUpdateTimer, _refreshAvatarIcon, _getAvatarSaveId, _logAvartPart, _checkSkinPartScale

function _logAvartPart(TAG, seatInfo)
  for K, v in pairs(seatInfo.skin) do
    print(TAG, "\233\131\168\228\187\182partId=", v.cfg.Part, ",ModelId=", v.cfg.ModelID)
  end
end

function MainV2LobbyCtrl:IsEnableClick(key)
  if nil == self._EnableClick[key] then
    return true
  end
  local ret = self._EnableClick[key]
  return ret
end

function MainV2LobbyCtrl:SetEnableClick(key, ret)
  if nil == ret then
    ret = true
  end
  self._EnableClick[key] = ret
end

function MainV2LobbyCtrl:init(params)
  _DebugV2LobbyLog("init-begin")
  if not self.rootNode then
    return
  end
  MainLobbyMgr:SetLobbyStatus(G_LobbyStatus.Init)
  _curAvatarSaveId = _AvatarHeadStartId
  self.hasReqConfig = false
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.rootNode:SetFrameStrata(FS_BACKGROUND)
  self.rootNode:SetFrameLevel(1)
  local modelClass = params and params.modelClass or "MainV2LobbyModel"
  self.model = ClassList[modelClass]:new()
  self.model.owner = self
  self.model:init(params)
  self.define = self.model.define
  local viewClass = params and params.viewClass or "MainV2LobbyView"
  self.view = ClassList[viewClass]:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:init(params)
  self.enableReqConfig = getkv("Lobby_ReqConfig") or false
  MainV2RoleMgr:InitMgr()
  if self.model:hasComponent(G_V2LobbyConstants.EUIType.RoleView) then
    MainV2RoleMgr:CreateRoleView(self)
  end
  self:initActivity()
  self.firtEnterMainV2LobbyFlag = true
  self._EnableClick = {}
  self:SetEnableClick("doOpenUI", true)
  _DebugV2LobbyLog("onLoad-end")
  self.isFirstEnter = false
  if params and params.isFirstEnter then
    self.isFirstEnter = true
    self.firstShowTime = os.time()
  end
  _initAvatarHeadUpdateTimer()
  HeadCtrl:initAvatarHeadUpdateTimer()
  MainLobbyMgr:SetLobbyStatus(G_LobbyStatus.Loaded)
  local uin = AccountManager:getUin()
  self.view:setDefaultProfile({
    uin = uin,
    nickName = AccountManager:getNickName()
  })
  threadpool:work(function()
    ShopInit()
  end)
  self:addRedDotListeners()
end

function MainV2LobbyCtrl:onUpdateRedDot(uiType, redDotType, redDotNum)
  local lobbyUI = MainLobbyMgr:GetLobbyUI()
  if lobbyUI then
    lobbyUI:updateRedDot(uiType, redDotType, redDotNum)
  end
end

function MainV2LobbyCtrl:doGuideDisplayUI()
  if not GUIDE_ENABLE then
    return
  end
  local lockUIList = {
    G_V2LobbyConstants.EUIType.Survival,
    G_V2LobbyConstants.EUIType.MultiPlayer,
    G_V2LobbyConstants.EUIType.MoreGame,
    G_V2LobbyConstants.EUIType.Shop,
    G_V2LobbyConstants.EUIType.Friend,
    G_V2LobbyConstants.EUIType.Welfare,
    G_V2LobbyConstants.EUIType.ActivityBar,
    G_V2LobbyConstants.EUIType.DressUp,
    G_V2LobbyConstants.EUIType.MapCardTab,
    G_V2LobbyConstants.EUIType.SmallCardTab,
    G_V2LobbyConstants.EUIType.RecentTab
  }
  local isAllFinish = GetInst("MiniUIGuideMgr"):CheckGuideIsFinished()
  if not isAllFinish then
    for i, uiType in ipairs(lockUIList) do
      self:appearLobbyUI(GetInst("GuideStatus"):GetSceneUIStatus(uiType) == 1, uiType)
    end
  else
    for i, uiType in ipairs(lockUIList) do
      self:appearLobbyUI(true, uiType)
    end
  end
end

function MainV2LobbyCtrl:onFirstTimeEnter(params)
  SetFirstEnterMainMenuStage(false)
  self:reqLobbyConfig()
end

function MainV2LobbyCtrl:onNotFirstTimeEnter()
  self:getModel():reqNotFirstTimeEnterCfg()
end

function MainV2LobbyCtrl:reqLobbyConfig()
  if self.hasReqConfig then
    return
  end
  if self.enableReqConfig or GetInst("MiniUIGuideMgr"):CheckGuideIsFinished() then
    DebugGuideLog("[reqConfig]\232\175\183\230\177\130\229\133\182\228\187\150\228\184\154\229\138\161\233\133\141\231\189\174 uin=", AccountManager:getUin(), ",nickname=", AccountManager:getNickName())
    self:getModel():reqFistTimeEnterCfg()
    self:initLobbyTasks()
    self.hasReqConfig = true
  else
    DebugGuideLog("[reqConfig]\229\188\149\229\175\188\230\137\167\232\161\140\228\184\173\239\188\140\228\184\141\232\175\183\230\177\130\229\133\182\228\187\150\228\184\154\229\138\161\233\133\141\231\189\174")
  end
end

function MainV2LobbyCtrl:onEnterLobby()
  self:updateHeadFrameIcon()
  
  local function reqActivity()
    if self.activityBarCtrl then
      self.activityBarCtrl:firstEnterLobby()
      self.activityBarCtrl:onEnterLobby()
      self.activityBarCtrl:updateActivity()
      if not self.activityBarCtrl.view:GetActivityIsShow() then
        self.activityBarCtrl:openActivityBar()
      end
    end
  end
  
  if self.activityBarCtrl.owner ~= self then
    self.activityBarCtrl:bindRoot(self)
    self.activityBarCtrl:init()
  end
  local ret = GetInst("MiniUIGuideMgr"):U1CheckGuide({
    SceneId = EGuideScene.Lobby
  }, false, function(isSkip, stepData)
    if GetInst("MiniUIGuideMgr"):CheckGuideIsFinished() then
      self:reqLobbyConfig()
      reqActivity()
      self:CheckIsGuideOverFirstEnterLobby()
    end
  end)
  self:getView():onEnterView()
  self:getView():updateDisplay({isIdle = true})
  self:reqLobbyConfig()
  reqActivity()
  self:CheckIsGuideOverFirstEnterLobby()
  g_DelayedTaskMgr:PushTask(MinilobbyFrameUpdateCurrency, "MinilobbyFrameUpdateCurrency")
  g_DelayedTaskMgr:PushTask(function()
    MiniLobbyFrame_OnShowCallbackExt(self.firtEnterMainV2LobbyFlag)
    self.firtEnterMainV2LobbyFlag = false
  end, "MiniLobbyFrame_OnShowCallbackExt", g_DelayedTaskMgr.lowTaskPriority)
  if is_open_optimize then
    if not lobby_request_id then
      lobby_request_id = "Do_Not_Open_Room_" .. tostring(gen_gid())
      TechRecordUtils.RecordReq(10, ETechRecordType.Multi_Lobby_ServerConfig, nil, {request_id = lobby_request_id})
    end
    AccountManager:loginRoomServer(false, 0, lobby_request_id)
  end
  MainLobbyMgr:SetLobbyStatus(G_LobbyStatus.Enter)
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.Player_Seat_Info_Refresh, self.onPlayerSeatInfoRefresh, self)
  threadpool:work(function()
    WWW_update_self_profile()
  end)
  GetInst("NewBattlePassService"):GetBPPlayerSeasonRewardInfo()
  BatchReportNewBP()
  GetInst("MessageCenterDataMgr"):RefreshRedDot()
  HomeChestMgr:initRedDotNum()
  NewRedDotMgr:RefreshMergeRedDot(NewRedDotConst.E_MergeDataType.LobbySurvival)
  NewRedDotMgr:RefreshMergeRedDot(NewRedDotConst.E_MergeDataType.LobbyMultiPlayer)
  NewRedDotMgr:RefreshMergeRedDot(NewRedDotConst.E_MergeDataType.LobbyMoreGame)
  NewRedDotMgr:RefreshMergeRedDot(NewRedDotConst.E_MergeDataType.LobbySocialHall)
  NewRedDotMgr:RefreshMergeRedDot(NewRedDotConst.E_MergeDataType.LobbyProfile)
  NewRedDotMgr:RefreshMergeRedDot(NewRedDotConst.E_MergeDataType.LobbyShop)
  NewRedDotMgr:RefreshMergeRedDot(NewRedDotConst.E_MergeDataType.LobbyFriend)
  NewRedDotMgr:RefreshMergeRedDot(NewRedDotConst.E_MergeDataType.LobbyBp)
  NewRedDotMgr:RefreshMergeRedDot(NewRedDotConst.E_MergeDataType.LobbyMsgCenter)
end

function MainV2LobbyCtrl:CheckIsGuideOverFirstEnterLobby()
  if GetInst("MiniUIGuideMgr"):CheckGuideIsFinished() then
    local key = "guideover_firstlobby"
    local temp = getkv(key) or 0
    if temp == 0 then
      local isSuccess = self:doGuideOverFirstEnterLobby()
      if isSuccess then
        setkv(key, 1)
      end
    end
  end
end

function MainV2LobbyCtrl:doGuideOverFirstEnterLobby()
  if self.activityBarCtrl then
    local open = self.activityBarCtrl:CheckNovitaskPop()
    return open
  end
  g_DelayedTaskMgr:PushTask(MinilobbyFrameUpdateCurrency, "MinilobbyFrameUpdateCurrency")
end

function MainV2LobbyCtrl:onExitLobby()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.Player_Seat_Info_Refresh, self.onPlayerSeatInfoRefresh, self)
  self:getView():onExitView()
  if self.activityBarCtrl then
    self.activityBarCtrl:onExitLobby()
  end
  MainLobbyMgr:SetLobbyStatus(G_LobbyStatus.Exit)
end

function MainV2LobbyCtrl:onPlayerSeatInfoRefresh(evtName, seatInfo)
end

function MainV2LobbyCtrl:updateProfile(info)
  self:getView():setNickName(info.name)
  self:getView():setUin(info.uin)
end

function MainV2LobbyCtrl:updateMultiLobbyTab()
  local tab = GetInst("GuideStatus"):GetUnlockMultiTab()
  if tab then
    local isSkipSelect = false
    local multiType = GroupMetaType[GuideMetaGroup.Multiplaylobby]
    if tab == 1 then
      local isFinish, isNotConfig = GetInst("MiniUIGuideMgr"):CheckGuideIsFinished(false, multiType.mapcardguide1)
      if isNotConfig then
        isSkipSelect = true
      elseif isFinish then
        isSkipSelect = true
      end
    elseif tab == 2 then
      local isFinish, isNotConfig = GetInst("MiniUIGuideMgr"):CheckGuideIsFinished(false, multiType.mapcardguide2)
      if isNotConfig then
        isSkipSelect = true
      elseif isFinish then
        isSkipSelect = true
      end
    end
    if isSkipSelect then
      GetInst("GuideStatus"):SetUnlockMultiTab(nil)
    end
  end
end

function MainV2LobbyCtrl:doEnterLobby(isFirstEnter, params)
  MainLobbyMgr:SetLobbyStatus(G_LobbyStatus.ReadyEnter)
  _DebugV2LobbyLog("[doEnterLobby]isFirstEnter=", isFirstEnter or false, ",params=", params)
  if EnableSmallPkg() then
    self.view:ShowDownloadAnim(false)
    ModuleResMgr:OnEnterLobby()
    self.view:updateDisplay({
      downloadTipsStatus = ModuleResMgr:HasUpdate() and 1 or 0
    })
  end
  if isFirstEnter then
    MainV2RoleMgr:OnEnter(true)
    threadpool:work(function()
      threadpool:wait(0)
      WWW_update_self_profile()
      print("[\232\167\146\232\137\178\230\168\161\229\158\139]\229\136\157\229\167\139\229\140\150\232\163\133\230\137\174\228\191\161\230\129\175")
      GetInst("ShopConfig"):CheckFreeBagConfig(ns_ma.skin_freegift, "skin_freegift")
      GetInst("ShopConfig"):CheckFreeBagConfig(ns_ma.advert_freegift, "advert_freegift")
      GetInst("ShopDataManager"):InitSkinSeatInfos_Wear()
      GetInst("ShopDataManager"):UpdatePlayerUsingSeatInfo()
    end)
    GetInst("GuideStatus"):InitSceneUIStatus()
    self:doGuideDisplayUI()
  else
    MainV2RoleMgr:OnEnter(false)
  end
  self:SetEnableClick("doOpenUI", false)
  if isFristEnter then
    standReportEvent("9999", "tech_main_page", "", "page_active")
    ReportEventToAppsFlyerEx("9999", "tech_main_page", "", "page_active", nil, true)
    TechRecordUtils.RecordResp("9999", ETechRecordType.Lobby_Enter, ETechRecordCode.OK)
    self.hasReqConfig = false
  end
  self:getView():updateVersion()
  self:updateMultiLobbyTab()
  self:getView():setNickName(AccountManager:getNickName())
  self:getView():setUin(AccountManager:getUin())
  local displayLobbyEnter = false
  local uiAttribute = self.model:getUIAttribute(G_V2LobbyConstants.EUIType.MainLobby)
  if uiAttribute then
    displayLobbyEnter = uiAttribute.displayLobbyEnter or false
  end
  local guide_condition = GetInst("GuideCondition")
  local guide_config = GetInst("GuideConfig")
  if guide_condition and guide_config and not guide_config:IsUseOldConfig() then
    guide_condition:SetViewPageTimes(GuidePage.HomePage)
  end
  
  local function onEnterFinish(_params)
    self:SetEnableClick("doOpenUI", true)
    _DebugV2LobbyLog("[doEnterLobby]\229\155\158\232\176\131\229\174\140\230\136\144")
    if isFristEnter then
      threadpool:work(function()
        threadpool:wait(0.5)
        threadpool:wait(0)
        self:onFirstTimeEnter(_params)
      end)
    else
    end
    self:onEnterLobby(_params)
    if _params.callback then
      _params.callback()
    end
  end
  
  if displayLobbyEnter then
    self.view:updateDisplay({
      isEnter = displayLobbyEnter,
      params = params,
      callback = onEnterFinish
    })
  else
    onEnterFinish(params)
  end
  self:standReportPageShowEvent()
end

function MainV2LobbyCtrl:standReportPageShowEvent()
  local standData = {standby1 = nil, standby2 = nil}
  
  local function getStandbyDataByName(nameTable)
    local showBtnName = {}
    for i, v in ipairs(nameTable) do
      local btn = self.view:getBtn(v)
      if btn and btn:isVisible() then
        table.insert(showBtnName, v)
      end
    end
    return table.concat(showBtnName, "#")
  end
  
  local topBtns = self:getModel():getSubModule1Btns()
  standData.standby1 = getStandbyDataByName(topBtns)
  local bottomBtns = {"Shop", "Friend"}
  standData.standby2 = getStandbyDataByName(bottomBtns)
  standReportEvent("9999", "HOME_PAGE_INFO", "-", "view", standData)
end

function MainV2LobbyCtrl:doExitLobby(params)
  _DebugV2LobbyLog("\233\154\144\232\151\143minilobby")
  MainLobbyMgr:SetLobbyStatus(G_LobbyStatus.ReadyExit)
end

function MainV2LobbyCtrl:getLobbyUIMapper()
  return self:getModel():getLobbyUIMapper()
end

function MainV2LobbyCtrl:doOpenUI(uiType, params)
  if not self:IsEnableClick("doOpenUI") then
    _DebugV2LobbyLog("[doOpenUI]\230\146\173\230\148\190\229\138\168\231\148\187\228\184\173\239\188\140\231\166\129\230\173\162\230\137\147\229\188\128\229\133\182\228\187\150UI")
    return
  end
  self:SetEnableClick("doOpenUI", false)
  local displayLobbyExit = false
  local uiAttribute = self.model:getUIAttribute(uiType)
  if uiAttribute then
    displayLobbyExit = uiAttribute.displayLobbyExit or false
  else
  end
  _DebugV2LobbyLog("[doOpenUI]\230\137\147\229\188\128UI uiType=", uiType, ",displayLobbyExit=", displayLobbyExit)
  if self:onGuideHook(uiType, params) then
    return
  end
  if self:onOtherUIHook(uiType, params) then
    return
  end
  
  local function onEnterFinish(_params)
    self:SetEnableClick("doOpenUI", true)
    if self:onPlayFinishedHook(uiType, _params) then
      if self.activityBarCtrl then
        self.activityBarCtrl:doOpenActivity(uiType, params)
      end
    else
      local isExit = true
      if uiAttribute and uiAttribute.jumpTo then
        uiAttribute.jumpTo(_params)
        if isExit then
          self:onExitLobby()
        end
        if uiAttribute.SceneJumpWatcher then
          self:startSceneJumpWatcher(uiAttribute.SceneJumpWatcher)
        end
      else
        _DebugV2LobbyLog("error \231\188\186\229\176\145\230\142\165\229\143\163", uiType)
      end
    end
  end
  
  self:doExitLobby()
  if displayLobbyExit then
    self.view:updateDisplay({
      isExit = displayLobbyExit,
      params = params,
      callback = onEnterFinish
    })
  else
    onEnterFinish(params)
  end
end

function MainV2LobbyCtrl:IsGotoMyWorld()
  return self.isGotoMyWorld
end

function MainV2LobbyCtrl:onGuideHook(uiType, params)
  self.isGotoMyWorld = false
  local isAllFinish = GetInst("MiniUIGuideMgr"):CheckGuideIsFinished()
  if isAllFinish then
    GetInst("GuideStatus"):SetUnlockMultiTab(nil)
    return false
  end
  local flag = GetInst("GuideStatus"):GetSceneUIStatusFlag()
  if flag and flag == 1 and (uiType == G_V2LobbyConstants.EUIType.Survival or uiType == G_V2LobbyConstants.EUIType.MultiPlayer or uiType == G_V2LobbyConstants.EUIType.MoreGame) and GetInst("GuideStatus"):GetSceneUIStatus(uiType) ~= 1 then
    DebugGuideLog("[MainV2LobbyCtrl][onGuideHook]\230\139\166\230\136\170=YES \232\175\165\230\140\137\233\146\174\232\162\171\233\148\129\228\189\143\228\186\134")
    ShowGameTips(GetS(55460), 3)
    return true
  end
  local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
  if not curGuideData then
    DebugGuideLog("[MainV2LobbyCtrl][onGuideHook]\230\139\166\230\136\170=NO \229\189\147\229\137\141\230\178\161\230\156\137\229\188\149\229\175\188\229\156\168\230\137\167\232\161\140")
    return false
  end
  DebugGuideLog("[MainV2LobbyCtrl][onGuideHook]uiType=", uiType, ", GuideId=", curGuideData.GuideId)
  if uiType == G_V2LobbyConstants.EUIType.Survival then
    if curGuideData.GuideId == EGuideId.Lobby_Focus_Archive_V2 then
      if curGuideData.meta.type == "gotomyworld" then
        local tb = {}
        tb.standby1 = curGuideData.meta.type
        local guideReport = GetInst("GuideReport")
        tb.standby2 = curGuideData.stepIndex
        guideReport:ReportData("Next", "click", tb)
      end
      DebugGuideLog("[MainV2LobbyCtrl][onGuideHook]\230\139\166\230\136\170=NO \229\174\140\230\136\144\230\140\135\229\144\145\229\173\152\230\161\163\233\135\141\229\191\131\229\188\149\229\175\188")
      
      local function onFinish()
        self.isGotoMyWorld = true
        GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
          SceneId = EGuideScene.Lobby
        })
      end
      
      SetEnterMainMenuBy("standalone")
      if curGuideData.param and curGuideData.param.jupmtype and curGuideData.param.jupmtype == 1 then
        GetInst("ReportPathMgr"):SetSceneId(4)
        GuideEnterAdvMap({
          type = 1,
          entrance = EEntrance.Single_to_SingleGame,
          OnFinish = onFinish
        })
        self:SetEnableClick("doOpenUI", false)
        return true
      else
        onFinish()
      end
      return false
    end
  elseif uiType == G_V2LobbyConstants.EUIType.MultiPlayer then
    if curGuideData.GuideId == EGuideId.Lobby_Focus_Multi_V2 then
      if curGuideData.meta.type == "gotomultiplaylobby" then
        local tb = {}
        tb.standby1 = curGuideData.meta.type
        local guideReport = GetInst("GuideReport")
        tb.standby2 = curGuideData.stepIndex
        guideReport:ReportData("Next", "click", tb)
      end
      DebugGuideLog("[MainV2LobbyCtrl][onGuideHook]\230\139\166\230\136\170=NO \229\174\140\230\136\144\230\140\135\229\144\145\232\129\148\230\156\186\229\164\167\229\142\133\229\188\149\229\175\188")
      GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
        SceneId = EGuideScene.Lobby
      })
      return false
    end
  elseif uiType == G_V2LobbyConstants.EUIType.MoreGame and curGuideData.GuideId == EGuideId.Lobby_Focus_Moregame_V2 then
    if curGuideData.meta.type == "gotomoreworlds" then
      local tb = {}
      tb.standby1 = curGuideData.meta.type
      local guideReport = GetInst("GuideReport")
      tb.standby2 = curGuideData.stepIndex
      guideReport:ReportData("Next", "click", tb)
    end
    DebugGuideLog("[MainV2LobbyCtrl][onGuideHook]\230\139\166\230\136\170=NO \229\174\140\230\136\144\230\140\135\229\144\145\230\155\180\229\164\154\230\184\184\230\136\143\229\188\149\229\175\188")
    GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
      SceneId = EGuideScene.Lobby
    })
    return false
  end
  return false
end

function MainV2LobbyCtrl:onOtherUIHook(uiType, params)
  if GetInst("MainV2Config"):isUseMainV2Module(uiType) and uiType == G_V2LobbyConstants.EUIType.MultiPlayer and not GetInst("GameHallDataManager") then
    DebugGuideLog("\230\139\166\230\136\170=YES \232\129\148\230\156\186\229\164\167\229\142\133\230\149\176\230\141\174\230\156\170\229\135\134\229\164\135\229\165\189")
    return true
  end
  return false
end

function MainV2LobbyCtrl:onPlayFinishedHook(uiType, params)
  if G_V2LobbyConstants.ActivityBarHook[uiType] then
    _DebugV2LobbyLog("[onPlayFinishedHook]uiType=", uiType, ",params=", params)
    return true
  end
  return false
end

function MainV2LobbyCtrl:setHeadIconFrame(frameId)
  print("[\232\174\190\231\189\174\229\164\180\229\131\143\230\161\134-\233\166\150\233\161\181]\230\155\180\230\150\176 frameId=", frameId, gDebugTraceback())
  self:getView():setHeadIconFrame(HeadFrameCtrl:getTexPath(frameId))
end

function MainV2LobbyCtrl:getHeadIcon()
  return self:getView():getHeadIcon()
end

function MainV2LobbyCtrl:blockAllUI(enable)
  _DebugV2LobbyLog("[blockAllUI]enable=", enable)
  self:getView():setUIEnable(not enable, G_V2LobbyConstants.EUIType)
end

function MainV2LobbyCtrl:onPageClose(eventName, param)
  if not GetInst("MainV2Config"):isUseMainV2() then
    return
  end
  if GameEnum.eEvent.ePageClose ~= eventName or not param then
    return
  end
  local pageName = param.pageName
  if not pageName then
    return
  end
  local fromType
  if "WholeCreateMainView" == pageName then
    fromType = G_V2LobbyConstants.EUIType.Vote
  elseif "PlayerExhibitionCenterExt" == pageName then
    if param.openFrom and param.openFrom == "MainV2Lobby" then
      fromType = G_V2LobbyConstants.EUIType.Profile
    end
  elseif "ShopCtrl" == pageName then
    fromType = G_V2LobbyConstants.EUIType.Shop
  elseif "NewBattlePassCtrl" == pageName then
    fromType = G_V2LobbyConstants.EUIType.BP
    ShowMiniLobby(false, {from = fromType})
    return
  elseif "miniworks" == pageName then
    fromType = G_V2LobbyConstants.EUIType.MoreGame
    ShowMiniLobby(false, {from = fromType})
    return
  elseif "PlayerCenter" == pageName then
    fromType = G_V2LobbyConstants.EUIType.Profile
  end
  if fromType and MainLobbyMgr:GetLobbyStatus() ~= G_LobbyStatus.ReadyEnter then
    self:doEnterLobby(false, {from = fromType})
  end
end

function MainV2LobbyCtrl:getModel()
  return self.model
end

function MainV2LobbyCtrl:getView()
  return self.view
end

function MainV2LobbyCtrl:onShow(node)
  _DebugV2LobbyLog("[onShow]")
  GetInst("eventMgr"):register(GameEnum.eEvent.ePageClose, self.onPageClose, self)
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    local mainLobbyUI = MainLobbyMgr:GetLobbyUI()
    if mainLobbyUI then
      mainLobbyUI:updateDisplay({isUpdateProperty = true})
    end
  end)
  SubscribeGameEvent(nil, GameEventType.MiniBeanChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniBeanChange, context)
    arg1 = GameEventType.MiniBeanChange
    local mainLobbyUI = MainLobbyMgr:GetLobbyUI()
    if mainLobbyUI then
      mainLobbyUI:updateDisplay({isUpdateProperty = true})
    end
  end)
  if self.firstShowTime and self.firstShowTime > 0 then
    threadpool:work(function()
      threadpool:wait(0)
      local showLobbyDuration = os.time() - self.firstShowTime
      standReportEvent("9999", "tech_main_page", "", "page_show", {
        standby1 = {sec_dur = showLobbyDuration}
      })
      TechRecordUtils.RecordResp("9999", ETechRecordType.Lobby_Load_Over, ETechRecordCode.OK)
      self.firstShowTime = -1
      if ad_data_new.allSenceIdList then
        ad_data_new.getAdInfoBySence(ad_data_new.allSenceIdList.minilobby)
        if GetClientInfo():isApple() then
          ad_data_new.getAdInfoBySence(ad_data_new.allSenceIdList.h5)
        end
      end
    end)
  end
  self:updateEnterVisible()
end

function MainV2LobbyCtrl:onHide()
  _DebugV2LobbyLog("[onHide]")
  GetInst("eventMgr"):unRegister(GameEnum.eEvent.ePageClose, self.onPageClose, self)
  MainV2RoleMgr:OnExit()
  self:stopSceneJumpWatcher()
end

function MainV2LobbyCtrl:initLobbyTasks()
  _DebugV2LobbyLog("\232\175\183\230\177\130\233\133\141\231\189\174[initLobbyTasks]")
  g_DelayedTaskMgr:PushTask(ReqGoogleGoodsLocalPrice, "ReqGoogleGoodsLocalPrice", g_DelayedTaskMgr.highTaskPriority)
  g_DelayedTaskMgr:PushTask(MinilobbyFrameShowCountStatics, "MinilobbyFrameShowCountStatics", g_DelayedTaskMgr.highTaskPriority)
  g_DelayedTaskMgr:PushTask(function()
    ShopInit()
    self:onMiniLobbyTopGiftShow()
    self:onMiniPointBtnShow()
  end, "ShopInit", g_DelayedTaskMgr.highTaskPriority)
  g_DelayedTaskMgr:PushTask(ReqAdvertUserTagOnMinilobbyShow, "ReqAdvertUserTagOnMinilobbyShow")
  g_DelayedTaskMgr:PushTask(RefreshActivityAllIcons, "RefreshActivityAllIcons")
  g_DelayedTaskMgr:PushTask(MinilobbyFrame_UpdateActivityBtn, "MinilobbyFrame_UpdateActivityBtn")
  g_DelayedTaskMgr:PushTask(function()
    GetClientInfo():loadDeveloerInfo()
  end, "loadDeveloerInfo", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(MinilobbyFrame_CheckForShop, "MinilobbyFrame_CheckForShop")
  g_DelayedTaskMgr:PushTask(MinilobbyFrame_CheckBirthSelect, "MinilobbyFrame_CheckBirthSelect")
  g_DelayedTaskMgr:PushTask(WWW_file_rent_advert_config, "WWW_file_rent_advert_config")
  print("\230\181\139\232\175\149deeplink GameEnum=", GameEnum.eModuleSwitch)
  print("\230\181\139\232\175\149deeplink ClientMgr=", ClientMgr)
  print("\230\181\139\232\175\149deeplink ClientMgr.getSchemeJson=", GetClientInfo().getSchemeJson)
  if GameEnum.eModuleSwitch.eNewDeepLinkJump then
    local jsonstr = GetClientInfo():getSchemeJson()
    local link = JSON:decode(jsonstr)
    if GetInst("jumpMgr"):getParseDeepLinkParam(link) then
      GetInst("jumpMgr"):reportReferrer(link)
      GetInst("jumpMgr"):parseDeepLink(link)
    end
    GetInst("jumpMgr"):tryExecuteDeepLinkOnLobbyShow()
  end
  g_DelayedTaskMgr:PushTask(MiniLobbyFrame_ReqFirstRechargeStatus, "MiniLobbyFrame_ReqFirstRechargeStatus")
  TechRecordUtils.RecordResp("9999", ETechRecordType.Lobby_Page_Show, ETechRecordCode.OK, nil, nil, {request_id = request_id})
  g_DelayedTaskMgr:PushTask(MinilobbyFrameShowDurationStatics, "MinilobbyFrameShowDurationStatics", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(NewBattlePass_CheckIsUpgradeCanShow, "NewBattlePass_CheckIsUpgradeCanShow")
  g_DelayedTaskMgr:PushTask(CheckMobileH5CacheOnFree, "CheckMobileH5CacheOnFree", g_DelayedTaskMgr.lowTaskPriority)
  InitMiniLobbyEventMgr()
end

function MainV2LobbyCtrl:lockAllBtn()
end

function MainV2LobbyCtrl:updateDisplay(displayData)
  if self.view then
    self.view:updateDisplay(displayData)
  end
end

function MainV2LobbyCtrl:onGuideFocus(enable, guideStepData)
  if not enable then
    _DebugV2LobbyLog("[onGuideFocus]\233\154\144\232\151\143\232\167\163\233\148\129\233\129\174")
    self:getView():updateDisplay({isGuide = true, isFocus = false})
    return
  end
  local guideId = guideStepData.GuideId
  _DebugV2LobbyLog("[onGuideFocus]\230\148\185\229\143\152\232\167\163\233\148\129\233\129\174\231\189\169 guideId=", guideId)
  if guideId == EGuideId.Lobby_Focus_Archive_V2 then
    self:getView():updateDisplay({
      isGuide = true,
      target = G_V2LobbyConstants.EUIType.Survival,
      isFocus = true
    })
  elseif guideId == EGuideId.Lobby_Focus_Multi_V2 then
    self:getView():updateDisplay({
      isGuide = true,
      target = G_V2LobbyConstants.EUIType.MultiPlayer,
      isFocus = true
    })
  elseif guideId == EGuideId.Lobby_Focus_Moregame_V2 then
    self:getView():updateDisplay({
      isGuide = true,
      target = G_V2LobbyConstants.EUIType.MoreGame,
      isFocus = true
    })
  end
end

function MainV2LobbyCtrl:appearLobbyUI(enable, uiType)
  DebugGuideLog("\229\164\167\229\142\133\232\167\163\233\148\129UI enable=", enable, ",uiType=", uiType)
  self:getView():updateDisplay({
    isDisplay = enable,
    uiType = uiType,
    isDisplayUI = true
  })
  if enable and uiType == G_V2LobbyConstants.EUIType.ActivityBar then
    self.enableReqConfig = true
    _DebugV2LobbyLog("\232\175\183\230\177\130\229\149\134\229\159\142\230\149\176\230\141\174 from init")
    ShopInit()
  end
end

function MainV2LobbyCtrl:onHideGuide()
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
    if curGuideData.GuideId == EGuideId.Lobby_Focus_Archive_V2 or curGuideData.GuideId == EGuideId.Lobby_Focus_Moregame_V2 or curGuideData.GuideId == EGuideId.Lobby_Focus_Multi_V2 then
      self:onGuideFocus(false, curGuideData)
    end
    GetInst("MiniUIGuideMgr"):DisplayGuide(false, true)
  end
end

function MainV2LobbyCtrl:onShowGuide()
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
    if curGuideData.GuideId == EGuideId.Lobby_Focus_Archive_V2 or curGuideData.GuideId == EGuideId.Lobby_Focus_Moregame_V2 or curGuideData.GuideId == EGuideId.Lobby_Focus_Multi_V2 then
      self:onGuideFocus(true, curGuideData)
    end
    GetInst("MiniUIGuideMgr"):DisplayGuide(true, true)
  end
end

function MainV2LobbyCtrl:updateEnterVisible()
  local showSocialHall = GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.SocialHall)
  showSocialHall = true
  _DebugV2LobbyLog("updateEnterVisible showSocialHall", showSocialHall)
  self.view:setMainButtonVisible(G_V2LobbyConstants.EUIType.SocialHall, showSocialHall)
end

function MainV2LobbyCtrl:startSceneJumpWatcher(cfg)
  local timeCount = 0
  local emptyTime = 0
  print("sceneJumpWatcher startSceneJumpWatcher:")
  self:stopSceneJumpWatcher()
  self.sceneJumpWatcher = GetInst("MiniUIScheduler"):regPrivate(self.rootNode, function()
    timeCount = timeCount + 1
    local currentMainUITransformStatus = self.view:getUIMoveTransformStatus()
    print("sceneJumpWatcher currentMainUITransformStatus:", currentMainUITransformStatus, timeCount)
    if currentMainUITransformStatus == self.define.MainUITransformStatus.Normal then
      self:stopSceneJumpWatcher()
    elseif currentMainUITransformStatus == self.define.MainUITransformStatus.Empty then
      emptyTime = emptyTime + 1
      if cfg.ErrCheckFn and cfg.ErrCheckFn(emptyTime) then
        self:openSocialHallFailDeal()
        self:stopSceneJumpWatcher()
      end
    elseif currentMainUITransformStatus == self.define.MainUITransformStatus.Leaving then
    elseif currentMainUITransformStatus == self.define.MainUITransformStatus.Enter then
    end
    if not GetInst("MiniUIManager"):IsShown("MainV2LobbyCtrl") or timeCount > cfg.maxTime then
      self:stopSceneJumpWatcher()
    end
  end, 1, 120, 1)
end

function MainV2LobbyCtrl:openSocialHallFailDeal()
  local attribute = self.model:getUIAttribute(G_V2LobbyConstants.EUIType.MainLobby)
  print("sceneJumpWatcher MainLobbyJumpUtils:openSocialHallFailDeal:")
  self.view:updateDisplay({
    isEnter = attribute.displayLobbyEnter,
    params = nil,
    callback = nil
  })
end

function MainV2LobbyCtrl:stopSceneJumpWatcher()
  print("sceneJumpWatcher stopSceneJumpWatcher:")
  if self.sceneJumpWatcher then
    GetInst("MiniUIScheduler"):unreg(self.sceneJumpWatcher)
    self.sceneJumpWatcher = nil
  end
end

function MainV2LobbyCtrl:mainUITransformIsEmpty()
  local currentMainUITransformStatus = self.view:getUIMoveTransformStatus()
  return currentMainUITransformStatus == self.define.MainUITransformStatus.Empty
end

function MainV2LobbyCtrl:onRemove()
  _DebugV2LobbyLog("\233\148\128\230\175\129\229\164\167\229\142\133")
  MainV2RoleMgr:OnClear()
  if self.activityBarCtrl then
    self.activityBarCtrl:onRemove()
  end
  self:removeRedDotListeners()
  self:clearHeadIcon()
  self:onHide()
  MainLobbyMgr:SetLobbyStatus(G_LobbyStatus.Destroy)
end

function MainV2LobbyCtrl:removeRedDotListeners()
  if self.mRedDotListenerKeys then
    for mergeType, key in pairs(self.mRedDotListenerKeys) do
      NewRedDotMgr:UnRegMergeRedDotRefresh(mergeType, key)
    end
  end
  self.mRedDotListenerKeys = {}
end

function MainV2LobbyCtrl:addRedDotListeners()
  self:removeRedDotListeners()
  local E_MergeDataType = NewRedDotConst.E_MergeDataType
  self.mRedDotUIDict = {}
  self.mRedDotUIDict[E_MergeDataType.LobbyProfile] = G_V2LobbyConstants.EUIType.Profile
  self.mRedDotUIDict[E_MergeDataType.LobbyShop] = G_V2LobbyConstants.EUIType.Shop
  self.mRedDotUIDict[E_MergeDataType.LobbyBp] = G_V2LobbyConstants.EUIType.BP
  self.mRedDotUIDict[E_MergeDataType.LobbyWelfare] = G_V2LobbyConstants.EUIType.Welfare
  self.mRedDotUIDict[E_MergeDataType.LobbySurvival] = G_V2LobbyConstants.EUIType.Survival
  self.mRedDotUIDict[E_MergeDataType.LobbyMultiPlayer] = G_V2LobbyConstants.EUIType.MultiPlayer
  self.mRedDotUIDict[E_MergeDataType.LobbyMoreGame] = G_V2LobbyConstants.EUIType.MoreGame
  self.mRedDotUIDict[E_MergeDataType.LobbySocialHall] = G_V2LobbyConstants.EUIType.SocialHall
  self.mRedDotUIDict[E_MergeDataType.LobbyFriend] = G_V2LobbyConstants.EUIType.Friend
  self.mRedDotUIDict[E_MergeDataType.LobbyMsgCenter] = G_V2LobbyConstants.EUIType.Email
  for _mergeType, _ in pairs(self.mRedDotUIDict) do
    local listenerKey = NewRedDotMgr:RegMergeRedDotRefresh(_mergeType, cc.handler(self, self.onUpdateRedDot))
    self.mRedDotListenerKeys[_mergeType] = listenerKey
  end
end

function MainV2LobbyCtrl:getUIAttribute(uiType)
  return self.model:getUIAttribute(uiType)
end

function MainV2LobbyCtrl:setCustomHeadIcon(headPath)
  local headIcon = self:getHeadIcon()
  if not headIcon then
    return
  end
  if not headPath or headPath == "" then
    return
  end
  if not gFunc_isStdioFileExist(headPath) then
    self:downloadHeadOrSetHeadTex(headPath, cc.handler(self, self.setCustomHeadIcon))
    return
  end
  local isRemoteUrl = string.find(headPath, "http://") ~= nil
  if not isRemoteUrl then
    print("[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]\232\174\190\231\189\174\232\135\170\229\174\154\228\185\137\229\164\180\229\131\143 headPath=", headPath, ",savePath=", self.model:getCustomHeadIconPath(), gDebugTraceback())
    headIcon:setIcon(headPath)
    self:updateCustomHeadIconPath(headPath)
  end
end

function MainV2LobbyCtrl:hasCustomHeadIcon(path)
  if not path or type(path) ~= "string" then
    return false
  end
  return true
end

function MainV2LobbyCtrl:updateCustomHeadIconPath(path)
  local isRemoteUrl = false
  if not path then
    isRemoteUrl = string.find(path, "http://") ~= nil
  end
  if not isRemoteUrl then
    self.model:setCustomHeadIconPath(path)
  end
end

function MainV2LobbyCtrl:refreshPlayer(profile)
  if not profile or profile.uin ~= AccountManager:getUin() then
    print("[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]\229\136\183\230\150\176\231\148\168\230\136\183\229\164\177\232\180\165 uin\228\184\141\228\184\128\232\135\180")
    return
  end
  self:updateHeadFrameIcon(profile)
  if not profile.header or not profile.header.url then
    print("[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]\229\136\183\230\150\176\231\148\168\230\136\183\229\164\177\232\180\165 url not exist")
    self:updateCustomHeadIconPath("")
    return
  end
  profile.head_checked = profile.header.checked or 0
  if profile.header.checked == 2 then
    print("[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]\229\136\183\230\150\176\231\148\168\230\136\183\229\164\177\232\180\165 \229\174\161\230\160\184\229\164\177\232\180\165")
  else
    self:setCustomHeadIcon(profile.header.url)
  end
end

function MainV2LobbyCtrl:updateHeadIcon(data)
  local headIcon = self:getHeadIcon()
  if not headIcon then
    return
  end
  local headIconPath = self.model:getCustomHeadIconPath()
  if headIconPath and headIconPath ~= "" then
    self:setCustomHeadIcon(headIconPath)
    return
  end
  if data.modelType then
    if data.modelType == E_RoleModelType.Avatar then
      if data.extraType ~= 0 then
        self:setDefaultAvatarIcon()
      elseif data.newSeatInfo then
        self:setAvatarIcon(data.newSeatInfo)
      end
    else
      self:setRoleIcon(data.modelType, data.extraType)
    end
  else
    print("[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]\230\155\180\230\150\176\229\164\180\229\131\143\229\164\177\232\180\165-\233\157\158\230\179\149\231\154\132modelType")
  end
end

function MainV2LobbyCtrl:clearHeadIcon()
  local TAG = "[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]-"
  print(TAG, "\231\167\187\233\153\164\229\164\167\229\142\133-\233\135\138\230\148\190avatar\229\164\180\229\131\143 saveId=", _getAvatarSaveId(_curAvatarSaveId))
  _curAvatarSaveId = _AvatarHeadStartId
  resetHeadUrl()
  _removeAvatarHeadUpdateTimer()
  self:updateCustomHeadIconPath("")
  UIActorBodyManager:releaseAvatarHead()
  UIActorBodyManager:releaseAvatarIcon()
end

function MainV2LobbyCtrl:setAvatarIcon(seatInfo)
  local TAG = "[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]avatar\229\164\180\229\131\143-"
  local headIconPath = self.model:getCustomHeadIconPath()
  if headIconPath and headIconPath ~= "" then
    print(TAG, "\232\135\170\229\174\154\228\185\137\229\164\180\229\131\143\228\188\152\229\133\136\231\186\167\233\171\152\228\186\142avatar \232\191\148\229\155\158")
    self:setCustomHeadIcon(headIconPath)
    return
  end
  print(TAG, "\232\176\131\231\148\168\231\148\159\230\136\144\231\186\185\231\144\134\229\174\154\230\151\182\229\153\168")
  local icon = self:getHeadIcon()
  _waitSetAvatarIcon(icon, seatInfo, _curAvatarSaveId, cc.handler(self, self.onGenerateAvatarTex))
  _curAvatarSaveId = _curAvatarSaveId + 1
end

function MainV2LobbyCtrl:onGenerateAvatarTex()
end

function MainV2LobbyCtrl:setRoleIcon(modelType, extraType)
  local index = GetHeadIconIndex()
  local headPath = "ui/roleicons/" .. index .. ".png"
  local TAG = "[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]-"
  print(TAG, "\232\174\190\231\189\174\233\157\158avatar\229\164\180\229\131\143 headPath=", headPath, ",modelType=", modelType, ",extraType=", extraType)
  local headIcon = self:getHeadIcon()
  headIcon:setIcon(headPath)
end

function MainV2LobbyCtrl:downloadHeadOrSetHeadTex(url, callback)
  local icon = self:getHeadIcon()
  local existPath = getkv(url)
  if existPath and 0 < #existPath and gFunc_isStdioFileExist(existPath) then
    if callback then
      callback(existPath)
    end
  else
    local filePath = g_photo_root .. getHttpUrlLastPart(url) .. "_"
    
    local function downloadFinish(isSuccess)
      if isSuccess then
        print("[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]\228\184\139\232\189\189\229\174\140\230\136\144 filePath=", filePath)
        if callback then
          callback(filePath)
        end
        setkv(url, filePath)
      else
        print("[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]\228\184\139\232\189\189\229\164\177\232\180\165 url=", url)
      end
    end
    
    ns_http.func.downloadPng(url, filePath, nil, nil, downloadFinish)
  end
end

function MainV2LobbyCtrl:setDefaultAvatarIcon()
  local TAG = "[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]\232\174\190\231\189\174\233\187\152\232\174\164avatar\229\164\180\229\131\143-"
  local seatInfo
  local ShopDataManager = GetInst("ShopDataManager")
  seatInfo = {
    skin = {}
  }
  seatInfo.skin[1] = {
    cfg = ShopDataManager:GetSkinPartDefById(2)
  }
  seatInfo.skin[4] = {
    cfg = ShopDataManager:GetSkinPartDefById(3)
  }
  seatInfo.skin[6] = {
    cfg = ShopDataManager:GetSkinPartDefById(4)
  }
  print(TAG, "\228\188\170\233\128\160\233\187\152\232\174\164seatInfo")
  self:setAvatarIcon(seatInfo)
end

function MainV2LobbyCtrl:updateHeadFrameIcon(profile)
  local headFrameId
  if profile and profile.head_frame_id and profile.head_frame_id > 1 then
    headFrameId = profile.head_frame_id
  end
  headFrameId = headFrameId or getkv("head_frame_id") or 1
  self:setHeadIconFrame(headFrameId)
end

function MainV2LobbyCtrl:initActivity()
  local activityAttr = MainLobbyMgr:GetMainUIAttribute(G_V2LobbyConstants.EUIType.MainLobbyActivity)
  local activityCtrl = ClassList[activityAttr.ctrlClass].new()
  local activityModel = ClassList[activityAttr.modelClass].new()
  local activityView = ClassList[activityAttr.viewClass].new()
  activityCtrl.view = activityView
  activityCtrl.model = activityModel
  activityCtrl.constants = activityAttr
  self.activityBarCtrl = activityCtrl
end

function MainV2LobbyCtrl:updateRedDot(dataType, redDotType, redDotNum)
  local uiType = self.mRedDotUIDict[dataType]
  if uiType then
    self.view:updateDisplay({
      isUpdateRedDot = true,
      uiType = uiType,
      redDotNum = redDotNum,
      redDotType = redDotType
    })
  end
end

function _initAvatarHeadUpdateTimer()
  if timer ~= nil then
    return
  end
  timer = MyTimer:new({
    callbackFunc = function()
      _runAvatarHeadUpdateTimer()
    end
  })
  print("[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]\229\136\157\229\167\139\229\140\150avatar\229\164\180\229\131\143\229\136\183\230\150\176\229\174\154\230\151\182\229\153\168")
  timer:change({
    dueType = "millSecond",
    dueTime = 60,
    perType = "millSecond",
    period = 200
  })
end

function _removeAvatarHeadUpdateTimer()
  if timer then
    timer:change()
  end
  timer = nil
end

function _waitSetAvatarIcon(icon, seatInfo, id, callback)
  local TAG = "[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]avatar\231\186\185\231\144\134\231\173\137\229\190\133\231\148\159\230\136\144"
  print(TAG, "saveId=", _getAvatarSaveId(id), gDebugTraceback())
  icon:retain()
  table.insert(timerTask_M, {
    icon = icon,
    seatInfo = seatInfo,
    cid = id,
    callback = callback
  })
end

function _runAvatarHeadUpdateTimer()
  if #timerTask_M < 1 then
    return
  end
  local data = timerTask_M[1]
  _refreshAvatarIcon(data.icon, data.seatInfo, data.cid, data.callback)
  table.remove(timerTask_M, 1)
end

function _getAvatarSaveId(id)
  return "lobby" .. 30000 + id
end

function _refreshAvatarIcon(icon, seatInfo, id, callback)
  local TAG = "[\232\174\190\231\189\174\229\164\180\229\131\143-\233\166\150\233\161\181]avatar\231\186\185\231\144\134-"
  if not seatInfo then
    return
  end
  if not seatInfo.skin then
    return
  end
  local seatInfo = deep_copy_table(seatInfo)
  local tempSkin = deep_copy_table(seatInfo.skin)
  seatInfo.skin = {}
  if tempSkin then
    for k, v in pairs(tempSkin) do
      if next(v) ~= nil then
        table.insert(seatInfo.skin, v)
      end
    end
  end
  if #seatInfo.skin == 0 then
    print(TAG, "\229\189\147\229\137\141\232\163\133\230\137\174\228\191\161\230\129\175\230\152\175\231\169\186\231\154\132\239\188\140\230\173\164\230\172\161\228\184\141\231\148\159\230\136\144\229\164\180\229\131\143")
    return
  end
  local model = UIActorBodyManager:getAvatarHeadBody()
  for i = 1, 10 do
    if i == 2 then
      model:exchangePartFace(0, i, false)
    elseif i == 9 then
    else
      model:hideAvatarPartModel(i)
    end
  end
  model:setBodyType(3)
  local ret1 = model:addAvatarPartModel(2, 1)
  local ret2 = model:addAvatarPartModel(3, 4)
  local ret3 = model:addAvatarPartModel(4, 6)
  local scaleRatio = _checkSkinPartScale(seatInfo)
  if seatInfo.scale then
    seatInfo.scale = seatInfo.scale * scaleRatio
  else
    seatInfo.scale = 1
  end
  local avatarJson = JSON:encode(seatInfo)
  if 1000 < id then
    local oldSaveId = _getAvatarSaveId(id - 1)
    UIActorBodyManager:releaseAvatarHeadBySaveId(oldSaveId)
    UIActorBodyManager:releaseAvatarIconBySaveId(oldSaveId)
    print(TAG, "\233\135\138\230\148\190=", oldSaveId)
  end
  local newSaveId = _getAvatarSaveId(id)
  local _texture = 0
  local u = 0
  local v = 0
  local width = 0
  local height = 0
  local r = 255
  local g = 255
  local b = 255
  _texture, u, v, width, height, r, g, b = UIActorBodyManager:GetAvatarHeadInfo(u, v, width, height, r, g, b, avatarJson, newSaveId)
  print(TAG, "\231\148\159\230\136\144=", newSaveId, ",tex=", _texture, ",width=", width, ",height", height, ",u=", v, ",v=", v, ",avatarJson=", avatarJson)
  icon:setTexture(_texture)
  _logAvartPart(TAG, {skin = tempSkin})
  icon:setAlign(1)
  icon:setVerticalAlign(2)
  icon:setFill(5)
  icon:setColor({
    r = r,
    g = g,
    b = b
  })
  icon:release()
  if callback then
    callback()
  end
end

function _checkSkinPartScale(seatInfo)
  local tryOnSkinParts = seatInfo.skin
  local scaleRatio = 1
  for k, v in pairs(tryOnSkinParts) do
    if v.cfg and v.cfg.ModelID then
      local def = GetInst("ShopDataManager"):GetSkinPartDefById(v.cfg.ModelID)
      if def and def.Resize and tonumber(def.Resize) > 0 and scaleRatio > tonumber(def.Resize) then
        scaleRatio = def.Resize
      end
    end
  end
  return scaleRatio
end
