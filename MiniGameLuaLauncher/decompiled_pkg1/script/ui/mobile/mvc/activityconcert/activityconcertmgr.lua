local ActivityConcertMgrCls = Class("ActivityConcertMgrCls")
_G.ActivityConcertMgr = nil

function ActivityConcertMgrCls:GetInst()
  if not _G.ActivityConcertMgr then
    _G.ActivityConcertMgr = ClassList.ActivityConcertMgrCls.instance()
    _G.ActivityConcertMgr:AfterInit()
  end
  return _G.ActivityConcertMgr
end

function ActivityConcertMgrCls:Init()
end

function ActivityConcertMgrCls:AfterInit()
  print("=======ActivityConcertMgrCls:Init()=======")
  self.data = {}
  self.theadTimerIds = {}
  self:SetConcertConfig()
end

function ActivityConcertMgrCls:IsSwitch()
  return self.data.switch
end

function ActivityConcertMgrCls:CheckNullString(value)
  if "string" == type(value) and 0 < #value then
    return true
  else
    return false
  end
end

function ActivityConcertMgrCls:SetConcertConfig(cfg)
  cfg = cfg or {}
  self.data.switch = self:ParseCfgForSwitch(cfg)
  self.data.needUpVersion = false
  local version_min = cfg.version_min
  local curVersion = GetClientInfo():GetClientVersion()
  local targetVersion = 0
  if version_min then
    targetVersion = GetClientInfo():clientVersionFromStr(version_min)
    if curVersion < targetVersion then
      self.data.needUpVersion = true
    end
  end
  self.data.activity_key = cfg.activity_key or ""
  self.data.iconUrl = cfg.icon_url or ""
  self.data.iconName = cfg.icon_name or ""
  self.data.titleName = cfg.title_name
  self.data.userTaskKey = cfg.user_task_key or ""
  self.data.timeCfg = {}
  self.data.timeCfg.actShowTimeStamp = self:ConvertTimeStamp(cfg.act_show_time) or 0
  self.data.timeCfg.beginTimeStamp = self:ConvertTimeStamp(cfg.begin_time) or 0
  self.data.timeCfg.upfontJoinSecond = cfg.upfont_join_second or 0
  self.data.timeCfg.durationSecond = cfg.duration_second or 0
  self.data.timeCfg.actHideDelaySecond = cfg.act_hide_delay_second or 0
  self.data.contentCfg = {}
  self.data.contentCfg.activityHint = cfg.activity_hint or ""
  self.data.contentCfg.concertTitle = cfg.concert_title or ""
  self.data.contentCfg.concertDesc = cfg.concert_desc or ""
  self.data.contentCfg.spreadImg = cfg.spread_img or ""
  self.data.facePicCfg = {}
  if "table" == type(cfg.act_face_cfg) and next(cfg.act_face_cfg) then
    local neteFaceCfg = cfg.act_face_cfg
    if self:CheckNullString(neteFaceCfg.face_img) then
      self.data.facePicCfg.picUrl = self:CheckNullString(neteFaceCfg.face_img) and neteFaceCfg.face_img or nil
      self.data.facePicCfg.gotoImgUrl = self:CheckNullString(neteFaceCfg.gotobtn_img) and neteFaceCfg.gotobtn_img or nil
      self.data.facePicCfg.closeArchor = neteFaceCfg.closebtn_anchor
      self.data.facePicCfg.gotoArchor = neteFaceCfg.gotobtn_anchor
    end
  end
  self.data.musicsIds = {}
  local musics = "table" == type(cfg.musics_ids) and cfg.musics_ids or {}
  for _, musicId in ipairs(musics) do
    table.insert(self.data.musicsIds, musicId)
  end
  self.data.whiteSongDurationLimit = cfg.white_cfg_song_duration or 0
  self.data.whiteUinStr = cfg.white_cfg_uin
  G_PostGameEvent_Lua_Custom_Event("Act_Concert_St_Sefresh")
  self:RefreshTimer()
end

function ActivityConcertMgrCls:RefreshTimer()
  for key, value in pairs(self.theadTimerIds) do
    threadpool:kick(value)
  end
  self.theadTimerIds = {}
  if self:IsSwitch() then
    local times = {}
    table.insert(times, self:ActivityStartLeftTimeStamp())
    table.insert(times, self:ConcertStartLeftTimeStamp())
    table.insert(times, self:ConcertEndLeftTimeStamp())
    table.insert(times, self:ActivityEndLeftTimeStamp())
    for _, time in ipairs(times) do
      if 0 < time then
        local key = gen_gid()
        local gid = threadpool:delay(time + 1, function()
          self.theadTimerIds[key] = nil
          G_PostGameEvent_Lua_Custom_Event("Act_Concert_St_Sefresh")
        end)
        self.theadTimerIds[key] = gid
      end
    end
  end
end

function ActivityConcertMgrCls:CheckWhiteUin(whiteUinStr)
  if "string" == type(whiteUinStr) then
    local uins = string.split(whiteUinStr, ",")
    if "table" == type(uins) and next(uins) then
      local myuinStr = tostring(AccountManager:getUin())
      for _, value in ipairs(uins) do
        if myuinStr == value then
          return true
        end
      end
    end
  end
  return false
end

function ActivityConcertMgrCls:ParseCfgForSwitch(nsCfg)
  print("ActivityConcertMgrCls ParseCfgForSwitch")
  if "table" ~= type(nsCfg) then
    return false
  end
  if self:CheckWhiteUin(nsCfg.white_cfg_uin) then
    nsCfg.onshow = 1
  end
  local onshow = nsCfg.onshow or 0
  if onshow ~= 1 then
    return false
  end
  local apiids = nsCfg.apiids or ""
  local apiidsTb = StringSplit(apiids, ",") or {}
  local apiids_no = nsCfg.apiids_no or ""
  local apiids_noTb = StringSplit(apiids_no, ",") or {}
  local version_max = nsCfg.version_max
  if next(apiidsTb) then
    local bFind = false
    for _, value in pairs(apiidsTb) do
      if value == tostring(GetClientInfo():GetAppId()) then
        bFind = true
        break
      end
    end
    if not bFind then
      return false
    end
  end
  if next(apiids_noTb) then
    for _, value in pairs(apiids_noTb) do
      if value == tostring(GetClientInfo():GetAppId()) then
        return false
      end
    end
  end
  local curVersion = GetClientInfo():GetClientVersion()
  local targetVersion = 0
  if version_max then
    targetVersion = GetClientInfo():clientVersionFromStr(version_max)
    if curVersion > targetVersion then
      return false
    end
  end
  return true
end

function ActivityConcertMgrCls:GetContentCfg()
  return self.data.contentCfg
end

function ActivityConcertMgrCls:GetMusicIds()
  return self.data.musicsIds
end

function ActivityConcertMgrCls:GetIconUrl()
  return self.data.iconUrl
end

function ActivityConcertMgrCls:GetIconName()
  return self.data.iconName
end

function ActivityConcertMgrCls:GetTitleName()
  return self.data.titleName or ""
end

function ActivityConcertMgrCls:GetFacePicCfg()
  return self.data.facePicCfg
end

function ActivityConcertMgrCls:GetWhiteSongDurationLimit()
  if self:CheckWhiteUin(self.data.whiteUinStr) then
    return self.data.whiteSongDurationLimit
  end
  return 0
end

function ActivityConcertMgrCls:CheckIsInActivityPeroid()
  local ret = false
  if not self:IsSwitch() then
  else
    repeat
      local timeStamp = AccountManager:getSvrTime()
      local timeCfg = self.data.timeCfg
      ret = timeStamp > timeCfg.actShowTimeStamp and timeStamp < timeCfg.beginTimeStamp + timeCfg.durationSecond + timeCfg.actHideDelaySecond
      break -- pseudo-goto
    until true
  end
  return ret
end

function ActivityConcertMgrCls:GetConcertPlayPeroid()
  local ret = 1
  local lefttime = 0
  if not self:IsSwitch() then
  else
    repeat
      local timeStamp = AccountManager:getSvrTime()
      local timeCfg = self.data.timeCfg
      if timeStamp <= timeCfg.beginTimeStamp then
        ret = -1
        lefttime = self:ConcertStartLeftTimeStamp()
      elseif timeStamp <= timeCfg.beginTimeStamp + timeCfg.durationSecond then
        ret = 0
        lefttime = self:ConcertEndLeftTimeStamp()
      else
        ret = 1
        break -- pseudo-goto
      end
    until true
  end
  return ret, lefttime
end

function ActivityConcertMgrCls:CheckIsInConcertJoinPeroid()
  local ret = false
  if not self:IsSwitch() then
  else
    repeat
      local timeStamp = AccountManager:getSvrTime()
      local timeCfg = self.data.timeCfg
      ret = timeStamp > timeCfg.beginTimeStamp - timeCfg.upfontJoinSecond and timeStamp < timeCfg.beginTimeStamp + timeCfg.durationSecond
      break -- pseudo-goto
    until true
  end
  return ret
end

function ActivityConcertMgrCls:ConcertStartLeftTimeStamp()
  local curSvrTime = AccountManager:getSvrTime()
  local timeCfg = self.data.timeCfg
  local leftTimeStamp = timeCfg.beginTimeStamp - curSvrTime
  leftTimeStamp = 0 <= leftTimeStamp and leftTimeStamp or -1
  return leftTimeStamp
end

function ActivityConcertMgrCls:ConcertEndLeftTimeStamp()
  local curSvrTime = AccountManager:getSvrTime()
  local timeCfg = self.data.timeCfg
  local leftTimeStamp = timeCfg.beginTimeStamp + timeCfg.durationSecond - curSvrTime
  leftTimeStamp = 0 <= leftTimeStamp and leftTimeStamp or -1
  return leftTimeStamp
end

function ActivityConcertMgrCls:ActivityStartLeftTimeStamp()
  local curSvrTime = AccountManager:getSvrTime()
  local timeCfg = self.data.timeCfg
  local leftTimeStamp = timeCfg.actShowTimeStamp - curSvrTime
  leftTimeStamp = 0 <= leftTimeStamp and leftTimeStamp or -1
  return leftTimeStamp
end

function ActivityConcertMgrCls:ActivityEndLeftTimeStamp()
  local curSvrTime = AccountManager:getSvrTime()
  local timeCfg = self.data.timeCfg
  local leftTimeStamp = timeCfg.beginTimeStamp + timeCfg.durationSecond + timeCfg.actHideDelaySecond - curSvrTime
  leftTimeStamp = 0 <= leftTimeStamp and leftTimeStamp or -1
  return leftTimeStamp
end

function ActivityConcertMgrCls:ConvertTimeStamp(timeStr)
  if not timeStr then
    return 0
  end
  local _, _, n_year, n_month, n_day, n_hour, n_min, n_sec = string.find(timeStr, "(%d+)%p(%d+)%p(%d+)%p*%s*(%d*)%p*(%d*)%p*(%d*)")
  local tt = os.time({
    year = tonumber(n_year or 1970),
    month = tonumber(n_month or 1),
    day = tonumber(n_day or 1),
    hour = tonumber(n_hour or 0),
    min = tonumber(n_min or 0),
    sec = tonumber(n_sec or 0)
  })
  return tt
end

function ActivityConcertMgrCls:MonthDay2Number(month, day)
  month = month or 1
  day = day or 1
  return month * 100 + day
end

function ActivityConcertMgrCls:Number2MonthDay(timeNum)
  timeNum = timeNum or self.data.defaultBirth
  local month = math.floor(timeNum / 100)
  local day = timeNum % 100
  return month, day
end

function ActivityConcertMgrCls:Time2MonthDay(time)
  time = time or AccountManager:getSvrTime()
  local month = tonumber(os.date("%m", time))
  local day = tonumber(os.date("%d", time))
  return month, day
end

function ActivityConcertMgrCls:Time2HourMinSec(time)
  time = time or 0
  return string.format("%02d:%02d:%02d", math.floor(time / 3600), math.floor(time % 3600 / 60), math.floor(time % 60))
end

function ActivityConcertMgrCls:DownloadPic(url, picTex)
  if url == nil or url == "" then
    picTex:SetTexture("ui/mobile/texture0/bigtex/img_map_graychart.png")
    return
  end
  local tmpPath = g_download_root .. "concert_" .. gFunc_getmd5(url) .. ".tmp"
  local szFilepath = g_download_root .. "concert_" .. gFunc_getmd5(url) .. ".png_"
  if gFunc_isFileExist(tmpPath) then
    gFunc_deleteStdioFile(tmpPath)
  end
  if not gFunc_isFileExist(szFilepath) then
    local function downloadFinish()
      gFunc_renameStdioPath(tmpPath, szFilepath)
      
      picTex:ReleaseTexture(szFilepath)
      picTex:SetTexture(szFilepath)
    end
    
    ns_http.func.downloadPng(url, tmpPath, nil, nil, downloadFinish)
  else
    picTex:ReleaseTexture(szFilepath)
    picTex:SetTexture(szFilepath)
  end
end

function ActivityConcertMgrCls:GetActivityKey()
  return self.data.activity_key
end

function ActivityConcertMgrCls:DownloadPicWithCallBack(url, cb)
  cb = cb or function()
  end
  if url == nil or url == "" then
    cb()
    return
  end
  local tmpPath = g_download_root .. "concert_" .. gFunc_getmd5(url) .. ".tmp"
  local szFilepath = g_download_root .. "concert_" .. gFunc_getmd5(url) .. ".png_"
  if gFunc_isFileExist(tmpPath) then
    gFunc_deleteStdioFile(tmpPath)
  end
  if not gFunc_isFileExist(szFilepath) then
    local function downloadFinish()
      gFunc_renameStdioPath(tmpPath, szFilepath)
      
      cb(szFilepath)
    end
    
    ns_http.func.downloadPng(url, tmpPath, nil, nil, downloadFinish)
  else
    cb(szFilepath)
  end
end

function ActivityConcertMgrCls:CheckMinVersion(notShowTip)
  if not notShowTip and self.data.needUpVersion then
    MessageBox(4, "\229\176\143\230\165\188\230\184\169\233\166\168\230\143\144\231\164\186\239\188\140\232\167\130\231\156\139\230\188\148\229\148\177\228\188\154\233\156\128\232\166\129\230\155\180\230\150\176\229\136\176\230\156\128\230\150\176\231\137\136\230\156\172\229\147\166~")
  end
  return not self.data.needUpVersion
end

function ActivityConcertMgrCls:CheckJoinCondition()
  local ret = false
  if self:CheckMinVersion() then
    ret = true
  end
  return ret
end

function ActivityConcertMgrCls:CheckShowActivityFacePic()
end

function ActivityConcertMgrCls:ShowActivityFacePic()
  if self:CheckIsInActivityPeroid() then
    local cfg = self:GetFacePicCfg()
    if next(cfg) and cfg.picUrl then
      local urls = {}
      table.insert(urls, cfg.picUrl)
      table.insert(urls, cfg.gotoImgUrl)
      local step = #urls
      
      local function dcb(filePath)
        if filePath then
          step = step - 1
          if step == 0 then
            GetInst("UIManager"):Open("ActivityConcertFacePic", cfg)
          end
        end
      end
      
      for _, url in ipairs(urls) do
        self:DownloadPicWithCallBack(url, dcb)
      end
    end
  end
end

function ActivityConcertMgrCls:ShowActivityPaper()
  if 1 == GetInst("MiNiMusicFestivalDataMgr"):GetXmyTabShow() then
    if self:CheckMinVersion() then
      GetInst("MiNiMusicFestivalService"):OpenUI(2)
      return true
    end
  else
    ShowGameTips(self:GetTitleName() .. "\231\187\147\230\157\159\229\149\166\239\188\140\228\184\139\230\172\161\232\174\176\229\190\151\230\151\169\231\130\185\230\157\165\229\147\166")
  end
  return false
end

function ActivityConcertMgrCls:ReqJoinActivityRoom()
  if self:CheckJoinCondition() then
    local actKey = "activity_concert"
    local ret = false
    local tips
    if "string" == type(actKey) and 0 < #actKey then
      local thisSelf = self
      
      local function successCall(mapOwid, roomId)
        GetInst("UserTaskInterface"):RegConcertMapId("music_xmy", mapOwid)
      end
      
      ret, tips = GetInst("RoomService"):ReqJoinQuickupCSRoomByActivityKey(actKey, {successCall = successCall, act_key = actKey}, GetS(101402), "LoadLoopFrame2TexBg")
    end
    if not ret then
      ShowGameTips(tips or GetS(35888))
    end
  end
end

ActivityConcertMgrCls:GetInst()
