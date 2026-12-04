local CanViewActivity = Class("CanViewActivity")
local maxActivityNum = 7

function CanViewActivity:GetInst()
  _G.CanViewActivity = ClassList.CanViewActivity.instance()
  return _G.CanViewActivity
end

_G.CanViewEntryType = {LimitRecharge = 1085}

function CanViewActivity:dealActivity(data)
  MiniLog("NoticeModeByActivityV2:dealActivity  ", table2json(data))
  self.activityConfig = data
  self:removeUnUseCfg()
  self:removeRepeatCfg()
  self:sortCfg()
  self:setMaxCfg()
  self:getUseActivityInfo()
  if getglobal("MiniLobbyFrame"):IsShown() then
    MiniLobbyFrameTopActivityRoomBox_OnShowV2()
  end
  local enventMgr = GetInst("eventMgr")
  enventMgr:dispatch(EnumGameEvent.NoticeMode_DealActivityComplete)
  self:pullTaskInfo()
  TaskApi:RegServerTask()
  self:PreLoadActivitInfo()
end

function CanViewActivity:PreLoadActivitInfo()
  local actEntry = self:GetCfgById(1091)
  if actEntry then
    SocialHallActivityManager:PreLoadImg()
  end
end

function CanViewActivity:pullTaskInfo()
  activityRechargeRewardMgr:SetActivityStart(false)
  if self:GetCfgById(1085) then
    activityRechargeRewardMgr:SetActivityStart(true)
    activityRechargeRewardMgr:PullMsg()
  end
  local actEntry = self:GetCfgById(28)
  if actEntry then
    local activityTreasureMgr = activityTreasureMgr
    activityTreasureMgr:SetUseMiniLobbyTreasure(true, actEntry.id)
  end
  local commonCompetitionInfo = self:GetCfgById(1082)
  if commonCompetitionInfo and GetInst("jumpMgr").needToCommonCompetition then
    GetInst("jumpMgr").needToCommonCompetition = false
    MiniLobbyFrameCommonCompetitionBtn_OnClick()
  end
  local puzzleActivityInfo = self:GetCfgById(1091)
  if puzzleActivityInfo then
    SocialHallActivityManager:PullMsg()
  end
end

function CanViewActivity:setMaxCfg()
  if #self.activityConfig > maxActivityNum then
    for i = maxActivityNum + 1, #self.activityConfig do
      self.activityConfig[i] = nil
    end
  end
end

function CanViewActivity:getMaxCfg()
  return maxActivityNum
end

function CanViewActivity:getUseActivityInfo()
  local canUseCfg = {}
  for _, cfg in ipairs(self.activityConfig) do
    for _, info in ipairs(ActivityInfo) do
      if info.ID == cfg.properties.jump.imageLinkCode then
        local tempInfo = deep_copy_table(info)
        tempInfo.activityCfg = cfg
        table.insert(canUseCfg, tempInfo)
        break
      end
    end
  end
  self.canUseCfg = canUseCfg
end

function CanViewActivity:removeUnUseCfg()
  local cfgInfo = {}
  for i, v in ipairs(self.activityConfig) do
    if self:checkRegTime(v.properties.targetUser, v) then
      cfgInfo[v.id] = v
    end
  end
  self.activityConfig = {}
  for i, v in pairs(cfgInfo) do
    table.insert(self.activityConfig, v)
  end
end

function CanViewActivity:SetUIShow()
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "-", "view")
  if not self or not self.activityConfig then
    return
  end
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "-", "view")
  local ID = 1
  local FrameTable = MiniLobbyGetFrameTable()
  MiniLog("Has hide FrameTable", #FrameTable)
  if FrameTable and 0 < #FrameTable then
    for _, v in ipairs(FrameTable) do
      v.frame:Hide()
    end
  end
  InitFrameTable()
  local roomInfo = GetRoomInfo()
  print("[\233\133\141\231\189\174\229\140\150-\230\180\187\229\138\168]\232\174\190\231\189\174\233\156\128\232\166\129\229\177\149\231\164\186\231\154\132ui\229\177\149\231\164\186\229\135\186\230\157\165")
  for i, v in ipairs(self.activityConfig) do
    local properties = v.properties
    ID = tonumber(properties.jump.imageLinkCode)
    local info = GetFrame(ID)
    if info then
      local langUrl = properties.defaultLanguage.imageUrl
      local langEnum = CanViewNotice_lang[get_game_lang()]
      if properties.languages[langEnum] and properties.languages[langEnum].imageUrl then
        langUrl = properties.languages[langEnum].imageUrl
      end
      local urlAddress = ClientUrl:GetUrlString("NoticeImgPath")
      langUrl = urlAddress .. langUrl
      if SetFrameV2(ID) then
        local actInfo = ActivityLocalInfoByID(ID) or {}
        MiniLog("set room info show", actInfo.FrameName)
        DownloadPicAndSet(roomInfo.Icon, langUrl, roomInfo.Frame, roomInfo.PushedIcon)
      end
    end
  end
end

function CanViewActivity:removeRepeatCfg()
  local canSameActivity = {
    [1085] = 1085
  }
  local whiteListActivity = {}
  local cfgInfo = {}
  for i, v in ipairs(self.activityConfig) do
    local linkCode = v.properties.jump.imageLinkCode
    if canSameActivity[linkCode] then
      table.insert(whiteListActivity, v)
    elseif not cfgInfo[linkCode] then
      cfgInfo[linkCode] = v
    end
  end
  self.activityConfig = {}
  for i, v in pairs(cfgInfo) do
    table.insert(self.activityConfig, v)
  end
  for i, v in ipairs(whiteListActivity) do
    table.insert(self.activityConfig, v)
  end
end

function CanViewActivity:sortCfg()
  table.sort(self.activityConfig, function(a, b)
    if a.properties.orderNum ~= b.properties.orderNum then
      return a.properties.orderNum < b.properties.orderNum
    end
    return a.id > b.id
  end)
end

function CanViewActivity:GetCfgLanguageUrl(cfg)
  local properties = cfg.properties
  local langUrl = properties.defaultLanguage.imageUrl
  local langEnum = CanViewNotice_lang[get_game_lang()]
  if properties.languages[langEnum] and properties.languages[langEnum].imageUrl then
    langUrl = properties.languages[langEnum].imageUrl
  end
  local urlAddress = ClientUrl:GetUrlString("NoticeImgPath")
  return urlAddress .. langUrl
end

function CanViewActivity:GetCfgLanguageName(cfg)
  local properties = cfg.properties
  local eventName = properties.defaultLanguage.eventName
  local langEnum = CanViewNotice_lang[get_game_lang()]
  if properties.languages[langEnum] and properties.languages[langEnum].imageUrl then
    eventName = properties.languages[langEnum].eventName
  end
  return eventName
end

function CanViewActivity:GetCfgId(cfg)
  local properties = cfg.properties
  local linkCode = properties.jump.imageLinkCode
  return linkCode
end

function CanViewActivity:GetCfgById(id)
  for i, v in ipairs(self.activityConfig) do
    local linkCode = self:GetCfgId(v)
    if tonumber(linkCode) == tonumber(id) then
      return v
    end
  end
end

function CanViewActivity:GetCfgByCfgId(id)
  for i, v in ipairs(self.activityConfig) do
    if tonumber(v.id) == tonumber(id) then
      return v
    end
  end
end

function CanViewActivity:GetActPos(cfgId)
  local index = 0
  for key, value in pairs(ActivityInfo) do
    local btn = getglobal(ActivityRoomBox .. value.FrameName)
    if btn and btn:IsShown() then
      index = index + 1
    end
    if value.ID == cfgId then
      return index
    end
  end
  return -1
end

function CanViewActivity:GetCfgJumpUrl(cfg)
  if not cfg or not cfg.properties then
    return ""
  end
  local properties = cfg.properties
  local url = properties.jump.imageLinkUrl
  return url
end

function CanViewActivity:GetCfgTime(cfg)
  local startTime, endTime = cfg.basicCondition.startTimestamp, cfg.basicCondition.endTimestamp
  return self:GetCfgTimeByTimestamp(startTime, endTime, cfg.basicCondition.localTimeSwitch)
end

function CanViewActivity:GetCfgTimeByTimestamp(startTime, endTime, localTimeSwitch)
  if localTimeSwitch ~= 1 then
    startTime = self:changGlobalTime(startTime)
    endTime = self:changGlobalTime(endTime)
  else
    startTime = self:changLocalTime(startTime)
    endTime = self:changLocalTime(endTime)
  end
  return startTime, endTime
end

function CanViewActivity:changGlobalTime(utcTime)
  local t = os.time()
  local ut = os.date("!*t", t)
  local lt = os.date("*t", t)
  local systemTimeZone = os.time(lt) - os.time(ut)
  local my_time = utcTime - systemTimeZone + GameZoneCsv:getTimeZone(get_game_country()) * 60
  return my_time
end

function CanViewActivity:changLocalTime(utcTime)
  local t = os.time()
  local ut = os.date("!*t", t)
  local lt = os.date("*t", t)
  local systemTimeZone = os.time(lt) - os.time(ut)
  local my_time = utcTime - systemTimeZone
  return my_time
end

function CanViewActivity:checkRegTime(targetUser, attribute)
  local isTargetPlayer = false
  local registerHour = (getServerNow() - AccountManager:get_account_create_time() or 0) / 3600
  if targetUser then
    local timeRange = JSON:decode(targetUser).timeRange
    if not timeRange.le and not timeRange.ge then
      isTargetPlayer = true
    end
    if timeRange.le and timeRange.ge then
      if registerHour >= tonumber(timeRange.ge) and registerHour <= tonumber(timeRange.le) then
        isTargetPlayer = true
      end
    elseif timeRange.le then
      if registerHour <= tonumber(timeRange.le) then
        isTargetPlayer = true
      end
    elseif timeRange.ge and registerHour >= tonumber(timeRange.ge) then
      isTargetPlayer = true
    end
  else
    isTargetPlayer = true
  end
  return isTargetPlayer
end

function CanViewActivity:checkSkipActId(attribute)
  local properties = attribute.properties
  if not properties then
    return false
  end
  local jump = properties.jump
  if not jump.imageLinkCode then
    return false
  end
  local imageLinkCode = jump.imageLinkCode
  if not imageLinkCode then
    return false
  end
  if self:IsHomeLandActId(imageLinkCode) or self:IsHomeFruitActId(imageLinkCode) then
    print("[\233\133\141\231\189\174\229\140\150-\230\180\187\229\138\168]\233\156\128\230\177\130\233\156\128\232\166\129\229\177\143\232\148\189\233\166\150\233\161\181\229\174\182\229\155\173\227\128\129\229\174\182\229\155\173\230\158\156\229\174\158\231\154\132\229\133\165\229\143\163 id=", imageLinkCode, ",attribute=", attribute)
    return false
  end
  return false
end

function CanViewActivity:IsNewUser(regTime)
  if regTime then
    if AccountManager.get_account_create_time then
      local time_ = AccountManager:get_account_create_time() or 0
      MiniLog("account create time ", getServerNow() - time_)
      if 0 < time_ then
        local hour = math.floor((getServerNow() - time_) / 86400 * 24)
        hour = hour or 0
        if hour >= regTime.startTime and hour < regTime.endTime then
          return true
        else
          return false
        end
      end
    else
      return false
    end
  end
  return false
end

function CanViewActivity:StandByClick(id, fromStrongPop)
  if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2() then
    return
  end
  print("[CanViewActivity:StandByClick]id=", id)
  local canViewCfg = self:GetCfgById(id)
  if not canViewCfg then
    return
  end
  local standby1 = fromStrongPop and 1 or 2
  local index = self:GetActPos(id)
  local standByInfo = {
    standby1 = standby1,
    act_id = canViewCfg.id,
    index = index,
    redDot = false
  }
  if id == 9 then
    local firstRechargeRedTag = getglobal("MiniLobbyFrameTopActivityRoomBoxFirstRechargeBtnRedTag")
    if firstRechargeRedTag and firstRechargeRedTag:IsShown() then
      standByInfo.redDot = true
    end
  end
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "ActivityButton", "click", standByInfo)
end

function CanViewActivity:GetUseCfg()
  return self.canUseCfg or {}
end

function CanViewActivity:IsHomeLandActId(id)
  return id and 1083 == id
end

function CanViewActivity:IsHomeFruitActId(id)
  return id and 6 == id
end

function CanViewActivity:GetNeedWaitPage(id)
  local waitPageInfo = {
    [1] = "ShopCtrl",
    [2] = "ActivityMainFrame",
    [3] = "ActivityMainFrame",
    [4] = "ActivityMainFrame",
    [5] = "HideIdentityNameAuthFrame",
    [6] = "",
    [7] = "",
    [8] = "",
    [9] = "",
    [10] = "",
    [11] = "",
    [12] = "",
    [13] = "",
    [14] = "",
    [15] = "",
    [16] = "ComeBackEntranceCtrl",
    [17] = "",
    [19] = "",
    [21] = "",
    [22] = "",
    [26] = "",
    [27] = "PvpCompetitionCtrl",
    [28] = "activityTreasure",
    [29] = "WholeCreateMainView",
    [34] = "",
    [1080] = "StrongPopup",
    [1082] = "CommonCompetitionCtrl",
    [1083] = "",
    [1084] = "ShopCtrl",
    [1085] = "ActivityTimeLimitRecharge",
    [1086] = "ShopCtrl",
    [1087] = "ShopCtrl",
    [1088] = "ShopCtrl",
    [1089] = "ActivityMainFrame",
    [1090] = "MagicFrame",
    [1091] = "SocialHallPuzzel",
    [1094] = "",
    [1095] = "MisraDiscountMallAutoGen",
    [10000] = "",
    [10001] = "ComeBackEntranceCtrl"
  }
  return waitPageInfo[id]
end

if not _G.CanViewActivity then
  _G.CanViewActivity = CanViewActivity:GetInst()
end
