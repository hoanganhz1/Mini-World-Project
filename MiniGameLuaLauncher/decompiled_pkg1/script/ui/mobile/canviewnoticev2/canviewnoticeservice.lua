local CanViewNoticeService = Class("CanViewNoticeService")
local g_generateCommonParamForServer = httpServer.g_generateCommonParamForServer
local msgKey = "baUw6yxMn7ACo2o6"
local lastReqTime, lastGetTime, lastReqUin

function CanViewNoticeService:GetInst()
  _G.CanViewNoticeService = ClassList.CanViewNoticeService.instance()
  _G.CanViewNoticeService:InitData()
  _G.CanViewNoticeService:RegisterEvent()
  return _G.CanViewNoticeService
end

function CanViewNoticeService:InitData()
  self.noticeType = IModuleConf:getString(NoticeType.LuaConfigNotice, "Notice.noticeType")
  self.reqAddress = UrlPath:GetAddress(UrlPathConf.CanViewNoticeActivityV2)
end

function CanViewNoticeService:RegisterEvent()
  local eventMgr = GetInst("eventMgr")
  MiniLog("Notice mode by activity v2 register event ")
  eventMgr:register(EnumGameEvent.MiniLobby_OnShowPushTask, self.ReqNoticeInfo, self)
end

function CanViewNoticeService:getReqParam()
  local reqMsg = {
    actions = {
      act_entry = {""},
      notice = {""}
    },
    common_param = g_generateCommonParamForServer()
  }
  return table2json(reqMsg)
end

function CanViewNoticeService:ReqNoticeInfo(sceneID)
  if not ConfigLoaderMgr:GetConfig(DynamicConfigName.dynamic_entry) then
  else
    local ip, uid = nil, AccountManager:getUin()
    if uid and tonumber(uid) ~= 0 then
      local EntryData = deep_copy_table(ConfigLoaderMgr:GetConfig(DynamicConfigName.dynamic_entry))
      EntryData = self:removeUnUseCfg(EntryData or {})
      CanViewActivity:dealActivity(EntryData)
    end
    local noticeData = deep_copy_table(ConfigLoaderMgr:GetConfig(DynamicConfigName.notice_list))
    noticeData = self:removeUnUseCfg(noticeData or {})
    CanViewNotice:dealNotice(noticeData)
    if uid and tonumber(uid) ~= 0 then
      strongPopQueueSet:CheckPopCfgRefresh()
    end
  end
end

function CanViewNoticeService:onReqNoticeCallback(jsonMsg, code, sceneID)
  MiniLog("onReqNoticeCallback v2 info  ", jsonMsg)
  self.activityConfig = {}
  local ret = json2table(jsonMsg)
  local standby2 = sceneID == TechRecordSceneIDs.Login and 1 or 2
  local standByInfo = {
    standby1 = ret and ret.code or -1,
    standby2 = standby2,
    standby3 = code
  }
  local event = "failed"
  if ret and ret.code == ErrorCode.OK then
    lastReqUin = AccountManager:getUin()
    lastGetTime = os.time()
    local data = ret.data
    local ip, uid = nil, AccountManager:getUin()
    if data and data.act_entry and uid and tonumber(uid) ~= 0 then
      data.act_entry = self:removeUnUseCfg(data.act_entry)
      CanViewActivity:dealActivity(data.act_entry)
    end
    if data and data.notice then
      data.notice = self:removeUnUseCfg(data.notice)
      CanViewNotice:dealNotice(data.notice)
    end
    if uid and tonumber(uid) ~= 0 then
      strongPopQueueSet:CheckPopCfgRefresh()
    end
    standByInfo.standby4 = self:getStandById(CanViewNoticeFineNotice.fineCfg)
    standByInfo.standby5 = self:getStandById(CanViewNoticeStrongPop.mArray_strongPopupConfig)
    standByInfo.standby6 = self:getStandById(CanViewNoticeLoadNotice.cfg)
    standByInfo.standby7 = self:getStandById(CanViewNoticeStartNotice.cfg)
    standByInfo.standby8 = self:getStandById(CanViewActivity.activityConfig)
    event = "success"
  end
  standReportEvent("9999", "TECH_MARK", "Query_Visual_Announcement_All", event, standByInfo)
end

function CanViewNoticeService:getStandById(data)
  if not data then
    return ""
  end
  local retTable = {}
  for index, value in ipairs(data) do
    table.insert(retTable, value.id)
  end
  return table.concat(retTable, ",")
end

function CanViewNoticeService:removeUnUseCfg(data)
  local cfgInfo = {}
  for i, v in ipairs(data) do
    if self:checkCanAddWithLog(v) then
      table.insert(cfgInfo, v)
    end
  end
  return cfgInfo
end

function CanViewNoticeService:checkCanAdd(cfgInfo, checkType)
  local basicCondition = cfgInfo.basicCondition
  if not self:checkCanAddWithOutTime(cfgInfo, checkType) then
    return false
  end
  if not self:checkTime(cfgInfo, basicCondition) then
    return false
  end
  return true
end

function CanViewNoticeService:checkCanAddWithOutTime(cfgInfo, checkType)
  local basicCondition = cfgInfo.basicCondition
  if not self:checkLang(cfgInfo, checkType) then
    return false
  end
  if not self:checkWhiteList(cfgInfo) then
    return false
  end
  if not self:checkChannels(basicCondition) then
    return false
  end
  if not self:checkCountryAndZone(basicCondition) then
    return false
  end
  if not self:checkVersion(basicCondition) then
    return false
  end
  return true
end

function CanViewNoticeService:checkCanAddWithLog(cfgInfo, checkType)
  local basicCondition = cfgInfo.basicCondition
  if not self:checkLang(cfgInfo, checkType) then
    MiniLog("checkLang checkCanAdd fail ", table2json(cfgInfo))
    return false
  end
  if not self:checkWhiteList(cfgInfo) then
    MiniLog("checkWhiteList checkCanAdd fail ", table2json(cfgInfo))
    return false
  end
  if not self:checkChannels(basicCondition) then
    MiniLog("checkChannels checkCanAdd fail ", table2json(cfgInfo))
    return false
  end
  if not self:checkCountryAndZone(basicCondition) then
    MiniLog("checkCountryAndZone checkCanAdd fail ", table2json(cfgInfo))
    return false
  end
  if not self:checkVersion(basicCondition) then
    MiniLog("checkVersion checkCanAdd fail ", table2json(cfgInfo))
    return false
  end
  if not self:checkTime(cfgInfo, basicCondition) then
    MiniLog("checkTime checkCanAdd fail ", table2json(cfgInfo))
    return false
  end
  return true
end

function CanViewNoticeService:checkCanAdd2(cfgInfo, checkType)
  if not self:checkLang(cfgInfo, checkType) then
    return false
  end
  if not self:checkWhiteList(cfgInfo) then
    return false
  end
  if not self:checkChannels(cfgInfo) then
    return false
  end
  if not self:checkCountryAndZone(cfgInfo) then
    return false
  end
  if not self:checkVersion(cfgInfo) then
    return false
  end
  if not self:checkTime(cfgInfo) then
    return false
  end
  return true
end

function CanViewNoticeService:checkChannels(cfgInfo)
  local channel = tostring(GetClientInfo():getApiId() or "nil")
  for i, v in ipairs(cfgInfo.channels or cfgInfo.channel_array) do
    if tostring(v) == channel then
      return true
    end
    if v == "all" then
      return true
    end
  end
  return false
end

function CanViewNoticeService:checkCountryAndZone(cfgInfo)
  local hasZone = cfgInfo.zones and #cfgInfo.zones > 0
  local hasCountry = cfgInfo.countrys and 0 < #cfgInfo.countrys
  
  local function checkZone()
    local zoneInfo = GameZoneCsv:countryGameZone(get_game_country())
    local zone = zoneInfo and zoneInfo.Zone or ""
    for i, v in ipairs(cfgInfo.zones) do
      if v == zone then
        return true
      end
    end
    return false
  end
  
  local function checkCountry()
    local country = get_game_country() or "nil"
    for i, v in ipairs(cfgInfo.countrys) do
      if v == country then
        return true
      end
    end
    return false
  end
  
  if hasZone and not hasCountry then
    return checkZone()
  end
  if hasCountry and not hasZone then
    return checkCountry()
  end
  if hasZone and hasCountry then
    return checkZone() or checkCountry()
  end
  return true
end

function CanViewNoticeService:checkCountryAndZone2(cfgInfo)
  local hasZone = cfgInfo.zone_array and #cfgInfo.zone_array > 0
  local hasCountry = cfgInfo.country_array and 0 < #cfgInfo.country_array
  
  local function checkZone()
    local zoneInfo = GameZoneCsv:countryGameZone(get_game_country())
    local zone = zoneInfo and zoneInfo.Zone or ""
    for i, v in ipairs(cfgInfo.zone_array) do
      if v == zone then
        return true
      end
    end
    return false
  end
  
  local function checkCountry()
    local country = get_game_country() or "nil"
    for i, v in ipairs(cfgInfo.country_array) do
      if v == country then
        return true
      end
    end
    return false
  end
  
  if hasZone and not hasCountry then
    return checkZone()
  end
  if hasCountry and not hasZone then
    return checkCountry()
  end
  if hasZone and hasCountry then
    return checkZone() or checkCountry()
  end
  return true
end

function CanViewNoticeService:checkVersion(cfgInfo)
  local currentVersion = GetClientInfo():GetClientVersion()
  if cfgInfo.version then
    return currentVersion <= cfgInfo.version.max and currentVersion >= cfgInfo.version.min
  end
  if cfgInfo.versionMax then
    return currentVersion <= cfgInfo.versionMax and currentVersion >= cfgInfo.versionMin
  end
  return true
end

function CanViewNoticeService:checkLang(cfgInfo, checkType)
  if checkType == DynamicConfigName.task_list then
    return true
  end
  if cfgInfo.properties then
    local langEnum = CanViewNotice_lang[get_game_lang()]
    local langInfo = cfgInfo.properties.languages[langEnum]
    if langInfo then
      return true
    end
    return false
  end
  if cfgInfo.langs and #cfgInfo.langs > 0 then
    local gameLang = get_game_lang()
    local langEnum = CanViewNotice_lang[gameLang]
    for i, v in ipairs(cfgInfo.langs) do
      if v == langEnum then
        return true
      end
      if tonumber(v) == tonumber(gameLang) then
        return true
      end
    end
    return false
  end
  return true
end

function CanViewNoticeService:checkTime(configInfo, conditions)
  conditions = conditions or configInfo
  if configInfo.publishStatus == 1 then
    return true
  end
  local startTime, endTime
  if conditions.timeStart then
    startTime, endTime = conditions.timeStart, conditions.timeEnd
  end
  if conditions.startTimestamp then
    startTime, endTime = conditions.startTimestamp, conditions.endTimestamp
  end
  if conditions.timestampStart then
    startTime, endTime = conditions.timestampStart, conditions.timestampEnd
  end
  if conditions.start_timestamp then
    startTime, endTime = conditions.start_timestamp, conditions.end_timestamp
  end
  if conditions.localTimeSwitch == 1 or conditions.local_time_switch == 1 then
    endTime = endTime - GameZoneCsv:getTimeZone(get_game_country()) * 60
    startTime = startTime - GameZoneCsv:getTimeZone(get_game_country()) * 60
  end
  local currentTime = getServerNow()
  return startTime <= currentTime and endTime >= currentTime
end

function CanViewNoticeService:checkWhiteList(cfgInfo)
  if cfgInfo.publishStatus == 3 then
    return true
  end
  if cfgInfo.publishStatus == 1 then
    if cfgInfo.whitelist then
      local currentUin = AccountManager:getUin()
      for i, v in ipairs(cfgInfo.whitelist) do
        if tonumber(currentUin) == tonumber(v) then
          return true
        end
      end
    end
    return false
  end
  return true
end

function CanViewNoticeService:getConfigByLang(config)
  if not config then
    return {}
  end
  local langId = get_game_lang() or "nil"
  local hitkey, default
  for key, configItem in pairs(config) do
    if langId == tonumber(configItem.lang) then
      hitkey = key
    end
    if "default" == configItem.lang then
      default = key
    end
  end
  return hitkey and config[hitkey] or config[default]
end

if not _G.CanViewNoticeService then
  _G.CanViewNoticeService = CanViewNoticeService:GetInst()
end
