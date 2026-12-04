local PvpCompetitionManager = Class("PvpCompetitionManager")
local instance

function PvpCompetitionManager:GetInst()
  if instance == nil then
    instance = ClassList.PvpCompetitionManager.instance()
  end
  return instance
end

function PvpCompetitionManager:Init()
  self.activity_server_url = UrlPath:GetAddress(UrlPathConf.PvpCompetitionEventRankData)
  self.currentPvpConfigs = nil
  self.currentEnterMapId = nil
  self.isNeedSendActToCloudServer = false
  self.isPvpHttpRequesting = false
  self.isPullOwnRankRequesting = false
  self.isHasLoadPvpConfig = false
  self:initPvpLoadingImg()
  self:initReportUploadConfig()
  SandboxLua.eventDispatcher:CreateEvent(nil, "EVENT_RESET_COMMON_COMPETITION_ACTIVITY_FLAG")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "EVENT_RESET_COMMON_COMPETITION_ACTIVITY_FLAG", function(context)
    GetInst("PvpCompetitionManager"):resetSendActToCloudServer()
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "EVENT_SEND_COMMON_COMPETITION_ACTIVITY_PARAM")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "EVENT_SEND_COMMON_COMPETITION_ACTIVITY_PARAM", function(context)
    GetInst("PvpCompetitionManager"):sendPvpActIdToCloudServer()
  end)
end

function PvpCompetitionManager:decodeConfigFile()
  local function decodeAction(filename)
    local filePath = LuaInterface:getStdioRoot() .. "data/pvpactivity/" .. filename
    
    local savePath = LuaInterface:getStdioRoot() .. "data/pvpactivity/decode_" .. filename
    if gFunc_isStdioFileExist(filePath) then
      local f = io.open(filePath, "r")
      if f then
        local ss = f:read("*a")
        f:close()
        local pkgdata = xxtea.decrypt(ss, string.len(ss), "b64")
        if gFunc_isStdioFileExist(savePath) then
          gFunc_deleteStdioFile(savePath)
        end
        local w = io.open(savePath, "w+")
        if w then
          w:write(pkgdata)
          w:close()
        end
      end
    end
  end
  
  decodeAction("thfile1")
  decodeAction("thfile2")
end

function PvpCompetitionManager:openPvpEventByNotice(action_url)
  if action_url then
    action_url = string.gsub(action_url, "^%s*(.-)%s*$", "%1")
    if not action_url or action_url == "" then
      return
    end
    if self.isHasLoadPvpConfig then
      return
    end
    self.isHasLoadPvpConfig = true
    if self:isPvpConfigExists(action_url) then
      local data = self:loadLocalConfigs(action_url)
      self.isHasLoadPvpConfig = false
      self:openPvpCompetitionUI()
    else
      self:pullCdnPvpConfig(action_url, false, function(filename)
        print("pullpvpFile: ", filename)
        local data = self:loadLocalConfigs(action_url)
        self.isHasLoadPvpConfig = false
        self:openPvpCompetitionUI()
      end)
    end
  end
end

function PvpCompetitionManager:getPvpCacheConfigFile()
  local cfg = CanViewActivity:GetCfgById(27)
  local jumpUrl = CanViewActivity:GetCfgJumpUrl(cfg)
  if not cfg or not jumpUrl then
    return
  end
  print("PvpCompetitionManager:getPvpCacheConfigFile: ", jumpUrl or 0)
  jumpUrl = string.gsub(jumpUrl, "^%s*(.-)%s*$", "%1")
  if self.isHasLoadPvpConfig then
    return
  end
  self.isHasLoadPvpConfig = true
  local url = jumpUrl
  if self:isPvpConfigExists(url) then
    local data = self:loadLocalConfigs(url)
    self.isHasLoadPvpConfig = false
    self:getPvpOwnInfo(false)
  else
    self:pullCdnPvpConfig(url, false, function(filename)
      print("pullpvpFile: ", filename)
      local data = self:loadLocalConfigs(url)
      self.isHasLoadPvpConfig = false
      self:getPvpOwnInfo(false)
    end)
  end
end

function PvpCompetitionManager:openPvpCompetitionUI()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_newNoviceTask",
    "miniui/miniworld/activity_PVP_Eventupgrade"
  })
  GetInst("MiniUIManager"):OpenUI("pvp_homepage", "miniui/miniworld/activity_PVP_Eventupgrade", "PvpCompetitionAutoGen", {})
  self:pvpEventReport("9999", "MINI_HOMEPAGE_PVPEVENTCOMPETITION", "Fight_Activity", "click")
end

function PvpCompetitionManager:getPvpConfigUrl()
  return self.activity_server_url
end

function PvpCompetitionManager:loadLocalConfigs(url)
  if (not self.currentPvpConfigs or not next(self.currentPvpConfigs)) and self:isPvpConfigExists(url) then
    local f = io.open(self:getCachePathOrName(url, false), "r")
    if f then
      local ss = f:read("*a")
      f:close()
      local pkgdata = xxtea.decrypt(ss, string.len(ss), "b64")
      print("readFiles content: ", pkgdata)
      local ok, json = pcall(JSON.decode, JSON, pkgdata)
      self.currentPvpConfigs = json
    end
  end
  return self.currentPvpConfigs
end

function PvpCompetitionManager:getCachePathOrName(url, flag)
  local filename = gFunc_getmd5(url)
  if flag then
    return filename
  else
    return LuaInterface:getStdioRoot() .. "data/pvpactivity/" .. filename
  end
end

function PvpCompetitionManager:isPvpConfigExists(url)
  local filename = gFunc_getmd5(url)
  local filepath = "data/pvpactivity/" .. filename
  if gFunc_isStdioFileExist(filepath) then
    return true
  end
  return false
end

function PvpCompetitionManager:convertTimeToStamp(strDate)
  local _, _, y, m, d, _hour, _min, _sec = string.find(strDate, "(%d+)-(%d+)-(%d+)%s*(%d+):(%d+):(%d+)")
  local timestamp = os.time({
    year = y,
    month = m,
    day = d,
    hour = _hour,
    min = _min,
    sec = _sec
  })
  return timestamp
end

function PvpCompetitionManager:pullCdnPvpConfig(url, showLoading, callback)
  local filename = gFunc_getmd5(url)
  local fileDir = "data/pvpactivity/"
  local filepath = fileDir .. filename
  local loopTag = "file:PvpCompetitionManager - func:pullCdnPvpConfig"
  
  local function callback_(filename, code)
    print("PvpCompetitionManager:pullCdnPvpConfig: name code ", filename, code)
    self.isPvpHttpRequesting = false
    if gFunc_isStdioFileExist(filepath) then
      if callback then
        callback(filename)
      end
      print("PvpCompetitionManager:pullCdnPvpConfig:config file exists ")
    else
      print("PvpCompetitionManager:pullCdnPvpConfig:config file missing")
    end
    if showLoading then
      HideLoadLoopFrameByTag(loopTag)
    end
  end
  
  if not gFunc_isStdioDirExist(fileDir) then
    gFunc_makeStdioDir(fileDir)
  end
  ns_http.func.downloadFile(url, filepath, nil, callback_, filename)
  self.isPvpHttpRequesting = true
  if showLoading then
    ShowLoadLoopFrame(true, loopTag)
  end
end

function PvpCompetitionManager:generateActServerParam(typee)
  if not self.currentPvpConfigs then
    return ""
  end
  local postStr = {}
  local reportEvent
  if typee == 1 then
    postStr.actions = {
      rank_get_self = {
        act_id = tostring(self.currentPvpConfigs.id)
      },
      rank_get = {
        act_id = tostring(self.currentPvpConfigs.id)
      },
      reward_query = {
        act_id = tostring(self.currentPvpConfigs.id)
      }
    }
    reportEvent = {
      scene_id = "9813",
      card_id = "MAIN_PAGE",
      comp_id = "-",
      event_code = "view",
      cid_type = "",
      cid = ""
    }
  elseif typee == 2 then
    postStr.actions = {
      rank_get_self = {
        act_id = tostring(self.currentPvpConfigs.id)
      },
      rank_get = {
        act_id = tostring(self.currentPvpConfigs.id)
      }
    }
    reportEvent = {
      scene_id = "9813",
      card_id = "USER_RANK",
      comp_id = "-",
      event_code = "view",
      cid_type = "",
      cid = ""
    }
  elseif typee == 3 then
    postStr.actions = {
      reward_do = {
        act_id = tostring(self.currentPvpConfigs.id)
      }
    }
    reportEvent = {
      scene_id = "9813",
      card_id = "REWARD_CLAM_POPUP",
      comp_id = "Confirm_Button",
      event_code = "click",
      cid_type = "",
      cid = ""
    }
  end
  postStr.common_param = g_generateCommonParamForServer(reportEvent, "exp_ids", "gmresson")
  postStr.common_param.timezone = GameZoneCsv:getTimeZone(gFunc_getCountry()) * 60
  postStr.common_param.language = get_game_lang() or "nil"
  return postStr
end

function PvpCompetitionManager:pullDataByPost(url, postStr, callback, showLoadLoop)
  if not postStr then
    return
  end
  local ok, jsonstr = pcall(JSON.encode, JSON, postStr)
  if not ok or not jsonstr then
    return
  end
  local key = "8aa7c844f44dca9a0af98edc49759b01"
  local gid = gen_gid()
  local loopTag = "file:PvpCompetitionManager - func:pullDataByPost " .. gid
  
  local function callback_(_ret, code)
    if _ret then
      if callback then
        callback(_ret)
      end
    else
      if callback then
        callback(_ret)
      end
      ShowGameTips(GetS(771))
    end
    if showLoadLoop then
      HideLoadLoopFrameByTag(loopTag)
    end
  end
  
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  ns_http.func.rpc_sort_md5_do_post(url, callback_, key, jsonstr, true)
end

function PvpCompetitionManager:initPvpLoadingImg()
  local loadingDir = "data/http/pvpImgLoading/"
  if not gFunc_isStdioDirExist(loadingDir) then
    gFunc_makeStdioDir(loadingDir)
  end
end

function PvpCompetitionManager:loadPvpMapBackImage(url, uiTexture)
  if not uiTexture then
    return
  end
  local currentLang = get_game_lang() or 0
  local saveDir = "data/http/pvpImgLoading/" .. currentLang .. "/"
  local filename = gFunc_getmd5(url)
  local filePath = string.format("data/http/pvpImgLoading/%s/%s.png", currentLang, filename)
  if not gFunc_isStdioDirExist(saveDir) then
    gFunc_makeStdioDir(saveDir)
  end
  if gFunc_isStdioFileExist(filePath) then
    local fsize = gFunc_getStdioFileSize(filePath) / 1000
    if 0 < fsize and GetInst("MiniUIManager"):IsShown("PvpCompetitionAutoGen") then
      if tolua.isnull(uiTexture) then
        return
      end
      uiTexture:setURL(filePath)
      return
    end
  end
  
  local function downloadFinish(data)
    if gFunc_isStdioFileExist(filePath) then
      local fsize = gFunc_getStdioFileSize(filePath) / 1000
      if 0 < fsize and GetInst("MiniUIManager"):IsShown("PvpCompetitionAutoGen") then
        if tolua.isnull(uiTexture) then
          return
        end
        uiTexture:setURL(filePath)
      end
    end
  end
  
  ns_http.func.downloadPng(url, filePath, nil, nil, downloadFinish)
end

function PvpCompetitionManager:sendPvpActIdToCloudServer(activityId)
  if not self.isNeedSendActToCloudServer then
    return
  end
  if not ClientCurGame:isInGame() and AccountManager:getMultiPlayer() <= 0 then
    print("PvpCompetitionManager:sendPvpActIdToCloudServer: ", "notInMutiGame")
    return
  end
  if self.currentPvpConfigs and next(self.currentPvpConfigs) then
    local timezone = 0
    local beginTime = self:strConvertToUnixTime(self.currentPvpConfigs.activityStartTime)
    local finishTime = self:strConvertToUnixTime(self.currentPvpConfigs.activityEndTime)
    if self.currentPvpConfigs.timeType == 0 then
      timezone = self:getLuaTimeZone()
    end
    print("PvpCompetitionManager:sendPvpActIdToCloudServer pvpReportTime : ", string.format("beginTime:%s endTime:%s timeOff:%s ", beginTime + timezone, finishTime + timezone, timezone))
    local ok, commJson = pcall(JSON.encode, JSON, g_generateCommonParamForServer({
      scene_id = "9813",
      card_id = "MAIN_PAGE",
      comp_id = "Map_inter",
      event_code = "cloud_reveive",
      cid_type = "cid",
      cid = self.currentEnterMapId
    }, "exp_ids", "gmresson"))
    local ruleData = {}
    if self.currentPvpConfigs.scoreRulesNew and self.currentPvpConfigs.scoreRulesNew.rule then
      ruleData.item_list = {}
      ruleData.mob_list = {}
      for k, ruleItem in pairs(self.currentPvpConfigs.scoreRulesNew.rule) do
        if tonumber(ruleItem.type) == 2 and tonumber(ruleItem.behavior) == 1 then
          table.insert(ruleData.mob_list, tonumber(ruleItem.id) or 0)
        end
        if tonumber(ruleItem.behavior) == 2 then
          table.insert(ruleData.item_list, tonumber(ruleItem.id) or 0)
        end
      end
    end
    local result, extraJson = pcall(JSON.encode, JSON, ruleData)
    local params = {
      activityid = self.currentPvpConfigs.id,
      mapid = tonumber(self.currentEnterMapId),
      start_time = beginTime + timezone,
      end_time = finishTime + timezone,
      reportaddr = "",
      timeZone = self.currentPvpConfigs.timeType == 1 and self:getLuaTimeZone() or 0,
      commParam = ok and commJson or "",
      extraRule = result and extraJson or ""
    }
    print("PvpCompetitionManager:sendPvpActIdToCloudServer afterTime ", params.start_time, params.end_time, params.timeZone)
    local ok, jsonstr = pcall(JSON.encode, JSON, params)
    if ok then
      print("PvpCompetitionManager:sendPvpActIdToCloudServer data: ", jsonstr)
      if RoomManager.sendPvpCompetitionIdToHost and jsonstr and type(jsonstr) == "string" then
        print("PvpCompetitionManager:sendPvpActIdToCloudServer: excute send ", self.currentPvpConfigs.id)
        RoomManager:sendPvpCompetitionIdToHost(jsonstr)
      end
    end
  end
end

function PvpCompetitionManager:enterPvpCloudRoom(flag)
  self.enterFlag = flag
  local mapsTable = string.split(self.currentPvpConfigs.mapIds, ",")
  local mapsize = #mapsTable
  math.randomseed(tostring(os.time()):reverse():sub(1, 6))
  math.random(mapsize)
  math.random(mapsize)
  math.random(mapsize)
  local rendonId = math.random(1, mapsize)
  self.currentEnterMapId = mapsTable[rendonId]
  local rankOwnData = self:getRankOwnInfoData()
  if rankOwnData and rankOwnData.self and self.currentPvpConfigs and rankOwnData.self.join < self.currentPvpConfigs.frequency then
    JsBridge:launchGame({
      mapId = tonumber(self.currentEnterMapId),
      type = launchGameEnterType.enterCloudRoom,
      createRoomType = launchGameCreateRoomType.autoCreate,
      isPvP = true
    })
    self.isNeedSendActToCloudServer = true
    GetInst("MiniUIManager"):CloseUI("PvpCompetitionAutoGen", true)
    self:resetRequestDataFlag()
  else
    ShowGameTips(GetS(50656))
  end
  if flag == 1 then
    GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "Map_inter", "click", {
      cid = tonumber(self.currentEnterMapId),
      standby4 = GetCloudServerZone()
    })
    InsertStandReportGameJoinParamArg({
      sceneid = "9813",
      cardid = "MAIN_PAGE",
      compid = "Map_inter"
    })
    setEntranceLocked(false)
    if setReportParamsCache then
      setReportParamsCache("9813", "MAIN_PAGE", "Map_inter", g_stat_game_src.activity_competition, {
        act_id = tostring(actId)
      })
      setEntranceLocked(true)
    end
    GetInst("ReportGameDataManager"):NewGameJoinParam("9813", "MAIN_PAGE", "Map_inter")
  else
    GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "Map_Cover", "click", {
      cid = tonumber(self.currentEnterMapId),
      standby4 = GetCloudServerZone()
    })
    InsertStandReportGameJoinParamArg({
      sceneid = "9813",
      cardid = "MAIN_PAGE",
      compid = "Map_Cover"
    })
    setEntranceLocked(false)
    if setReportParamsCache then
      setReportParamsCache("9813", "MAIN_PAGE", "Map_Cover", g_stat_game_src.activity_competition, {
        act_id = tostring(actId)
      })
      setEntranceLocked(true)
    end
    GetInst("ReportGameDataManager"):NewGameJoinParam("9813", "MAIN_PAGE", "Map_Cover")
  end
end

function PvpCompetitionManager:getEnterFlag()
  return self.enterFlag
end

function PvpCompetitionManager:resetSendActToCloudServer()
  if self.isNeedSendActToCloudServer then
    self.isNeedSendActToCloudServer = false
  end
end

function PvpCompetitionManager:getRewardDescList(idx)
  local rewardList = self.currentPvpConfigs.reward.award
  return rewardList[idx]
end

function PvpCompetitionManager:hitPvpLocalConfigs()
  local hitResult = false
  local countryId = gFunc_getCountry()
  local zoneInfo = GameZoneCsv:countryGameZone(get_game_country())
  local zoneId = zoneInfo and zoneInfo.Zone or ""
  local langId = get_game_lang() or "nil"
  if self.currentPvpConfigs and next(self.currentPvpConfigs) then
    if self.currentPvpConfigs.countryIds and self.currentPvpConfigs.countryIds ~= "" and self.currentPvpConfigs.countryIds and self.currentPvpConfigs.countryIds ~= "" then
      print("PvpCompetitionManager:hitPvpLocalConfigs: country zone ", self.currentPvpConfigs.countryIds, self.currentPvpConfigs.zones, countryId, zoneId)
      local splitZone = string.split(self.currentPvpConfigs.zones, ",")
      for k, v in pairs(splitZone) do
        if v == zoneId then
          hitResult = true
          return hitResult
        end
      end
      print("PvpCompetitionManager:hitPvpLocalConfigs: not hit zone ", self.currentPvpConfigs.zones, zoneId)
      local splitCountry = string.split(self.currentPvpConfigs.countryIds, ",")
      for k, v in pairs(splitCountry) do
        if v == countryId then
          hitResult = true
          return hitResult
        end
      end
      print("PvpCompetitionManager:hitPvpLocalConfigs: not hit country ", self.currentPvpConfigs.countryIds, countryId)
    else
      print("PvpCompetitionManager:hitPvpLocalConfigs: country and zone not config")
      hitResult = true
    end
  end
  return hitResult
end

function PvpCompetitionManager:getCachePvpConfigData()
  return self.currentPvpConfigs or {}
end

function PvpCompetitionManager:getPvpSonConfigData()
  local langId = get_game_lang() or "nil"
  local platformId = 0
  local hitLanguageConfig = {}
  local defaultLanguageConfig = {}
  if not GetClientInfo():isPC() then
    platformId = 1
  end
  if self.currentPvpConfigs and self.currentPvpConfigs.config then
    for k, v in pairs(self.currentPvpConfigs.config) do
      if v.terminal == platformId and v.languageId == langId then
        hitLanguageConfig = v.config
      end
      if v.terminal == platformId and v.languageId == 999 then
        defaultLanguageConfig = v.config
      end
    end
  end
  if next(hitLanguageConfig) then
    return hitLanguageConfig
  else
    return defaultLanguageConfig
  end
end

function PvpCompetitionManager:getPvPActivityState()
  local currentTime = os.time(os.date("!*t", getServerNow())) + GameZoneCsv:getTimeZone(get_game_country()) * 60
  local startTime = self:strConvertToUnixTime(self.currentPvpConfigs.activityStartTime, self.currentPvpConfigs.timeType)
  local endTime = self:strConvertToUnixTime(self.currentPvpConfigs.activityEndTime, self.currentPvpConfigs.timeType)
  local autoreceiveAwardTime = self:strConvertToUnixTime(self.currentPvpConfigs.autoAwardReceiveTime, self.currentPvpConfigs.timeType)
  local state = 0
  if self.currentPvpConfigs and next(self.currentPvpConfigs) then
    if currentTime < startTime then
      state = 0
    elseif currentTime >= startTime and currentTime < endTime then
      state = 1
    elseif currentTime >= endTime and currentTime < autoreceiveAwardTime then
      state = 2
    else
      state = 3
    end
  end
  return state
end

function PvpCompetitionManager:getCurrentRewardState()
  local ownInfoData = self:getRankOwnInfoData()
  local actState = self:getPvPActivityState()
  local localConfigs = self:getCachePvpConfigData()
  
  local function isInRewardRange(currRank)
    if localConfigs and localConfigs.reward and localConfigs.id and localConfigs.reward.activityId and localConfigs.reward.activityId == localConfigs.id and localConfigs.reward.award and type(localConfigs.reward.award) == "table" then
      local minrank = 0
      local maxrank = 0
      for k, v in pairs(localConfigs.reward.award) do
        local strTable = string.split(v.rank, "-")
        if k == 1 then
          minrank = tonumber(strTable[1])
          maxrank = tonumber(strTable[2])
        else
          minrank = minrank < tonumber(strTable[1]) and minrank or tonumber(strTable[1])
          maxrank = maxrank > tonumber(strTable[2]) and maxrank or tonumber(strTable[2])
        end
      end
      if currRank >= minrank and currRank <= maxrank then
        return 1
      end
    end
    return 0
  end
  
  if actState == 2 and ownInfoData and ownInfoData.hasreward and not ownInfoData.hasreward.reward and ownInfoData.self and ownInfoData.self.rank and isInRewardRange(ownInfoData.self.rank) == 1 then
    return 1
  end
  return 0
end

function PvpCompetitionManager:strConvertToUnixTime(strTime, timeType)
  local unix_time = self:convertTimeToStamp(strTime)
  print("PvpCompetitionManager:strConvertToUnixTime: pvpUtcTime ", string.format("strTime:%s unix_time:%s timeType:%s ", strTime, unix_time, timeType or 0))
  if timeType == 0 then
    unix_time = unix_time + GameZoneCsv:getTimeZone(get_game_country()) * 60
  end
  return unix_time
end

function PvpCompetitionManager:showPlayerCenterInfo(uin)
  SearchPlayerByUin(uin)
end

function PvpCompetitionManager:initReportUploadConfig()
  self.reportPic_list = {}
  self.report_numlimit = 3
  self.update_reportpic_callback = nil
  self.maxsize = 1024
  local filepath = LuaInterface:getStdioRoot() .. "data/pvpactivity/reportpics/"
  local config_path = filepath .. "reportpics.data"
  if gFunc_isStdioFileExist(config_path) then
    local length = 0
    local cfgstr = gFunc_readBinaryFile(config_path, length)
    cfgstr = cfgstr and JSON:decode(cfgstr)
    if nil ~= cfgstr then
      self.reportPic_list = cfgstr
    end
  else
    self.reportPic_list = {}
  end
end

function PvpCompetitionManager:resetReportUploadConfig()
  self.reportPic_list = {}
end

function PvpCompetitionManager:getReportPicsNum()
  if nil == self.reportPic_list then
    return 0
  end
  return #self.reportPic_list
end

function PvpCompetitionManager:writeReportPic(config_path)
  local jsonFile = JSON:encode(self.intropic_list)
  local length = string.len(jsonFile)
  gFunc_writeBinaryFile(config_path, jsonFile, length)
end

function PvpCompetitionManager:addReportImage(success_callback, callback_refresh)
  print("PvpCompetitionManager:addReportImage:")
  local index = self:getReportPicsNum() + 1
  local filepath = LuaInterface:getStdioRoot() .. "data/pvpactivity/intropics/"
  local filetempname = "report" .. index .. "_temp.png"
  local filename = "report" .. index .. ".png"
  local filetemp = filepath .. filetempname
  local file = filepath .. filename
  local config_path = filepath .. "reportPics.data"
  self.update_reportpic_callback = callback_refresh
  if not gFunc_isStdioDirExist(filepath) then
    gFunc_makeStdioDir(filepath)
  end
  
  local function upload_pic_callback2()
    local picSize = gFunc_getStdioFileSize(filetemp)
    picSize = picSize / 1024
    if picSize >= self.maxsize then
      ShowGameTips(GetS(111804))
      return
    end
    local ret = Snapshot:cutPicMaxSize(filetemp, file, 512, 288)
    if 0 == ret then
      local final_file = file .. "_"
      gFunc_renameStdioPath(file, final_file)
      table.insert(self.reportpic_list, final_file)
      self:WriteIntroPicCfg(config_path)
      Snapshot:calculateAndSavePicSizeFB(final_file)
    else
      if 3 == ret then
        ShowGameTips(GetS(111804))
      else
      end
    end
    print("PvpCompetitionManager:AddPicture:Successful:")
    self:RefreshReportPics()
    success_callback()
  end
  
  if GetClientInfo():isPC() then
    g_picType = GetClientInfo():showImagePicker(filetemp, 1, true)
  else
    g_picType = GetClientInfo():showImagePicker(filetemp, 1, false)
  end
  if g_picType ~= 0 then
  else
    Log("showImagePicker = false " .. tostring(g_picType))
    upload_pic_callback2 = nil
  end
end

function PvpCompetitionManager:deleteReportPic(index)
  if index > #self.intropic_list then
    Log("Delete failed ")
  end
  self.cover_config.b_upload = false
  local filepath = LuaInterface:getStdioRoot() .. "data/pvpactivity/intropics/"
  local length = #self.reportpic_list
  for i = index, length - 1 do
    local ii = i + 1
    local front_file = filepath .. "report" .. i .. ".png_"
    local behind_file = filepath .. "report" .. ii .. ".png_"
    gFunc_renameStdioPath(behind_file, front_file)
  end
  table.remove(self.reportpic_list, length)
  local last_file = filepath .. "report" .. length .. ".png_"
  gFunc_deleteStdioFile(last_file)
  local config_path = filepath .. "reportpics.data"
  self:WriteIntroPicCfg(config_path)
  self:RefreshReportPics()
end

function PvpCompetitionManager:RefreshReportPics()
  if nil ~= self.update_reportpic_callback then
    self.update_reportpic_callback()
  end
end

function PvpCompetitionManager:uploadReportImage(index, callback)
  if not index then
    return
  end
  local url = ""
  url = url_addParams(url)
  url = UrlAddAuth(url)
  local haveReturn = false
  
  local function callback_up_(ret1, ret2, usrthread)
    print("uploadPng..:ret1:" .. ret1)
    if ret2 == "progress" then
      print("uploadPng progress = " .. ret1)
    else
      haveReturn = true
      print("uploadPng: userthread:" .. usrthread)
      threadpool:kick(usrthread)
      if callback == nil then
      elseif ret1 == 200 then
        if type(ret2) == "string" and string.sub(ret2, 1, 3) == "ok:" then
          local valueStr = string.sub(ret2, 4)
          local _, _, result, uploaded, maxNum = string.find(valueStr, "(.+):(.+):(.+)")
          if result and uploaded and maxNum then
            callback(tonumber(result) or -1)
          else
            callback(tonumber(valueStr) or -1)
          end
        else
          print("uploadPng :ret1:" .. ret1)
          callback(-1)
        end
      else
        print("uploadPng :ret1:" .. ret1)
        callback(-1)
      end
    end
  end
  
  local dest_file = LuaInterface:getStdioRoot() .. "data/pvpactivity/intropics/" .. "report" .. index .. ".png_"
  ns_http.func.upload_md5_file(dest_file, url, callback_up_)
end

function PvpCompetitionManager:cancelUploadReportImage(index, callback)
  if not index then
    return
  end
  ShowLoadLoopFrame2(true, "file:PvpCompetitionManager -- func:cancelUploadReportImage")
  local uin = AccountManager:getUin()
  local label = ArchiveGetGameLabel()
  local url = ""
  local haveReturn = false
  ns_http.func.rpc(url, function(data, usrthread)
    haveReturn = true
    print("uploadPng: userthread:" .. usrthread)
    threadpool:kick(usrthread)
    ShowLoadLoopFrame2(false)
    if data and type(data) == "table" then
      if callback then
        callback(data.result or -1)
      else
      end
      callback(-1)
    end
  end, nil, nil, true)
end

function PvpCompetitionManager:pvpEventReport(scenceId, eventName, uiName, action, param)
  standReportEvent(scenceId, eventName, uiName, action, param)
end

function PvpCompetitionManager:setRankOwnInfoData(data)
  self.rankOwnInfoData = data
end

function PvpCompetitionManager:getRankOwnInfoData()
  return self.rankOwnInfoData
end

function PvpCompetitionManager:sortCacheRankInfo(rankOwnInfo)
  local function isSelfInRank(rank)
    for k, v in pairs(rank) do
      if v.uin == AccountManager:getUin() then
        return k
      end
    end
    return 0
  end
  
  if rankOwnInfo and next(rankOwnInfo) and rankOwnInfo.rank and next(rankOwnInfo.rank) and rankOwnInfo.self and next(rankOwnInfo.self) then
    local index
    local selfrank = isSelfInRank(rankOwnInfo.rank)
    if selfrank == 0 then
      if rankOwnInfo.self.join and 0 < rankOwnInfo.self.join then
        for k, v in pairs(rankOwnInfo.rank) do
          if rankOwnInfo.self.score > v.score then
            index = k
            break
          elseif rankOwnInfo.self.score == v.score then
            index = k + 1
            break
          end
        end
      end
    else
      rankOwnInfo.self.rank = selfrank
    end
    if index then
      rankOwnInfo.self.rank = index
      table.insert(rankOwnInfo.rank, index, rankOwnInfo.self)
      if #rankOwnInfo.rank > 100 then
        table.remove(rankOwnInfo.rank, 101)
      end
    end
  end
  return rankOwnInfo
end

function PvpCompetitionManager:getPvpOwnInfo(showLoop)
  if self.isPullOwnRankRequesting then
    return
  end
  threadpool:work(function()
    local configUrls = self:getPvpConfigUrl()
    local postStr = self:generateActServerParam(1)
    if postStr == "" or configUrls == nil then
      return
    end
    self.isPullOwnRankRequesting = true
    
    local function callback(retStr)
      if retStr then
        print("resp: ", retStr)
        local ok, ret = pcall(JSON.decode, JSON, retStr)
        if ok and type(ret) == "table" and ret.code == ErrorCode.OK then
          local rankOwnInfoData = {}
          if ret.data.rank_get_self and ret.data.rank_get_self.code == ErrorCode.OK then
            rankOwnInfoData.self = ret.data.rank_get_self.data or {}
          end
          if ret.data.reward_query and ret.data.reward_query.code == ErrorCode.OK then
            rankOwnInfoData.hasreward = ret.data.reward_query.data or {}
          end
          if ret.data.rank_get and ret.data.rank_get.code == ErrorCode.OK then
            rankOwnInfoData.rank = ret.data.rank_get.data or {}
          end
          rankOwnInfoData = GetInst("PvpCompetitionManager"):sortCacheRankInfo(rankOwnInfoData)
          if GetInst("MiniUIManager"):IsShown("PvpCompetitionAutoGen") then
            GetInst("MiniUIManager"):GetUI("PvpCompetitionAutoGen").ctrl.view:refreshMainOwnInfo(rankOwnInfoData)
          end
          self:refreshPvpCompetitionEnterBtnRed()
          GetInst("PvpCompetitionManager"):setRankOwnInfoData(rankOwnInfoData)
        end
      end
      self.isPullOwnRankRequesting = false
    end
    
    GetInst("PvpCompetitionManager"):pullDataByPost(configUrls, postStr, callback, showLoop)
  end)
end

function PvpCompetitionManager:refreshPvpCompetitionEnterBtnRed()
end

function PvpCompetitionManager:resetRequestDataFlag()
  self.isPullOwnRankRequesting = false
end

function PvpCompetitionManager:getActId()
  if self.currentPvpConfigs and self.currentPvpConfigs.id then
    return self.currentPvpConfigs.id
  end
end

function PvpCompetitionManager:getLuaTimeZone()
  local now = os.time()
  return os.difftime(now, os.time(os.date("!*t", now)))
end
