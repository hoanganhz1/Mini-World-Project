local IsOpeningRoom = false
local IsUploadingRooms = {
  Thumb = false,
  Mods = false,
  Intros = false,
  UILibs = false,
  AudioConfig = false
}
local OpeningRoomModUrl, OpeningRoomWorldDesc, OpeningRoomUILibsUrl, OpeningRoomAudioConfigUrl
local CurUploadingIntroUrl = ""

function GetCurUploadingIntroUrl()
  return CurUploadingIntroUrl
end

function Log(str)
  LuaInterface:log(str)
end

function HttpProgress(arg1)
  collectgarbage("setstepmul", 200)
  collectgarbage("step")
  if arg1 == "GE_HTTP_DOWNLOAD_PROGRESS" then
    ns_http.func.handleHttpDownloadprogress()
  elseif arg1 == "GE_HTTP_UPLOADFILE_PROGRESS" then
    ns_http.func.handleHttpUploadFileProgress()
  else
    Log("ERROR: unknown event:" .. (arg1 or "nil"))
  end
end

function ReqMapConfigByServer(owid)
  local url = mapservice.getserver() .. "/miniw/map/?act=get_map_config"
  url = UrlAddAuth(url)
  gFunc_SLOG("ReqMapConfigByServer owid:" .. tostring(owid) .. " url:" .. url)
  ns_http.func.rpc(url, RespMapConfigByServer, owid, nil, true)
end

function RespMapConfigByServer(ret, owid)
  gFunc_SLOG("RespMapConfigByServer owid:" .. tostring(owid) .. " ret:" .. tostring(ret))
  if CheckHttpRpcRet(ret, true) == false then
    GetClientInfo():setStartingRoom(false)
    ReportServerError("start_failed", "RespMapConfigByServer CheckHttpRpcRet false")
    return
  end
  if ret.urls then
    SetMapServers(ret.urls)
  end
  if owid ~= "" then
    ReqOneMapInfo(owid)
  else
    if ns_SRR and ns_SRR.cloud_mode == 1 then
      local toloadmapid_ = tonumber(GetClientInfo():getEnterParam("toloadmapid")) or 0
      ReqOneMapInfoForCloudMode(toloadmapid_)
    end
    OpenRoomOnPermissionStep1(0)
  end
end

local function CloudModeRespMapInfo(ret, data)
  local ret_ = JSON:decode(ret)
  if ret_ then
    if ret_.code ~= 0 then
      GetClientInfo():setStartingRoom(false)
      ReportServerError("start_failed", "RespMapInfoByServer maps empty")
      return
    end
    data.cloud_mode_url = ret_.download_url
    data.cm_url = ret_.cm_url
    data.map_md5 = ret_.map_md5
    data.mod_url = ret_.mod_url
    data.ui_url = ret_.ui_url
    gFunc_SLOG("CloudModeRespMapInfo url:" .. FormatPrint(2, ret_, "ret_"))
    if rentLuaEvent then
      rentLuaEvent("begin_download_map")
    end
    gFunc_SLOG("CloudModeRespMapInfo call CSOWorld:DownloadMap")
    CSOWorld:DownloadMap(data)
  else
    gFunc_SLOG("[FATAL]CloudModeRespMapInfo ret_ err!!! server cant start!!! ret:" .. tostring(ret) .. " ret_:" .. tostring(ret_))
  end
end

function RespMapInfoByServer(maps)
  if maps == nil or table.getn(maps) == 0 then
    GetClientInfo():setStartingRoom(false)
    ReportServerError("start_failed", "RespMapInfoByServer maps empty")
    return
  end
  if ns_SRR and ns_SRR.cloud_mode == 1 and zmqMgr_ and zmqMgr_.GetServiceAddr then
    local map = maps[1]
    local server_url = mapservice.thumbnailServers[1]
    local url = ""
    local translate_ = ""
    if server_url and ServerUrlReplaceNode and zmqMgr_.SetMapInfo then
      url = ServerUrlReplaceNode(server_url, map.download_node) .. tostring(map.download_node) .. "/" .. map.download_dir .. "/" .. map.download_thumb_md5 .. ".png"
    end
    if map.translate and type(map.translate) == "table" then
      translate_ = table2json(map.translate)
    end
    if zmqMgr_.SetMapInfo then
      zmqMgr_:SetMapInfo(map.label, map.worldtype, url, map.author_uin, translate_, tostring(map.share_version) or "", tostring(map.name) or "")
    end
    local mapserverUrl = getCloudMapServerAddr()
    if mapserverUrl then
      local url = mapserverUrl .. "/v1/map/get?aid=" .. maps[1].owid
      gFunc_SLOG("RespMapInfoByServer use cloud map server url:" .. url)
      ns_http.func.rpc_string_raw(url, CloudModeRespMapInfo, maps[1])
      return
    end
  end
  if rentLuaEvent then
    rentLuaEvent("begin_download_map")
  end
  local map = maps[1]
  gFunc_SLOG("RespMapInfoByServer call CSOWorld:DownloadMap")
  CSOWorld:DownloadMap(map)
end

function ReqOneMapInfo(owid)
  gFunc_SLOG("ReqOneMapInfo " .. tostring(owid))
  ReqMapInfo({owid}, RespMapInfoByServer)
end

function RespMapInfoByServerForCloudMode(maps)
  if maps == nil or table.getn(maps) == 0 then
    ReportServerError("start_failed", "RespMapInfoByServerForCloudMode maps empty")
    return
  end
  if ns_SRR and ns_SRR.cloud_mode == 1 and zmqMgr_ and zmqMgr_.GetServiceAddr then
    local map = maps[1]
    local server_url = mapservice.thumbnailServers[1]
    local url = ""
    local translate_ = ""
    if server_url and ServerUrlReplaceNode and zmqMgr_.SetMapInfo then
      url = ServerUrlReplaceNode(server_url, map.download_node) .. tostring(map.download_node) .. "/" .. map.download_dir .. "/" .. map.download_thumb_md5 .. ".png"
    end
    if map.translate and type(map.translate) == "table" then
      translate_ = table2json(map.translate)
    end
    if zmqMgr_.SetMapInfo then
      zmqMgr_:SetMapInfo(map.label, map.worldtype, url, map.author_uin, translate_, tostring(map.share_version) or "", tostring(map.name) or "")
    end
  end
end

function ReqOneMapInfoForCloudMode(owid)
  gFunc_SLOG("ReqOneMapInfoForCloudMode " .. tostring(owid))
  ReqMapInfo({owid}, RespMapInfoByServerForCloudMode)
end

function OpenRoomOnPermissionStep1(index)
  gFunc_SLOG("OpenRoomOnPermissionStep1")
  AccountManager:loginRoomServer(false)
end

function OpenRoomOnPermissionStep2(arg1)
  gFunc_SLOG("OpenRoomOnPermissionStep2")
  IsOpeningRoom = true
  local num = AccountManager:getMyWorldList():getNumWorld()
  local toloadmapid_ = tonumber(GetClientInfo():getEnterParam("toloadmapid")) or 0
  for i = 1, num do
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
    if worldInfo and worldInfo.fromowid then
      Log("worldInfo.worldid=" .. worldInfo.worldid)
      Log("worldInfo.fromowid=" .. worldInfo.fromowid)
    end
    Log("vs toloadmapid=" .. toloadmapid_)
    if worldInfo and (worldInfo.fromowid == toloadmapid_ or worldInfo.worldid == toloadmapid_) then
      OpeningRoomWorldDesc = worldInfo
      for k, v in pairs(IsUploadingRooms) do
        IsUploadingRooms[k] = true
      end
      gFunc_SLOG("start upload room mods")
      AccountManager:uploadRoomThumbnail(worldInfo.worldid)
      AccountManager:uploadRoomMods(worldInfo.worldid)
      AccountManager:uploadRoomIntros(worldInfo.worldid)
      AccountManager:uploadRoomUILibs(worldInfo.worldid)
      threadpool:work(function()
        _G.SSMgrAssets:UploadRoomAssetsConfig(worldInfo.worldid, worldInfo.fromowid, worldInfo.realowneruin)
      end)
      return
    end
  end
  GetClientInfo():setStartingRoom(false)
  ReportServerError("start_failed", "OpenRoomOnPermissionStep2 err")
end

function CheckOpenRoomFinish()
  local finish = true
  for _, v in pairs(IsUploadingRooms) do
    if v then
      finish = false
    end
  end
  return finish
end

function onRoomThumbnailUploaded()
  gFunc_SLOG("onRoomThumbnailUploaded")
  IsUploadingRooms.Thumb = false
  if CheckOpenRoomFinish() then
    OnOpenRoomFinish()
  end
end

function onRoomModsUploaded(result, downloadurl)
  gFunc_SLOG("onRoomModsUploaded ret:" .. result .. " url:" .. downloadurl)
  IsUploadingRooms.Mods = false
  OpeningRoomModUrl = downloadurl
  if result ~= 0 then
    OnOpenRoomFailed()
    return
  end
  if CheckOpenRoomFinish() then
    OnOpenRoomFinish()
  end
end

function onRoomIntrosUploaded(result, downloadurl)
  gFunc_SLOG("onRoomIntrosUploaded ret:" .. result .. " url:" .. downloadurl)
  IsUploadingRooms.Intros = false
  CurUploadingIntroUrl = downloadurl
  if CheckOpenRoomFinish() then
    OnOpenRoomFinish()
  end
end

function onRoomUILibsUploaded(result, downloadurl)
  gFunc_SLOG("onRoomUILibsUploaded ret:" .. result .. " url:" .. downloadurl)
  IsUploadingRooms.UILibs = false
  OpeningRoomUILibsUrl = downloadurl
  if result ~= 0 then
    OnOpenRoomFailed()
    return
  end
  if CheckOpenRoomFinish() then
    OnOpenRoomFinish()
  end
end

function onRoomAudioConfigUploaded(result, downloadurl)
  gFunc_SLOG("onRoomAudioConfigUploaded ret:" .. result .. " url:" .. downloadurl)
  IsUploadingRooms.AudioConfig = false
  OpeningRoomAudioConfigUrl = downloadurl
  if result ~= 0 then
    OnOpenRoomFailed()
  end
  if CheckOpenRoomFinish() then
    OnOpenRoomFinish()
  end
end

local t_RoomTypeInfo = GetInst("MapKindMgr"):GetMapKinds(1, 1)

function OnOpenRoomFinish()
  gFunc_SLOG("OnOpenRoomFinish")
  local worldInfo = OpeningRoomWorldDesc
  local t_extra = {}
  local creattype = 2
  if GetClientInfo():getEnterParam("maptag") ~= "" then
    creattype = tonumber(GetClientInfo():getEnterParam("maptag"))
    if t_RoomTypeInfo[creattype] then
      t_extra.autoTag = DefMgr:getStringDef(t_RoomTypeInfo[creattype].nameId)
    else
      Log("error: maptag(label) error")
    end
  else
    t_extra.autoTag = DefMgr:getStringDef(t_RoomTypeInfo[2].nameId)
  end
  local curVersion = GetClientInfo():GetClientVersion()
  t_extra.version = GetClientInfo():clientVersionToStr(curVersion)
  local vipinfo = AccountManager:getAccountData():getVipInfo()
  if vipinfo then
    t_extra.vipType = vipinfo.vipType
    t_extra.vipLevel = vipinfo.vipLevel
    t_extra.vipExp = vipinfo.vipExp
  end
  t_extra.modUuids = {}
  local loadmodflags = LuaInterface:band(LMF_Default, LuaInterface:bnot(LMF_ParseComponents))
  ModMgr:loadWorldMods(worldInfo.worldid, loadmodflags)
  for i = 0, ModMgr:getMapModCount() - 1 do
    local moddesc = ModMgr:getMapModDescByIndex(i)
    if moddesc.modtype == 1 then
      t_extra.modUuids = {
        moddesc.uuid
      }
    end
  end
  t_extra.modurl = OpeningRoomModUrl
  t_extra.uilibsurl = OpeningRoomUILibsUrl
  if 0 < worldInfo.translate_supportlang - math.pow(2, get_game_lang()) then
    t_extra.translate_supportlang = worldInfo.translate_supportlang
  end
  t_extra.translate_sourcelang = worldInfo.translate_sourcelang
  t_extra.audioconfigurl = OpeningRoomAudioConfigUrl
  local editorSceneSwitch = worldInfo.editorSceneSwitch or 0
  t_extra.editorSceneSwitch = editorSceneSwitch
  if zmqMgr_ and zmqMgr_.GetMapTranslate then
    t_extra.translate = zmqMgr_:GetMapTranslate()
    Log("translate = " .. t_extra.translate)
  end
  local text = JSON:encode(t_extra)
  local playernum = 40
  if GetClientInfo():getEnterParam("playernum") ~= "" then
    playernum = tonumber(GetClientInfo():getEnterParam("playernum"))
  end
  local password = ""
  if GetClientInfo():getEnterParam("password") ~= "" then
    password = GetClientInfo():getEnterParam("password")
  end
  GetClientInfo():setStartingRoom(false)
  if get_game_lang() == 1 then
    AccountManager:createRoom(worldInfo.worldtype, worldInfo.worldname, playernum, password, "#GPublic server room is being tested, if you encounter problems.Please report in feedback.(This map is provided by UID:" .. worldInfo.realowneruin .. ")", text, creattype, 2, false)
  else
    AccountManager:createRoom(worldInfo.worldtype, worldInfo.worldname, playernum, password, "#G\230\181\139\232\175\149\233\152\182\230\174\181\239\188\140\233\129\135\229\136\176\233\151\174\233\162\152\229\143\175\229\156\168\232\174\190\231\189\174\231\149\140\233\157\162\229\143\141\233\166\136.(\230\156\172\229\155\190\231\148\177\232\191\183\228\189\160\229\143\183:" .. worldInfo.realowneruin .. "\228\184\138\228\188\160\229\136\134\228\186\171)", text, creattype, 2, false)
  end
  WWW_file_role_skill_config()
  if get_game_env() >= 10 and TranslateMgr then
    TranslateMgr:setIsCreateRoom(true)
  end
  if not AccountManager:requestEnterWorld(worldInfo.worldid, true) then
    IsOpeningRoom = false
    return
  end
  if rentLuaEvent then
    rentLuaEvent("load_map_ok")
  end
  SetAllDisableItemPermits(true)
end

function OnOpenRoomFailed()
  IsOpeningRoom = false
end

function SetAllDisableItemPermits(state)
  Log("SetAllDisableItemPermits")
  for i = 1, #g_DangerItemsForBan do
    PermitsCallModuleScript("banItem", g_DangerItemsForBan[i], state)
  end
end

function MiniTownResponeTalk(uin, target_npc_id, content, client_request_id)
  print("MiniTownResponeTalk uin=" .. uin .. " target_npc_id=" .. target_npc_id .. " content=" .. content)
  local tab = {
    id = target_npc_id,
    request_id = client_request_id,
    content = {content},
    error_code = 0
  }
  SandboxLuaMsg.sendToClient(uin, SANDBOX_LUAMSG_NAME.GLOBAL.SYNC_NPC_AI_TALK_SEND_MESSAGE_RESPONE, tab)
end

function MiniTownResponeFailed(uin, client_request_id, error_code)
  print("MiniTownResponeFailed uin=" .. uin .. " client_request_id=" .. client_request_id .. " error_code=" .. error_code)
  local tab = {
    request_id = client_request_id,
    error_code = error_code,
    id = 0,
    content = {}
  }
  SandboxLuaMsg.sendToClient(uin, SANDBOX_LUAMSG_NAME.GLOBAL.SYNC_NPC_AI_TALK_SEND_MESSAGE_RESPONE, tab)
end

function MiniTownResponeHistoryTalk(uin, target_npc_id, contents_string)
  print("MiniTownResponeHistoryTalk uin=" .. uin .. " target_npc_id=" .. target_npc_id .. " contents_string=" .. contents_string)
  local ok, contents_arr = pcall(JSON.decode, JSON, contents_string)
  if not ok then
    Log("MiniTownResponeHistoryTalk parse failed :" .. contents_string)
    return
  end
  local tab = {id = target_npc_id, content = contents_arr}
  SandboxLuaMsg.sendToClient(uin, SANDBOX_LUAMSG_NAME.GLOBAL.SYNC_NPC_AI_TALK_GET_MESSAGE_RESPONE, tab)
end

function MsgBusNotice(id, contents_string)
  print("MsgBusNotice " .. contents_string)
  local tab = {
    id = id,
    content = "" .. contents_string
  }
  SandboxLuaMsg.sendBroadCast(SANDBOX_LUAMSG_NAME.GLOBAL.SYNC_CLOUD_ANNOUNCEMENT, tab)
end

function ReqAddRobot(robotId, teamId, roomId, mapid)
  local baseUrl = GetInst("RoomService"):GetQuickupRentBaseUrl()
  local url = baseUrl .. "v2/room/get"
  local append = {
    aid = mapid,
    uin = robotId,
    team_id = teamId,
    room_id = roomId,
    scene = enum_scene.StudioRobot,
    appid = enum_appid.Mini
  }
  local postStr = GetInst("RoomService"):GetAppendQuickupPostData(append)
  MiniLog("ReqAddRobot postStr", postStr)
  threadpool:work(function()
    local gid = gen_gid()
    local retTable
    
    local function callback(call_ret)
      retTable = json2table(call_ret)
      threadpool:notify(gid)
    end
    
    local timeout = 10
    ns_http.func.rpc_do_http_post_custom_timeout(url, callback, nil, postStr, nil, timeout)
    threadpool:wait(gid, timeout)
    if zmqMgr_ and zmqMgr_.OnAddRobotRet then
      success = retTable and retTable.code == 0 or false
      if retTable then
        MiniLog("ReqAddRobot OnAddRobotRet ", FormatPrint(2, retTable))
      end
      zmqMgr_:OnAddRobotRet(success, robotId, teamId)
    else
      MiniLog("ReqAddRobot no OnAddRobotRet func")
    end
  end)
end
