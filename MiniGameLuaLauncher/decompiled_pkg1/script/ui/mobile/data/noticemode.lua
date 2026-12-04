local NoticeMode = Class("NoticeMode")
local isLoopGetNotice = false
local noticeResponseCodeTab = {OK = 200}
local isTest = IModuleConf:getBool(false, "Notice.isTest")

function NoticeMode:InitParam()
  self:InitData()
  self:SetTechReportType()
  print("NoticeMode-data-classname:", self.className)
  self:InitUrl()
  self:RegisterEvent()
end

function NoticeMode:RegisterEvent()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.MiniLobby_OnShowPushTask, self.OnEnterLobby, self)
end

function NoticeMode:SetTechReportType()
  self.techReportType = ETechRecordType.Query_Visual_Announcement_All
end

function NoticeMode:OnEnterLobby()
  if not self.enterLobbyTime then
    self.enterLobbyTime = {}
  end
  if not self.successTime then
    self.successTime = {}
  end
  local enterTime = self.enterLobbyTime[self.className]
  local successTime = self.successTime[self.className]
  if enterTime and os.time() - enterTime < 3 then
    return
  end
  if successTime and self.successUin == AccountManager:getUin() then
    return
  end
  self.enterLobbyTime[self.className] = os.time()
  self:_clearStrongPopupArray()
  self:ReqNoticeInfo(TechRecordSceneIDs.Lobby)
  if not isLoopGetNotice then
    isLoopGetNotice = true
    self:loopGetNotice()
  end
end

function NoticeMode:getStrongPopupArray()
  return self.mArray_strongPopupConfig
end

function NoticeMode:_clearStrongPopupArray()
  self.mArray_strongPopupConfig = {}
end

function NoticeMode:loopGetNotice()
  if IsMiniLobbyShown() then
    local waitTime = math.random(50, 60)
    threadpool:delay(60 * waitTime, function()
      if IsMiniLobbyShown() then
        self:ReqNoticeInfo(TechRecordSceneIDs.Lobby)
        self:loopGetNotice()
        return
      end
    end)
    return
  end
  isLoopGetNotice = false
end

function NoticeMode:ReqNoticeInfo(sceneID)
  self:InitUrl()
  local ip, uid = nil, AccountManager:getUin()
  
  local function getFunc(_ip, _uid)
    local reqParam = self:getReqParam(_ip, _uid)
    local notHaveLogin = _uid == nil
    if self.noticeType == NoticeType.CanViewNotice then
      if not sceneID then
        sceneID = TechRecordSceneIDs.Lobby
      end
      local comp_id = self.techReportType
      local server_request_id = gen_gid()
      httpServer:SendMsg(reqParam, self.reqAddress, httpServer.sendType.userInfoWithSortMd5, function(ret, user_data, http_code)
        if not user_data then
          return
        end
        if ret then
          local retTable = json2table(ret)
          if retTable and retTable.code == noticeResponseCodeTab.OK then
            if not self.successTime then
              self.successTime = {}
            end
            self.successTime[self.className] = os.time()
            self.successUin = AccountManager:getUin()
          end
          self:onReqNoticeCallback(retTable, notHaveLogin)
        else
        end
      end, true, {request_id = server_request_id, sceneID = sceneID})
    end
  end
  
  if uid == nil or tonumber(uid) == 0 then
    uid = nil
  end
  getFunc(ip, uid)
end

function NoticeMode:getReqParam(ip, uid)
  local zoneInfo = GameZoneCsv:countryGameZone(get_game_country())
  local reqParam = {
    channelCode = GetClientInfo():getApiId() or "nil",
    countryAbbr = get_game_country() or "nil",
    languageId = get_game_lang() or "nil",
    pageNum = 1,
    versionName = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil",
    pageSize = 50,
    uid = uid,
    ip = ip,
    zone = zoneInfo and zoneInfo.Zone or ""
  }
  if isTest then
    reqParam.countryAbbr = "JP"
    reqParam.channelCode = "0.59.8"
    reqParam.uid = 1000055435
    reqParam.languageId = gb_enumLang.LANGUAGE_JPN
  end
  self:dealcountryAbbr(reqParam)
  return reqParam
end

function NoticeMode:dealcountryAbbr(reqParam)
  local countryAbbr = reqParam.countryAbbr
  if countryAbbr then
    local index_ = string.find(countryAbbr, "_")
    if index_ then
      countryAbbr = string.sub(countryAbbr, 1, index_ - 1)
    end
  end
  reqParam.countryAbbr = countryAbbr
end

function NoticeMode:onReqNoticeCallback(ret, notHaveLogin)
  if ret and ret.code == noticeResponseCodeTab.OK and ret.success then
    self:_clearStrongPopupArray()
    if ret.data == nil or ret.data.list == nil then
      return
    end
    self:InitData()
    local noticeTab = ret.data.list
    for i, v in ipairs(noticeTab) do
      self:dealNoticeParam(v, notHaveLogin)
    end
  end
  if not notHaveLogin then
    ActiveMiniLobbyRotateNotice()
    self.hasSetComplete = true
  end
end

function NoticeMode:dealNoticeParam(noticeData, notHaveLogin)
  if noticeData == nil or noticeData.ann_type == nil then
    return
  end
  for i, v in pairs(noticeData) do
    if self:paramIsNull(v) then
      noticeData[i] = nil
    end
  end
  if notHaveLogin and noticeData.ann_type == Notice_annType.loading_notice then
    self:setLoadingNotice(noticeData)
  end
  if notHaveLogin then
    return
  end
  if noticeData.ann_type == Notice_annType.fine_advert_config then
    self:setAdvert(noticeData)
  end
  if noticeData.ann_type == Notice_annType.start_notice then
    self:setStartNotice(noticeData)
  end
  if noticeData.ann_type == Notice_annType.strongBullet_Pop_New then
    self:setPopNew(noticeData)
  end
end

function NoticeMode:paramIsNull(param)
  return param == "null" or param == ""
end

function NoticeMode:setStartNotice(noticeData)
  if not self.hasSetStartNotice then
    print("ns_start_notice is ", ns_start_notice)
    ns_start_notice = deep_copy_table(noticeData)
    resetLangText(ns_start_notice, "txt")
    if not ns_start_notice.txt then
      return
    end
    self.hasSetStartNotice = true
  end
end

function NoticeMode:setLoadingNotice(noticeData)
  if not self.hasSetLoadingNotice then
    ns_loading_notice = deep_copy_table(noticeData)
    if type(ns_loading_notice.loading_notice) ~= type(true) then
      ns_loading_notice.loading_notice = ns_loading_notice.loading_notice == "true"
    end
    resetLangText(ns_loading_notice, "txt")
    if not ns_loading_notice.txt then
      return
    end
    self.hasSetLoadingNotice = true
    LoadingNotice()
  end
end

function NoticeMode:setPopNew(noticeData)
  resetLangText(noticeData, "pic_url")
  if not noticeData.pic_url then
    return
  end
  noticeData.start_time = nil
  noticeData.end_time = nil
  if noticeData.apiids == "all" then
    noticeData.apiids = nil
  end
  if noticeData.version_max == "all" then
    noticeData.version_max = nil
  end
  if noticeData.whiteListStatus then
    noticeData.start_time = nil
    noticeData.end_time = nil
    noticeData.cd = 1
  end
  if check_apiid_ver_conditions(noticeData) then
    table.insert(self.mArray_strongPopupConfig, deep_copy_table(noticeData))
    GetInst("imageDownloadMgr"):downImage(noticeData.pic_url)
  end
  print("after set pop new info is", self.mArray_strongPopupConfig)
end

function NoticeMode:ChangeRemoteOsTime2LocalOsTime()
end

function NoticeMode:setAdvert(noticeData)
  if not noticeData.pic2 then
    return
  end
  self.fine_advert_config.pop_advert = self.fine_advert_config.pop_advert or noticeData.pop_advert
  self.fine_advert_config.cd = self.fine_advert_config.cd and math.min(self.fine_advert_config.cd, noticeData.cd) or noticeData.cd
  table.insert(self.fine_advert_config.fine_advert_config, deep_copy_table(noticeData))
  self.fine_advert_config.count = #self.fine_advert_config.fine_advert_config
end

function NoticeMode:InitData()
  self.hasSetStartNotice = false
  self.fine_advert_config = {
    fine_advert_config = {},
    count = 0
  }
end

function NoticeMode:InitUrl()
  self.noticeType = IModuleConf:getString(NoticeType.LuaConfigNotice, "Notice.noticeType")
  self.reqAddress = UrlPath:GetAddress(UrlPathConf.CanViewNoticeNormal)
end

if not _G.NoticeMode then
  _G.NoticeMode = ClassList.NoticeMode.instance()
end
