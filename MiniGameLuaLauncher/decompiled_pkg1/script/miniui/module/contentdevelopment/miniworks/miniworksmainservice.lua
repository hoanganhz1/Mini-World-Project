local NewMiniWorksService = Class("NewMiniWorksService")
NewMiniWorksServiceDownloadStatus = {
  breakLaw = 1,
  downloadFailed = 2,
  downloadSucess = 3,
  ban = 4,
  dataError = 5
}
NewMiniWorksServiceBreakLawReason = {checking = 1, illegal = 2}
local instance

function NewMiniWorksService:GetInst()
  if instance == nil then
    instance = ClassList.NewMiniWorksService.instance()
  end
  return instance
end

function NewMiniWorksService:Init()
  self.recommand = {
    recommandDataSelect = 1,
    idsLoadTime = 0,
    owidMap = {},
    data = {},
    max = 100,
    num = 0
  }
  self.idsLoadTime = 0
end

function NewMiniWorksService:ReqMapDetail(owids, callback)
  local function resp(maps, userdata)
    if callback then
      callback(maps, userdata)
    end
  end
  
  ReqMapInfo(owids, resp, nil, {"normal", "select"}, true)
end

function NewMiniWorksService:GetServiceData(index)
  return self.data[index] or {}
end

function NewMiniWorksService:DownloadPng(url, cache_file_path, check_md5, delay, userdata, callback, must)
  cache_file_path = cache_file_path or mapservice.downloadThumbnailRoot .. ns_advert.func.trimUrlFile(url) .. "_"
  
  local function downloadCallback(errcode, filePath, userdatas)
    if callback then
      if errcode == 0 then
        callback(NewMiniWorksServiceDownloadStatus.downloadSucess, errcode, filePath, userdatas and userdatas[1] or nil)
      else
        callback(NewMiniWorksServiceDownloadStatus.downloadFailed, errcode, filePath, userdatas and userdatas[1] or nil)
      end
    end
  end
  
  WorksDownloadThumbnail({url}, cache_file_path, nil, check_md5, delay, userdata, downloadCallback, must)
end

function NewMiniWorksService:GetMapThumbnail(map, userdata, callback)
  if not map then
    return
  end
  if BreakLawMapControl:VerifyMapID(map.owid) == 1 then
    if callback then
      callback(NewMiniWorksServiceDownloadStatus.breakLaw, NewMiniWorksServiceBreakLawReason.checking, nil, userdata)
    end
    return
  elseif BreakLawMapControl:VerifyMapID(map.owid) == 2 then
    if callback then
      callback(NewMiniWorksServiceDownloadStatus.breakLaw, NewMiniWorksServiceBreakLawReason.illegal, nil, userdata)
    end
    return
  end
  
  local function downloadCallback(errcode, filePath, userdatas)
    if callback then
      if errcode == 0 then
        callback(NewMiniWorksServiceDownloadStatus.downloadSucess, errcode, filePath, userdatas and userdatas[1] or nil)
      else
        callback(NewMiniWorksServiceDownloadStatus.downloadFailed, errcode, filePath, userdatas and userdatas[1] or nil)
      end
    end
  end
  
  if map.download_thumb_url and #map.download_thumb_url >= 10 then
    local url_list = {
      map.download_thumb_url
    }
    local cache_file_path = mapservice.downloadThumbnailRoot .. ns_advert.func.trimUrlFile(map.download_thumb_url)
    DownloadThumbnail(url_list, cache_file_path, nil, nil, nil, userdata, downloadCallback)
    return
  elseif map.download_dir == nil or map.download_node == nil or map.download_thumb_md5 == nil or map.download_thumb_md5 == "" then
    if map.download_thumb_md5_ban and map.download_thumb_md5_ban ~= "" then
      if callback then
        callback(NewMiniWorksServiceDownloadStatus.ban, nil, nil, userdata)
      end
    else
      callback(NewMiniWorksServiceDownloadStatus.dataError, nil, nil, userdata)
    end
    return
  end
  local url_list = {}
  for i = 1, #mapservice.thumbnailServers do
    local server_url = mapservice.thumbnailServers[i]
    local url = ServerUrlReplaceNode(server_url, map.download_node) .. tostring(map.download_node) .. "/" .. map.download_dir .. "/" .. map.download_thumb_md5 .. ".png"
    table.insert(url_list, url)
  end
  local cache_file_path = mapservice.downloadThumbnailRoot .. map.download_thumb_md5 .. ".png_"
  local check_md5 = map.download_thumb_md5
  DownloadThumbnail(url_list, cache_file_path, nil, check_md5, nil, userdata, downloadCallback)
end

function NewMiniWorksService:GetMapCarousel(map, userdata, picIndex, callback)
  if not map then
    return
  end
  if BreakLawMapControl:VerifyMapID(map.owid) == 1 then
    if callback then
      callback(NewMiniWorksServiceDownloadStatus.breakLaw, NewMiniWorksServiceBreakLawReason.checking, nil, userdata)
    end
    return
  elseif BreakLawMapControl:VerifyMapID(map.owid) == 2 then
    if callback then
      callback(NewMiniWorksServiceDownloadStatus.breakLaw, NewMiniWorksServiceBreakLawReason.illegal, nil, userdata)
    end
    return
  end
  
  local function downloadCallback(errcode, filePath, userdatas)
    if callback then
      if errcode == 0 then
        callback(NewMiniWorksServiceDownloadStatus.downloadSucess, errcode, filePath, userdatas and userdatas[1] or nil)
      else
        callback(NewMiniWorksServiceDownloadStatus.downloadFailed, errcode, filePath, userdatas and userdatas[1] or nil)
      end
    end
  end
  
  local download_thumb_name = map.intropics[picIndex].name
  local download_thumb_md5 = map.intropics[picIndex].md5
  local download_thumb_name_ban = map.intropics[picIndex].name_ban
  if download_thumb_name == nil or download_thumb_name == "" then
    callback(NewMiniWorksServiceDownloadStatus.ban, nil, nil, userdata)
    return
  end
  local url_list = {}
  for i = 1, #mapservice.thumbnailServers do
    local server_url = mapservice.thumbnailServers[i]
    local url = ServerUrlReplaceNode(server_url, map.download_node) .. tostring(map.download_node) .. "/" .. map.download_dir .. "/" .. download_thumb_name
    table.insert(url_list, url)
  end
  local cache_file_path = mapservice.downloadThumbnailRoot .. download_thumb_md5 .. ".png_"
  local check_md5 = download_thumb_md5
  DownloadThumbnail(url_list, cache_file_path, ui_obj_name, check_md5, nil, userdata, downloadCallback)
end

function NewMiniWorksService:RequireData(url, num, userdata, callback, is_first)
  if not url or not num then
    if callback then
      callback({}, userdata)
    end
    return
  end
  url = getUrlSafeInfo("s2_" .. url)
  if ReportMgr and ReportMgr.setExpInfo and generateRequestID then
    requestid = generateRequestID()
    ReportMgr:setExpInfo(nil, nil, requestid)
  end
  local tbInfo = {}
  local tkInfo = {
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    "",
    ""
  }
  tkInfo[1] = url
  if GetClientInfo().getMobilePhoneInfo then
    local infoJson = GetClientInfo():getMobilePhoneInfo()
    if infoJson then
      local t_info = JSON:decode(infoJson)
      if t_info then
        tkInfo[2] = "&device_type="
        tkInfo[3] = ns_http.func.url_encode(t_info.Model or "")
        tkInfo[4] = "&screen_res="
        tkInfo[5] = t_info.WindowWidth .. "*" .. t_info.WindowHeigh
      end
    end
  end
  tkInfo[6] = "&os_type="
  tkInfo[7] = GetClientInfo():getPlatformStr() or ""
  if GetClientInfo().getNetworkState then
    tkInfo[8] = "&net_type="
    tkInfo[9] = GetClientInfo():getNetworkState() or ""
  end
  if AccountManager.get_outer_ip_and_delay then
    local ip, accountDelay = AccountManager:get_outer_ip_and_delay()
    tkInfo[10] = "&ipv4_code="
    tkInfo[11] = ip or ""
  end
  if requestid then
    tkInfo[12] = "&requestid="
    tkInfo[13] = requestid
  end
  if is_first then
    tkInfo[14] = "&is_first=1&device_id="
  else
    tkInfo[14] = "&is_first=0&device_id="
  end
  tkInfo[15] = GetClientInfo():getDeviceID() or ""
  tkInfo[16] = "&num="
  tkInfo[17] = num + 3
  url = table.concat(tkInfo, "")
  local is_finish = false
  
  local function rspMapDeail(owids, userdata, owidToTypeMap)
    local dataNum = #owids
    local needNum = num
    if dataNum > needNum then
      for i = needNum, dataNum - 1 do
        table.remove(owids)
      end
    end
    if callback then
      callback(owids, userdata, owidToTypeMap)
    end
  end
  
  local function response(ret, userdata)
    is_finish = true
    if not ret then
      return
    end
    if ret.code ~= 0 then
      ShowGameTips(ret.msg, 3)
      return
    end
    local owids = ret.data.map_list
    self:RequireMapDetails(owids, userdata, rspMapDeail, ret.data.map_type)
  end
  
  ns_http.func.rpc(url, response, userdata, nil, true)
  if ns_data.alone_tips_show == false then
    threadpool:delay(5, function()
      if is_finish == false then
        if callback then
          callback({}, userdata)
        end
        ShowStandAloneTips(function()
          MiniWorksFrame_OnHide()
        end)
      end
    end)
  end
end

function NewMiniWorksService:IsShieldMap(mapID)
  local shieldMaps = getkv("MapShield") or {}
  for i = 1, #shieldMaps do
    if tostring(mapID) == tostring(shieldMaps[i].value) then
      return true
    end
  end
end

function NewMiniWorksService:RequireMapDetails(owids, userdata, callback, mapType)
  local function requireCallBack(maps)
    local owid, owidStr
    
    local owids = owids
    local owidToTypeMap = {}
    local data
    mapType = mapType or {}
    local i = 1
    local j = 1
    local owidToTypeMap = {}
    while i <= #owids do
      owidStr = owids[i]
      owid = tonumber(owidStr)
      owidStr = tostring(owidStr)
      if owid then
        data = mapservice.mapInfoCache[owid]
        if not data then
          table.remove(owids, i)
        else
          owidToTypeMap[owidStr] = mapType[j]
          i = i + 1
        end
      end
      j = j + 1
    end
    callback(owids, userdata, owidToTypeMap)
  end
  
  self:ReqMapDetail(owids, requireCallBack)
end

function NewMiniWorksService:AttemptGetFromCache(owids, pos, num, force)
  local size = #owids
  if size < pos + num and not force then
    return {}, pos, true
  end
  local data = {
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0
  }
  for i = 1, num do
    if pos > size then
      break
    end
    data[i] = owids[pos]
    pos = pos + 1
  end
  if #data <= 16 then
    for j = #data, 1, -1 do
      if type(data[j]) == "number" and data[j] <= 0 then
        table.remove(data, j)
      else
        break
      end
    end
  end
  return data, pos, false
end

function NewMiniWorksService:RequestOwCommentList(owid, uin, callback)
  local data = mapservice.mapInfoCache[tostirng(owid)]
  if not data then
    callback({}, owid)
  end
  
  local function RspCallBack(list, worldid, reset, hasMore)
  end
  
  GetInst("lobbyService"):ReqOwCommentList(owid, data.rank, uin, RespMapCommentInfo)
end

function NewMiniWorksService:RequestJoinNow(owid, cardid, pcallback, timeLimit)
  local ex = {
    mapwid = owid,
    filterMapwid = 0,
    filterHostId = 0,
    matchingType = {onlyCloud = true},
    reportGameJoinParam = {
      sceneid = "3",
      cardid = cardid,
      "QuickStart"
    },
    useAiAPI = true,
    loadingType = 1,
    timeLimit = timeLimit,
    callback = function(success)
      if not success then
        ShowGameTips(GetS(35888))
      end
      if pcallback then
        pcallback(success)
      end
    end,
    forceQuickUpCSRoom = true
  }
  GetInst("UIManager"):Open("RoomMatch", ex)
end
