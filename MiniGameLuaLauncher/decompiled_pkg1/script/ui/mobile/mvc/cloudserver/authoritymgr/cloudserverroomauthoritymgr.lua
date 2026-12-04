CloudServerRoomAuthorityMgr = {
  LoadedCache = false,
  bAuthorityCacheChanged = false,
  AuthorityCache = {},
  CurrentKey = ""
}
CloudServerNetMgr = {}

function CloudServerRoomAuthorityMgr:ShowManagementView(roomId, type, key, cannotBackup, info, index)
  if roomId == nil or type == nil then
    return
  end
  local params = {
    key = key,
    player_count = info == nil and 0 or info.player_count
  }
  GetInst("UIManager"):Open("CloudServerManagement", params)
  GetInst("UIManager"):GetCtrl("CloudServerManagement"):SetRoomId(roomId)
  GetInst("UIManager"):GetCtrl("CloudServerManagement"):SetRoomInfo(key)
  GetInst("UIManager"):GetCtrl("CloudServerManagement"):ShowManagement(type)
  GetInst("UIManager"):GetCtrl("CloudServerManagement"):SetBackupBtnState(not cannotBackup)
  GetInst("UIManager"):GetCtrl("CloudServerManagement"):SetRoomPartCellIndex(index)
end

function CloudServerRoomAuthorityMgr:MgrPanelJump(level)
  if level == nil or type(level) ~= "number" or level <= 0 then
    return
  end
  if HasUIFrame("CloudServerManagement") and HasUIFrame("CloudServerPlayer") and HasUIFrame("CloudServerArchive") then
    local mgr_main = getglobal("CloudServerManagement")
    local mgr_player = getglobal("CloudServerPlayer")
    local mgr_archive = getglobal("CloudServerArchive")
    if mgr_main:IsShown() == false then
      return
    end
    mgr_main:SetFrameLevel(level - 5)
    mgr_player:SetFrameLevel(level)
    mgr_archive:SetFrameLevel(level)
  end
end

function CloudServerRoomAuthorityMgr:LoadCache()
  if CloudServerRoomAuthorityMgr.LoadedCache then
    return
  end
  CloudServerRoomAuthorityMgr.bAuthorityCacheChanged = false
  local data = container:load_from_file("csauthority")
  if data and data.authoritycache then
    CloudServerRoomAuthorityMgr.AuthorityCache = data.authoritycache
  end
  CloudServerRoomAuthorityMgr.LoadedCache = true
end

function CloudServerRoomAuthorityMgr:SaveCache()
  if CloudServerRoomAuthorityMgr.bAuthorityCacheChanged then
    local data = {
      authoritycache = CloudServerRoomAuthorityMgr.AuthorityCache
    }
    if container:save_to_file("csauthority", data) then
      CloudServerRoomAuthorityMgr.bAuthorityCacheChanged = false
    else
      CloudServerRoomAuthorityMgr.bAuthorityCacheChanged = true
    end
  end
end

function CloudServerRoomAuthorityMgr:UpdateOneItem(onedata)
  local exist, index = CloudServerRoomAuthorityMgr:IsCSAuthorityCache(onedata.key)
  if exist then
    local oldAuthority = CloudServerRoomAuthorityMgr.AuthorityCache[index].authority
    if oldAuthority ~= onedata.authority then
      CloudServerRoomAuthorityMgr.bAuthorityCacheChanged = true
    end
    if CS_AUTHORITY_NORMAL_MEMBER == onedata.authority then
      table.remove(CloudServerRoomAuthorityMgr.AuthorityCache, index)
      CloudServerRoomAuthorityMgr:ShowCSGameTips(9693, oldAuthority)
    else
      CloudServerRoomAuthorityMgr.AuthorityCache[index] = onedata
      CloudServerRoomAuthorityMgr:ShowCSGameTips(9642, onedata.authority)
    end
  else
    CloudServerRoomAuthorityMgr.bAuthorityCacheChanged = true
    table.insert(CloudServerRoomAuthorityMgr.AuthorityCache, onedata)
    if onedata.authority ~= CS_AUTHORITY_NORMAL_MEMBER then
      CloudServerRoomAuthorityMgr:ShowCSGameTips(9642, onedata.authority)
    end
  end
  CloudServerRoomAuthorityMgr:SaveCache()
end

function CloudServerRoomAuthorityMgr:ShowCSGameTips(stringid, authority)
  if CloudServerRoomAuthorityMgr.bAuthorityCacheChanged then
    ShowGameTips(GetS(stringid, GetS(WorldAuthorityConfig.PlayerString[authority])))
  end
end

function CloudServerRoomAuthorityMgr:DeleteOneItem(key)
  local exist, index = CloudServerRoomAuthorityMgr:IsCSAuthorityCache(key)
  if exist then
    CloudServerRoomAuthorityMgr.bAuthorityCacheChanged = true
    table.remove(CloudServerRoomAuthorityMgr.AuthorityCache, index)
  end
  CloudServerRoomAuthorityMgr:SaveCache()
end

function CloudServerRoomAuthorityMgr:IsCSAuthorityCache(key)
  for i, v in ipairs(CloudServerRoomAuthorityMgr.AuthorityCache) do
    if v.key == key then
      return true, i
    end
  end
  return false, 0
end

function AuthorityValueNotify(authority)
  local data = {
    key = CloudServerRoomAuthorityMgr.CurrentKey,
    authority = authority
  }
  CloudServerRoomAuthorityMgr:UpdateOneItem(data)
end

function GameLeaderRefreshNotify(gameLeaderUin, oldLeaderUin)
  if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() and gameLeaderUin ~= oldLeaderUin and gameLeaderUin == AccountManager:getUin() then
    ShowGameTipsWithoutFilter(GetS(9642, GetS(9845)))
  end
  if GetInst("QQMusicPlayerManager") then
    GetInst("QQMusicPlayerManager"):LeaderRefreshNotify()
  end
end

function CloudServerNetMgr:GetAllPlayerList(roomId, callback, data, without_recent, room_uin)
  if roomId == nil then
    return
  end
  if ns_SRR and ns_SRR.cloud_mode == 1 and not GetClientInfo():isRentServerMode() then
    return
  end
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
    local url = rent_server .. "/miniw/rent_server?act=getWbList&room_id=" .. roomId .. recent_param .. room_uin_param
    url = UrlAddAuth(url)
    print(url)
    ns_http.func.rpc(url, callback, data, nil, true)
  else
    Log("ERROR not find ns_version.proxy_url")
  end
end

function CloudServerNetMgr:GetNotice(roomId, callback, data, room_uin)
  if roomId == nil then
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local room_uin_param = ""
    if room_uin ~= nil then
      room_uin_param = "&room_uin=" .. room_uin
    end
    local url = rent_server .. "/miniw/rent_server?act=getNotice&room_id=" .. roomId .. room_uin_param
    url = UrlAddAuth(url)
    print(url)
    ns_http.func.rpc(url, callback, data, nil, true)
  else
    Log("ERROR not find ns_version.proxy_url")
  end
end

function CloudServerNetMgr:ServerAddBlackPlayer(roomId, uin, isCancel, callback, data, room_uin)
  if uin == nil or uin == AccountManager:getUin() then
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=addBlackPlayer&room_id=" .. roomId .. "&op_uin=" .. uin
    if isCancel then
      url = url .. "&cancel=1"
    end
    if room_uin ~= nil then
      url = url .. "&room_uin=" .. room_uin
    end
    url = UrlAddAuth(url)
    print(url)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CloudServerNetMgr:ServerAddWhitePlayer(roomId, uin, isCancel, callback, data)
  if uin == nil or uin == AccountManager:getUin() then
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=addWhitePlayer&room_id=" .. roomId .. "&op_uin=" .. uin
    if isCancel then
      url = url .. "&cancel=1"
    end
    url = UrlAddAuth(url)
    print(url)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CloudServerNetMgr:CleanPlayerList(type, roomId, callback, data)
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
    local url = rent_server .. "/miniw/rent_server?act=cleanWbList&room_id=" .. roomId
    url = url + param
    url = UrlAddAuth(url)
    print(url)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CloudServerNetMgr:CleanMasterPlayerList(type, roomId, callback, data)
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
    local url = rent_server .. "/miniw/rent_server?act=cleanMasterPlayer&room_id=" .. roomId
    url = url + param
    url = UrlAddAuth(url)
    print(url)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CloudServerNetMgr:ServerSetMasterPlayer(roomId, op_uin, level, callback, data, isCancel)
  if op_uin == nil or level == nil then
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local param = "&op_uin=" .. op_uin
    param = param + "&level=" + level
    if isCancel then
      param = param + "&cancel=1"
    end
    local url = rent_server .. "/miniw/rent_server?act=addMasterPlayer&room_id=" .. roomId
    url = url + param
    url = UrlAddAuth(url)
    print(url)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CloudServerNetMgr:SetRoomInfo(roomId, param, callback, data)
  if param == nil then
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=setting_room&room_id=" .. roomId .. "&op=info" .. param .. "&pub_name=" .. gFunc_urlEscape(AccountManager:getNickName())
    url = url .. "&" .. http_getRealNameMobileSum("info" .. param)
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CloudServerNetMgr:SetRoomInfoInWorld(roomId, room_uin, param, callback, data)
  if param == nil then
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local noticeonce = RentPermitCtrl.noticeOnlyAShow and 1 or 0
    local url = rent_server .. "/miniw/rent_server?act=master_setting_room&room_id=" .. roomId .. "&op=info" .. param .. "&notice_once=" .. noticeonce
    if room_uin ~= nil then
      url = url .. "&room_uin=" .. room_uin
    end
    url = url .. "&" .. http_getRealNameMobileSum("info" .. param)
    url = UrlAddAuth(url)
    print(url)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CloudServerNetMgr:ServerBatchAdditionBlackList(uins, roomId, callback, isCancel, data)
  if uins == nil then
    return
  end
  local uinStr = table.concat(uins, ",")
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=addBlackPlayerBatch&room_id=" .. roomId .. "&op_uin_list=" .. uinStr
    if isCancel then
      url = url .. "&cancel=1"
    end
    url = UrlAddAuth(url)
    print(url)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CloudServerNetMgr:ServerBatchAdditionWhiteList(uins, roomId, callback, isCancel, data)
  if uins == nil then
    return
  end
  local uinStr = table.concat(uins, ",")
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=addWhitePlayerBatch&room_id=" .. roomId .. "&op_uin_list=" .. uinStr
    if isCancel then
      url = url .. "&cancel=1"
    end
    url = UrlAddAuth(url)
    print(url)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CloudServerNetMgr:OperateCloudServerArchive(roomId, opParam, callback, data)
  if opParam == nil then
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=setting_room&room_id=" .. roomId .. opParam
    url = UrlAddAuth(url)
    print(url)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CloudServerNetMgr:CopyCloudServerArchivePlayerData(roomId, des_room_id, data_type, callback, data)
  if roomId == nil or des_room_id == nil or data_type == nil then
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=copyRoomData&room_id=" .. roomId .. "&des_room_id=" .. des_room_id .. "&data_type=" .. data_type
    url = UrlAddAuth(url)
    print(url)
    ns_http.func.rpc(url, callback, data, nil, true)
  end
end

function CloudServerNetMgr:ReqPlayerProfileByUinList(uins, callback)
  if uins == nil then
    return
  end
  local uinlist = table.concat(uins, ",")
  local myuin = AccountManager:getUin()
  local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(myuin)
  ShowLoadLoopFrame(true, "file:CloudServerRoomAuthorityMgr -- func:ReqPlayerProfileByUinList")
  ns_http.func.rpc(url, callback, nil, nil, true)
end
