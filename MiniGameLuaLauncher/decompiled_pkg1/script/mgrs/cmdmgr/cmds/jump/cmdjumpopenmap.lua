local cmdJumpOpenMap = ClassEx("cmdJumpOpenMap", ClassList.cmdBase)

function cmdJumpOpenMap:onInit()
  self.schedulerKey_Down = nil
  self.schedulerKey_SingleLogic = nil
  self.mapInfo = nil
  self.maxDownloadTime = 30
  self.downloadingTime = 0
  self.waitTime = 0
end

function cmdJumpOpenMap:onEnter()
  GetInst("jumpMgr"):skipAnyGuide()
  local param = self.mParam.param
  if param.type == "online" then
    self:enterMapByOnline(param.cid)
    if self.mParam.callBack then
      self.mParam.callBack()
    end
    self:endSelf()
  elseif param.type == "single" then
    if CheckUin() and ActivityMainCtrl.def and ns_version and ns_version.forceReqMapInDownload == 1 then
      self:singleLogic()
    else
      local cdTime = 0.5
      local repeatCount = 9999999999999
      self.schedulerKey_SingleLogic = GetInst("MiniUIScheduler"):regGloabel(function()
        self.waitTime = self.waitTime + cdTime
        self:singleLogic()
      end, cdTime, repeatCount, nil, false)
    end
  end
end

function cmdJumpOpenMap:onExit()
  self:_stopSchedule_singleLogic()
  self:_stopSchedule_down()
end

function cmdJumpOpenMap:singleLogic()
  if self.waitTime >= GameEnum.DeeplinkCfg.maxWaitTime then
    self:_stopSchedule_singleLogic()
    self.mParam.callBack()
    self:endSelf()
    ShowGameTips(GetS(3752), 3)
    return
  end
  if not (CheckUin() and ActivityMainCtrl.def and ns_version) or ns_version.forceReqMapInDownload ~= 1 then
    return
  end
  self:_stopSchedule_singleLogic()
  local param = self.mParam.param
  if self:getIsDownloaded(param.cid) then
    self:enterMapBySingle(param.cid)
    self.mParam.callBack()
    self:endSelf()
  else
    ReqMapInfo({
      param.cid
    }, function(maps)
      local mapInfo = maps[1]
      if mapInfo and mapInfo.owid then
        self.mapInfo = mapInfo
        local isSuccess = self:downLoadMap(mapInfo)
        if isSuccess then
          self:enterMapBySingle(param.cid)
          self.mParam.callBack()
          self:endSelf()
        else
          self:beginListenDowndState()
        end
      end
    end)
  end
end

function cmdJumpOpenMap:enterMapBySingle(oriCid)
  local map = mapservice.mapInfoCache[oriCid]
  local standby1 = ""
  if map.realowneruin == AccountManager:getUin() then
    standby1 = "1"
  else
    standby1 = "2"
  end
  standby1 = standby1 .. "1"
  standby1 = standby1 .. tostring(getMapWorldType(map))
  InsertStandReportGameOpenParamArg({
    standby1 = standby1,
    sceneid = 9999,
    cardid = "DEEPLINK",
    compid = "Jump_atuo_single"
  })
  GetInst("ReportGameDataManager"):NewGameLoadParam("9999", "DEEPLINK", "Jump_atuo_single")
  EnterDownloadedMap(map)
end

function cmdJumpOpenMap:enterMapByOnline(oriCid)
  if SetCurrentSceneForCloudServer and type(SetCurrentSceneForCloudServer) == "function" then
    SetCurrentSceneForCloudServer(CloudEnterGameScene.activity)
  end
  ReqMapInfo({oriCid}, function(maps)
    EnterMap(maps, nil, function(ret)
      if not ret then
        ShowGameTips(GetS(35888))
      end
    end)
    InsertStandReportGameJoinParamArg({
      sceneid = 9999,
      cardid = "DEEPLINK",
      compid = "Jump_atuo_mult"
    })
    GetInst("ReportGameDataManager"):NewGameJoinParam("9999", "DEEPLINK", "Jump_atuo_mult")
  end)
end

function cmdJumpOpenMap:downLoadMap(mapInfo)
  local options = {}
  local btnstate = GetMapDownloadBtnState(mapInfo)
  if btnstate.buttontype == DOWNBTN_DOWNLOAD then
    if mapInfo.worldtype ~= 9 and GetDownArchiveNum() >= DownArchiveMaxNum() then
      ShowGameTips(GetS(28), 3)
      return false
    end
    if mapInfo.worldtype == 9 and GetDownArchiveNum() >= DownArchiveMaxNum() then
      ShowGameTips(GetS(7571), 3)
      return false
    end
    if getglobal("MiniWorksFrame"):IsShown() and mapservice.net_flow.wait and mapservice.net_flow.wait > 0 then
      if GetClientInfo():getApiId() == 999 then
        mapservice.net_flow.wait = 2
      end
      if t_ad_data.canShow(12) then
        OnReqWatchADDownMap()
      end
      SetWaitDownMapFrame(mapInfo, options, mapservice.net_flow.wait)
      return false
    else
      ReqDownloadNewMap(mapInfo, options)
      return false
    end
  elseif btnstate.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
    if IsUIFrameShown("LoadingFrame") then
      DelayContinueDownloadMap(mapInfo, 5)
    end
    return false
  elseif btnstate.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
    CSOWorld:ContinueDownloadMap(mapInfo)
  elseif btnstate.buttontype == DOWNBTN_ENTERWORLD then
    return true
  end
end

function cmdJumpOpenMap:beginListenDowndState()
  local cdTime = 0.5
  local repeatCount = 9999999999999
  self.schedulerKey_Down = GetInst("MiniUIScheduler"):regGloabel(function()
    self.downloadingTime = self.downloadingTime + cdTime
    if self:getIsDownloaded(self.mParam.param.cid) then
      self:enterMapBySingle(self.mParam.param.cid)
      self.mParam.callBack()
      self:endSelf()
      return
    end
    if self.downloadingTime >= self.maxDownloadTime then
      self:_stopSchedule_down()
      self.mParam.callBack()
      self:endSelf()
    end
  end, cdTime, repeatCount, nil, false)
end

function cmdJumpOpenMap:getIsDownloaded(cid)
  local isDownloaded = false
  local map = mapservice.mapInfoCache[cid]
  if map then
    for i = 0, AccountManager:getMyWorldList():getNumWorld() - 1 do
      local wdesc = AccountManager:getMyWorldList():getWorldDesc(i)
      if wdesc then
        local from_http = wdesc.fromHttp
        local from_tdr = from_http == 0
        if (wdesc.worldid == map.owid or wdesc.fromowid == map.owid) and from_tdr == map.from_tdr then
          isDownloaded = true
          break
        end
      end
    end
  else
    for i = 0, AccountManager:getMyWorldList():getNumWorld() - 1 do
      local wdesc = AccountManager:getMyWorldList():getWorldDesc(i)
      if wdesc and wdesc.worldid == cid then
        isDownloaded = true
        break
      end
    end
  end
  return isDownloaded
end

function cmdJumpOpenMap:_stopSchedule_singleLogic()
  if self.schedulerKey_SingleLogic then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey_SingleLogic)
    self.schedulerKey_SingleLogic = nil
  end
end

function cmdJumpOpenMap:_stopSchedule_down()
  if self.schedulerKey_Down then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey_Down)
    self.schedulerKey_Down = nil
  end
end
