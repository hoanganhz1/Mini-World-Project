local httpServer = Class("httpServer")
local key = "baUw6yxMn7ACo2o6"

function httpServer:GetInst()
  if not _G.httpServer then
    _G.httpServer = ClassList.httpServer.instance()
  end
  httpServer:Init()
  return _G.httpServer
end

function httpServer:Init()
  self.sendType = {
    nothingInfo = "nothingInfo",
    onlyUserInfo = "onlyUserInfo",
    userInfoWithSNum_Md5 = "userInfoWithSNum_Md5",
    userInfoWithSortMd5 = "userInfoWithSortMd5",
    normalMsg = "normalMsg"
  }
end

function httpServer:SendMsg(paramTable, realAddress, sendType, callback, notAddParam, user_data)
  local paramString = ""
  if not notAddParam then
    if not string.endswith(realAddress, "?") then
      realAddress = realAddress .. "&"
    end
    self:setCommonParam()
    realAddress = realAddress .. self:GetParamStr(paramTable)
    realAddress = realAddress .. "&" .. self:GetParamStr(self.infoTable)
  else
    paramString = self:GetParamStr(paramTable)
    realAddress = string.format("%s?%s", realAddress, paramString)
  end
  if sendType == self.sendType.normalMsg then
    g_ASLog("Send normalMsg msg", realAddress)
    ns_http.func.rpc_string_raw(realAddress, callback, user_data)
  elseif sendType == self.sendType.userInfoWithSortMd5 then
    print("originUrl is ", realAddress)
    ns_http.func.rpc_sortMd5(realAddress, callback, key, notAddParam, user_data)
  else
    print("not such send type ", sendType)
  end
  self.triggerTime = nil
end

function httpServer:SetSendInfoParam(paramTable)
  self.paramTable = paramTable
end

function httpServer:setSendUrl(realAddress)
  self.realAddress = realAddress
end

function httpServer:setAddParam(addCommonParam, addInfoAtUrl)
  self.addParam = addInfoAtUrl
  self.addUrlInfo = addInfoAtUrl
end

function httpServer:setReqKey(key)
  self.reqKey = key
end

function httpServer:ReqSortMd5Msg(callback, userdata)
  local realAddress = self.realAddress
  local paramTable = self.paramTable
  local addParam = self.addParam
  if addParam then
    if not string.endswith(realAddress, "?") then
      realAddress = realAddress .. "&"
    end
    self:setCommonParam()
    realAddress = realAddress .. self:GetParamStr(paramTable)
    realAddress = realAddress .. "&" .. self:GetParamStr(self.infoTable)
  else
    local paramString = self:GetParamStr(paramTable)
    realAddress = string.format("%s?%s", realAddress, paramString)
  end
  MiniLog("rpc_sortMd5 start5")
  ns_http.func.rpc_sortMd5(realAddress, callback, self.reqKey, not self.addUrlInfo, userdata)
end

function httpServer:setCommonParam()
  local s2, _, s2t = get_login_sign()
  local now = os.time()
  if self.triggerTime then
    now = self.triggerTime
  end
  local uin = AccountManager:getUin() or get_default_uin()
  local infoTable = {
    uin = uin,
    md5 = gFunc_getmd5(now .. s2 .. uin),
    nickname = gFunc_urlEscape(AccountManager:getNickName()),
    headInd = GetHeadIconIndex() or "nil",
    country = get_game_country(),
    lang = get_game_lang() or "nil",
    apiid = GetClientInfo():getApiId() or "nil",
    ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil",
    time = now,
    s2t = s2t
  }
  self.infoTable = infoTable
end

function httpServer:setTriggerTime(triggerTime)
  self.triggerTime = triggerTime
end

function httpServer:getRealAddress(addAddress)
  if not string.startswith(addAddress, "/") then
    addAddress = "/" .. addAddress
  end
  return g_http_root .. addAddress
end

function httpServer:GetParamStr(paramTable, useUrlEscape)
  local paramStr = ""
  if paramTable == nil then
    print("httpServer:GetParamStr traceback", gDebugTraceback())
  end
  for i, v in pairs(paramTable) do
    paramStr = string.format("%s&%s=%s", paramStr, i, v)
  end
  print("paramStr is ", paramStr)
  if string.len(paramStr) > string.len("&") then
    return string.sub(paramStr, 2)
  else
    return ""
  end
end

function httpServer:GetParamStrEncode(paramTable)
  local paramStr = ""
  if paramTable == nil then
    print("httpServer:GetParamStr traceback", gDebugTraceback())
  end
  for i, v in pairs(paramTable) do
    if type(v) == "table" then
      v = self:GetParamStrEncode(v)
    else
      v = gFunc_urlEscape(v)
    end
    paramStr = string.format("%s&%s=%s", paramStr, i, v)
  end
  print("paramStr is ", paramStr)
  if string.len(paramStr) > string.len("&") then
    return string.sub(paramStr, 2)
  else
    return ""
  end
end

function httpServer:g_generateCommonParamForServer(scene_info, exp_ids, resson, productId)
  scene_info = scene_info or {}
  local zoneInfo = GameZoneCsv:countryGameZone(get_game_country())
  local commonparam = {
    api_id = GetClientInfo():getApiId() or "nil",
    app_version = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "",
    card_id = scene_info.card_id or "nil",
    channel = tostring(GetClientInfo():getApiId() or "nil"),
    cid_type = scene_info.cid_type or "nil",
    cid = scene_info.cid or "nil",
    comp_id = scene_info.comp_id or "nil",
    country = get_game_country() or "nil",
    country_ip = get_country_ip(),
    country_os = get_game_country_os(),
    device_id = GetClientInfo().getDeviceID and GetClientInfo():getDeviceID() or "",
    device_first_time = nil,
    device_ip = nil,
    device_last_time = nil,
    log_id = nil,
    ip_address = nil,
    event_code = scene_info.event_code or "nil",
    exp_ids = exp_ids or "nil",
    game_session_id = get_game_session_id(),
    lang = tostring(get_game_lang()),
    production_id = "miniworld",
    reason = resson or "nil",
    request_id = generateRequestID(),
    scene_id = scene_info.scene_id or "nil",
    session_id = get_session_id(),
    uin = AccountManager:getUin() or get_default_uin(),
    utc_offset = GameZoneCsv:getTimeZone(string.upper(get_game_country())),
    zone = zoneInfo and zoneInfo.Zone or ""
  }
  commonparam.device_plat = GetClientInfo():getPlatform()
  commonparam.device_apn = GetClientInfo():getNetworkState()
  commonparam.device_first_time = get_device_firsttime and get_device_firsttime()
  commonparam.device_last_time = get_device_lasttime and get_device_lasttime()
  commonparam.country_ip = get_country_ip and get_country_ip()
  commonparam.device_ip = get_device_ip and get_device_ip()
  commonparam.timesamp = os.time()
  commonparam.apply_id = GetClientInfo().getApplyId and GetClientInfo():getApplyId() or 1
  return commonparam
end

httpServer:GetInst()
