local MapRecommendCacheKey = "MapRecommendJsonCache"
local MapRecommendCacheFileName = "MapRecommendJsonCache"
local spanishArea = "MX,AR,CO,PE,CL,UY,PY,EC,NI,BO,VE,PA,ES,CR,HN,GT,SV,BZ,PR,HT,CU,GD,DO,JM"
local portuguese = "PT,BR,CV,AO"
local japan = "JP"
local indo = "ID"
local vn = "VN"
local thailand = "TH"
local langConfig = "3,4,5,7,10,15"
local section
needCache = true

function getSection()
  print("getSection#section is ", section)
  return section or "US"
end

function GetRecommendConfigFileInfo(name)
  Log("call getLuaConfigFileInfo=" .. name)
  local httpRoot = g_http_root
  local env = get_game_env()
  if env == 1 then
    httpRoot = "http://164.52.98.29:8080/"
  end
  local url = httpRoot .. "miniw/foreign/ma/" .. getLuaConfigName(name)
  local storeUlr = g_download_root .. getLuaConfigName(name)
  print(" GetRecommendConfigFileInfo(): file_name_ = ", url)
  print(" GetRecommendConfigFileInfo(): download_ = ", storeUlr)
  return url, storeUlr
end

function ConfigCallback(ret, recommendsCallback)
  if not ret or not ret.contentpage then
    print("DownloadRecommend, ConfigCallback ret is nil")
    return
  end
  local historyMode = {}
  local modestting = {}
  if ret and ret.contentpage and ret.contentpage.modestting then
    for k, v in ipairs(ret.contentpage.modestting) do
      if v.ID then
        modestting[v.ID] = v
        modestting[v.ID].maps = {}
        if tonumber(modestting[v.ID].AI) == 2 then
          historyMode = modestting[v.ID]
        end
      end
    end
  end
  for _, map in ipairs(ret.contentpage.mapsetting) do
    if map.version_min == "" then
      map.version_min = "0.0.0"
    end
    if map.version_max == "" then
      map.version_max = "99.99.99"
    end
    if check_apiid_ver_conditions(map) then
      local ageRand = map.Age or "[0,0]"
      ageRand = utils.split(ageRand, ",")
      if IsIncludeAge(tonumber(ageRand[1]), tonumber(ageRand[2])) then
        local maps = {}
        if map.Mode_ID then
          if type(map.Mode_ID) == "number" then
            maps = modestting[map.Mode_ID].maps
            table.insert(maps, map)
          else
            local ids = utils.split(map.Mode_ID, ",")
            for i = 1, #ids do
              maps = modestting[tonumber(ids[i])].maps
              table.insert(maps, map)
            end
          end
        end
      end
    end
  end
  if modestting and 0 < #modestting then
    SortModels(modestting)
    if historyMode ~= nil then
      LoadHistoryList(modestting, function(histories)
        historyMode.maps = histories
        SaveCacheDataToFile(modestting)
        FilterMode(modestting)
        print("DownloadRecommend, has history ConfigCallback ")
        recommendsCallback(modestting)
      end)
    else
      SaveCacheDataToFile(modestting)
      FilterMode(modestting)
      print("DownloadRecommend, not history ConfigCallback ")
      recommendsCallback(modestting)
    end
  else
    print("DownloadRecommend, GetRecommendsInfo ConfigCallback ")
    GetRecommendsInfo(true, recommendsCallback)
  end
end

function SortMap(maps)
  function sortMap(mapA, mapB)
    if not mapA.Hot_p or mapA.Hot_p == "" then
      mapA.Hot_p = 0
    end
    if not mapB.Hot_p or mapB.Hot_p == "" then
      mapB.Hot_p = 0
    end
    if mapA.Hot_p == mapB.Hot_p then
      if not mapA.Mode_p or mapA.Mode_p == "" then
        mapA.Mode_p = 0
      end
      if not mapB.Mode_p or mapB.Mode_p == "" then
        mapB.Mode_p = 0
      end
      return mapA.Mode_p > mapB.Mode_p
    end
    return mapA.Hot_p > mapB.Hot_p
  end
  
  table.sort(maps, sortMap)
end

function SortModels(modestting)
  function sortFunction(modeA, modeB)
    local orderA = 0
    
    if not (modeA and modeA.order) or modeA.order == "" then
      orderA = 0
    elseif type(modeA.order) == "number" then
      orderA = modeA.order
    elseif type(modeA.order) == "string" then
      orderA = tonumber(modeA.order)
    end
    local orderB = 0
    if not (modeB and modeB.order) or modeB.order == "" then
      orderB = 0
    elseif type(modeB.order) == "number" then
      orderB = modeB.order
    elseif type(modeB.order) == "string" then
      orderB = tonumber(modeB.order)
    end
    return orderA > orderB
  end
  
  table.sort(modestting, sortFunction)
end

function FilterMode(modestting)
  for i, v in ipairs(modestting) do
    if (not v.maps or 0 == #v.maps) and (not v.developer or 0 == #v.developer) then
      table.remove(modestting, i)
      return FilterMode(modestting)
    end
  end
  return modestting
end

function FilterMap(maps)
  for i, map in ipairs(maps) do
    if map.version_min == "" then
      map.version_min = "0.0.0"
    end
    if map.version_max == "" then
      map.version_max = "99.99.99"
    end
    if not check_apiid_ver_conditions(map) then
      table.remove(maps, i)
      return FilterMap(maps)
    end
    local ageRand = map.Age or "[0,0]"
    ageRand = utils.split(ageRand, ",")
    if not IsIncludeAge(tonumber(ageRand[1]), tonumber(ageRand[2])) then
      table.remove(maps, i)
      return FilterMap(maps)
    end
  end
  return maps
end

function IsIncludeAge(ageMin, ageMax)
  local age = GetAge()
  if ageMin and ageMin > age then
    return false
  end
  if ageMax and ageMax < age then
    return false
  end
  return true
end

function GetAge()
  local curYear = tonumber(os.date("%Y"))
  local curMonth = tonumber(os.date("%m"))
  local birthday = AccountManager:get_user_birthday() or {}
  local birthYear = birthday.year or curYear
  local birthMonth = birthday.month or curMonth
  local age = 0
  if curMonth > birthMonth then
    age = curYear - birthYear
  else
    age = curYear - birthYear - 1
  end
  if age < 0 then
    age = 0
  end
  return age
end

function TranslationDefault(recommendsCallback)
  local defaultInfo = GetMapRecommendDefaultInfo()
  if defaultInfo and defaultInfo.contentpage and defaultInfo.contentpage.modestting and defaultInfo.contentpage.mapsetting then
    ConfigCallback(defaultInfo, function(recommendTable)
      print("TranslationDefault has recommendsCallback recommendTable is ", recommendsCallback)
      recommendsCallback(recommendTable)
    end)
  end
end

function GetRecommendsInfo(needHistory, recommendsCallback)
  local cacheRet = LoadCacheDataFromFile()
  print("GetRecommendsInfo: cacheRet", cacheRet)
  if not cacheRet or #cacheRet < 1 then
    cacheRet = GetMapRecommendDefaultMode()
  end
  local hasHistory = false
  if needHistory then
    for k, modestting in pairs(cacheRet) do
      if tonumber(modestting.AI) == 2 then
        hasHistory = true
        local historyMode = modestting
        LoadHistoryList(cacheRet, function(histories)
          historyMode.maps = histories
          SaveCacheDataToFile(cacheRet)
          FilterMode(cacheRet)
          recommendsCallback(cacheRet)
        end)
        break
      end
    end
  end
  if not needHistory or not hasHistory then
    FilterMode(cacheRet)
    recommendsCallback(cacheRet)
  end
end

function CoroutineLoadRecommend()
  local timeout = 10
  local seq = gen_gid()
  print("CoroutineLoadRecommend threadpool start")
  ShowLoadLoopFrame(true, "file:MapRecommendLoad -- CoroutineLoadRecommend")
  RequestRecommend(function(ret)
    coroutineRecommend = ret
    print("CoroutineLoadRecommend coroutineRecommend = ", coroutineRecommend)
    threadpool:notify(seq, ErrorCode.OK)
    print("CoroutineLoadRecommend threadpool notify")
  end)
  threadpool:wait(seq, timeout)
  ShowLoadLoopFrame(false)
  print("CoroutineLoadRecommend threadpool wait")
end

function DownloadRecommend(recommendsCallback)
  local name = GetConfigName("contentpage_")
  local url, storeUrl = GetRecommendConfigFileInfo(name)
  
  local function downloadCallback(ret)
    print("DownloadRecommend result is ", ret)
    if ret and ret.contentpage and ret.contentpage.modestting and ret.contentpage.mapsetting then
      print("DownloadRecommend has result = ", ret)
      ConfigCallback(ret, function(recommendTable)
        print("DownloadRecommend has recommendsCallback recommendTable is ", recommendsCallback)
        recommendsCallback(recommendTable)
      end)
    end
  end
  
  local status = xpcall(function()
    ns_http.func.downloadLuaConfig(url, storeUrl, ns_data.cf_md5s[name], downloadCallback, "cdn")
  end, function(s)
    SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMap", MNSandbox.SandboxContext())
  end)
  print("DownloadMap status: ", status)
end

function RequestRecommend(recommendsCallback)
  print("RequestRecommend: coroutineRecommend = ", coroutineRecommend)
  if needCache == false and #coroutineRecommend > 0 then
    print("RequestRecommend use coroutineRecommend")
    recommendsCallback(coroutineRecommend)
    coroutineRecommend = {}
    return
  end
  getRoomConfig(function(result)
    loadRecommendMaps(recommendsCallback)
  end)
end

function loadRecommendMaps(recommendsCallback)
  local function downloadCallback(ret)
    if ret and ret.contentpage and ret.contentpage.modestting then
      parseModestting(ret.contentpage, function(recommendTable)
        recommendsCallback(recommendTable)
      end)
    else
      recommendsCallback(nil)
    end
  end
  
  local url = mapservice.getserver() .. "/miniw/map/?act=get_content_page_oversea"
  url = url .. "&age=" .. tostring(GetAge())
  url = url .. "&order=5"
  local request_id = generateRequestID()
  if request_id then
    url = url .. "&requestid=" .. request_id
  end
  local strSection = section or "US"
  url = url .. "&section=" .. strSection
  url = UrlAddAuth(url)
  if label == 1 then
    url = url .. get_map_prefs_string()
  end
  ns_http.func.rpc(url, downloadCallback, nil, nil, true)
end

function getRoomConfig(callback)
  if section then
    callback(section)
    return
  end
  local url = ClientUrl:GetUrlString("RoomHostHttp") .. "server/room?cmd=get_config"
  print("getRoomConfig url is ", url)
  
  local function httpDownloadCallback(ret)
    print("getRoomConfig result is ", ret)
    local result = JSON:decode(ret)
    if result and result.room_config and result.room_config.server_config and result.room_config.server_config.block_type then
      section = result.room_config.server_config.block_type
    end
    print("getRoomConfig section ", section)
    callback(section)
  end
  
  ns_http.func.rpc_string(url, httpDownloadCallback, nil, nil, true)
end

function parseModestting(contentpage, callback)
  local modestting = contentpage.modestting
  if modestting and 0 < #modestting then
    SortModels(modestting)
    local historyMode
    for _, v in ipairs(modestting) do
      if tonumber(v.AI) == 2 then
        historyMode = v
      end
      if tonumber(v.AI) == 3 then
        v.developer = contentpage.developer
      end
    end
    if historyMode then
      LoadHistoryList(modestting, function(histories)
        historyMode.maps = histories
        SaveCacheDataToFile(modestting)
        FilterMode(modestting)
        callback(modestting)
      end)
    else
      SaveCacheDataToFile(modestting)
      FilterMode(modestting)
      callback(modestting)
    end
  else
    GetRecommendsInfo(true, callback)
  end
end

function SaveCacheDataToFile(data)
  if data == nil then
    print("SaveCacheDataToFile table is nil")
    return
  end
  local ret = table_tostring(data)
  ret = safe_string2table(ret)
  setkv(MapRecommendCacheKey, ret, MapRecommendCacheFileName)
end

function LoadCacheDataFromFile()
  local ret = getkv(MapRecommendCacheKey, MapRecommendCacheFileName) or {}
  ret = table_tostring(ret)
  return safe_string2table(ret)
end

function GetConfigName(name)
  if AccountManager.account and AccountManager.account.svrinfo and AccountManager.account.svrinfo.country then
    local area = AccountManager.account.svrinfo.country
    if string.find(spanishArea, area) then
      return name .. "4"
    elseif string.find(portuguese, area) then
      return name .. "5"
    elseif string.find(japan, area) then
      return name .. "7"
    elseif string.find(indo, area) then
      return name .. "15"
    elseif string.find(vn, area) then
      return name .. "10"
    elseif string.find(thailand, area) then
      return name .. "3"
    end
  end
  local lang = get_game_lang()
  if tonumber(lang) > 2 and string.find("," .. langConfig .. ",", "," .. tostring(lang) .. ",") then
    return name .. lang
  end
  return name .. "1"
end

local historyIds
local historyIdsKey = "historyIdsKey"
local historyCache = "historyCache"

function AddMapHistoryByWid(wid, name)
  if historyIds == nil then
    historyIds = {}
  end
  local numberWid = tonumber(wid)
  local map = {}
  map.WID = numberWid
  map.Name = name
  map.Hot_p = os.time()
  historyIds[numberWid] = map
  setkv(historyIdsKey, historyIds, historyCache)
end

function CheckHistoryIds()
  print("CheckHistoryIds")
  if historyIds and 0 < #historyIds then
    print("CheckHistoryIds has history")
    return
  end
  historyIds = getkv(historyIdsKey, historyCache) or {}
  if 0 < #historyIds then
    print("CheckHistoryIds load history by store")
    return
  end
  local historiesData = GetArchiveData()
  print("CheckHistoryIds load history by archive ", historiesData)
  if historiesData and 0 < #historiesData then
    for _, history in pairs(historiesData) do
      print("CheckHistoryIds add a history ", history)
      local info = history.info
      local map = historyIds[tonumber(info.fromowid)] or {}
      map.WID = tonumber(info.fromowid)
      map.Hot_p = map.Hot_p or info.logintime
      map.Name = info.worldname
      if map.WID ~= 0 then
        historyIds[map.WID] = map
      end
    end
  end
end

function LoadHistoryList(modestting, historiesCallback)
  local histories = {}
  CheckHistoryIds()
  print("LoadHistoryList: historyIds is ", historyIds)
  if historyIds then
    print("LoadHistoryList: for start ")
    for _, historyMap in pairs(historyIds) do
      print("LoadHistoryList: historyMap is ", historyMap)
      local map = SearchMapByHistory(modestting, tonumber(historyMap.WID)) or historyMap
      map.Hot_p = historyMap.Hot_p
      table.insert(histories, map)
    end
    SortMap(histories)
  end
  print("LoadHistoryList: histories is ", histories)
  historiesCallback(histories)
end

function SearchMapByHistory(modestting, wid)
  print("SearchMapByHistory: wid ", wid)
  for i, mode in pairs(modestting) do
    if tonumber(mode.AI) ~= 2 then
      for k, map in pairs(mode.maps) do
        local worldId = map.WID or map.wid
        if wid == tonumber(worldId) then
          print("SearchMapByHistory: worldId ", worldId)
          local mapStr = table_tostring(map)
          print("SearchMapByHistory() map = ", mapStr)
          return safe_string2table(mapStr)
        end
      end
    end
  end
  return nil
end
