mapservice = {
  searchingUin = -1,
  searchedMaps = {},
  searchResultsPulledHttp = false,
  searchMapType = 1,
  searchMapId = 1,
  searchLastList = {},
  pullingMainPage = false,
  mainPageDataPulled = false,
  pullingMainSpecialMaps = false,
  mainSpecialMapsPulled = false,
  mainPictures = {},
  mainWeeklyMaps = {},
  mainWeeklyMapRander = nil,
  mainWeeklyMapsTitle = {},
  mainExpertMaps = {},
  mainExpertMapRander = nil,
  mainExpertMapsTitle = {},
  mainTopSet = {},
  mainLatestMaps = {},
  mainLatestMapRander = nil,
  mainLatestMapsTitle = {},
  mainHotMaps = {},
  mainHotMapRander = nil,
  mainHotMapsTitle = {},
  mainRecommendMaps = {},
  mainRecommendRander = nil,
  mainRecommendTitle = nil,
  mainOptimalMaps = {},
  mainOptimalRander = nil,
  mainOptimalTitle = nil,
  mainFeaturedGameplayMaps = {},
  mainFeaturedGameplayRander = nil,
  mainFeaturedGameplayTitle = nil,
  pullingDailyMaps = false,
  mainDaily = {},
  mainFriendPlay = {},
  mainFriendPlayOwids = {},
  mainFriendPlayTitle = {},
  pullingExpertMaps = false,
  expertMaps = {},
  expertOrderNames = nil,
  pullingChosenMaps = false,
  chosenMaps = {},
  chosenOrderNames = nil,
  pullingReviewMaps = false,
  reviewMaps = {},
  reviewOrderNames = nil,
  pullingPlayerMaps = false,
  playerMaps = {},
  playerOrderNames = nil,
  pullingActivityMaps = false,
  activityMaps = {},
  curActivityType = 0,
  curActivityId = nil,
  curActivityName = "",
  pullingCollectMaps = false,
  collectMapAllOwids = {},
  collectMapPullingIndex = 1,
  collectMapsAll = {},
  collectMaps = {},
  collectMapsCurLabel = nil,
  collectOrderNames = nil,
  addingCollectMap = nil,
  removingCollectMap = nil,
  pullingSearchCollectMaps = {},
  searchCollectMaps = {},
  searchCollectMapAllOwids = {},
  searchCollectMapPullingIndex = 1,
  topics = {},
  topicsPulled = false,
  curTopic = nil,
  curTopicMaps = {},
  materialmods = {},
  materialmodsPulled = false,
  unlockedModUuids = {},
  unlockedModsPulling = false,
  unlockedModsPulled = false,
  unlockedModsWaitingUuids = {},
  unlockingMaterialMods = false,
  pullingSearchExpertMaps = false,
  searchExpertMaps = {},
  searchExpertAllMaps = {},
  searchExpertAllOwInfo = {},
  curExpertLabelOwids = {},
  searchExpertMapPullingIndex = 1,
  pullingExpertTaskMaps = false,
  expertTaskMaps = {},
  expertTaskMapsAllOwids = {},
  downloadingMapOwid = nil,
  downloadingMapFromOwid = nil,
  downloadingMapProgress = 0,
  downloadLimit = 99,
  downloadLimitPulling = false,
  downloadLimitPulled = false,
  collect_list = {},
  like_list = {},
  share_list = {},
  addLikeMapOwid = 0,
  cancelLikeMapOwid = 0,
  addDislikeMapOwid = 0,
  addCollectMapOwid = 0,
  cancelCollectMapOwid = 0,
  curDownloadingThumbnail = nil,
  curDownloadingCountdown = nil,
  waitDownloadThumbnails = {},
  thumbnailDefaultTexture = "ui/snap_empty.png",
  thumbnailServers = {},
  downloadThumbnailRoot = "data/http/thumbs/",
  mapInfoCache = {},
  selfMapInfoList = {},
  net_flow = {},
  wait_down = {},
  getserver = function()
    if ClientUrl then
      return ClientUrl:GetUrlString("HttpMap")
    else
      return CSMgr:getHttpMapServer()
    end
  end,
  getserver_buginfo = function()
    return ClientUrl:GetUrlString("HttpServerBugInfo", "")
  end,
  mapFromWidList = {},
  mapAppealList = {},
  mapInfoList = {},
  mapTopicList = {},
  map_report_cid = 0,
  map_info_trans_cache = {},
  map_allcloud_support_cache = {
    check_wait_owids = {},
    check_gen = nil,
    map_support_info = {}
  },
  mapActDataUpdateTime = {},
  mapLikeState_cache = {},
  lastSyncMyselfUin = 0
}
local uploadMapID, createRoomInfo, MyMapInfo
local curTime = 0
local continueCount = 0
local isCancle = false
local isUploading = false
local download_ret_where = {}
local hasReqCollectMap = false
local isRequestingEnterGame = false
local lastReqOwids
local thumbnail_taskid = 1

function GetCurUploadMapID()
  return uploadMapID
end

function SetCreateRoomInfo(info)
  createRoomInfo = info
end

local mapserviceExKeys = {
  searchType = 1,
  searchRecordMap = {}
}
setmetatable(mapservice, {
  __index = function(t, key)
    if "searchType" == key then
      return mapserviceExKeys.searchType
    elseif "searchRecordMap" == key then
      return mapserviceExKeys.searchRecordMap
    else
      rawget(t, key)
    end
  end,
  __newindex = function(t, key, v)
    if "searchType" == key then
      if if_open_word_search and not if_open_word_search() then
        mapserviceExKeys.searchType = 2
      else
        mapserviceExKeys.searchType = v
      end
    elseif "searchRecordMap" == key then
      mapserviceExKeys.searchRecordMap = {}
      if type(v) == "table" then
        for index, value in ipairs(v) do
          value[3] = value[3] or 1
          table.insert(mapserviceExKeys.searchRecordMap, value)
        end
      end
    else
      rawset(t, key, v)
    end
  end
})

local function reverseTable(tab, si, ei)
  local tlen = #tab
  local tmp
  if 0 < si and si < ei and si <= tlen and ei <= tlen then
    while si < ei do
      tmp = tab[si]
      tab[si] = tab[ei]
      tab[ei] = tmp
      si = si + 1
      ei = ei - 1
    end
  end
end

function MapServiceInit()
  Log("MapServiceInit")
  CheckIosOverseaForGuangDongGamers()
  ReqMapConfig()
  mapservice.chosenOrderNames = {
    GetS(3852),
    GetS(3845),
    GetS(3846),
    GetS(3847)
  }
  mapservice.reviewOrderNames = {
    GetS(3852),
    GetS(4040),
    GetS(3847)
  }
  mapservice.playerOrderNames = {
    GetS(3852)
  }
  mapservice.collectOrderNames = {
    GetS(3852)
  }
  mapservice.expertOrderNames = {
    GetS(3852)
  }
  math.randomseed(os.time())
  mapservice.searchType = 1
  SandboxLua.eventDispatcher:CreateEvent(nil, "UPDATE_REWARD")
  SandboxLua.eventDispatcher:CreateEvent(nil, "UPDATE_COLLECT")
  SandboxLua.eventDispatcher:CreateEvent(nil, "INIT_LIKESTATE")
  SandboxLua.eventDispatcher:CreateEvent(nil, "ADD_LIKE")
  SandboxLua.eventDispatcher:CreateEvent(nil, "CANCEL_LIKE")
  SandboxLua.eventDispatcher:CreateEvent(nil, "ADD_DISLIKE")
  SandboxLua.eventDispatcher:CreateEvent(nil, "CANCEL_DISLIKE")
  SandboxLua.eventDispatcher:CreateEvent(nil, "UPDATE_SHARECOUNT")
  SandboxLua.eventDispatcher:CreateEvent(nil, "UPDATE_FOCUSSTATE")
end

function MapServiceOnSwitchAccount()
  mapservice.pullingChosenMaps = false
  mapservice.pullingReviewMaps = false
  mapservice.pullingPlayerMaps = false
  mapservice.pullingCollectMaps = false
  mapservice.pullingExpertMaps = false
  mapservice.topicsPulled = false
  mapservice.pullingSearchCollectMaps = {}
  mapservice.pullingSearchExpertMaps = false
  mapservice.pullingExpertTaskMaps = false
  mapservice.materialmods = {}
  mapservice.materialmodsPulled = false
  mapservice.unlockedModUuids = {}
  mapservice.unlockedModsPulling = false
  mapservice.unlockedModsPulled = false
  mapservice.unlockedModsWaitingUuids = {}
  mapservice.unlockingMaterialMods = false
  mapservice.downloadLimit = 99
  mapservice.downloadLimitPulling = false
  mapservice.downloadLimitPulled = false
  mapservice.mapAppealList = {}
  mapservice.mapInfolList = {}
  mapservice.mapActDataUpdateTime = {}
  mapservice.mapLikeState_cache = {}
end

function SetMapServers(urls)
  if #mapservice.thumbnailServers == 0 then
    mapservice.thumbnailServers = urls
  end
  if CSOWorld:getDownloadServerNum() == 0 then
    for i = 1, #urls do
      Log("addDownloadServer '" .. urls[i] .. "'")
      CSOWorld:addDownloadServer(urls[i])
    end
  end
  if RoomSyncResMgr:getDownloadServerNum() == 0 then
    for i = 1, #urls do
      RoomSyncResMgr:addDownloadServer(urls[i])
    end
  end
end

function CheckUinLogin(disableTips)
  local havelogin = false
  if IsStandAloneMode() then
    return false
  end
  if not LoginService:IsLoginStatus() then
    return false
  end
  if _G.check_use_new_server() then
    if AccountManager:isLogin() then
      havelogin = true
    elseif AccountManager:data_update() == 0 then
      havelogin = true
    else
      havelogin = false
    end
    if (AccountManager:getUin() or 0) < 1000 then
      havelogin = false
    end
  else
    havelogin = (AccountManager:getUin() or 0) >= 1000
  end
  if havelogin then
    return true
  else
    if not disableTips then
      ShowGameTips(GetS(3272), 3)
    end
    return false
  end
end

function CheckUin()
  local havelogin = false
  Log("CheckUin()")
  local isLoginStatus = LoginService:IsLoginStatus()
  if _G.check_use_new_server() then
    if isLoginStatus then
      havelogin = true
    elseif AccountManager.conn.authed then
      havelogin = true
    else
      havelogin = false
    end
    if (AccountManager:getUin() or 0) < 1000 then
      havelogin = false
    end
  else
    havelogin = (AccountManager:getUin() or 0) >= 1000
  end
  if havelogin then
    return true
  else
    local status = LoginService:GetLoginStatus()
    if isLoginStatus then
      ShowGameTips(GetS(3272), 3)
    else
      print("\229\189\147\229\137\141\230\152\175\231\153\187\229\135\186\231\138\182\230\128\129\239\188\140\228\184\141\231\174\161")
    end
    return false
  end
end

function ReqMapConfig(notuse_cache)
  Log("ReqMapConfig")
  if g_HttpMergeData.get_map_config and g_HttpMergeData.get_map_config.data and not notuse_cache then
    if type(g_HttpMergeData.get_map_config.data) == "string" then
      g_HttpMergeData.get_map_config.data = safe_string2table(g_HttpMergeData.get_map_config.data)
    end
    RespMapConfig(g_HttpMergeData.get_map_config.data, true)
  else
    local url = mapservice.getserver() .. "/miniw/map/?act=get_map_config"
    url = UrlAddAuth(url)
    Log("  url = " .. url)
    ns_http.func.rpc(url, RespMapConfig, nil, nil, true)
  end
end

function RespMapConfig(ret, usecache)
  Log("RespMapConfig")
  if not usecache then
    if not g_HttpMergeData.get_map_config then
      g_HttpMergeData.get_map_config = {}
    end
    g_HttpMergeData.get_map_config.data = ret
    g_HttpMergeData.get_map_config.time = os.time()
  end
  if CheckHttpRpcRet(ret, true) == false then
    return
  end
  if ret and ret.urls then
    SetMapServers(ret.urls)
  end
end

function MapUploadMultilingual(owid)
  local MapMultilingual = GetInst("MapMultilingual")
  if owid and MapMultilingual and MapMultilingual.UploadMapMultilingual then
    MapMultilingual:UploadMapMultilingual(owid)
  end
end

function UploadMap(owid, open, archiveType, worldName, text, activity, canrecord, MultiLangName, MultiLangDesc)
  if not CheckUin() then
    return
  end
  local MapMultilingual = GetInst("MapMultilingual")
  if MapMultilingual and MapMultilingual:CheckMpaNeedUpload(owid) then
    MapMultilingual:AddMpaMultilingual(owid, {
      Name = {
        textList = JSON:decode(MultiLangName).textList
      },
      Desc = {
        textList = JSON:decode(MultiLangDesc).textList
      }
    })
  end
  return AccountManager:requestOpenOWorld(owid, open, archiveType, worldName, text, activity, canrecord, MultiLangName, MultiLangDesc)
end

function getUploadPreUrl(fn_wid, open)
  if fn_wid and 7 < #fn_wid then
    local url_ = mapservice.getserver() .. "/miniw/map/?act=upload_pre&v=3&fn=" .. fn_wid .. addUploadNodeInfo()
    local owid = string.sub(fn_wid, 2, #fn_wid)
    if type(open) == "number" and (open == 1 or open == 2) then
      url_ = url_ .. "&open=" .. open
    end
    local long_url_ = url_addParams(url_) .. "&" .. http_getRealNameMobileSum()
    long_url_ = UrlAddAuth(long_url_)
    long_url_ = ns_http_sec.encodeS7Url(long_url_)
    return long_url_
  else
    return ""
  end
end

function addUploadAchieveInfo()
  local ret_ = ""
  if ns_data.self_total_achieve and ns_data.self_total_achieve > 0 then
    local check_sum_str_ = "_" .. ns_data.self_total_achieve
    ret_ = "&tk1=" .. ns_data.self_total_achieve .. "&tks=" .. ns_http_sec.get_tk_sum(check_sum_str_)
  end
  return ret_
end

function addUploadNpcShopInfo(wid)
  local ret_ = ""
  local hasShopNum = 0
  local skuNumSum = 0
  local showADNumSum = 0
  local npcList = {}
  if wid and ModEditorMgr:ensureMapHasDefualtMod(wid) then
    local inGame = ClientCurGame and ClientCurGame:isInGame()
    local loaded = false
    if not inGame then
      loaded = ModMgr:loadWorldMods(wid)
    end
    local currentModCount = ModMgr:getMapModCount()
    for i = 1, currentModCount do
      local moddesc = ModMgr:getMapModDescByIndex(i - 1)
      local uuid = moddesc.uuid
      local mod = ModMgr:getMapModByUUID(uuid)
      local allShopNum = mod:GetNpcShopDefSize()
      for i = 1, allShopNum do
        local def = mod:GetNpcShopDefByIndex(i - 1)
        if def then
          local skuNum = def:getSkuSize()
          local shopID = def.iShopID
          local showADNum = 0
          if 0 < skuNum then
            for i = 0, skuNum - 1 do
              local skuDef = def:getNpcShopSkuDefByIdx(i)
              local iShowAD = skuDef.iShowAD
              if iShowAD == 1 then
                showADNum = showADNum + 1
              end
            end
          end
          skuNumSum = skuNumSum + skuNum
          showADNumSum = showADNumSum + showADNum
          local has = false
          for _, value in ipairs(npcList) do
            if value == def.sInnerKey then
              has = true
            end
          end
          if not has then
            table.insert(npcList, def.sInnerKey)
          end
        end
      end
    end
    if loaded then
      ModMgr:unLoadCurMods(wid, false)
    end
  end
  hasShopNum = #npcList
  ret_ = "&npcshop_ad=" .. tostring(hasShopNum) .. "&npcshop_item=" .. tostring(skuNumSum) .. "&npcshop_aditem=" .. tostring(showADNumSum)
  return ret_
end

function addUploadAchieveIntroPics()
  local ret_ = ""
  local intropics = GetCurIntroPics()
  if intropics and 0 < #intropics then
    ret_ = "&intropics="
    for i = 1, #intropics do
      local filepath = intropics[i]
      local begin = string.find(filepath, "/intropics/")
      local filename = string.sub(filepath, begin + 11)
      if #intropics == i then
        ret_ = ret_ .. filename
      else
        ret_ = ret_ .. filename .. ","
      end
    end
  end
  return ret_
end

function getUploadRetUrl(params_)
  if params_ and 32 < #params_ then
    if SSMgr_HasAdv then
      local hasadv = SSMgr_HasAdv(params_)
      if hasadv ~= nil then
        params_ = params_ .. "&hasadv=" .. hasadv
      end
    end
    local wid = g_UploadRetWid
    local para = {}
    if wid ~= 0 then
      g_UploadRetWid = 0
      if GetInst("MapFileParseInterface") and GetInst("MapFileParseInterface").GetUpatePara then
        para = GetInst("MapFileParseInterface"):GetUpatePara(wid)
      end
    end
    local add = addUploadAchieveIntroPics()
    local url_ = mapservice.getserver() .. "/miniw/map/?act=upload_ret&v=3&" .. params_ .. addUploadAchieveInfo() .. add
    for k, v in pairs(para) do
      url_ = url_ .. "&" .. k .. "=" .. tostring(v)
    end
    local long_url_ = url_addParams(url_)
    long_url_ = UrlAddAuth(long_url_) .. "&" .. http_getRealNameMobileSum()
    long_url_ = ns_http_sec.encodeS7Url(long_url_)
    return long_url_
  end
  return ""
end

function getOfficialTemplate()
  ShowLoadLoopFrame(true, "file:mapservice -- func:getOfficialTemplate")
  local url = mapservice.getserver() .. "/miniw/map/?act=get_official_map_template"
  url = UrlAddAuth(url)
  
  local function RespOfficialTemplate(ret, userdata)
    ShowLoadLoopFrame(false)
    if not ret then
      ShowGameTipsWithoutFilter(GetS(1000710))
      return
    end
    if ret.ret ~= 0 then
      return
    end
    if ret.list == nil or #ret.list == 0 then
      return
    end
    
    local function GetMapDetailResp(maps, userdata)
      if type(maps) ~= "table" then
        ShowGameTipsWithoutFilter(GetS(1000710))
        maps = {}
      end
      table.insert(maps, 1, {
        UseOldDevelopMode = "true",
        name = GetS(1000709)
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/compose",
        "miniui/miniworld/c_miniwork"
      })
      GetInst("MiniUIManager"):OpenUI("GameTemplatePanel", "miniui/miniworld/ugc_game_template", "GameTemplatePanelAutoGen", maps)
    end
    
    ReqMapInfo(ret.list, GetMapDetailResp, nil, {"normal", "select"}, true)
  end
  
  ns_http.func.rpc(url, RespOfficialTemplate, nil, nil, true)
end

function getOfficialRankTemplateList()
  local function GetRankTemplateListCb(maps, reqInfo)
    if maps == nil or reqInfo == nil or reqInfo.label == nil or reqInfo.buyType == nil or reqInfo.order == nil then
      return
    end
    if type(maps) ~= "table" or #maps == 0 then
      ShowGameTipsWithoutFilter(GetS(1000710))
      maps = {}
    end
    table.insert(maps, 1, {
      UseOldDevelopMode = "true",
      name = GetS(1000709)
    })
    local gameTemplatePanelAutoGen = GetInst("MiniUIManager"):GetUI("GameTemplatePanelAutoGen")
    if gameTemplatePanelAutoGen and gameTemplatePanelAutoGen.ctrl then
      gameTemplatePanelAutoGen.ctrl.model:SetIncomingParam(maps)
      gameTemplatePanelAutoGen.ctrl:RefreshList()
    else
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/compose",
        "miniui/miniworld/c_miniwork"
      })
      GetInst("MiniUIManager"):OpenUI("GameTemplatePanel", "miniui/miniworld/ugc_game_template", "GameTemplatePanelAutoGen", maps)
    end
  end
  
  GetInst("MiniWorksService"):ReqMapTemplateData(1, 1, 3, GetRankTemplateListCb)
end

function lua_respUpload(ret, owid, isRentDebugMode)
  print("lua_respUpload ", ret)
  if string.find(ret, "fail:filter") then
    ShowGameTipsWithoutFilter(GetS(10546), 3)
  elseif string.find(ret, "fail:check_score") then
    ShowGameTipsWithoutFilter(GetS(339), 3)
  elseif string.find(ret, "fail:need_uin_auth") then
    ShowGameTipsWithoutFilter(GetS(100255), 3)
  elseif string.find(ret, "fail:checking") then
    ShowGameTipsWithoutFilter(GetS(25810), 3)
  elseif string.find(ret, "fail:need_uin_mobile") then
    ShowGameTipsWithoutFilter(GetS(100254), 3)
  elseif string.find(ret, "fail:map_list_limit") then
    ShowGameTipsWithoutFilter(GetS(32020), 3)
  elseif string.find(ret, "fail:noRealNameMobile00") or string.find(ret, "fail:noRealNameMobile01") then
    ShowGameTipsWithoutFilter(GetS(22037), 3)
  elseif string.find(ret, "fail:noRealNameMobile10") then
    ShowGameTipsWithoutFilter(GetS(10643), 3)
  elseif string.find(ret, "fail:studio info error") then
    MessageBox(5, GetS(60116), function(btn)
      if btn == "left" and owid then
        CSOWorld:reqAfterUpload(owid)
      end
    end)
  else
    ShowGameTips(GetS(100254), 3)
  end
  ShareArchive_MapUploadFailed(owid, isRentDebugMode)
end

function NoviciateDeveloperTips()
  MessageBox(4, GetS(55789), function()
    standReportEvent("4", "PROB_DEV_POPUP", "Confirm", "click")
  end)
  standReportEvent("4", "PROB_DEV_POPUP", "-", "view")
end

function addUploadNodeInfo()
  local ret_ = ""
  if ns_data.node_info and ns_data.node_info.n then
    ret_ = "&n=" .. ns_data.node_info.n
  end
  return ret_
end

function getUploadTempPreUrl(type_)
  if type_ == "time" then
    local url_ = mapservice.getserver() .. "/miniw/map/?act=upload_pre_time" .. addUploadNodeInfo()
    local long_url_ = url_addParams(url_)
    long_url_ = UrlAddAuth(long_url_)
    long_url_ = ns_http_sec.encodeS7Url(long_url_)
    return long_url_
  elseif type_ == "plugin" then
    local url_ = mapservice.getserver() .. "/miniw/map/?act=upload_pre_plugin&ext=zip" .. addUploadNodeInfo()
    local long_url_ = url_addParams(url_)
    long_url_ = UrlAddAuth(long_url_)
    long_url_ = ns_http_sec.encodeS7Url(long_url_)
    return long_url_
  else
    Log("ERROR: unknow type_")
    assert(0)
  end
  return ""
end

function setDownloadWhere(from_wid_, where_)
  if from_wid_ and where_ then
    local ret_, fromowid_ = check_wid2(from_wid_)
    if ret_ then
      download_ret_where[fromowid_] = where_
    end
  end
end

function getDownloadRetUrl(from_wid_)
  if from_wid_ and 7 <= #from_wid_ then
    from_wid_ = "w" .. from_wid_
    local url_ = mapservice.getserver() .. "/miniw/map/?act=download_ret&v=2&fn=" .. from_wid_
    Log("call getDownloadRetUrl")
    local ret_, fromowid_ = check_wid2(from_wid_)
    if download_ret_where[fromowid_] then
      url_ = url_ .. "&where=" .. download_ret_where[fromowid_]
    end
    local long_url_ = UrlAddAuth(url_)
    download_ret_where[from_wid_] = nil
    return long_url_
  end
  return ""
end

function ReqDownloadRet(owid)
  local url = getDownloadRetUrl(owid)
  MiniLog("ReqDownloadRet", url)
  if url == "" then
    return
  end
  local t_ = GetInst("lobbyDataManager")
  if t_ and t_.AddDownloadTime then
    GetInst("lobbyDataManager"):AddDownloadTime(owid, os.time())
  end
  ns_http.func.rpc(url, RespDownloadRet, owid, nil, true)
  if DeveloperWelfareReport then
    DeveloperWelfareReport:reportDownMap(owid)
  end
  TranslateMgr:insertTranslateInfo(owid, owid)
end

function RespDownloadRet(ret, userdata)
  if CheckHttpRpcRet(ret, true) == false then
    return
  end
  if ret and ret.ret ~= nil and ret.ret == 0 then
    if ret.msg and ret.msg == "ok1" then
      AccountManager:syncWorldDesc(userdata, 1)
    elseif ret.is_creator ~= nil and 1 <= ret.is_creator then
      AccountManager:syncWorldDesc(userdata, 2)
    end
  end
end

function ReqUnChecking(url, owid)
  if url == "" or owid == "" then
    return
  end
  local num_owid = tonumber(owid)
  
  local function RspUnChecking(ret, owids)
    if ret and string.find(ret, "ok") then
      ShowGameTips(GetS(10652), 3)
    else
      ShowGameTips(GetS(10653), 3)
    end
    ReqSyncWorldListFromServer(AccountManager:getUin(), owids)
  end
  
  ns_http.func.rpc_string_raw(url, RspUnChecking, {num_owid}, nil)
end

function PauseUploadMap(owid)
  AccountManager:requestPauseOpenWorld(owid)
end

function ContinueUploadMap(owid)
  if not CheckUin() then
    return
  end
  AccountManager:requestContinueOpenWorld(owid)
end

function lua_respDownload(error_code, progress, url_, owid_, retry_, task_id_)
  Log("call lua_respDownload code=" .. error_code .. "|" .. (progress or "nil") .. "|" .. (url_ or "nil") .. "|" .. (owid_ or "nil") .. "|" .. (retry_ or "nil"))
  if retry_ and 0 < retry_ then
  else
    local txt_ = ""
    if "error_md5" == error_code then
      txt_ = GetS(9090)
    elseif "error_unzip" == error_code then
      txt_ = GetS(9091)
    elseif "error_update" == error_code then
      txt_ = GetS(9092)
    elseif "error_httpcode" == error_code then
      txt_ = GetS(9093)
    elseif "error_file_no_found" == error_code then
      txt_ = GetS(9094)
    else
      txt_ = GetS(3851)
    end
    if reportMapDownloadEvent then
      local standby3 = error_code or "error_other"
      local tb = {
        standby3 = standby3 .. "#" .. tostring(progress),
        button_state = url_
      }
      reportMapDownloadEvent(owid_, "download_error", nil, nil, nil, tb)
    end
    DownloadErrorCallback(error_code)
    if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
      DebugGuideLog("[lua_respDownload]\228\184\139\232\189\189\229\156\176\229\155\190error_code=", error_code, ",owid_=", owid_, ",progress=", progress, ",retry_=", retry_, ", url=", url_)
      GetInst("MiniUIGuideMgr"):SkipCurGuideStep()
    end
    MessageBox(4, txt_ .. ":" .. (progress or ""))
  end
  if progress and url_ then
    lua_http_error_report("download", progress, url_, owid_ or "", task_id_)
  end
end

function lua_respDownload_ok(url_, owid_, task_id_)
  if reportMapDownloadEvent then
    local tb = {button_state = url_}
    reportMapDownloadEvent(owid_, "download_ok", nil, nil, nil, tb)
  end
  lua_http_ok_report("download_ok", url_, owid_ or "", task_id_)
  local guide_condition = GetInst("GuideCondition")
  local guide_config = GetInst("GuideConfig")
  if guide_condition and guide_config and not guide_config:IsUseOldConfig() then
    guide_condition:SetDownloadMapTimes()
  end
  threadpool:work(function()
    threadpool:wait(0.1)
    if GetInst("MiniUIManager") and GetInst("MiniUIManager"):IsShown("NewMiniWorksAutoGen") then
      GetInst("MiniUIGuideMgr"):U1CheckGuide({
        SceneId = EGuideScene.MoreGame
      })
    end
  end)
  if NewBattlePassEventOnTrigger then
    NewBattlePassEventOnTrigger("downloadmap")
  end
  if getglobal("PopularRecommend") and getglobal("PopularRecommend"):IsShown() then
    local ctrl = GetInst("UIManager"):GetCtrl("PopularRecommend")
    if ctrl and ctrl.ReportPopularRecommendMapEvent then
      ctrl:ReportPopularRecommendMapEvent("DOWNLOADFINISH", owid_)
    end
  elseif getglobal("RecommendMapFrame") and getglobal("RecommendMapFrame"):IsShown() and ReportRecommendMapEvent then
    ReportRecommendMapEvent("DOWNLOADFINISH", owid_)
  end
  if GetInst("MiniUIGuideMgr") then
    GetInst("MiniUIGuideMgr"):SaveConfigMapInfo(owid_)
  end
  if MAReportTask then
    MAReportTask(EnumMATaskParam.MapDownLoad)
  end
end

function DownloadMap(map, options)
  if not CheckUin() then
    return false
  end
  
  local function startDownload(map)
    if map then
      add_map_prefs(map.label, 1)
      if map then
        GetInst("lobbyDataManager"):AddDownloadTime(map.owid, os.time())
      end
      options = options or {}
      Log("DownloadMap: owid=" .. map.owid .. ", download_count=" .. map.download_count .. ", from_tdr=" .. tostring(map.from_tdr))
      local canPlay = CheckMapVersionIsValid(map)
      if canPlay == false then
        if IsUIFrameShown("LoadingFrame") then
          SetEnterGameLoadingState(false)
          gb_HideLoadingFrame()
        end
        return false
      end
      local listids
      if ns_version and ns_version.outer_checker_uin and ns_version.outer_checker_uin.list then
        listids = ns_version.outer_checker_uin.list
      end
      local matchuin = "," .. AccountManager:getUin() .. ","
      local checked = listids and string.find("," .. listids .. ",", matchuin) or false
      local btnstate = GetMapDownloadBtnState(map)
      Log("  btnstate.buttontype = " .. tostring(btnstate.buttontype))
      if btnstate.buttontype == DOWNBTN_DOWNLOAD then
        if map.worldtype ~= 9 and GetDownArchiveNum() >= DownArchiveMaxNum() then
          ShowGameTips(GetS(28), 3)
          return false
        end
        if map.worldtype == 9 and GetDownArchiveNum() >= DownArchiveMaxNum() then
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
          SetWaitDownMapFrame(map, options, mapservice.net_flow.wait)
          return false
        else
          ReqDownloadNewMap(map, options)
        end
      elseif btnstate.buttontype == DOWNBTN_PAUSE_DOWNLOAD then
        if IsUIFrameShown("LoadingFrame") then
          CSOWorld:ContinueDownloadMap(map)
        end
      elseif btnstate.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
        CSOWorld:ContinueDownloadMap(map)
      elseif btnstate.buttontype == DOWNBTN_ENTERWORLD then
        return true
      end
      if IsUIFrameShown("LoadingFrame") then
        return false
      else
        return true
      end
    else
      return false
    end
  end
  
  local isauthor = map.author_uin == AccountManager:getUin()
  local owid = map.owid
  if isauthor then
    return startDownload(map)
  else
    return startDownload(map)
  end
end

function DelayContinueDownloadMap(map, delayTime)
  if curTime == 0 then
    curTime = os.time()
    StopDownloadMap(map)
  end
  if delayTime <= os.time() - curTime then
    curTime = 0
    continueCount = continueCount + 1
    if 5 < continueCount then
      DownloadErrorCallback(-1)
      ShowGameTips(GetS(3851))
      continueCount = 0
      print("Harkey download timeout")
    else
      print("Harkey ContinueDownloadMap")
      CSOWorld:ContinueDownloadMap(map)
    end
  end
end

function GetContinueCount()
  return continueCount
end

function SetContinueCount(count)
  continueCount = count
end

function ReqDownloadNewMap(map, options)
  if map and ns_version and ns_version.forceReqMapInDownload == 1 then
    local url = mapservice.getserver() .. "/miniw/map/?act=get_single_map_info&fn=" .. map.owid
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, function(ret)
      if CheckHttpRpcRet(ret, true) and ret._k_ == map.owid then
        local servermap = ret.normal or ret.select
        if servermap then
          map.download_dir = servermap.dir or ""
          map.download_node = tonumber(servermap.node) or 0
          map.download_md5 = servermap.md5 or ""
        end
      end
      OLD_ReqDownloadNewMap(map, options)
    end, nil, nil, true)
  else
    OLD_ReqDownloadNewMap(map, options)
  end
end

function OLD_ReqDownloadNewMap(map, options)
  Log("OLD_ReqDownloadNewMap: " .. map.owid)
  if mapservice.downloadLimitPulling then
    return
  end
  local netState = GetClientInfo():getNetworkState()
  if netState == 0 then
    ShowGameTips(GetS(3893), 3)
    return
  end
  local data = {map = map, options = options}
  if options.isqqmap or CSOWorld:isGmCommandsEnabled() then
    DoDownloadNewMap(data)
  end
  if mapservice.downloadLimitPulled then
    Log("mapservice.downloadLimit = " .. mapservice.downloadLimit)
    if mapservice.downloadLimit >= 1 then
      mapservice.downloadLimit = mapservice.downloadLimit - 1
      DoDownloadNewMap(data)
    else
      ShowGameTips(GetS(4522), 3)
    end
  else
    mapservice.downloadLimitPulling = true
    local url = mapservice.getserver() .. "/miniw/map/?act=download_map_limit"
    url = UrlAddAuth(url)
    ShowLoadLoopFrame(true, "file:mapservice -- func:OLD_ReqDownloadNewMap")
    ns_http.func.rpc_string(url, RespDownloadNewMap, data, nil, true)
  end
end

function RespDownloadNewMap(ret, data)
  Log("RespDownloadNewMap '" .. tostring(ret) .. "'")
  mapservice.downloadLimitPulling = false
  ShowLoadLoopFrame(false)
  mapservice.downloadLimitPulled = true
  if ret and string.find(ret, "ok") then
    local num = tonumber(string.match(ret, "ok:(%d+)"))
    mapservice.downloadLimit = num or 0
    mapservice.downloadLimit = mapservice.downloadLimit - 1
    DoDownloadNewMap(data)
  else
    ShowGameTips(GetS(4522), 3)
  end
end

function DoDownloadNewMap(data)
  local map = data.map
  local options = data.options
  StatisticsTools:gameEvent("LoadWorld")
  if not map.from_tdr then
    StatisticsTools:gameEvent("httpDownload_Start")
  end
  local isauthor = map.author_uin == AccountManager:getUin()
  if map.from_tdr then
    if isauthor then
      AccountManager:requestDownWorld(map.owid, 4)
    else
      AccountManager:requestDownWorld(map.owid, 2)
    end
  else
    local isqqmap = options.isqqmap or false
    CSOWorld:DownloadMap(map, false, isqqmap)
  end
  if not isauthor and (map.worldtype == 4 or map.worldtype == 5) then
    AccountManager:setCurWorldPassPortEndTime(map.owid, -1)
  end
  if options.statisticsDownload then
    local fromUiLabel = options.fromUiLabel or -1
    local fromUiPart = options.fromUiPart or ""
    local supportlang = map.translate_supportlang or 0
    local sourcelang = map.translate_sourcelang or 0
    if supportlang <= math.pow(2, sourcelang) then
      supportlang = -1
    end
    StatisticsTools:miniworksDownMap(map.owid, map.author_uin, fromUiLabel, fromUiPart, supportlang)
  end
end

function StopDownloadMap(map)
  if map then
    CSOWorld:PauseDownloadMap(map)
  end
end

function EnterDownloadedMap(map)
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(1204), 3)
    return false
  end
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return false
  end
  local worldtype = -1
  local worldid = -1
  local fromowid = -1
  local gameLabel = -1
  local supportlang = -1
  local srclang = -1
  local curlang = -1
  local worldInfo = {}
  for i = 0, AccountManager:getMyWorldList():getNumWorld() - 1 do
    local wdesc = AccountManager:getMyWorldList():getWorldDesc(i)
    if wdesc == nil then
      return
    end
    local from_http = wdesc.fromHttp
    local from_tdr = from_http == 0
    print("####Ping####: EnterDownloadedMap worldid fromowid owid", wdesc.worldid, wdesc.fromowi, map.owid)
    if (wdesc.worldid == map.owid or wdesc.fromowid == map.owid) and from_tdr == map.from_tdr and wdesc.shareVersion == map.share_version then
      worldid = wdesc.worldid
      worldtype = wdesc.worldtype
      fromowid = wdesc.fromowid
      gameLabel = wdesc.gameLabel
      supportlang = wdesc.translate_supportlang
      srclang = wdesc.translate_sourcelang
      curlang = wdesc.translate_currentlang
      worldInfo = wdesc
      break
    end
  end
  if 0 < worldid then
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(fromowid)
    if mapIsBreakLaw then
    end
    if mapIsBreakLaw == 1 then
      ShowGameTips(GetS(10561), 3)
      return
    elseif mapIsBreakLaw == 2 then
      ShowGameTips(GetS(3632), 3)
      return
    end
    if CheckPassPortInfo(worldInfo) ~= 0 then
      return false
    end
    RequestEnterWorld(worldid, false, function(succeed)
      if succeed then
        HideLobby()
        ShowLoadingFrame()
        if AccountManager:findWorldDesc(worldid) and supportlang > math.pow(2, srclang) then
          statisticsGameEvent(62002, "%s", tostring(curlang), "%s", tostring(worldid), "%s", tostring(fromowid))
        end
        statisticsGameEvent(8007, "%d", worldtype)
        statisticsGameEvent(8008, "%d", gameLabel)
      end
    end)
    ns_ma.ma_play_map_set_enter({where = "downloadUI"})
    return true
  else
    return false
  end
end

function HandleShareRoomRSRentConnect(result, detailreason)
  HideLoadingIndicator()
  RoomCloseCircleFlag()
  if result == 9 then
    if AccountManager:requestJoinRentWorld(0, detailreason) then
      local uin, roomid = getRoomUinAndRoomID(detailreason)
      GetGameInfo():SetCurrentRentRoomId(roomid)
      GetGameInfo():SetCurrentRentRoomUin(uin)
      local roomDesc = AllRoomManager:GetCSRoomDescByKey(detailreason) or AllRoomManager:FindReqConnectRoom(detailreason)
      if roomDesc then
        RecentlyCSRoom:UpdateRoomInfo(roomDesc.fromowid, roomDesc.thumbnail, roomDesc.room_name, uin, roomid)
        MapRewardClass:SetMapsReward(roomDesc.fromowid)
        if roomDesc.fromowid then
          DeveloperFromOwid = roomDesc.fromowid
          g_ScreenshotShareRoomDesc = roomDesc
        end
        local gamelabel = AllRoomManager:GetRoomLabel(roomDesc.label, roomDesc.worldtype)
        RoomInteractiveData.curMapwid = roomDesc.fromowid
        RoomInteractiveData.connect_mode = roomDesc.connect_mode
        RoomInteractiveData.curRoomName = roomDesc.room_name
        RoomInteractiveData.cur_gameLabel = gamelabel
        local statisticsParam = GetRoomParamByRoomDesc(roomDesc)
        StatisticsTools:joinRoom(false, gamelabel, SAID_JoinRoomEx, statisticsParam.roomID, statisticsParam.roomType, statisticsParam.roomOwnner)
        reportGameJoinCall(2, roomDesc)
        ReportGameJoinLoadCall(2, roomDesc)
        local cid = "0"
        if roomDesc and 0 < roomDesc.fromowid then
          cid = tostring(roomDesc.fromowid)
        elseif roomDesc.owid and 0 < roomDesc.owid then
          cid = tostring(roomDesc.owid)
        elseif roomDesc.wid and 0 < roomDesc.wid then
          cid = tostring(roomDesc.wid)
        elseif roomDesc.map_type then
          cid = roomDesc.map_type
        end
        newlobby_SaveMapHistory(cid)
      else
        StatisticsTools:joinRoom(false, 0, SAID_JoinRoomEx, "0", "3", "")
        reportGameJoinCall(2, roomDesc)
        ReportGameJoinLoadCall(2, roomDesc)
      end
    end
    local isMiniworksOneKeyEnterRoom = false
    if GetMiniWorksOneKeyEnterRoomState() == 2 then
      SetMiniWorksOneKeyEnterRoomState(0)
      isMiniworksOneKeyEnterRoom = true
    end
    EnterGameFromShopSkinDisplay()
    getglobal("MiniWorksFrame"):Hide()
    if HasUIFrame("ArchiveInfoFrameEx") and getglobal("ArchiveInfoFrameEx"):IsShown() then
      GetInst("UIManager"):Close("ArchiveInfoFrameEx")
    end
    getglobal("FriendChatFrame"):Hide()
    showRoomFrameFromCloudServer = true
    getglobal("FriendFrame"):Hide()
    CloseRoomFrame()
    local networkState = GetNetworkState()
    local delay = AccountManager and AccountManager.get_network_delay and AccountManager:get_network_delay() or 250
    statisticsGameEvent(633, "%d", networkState)
    statisticsGameEvent(634, "%d", delay / 1000)
    GetInst("UIManager"):Close("CloudServerLobby")
    CloseRoomFrame()
    local ComebackFrame = getglobal("ComeBackFrame")
    if ComebackFrame and ComebackFrame:IsShown() then
      local roomDesc = AllRoomManager:GetCSRoomDescByKey(detailreason)
      local cid = "0"
      if roomDesc then
        cid = roomDesc.fromowid
      end
      GetInst("UIManager"):GetCtrl("ComeBackFrame"):EnterRoomSuccess(result, cid)
    end
    local MapRoomFrame = getglobal("MapRoom")
    if MapRoomFrame and MapRoomFrame:IsShown() then
      local roomDesc = AllRoomManager:GetCSRoomDescByKey(detailreason)
      local cid = "0"
      if roomDesc then
        cid = roomDesc.fromowid
      end
      GetInst("UIManager"):GetCtrl("MapRoom"):EnterRoomSuccess(result, cid)
    end
    ShowLoadingFrame()
  else
    local ComebackFrame = getglobal("ComeBackFrame")
    if ComebackFrame and ComebackFrame:IsShown() then
      local roomDesc = AllRoomManager:GetCSRoomDescByKey(detailreason) or AllRoomManager:FindReqConnectRoom(detailreason)
      local cid = "0"
      if roomDesc then
        cid = roomDesc.fromowid
      end
      GetInst("UIManager"):GetCtrl("ComeBackFrame"):EnterRoomFail(result, cid)
    end
    local _, _, catchFailedCode = GetInst("RoomMatchingManager"):RoomEnterFailed(detailreason or "", nil, nil, result)
    if not catchFailedCode then
      reportGameJoinCallFailed1(result, AllRoomManager:GetCSRoomDescByKey(detailreason) or AllRoomManager:FindReqConnectRoom(detailreason))
    end
    local MapRoomFrame = getglobal("MapRoom")
    if MapRoomFrame and MapRoomFrame:IsShown() then
      local roomDesc = AllRoomManager:GetCSRoomDescByKey(detailreason) or AllRoomManager:FindReqConnectRoom(detailreason)
      local cid = "0"
      if roomDesc then
        cid = roomDesc.fromowid
      end
      GetInst("UIManager"):GetCtrl("MapRoom"):EnterRoomFail(result, cid)
    end
  end
end

function GetMapDownloadBtnState(map)
  local buttontype, progress, isWaiting = CSOWorld:getDownWorldBtnState(map, 0, 0, false)
  local stateInfo = {buttontype = buttontype, progress = progress}
  if isWaiting then
    stateInfo.isWaiting = isWaiting
  end
  return stateInfo
end

function GetMapOwidByFromOwid(fromOwid, shareVersion)
  local num = AccountManager:getMyWorldList():getNumWorld()
  for i = 1, num do
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
    if worldInfo and worldInfo.fromowid and worldInfo.fromowid == fromOwid and worldInfo.shareVersion and worldInfo.shareVersion == shareVersion then
      return worldInfo.worldid
    end
  end
  return 0
end

function GetMapThumbnailPath(map)
  if not map then
    return
  end
  Log("GetMapThumbnailPath() owid=" .. map.owid .. " thumb_md5=" .. tostring(map.download_thumb_md5) .. " node=" .. tostring(map.download_node) .. " dir=" .. tostring(map.download_dir) .. " ui_obj_name=" .. tostring(ui_obj_name))
  if BreakLawMapControl:VerifyMapID(map.owid) == 1 then
    return 0, "ui/snap_jubao.png", GetS(20309)
  elseif BreakLawMapControl:VerifyMapID(map.owid) == 2 then
    return 0, "ui/snap_jubao.png", GetS(3635)
  end
  if map.download_thumb_url and #map.download_thumb_url >= 10 then
    return 1, map.download_thumb_url
  elseif map.download_dir == nil or map.download_node == nil or map.download_thumb_md5 == nil or map.download_thumb_md5 == "" then
    Log("thumbnail owid=" .. map.owid .. " invalid params")
    if map.download_thumb_md5_ban and map.download_thumb_md5_ban ~= "" then
      return 0, "ui/snap_jubao.png", GetS(25237)
    end
  end
  local url_list = {}
  for i = 1, #mapservice.thumbnailServers do
    local server_url = mapservice.thumbnailServers[i]
    if map.download_thumb_md5 and map.download_thumb_md5 ~= "" then
      local url = ServerUrlReplaceNode(server_url, map.download_node) .. tostring(map.download_node) .. "/" .. map.download_dir .. "/" .. map.download_thumb_md5 .. ".png"
      table.insert(url_list, url)
    end
  end
  if 0 < #url_list then
    return 1, url_list[1]
  else
    local worldInfo = AccountManager:findWorldDesc(map.owid)
    if worldInfo then
      local imgPath = string.format("data/w%s/thumb.png_", worldInfo.worldid)
      if gFunc_isStdioFileExist(imgPath) then
        return 0, imgPath
      end
    end
    return 0, mapservice.thumbnailDefaultTexture
  end
end

function GetMapThumbnail(map, ui_obj_name, isnew, userdata, replace)
  if not map then
    return
  end
  print("\232\174\190\231\189\174\229\156\176\229\155\190\231\188\169\231\149\165\229\155\190 GetMapThumbnail() owid=" .. map.owid .. " thumb_md5=" .. tostring(map.download_thumb_md5) .. " node=" .. tostring(map.download_node) .. " dir=" .. tostring(map.download_dir) .. " ui_obj_name=" .. tostring(ui_obj_name))
  local explainComponent = getglobal(ui_obj_name .. "Explain")
  if BreakLawMapControl:VerifyMapID(map.owid) == 1 then
    if explainComponent then
      explainComponent:SetText(GetS(20309))
      explainComponent:Show()
    end
    getglobal(ui_obj_name):SetTexture("ui/snap_jubao.png")
    if isnew then
      getglobal(ui_obj_name):Show()
    end
    return
  elseif BreakLawMapControl:VerifyMapID(map.owid) == 2 then
    if explainComponent then
      explainComponent:SetText(GetS(3635))
      explainComponent:Show()
    end
    getglobal(ui_obj_name):SetTexture("ui/snap_jubao.png")
    if isnew then
      getglobal(ui_obj_name):Show()
    end
    return
  end
  if explainComponent then
    explainComponent:Hide()
  end
  if map.download_thumb_url and #map.download_thumb_url >= 10 then
    print("\232\174\190\231\189\174\229\156\176\229\155\190\231\188\169\231\149\165\229\155\190  download_thumb_url owid=" .. map.owid .. ", url=" .. map.download_thumb_url)
    local url_list = {
      map.download_thumb_url
    }
    local cache_file_path = mapservice.downloadThumbnailRoot .. ns_advert.func.trimUrlFile(map.download_thumb_url)
    print("\232\174\190\231\189\174\229\156\176\229\155\190\231\188\169\231\149\165\229\155\190  download_thumb_url path=" .. cache_file_path)
    if not isnew then
      getglobal(ui_obj_name):SetTexture(mapservice.thumbnailDefaultTexture)
    end
    DownloadThumbnail(url_list, cache_file_path, ui_obj_name, nil, nil, userdata)
    return
  elseif map.download_dir == nil or map.download_node == nil or map.download_thumb_md5 == nil or map.download_thumb_md5 == "" then
    print("\232\174\190\231\189\174\229\156\176\229\155\190\231\188\169\231\149\165\229\155\190 thumbnail owid=" .. map.owid .. " invalid params, download_thumb_md5=", map.download_thumb_md5)
    getglobal(ui_obj_name):SetTexture(mapservice.thumbnailDefaultTexture)
    if map.download_thumb_md5_ban and map.download_thumb_md5_ban ~= "" then
      getglobal(ui_obj_name):SetTexture("ui/snap_jubao.png")
      if explainComponent then
        explainComponent:SetText(GetS(25237))
        explainComponent:Show()
      end
    end
    if isnew then
      getglobal(ui_obj_name):Show()
    end
    return
  end
  local url_list = {}
  for i = 1, #mapservice.thumbnailServers do
    local server_url = mapservice.thumbnailServers[i]
    local url = ServerUrlReplaceNode(server_url, map.download_node) .. tostring(map.download_node) .. "/" .. map.download_dir .. "/" .. map.download_thumb_md5 .. ".png"
    table.insert(url_list, url)
  end
  print("\232\174\190\231\189\174\229\156\176\229\155\190\231\188\169\231\149\165\229\155\190 url_list=", url_list)
  local cache_file_path = mapservice.downloadThumbnailRoot .. map.download_thumb_md5 .. ".png_"
  local check_md5 = map.download_thumb_md5
  if not isnew then
    getglobal(ui_obj_name):SetTexture(mapservice.thumbnailDefaultTexture)
  end
  DownloadThumbnail(url_list, cache_file_path, ui_obj_name, check_md5, nil, userdata, nil, replace)
end

function LoadSetMapThumbnail(map, mapload, isnew, userdata, callback)
  if not map then
    return
  end
  MiniLog("GetMapThumbnail() owid=" .. map.owid .. " thumb_md5=" .. tostring(map.download_thumb_md5) .. " node=" .. tostring(map.download_node) .. " dir=" .. tostring(map.download_dir) .. " ui_obj_name=" .. tostring(ui_obj_name))
  if BreakLawMapControl:VerifyMapID(map.owid) == 1 then
    if mapload then
      mapload:setIcon("ui/snap_jubao.png")
      if isnew then
        mapload:setVisible(true)
      end
    end
    return
  elseif BreakLawMapControl:VerifyMapID(map.owid) == 2 then
    if mapload then
      mapload:setIcon("ui/snap_jubao.png")
      if isnew then
        mapload:setVisible(true)
      end
    end
    return
  end
  if map.download_thumb_url and #map.download_thumb_url >= 10 then
    Log("download_thumb_url owid=" .. map.owid .. ", url=" .. map.download_thumb_url)
    local url_list = {
      map.download_thumb_url
    }
    local cache_file_path = mapservice.downloadThumbnailRoot .. ns_advert.func.trimUrlFile(map.download_thumb_url)
    Log("download_thumb_url path=" .. cache_file_path)
    if mapload and not isnew then
      mapload:setIcon(mapservice.thumbnailDefaultTexture)
    end
    LoadDownloadThumbnail(url_list, cache_file_path, mapload, nil, nil, userdata, callback)
    return
  elseif map.download_dir == nil or map.download_node == nil or map.download_thumb_md5 == nil or map.download_thumb_md5 == "" then
    Log("thumbnail owid=" .. map.owid .. " invalid params")
    if mapload then
      mapload:setIcon(mapservice.thumbnailDefaultTexture)
      if map.download_thumb_md5_ban and map.download_thumb_md5_ban ~= "" then
        mapload:setIcon("ui/snap_jubao.png")
      end
      if isnew then
        mapload:setVisible(true)
      end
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
  if mapload and not isnew then
    mapload:setIcon(mapservice.thumbnailDefaultTexture)
  end
  LoadDownloadThumbnail(url_list, cache_file_path, mapload, check_md5, nil, userdata, callback)
end

function ReqMainPageData()
  if not CheckUin() then
    return
  end
  if mapservice.pullingMainSpecialMaps == false and mapservice.mainSpecialMapsPulled == false then
    ReqMainSpecialMapsList()
  end
  if mapservice.pullingMainPage == false and mapservice.mainPageDataPulled == false then
    mapservice.mainPictures = {}
    mapservice.mainRecommendMaps = {}
    mapservice.mainDailyMaps = {}
    mapservice.pullingMainPage = true
    ShowLoadLoopFrame(true, "file:mapservice -- func:ReqMainPageData")
    WWW_file_map_homepage()
  end
end

function RespMainPageData(ret)
  Log("RespMainPageData:")
  ShowLoadLoopFrame(false)
  mapservice.pullingMainPage = false
  mapservice.mainPageDataPulled = true
  if not ret then
    mapservice.mainPageDataPulled = false
    NotifyMiniWorksMainShow()
  elseif isEnableNewMiniWorksMain and isEnableNewMiniWorksMain() then
    if not ret then
      mapservice.mainPageDataPulled = false
    end
    NotifyMiniWorksMainShow()
  else
    if UseNewMiniWorksMain then
      GetInst("MiniWorksService"):RespMainPicInfo(ret)
    else
      if ret and ret.pic_list and ret.recomment then
      else
        Log("can not get main page data")
        return
      end
      mapservice.mainPictures = {}
      local srcpic = ret.pic_list or {}
      for i = 1, #srcpic do
        local picture_data = {
          url = srcpic[i].pic,
          staytime = srcpic[i].staytime or 10,
          jump_type = srcpic[i].tp or nil,
          jump_id = srcpic[i].id or nil
        }
        table.insert(mapservice.mainPictures, picture_data)
      end
      mapservice.mainRecommendTitle = ret.recomment.title or ""
      mapservice.mainRecommendRander = OwidRander(ret.recomment.map_list or {})
      mapservice.mainDaily = {}
      local srclist = ret.day_select or {}
      for i = 1, #srclist do
        local daily = {
          title = srclist[i].title,
          owids = srclist[i].map_list,
          maps = {}
        }
        table.insert(mapservice.mainDaily, daily)
      end
      mapservice.mainTopSet = {}
      mapservice.mainTopSet = ret.top_set
      MiniWorksFrameMain_OnPicturesPulled()
      ReqMainRecommendMaps()
      ReqMainDaily(1)
    end
    NotifyMiniWorksMainShow()
  end
end

function ReqMainRecommendMaps()
  Log("ReqMainRecommendMaps")
  mapservice.mainRecommendMaps = {}
  local owids = mapservice.mainRecommendRander:get_next(6)
  ReqMapInfo(owids, RespMainRecommendMaps)
end

function RespMainRecommendMaps(maps, userdata)
  Log("RespMainRecommendMaps")
  mapservice.mainRecommendMaps = maps
  MiniWorksFrameMain_OnRecommendsUpdated()
end

function ReqMainSpecialMapsList()
  Log("ReqMainSpecialMapsList")
  mapservice.mainLatestMaps = {}
  mapservice.mainHotMaps = {}
  mapservice.mainWeeklyMaps = {}
  mapservice.mainExpertMaps = {}
  mapservice.mainOptimalMaps = {}
  mapservice.mainFeaturedGameplayMaps = {}
  local url = mapservice.getserver() .. "miniw/map/?act=get_fp_recomment_list"
  url = UrlAddAuth(url)
  Log("  url = " .. url)
  mapservice.pullingMainSpecialMaps = true
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqMainSpecialMapsList")
  ns_http.func.rpc(url, RespMainSpecialMapsList, nil, nil, true)
end

function RespMainSpecialMapsList(ret)
  ShowLoadLoopFrame(false)
  mapservice.pullingMainSpecialMaps = false
  mapservice.mainSpecialMapsPulled = true
  if CheckHttpRpcRet(ret) == false then
    return
  end
  Log("RespMainSpecialMapsList")
  if ret.urls then
    SetMapServers(ret.urls)
  end
  local part1 = ret[1] or {}
  if part1 then
    local owids = {}
    for i = 1, #part1 do
      local owid = tonumber(part1[i].wid)
      if owid then
        table.insert(owids, owid)
      end
    end
    mapservice.mainFeaturedGameplayMaps = {}
    mapservice.mainFeaturedGameplayRander = OwidRander(owids)
    local title_ = part1.title or ""
    if part1["title_" .. get_game_lang()] then
      title_ = part1["title_" .. get_game_lang()]
    end
    mapservice.mainFeaturedGameplayTitle = title_
  end
  local part1 = {}
  if part1 then
    local owids = {}
    for i = 1, #part1 do
      local owid = tonumber(part1[i].wid)
      if owid then
        table.insert(owids, owid)
      end
    end
    mapservice.mainLatestMaps = {}
    mapservice.mainLatestMapRander = OwidRander(owids)
    local title_ = part1.title or ""
    if part1["title_" .. get_game_lang()] then
      title_ = part1["title_" .. get_game_lang()]
    end
    mapservice.mainLatestMapsTitle = title_
  end
  local part2 = ret[2] or {}
  if part2 then
    local owids = {}
    for i = 1, #part2 do
      local owid = tonumber(part2[i].wid)
      if owid then
        table.insert(owids, owid)
      end
    end
    mapservice.mainHotMaps = {}
    mapservice.mainHotMapRander = OwidRander(owids)
    local title_ = part2.title or ""
    if part2["title_" .. get_game_lang()] then
      title_ = part2["title_" .. get_game_lang()]
    end
    mapservice.mainHotMapsTitle = title_
  end
  local part3 = ret[3] or {}
  if part3 then
    local owids = {}
    for i = 1, #part3 do
      local owid = tonumber(part3[i].wid)
      if owid then
        table.insert(owids, owid)
      end
    end
    mapservice.mainWeeklyMaps = {}
    mapservice.mainWeeklyMapRander = OwidRander(owids)
    local title_ = part3.title or ""
    if part3["title_" .. get_game_lang()] then
      title_ = part3["title_" .. get_game_lang()]
    end
    mapservice.mainWeeklyMapsTitle = title_
  end
  local part4 = ret[4] or {}
  if part4 then
    local owids = {}
    for i = 1, #part4 do
      local owid = tonumber(part4[i].wid)
      if owid then
        table.insert(owids, owid)
      end
    end
    mapservice.mainExpertMaps = {}
    mapservice.mainExpertMapRander = OwidRander(owids)
    local title_ = part4.title or ""
    if part4["title_" .. get_game_lang()] then
      title_ = part4["title_" .. get_game_lang()]
    end
    mapservice.mainExpertMapsTitle = title_
  end
  local part5 = ret[5] or {}
  if part5 then
    local owids = {}
    for i = 1, #part5 do
      local owid = tonumber(part5[i].wid)
      if owid then
        table.insert(owids, owid)
      end
    end
    mapservice.mainOptimalMaps = {}
    mapservice.mainOptimalRander = OwidRander(owids)
    local title_ = part5.title or ""
    if part5["title_" .. get_game_lang()] then
      title_ = part5["title_" .. get_game_lang()]
    end
    mapservice.mainOptimalTitle = title_
  end
  ReqMainWeeklyMaps()
  ReqMainExpertMaps()
  ReqMainHotMaps()
  ReqMainFeaturedGameplayMaps()
  ReqMainOptimalConnoisseurMaps()
end

function ReqMainLatestMaps()
  Log("ReqMainLatestMaps")
  local owids = mapservice.mainLatestMapRander:get_next(6)
  ReqMapInfo(owids, RespMainLatestMaps)
end

function RespMainLatestMaps(maps, userdata)
  Log("RespMainLatestMaps")
  mapservice.mainLatestMaps = maps
  MiniWorksFrameMain_OnLatestMapsPulled()
end

function ReqMainHotMaps()
  Log("ReqMainHotMaps")
  local owids = mapservice.mainHotMapRander:get_next(6)
  ReqMapInfo(owids, RespMainHotMaps)
end

function RespMainFeaturedGameplayMaps(maps, userdata)
  Log("RespMainHotMaps")
  mapservice.mainFeaturedGameplayMaps = maps
  MiniWorksFrameMain_OnFeaturedGameplayMapsPulled()
end

function ReqMainFeaturedGameplayMaps()
  Log("ReqMainHotMaps")
  local owids = mapservice.mainFeaturedGameplayRander:get_next(6)
  ReqMapInfo(owids, RespMainFeaturedGameplayMaps)
end

function RespMainHotMaps(maps, userdata)
  Log("RespMainHotMaps")
  mapservice.mainHotMaps = maps
  MiniWorksFrameMain_OnHotMapsPulled()
end

function ReqMainWeeklyMaps()
  Log("ReqMainWeeklyMaps")
  local owids = {}
  local nRanderNum = 6
  local nTopSetNum = 0
  if mapservice.mainTopSet and 0 < #mapservice.mainTopSet then
    nTopSetNum = #mapservice.mainTopSet
    nRanderNum = nRanderNum - nTopSetNum
    if nRanderNum < 0 then
      nRanderNum = 0
    end
    owids = mapservice.mainTopSet
  end
  Log("nRanderNum = " .. nRanderNum)
  local randOwids = mapservice.mainWeeklyMapRander:get_next(nRanderNum)
  if 0 < nTopSetNum then
    Log("have top_set:")
    for i = 1, #randOwids do
      local bCanInsert = true
      for j = 1, nTopSetNum do
        if owids[j] == randOwids[i] then
          Log("repeat: owids[j] = " .. owids[j])
          bCanInsert = false
          break
        end
      end
      if bCanInsert then
        table.insert(owids, randOwids[i])
      end
    end
  else
    Log("dont have top_set:")
    owids = randOwids
  end
  Log("owids: ")
  ReqMapInfo(owids, RespMainWeeklyMaps)
end

function RespMainWeeklyMaps(maps, userdata)
  Log("RespMainWeeklyMaps")
  mapservice.mainWeeklyMaps = maps
  MiniWorksFrameMain_OnWeeklyMapsPulled()
end

function ReqMainExpertMaps()
  Log("ReqMainExpertMaps")
  local owids = mapservice.mainExpertMapRander:get_next(8)
  ReqMapInfo(owids, RespMainExpertMaps, nil, {"normal", "select"}, true)
end

function RespMainExpertMaps(maps)
  Log("RespMainExpertMaps")
  mapservice.mainExpertMaps = {}
  for i = 1, #maps do
    if maps[i] and maps[i].push_comments and maps[i].push_comments[1] then
      mapservice.mainExpertMaps[#mapservice.mainExpertMaps + 1] = maps[i]
    end
  end
  MiniWorksFrameMain_OnConnoisseurMapsPulled()
end

function ReqMainOptimalConnoisseurMaps()
  Log("ReqMainExpertMaps")
  local owids = mapservice.mainOptimalRander:get_next(8)
  ReqMapInfo(owids, RespMainOptimalConnoisseurMaps, nil, {"normal", "select"}, true)
end

function RespMainOptimalConnoisseurMaps(maps)
  Log("RespMainExpertMaps")
  mapservice.mainOptimalMaps = {}
  for i = 1, #maps do
    mapservice.mainOptimalMaps[#mapservice.mainOptimalMaps + 1] = maps[i]
  end
  MiniWorksFrameMain_OnOptimalConnoisseurMapsPulled()
end

function ReqMainDaily(day_index)
  Log("ReqMainDaily " .. day_index)
  local daily = mapservice.mainDaily[day_index]
  if daily == nil then
    return false
  end
  if daily.maps and #daily.maps > 0 then
    MiniWorksFrameMain_OnDailyPulled(day_index)
    return true
  end
  if not mapservice.pullingDailyMaps then
    mapservice.pullingDailyMaps = true
    ReqMapInfo(daily.owids, RespMainDaily, day_index)
  end
end

function RespMainDaily(maps, day_index)
  mapservice.pullingDailyMaps = false
  Log("RespMainDaily " .. day_index)
  local daily = mapservice.mainDaily[day_index]
  daily.maps = maps
  MiniWorksFrameMain_OnDailyPulled(day_index)
end

function ReqChosenMaps(label, order, isrefresh)
  if not CheckUin() then
    return
  end
  Log("ReqChosenMaps: label=" .. label .. ", order=" .. order)
  if not mapservice.pullingChosenMaps then
    local offset
    mapservice.pullingChosenMaps = true
    if isrefresh == true then
      mapservice.chosenMaps = {}
      offset = 0
    else
      offset = #mapservice.chosenMaps
    end
    local url = mapservice.getserver() .. "/miniw/map/?act=get_rank_select_list"
    if label ~= nil and label ~= 1 then
      url = url .. "&label=" .. tostring(label)
    end
    url = url .. "&order=" .. tostring(order)
    if order ~= 1 then
      url = url .. "&offset=" .. offset
    end
    url = UrlAddAuth(url)
    if label == 1 then
      url = url .. get_map_prefs_string()
    end
    Log("ReqChosenMaps url = " .. url)
    local user_data = isrefresh
    CancelAllDownloadingThumbnails()
    ShowLoadLoopFrame(true, "file:mapservice -- func:ReqChosenMaps")
    ns_http.func.rpc(url, RespChosenMaps, user_data, nil, true)
  end
end

function RespChosenMaps(ret, user_data)
  ShowLoadLoopFrame(false)
  mapservice.pullingChosenMaps = false
  if CheckHttpRpcRet(ret) == false then
    return
  end
  Log("RespChosenMaps")
  if ret.urls then
    SetMapServers(ret.urls)
  end
  for i = 1, #ret do
    local src = ret[i]
    local map = CreateMapInfoFromHttpResp(src, push_comments, src.push_up3)
    UpdateMapInfoFromHttpRespComment(map, src.comment)
    PrintMapInfo(map)
    table.insert(mapservice.chosenMaps, map)
  end
  local isrefresh = user_data
  MiniWorksFrameChosen_OnChosenMapsPulled(#ret, isrefresh)
  if getglobal("MiniWorksTemplate"):IsShown() then
    GetInst("UIManager"):GetCtrl("MiniWorksTemplate"):ReqsMapList()
  end
end

function ReqReviewMaps(label, order, isrefresh)
  if not CheckUin() then
    return
  end
  Log("ReqReviewMaps: label=" .. label .. ", order=" .. order)
  if not mapservice.pullingReviewMaps then
    local offset
    mapservice.pullingReviewMaps = true
    if isrefresh == true then
      mapservice.reviewMaps = {}
      offset = 0
    else
      offset = #mapservice.reviewMaps
    end
    local url = mapservice.getserver() .. "/miniw/map/?act=get_rank_post_list"
    if label ~= nil and label ~= 1 then
      url = url .. "&label=" .. tostring(label)
    end
    local server_orders = {
      1,
      3,
      4
    }
    local serverorder = server_orders[order]
    url = url .. "&order=" .. tostring(serverorder)
    if serverorder ~= 1 then
      url = url .. "&offset=" .. offset
    end
    url = UrlAddAuth(url)
    Log("  url = " .. url)
    local user_data = isrefresh
    ShowLoadLoopFrame(true, "file:mapservice -- func:ReqReviewMaps")
    ns_http.func.rpc(url, RespReviewMaps, user_data, nil, true)
  end
end

function RespReviewMaps(ret, user_data)
  ShowLoadLoopFrame(false)
  mapservice.pullingReviewMaps = false
  if CheckHttpRpcRet(ret) == false then
    return
  end
  Log("RespReviewMaps")
  if ret.urls then
    SetMapServers(ret.urls)
  end
  for i = 1, #ret do
    local src = ret[i]
    local map = CreateMapInfoFromHttpResp(src, push_comments, src.push_up3)
    UpdateMapInfoFromHttpRespComment(map, src.comment)
    PrintMapInfo(map)
    table.insert(mapservice.reviewMaps, map)
  end
  local isrefresh = user_data
  MiniWorksFrameReview_OnReviewMapsPulled(#ret, isrefresh)
end

function GetReviewMapIndexByOwid(owid)
  for i = 1, #mapservice.reviewMaps do
    local map = mapservice.reviewMaps[i]
    if map.owid == owid then
      return i
    end
  end
  return -1
end

function GetReviewMapByOwid(owid)
  for i = 1, #mapservice.reviewMaps do
    local map = mapservice.reviewMaps[i]
    if map.owid == owid then
      return map
    end
  end
  return nil
end

function ReqPlayerMapsRand(label)
  if not CheckUin() then
    return
  end
  Log("ReqPlayerMapsRand: label=" .. label)
  if not mapservice.pullingPlayerMaps then
    mapservice.pullingPlayerMaps = true
    mapservice.playerMapsOffset = 0
    mapservice.playerMaps = {}
    local url = mapservice.getserver() .. "/miniw/map/?act=get_rank_normal_list"
    if label ~= nil and label ~= 1 then
      url = url .. "&label=" .. tostring(label)
    end
    url = url .. "&order=5"
    url = UrlAddAuth(url)
    if label == 1 then
      url = url .. get_map_prefs_string()
    end
    Log("  url = " .. url)
    CancelAllDownloadingThumbnails()
    ShowLoadLoopFrame(true, "file:mapservice -- func:ReqPlayerMapsRand")
    ns_http.func.rpc(url, RespPlayerMaps, nil, nil, true)
  end
end

function RespPlayerMaps(ret)
  ShowLoadLoopFrame(false)
  mapservice.pullingPlayerMaps = false
  if CheckHttpRpcRet(ret) == false then
    return
  end
  Log("RespPlayerMaps")
  if ret.urls then
    SetMapServers(ret.urls)
  end
  for i = 1, #ret do
    local src = ret[i]
    local map = CreateMapInfoFromHttpResp(src, push_comments, src.push_up3)
    UpdateMapInfoFromHttpRespComment(map, src.comment)
    table.insert(mapservice.playerMaps, map)
  end
  MiniWorksFramePlayer_OnMapsPulled()
end

function FetchActivityInfo()
  if ns_advert and ns_advert.server_config and ns_advert.server_config.map_special2 and #ns_advert.server_config.map_special2 > 0 then
    local data = ns_advert.server_config.map_special2[1]
    mapservice.curActivityType = data.type or 0
    mapservice.curActivityId = data.id
    mapservice.curActivityName = data.name
    mapservice.allActivity = ns_advert.server_config.map_special2
  else
    mapservice.curActivityType = 0
    mapservice.curActivityId = nil
    mapservice.curActivityName = ""
  end
  Log("FetchActivityInfo: id=" .. tostring(mapservice.curActivityId) .. " name='" .. tostring(mapservice.curActivityName) .. " type=" .. mapservice.curActivityType)
end

function ReqActivityMaps()
  Log("ReqActivityMaps")
  if mapservice.curActivityId and mapservice.curActivityType == 1 then
  else
    return
  end
  if not mapservice.pullingActivityMaps then
    mapservice.pullingActivityMaps = true
    local url = mapservice.getserver() .. "/miniw/map/?act=get_rank_normal_list"
    if label ~= nil and label ~= 1 then
      url = url .. "&label=" .. tostring(label)
    end
    url = url .. "&order=5&special=" .. mapservice.curActivityId
    url = UrlAddAuth(url)
    Log("  url = " .. url)
    CancelAllDownloadingThumbnails()
    ShowLoadLoopFrame(true, "file:mapservice -- func:ReqActivityMaps")
    ns_http.func.rpc(url, RespActivityMaps, nil, nil, true)
  else
    Log("LLTODO:false, false, false")
  end
end

function RespActivityMaps(ret)
  ShowLoadLoopFrame(false)
  mapservice.pullingActivityMaps = false
  if CheckHttpRpcRet(ret) == false then
    return
  end
  Log("RespActivityMaps")
  local tempmaps = {}
  for i = 1, #ret do
    local src = ret[i]
    local map = CreateMapInfoFromHttpResp(src, push_comments, src.push_up3)
    UpdateMapInfoFromHttpRespComment(map, src.comment)
    PrintMapInfo(map)
    table.insert(tempmaps, map)
  end
  local MaxNum = 8
  if MaxNum < #tempmaps then
    local index = math.random(1, #tempmaps - MaxNum + 1)
    mapservice.activityMaps = {}
    for i = index, index + MaxNum - 1 do
      table.insert(mapservice.activityMaps, tempmaps[i])
    end
  elseif 0 < #tempmaps then
    mapservice.activityMaps = {}
    mapservice.activityMaps = tempmaps
  end
  MiniWorksFramePlayer_OnActivityMapsPulled()
end

function CollectMapsDoFilter(label)
  mapservice.collectMapsCurLabel = label
  mapservice.collectMaps = {}
  for i = 1, #mapservice.collectMapsAll do
    local map = mapservice.collectMapsAll[i]
    if (map.label == mapservice.collectMapsCurLabel or mapservice.collectMapsCurLabel == 1) and BreakLawMapControl:VerifyMapID(map.owid) ~= 2 then
      table.insert(mapservice.collectMaps, map)
    end
  end
  if IsUIFrameShown("CreatorFestival") and GetInst("UIManager"):GetCtrl("CreatorFestivalLottery") then
    GetInst("UIManager"):GetCtrl("CreatorFestivalLottery"):OnRefreshCollectBtn()
  end
  MiniWorksFrameCollect_OnMapsPulled()
end

function ReqCollectMaps(notuse_cache)
  Log("ReqCollectMaps")
  if not CheckUin() then
    return
  end
  local uin = AccountManager:getUin()
  if not mapservice.pullingCollectMaps then
    mapservice.pullingCollectMaps = true
    mapservice.collectMapPullingIndex = 1
    mapservice.collectMapAllOwids = {}
    mapservice.collectMapsAll = {}
    mapservice.collectMaps = {}
    if g_HttpMergeData.getCollectList and g_HttpMergeData.getCollectList[uin] and g_HttpMergeData.getCollectList[uin].data and not notuse_cache and hasReqCollectMap then
      if type(g_HttpMergeData.getCollectList[uin].data) == "string" then
        g_HttpMergeData.getCollectList[uin].data = safe_string2table(g_HttpMergeData.getCollectList[uin].data)
      end
      RespCollectMaps(g_HttpMergeData.getCollectList[uin].data, true)
    else
      hasReqCollectMap = true
      local url = mapservice.getserver() .. "/miniw/map/?act=getCollectList"
      url = UrlAddAuth(url)
      Log("  url = " .. url)
      ShowLoadLoopFrame(true, "file:mapservice -- func:ReqCollectMaps")
      ns_http.func.rpc(url, RespCollectMaps, nil, nil, true)
    end
  end
end

function NotifyServerWhenEnterMap(fromowid, map_label, info_)
  Log("call NotifyServerWhenEnterMap")
  local now_ = getServerNow()
  if ns_data.play_select_map_history then
    if ns_data.play_select_map_history.fromowid ~= fromowid or now_ - ns_data.play_select_map_history.last_time >= 30 then
    else
      Log("report same fromowid in 30 sec.")
      return
    end
  else
    ns_data.play_select_map_history = {}
  end
  ns_data.play_select_map_history.fromowid = fromowid
  ns_data.play_select_map_history.last_time = now_
  local ret_, fromowid_ = check_wid2(fromowid)
  if ret_ then
    if ns_version and ns_version.proxy_url then
      local url = ns_version.proxy_url .. "/miniw/recommend/?act=play_select_map"
      url = url .. "&fn=" .. fromowid
      if map_label then
        url = url .. "&label=" .. map_label
      end
      if info_.where then
        url = url .. "&where=" .. info_.where
      end
      url = UrlAddAuth(url)
      ns_http.func.rpc_string(url)
    end
    add_map_prefs(map_label, 2)
  end
end

function RespCollectMaps(ret, usecache)
  ShowLoadLoopFrame(false)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  Log("RespCollectMaps #ret=" .. #ret)
  if not usecache then
    if not g_HttpMergeData.getCollectList then
      g_HttpMergeData.getCollectList = {}
    end
    local uin = AccountManager:getUin()
    if not g_HttpMergeData.getCollectList[uin] then
      g_HttpMergeData.getCollectList[uin] = {}
    end
    g_HttpMergeData.getCollectList[uin].data = ret
    g_HttpMergeData.getCollectList[uin].time = os.time()
  end
  if ret.urls then
    SetMapServers(ret.urls)
  end
  if ret.net_flow then
    mapservice.net_flow = ret.net_flow
    UpdateMiniWorksStateFrame()
  end
  for i = 1, #ret do
    local src = ret[i]
    local owid = string.gsub(src.fn, "w", "")
    owid = tonumber(owid)
    table.insert(mapservice.collectMapAllOwids, owid)
  end
  mapservice.collectMapPullingIndex = 1
  ReqCollectMapDetail()
end

function ReqCollectMapDetail()
  if not mapservice.pullingCollectMaps then
    return
  end
  local first = mapservice.collectMapPullingIndex
  local last = first + 10
  if last > #mapservice.collectMapAllOwids then
    last = #mapservice.collectMapAllOwids
  end
  mapservice.collectMapPullingIndex = last + 1
  if mapservice.collectMapPullingIndex > #mapservice.collectMapAllOwids then
    mapservice.collectMapPullingIndex = #mapservice.collectMapAllOwids
  end
  Log("ReqCollectMapDetail [" .. first .. "," .. last .. "]")
  if first >= last then
    if first == last and last == 1 then
      local owids = {}
      table.insert(owids, mapservice.collectMapAllOwids[first])
      ReqMapInfo(owids, RespOneCollectMapDetail, nil, {"normal", "select"})
    else
      EndCollectMaps()
    end
    return
  end
  local owids = {}
  for i = first, last do
    table.insert(owids, mapservice.collectMapAllOwids[i])
  end
  ReqMapInfo(owids, RespCollectMapDetail, nil, {"normal", "select"})
end

function DealCollectMapDetail(maps)
  ShowLoadLoopFrame(false)
  if not mapservice.pullingCollectMaps then
    return
  end
  Log("RespCollectMapDetail")
  for i, v in ipairs(maps) do
    table.insert(mapservice.collectMapsAll, v)
  end
  CollectMapsDoFilter(mapservice.collectMapsCurLabel)
end

function RespCollectMapDetail(maps)
  DealCollectMapDetail(maps)
  ReqCollectMapDetail()
end

function RespOneCollectMapDetail(maps)
  DealCollectMapDetail(maps)
  EndCollectMaps()
end

function EndCollectMaps()
  Log("EndCollectMaps")
  ShowLoadLoopFrame(false)
  mapservice.pullingCollectMaps = false
  CollectMapsDoFilter(mapservice.collectMapsCurLabel)
end

function FindLikeCount(mapOwid)
  local logaa = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  if like_list then
    for index, value in ipairs(like_list) do
      logaa("FindLikeCount1")
      if value.owid == mapOwid then
        logaa("FindLikeCount3")
        return value.like_count, value.dislike_count
      end
      logaa("FindLikeCount2")
    end
  end
end

function UpdateLikeListCount(owid, like, dislike)
  if not like_list then
    like_list = {}
  end
  for i, v in pairs(like_list) do
    if v.owid == owid then
      v.like_count = like or 0
      v.dislike_count = dislike or 0
      return
    end
  end
  table.insert(like_list, {
    owid = owid,
    like_count = like or 0,
    dislike_count = dislike or 0
  })
end

function FindCollectCount(mapOwid)
  if collect_list then
    for index, value in ipairs(collect_list) do
      if value.owid == mapOwid then
        return value.collect_count
      end
    end
  end
end

function UpdateCollectListCount(owid, collectc)
  if not collect_list then
    collect_list = {}
  end
  for index, value in pairs(collect_list) do
    if value.owid == owid then
      value.collect_count = collectc or 0
      return
    end
  end
  table.insert(collect_list, {
    owid = owid,
    collect_count = collectc or 0
  })
end

function FindShareCount(mapOwid)
  if share_list then
    for index, value in ipairs(share_list) do
      if value.owid == mapOwid then
        return value.share_count
      end
    end
  end
end

function UpdateShareListCount(owid, share)
  if not share_list then
    share_list = {}
  end
  for i, v in pairs(share_list) do
    if v.owid == owid then
      v.share_count = share or 0
      return
    end
  end
  table.insert(share_list, {
    owid = owid,
    share_count = share or 0
  })
end

function ReqAddCollectMap(map, options)
  options = options or {}
  local callback = options.map_callback
  local bNoLoading = options.bNoLoading or false
  if not CheckUin() then
    if callback then
      callback(-1)
    end
    return
  end
  if IsMapCollected(map.owid) then
    if callback then
      callback(1)
    end
    return
  end
  Log("ReqAddCollectMap: " .. map.owid)
  if mapservice.addingCollectMap == nil then
    mapservice.addingCollectMap = map
    local url = mapservice.getserver() .. "/miniw/map/?act=addCollect&fn=w" .. tostring(map.owid)
    url = UrlAddAuth(url)
    Log("  url = " .. url)
    if not bNoLoading then
      ShowLoadLoopFrame(true, "file:mapservice -- func:ReqAddCollectMap")
    end
    ns_http.func.rpc_string(url, RespAddCollectMap, options, nil, true)
    addCollectMapOwid = map.owid
    MapHandleReport("Collection", 0, map.owid)
  end
end

function RespAddCollectMap(ret, options)
  options = options or {}
  local callback = options.map_callback
  local bNoLoading = options.bNoLoading or false
  if not bNoLoading then
    ShowLoadLoopFrame(false)
  end
  if ret then
    if mapservice.addingCollectMap ~= nil then
      if string.find(ret, "ok") then
        local ret_str = string.split(ret, ",")
        local count = tonumber(ret_str[2])
        if string.find(ret, "ok") then
          local ret_str = string.split(ret, ",")
          local count = tonumber(ret_str[2])
          if collect_list and addCollectMapOwid and addCollectMapOwid ~= 0 then
            local isFind = false
            for i, v in pairs(collect_list) do
              if v.owid == addCollectMapOwid then
                v.collect_count = count
                isFind = true
                break
              end
            end
            if not isFind then
              table.insert(collect_list, {owid = addCollectMapOwid, collect_count = count})
            end
          else
            collect_list = {}
            table.insert(collect_list, {owid = addCollectMapOwid, collect_count = count})
          end
          addCollectMapOwid = 0
        end
        if callback then
          callback(1)
        end
        if not bNoLoading then
          ShowGameTips(GetS(3890), 3)
        end
        UpdateArchiveInfoCollectBtnState(true, count)
        NewBattlePassEventOnTrigger("collectmap")
      elseif string.find(ret, "map_added") then
        if callback then
          callback(1)
        end
        if not bNoLoading then
          ShowGameTips(GetS(3892), 3)
        end
      else
        if callback then
          callback(0)
        end
        if not bNoLoading then
          ShowGameTips(GetS(3893), 3)
        end
      end
      ReqCollectMaps(true)
      mapservice.addingCollectMap = nil
    end
  else
    if callback then
      callback(0)
    end
    if not bNoLoading then
      ShowGameTips(GetS(282), 3)
    end
    if mapservice.addingCollectMap ~= nil then
      mapservice.addingCollectMap = nil
    end
  end
end

function ReqRemoveCollectMap(map, options)
  options = options or {}
  local callback = options.map_callback
  local bNoLoading = options.bNoLoading or false
  if not CheckUin() then
    if callback then
      callback(-1)
    end
    return
  end
  if not IsMapCollected(map.owid) then
    if callback then
      callback(1)
    end
    return
  end
  Log("ReqRemoveCollectMap: " .. map.owid)
  if mapservice.removingCollectMap == nil then
    mapservice.removingCollectMap = map
    local url = mapservice.getserver() .. "/miniw/map/?act=delCollect&fn=w" .. tostring(map.owid)
    url = UrlAddAuth(url)
    Log("  url = " .. url)
    if not bNoLoading then
      ShowLoadLoopFrame(true, "file:mapservice -- func:ReqRemoveCollectMap")
    end
    ns_http.func.rpc_string(url, RespRemoveCollectMap, options, nil, true)
    addCollectMapOwid = map.owid
    MapHandleReport("CancelCollection", 0, map.owid)
  end
end

function RespRemoveCollectMap(ret, options)
  options = options or {}
  local callback = options.map_callback
  local bNoLoading = options.bNoLoading or false
  if not bNoLoading then
    ShowLoadLoopFrame(false)
  end
  if ret then
    if mapservice.removingCollectMap ~= nil then
      if string.find(ret, "ok") then
        local ret_str = string.split(ret, ",")
        local count = tonumber(ret_str[2])
        if collect_list and addCollectMapOwid and addCollectMapOwid ~= 0 then
          local isFind = false
          for i, v in pairs(collect_list) do
            if v.owid == addCollectMapOwid then
              v.collect_count = count
              isFind = true
              break
            end
          end
          if not isFind then
            table.insert(collect_list, {owid = addCollectMapOwid, collect_count = count})
          end
        else
          collect_list = {}
          table.insert(collect_list, {owid = addCollectMapOwid, collect_count = count})
        end
        addCollectMapOwid = 0
        if callback then
          callback(1)
        end
        if not bNoLoading then
          ShowGameTips(GetS(3891), 3)
        end
        UpdateArchiveInfoCollectBtnState(false, count)
      else
        if callback then
          callback(0)
        end
        if not bNoLoading then
          ShowGameTips(GetS(3893), 3)
        end
      end
      ReqCollectMaps(true)
      mapservice.removingCollectMap = nil
    end
  else
    if callback then
      callback(0)
    end
    if not bNoLoading then
      ShowGameTips(GetS(282), 3)
    end
    if mapservice.removingCollectMap ~= nil then
      mapservice.removingCollectMap = nil
    end
  end
end

function ReqMapLikeState(map)
  local logaa = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  if not CheckUin() then
    return
  end
  ReqMapLikeStateByOwid(map.owid)
end

function ReqMapLikeStateByOwid(owid)
  if not owid then
    MiniLog("ReqMapLikeStateByOwid(owid) owid is nil")
    return
  end
  if not CheckUin() then
    return
  end
  local url = mapservice.getserver() .. "/miniw/map/?act=map_ld_state" .. "&wid=" .. owid
  url = UrlAddAuth(url)
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqAddmap_likeMap")
  local userdata = {mapOwid = owid}
  if mapservice.mapLikeState_cache[owid] then
    ResMapLikeState(mapservice.mapLikeState_cache[owid], userdata)
  else
    ns_http.func.rpc(url, ResMapLikeState, userdata, nil, true)
  end
  MapHandleReport("map_like", 0, owid)
end

function ResMapLikeState(ret, userdata)
  ShowLoadLoopFrame(false)
  if ret then
    if ret.ret == 0 then
      if ret.state == 0 then
        InitArchiveInfoLikeBtnIconState(false, false)
      elseif ret.state == 1 then
        InitArchiveInfoLikeBtnIconState(true, false)
      elseif ret.state == 2 then
        InitArchiveInfoLikeBtnIconState(false, true)
      end
      local mapOwid = userdata and userdata.mapOwid and userdata.mapOwid or 0
      standReportEvent("48", "MINI_MAP_DETAIL_1", "Dislike", "view", {cid = mapOwid})
      standReportEvent("48", "MINI_MAP_DETAIL_1", "Like", "view", {cid = mapOwid})
    else
      InitArchiveInfoLikeBtnIconState()
      print("[xqluo].ResMapLikeState...faild")
    end
  else
    InitArchiveInfoLikeBtnIconState()
    ShowGameTips(GetS(25262))
  end
end

function ReqAddLikeMap(map)
  if not CheckUin() then
    return
  end
  if not map.owid then
    return
  end
  Log("ReqAddCollectMap: " .. map.owid)
  local url = mapservice.getserver() .. "/miniw/map/?act=map_like" .. "&wid=" .. map.owid
  url = UrlAddAuth(url)
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqAddmap_likeMap")
  local userdata = {
    mapOwid = map.owid
  }
  ns_http.func.rpc(url, RespAddLikeMap, userdata, nil, true)
  addLikeMapOwid = map.owid
  MapHandleReport("map_like", 0, map.owid)
end

function RespAddLikeMap(ret, userdata)
  ShowLoadLoopFrame(false)
  if ret then
    if ret.ret == 0 then
      if like_list and addLikeMapOwid and addLikeMapOwid ~= 0 then
        local isFind = false
        for i, v in pairs(like_list) do
          if v.owid == addLikeMapOwid then
            v.like_count = ret.like
            v.dislike_count = ret.dislike
            isFind = true
            break
          end
        end
        if not isFind then
          table.insert(like_list, {
            owid = addLikeMapOwid,
            like_count = ret.like,
            dislike_count = ret.dislike
          })
        end
      else
        like_list = {}
        table.insert(like_list, {
          owid = addLikeMapOwid,
          like_count = ret.like,
          dislike_count = ret.dislike
        })
      end
      local mapOwid = userdata and userdata.mapOwid and userdata.mapOwid or addLikeMapOwid
      UpadateLocalMapLikeStateCache(mapOwid, 1)
      addLikeMapOwid = 0
      ArchiveInfoAddLikeMap(ret.like, ret.dislike)
    elseif ret.ret == 2 then
      print("[xqluo].RespAddLikeMap...Not operated")
    elseif ret.ret == 4 then
      print("[xqluo].RespAddLikeMap...Repeat operation")
    elseif ret.ret == 3 then
      print("[xqluo].RespAddLikeMap...storage error")
    elseif ret.ret == 1 then
      print("[xqluo].RespAddLikeMap...parm error")
    else
      print("[xqluo].RespAddLikeMap...other error")
    end
  else
    ShowGameTips(GetS(25262))
  end
end

function UpadateLocalMapLikeStateCache(owid, state)
  if mapservice.mapLikeState_cache[owid] then
    mapservice.mapLikeState_cache[owid].state = state
  end
end

function ReqCancelLikeMap(map)
  if not CheckUin() then
    return
  end
  if not map.owid then
    return
  end
  Log("ReqCancelLikeMap: " .. map.owid)
  local url = mapservice.getserver() .. "/miniw/map/?act=map_like" .. "&wid=" .. map.owid .. "&cancel=1"
  url = UrlAddAuth(url)
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqAddmap_likeMap")
  local userdata = {
    mapOwid = map.owid
  }
  ns_http.func.rpc(url, ResCancelLikeMap, userdata, nil, true)
  cancelLikeMapOwid = map.owid
  MapHandleReport("map_like", 0, map.owid)
end

function ResCancelLikeMap(ret, userdata)
  ShowLoadLoopFrame(false)
  if ret then
    if ret.ret == 0 then
      if like_list and cancelLikeMapOwid and cancelLikeMapOwid ~= 0 then
        local isFind = false
        for i, v in pairs(like_list) do
          if v.owid == cancelLikeMapOwid then
            v.like_count = ret.like
            v.dislike_count = ret.dislike
            isFind = true
            break
          end
        end
        if not isFind then
          table.insert(like_list, {
            owid = cancelLikeMapOwid,
            like_count = ret.like,
            dislike_count = ret.dislike
          })
        end
      else
        like_list = {}
        table.insert(like_list, {
          owid = cancelLikeMapOwid,
          like_count = ret.like,
          dislike_count = ret.dislike
        })
      end
      local mapOwid = userdata and userdata.mapOwid and userdata.mapOwid or cancelLikeMapOwid
      UpadateLocalMapLikeStateCache(mapOwid, 0)
      cancelLikeMapOwid = 0
      ArchiveInfoCancelLikeMap(ret.like, ret.dislike)
    elseif ret.ret == 2 then
      print("[xqluo].ResCancelLikeMap...Not operated")
    elseif ret.ret == 4 then
      print("[xqluo].ResCancelLikeMap...Repeat operation")
    elseif ret.ret == 3 then
      print("[xqluo].ResCancelLikeMap...storage error")
    elseif ret.ret == 1 then
      print("[xqluo].ResCancelLikeMap...parm error")
    else
      print("[xqluo].ResCancelLikeMap...other error")
    end
  else
    ShowGameTips(GetS(25262))
  end
end

function ReqAddDislikeMap(map)
  if not CheckUin() then
    return
  end
  if not map.owid then
    return
  end
  local url = mapservice.getserver() .. "/miniw/map/?act=map_dislike" .. "&wid=" .. map.owid
  url = UrlAddAuth(url)
  Log("  url = " .. url)
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqRemoveCollectMap")
  local userdata = {
    mapOwid = map.owid
  }
  ns_http.func.rpc(url, ResAddDislikeMap, userdata, nil, true)
  addDislikeMapOwid = map.owid
  MapHandleReport("CancelCollection", 0, map.owid)
end

function ResAddDislikeMap(ret, userdata)
  ShowLoadLoopFrame(false)
  if ret then
    if ret.ret == 0 then
      if like_list and addDislikeMapOwid and addDislikeMapOwid ~= 0 then
        local isFind = false
        for i, v in pairs(like_list) do
          if v.owid == addDislikeMapOwid then
            v.like_count = ret.like
            v.dislike_count = ret.dislike
            isFind = true
            break
          end
        end
        if not isFind then
          table.insert(like_list, {
            owid = addDislikeMapOwid,
            like_count = ret.like,
            dislike_count = ret.dislike
          })
        end
      else
        like_list = {}
        table.insert(like_list, {
          owid = addDislikeMapOwid,
          like_count = ret.like,
          dislike_count = ret.dislike
        })
      end
      local mapOwid = userdata and userdata.mapOwid and userdata.mapOwid or addDislikeMapOwid
      UpadateLocalMapLikeStateCache(mapOwid, 2)
      addDislikeMapOwid = 0
      ArchiveInfoAddDislikeMap(ret.like, ret.dislike)
    elseif ret.ret == 2 then
      print("[xqluo].ResAddDislikeMap...Not operated")
    elseif ret.ret == 4 then
      print("[xqluo].ResAddDislikeMap...Repeat operation")
    elseif ret.ret == 3 then
      print("[xqluo].ResAddDislikeMap...storage error")
    elseif ret.ret == 1 then
      print("[xqluo].ResAddDislikeMap...parm error")
    else
      print("[xqluo].ResAddDislikeMap...other error")
    end
  else
    ShowGameTips(GetS(25262))
  end
end

function ReqCancelDislikeMap(map)
  if not CheckUin() then
    return
  end
  if not map or not map.owid then
    return
  end
  local url = mapservice.getserver() .. "/miniw/map/?act=map_dislike" .. "&wid=" .. map.owid .. "&cancel=1"
  url = UrlAddAuth(url)
  Log("  url = " .. url)
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqRemoveCollectMap")
  local userdata = {
    mapOwid = map.owid
  }
  ns_http.func.rpc(url, ResCancelDislikeMap, userdata, nil, true)
  MapHandleReport("CancelCollection", 0, map.owid)
  map_report_cid = map.owid
end

function ResCancelDislikeMap(ret, userdata)
  ShowLoadLoopFrame(false)
  if ret then
    if ret.ret == 0 then
      local mapOwid = userdata and userdata.mapOwid and userdata.mapOwid or map_report_cid
      UpadateLocalMapLikeStateCache(mapOwid, 0)
      ArchiveInfoCancelDislikeMap(ret.like, ret.dislike)
      map_report_cid = 0
    elseif ret.ret == 2 then
      print("[xqluo].ResCancelDislikeMap...Not operated")
    elseif ret.ret == 4 then
      print("[xqluo].ResCancelDislikeMap...Repeat operation")
    elseif ret.ret == 3 then
      print("[xqluo].ResCancelDislikeMap...storage error")
    elseif ret.ret == 1 then
      print("[xqluo].ResCancelDislikeMap...parm error")
    else
      print("[xqluo].ResCancelDislikeMap...other error")
    end
  else
    ShowGameTips(GetS(25262))
  end
end

function ReqShareCountMap(map)
  if not CheckUin() then
    return
  end
  if not map.owid then
    return
  end
  local url = mapservice.getserver() .. "/miniw/map/?act=share_count" .. "&wid=" .. map.owid
  url = UrlAddAuth(url)
  Log("  url = " .. url)
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqShareCountMap")
  ns_http.func.rpc(url, ResShareCountMap, {
    mapid = map.owid
  }, nil, true)
  MapHandleReport("ReqShareCountMap", 0, map.owid)
end

function ResShareCountMap(ret, userdata)
  ShowLoadLoopFrame(false)
  if ret then
    userdata = userdata or {}
    if ret.ret == 0 and userdata.mapid and userdata.mapid ~= 0 then
      if share_list then
        local isFind = false
        for i, v in pairs(share_list) do
          if v.owid == userdata.mapid then
            v.share_count = ret.share
            isFind = true
            break
          end
        end
        if not isFind then
          table.insert(share_list, {
            owid = userdata.mapid,
            share_count = ret.share
          })
        end
      else
        share_list = {}
        table.insert(share_list, {
          owid = userdata.mapid,
          share_count = ret.share
        })
      end
      ArchiveInfoUpdataShareCountMap(ret.share, userdata.mapid)
    elseif ret.ret == 2 then
      print("[xqluo].ResShareCountMap...Not operated")
    elseif ret.ret == 1 then
      print("[xqluo].ResShareCountMap...parm error")
    else
      print("[xqluo].ResShareCountMap...other error")
    end
  else
    ShowGameTips(GetS(25262))
  end
end

function ReqClearAllCollectMaps()
  if not CheckUin() then
    return
  end
  Log("ReqClearAllCollectMaps: ")
  if not mapservice.ClearingAllCollectMaps then
    mapservice.ClearingAllCollectMaps = true
    local url = mapservice.getserver() .. "/miniw/map/?act=delCollect&fn=all"
    url = UrlAddAuth(url)
    Log("ReqClearAllCollectMaps url = " .. url)
    ShowLoadLoopFrame(true, "file:mapservice -- func:ReqClearAllCollectMaps")
    ns_http.func.rpc_string(url, RespClearAllCollectMaps, nil, nil, true)
  end
end

function RespClearAllCollectMaps(ret)
  Log("RespClearAllCollectMaps: '" .. ret .. "'")
  ShowLoadLoopFrame(false)
  if mapservice.ClearingAllCollectMaps then
    if string.find(ret, "ok") then
      ShowGameTips(GetS(3891), 3)
      UpdateArchiveInfoCollectBtnState(false)
    else
      ShowGameTips(GetS(3893), 3)
    end
    ReqCollectMaps(mapservice.collectMapsCurLabel, true)
    mapservice.ClearingAllCollectMaps = false
  end
end

function GetCollectMapIndexByOwid(owid)
  for i = 1, #mapservice.collectMaps do
    local map = mapservice.collectMaps[i]
    if map.owid == owid then
      return i
    end
  end
  return -1
end

function GetCollectMapByOwid(owid)
  for i = 1, #mapservice.collectMaps do
    local map = mapservice.collectMaps[i]
    if map.owid == owid then
      return map
    end
  end
  return nil
end

function IsMapCollected(owid)
  for i = 1, #mapservice.collectMapsAll do
    local m = mapservice.collectMapsAll[i]
    if m.owid == owid then
      return true
    end
  end
  return false
end

function ReqSearchCollectMaps(target_uin, notuse_cache)
  if not CheckUin() then
    return
  end
  Log("ReqSearchCollectMaps")
  if not mapservice.pullingSearchCollectMaps[target_uin] then
    mapservice.pullingSearchCollectMaps[target_uin] = true
    mapservice.searchCollectMaps = {}
    mapservice.searchCollectMapAllOwids = {}
    if g_HttpMergeData.getCollectList and g_HttpMergeData.getCollectList[target_uin] and g_HttpMergeData.getCollectList[target_uin].data and not notuse_cache then
      if type(g_HttpMergeData.getCollectList[target_uin].data) == "string" then
        g_HttpMergeData.getCollectList[target_uin].data = safe_string2table(g_HttpMergeData.getCollectList[target_uin].data)
      end
      RespSearchCollectMaps(g_HttpMergeData.getCollectList[target_uin].data, target_uin, true)
    else
      local url = mapservice.getserver() .. "/miniw/map/?act=getCollectList&op_uin=" .. target_uin
      url = UrlAddAuth(url)
      Log("  url = " .. url)
      ShowLoadLoopFrame(true, "file:mapservice -- func:ReqSearchCollectMaps")
      ns_http.func.rpc(url, RespSearchCollectMaps, target_uin, nil, true)
    end
  end
end

function RespSearchCollectMaps(ret, uin, usecache)
  ShowLoadLoopFrame(false)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  if not usecache then
    if not g_HttpMergeData.getCollectList then
      g_HttpMergeData.getCollectList = {}
    end
    if not g_HttpMergeData.getCollectList[uin] then
      g_HttpMergeData.getCollectList[uin] = {}
    end
    g_HttpMergeData.getCollectList[uin].data = ret
    g_HttpMergeData.getCollectList[uin].time = os.time()
  end
  Log("RespSearchCollectMaps #ret=" .. #ret)
  if ret.urls then
    SetMapServers(ret.urls)
  end
  if ret.net_flow then
    mapservice.net_flow = ret.net_flow
  end
  for i = 1, #ret do
    local src = ret[i]
    local owid = string.gsub(src.fn, "w", "")
    owid = tonumber(owid)
    if BreakLawMapControl:VerifyMapID(owid) ~= 2 then
      table.insert(mapservice.searchCollectMapAllOwids, owid)
    end
  end
  mapservice.searchCollectMapPullingIndex = 1
  mapservice.pullingSearchCollectMaps = false
  if next(mapservice.searchCollectMapAllOwids) == nil then
    SearchCollectResult()
  else
    ReqSearchCollectMapDetail()
  end
end

function ReqSearchCollectMapDetail()
  local first = mapservice.searchCollectMapPullingIndex
  local last = first + 19
  if last > #mapservice.searchCollectMapAllOwids then
    last = #mapservice.searchCollectMapAllOwids
  end
  mapservice.searchCollectMapPullingIndex = mapservice.searchCollectMapPullingIndex + 20
  Log("ReqSearchCollectMapDetail [" .. first .. "," .. last .. "]")
  if first > last then
    return "no_more"
  end
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqSearchCollectMapDetail")
  local owids = {}
  for i = first, last do
    table.insert(owids, mapservice.searchCollectMapAllOwids[i])
  end
  ReqMapInfo(owids, RespSearchCollectMapDetail, nil, {"normal", "select"})
end

function RespSearchCollectMapDetail(maps)
  ShowLoadLoopFrame(false)
  Log("RespSearchCollectMapDetail")
  for i, v in ipairs(maps) do
    table.insert(mapservice.searchCollectMaps, v)
  end
  SearchCollectResult()
end

function SearchCollectResult()
  if getglobal("CenterCollectArchiveBox"):IsShown() then
    UpdateCenterCollectArchive()
  end
end

function ReqExpertMapInfo(owids, callback, userdata, version, target_uin)
  Log("ReqExpertMapInfo")
  local data = {
    owids = owids,
    callback = callback,
    userdata = userdata,
    maps = {},
    version = version or {"select"}
  }
  local owids_str = ""
  for i = 1, #owids do
    local owid = owids[i]
    if 0 < #owids_str then
      owids_str = owids_str .. "-"
    end
    owids_str = owids_str .. owid
  end
  if 0 < #owids_str then
    local url = mapservice.getserver() .. "/miniw/map/?act=get_map_list_info_expert&fn_list=" .. owids_str
    if target_uin then
      url = url .. "&op_uin=" .. target_uin
    end
    if ns_SRR and ns_SRR.cloud_mode == 1 then
      url = url .. "&cloud=1"
    end
    url = UrlAddAuth(url)
    if GetClientInfo():isPureServer() == false then
      ShowLoadLoopFrame(true, "file:mapservice -- func:ReqExpertMapInfo")
    end
    ns_http.func.rpc(url, RespExpertMapInfo, data, nil, true)
  else
    data.maps = ReorderMapsByOwids(data.owids, data.maps)
    data.callback(data.maps, userdata, nil, nil, true)
  end
end

function RespExpertMapInfo(ret, data)
  if GetClientInfo():isPureServer() == false then
    ShowLoadLoopFrame(false)
  end
  Log("RespExpertMapInfo")
  if CheckHttpRpcRet(ret) == true then
    for owid, src in pairs(ret) do
      local servermap
      for i, v in ipairs(data.version) do
        if v == "select" then
          servermap = src.select
        elseif v == "normal" then
          servermap = src.normal
        end
        if servermap then
          break
        end
      end
      local push_comments = src.push_comments
      if servermap then
        servermap.template = src.template
        print("kekeke servermap", servermap, src.comment)
        local map = CreateMapInfoFromHttpResp(servermap, push_comments, src.push_up3, owid)
        map.owid = owid
        UpdateMapInfoFromHttpRespComment(map, src.comment)
        UpdateMapInfoRespCollectc(map, src)
        if src.select then
          map.display_rank = src.select.rank
        end
        table.insert(data.maps, map)
      end
    end
  end
  data.maps = ReorderMapsByOwids(data.owids, data.maps)
  data.callback(data.maps, data.userdata)
end

function ReqSearchExpertMaps(target_uin, cur_label)
  if not CheckUin() then
    return
  end
  Log("ReqSearchExpertMaps")
  if not mapservice.pullingSearchExpertMaps then
    mapservice.pullingSearchExpertMaps = true
    mapservice.searchExpertMaps = {}
    mapservice.searchExpertAllMaps = {}
    mapservice.searchExpertAllOwInfo = {}
    local url = mapservice.getserver() .. "/miniw/map/?act=getExpertList&op_uin=" .. target_uin
    url = UrlAddAuth(url)
    Log("  url = " .. url)
    ShowLoadLoopFrame(true, "file:mapservice -- func:ReqSearchExpertMaps")
    ns_http.func.rpc(url, RespSearchExpertMaps, {uin = target_uin, label = cur_label}, nil, true)
  end
end

function RespSearchExpertMaps(ret, user_data)
  ShowLoadLoopFrame(false)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  Log("RespSearchExpertMaps #ret=" .. #ret)
  if ret.urls then
    SetMapServers(ret.urls)
  end
  if ret.net_flow then
    mapservice.net_flow = ret.net_flow
  end
  for i = 1, #ret do
    local src = ret[i]
    local owid = string.gsub(src.fn, "w", "")
    owid = tonumber(owid)
    local label = src.label and tonumber(src.label) or 1
    table.insert(mapservice.searchExpertAllOwInfo, {owid = owid, label = label})
  end
  print("kekeke searchExpertAllOwInfo", mapservice.searchExpertAllOwInfo)
  mapservice.searchExpertMapPullingIndex = 1
  mapservice.pullingSearchExpertMaps = false
  if next(mapservice.searchExpertAllOwInfo) == nil then
    SearchExpertResult()
  else
    SetCurExpertLabelOwids(user_data.label)
    ReqSearchExpertMapDetail(user_data.uin)
  end
end

function SetCurExpertLabelOwids(label)
  mapservice.curExpertLabelOwids = {}
  print("kekeke SetCurExpertLabelOwids searchExpertAllOwInfo", mapservice.searchExpertAllOwInfo)
  for i = 1, #mapservice.searchExpertAllOwInfo do
    if tonumber(mapservice.searchExpertAllOwInfo[i].label) == label or label == 1 then
      table.insert(mapservice.curExpertLabelOwids, mapservice.searchExpertAllOwInfo[i].owid)
    end
  end
  print("kekeke SetCurExpertLabelOwids", label, mapservice.curExpertLabelOwids)
end

function ExistExpertMap(owid)
  for i = 1, #mapservice.searchExpertAllMaps do
    if mapservice.searchExpertAllMaps[i].owid == owid then
      table.insert(mapservice.searchExpertMaps, mapservice.searchExpertAllMaps[i])
      return true
    end
  end
  return false
end

function ReqSearchExpertMapDetail(target_uin)
  local first = mapservice.searchExpertMapPullingIndex
  local last = first + 5
  if last > #mapservice.curExpertLabelOwids then
    last = #mapservice.curExpertLabelOwids
  end
  mapservice.searchExpertMapPullingIndex = mapservice.searchExpertMapPullingIndex + 6
  Log("ReqSearchExpertMapDetail [" .. first .. "," .. last .. "]")
  if first > last then
    return "no_more"
  end
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqSearchExpertMapDetail")
  local owids = {}
  for i = first, last do
    if not ExistExpertMap(mapservice.curExpertLabelOwids[i]) then
      table.insert(owids, mapservice.curExpertLabelOwids[i])
    end
  end
  if next(owids) == nil then
    SearchExpertResult()
  else
    ReqExpertMapInfo(owids, RespSearchExpertMapDetail, nil, {"normal", "select"}, target_uin)
  end
end

function RespSearchExpertMapDetail(maps)
  ShowLoadLoopFrame(false)
  Log("RespSearchCollectMapDetail")
  for i, v in ipairs(maps) do
    print("kekeke RespSearchExpertMapDetail:", i, v.push_comments)
    table.insert(mapservice.searchExpertMaps, v)
    table.insert(mapservice.searchExpertAllMaps, v)
  end
  SearchExpertResult()
end

function SearchExpertResult()
  ShowLoadLoopFrame(false)
  if getglobal("CenterConnoisseurArchiveBox"):IsShown() then
    UpdateCenterConnoisseurArchive()
  end
end

function ReqExpertTaskMaps()
  if not CheckUin() then
    return
  end
  Log("ReqExpertTaskMaps")
  if not mapservice.pullingExpertTaskMaps then
    mapservice.pullingExpertTaskMaps = true
    mapservice.expertTaskMaps = {}
    mapservice.expertTaskMapsAllOwids = {}
    local url = mapservice.getserver() .. "/miniw/map/?act=getExpertTaskDay"
    url = UrlAddAuth(url)
    Log("  url = " .. url)
    ShowLoadLoopFrame(true, "file:mapservice -- func:ReqExpertTaskMaps")
    ns_http.func.rpc(url, RespExpertTaskMaps, nil, nil, true)
  end
end

function RespExpertTaskMaps(ret)
  ShowLoadLoopFrame(false)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  Log("RespExpertTaskMaps #ret=" .. #ret)
  if ret.urls then
    SetMapServers(ret.urls)
  end
  if ret.net_flow then
    mapservice.net_flow = ret.net_flow
  end
  for i = 1, #ret do
    local src = ret[i]
    local owid = tonumber(src.fn)
    local star = tonumber(src.star)
    if star == 0 then
      table.insert(mapservice.expertTaskMapsAllOwids, owid)
    end
  end
  setkv("expert_task_owids", mapservice.expertTaskMapsAllOwids, "expert_task")
  mapservice.pullingExpertTaskMaps = false
  if next(mapservice.expertTaskMapsAllOwids) == nil then
    ExpertTaskResult()
  else
    ReqExpertTaskMapDetail()
  end
end

function ReqExpertTaskMapDetail()
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqExpertTaskMapDetail")
  if not mapservice.pullingExpertTaskMaps then
    mapservice.pullingExpertTaskMaps = true
    if next(mapservice.expertTaskMapsAllOwids) == nil then
      ExpertTaskResult()
    else
      ReqMapInfo(mapservice.expertTaskMapsAllOwids, RespExpertTaskMapDetail, nil, {"normal", "select"})
    end
  end
end

function RespExpertTaskMapDetail(maps)
  ShowLoadLoopFrame(false)
  Log("RespExpertTaskMapDetail")
  mapservice.pullingExpertTaskMaps = false
  for i, v in ipairs(maps) do
    table.insert(mapservice.expertTaskMaps, v)
  end
  ExpertTaskResult()
end

function ExpertTaskResult()
  if getglobal("EvaluationInviteBox"):IsShown() then
    UpdateEvaluationInviteArchive()
  end
end

function RemoveExpertTaskMapsById(owid)
  Log("RemoveExpertTaskMapsById:" .. owid)
  for i = 1, #mapservice.expertTaskMapsAllOwids do
    if mapservice.expertTaskMapsAllOwids[i] == owid then
      table.remove(mapservice.expertTaskMapsAllOwids, i)
      break
    end
  end
  setkv("expert_task_owids", mapservice.expertTaskMapsAllOwids, "expert_task")
  for i = 1, #mapservice.expertTaskMaps do
    local map = mapservice.expertTaskMaps[i]
    if map.owid == owid then
      table.remove(mapservice.expertTaskMaps, i)
      break
    end
  end
  UpdateEvaluationInviteArchive()
end

function ReqExpertMaps(label, order, isrefresh)
  if not CheckUin() then
    return
  end
  Log("ReqExpertMaps: label=" .. label .. ", order=" .. order)
  if not mapservice.pullingExpertMaps then
    local offset
    mapservice.pullingExpertMaps = true
    if isrefresh == true then
      mapservice.expertMaps = {}
      offset = 0
    else
      offset = #mapservice.expertMaps
    end
    local url = mapservice.getserver() .. "/miniw/map/?act=get_rank_expert_list"
    if label ~= nil and label ~= 1 then
      url = url .. "&label=" .. tostring(label)
    end
    url = url .. "&order=" .. tostring(order)
    if order ~= 1 then
      url = url .. "&offset=" .. offset
    end
    url = UrlAddAuth(url)
    if label == 1 then
      url = url .. get_map_prefs_string()
    end
    Log("ReqExpertMaps url = " .. url)
    local user_data = isrefresh
    CancelAllDownloadingThumbnails()
    ShowLoadLoopFrame(true, "file:mapservice -- func:ReqExpertMaps")
    ns_http.func.rpc(url, RespExpertMaps, user_data, nil, true)
    report_room_load_start_map()
  end
end

function RespExpertMaps(ret, user_data)
  ShowLoadLoopFrame(false)
  mapservice.pullingExpertMaps = false
  if CheckHttpRpcRet(ret) == false then
    return
  end
  Log("RespExpertMaps")
  if ret.urls then
    SetMapServers(ret.urls)
  end
  for i = 1, #ret do
    local src = ret[i]
    local map = CreateMapInfoFromHttpResp(src, src.push_comments, src.push_up3)
    UpdateMapInfoFromHttpRespComment(map, src.comment)
    table.insert(mapservice.expertMaps, map)
  end
  local isrefresh = user_data
  MiniWorksFrameExpert_OnExpertMapsPulled(#ret, isrefresh)
end

function GetPlayerMapIndexByOwid(owid)
  for i = 1, #mapservice.playerMaps do
    local map = mapservice.playerMaps[i]
    if map.owid == owid then
      return i
    end
  end
  return -1
end

function GetPlayerMapByOwid(owid)
  for i = 1, #mapservice.playerMaps do
    local map = mapservice.playerMaps[i]
    if map.owid == owid then
      return map
    end
  end
  return nil
end

function updataWorkSearchRecordMapList(input, searchType, categoryType)
  categoryType = categoryType or 1
  local flag = true
  local findIdx = 0
  for i, v in ipairs(mapservice.searchRecordMap) do
    if v[1] == input and v[2] == searchType and v[3] == categoryType then
      flag = false
      findIdx = i
    end
  end
  if not flag then
    table.remove(mapservice.searchRecordMap, findIdx)
  end
  local num = #mapservice.searchRecordMap
  if 10 <= num then
    table.remove(mapservice.searchRecordMap, 10)
  end
  table.insert(mapservice.searchRecordMap, 1, {
    input,
    searchType,
    categoryType
  })
  setkv("works_search", mapservice.searchRecordMap)
end

function ReqSearchMapsByType(target_input, isRecord)
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqSearchMapsByType")
  local escapeInput = gFunc_urlEscape(target_input)
  if mapservice.searchType == 2 then
    local url = mapservice.getserver() .. "/miniw/map/?act=search_by_key&type=player&key=" .. escapeInput
    url = UrlAddAuth(url)
    Log("Work Search Player " .. url)
    ns_http.func.rpc(url, RespSearchMapsByPlayer, nil, nil, true)
    if not isRecord then
      updataWorkSearchRecordMapList(target_input, 2)
    end
  else
    local mapType = mapservice.searchMapId
    if mapType == 1 then
      mapType = 0
    end
    local url = mapservice.getserver() .. "/miniw/map/?act=search_by_key&type=map&key=" .. escapeInput .. "&label=" .. mapType
    if mapType == 0 then
      url = mapservice.getserver() .. "/miniw/map/?act=search_by_key&type=map&key=" .. escapeInput
    end
    if mapservice.isTick then
      url = url .. "&temptype=1"
    end
    url = UrlAddAuth(url)
    Log("Work Search Map " .. url)
    ns_http.func.rpc(url, RespSearchMapsByMap, nil, nil, true)
    if not isRecord then
      updataWorkSearchRecordMapList(target_input, 1)
    end
  end
  if 2 >= string.len(target_input) then
    if getglobal("MiniWorksFrameSearch"):IsShown() then
      getglobal("MiniWorksFrameSearchArchiveBoxNullTitle"):SetText(GetS(21826))
      getglobal("MiniWorksFrameSearchArchiveBoxNullTitleS"):SetText("")
    end
  elseif getglobal("MiniWorksFrameSearch"):IsShown() then
    getglobal("MiniWorksFrameSearchArchiveBoxNullTitle"):SetText(GetS(21824))
    getglobal("MiniWorksFrameSearchArchiveBoxNullTitleS"):SetText(mapservice.searchType == 2 and GetS(21855) or GetS(21854))
  end
  if getglobal("MiniWorksFrameSearch"):IsShown() then
    GetInst("UIManager"):GetCtrl("MiniWorksFrameSearch"):ClearAllWorkSearchUI()
  else
    clearAllWorkSearchUI()
  end
  return true
end

function ReqSearchMapsByUin(target_uin, selcet, notuse_cache)
  if not CheckUin() then
    return
  end
  local uu_ = tonumber(target_uin) or 0
  if uu_ < 1000 or uu_ >= ns_const.__INT32__ then
    ShowGameTips(GetS(6351), 3)
    Miniworks_UselessReport(2, uu_, 3)
    return
  end
  target_uin = getLongUin(target_uin)
  Log("ReqSearchMapsByUin " .. target_uin)
  mapservice.searchingUin = target_uin
  mapservice.searchedMaps = {}
  mapservice.searchResultsPulledHttp = false
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqSearchMapsByUin")
  if selcet then
    local url = mapservice.getserver() .. "/miniw/map/?act=search_user_select_maps&op_uin=" .. target_uin
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, RespSearchMapsByUin, {_select = selcet, _uin = uin}, nil, true)
  elseif g_HttpMergeData.search_user_maps and g_HttpMergeData.search_user_maps[uin] and g_HttpMergeData.search_user_maps[uin].data and not notuse_cache then
    if type(g_HttpMergeData.search_user_maps[uin].data) == "string" then
      g_HttpMergeData.search_user_maps[uin].data = safe_string2table(g_HttpMergeData.search_user_maps[uin].data)
    end
    RespSearchMapsByUin(g_HttpMergeData.search_user_maps[uin].data, {_select = selcet, _uin = uin}, true)
  else
    local url = mapservice.getserver() .. "/miniw/map/?act=search_user_maps&op_uin=" .. target_uin
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, RespSearchMapsByUin, {_select = selcet, _uin = uin}, nil, true)
  end
  return true
end

function RespSearchMapsByPlayer(ret)
  mapservice.searchResultsPulledHttp = true
  ShowLoadLoopFrame(false)
  local players = ""
  if ret and ret.ret == 0 and ret.data.msg and next(ret.data.msg) then
    print("RespSearchMapsByPlayer1")
    for i = 1, #ret.data.msg do
      if i == 1 then
        players = JSON:decode(ret.data.msg[i].id)
      else
        players = players .. "-" .. JSON:decode(ret.data.msg[i].id)
      end
    end
    local url = mapservice.getserver() .. "/miniw/profile/?act=getProfileBatch2&op_uin_list=" .. players
    url = UrlAddAuth(url)
    ShowLoadLoopFrame(true, "file:mapservice -- func:RespSearchMapsByPlayer")
    print("RespSearchMapsByPlayer10,", url)
    ns_http.func.rpc(url, RespSearchMapsByPlayerInfo, nil, nil, true)
    getglobal("SearchArchiveBoxNull"):Hide()
    getglobal("SearchArchiveBoxNullTitle"):Hide()
  else
    print("RespSearchMapsByPlayer2")
    for i = 1, 60 do
      getglobal("SearchAuthor" .. i):Hide()
      getglobal("SearchArchive" .. i):Hide()
    end
    getglobal("SearchArchiveBoxNull"):Show()
    getglobal("SearchArchiveBoxNullTitle"):Show()
  end
end

function RespSearchMapsByPlayerInfo(ret)
  ShowLoadLoopFrame(false)
  print("RespSearchMapsByPlayerInfo,", ret)
end

function CheckChineseReturnTab(s)
  local ret = {}
  local f = "[%z\001-\127\194-\244][\128-\191]*"
  for v in s:gfind(f) do
    table.insert(ret, {
      c = v,
      isChinese = #v ~= 1
    })
  end
  return ret
end

function JoinHighlightString(ret, input)
  local str = CheckChineseReturnTab(ret)
  local text = ""
  for i = 1, #str do
    local s = nocase(input)
    local a, b = string.find(s, str[i].c, 1, true)
    if a and b then
      text = text .. "#cFF6D25" .. str[i].c .. "#n"
    else
      text = text .. str[i].c
    end
  end
  return text
end

function nocase(s)
  s = string.gsub(s, "%a", function(c)
    return string.format("[%s%s]", string.lower(c), string.upper(c))
  end)
  return s
end

function RespSearchMapsByMap(ret)
  print("ReqSearchMapsByType, RespSearchMapsByMap:", ret)
  mapservice.searchResultsPulledHttp = true
  ShowLoadLoopFrame(false)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  if ret and ret.ret == 0 and ret.data.msg and next(ret.data.msg) then
    local owids = {}
    for i = 1, #ret.data.msg do
      table.insert(owids, JSON:decode(ret.data.msg[i].id))
    end
    ShowLoadLoopFrame(true, "file:mapservice -- func:RespSearchMapsByMap")
    ReqMapInfo(owids, RespSearchMapsByMapInfo)
    if getglobal("MiniWorksFrameSearch"):IsShown() and GetInst("UIManager"):GetCtrl("MiniWorksFrameSearch"):IsMapSearchType() then
      getglobal("MiniWorksFrameSearchArchiveBoxNull"):Hide()
      getglobal("MiniWorksFrameSearchArchiveBoxNullTitle"):Hide()
      getglobal("MiniWorksFrameSearchArchiveBoxNullTitleS"):Hide()
    else
      getglobal("SearchArchiveBoxNull"):Hide()
      getglobal("SearchArchiveBoxNullTitle"):Hide()
    end
  elseif getglobal("MiniWorksFrameSearch"):IsShown() and GetInst("UIManager"):GetCtrl("MiniWorksFrameSearch"):IsMapSearchType() then
    for i = 1, #mapservice.searchLastList do
      getglobal("MiniWorksFrameSearchArchiveBoxAuthor" .. i):Hide()
    end
    for i = 1, #mapservice.searchedMaps do
      local archiveui = getglobal("MiniWorksFrameSearchListArchive" .. i)
      if archiveui then
        archiveui:Hide()
      end
    end
    getglobal("MiniWorksFrameSearchList"):Hide()
    getglobal("MiniWorksFrameSearchArchiveBoxNull"):Show()
    getglobal("MiniWorksFrameSearchArchiveBoxNullTitle"):Show()
    getglobal("MiniWorksFrameSearchArchiveBoxNullTitleS"):Show()
    GetInst("UIManager"):GetCtrl("MiniWorksFrameSearch"):StandReportMapResult(0, true)
  else
    for i = 1, 60 do
      getglobal("SearchArchive" .. i):Hide()
      getglobal("SearchAuthor" .. i):Hide()
    end
    getglobal("SearchArchiveBoxNull"):Show()
    getglobal("SearchArchiveBoxNullTitle"):Show()
  end
end

function RespSearchMapsByMapInfo(aMaps, userdata)
  mapservice.searchedMaps = {}
  ShowLoadLoopFrame(false)
  for k, map in pairs(aMaps) do
    table.insert(mapservice.searchedMaps, map)
  end
  for i = 1, 60 do
    getglobal("SearchAuthor" .. i):Hide()
  end
  if getglobal("MiniWorksFrameSearch"):IsShown() then
    GetInst("UIManager"):GetCtrl("MiniWorksFrameSearch"):UpdateSearchMaps()
  else
    UpdateSearchArchive()
  end
  if #mapservice.searchedMaps == 0 and getglobal("MiniWorksFrameSearch"):IsShown() and GetInst("UIManager"):GetCtrl("MiniWorksFrameSearch"):IsMapSearchType() then
    getglobal("MiniWorksFrameSearchList"):Hide()
    getglobal("MiniWorksFrameSearchArchiveBoxNull"):Show()
    getglobal("MiniWorksFrameSearchArchiveBoxNullTitle"):Show()
    getglobal("MiniWorksFrameSearchArchiveBoxNullTitleS"):Show()
  end
end

function RespSearchMapsByUin(ret, data, usecache)
  mapservice.searchResultsPulledHttp = true
  ShowLoadLoopFrame(false)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  Log("RespSearchMapsByUin")
  if not data._select and not usecache then
    if not g_HttpMergeData.search_user_maps then
      g_HttpMergeData.search_user_maps = {}
    end
    if not g_HttpMergeData.search_user_maps[data._uin] then
      g_HttpMergeData.search_user_maps[data._uin] = {}
    end
    g_HttpMergeData.search_user_maps[data._uin].data = ret
    g_HttpMergeData.search_user_maps[data._uin].time = os.time()
  end
  if ret and ret.urls then
    SetMapServers(ret.urls)
  end
  if mapservice.searchedMaps then
    mapservice.searchedMaps = {}
  end
  if ret and ret.map_info_list then
    for owid, src in pairs(ret.map_info_list) do
      if BreakLawMapControl:VerifyMapID(owid) ~= 2 then
        local map = CreateMapInfoFromHttpResp(src, src.push_comments, src.push_up3, owid)
        map.owid = owid
        UpdateMapInfoFromHttpRespComment(map, src.comment)
        PrintMapInfo(map)
        table.insert(mapservice.searchedMaps, map)
      end
    end
  end
  Log("RespSearchMapsByUin: map_sum = " .. #mapservice.searchedMaps)
  if getglobal("PlayerCenterFrame"):IsShown() then
    PlayerCenterReqSelfInfo_OnResults()
  elseif getglobal("PlayerExhibitionCenter"):IsShown() then
  elseif IsRoomFrameShown() then
    RespRoomSearchMapsByUin()
  end
end

function GetSearchedMapByOwid(owid)
  for i = 1, #mapservice.searchedMaps do
    local map = mapservice.searchedMaps[i]
    if map.owid == owid then
      return map
    end
  end
  return nil
end

function GetSearchedMapIndexByOwid(owid)
  for i = 1, #mapservice.searchedMaps do
    local map = mapservice.searchedMaps[i]
    if map.owid == owid then
      return i
    end
  end
  return -1
end

function ReqTopicList()
  if not CheckUin() then
    return
  end
  Log("ReqTopicList")
  report_room_load_start_theme()
  if not mapservice.topicsPulled then
    mapservice.topics = {}
    ShowLoadLoopFrame(true, "file:mapservice -- func:ReqTopicList")
    WWW_file_map_topic()
  else
    MiniWorksFrameThemeList_OnThemeListPulled()
  end
end

function RespTopicList(ret)
  ShowLoadLoopFrame(false)
  if CheckHttpRpcRet(ret) == false then
    return
  end
  Log("RespTopicList")
  if ret and ret.urls then
    SetMapServers(ret.urls)
  end
  mapservice.topicsPulled = true
  for i = 1, #ret do
    local src = ret[i]
    local topic = CreateTopicInfoFromHttpResp(src)
    if topic then
      table.insert(mapservice.topics, topic)
    end
  end
  MiniWorksFrameThemeList_OnThemeListPulled()
end

function ReqTopicMaps(topic)
  Log("ReqTopicMaps")
  ReqMapInfo(topic.map_owids, RespTopicMaps, topic)
end

function RespTopicMaps(maps, topic)
  ShowLoadLoopFrame(false)
  Log("RespTopicMaps")
  topic.maps = maps
  MiniWorksFrameThemeList_OnThemeMapsPulled()
end

function RespCollectQQModMapsTable(owid_str)
  Log("RespCollectQQModMapsTable")
  local owids = safe_string2table(owid_str)
  ReqMapInfo(owids, RespQQModMaps)
end

function RespQQModMaps(maps)
  Log("RespQQModMaps #maps=" .. #maps)
  for i, map in ipairs(maps) do
    Log("checking map:")
    PrintMapInfo(map)
    if DownloadMap(map, {isqqmap = true}) == false then
      return
    end
  end
end

function SetMapChosen(map, ischosen)
  if CSOWorld:isGmCommandsEnabled() then
    Log("SetMapChosen: owid=" .. map.owid .. "  ischosen=" .. tostring(ischosen))
    if map.from_tdr then
      ShowGameTips("Error! old map", 5)
      return
    end
    if ischosen then
      ShowGameTips("Set Map Chosen", 5)
    else
      ShowGameTips("Cancel Map Chosen", 5)
    end
    CSOWorld:reqSetMapChosen(map.owid, ischosen)
  end
end

function SetMapBlack(map, isblack)
  if CSOWorld:isGmCommandsEnabled() then
    Log("SetMapBlack: owid=" .. map.owid .. "  isblack=" .. tostring(isblack))
    if map.from_tdr then
      ShowGameTips("Error! old map", 5)
      return
    end
    if isblack then
      ShowGameTips("Set Map Black", 5)
    else
      ShowGameTips("Cancel Map Black", 5)
    end
    CSOWorld:reqSetMapBlack(map.owid, isblack)
  end
end

function ReqSyncWorldListFromServer(uin, owids, ingoreSameLastUin, notuse_cache)
  MiniLog("ReqSyncWorldListFromServer uin = " .. uin)
  if not LoginService:IsLoginStatus() then
    MiniLog("\229\189\147\229\137\141\229\185\182\228\184\141\230\152\175\231\153\187\229\189\149\231\138\182\230\128\129 uin = " .. uin, gDebugTraceback())
    return
  end
  reset_login_sign()
  local uu_ = tonumber(uin) or 0
  if uu_ < 1000 or uu_ >= ns_const.__INT32__ then
    return false
  end
  if g_HttpMergeData.search_user_maps and g_HttpMergeData.search_user_maps[uin] and g_HttpMergeData.search_user_maps[uin].data and not notuse_cache then
    if type(g_HttpMergeData.search_user_maps[uin].data) == "string" then
      g_HttpMergeData.search_user_maps[uin].data = safe_string2table(g_HttpMergeData.search_user_maps[uin].data)
    end
    RespSyncWorldListFromServer(g_HttpMergeData.search_user_maps[uin].data, {uin = uin, breqbywid = breqbywid}, true)
  else
    local url = mapservice.getserver() .. "/miniw/map/?act=search_user_maps&op_uin=" .. uin
    local breqbywid = false
    if type(owids) == "table" and 0 < #owids then
      breqbywid = true
      if #owids == 1 then
        url = url .. "&fn=" .. owids[1]
      else
        url = url .. "&fn_list="
        for i = 1, #owids do
          if i == #owids then
            url = url .. owids[i]
          else
            url = url .. owids[i] .. ","
          end
        end
      end
    else
      if ingoreSameLastUin and mapservice.lastSyncMyselfUin == uin then
        return
      end
      mapservice.lastSyncMyselfUin = uin
    end
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, RespSyncWorldListFromServer, {uin = uin, breqbywid = breqbywid}, nil, true)
  end
  return true
end

function RespSyncWorldListFromServer(ret, data, usecache)
  if CheckHttpRpcRet(ret, true) == false then
    CSOWorld:onSyncMyWorldFromServerFinish()
    return
  end
  Log("RespSyncWorldListFromServer")
  if not usecache then
    if not g_HttpMergeData.search_user_maps then
      g_HttpMergeData.search_user_maps = {}
    end
    if not g_HttpMergeData.search_user_maps[data.uin] then
      g_HttpMergeData.search_user_maps[data.uin] = {}
    end
    g_HttpMergeData.search_user_maps[data.uin].data = ret
    g_HttpMergeData.search_user_maps[data.uin].time = os.time()
  end
  if data.uin == AccountManager:getUin() and not data.breqbywid then
    SetBoughtArchiveNum(ret.unlock_cells)
    CSOWorld:resetOpenStatusOfShareWorlds()
  end
  if ret.urls then
    SetMapServers(ret.urls)
  end
  if ret.map_info_list then
    MyMapInfo = ret.map_info_list
    for owid, src in pairs(ret.map_info_list) do
      local map = CreateMapInfoFromHttpResp(src, src.push_comments, src.push_up3, owid)
      map.owid = owid
      if data.uin == AccountManager:getUin() and map.temptype == 3 then
        map.temptype = 0
      end
      UpdateMapInfoFromHttpRespComment(map, src.comment)
      if type(src.open_svr) ~= "number" then
        map.opensvr = 0
      else
        map.opensvr = src.open_svr
      end
      PrintMapInfo(map)
      CSOWorld:onSyncMyWorldFromServer(map)
      mapservice.selfMapInfoList[map.owid] = map
      pcall(function()
        if map.opensvr == 10 and mapservice.mapInfoCache[map.owid] then
          mapservice.mapInfoCache[map.owid].tags = map.tags or {}
        end
      end)
    end
  end
  CSOWorld:onSyncMyWorldFromServerFinish()
end

function ReqOtherUserWorldStatus(owids, callback)
  if type(owids) ~= "table" and #owids == 0 then
    return
  end
  local checkAllCsWids = {}
  local url = mapservice.getserver() .. "/miniw/map/?act=get_map_flags&fn_list="
  for i = 1, #owids do
    table.insert(checkAllCsWids, owids[i].fromowid)
    if i == #owids then
      url = url .. owids[i].fromowid
    else
      url = url .. owids[i].fromowid .. "-"
    end
  end
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, RespOtherUserWorldStatus, {owids = owids, callback = callback}, nil, true)
  pcall(function()
    CheckSupportAllCloud_AddWaitOwids(checkAllCsWids)
  end)
end

function RespOtherUserWorldStatus(ret, data)
  if not (CheckHttpRpcRet(ret, true) and data) or type(data.owids) ~= "table" then
    return
  end
  local bNeedUpdate, owids = false, data.owids
  if ret.ret == 0 and type(ret.data) == "table" then
    local opensvr, share_version, share13_version, my_version = 0, 0, 0, 0
    for i = 1, #owids do
      local info = ret.data[owids[i].fromowid]
      if info and info.open then
        my_version = owids[i].ver
        if info.open_svr == nil then
          opensvr = -1
        else
          opensvr = tonumber(info.open_svr)
        end
        if info.share_version == nil then
          share_version = 0
        else
          share_version = tonumber(info.share_version) or 0
        end
        if info.share_version_13 == nil then
          share13_version = 0
        else
          share13_version = tonumber(info.share_version_13)
        end
        if my_version <= share_version then
        else
          if my_version <= share13_version then
            if 0 < share_version then
              opensvr = 13
            end
            share_version = share13_version
          else
          end
        end
        if opensvr == 4 or info.black_stat == 2 then
          UpdateMapAppealListItem(owids[i].fromowid, info)
        end
        if CSOWorld:onSyncOtherUserWorldInfoFromServer(owids[i].owid, tonumber(info.open), opensvr, share_version) then
          bNeedUpdate = true
        end
      end
    end
    if data.callback then
      data.callback()
    end
  end
  if bNeedUpdate then
    CSOWorld:onSyncMyWorldFromServerFinish()
  end
end

function UpdateMapAppealListItem(owid, map_info)
  mapservice.mapInfoList[owid] = map_info
  if map_info.black_stat == 2 then
    local blMapInfo = BreakLawMapControl:GetBLMapInfo()
    if blMapInfo then
      blMapInfo.wids = blMapInfo.wids or {}
      blMapInfo.wids[owid] = 2
    end
  elseif map_info.open_svr == 4 then
    mapservice.mapAppealList[owid] = {
      appeal = map_info.appeal or {}
    }
  end
end

function ReqMapAppealQuery(uin, owid, callback)
  local url = mapservice.getserver() .. "/miniw/map/?act=appeal&type=map&query=1&fn=" .. owid
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, RespMapAppealQuery, callback, nil, true)
end

function RespMapAppealQuery(ret, callback)
  local result
  if ret and ret.ret then
    if ret.ret == 1 then
      if ret.data and ret.data.stat then
        result = ret.data.stat
      end
    elseif ret.ret == 0 then
      print(ret.msg)
    elseif ret.ret == 2 then
      local blMapInfo = BreakLawMapControl:GetBLMapInfo()
      if blMapInfo then
        blMapInfo.wids = blMapInfo.wids or {}
        blMapInfo.wids[owid] = 2
      end
      result = 2
    end
  end
  if callback and type(callback) == "function" then
    callback(result)
  end
end

function ReqMapAppeal(owid, strReason, strName, strIdentity, strPhone)
  local url = mapservice.getserver() .. "/miniw/map/?act=appeal&type=map&fn=" .. owid
  if strReason ~= "" then
    url = url .. "&desc=" .. gFunc_urlEscape(strReason)
  end
  if strName ~= "" then
    url = url .. "&name=" .. gFunc_urlEscape(strName)
  end
  if strIdentity ~= "" then
    url = url .. "&id_num=" .. gFunc_urlEscape(strIdentity)
  end
  if strPhone ~= "" then
    url = url .. "&mobile=" .. gFunc_urlEscape(strPhone)
  end
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, RespMapAppeal, owid, nil, true)
end

function RespMapAppeal(ret, owid)
  if ret and ret.ret then
    if ret.ret == 0 then
      mapservice.mapAppealList[owid] = {
        appeal = {stat = 0}
      }
      local strTips = GetS(1010050)
      if IsOverseasVer() or isAbroadEvn() then
        strTips = GetS(10633)
      end
      ShowGameTips(strTips, 3)
    elseif ret.ret == 2 then
      local blMapInfo = BreakLawMapControl:GetBLMapInfo()
      if blMapInfo then
        blMapInfo.wids = blMapInfo.wids or {}
        blMapInfo.wids[owid] = 2
      end
      ns_error_msg.show(ret, 3)
    else
      ns_error_msg.show(ret, 3)
    end
  end
end

function MapAppealStatus(owid)
  if mapservice.mapAppealList[owid] and mapservice.mapAppealList[owid].appeal then
    return mapservice.mapAppealList[owid].appeal.stat or 2
  end
  return nil
end

function IsMapNeadAppeal(owid)
  local mapstatus = MapAppealStatus(owid)
  if mapstatus == 0 or mapstatus == 2 then
    return true
  end
  return false
end

function IsDownloadMap(map_info)
  if map_info.realowneruin ~= 0 and map_info.owneruin ~= map_info.realowneruin then
    return true
  end
  return false
end

function CheckMapOpenOnline(owid, open, isDown, localwid, notShowTip)
  local ShowGameTips = _G.ShowGameTips
  if notShowTip then
    function ShowGameTips()
    end
  end
  if not isDown and open and (open == 0 or open == 2) then
    if not notShowTip then
      uploadMapID = owid
      ShowUploadMapMsg()
    end
    return false
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
  if mapIsBreakLaw == 1 then
    ShowGameTips(GetS(10639), 3)
    return false
  elseif mapIsBreakLaw == 2 then
    ShowGameTips(GetS(3633), 3)
    return false
  end
  local mapAppealStat = MapAppealStatus(owid)
  if mapAppealStat == 0 then
    ShowGameTips(GetS(10639), 3)
    return false
  elseif mapAppealStat == 2 then
    ShowGameTips(GetS(10640), 3)
    return false
  end
  local env_ = get_game_env()
  if env_ < 10 then
    if not isDown and open == 1 then
      local wdesc = AccountManager:findWorldDesc(owid)
      if wdesc then
        if wdesc.OpenSvr == 0 then
          ShowGameTips(GetS(10639), 3)
          return false
        elseif wdesc.OpenSvr == 2 then
          ShowGameTips(GetS(25812), 3)
          return false
        elseif wdesc.OpenSvr == 4 or wdesc.OpenSvr == 14 then
          ShowGameTips(GetS(10640), 3)
          return false
        elseif wdesc.OpenSvr == 9 then
          ShowGameTips(GetS(10657), 3)
          return false
        end
      end
    end
    if isDown and localwid then
      local wdesc = AccountManager:findWorldDesc(localwid)
      if wdesc then
        if wdesc.OpenSvr == 4 or wdesc.OpenSvr == 14 then
          ShowGameTips(GetS(10640), 3)
          return false
        elseif wdesc.VersionPass == 2 then
          ShowGameTips(GetS(10658), 3)
          return false
        elseif wdesc.VersionPass ~= 1 then
          ShowGameTips(GetS(10649), 3)
          return false
        elseif wdesc.OpenSvr == 9 then
          ShowGameTips(GetS(10657), 3)
          return false
        end
      end
    end
  end
  local mapInfo = mapservice.mapInfoList[owid]
  if mapAppealStat ~= 1 and mapInfo and mapInfo.open_svr and mapInfo.open_svr == 2 then
    ShowGameTips(GetS(10640), 3)
    return false
  end
  if not isDown and open and open == 2 then
    ShowGameTips(GetS(10642), 3)
    return false
  end
  return true
end

function SetUploadCancle(cancle)
  isCancle = cancle
end

function GetUploadCancle()
  return isCancle
end

function GetIsUploading()
  return isUploading
end

function CheckCurMapIsOpen()
  local bOpen = false
  local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
  if not worldDesc then
    local connect_mode
    if RoomInteractiveData.connect_mode then
      connect_mode = RoomInteractiveData.connect_mode
    else
      local roomDesc = AccountManager:getCurHostRoom()
      if roomDesc and roomDesc.connect_mode then
        connect_mode = roomDesc.connect_mode
      end
    end
    if connect_mode == 0 then
      bOpen = true
    end
  else
    local isDown = IsDownloadMap(worldDesc)
    local fromowid = worldDesc.fromowid
    if fromowid == 0 then
      fromowid = worldDesc.worldid
    end
    if CheckMapOpenOnline(fromowid, worldDesc.open, isDown, fromowid, true) then
      bOpen = true
    end
  end
  return bOpen
end

function ReqMaterialMods(callback)
  report_room_load_start_material()
  Log("ReqMaterialMods")
  if mapservice.materialmodsPulled then
    RespMaterialMods(ns_data.server_plugin)
  else
    if not callback then
      ShowLoadLoopFrame(true, "file:mapservice -- func:ReqMaterialMods")
    end
    WWW_file_plugin(callback)
  end
end

function RespMaterialMods(data)
  ShowLoadLoopFrame(false)
  print("kekeke RespMaterialMods")
  Log("RespMaterialMods")
  if data and data.apk_packs then
    mapservice.materialmodsPulled = true
    mapservice.materialmods = {}
    local t_prefix = {
      "",
      "en_",
      "tw_",
      "tha_",
      "esn_",
      "ptb_",
      "fra_",
      "jpn_",
      "ara_",
      "kor_",
      "vie_",
      "rus_",
      "tur_",
      "ita_",
      "ger_",
      "ind_",
      "msa_"
    }
    for i = 1, #data.apk_packs do
      local raw = data.apk_packs[i]
      local mod
      local lang = get_game_lang() + 1
      local prefix = t_prefix[lang]
      if prefix and 0 < #prefix then
        if not raw[prefix .. "name"] then
          prefix = "en_"
          if not raw[prefix .. "name"] then
            prefix = ""
          end
        end
      elseif get_game_lang() > 0 then
        prefix = "en_"
      else
        prefix = ""
      end
      mod = {
        uuid = raw.uuid or "",
        author_uin = tonumber(raw.uin) or 0,
        author_name = raw[prefix .. "author"] or "",
        name = raw[prefix .. "name"] or "",
        desc = raw[prefix .. "desc"] or "",
        thumb_url = raw.pic or "",
        download_count = 0,
        cost_item_id = 0,
        cost_item_num = 0
      }
      if raw.price then
        mod.cost_item_id = raw.price.id
        mod.cost_item_num = raw.price.num
      end
      table.insert(mapservice.materialmods, mod)
    end
  end
  MiniWorksFrameMaterial_OnMaterialModsPulled()
  ReqUnlockedMaterialMods()
end

function ReqUnlockedMaterialMods()
  Log("ReqUnlockedMaterialMods")
  if not mapservice.unlockedModsPulling then
    mapservice.unlockedModsPulling = true
    mapservice.unlockedModsPulled = false
    mapservice.unlockedModUuids = {}
    mapservice.unlockedModsWaitingUuids = {}
    for i = 1, #mapservice.materialmods do
      local mod = mapservice.materialmods[i]
      table.insert(mapservice.unlockedModsWaitingUuids, mod.uuid)
    end
    ReqPullNextUnlockedMatMod()
  end
end

function ReqPullNextUnlockedMatMod()
  Log("ReqPullNextUnlockedMatMod")
  if #mapservice.unlockedModsWaitingUuids == 0 then
    RespUnlockedMaterialMods()
    return
  end
  local uuid = mapservice.unlockedModsWaitingUuids[1]
  table.remove(mapservice.unlockedModsWaitingUuids, 1)
  Log("uuid = " .. uuid)
  local url = g_http_root_map .. "miniw/profile?act=CheckMatUnlock" .. "&uuid=" .. uuid .. "&" .. http_getS1Map()
  url = url_addParams(url)
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqPullNextUnlockedMatMod")
  ns_http.func.rpc_string_raw(url, RespPullNextUnlockedMatMod, uuid)
end

function RespPullNextUnlockedMatMod(retstr, uuid)
  ShowLoadLoopFrame(false)
  Log("RespPullNextUnlockedMatMod")
  Log("retstr = " .. tostring(retstr))
  Log("uuid = " .. tostring(uuid))
  if retstr and tonumber(retstr) == 1 then
    mapservice.unlockedModUuids[uuid] = true
  else
    mapservice.unlockedModUuids[uuid] = false
  end
  ReqPullNextUnlockedMatMod()
end

function RespUnlockedMaterialMods()
  Log("RespUnlockedMaterialMods")
  mapservice.unlockedModsPulled = true
  MiniWorksFrameMaterial_OnUnlockStateUpdated()
  BpReportEventOnHold("materialmod", true)
end

function ReqUnlockMaterialMod(mod)
  Log("ReqUnlockMaterialMod " .. mod.uuid)
  if not mapservice.unlockingMaterialMods then
    mapservice.unlockingMaterialMods = true
    local url = g_http_root_map .. "miniw/profile?act=unlock" .. "&tp=unlock_mat" .. "&uuid=" .. mod.uuid .. "&" .. http_getS1Map()
    url = url_addParams(url)
    ShowLoadLoopFrame(true, "file:mapservice -- func:ReqUnlockMaterialMod")
    ns_http.func.rpc_string_raw(url, RespUnlockMaterialMod, mod)
  end
end

function RespUnlockMaterialMod(retstr, mod)
  mapservice.unlockingMaterialMods = false
  ShowLoadLoopFrame(false)
  Log("RespUnlockMaterialMod")
  if retstr and string.find(retstr, "ok") then
    ShowGameTips(GetS(4773), 3)
    BpReportEventOnHold("materialmod")
  else
    ShowGameTips(GetS(4774), 3)
  end
  ReqGetMaterialModUnlocked(mod.uuid, function()
    MiniWorksFrameMaterial_OnUnlockStateUpdated()
  end)
end

function ReqGetMaterialModUnlocked(uuid, callback, userdata)
  Log("ReqGetMaterialModUnlocked " .. uuid)
  local url = g_http_root_map .. "miniw/profile?act=CheckMatUnlock" .. "&uuid=" .. uuid .. "&" .. http_getS1Map()
  url = url_addParams(url)
  ShowLoadLoopFrame(true, "file:mapservice -- func:ReqGetMaterialModUnlocked")
  ns_http.func.rpc_string_raw(url, RespGetMaterialModUnlocked, {
    uuid = uuid,
    callback = callback,
    userdata = userdata
  })
end

function RespGetMaterialModUnlocked(retstr, data)
  ShowLoadLoopFrame(false)
  Log("RespGetMaterialModUnlocked " .. data.uuid)
  Log(retstr)
  if data then
    if retstr and tonumber(retstr) == 1 then
      mapservice.unlockedModUuids[data.uuid] = true
      data.callback(true, data.userdata)
    else
      mapservice.unlockedModUuids[data.uuid] = false
      data.callback(false, data.userdata)
    end
  end
end

function GetIsRequestingEnterGame()
  return isRequestingEnterGame
end

function SetIsRequestingEnterGame(isReq)
  isRequestingEnterGame = isReq
end

function GetLastReqOwids()
  return lastReqOwids
end

function ReqMapInfo(owids, callback, userdata, version, isExpert, isCloud, isIgnoreCache)
  if owids ~= lastReqOwids then
    isRequestingEnterGame = false
  end
  g_ASLog("ReqMapInfo")
  Log("ReqMapInfo")
  pcall(function()
    CheckSupportAllCloud_AddWaitOwids(owids)
  end)
  local data = {
    owids = owids,
    callback = callback,
    userdata = userdata,
    maps = {},
    version = version or {"select"}
  }
  if not owids then
    SetRoomFrameBottomFastEnterBtnClick(true)
    print("[ReqMapInfo]failed owids is nil")
    if callback then
      callback({}, userdata)
    end
    return
  end
  local owids_str = ""
  for i = 1, #owids do
    local owid = owids[i]
    print(mapservice.mapInfoCache[owid])
    if not isIgnoreCache and mapservice.mapInfoCache[owid] ~= nil then
      local map = mapservice.mapInfoCache[owid]
      table.insert(data.maps, map)
    else
      if 0 < #owids_str then
        owids_str = owids_str .. "-"
      end
      owids_str = owids_str .. owid
    end
  end
  print("ReqMapInfo owids_str=", owids_str)
  if 0 < #owids_str then
    local url = mapservice.getserver() .. "/miniw/map/?act=get_map_list_info&fn_list=" .. owids_str
    if isExpert then
      url = url .. "&expert=1"
    end
    if ns_SRR and ns_SRR.cloud_mode == 1 or isCloud then
      url = url .. "&cloud=1"
    end
    url = UrlAddAuth(url)
    if zmqMgr_ and zmqMgr_.IsDevelopRoom and zmqMgr_:IsDevelopRoom() then
      url = mapservice.getserver() .. "/miniw/map/?cmd=get_single_map_info2&fn=" .. owids_str
      data.version = {"debug"}
      local uin_ = AccountManager:getUin()
      local now_ = os.time()
      local token = uin_ .. "#LY1006#" .. now_ .. "#get_single_map_info2#"
      token = gFunc_getmd5(token)
      url = url .. "&token=" .. token .. "&time=" .. now_
    end
    if GetClientInfo():isPureServer() == false then
      ShowLoadLoopFrame(true, "file:mapservice -- func:ReqMapInfo")
    end
    ns_http.func.rpc(url, RespMapInfo, data, nil, true)
    mIsUpload = false
  else
    data.maps = ReorderMapsByOwids(data.owids, data.maps)
    data.callback(data.maps, userdata, nil, nil, true)
  end
end

function AddPlayableArg(url)
  if "string" == type(url) and not CSOWorld:isGmCommandsEnabled() and not IsUserOuterChecker(AccountManager:getUin()) and (not ns_SRR or ns_SRR.cloud_mode ~= 1) then
    url = url .. "&playable=1"
  end
  return url
end

function RespMapInfo(ret, data)
  if GetClientInfo():isPureServer() == false then
    ShowLoadLoopFrame(false)
    ShowLoadLoopFrame2(false)
  end
  Log("RespMapInfo")
  if CheckHttpRpcRet(ret) == true then
    for owid, src in pairs(ret) do
      local servermap
      if type(src) ~= "table" then
        src = {}
      end
      if type(owid) == "string" and type(src._k_) == "number" then
        owid = src._k_
      end
      for i, v in ipairs(data.version) do
        if v == "select" then
          servermap = src.select
        elseif v == "normal" then
          servermap = src.normal
        elseif v == "debug" then
          servermap = src.debug or src.normal or src.select
        end
        if servermap then
          servermap.template = src.template
        end
        if servermap and src.mul then
          servermap.mul = src.mul
        end
        if servermap then
          if src.manor then
            servermap.manor = src.manor
          end
          if src.comment and src.comment.tips and src.comment.tips.total then
            servermap.tips = src.comment.tips
          end
          break
        end
      end
      if servermap then
        local map = CreateMapInfoFromHttpResp(servermap, src.push_comments, src.push_up3, owid)
        map.owid = owid
        local old = map.iCloudArchive
        if map.iCloudArchive == 0 then
          map.iCloudArchive = src.isrent or 0
        end
        UpdateMapInfoFromHttpRespComment(map, src.comment)
        if src.select then
          map.display_rank = src.select.rank
        end
        UpdateMapInfoRespCollectc(map, src)
        table.insert(data.maps, map)
        mapservice.mapInfoCache[map.owid] = map
        if getglobal("ActivityMainFrame") and getglobal("ActivityMainFrame"):IsShown() then
          ActivityMainFrame:sortTable()
        end
      end
    end
  end
  if data then
    data.maps = ReorderMapsByOwids(data.owids, data.maps)
    data.callback(data.maps, data.userdata)
  end
  if SetRoomFrameBottomFastEnterBtnClick then
    SetRoomFrameBottomFastEnterBtnClick(true)
  end
end

function ReorderMapsByOwids(owid_list, map_list)
  local maps = {}
  for i = 1, #owid_list do
    local owid = owid_list[i]
    for j = 1, #map_list do
      local map = map_list[j]
      if wid_compare(map.owid, owid) then
        table.insert(maps, map)
        break
      end
    end
  end
  return maps
end

function DownloadThumbnail(url_list, cache_file_path, ui_obj_name, check_md5, delay, userdata, callback, replace)
  if cache_file_path and string.endswith(cache_file_path, ".png") then
    cache_file_path = cache_file_path .. "_"
  end
  if url_list == nil or #url_list == 0 or cache_file_path == nil or cache_file_path == "" then
    Log("DownloadThumbnail error: invalid params")
    return
  end
  GetInst("CleanCacheService"):addIgnoreFilePath(cache_file_path)
  local obj = {
    taskid = thumbnail_taskid,
    file_path = cache_file_path,
    check_md5 = check_md5,
    url_list = url_list,
    url_index = 1,
    ui_obj_names = {ui_obj_name},
    ui_loads = {},
    delay = delay or 0.2,
    callback = callback
  }
  if userdata then
    obj.userdatas = {userdata}
  end
  thumbnail_taskid = thumbnail_taskid + 1
  local downloading_obj = GetDownloadingThumbnailInfo(obj.file_path)
  if downloading_obj == nil then
    if gFunc_isStdioFileExist(obj.file_path) then
      Log("thumbnail [" .. obj.taskid .. "] load from cache file")
      if ui_obj_name then
        local path2 = iif(GetClientInfo():isPC(), obj.file_path, obj.file_path)
        getglobal(ui_obj_name):SetTexture(path2)
        getglobal(ui_obj_name):Show()
      end
      if callback and type(callback) == "function" then
        callback(0, obj.file_path, {userdata})
      end
    else
      Log("thumbnail [" .. obj.taskid .. "] add to download queue")
      table.insert(mapservice.waitDownloadThumbnails, obj)
      if mapservice.curDownloadingThumbnail == nil then
        DownloadNextThumbnail()
      end
    end
  else
    Log("thumbnail [" .. obj.taskid .. "] already downloading [" .. downloading_obj.taskid .. "]")
    if replace then
      downloading_obj.ui_obj_names = {ui_obj_name}
      if userdata and downloading_obj.userdatas then
        downloading_obj.userdatas = {userdata}
      end
    else
      table.insert(downloading_obj.ui_obj_names, ui_obj_name)
      if userdata and downloading_obj.userdatas then
        table.insert(downloading_obj.userdatas, userdata)
      end
    end
  end
end

function LoadDownloadThumbnail(url_list, cache_file_path, mapload, check_md5, delay, userdata, callback)
  if cache_file_path and string.endswith(cache_file_path, ".png") then
    cache_file_path = cache_file_path .. "_"
  end
  if url_list == nil or #url_list == 0 or cache_file_path == nil or cache_file_path == "" then
    Log("DownloadThumbnail error: invalid params")
    return
  end
  local obj = {
    taskid = thumbnail_taskid,
    file_path = cache_file_path,
    check_md5 = check_md5,
    url_list = url_list,
    url_index = 1,
    ui_obj_names = {},
    ui_loads = {mapload},
    delay = delay or 0.2,
    callback = callback,
    userdatas = userdata
  }
  local downloading_obj = GetDownloadingThumbnailInfo(obj.file_path)
  if downloading_obj == nil then
    if gFunc_isStdioFileExist(obj.file_path) then
      Log("thumbnail [" .. obj.taskid .. "] load from cache file")
      if mapload then
        local path2 = iif(GetClientInfo():isPC(), obj.file_path, obj.file_path)
        if not tolua.isnull(mapload) then
          mapload:setIcon(path2)
          mapload:setVisible(true)
        end
      end
      if callback and type(callback) == "function" then
        callback(0, obj.file_path, userdata)
      end
    else
      Log("thumbnail [" .. obj.taskid .. "] add to download queue")
      table.insert(mapservice.waitDownloadThumbnails, obj)
      if mapservice.curDownloadingThumbnail == nil then
        DownloadNextThumbnail()
      end
    end
  else
    Log("thumbnail [" .. obj.taskid .. "] already downloading [" .. downloading_obj.taskid .. "]")
    table.insert(downloading_obj.ui_loads, mapload)
    if userdata and downloading_obj.userdatas then
      table.insert(downloading_obj.userdatas, userdata)
    end
  end
end

function WorksDownloadThumbnail(url_list, cache_file_path, ui_obj_name, check_md5, delay, userdata, callback, must)
  if cache_file_path and string.endswith(cache_file_path, ".png") then
    cache_file_path = cache_file_path .. "_"
  end
  if url_list == nil or #url_list == 0 or cache_file_path == nil or cache_file_path == "" then
    Log("DownloadThumbnail error: invalid params")
    return
  end
  
  local function packCb(code, file_path)
    if callback and type(callback) == "function" then
      callback(code, file_path, {userdata})
    end
    callback = nil
    userdata = nil
  end
  
  local obj = {
    must = must,
    taskid = thumbnail_taskid,
    file_path = cache_file_path,
    check_md5 = check_md5,
    url_list = url_list,
    url_index = 1,
    ui_obj_names = {ui_obj_name},
    ui_loads = {},
    delay = delay or 0.2,
    packCbs = {packCb}
  }
  if userdata then
    obj.userdatas = {userdata}
  end
  thumbnail_taskid = thumbnail_taskid + 1
  local downloading_obj = GetDownloadingThumbnailInfo(obj.file_path)
  if downloading_obj == nil then
    if gFunc_isStdioFileExist(obj.file_path) then
      Log("thumbnail [" .. obj.taskid .. "] load from cache file")
      if ui_obj_name then
        local path2 = iif(GetClientInfo():isPC(), obj.file_path, obj.file_path)
        getglobal(ui_obj_name):SetTexture(path2)
        getglobal(ui_obj_name):Show()
      end
      if callback and type(callback) == "function" then
        callback(0, obj.file_path, {userdata})
      end
    else
      Log("thumbnail [" .. obj.taskid .. "] add to download queue")
      table.insert(mapservice.waitDownloadThumbnails, obj)
      if mapservice.curDownloadingThumbnail == nil then
        DownloadNextThumbnail()
      end
    end
  else
    Log("thumbnail [" .. obj.taskid .. "] already downloading [" .. downloading_obj.taskid .. "]")
    table.insert(downloading_obj.ui_obj_names, ui_obj_name)
    if userdata and downloading_obj.userdatas then
      table.insert(downloading_obj.userdatas, userdata)
    end
    downloading_obj.packCbs = downloading_obj.packCbs or {}
    table.insert(downloading_obj.packCbs, packCb)
  end
end

function GetCacheFileNameFromUrl(url)
  local p1, p2 = url:find("//")
  if p1 then
    local q1 = url:find("/", p2 + 1)
    if q1 then
      return url:sub(q1 + 1):gsub("/", "_")
    end
  end
  return ""
end

function GetDownloadingThumbnailInfo(file_path)
  for i = 1, #mapservice.waitDownloadThumbnails do
    local obj = mapservice.waitDownloadThumbnails[i]
    if obj.file_path == file_path then
      return obj
    end
  end
  return nil
end

function DownloadNextThumbnail()
  if mapservice.curDownloadingThumbnail == nil then
    for i = 1, #mapservice.waitDownloadThumbnails do
      local obj = mapservice.waitDownloadThumbnails[i]
      if obj.url_index <= #obj.url_list then
        mapservice.curDownloadingThumbnail = obj
        if obj.delay == nil or obj.delay <= 0.01 then
          mapservice.curDownloadingCountdown = nil
          ReqDownloadCurThumbnail()
          break
        end
        mapservice.curDownloadingCountdown = obj.delay
        break
      else
        Log("thumbnail [" .. obj.taskid .. "] failed, all urls tried")
        table.remove(mapservice.waitDownloadThumbnails, i)
        i = i - 1
      end
    end
  end
end

function ReqDownloadCurThumbnail()
  if mapservice.curDownloadingThumbnail ~= nil then
    local obj = mapservice.curDownloadingThumbnail
    Log("thumbnail [" .. obj.taskid .. "] start download")
    local download_url = obj.url_list[obj.url_index]
    ns_http.func.downloadFile(download_url, obj.file_path, obj.check_md5, RespDownloadThumbnail, obj)
  end
end

function RespDownloadThumbnail(obj, errcode)
  if not obj then
    return
  end
  Log("thumbnail [" .. obj.taskid .. "] download finish. errcode=" .. (errcode or "nil"))
  local taskindex = -1
  for i = 1, #mapservice.waitDownloadThumbnails do
    if mapservice.waitDownloadThumbnails[i].file_path == obj.file_path then
      taskindex = i
      break
    end
  end
  if 1 <= taskindex then
    if errcode == 0 and gFunc_isStdioFileExist(obj.file_path) then
      local path2 = iif(GetClientInfo():isPC(), obj.file_path, obj.file_path)
      for i = 1, #obj.ui_obj_names do
        local ui_obj_name = obj.ui_obj_names[i]
        getglobal(ui_obj_name):SetTexture(path2)
        getglobal(ui_obj_name):Show()
      end
      for i = 1, #obj.ui_loads do
        local ui_load = obj.ui_loads[i]
        if ui_load and not tolua.isnull(ui_load) then
          ui_load:setIcon(path2)
          ui_load:setVisible(true)
        end
      end
    else
      Log("thumbnail [" .. obj.taskid .. "] failed, file not exist")
      obj.url_index = obj.url_index + 1
      for i = 1, #obj.ui_obj_names do
        local ui_obj_name = obj.ui_obj_names[i]
        getglobal(ui_obj_name):Show()
      end
      for i = 1, #obj.ui_loads do
        local ui_load = obj.ui_loads[i]
        if not tolua.isnull(ui_load) then
          ui_load:setVisible(true)
        end
      end
    end
    if obj.callback and type(obj.callback) == "function" then
      obj.callback(errcode, obj.file_path, obj.userdatas)
    end
    obj.packCbs = obj.packCbs or {}
    for index, packCb in ipairs(obj.packCbs) do
      pcall(packCb, errcode, obj.file_path)
    end
    table.remove(mapservice.waitDownloadThumbnails, taskindex)
  end
  mapservice.curDownloadingThumbnail = nil
  mapservice.curDownloadingCountdown = nil
  DownloadNextThumbnail()
end

function CancelAllDownloadingThumbnails()
  Log("CancelAllDownloadingThumbnails()")
  local pre = mapservice.waitDownloadThumbnails or {}
  mapservice.waitDownloadThumbnails = {}
  mapservice.curDownloadingThumbnail = nil
  for index, value in ipairs(pre) do
    if value.must then
      table.insert(mapservice.waitDownloadThumbnails, value)
    end
  end
end

function UpdateThumbnailDownload(deltatime)
  if mapservice.curDownloadingThumbnail and mapservice.curDownloadingCountdown then
    mapservice.curDownloadingCountdown = mapservice.curDownloadingCountdown - deltatime
    if mapservice.curDownloadingCountdown <= 0 then
      mapservice.curDownloadingCountdown = nil
      ReqDownloadCurThumbnail()
    end
  end
end

function UploadMapOnClick()
  local mapID = GetCurUploadMapID()
  if not mapID then
    ShowGameTips("UploadMapOnClick mapID is nil")
  end
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return
  end
  if ns_data.IsGameFunctionProhibited("m", 10577, 10578) then
    return
  end
  if GetChannelConfig():getVersionParamInt("ShareExsitMod", 1) ~= 1 and AccountManager:isExistMod(mapID) then
    ShowGameTips(GetS(3809), 3)
    return
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(mapID)
  if mapIsBreakLaw == 1 then
    ShowGameTips(GetS(25810), 3)
    return
  elseif mapIsBreakLaw == 2 then
    ShowGameTips(GetS(3634), 3)
    return
  end
  local mapAppealStatus = MapAppealStatus(mapID)
  if mapAppealStatus == 2 then
    ShowGameTips(GetS(25814), 3)
    return
  end
  local worldId = mapID
  local worldInfo = AccountManager:findWorldDesc(worldId)
  if isCancle then
    isCancle = false
  end
  curShareMapInfo.worldid = 0
  curShareMapInfo.multilangname = ""
  curShareMapInfo.multilangdesc = ""
  if worldInfo then
    curShareMapInfo.worldid = mapID
    curShareMapInfo.multilangname = worldInfo.multilangname
    curShareMapInfo.multilangdesc = worldInfo.multilangdesc
  end
  local param = {}
  param.shareType = 1
  param.worldId = mapID
  GetInst("UIManager"):Open("ShareArchive", param)
  local self = GetInst("UIManager"):GetCtrl("ShareArchive")
  local ShareParam = self:OrganizeShareData()
  if ShareParam.open == 2 then
    ShareParam.open = 1
  end
  if ShareParam.name == "" then
    ShowGameTips(GetS(181), 3)
    return
  end
  if ShareParam.label == 0 then
    ShareParam.label = 8
  end
  if not (isEnableNewLobby and isEnableNewLobby()) or self:JudgeMapHasModified(worldInfo, ShareParam) then
  else
    if lobbyIsToModifyMap(worldInfo) then
      ShowGameTips(GetS(111208), 3)
    else
      ShowGameTips(GetS(25799), 3)
    end
    return
  end
  if worldId and 0 < worldId then
    local netState = GetClientInfo():getNetworkState()
    local isOK = false
    if netState == 0 then
      ShowGameTips(GetS(18), 3)
      isOK = false
      return
    elseif netState == 2 then
      local strType = MessageBoxEx(1, GetS(21))
      if strType == "ok" then
        isOK = true
      end
    else
      isOK = true
    end
    if isOK then
      GetInst("ShareArchiveInterface"):NewShareMap(worldId, ShareParam)
    end
  end
  local mapName = worldInfo.worldname
  ShowMessageboxFrameStatus(true)
  local standby1 = ""
  if worldInfo.realowneruin == AccountManager:getUin() then
    standby1 = "1"
  else
    standby1 = "2"
  end
  standby1 = standby1 .. "1"
  local gameLabel = GetLabel2Owtype(worldInfo.worldtype)
  if gameLabel == 2 then
    standby1 = standby1 .. "1"
  elseif gameLabel == 3 then
    standby1 = standby1 .. "2"
  else
    standby1 = standby1 .. "3"
  end
  local sID, cID = GetReportInfo()
  InsertStandReportGameOpenParamArg({
    standby1 = standby1,
    sceneid = sID,
    cardid = cID,
    compid = "Upload_open"
  })
  standReportEvent(sID, cID, "Upload_open", "click", {cid = mapID, standby1 = standby1})
  threadpool:work(function()
    threadpool:wait(0)
    local progressTex = getglobal("MessageBoxFrameUploadProgressTex")
    while not isCancle do
      local worldInfo = AccountManager:findWorldDesc(mapID)
      if progressTex then
        isUploading = true
        print("Harkey progerss: ", mapID, worldInfo.open, worldInfo.openpushtype, worldInfo.openpushprocess)
        progressTex:SetWidth(1.9 * worldInfo.openpushprocess)
      end
      if worldInfo and (worldInfo.open == 1 or worldInfo.openpushprocess > 99) then
        local MessageBoxFrame = getglobal("MessageBoxFrame")
        if MessageBoxFrame then
          ShowMessageboxFrameStatus(false)
          MessageBoxFrame:Hide()
        end
        isUploading = false
        ShowLoadingFrame()
        setCurInRoomName(mapName)
        if createRoomInfo == nil or not createRoomInfo.backUp then
          OpenRoom(mapID, createRoomInfo)
          break
        end
        OnCreateRoomBackupTips("right", mapID, createRoomInfo)
        break
      end
      threadpool:wait(0)
    end
  end)
end

function GetReportInfo()
  local sID = 1303
  local cID = "ROOM_SETTINGS"
  if GetCreateRoomEntrace() == 2 then
    sID = 13
    cID = "CREAT_ROOM_CONTAINER"
  end
  return sID, cID
end

function ShowMessageboxFrameStatus(isUpload)
  local uploadBtn = getglobal("MessageBoxFrameLeftBtn")
  local uploadBtnText = getglobal("MessageBoxFrameLeftBtnName")
  local progressTex = getglobal("MessageBoxFrameUploadProgressTex")
  local progressTexBkg = getglobal("MessageBoxFrameProgressBarBkg")
  if uploadBtn and uploadBtnText and progressTex and progressTexBkg then
    if isUpload then
      uploadBtn:Disable()
      progressTex:Show()
      progressTexBkg:Show()
      uploadBtnText:SetText(GetS(55051))
    else
      uploadBtn:Enable()
      progressTex:Hide()
      progressTexBkg:Hide()
      uploadBtnText:SetText(GetS(969))
    end
  end
end

function CheckSupportAllCloud_CheckRsp(ret)
  if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    return
  end
  if "table" ~= type(ret) then
    return
  end
  if 0 == ret.code and "table" == type(ret.data) then
    local list = ret.data
    local map_support_info = mapservice.map_allcloud_support_cache.map_support_info
    for _, value in ipairs(list) do
      local owid = tonumber(value.aid)
      if owid then
        local info = {
          outTime = os.time() + 3600,
          owid = value.aid,
          support = value.support,
          type = value.type
        }
        map_support_info[value.aid] = info
      end
    end
  end
end

function TestSupport_HockCloudNotSupport(owid)
  if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    return
  end
  if get_game_env() == 1 then
    local isok, ret = pcall(function()
      local file_ = "data/testNotSupportCloud.txt"
      if gFunc_isStdioFileExist(file_) then
        local s_ = gFunc_readTxtFile(file_)
        local ids = string.split(s_, ",")
        local checkid = tostring(owid)
        for index, idstr in ipairs(ids) do
          if idstr == checkid then
            return true
          end
        end
        return false
      end
    end)
    return isok and ret
  end
  return false
end

function CheckSupportAllCloud_IsSupport(owid)
  if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    owid = tonumber(owid)
    local map = mapservice.mapInfoCache[owid] or mapservice.selfMapInfoList[owid]
    if not map then
      MiniLog("lwtaoP CheckSupportAllCloud_IsSupport not find in cache", owid)
      return false
    end
    MiniLog("lwtaoP CheckSupportAllCloud_IsSupport map.casual = ", map.casual)
    return map.casual == 1
  else
    owid = tonumber(owid)
    if owid then
      if TestSupport_HockCloudNotSupport(owid) then
        return false
      end
      local map_support_info = mapservice.map_allcloud_support_cache.map_support_info
      if map_support_info[owid] then
        local info = map_support_info[owid]
        if info.support then
          if map_support_info[owid].type == "test" then
            return G_CheckABTestSwitchOfAllCloud()
          elseif map_support_info[owid].type == "cloud" then
            return true
          end
        end
      end
    end
    return false
  end
  return false
end

function CheckSupportAllCloud_HasData(owid)
  if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    return
  end
  owid = tonumber(owid)
  if owid then
    local map_support_info = mapservice.map_allcloud_support_cache.map_support_info
    return nil ~= map_support_info[owid]
  end
  return false
end

function CheckSupportAllCloud_TickReqDelay()
  if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    return
  end
  threadpool:work(function()
    local cache = mapservice.map_allcloud_support_cache
    if cache.check_gen or not next(cache.check_wait_owids) then
      return
    end
    
    local function callFunc()
      local cache = mapservice.map_allcloud_support_cache
      cache.check_gen = nil
      local owids = cache.check_wait_owids
      cache.check_wait_owids = {}
      CheckSupportAllCloud_AsyncReqCheck(owids)
      CheckSupportAllCloud_TickReqDelay()
    end
    
    local delayTime = 0.1
    cache.check_gen = threadpool:timer(delayTime, delayTime, nil, callFunc)
  end)
end

function CheckSupportAllCloud_TickReqRealTime()
  if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    return
  end
  local cache = mapservice.map_allcloud_support_cache
  if not next(cache.check_wait_owids) then
    return
  end
  local owids = cache.check_wait_owids
  cache.check_wait_owids = {}
  CheckSupportAllCloud_AsyncReqCheck(owids)
end

function CheckSupportAllCloud_DataOutTime(wd)
  if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    return
  end
  if not wd or not tonumber(wd) then
    return true
  end
  wd = tonumber(wd)
  local cache = mapservice.map_allcloud_support_cache
  local info = cache.map_support_info[wd]
  if info and info.outTime then
    return os.time() > info.outTime
  end
  return true
end

function CheckSupportAllCloud_AddWaitOwids(owids)
  if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    return
  end
  if "table" ~= type(owids) then
    return
  end
  local cache = mapservice.map_allcloud_support_cache
  local dirty = false
  for index, value in ipairs(owids) do
    local wd = tonumber(value)
    if wd and 0 < wd and CheckSupportAllCloud_DataOutTime(wd) then
      table.insert(cache.check_wait_owids, wd)
      dirty = true
    end
  end
  if dirty then
    CheckSupportAllCloud_TickReqDelay()
  end
end

function CheckSupportAllCloud_AsyncReqCheck(owids)
end

function CheckSupportAllCloud_SyncReqCheck(owids, outtime, showLoadLoop)
end

function CheckSupportAllCloud_SyncReqWeakCheck(owids, outtime, showLoadLoop)
  if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    return
  end
  if "table" == type(owids) then
    local needCheckWids = {}
    for index, value in ipairs(owids) do
      local wd = tonumber(value)
      if wd and 0 < wd and CheckSupportAllCloud_DataOutTime(wd) then
        table.insert(needCheckWids, wd)
      end
    end
    if 0 < #needCheckWids then
      CheckSupportAllCloud_SyncReqCheck(needCheckWids, outtime, showLoadLoop)
    end
  end
end

function GetMapNameForCreateRoom(owid)
  MiniLog("lwtaoP GetMapNameForCreateRoom owid = ", owid)
  if not owid then
    return ""
  end
  owid = tonumber(owid)
  if not owid then
    return ""
  end
  local worldInfo = AccountManager:findWorldDesc(owid)
  if worldInfo then
    return worldInfo.worldname
  else
    local map = mapservice.mapInfoCache[owid] or mapservice.selfMapInfoList[owid]
    if map then
      return map.name
    end
  end
  return ""
end

function CreateMapInfoFromHttpResp(src, push_comments, push_up3, wid)
  local map = MapInfoHttp()
  map.owid = tonumber(src.wid) or 0
  map.size = tonumber(src.size) or 0
  map.from_tdr = false
  map.rank = tonumber(src.rank) or 0
  map.client_ver = tonumber(src.ver) or 0
  map.display_rank = map.rank or 0
  map.name = src.name or ""
  map.memo = src.memo or ""
  map.intropics = src.intropics or {}
  map.worldtype = tonumber(src.worldtype) or 0
  map.label = tonumber(src.label) or 1
  map.open = tonumber(src.open) or 0
  map.download_count = tonumber(src.download_count) or 0
  map.collectc = tonumber(src.collectc) or 0
  map.share = tonumber(src.share) or map.share
  map.star = tonumber(src.score) or 30
  map.star = map.star / 10
  map.share_version = tonumber(src.share_version) or 0
  map.have_mod = tonumber(src.have_mod) or 0
  map.activityId = tonumber(src.special) or -1
  map.author_name = src.uin_name or ""
  map.author_uin = tonumber(src.author_uin) or tonumber(src.uin) or 0
  map.author_frame_id = tonumber(src.head_frame_id) or 0
  map.author_icon = tonumber(src.uin_icon) or 0
  if map.author_name == "" then
    local function callBack(ret)
      if ret and ret.ret then
        if ret.ret == 1 then
          return
        elseif ret.ret == 404 then
        end
        
        local function pcallFunction()
          t_exhibition.setRetToPoolByUin(ret, uin)
          local profile = ret.profile
          if profile and profile.RoleInfo then
            map.author_name = profile.RoleInfo.NickName or ""
          end
        end
        
        pcall(pcallFunction)
      end
    end
    
    if t_exhibition then
      t_exhibition:GetPlayerProfileByUin(map.author_uin, callBack, nil)
    end
  end
  if src.HasAvatar ~= nil and 0 < src.HasAvatar and GetClientInfo():isPureServer() == false then
    threadpool:work(function()
      local seatInfo = avatarContentCacheByUin(map.author_uin, 1)
      if seatInfo ~= nil then
        SkinDataSort(seatInfo)
        local filterData = {}
        filterData.skin = HeadCtrl:FilterAvtData(seatInfo.skin)
        map.author_avt = JSON:encode(filterData)
      end
    end)
  else
    map.author_avt = ""
  end
  map.author_vip = tonumber(src.vip) or 0
  map.create_time = tonumber(src.create_time) or 0
  map.week_download_count = tonumber(src.week_download_count) or 0
  map.last_upload_time = tonumber(src.last_time) or 0
  map.upload_count = tonumber(src.update_count) or 0
  map.download_dir = src.dir or ""
  map.download_node = tonumber(src.node) or 0
  local downmd5
  if src.md5 then
    downmd5 = src.md5
  elseif src.md5_black then
    downmd5 = src.md5_black
  end
  map.download_md5 = downmd5 or ""
  map.download_thumb_md5 = src.thumb_md5 or ""
  map.download_thumb_md5_ban = src.thumb_md5_ban or ""
  if src.thumb_url then
    map.download_thumb_url = src.thumb_url
  end
  map.push_comments = push_comments or {}
  map.push_up3 = push_up3 or 0
  map.canrecord = src.canrecord or 0
  map.record_original_uin = src.record_original_uin or 0
  map.translate_supportlang = src.supportlang or 0
  map.translate_sourcelang = src.lang or 0
  map.total = src.tips and src.tips.total or 0
  if src.manor then
    map.specialType = tonumber(src.manor)
  end
  if LuaInterface:band(map.translate_supportlang, math.pow(2, get_game_lang())) == math.pow(2, get_game_lang()) then
    map.translate_currentlang = get_game_lang()
  else
    map.translate_currentlang = map.translate_sourcelang
  end
  map.translate = src.translate
  map.comment_num = 0
  if src.stars then
    for i = 1, 5 do
      map.comment_num = map.comment_num + (src.stars[i] or 0)
    end
  end
  map.play_cc = tonumber(src.play_cc) or 0
  map.total_download_count = src.comment and src.comment.download_count and tonumber(src.comment.download_count) or 0
  map.play_count = tonumber(src.play_count or 0)
  map.yesterday_download_count = src.comment and src.comment.dd1 and tonumber(src.comment.dd1) or 0
  map.push_up1 = src.comment and src.comment.push_up1 and tonumber(src.comment.push_up1) or 0
  if src.open_code then
    map.open_code = src.open_code
  end
  if src.template then
    if src.template.temptype then
      map.temptype = src.template.temptype
    end
    if src.template.pricetype then
      map.pricetype = src.template.pricetype
    end
    if src.template.price then
      map.price = src.template.price
    end
    if src.template.gwid then
      map.gwid = src.template.gwid
    end
    if src.template.pwid then
      map.pwid = src.template.pwid
    end
  end
  map.makelong = src.makelong or 0
  map.casual = src.casual or 0
  map.topic = src.topic
  if map.topic then
    if 0 ~= map.owid then
      mapservice.mapTopicList[map.owid] = map.topic
    elseif wid then
      mapservice.mapTopicList[wid] = map.topic
    end
  end
  local mapOwid = map.owid ~= 0 and map.owid or wid
  TranslateMgr:setMapTransInfo(mapOwid, src.translate, map.share_version)
  map.translate = src.translate
  map.tags = {}
  if "string" == type(src.tag_list) then
    local temp = string.split(src.tag_list, ",")
    for index, value in ipairs(temp) do
      table.insert(map.tags, tonumber(value))
    end
  end
  map.iCloudArchive = src.isrent or 0
  if 0 ~= map.owid then
    mapservice.map_info_trans_cache[map.owid] = map
  elseif wid then
    mapservice.map_info_trans_cache[wid] = map
  end
  CheckSupportAllCloud_AddWaitOwids({
    wid or map.owid
  })
  return map
end

function CreateMapInfoFromTdrResp(wdesc)
  if wdesc == nil then
    return
  end
  local map = MapInfoHttp()
  map.owid = wdesc.worldid
  map.size = wdesc.fileSize
  map.from_tdr = true
  map.rank = 0
  map.client_ver = GetClientInfo():clientVersionFromStr(wdesc.ownerCltVer)
  map.display_rank = map.rank
  map.name = wdesc.worldname
  map.memo = wdesc.memo
  map.worldtype = wdesc.worldtype
  map.label = wdesc.gameLabel
  map.open = wdesc.open
  map.download_count = wdesc.downloadNum
  map.star = wdesc.creditfloat
  map.share_version = wdesc.shareVersion
  map.have_mod = 0
  map.activityId = -1
  map.author_name = wdesc.realNickName
  map.author_uin = wdesc.realowneruin
  map.author_icon = wdesc.realModel
  map.author_vip = wdesc.credit
  map.create_time = wdesc.createtime
  map.week_download_count = 0
  map.last_upload_time = wdesc.shareVersion
  map.upload_count = 1
  map.download_dir = ""
  map.download_node = 0
  map.download_md5 = ""
  map.download_thumb_md5 = ""
  map.push_up1 = 0
  return map
end

function UpdateMapInfoFromHttpRespComment(map, comment)
  if map == nil then
    return nil
  end
  if comment == nil then
    return map
  end
  map.download_count = tonumber(comment.download_count) or 0
  map.push_up1 = tonumber(comment.push_up1) or 0
  map.push_up3 = tonumber(comment.push_up3) or 0
  map.total_download_count = tonumber(comment.download_count) or 0
  map.yesterday_download_count = tonumber(comment.dd1) or 0
  map.dislike = tonumber(comment.dislike) or 0
  map.like = tonumber(comment.like) or 0
  map.collectc = tonumber(comment.collectc) or 0
  map.share = tonumber(comment.share) or map.share
  map.play_count = tonumber(comment.play_count) or 0
  if map.comment_num == 0 and comment.stars then
    for i = 1, 5 do
      map.comment_num = map.comment_num + (comment.stars[i] or 0)
    end
  end
  return map
end

function UpdateMapInfoRespCollectc(map, src)
  if map == nil then
    return nil
  end
  if src == nil then
    return map
  end
  map.collectc = tonumber(src.collectc) or 0
  map.share = tonumber(src.share) or map.share
  map.play_count = tonumber(src.comment and src.comment.play_count or 0)
  map.casual = src.casual or 0
  return map
end

function CreateWorldDescFromMap(map)
  local wdesc = WorldDesc()
  local from_http
  if map.from_tdr then
    from_http = 0
  else
    from_http = 1
  end
  wdesc.worldid = map.owid
  wdesc.fromowid = map.owid
  wdesc.fileSize = map.size
  wdesc.from_http = from_http
  wdesc.ownerIconFrame = map.author_frame_id
  wdesc.ownerIconParts = map.display_rank or 0
  wdesc.worldname = map.name
  wdesc.memo = map.memo
  wdesc.worldtype = map.worldtype
  wdesc.gameLabel = map.label
  wdesc.open = map.open
  wdesc.downloadNum = map.download_count
  wdesc.creditfloat = map.star
  wdesc.shareVersion = map.share_version
  wdesc.realNickName = map.author_name
  wdesc.realowneruin = map.author_uin
  wdesc.realModel = map.author_icon
  wdesc.credit = map.author_vip
  wdesc.realAVT = map.author_avt
  if wdesc.OpenCode and map.open_code then
    wdesc.OpenCode = map.open_code
  end
  changeAbroadRealowneruin(wdesc)
  return wdesc
end

function CreateTopicInfoFromHttpResp(src)
  local lang = get_game_lang()
  local isShow = false
  if src and src.lang then
    for _, v in ipairs(src.lang) do
      if type(lang) == "number" and type(v) == "number" and lang == v then
        isShow = true
      end
    end
  end
  if src.ip and src.ip ~= "" and Check_IP(src) then
    isShow = true
  end
  if not isShow then
    return nil
  end
  local index = ""
  if type(lang) == "number" and 0 < lang then
    index = index .. "_" .. lang
  end
  local topic = {
    id = src.id or -1,
    title = src["title" .. index] or "",
    txt_big = src["txt1" .. index] or "",
    txt_small = src["txt2" .. index] or "",
    pic_big = src.pic1,
    pic_small = src.pic2,
    map_owids = src.map_list,
    maps = {},
    red_version = src.red_version or 0
  }
  if topic.red_version == "everyday" then
    topic.red_version = tonumber(os.date("%Y%m%d", getServerNow()))
    Log("red_version=" .. topic.red_version)
  end
  return topic
end

function OwidRander(owid_list)
  local rander = {
    all = owid_list,
    notused = {},
    used = {}
  }
  rander.__index = rander
  
  function rander:reset()
    self.used = {}
    self.notused = {}
    for i = 1, #self.all do
      table.insert(self.notused, self.all[i])
    end
  end
  
  function rander:get_next(num)
    if #self.notused == 0 then
      self:reset()
    end
    local owids = {}
    for i = 1, num do
      if #self.notused == 0 then
        break
      end
      local index = math.random(1, #self.notused)
      local owid = self.notused[index]
      table.remove(self.notused, index)
      table.insert(self.used, owid)
      table.insert(owids, owid)
    end
    return owids
  end
  
  rander:reset()
  return rander
end

function UrlAddAuth_Ex(url)
  return url .. "&" .. http_getS1Map(true) .. "&v2=1"
end

function UrlAddAuth(url)
  local uin_ = AccountManager:getUin()
  return url .. "&" .. http_getS1Map()
end

function UrlAddAuthWX(url)
  return url .. "&" .. http_getS1MapWX()
end

function UrlAddAuthAct(url, act_)
  return url .. "&" .. http_getS2Act(act_)
end

function CheckHttpRpcRet(ret, nogametips)
  if type(ret) == "table" then
    if ret.ret == 9999 then
      return false
    end
    return true
  elseif ret == nil then
    if not nogametips and GetClientInfo():isPureServer() == false then
      ShowGameTips(GetS(282), 3)
    end
    return false
  else
    Log("http rpc return format error")
    return false
  end
end

function ServerUrlReplaceNode(server_url, node)
  return string.gsub(server_url, "%%d", tostring(node))
end

function PrintMapInfo(map)
  if map == nil then
    Log(" map = nil")
    return
  end
  Log(" map = { owid=" .. tostring(map.owid) .. " author=" .. tostring(map.author_uin) .. " activityId=" .. tostring(map.activityId) .. " }")
  Log("}")
end

function NoticeSeverConnoisseurFQAFinish()
  ShowLoadLoopFrame(true, "file:mapservice -- func:NoticeSeverConnoisseurFQAFinish")
  local url = mapservice.getserver() .. "miniw/map/?act=expert_action&op=fqa_ok"
  url = UrlAddAuth(url)
  Log("  url = " .. url)
  mapservice.pullingMainSpecialMaps = true
  ShowLoadLoopFrame(true, "file:mapservice -- func:NoticeSeverConnoisseurFQAFinish")
  ns_http.func.rpc(url, RespNoticeSeverConnoisseurFQAFinish, nil, nil, true)
end

function RespNoticeSeverConnoisseurFQAFinish(data)
  print("kekeke RespNoticeSeverConnoisseurFQAFinish", data)
  ShowLoadLoopFrame(false)
  if data.ret == 0 then
    getglobal("ConnoisseurTestPassFrame"):Show()
    if ns_data.self_profile and ns_data.self_profile.expert then
      ns_data.self_profile.expert.stat = 2
    end
  elseif data.ret == 1 and data.msg == "no_invite" then
    ShowGameTips(GetS(1279), 3)
  end
end

function EncodeFromWid(id)
  return tonumber(id) - 20150320
end

function DecodeFromWid(id)
  return tonumber(id) + 20150320
end

function RemoveRecordMapList(DeleteMapFormWid)
  Log("RemoveRecordMapList:" .. DeleteMapFormWid)
  local recorded, t = CheckRecordedFromWidByUin(AccountManager:getUin())
  print("kekeke RemoveRecordMapList", recorded, t)
  if recorded and t then
    for i = 1, #t.map_time do
      local id = DecodeFromWid(t.map_time[i])
      print("kekeke id:", id)
      if id == tonumber(DeleteMapFormWid) then
        table.remove(t.map_time, i)
        SaveMapFromWidFile()
        return
      end
    end
  end
  if IsUIFrameShown("lobbyMapArchiveList") then
    GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):refreshAfterHistoryDelete()
  end
end

function chkArrayValue(tab, val)
  for i = 1, #tab do
    if tab[i] == val then
      return true
    end
  end
  return false
end

function CheckRecordedFromWidByUin(uin)
  if next(mapservice.mapFromWidList) == nil then
    local file_ = "data/play_map_time.plist"
    local s_ = gFunc_readTxtFile(file_)
    if s_ == "" then
      return false
    end
    mapservice.mapFromWidList = JSON:decode(s_)
  else
    local file_ = "data/play_map_time.plist"
    local s_ = gFunc_readTxtFile(file_)
    if s_ == "" then
      return false
    end
    local stempMapFromFilstList = JSON:decode(s_)
    print("kekeke mapservice.mapFromWidList begin:", mapservice.mapFromWidList)
    print("kekeke stempMapFromFilstList:", stempMapFromFilstList)
    local bhasinserted = false
    for i = 1, #stempMapFromFilstList do
      for j = 1, #mapservice.mapFromWidList do
        if tostring(stempMapFromFilstList[i].uin) == tostring(mapservice.mapFromWidList[j].uin) then
          for k = 1, #stempMapFromFilstList[i].map_time do
            if chkArrayValue(mapservice.mapFromWidList[j].map_time, tostring(stempMapFromFilstList[i].map_time[k])) == false then
              table.insert(mapservice.mapFromWidList[j].map_time, tostring(stempMapFromFilstList[i].map_time[k]))
            end
          end
          bhasinserted = true
        end
      end
      if bhasinserted == false then
        table.insert(mapservice.mapFromWidList, {
          uin = tostring(stempMapFromFilstList[i].uin),
          map_time = stempMapFromFilstList[i].map_time
        })
      end
    end
    print("kekeke mapservice.mapFromWidList end:", mapservice.mapFromWidList)
  end
  for i = 1, #mapservice.mapFromWidList do
    if uin ~= 0 and tostring(mapservice.mapFromWidList[i].uin) == tostring(uin) then
      return true, mapservice.mapFromWidList[i]
    end
  end
  return false
end

function SaveMapFromWidFile()
  local file_ = "data/play_map_time.plist"
  local jsonStr = JSON:encode(mapservice.mapFromWidList)
  gFunc_writeTxtFile(file_, jsonStr)
  print("kekeke SaveMapFromWidFile:", mapservice.mapFromWidList)
end

function GetMapActDataCount(owid, call_back, userdata)
  MiniLog("lwtaoP GetMapActInfoCount, owid = ", owid)
  if not owid then
    return
  end
  if mapservice.mapActDataUpdateTime[owid] and getServerTime() <= mapservice.mapActDataUpdateTime[owid] + 5 then
    local cacheData = getCacheActDataCount(owid)
    if cacheData then
      MiniLog("lwtaoP GetMapActInfoCount, cacheData = ", cacheData)
      if call_back then
        call_back(cacheData, userdata)
      end
      return
    end
  end
  local url = mapservice.getserver() .. "/miniw/map/?act=get_map_interact_data&wid=" .. owid
  if ns_SRR and ns_SRR.cloud_mode == 1 then
    url = url .. "&cloud=1"
  end
  url = UrlAddAuth(url)
  ShowLoadLoopFrame(true, "file:mapservice -- func:GetMapActDataCount")
  
  local function call(ret, userdata)
    ShowLoadLoopFrame(false)
    if not (userdata.owid == owid and ret) or type(ret) ~= "table" or ret.ret ~= 0 or not ret.data then
      return
    end
    MiniLog("GetMapActInfoCount, ret = ", ret)
    local data = ret.data
    mapservice.mapActDataUpdateTime[owid] = data.expire
    updateMapActDataCount(owid, data)
    if call_back then
      call_back(data, userdata)
    end
  end
  
  MiniLog("lwtaoP GetMapActInfoCount, url = ", url)
  ns_http.func.rpc(url, call, userdata, nil, true)
end

function getCacheActDataCount(owid)
  local cacheData = {}
  local like_count, dislike_count = FindLikeCount(owid)
  if not like_count and not dislike_count then
    return
  else
    cacheData.like = like_count or 0
    cacheData.dislike = dislike_count or 0
  end
  local collect_count = FindCollectCount(owid)
  if not collect_count then
    return
  else
    cacheData.collectc = collect_count or 0
  end
  local share_count = FindShareCount(owid)
  if not share_count then
    return
  else
    cacheData.share = share_count or 0
  end
  cacheData.tips = {}
  cacheData.tips.total = MapRewardClass:GetMapTotlaScore(owid)
  return cacheData
end

function updateMapActDataCount(owid, data)
  if not owid or not data then
    return
  end
  UpdateCollectListCount(owid, data.collectc)
  UpdateLikeListCount(owid, data.like, data.dislike)
  UpdateShareListCount(owid, data.share)
  local total = data.tips and data.tips.total or 0
  MapRewardClass:SetMapTotlaScore(total, owid)
end

function ReqMapPassPortInfo(wid, callback)
  if not wid then
    return
  end
  local url = mapservice.getserver() .. "/miniw/map/?act=getMapPassCardTime&wid=" .. wid
  url = UrlAddAuth(url)
  Log("ReqMapPassPortInfo url = " .. url)
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function CheckPassPortInfo(worldInfo, callback)
  if AccountManager and worldInfo.fromowid > 0 and worldInfo.owneruin ~= worldInfo.realowneruin and not gIsSingleGame then
    local bPaymentMap = worldInfo.passportflag ~= nil and worldInfo.passportflag == 1
    if bPaymentMap then
      local iEndTime = AccountManager:getCurWorldPassPortEndTime(worldInfo.fromowid)
      if iEndTime == -1 then
        local netState = GetClientInfo():getNetworkState()
        if netState == 0 then
          if callback then
            callback(-1)
          else
            ShowGameTips(GetS(3893), 3)
          end
          return -1
        end
        
        local function RespMapPassPortInfo(resp)
          if CheckHttpRpcRet(resp, true) == false then
            if callback then
              callback(-1)
            else
              ShowGameTips(GetS(3893), 3)
            end
            return
          end
          if resp.ret ~= nil and resp.ret == 0 then
            local result = 0
            if resp.map_passcard ~= nil then
              if resp.map_passcard == 0 then
                iEndTime = -2
              else
                iEndTime = resp.expire
                local nowTime = AccountManager:getSvrTime()
                if nowTime >= iEndTime then
                  result = 1
                end
              end
            end
            AccountManager:setCurWorldPassPortEndTime(worldInfo.fromowid, iEndTime)
            if resp.iteminfo then
              setPassPortDef(worldInfo.fromowid, resp.iteminfo)
            end
            if callback then
              callback(result)
            end
          end
        end
        
        ReqMapPassPortInfo(worldInfo.fromowid, RespMapPassPortInfo)
        if callback then
          return 0
        end
      end
      if callback and 0 <= iEndTime then
        local nowTime = AccountManager:getSvrTime()
        if iEndTime <= nowTime then
          callback(1)
          return 1
        end
      end
    end
  end
  if callback then
    callback(0)
  end
  return 0
end

function ReqDeveloperBalance(callback)
  if not ifNetworkStateOK() then
    ShowGameTips(GetS(37), 3)
    return
  end
  ShowNoTransparentLoadLoop()
  threadpool:delay(0.3, function()
    HideNoTransparentLoadLoop()
  end)
  local url = mapservice.getserver() .. "/miniw/map/?act=getCreatorWalletInfo"
  url = UrlAddAuth(url)
  Log("  url = " .. url)
  local userdata = {callback = callback}
  ns_http.func.rpc(url, RespDeveloperBalance, userdata, nil, true)
end

function RespDeveloperBalance(ret, userdata)
  if not CheckHttpRpcRet(ret, true) then
    return
  end
  if userdata and userdata.callback then
    if ret.ret ~= 0 and ret.ret ~= 1 then
      ShowGameTips(GetS(759), 3)
    elseif ret.is_creator == 1 then
      if ret.ret == 0 then
        userdata.callback({ret = 0, isdeveloper = true})
      else
        userdata.callback({ret = 1, isdeveloper = true})
      end
    else
      userdata.callback({ret = 0})
    end
  end
end

function ReqUseTempMap(pwid, wid, callback)
  if not ifNetworkStateOK() then
    ShowGameTips(GetS(37), 3)
    return
  end
  if not (pwid and pwid ~= 0 and wid) or not callback then
    ShowGameTips(GetS(16314), 3)
    return
  end
  local newwid = AccountManager:preCreateWorldByTemp(wid)
  ShowNoTransparentLoadLoop()
  local seq = threadpool:delay(15, function()
    HideNoTransparentLoadLoop()
  end)
  local url = mapservice.getserver() .. "/miniw/map/?act=useMapTemplate&wid=" .. pwid .. "&wid2=" .. newwid
  url = UrlAddAuth(url)
  Log("  url = " .. url)
  local userdata = {
    callback = callback,
    pwid = pwid,
    wid = wid,
    newwid = newwid,
    seq = seq
  }
  ns_http.func.rpc(url, RespUseTempMap, userdata, nil, true)
end

function RespUseTempMap(ret, userdata)
  if not CheckHttpRpcRet(ret, true) then
    HideNoTransparentLoadLoop()
    ShowGameTips(GetS(9924))
    return
  end
  if ret.ret ~= 0 then
    HideNoTransparentLoadLoop()
    ns_error_msg.show(ret, 3)
  elseif not (ret.ts and ret.wid and ret.wid2) or not ret.sign then
    HideNoTransparentLoadLoop()
    ShowGameTips(GetS(16314))
  elseif userdata and userdata.callback and ret.wid == userdata.pwid and ret.wid2 == userdata.newwid then
    if userdata.seq then
      threadpool.kick(userdata.seq)
    else
      HideNoTransparentLoadLoop()
    end
    userdata.callback(ret.wid, ret.wid2, ret.ts, ret.sign)
  else
    HideNoTransparentLoadLoop()
    ShowGameTips(GetS(16314))
  end
end

function CheckOwnUpPermission(funtype)
  print("CheckOwnUpPermission")
  local uin = AccountManager:getUin()
  if funtype == 1 then
    local owid = AccountManager:getCurWorldId()
    if owid then
      local worldDesc = AccountManager:findWorldDesc(owid)
      if worldDesc and worldDesc.realowneruin and worldDesc.ownerIconParts and 2 == worldDesc.ownerIconParts and uin == worldDesc.realowneruin then
        return true
      end
      if 0 == worldDesc.ownerIconParts and MyMapInfo then
        for k, v in pairs(MyMapInfo) do
          if k == owid and v.rank and v.uin and tonumber(v.uin) == uin and tonumber(v.rank) == 2 then
            return true
          end
        end
      end
      if worldDesc.realowneruin and uin == worldDesc.realowneruin and g_DeveloperInfo and g_DeveloperInfo.Level then
        return true
      end
    end
  elseif funtype == 2 then
    local archiveIndex = getglobal("ShareArchiveInfoFrame"):GetClientUserData(0)
    local archiveData = GetOneArchiveData(archiveIndex)
    local worldDesc = AccountManager:getMyWorldList():getWorldDesc(archiveData.index - 1)
    local owid = worldDesc.worldid
    if worldDesc and worldDesc.realowneruin and worldDesc.ownerIconParts and 2 == worldDesc.ownerIconParts and uin == worldDesc.realowneruin then
      return true
    end
    if 0 == worldDesc.ownerIconParts and MyMapInfo then
      for k, v in pairs(MyMapInfo) do
        if k == owid and v.rank and v.uin and tonumber(v.uin) == uin and tonumber(v.rank) == 2 then
          return true
        end
      end
    end
    if worldDesc.realowneruin and uin == worldDesc.realowneruin and g_DeveloperInfo and g_DeveloperInfo.Level then
      return true
    end
  end
  return false
end

function DownloadZipFile(owid, path_zip)
  DebugUploadMap("[DownloadZipFile]owid=", owid)
  if not owid then
    return
  end
  local isChecker = IsUserOuterChecker(AccountManager:getUin())
  local action = "/miniw/map/?act=get_map_list_info"
  if isChecker then
    action = "/miniw/map/?act=search_user_maps&op_uin=12345"
  end
  local map_info_url = mapservice.getserver() .. action .. "&fn_list=" .. owid
  if ns_SRR and ns_SRR.cloud_mode == 1 then
    map_info_url = map_info_url .. "&cloud=1"
  end
  map_info_url = UrlAddAuth(map_info_url)
  
  local function nextDownloadMap(flag, cowid)
    print("Func===>>>GetDownloadHttpURL!!", flag, path_zip)
    local banned = flag == "BAN!!" and true or false
    LoaderMgr:updateFailedList(cowid, banned)
    LoaderMgr:nextDownloadMap(cowid)
  end
  
  local function callback(ret)
    if ret then
      if ret[owid] or isChecker then
        local info
        if ret[owid] then
          info = ret[owid].select or ret[owid].normal
        else
          info = ret.map_info_list and ret.map_info_list[owid]
        end
        if not info then
          nextDownloadMap("NO INFO!!", owid)
          return
        end
        local download_dir = info.dir or ""
        local download_md5 = info.md5 or ""
        local download_node = info.node or "0"
        local black_md5 = info.md5_black or ""
        if info.black == 1 or info.black_stat == 2 or info.open_svr == 4 then
          nextDownloadMap("BAN!!", owid)
          return
        end
        if #download_md5 == 0 then
          nextDownloadMap("Error!!", owid)
          return
        end
        if ret.urls and 0 < #ret.urls then
          local server = LoaderMgr:getDownloadServer(ret.urls[1], download_node)
          local download_url = server .. download_node .. "/" .. download_dir .. "/" .. download_md5
          local taskId = HttpDownloader:downloadHttpFile(download_url, path_zip)
          local task_ = {
            url = download_url,
            callback = nil,
            time = os.time(),
            user_data = nil,
            id = taskId
          }
          ns_http.func.LuaTaskCollect(taskId, task_)
          print("Funk==================>>>", taskId, download_url)
          if 0 < taskId then
            LoaderMgr:updateLoadedList(taskId, owid)
          end
        else
          print("Funk1==================>>>", taskId, download_url)
        end
      else
        nextDownloadMap("Error!!", owid)
      end
    end
  end
  
  ns_http.func.rpc(map_info_url, callback, nil, nil, true)
end

function getUploadHttpURL(owid, uin, server)
  if not owid or not uin then
    return
  end
  local upload_url = ""
  local action = "map_check?act=reportTextBigDataPost"
  local server_url = string.format("http://%s:8050/miniw/", server)
  upload_url = server_url .. action .. "&wid=" .. owid .. "&uin=" .. uin
  upload_url = UrlAddAuth(upload_url)
  local apiid_ = GetClientInfo():GetAppId() or "nil"
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local lang_ = get_game_lang() or "nil"
  local cnty_ = get_game_country() or "nil"
  local params = "ver=" .. ver_ .. "&apiid=" .. apiid_ .. "&lang=" .. lang_ .. "&country=" .. cnty_
  upload_url = upload_url .. "&" .. params
  return upload_url
end

function UploadZipFile(owid, uin, postdata)
  if not owid or not uin then
    return
  end
  
  local function callback(ret)
    if ret then
      print("Ret===========>>>>>>", ret)
    end
  end
  
  local upload_url = getUploadHttpURL(owid, uin)
  ns_http.func.rpc_do_http_post(map_info_url, callback, nil, postdata)
end

function GetWorldMapRecordName(OWName)
  local num = getkv("WorldMapRecordCreateNum") or 0
  local letter = getkv("WorldMapRecordCreateLetter") or 97
  num = num + 1
  if 9999 < num then
    num = 1
    letter = letter + 1
  end
  if 122 < letter then
    letter = 122
  end
  local lter = string.char(letter)
  local name = OWName .. string.upper(lter) .. num
  if CalculateStringWidth(name) > 22 then
    name = string.sub(OWName, 1, 18) .. string.upper(lter) .. num
  end
  setkv("WorldMapRecordCreateNum", num)
  setkv("WorldMapRecordCreateLetter", letter)
  return name
end

function IsArchiveMapCollaborationMode(checkWorldid)
  if _G.ForceUseFriendRoom and utils.env == 1 then
    return _G.ForceUseFriendRoom == 1
  end
  if not ClientCurGame then
    return false
  end
  if MiniBaseManager and MiniBaseManager:isMiniBaseGame() and MiniBaseManager:isAssistModeGame() then
    return true
  end
  local isServerSwitchOn = false
  if ns_version and ns_version.collaborationmodeon == 1 then
    isServerSwitchOn = true
  end
  local isRoomOwner = IsRoomOwner()
  if (isRoomOwner or AccountManager:getMultiPlayer() == 0) and ClientCurGame:isInGame() and not checkWorldid then
    local worldDesc = AccountManager:getCurWorldDesc()
    return isServerSwitchOn and worldDesc ~= nil and worldDesc.owneruin == worldDesc.realowneruin and (worldDesc.open == 0 or worldDesc.open == 2 or worldDesc.open == 1 and (worldDesc.OpenSvr == 0 or worldDesc.OpenSvr == 9))
  else
    local worldId
    if not ClientCurGame:isInGame() then
      if checkWorldid or gCreateRoomWorldID then
        local worldDesc = AccountManager:findWorldDesc(checkWorldid or gCreateRoomWorldID)
        if worldDesc then
          return isServerSwitchOn and worldDesc ~= nil and worldDesc.owneruin == worldDesc.realowneruin and (worldDesc.open == 0 or worldDesc.open == 2 or worldDesc.open == 1 and (worldDesc.OpenSvr == 0 or worldDesc.OpenSvr == 9))
        end
      end
      worldId = t_autojump_service.play_together.worldId
    else
      worldId = WorldMgr:getWorldId()
    end
    return worldId ~= nil and worldId ~= 1 and t_autojump_service.play_together.GuestInCollaborationModeArr[worldId] == true
  end
end

function ShowMapCompressErrorPath(err, errpath)
  DebugUploadMap("\229\156\176\229\155\190\229\173\152\230\161\163\229\142\139\231\188\169\232\167\163\229\142\139\229\164\177\232\180\165\232\183\175\229\190\132\230\152\190\231\164\186 err=", err, ",errpath=", errpath)
  if err == -1002 then
    if string.endswith(errpath, ".chu") or string.endswith(errpath, ".tmp") then
      DebugUploadMap("chunk \230\150\135\228\187\182\232\162\171\229\136\160\233\153\164\228\186\134 invalidPath")
      return
    end
    if ClientCurGame and ClientCurGame:isInGame() then
      return
    end
  elseif err == -1001 then
    if string.endswith(errpath, "upload.zip") or string.endswith(errpath, "upload.rec") then
      DebugUploadMap("upload \230\150\135\228\187\182\232\162\171\229\136\160\233\153\164\228\186\134 invalidPath")
      return
    end
    if ClientCurGame and ClientCurGame:isInGame() then
      return
    end
  end
  errpath = GetS(25798) + errpath + ",code=" + err
  MessageBox(45, errpath)
end

function ResetMapService()
  mapservice.mapInfoCache = {}
  mapservice.searchedMaps = {}
end

function DownloadErrorCallback(errorCode)
  local noMapTips = getglobal("NoneMapFrameTips")
  if noMapTips and noMapTips:IsShown() then
    UpdateNoneMapFrameDownload(-1)
  end
  if getglobal("LoadingFrame"):IsShown() then
    SetEnterGameLoadingState(false)
    if WaitForDownloadAndEnterWorldMap.map then
      WaitForDownloadAndEnterWorldMap.downloadError = true
    end
    local hasFinishLobbyGuide = true
    local guideStepList = GetInst("MiniUIGuideMgr"):GetGuideUnFinishedStepList()
    for i, v in ipairs(guideStepList) do
      if v.SceneId == EGuideScene.Lobby then
        hasFinishLobbyGuide = false
      end
    end
    if hasFinishLobbyGuide then
      OpenRoomFrame()
    end
  end
  if GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame") and GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame"):GetIsTransition() then
    MainMenuStage_Enter()
    GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame"):SetIsTransition(false)
  end
end
