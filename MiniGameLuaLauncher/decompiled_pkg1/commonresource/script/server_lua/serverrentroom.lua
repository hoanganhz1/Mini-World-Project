ns_SRR = {
  rent_config = {},
  room_run_stat = 0,
  last_tick = 0,
  auth_key = "",
  uin = 0,
  room_id = 0,
  password = 0,
  ip = "",
  port = 0,
  wid = 0,
  playernum = 0,
  label = 0,
  owindex = 0,
  player_count = 0,
  member_list = "",
  member_list_last_sync = "",
  member_list_last_sync_time = 0,
  RENT_ROOM_STAT = {
    INIT = 0,
    SERVER_RUNNING = 1,
    SERVER_CLOSE = 2,
    NODE_CALL_STARTING = 11,
    NODE_ROOM_STARTING = 12,
    NODE_DOWNLOAD_MAP = 13,
    NODE_LOAD_MAP = 14,
    NODE_CALL_CLOSING = 21
  },
  member_team_desc = {},
  member_team_clean_tag = ""
}

function RentPrint(...)
  LuaInterface:log(...)
end

function RentRoomInit()
  gFunc_SLOG("call RentRoomInit")
  
  function do_()
    local rent_config_file_ = GetClientInfo():getEnterParam("rent_config")
    ns_SRR.uin = tonumber(GetClientInfo():getEnterParam("account")) or 0
    ns_SRR.room_id = GetClientInfo():getEnterParam("room_id") or 0
    ns_SRR.password = GetClientInfo():getEnterParam("password")
    ns_SRR.ip = GetClientInfo():getEnterParam("ip")
    ns_SRR.port = tonumber(GetClientInfo():getEnterParam("port")) or 0
    ns_SRR.wid = tonumber(GetClientInfo():getEnterParam("toloadmapid")) or 0
    ns_SRR.playernum = tonumber(GetClientInfo():getEnterParam("playernum")) or 0
    ns_SRR.label = tonumber(GetClientInfo():getEnterParam("maptag")) or 0
    ns_SRR.owindex = tonumber(GetClientInfo():getEnterParam("owindex")) or 0
    ns_SRR.cloud_mode = tonumber(GetClientInfo():getEnterParam("cloud_mode"))
    if rent_config_file_ and 0 <= #rent_config_file_ then
      Log("rent_config_file=" .. rent_config_file_ .. ".lua")
      local ff = io.open("devices/" .. rent_config_file_ .. ".lua", "r")
      if ff then
        local s_ = ff:read("*a")
        ff:close()
        local t_ = table_loadstring(s_)
        var_dump(t_)
        if t_ and t_.url then
          ns_SRR.rent_room_url = t_.url
          ns_SRR.auth_key = t_.auth_key
          ns_version.proxy_url = t_.proxy_url
          local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
          local params = {
            op = "room_start",
            cmd = "beats",
            wid = ns_SRR.wid,
            playernum = ns_SRR.playernum,
            ver = ver_,
            port = ns_SRR.port,
            room_run_stat = ns_SRR.RENT_ROOM_STAT.NODE_ROOM_STARTING
          }
          
          local function cb_(ret_)
            var_dump(ret_)
            if ret_ and ret_.ret == 0 then
              gFunc_SLOG("sendRentRoomHeatBeat room_start ok")
              room_start_callback()
            else
              gFunc_SLOG("error: send start to rent_node fail")
            end
          end
          
          ns_SRR.room_run_stat = params.room_run_stat
          sendRentRoomHeatBeat(params, cb_, 0)
        end
      end
    end
    if not ns_version then
      ns_version = {}
    end
    ns_version.s7 = 0
    if PermitsSubSystem or PermitsMgr then
      PermitsCallModuleScript("setSpamPreventionMinutes", 5)
      Log("call setSpamPreventionMinutes=5 ok")
    else
      Log("call setSpamPreventionMinutes=5 fail")
    end
    local cloudServerHostLoad = loadwwwcache("cloudServerInitConst")
    if cloudServerHostLoad then
      cloudServerHostLoad()
    else
      print("loadwwwcache loadpackage cloudServerInitConst error")
    end
  end
  
  local ok, msg = pcall(do_)
  if not ok then
    Log("ERROR " .. msg)
    return 1
  else
    return 0
  end
end

function room_start_callback()
  Log("room_start_callback")
  WorldAuthorityMgr:Init()
end

function getRendServerToken(cmd_)
  local time_ = os.time()
  local token_ = gFunc_getmd5(ns_SRR.uin .. ns_SRR.auth_key .. time_ .. "#" .. cmd_ .. "#")
  local full_auth = "&uin=" .. ns_SRR.uin .. "&time=" .. time_ .. "&token=" .. token_ .. "&room_id=" .. ns_SRR.room_id
  return full_auth
end

function sendRentRoomHeatBeat(pp_, cb_, first_init)
  local url_ = ns_SRR.rent_room_url
  if url_ then
    for k, v in pairs(pp_) do
      url_ = url_ .. "&" .. k .. "=" .. v
    end
    url_ = url_ .. getRendServerToken("beats")
    
    local function rpc_string_raw_cb_(content_)
      local ret_ = safe_string2table(content_)
      if cb_ then
        cb_(ret_)
      end
    end
    
    ns_http.func.rpc_string_raw(url_, rpc_string_raw_cb_)
  end
  if zmqMgr_ and zmqMgr_.HeartbeatToDataServer then
    zmqMgr_:HeartbeatToDataServer(ns_SRR.roomMods or "", ns_SRR.roomUILibs or "", ns_SRR.roomAudioConfig or "", first_init or 1)
  end
end

function __rent_room_keep_alive__(player_count_, player_max_, last_cost_)
  if player_max_ <= 0 then
    player_max_ = ns_SRR.playernum or 0
  end
  
  function do_()
    local data_ = {
      cmd = "beats",
      op = 0,
      room_run_stat = ns_SRR.room_run_stat,
      port = ns_SRR.port,
      player_count = player_count_,
      player_max = player_max_,
      cost_time = last_cost_
    }
    local sync = false
    if ns_SRR.player_count ~= player_count_ then
      sync = true
      print("__rent_room_keep_alive__ count~=")
    else
      if ns_SRR.member_list ~= ns_SRR.member_list_last_sync then
        local function StringSplit2Map(str, delimiter)
          if str == nil or str == "" or delimiter == nil then
            return {}
          end
          local result = {}
          for match in (str .. delimiter):gmatch("(.-)" .. delimiter) do
            result[match] = 1
          end
          return result
        end
        
        local mapNow = StringSplit2Map(ns_SRR.member_list, ",") or {}
        local mapLast = StringSplit2Map(ns_SRR.member_list_last_sync, ",") or {}
        for key, value in pairs(mapNow) do
          if mapLast[key] == 1 then
            mapLast[key] = nil
            mapNow[key] = 0
          else
            print("__rent_room_keep_alive__ content~=")
            sync = true
            break
          end
        end
        if not sync then
          for key, value in pairs(mapLast) do
            print("__rent_room_keep_alive__ content~=")
            sync = true
            break
          end
        end
        if not sync then
          for key, value in pairs(mapNow) do
            if value == 1 then
              print("__rent_room_keep_alive__ content~=")
              sync = true
              break
            end
          end
        end
      end
      if not sync and ns_SRR.member_list_last_sync_time ~= 0 and os.time() - ns_SRR.member_list_last_sync_time >= 600 then
        print("__rent_room_keep_alive__ timeout")
        sync = true
      end
    end
    if sync then
      data_.member_list = ns_SRR.member_list
      ns_SRR.player_count = player_count_
      ns_SRR.member_list_last_sync = ns_SRR.member_list
      ns_SRR.member_list_last_sync_time = os.time()
    end
    sendRentRoomHeatBeat(data_, checkHeatBeatEvent, 0)
  end
  
  local ok, msg = pcall(do_)
  if not ok then
    Log("ERROR " .. msg)
  end
end

function rentLuaEvent(event_, params_)
  Log("call rentLuaEvent " .. event_ .. " = " .. (params_ or "nil"))
  
  function do_()
    if ns_SRR.room_run_stat == 0 then
      return
    end
    if event_ == "member_list" then
      ns_SRR.member_list = params_
      return
    elseif event_ == "begin_load_map" then
      ns_SRR.room_run_stat = ns_SRR.RENT_ROOM_STAT.NODE_LOAD_MAP
    elseif event_ == "begin_download_map" then
      ns_SRR.room_run_stat = ns_SRR.RENT_ROOM_STAT.NODE_DOWNLOAD_MAP
    elseif event_ == "load_map_ok" then
      ns_SRR.room_run_stat = ns_SRR.RENT_ROOM_STAT.SERVER_RUNNING
    elseif event_ == "set_thumbnail" then
      if params_ and 0 < #params_ then
        ns_SRR.thumbnail = params_
      end
      return
    elseif event_ == "set_roomMods" then
      if params_ and 0 < #params_ then
        ns_SRR.roomMods = params_
      end
      return
    elseif event_ == "set_roomUILibs" then
      if params_ and 0 < #params_ then
        ns_SRR.roomUILibs = params_
      end
      return
    elseif event_ == "set_roomAudioConfig" then
      if params_ and 0 < #params_ then
        ns_SRR.roomAudioConfig = params_
      end
      return
    elseif event_ == "new_player" then
      local data_ = {
        cmd = "beats",
        op = "new_player",
        op_uin = params_
      }
      sendRentRoomHeatBeat(data_, check_new_player, 0)
    elseif event_ == "room_info" then
      local data_ = {cmd = "beats", op = "room_info"}
      sendRentRoomHeatBeat(data_, checkHeatBeatEvent, 0)
      return
    elseif event_ == "room_init_ok" then
      local data_ = {
        cmd = "beats",
        op = "room_init_ok",
        room_run_stat = ns_SRR.room_run_stat
      }
      sendRentRoomHeatBeat(data_, checkHeatBeatEvent, 1)
      return
    else
      Log("error event")
      return
    end
    local data_ = {
      cmd = "beats",
      op = "stat",
      room_run_stat = ns_SRR.room_run_stat
    }
    sendRentRoomHeatBeat(data_, checkHeatBeatEvent, 0)
  end
  
  local ok, msg = pcall(do_)
  if not ok then
    Log("ERROR " .. msg)
  end
end

function rentGetRoomExInfoCfg()
  local funcMap = {
    maxPlayerNum = {
      Get = "getMaxPlayerNum",
      Set = "setMaxPlayerNum",
      valueType = "number"
    },
    publicType = {
      Get = "getPublicType",
      Set = "setPublicType",
      valueType = "number"
    },
    canTrace = {
      Get = "getCanTrace",
      Set = "setCanTrace",
      valueType = "number"
    },
    hostPassword = {
      Set = "setHostPassword",
      Get = "getHostPassword",
      valueType = "string",
      onlyHost = true
    },
    maxPlayerSetLimit = {
      Get = "getCurGameMaxPlayerSetLimit",
      valueType = "number",
      defaultValue = 1
    }
  }
  return funcMap
end

function handleRentCloudRoomInfoChangedNotify(content)
  if not (PlatformUtility:isPureServer() and content) or not ClientCurGame then
    return
  end
  local senderUin = tonumber(content.player_uin)
  if senderUin ~= ClientCurGame:getHostUin() then
    return
  end
  if GetClientInfo().isPersonalCloudServer and GetClientInfo():isPersonalCloudServer() then
    local funcMap = rentGetRoomExInfoCfg()
    for key, value in pairs(content) do
      if funcMap[key] then
        local propertyCfg = funcMap[key]
        if propertyCfg.valueType == type(value) and ClientCurGame[propertyCfg.Set] then
          ClientCurGame[propertyCfg.Set](ClientCurGame, value)
        end
      end
    end
    if zmqMgr_ and zmqMgr_.NotifyPersonalCloudServerConfigChange then
      zmqMgr_:NotifyPersonalCloudServerConfigChange(senderUin, 0)
    end
    rentNotifyRoomExInfoToPlayer(nil, {
      chatMsgId = content.chatMsgId
    })
  end
end

function rentPlayerEnterWorld(uin)
  if GetClientInfo().isPersonalCloudServer and GetClientInfo():isPersonalCloudServer() then
    rentNotifyRoomExInfoToPlayer(uin, {Is_Player_Enter = true})
  end
  rentNotifyMemberTeamDescPlayer(uin)
end

function rentNotifyRoomExInfoToPlayer(playerUin, tb)
  local content = {}
  local hostContent = {}
  local funcMap = rentGetRoomExInfoCfg()
  tbt = tb or {}
  for key, value in pairs(tb) do
    content[key] = value
  end
  playerUin = tonumber(playerUin)
  local isHostUin = ClientCurGame:getHostUin() == playerUin
  for key, propertyCfg in pairs(funcMap) do
    if isHostUin or not propertyCfg.onlyHost then
      if ClientCurGame[propertyCfg.Get] then
        content[key] = ClientCurGame[propertyCfg.Get](ClientCurGame)
      else
        content[key] = propertyCfg.defaultValue
      end
    elseif ClientCurGame[propertyCfg.Get] then
      hostContent[key] = ClientCurGame[propertyCfg.Get](ClientCurGame)
    else
      hostContent[key] = propertyCfg.defaultValue
    end
  end
  if not SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_CLOUD_ROOM_INFO_CHANGED_TOCLIENT then
    return
  end
  if isHostUin then
    SandboxLuaMsg.sendToClient(playerUin, SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_CLOUD_ROOM_INFO_CHANGED_TOCLIENT, content)
  elseif playerUin then
    SandboxLuaMsg.sendToClient(playerUin, SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_CLOUD_ROOM_INFO_CHANGED_TOCLIENT, content)
  else
    SandboxLuaMsg.sendBroadCast(SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_CLOUD_ROOM_INFO_CHANGED_TOCLIENT, content)
    if next(hostContent) then
      SandboxLuaMsg.sendToClient(ClientCurGame:getHostUin(), SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_CLOUD_ROOM_INFO_CHANGED_TOCLIENT, hostContent)
    end
  end
end

function handleRentCloudMemberTeamDescNotify(content)
  if not (PlatformUtility:isPureServer() and content) or not ClientCurGame then
    return
  end
  local senderUin = tonumber(content.player_uin)
  content.player_uin = nil
  if content.id and content.leader == senderUin and senderUin then
    ns_SRR.member_team_desc[tostring(senderUin)] = content
  else
    ns_SRR.member_team_desc[tostring(senderUin)] = nil
  end
  rentNotifyMemberTeamDescPlayer(nil)
end

function rentNotifyMemberTeamDescPlayer(playerUin)
  if ns_SRR.member_team_clean_tag ~= ns_SRR.member_list then
    ns_SRR.member_team_clean_tag = ns_SRR.member_list
    local temp = {}
    if "string" == type(ns_SRR.member_list) then
      local function StringSplit2Map(str, delimiter)
        if str == nil or str == "" or delimiter == nil then
          return {}
        end
        local result = {}
        for match in (str .. delimiter):gmatch("(.-)" .. delimiter) do
          match = tonumber(match)
          if match then
            result[match] = 1
          end
        end
        return result
      end
      
      local members = StringSplit2Map(ns_SRR.member_list, ",") or {}
      for uinStr, value in pairs(ns_SRR.member_team_desc) do
        if members[tonumber(uinStr)] then
          temp[uinStr] = value
        end
      end
    end
    ns_SRR.member_team_desc = temp
  end
  local content = {
    memberTeams = ns_SRR.member_team_desc
  }
  if playerUin then
    SandboxLuaMsg.sendToClient(playerUin, SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_CLOUD_NOTFIY_MEMBER_TEAM_DESC_TOCLIENT, content)
  else
    SandboxLuaMsg.sendBroadCast(SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_CLOUD_NOTFIY_MEMBER_TEAM_DESC_TOCLIENT, content)
  end
end

function __handle_SIGUSR2__()
  Log("__handle_SIGUSR2__")
  
  function do_()
    local data_ = {
      cmd = "beats",
      op = "room_SIGUSR2",
      room_run_stat = ns_SRR.room_run_stat
    }
    sendRentRoomHeatBeat(data_, checkHeatBeatEvent, 0)
  end
  
  local ok, msg = pcall(do_)
  if not ok then
    Log("ERROR " .. msg)
  end
end

g_PlayersKickRemain = 0

function decrease_kicking_player_number(uin)
  g_PlayersKickRemain = g_PlayersKickRemain - 1
end

function __handle_autoexit__()
  Log("__handle_autoexit__")
  if zmqMgr_ and zmqMgr_.HeartbeatToDataServer then
    zmqMgr_:SendExitToDataServer()
  end
  g_PlayersKickRemain = WorldMgr and WorldMgr:getAllPlayersNum() or 0
  AccountManager:requestRoomKickAll(true)
  threadpool:work(function()
    for i = 1, 10 do
      if g_PlayersKickRemain <= 0 then
        break
      end
      Log("wait player leave room, remain=" .. g_PlayersKickRemain)
      threadpool:wait(0.5)
    end
    GetClientGameManagerPtr():gotoGame("exit")
  end)
end

function check_new_player(ret_)
  if type(ret_) == "table" and ret_.op_uin and ret_.op == "kick_member" then
    RentKickPlayer(ret_.op_uin, 0, CS_AUTHORITY_ROOM_OWNER)
  end
end

function checkHeatBeatEvent(ret_)
  Log("checkHeatBeatEvent")
  
  function do_()
    if type(ret_) == "table" then
      var_dump(ret_)
      if ret_.event then
        if ret_.event.op == "kick_member" then
          Log("kick_member=" .. (ret_.event.op_uin or "nil"))
          AccountManager:sendToClientKickInfo(ret_.event.cause, ret_.event.op_uin)
        elseif ret_.event.op == "kick_member2" then
          Log("event kick_member2")
          RentKickPlayer(ret_.event.op_uin, 0, CS_AUTHORITY_ROOM_OWNER)
        elseif ret_.event.op == "kick_all" then
          Log("event kick_all")
          AccountManager:requestRoomKickAll()
        elseif ret_.event.op == "info_changed" then
          if ret_.event.password then
            GetGameInfo():SetRentPassword(ret_.event.password or "")
          elseif ret_.event.notice then
            local notice = {
              notice = ret_.event.notice,
              name = ret_.event.pub_name,
              uin = ret_.event.pub_uin,
              room_name = ret_.event.room_name,
              time = ret_.event.pub_time
            }
            Log("notice info_changed")
            print(ret_.event)
            RentUpdateNotice(notice)
          elseif ret_.event.BlackPlayer then
            UpdateRentBlacklist(ret_.event)
          end
        elseif ret_.event.friend_interact then
          PermitsCallModuleScript("friend_interact", ret_.event.friend_interact == 1)
        elseif ret_.event.op == "master_change" then
          UpdateRentMasterPlayerList(ret_.event)
        elseif ret_.event.op == "close" then
          Log("gotoGame exit")
          __handle_autoexit__()
        elseif ret_.event.op == "none" then
          Log("gotoGame none")
          GetClientGameManagerPtr():gotoGame("none")
        elseif ret_.event.op == "close_count_down" then
          local sec = ret_.event.sec
          local reason = ret_.event.reason
          Log("close_count_downt, sec:" .. sec or "nil")
          Log("close_count_downt, reason:" .. reason or "nil")
          WorldMgr:NoticeRentStatusTime(reason, sec or 0)
        else
          Log("error_op, ignore")
        end
      end
    end
  end
  
  local ok, msg = pcall(do_)
  if not ok then
    Log("ERROR " .. msg)
  end
end

function TeleportRegisterSendToClient(uin, type, msg)
  if type == "room_info" then
    local telContent = {
      ret = 0,
      type = "teleport_register",
      mapinfo = json2table(msg)
    }
    SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.GLOBAL.MULTI_MAP_TELEPORT_TOCLIENT, telContent)
  else
    SandboxLuaMsg.sendToClient(uin, _G.SANDBOX_LUAMSG_NAME.CLOUD.TELEPORT_REGISTER_TOCLIENT, json2table(msg))
  end
end
