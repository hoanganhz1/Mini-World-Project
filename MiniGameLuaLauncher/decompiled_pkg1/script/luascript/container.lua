if not loadwwwcache then
  return
end
local config = loadwwwcache("config")
local msgpack = loadwwwcache("MessagePack")
local class = loadwwwcache("class")
local threadpool = _G.threadpool
local class = _G.class
if not class then
  return
end
local g_timestart = 1483200000000
local ErrorCode = _G.ErrorCode
local StdioRoot = LuaInterface:getStdioRoot()
msgpack.set_number("float")
msgpack.set_array("without_hole")
local key_url_10 = "http://hwacchm.mini1.cn:4000/"
local key_url_11 = "http://acchm.miniworldplus.com:4000/"
local Status = {
  "NONE",
  "REGISTERSERVICES",
  "REGISTERSTUBS",
  "INIT",
  "RUNNING",
  "STOPPING",
  "STOPPED",
  "RELOADING",
  "RELOADED"
}
for i, v in ipairs(Status) do
  Status[v] = i
end
local WebSocketState = {
  READYSTATE_NONE = -1,
  READYSTATE_CONNECTING = 0,
  READYSTATE_OPEN = 1,
  READYSTATE_CLOSING = 2,
  READYSTATE_CLOSED = 3
}
local WebSocketStateStr = {
  Web0 = "READYSTATE_NONE",
  Web1 = "READYSTATE_CONNECTING",
  Web2 = "READYSTATE_OPEN",
  Web3 = "READYSTATE_CLOSING",
  Web4 = "READYSTATE_CLOSED"
}

local function GetNetworkStatusCode()
  return 1
end

class.define("WebSocketConnection", {
  socket = nil,
  msglist = nil,
  container = nil,
  url = nil,
  delay = 0,
  valid = false,
  token = nil,
  ip = nil,
  port = nil,
  is_doing_rpc = false,
  authed = false,
  auth_func = nil,
  errorcode = nil,
  errorinfo = nil,
  timediff = 0,
  sendts = nil,
  constructor = function(self, container)
    self.msglist = {}
    self.container = container
  end,
  start = function(self)
    self.token = nil
    self.authed = false
    if self.valid then
      return
    end
    self.valid = true
    if self.container.cfg.standalone == true then
      return
    end
  end,
  seterrorinfo = function(self, code, info)
    print("[account]-seterrorinfo code=", code, ",info=", info)
    self.errorcode = code
    self.errorinfo = info
  end,
  heartbeat = function(self, isLogin)
    local TAG = "[account]-"
    local conn_seq = gen_gid()
    print(TAG, "heartbeat 1111   conn_seq = ", conn_seq)
    local code = threadpool:wait(conn_seq, 10, function()
      if self.state == WebSocketState.READYSTATE_OPEN then
        threadpool:notify(conn_seq, ErrorCode.OK)
      end
    end)
    print(TAG, "heartbeat state is open? code = " .. code)
    if code ~= ErrorCode.OK then
      self.delay = 10000
      return code
    end
    local seq = gen_gid()
    local reconnectReq = false
    if self.token and not self.authed then
      reconnectReq = true
      if self.login_common_param then
        if self.newToken then
          print("container use newToken =", self.newToken)
          self:sendnow({
            3,
            seq,
            self.newToken,
            self.login_common_param
          })
        else
          self:sendnow({
            0,
            seq,
            self.token,
            self.login_common_param
          })
        end
      else
        self:sendnow({
          0,
          seq,
          self.token
        })
      end
    else
      self:sendnow({0, seq})
    end
    print(TAG, "heartbeat after sendnow")
    local msec = threadpool:msec()
    local code, result, other = threadpool:wait(seq, 20)
    self.delay = threadpool:msec() - msec
    print(TAG, "heartbeat ping delay ms: " .. tostring(self.delay) .. " [" .. tostring(seq) .. "] \229\191\131\232\183\179\232\191\148\229\155\158 " .. tostring(code) .. (other and table.tostring and table.tostring(other) or "nil"))
    if code == ErrorCode.OK then
      self.authed = true
      print(TAG, "heartbeat sign result=", result)
      if result and result ~= "" then
        self.sign = result
      end
      self.other = other
      self:setCountryCode(other)
      self:updateV2LoginToken(other)
      if isLogin or reconnectReq then
        print(TAG, "\229\143\130\230\149\176\233\128\143\228\188\160\229\138\159\232\131\189 \229\191\131\232\183\179\233\170\140\232\175\129OK")
        threadpool:work(function()
          threadpool:wait(0)
          if g_sendCommonParam then
            g_sendCommonParam()
          end
        end)
        local authinfo = unpack(other)
        if authinfo then
          print(TAG, "[MiniMutualParams]\229\191\131\232\183\179\233\170\140\232\175\129OK token\231\153\187\229\189\149\232\191\148\229\155\158")
          g_SetMutualParamsWhenLogin(authinfo.mini_auth, authinfo.mini_token, "token")
        end
      end
    else
      if code == ErrorCode.ACCOUNT_AUTHINFO_NOT_OK then
        self.token = nil
        self.authed = nil
        self.sign = nil
        self.login_common_param = nil
      else
      end
    end
    return code
  end,
  setCountryCode = function(self, otherData)
    if otherData then
      local authinfo, baseinfo = unpack(otherData)
      if authinfo and authinfo.country and authinfo.country ~= "" then
        if gFunc_setCountry and gFunc_getCountry and gFunc_getCountry(true) == "" then
          gFunc_setCountry(authinfo.country)
        end
        if ReportMgr and ReportMgr.setCountry then
          ReportMgr:setCountry(authinfo.country)
        end
      end
    end
  end,
  updateV2LoginToken = function(self, otherData)
    if otherData then
      local authinfo, baseinfo = unpack(otherData)
      if authinfo and authinfo.mini_auth and authinfo.mini_auth ~= "" and AccountManager then
        AccountManager:updateV2Token(authinfo.mini_auth)
      end
    end
  end,
  push = function(self, msg)
    table.insert(self.msglist, msg)
  end,
  recv = function(self)
    if #self.msglist > 0 then
      local packdata = table.remove(self.msglist, 1)
      if packdata then
        local msg = self:decode(packdata)
        if msg and #msg ~= 6 then
          local msg_type = msg[1]
          if msg_type == 1 then
            local seq = msg[2]
            local code = msg[3]
            local result = msg[4]
            local other = msg[5]
            threadpool:notify(seq, code, result, other)
          else
            local svr_ts = msg[3] + g_timestart
            self.timediff = svr_ts - threadpool:msec()
            if GetClientInfo and GetClientInfo().updateSvrTime then
              GetClientInfo():updateSvrTime(svr_ts / 1000)
            end
            print("netstate \230\156\141\229\138\161\231\171\175\229\191\131\232\183\179")
            if threadpool.running then
              self:sendnow({
                1,
                msg[2]
              })
            else
              threadpool:work(function()
                self:sendnow({
                  1,
                  msg[2]
                })
              end)
            end
          end
          return nil
        else
          return msg
        end
      end
    end
  end,
  adjust_sec = function(self, sec)
    self.timediff = (sec - threadpool:now()) * 1000
  end,
  send = function(self, data)
    local TAG = "[account]-"
    local ostime = os.time()
    self.sendts = self.sendts or ostime
    if not self.isopen or ostime - self.sendts >= 300 then
      self.sendts = ostime
      self:closesocket()
      if not self:connect() then
        MiniLog(TAG, "websocket_fail connect finish")
        return ErrorCode.NETWORK_ERROR
      end
      local conn_seq = gen_gid()
      threadpool:wait(conn_seq, 3, function()
        if self.isopen then
          MiniLog(TAG, "\233\135\141\230\150\176\232\191\158\230\142\165")
          if not self.login_common_param then
            MiniLog(TAG, "\233\135\141\232\191\158\233\156\128\232\166\129\232\161\165\229\133\133\229\191\133\232\166\129\229\143\130\230\149\176")
            local common_param
            if g_generateCommonParamForServer then
              local scene_info = {
                scene_id = "",
                card_id = "",
                comp_id = "",
                event_code = "",
                cid_type = "",
                cid = ""
              }
              common_param = g_generateCommonParamForServer(scene_info, "", "user")
              common_param.reconnect = 1
              common_param.is_login = 0
            end
            self.login_common_param = common_param
          end
          threadpool:notify(conn_seq)
        else
          MiniLog(TAG, "\230\156\170\233\135\141\230\150\176\232\191\158\230\142\165")
        end
      end)
    end
    self.sendts = ostime
    if not self.isopen then
      MiniLog(TAG, "websocket_fail send connect failed")
      return ErrorCode.NETWORK_ERROR
    end
    if not self.authed and self.token then
      self:heartbeat()
    end
    if not self.authed then
      local autoCode = self:auth()
      MiniLog(TAG, "netstate autoCode = ", autoCode)
    end
    if not self.authed then
      local finalCode = self.errorcode or ErrorCode.NETWORK_ERROR
      MiniLog(TAG, "websocket_fail authed failed", finalCode)
      return finalCode, self.errorinfo
    end
    local packdata = self:encode(data)
    if self.socket then
      self.socket:send(packdata, string.len(packdata))
    end
    return ErrorCode.OK
  end,
  sendnow = function(self, data)
    local TAG = "[account]"
    local ostime = g_curtime
    self.sendts = self.sendts or ostime
    local packdata = self:encode(data)
    if self.isopen and ostime - self.sendts < 300 then
      self.sendts = ostime
      if self.socket then
        self.socket:send(packdata, string.len(packdata))
      end
      return ErrorCode.OK
    else
      self.sendts = ostime
      self:closesocket()
      if not self:connect() then
        print("websocket_fail sendnow connect finish")
        return ErrorCode.NETWORK_ERROR
      end
      local conn_seq = gen_gid()
      threadpool:wait(conn_seq, 3, function()
        if self.isopen then
          threadpool:notify(conn_seq)
        end
      end)
      if self.isopen then
        if self.socket then
          self.socket:send(packdata, string.len(packdata))
        end
        return ErrorCode.OK
      else
        print("websocket_fail sendnow isopen fail")
        return ErrorCode.NETWORK_ERROR
      end
    end
  end,
  close = function(self, isRemoveCallback)
    local socket = self.socket
    if socket then
      self.socket = nil
      local container = self.container
      local u2conn = container.u2conn
      u2conn[socket] = nil
      if LuaWebSocketMgr then
        LuaWebSocketMgr:closeLuaWebSocket(socket)
      elseif CSMgr then
        CSMgr:closeLuaWebSocket(socket)
      end
      self.authed = false
      self.token = nil
      self.msglist = {}
      if isRemoveCallback then
        self.auth_func = nil
      end
      self.is_doing_rpc = false
    end
  end,
  closesocket = function(self)
    local socket = self.socket
    if socket then
      self.socket = nil
      local container = self.container
      local u2conn = container.u2conn
      if LuaWebSocketMgr then
        LuaWebSocketMgr:closeLuaWebSocket(socket)
      elseif CSMgr then
        CSMgr:closeLuaWebSocket(socket)
      end
      u2conn[socket] = nil
    end
  end,
  state = {
    get = function(self)
      return self.socket and self.socket:getState() or -1
    end
  },
  isopen = {
    get = function(self)
      return self.state == WebSocketState.READYSTATE_OPEN
    end
  },
  connect = function(self)
    if isEducationalVersion then
      return
    end
    local TAG = "[account]-"
    MiniLog(TAG, "connect to server", self.socket, self.isopen, self.connectting)
    if self.socket and self.isopen then
      return self
    end
    if self.connectting then
      return
    end
    self.connectting = true
    self.url = LoadWWWFile("conn")
    if self.url and TechRecordUtils and TechRecordUtils.RecordResp then
      local _, port = self.url:match("ws://([^:]+):(%d+)")
      local _userData = {standby3 = "false", standby5 = port}
      TechRecordUtils.RecordResp("10000", ETechRecordType.WebSocket_GetRomoteUrl, ETechRecordCode.OK, nil, nil, _userData)
    end
    if not self.url or self.url == "" then
      if TechRecordUtils and TechRecordUtils.RecordReq then
        local _userData = {standby3 = "true"}
        TechRecordUtils.RecordReq("10000", ETechRecordType.WebSocket_GetRomoteUrl, nil, _userData)
      end
      local seq = gen_gid()
      ns_http.func.rpc_string(LuaInterface:geturl() .. "conn", function(_ret, _user_data, _http_Code, _curl_code)
        if not _http_Code or _http_Code == -1 then
          threadpool:work(function()
            threadpool:wait(0)
            threadpool:notify(seq, ETechRecordCode.Bad_Network, _ret, _user_data, _http_Code, _curl_code)
          end)
        elseif _http_Code == 0 then
          threadpool:notify(seq, ETechRecordCode.Bad_HTTP, _ret, _user_data, _http_Code, _curl_code)
        else
          threadpool:notify(seq, ErrorCode.OK, _ret, _user_data, _http_Code, _curl_code)
        end
      end)
      local code, url, _, http_code, curl_code = threadpool:wait(seq, 10)
      local http_data
      local error_code = ETechRecordCode.OK
      if http_code then
        http_data = {}
        http_data.http_code = http_code
        http_data.curl_code = curl_code
        if http_code ~= ERpcHttpCode.Http_OK then
          error_code = ETechRecordCode.Bad_Network
        end
      elseif not url then
        error_code = ETechRecordCode.Data_Empty
      end
      MiniLog(TAG, "container connect code=", code, ",http_code=", http_code, ",curl_code=", curl_code, ",url=", url, gDebugTraceback())
      if code == ErrorCode.OK and url then
        if TechRecordUtils and TechRecordUtils.RecordResp then
          local _, port = url:match("ws://([^:]+):(%d+)")
          local _userData = {standby3 = "true", standby5 = port}
          TechRecordUtils.RecordResp("10000", ETechRecordType.WebSocket_GetRomoteUrl, ErrorCode.OK, nil, http_data, _userData)
        end
        self.url = url
        local conn_str = "return \"" .. url .. "\"\n"
        SaveWWWFile("conn", xxtea.encrypt_zip(conn_str, #conn_str, "b64"))
      else
        if TechRecordUtils and TechRecordUtils.RecordResp then
          local _userData = {standby3 = "true"}
          TechRecordUtils.RecordResp("10000", ETechRecordType.WebSocket_GetRomoteUrl, error_code, nil, http_data, _userData)
        end
        self.connectting = nil
        return false
      end
    end
    local env = get_game_env()
    if not self.url then
      return self
    end
    local ip, port = self.url:match("ws://([^:]+):(%d+)")
    self.ip = ip
    self.port = port and tonumber(port) or 80
    MiniLog(TAG, "get conn url", self.url, "ip ", ip, "port", port)
    local container = self.container
    local u2conn = container.u2conn
    if self.socket then
      local old = self.socket
      if LuaWebSocketMgr then
        LuaWebSocketMgr:closeLuaWebSocket(old)
      elseif CSMgr then
        CSMgr:closeLuaWebSocket(old)
      end
      u2conn[old] = nil
      self.socket = nil
      self.authed = false
    end
    MiniLog(TAG, "\230\150\176\229\187\186\232\191\158\230\142\165")
    local s
    if LuaWebSocketMgr then
      s = LuaWebSocketMgr:openLuaWebSocket(self.url)
    elseif CSMgr then
      s = CSMgr:openLuaWebSocket(self.url)
    end
    self.socket = s
    if s then
      s:setLuaCallback("OnWebSocketDataCallback")
      s:setLuaStateCallback("OnWebSocketStateChangeCallback")
      u2conn[s] = self
    end
    self.connectting = nil
    return true
  end,
  destroy = function(self)
    self.valid = false
  end,
  encode = function(self, data)
    if config.xxtea then
      local packdata = msgpack.pack(data)
      return xxtea.encrypt(packdata, string.len(packdata))
    else
      return msgpack.pack(data)
    end
  end,
  decode = function(self, data)
    if config.xxtea then
      local msg = xxtea.decrypt(data, string.len(data))
      if msg then
        return msgpack.unpack(msg)
      else
        print("websocket \232\167\163\231\160\129\233\148\153\232\175\175 ...")
        return
      end
    else
      return msgpack.unpack(data)
    end
  end,
  onStateChange = function(self, state)
    if state and type(state) == "number" then
      local stateStr = WebSocketStateStr["Web" .. tostring(state + 1)]
      MiniLog("[account]-onStateChange state=", stateStr)
    end
    if state == WebSocketState.READYSTATE_CLOSED then
      threadpool:work(function()
        threadpool:wait(0.1)
        if self.authed then
          self.authed = false
        end
      end)
    end
  end,
  set_auth_func = function(self, auth_func)
    self.auth_func = auth_func
  end,
  get_auth_func = function(self)
    return self.auth_func
  end,
  auth = function(self)
    if self.auth_func then
      return self.auth_func(self)
    else
      print("websocket_fail no auth_func")
      return ErrorCode.NETWORK_ERROR
    end
  end,
  msec_svr = {
    get = function(self)
      return self.timediff + threadpool:msec()
    end
  },
  svrtime = {
    get = function(self)
      return math.floor(self.timediff / 1000 + threadpool:sec())
    end
  },
  isSocketOpen = function(self)
    if self.socket and self.state == WebSocketState.READYSTATE_OPEN then
      return true
    end
    return false
  end,
  isSocketDeadClosed = function(self)
    if self.socket and self.state == WebSocketState.READYSTATE_CLOSED or self.socket == nil then
      return true
    end
    return false
  end
})
class.define("ChatPushWebSocketConn", {
  socket = nil,
  msglist = nil,
  container = nil,
  url = nil,
  delay = 0,
  valid = false,
  token = nil,
  ip = nil,
  port = nil,
  is_doing_rpc = false,
  authed = false,
  auth_func = nil,
  errorcode = nil,
  errorinfo = nil,
  timediff = 0,
  sendts = nil,
  key = "#Chat@Push.99#",
  connect_fail_count = 0,
  getgateurl = false,
  connectedok = false,
  recvedok = {},
  constructor = function(self, container)
    self.msglist = {}
    self.container = container
  end,
  start = function(self)
    self.token = nil
    self.authed = false
    if self.valid then
      return
    end
    self.valid = true
    self.connectedok = false
    self.recvedok = {}
    if self.container.cfg.standalone == true then
      return
    end
  end,
  heartbeat = function(self, tick)
    local seq = gen_gid()
    self:sendnow({0, seq})
    local msec = threadpool:msec()
    local code, result, other = threadpool:wait(seq, 10)
    self.delay = threadpool:msec() - msec
    print("chatpush heartbeat ping delay ms: " .. tostring(self.delay) .. " heartbeat_return " .. tostring(code))
    return code
  end,
  push = function(self, msg)
    table.insert(self.msglist, msg)
  end,
  recv = function(self)
    if #self.msglist > 0 then
      local packdata = table.remove(self.msglist, 1)
      if packdata then
        local msg = self:decode(packdata)
        if msg and #msg ~= 6 then
          local msg_type = msg[1]
          if msg_type == 1 then
            local seq = msg[2]
            local code = msg[3]
            local result = msg[4]
            local other = msg[5]
            threadpool:notify(seq, code, result, other)
          else
          end
          return nil
        else
          if msg then
            local msg_type, msgseq = msg[1], msg[4]
            if msg_type and msgseq and msg_type == 11 then
              if threadpool.running then
                self:sendnow({msg_type, msgseq})
              else
                threadpool:work(function()
                  self:sendnow({msg_type, msgseq})
                end)
              end
              if self.recvedok and self.recvedok[msgseq] then
                print("chatpush already recved msg = ", msg)
                return nil
              end
              self.recvedok[msgseq] = true
              msg[1] = 0
            end
          end
          return msg
        end
      end
    end
  end,
  adjust_sec = function(self, sec)
    self.timediff = (sec - threadpool:now()) * 1000
  end,
  send = function(self, data)
    local ostime = os.time()
    self.sendts = self.sendts or ostime
    if not self.isopen or ostime - self.sendts >= 300 then
      self.sendts = ostime
      self:closesocket()
      if not self:connect() then
        return ErrorCode.NETWORK_ERROR
      end
      local conn_seq = gen_gid()
      threadpool:wait(conn_seq, 10, function()
        if self.isopen then
          threadpool:notify(conn_seq)
        end
      end)
    end
    self.sendts = ostime
    if not self.isopen then
      return ErrorCode.NETWORK_ERROR
    end
    local packdata = self:encode(data)
    if self.socket then
      self.socket:send(packdata, string.len(packdata))
    end
    return ErrorCode.OK
  end,
  sendnow = function(self, data)
    if netstate == 0 then
      return ErrorCode.NETWORK_ERROR
    end
    local ostime = os.time()
    self.sendts = self.sendts or ostime
    local packdata = self:encode(data)
    if self.isopen and ostime - self.sendts < 300 then
      self.sendts = ostime
      if self.socket then
        self.socket:send(packdata, string.len(packdata))
      end
      return ErrorCode.OK
    else
      self.sendts = ostime
      self:closesocket()
      if not self:connect() then
        return ErrorCode.NETWORK_ERROR
      end
      local conn_seq = gen_gid()
      threadpool:wait(conn_seq, 10, function()
        if self.isopen then
          threadpool:notify(conn_seq)
        end
      end)
      if self.isopen then
        if self.socket then
          self.socket:send(packdata, string.len(packdata))
        end
        return ErrorCode.OK
      else
        return ErrorCode.NETWORK_ERROR
      end
    end
  end,
  close = function(self)
    local socket = self.socket
    if socket then
      self.socket = nil
      local container = self.container
      local u2conn = container.u2conn
      u2conn[socket] = nil
      if LuaWebSocketMgr then
        LuaWebSocketMgr:closeLuaWebSocket(socket)
      elseif CSMgr then
        CSMgr:closeLuaWebSocket(socket)
      end
      self.authed = false
      self.token = nil
      self.msglist = {}
      self.is_doing_rpc = false
      self.valid = false
      self.url = nil
    end
  end,
  closesocket = function(self)
    local socket = self.socket
    if socket then
      self.socket = nil
      local container = self.container
      local u2conn = container.u2conn
      if LuaWebSocketMgr then
        LuaWebSocketMgr:closeLuaWebSocket(socket)
      elseif CSMgr then
        CSMgr:closeLuaWebSocket(socket)
      end
      u2conn[socket] = nil
    end
  end,
  state = {
    get = function(self)
      return self.socket and self.socket:getState() or -1
    end
  },
  isopen = {
    get = function(self)
      return self.state == WebSocketState.READYSTATE_OPEN
    end
  },
  connect = function(self, uin, lburl)
    if not uin or not lburl then
      return false
    end
    print("chatpush connect to server")
    if self.socket and self.isopen then
      return self
    end
    if self.connectting then
      return
    end
    self.connectting = true
    if not self.url or self.url == "" or self.getgateurl then
      local time = os.time()
      local auth = gFunc_getmd5(time .. self.key .. uin)
      local lbserver = string.format("%s/minilb/alloc/?uid=%d&time=%d&auth=%s", lburl, uin, time, auth)
      local code, data = http_get_string_with_rpc(lbserver)
      if code == ErrorCode.OK and data then
        local CltVersion = LuaInterface:getCltVersion()
        local ApiID = LuaInterface:getApiId()
        local resp = json2table(data)
        if resp and resp.code == ErrorCode.OK then
          self.token = resp.data.token
          self.url = string.format("ws://%s/minigate/gate/?uid=%d&token=%s&time=%d&auth=%s&cltversion=%d&apiid=%d", resp.data.host, uin, resp.data.token, time, auth, CltVersion, ApiID)
        else
          self.connectting = nil
          return false
        end
      else
        self.connectting = nil
        return false
      end
    end
    print("chatpush conn url = ", self.url)
    if not self.url then
      return self
    end
    local reconnect = 0
    if self.connectedok == true then
      reconnect = 1
    end
    local connecturl = string.format("%s&reconnect=%d", self.url, reconnect)
    local ip, port = connecturl:match("ws://([^:]+):(%d+)")
    self.ip = ip
    self.port = port and tonumber(port) or 80
    local container = self.container
    local u2conn = container.u2conn
    if self.socket then
      print("close_old_chatpushconn")
      local old = self.socket
      if LuaWebSocketMgr then
        LuaWebSocketMgr:closeLuaWebSocket(old)
      elseif CSMgr then
        CSMgr:closeLuaWebSocket(old)
      end
      u2conn[old] = nil
      self.socket = nil
      self.authed = false
    end
    print("newchatpushconn")
    local s
    if LuaWebSocketMgr then
      s = LuaWebSocketMgr:openLuaWebSocket(connecturl)
    elseif CSMgr then
      s = CSMgr:openLuaWebSocket(connecturl)
    end
    if s then
      self.socket = s
      s:setLuaCallback("OnWebSocketDataCallback")
      s:setLuaStateCallback("OnWebSocketStateChangeCallback")
      u2conn[s] = self
    end
    self.connectting = nil
    return true
  end,
  destroy = function(self)
    self.valid = false
  end,
  encrypt = function(self, str)
    local bit = require("bit")
    local i = 0
    local encKey = {
      18,
      35,
      52,
      69
    }
    local retStr = ""
    for c in string.gmatch(str, ".") do
      local val = string.byte(c)
      val = bit.lshift(val, 3) + bit.rshift(val, 5)
      local key = encKey[i % 4 + 1]
      val = bit.bxor(val, key)
      val = val % 256
      i = i + 1
      retStr = retStr .. string.char(val)
    end
    return retStr
  end,
  decrypt = function(self, str)
    local bit = require("bit")
    local i = 0
    local encKey = {
      18,
      35,
      52,
      69
    }
    local retStr = ""
    for c in string.gmatch(str, ".") do
      local val = string.byte(c)
      local key = encKey[i % 4 + 1]
      val = bit.bxor(val, key)
      val = bit.lshift(val, 5) + bit.rshift(val, 3)
      local aa = val % 256
      local bb = string.char(aa)
      i = i + 1
      retStr = retStr .. bb
    end
    return retStr
  end,
  encode = function(self, data)
    repeat
      do
        local msg = table2json(data)
        return self:encrypt(msg)
      end
      do break end -- pseudo-goto
      return table2json(data)
    until true
  end,
  decode = function(self, data)
    repeat
      do
        local msg = self:decrypt(data)
        if msg then
          return json2table(msg)
        else
          print("websocket \232\167\163\231\160\129\233\148\153\232\175\175 ...")
          do return end
          do break end -- pseudo-goto
          return json2table(data)
        end
      end
    until true
  end,
  onStateChange = function(self, state)
    if state == WebSocketState.READYSTATE_CLOSED then
      print("onStateChange_chatpush closed")
      threadpool:work(function()
        threadpool:wait(0.1)
        if self.authed then
          self.authed = false
        end
      end)
      self.connect_fail_count = self.connect_fail_count + 1
    elseif state == WebSocketState.READYSTATE_CLOSING then
      print("onStateChange_chatpush connect fail")
      self.connect_fail_count = self.connect_fail_count + 1
    elseif state == WebSocketState.READYSTATE_OPEN then
      print("onStateChange_chatpush connect success")
      self.authed = true
      self.connect_fail_count = 0
      self.getgateurl = false
      self.connectedok = true
    else
      print("onStateChange_chatpush " .. state)
      self.connect_fail_count = self.connect_fail_count + 1
    end
    if self.connect_fail_count >= 2 then
      self.getgateurl = true
      self.connect_fail_count = 0
    end
  end,
  set_auth_func = function(self, auth_func)
    self.auth_func = auth_func
  end,
  get_auth_func = function(self)
    return self.auth_func
  end,
  auth = function(self)
    if self.auth_func then
      return self.auth_func(self)
    else
      return ErrorCode.NETWORK_ERROR
    end
  end,
  msec_svr = {
    get = function(self)
      return self.timediff + threadpool:msec()
    end
  },
  svrtime = {
    get = function(self)
      return math.floor(self.timediff / 1000 + threadpool:sec())
    end
  }
})
class.define("ServiceBase", {
  container = nil,
  cluster = nil,
  cfg = nil,
  order = nil,
  name = nil,
  conn = nil,
  valid = nil,
  uiroot = {
    get = function(self)
      return _G.g_uiroot
    end
  },
  constructor = function(self)
    self.valid = true
  end,
  wait = function(self, sec, ...)
    return threadpool:wait(sec)
  end,
  loop = function(self)
    self:OnLoop()
  end,
  init = function(self)
    self:OnInit()
    threadpool:work(function()
      self:loop()
    end)
  end,
  stop = function(self)
    self:OnStop()
    self:OnDestroy()
    self.valid = false
  end,
  OnCreate = function(self)
  end,
  OnDestroy = function(self)
  end,
  OnInit = function(self)
  end,
  OnStop = function(self)
  end,
  OnReload = function(self, origin)
  end,
  OnLoop = function(self)
  end,
  listento = function(self, ...)
    local container = self.container
    local a = {
      ...
    }
    local func = table.remove(a, #a)
    if type(func) ~= "function" then
      return
    end
    local key = string.format("%s.%s", self.name, "event")
    for i, eid in ipairs(a) do
      container:block(eid)
      container:listento(eid, function(eventname, ...)
        threadpool:notify(key, ErrorCode.OK, eventname, GameEventQue:getCurEvent())
      end)
    end
    pcall(function()
      while true do
        local ret = {
          threadpool:wait(key, 0)
        }
        local ok, msg = pcall(func, unpack(ret))
        if not ok then
          print("Error:", msg)
          break
        elseif msg == true then
          break
        end
      end
    end)
    for i, eid in ipairs(a) do
      container:unblock(eid)
      container:unlisten(eid)
    end
  end,
  block = function(self, ...)
    local container = self.container
    for i = 1, select("#", ...) do
      container:block(select(i, ...))
    end
  end,
  dummy = function(self, ...)
    local container = self.container
    for i = 1, select("#", ...) do
      local name = select(i, ...)
      _G[name] = function(...)
        print("@dummy ", name, debug.traceback(), ...)
      end
      print("========== set func to be dummy ", name, "===============")
    end
  end
})

local function table_tostring(value, indent, vmap)
  local str = ""
  indent = indent or ""
  vmap = vmap or {}
  if type(value) ~= "table" then
    if type(value) == "string" then
      if string.byte(value, 1) == 91 then
        str = string.format("'%s'", value)
      elseif value:match("%[") then
        str = string.format("\"%s\"", value)
      else
        str = string.format("[[%s]]", value)
      end
    elseif type(value) == "number" or type(value) == "boolean" then
      str = tostring(value)
    else
      str = "nil"
    end
  else
    if type(vmap) == "table" then
      if vmap[value] then
        return "(" .. tostring(value) .. ")"
      end
      vmap[value] = true
    end
    local auxTable = {}
    local iauxTable = {}
    local iiauxTable = {}
    for i, v in pairs(value) do
      if type(i) == "number" then
        if i == 0 then
          table.insert(iiauxTable, i)
        else
          table.insert(iauxTable, i)
        end
      else
        table.insert(auxTable, i)
      end
    end
    table.sort(iauxTable)
    str = str .. "{\n"
    local separator = ""
    local entry = "\n"
    local barray = true
    local kk, vv
    for i, k in ipairs(iauxTable) do
      if i == k and barray then
        entry = table_tostring(value[k], indent .. "    ", vmap)
        str = str .. separator .. indent .. "    " .. entry
        separator = ", \n"
      else
        barray = false
        table.insert(iiauxTable, k)
      end
    end
    for i, fieldName in ipairs(iiauxTable) do
      kk = tostring(fieldName)
      if type(fieldName) == "number" then
        kk = "[" .. kk .. "]"
      end
      if type(fieldName) == "string" and (fieldName:match("%.") or fieldName:match("-")) then
        kk = "[\"" .. kk .. "\"]"
      end
      entry = kk .. " = " .. table_tostring(value[fieldName], indent .. "    ", vmap)
      str = str .. separator .. indent .. "    " .. entry
      separator = ", \n"
    end
    for i, fieldName in ipairs(auxTable) do
      kk = tostring(fieldName)
      if type(fieldName) == "number" then
        kk = "[" .. kk .. "]"
      end
      if type(fieldName) == "string" and (fieldName:match("%.") or fieldName:match("-")) then
        kk = "[\"" .. kk .. "\"]"
      end
      vv = value[fieldName]
      entry = kk .. " = " .. table_tostring(value[fieldName], indent .. "    ", vmap)
      str = str .. separator .. indent .. "    " .. entry
      separator = ", \n"
    end
    str = str .. "\n" .. indent .. "}"
  end
  return str
end

local container = {
  startts = nil,
  u2conn = {},
  seq_to_cb = {},
  servicemap = {},
  servicelist = {},
  conn = nil,
  chatpushconn = nil,
  cluster = nil,
  cfg = nil,
  cache = nil,
  event_listener = {},
  status = Status.NONE,
  preset_rpc_errorcode = nil,
  hook = {},
  blocktable = {},
  tick = function(self, msec)
    local seq_to_cb = self.seq_to_cb
    local servicemap = self.servicemap
    threadpool:update(msec)
    for u_socket, conn in pairs(self.u2conn) do
      while true do
        local msg = conn:recv()
        if msg then
          local msg_type, servicename, methodname, seq, ts, args_or_result = unpack(msg)
          if msg_type == 0 then
            local service = servicemap[servicename]
            if service.valid == false then
            else
              local cfg = service and service.cfg
              local func = service and service[methodname]
              if cfg and func then
                local methodconfig = cfg.methods[methodname]
                local rpc = methodconfig and methodconfig.rpc or "oneway"
                if rpc == "oneway" then
                  threadpool:work(function()
                    local ok, reason = pcall(func, service, unpack(args_or_result))
                    if not ok then
                      print("EXCEPTION:", reason)
                    end
                  end)
                elseif rpc == "twoway" then
                  threadpool:work(function()
                    local ok, code, result = pcall(func, service, unpack(args_or_result))
                    if ok then
                      conn:sendnow({
                        1,
                        servicename,
                        methodname,
                        seq,
                        ts,
                        {code, result}
                      })
                    else
                      print("ERROR:", code)
                      conn:sendnow({
                        1,
                        servicename,
                        methodname,
                        seq,
                        ts,
                        {
                          ErrorCode.EXCEPTION,
                          code
                        }
                      })
                    end
                  end)
                elseif rpc == "async" then
                  threadpool:work(function()
                    table.insert(args_or_result, function(code, result)
                      conn:sendnow({
                        1,
                        servicename,
                        methodname,
                        seq,
                        ts,
                        {code, result}
                      })
                    end)
                    local ok, stack = pcall(func, service, unpack(args_or_result))
                    if not ok then
                      conn:sendnow({
                        1,
                        servicename,
                        methodname,
                        seq,
                        ts,
                        {
                          ErrorCode.EXCEPTION,
                          stack
                        }
                      })
                    end
                  end)
                else
                  print("UnSupport RPC Type", rpc)
                end
              else
                print("UnSupport service ", servicename, methodname)
              end
            end
          elseif msg_type == 1 then
            if seq and seq ~= 0 then
              self:trigger("on.msg.ret", servicename, methodname, unpack(args_or_result))
              local cache = seq_to_cb[seq]
              if cache then
                local timeout_msec, cb = unpack(cache)
                cb(unpack(args_or_result))
                seq_to_cb[seq] = nil
              else
                threadpool:notify(seq, unpack(args_or_result))
              end
              local timecost = threadpool:msec() % 100000000 - ts
            else
              print("un support seq", seq)
            end
          else
            print("UnSupport Msg")
          end
        else
          break
        end
      end
    end
    local keys = {}
    for k, v in pairs(seq_to_cb) do
      table.insert(keys, k)
    end
    for i, v in ipairs(keys) do
      local timeout_msec = seq_to_cb[v][1]
      if msec >= timeout_msec then
        seq_to_cb[v][2](ErrorCode.TIMEOUT)
        seq_to_cb[v] = nil
      end
    end
  end,
  init = function(self, cfg)
    self.startts = threadpool:msec()
    while not Log do
      threadpool:wait(0)
    end
    self.cfg = cfg
    while not AccountManager do
      threadpool:wait(0)
    end
    local conn = class.WebSocketConnection.new(self)
    self.conn = conn
    local timeout = cfg.timeout or 10
    local chatpushconn = class.ChatPushWebSocketConn.new(self)
    self.chatpushconn = chatpushconn
    local servicemap = self.servicemap
    local servicelist = self.servicelist
    local services = cfg.services
    local CltVersion = LuaInterface:getCltVersion()
    for servicename, servicecfg in pairs(services) do
      if servicecfg.service then
        local need_load = true
        if servicecfg.open_version and CltVersion < servicecfg.open_version then
          need_load = false
        end
        if need_load then
          print("load ", servicecfg.service, "start..")
          local cls = loadwwwcache(servicecfg.service)
          if cls then
            print("load ", servicecfg.service, "ok")
            local service = cls.new()
            local methods = servicecfg.methods
            service.cfg = servicecfg
            service.name = servicename
            service.order = servicecfg.order or 100
            service.conn = conn
            service.container = self
            service:OnCreate()
            servicemap[servicename] = service
            table.insert(servicelist, service)
          else
            print("load", servicecfg.service, "failed")
          end
        else
          print("load version control failed", servicecfg.service, " CltVersion= ", CltVersion, " open_version =", servicecfg.open_version)
        end
      end
    end
    table.sort(servicelist, function(a, b)
      return a.order < b.order
    end)
    local seq_to_cb = self.seq_to_cb
    for servicename, service in pairs(servicemap) do
      if not service.cluster then
        local cluster = {}
        for name, svs in pairs(servicemap) do
          local stub = {}
          local methods = svs.cfg.methods
          if methods then
            for methodname, methodconfig in pairs(methods) do
              local func = svs[methodname]
              if func then
                stub[methodname] = function(...)
                  local ret = {
                    pcall(func, svs, ...)
                  }
                  if ret[1] then
                    return unpack(ret, 2)
                  else
                    print("ERROR", ret[2])
                  end
                end
              else
                print("ERROR:", methodname)
              end
            end
          end
          cluster[name] = stub
        end
        for name, cfg in pairs(services) do
          if not servicemap[name] then
            local stub = {}
            local methods = cfg.methods
            if methods then
              for methodname, methodconfig in pairs(methods) do
                local stub_conn = self.conn
                if methodconfig.usechatpush then
                  stub_conn = self.chatpushconn
                end
                local rpc = methodconfig.rpc or "twoway"
                if rpc == "twoway" then
                  local simple = methodconfig.simple
                  local sec_to_wait = methodconfig.timeout or timeout or 10
                  stub[methodname] = function(...)
                    threadpool:wait(0)
                    local timeout_sec = threadpool:sec() + sec_to_wait
                    local comm_param = {}
                    if get_session_id and get_log_id and get_scene_id and get_game_session_id then
                      local ret = delegate(function()
                        local ok, result = pcall(function()
                          return {
                            session_id = get_session_id(),
                            log_id = get_log_id(),
                            scene_id = get_scene_id(),
                            game_session_id = get_game_session_id()
                          }
                        end)
                        return ok and type(result) == "table" and result or ""
                      end)
                      if type(ret) == "table" then
                        comm_param = ret
                      end
                    end
                    if name == "login" then
                      local seq = gen_gid()
                      local msec = threadpool:msec() % 100000000
                      local args = {
                        ...
                      }
                      table.insert(args, config.version or 0)
                      print("[account]-login." .. methodname, ",req ")
                      local code = stub_conn:sendnow({
                        0,
                        name,
                        methodname,
                        seq,
                        msec,
                        args,
                        comm_param
                      })
                      if code ~= ErrorCode.OK then
                        return code
                      end
                      local ret = {
                        threadpool:wait(seq, timeout_sec - threadpool:sec(), function()
                          if not stub_conn.isopen then
                            threadpool:notify(seq, ErrorCode.NETWORK_ERROR)
                          end
                        end)
                      }
                      print("[account]-login." .. methodname, ",resp=", ret)
                      self:trigger("on.rpc.ret", name, method, unpack(ret))
                      if self.preset_rpc_errorcode then
                        return self.preset_rpc_errorcode
                      end
                      if (methodname == "reg" or methodname == "auth") and ret and ret[1] == ErrorCode.OK then
                        print("\229\143\130\230\149\176\233\128\143\228\188\160\229\138\159\232\131\189 name=", name, ",methodname=", methodname, ",code=", code, ",ret=", ret)
                        if g_sendCommonParam then
                          g_sendCommonParam()
                        end
                      end
                      return unpack(ret)
                    elseif simple == true then
                      local seq = gen_gid()
                      local msec = threadpool:msec() % 100000000
                      local code = stub_conn:send({
                        0,
                        name,
                        methodname,
                        seq,
                        msec,
                        {
                          ...
                        },
                        comm_param
                      })
                      if code ~= ErrorCode.OK then
                        return code
                      end
                      local ret = {
                        threadpool:wait(seq, timeout_sec - threadpool:sec(), function()
                          if not stub_conn.isopen then
                            threadpool:notify(seq, ErrorCode.NETWORK_ERROR)
                          end
                        end)
                      }
                      return unpack(ret)
                    else
                      while true do
                        if not (timeout_sec > threadpool:sec()) or stub_conn.is_doing_rpc == false then
                          break
                        end
                        threadpool:wait(0.01)
                      end
                      if timeout_sec <= threadpool:sec() then
                        return ErrorCode.TIMEOUT
                      end
                      stub_conn.is_doing_rpc = true
                      local seq = gen_gid()
                      local msec = threadpool:msec() % 100000000
                      local code, errorinfo = stub_conn:send({
                        0,
                        name,
                        methodname,
                        seq,
                        msec,
                        {
                          ...
                        },
                        comm_param
                      })
                      if code ~= ErrorCode.OK then
                        stub_conn.is_doing_rpc = false
                        return code, errorinfo
                      end
                      local ret = {
                        threadpool:wait(seq, timeout_sec - threadpool:sec())
                      }
                      stub_conn.is_doing_rpc = false
                      self:trigger("on.rpc.ret", name, method, unpack(ret))
                      if self.preset_rpc_errorcode then
                        return self.preset_rpc_errorcode
                      end
                      return unpack(ret)
                    end
                  end
                elseif rpc == "oneway" then
                  stub[methodname] = function(...)
                    local comm_param = {}
                    if get_session_id and get_log_id and get_scene_id and get_game_session_id then
                      local ret = delegate(function()
                        local ok, result = pcall(function()
                          return {
                            session_id = get_session_id(),
                            log_id = get_log_id(),
                            scene_id = get_scene_id(),
                            game_session_id = get_game_session_id()
                          }
                        end)
                        return ok and type(result) == "table" and result or ""
                      end)
                      if type(ret) == "table" then
                        comm_param = ret
                      end
                    end
                    if name == "login" then
                      stub_conn:sendnow({
                        0,
                        name,
                        methodname,
                        0,
                        threadpool:msec() % 100000000,
                        {
                          ...
                        },
                        comm_param
                      })
                    else
                      stub_conn:send({
                        0,
                        name,
                        methodname,
                        0,
                        threadpool:msec() % 100000000,
                        {
                          ...
                        },
                        comm_param
                      })
                    end
                  end
                elseif rpc == "async" then
                  local sec_to_wait = methodconfig.timeout or timeout or 10
                  stub[methodname] = function(...)
                    local a = {
                      ...
                    }
                    local cb = table.remove(a)
                    local comm_param = {}
                    if get_session_id and get_log_id and get_scene_id and get_game_session_id then
                      local ret = delegate(function()
                        local ok, result = pcall(function()
                          return {
                            session_id = get_session_id(),
                            log_id = get_log_id(),
                            scene_id = get_scene_id(),
                            game_session_id = get_game_session_id()
                          }
                        end)
                        return ok and type(result) == "table" and result or ""
                      end)
                      if type(ret) == "table" then
                        comm_param = ret
                      end
                    end
                    if type(cb) ~= "function" then
                      return print("Error : async remote call , last arg must be a function", name, methodname)
                    end
                    local seq = gen_gid()
                    local msec = threadpool:msec() % 100000000
                    local code = stub_conn:send({
                      0,
                      name,
                      methodname,
                      seq,
                      msec,
                      a,
                      comm_param
                    })
                    if code ~= ErrorCode.OK then
                      return cb(code)
                    else
                      seq_to_cb[seq] = {
                        threadpool:msec() + sec_to_wait * 1000,
                        cb
                      }
                    end
                    return
                  end
                else
                  print("UnSupport RPC type", rpc)
                end
              end
            end
            cluster[name] = stub
          end
        end
        service.cluster = cluster
        self.cluster = self.cluster or cluster
      end
    end
    local mode = 1
    for i, v in ipairs(servicelist) do
      if not v.cfg.mode or v.cfg.mode == mode then
        v:init()
      end
    end
    threadpool:work(function()
      while true do
        local count = collectgarbage("count")
        local step = 1000
        local stepsize = 256
        if 30720 <= count then
          collectgarbage("setstepmul", step * 2)
        elseif 25600 <= count then
          collectgarbage("setstepmul", step * 1)
        elseif 20480 <= count then
          collectgarbage("setstepmul", step * 0.6)
        elseif 15360 <= count then
          collectgarbage("setstepmul", step * 0.4)
        elseif 10240 <= count then
          collectgarbage("setstepmul", step * 0.2)
        else
          collectgarbage("setstepmul", step * 0.1)
        end
        local ok = collectgarbage("step", stepsize)
        threadpool:wait(3)
      end
    end)
    self.status = Status.RUNNING
  end,
  reload = function(self)
    local oldcfg = self.cfg
    local cfg = loadwwwcache("config", "force")
    config = cfg
    if oldcfg.url ~= cfg.url then
      local conn = self.conn
      conn:destroy()
      local chatpushconn = self.chatpushconn
      chatpushconn:destroy()
      self.u2conn = {}
      self.conn = nil
      self.chatpushconn = nil
    end
    local servicemap = self.servicemap
    for k, v in pairs(servicemap) do
      local clsname = v.__cls__
      v:stop()
      class.undefine(clsname)
    end
    self.servicemap = {}
    self.servicelist = {}
    self.cluster = nil
    self.cache = nil
    self:init(cfg)
  end,
  trigger = function(self, eid, ...)
    local f = eid and self.event_listener[eid]
    if type(f) == "function" then
      pcall(f, eid, ...)
    else
      if type(f) == "table" then
        for i, v in ipairs(f) do
          pcall(v, eid, ...)
        end
      else
      end
    end
  end,
  listento = function(self, eid, func)
    self.event_listener[eid] = func
  end,
  unlisten = function(self, eid)
    self.event_listener[eid] = nil
  end,
  block = function(self, eid)
    self.blocktable[eid] = true
  end,
  unblock = function(self, eid)
    self.blocktable[eid] = nil
  end,
  save_to_file = function(self, filename, data)
    self.cache = self.cache or {}
    self.cache[filename] = data
    local key_url = key_url_10
    if get_game_env() == 11 then
      key_url = key_url_11
    end
    local url = LuaInterface:geturl():gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/"
    if key_url then
      url = key_url:gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/"
    end
    local prefix = StdioRoot .. "data/account/" .. url
    if not LuaInterface:io_dir_exsit("./data/account/" .. url) then
      LuaInterface:os_mkdir("./data/account/" .. url)
    end
    if not filename:match("%.data2$") then
      filename = filename .. ".data2"
    end
    local pkgdata = msgpack.pack(data)
    local b64string = xxtea.encrypt(pkgdata, string.len(pkgdata), "b64")
    if b64string and g_recharge_md5_related and g_recharge_md5_related.md5sum then
      local md5 = g_recharge_md5_related.md5sum(b64string, #b64string)
      local ff = io.open(prefix .. filename .. "tmp", "w+")
      if ff then
        ff:write(md5 .. b64string)
        ff:close()
      end
      local f = io.open(prefix .. filename, "w+")
      if f then
        f:write(md5 .. b64string)
        f:close()
      end
      local f = io.open(prefix .. filename .. "tmp.bak", "w+")
      if f then
        f:write(table.tostring and table.tostring(data))
        f:close()
      end
      return true
    else
      return false
    end
  end,
  save_to_file_by_account = function(self, filename, data)
    self.cache = self.cache or {}
    self.cache[filename] = data
    local prefix = StdioRoot .. "data/account/"
    if not LuaInterface:io_dir_exsit("./data/account/") then
      LuaInterface:os_mkdir("./data/account/")
    end
    if not filename:match("%.data2$") then
      filename = filename .. ".data2"
    end
    local pkgdata = msgpack.pack(data)
    local b64string = xxtea.encrypt(pkgdata, string.len(pkgdata), "b64")
    if b64string and g_recharge_md5_related and g_recharge_md5_related.md5sum then
      local md5 = g_recharge_md5_related.md5sum(b64string, #b64string)
      local ff = io.open(prefix .. filename .. "tmp", "w+")
      if ff then
        ff:write(md5 .. b64string)
        ff:close()
      end
      local f = io.open(prefix .. filename, "w+")
      if f then
        f:write(md5 .. b64string)
        f:close()
      end
      return true
    else
      return false
    end
  end,
  load_from_cache_dir = function(self, filename)
    self.cache = self.cache or {}
    if self.cache[filename] then
      return self.cache[filename]
    end
    local key_url = key_url_10
    if get_game_env() == 11 then
      key_url = key_url_11
    end
    local url = LuaInterface:geturl():gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/"
    if key_url then
      url = key_url:gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/"
    end
    local prefix = StdioRoot .. "data/cache/" .. url
    local path2 = filename:match("%.data2$") and filename or filename .. ".data2"
    local f = io.open(prefix .. path2, "r")
    if f then
      local ss = f:read("*a")
      f:close()
      local md5 = string.sub(ss, 1, 32)
      local b64 = string.sub(ss, 33)
      if 0 < #b64 and md5 == g_recharge_md5_related.md5sum(b64, #b64) then
        local pkgdata = xxtea.decrypt(b64, string.len(b64), "b64")
        local data = msgpack.unpack(pkgdata)
        self.cache[filename] = data
        return data
      end
    end
    local ff = io.open(prefix .. path2 .. "tmp", "r")
    if ff then
      local ss = ff:read("*a")
      ff:close()
      local md5 = string.sub(ss, 1, 32)
      local b64 = string.sub(ss, 33)
      if 0 < #b64 and md5 == g_recharge_md5_related.md5sum(b64, #b64) then
        local pkgdata = xxtea.decrypt(b64, string.len(b64), "b64")
        local data = msgpack.unpack(pkgdata)
        self.cache[filename] = data
        return data
      else
        return nil
      end
    end
    local path = filename:match("%.data$") and filename or filename .. ".data"
    local f = io.open(prefix .. path, "r")
    if f then
      local s = f:read("*a")
      f:close()
      local pkgdata = xxtea.decrypt(s, string.len(s), "b64")
      local data = msgpack.unpack(pkgdata)
      self.cache[filename] = data
      return data
    end
  end,
  load_from_file = function(self, filename)
    self.cache = self.cache or {}
    if self.cache[filename] then
      return self.cache[filename]
    end
    local key_url = key_url_10
    if get_game_env() == 11 then
      key_url = key_url_11
    end
    local url = LuaInterface:geturl():gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/"
    if key_url then
      url = key_url:gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/"
    end
    local prefix = StdioRoot .. "data/account/" .. url
    local path2 = filename:match("%.data2$") and filename or filename .. ".data2"
    local f = io.open(prefix .. path2, "r")
    if f then
      local ss = f:read("*a")
      f:close()
      local md5 = string.sub(ss, 1, 32)
      local b64 = string.sub(ss, 33)
      if 0 < #b64 and md5 == g_recharge_md5_related.md5sum(b64, #b64) then
        local pkgdata = xxtea.decrypt(b64, string.len(b64), "b64")
        local data = msgpack.unpack(pkgdata)
        self.cache[filename] = data
        return data
      end
    end
    local ff = io.open(prefix .. path2 .. "tmp", "r")
    if ff then
      local ss = ff:read("*a")
      ff:close()
      local md5 = string.sub(ss, 1, 32)
      local b64 = string.sub(ss, 33)
      if 0 < #b64 and md5 == g_recharge_md5_related.md5sum(b64, #b64) then
        local pkgdata = xxtea.decrypt(b64, string.len(b64), "b64")
        local data = msgpack.unpack(pkgdata)
        self.cache[filename] = data
        return data
      else
        return self:load_from_cache_dir(filename)
      end
    end
    local path = filename:match("%.data$") and filename or filename .. ".data"
    local f = io.open(prefix .. path, "r")
    if f then
      local s = f:read("*a")
      f:close()
      local pkgdata = xxtea.decrypt(s, string.len(s), "b64")
      local data = msgpack.unpack(pkgdata)
      self.cache[filename] = data
      return data
    end
    return self:load_from_cache_dir(filename)
  end,
  load_from_file_by_account = function(self, filename)
    self.cache = self.cache or {}
    if self.cache[filename] then
      return self.cache[filename]
    end
    local prefix = StdioRoot .. "data/account/"
    local path2 = filename:match("%.data2$") and filename or filename .. ".data2"
    local f = io.open(prefix .. path2, "r")
    if f then
      local ss = f:read("*a")
      f:close()
      local md5 = string.sub(ss, 1, 32)
      local b64 = string.sub(ss, 33)
      if 0 < #b64 and md5 == g_recharge_md5_related.md5sum(b64, #b64) then
        local pkgdata = xxtea.decrypt(b64, string.len(b64), "b64")
        local data = msgpack.unpack(pkgdata)
        self.cache[filename] = data
        return data
      end
    end
    local ff = io.open(prefix .. path2 .. "tmp", "r")
    if ff then
      local ss = ff:read("*a")
      ff:close()
      local md5 = string.sub(ss, 1, 32)
      local b64 = string.sub(ss, 33)
      if 0 < #b64 and md5 == g_recharge_md5_related.md5sum(b64, #b64) then
        local pkgdata = xxtea.decrypt(b64, string.len(b64), "b64")
        local data = msgpack.unpack(pkgdata)
        self.cache[filename] = data
        return data
      else
        return self:load_from_cache_dir(filename)
      end
    end
    local path = filename:match("%.data$") and filename or filename .. ".data"
    local f = io.open(prefix .. path, "r")
    if f then
      local s = f:read("*a")
      f:close()
      local pkgdata = xxtea.decrypt(s, string.len(s), "b64")
      local data = msgpack.unpack(pkgdata)
      self.cache[filename] = data
      return data
    end
    return self:load_from_cache_dir(filename)
  end,
  delete_cache_dir_file = function(self, filename)
    if self.cache and self.cache[filename] then
      self.cache[filename] = nil
    end
    local key_url = key_url_10
    if get_game_env() == 11 then
      key_url = key_url_11
    end
    local url = LuaInterface:geturl():gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/"
    if key_url then
      url = key_url:gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/"
    end
    local prefix = StdioRoot .. "data/cache/" .. url
    local path2 = filename:match("%.data2$") and filename or filename .. ".data2"
    local path = filename:match("%.data$") and filename or filename .. ".data"
    os.remove(prefix .. path)
    os.remove(prefix .. path2)
  end,
  delete_file = function(self, filename)
    print("delete_file ", filename)
    if self.cache and self.cache[filename] then
      self.cache[filename] = nil
    end
    local key_url = key_url_10
    if get_game_env() == 11 then
      key_url = key_url_11
    end
    local url = LuaInterface:geturl():gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/"
    if key_url then
      url = key_url:gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/"
    end
    if LuaInterface:io_dir_exsit("./data/account/" .. url) then
      local prefix = StdioRoot .. "data/account/" .. url
      local path2 = filename:match("%.data2$") and filename or filename .. ".data2"
      local path = filename:match("%.data$") and filename or filename .. ".data"
      local path2tmp = filename:match("%.data2$") and filename or filename .. ".data2tmp"
      os.remove(prefix .. path)
      os.remove(prefix .. path2)
      os.remove(prefix .. path2tmp)
    end
    self:delete_cache_dir_file(filename)
  end,
  set_rpc_errorcode = function(self, code)
    self.preset_rpc_errorcode = code
  end
}

function _G.OnWebSocketDataCallback(socket, packdata, isbin)
  local conn = container.u2conn[socket]
  if conn then
    conn:push(packdata)
  end
end

function _G.OnWebSocketStateChangeCallback(socket, state)
  local conn = container.u2conn[socket]
  if conn then
    conn:onStateChange(state)
  end
end

local config_key2_value = {}

function _G.g_get_config_value(key)
  if not config_key2_value[key] then
    local a = {}
    for k in key:gmatch("[^%.]+") do
      table.insert(a, k)
    end
    local name, id, keyname = unpack(a)
    if name and id then
      local t = loadwwwcache("res/" .. name)
      if t then
        local c = t[id] or tonumber(id) and t[tonumber(id)] or nil
        if c then
          local value
          if keyname then
            value = c and (c[keyname] or tonumber(keyname) and c[tonumber(keyname)]) or nil
          else
            value = c
          end
          if type(value) == "string" or type(value) == "number" then
            config_key2_value[key] = value
          end
        end
      end
    end
  end
  return config_key2_value[key]
end

_G.container = container
return container
