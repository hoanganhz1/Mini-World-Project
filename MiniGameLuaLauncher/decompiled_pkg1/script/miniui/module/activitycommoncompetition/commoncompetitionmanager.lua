local CommonCompetitionManager = Class("CommonCompetitionManager")
local lastReqTime, lastGetTime, lastReqUin
g_CommonCompetitionManager_PullCdn_Flag = false
local instance

function CommonCompetitionManager:GetInst()
  if instance == nil then
    instance = ClassList.CommonCompetitionManager.instance()
  end
  return instance
end

function CommonCompetitionManager:Init()
  if self.isInit then
    return
  end
  self.isInit = true
  SandboxLua.eventDispatcher:CreateEvent(nil, "ENTER_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ENTER_WORLD", function(context)
    self:OnEnterWorld()
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "LEAVE_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "LEAVE_WORLD", function(context)
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "EVENT_RESET_COMMON_COMPETITION_ACTIVITY_FLAG")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "EVENT_RESET_COMMON_COMPETITION_ACTIVITY_FLAG", function(context)
    GetInst("CommonCompetitionManager"):resetSendActToCloudServer()
    GetInst("CommonCompetitionManager"):GameBackToUI()
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "EVENT_SEND_COMMON_COMPETITION_ACTIVITY_PARAM")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "EVENT_SEND_COMMON_COMPETITION_ACTIVITY_PARAM", function(context)
    GetInst("CommonCompetitionManager"):sendPvpActIdToCloudServer()
  end)
  local eventMgr = GetInst("eventMgr")
  TaskApi:SetRegisterInfo(TaskType.worldCub, self)
  TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetGiftState, self.OnGetCompetitionCoins)
  TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetReceiveGifts, self.OnGetReceiveGifts)
  TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetTaskStatus, self.OnGetTaskRewardState)
  self.activity_server_url = UrlPath:GetAddress(UrlPathConf.PvpCompetitionEventRankData)
  self.currentPvpConfigs = nil
  self.currentEnterMapId = nil
  self.currentPvpRankConfigs = nil
  self.isNeedSendActToCloudServer = false
  self.isPvpHttpRequesting = false
  self.isPullOwnRankRequesting = false
  self.isHasLoadPvpConfig = false
  self.backUI_ID = nil
  self.competitionRewardCoins = 0
  self.taskRewardStateData = nil
  self:initPvpLoadingImg()
end

function CommonCompetitionManager:GameBackToUI()
  if GetFromSocialMapFlag() then
    return
  end
  threadpool:delay(0.1, function()
    local commonItemConfig
    if self.backUI_ID then
      global_jump_ui(self.backUI_ID, "")
      self.backUI_ID = nil
    end
  end)
end

function CommonCompetitionManager:SetBackUI(UI_ID)
  self.backUI_ID = UI_ID
end

function CommonCompetitionManager:OnEnterWorld()
end

function CommonCompetitionManager:InitUI()
end

function CommonCompetitionManager:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function CommonCompetitionManager:decodeConfigFile()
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

function CommonCompetitionManager:openPvpEventByNotice(action_url, callbackPvpRank, callbackReward)
  if g_CommonCompetitionManager_PullCdn_Flag then
    if action_url then
      action_url = string.gsub(action_url, "^%s*(.-)%s*$", "%1")
      if not action_url or action_url == "" then
        print("openPvpEventByNotice nil configUrl")
        HideNoTransparentLoadLoop()
        return
      end
      self:resetLocalCacheData()
      if self:isPvpConfigExists(action_url) then
        local data = self:loadLocalConfigs(action_url)
        self:openPvpCompetitionUI()
        self:getPvpOwnInfo(false)
      else
        self:pullCdnPvpConfig(action_url, false, function(filename)
          print("CommonCompetitionManager pullpvpFile: ", filename)
          local data = self:loadLocalConfigs(action_url)
          self:openPvpCompetitionUI()
          self:getPvpOwnInfo(false)
        end)
      end
    end
  elseif not self.currentPvpConfigs then
    self:pullCommonMainConfigs(function(respData)
      if respData then
        local ok, respJson = pcall(JSON.decode, JSON, respData)
        if ok and respJson and respJson.data and next(respJson.data) then
          lastReqTime = os.time()
          if #respJson.data > 1 then
            self.currentPvpConfigs = respJson.data[1]
          else
            local maxId, maxKey = 1, 1
            for k, itemConfig in pairs(respJson.data) do
              if maxId < tonumber(itemConfig.basic.id) then
                maxId = tonumber(itemConfig.basic.id)
                maxKey = k
              end
            end
            self.currentPvpConfigs = respJson.data[maxKey]
          end
          if not self.currentPvpConfigs then
            ShowGameTips("competition mainonfigs nil!")
          end
          if callbackPvpRank or callbackReward then
            if callbackReward then
              callbackReward()
            end
          else
            self:openPvpCompetitionUI()
          end
          local mainIndexConfig = self:getPvpSubConfigData(2)
          self:pullPvpRankConfigs(mainIndexConfig.rankingConfig, function(ret)
            if ret then
              self.currentPvpRankConfigs = ret
            end
            self:getPvpOwnInfo(false, callbackPvpRank)
            CompetitionLotteryService:CreateTaskMsg()
            CompetitionLotteryService:SetGetTaskCfg()
            CompetitionLotteryService:SetGetGiftInfo()
            CompetitionLotteryService:SendTaskMsg()
          end)
          local eventMgr = GetInst("eventMgr")
          eventMgr:dispatch(EnumGameEvent.Competition_OnGetCommonCfg)
        end
      else
        print("CommonCompetitionManager:pullCommonMainConfigs resp nil")
        HideNoTransparentLoadLoop()
      end
    end)
  else
    if lastReqUin and lastReqUin == AccountManager:getUin() then
      if lastReqTime and os.time() < lastReqTime + 3 then
        return
      end
      if lastGetTime and os.time() < lastGetTime + 600 then
        return
      end
      self:pullCommonMainConfigs(function(respData)
        if respData then
          lastReqTime = os.time()
          local ok, respJson = pcall(JSON.decode, JSON, respData)
          if ok and respJson and respJson.data and next(respJson.data) then
            if #respJson.data > 1 then
              self.currentPvpConfigs = respJson.data[1]
            else
              local maxId, maxKey = 1, 1
              for k, itemConfig in pairs(respJson.data) do
                if maxId < tonumber(itemConfig.basic.id) then
                  maxId = tonumber(itemConfig.basic.id)
                  maxKey = k
                end
              end
              self.currentPvpConfigs = respJson.data[maxKey]
            end
            local eventMgr = GetInst("eventMgr")
            eventMgr:dispatch(EnumGameEvent.Competition_OnGetCommonCfg)
          end
        end
      end)
    end
    if callbackPvpRank or callbackReward then
      if callbackReward then
        callbackReward()
      end
    else
      self:openPvpCompetitionUI()
    end
    local mainIndexConfig = self:getPvpSubConfigData(2)
    self:pullPvpRankConfigs(mainIndexConfig.rankingConfig, function(ret)
      if ret then
        self.currentPvpRankConfigs = ret
      end
      self:getPvpOwnInfo(false, callbackPvpRank)
      CompetitionLotteryService:CreateTaskMsg()
      CompetitionLotteryService:SetGetTaskCfg()
      CompetitionLotteryService:SetGetGiftInfo()
      CompetitionLotteryService:SendTaskMsg()
    end)
  end
end

function CommonCompetitionManager:getCommonCacheConfigFile(url)
  if g_CommonCompetitionManager_PullCdn_Flag then
    if not url then
      return
    end
    print("CommonCompetitionManager:getPvpCacheConfigFile: ", url or 0)
    url = string.gsub(url, "^%s*(.-)%s*$", "%1")
    if self.isHasLoadPvpConfig then
      return
    end
    self.isHasLoadPvpConfig = true
    if self:isPvpConfigExists(url) then
      local data = self:loadLocalConfigs(url)
      self.isHasLoadPvpConfig = false
      self:getPvpOwnInfo(false)
    else
      self:pullCdnPvpConfig(url, false, function(filename)
        local data = self:loadLocalConfigs(url)
        self.isHasLoadPvpConfig = false
        self:getPvpOwnInfo(false)
      end)
    end
  else
    CompetitionLotteryService:CreateTaskMsg()
    CompetitionLotteryService:SetGetTaskCfg()
    CompetitionLotteryService:SetGetGiftInfo()
    CompetitionLotteryService:SendTaskMsg()
  end
end

function CommonCompetitionManager:resetLocalCacheData()
  self.currentPvpConfigs = nil
  self.isPvpHttpRequesting = false
  self.isPullOwnRankRequesting = false
  self.isHasLoadPvpConfig = false
  self.currentEnterMapId = nil
  self.backUI_ID = nil
  self.currentPvpRankConfigs = nil
  self.competitionRewardCoins = 0
  self.taskRewardStateData = nil
end

function CommonCompetitionManager:openPvpCompetitionUI()
  self:setDailyFirstEnter()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_newNoviceTask",
    "miniui/miniworld/activity_commonCompetition_main"
  })
  GetInst("MiniUIManager"):OpenUI("comCompetition_homepage", "miniui/miniworld/activity_commonCompetition_main", "CommonCompetitionAutoGen", {})
end

function CommonCompetitionManager:getPvpConfigUrl()
  return self.activity_server_url
end

function CommonCompetitionManager:loadLocalConfigs(url)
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

function CommonCompetitionManager:loadLocalPvpRankConfigs(url)
  if (not self.currentPvpRankConfigs or not next(self.currentPvpRankConfigs)) and self:isPvpConfigExists(url) then
    local f = io.open(self:getCachePathOrName(url, false), "r")
    if f then
      local ss = f:read("*a")
      f:close()
      local pkgdata = xxtea.decrypt(ss, string.len(ss), "b64")
      print("readFiles content: ", pkgdata)
      local ok, json = pcall(JSON.decode, JSON, pkgdata)
      self.currentPvpRankConfigs = json
    end
  end
  return self.currentPvpRankConfigs
end

function CommonCompetitionManager:getCachePathOrName(url, flag)
  local filename = gFunc_getmd5(url)
  if flag then
    return filename
  else
    return LuaInterface:getStdioRoot() .. "data/pvpactivity/" .. filename
  end
end

function CommonCompetitionManager:isPvpConfigExists(url)
  local filename = gFunc_getmd5(url)
  local filepath = "data/pvpactivity/" .. filename
  if gFunc_isStdioFileExist(filepath) then
    return true
  end
  return false
end

function CommonCompetitionManager:convertTimeToStamp(strDate)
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

function CommonCompetitionManager:pullCdnPvpConfig(url, showLoading, callback)
  local filename = gFunc_getmd5(url)
  local fileDir = "data/pvpactivity/"
  local filepath = fileDir .. filename
  local loopTag = "file:CommonCompetitionManager - func:pullCdnPvpConfig"
  
  local function callback_(filename, code)
    print("CommonCompetitionManager:pullCdnPvpConfig: name code ", filename, code)
    self.isPvpHttpRequesting = false
    if gFunc_isStdioFileExist(filepath) then
      if callback then
        callback(filename)
      end
      print("CommonCompetitionManager:pullCdnPvpConfig:config file exists ")
    else
      print("CommonCompetitionManager:pullCdnPvpConfig:config file missing")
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

function CommonCompetitionManager:generateActServerParam(typee)
  if not self.currentPvpRankConfigs then
    return ""
  end
  local postStr = {}
  local reportEvent
  if typee == 1 then
    postStr.actions = {
      rank_get_self = {
        act_id = tostring(self.currentPvpRankConfigs.id)
      },
      rank_get = {
        act_id = tostring(self.currentPvpRankConfigs.id)
      },
      reward_query = {
        act_id = tostring(self.currentPvpRankConfigs.id)
      },
      get_limit = {
        act_id = tostring(self.currentPvpRankConfigs.id)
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
        act_id = tostring(self.currentPvpRankConfigs.id)
      },
      rank_get = {
        act_id = tostring(self.currentPvpRankConfigs.id)
      },
      get_limit = {
        act_id = tostring(self.currentPvpRankConfigs.id)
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
        act_id = tostring(self.currentPvpRankConfigs.id)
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

function CommonCompetitionManager:pullDataByPost(url, postStr, callback, showLoadLoop)
  if not postStr then
    return
  end
  local ok, jsonstr = pcall(JSON.encode, JSON, postStr)
  if not ok or not jsonstr then
    return
  end
  local key = IModuleConf:getString("", "CommonCompetitionActivity.ConvertKey")
  local gid = gen_gid()
  local loopTag = "file:CommonCompetitionManager - func:pullDataByPost " .. gid
  
  local function callback_(_ret)
    if _ret then
      if callback then
        callback(_ret)
      end
    elseif callback then
      callback(_ret)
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

function CommonCompetitionManager:initPvpLoadingImg()
  local loadingDir = "data/http/pvpImgLoading/"
  if not gFunc_isStdioDirExist(loadingDir) then
    gFunc_makeStdioDir(loadingDir)
  end
end

function CommonCompetitionManager:loadPvpMapBackImage(url, uiTexture)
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
    if 0 < fsize and GetInst("MiniUIManager"):IsShown("CommonCompetitionAutoGen") then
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
      if 0 < fsize and GetInst("MiniUIManager"):IsShown("CommonCompetitionAutoGen") then
        if tolua.isnull(uiTexture) then
          return
        end
        uiTexture:setURL(filePath)
      end
    end
  end
  
  ns_http.func.downloadPng(url, filePath, nil, nil, downloadFinish)
end

function CommonCompetitionManager:sendPvpActIdToCloudServer(activityId)
  if not self.isNeedSendActToCloudServer then
    return
  end
  if not ClientCurGame:isInGame() and AccountManager:getMultiPlayer() <= 0 then
    print("CommonCompetitionManager:sendPvpActIdToCloudServer: ", "notInMutiGame")
    return
  end
  if self.currentPvpRankConfigs and next(self.currentPvpRankConfigs) then
    local timezone = 0
    local beginTime = self:strConvertToUnixTime(self.currentPvpRankConfigs.activityStartTime)
    local finishTime = self:strConvertToUnixTime(self.currentPvpRankConfigs.activityEndTime)
    if self.currentPvpRankConfigs.timeType == 0 then
      timezone = self:getLuaTimeZone()
    end
    local ok, commJson = pcall(JSON.encode, JSON, g_generateCommonParamForServer({
      scene_id = "93",
      card_id = "MAIN_PAGE",
      comp_id = "Map_inter",
      event_code = "cloud_reveive",
      cid_type = "cid",
      cid = self.currentEnterMapId
    }, "exp_ids", "gmresson"))
    local ruleData = {}
    if self.currentPvpRankConfigs.scoreRulesNew and self.currentPvpRankConfigs.scoreRulesNew.rule then
      ruleData.item_list = {}
      ruleData.mob_list = {}
      for k, ruleItem in pairs(self.currentPvpRankConfigs.scoreRulesNew.rule) do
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
      activityid = self.currentPvpRankConfigs.id,
      mapid = tonumber(self.currentEnterMapId),
      start_time = beginTime + timezone,
      end_time = finishTime + timezone,
      reportaddr = "",
      timeZone = self.currentPvpRankConfigs.timeType == 1 and self:getLuaTimeZone() or 0,
      commParam = ok and commJson or "",
      extraRule = result and extraJson or ""
    }
    local ok, jsonstr = pcall(JSON.encode, JSON, params)
    if ok then
      print("CommonCompetitionManager:sendPvpActIdToCloudServer data: ", jsonstr)
      if RoomManager.sendPvpCompetitionIdToHost and jsonstr and type(jsonstr) == "string" then
        print("CommonCompetitionManager:sendPvpActIdToCloudServer: excute send ", self.currentPvpRankConfigs.id)
        RoomManager:sendPvpCompetitionIdToHost(jsonstr)
      end
    end
  end
end

function CommonCompetitionManager:enterPvpCloudRoom(typee, flag)
  local randomSizeId = flag or 1
  local mapIdsTable = string.split(self.currentPvpConfigs.index.mapConfig[randomSizeId].mapId, ",")
  math.randomseed(tostring(os.time()):reverse():sub(1, 6))
  math.random(#mapIdsTable)
  math.random(#mapIdsTable)
  math.random(#mapIdsTable)
  local randomMapId = math.random(1, #mapIdsTable)
  self.currentEnterMapId = mapIdsTable[randomMapId]
  local rankOwnData = self:getRankOwnInfoData()
  if rankOwnData and rankOwnData.self and self.currentPvpRankConfigs and rankOwnData.self.join < self.currentPvpRankConfigs.frequency then
    if SocialRoomMatchService and GetInst("SocialHallDataMgr") and GetInst("SocialHallDataMgr"):IsSocialMap(self.currentEnterMapId) then
      SocialRoomMatchService:SetSocialHallEnterGame(true)
    end
    JsBridge:launchGame({
      mapId = tonumber(self.currentEnterMapId),
      type = launchGameEnterType.enterCloudRoom,
      createRoomType = launchGameCreateRoomType.autoCreate,
      callback = function()
        GetInst("MiniUIManager"):CloseUI("CommonCompetitionAutoGen", true)
      end
    })
    self.isNeedSendActToCloudServer = true
    SetEnterMainMenuBy("")
    self:resetRequestDataFlag()
    SetEnterMainMenuBy("")
    self:SetBackUI(1082)
  else
    ShowGameTips(GetS(50656))
  end
  local cloudServerZone = GetCloudServerZone()
  local cfg = CanViewActivity:GetCfgById(1082)
  local actId = CanViewActivity:GetCfgJumpUrl(cfg)
  standReportEvent("93", "MAIN_PAGE", "MapEntrance" .. flag, "click", {
    act_id = actId,
    cid = self.currentEnterMapId,
    standby1 = typee,
    standby4 = cloudServerZone
  })
  InsertStandReportGameJoinParamArg({
    sceneid = "93",
    cardid = "MAIN_PAGE",
    compid = "MapEntrance" .. flag
  })
  setEntranceLocked(false)
  if setReportParamsCache then
    setReportParamsCache("93", "MAIN_PAGE", "MapEntrance" .. flag, g_stat_game_src.activity_commoncompetition, {
      act_id = tostring(actId)
    })
    setEntranceLocked(true)
  end
  GetInst("ReportGameDataManager"):NewGameJoinParam("93", "MAIN_PAGE", "MapEntrance" .. flag)
end

function CommonCompetitionManager:resetSendActToCloudServer()
  if self.isNeedSendActToCloudServer then
    self.isNeedSendActToCloudServer = false
  end
end

function CommonCompetitionManager:getRewardDescList(idx)
  local rewardList = self.currentPvpRankConfigs.reward.award
  return rewardList[idx]
end

function CommonCompetitionManager:tableToString(configs)
  if configs and next(configs) then
    local result = ""
    for k, item in pairs(configs) do
      result = result .. item .. ","
    end
    return string.sub(result, 1, string.len(result) - 1)
  else
    return nil
  end
end

function CommonCompetitionManager:hitPvpLocalConfigs()
  if self.currentPvpConfigs and self.currentPvpConfigs.basic and next(self.currentPvpConfigs.basic) then
    return CanViewNoticeService:checkCanAdd(self.currentPvpConfigs.basic)
  end
  return false
end

function CommonCompetitionManager:getCachePvpConfigData()
  return self.currentPvpConfigs or {}
end

function CommonCompetitionManager:getPvpSubConfigData(sortId)
  local langId = get_game_lang() or "nil"
  if not self.currentPvpConfigs or not next(self.currentPvpConfigs) then
    return {}
  end
  if sortId == 1 then
    return self.currentPvpConfigs.basic.basicCondition
  elseif sortId == 2 then
    return self.currentPvpConfigs.index or {}
  elseif sortId == 3 then
    return self.currentPvpConfigs.raffle or {}
  elseif sortId == 4 then
    return self.currentPvpConfigs.ranking or {}
  end
end

function CommonCompetitionManager:getConfigByLang(config)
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

function CommonCompetitionManager:getCachePvpRankConfigData()
  return self.currentPvpRankConfigs or {}
end

function CommonCompetitionManager:getPvPActivityState()
  local state = 0
  if not self.currentPvpConfigs or not self.currentPvpConfigs.basic then
    return state
  end
  local currentTime = os.time(os.date("!*t", getServerNow())) + GameZoneCsv:getTimeZone(get_game_country()) * 60
  local startTime = self:strConvertToUnixTime(self.currentPvpConfigs.basic.basicCondition.timeStart, self.currentPvpConfigs.basic.basicCondition.localTimeSwitch)
  local endTime = self:strConvertToUnixTime(self.currentPvpConfigs.basic.basicCondition.timeEnd, self.currentPvpConfigs.basic.basicCondition.localTimeSwitch)
  if self.currentPvpConfigs and next(self.currentPvpConfigs) then
    if currentTime < startTime then
      state = 0
    elseif currentTime >= startTime and currentTime < endTime then
      state = 1
    else
      state = 2
    end
  end
  return state
end

function CommonCompetitionManager:getPvPRankActivityState()
  local state = 0
  if not self.currentPvpRankConfigs then
    return state
  end
  local currentTime = os.time(os.date("!*t", getServerNow())) + GameZoneCsv:getTimeZone(get_game_country()) * 60
  local startTime = self:strConvertToUnixTime(self.currentPvpRankConfigs.activityStartTime, self.currentPvpRankConfigs.timeType)
  local endTime = self:strConvertToUnixTime(self.currentPvpRankConfigs.activityEndTime, self.currentPvpRankConfigs.timeType)
  local receiveEndTime = self:strConvertToUnixTime(self.currentPvpRankConfigs.autoAwardReceiveTime, self.currentPvpRankConfigs.timeType)
  if self.currentPvpRankConfigs and next(self.currentPvpRankConfigs) then
    if currentTime < startTime then
      state = 0
    elseif currentTime >= startTime and currentTime < endTime then
      state = 1
    elseif currentTime >= endTime and currentTime < receiveEndTime then
      state = 2
    else
      state = 3
    end
  end
  return state
end

function CommonCompetitionManager:nextUpdateRemainTime(time)
  local currentTime = os.time(os.date("!*t", getServerNow())) + GameZoneCsv:getTimeZone(get_game_country()) * 60
  local updateTime = self:strConvertToUnixTime(time, self.currentPvpConfigs.basic.basicCondition.localTimeSwitch)
  return updateTime - currentTime
end

function CommonCompetitionManager:getCurrentRewardState()
  local ownInfoData = self:getRankOwnInfoData()
  local actState = self:getPvPRankActivityState()
  local localConfigs = self:getCachePvpRankConfigData()
  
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

function CommonCompetitionManager:strConvertToUnixTime(strTime, timeType)
  local unix_time = self:convertTimeToStamp(strTime)
  if timeType == 0 then
    unix_time = unix_time + GameZoneCsv:getTimeZone(get_game_country()) * 60
  end
  return unix_time
end

function CommonCompetitionManager:showPlayerCenterInfo(uin)
  SearchPlayerByUin(uin)
end

function CommonCompetitionManager:pvpEventReport(scenceId, eventName, uiName, action, param)
  standReportEvent(scenceId, eventName, uiName, action, param)
end

function CommonCompetitionManager:setRankOwnInfoData(data)
  self.rankOwnInfoData = data
end

function CommonCompetitionManager:getRankOwnInfoData()
  return self.rankOwnInfoData
end

function CommonCompetitionManager:sortCacheRankInfo(rankOwnInfo)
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

function CommonCompetitionManager:getPvpOwnInfo(showLoop, requestCallback)
  if self.isPullOwnRankRequesting then
    return
  end
  threadpool:work(function()
    self.isPullOwnRankRequesting = true
    local configUrls = self:getPvpConfigUrl()
    local postStr = self:generateActServerParam(1)
    if postStr == "" then
      self.isPullOwnRankRequesting = false
      return
    end
    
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
          if ret.data.get_limit and ret.data.get_limit.code == ErrorCode.OK then
            rankOwnInfoData.pvplimit = ret.data.get_limit.data or {}
          end
          rankOwnInfoData = GetInst("CommonCompetitionManager"):sortCacheRankInfo(rankOwnInfoData)
          self:refreshCommonCompetitionEnterBtnRed()
          GetInst("CommonCompetitionManager"):setRankOwnInfoData(rankOwnInfoData)
          if requestCallback then
            self.isPullOwnRankRequesting = false
            requestCallback()
          end
        end
      end
      self.isPullOwnRankRequesting = false
    end
    
    GetInst("CommonCompetitionManager"):pullDataByPost(configUrls, postStr, callback, showLoop)
  end)
end

function CommonCompetitionManager:refreshCommonCompetitionEnterBtnRed(regTime)
  local redPointTag = getglobal("MiniLobbyFrameTopActivityRoomBoxCommonCompetitionBtnRedTag")
  local regsterTime = regTime and regTime or {startDay = 1, endDay = 9999}
  if GetInst("RedPointManager"):IsNewUser(regsterTime) then
    if self:isDailyFirstEnter() == 1 then
      redPointTag:Hide()
    else
      redPointTag:Show()
    end
  elseif IsMinilobbyFrameFirstShow() then
    redPointTag:Hide()
  elseif self:isDailyFirstEnter() == 1 then
    redPointTag:Hide()
  else
    redPointTag:Show()
  end
end

function CommonCompetitionManager:resetRequestDataFlag()
  self.isPullOwnRankRequesting = false
end

function CommonCompetitionManager:isDailyFirstEnter()
  local cacheKey = string.format("%s%s", "CommonCompetitionEvent", os.date("%Y-%m-%d", getServerNow()))
  return getkv(cacheKey) or 0
end

function CommonCompetitionManager:setDailyFirstEnter()
  local cacheKey = string.format("%s%s", "CommonCompetitionEvent", os.date("%Y-%m-%d", getServerNow()))
  return setkv(cacheKey, 1)
end

function CommonCompetitionManager:pullPvpRankConfigs(url, callback)
  if url then
    local loopTag = "file:CommonCompetitionManager - func:pullRankConfigs"
    ShowLoadLoopFrame(true, loopTag)
    local action_url
    action_url = string.gsub(url, "^%s*(.-)%s*$", "%1")
    if not action_url or action_url == "" then
      return
    end
    if self:isPvpConfigExists(action_url) then
      local data = self:loadLocalPvpRankConfigs(action_url)
      if callback then
        HideLoadLoopFrameByTag(loopTag)
        callback(data)
      end
    else
      self:pullCdnPvpConfig(action_url, false, function(filename)
        print("pull rankConfig: ", filename)
        local data = self:loadLocalPvpRankConfigs(action_url)
        if callback then
          HideLoadLoopFrameByTag(loopTag)
          callback(data)
        end
      end)
    end
  end
end

function CommonCompetitionManager:pullCommonMainConfigs(callback)
  local reqUrl = UrlPath:GetAddress(UrlPathConf.CommonCompetitionConfigInterf)
  local loopTag = "file:CommonCompetitionManager - func:pullCommonMainConfigs"
  ShowLoadLoopFrame(true, loopTag)
  local ip, uid = nil, AccountManager:getUin()
  
  local function getFunc(_ip, _uid)
    local config = ConfigLoaderMgr:GetConfig(DynamicConfigName.activity_list)
    if config then
      local data = self:getDynamicCfg()
      local ret = {
        code = 200,
        message = "\232\175\183\230\177\130\230\136\144\229\138\159",
        data = data,
        success = true
      }
      if callback then
        callback(table2json(ret))
      end
      return
    end
  end
  
  if uid == nil or tonumber(uid) == 0 then
    uid = nil
  end
  getFunc(ip, uid)
end

function CommonCompetitionManager:getDynamicCfg()
  local config = ConfigLoaderMgr:GetConfig(DynamicConfigName.activity_list)
  local retTable = {}
  for i, v in ipairs(config) do
    if CanViewNoticeService:checkCanAdd(v.basic) then
      table.insert(retTable, v)
    end
  end
  return retTable
end

function CommonCompetitionManager:generateReqParam(ip, uid)
  local zoneInfo = GameZoneCsv:countryGameZone(get_game_country())
  local reqParam = {
    channel = GetClientInfo():getApiId() or "nil",
    country = get_game_country() or "nil",
    pageNum = 1,
    pageSize = 50,
    version = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil",
    uid = uid,
    ip = ip
  }
  if isTest then
    reqParam.country = "JP"
    reqParam.channel = "0.59.8"
    reqParam.uid = 1000055435
  end
  local country = reqParam.country
  if country then
    local index_ = string.find(country, "_")
    if index_ then
      country = string.sub(country, 1, index_ - 1)
    end
  end
  reqParam.country = country
  return reqParam
end

function CommonCompetitionManager:getPvpRankRewardProp(callback_)
  threadpool:work(function()
    local configUrls = GetInst("CommonCompetitionManager"):getPvpConfigUrl()
    local postStr = GetInst("CommonCompetitionManager"):generateActServerParam(3)
    if postStr == "" then
      return
    end
    
    local function callback(retStr)
      if retStr then
        MiniLog("resp: ", retStr)
        local ok, ret = pcall(JSON.decode, JSON, retStr)
        if ok and type(ret) == "table" and ret.code == ErrorCode.OK then
          if callback_ then
            callback_(ret)
          end
        else
          ShowGameTips(GetS(50655))
        end
      else
        ShowGameTips(GetS(50655))
      end
    end
    
    GetInst("CommonCompetitionManager"):pullDataByPost(configUrls, postStr, callback, true)
  end)
end

function CommonCompetitionManager:getRewardPropIconTexture(item_, id_)
  local itemDef = ItemDefCsv:get(id_)
  local texture_path = ""
  if itemDef and itemDef.Icon then
    local first_ = string.sub(itemDef.Icon, 1, 1)
    if first_ == "@" then
      texture_path = "ui/rideicons/" .. string.sub(itemDef.Icon, 2) .. ".png"
    elseif first_ == "#" then
      texture_path = "ui/roleicons/" .. string.sub(itemDef.Icon, 2) .. ".png"
    elseif first_ == "h" then
      if string.sub(itemDef.Icon, 1, 2) == "hf" then
        texture_path = HeadFrameCtrl:getTexPath(tonumber(string.sub(itemDef.Icon, 3)))
      end
    elseif first_ == "$" or first_ == "[" or first_ == "<" then
      Log("call SetItemIcon =" .. id_)
    elseif IsWeaponSkinIcon(itemDef) then
      local iconID = tonumber(string.sub(itemDef.Icon, 4)) or 0
      texture_path = "ui/gunicons/" .. iconID .. ".png"
    elseif not itemDef.Icon or #itemDef.Icon == 0 then
    else
      texture_path = "items/" .. itemDef.Icon .. ".png"
    end
  end
  return texture_path
end

function CommonCompetitionManager:OnGetCompetitionCoins(eventName, msg)
  local treasureMgr = GetInst("CompetitionLotteryMgr")
  self.competitionRewardCoins = treasureMgr:onGetTaskGift(nil, msg)
  if GetInst("MiniUIManager"):GetCtrl("CommonCompetition") then
    GetInst("MiniUIManager"):GetCtrl("CommonCompetition"):updateRightActionPanel()
  end
end

function CommonCompetitionManager:OnGetReceiveGifts(eventName, msg)
  if msg.code == ErrorCode.OK then
    if msg.data == nil then
      return
    end
    local giftsId = {}
    for giftId, v in pairs(msg.data) do
      local giftInfo = {
        id = v.id,
        num = v.num,
        quality = 0
      }
      table.insert(giftsId, giftInfo)
    end
    CompetitionLotteryService:CreateTaskMsg()
    CompetitionLotteryService:SetGetTaskCfg()
    CompetitionLotteryService:SendTaskMsg()
    CompetitionLotteryMgr:OpenRewardView(giftsId)
  end
end

function CommonCompetitionManager:OnGetTaskRewardState(eventName, msg)
  if msg.code == ErrorCode.OK then
    if msg.data == nil then
      return
    end
    local loginTaskId = self:getTaskIdByType(UserTaskReportType.UserTaskReportType_LoginEveryDay)
    local shareTaskId = self:getTaskIdByType(UserTaskReportType.UserTaskReportType_WorldCupShare)
    local playAdTaskId = self:getTaskIdByType(UserTaskReportType.UserTaskReportType_WorldCupAD)
    for k, taskItem in pairs(msg.data) do
      if taskItem.task_id == loginTaskId or taskItem.task_id == shareTaskId or taskItem.task_id == playAdTaskId then
        if not self.taskRewardStateData then
          self.taskRewardStateData = {}
        end
        self.taskRewardStateData[taskItem.task_id] = taskItem
        if taskItem.task_id == playAdTaskId then
          local adstate = self:getTaskRewardStateByType(UserTaskReportType.UserTaskReportType_WorldCupAD)
          if adstate == TaskStatueTreasureEnum.TaskCompleted then
            self:reqObtainTaskRewardByType(UserTaskReportType.UserTaskReportType_WorldCupAD)
          end
        end
      end
    end
    if GetInst("MiniUIManager"):GetCtrl("CommonCompetition") then
      GetInst("MiniUIManager"):GetCtrl("CommonCompetition"):updateRightActionPanel()
    end
  end
end

function CommonCompetitionManager:getCompetitionRewardConins()
  return self.competitionRewardCoins
end

function CommonCompetitionManager:getTaskRewardStateByType(taskType, respObj)
  if self.taskRewardStateData and next(self.taskRewardStateData) then
    local taskId = self:getTaskIdByType(taskType)
    if self.taskRewardStateData and self.taskRewardStateData[taskId] then
      if respObj then
        return self.taskRewardStateData[taskId]
      else
        return self.taskRewardStateData[taskId].task_status
      end
    end
  end
  local taskData = self:reqTaskRewardState(taskType)
  if respObj then
    return taskData
  else
    return taskData and taskData.task_status or nil
  end
end

function CommonCompetitionManager:reqTaskRewardState(taskType)
  local mpetitionLotteryMgr = GetInst("CompetitionLotteryMgr")
  return mpetitionLotteryMgr:GetTaskStatusByType(tostring(taskType))
end

function CommonCompetitionManager:reqCurrentTaskCfg(taskType)
  local mpetitionLotteryMgr = GetInst("CompetitionLotteryMgr")
  return mpetitionLotteryMgr:GetTaskCfgByType(tostring(taskType))
end

function CommonCompetitionManager:getTaskIdByType(taskType)
  local taskCfgItem = self:reqCurrentTaskCfg(taskType)
  if taskCfgItem and taskCfgItem[1] and next(taskCfgItem[1]) then
    return taskCfgItem[1].task_id
  end
  return nil
end

function CommonCompetitionManager:reqObtainTaskRewardByType(taskType)
  local taskId = self:getTaskIdByType(taskType)
  if taskId then
    CompetitionLotteryService:CreateTaskMsg()
    CompetitionLotteryService:SetReceiveGift(taskId)
    CompetitionLotteryService:SendTaskMsg()
  end
end

function CommonCompetitionManager:reportTaskRewardState(taskType)
  local taskMgr = GetInst("UserTaskTriggerManager")
  return taskMgr:TriggerUserTask(taskType, -1, 1, nil, nil, true)
end

function CommonCompetitionManager:playCompetitionAd()
  local adPosition = 34
  local ad_platform_id = 0
  
  local function adPlaySuccess()
    local adPlatform = {platform_id = ad_platform_id}
    local code, result = AccountManager:ad_finish(adPosition, adPlatform)
    self:reportTaskRewardState(UserTaskReportType.UserTaskReportType_WorldCupAD)
    statisticsGameEventNew(1302, id, adPosition, "", "", "", "", "", "commoncompetitionAd")
    AD_StandReportEventResult("0", adPosition)
  end
  
  local function adPlayFailed(resultCode)
    print("===##playCompetitionAd: adPlayFailed")
    AD_StandReportEventResult("0", adPosition, true, resultCode)
  end
  
  if IsAdUseNewLogic(adPosition) then
    local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(adPosition)
    if curWatchADType and id then
      ad_platform_id = id
      statisticsGameEventNew(1301, id, adPosition, "", "", "", GetCurrentCSRoomId())
      AD_StandReportEventShow("0", adPosition, true)
      ad_data_new.curADCallBack = adPlaySuccess
      ad_data_new.curADFailedCallBack = adPlayFailed
      t_ad_data.positionId = adPosition
      GetInst("AdService"):Ad_StartPlay(adPosition, function()
        local isSuccess = Advertisement:request(curWatchADType, id, adPosition)
        AD_StandReportEventActive(0, adPosition)
      end)
    end
  else
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(adPosition)
    if curWatchADType and id then
      ad_platform_id = id
      AD_StandReportEventShow("0", adPosition, true)
      statisticsGameEventNew(1301, id, adPosition, "", "", "", GetCurrentCSRoomId())
      t_ad_data.curADCallBack = adPlaySuccess
      t_ad_data.curADFailedCallBack = adPlayFailed
      local isSuccess = Advertisement:request(curWatchADType, id, adPosition)
      AD_StandReportEventActive(0, adPosition)
    end
  end
end

function CommonCompetitionManager:getLuaTimeZone()
  local now = os.time()
  return os.difftime(now, os.time(os.date("!*t", now)))
end

function CommonCompetitionManager:directOpenCommonCompetitionRank()
  local cfg = CanViewActivity:GetCfgById(1082)
  if not cfg then
    ShowGameTips(GetS(55303))
    return
  end
  self:openPvpEventByNotice(nil, function()
    if not self:hitPvpLocalConfigs() then
      return
    end
    local rankOwnInfoData = GetInst("CommonCompetitionManager"):getRankOwnInfoData()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_newNoviceTask",
      "miniui/miniworld/activity_commonCompetition_main"
    })
    GetInst("MiniUIManager"):OpenUI("cup_pvp", "miniui/miniworld/activity_commonCompetition_main", "CommonCompetitionRankAutoGen", {param = rankOwnInfoData})
  end)
end

function CommonCompetitionManager:directOpenCommonCompetitionActionReward()
  local cfg = CanViewActivity:GetCfgById(1082)
  if not cfg then
    ShowGameTips(GetS(55303))
    return
  end
  self:openPvpEventByNotice(nil, nil, function()
    GetInst("CompetitionLotteryMgr"):OpenLotteryView()
  end)
end
