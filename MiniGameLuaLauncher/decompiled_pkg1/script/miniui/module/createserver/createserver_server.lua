local CreateServer_Server = Class("CreateServer_Server")
local instance

function CreateServer_Server:GetInst()
  if instance == nil then
    instance = ClassList.CreateServer_Server.instance()
  end
  return instance
end

function CreateServer_Server:ReqServerRoomList(call_back)
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=getUinRoomListExt&ext=1&op_uin=" .. AccountManager:getUin() .. "&" .. http_getS1Map(true)
    ns_http.func.rpc(url, call_back, nil, nil, true)
  end
end

function CreateServer_Server:ReqCreateRoom(param, call_back)
  local rent_server = GetRentServerByCountryCode()
  if rent_server and param then
    local paramStr = ""
    for k, v in pairs(param) do
      paramStr = paramStr .. k .. "=" .. v .. "&"
    end
    local url = rent_server .. "/miniw/rent_server?act=create_room&ext=1&" .. paramStr .. http_getS1Map(true) .. "&rent_section=" .. GetCloudServerZone()
    ns_http.func.rpc(url, call_back, nil, nil, true)
  end
end

function CreateServer_Server:ReqEnterCloudServerRoom(uin, roomid, password, userdata, callback)
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=enter_room&ext=1&room_uin=" .. uin .. "&room_id=" .. roomid .. "&password=" .. password .. "&" .. http_getS1Map(true)
    ns_http.func.rpc(url, callback, userdata, nil, true)
  end
end

function CreateServer_Server:ReqSettingRoom(roomId, param, call_back)
  local rent_server = GetRentServerByCountryCode()
  if rent_server and param then
    local paramStr = ""
    for k, v in pairs(param) do
      paramStr = paramStr .. k .. "=" .. v .. "&"
    end
    local url = rent_server .. "/miniw/rent_server?act=setting_room&ext=1&room_id=" .. roomId .. "&op=info&" .. paramStr .. "&pub_name=" .. gFunc_urlEscape(AccountManager:getNickName()) .. "&rent_section=" .. GetCloudServerZone()
    url = url .. "&" .. http_getRealNameMobileSum("info" .. paramStr) .. "&" .. http_getS1Map(true)
    ns_http.func.rpc(url, call_back, nil, nil, true)
  end
end

function CreateServer_Server:ReqCloseCloudServer(roomid, callback)
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=setting_room&op=info&stat=0&ext=1&room_id=" .. roomid .. "&" .. http_getS1Map(true)
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
end

function CreateServer_Server:ReqCleanupRoom(roomid, callback)
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=setting_room&op=cleanup_room&ext=1&room_id=" .. roomid .. "&" .. http_getS1Map(true)
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
end

function CreateServer_Server:ReqCloudServerArchiveOperate(roomid, param, callback)
  local rent_server = GetRentServerByCountryCode()
  if rent_server and param then
    local paramStr = ""
    for k, v in pairs(param) do
      paramStr = paramStr .. k .. "=" .. v .. "&"
    end
    local url = rent_server .. "/miniw/rent_server?act=setting_room&ext=1&room_id=" .. roomid .. "&" .. paramStr .. http_getS1Map(true)
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
end

function CreateServer_Server:ReqAllPlayerList(roomId, callback, without_recent, room_uin)
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local recent_param = "&recent=1"
    if without_recent == true then
      recent_param = ""
    end
    local room_uin_param = ""
    if room_uin ~= nil then
      room_uin_param = "&room_uin=" .. room_uin
    end
    local url = rent_server .. "/miniw/rent_server?act=getWbList&ext=1&room_id=" .. roomId .. recent_param .. room_uin_param .. "&" .. http_getS1Map(true)
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
end

function CreateServer_Server:ReqPlayerProfile(uins, isBatch, callback)
  if uins == nil then
    return
  end
  local uinlist = ""
  if type(uins) == "table" then
    uinlist = table.concat(uins, ",")
  else
    uinlist = uins
  end
  local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&ext=1&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(true)
  if isBatch then
    ns_http.func.rpc(url, callback, nil, nil, true)
  else
    while not ns_http do
      threadpool:wait(0)
    end
    local timeout = config and config.timeout or 30
    local seq = gen_gid()
    ns_http.func.rpc(url, function(ret)
      threadpool:notify(seq, ErrorCode.OK, ret)
    end, nil, nil, true)
    return threadpool:wait(seq, timeout)
  end
end

function CreateServer_Server:ReqServerSetMasterPlayer(roomId, op_uin, level, callback, data, isCancel)
  if op_uin == nil or level == nil then
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local param = "&op_uin=" .. op_uin
    param = param .. "&level=" + level
    if isCancel then
      param = param + "&cancel=1"
    end
    local url = rent_server .. "/miniw/rent_server?act=addMasterPlayer&ext=1&room_id=" .. roomId
    url = url .. param .. "&" .. http_getS1Map(true)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CreateServer_Server:ReqServerAddBlackPlayer(roomId, uin, isCancel, callback, data, room_uin)
  if uin == nil or uin == AccountManager:getUin() then
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=addBlackPlayer&ext=1&room_id=" .. roomId .. "&op_uin=" .. uin
    if isCancel then
      url = url .. "&cancel=1"
    end
    if room_uin ~= nil then
      url = url .. "&room_uin=" .. room_uin
    end
    url = url .. "&" .. http_getS1Map(true)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CreateServer_Server:ReqServerAddWhitePlayer(roomId, uin, isCancel, callback, data)
  if uin == nil or uin == AccountManager:getUin() then
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=addWhitePlayer&ext=1&room_id=" .. roomId .. "&op_uin=" .. uin
    if isCancel then
      url = url .. "&cancel=1"
    end
    url = url .. "&" .. http_getS1Map(true)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CreateServer_Server:ReqCleanPlayerList(type, roomId, callback, data)
  if type ~= 2 and type ~= 3 then
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local param = ""
    if type == 2 then
      param = "&w=1"
    elseif type == 3 then
      param = "&b=1"
    end
    local url = rent_server .. "/miniw/rent_server?act=cleanWbList&ext=1&room_id=" .. roomId
    url = url .. param .. "&" .. http_getS1Map(true)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CreateServer_Server:ReqCleanMasterPlayerList(type, roomId, callback, data)
  if type ~= 4 and type ~= 5 then
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local param = ""
    if type == 4 then
      param = "&m1=1"
    elseif type == 5 then
      param = "&m2=1"
    end
    local url = rent_server .. "/miniw/rent_server?act=cleanMasterPlayer&ext=1&room_id=" .. roomId
    url = url .. param .. "&" .. http_getS1Map(true)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end
