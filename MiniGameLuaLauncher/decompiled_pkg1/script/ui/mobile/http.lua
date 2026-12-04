ns_http = {
  handle = false,
  data = {},
  lua_task = {},
  png_task = {},
  config_task = {},
  xml_task = {},
  file_task = {},
  upload_task = {},
  png_task_queue = {},
  func = {},
  sec = "mPPXHwsbc7miniwXUQloSLWvT2017DzIebBc033G",
  std_b64chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/",
  http_header = ""
}

function get_default_uin()
  if isAbroadEvn() then
    return 1013011401
  else
    return 13011401
  end
end

function url_addParams(url_, user_data_)
  if not _G.IsServerBuild then
    js_getUrlParams()
  end
  local uin_ = AccountManager:getUin() or 0
  if uin_ < 1000 then
    uin_ = get_default_uin()
  end
  if user_data_ and user_data_.uin and tostring(uin_) ~= tostring(user_data_.uin) then
    uin_ = user_data_.uin
    print("\228\189\191\231\148\168\229\164\150\233\131\168\228\188\160\233\128\146\231\154\132uin=", uin_)
  end
  local apiid_ = GetClientInfo():GetAppId() or "nil"
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local lang_ = get_game_lang() or "nil"
  local cnty_ = get_game_country() or "nil"
  local channel_id = isEducationalVersion and (GetClientInfo():getChannelId() or 0) or 0
  local production_id = isEducationalVersion and (GetClientInfo():getProductionId() or 0) or 0
  local apply_id = GetClientInfo().GetApplyId and GetClientInfo():GetApplyId() or "1"
  local long_url_
  if string.find(url_, "%?") then
    long_url_ = url_ .. "&"
  else
    long_url_ = url_ .. "?"
  end
  long_url_ = long_url_ .. "uin=" .. uin_ .. "&ver=" .. ver_ .. (0 < channel_id and "&channel_id=" .. channel_id or "") .. (0 < production_id and "&production_id=" .. production_id or "") .. "&apiid=" .. apiid_ .. "&lang=" .. lang_ .. "&country=" .. cnty_ .. "&apply_id=" .. apply_id
  local params = {
    uin = uin_,
    ver = ver_,
    apiid = apiid_,
    lang = lang_,
    country = cnty_,
    channel_id = 0 < channel_id and channel_id or "",
    production_id = 0 < production_id and production_id or "",
    apply_id = apply_id
  }
  if string.sub(long_url_, 1, 1) == "s" and string.sub(long_url_, 3, 3) == "_" then
    long_url_ = getUrlSafeInfo(long_url_)
  end
  return long_url_, params
end

function getUrlSafeInfo(url_)
  local type_ = tonumber(string.sub(url_, 2, 2) or "0") or 0
  local ret = string.sub(url_, 4)
  local uin_ = AccountManager:getUin() or 0
  if uin_ < 1000 then
    return ret
  end
  if string.find(ret, "%?") then
    ret = ret .. "&"
  else
    ret = ret .. "?"
  end
  local now_ = getServerNow()
  local s2, s2t = get_login_sign()
  if type_ == 1 then
    s2 = "#_php_miniw_2016_#"
    local md5_ = gFunc_getmd5(uin_ .. s2 .. now_)
    ret = ret .. "auth=" .. md5_ .. "&time=" .. now_
  elseif type_ == 2 then
    local md5_ = gFunc_getmd5(now_ .. s2 .. uin_)
    ret = ret .. "auth=" .. md5_ .. "&time=" .. now_ .. s2t
  elseif type_ == 3 then
    local md5_ = gFunc_getmd5(now_ .. s2 .. uin_ .. "posting")
    ret = ret .. "auth=" .. md5_ .. "&time=" .. now_ .. s2t
  elseif type_ == 4 then
    local md5_ = gFunc_getmd5(now_ .. s2 .. uin_)
    ret = ret .. "auth=" .. md5_ .. "&time=" .. now_ .. s2t .. "&headIndex=" .. GetHeadIconIndex() .. "&nickname=" .. gFunc_urlEscape(AccountManager:getNickName())
  elseif type_ == 5 then
    local md5_ = gFunc_getmd5(now_ .. s2 .. uin_ .. "posting")
    ret = ret .. "auth=" .. md5_ .. "&time=" .. now_ .. s2t .. "&nickname=" .. gFunc_urlEscape(AccountManager:getNickName())
  else
    if type_ == 6 then
      local md5_ = gFunc_getmd5(now_ .. s2 .. uin_)
      ret = ret .. "auth=" .. md5_ .. "&time=" .. now_ .. s2t .. "&headIndex=" .. GetHeadIconIndex() .. "&nickname=" .. gFunc_urlEscape(AccountManager:getNickName())
      local conn = _G.container.conn
      if conn and conn.token and conn.token ~= "" then
        ret = ret .. "&tk=" .. conn.token
      end
    else
    end
  end
  return ret
end

function url_addParams_share98(url_)
  local uin_ = AccountManager:getUin() or get_default_uin()
  local long_url_
  if string.find(url_, "%?") then
    long_url_ = url_ .. "&"
  else
    long_url_ = url_ .. "?"
  end
  local now_ = getServerNow()
  local auth_ = gFunc_getmd5(uin_ .. "#_php_miniw_2016_#" .. now_)
  auth_ = string.sub(auth_, 1, 10)
  long_url_ = long_url_ .. "uin=" .. uin_ .. "&a=" .. auth_ .. "&t=" .. now_
  return long_url_
end

function Log999(txt)
  if GetClientInfo():GetAppId() == 999 then
    Log(txt)
  end
end

g_login_sign = false
g_login_s2t = false
g_login_pure_s2t = false
g_login_sign2 = false
g_login_s2t2 = false
g_login_pure_s2t2 = false

function reset_login_sign()
  Log999("call reset_login_sign")
  g_login_sign = false
  g_login_s2t = false
  g_login_pure_s2t = false
  g_login_sign2 = false
  g_login_s2t2 = false
  g_login_pure_s2t2 = false
  CSOWorld:setS2("", "")
  get_login_sign()
end

function checkS2tAuth()
  Log999("call checkS2tAuth")
  if g_login_s2t and #g_login_s2t > 5 and #g_login_pure_s2t > 0 then
    Log999("s2t ok")
    return true
  else
    Log999("need retry s2t")
  end
  local s2_, s2t_, s2tpure_ = get_login_sign()
  if s2t_ and 5 < #s2t_ and 0 < #s2tpure_ then
    CSOWorld:setS2(s2_, s2tpure_)
    return true
  elseif IsStandAloneMode and IsStandAloneMode("") then
  else
    ShowGameTips(GetS(353), 3)
  end
  return false
end

function login2JoinRoom()
  statisticsGameEvent(1820)
  ShowMiniLobby()
  threadpool:work(function()
    local count = 5
    while true do
      if g_login_sign then
        if getglobal("LoginScreenFrame"):IsShown() then
          getglobal("LoginScreenFrame"):Hide()
        end
        statisticsGameEvent(1821)
        t_autojump_service.play_together.LoginRoomServer()
        break
      elseif count <= 0 then
        HideLoadingIndicator()
        print("kekeke login2JoinRoom login roomserver count == 5")
        break
      else
        if getglobal("LoginScreenFrame"):IsShown() then
          g_uiroot:get("LoginScreenFrame"):OnClick()
        end
        print("kekeke login2JoinRoom login roomserver g_login_sign == false")
      end
      count = count - 1
      threadpool:wait(1)
    end
  end)
end

function get_login_sign(uin)
  Log999("call get_login_sign")
  print("g_login_sign", g_login_sign)
  if g_login_sign then
    return g_login_sign, g_login_s2t, g_login_pure_s2t
  elseif container and container.conn and container.conn.sign and #container.conn.sign > 10 then
    print("container.conn.sign", tostring(container.conn.sign))
    local s2_all_ = container.conn.sign
    local pos_ = string.find(s2_all_, "_")
    if pos_ then
      local login_sign_ = string.sub(s2_all_, 1, pos_ - 1)
      local login_s2t_ = string.sub(s2_all_, pos_ + 1)
      if 5 < #login_sign_ and 5 < #login_s2t_ then
        g_login_sign = login_sign_
        g_login_s2t = "&s2t=" .. login_s2t_
        g_login_pure_s2t = login_s2t_
        Log999("server_name=[" .. g_login_sign .. "] [" .. g_login_s2t .. "] [" .. g_login_pure_s2t .. "]")
        CSOWorld:setS2(g_login_sign, g_login_pure_s2t)
        return g_login_sign, g_login_s2t, g_login_pure_s2t
      end
    end
  end
  if _G.IsServerBuild and CSOWorld then
    local s2, s2t = "", ""
    if uin then
      _, s2, s2t = CSOWorld:genS2(tostring(uin), s2, s2t)
    else
      s2, s2t = CSOWorld:getS2(s2, s2t)
    end
    return s2, "&s2t=" .. s2t, s2t
  else
    MiniLog("-------------\232\162\171\231\166\129\231\148\168\231\154\132\231\153\187\229\189\149\230\128\129\239\188\140\232\175\183\230\163\128\230\159\165\233\128\187\232\190\145------------")
    if _G.IsServerBuild then
      MiniLog("IsServerBuild = true")
    else
      MiniLog("IsServerBuild = false")
    end
    if CSOWorld then
      MiniLog("CSOWorld exist")
    else
      MiniLog("CSOWorld not exist")
    end
    return "#_php_miniw_2016_#", "", ""
  end
end

function get_login_sign2()
  Log999("call get_login_sign2")
  print("g_login_sign", g_login_sign2)
  if g_login_sign2 then
    return g_login_sign2, g_login_s2t2, g_login_pure_s2t2
  elseif container and container.conn and container.conn.sign and #container.conn.sign > 10 then
    print("container.conn.sign", tostring(container.conn.sign))
    local s2_all_ = container.conn.sign
    local pos_ = string.find(s2_all_, "_")
    if pos_ then
      local login_sign_ = string.sub(s2_all_, 1, pos_ - 1)
      local login_s2t_ = string.sub(s2_all_, pos_ + 1)
      if 5 < #login_sign_ and 5 < #login_s2t_ then
        g_login_sign2 = login_sign_
        g_login_s2t2 = login_s2t_
        g_login_pure_s2t2 = login_s2t_
        return g_login_sign2, g_login_s2t2, g_login_pure_s2t2
      end
    end
  end
  return "#_php_miniw_2016_#", "", ""
end

function http_getParamMD5_roomServer(tParam)
  local privateKey = "f5711eb1640712de051e5aedc35329c3"
  local md5_key_list = {
    cmd = 1,
    country = 1,
    frame = 1,
    lang = 1,
    map_type = 1,
    page = 1,
    page_size = 1,
    s2t = 1,
    time = 1,
    uin = 1
  }
  local tempParam = copy_table(tParam)
  tempParam.time = getServerTime()
  local s2, s2t = get_login_sign()
  tempParam.s2t = string.gsub(s2t, "&s2t=", "")
  tempParam.encrypt_ver = 2
  local _, morParam = url_addParams("")
  for k, v in pairs(morParam) do
    if v ~= "" then
      tempParam[k] = v
    end
  end
  local needEnctyptKey = {}
  for k, _ in pairs(tempParam) do
    if md5_key_list[k] then
      needEnctyptKey[#needEnctyptKey + 1] = k
    end
  end
  table.sort(needEnctyptKey, function(a, b)
    return a < b
  end)
  local md5_table = {}
  for i, v in ipairs(needEnctyptKey) do
    if tempParam[v] then
      table.insert(md5_table, v .. "=" .. tempParam[v])
    end
  end
  local md5Str = table.concat(md5_table, "&")
  local md5 = gFunc_getmd5(md5Str .. privateKey)
  local allParames = {}
  for k, v in pairs(tempParam) do
    table.insert(allParames, k .. "=" .. v)
  end
  local paramStr = table.concat(allParames, "&")
  return paramStr, md5
end

function http_getParamMD5(tParam)
  local privateKey = "3dbc5f33add11d1af78ba2af365e0952"
  local md5_exclude_list = {
    log = 1,
    test = 1,
    json = 1,
    nickname = 1,
    title = 1,
    content = 1,
    md5 = 1,
    auth = 1,
    content_ctx = 1
  }
  local tempParam = copy_table(tParam)
  tempParam.time = getServerTime()
  local s2, s2t = get_login_sign()
  tempParam.s2t = string.gsub(s2t, "&s2t=", "")
  tempParam.encrypt_ver = 2
  local _, morParam = url_addParams("")
  for k, v in pairs(morParam) do
    if v ~= "" then
      tempParam[k] = v
    end
  end
  local needEnctyptKey = {}
  for k, _ in pairs(tempParam) do
    if not md5_exclude_list[k] then
      needEnctyptKey[#needEnctyptKey + 1] = k
    end
  end
  table.sort(needEnctyptKey, function(a, b)
    return a < b
  end)
  local md5_table = {}
  for i, v in ipairs(needEnctyptKey) do
    if tempParam[v] then
      table.insert(md5_table, v .. "=" .. tempParam[v])
    end
  end
  local md5Str = table.concat(md5_table, "&")
  local md5 = gFunc_getmd5(md5Str .. privateKey)
  local allParames = {}
  for k, v in pairs(tempParam) do
    table.insert(allParames, k .. "=" .. v)
  end
  local paramStr = table.concat(allParames, "&")
  return paramStr, md5
end

function http_getParamMD5V3(tParam, useServerTime)
  local privateKey = "3dbc5f33add11d1af78ba2af365e0952"
  local md5_exclude_list = {
    log = 1,
    test = 1,
    json = 1,
    nickname = 1,
    title = 1,
    content = 1,
    md5 = 1,
    auth = 1,
    content_ctx = 1
  }
  local tempParam = copy_table(tParam)
  tempParam.time = getServerTime()
  local s2, s2t = get_login_sign()
  
  local function urlEncode(s)
    s = string.gsub(s, "([^%w%.%- _])", function(c)
      return string.format("%%%02X", string.byte(c))
    end)
    return string.gsub(s, " ", "+")
  end
  
  local function urlDncode(s)
    s = string.gsub(s, "%%(%x%x)", function(h)
      return string.char(tonumber(h, 16))
    end)
    return s
  end
  
  s2 = urlEncode(s2)
  tempParam.s2 = s2
  tempParam.s2t = string.gsub(s2t, "&s2t=", "")
  tempParam.encrypt_ver = 3
  local _, morParam = url_addParams("")
  for k, v in pairs(morParam) do
    if v ~= "" then
      tempParam[k] = v
    end
  end
  local needEnctyptKey = {}
  for k, _ in pairs(tempParam) do
    if not md5_exclude_list[k] then
      needEnctyptKey[#needEnctyptKey + 1] = k
    end
  end
  table.sort(needEnctyptKey, function(a, b)
    return a < b
  end)
  local md5_table = {}
  for i, v in ipairs(needEnctyptKey) do
    if tempParam[v] then
      local decode_parm = urlDncode(tempParam[v])
      local encode_parm = urlEncode(decode_parm)
      table.insert(md5_table, v .. "=" .. encode_parm)
    end
  end
  local md5Str = table.concat(md5_table, "&")
  local md5 = gFunc_getmd5(md5Str .. privateKey)
  local allParames = {}
  for k, v in pairs(tempParam) do
    table.insert(allParames, k .. "=" .. v)
  end
  local paramStr = table.concat(allParames, "&")
  return paramStr, md5
end

function http_getS1()
  local s2, s2t = get_login_sign()
  local now_ = getServerTime()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local md5_ = gFunc_getmd5(now_ .. s2 .. uin_)
  return "time=" .. now_ .. "&md5=" .. md5_ .. s2t
end

function http_getS2()
  local s2, s2t = get_login_sign()
  local ts = os.time()
  local md5_ = gFunc_getmd5(s2 .. ts)
  return s2t .. "&ts=" .. ts .. "&auth=" .. md5_
end

function http_getS1Map()
  local s2, s2t = get_login_sign()
  local now_ = getServerTime()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local md5_ = gFunc_getmd5(now_ .. s2 .. uin_)
  return "time=" .. now_ .. "&auth=" .. md5_ .. s2t
end

function http_getS1MapTable()
  local str = http_getS1Map()
  local t_section = string.split(str, "&")
  local paramTable = {}
  for _, section in ipairs(t_section) do
    if section ~= "" then
      local t_kv = string.split(section, "=")
      paramTable[t_kv[1]] = t_kv[2]
    end
  end
  return paramTable
end

function http_getS1MapWX()
  local now_ = getServerTime()
  local openid_ = AccountManager:getUin() or get_default_uin()
  local md5_ = gFunc_getmd5(openid_ .. "_wx_" .. now_)
  return "time=" .. now_ .. "&auth=" .. md5_ .. "&open_id=" .. openid_
end

function http_getS2Act(act_)
  local s2, s2t = get_login_sign()
  local now_ = getServerTime()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local md5_ = gFunc_getmd5(now_ .. s2 .. uin_ .. (act_ or ""))
  return "time=" .. now_ .. "&auth=" .. md5_ .. s2t
end

function http_getS1GuardMap(act)
  local now_ = getServerTime()
  local md5_, newmd5_
  local s2, s2t = get_login_sign()
  if act == "ab_test_all" then
    local uin_ = AccountManager:getUin() or get_default_uin()
    newmd5_ = gFunc_getmd5(now_ .. s2 .. uin_)
    return "time=" .. now_ .. "&uin=" .. uin_ .. "&auth=" .. newmd5_ .. s2t
  elseif act == "ab_test_device_all" then
    md5_ = gFunc_getmd5(GetClientInfo():getDeviceID() .. now_)
    newmd5_ = gFunc_getmd5(md5_ .. act .. GetClientInfo():getDeviceID())
    return "time=" .. now_ .. "&device_id=" .. GetClientInfo():getDeviceID() .. "&auth=" .. newmd5_
  else
    md5_ = gFunc_getmd5(GetClientInfo():getDeviceID() .. now_)
    newmd5_ = gFunc_getmd5(md5_ .. "ab_test_device_all" .. GetClientInfo():getDeviceID())
    return "time=" .. now_ .. "&device_id=" .. GetClientInfo():getDeviceID() .. "&auth=" .. newmd5_
  end
end

function http_getRealNameMobileSum(content_)
  local ret_ = "mmsum=nil"
  if AccountManager.getmmsum then
    local sum_ = AccountManager:getmmsum()
    if sum_ == ns_http.mmsum then
    elseif sum_ and 40 <= #sum_ then
      local t_ = {}
      t_[1] = string.sub(sum_, 1, 32)
      t_[2] = string.sub(sum_, 33, 34)
      t_[3] = string.sub(sum_, 35)
      if t_[3] and #t_[3] >= 10 then
        t_[3] = tonumber(t_[3]) or 0
        ns_http.mmsum = sum_
        ns_http.mmsum_t = t_
      end
    end
    if ns_http.mmsum_t then
      local now_interval_ = getServerNow() - ns_http.mmsum_t[3]
      local server_md5_1_ = string.sub(gFunc_getmd5(ns_http.mmsum_t[1] .. now_interval_), 7, 16)
      local auth_mmsum_ = now_interval_ .. ns_http.mmsum_t[2] .. server_md5_1_ .. ns_http.mmsum_t[3]
      ret_ = "mmsum=" .. auth_mmsum_
    end
  end
  if content_ and g_login_pure_s2t then
    local content_hash_ = string.sub(gFunc_getmd5(AccountManager:getUin() .. content_ .. g_login_pure_s2t), 7, 16)
    ret_ = ret_ .. "&cthash=" .. content_hash_
  end
  return ret_
end

function ifNetworkStateOK(isForce)
  isForce = isForce or false
  local accountSocketIsOpen = AccountManager.conn and AccountManager.conn.isSocketOpen and AccountManager.conn:isSocketOpen()
  local stat_ = 1
  stat_ = GetClientInfo():getNetworkState(isForce)
  if gIsSingleGame then
    stat_ = 0
  end
  return stat_ ~= 0 or accountSocketIsOpen
end

function is_https_url(url_)
  local header_ = string.lower(string.sub(url_, 1, 6))
  return header_ == "https:"
end

ns_http.func = {
  set_event_handle = function(handle_, force_)
    if ns_http.handle and force_ ~= true then
      Log("http event handle has set")
    else
      handle_:RegisterEvent("GE_HTTP_DOWNLOAD_PROGRESS")
      ns_http.handle = handle_
    end
  end,
  rpc = function(url_, callback_, user_data_, pri_, sec_, bNoAddParam, connect_timeout_, timeout_)
    if not ifNetworkStateOK(true) then
      if callback_ then
        callback_("", user_data_)
      end
      return
    end
    if type(pri_) ~= "number" then
      pri_ = pri_ and 1 or 0
    end
    local long_url_ = bNoAddParam and url_ or url_addParams(url_)
    local task_ = {
      url = long_url_,
      callback = callback_,
      time = os.time(),
      user_data = user_data_,
      id = 0
    }
    print("rpc......", long_url_)
    if sec_ then
      long_url_ = ns_http_sec.encodeS7Url(long_url_)
      print("rpc encode......", long_url_)
    else
      Log("rpc_without_s7t=" .. long_url_)
    end
    
    local function onUrlCallBack(nRetCode, sResponse)
      threadpool:work(function()
        if callback_ then
          if nRetCode == 200 then
            local tData = safe_string2table(sResponse)
            callback_(tData, user_data_, sResponse)
          else
            MiniLog("error  Request[" .. nRetCode .. "]:", long_url_)
            callback_("", user_data_)
          end
        end
      end)
    end
    
    local secKey = ""
    local ca_path = ""
    MiniHttp.Get(long_url_, onUrlCallBack, secKey, ca_path, pri_, connect_timeout_, timeout_)
  end,
  rpc_string = function(url_, callback_, user_data_, pri_, sec_, bNoAddParam, connect_timeout_, timeout_)
    if not ifNetworkStateOK(true) then
      if callback_ then
        callback_(nil, user_data_, -1, 0)
      end
      return
    end
    if type(pri_) ~= "number" then
      pri_ = pri_ and 1 or 0
    end
    local long_url_ = bNoAddParam and url_ or url_addParams(url_, user_data_)
    
    local function onUrlCallBack(nRetCode, sResponse, ...)
      local extra = {
        ...
      }
      local _curl_code = unpack(extra)
      threadpool:work(function()
        if callback_ then
          if nRetCode == 200 then
            callback_(sResponse, user_data_, nRetCode, _curl_code)
          else
            MiniLog("error  Request[" .. nRetCode .. "]:", long_url_)
            callback_("", user_data_, nRetCode, _curl_code)
          end
        end
      end)
    end
    
    local secKey = ""
    local ca_path = ""
    MiniHttp.Get(long_url_, onUrlCallBack, secKey, ca_path, pri_, connect_timeout_, timeout_)
  end,
  rpc_string_business = function(url_, callback_, user_data_, pri_, connect_timeout_, timeout_)
    if not ifNetworkStateOK(true) then
      if callback_ then
        callback_()
      end
      return
    end
    if type(pri_) ~= "number" then
      pri_ = pri_ and 1 or 0
    end
    local long_url_ = url_
    
    local function onUrlCallBack(nRetCode, sResponse)
      threadpool:work(function()
        if callback_ then
          if nRetCode == 200 then
            callback_(sResponse, user_data_)
          else
            MiniLog("error  Request[" .. nRetCode .. "]:", long_url_)
            callback_("", user_data_)
          end
        end
      end)
    end
    
    local secKey = ""
    local ca_path = ""
    MiniHttp.Get(long_url_, onUrlCallBack, secKey, ca_path, pri_, connect_timeout_, timeout_)
  end,
  rpc_string_raw = function(url_, callback_, user_data_, pri_, connect_timeout_, timeout_)
    if not ifNetworkStateOK(true) then
      if callback_ then
        callback_(nil, nil, -1)
      end
      return
    end
    if type(pri_) ~= "number" then
      pri_ = pri_ and 1 or 0
    end
    
    local function onUrlCallBack(nRetCode, sResponse)
      threadpool:work(function()
        if callback_ then
          if nRetCode == 200 then
            callback_(sResponse, user_data_, nRetCode)
          else
            MiniLog("error rpc_string_business Request[" .. nRetCode .. "]:", url_)
            callback_(nil, user_data_, nRetCode)
          end
        end
      end)
    end
    
    local secKey = ""
    local ca_path = ""
    MiniHttp.Get(url_, onUrlCallBack, secKey, ca_path, pri_, connect_timeout_, timeout_)
  end,
  rpc_string_raw_ex = function(url_, callback_, user_data_, pri_, sec_, connect_timeout_, timeout_)
    if not ifNetworkStateOK(true) then
      if callback_ then
        callback_()
      end
      return
    end
    if type(pri_) ~= "number" then
      pri_ = pri_ and 1 or 0
    end
    if sec_ then
      url_ = ns_http_sec.encodeS7Url(url_)
      print("rpc encode......", url_)
    else
      Log("rpc_without_s7t=" .. url_)
    end
    
    local function onUrlCallBack(nRetCode, sResponse)
      threadpool:work(function()
        if callback_ then
          if nRetCode == 200 then
            callback_(sResponse, user_data_)
          else
            MiniLog("error  Request[" .. nRetCode .. "]:", long_url_)
            callback_("", user_data_)
          end
        end
      end)
    end
    
    local secKey = ""
    local ca_path = ""
    MiniHttp.Get(url_, onUrlCallBack, secKey, ca_path, pri_, connect_timeout_, timeout_)
  end,
  rpc_string_raw_https = function(url_, callback_, user_data_, pri_, post_, header_, ca_path_, connect_timeout_, timeout_)
    if not ifNetworkStateOK(true) then
      if callback_ then
        callback_()
      end
      return
    end
    if type(pri_) ~= "number" then
      pri_ = pri_ and 1 or 0
    end
    
    local function onUrlCallBack(nRetCode, sResponse)
      threadpool:work(function()
        if callback_ then
          if nRetCode == 200 then
            callback_(sResponse, user_data_)
          else
            MiniLog("error  Request[" .. nRetCode .. "]:", long_url_)
            callback_("", user_data_)
          end
        end
      end)
    end
    
    local secKey = ""
    local ca_path = ""
    MiniHttp.Post(url_, onUrlCallBack, secKey, header_ or "", post_ or "", ca_path, pri_ or 0, connect_timeout_, timeout_)
  end,
  rpc_do_http_post = function(url_, callback_, user_data_, post_, header_, connect_timeout_, timeout_)
    if not ifNetworkStateOK(true) then
      if callback_ then
        callback_()
      end
      return
    end
    
    local function onUrlCallBack(nRetCode, sResponse)
      threadpool:work(function()
        if callback_ then
          if nRetCode == 200 then
            callback_(sResponse, user_data_, nRetCode)
          else
            MiniLog("error  Request[" .. nRetCode .. "]:", long_url_)
            callback_("", user_data_, nRetCode)
          end
        end
      end)
    end
    
    local secKey = ""
    local ca_path = ""
    MiniHttp.Post(url_, onUrlCallBack, secKey, header_ or "", post_ or "", ca_path, 0, connect_timeout_, timeout_)
  end,
  rpc_do_http_post2 = function(url_, callback_, user_data_, post_, header_, setHttps_, connect_timeout_, timeout_)
    if not ifNetworkStateOK(true) then
      if callback_ then
        callback_()
      end
      return
    end
    if type(pri_) ~= "number" then
      pri_ = pri_ and 1 or 0
    end
    
    local function onUrlCallBack(nRetCode, sResponse)
      threadpool:work(function()
        if callback_ then
          if nRetCode == 200 then
            callback_(sResponse, user_data_)
          else
            MiniLog("error  Request[" .. nRetCode .. "]:", long_url_)
            callback_("", user_data_)
          end
        end
      end)
    end
    
    local secKey = ""
    local ca_path = ""
    MiniHttp.Post(url_, onUrlCallBack, secKey, header_ or "", post_ or "", ca_path, pri_ or 0, connect_timeout_, timeout_)
  end,
  rpc_do_http_post_custom_timeout = function(url_, callback_, user_data_, post_, header_, connect_timeout_, timeout_)
    if not ifNetworkStateOK() then
      if callback_ then
        callback_()
      end
      return
    end
    
    local function onUrlCallBack(nRetCode, sResponse)
      threadpool:work(function()
        if callback_ then
          if nRetCode == 200 then
            callback_(sResponse, user_data_)
          else
            MiniLog("error  Request[" .. nRetCode .. "]:", url_)
            callback_("", user_data_)
          end
        end
      end)
    end
    
    local secKey = ""
    local ca_path = ""
    MiniHttp.Post(url_, onUrlCallBack, secKey, header_ or "", post_ or "", ca_path, 0, connect_timeout_, timeout_)
  end,
  rpc_do_http_delete = function(url_, callback_, user_data_, post_, header_)
    if not ifNetworkStateOK(true) then
      if callback_ then
        callback_()
      end
      return
    end
    
    local function onUrlCallBack(nRetCode, sResponse)
      if callback_ then
        if nRetCode == 200 then
          callback_(sResponse, user_data_)
        else
          MiniLog("error  Request[" .. nRetCode .. "]:", long_url_)
          callback_("", user_data_)
        end
      end
    end
    
    local secKey = ""
    local ca_path = ""
    MiniHttp.Delete(url_, onUrlCallBack, secKey, header_ or "", post_ or "", ca_path, 0)
  end,
  downloadLuaConfig = function(url_, file_name_, md5_, callback_, is_cdn_)
    threadpool:work(function()
      if not ifNetworkStateOK(true) then
        if callback_ then
          callback_()
        end
        return
      end
      md5_ = md5_ or ""
      if gFunc_isStdioFileExist(file_name_) then
        local check_md5_ = string.sub(gFunc_getSmallFileMd5(file_name_, ns_http.sec), 1, #md5_)
        Log("check_md5_config for " .. file_name_ .. ": " .. check_md5_ .. " / " .. md5_)
        if check_md5_ and 10 < #check_md5_ then
          if check_md5_ == md5_ then
            Log("find cache, md5 match, file=" .. file_name_)
            if callback_ then
              local ret_table_ = safe_string2table(gFunc_getSmallFileTxt(file_name_, ns_http.sec))
              callback_(ret_table_)
            end
            return
          else
            Log("file md5 no match, file=" .. file_name_ .. ", " .. check_md5_ .. " / " .. md5_)
          end
        else
        end
        gFunc_deleteStdioFile(file_name_)
      end
      if is_cdn_ == "cdn" and 0 < #md5_ and ns_data.cf_md5s and ns_data.cf_md5s.cdn then
        local function cb_func_(ret_)
          threadpool:work(function()
            if ret_ then
              Log("==cdn\228\184\139\232\189\189\230\136\144\229\138\159: " .. file_name_)
              
              callback_(ret_)
            else
              Log("==cdn\228\184\139\232\189\189\229\164\177\232\180\165: " .. file_name_)
              ns_http.func.private_cb_downloadLuaConfig(url_, file_name_, md5_, callback_)
            end
          end)
        end
        
        local cdn_url = ns_data.cf_md5s.cdn .. md5_
        ns_http.func.private_cb_downloadLuaConfig(cdn_url, file_name_, md5_, cb_func_)
      else
        ns_http.func.private_cb_downloadLuaConfig(url_, file_name_, md5_, callback_)
      end
    end)
  end,
  downloadLuaConfigAsync = function(url_, file_name_, md5_, callback_, is_cdn_)
    md5_ = md5_ or ""
    if gFunc_isStdioFileExist(file_name_) then
      local check_md5_ = string.sub(gFunc_getSmallFileMd5(file_name_, ns_http.sec), 1, #md5_)
      MiniLog("[downloadLuaConfigAsync]check_md5_config for " .. file_name_ .. ": " .. check_md5_ .. " / " .. md5_)
      if check_md5_ and 10 < #check_md5_ then
        if check_md5_ == md5_ then
          MiniLog("[downloadLuaConfigAsync]find cache, md5 match, file=" .. file_name_)
          local ret_table_ = safe_string2table(gFunc_getSmallFileTxt(file_name_, ns_http.sec))
          if callback_ then
            callback_(true, ret_table_)
          end
          return true, ret_table_
        else
          MiniLog("[downloadLuaConfigAsync]file md5 no match, file=" .. file_name_ .. ", " .. check_md5_ .. " / " .. md5_)
        end
      end
      gFunc_deleteStdioFile(file_name_)
    end
    if not ifNetworkStateOK(true) then
      if callback_ then
        callback_(false, nil)
      end
      return false, nil
    end
    
    local function doDownload(cdn_url, file_name_, md5_, cb_func_)
      if is_cdn_ == "cdn" and 0 < #md5_ and ns_data.cf_md5s and ns_data.cf_md5s.cdn then
        local function cb_func_(ret_)
          threadpool:work(function()
            if ret_ then
              MiniLog("[downloadLuaConfigAsync]cdn\228\184\139\232\189\189\230\136\144\229\138\159: " .. file_name_)
              
              callback_(true, ret_)
            else
              MiniLog("[downloadLuaConfigAsync]cdn\228\184\139\232\189\189\229\164\177\232\180\165: " .. file_name_)
              ns_http.func.private_cb_downloadLuaConfig(url_, file_name_, md5_, callback_)
            end
          end)
        end
        
        local cdn_url = ns_data.cf_md5s.cdn .. md5_
        ns_http.func.private_cb_downloadLuaConfig(cdn_url, file_name_, md5_, cb_func_)
      else
        ns_http.func.private_cb_downloadLuaConfig(url_, file_name_, md5_, callback_)
      end
    end
    
    if threadpool.running then
      doDownload(cdn_url, file_name_, md5_, cb_func_)
    else
      threadpool:work(function()
        doDownload(cdn_url, file_name_, md5_, cb_func_)
      end)
    end
    return false, nil
  end,
  private_cb_downloadLuaConfig = function(url_, file_name_, md5_, callback_)
    local function onDownLoadCallback(bSuccess, nHttpCode)
      threadpool:work(function()
        if callback_ then
          if nHttpCode == 200 then
            local ret_table_ = safe_string2table(gFunc_getSmallFileTxt(file_name_, ns_http.sec))
            
            callback_(ret_table_)
          else
            MiniLog("error  download[" .. nHttpCode .. "]:", url_)
            callback_(false)
          end
        end
      end)
    end
    
    MiniHttp.Download(url_, file_name_, nil, onDownLoadCallback, ns_http.sec, 0, false)
  end,
  downloadPng = function(url_, file_name_, check_size_, global_name_, callback_, userData)
    Log("downloadPng: " .. url_ .. ", " .. file_name_)
    if not (url_ and url_ ~= "" and file_name_) or file_name_ == "" then
      return
    end
    if file_name_ and "png" == getFileExt(file_name_) then
      Log("try to download and write a png file. name=" .. file_name_)
      Log(gDebugTraceback())
      assert(0)
    end
    if not ifNetworkStateOK(true) then
      if callback_ then
        callback_(nil, nil, userData)
      end
      return
    end
    GetInst("CleanCacheService"):addIgnoreFilePath(file_name_)
    local task_ = {
      url = url_,
      file_name = file_name_,
      check_size = check_size_,
      global_name = global_name_,
      png_cb = callback_
    }
    
    local function onDownLoadCallback(bSuccess, nHttpCode)
      if callback_ then
        if nHttpCode == 200 then
          if global_name_ then
            callback_(global_name_, file_name_, userData)
          else
            callback_(bSuccess, nHttpCode, userData)
          end
        else
          MiniLog("error  download[" .. nHttpCode .. "]:", url_)
          callback_(nil, nil, userData)
        end
      end
    end
    
    MiniHttp.Download(url_, file_name_, nil, onDownLoadCallback, "", 0)
  end,
  downloadXmlConfig = function(url_, file_name_, callback_)
    if not ifNetworkStateOK(true) then
      if callback_ then
        callback_()
      end
      return
    end
    if gFunc_isStdioFileExist(file_name_) then
      gFunc_deleteStdioFile(file_name_)
    end
    
    local function onDownLoadCallback(bSuccess, nHttpCode)
      threadpool:work(function()
        if callback_ then
          if nHttpCode == 200 then
            local configText = gFunc_getSmallFileTxt(file_name_, ns_http.sec)
            callback_(configText)
          else
            MiniLog("error  download[" .. nHttpCode .. "]:", url_)
            callback_(false)
          end
        end
      end)
    end
    
    MiniHttp.Download(url_, file_name_, nil, onDownLoadCallback, ns_http.sec, 0)
  end,
  downloadFile = function(url_, file_name_, check_md5_, callback_, user_data_, progress_callback_)
    if not ifNetworkStateOK(true) then
      if callback_ then
        callback_(nil, nil, -1)
      end
      return
    end
    if file_name_ and "png" == getFileExt(file_name_) then
      Log("try to download and write a png file. name=" .. file_name_)
      Log(gDebugTraceback())
      assert(0)
    end
    if gFunc_isStdioFileExist(file_name_) then
      if check_md5_ then
        local file_md5 = gFunc_getSmallFileMd5(file_name_)
        if check_md5_ == file_md5 then
          Log("downloadFile: md5 match")
          callback_(user_data_)
          return nil
        else
          Log("ERROR: downloadFile: md5 not match! need redownload")
        end
      else
        Log("downloadFile: file exist")
        callback_(user_data_, 0, 0)
        return nil
      end
      print("downloadFile gFunc_deleteStdioFile", file_name_)
      gFunc_deleteStdioFile(file_name_)
    end
    if gFunc_isStdioFileExist(file_name_) then
      print("downloadFile delete error", file_name_)
      return nil
    end
    
    local function onDownLoadCallback(bSuccess, nHttpCode)
      threadpool:work(function()
        if callback_ then
          if nHttpCode == 200 then
            callback_(user_data_, 0, nHttpCode)
          else
            MiniLog("error  download[" .. nHttpCode .. "]:", url_)
            callback_(user_data_, nil, nHttpCode)
          end
        end
      end)
    end
    
    local function onDownloadProcess(nDownSize, nTotalSize)
      if progress_callback_ then
        local nPercent = 0
        if nTotalSize ~= 0 then
          nPercent = nDownSize / nTotalSize
        end
        progress_callback_(nPercent)
      end
    end
    
    MiniHttp.Download(url_, file_name_, onDownloadProcess, onDownLoadCallback, "", 0)
  end,
  upload_md5_file_pre = function(cb_)
    local uin_ = AccountManager:getUin()
    if uin_ and 1000 <= uin_ then
      local url_ = g_http_root_map .. "miniw/profile?act=upload_pre_photo" .. addUploadNodeInfo() .. "&" .. http_getS1Map()
      Log(url_)
      ns_http.func.rpc_string(url_, cb_)
    else
      Log("water can not get uin_=" .. (uin_ or "nil"))
      ns_http.func.tipsNoUin()
    end
  end,
  upload_md5_file = function(fpath_, url_, cb_, user_data_)
    local function onUploadProgressCallback(nHttpCode, nProgress)
      if nProgress < 0 then
        lua_http_error_report("upload", nProgress, url_, fpath_)
      end
      if cb_ then
        cb_(nProgress, "progress", user_data_)
      end
    end
    
    local function onUploadEndCallback(bSuccess, nHttpCode, sResponseString)
      local code_ = nHttpCode
      if code_ == 200 then
        local string_ = sResponseString
        Log("string=" .. (string_ or "nil"))
        if cb_ then
          cb_(code_, string_, user_data_)
        end
      end
    end
    
    MiniHttp.CustomUpload(url_, fpath_, onUploadProgressCallback, onUploadEndCallback, 0)
  end,
  upload_md5_absolute_file = function(fpath_, url_, cb_, user_data_)
    if gFunc_getAbsoluteStdioFileSize(fpath_) <= 0 then
      Log("file size error.")
      return 0
    end
    
    local function onUploadProgressCallback(nHttpCode, nProgress)
      if nProgress < 0 then
        lua_http_error_report("upload", nProgress, url_, fpath_)
      end
      if cb_ then
        cb_(nProgress, "progress", user_data_)
      end
    end
    
    local function onUploadEndCallback(bSuccess, nHttpCode, sResponseString)
      local code_ = nHttpCode
      if code_ == 200 then
        local string_ = sResponseString
        Log("string=" .. (string_ or "nil"))
        if cb_ then
          cb_(code_, string_, user_data_)
        end
      end
    end
    
    MiniHttp.CustomUpload(url_, fpath_, onUploadProgressCallback, onUploadEndCallback, 0)
  end,
  upload_file_with_methon = function(url, filePath, methon, progress_cb, finish_cb, pri, isAbsoluteFilePath, connect_timeout, header, postData, src_filePath, zip_pwd)
    local function onUploadProgressCallback(nHttpCode, nProgress)
      if progress_cb then
        progress_cb(nHttpCode, nProgress)
      end
    end
    
    local function onUploadEndCallback(bSuccess, nHttpCode, sResponseString)
      local code = nHttpCode
      local resp = sResponseString
      if finish_cb then
        finish_cb(bSuccess, code, resp)
      end
    end
    
    MiniHttp.Upload(url, filePath, methon, onUploadProgressCallback, onUploadEndCallback, pri, isAbsoluteFilePath, connect_timeout, header, postData, src_filePath, zip_pwd)
  end,
  set_user_profile_head = function(file_path_, token_, cb_)
    local uin_ = AccountManager:getUin()
    if uin_ and 1000 <= uin_ then
      local md5_ = gFunc_getBigFileMd5(file_path_)
      Log("md5_=" .. md5_)
      local ext_ = getFileExt(file_path_)
      local url_ = g_http_root_map .. "miniw/profile?act=set_usr_header&" .. token_ .. "&md5=" .. md5_ .. "&ext=" .. ext_ .. "&" .. http_getS1Map()
      Log(url_)
      ns_http.func.rpc_string(url_, cb_)
    else
      Log("can not get uin_=" .. (uin_ or "nil"))
      ns_http.func.tipsNoUin()
    end
  end,
  reset_user_profile_head = function(cb_)
    local uin_ = AccountManager:getUin()
    if uin_ and 1000 <= uin_ then
      local url_ = g_http_root_map .. "miniw/profile?act=set_usr_header&del=1&" .. http_getS1Map()
      print("[\230\129\162\229\164\141\229\164\180\229\131\143]-\232\175\183\230\177\130url=", url_)
      ns_http.func.rpc_string(url_, cb_)
    else
      print("[\230\129\162\229\164\141\229\164\180\229\131\143]-\232\175\183\230\177\130\229\164\177\232\180\165 can not get uin_=" .. (uin_ or "nil"))
      ns_http.func.tipsNoUin()
    end
  end,
  set_user_profile_head2 = function(file_path_, token_, cb_)
    local uin_ = AccountManager:getUin()
    if uin_ and 1000 <= uin_ then
      local md5_ = gFunc_getBigFileMd5(file_path_)
      Log("md5_=" .. md5_)
      local ext_ = getFileExt(file_path_)
      local url_ = g_http_root_map .. "miniw/profile?act=set_usr_header2&" .. token_ .. "&md5=" .. md5_ .. "&ext=" .. ext_ .. "&" .. http_getS1Map()
      Log(url_)
      ns_http.func.rpc_string(url_, cb_)
    else
      Log("can not get uin_=" .. (uin_ or "nil"))
      ns_http.func.tipsNoUin()
    end
  end,
  take_photo_upload = function(file_path_, token_, cb_)
    local uin_ = AccountManager:getUin()
    if uin_ and 1000 <= uin_ then
      local md5_ = gFunc_getBigFileMd5(file_path_)
      Log("md5_=" .. md5_)
      local ext_ = getFileExt(file_path_)
      local url_ = g_http_root_map .. "miniw/map?act=upload_pic_ret&" .. token_ .. "&md5=" .. md5_ .. "&ext=" .. ext_ .. "&" .. http_getS1Map()
      Log(url_)
      ns_http.func.rpc_string(url_, cb_)
    else
      Log("can not get uin_=" .. (uin_ or "nil"))
      ns_http.func.tipsNoUin()
    end
  end,
  set_user_profile_photo = function(file_path_, seq_, token_, cb_)
    local uin_ = AccountManager:getUin()
    if uin_ and 1000 <= uin_ then
      local md5_ = gFunc_getBigFileMd5(file_path_)
      Log("md5_=" .. md5_)
      local ext_ = getFileExt(file_path_)
      local url_ = g_http_root_map .. "miniw/profile?act=set_usr_photo&" .. token_ .. "&seq=" .. seq_ .. "&md5=" .. md5_ .. "&ext=" .. ext_ .. "&" .. http_getS1Map()
      Log(url_)
      ns_http.func.rpc_string(url_, cb_)
    else
      Log("can not get uin_=" .. (uin_ or "nil"))
      ns_http.func.tipsNoUin()
    end
  end,
  set_user_ar_tex = function(file_path_, seq_, token_, cb_)
    local uin_ = AccountManager:getUin()
    if uin_ and 1000 <= uin_ then
      local md5_ = gFunc_getBigFileMd5(file_path_)
      Log("md5_=" .. md5_)
      local url_ = g_http_root_map .. "miniw/profile?act=set_custom_skin&" .. token_ .. "&seq=" .. seq_ .. "&md5=" .. md5_ .. "&" .. http_getS1Map()
      if string.find(file_path_, "png_") then
        url_ = url_ .. "&ext=png_"
      else
        url_ = url_ .. "&ext=png"
      end
      Log("set_user_ar_tex:" .. url_)
      ns_http.func.rpc_string(url_, cb_)
    else
      Log("can not get uin_=" .. (uin_ or "nil"))
      ns_http.func.tipsNoUin()
    end
  end,
  set_user_photo = function(file_path_, act, seq_, token_, cb_)
    local uin_ = AccountManager:getUin()
    if uin_ and 1000 <= uin_ then
      local md5_ = gFunc_getBigFileMd5(file_path_)
      Log("md5_=" .. md5_)
      local url_ = g_http_root_map .. "miniw/profile?act=" .. act .. "&" .. token_ .. "&seq=" .. seq_ .. "&md5=" .. md5_ .. "&" .. http_getS1Map()
      if string.find(file_path_, "png_") then
        url_ = url_ .. "&ext=png_"
      else
        url_ = url_ .. "&ext=png"
      end
      Log("set_user_ar_tex:" .. url_)
      ns_http.func.rpc(url_, cb_, nil, nil, true)
    else
      Log("can not get uin_=" .. (uin_ or "nil"))
      ns_http.func.tipsNoUin()
    end
  end,
  del_user_ar_tex = function(seq_, cb_)
    local uin_ = AccountManager:getUin()
    if uin_ and 1000 <= uin_ then
      local url_ = g_http_root_map .. "miniw/profile?act=set_custom_skin&del=1&seq=" .. seq_ .. "&" .. http_getS1Map()
      Log(url_)
      ns_http.func.rpc_string(url_, cb_)
    else
      Log("can not get uin_=" .. (uin_ or "nil"))
      ns_http.func.tipsNoUin()
    end
  end,
  del_user_profile_photo = function(seq_, cb_)
    local uin_ = AccountManager:getUin()
    if uin_ and 1000 <= uin_ then
      local url_ = g_http_root_map .. "miniw/profile?act=set_usr_photo&del=1&seq=" .. seq_ .. "&" .. http_getS1Map()
      Log(url_)
      ns_http.func.rpc_string(url_, cb_)
    else
      Log("can not get uin_=" .. (uin_ or "nil"))
      ns_http.func.tipsNoUin()
    end
  end,
  unlockCost = function(action_, cb_)
    local uin_ = AccountManager:getUin()
    if uin_ and 1000 <= uin_ then
      local url_ = g_http_root_map .. "miniw/profile?v=2&act=unlock&tp=" .. action_ .. "&" .. http_getS1Map()
      Log(url_)
      ns_http.func.rpc_string(url_, cb_)
    else
      Log("can not get uin_=" .. (uin_ or "nil"))
      ns_http.func.tipsNoUin()
    end
  end,
  tipsNoUin = function()
    ShowGameTips("\230\130\168\232\191\152\230\156\170\230\136\144\229\138\159\231\153\187\229\189\149\230\184\184\230\136\143\239\188\140\232\175\183\230\163\128\230\159\165\231\189\145\231\187\156\230\152\175\229\144\166\232\191\158\230\142\165\230\173\163\229\184\184\227\128\130", 3)
  end,
  url_encode = function(s)
    s = string.gsub(s, "([^%w%.%- ])", function(c)
      return string.format("%%%02X", string.byte(c))
    end)
    return string.gsub(s, " ", "+")
  end,
  url_decode = function(s)
    s = string.gsub(s, "%%(%x%x)", function(h)
      return string.char(tonumber(h, 16))
    end)
    return s
  end,
  base64_encode = function(str_, not_http_get)
    local ret64_ = ns_std_base64.encodeBase64(str_, ns_http.std_b64chars)
    if not_http_get then
      return ret64_
    else
      ret64_ = string.gsub(ret64_, "+", "-")
      ret64_ = string.gsub(ret64_, "/", ";")
      ret64_ = string.gsub(ret64_, "=", "_")
      return ret64_
    end
  end,
  base64_decode = function(str64_, not_http_get)
    local s_ = string.gsub(str64_, "-", "+")
    s_ = string.gsub(s_, ";", "/")
    s_ = string.gsub(s_, "_", "=")
    s_ = string.gsub(s_, " ", "+")
    return ns_std_base64.decodeBase64(s_, ns_http.std_b64chars)
  end
}
ns_http_sec = {
  g_myb64chars = "Vg21WQ5KdRt0yNpc" .. "r9m4O3PoHaZvsLe" .. "CY8FjSwiTkUbuEBIJ" .. "lAG7fqXM6xDnzh-;",
  encodeS7Url = function(url_)
    if ns_version and ns_version.s7 == 0 then
      Log("no s7")
      return url_
    else
      Log("encodeS7Url=" .. url_)
    end
    local url_new_ = url_ .. "&s7e=1"
    local pos_ = string.find(url_new_, "?")
    if pos_ and 10 < pos_ then
      local u1 = string.sub(url_new_, 1, pos_)
      local u2 = string.sub(url_new_, pos_ + 1)
      local u2sec, s7t = ns_http_sec.getS7(u2)
      url_new_ = u1 .. "s7=" .. u2sec .. "&s7t=" .. s7t
    end
    return url_new_
  end,
  getS7 = function(s7key)
    local u2sec = ns_http_sec.ToMyBase64(s7key)
    local md5 = gFunc_getmd5("s7" .. (u2sec or ""))
    local s7t = string.sub(md5, 7, 11)
    return u2sec, s7t
  end,
  ToMyBase64 = function(str_)
    local ret64_ = ns_std_base64.encodeBase64(str_, ns_http_sec.g_myb64chars)
    if not not_http_get then
      ret64_ = string.gsub(ret64_, "=", "_")
    end
    return ret64_
  end,
  get_tk_sum = function(content)
    local md5 = gFunc_getmd5("_tk_" .. (content or ""))
    local ret = string.sub(md5, 7, 11)
    return ret
  end
}
ns_std_base64 = {
  encodeBase64 = function(source_str, seq_)
    if not source_str then
      return ""
    elseif #source_str <= 0 then
      return ""
    end
    local b64chars = seq_
    local s64 = ""
    local str = source_str
    while 0 < #str do
      local bytes_num = 0
      local buf = 0
      for byte_cnt = 1, 3 do
        buf = buf * 256
        if 0 < #str then
          buf = buf + string.byte(str, 1, 1)
          str = string.sub(str, 2)
          bytes_num = bytes_num + 1
        end
      end
      for group_cnt = 1, bytes_num + 1 do
        local b64char = math.fmod(math.floor(buf / 262144), 64) + 1
        s64 = s64 .. string.sub(b64chars, b64char, b64char)
        buf = buf * 64
      end
      for fill_cnt = 1, 3 - bytes_num do
        s64 = s64 .. "="
      end
    end
    return s64
  end,
  decodeBase64 = function(str64, seq)
    if not str64 then
      return ""
    elseif #str64 <= 0 then
      return ""
    end
    local b64chars = seq
    local temp = {}
    for i = 1, 64 do
      temp[string.sub(b64chars, i, i)] = i
    end
    temp["="] = 0
    local str = ""
    for i = 1, #str64, 4 do
      if i > #str64 then
        break
      end
      local data = 0
      local str_count = 0
      for j = 0, 3 do
        local str1 = string.sub(str64, i + j, i + j)
        if not temp[str1] then
          return
        end
        if temp[str1] < 1 then
          data = data * 64
        else
          data = data * 64 + temp[str1] - 1
          str_count = str_count + 1
        end
      end
      for j = 16, 0, -8 do
        if 0 < str_count then
          str = str .. string.char(math.floor(data / math.pow(2, j)))
          data = math.mod(data, math.pow(2, j))
          str_count = str_count - 1
        end
      end
    end
    local last = tonumber(string.byte(str, string.len(str), string.len(str)))
    if last == 0 then
      str = string.sub(str, 1, string.len(str) - 1)
    end
    return str
  end
}

function check_http_image_jpg(filename)
  return filename
end

asy_upload = {
  ErrorCode = {
    OK = 0,
    RPC_PRE_ERROR = 1,
    UPLOAD_TOKEN_ERROR = 2,
    BIND_ERROR = 3,
    RPC_UPLOAD_ERROR = 4
  },
  photo = function(self, path, bind_act, seq)
    local _, upload_pre_ret = self:upload_pre("upload_pre_photo")
    if string.sub(upload_pre_ret, 1, 3) == "ok:" then
      local upload_url = string.sub(upload_pre_ret, 4)
      upload_url = string_trim(upload_url)
      upload_url = upload_url .. "&no_conv=1"
      local _, upload_ret, upload_token = self:upload_md5_file(path, upload_url)
      if upload_ret then
        if upload_token and string.sub(upload_token, 1, 3) == "ok:" then
          local sub_token = string.sub(upload_token, 4)
          sub_token = string_trim(sub_token)
          local _, bind_ret = self:set_photo_binduser(path, bind_act, seq, sub_token)
          if bind_ret and bind_ret.ret == 0 then
            return self.ErrorCode.OK, bind_ret
          else
            return self.ErrorCode.RPC_UPLOAD_ERROR, bind_ret
          end
        else
          return self.ErrorCode.RPC_UULOAD_ERROR, upload_token
        end
      else
        return self.ErrorCode.RPC_UULOAD_ERROR, upload_ret
      end
    else
      if string.find(upload_pre_ret, "noRealNameMobile") then
        if string.find(upload_pre_ret, "00") then
          ShowGameTipsWithoutFilter(GetS(22037), 3)
        elseif string.find(upload_pre_ret, "01") then
          ShowGameTipsWithoutFilter(GetS(10643), 3)
        elseif string.find(upload_pre_ret, "10") then
          ShowGameTipsWithoutFilter(GetS(100218), 3)
        end
      end
      return self.ErrorCode.RPC_PRE_ERROR, upload_pre_ret
    end
  end,
  upload_pre = function(self, act)
    local upload_pre_url = g_http_root_map .. "miniw/profile?act=" .. act .. "&" .. addUploadNodeInfo() .. "&" .. http_getRealNameMobileSum() .. "&" .. http_getS1Map()
    return http_get_string_with_rpc(upload_pre_url)
  end,
  upload_pre2 = function(self, url)
    while not ns_http do
      threadpool:wait(0)
    end
    local timeout = timeout or config and config.timeout or 30
    local seq = gen_gid()
    ns_http.func.rpc(url, function(ret, token)
      threadpool:notify(seq, ErrorCode.OK, ret, token)
    end)
    return threadpool:wait(seq, timeout, tick)
  end,
  upload_md5_file = function(self, path, upload_url, timeout, tick)
    while not ns_http do
      threadpool:wait(0)
    end
    timeout = timeout or config and config.timeout or 30
    local seq = gen_gid()
    
    local function upload_cb_(ret_, token_)
      if token_ ~= "progress" then
        if ret_ == 200 then
          threadpool:notify(seq, ErrorCode.OK, ret_, token_)
        else
          threadpool:notify(seq, ErrorCode.FAILED, ret_, token_)
        end
      end
    end
    
    ns_http.func.upload_md5_file(path, upload_url, upload_cb_)
    return threadpool:wait(seq, timeout, tick)
  end,
  set_photo_binduser = function(self, path, act, bindSeq, sub_token)
    while not ns_http do
      threadpool:wait(0)
    end
    timeout = timeout or config and config.timeout or 30
    local seq = gen_gid()
    ns_http.func.set_user_photo(path, act, bindSeq, sub_token, function(ret, token)
      threadpool:notify(seq, ErrorCode.OK, ret, token)
    end)
    return threadpool:wait(seq, timeout, tick)
  end
}

function TipsByHttpTimeCheckError(ret)
  if ret == 9999 then
    ShowGameTipsWithoutFilter(GetS(70456))
    return true
  end
  return false
end

function GetDomainNameFromUrl(url)
  local i = string.find(url, ":", 9)
  i = i or string.find(url, "/", 9)
  if i then
    return string.sub(url, 1, i - 1)
  end
  return url
end

function GetHttpCmdFromUrl(url)
  local i = string.find(url, "?")
  if i then
    local short_url = string.sub(url, 1, i - 1)
    local j = string.find(short_url, "/", 9)
    if j then
      return string.sub(short_url, j)
    end
  end
  return url
end

function OpenNetWorkDebugUI()
end

function getUrlSafeInfoWithSortMd5(url, key, post_, mini_auth, mini_payload)
  return Md5Sgin:GetMd5ByStringParam(url, key, post_, mini_auth, mini_payload)
end

function ns_http.func.rpc_sort_md5_do_post(url_, callback_, key, post_, bNoAddParam, user_data_, pri_, sec_, header_, setHttps_, mini_auth, mini_payload, connect_timeout_, timeout_)
  if not ifNetworkStateOK(true) then
    if callback_ then
      callback_(nil, -1, user_data_)
    end
    return
  end
  if type(pri_) ~= "number" then
    pri_ = pri_ and 1 or 0
  end
  print("rpc_sort_md5_do_post url is", url_)
  local long_url_ = bNoAddParam and url_ or url_addParams(url_)
  local timestamp = getServerTime() or os.time()
  if bNoAddParam and not string.find(long_url_, "?") then
    long_url_ = long_url_ .. "?timestamp=" .. timestamp
  else
    long_url_ = long_url_ .. "&timestamp=" .. timestamp
  end
  local safeInfoStr = getUrlSafeInfoWithSortMd5(long_url_, key, post_, mini_auth, mini_payload)
  long_url_ = long_url_ .. "&sign=" .. safeInfoStr
  print("rpc......", long_url_)
  if sec_ then
    long_url_ = ns_http_sec.encodeS7Url(long_url_)
    print("rpc encode......", long_url_)
  else
    Log("rpc_without_s7t=" .. long_url_)
  end
  
  local function _callback(_http_code, _ret, ...)
    if callback_ then
      callback_(_ret, _http_code, user_data_, ...)
    end
  end
  
  local secKey = ""
  local ca_path = ""
  MiniHttp.Post(long_url_, _callback, secKey, header_ or "", post_ or "", ca_path, pri_ or 0, connect_timeout_, timeout_)
end

function ns_http.func:clearHeader()
  return ns_http.func.appendHeader(self, nil, "")
end

function ns_http.func:appendHeader(key, value)
  local subParam = ""
  if key and type(key) == "string" then
    subParam = key .. ":"
  end
  if value and type(value) == "string" then
    if value == "" then
      ns_http.http_header = ""
      return self, ""
    end
    subParam = subParam .. value
  end
  if subParam ~= "" then
    if ns_http.http_header ~= "" then
      subParam = "\r\n" .. subParam
    end
    ns_http.http_header = ns_http.http_header .. subParam
  end
  return self, ns_http.http_header
end

function ns_http.func:appendHeader_json()
  return ns_http.func.appendHeader(self, "Content-Type", "application/json")
end

function ns_http.func:appendHeader_payload()
  return ns_http.func.appendHeader(self, g_GetHeaderNamePayload(), g_GetMiniPayload())
end

function ns_http.func:appendHeader_auth()
  return ns_http.func.appendHeader(self, g_GetHeaderNameAuth(), g_GetMiniAuth())
end

function js_getUrlParams()
  local uin_ = AccountManager:getUin() or 0
  if uin_ < 1000 then
    uin_ = get_default_uin()
  end
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local apiid_ = GetClientInfo():getApiId() or "nil"
  local lang_ = get_game_lang() or "nil"
  local cnty_ = get_game_country() or "nil"
  local headInd_ = GetHeadIconIndex() or "nil"
  local s2, _, s2t = get_login_sign()
  local now_ = os.time()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local md5_ = gFunc_getmd5(now_ .. s2 .. uin_)
  local nickname_ = gFunc_urlEscape(AccountManager:getNickName())
  if (Android and Android:IsAndroidChannel(apiid_) or GetClientInfo():isApple()) and SdkManager.setUrlAuth then
    local urlParams = {
      uin = uin_,
      ver = ver_,
      apiid = apiid_,
      lang = lang_,
      country = cnty_,
      auth = md5_,
      time = now_,
      s2 = s2,
      s2t = s2t,
      headeIndex = headInd_,
      nickname = nickname_,
      timeZone = tonumber(GameZoneCsv:getTimeZone(gFunc_getCountry()))
    }
    local params = JSON:encode(urlParams)
    SdkManager:setUrlAuth(params)
    return
  end
  local urlParams_ = {
    uin = uin_,
    ver = ver_,
    apiid = apiid_,
    lang = lang_,
    country = cnty_,
    auth = md5_,
    time = now_,
    s2t = s2t,
    headeIndex = headInd_,
    nickname = nickname_,
    timeZone = tonumber(GameZoneCsv:getTimeZone(gFunc_getCountry()))
  }
  local params = JSON:encode(urlParams_)
  print("set url param pc ", params)
  return params or ""
end

function ns_http.func.rpc_sortMd5(url_, callback_, key, bNoAddParam, user_data_, pri_, sec_, connect_timeout_, timeout_)
  if not ifNetworkStateOK(true) then
    if callback_ then
      callback_(nil, nil, -1)
    end
    return
  end
  if type(pri_) ~= "number" then
    pri_ = pri_ and 1 or 0
  end
  print("rpc_sortMd5 url is", url_)
  local long_url_ = bNoAddParam and url_ or url_addParams(url_)
  local timestamp = getServerTime() or os.time()
  long_url_ = long_url_ .. "&timestamp=" .. timestamp
  local safeInfoStr = getUrlSafeInfoWithSortMd5(long_url_, key)
  local task_ = {
    url = long_url_,
    callback = callback_,
    time = os.time(),
    user_data = user_data_,
    id = 0,
    ret_type = "string"
  }
  long_url_ = long_url_ .. "&sign=" .. safeInfoStr
  print("rpc......", long_url_)
  if sec_ then
    long_url_ = ns_http_sec.encodeS7Url(long_url_)
    print("rpc encode......", long_url_)
  else
    Log("rpc_without_s7t=" .. long_url_)
  end
  
  local function onUrlCallBack(nRetCode, sResponse)
    threadpool:work(function()
      if callback_ then
        if nRetCode == 200 then
          callback_(sResponse, user_data_, nRetCode)
        else
          MiniLog("error  Request[" .. nRetCode .. "]:", long_url_)
          callback_("", user_data_, nRetCode)
        end
      end
    end)
  end
  
  local secKey = ""
  local ca_path = ""
  MiniHttp.Get(long_url_, onUrlCallBack, secKey, ca_path, pri_, connect_timeout_, timeout_)
end

function ns_http.func.rpc_string_raw_ex(url_, callback_, user_data_, pri_, sec_, connect_timeout_, timeout_)
  if not ifNetworkStateOK(true) then
    if callback_ then
      callback_()
    end
    return
  end
  if type(pri_) ~= "number" then
    pri_ = pri_ and 1 or 0
  end
  local task_ = {
    url = url_,
    callback = callback_,
    time = os.time(),
    user_data = user_data_,
    id = 0,
    ret_type = "string"
  }
  if sec_ then
    url_ = ns_http_sec.encodeS7Url(url_)
    print("async rpc encode......", url_)
  else
    Log("async_rpc_without_s7t=" .. url_)
  end
  
  local function onUrlCallBack(nRetCode, sResponse)
    if callback_ then
      if nRetCode == 200 then
        callback_(sResponse, user_data_)
      else
        MiniLog("error rpc_string_business Request[" .. nRetCode .. "]:", url_)
        callback_(nil, user_data_)
      end
    end
  end
  
  local secKey = ""
  local ca_path = ""
  MiniHttp.Get(url_, onUrlCallBack, secKey, ca_path, pri_, connect_timeout_, timeout_)
end

function ns_http.func.rpc_http_post(url_, callback_, user_data_, post_, header_, connect_timeout_, timeout_)
  if not ifNetworkStateOK(true) then
    if callback_ then
      callback_()
    end
    return
  end
  
  local function onUrlCallBack(...)
    local results = {
      ...
    }
    local httpCode, retStr, curlCode = unpack(results)
    if callback_ then
      callback_(httpCode, retStr, curlCode, user_data_)
    end
  end
  
  local secKey = ""
  local ca_path = ""
  MiniHttp.Post(url_, onUrlCallBack, secKey, header_ or "", post_ or "", ca_path, 0, connect_timeout_, timeout_)
end
