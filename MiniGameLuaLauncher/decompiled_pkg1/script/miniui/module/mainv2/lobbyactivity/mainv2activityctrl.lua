local MainV2ActivityCtrl = Class("MainV2ActivityCtrl")
F12_RELOAD("MainV2ActivityCtrl")

local function _DebugV2LobbyLog(...)
  DebugV2LobbyLog("MainV2ActivityCtrl", ...)
end

function MainV2ActivityCtrl:init(_param)
  _DebugV2LobbyLog("[init]_param=", _param)
  if not self.rootNode then
    return
  end
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.model.owner = self
  self.model:init(_param)
  self.view:init(_param)
  self.isReqFistEnterLobby = false
  self.mActivityRedDotDict = {}
  self.mActivityRedDotDict[NewRedDotConst.E_DataType.BaoKuPush] = 28
  self.mActivityRedDotDict[NewRedDotConst.E_DataType.RechargePush] = 1085
  self.mActivityRedDotDict[NewRedDotConst.E_DataType.MisiraPush] = 1095
  self.mActivityRedDotDict[NewRedDotConst.E_DataType.PuzzlePush] = 1091
  self.mActivityRedDotDict[NewRedDotConst.E_DataType.CompetitionPush] = 1082
  self.mActivityRedDotDict[NewRedDotConst.E_DataType.H5CompetitionPush] = 10005
  self.mActivityRedDotDict[NewRedDotConst.E_DataType.PvpPush] = 27
  self.mActivityRedDotDict[NewRedDotConst.E_DataType.WelfarePush] = 3
  self.mActivityRedDotDict[NewRedDotConst.E_DataType.BpPush] = 10003
  self.mActivityRedDotDict[NewRedDotConst.E_DataType.DuanZaoTaiPush] = 1090
  self:addRedDotListeners()
end

function MainV2ActivityCtrl:addRedDotListeners()
  self.mActivityUIRedDotDict = {}
  self.mActivityUIRedDotDict[NewRedDotConst.E_MergeDataType.LobbyBaoKu] = 28
  self.mActivityUIRedDotDict[NewRedDotConst.E_MergeDataType.LobbyRecharge] = 1085
  self.mActivityUIRedDotDict[NewRedDotConst.E_MergeDataType.LobbyMisira] = 1095
  self.mActivityUIRedDotDict[NewRedDotConst.E_MergeDataType.LobbyPuzzle] = 1091
  self.mActivityUIRedDotDict[NewRedDotConst.E_MergeDataType.LobbyCompetition] = 1082
  self.mActivityUIRedDotDict[NewRedDotConst.E_MergeDataType.LobbyH5Competion] = 10005
  self.mActivityUIRedDotDict[NewRedDotConst.E_MergeDataType.LobbyPvp] = 27
  self.mActivityUIRedDotDict[NewRedDotConst.E_MergeDataType.LobbyWelfare] = 3
  self.mActivityUIRedDotDict[NewRedDotConst.E_MergeDataType.LobbyBp] = 10003
  self.mActivityUIRedDotDict[NewRedDotConst.E_MergeDataType.LobbyDuanZaoTai] = 1090
  self.mRedDotListenerKeys = {}
  for mergeType, activityId in pairs(self.mActivityUIRedDotDict) do
    local redDotKey = NewRedDotMgr:RegMergeRedDotRefresh(mergeType, cc.handler(self, self.onUpdateRedDot))
    self.mRedDotListenerKeys[mergeType] = redDotKey
  end
end

function MainV2ActivityCtrl:removeRedDotListeners()
  for dataType, key in pairs(self.mRedDotListenerKeys) do
    NewRedDotMgr:UnRegRedDotRefresh(dataType, key)
  end
end

function MainV2ActivityCtrl:onUpdateRedDot(uiType, redDotType, redDotNum)
  local activityId = self.mActivityUIRedDotDict[uiType]
  if not activityId then
    return
  end
  self.view:updateRedDot(activityId, redDotType, redDotNum)
end

function MainV2ActivityCtrl:onEnterLobby()
  if not CanViewMarketActivityMgr.taskCfg or #CanViewMarketActivityMgr.taskCfg == 0 then
    CanViewMarketActivityMgr:PullMsg()
  end
end

function MainV2ActivityCtrl:firstEnterLobby()
  if self.isReqFistEnterLobby then
    return
  end
  self.isReqFistEnterLobby = true
  self:registerEvent()
  threadpool:work(function()
    UpdateBottomBtnState()
    self:updateActivity()
  end)
  self.firstEnterLobbyTime = os.time()
end

function MainV2ActivityCtrl:onExitLobby()
  self:getView():hideActivityBarNow()
  self:unRegisterEvent()
  self.isReqFistEnterLobby = false
end

function MainV2ActivityCtrl:InitClickEvent()
end

function MainV2ActivityCtrl:bindRoot(owner, rootNode)
  self.rootNode = rootNode or owner:getView().rootNode
  self.owner = owner
end

function MainV2ActivityCtrl:doOpenUI(uiType, params)
  self.owner:doOpenUI(uiType, params)
end

function MainV2ActivityCtrl:doOpenActivity(uiType, _params)
  _DebugV2LobbyLog("[doOpenActivity]\230\137\147\229\188\128\230\180\187\229\138\168 uiType=", uiType, ",_params=", _params)
  if self.clickEvent[uiType] then
    self.clickEvent[uiType](self, _params)
  end
end

function MainV2ActivityCtrl:RefreshNoviceTask()
  local isDisplay = GetInst("UserTaskDataManager"):IsOpenNewNoviceTask()
  self.model:SetNoviceTaskShow(isDisplay)
end

function MainV2ActivityCtrl:RefreshComeBack(isCallBy)
  if not strongPopCheckCanPop:GetPopViewOk() then
    return
  end
  local isShowBtn = false
  local oldcomeback_status = GetInst("ComeBackSysConfig"):GetCfgByKey("comeback_status")
  local newComeBackRes = GetInst("UserTaskDataManager").NewComeBackMissions
  if newComeBackRes and newComeBackRes.msg then
    if newComeBackRes.msg.old_or_new then
      self:displayNewComeBack(isCallBy)
      isShowBtn = true
    elseif oldcomeback_status then
      self:displayOldComeBack(isCallBy)
      isShowBtn = true
    end
  end
  self.model:SetComeBackShow(isShowBtn)
end

function MainV2ActivityCtrl:RefreshAccountBind()
end

function MainV2ActivityCtrl.openTotalMatch(params)
  DebugV2LobbyLog("\230\137\147\229\188\128H5\232\181\155\228\186\139")
  local redPoint = getglobal("MiniLobbyFrameBottomMatchRedTag")
  local bShown = redPoint and redPoint:IsShown()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyMatchBtn")
  MiniLobbyStandReportRedPointEvent("MINI_HOMEPAGE_BOTTOM_1", "Competition", "click", bShown)
  JumpToMatch()
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.H5CompetitionPush)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.H5CompetitionPush, true)
end

function MainV2ActivityCtrl.openBP()
  threadpool:work(function()
    if not GetInst("UIManager"):CheckUINeedPkg("NewBattlePass") then
      return
    end
    _DebugV2LobbyLog("\230\137\147\229\188\128\230\130\166\228\186\171\229\141\161")
    GetInst("MinilobbyPupTextMgr"):OnTipsHide("BattlePassTextTip")
    JumpToBattlePass(true)
    statisticsGameEvent(701, "%s", "OnClick", "%lls", "BattllePassBtn")
    local param = 0
    standReportEvent(9999, "MINI_HOMEPAGE_BOTTOM_1", "BattlePass", "click", {standby1 = param})
    if getglobal("NewBattlePass"):IsShown() then
      HideMiniLobby()
    end
  end)
end

function MainV2ActivityCtrl.openEmailBinding()
  _DebugV2LobbyLog("\230\137\147\229\188\128\232\180\166\229\143\183\231\187\145\229\174\154")
  threadpool:work(function()
    DebugV2LobbyLog("[EmailBindingAwardGetBottomRedState]EmailBindingAwardClass.maid=", EmailBindingAwardClass.maid)
    DebugV2LobbyLog("[EmailBindingAwardGetBottomRedState]welfare_config=", ns_ma.welfare_config)
    ShowEmailBindingAwardFrame(true)
    local param1 = EmailBindingAwardGetBottomRedState()
    standReportEvent("9999", "MINI_HOMEPAGE_BOTTOM_1", "AccSafe", "click", {standby2 = param1})
  end)
end

function MainV2ActivityCtrl:CheckNovitaskPop()
  if self.model:GetNoviceTaskShow() then
    return true
  end
  return false
end

function MainV2ActivityCtrl:openNoviceTask(params)
  _DebugV2LobbyLog("\230\137\147\229\188\128\230\150\176\230\137\139\228\187\187\229\138\161")
  if GetInst("UserTaskDataManager").data.NewNoviceTaskData.notice_flag == 0 then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_universe",
      "miniui/miniworld/newNoviceTask",
      "miniui/miniworld/c_newNoviceTask"
    })
    GetInst("MiniUIManager"):OpenUI("skin_try_on", "miniui/miniworld/newNoviceTask", "skin_try_onAutoGen")
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_universe",
    "miniui/miniworld/newNoviceTask",
    "miniui/miniworld/c_newNoviceTask"
  })
  GetInst("MiniUIManager"):OpenUI("NewNoviceTaskLanding", "miniui/miniworld/newNoviceTask", "NewNoviceTaskLandingAutoGen")
  local taskdata = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus()
  local redDot = 2
  local interval = taskdata.notice_end_time - getServerTime()
  local remainDay = math.floor(interval / 86400)
  if remainDay < 1 then
    remainDay = 0
  end
  if taskdata.final_award_status == 1 or GetInst("UserTaskDataManager"):GetNewNoviceTaskByStatus(1) then
    redDot = 1
  end
  standReportEvent("9999", "MINI_HOMEPAGE_GAP1", "NoviceTaskEntry2", "click", {standby1 = redDot, standby3 = remainDay})
end

function MainV2ActivityCtrl:openHomeLand(params)
  _DebugV2LobbyLog("\230\137\147\229\188\128\229\174\182\229\155\173")
  standReportEvent(9999, "MINI_HOMEPAGE_MAINFUNCTION_1", "MyHomeland", "click")
  if IsEnableHomeLand and IsEnableHomeLand() then
    local function callback()
      threadpool:notify("newpalyer.showauthbox")
    end
    
    local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(5)
    if adsType and ShowIdentityNameAuthFrame(nil, nil, nil, callback, callback, adsType) then
      threadpool:wait("newpalyer.showauthbox")
    end
    if setReportParamsCache then
      setReportParamsCache(9999, "MINI_HOMEPAGE_MAINFUNCTION_1", "MyHomeland", g_stat_game_src.activity_to_home)
    end
    InsertStandReportGameOpenParamArg({
      sceneid = "9999",
      cardid = "MINI_HOMEPAGE_MAINFUNCTION_1",
      compid = "MyHomeland",
      isReportAppsFlyer = true
    })
    EnterOwnHomeLand()
  else
    JumpToHomeChest()
  end
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "MiniLobbyHomeChestBtn")
end

function MainV2ActivityCtrl:openH5Activity(idIndex)
  local cfgInfo = CanViewActivity:GetCfgById(idIndex)
  if not cfgInfo then
    print("big error: \233\133\141\231\189\174\230\148\182\229\136\176\231\154\132\230\151\182\229\128\153\230\152\175\230\156\137\231\154\132\239\188\140\231\130\185\230\140\137\233\146\174\231\154\132\230\151\182\229\128\153\230\178\161\228\186\134\239\188\129\239\188\129\239\188\129\239\188\129\239\188\129")
    ShowGameTips("Client error: not have cfg")
    return
  end
  local url = CanViewActivity:GetCfgJumpUrl(cfgInfo)
  open_http_link(url or "")
  statisticsGameEventNew(820, idIndex, get_game_lang())
end

local clickTime = 0

function MainV2ActivityCtrl:openActivityBar(params)
  if self.constants.uiName ~= "MainV2Activity" then
    return
  end
  if self.view:GetActivityIsShow() then
    standReportEvent("9999", "HOME_PAGE_INFO", "ExpandBar", "click", {standby1 = 2})
    self:getView():hideActivityBar()
  else
    local activityStatus = self.model:GetBtnShowInfo()
    if not self.reportBtnNameStr then
      local activityBtnName = {}
      for i, v in ipairs(activityStatus) do
        table.insert(activityBtnName, v.FrameName)
      end
      self.reportBtnNameStr = table.concat(activityBtnName, "#")
    end
    if not self.reportBtnIdStr then
      local activityBtnId = {}
      for i, v in ipairs(activityStatus) do
        if v.standById then
          table.insert(activityBtnId, v.standById)
        else
          local cfg = CanViewActivity:GetCfgById(v.ID)
          table.insert(activityBtnId, cfg.id)
        end
      end
      self.reportBtnIdStr = table.concat(activityBtnId, "#")
    end
    standReportEvent("9999", "HOME_PAGE_INFO", "ExpandBtn", "view", {
      standby1 = self.reportBtnNameStr or "",
      standby2 = self.reportBtnIdStr or ""
    })
    standReportEvent("9999", "HOME_PAGE_INFO", "ExpandBar", "click", {standby1 = 1})
    self:getView():playActivityBarTween()
    clickTime = os.time()
    threadpool:delay(6, function()
      if os.time() - clickTime >= 5 and self.view:GetActivityIsShow() then
        clickTime = os.time()
        self:openActivityBar()
      end
    end)
  end
end

function MainV2ActivityCtrl:updateActivity()
  if not self.view.rootNode or tolua.isnull(self.view.rootNode) then
    return
  end
  self:RefreshComeBack()
  self:RefreshNoviceTask()
  local activityStatus = self.model:GetBtnShowInfo()
  self.view:HideAllActivityBtn()
  if self.constants.uiName ~= "MainV2Activity" then
    local tempTable = {}
    for i = #activityStatus, 1, -1 do
      table.insert(tempTable, activityStatus[i])
    end
    activityStatus = tempTable
  end
  for _, v in ipairs(activityStatus) do
    self.view:addActivityBtn(v)
  end
  if self.constants.uiName == "MainV2Activity" then
    self:PlayShowTween()
  end
  if self.constants.uiName == "MainV4Activity" then
    self.view:addFixedBtn()
  end
  if activityStatus and 2 < #activityStatus then
    for dataType, ActivityId in pairs(self.mActivityRedDotDict) do
      for i, v in ipairs(activityStatus) do
        if v.ID == ActivityId then
          local nativeId = NewRedDotMgr:GetNativePushData(dataType)
          local uniqueId = 1
          if v.activityCfg and v.activityCfg.id then
            uniqueId = v.activityCfg.id
          elseif v.uniqueId then
            uniqueId = v.uniqueId
          end
          NewRedDotMgr:CacheNativePushData(dataType, uniqueId)
          if nativeId ~= uniqueId then
            NewRedDotMgr:UpdateRedDotItem(dataType)
          end
          NewRedDotMgr:RefreshRedDot(dataType)
          break
        end
      end
    end
  end
  self:StopRefreshWatcher()
  self.regKey = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, cc.handler(self, self.RefreshActivityTime), 60, -1, 0, false)
end

function MainV2ActivityCtrl:StopRefreshWatcher()
  if self.regKey then
    GetInst("MiniUIScheduler"):unreg(self.regKey)
    self.regKey = nil
  end
end

function MainV2ActivityCtrl:RefreshActivityTime()
  if self.constants.uiName ~= "MainV3Activity" and self.constants.uiName ~= "MainV4Activity" then
    return
  end
  if not self.view.activityBtnPool then
    return
  end
  local canUseCfg = {}
  self.model:getNoticeModeInfo(canUseCfg)
  for i, v in ipairs(canUseCfg) do
    local cfg = v.activityCfg
    local cell = self.view.activityBtnPool[v.ID]
    if cell and not tolua.isnull(cell) then
      self.view:RefreshActivityTime(cfg, cell)
    end
  end
end

function MainV2ActivityCtrl:PlayShowTween()
  local activityStatus = self.model:GetBtnShowInfo()
  local tweenPlaying = self.view.tween and self.view.tween:isCompleted() or false
  if tweenPlaying then
    self.view:CompleteTween()
  end
  if 0 < #activityStatus then
    self.view:ShowActivityBar(self.view:GetActivityIsShow())
  end
end

local function GetAllMarketActivityNow(id)
  if ns_ma and ns_ma.welfare_config then
    for k, v in pairs(ns_ma.welfare_config) do
      if type(v) == "table" then
        for p, q in pairs(v) do
          if type(q) == "table" and tonumber(q.id) == id then
            return q
          end
        end
      end
    end
    return nil
  end
  return nil
end

function MainV2ActivityCtrl:onUpdateEmailBinding()
  if not self.view.rootNode or tolua.isnull(self.view.rootNode) then
    return
  end
  local isShowBtn = false
  local config = GetAllMarketActivityNow(EmailBindingAwardClass.maid)
  if config and check_apiid_ver_conditions(config) then
    local bindedState = EmailBindingAwardGetBindingState()
    local awardState = EmailBindingAwardGetAwardState()
    _DebugV2LobbyLog("EmailBindingAwardCtrl awardState: ", awardState)
    EmailBindingAwardClass:SetMaConfig(config)
    if awardState == 6 and AccountManager.getOldBindedReward then
      local code, msg = AccountManager:getOldBindedReward(AccountManager:getUin() or 0)
      if code == ErrorCode.OK then
        ActivityMainCtrl:RequestWelfareRewardData()
      end
    end
    local checkRegisterDay = EmailBindingAwardCheckCondition6(config.register_day)
    if (bindedState == 1 or bindedState == 2 or bindedState == 3) and awardState == 5 or not checkRegisterDay then
      isShowBtn = false
    else
      isShowBtn = true
    end
    if config.popup and config.popup == 1 then
      ShowEmailBindingAwardFrame(true)
    end
    standReportEvent("9999", "MINI_HOMEPAGE_BOTTOM_1", "AccSafe", "view", {
      standby2 = EmailBindingAwardGetBottomRedState()
    })
  end
  self.model:SetAccountBindShow(isShowBtn)
  self:updateActivity()
end

function MainV2ActivityCtrl:onUpdateMatch()
  local isShowBtn = false
  if check_apiid_ver_conditions(ns_version.match) then
    local apiId = GetClientInfo():GetAppId()
    if apiId == 999 or 100 < apiId and apiId < 200 or 400 < apiId and apiId < 500 then
      if ns_version.match and ns_version.match.url_pc then
        ns_version.match.url = ns_version.match.url_pc
      else
        return false
      end
    elseif ns_version.match and ns_version.match.url_mb then
      ns_version.match.url = ns_version.match.url_mb
    else
      return false
    end
    isShowBtn = true
  end
  self.hasMatchInfo = false
  self.model:SetMatchShow(isShowBtn)
end

function MainV2ActivityCtrl:onUpdateBP()
  local isShowBtn = false
  if ns_shop_config2 and check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    isShowBtn = true
  end
  self.model:SetBPShow(isShowBtn)
end

function MainV2ActivityCtrl:displayOldComeBack(isCallBy)
  _DebugV2LobbyLog("\229\155\158\230\181\129-\232\181\176\230\151\167\229\155\158\230\181\129")
  if GetInst("ComeBackSysConfig"):GetCfgByKey("comeback_active") then
    _DebugV2LobbyLog("\229\155\158\230\181\129-\230\151\167\229\155\158\230\181\129\230\139\141\232\132\184")
    GetInst("UIManager"):Open("ComeBackFrame")
    GetInst("ComeBackSysConfig"):SetCfgByKey("comeback_active", false)
  end
  if isCallBy then
    standReportEvent(9999, "MINI_HOMEPAGE_TELESCOPICLIST_1", "OldReturnSystemEntry", "view")
  end
end

function MainV2ActivityCtrl:displayNewComeBack(isCallBy)
  _DebugV2LobbyLog("\229\155\158\230\181\129-\232\181\176\230\150\176\229\155\158\230\181\129")
  local newComeBackRes = GetInst("UserTaskDataManager").NewComeBackMissions
  if newComeBackRes.msg.slapface and CheckNewComeBackSlapface() then
    _DebugV2LobbyLog("\229\155\158\230\181\129-\230\150\176\229\155\158\230\181\129\230\139\141\232\132\184")
    GetInst("UIManager"):Open("NewComeBackFrame")
    newComeBackRes.msg.slapface = false
    SetNewComeBackSlapfaceFinish()
  end
  local hasTips = false
  local canGetRewardCount = GetInst("UserTaskDataManager"):GetNewComeBackCanGetRewardCount()
  if not (0 < canGetRewardCount) or not hasTips then
  end
  if isCallBy and not self.recordOnce then
    self.recordOnce = true
    local redDot = GetInst("UserTaskDataManager"):GetNewComeBackCanGetRewardCount() > 0 and 1 or 2
    local newComeBackMissions = GetInst("UserTaskDataManager").NewComeBackMissions
    local interval = 0
    if newComeBackMissions and newComeBackMissions.msg and newComeBackMissions.msg.end_time then
      interval = newComeBackMissions.msg.end_time - getServerTime()
    end
    local remainDay = math.floor(interval / 86400)
    standReportEvent(9999, "MINI_HOMEPAGE_GAP1", "ReturnSystemEntry", "view", {
      standby1 = redDot,
      standby2 = hasTips and 1 or 2,
      standby3 = remainDay
    })
    return
  end
end

function MainV2ActivityCtrl:unRegisterEvent()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.NoticeMode_DealActivityComplete, self.onDealActivityComplete, self)
  eventMgr:unRegister(EnumGameEvent.Notice_GetLuaActivityComplete, self.onGetLuaActivity, self)
end

function MainV2ActivityCtrl:registerEvent()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.NoticeMode_DealActivityComplete, self.onDealActivityComplete, self)
  eventMgr:register(EnumGameEvent.Notice_GetLuaActivityComplete, self.onGetLuaActivity, self)
end

function MainV2ActivityCtrl:onGetLuaActivity()
  _DebugV2LobbyLog("onGetLuaActivity")
  self:onUpdateEmailBinding()
  self:standReportGetCfg()
end

function MainV2ActivityCtrl:onDealActivityComplete()
  _DebugV2LobbyLog("onDealActivityComplete")
  self:updateActivity()
  self:standReportGetCfg()
end

function MainV2ActivityCtrl:standReportGetCfg()
  local standData = {
    standby1 = nil,
    standby2 = nil,
    standby3 = os.time() - (self.firstEnterLobbyTime or 0)
  }
  
  local function getStandbyDataByName(nameTable)
    local showBtnName = {}
    for i, v in ipairs(nameTable) do
      local btn = self.owner.view:getBtn(v)
      if not tolua.isnull(btn) and btn:isVisible() then
        table.insert(showBtnName, v)
      end
    end
    return table.concat(showBtnName, "#")
  end
  
  local topBtns = self.owner.model:getSubModule1Btns()
  standData.standby1 = getStandbyDataByName(topBtns)
  local bottomBtns = {"Shop", "Friend"}
  standData.standby2 = getStandbyDataByName(bottomBtns)
  local activityStatus = self.model:GetBtnShowInfo()
  local activityBtnName = {}
  for i, v in ipairs(activityStatus) do
    table.insert(activityBtnName, v.FrameName)
  end
  local reportStr = table.concat(activityBtnName, "#")
  standData.standby2 = standData.standby2 .. reportStr
  standReportEvent("9999", "HOME_PAGE_INFO", "-", "config_get", standData)
end

function MainV2ActivityCtrl:onGetNoticeModeActivity()
  self:updateActivity()
end

function MainV2ActivityCtrl:getModel()
  return self.model
end

function MainV2ActivityCtrl:getView()
  return self.view
end

function MainV2ActivityCtrl:onHide()
end

function MainV2ActivityCtrl:onRemove()
  self.view:onRemove()
  self:removeRedDotListeners()
end

function MainV2ActivityCtrl:openCommonActivity(activityId, activityInfo)
  common_activity_box_click(activityId)
end
