local getglobal = _G.getglobal
local Android = _G.Android
local ChannelRewardState = {
  UNKNOWN = -1,
  NOT_REWARDED = 0,
  AVAILABLE = 1,
  REWARDED = 2
}
local ChannelRewardView = {MAX_REWARD_COUNT = 5, mCallback = nil}

function ChannelRewardView:init()
end

function ChannelRewardView:displayFunctionalButtonState(channelRewardState)
  local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  local apiId = GetClientInfo():GetAppId()
  print("displayFunctionalButtonState(): channelRewardState = ", channelRewardState)
  if channelRewardState then
    if channelRewardState == ChannelRewardState.AVAILABLE then
      getglobal("ChannelRewardFrameReceiveBtnNormal"):SetGray(false)
      getglobal("ChannelRewardFrameReceiveBtnPushedBG"):SetGray(false)
      getglobal("ChannelRewardFrameReceiveBtnName"):SetText(GetS(3028))
      getglobal("ChannelRewardFrameReceiveBtn"):Show()
      if apiId == 21 or apiId == 13 or apiId == 54 then
        getglobal("ChannelRewardFrameGameCenterBtn"):Hide()
      else
        getglobal("ChannelRewardFrameGameCenterBtn"):Show()
      end
    elseif channelRewardState == ChannelRewardState.REWARDED then
      getglobal("ChannelRewardFrameReceiveBtnNormal"):SetGray(true)
      getglobal("ChannelRewardFrameReceiveBtnPushedBG"):SetGray(true)
      getglobal("ChannelRewardFrameReceiveBtnName"):SetText(GetS(3029))
      getglobal("ChannelRewardFrameReceiveBtn"):Show()
      if apiId == 21 or apiId == 13 or apiId == 54 then
        getglobal("ChannelRewardFrameGameCenterBtn"):Hide()
      else
        getglobal("ChannelRewardFrameGameCenterBtn"):Show()
      end
    else
      print("displayFunctionalButtonState(): channelRewardState == X else")
      getglobal("ChannelRewardFrameReceiveBtnNormal"):SetGray(true)
      getglobal("ChannelRewardFrameReceiveBtnPushedBG"):SetGray(true)
      getglobal("ChannelRewardFrameReceiveBtnName"):SetText(GetS(3158))
      if apiId == 21 or apiId == 13 or apiId == 54 then
        self.mCallback:requestGetGameCenterJumpState()
      else
        getglobal("ChannelRewardFrameGameCenterBtn"):Show()
        getglobal("ChannelRewardFrameReceiveBtn"):Show()
      end
    end
  else
    print("displayFunctionalButtonState(): channelRewardState else")
    getglobal("ChannelRewardFrameReceiveBtnNormal"):SetGray(true)
    getglobal("ChannelRewardFrameReceiveBtnPushedBG"):SetGray(true)
    getglobal("ChannelRewardFrameReceiveBtnName"):SetText(GetS(3158))
    if apiId == 21 or apiId == 13 or apiId == 54 then
      self.mCallback:requestGetGameCenterJumpState()
    else
      getglobal("ChannelRewardFrameGameCenterBtn"):Show()
      getglobal("ChannelRewardFrameReceiveBtn"):Show()
    end
  end
  if channelRewardState and channelRewardState == ChannelRewardState.AVAILABLE then
    ShowMiniLobbyChannelRewardRedTag()
  else
    HideMiniLobbyChannelRewardRedTag()
  end
end

function ChannelRewardView:hideRewardGiftList()
  local szUINamePrefix = "ChannelRewardFrameReward"
  for i = 1, 5 do
    getglobal(szUINamePrefix .. i):Hide()
  end
end

function ChannelRewardView:displayRewardGiftList(rewardGiftList)
  local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  local apiId = GetClientInfo():GetAppId()
  if not rewardGiftList or type(rewardGiftList) ~= "table" then
    self:hideRewardGiftList()
    return
  end
  local length = #rewardGiftList
  print("displayRewardGiftList(): length = ", length)
  if length <= 0 then
    return
  end
  local szUINamePrefix = "ChannelRewardFrameReward"
  local marginX = 34
  if length == 2 then
    marginX = 180
  elseif length == 5 then
    marginX = 7
  end
  local offsetY = 2
  if apiId == 13 or apiId == 54 then
    offsetY = 26
  end
  LayoutManagerFactory:newHorizontalSplitLayoutManager():setPoint("top"):setRelativeTo("ChannelRewardFrameChenDi"):setRelativePoint("bottom"):setBoxItemNamePrefix(szUINamePrefix):setOffsetY(offsetY):setMarginX(marginX):layoutAll(length, 5):recycle()
  local apiId = GetClientInfo():GetAppId()
  for i = 1, length do
    local gift = rewardGiftList[i]
    local texIcon = getglobal(szUINamePrefix .. i .. "Icon")
    SetItemIcon(texIcon, gift.id)
    local szNameCount = gift.name .. "\195\151" .. gift.num
    getglobal(szUINamePrefix .. i .. "Name"):SetText(szNameCount)
    if apiId == 13 or apiId == 54 then
      getglobal(szUINamePrefix .. i .. "Tips"):Show()
      getglobal(szUINamePrefix .. i .. "Tips"):SetText(gift.tips)
    else
      getglobal(szUINamePrefix .. i .. "Tips"):Hide()
    end
  end
end

function ChannelRewardView:displayGameCenterJumpState(bHasJumped)
  print("displayGameCenterJumpState(): bHasJumped = ", bHasJumped)
  local apiId = GetClientInfo():GetAppId()
  if apiId == 21 or apiId == 13 or apiId == 54 then
    if bHasJumped then
      getglobal("ChannelRewardFrameGameCenterBtn"):Hide()
      getglobal("ChannelRewardFrameReceiveBtn"):Show()
    else
      getglobal("ChannelRewardFrameGameCenterBtn"):Show()
      getglobal("ChannelRewardFrameReceiveBtn"):Hide()
    end
  else
    getglobal("ChannelRewardFrameGameCenterBtn"):Show()
    getglobal("ChannelRewardFrameReceiveBtn"):Show()
  end
end

function ChannelRewardView:displayShowChannelRewardFrame()
  print("displayShowChannelRewardFrame(): ")
  local apiId = GetClientInfo():GetAppId()
  if apiId == 13 or apiId == 54 then
    getglobal("ChannelRewardFrameHeadTitle"):SetText(GetS(1326, "Oppo"))
    getglobal("ChannelRewardFrameContent"):SetText(GetS(1327, GetS(1328)))
    getglobal("ChannelRewardFrameGameCenterBtn"):SetPoint("center", "ChannelRewardFrameReceiveBtn", "center", 0, 0)
    getglobal("ChannelRewardFrameGameCenterBtnName"):SetText(GetS(1328))
  elseif apiId == 36 then
    getglobal("ChannelRewardFrameHeadTitle"):SetText(GetS(24003))
    getglobal("ChannelRewardFrameContent"):SetText(GetS(1327, GetS(1329)))
    getglobal("ChannelRewardFrameGameCenterBtn"):Show()
    getglobal("ChannelRewardFrameGameCenterBtnName"):SetText(GetS(1329))
  elseif apiId == 21 then
    getglobal("ChannelRewardFrameHeadTitle"):SetText(GetS(1326, GetS(5021)))
    getglobal("ChannelRewardFrameContent"):SetText(GetS(1327, GetS(5021)))
    getglobal("ChannelRewardFrameGameCenterBtnName"):SetText(GetS(1017))
    getglobal("ChannelRewardFrameGameCenterBtn"):SetPoint("center", "ChannelRewardFrameReceiveBtn", "center", 0, 0)
    getglobal("ChannelRewardFrameGameCenterBtnName"):SetText(GetS(5021))
  elseif apiId == 12 then
    getglobal("ChannelRewardFrameHeadTitle"):SetText(GetS(1326, GetS(1158)))
    getglobal("ChannelRewardFrameContent"):SetText(GetS(1327, GetS(1159)))
    getglobal("ChannelRewardFrameGameCenterBtn"):Show()
    getglobal("ChannelRewardFrameGameCenterBtnName"):SetText(GetS(1159))
  end
  if apiId == 13 or apiId == 54 then
    getglobal("ChannelRewardFrameContent"):SetPoint("center", "ChannelRewardFrameChenDi", "center", 0, -24)
    getglobal("ChannelRewardFrameTips"):SetPoint("center", "ChannelRewardFrameChenDi", "center", 0, 24)
    getglobal("ChannelRewardFrameTips"):Show()
  else
    getglobal("ChannelRewardFrameContent"):SetPoint("center", "ChannelRewardFrameChenDi", "center", 0, 0)
    getglobal("ChannelRewardFrameTips"):Hide()
  end
  self.mCallback:requestFunctionalButtonState()
  self.mCallback:requestRewardGiftList()
end

function ChannelRewardView:displayHideChannelRewardFrame()
  getglobal("ChannelRewardFrame"):Hide()
end

function ChannelRewardView:displayJumpToGameCenter(bHasJumpURL, url, bHasInstalledGameCenter)
  if bHasJumpURL and url then
    http_openBrowserUrl(url, 1)
  elseif bHasInstalledGameCenter then
    if GetClientInfo():isAndroid() then
      InvocationBuilder():setSignature("()V"):setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("jumpToGameCenter"):build():invokeStatic()
    end
  else
    local szGameCenterName = getglobal("ChannelRewardFrameGameCenterBtnName"):GetText()
    ShowGameTips("\230\156\170\229\174\137\232\163\133" .. szGameCenterName)
  end
end

function ChannelRewardView:displayObtainRewardGift()
  HideMiniLobbyChannelRewardRedTag()
end

local ChannelRewardModel = {
  mCallback = nil,
  m_tRewardTask = nil,
  m_tExtraRewardTask = nil,
  m_bHasJumped = false,
  m_aShowingGifts = {},
  m_aAwardedGifts = {}
}

function ChannelRewardModel:init()
end

function ChannelRewardModel:requestShowChannelRewardFrame()
  statisticsGameEvent(51000)
  self.mCallback:displayShowChannelRewardFrame()
end

function ChannelRewardModel:requestHideChannelRewardFrame()
  self.mCallback:displayHideChannelRewardFrame()
end

function ChannelRewardModel:onShowingGiftRecycle()
end

function ChannelRewardModel:newShowingGift()
  local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  local ShowingGift, isCache = ClassesCache:obtain("ShowingGift")
  print("newShowingGift(): ShowingGift = ", ShowingGift)
  if isCache then
    return ShowingGift
  end
  ShowingGift.onRecycle = self.onShowingGiftRecycle
  ShowingGift:onRecycle()
  return ShowingGift
end

function ChannelRewardModel:insertShowingGift(id, num, name, tips)
  local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  print("insertShowingGift(): id = ", id)
  print("insertShowingGift(): name = ", name)
  if not id then
    return false
  end
  local showingGifts = self.m_aShowingGifts
  if not showingGifts then
    showingGifts = {}
    self.m_aShowingGifts = showingGifts
  end
  for i = 1, #showingGifts do
    if showingGifts[i].id == id then
      print("insertShowingGift(): exist")
      showingGifts[i].num = num
      showingGifts[i].name = name
      showingGifts[i].tips = tips
      return true
    end
  end
  local ShowingGift = self:newShowingGift()
  print("insertShowingGift(): new")
  ShowingGift.id = id
  ShowingGift.num = num
  ShowingGift.name = name
  ShowingGift.tips = tips
  showingGifts[#showingGifts + 1] = ShowingGift
  return true
end

function ChannelRewardModel:requestRewardGiftList()
  local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  print("requestRewardGiftList(): self.m_aShowingGifts = ", self.m_aShowingGifts)
  self.mCallback:displayRewardGiftList(self.m_aShowingGifts)
end

function ChannelRewardModel:getRewardState(rewardTask)
  local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  local channelRewardState = ChannelRewardState.UNKNOWN
  if not rewardTask then
    return channelRewardState
  end
  local reward_list = ns_ma.reward_list
  if rewardTask then
    local taskId = rewardTask.id
    local reward_task
    if taskId then
      reward_task = reward_list[taskId]
    end
    if reward_task then
      channelRewardState = reward_task.stat
    end
  end
  return channelRewardState
end

function ChannelRewardModel:requestFunctionalButtonState()
  local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  local ChannelRewardState = ChannelRewardState
  local channelRewardState = self:getRewardState(self.m_tRewardTask)
  local channelExtraRewardState = self:getRewardState(self.m_tExtraRewardTask)
  print("requestFunctionalButtonState(): channelRewardState = ", channelRewardState)
  print("requestFunctionalButtonState(): channelExtraRewardState = ", channelExtraRewardState)
  if channelExtraRewardState == ChannelRewardState.UNKNOWN then
    self.mCallback:displayFunctionalButtonState(channelRewardState)
  elseif channelRewardState == ChannelRewardState.AVAILABLE or channelExtraRewardState == ChannelRewardState.AVAILABLE then
    self.mCallback:displayFunctionalButtonState(ChannelRewardState.AVAILABLE)
  elseif channelRewardState == ChannelRewardState.NOT_REWARDED or channelExtraRewardState == ChannelRewardState.NOT_REWARDED then
    self.mCallback:displayFunctionalButtonState(ChannelRewardState.NOT_REWARDED)
  else
    self.mCallback:displayFunctionalButtonState(channelRewardState)
  end
end

function ChannelRewardModel:requestSwitchOnGameCenterJumpState()
  self:requestGetGameCenterJumpState()
  self.m_bHasJumped = self.bHasJumped or true
end

function ChannelRewardModel:requestGetGameCenterJumpState()
  local bHasJumped = self.m_bHasJumped
  print("requestGetGameCenterJumpState(): bHasJumped = ", bHasJumped)
  self.mCallback:displayGameCenterJumpState(bHasJumped)
end

function ChannelRewardModel:requestSaveRewardTask(rewardTask)
  local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  print("requestSaveRewardTask(): tostring(rewardTask) = ", tostring(rewardTask))
  if not rewardTask then
    return
  end
  print("requestSaveRewardTask(): rewardTask.id = ", rewardTask.id)
  if not self.m_tRewardTask then
    self.m_tRewardTask = rewardTask
  elseif rewardTask.id and self.m_tRewardTask.id and rewardTask.id == self.m_tRewardTask.id then
    print("requestSaveRewardTask(): self.m_tRewardTask.id = ", self.m_tRewardTask.id)
    self.m_tRewardTask = rewardTask
  end
  local giftList = rewardTask.gift
  print("requestSaveRewardTask(): giftList = ", giftList)
  if giftList then
    for j = 1, #giftList do
      local itemDef = ItemDefCsv:get(giftList[j].id)
      if itemDef then
        self:insertShowingGift(giftList[j].id, giftList[j].num, itemDef.Name, GetS(1156))
      end
    end
  end
end

function ChannelRewardModel:requestSaveExtraRewardTask(extraRewardTask)
  local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  print("requestSaveExtraRewardTask(): tostring(extraRewardTask) = ", tostring(extraRewardTask))
  if not extraRewardTask then
    return
  end
  print("requestSaveExtraRewardTask(): extraRewardTask.id = ", extraRewardTask.id)
  if not self.m_tExtraRewardTask then
    self.m_tExtraRewardTask = extraRewardTask
  elseif extraRewardTask.id and self.m_tExtraRewardTask.id and extraRewardTask.id == self.m_tExtraRewardTask.id then
    print("requestSaveExtraRewardTask(): self.m_tExtraRewardTask.id = ", self.m_tExtraRewardTask.id)
    self.m_tExtraRewardTask = extraRewardTask
  end
  local giftList = extraRewardTask.gift
  print("requestSaveExtraRewardTask(): giftList = ", giftList)
  if giftList then
    for j = 1, #giftList do
      local itemDef = ItemDefCsv:get(giftList[j].id)
      if itemDef then
        self:insertShowingGift(giftList[j].id, giftList[j].num, itemDef.Name, GetS(1155))
      end
    end
  end
end

function ChannelRewardModel:requestJumpToGameCenter()
  local print, Log = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  statisticsGameEvent(51004)
  local apiId = GetClientInfo():GetAppId()
  local priority_jump = ns_version.priority_jump
  self.m_bHasJumped = true
  if priority_jump and check_apiid_ver_conditions(priority_jump) and priority_jump[apiId] then
    local url = priority_jump[apiId]
    print("requestJumpToGameCenter(): url = ", url)
    self.mCallback:displayJumpToGameCenter(true, url, false)
  elseif GetClientInfo():isAndroid() then
    local installed = InvocationBuilder():setSignature("()Z"):setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("checkGameCenterInstalled"):build():invokeStatic():getBoolean()
    self.mCallback:displayJumpToGameCenter(false, nil, installed)
    if installed == false then
      return
    end
  end
  local uin = AccountManager:getUin()
  
  local function onResponseExtraRewardTask(ret)
    local print, Log = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
    print("onResponseExtraRewardTask(): ret = ", ret)
  end
  
  local function onResponseRewardTask(ret)
    local print, Log = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
    print("onResponseRewardTask(): ret = ", ret)
  end
  
  if (apiId == 13 or apiId == 54) and uin and 1000 <= uin then
    local week_day_url = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=week_day&out=" .. apiId .. "&" .. http_getS1()
    print("requestJumpToGameCenter(): week_day_url = ", week_day_url)
    threadpool:work(ns_http.func.rpc_string, week_day_url, onResponseExtraRewardTask)
  end
  threadpool:wait(2)
  if apiId == 21 or apiId == 13 or apiId == 54 or apiId == 36 or apiId == 12 then
    self:requestFunctionalButtonState()
    self:requestSwitchOnGameCenterJumpState()
    if uin and 1000 <= uin then
      local reward_task_url = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=start_game_out&out=" .. apiId .. "&" .. http_getS1()
      print("requestJumpToGameCenter(): reward_task_url = ", reward_task_url)
      ns_http.func.rpc_string(reward_task_url, onResponseRewardTask, nil, nil, true)
    end
    local ActivityMainCtrl = _G.ActivityMainCtrl
    ActivityMainCtrl.last_call_get_reward_list = 0
    threadpool:work(ActivityMainCtrl.RequestWelfareRewardData, ActivityMainCtrl)
  end
  if apiId == 21 then
    threadpool:wait(2)
  end
end

function ChannelRewardModel:award(taskId)
  local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  local ns_ma = _G.ns_ma
  print("award(): taskId = ", taskId)
  local reward_random = ns_ma.reward_random
  local reward_map = ns_ma.reward_map
  if not taskId or taskId <= 0 then
    return
  end
  local result, avatorList = AccountManager:getAccountData():notifyServerReceiveAward(taskId, reward_random[taskId] or -1)
  print("award(): reward_random[taskId] = ", reward_random[taskId])
  if reward_random[taskId] then
    reward_random[taskId] = -1
  end
  if result ~= 0 then
    ShowGameTips(GetS(3402), 5)
    print("award(): cannot award")
    return
  end
  print("award(): award unlocked!")
  GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
  if reward_map[taskId] and #reward_map[taskId] == 0 and reward_map[taskId .. "temp"] and 0 < #reward_map[taskId .. "temp"] then
    reward_map[taskId] = copy_table(reward_map[taskId .. "temp"])
  end
  print("award(): reward_map[taskId] = ", reward_map[taskId])
  local reward_list = reward_map[taskId] or {}
  if avatorList then
    Log("award, avatorList:")
    for i = 1, #avatorList do
      for j = 1, #reward_list do
        if reward_list[j].id == avatorList[i][1] then
          reward_list[j].id = 10000
          reward_list[j].num = avatorList[i][2]
        end
      end
    end
  end
  for j = 1, #reward_list do
    if reward_list[j].id == 10003 or reward_list[j].id == 10004 then
      print("award(): reward_list[j].id = ", reward_list[j].id)
      add_miniTreasures_score(reward_list[j])
    end
  end
  local awardedGifts = self.m_aAwardedGifts
  for j = 1, #reward_list do
    awardedGifts[#awardedGifts + 1] = reward_list[j]
  end
  ArchievementGetInstance().func:checkReward(taskId)
  print("award(): checkReward")
end

function ChannelRewardModel:beRewardedWith(rewardTask)
  local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  local ns_ma = _G.ns_ma
  local reward_list = ns_ma.reward_list
  if not rewardTask then
    print("beRewardedWith(): rewardTask nil")
    return ChannelRewardState.UNKNOWN
  end
  local taskId = rewardTask.id
  local giftList = rewardTask.gift
  print("beRewardedWith(): taskId = ", taskId)
  print("beRewardedWith(): reward_list[taskId] = ", reward_list[taskId])
  if not reward_list[taskId] then
    print("beRewardedWith(): no such task: taskId = ", taskId)
    return ChannelRewardState.UNKNOWN
  end
  if not reward_list[taskId].stat then
    print("beRewardedWith(): does not receive the reward_list[taskId].stat from server: taskId = ", taskId)
    return ChannelRewardState.UNKNOWN
  end
  if reward_list[taskId].stat == ChannelRewardState.AVAILABLE then
    rewardTask.stat = reward_list[taskId].stat
    if reward_list[taskId] and reward_list[taskId].gift then
      giftList = reward_list[taskId].gift
    end
    local rewardGiftIdList = {}
    for i = 1, #giftList do
      table.insert(rewardGiftIdList, giftList[i].id)
    end
    local true_or_false = AccountManager.itemlist_can_add and AccountManager:itemlist_can_add(rewardGiftIdList) or true
    if true_or_false == false then
      StashIsFullTips()
      return false
    end
    self:award(taskId)
    if reward_list[taskId] and reward_list[taskId].stat then
      reward_list[taskId].stat = ChannelRewardState.REWARDED
      rewardTask.stat = reward_list[taskId].stat
    end
    print("beRewardedWith(): tostring(reward_list[taskId]) = ", tostring(reward_list[taskId]))
    print("beRewardedWith(): tostring(rewardTask) = ", tostring(rewardTask))
    return reward_list[taskId].stat
  elseif reward_list[taskId].stat == ChannelRewardState.REWARDED then
    print("beRewardedWith(): has been rewarded")
    return reward_list[taskId].stat
  elseif reward_list[taskId].stat == ChannelRewardState.NOT_REWARDED then
    print("beRewardedWith(): has not been rewarded")
    return reward_list[taskId].stat
  end
end

function ChannelRewardModel:requestBeingRewarded()
  local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  local ChannelRewardState = ChannelRewardState
  print("requestBeingRewarded(): ")
  statisticsGameEvent(51005)
  local awardedGifts = self.m_aAwardedGifts
  for i = 1, #awardedGifts do
    awardedGifts[i] = nil
  end
  local hasBeenRewarded = self:beRewardedWith(self.m_tRewardTask)
  print("requestBeingRewarded(): hasBeenRewarded = ", hasBeenRewarded)
  local hasBeenRewardedWithExtra = self:beRewardedWith(self.m_tExtraRewardTask)
  print("requestBeingRewarded(): hasBeenRewardedWithExtra = ", hasBeenRewardedWithExtra)
  if hasBeenRewarded ~= ChannelRewardState.AVAILABLE and hasBeenRewardedWithExtra ~= ChannelRewardState.AVAILABLE then
    self.mCallback:displayObtainRewardGift()
  end
  if hasBeenRewardedWithExtra == ChannelRewardState.UNKNOWN then
    self.mCallback:displayFunctionalButtonState(hasBeenRewarded)
  elseif hasBeenRewarded == ChannelRewardState.AVAILABLE or hasBeenRewardedWithExtra == ChannelRewardState.AVAILABLE then
    self.mCallback:displayFunctionalButtonState(ChannelRewardState.AVAILABLE)
  elseif hasBeenRewarded == ChannelRewardState.NOT_REWARDED or hasBeenRewardedWithExtra == ChannelRewardState.NOT_REWARDED then
    self.mCallback:displayFunctionalButtonState(ChannelRewardState.NOT_REWARDED)
  else
    self.mCallback:displayFunctionalButtonState(hasBeenRewarded)
  end
  print("requestBeingRewarded(): awardedGifts = ", awardedGifts)
  SetGameRewardFrameInfo(GetS(3403), awardedGifts, "")
  print("requestBeingRewarded(): SetGameRewardFrameInfo")
end

_G.ChannelRewardPresenter = {}

function ChannelRewardPresenter:init()
  MVPUtils:registerSelfViewModel(self, ChannelRewardView, ChannelRewardModel)
end

function ChannelRewardPresenter:onRegisterEvent()
end

function ChannelRewardPresenter:onGameEvent(args)
  self.m_clsView:onGameEvent(args)
  self.m_clsModel:onGameEvent(args)
end

ChannelRewardPresenter:init()
_G.ChannelRewardData = {
  gift = {},
  taskId = 0,
  hasJumpped = {}
}
