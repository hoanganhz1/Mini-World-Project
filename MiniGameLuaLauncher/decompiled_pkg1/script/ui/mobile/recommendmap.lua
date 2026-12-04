local status_uv_name = {
  [1] = {
    name = "TemplateBkg9",
    strid = 3123
  },
  [2] = {
    name = "TemplateBkg21",
    strid = 3840
  },
  [3] = {
    name = "TemplateBkg84",
    strid = 25202
  },
  [4] = {
    name = "TemplateBkg15",
    strid = 520
  },
  [5] = {
    name = "TemplateBkg5",
    strid = 25203
  }
}
local commendType = 1
local configList = {}
local maplist = {}
local notInfoMapList = {}
local MaxMapCount = 9
local localConfig = {}
local isShowRed = true
local enableRecordMapListCache = false
ENABLE_REFRESH_MAP = true
math.randomseed(tostring(os.time()))

function RecommendMapFrame_OnLoad()
  local file_name_, download_ = getLuaConfigFileInfo("room_topic")
  
  local function resp(ret)
    RecommendMapFrameCB(ret)
  end
  
  local status = xpcall(function()
    ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.room_topic, resp, "cdn")
  end, function(s)
    SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMap", MNSandbox.SandboxContext())
  end)
  print("DownloadMap status: ", status)
end

function RecommendMapFrameCB(ret)
  if ret then
    ns_data.room_topic = ret
    for k, v in ipairs(ret) do
      if v.recommend_map then
        ns_data.recommend = v.recommend_map
        local lang = get_game_lang()
        if check_apiid_ver_conditions(v.recommend_map) then
          do
            local listName = "map_list_"
            for i = 1, 16 do
              local map_list = v.recommend_map[listName .. i]
              if map_list and Check_IP(map_list) and map_list.map then
                for k, v in ipairs(map_list.map) do
                  local canInsert = true
                  for j = 1, #configList do
                    if v == configList[j] then
                      canInsert = false
                      break
                    end
                  end
                  if canInsert then
                    table.insert(configList, v)
                  end
                end
              end
            end
            localConfig = v.recommend_map[listName .. lang]
            if #configList == 0 and v.recommend_map[listName .. lang] and v.recommend_map[listName .. lang].gallery == 0 then
              configList = v.recommend_map[listName .. lang].map
            end
          end
          break
        end
        if ActivityMainCtrl.def then
          ActivityMainFrame:Init(true)
        end
        break
      end
    end
  end
  if GetInst("MiniWorksService"):CheckIfMainIdsEmpty() then
    GetInst("MiniWorksService"):ReqMainInfo()
    return
  end
end

function RecommendMapFrame_OnShow()
  if not ENABLE_REFRESH_MAP then
    ENABLE_REFRESH_MAP = true
    return
  end
  if GetInst("MiniWorksService"):CheckIfMainIdsEmpty() then
    GetInst("MiniWorksService"):ReqMainInfo()
    return
  end
  if localConfig.gallery == 1 then
    GetInst("MiniWorksService"):DoMainCommendRandom(commendType)
    GetInst("MiniWorksService"):ReqMainMaps(commendType, GetInst("MiniWorksService"):GetMainCommendRandom(commendType), {justRefresh = false})
  else
    SortRecommendMapList()
  end
  local maplist = maplist
  if maplist then
    if maplist and 0 < #maplist then
      ReportRecommendMapEvent("SHOWUI")
      local mapids_str = table.concat(maplist, "_")
      ReportRecommendMapEvent("RECORDMAPS", mapids_str)
    else
      enableRecordMapListCache = true
    end
  end
end

function RecommendMapFrameUpDateList()
  SortRecommendMapList()
end

function RecommendMapFrame_OnEvent()
  if arg1 == "GE_WORLD_CHANGE" then
  end
end

function SortRecommendMapList()
  maplist = {}
  if localConfig.gallery == 1 then
    local commendlist = GetInst("MiniWorksService"):GetMainCommendRandom(commendType)
    if commendlist then
      for i = 1, #commendlist do
        local canInsert = true
        for j = 1, #configList do
          if commendlist[i] == configList[j] then
            canInsert = false
            break
          end
        end
        if canInsert then
          table.insert(configList, commendlist[i])
        end
      end
    end
  end
  local isInsert = true
  if #configList > MaxMapCount then
    while #maplist < MaxMapCount do
      local random = math.random(1, #configList)
      for j = 1, #maplist do
        if maplist[j] == configList[random] then
          isInsert = false
          break
        end
      end
      if isInsert then
        table.insert(maplist, configList[random])
      end
      if #maplist == #configList then
        break
      end
      isInsert = true
    end
  else
    maplist = configList
  end
  
  local function callback(maps, userdata)
    RecommendMapFrameMapList_checkMap()
  end
  
  ReqMapInfo(maplist, callback, GetInst("MiniWorksService"):GetMainCommendRandom(commendType), {"normal", "select"})
  if enableRecordMapListCache and maplist and 0 < #maplist then
    enableRecordMapListCache = false
    local mapids_str = table.concat(maplist, "_")
    ReportRecommendMapEvent("RECORDMAPS", mapids_str)
  end
end

function RecommendMapFrameMapList_checkMap()
  for i = #maplist, 1, -1 do
    local mapInfo = maplist[i]
    if not mapservice.mapInfoCache[tonumber(maplist[i])] then
      notInfoMapList[mapInfo] = true
      table.remove(maplist, i)
    end
  end
  for i = 1, #configList do
    if notInfoMapList[configList[i]] then
      table.remove(configList, i)
    end
  end
  if #maplist < MaxMapCount and #maplist < #configList then
    local randomTable = deep_copy_table(configList)
    for i = 1, #randomTable do
      for _, v in ipairs(maplist) do
        if v == randomTable[i] then
          table.remove(randomTable, i)
        end
      end
    end
    local targetCount = math.max(MaxMapCount, #randomTable)
    for i = #maplist + 1, targetCount do
      local randomIndex = math.random(1, #randomTable)
      table.insert(maplist, randomTable[randomIndex])
      table.remove(randomTable, randomIndex)
    end
    ReqMapInfo(maplist, function()
      RecommendMapFrameMapList_checkMap()
    end, GetInst("MiniWorksService"):GetMainCommendRandom(commendType), {"normal", "select"})
  else
    getglobal("RecommendMapFrameMapList"):initData(976, 500, 0, 3)
  end
end

function RecommendMapFrameMapList_tableCellAtIndex(tableView, idx)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "RecommendMapFrameMapListMap" .. uiidx, "RecommendMapTemplate", "RecommendMapFrameMapList")
  else
    cell:Show()
  end
  local index = idx + 1
  local maps = mapservice.mapInfoCache
  local owid = tonumber(maplist[index])
  local map = maps[owid]
  if not map then
    MiniLog("RecommendMapFrameMapList_tableCellAtIndex not have map data", owid)
    cell:Hide()
  else
    getglobal("RecommendMapFrameEmptyArchiveList"):Hide()
  end
  cell:SetClientUserData(0, index)
  SetMiniWorksMainListMapItemInfo(commendType, cell:GetName(), map)
  return cell
end

function RecommendMapFrameMapList_numberOfCellsInTableView(tableView)
  local count = #maplist
  if count > MaxMapCount then
    count = MaxMapCount
  end
  return count
end

function RecommendMapFrameMapList_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, 3)
  local item_h = 275
  return 333 * colidx, 5, 310, item_h
end

function RecommendMapFrameMapList_tableCellWillRecycle(tableView, cell)
  if not cell then
    return
  end
  cell:Hide()
end

function MapCellDownloadBtn_OnClick()
  local parentFrame = this:GetParentFrame()
  
  local function checkUI(parentFrame)
    local clientId = parentFrame:GetClientUserData(0)
    local listdata = GetInst("MiniWorksService"):GetMainCommendRandom(commendType)
    local owid = tonumber(listdata[clientId])
    if not owid then
      return
    end
    local clientId = parentFrame:GetClientUserData(0)
    local listdata = maplist
    local owid = tonumber(listdata[clientId])
    if not owid then
      return
    end
    local maps = mapservice.mapInfoCache
    local map = maps[owid]
    if not map then
      return
    end
    if HandleGmMapCommands(map) then
      return
    end
    local num = 0
    local archiveNum = 0
    local uin = AccountManager:getUin()
    if map.author_uin == uin then
      archiveNum = GetCreateArchiveNum()
      num = CreateArchiveMaxNum()
    else
      archiveNum = GetDownArchiveNum()
      num = DownArchiveMaxNum()
    end
    local btnstate = GetMapDownloadBtnState(map)
    if archiveNum >= num and btnstate.buttontype == DOWNBTN_DOWNLOAD then
      if map.author_uin == uin and CanShowNotEnoughArchiveWithOperate(function()
        checkUI(parentFrame)
      end) then
        return
      end
      MessageBox(4, GetS(10))
      return
    end
    if btnstate.buttontype == DOWNBTN_ENTERWORLD then
      if setReportParamsCache then
        print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>\231\130\185\229\135\187\229\164\167\229\142\133\230\180\187\229\138\168\231\154\132\229\156\176\229\155\190\230\142\168\232\141\144-\232\175\166\230\131\133")
        setReportParamsCache("21", "MAP_CONTENT", "map", g_stat_game_src.single_from_activity)
      end
      ReportRecommendMapEvent("ENTERMAP", owid)
    else
      ReportRecommendMapEvent("READYDOWNLOAD", owid)
    end
    MapStatusBtnOnClick(parentFrame:GetName(), map, {
      fromUiLabel = 7,
      fromUiPart = nil,
      enter = 1
    }, commendType)
  end
  
  checkUI(parentFrame)
end

function RecommendMapFrameMapBtn_OnClick()
  local curClientId = this:GetClientUserData(0)
  local listdata = maplist
  local owid = tonumber(listdata[curClientId])
  if not owid then
    return
  end
  if setReportParamsCache then
    print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>\231\130\185\229\135\187\229\164\167\229\142\133\230\180\187\229\138\168\231\154\132\229\156\176\229\155\190\230\142\168\232\141\144")
    setReportParamsCache("21", "MAP_CONTENT", "map", g_stat_game_src.single_from_activity)
  end
  ENABLE_REFRESH_MAP = false
  if getglobal("ActivityMainFrame") and getglobal("ActivityMainFrame"):IsShown() then
    ShowMapDetailInfoPanel(commendType, owid, ArchiveInfo_Entrance.ActivityMainFrame)
  else
    ShowMapDetailInfoPanel(commendType, owid, ArchiveInfo_Entrance.RecommendMapFrame)
  end
end

function GetChangeInfo()
  local infos = {}
  local listdata = maplist
  local listview = getglobal("RecommendMapFrameMapList")
  for i = 1, #listdata do
    local item = listview:cellAtIndex(i - 1)
    if item then
      table.insert(infos, {
        name = item:GetName(),
        owid = tonumber(listdata[i])
      })
    end
  end
  return infos
end

function CheckRedData()
  if ns_data.recommend and isShowRed then
    if ns_data.recommend.red_spot == 0 then
      return false
    elseif ns_data.recommend.red_spot == 1 then
      local oldTime = getkv("recommend_map_date")
      local now_ = os.date("%m.%d-%H:%M:%S", getServerTime())
      local showTimes = getkv("recommend_map_time")
      if not oldTime or string.sub(oldTime, 1, 5) ~= string.sub(now_, 1, 5) then
        setkv("recommend_map_date", now_)
        return true
      end
    elseif ns_data.recommend.red_spot == 2 then
      return true
    end
  end
  return false
end

function SetIsShowRecommendRedPoint(isShow)
  isShowRed = isShow
end

function ReportRecommendMapEvent(type, data)
  print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>[recommendmap.ReportRecommendMapEvent]type:", type, data)
  local extraData = {}
  if nil ~= data then
    extraData = {cid = data}
  end
  if type == "SHOWUI" then
    return
  end
  local jsonData = JSON:encode(extraData)
  local event_code = ""
  if type == "RECORDMAPS" then
    event_code = "view"
  elseif type == "READYDOWNLOAD" then
    event_code = "map_download"
  elseif type == "DOWNLOADFINISH" then
    event_code = "map_downloaded"
  elseif type == "ENTERMAP" then
    event_code = "click"
  end
  standReportEvent("21", "MAP_CONTENT", "map", event_code, {cid = data})
end
