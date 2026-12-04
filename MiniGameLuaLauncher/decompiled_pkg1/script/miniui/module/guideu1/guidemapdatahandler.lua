local GuideMapDataHandler = Class("GuideMapDataHandler")

local function _DebugGuideLog(...)
  DebugGuideLog("GuideMapDataHandler", ...)
end

local owids = {
  26131726479744,
  27484660544946,
  25057906546775,
  4648292765958,
  50316594434461,
  40760403965391,
  88601886309980,
  71980472786217,
  33480380367649,
  57076898016760
}

function GuideMapDataHandler:InitRecommendMapData()
  self.miniworkMapIds = {}
  self.miniworkMaps = {}
  self.configMap = {}
  self.repeatDownloadCnt = 0
  self.cacheMaps = {}
  self.cacheFirstMap = nil
  self.curMapStatusInfo = {
    isCloud = false,
    mapId = 0,
    mapInfo = nil
  }
end

function GuideMapDataHandler:SetMapStatusInfo(info)
  self.curMapInfo = info
end

function GuideMapDataHandler:ReqRecommendMaps()
  if GetInst("MiniWorksService"):CheckIfMainIdsEmpty() then
    GetInst("MiniWorksService"):ReqMainInfo()
  end
end

function GuideMapDataHandler:UpdateGuideRecommendMaps(maps)
  local time = os.time()
  if GetInst("GuideStatus"):GetGuideFinished(GuideLogTag.UpdateGuideRecommendMaps) and GetIsOldGuideFinish() then
    return
  end
  if #self.miniworkMapIds >= 5 then
    return
  end
  for i, map in ipairs(maps) do
    if not self.miniworkMaps[maps.owid] then
      local status = GetMapDownloadBtnState(map)
      self.miniworkMaps[map.owid] = map
      table.insert(self.miniworkMapIds, map.owid)
    end
  end
  _DebugGuideLog("\229\156\176\229\155\190 \231\188\147\229\173\152\229\156\176\229\155\190\230\149\176\233\135\143:", #self.miniworkMapIds, "\239\188\140\232\128\151\230\151\182=", os.time() - time)
end

function GuideMapDataHandler:ReqConfigMapInfo(mapId, isSync, isDownload)
  if nil == isDownload then
    isDownload = true
  end
  isSync = isSync or false
  if isSync and self.isWaiting then
    return -1
  end
  self.isWaiting = true
  self.configMap[mapId] = {status = -1, mapInfo = nil}
  self.waitUploadSeq = gen_gid()
  ShowLoadLoopFrame(true)
  ReqMapInfo({mapId}, function(maps)
    self.isWaiting = false
    local map = maps[1]
    if map then
      self.configMap[mapId].status = 0
      self.configMap[mapId].mapInfo = map
      local status = GetMapDownloadBtnState(map)
      if status.buttontype == DOWNBTN_ENTERWORLD then
        self:SaveConfigMapInfo(mapId)
      else
        local entrance = GetInst("MiniUIGuideMgr"):GetEntrance()
        if entrance == EEntrance.CreateRole_to_MultiGame then
        else
          if isDownload then
            DownloadMap(map)
          else
          end
        end
      end
    else
    end
    threadpool:notify(self.waitUploadSeq, ErrorCode.OK)
  end)
  if isSync then
    local timeout = 5
    local code, ret = threadpool:wait(self.waitUploadSeq, timeout)
    ShowLoadLoopFrame(false)
    return code
  end
  return -1
end

function GuideMapDataHandler:SaveConfigMapInfo(mapId)
  if not self.configMap[mapId] then
    return
  end
  self.configMap[mapId].status = 0
end

function GuideMapDataHandler:GetConfigMapInfo(mapId)
  if not self.configMap[mapId] then
    return
  end
  local mapInfo = self.configMap[mapId].mapInfo
  return mapInfo
end

function GuideMapDataHandler:GetRandomMiniworkMapInfo()
  if #self.miniworkMapIds == 0 then
    return nil
  end
  local idx = math.ceil(math.random(1, #self.miniworkMapIds))
  local mapId = self.miniworkMapIds[idx]
  local mapInfo = self.miniworkMaps[mapId]
  return mapInfo
end

function GuideMapDataHandler:GetLocalCacheMaps()
  return self.cacheMaps
end

function GuideMapDataHandler:GetLocalCacheFirstMap()
  if next(self.cacheMaps) ~= nil and #self.cacheMaps > #owids then
    print("Harkey GetLocalCacheFirstMap")
    return self.cacheMaps[1]
  end
end

function GuideMapDataHandler:ReqLocalCacheMaps()
  if next(self.cacheMaps) ~= nil then
    return
  end
  local tmpOwids = deep_copy_table(owids)
  ReqMapInfo(tmpOwids, function(maps)
    self:ReqMapInfoCallback(maps)
  end)
end

function GuideMapDataHandler:ReqMapInfoCallback(maps)
  if maps then
    for i = 1, #maps do
      local server_url = mapservice.thumbnailServers[1]
      local info = maps[i]
      local url = ""
      if server_url then
        url = ServerUrlReplaceNode(server_url, info.download_node) .. tostring(info.download_node) .. "/" .. info.download_dir .. "/" .. info.download_thumb_md5 .. ".png"
      end
      local mapRoom = {}
      mapRoom.room_count = 1
      mapRoom.thumbnail = url
      mapRoom.map_name = info.name
      mapRoom.map_type = info.owid
      mapRoom.label = info.label
      table.insert(self.cacheMaps, 1, mapRoom)
    end
  end
  print("Harkey reqMapsFinished: ", #self.cacheMaps)
end
