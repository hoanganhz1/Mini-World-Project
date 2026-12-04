local class = _G.class
if not class then
  return
end
local container = _G.container

local function canUseNewCommonParam()
  return httpServer ~= nil and httpServer.g_generateCommonParamForServer ~= nil
end

class.define("ManagerBase", {
  valid = true,
  events = {},
  account = nil,
  eventcache = {
    get = function(self)
      return client_M.eventcache
    end
  },
  container = {
    get = function(self)
      return container
    end
  },
  conn = {
    get = function(self)
      return self.container.conn
    end
  },
  chatpushconn = {
    get = function(self)
      return self.container.chatpushconn
    end
  },
  cluster = {
    get = function(self)
      return self.service.cluster
    end
  },
  now = {
    get = function(self)
      return self.conn.svrtime
    end
  },
  const = {
    get = function(self)
      return cpp_const
    end
  },
  cache = {
    get = function(self)
      return self.account.cache
    end
  },
  Uin = {
    get = function(self)
      return self.account.Uin
    end
  },
  isnewDeviceID = true,
  versionlow = false,
  is_real_login = false,
  ctxpop = function(self, key)
    return self.account:ctxpop(key)
  end,
  ctxput = function(self, key, value)
    return self.account:ctxput(key, value)
  end,
  ctxclear = function(self, key)
    return self.account:ctxclear(key)
  end,
  load_from_file = function(self, path)
    local data = self.container:load_from_file(path)
    if not data and path == "current" then
      local apiid = LuaInterface:getApiId()
      if apiid == 45 or apiid == 345 or apiid == 346 then
        local s = GetClientInfo():getUserAccountInfo()
        if s then
          local ok, json = pcall(JSON.decode, JSON, s)
          if ok and json then
            local url = LuaInterface:geturl()
            if url and json.url and url == json.url then
              data = json.data
            end
          end
        end
      end
    end
    if not data and path == "current" then
      local env = utils.env
      local jsonstr = GetClientInfo():ReadMemFile("current", "current" .. env)
      local ok, json = pcall(JSON.decode, JSON, jsonstr)
      if ok and json then
        if json.encrypt then
          data = xxtea.decrypt(json.encrypt, string.len(json.encrypt), "b64")
        else
          data = json
        end
      end
    end
    if path == "current" and type(data) == "string" then
      local ok, json = pcall(JSON.decode, JSON, data)
      if ok and type(json) == "table" then
        data = json
      end
    end
    return data
  end,
  save_to_file = function(self, path, data)
    data = IS_WeGame_SaveAccount and IS_WeGame_SaveAccount(path) and Handle_NewWeGame_RecordData and Handle_NewWeGame_RecordData(path, data) or data
    if path == "current" or path == "currentv2" then
      local env = utils.env
      local old = self:load_from_file(path)
      local same = table.equal(old, data)
      local filename = path == "current" and "history" or "historyv2"
      if not old then
        local history = self:load_from_file(filename)
        if type(history) ~= "table" then
          history = {}
        end
        table.insert(history, data)
        self:save_to_file(filename, history)
        GetClientInfo():writeDocumentsFile(filename .. env, JSON:encode(history))
      end
      if old and same == false then
        local history = self:load_from_file(filename)
        if type(history) ~= "table" then
          history = {}
        end
        table.insert(history, data)
        self:save_to_file(filename, history)
        GetClientInfo():writeDocumentsFile(filename .. env, JSON:encode(history))
      end
      do
        local apiid = LuaInterface:getApiId()
        if apiid == 45 or apiid == 345 or apiid == 346 then
          local ok, jsonstr = pcall(JSON.encode, JSON, {
            data = data,
            url = LuaInterface:geturl()
          })
          if ok and jsonstr then
            GetClientInfo():saveUserAccountInfo(jsonstr)
          end
        end
      end
      do
        local env = utils.env
        local ok, jsonstr = pcall(JSON.encode, JSON, data)
        if ok and jsonstr then
          if xxtea then
            local b64string = xxtea.encrypt(jsonstr, string.len(jsonstr), "b64")
            GetClientInfo():writeDocumentsFile(path .. env, JSON:encode({encrypt = b64string}))
          else
            GetClientInfo():writeDocumentsFile(path .. env, jsonstr)
          end
        end
      end
      local env = utils.env
      local ok, jsonstr = pcall(JSON.encode, JSON, data)
      if ok and jsonstr then
        if xxtea then
          local b64string = xxtea.encrypt(jsonstr, string.len(jsonstr), "b64")
          GetClientInfo():WriteMemFile(path, path .. env, JSON:encode({encrypt = b64string}))
        else
          GetClientInfo():WriteMemFile(path, path .. env, jsonstr)
        end
      end
    end
    return self.container:save_to_file(path, data)
  end,
  delete_file = function(self, path)
    return self.container:delete_file(path)
  end,
  httpstring = function(self, url, timeout)
    return self.container:httpstring(url, timeout)
  end,
  remote_call = function(self, servicename, methodname, ...)
    local cost_time = os.time()
    print(string.format("log_remote_call req Uin=%s, servicename=%s, methodname=%s", tostring(AccountManager:getUin()), servicename, methodname))
    local account = self.account
    local standalone = self.container.cfg.standalone
    if not client_M.do_not_showloadloop[methodname] then
      ShowNoTransparentLoadLoop()
    end
    local pwd_wrong = self.pwd_wrong or false
    if pwd_wrong == true then
      if not client_M.do_not_showloadloop[methodname] then
        HideNoTransparentLoadLoop()
      end
      return ErrorCode.ACCOUNT_PASSWD_NOT_OK
    end
    local precheckcode = account:precheck(methodname, ...)
    if precheckcode ~= ErrorCode.OK then
      if not client_M.do_not_showloadloop[methodname] then
        HideNoTransparentLoadLoop()
      end
      return precheckcode
    end
    print("pwd_wrong =", pwd_wrong, "standalone = ", standalone, "remote_call ", servicename, methodname, ...)
    local start_time = threadpool:msec()
    local ret
    if standalone == true then
      account:tick(self.now)
      if not client_M.do_not_showloadloop[methodname] then
        HideNoTransparentLoadLoop()
      end
      local f = account and account.pseudo[methodname]
      if f then
        local result = {
          pcall(f, account, ...)
        }
        if not result[1] then
          print(result)
          ret = {
            ErrorCode.EXCEPTION,
            result[2]
          }
        else
          table.remove(result, 1)
          ret = result
        end
      else
        ret = {
          ErrorCode.OK
        }
      end
    else
      for i = 1, 600 do
        if self.conn.is_doing_rpc == false then
          break
        end
        threadpool:wait(0.1)
      end
      local version_info = account:version_info()
      account:pre_rpc()
      if self.cluster[servicename][methodname] then
        local isOK, params = g_appendPrivateParams(servicename, methodname, {
          ...
        })
        ret = {
          self.cluster[servicename][methodname](version_info, unpack(params))
        }
      end
      if not client_M.do_not_showloadloop[methodname] then
        HideNoTransparentLoadLoop()
      end
      if ret and ret[1] == ErrorCode.OK and ret[2] then
        local data = table.remove(ret, 2)
        if type(data) == "table" and type(data[1]) == "number" then
          local ts = table.remove(data, 1) + utils.time_2017_01_01
          account:sync(data)
          self.conn:adjust_sec(ts)
          account:tick(ts)
        end
      end
    end
    self:do_remote_result(ret, servicename, methodname, ...)
    if not ret then
      print(string.format("log_remote_call resp ret_nil servicename=%s, methodname=%s", servicename, methodname), gDebugTraceback())
    end
    local code = ret and ret[1]
    print(string.format("log_remote_call resp Uin=%s, servicename=%s, methodname=%s, code=%d, cost_time=%d", tostring(AccountManager:getUin()), servicename, methodname, code, os.time() - cost_time))
    if code == ErrorCode.OK then
      if type(account[methodname]) == "function" then
        local a = {
          ...
        }
        local result = {}
        if methodname == "task_reward" then
          local extParam = a[3]
          print("task reward param extParam is", extParam)
          a = {
            a[1],
            a[2],
            ret[2],
            ret[3],
            extParam
          }
        else
          for i = 2, #ret do
            table.insert(a, ret[i])
          end
        end
        result = {
          pcall(account[methodname], account, unpack(a))
        }
        if not result[1] then
          print("Error", result[2])
          account:post_rpc()
          return ErrorCode.EXCEPTION, result[2]
        end
        account:post_rpc()
        account:flush()
        return unpack(result, 2)
      else
        account:post_rpc()
        return unpack(ret)
      end
    else
      local conn = self.conn
      if code == ErrorCode.TIMEOUT then
        if conn and 3 <= (conn.timeout_count or 0) then
          conn.timeout_count = 0
          conn.authed = false
          conn:closesocket()
        else
          conn.timeout_count = (conn.timeout_count or 0) + 1
        end
      end
      if code == ErrorCode.OK then
        conn.timeout_count = 0
      end
      print("remote_call ", servicename, methodname, "args:", {
        ...
      }, "=>", ErrorCode[code], unpack(ret, 2))
      account:post_rpc()
      return unpack(ret)
    end
  end,
  statics_for_today_dot = function(self, key, num)
    num = num or 1
    local account = self.account
    if account and type(key) == "string" then
      local Uin = account.Uin or 0
      local path = "statics_for_today_" .. Uin
      local day = utils.ts2day(self.now)
      local statics = self:load_from_file(path) or {day = day}
      if day ~= statics.day then
        statics = {day = day}
      end
      statics[key] = (statics[key] or 0) + num
      self:save_to_file(path, statics)
    end
  end,
  statics_for_today_get = function(self, key)
    local account = self.account
    if account and type(key) == "string" then
      local Uin = account.Uin or 0
      local path = "statics_for_today_" .. Uin
      local day = utils.ts2day(self.now)
      local statics = self:load_from_file(path) or {day = day}
      if day ~= statics.day then
        statics = {day = day}
      end
      return statics and statics[key] or 0
    end
  end,
  savecfg = function(self, key, value)
    local account = self.account
    if account and type(key) == "string" then
      local Uin = account.Uin or 0
      local path = "config_" .. Uin
      local t = self:load_from_file(path) or {}
      t[key] = value
      self:save_to_file(path, t)
    end
  end,
  getcfg = function(self, key)
    local account = self.account
    if account and type(key) == "string" then
      local Uin = account.Uin or 0
      local path = "config_" .. Uin
      local t = self:load_from_file(path)
      return t and t[key]
    end
  end,
  http_encode = function(self, data)
    local packdata = client_M.msgpack.pack(data)
    local s = xxtea.encrypt_zip(packdata, #packdata, "b64")
    s = s:gsub("+", "-"):gsub("/", "_"):gsub("=", ":")
    return s
  end,
  http_decode = function(self, pkg)
    return client_M.msgpack.unpack(xxtea.decrypt_unzip(pkg, string.len(pkg), "b64"))
  end,
  http_rpc = function(self, path, methodname, info)
    local msg = self:http_encode(info)
    local query = "msg=" .. msg
    local tosign = query .. "&key=" .. client_M.http_authkey
    local sign = g_recharge_md5_related.md5sum(tosign, #tosign)
    local url = LuaInterface:geturl()
    url = url:gsub("/$", "")
    if not path:match("^/") then
      path = "/" .. path
    end
    path = path:gsub("/$", "")
    path = path .. "/" .. methodname
    if not client_M.do_not_showloadloop[methodname] then
      ShowNoTransparentLoadLoop()
    end
    local ret = {
      http_get_with_rpc(url .. path .. "?" .. query .. "&sign=" .. sign)
    }
    if not client_M.do_not_showloadloop[methodname] then
      HideNoTransparentLoadLoop()
    end
    return unpack(ret)
  end,
  http_rpc_2 = function(self, path, methodname, info, user_data)
    if canUseNewCommonParam() then
      local commonParam = httpServer:g_generateCommonParamForServer()
      for i, v in pairs(commonParam) do
        if not info[i] then
          info[i] = v
        end
      end
    end
    local msg = self:http_encode(info)
    local query = "msg=" .. msg
    local tosign = query .. "&key=" .. client_M.http_authkey
    local sign = g_recharge_md5_related.md5sum(tosign, #tosign)
    local url = LuaInterface:geturl()
    url = url:gsub("/$", "")
    if not path:match("^/") then
      path = "/" .. path
    end
    path = path:gsub("/$", "")
    path = path .. "/" .. methodname
    if not client_M.do_not_showloadloop[methodname] then
      ShowNoTransparentLoadLoop()
    end
    if not http_get_with_rpc_2 then
      print("\230\151\167\231\137\136\229\174\162\230\136\183\231\171\175+\230\150\176\231\137\136client.lua")
      local ret = {
        http_get_with_rpc(url .. path .. "?" .. query .. "&sign=" .. sign)
      }
      if not client_M.do_not_showloadloop[methodname] then
        HideNoTransparentLoadLoop()
      end
      return unpack(ret)
    end
    local timeout = user_data.timeout
    local fullUrl = url .. path .. "?" .. query .. "&sign=" .. sign
    local code, json, http_ret = http_get_with_rpc_2(fullUrl, timeout, nil, user_data)
    if not client_M.do_not_showloadloop[methodname] then
      HideNoTransparentLoadLoop()
    end
    return code, json, http_ret
  end,
  http_login = function(self, path, methodname, info, callback)
    local mm = ""
    info.DeviceID = info.DeviceID or GetClientInfo():getDeviceID() or "cantget"
    info.source = info.source or "nosource"
    info.version = info.version or LuaInterface:getCltVersion() or "noversion"
    info.apiid = LuaInterface:getApiId() or ""
    for k, v in pairs(info) do
      mm = mm .. "&" .. k .. "=" .. v
    end
    local msg = self:http_encode(info)
    local query = "msg=" .. msg
    local tosign = query .. "&key=" .. client_M.http_authkey
    local sign = g_recharge_md5_related.md5sum(tosign, #tosign)
    local url = LuaInterface:geturl()
    url = url:gsub("/$", "")
    if not path:match("^/") then
      path = "/" .. path
    end
    path = path:gsub("/$", "")
    path = path .. "/" .. methodname
    if not client_M.do_not_showloadloop[methodname] then
      ShowNoTransparentLoadLoop()
    end
    url = url .. path .. "?" .. query .. "&sign=" .. sign .. mm
    if canUseNewCommonParam() then
      local extInfo = httpServer:g_generateCommonParamForServer({})
      url = url .. httpServer:GetParamStrEncode(extInfo)
    end
    local seq = gen_gid()
    while not ns_http do
      threadpool:wait(0)
    end
    ns_http.func.rpc_string_raw(url, function(ret)
      if callback then
        callback(ret)
        callback = nil
      end
      threadpool:notify(seq, ErrorCode.OK, ret)
    end, nil, 2)
    local code, http_result = threadpool:wait(seq, 300, tick)
    local ret_msg = {}
    local ok
    if code == ErrorCode.OK then
      ok, ret_msg = pcall(JSON.decode, JSON, http_result)
    end
    if not client_M.do_not_showloadloop[methodname] then
      HideNoTransparentLoadLoop()
    end
    return ret_msg
  end,
  http_login_post = function(self, path, methodname, info)
    info.DeviceID = info.DeviceID or GetClientInfo():getDeviceID() or "cantget"
    info.source = info.source or "nosource"
    info.version = info.version or LuaInterface:getCltVersion() or "noversion"
    info.apiid = LuaInterface:getApiId() or ""
    local url = LuaInterface:geturl()
    url = url:gsub("/$", "")
    if not path:match("^/") then
      path = "/" .. path
    end
    path = path:gsub("/$", "")
    path = path .. "/" .. methodname
    if not client_M.do_not_showloadloop[methodname] then
      ShowNoTransparentLoadLoop()
    end
    url = url .. path
    local postdata = JSON:encode(info)
    local seq = gen_gid()
    while not ns_http do
      threadpool:wait(0)
    end
    ns_http.func.rpc_do_http_post(url, function(ret)
      threadpool:notify(seq, ErrorCode.OK, ret)
    end, nil, postdata)
    local code, http_result = threadpool:wait(seq, 300, tick)
    local ret_msg = {}
    local ok
    if code == ErrorCode.OK then
      ok, ret_msg = pcall(JSON.decode, JSON, http_result)
    end
    if not client_M.do_not_showloadloop[methodname] then
      HideNoTransparentLoadLoop()
    end
    return ret_msg
  end,
  show_errormsg = function(self, code, methodname)
    if methodname then
      if not client_M.do_not_showloadloop[methodname] and not client_M.do_not_show_errrocode[code] then
        ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
      end
    elseif not client_M.do_not_show_errrocode[code] then
      ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
    end
  end,
  do_remote_result = function(self, result, servicename, methodname)
    if type(result) == "table" and type(result[1]) == "number" then
      do
        local code = result[1]
        if code == ErrorCode.OK then
          local obj = self.account
          if obj:check_written_off() then
            result[1] = ErrorCode.PRECHECK_ACCOUNT_IS_WRITTEN_OFF
          else
            if obj:isFreeze() then
              result[1] = ErrorCode.PRECHECK_ACCOUNT_IS_FREEZED
              result[2] = {
                reason = obj.FreezeReason,
                timeleft = obj.FreezeTimeLeft
              }
            else
            end
          end
        end
      end
      local code = result[1]
      local info = result[2]
      if code == ErrorCode.PRECHECK_ACCOUNT_IS_FREEZED then
        local env = utils.env or 0
        if type(info) == "table" and type(info.timeleft) == "number" and info.timeleft > 0 and not client_M.do_not_showloadloop[methodname] and env < 10 then
          local stringid = 10589
          local s = DefMgr and DefMgr.getStringDef and DefMgr:getStringDef(stringid)
          local reason = info.reason or ""
          if type(s) == "string" and 0 < #s and type(reason) == "string" then
            self:msgbox(GetS(stringid, os.date("%Y-%m-%d %H:%M", getServerNow() + info.timeleft)))
          elseif not client_M.do_not_showloadloop[methodname] and not client_M.do_not_show_errrocode[code] then
            if ShowGameTipsWithoutFilter then
              ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
            else
              ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
            end
          end
        elseif not client_M.do_not_showloadloop[methodname] and not client_M.do_not_show_errrocode[code] then
          if ShowGameTipsWithoutFilter then
            if CheckHistoryAccountIsOutOfDate and CheckHistoryAccountIsOutOfDate(code) then
            else
              ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
            end
          else
            ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
          end
        end
      else
        if code ~= ErrorCode.OK and not client_M.do_not_showloadloop[methodname] and not client_M.do_not_show_errrocode[code] then
          if code == ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
            MessageBox(4, GetS(t_ErrorCodeToString[code]), function(btn)
              if btn == "center" then
                _G.IgnoreEsc = false
                if GameExit then
                  return GameExit()
                else
                  return GetClientApp():GameExit()
                end
              end
            end)
          elseif ShowGameTipsWithoutFilter then
            if CheckHistoryAccountIsOutOfDate and CheckHistoryAccountIsOutOfDate(code) then
            else
              ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code], code), 3)
            end
          else
            ShowGameTips(GetS(t_ErrorCodeToString[code], code), 3)
          end
        else
        end
      end
    end
    return result
  end,
  do_data_update = function(self, sync_role_info)
    local conn = container and container.conn
    if conn and not conn.other then
      conn:heartbeat()
    end
    local cltapiid = LuaInterface:getApiId()
    local device_system = ""
    local devinfo = type(AdGetDeviceInfo) == "function" and AdGetDeviceInfo() or nil
    if devinfo and devinfo.SystemVersion and devinfo.Platform then
      device_system = string.format("%s%s", devinfo.SystemVersion, devinfo.Platform)
    end
    local _sendData = {
      ApiID = cltapiid,
      Longitude = LuaInterface:getLongtitude(),
      Latitude = LuaInterface:getLantitude(),
      CltVersion = LuaInterface:getCltVersion(),
      CltType = LuaInterface:getCltTye(),
      RoleInfo = sync_role_info and self.account and self.account.Account and self.account.Account.RoleInfo or nil,
      extra = {
        Country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or nil,
        DeviceToken = GetDeviceManager():getDeviceToken() or nil,
        DeviceVender = GetDeviceManager():getDeviceVender() or nil,
        DeviceModel = type(GetDeviceModel) == "function" and GetDeviceModel() or nil,
        DeviceID = GetClientInfo():getDeviceID() or "cantget",
        CltApiID = cltapiid,
        CltLang = get_game_lang and get_game_lang() or "",
        DeviceSystem = device_system,
        shouq_channel_id = cltapiid == 56 and getShouQChannelId and getShouQChannelId() or nil,
        adid = type(MINIW__GetIDFA) == "function" and MINIW__GetIDFA() or ""
      },
      birthday = sync_role_info and self.account and self.account.birthday or nil
    }
    print("1 .data_update sendData=", _sendData)
    local code, svrinfo = self:remote_call("baseinfo", "update", _sendData)
    print("1 .data_update", code, svrinfo)
    print("1 .data_needauthcity", code, svrinfo and svrinfo.needauthcity or "")
    if code == ErrorCode.OK then
      local obj = self.account
      obj.svrinfo = svrinfo
      obj:OnAccountDirty()
      obj:makeBuddyDetail()
      self.isnewDeviceID = svrinfo.isnewDeviceID
      self.versionlow = svrinfo.versionlow
      local codesafe = self:safeverify()
      if ErrorCode.OK ~= codesafe then
        print("safeverify return ", codesafe)
        self.conn.authed = false
        self.conn.token = nil
        self.conn.sign = nil
        self.conn.other = nil
        return codesafe, svrinfo
      end
      if AccountGameModeClass and AccountGameModeClass.ResetGameMode then
        AccountGameModeClass:ResetGameMode()
      end
      if AccountManager:realname_state() == 1 and HideIdentityNameAuthFrame then
        HideIdentityNameAuthFrame(true)
      end
    end
    return code, svrinfo
  end,
  data_update = function(self, sync_role_info)
    if threadpool.running then
      return self:do_data_update(sync_role_info)
    else
      threadpool:work(function()
        return self:do_data_update(sync_role_info)
      end)
    end
  end,
  notify_data_update = function(self)
    threadpool:work(function()
      self:data_update()
    end)
  end,
  do_chatpush = function(self)
    local enable = true
    local chatpushconn = self.chatpushconn
    if not chatpushconn.valid then
      if enable then
        chatpushconn:start()
        if not chatpushconn.isopen then
          local Uin = AccountManager:getUin()
          print("not chatpushconn.isopen " .. Uin)
          local env = utils.env
          local lburl = ""
          if env == 1 then
            lburl = "http://120.24.64.132:19601/"
          elseif env == 0 then
            lburl = "http://chatpush.mini1.cn:19601/"
          elseif env == 2 then
            lburl = "http://211.159.183.137:19601/"
          elseif env == 11 then
            lburl = "http://shequ.miniworldplus.com:19090"
          elseif env == 10 then
            lburl = "http://chatpush.miniworldgame.com:19601"
          end
          if ns_version.pushchat and ns_version.pushchat.pushlb and type(ns_version.pushchat.pushlb) == "string" then
            local pushlb = utils.split(ns_version.pushchat.pushlb, ",")
            if 0 < #pushlb then
              lburl = pushlb[math.random(#pushlb)]
            end
          end
          if lburl and lburl ~= "" then
            chatpushconn:connect(Uin, lburl)
          else
            print("chatpushconn get lburl error")
          end
        else
          print("chatpushconn.isopen " .. Uin)
        end
      else
        print("chatpushconn.disable")
      end
    end
  end,
  get_account_info = function(self, Uin)
    self.account = class.Account.new(Uin, self)
    local standalone = self.container.cfg.standalone
    AccountManager:enterGame2New()
    return ErrorCode.OK, "not_first_login"
  end,
  create_account = function(self, Uin)
    self.account = class.Account.new(Uin, self)
    return ErrorCode.OK
  end,
  loop = function(self)
    while self.valid do
      if #self.events > 0 then
        local e = table.remove(self.events, 1)
        if e[1] == "chest_need_update" then
          print("Chest Exp, \229\186\148\232\175\165\229\141\135\231\186\167\228\186\134, \233\135\141\230\150\176\232\176\131\231\148\168\228\184\139chest_update")
          local code = self:remote_call("homesvr", "chest_update")
          self:trigger("postUpdateChestTree", code == ErrorCode.OK and 1 or code)
        else
          print("trigger event", e)
          GameEventQue[e[1]](GameEventQue, unpack(e, 2))
        end
      end
      threadpool:wait(0)
    end
  end,
  trigger = function(self, eid, ...)
    local n = #self.events
    for i = n, 1, -1 do
      local e = self.events[i]
      if e[1] == eid then
        table.remove(self.events, i)
      end
    end
    table.insert(self.events, {
      eid,
      ...
    })
  end,
  time2string = function(self, ts)
    ts = ts or os.time()
    return "(" .. os.date("%Y", ts) .. "-" .. os.date("%m", ts) .. "-" .. os.date("%d", ts) .. " " .. os.date("%X", ts) .. ")"
  end,
  route = function(self, msgid, Uin, ...)
    self.cluster.buddysvr.route(msgid, Uin, ...)
  end,
  routemore = function(self, msgid, Uins, ...)
    self.cluster.buddysvr.routemore(msgid, Uins, ...)
  end,
  listento = function(self, msgid, func)
    if self.service then
      self.service:listento(msgid, func)
    end
  end,
  unlistento = function(self, msgid)
    if self.service and self.service.unlisten then
      self.service:unlistento(msgid)
    end
  end,
  msgbox = function(self, msg, boxtype, timeout, tick)
    while threadpool:waitting("msgbox") do
      threadpool:wait(0)
    end
    if type(MessageBox) == "function" then
      threadpool:work(function()
        MessageBox(boxtype or 4, msg, function(btn)
          threadpool:notify("msgbox", ErrorCode.OK, btn)
        end)
      end)
      return threadpool:wait("msgbox", timeout or 86400, tick)
    end
    return ErrorCode.OK
  end,
  update_policyAgeControl = function(self)
    local env = utils.env or 0
    local url
    if env == 1 or env == 2 then
      url = client_M.policyAgeControlConfig.policyAgeControlurl.test_url
    elseif env == 0 then
      url = client_M.policyAgeControlConfig.policyAgeControlurl.url
    else
      return ErrorCode.OK
    end
    while not ns_http do
      threadpool:wait(0)
    end
    timeout = timeout or config and config.timeout or 30
    local seq = gen_gid()
    ns_http.func.rpc_string_raw(url, function(ret)
      threadpool:notify(seq, ErrorCode.OK, ret)
    end, nil, 2)
    local code, http_result = threadpool:wait(seq, timeout, tick)
    if code == ErrorCode.OK then
      local func = load("return " .. http_result)
      local httpresult = func()
      if httpresult.ret == ErrorCode.OK and client_M.policyAgeControlConfig and client_M.policyAgeControlConfig.policyAgeControl then
        client_M.policyAgeControlConfig.policyAgeControl = httpresult.data[1]
        return code, httpresult.data[1]
      end
    end
    return code, http_result
  end,
  chatpush_rpc = function(self, ...)
    if not self.chatpushconn then
      return ErrorCode.FAILED
    end
    local base64CharTable = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    
    local function base64decode(data)
      data = string.gsub(data, "[^" .. base64CharTable .. "=]", "")
      return (data:gsub(".", function(x)
        if x == "=" then
          return ""
        end
        local r, f = "", base64CharTable:find(x) - 1
        for i = 6, 1, -1 do
          r = r .. (f % 2 ^ i - f % 2 ^ (i - 1) > 0 and "1" or "0")
        end
        return r
      end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(x)
        if #x ~= 8 then
          return ""
        end
        local c = 0
        for i = 1, 8 do
          c = c + (x:sub(i, i) == "1" and 2 ^ (8 - i) or 0)
        end
        return string.char(c)
      end))
    end
    
    local function encode(data)
      local msg = table2json(data)
      local encmsg = self.chatpushconn:encrypt(msg)
      local b64str = ns_http.func.base64_encode(encmsg)
      return ns_http.func.url_encode(b64str)
    end
    
    local function decode(data)
      local b64str = base64decode(data)
      local decstr = self.chatpushconn:decrypt(b64str)
      return json2table(decstr)
    end
    
    local env = utils.env
    local msgurl = ""
    if env == 1 then
      msgurl = "http://120.24.64.132:19601/"
    elseif env == 0 then
      msgurl = "http://chatpush.mini1.cn:19601/"
    elseif env == 2 then
      msgurl = "http://211.159.183.137:19601/"
    elseif 10 <= env then
      if get_version_ma_map_url then
        local fasturl = get_version_ma_map_url()
        if fasturl and fasturl ~= "" then
          local ip, port = fasturl:match("http://([^:]+):(%d+)")
          if ip and port then
            msgurl = string.format("http://%s:19601", ip)
          end
        end
      end
      if not msgurl or msgurl == "" then
        if env == 11 then
          msgurl = "http://shequ.miniworldplus.com:19090"
        elseif env == 10 then
          msgurl = "http://chatpush.miniworldgame.com:19601"
        end
      end
    end
    if ns_version.chatpushmsg and ns_version.chatpushmsg.msgurls and type(ns_version.chatpushmsg.msgurls) == "string" then
      local urls = utils.split(ns_version.chatpushmsg.msgurls, ",")
      if 0 < #urls then
        msgurl = urls[math.random(#urls)]
      end
    end
    local reqparams = {
      ...
    }
    local uin = AccountManager:getUin()
    local key = "#Chat@Push.99#"
    local time = self.now
    local auth = gFunc_getmd5(time .. key .. uin)
    local extdata = encode(reqparams)
    local lbserver = string.format("%s/minilb/rpc/?uid=%d&time=%d&auth=%s&extend_data=%s", msgurl, uin, time, auth, extdata)
    local code, respdata = http_get_string_with_rpc(lbserver)
    if code and respdata and code == ErrorCode.OK then
      return unpack(decode(respdata))
    end
    return ErrorCode.FAILED
  end,
  chatpush_rpc2 = function(self, ...)
    local env = utils.env
    local msgurl = ""
    if env == 1 then
      msgurl = "http://120.24.64.132:19601/"
    elseif env == 0 then
      msgurl = "http://chatpush.mini1.cn:19601/"
    elseif env == 2 then
      msgurl = "http://211.159.183.137:19601/"
    elseif 10 <= env then
      if get_version_ma_map_url then
        local fasturl = get_version_ma_map_url()
        if fasturl and fasturl ~= "" then
          local ip, port = fasturl:match("http://([^:]+):(%d+)")
          if ip and port then
            msgurl = string.format("http://%s:19601", ip)
          end
        end
      end
      if not msgurl or msgurl == "" then
        if env == 11 then
          msgurl = "http://shequ.miniworldplus.com:19090"
        elseif env == 10 then
          msgurl = "http://chatpush.miniworldgame.com:19601"
        end
      end
    end
    if ns_version.chatpushmsg and ns_version.chatpushmsg.msgurls and type(ns_version.chatpushmsg.msgurls) == "string" then
      local urls = utils.split(ns_version.chatpushmsg.msgurls, ",")
      if 0 < #urls then
        msgurl = urls[math.random(#urls)]
      end
    end
    local reqparams = {
      ...
    }
    local uin = AccountManager:getUin()
    local key = "#Chat@Push.99#"
    local time = os.time()
    local extdata = table2json(reqparams)
    local auth = gFunc_getmd5(time .. key .. uin .. extdata)
    local lbserver = string.format("%s/minilb/rpc2/?uid=%d&time=%d&auth=%s", msgurl, uin, time, auth)
    local seq = gen_gid()
    while not ns_http do
      threadpool:wait(0)
    end
    ns_http.func.rpc_do_http_post(lbserver, function(ret)
      threadpool:notify(seq, ErrorCode.OK, ret)
    end, nil, extdata)
    local code, respdata = threadpool:wait(seq, 10)
    if code and respdata and code == ErrorCode.OK then
      return unpack(json2table(respdata))
    end
    return ErrorCode.FAILED
  end,
  set_lookdevice = function(self, islook)
    return self:remote_call("baseinfo", "set_lookdevice", islook)
  end,
  is_lookdevice = function(self)
    if false == AccountManager:isLogin() then
      return false
    end
    if self.account and self.account.leveldb then
      return self.account.leveldb.islookdevice or false
    end
    return false
  end,
  getLastDevices = function(self)
    if self.account and self.account.leveldb and self.account.leveldb.latest_device_rec then
      return self.account.leveldb.latest_device_rec
    end
    return {}
  end
})
