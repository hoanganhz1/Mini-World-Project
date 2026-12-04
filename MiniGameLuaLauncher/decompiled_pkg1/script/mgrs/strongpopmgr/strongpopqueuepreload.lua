local strongPopQueuePreload = Class("strongPopQueuePreload")
local strongPopupConfigArray = {}
local nextStartDownLoadLength = 0
local downLoadArray = {}
local currentPreLoadStartTime = 0

function strongPopQueuePreload:Invoke(dealData)
  self.completeData = {}
  strongPopupConfigArray = dealData or {}
  downLoadArray = {}
  for i, v in ipairs(strongPopupConfigArray) do
    self:CheckPreLoad(v)
  end
  MiniLog("#downLoadArray is", #downLoadArray)
  self:InvokePreLoad()
  self:CheckCanNext()
end

function strongPopQueuePreload:GetNeedMarketActivityTask(popQueueCfg)
  if popQueueCfg.popType == strongPopQueueCfg.popType_activity then
    local cfg = popQueueCfg.cfg
    local cfgJumpId = CanViewActivity:GetCfgId(cfg)
    local needWaitTable = {3}
    for _, jumpId in ipairs(needWaitTable) do
      if jumpId == cfgJumpId then
        return true
      end
    end
    return false
  end
  if popQueueCfg.popType == strongPopQueueCfg.popType_strongPopView then
    local cfg = popQueueCfg.cfg
    local cfgJumpId = cfg.properties.jump.buttonLinkCode
    local needWaitTable = {
      101,
      102,
      103,
      104,
      105,
      106,
      107,
      108,
      109,
      110
    }
    for _, jumpId in ipairs(needWaitTable) do
      if jumpId == cfgJumpId then
        return true
      end
    end
    return false
  end
end

function strongPopQueuePreload:CheckPreLoad(popQueueCfg)
  local v = popQueueCfg
  local cfg = v.cfg
  if v.popType == strongPopQueueCfg.popType_strongPopView and CanViewNoticeStrongPop:checkRegTime(cfg.properties.targetUser) then
    local picUrl = CanViewNotice:GetImgUrl(cfg)
    local path = g_download_root .. ns_advert.func.trimUrlFile(picUrl) .. "_"
    if not path or not gFunc_isFileExist(path) then
      table.insert(downLoadArray, v)
      return
    end
  end
  local hasTaskStatus = CanViewMarketActivityMgr.taskStatus and CanViewMarketActivityMgr.taskStatus.code
  local needTaskCfg = self:GetNeedMarketActivityTask(popQueueCfg)
  if needTaskCfg and not hasTaskStatus then
    return
  end
  table.insert(self.completeData, v)
end

function strongPopQueuePreload:InvokePreLoad()
  if nextStartDownLoadLength ~= #downLoadArray and nextStartDownLoadLength ~= 0 then
    return
  end
  if #downLoadArray == 0 then
    return
  end
  nextStartDownLoadLength = #downLoadArray - 2
  local downMaxNum = math.min(#downLoadArray, strongPopQueueCfg.maxDownLoadNum)
  for i = 1, downMaxNum do
    local v = downLoadArray[i]
    if v.popType == strongPopQueueCfg.popType_strongPopView then
      self:DownLoadStrongPop(v)
    end
  end
end

function strongPopQueuePreload:DownLoadStrongPop(strongPopCfg)
  local standByInfo = {
    extra_id = strongPopCfg.cfg.id,
    extra_id_type = "face_id"
  }
  standReportEvent("10000", "TECH_MARK", "FacePopUpLoad", "active", standByInfo)
  local picUrl = CanViewNotice:GetImgUrl(strongPopCfg.cfg)
  local extParam = {
    type = imageDownloadMgr_CallerType.strongPopQueue,
    id = strongPopCfg.cfg.id
  }
  local url = picUrl
  local fileName = GetInst("imageDownloadMgr"):GetLocalPicPath(picUrl)
  
  local function callback(status, errcode, filepath, userdata)
    local event = "failed"
    if status == NewMiniWorksServiceDownloadStatus.downloadSucess then
      gFunc_renameStdioPath(filepath, fileName)
      GetInst("eventMgr"):dispatch(GameEnum.eEvent.eImageDownloaded, {imagePath = fileName})
      GetInst("eventMgr"):dispatch(EnumGameEvent.Notice_ImageDownloaded, url)
      event = "success"
    else
      GetInst("eventMgr"):dispatch(EnumGameEvent.Notice_ImageDownloadFail, url)
    end
    local faceId = extParam.id
    local standByParam = {
      extra_id = faceId,
      extra_id_type = "face_id",
      standby3 = errcode,
      standby1 = status,
      standby4 = getServerTime() - self.startTime
    }
    standReportEvent("10000", "TECH_MARK", "FacePopUpLoad", event, standByParam)
  end
  
  self.startTime = getServerTime()
  ns_http.func.downloadPng(picUrl, fileName, nil, nil, callback)
end

function strongPopQueuePreload:CheckCanNext()
  local hasTaskStatus = CanViewMarketActivityMgr.taskStatus and CanViewMarketActivityMgr.taskStatus.code
  if #downLoadArray == 0 and hasTaskStatus then
    strongPopQueueMgr:OnPreLoadComplete(self.completeData)
    currentPreLoadStartTime = 0
    return
  end
  if currentPreLoadStartTime == 0 then
    currentPreLoadStartTime = getServerTime()
    threadpool:delay(strongPopQueueCfg.downLoadWaitTime, function()
      self:Invoke(strongPopupConfigArray)
    end)
  end
  if getServerTime() - currentPreLoadStartTime >= strongPopQueueCfg.downLoadWaitTime then
    strongPopQueueMgr:OnPreLoadComplete(self.completeData)
    currentPreLoadStartTime = 0
    return
  end
end

function strongPopQueuePreload:OnGetNoticeImageDownLoad(eventName, completeUrl)
  self:Invoke(strongPopupConfigArray)
end

function strongPopQueuePreload:OnGetMarketTaskComplete(eventName)
  self:Invoke(strongPopupConfigArray)
end

function strongPopQueuePreload:RegisterEvent()
  local enventMgr = GetInst("eventMgr")
  enventMgr:register(EnumGameEvent.Notice_ImageDownloaded, self.OnGetNoticeImageDownLoad, self)
  enventMgr:register(EnumGameEvent.Notice_MarketActivityTaskComplete, self.OnGetMarketTaskComplete, self)
end

function strongPopQueuePreload:OnSwitchAccount()
  strongPopupConfigArray = {}
  nextStartDownLoadLength = 0
  downLoadArray = {}
  currentPreLoadStartTime = 0
end

if not _G.strongPopQueuePreload then
  _G.strongPopQueuePreload = strongPopQueuePreload.new()
  _G.strongPopQueuePreload:RegisterEvent()
end
