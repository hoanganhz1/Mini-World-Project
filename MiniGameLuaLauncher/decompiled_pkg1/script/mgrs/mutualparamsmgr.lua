local MutualParamsMgr = Class("MutualParamsMgr")
local instance

function MutualParamsMgr:GetInst()
  if not instance then
    instance = ClassList.MutualParamsMgr.instance()
  end
  return instance
end

function MutualParamsMgr:GetMiniPayload(valueNeedEncode)
  if MiniMutualParams then
    local payloadListStr = MiniMutualParams:GetPayload(valueNeedEncode)
    return payloadListStr
  end
  local platform = -1
  if GetClientInfo():isPC() then
    platform = 0
  elseif GetClientInfo():isAndroid() then
    platform = 1
  elseif GetClientInfo():isApple() then
    platform = 2
  end
  local payloadList = {
    device_apn = GetClientInfo():getNetworkState() or "",
    device_plat = platform or "",
    country_os = get_game_country_os() or "",
    lang = get_game_lang() or "",
    device_ip = get_device_ip and get_device_ip() or "",
    session_id = get_session_id() or ""
  }
  print("payloadList = ", payloadList)
  local params = g_GetSortTableParam(payloadList, valueNeedEncode)
  print("GetMiniPayload params = ", params)
  return params
end

function MutualParamsMgr:GetMiniAuth(valueNeedEncode)
  if MiniMutualParams then
    return MiniMutualParams:GetAuth(valueNeedEncode)
  else
    return AccountManager:getV2Token()
  end
end

function MutualParamsMgr:SetMutualParamsWhenLogin(mini_auth, mini_token, extraInfo)
  if not MiniMutualParams then
    return false
  end
  print("[MiniMutualParams]\232\174\190\231\189\174\231\153\187\233\153\134\229\144\142 mini_auth \229\146\140 mini_token, extraInfo=", extraInfo)
  if MiniMutualParams.ResetCache then
    MiniMutualParams:ResetCache()
  end
  self:SetMiniPayloadParam("device_apn", GetClientInfo():getNetworkState())
  self:SetMiniAuth(mini_auth, extraInfo)
  print("[MiniMutualParams] encode GetAuth=", MiniMutualParams:GetAuth(true))
  print("[MiniMutualParams] decode GetAuth=", MiniMutualParams:GetAuth(false))
  self:SetMiniTokenParams(mini_token, extraInfo)
end

function MutualParamsMgr:SetMiniTokenParams(ret, extraInfo)
  if not ret or type(ret) ~= "table" then
    return false
  end
  if not MiniMutualParams or not MiniMutualParams.SetTokenParamsJson then
    return false
  end
  local copyRet = {}
  for k, v in pairs(ret) do
    copyRet[k] = tostring(v)
  end
  print("[MiniMutualParams]\232\174\190\231\189\174 mini_token \229\133\172\229\143\130 copyRet=", copyRet)
  return MiniMutualParams:SetTokenParamsJson(JSON:encode(copyRet))
end

function MutualParamsMgr:SetMiniPayloadParam(key, value)
  if not key or not value then
    return
  end
  if not MiniMutualParams or not MiniMutualParams.SetPayloadParam then
    return false
  end
  if type(key) ~= "string" then
    key = tostring(key)
  end
  if type(value) ~= "string" then
    value = tostring(value)
  end
  print("[MiniMutualParams]\232\174\190\231\189\174 mini_payload \229\133\172\229\143\130 key=", key, ",value=", value)
  return MiniMutualParams:SetPayloadParam(key, value)
end

function MutualParamsMgr:SetMiniAuth(authStr, extraInfo)
  if type(authStr) ~= "string" then
    return false
  end
  if not MiniMutualParams or not MiniMutualParams.SetAuth then
    return false
  end
  return MiniMutualParams:SetAuth(authStr)
end

function MutualParamsMgr:GetHeaderNamePayload()
  if not MiniMutualParams or not MiniMutualParams.GetHeaderNamePayload then
    return "MN-PAYLOAD"
  end
  return MiniMutualParams:GetHeaderNamePayload()
end

function MutualParamsMgr:GetHeaderNameAuth()
  if not MiniMutualParams or not MiniMutualParams.GetHeaderNameAuth then
    return "MN-AUTH"
  end
  return MiniMutualParams:GetHeaderNameAuth()
end

function MutualParamsMgr:GetHeaderNameToken()
  if not MiniMutualParams or not MiniMutualParams.GetHeaderNameToken then
    return "MN-TOKEN"
  end
  return MiniMutualParams:GetHeaderNameToken()
end

function MutualParamsMgr:ConvertUrl(url)
  if not MiniMutualParams or not MiniMutualParams.ConvertUrl then
    print("[MiniMutualParams]ConvertUrl cpp method is nil")
    return url
  end
  return MiniMutualParams:ConvertUrl(url)
end
