if not loadwwwcache then
  return
end
local config = loadwwwcache("config")
local servicesconfig = config.services

local function get_msg_cfg(servicename, methodname)
  local c = servicesconfig and servicesconfig[servicename]
  return c and c.methods and c.methods[methodname], c
end

local function StringSplit1(str, delimiter)
  if str == nil or str == "" or delimiter == nil then
    return nil
  end
  local result = {}
  for match in str:gmatch("(.-)" .. delimiter) do
    table.insert(result, match)
  end
  return result
end

_G.table2json = _G.table2json or function(data)
  if type(data) ~= "table" then
    return ""
  end
  local ok, json = pcall(JSON.encode, JSON, data)
  if not ok then
    print("JSON.encode Error!", table.tostring(data))
    return ""
  end
  return json
end
_G.json2table = _G.json2table or function(json)
  if type(json) ~= "string" or string.len(json) == 0 then
    return {}
  end
  local ok, data = pcall(JSON.decode, JSON, json)
  if not ok then
    print("JSON.decode Error!", json)
    return {}
  end
  if type(data) ~= "table" then
    return {}
  end
  return data
end
return class.define("ScriptSupport", {
  msglist = {},
  registry = {},
  listener_list = {},
  snap_list = {},
  constructor = function(self)
  end,
  OnInit = function(self)
    do
      local threadnum = 10
      for i = 1, threadnum do
        threadpool:work(function()
          while true do
            repeat
              do
                local m = table.remove(self.msglist, 1)
                if not m then
                else
                  local lang, msg_type, servicename, methodname, seq, ts, args_or_result = unpack(m)
                  if msg_type == 0 then
                    do
                      local cfg, serviceconfig = get_msg_cfg(servicename, methodname)
                      local rpc = cfg and cfg.rpc or "twoway"
                      if rpc == "oneway" then
                        do
                          local code, ok = self.cluster.statics.overload(servicename, methodname, 1)
                          if code == ErrorCode.OK and ok == true then
                            print("XXXXXXXXXXXXXXXX oneway \232\191\135\232\189\189\228\191\157\230\138\164 \232\182\133\232\191\135\232\174\190\229\174\154\231\154\132\230\156\128\229\164\167\233\162\145\231\142\135", servicename, methodname)
                            break -- pseudo-goto
                          end
                          self.cluster[servicename][methodname](unpack(args_or_result))
                        end
                        break -- pseudo-goto
                      end
                      if rpc == "twoway" then
                        local code, ok = self.cluster.statics.overload(servicename, methodname, 1)
                        if code == ErrorCode.OK and ok == true then
                          print("XXXXXXXXXXXXXXXX twoway  \232\191\135\232\189\189\228\191\157\230\138\164 \232\182\133\232\191\135\232\174\190\229\174\154\231\154\132\230\156\128\229\164\167\233\162\145\231\142\135", servicename, methodname)
                          scriptsupport.send(table2json({
                            1,
                            servicename,
                            methodname,
                            seq,
                            ts,
                            {
                              ErrorCode.OVERLOAD
                            }
                          }), lang)
                          break -- pseudo-goto
                        end
                        if serviceconfig.service then
                          do
                            local ret = {
                              self.cluster[servicename][methodname](unpack(args_or_result))
                            }
                            scriptsupport.send(table2json({
                              1,
                              servicename,
                              methodname,
                              seq,
                              ts,
                              ret
                            }), lang)
                          end
                          break -- pseudo-goto
                        end
                        if cfg.simple == true or servicename == "login" then
                          do
                            local ret = {
                              self.cluster[servicename][methodname](unpack(args_or_result))
                            }
                            scriptsupport.send(table2json({
                              1,
                              servicename,
                              methodname,
                              seq,
                              ts,
                              ret
                            }), lang)
                          end
                          break -- pseudo-goto
                        end
                        local ret = {
                          AccountManager:remote_call(servicename, methodname, unpack(args_or_result))
                        }
                        scriptsupport.send(table2json({
                          1,
                          servicename,
                          methodname,
                          seq,
                          ts,
                          ret
                        }), lang)
                      else
                      end
                    end
                    break -- pseudo-goto
                  end
                  if msg_type == 1 then
                  else
                  end
                  break -- pseudo-goto
                end
              end
              threadpool:wait(0)
            until true
          end
        end)
      end
    end
    do
      local clone = table.clone(config)
      for servicename, svs in pairs(clone.services) do
        if svs.open == false then
          clone.services[servicename] = nil
        elseif svs.mpm then
          self.cluster.statics.flow_ctl(servicename, 600, 60, svs.mpm)
        end
      end
      scriptsupport.init(table2json(clone))
    end
    
    function _G.__dev_to_game_call__(servicename, methodname, msg)
      local cfg = get_msg_cfg(servicename, methodname)
      if cfg then
        if cfg.thread == false then
          return table2json({
            self.cluster[servicename][methodname](unpack(json2table(msg)))
          })
        else
          return table2json({
            ErrorCode.FAILED,
            "can not call directly !!"
          })
        end
      else
        local c = self.registry[servicename] and self.registry[servicename][methodname]
        if c and c[1] == 0 then
          return scriptsupport.call(servicename, methodname, c[2], msg)
        else
        end
      end
    end
    
    function _G.__dev_to_game_reg__(servicename, methodname, threadflag, lang)
      self.registry[servicename] = self.registry[servicename] or {}
      self.registry[servicename][methodname] = {threadflag, lang}
      self:trigger("on.reg", servicename, methodname, threadflag, lang)
    end
    
    function _G.__dev_to_game_msg__(msg, lang)
      local o = json2table(msg)
      if 4 <= #o then
        local msg_type, servicename, methodname, seq, ts, args_or_result = unpack(o)
        args_or_result = args_or_result or {}
        if msg_type == 0 then
          local cfg = get_msg_cfg(servicename, methodname)
          if not cfg then
            return ""
          end
          if cfg and cfg.thread == false then
            local ret = table2json({
              self.cluster[servicename][methodname](unpack(args_or_result))
            })
            return ret
          end
          if #self.msglist > 64 then
            return ErrorCode.TIMEOUT, " \231\167\175\231\180\175\231\154\132\230\182\136\230\129\175\229\164\170\229\164\154\228\186\134, \231\155\180\230\142\165\232\191\148\229\155\158\232\182\133\230\151\182"
          end
          table.insert(self.msglist, {
            lang,
            msg_type,
            servicename,
            methodname,
            seq,
            ts,
            args_or_result
          })
        else
          if msg_type == 1 and seq and seq ~= 0 then
            threadpool:notify(seq, unpack(args_or_result))
          else
          end
        end
      end
    end
    
    function _G.__dev_to_game_listento__(msgid, lang, listen_type)
      local listener_list = self.listener_list
      listener_list[msgid] = listener_list[msgid] or {}
      for i, v in ipairs(listener_list[msgid]) do
        if v == lang then
          return
        end
      end
      table.insert(listener_list[msgid], lang)
    end
    
    function _G.__trigger__(msgid, obevent)
      local code = self:trigger(msgid, obevent)
      if code == ErrorCode.OK then
        return 1
      else
        return 0
      end
    end
    
    function _G.__triggerlist__(eventNames, obevents)
      obevents = tolua.cast(obevents, "ObserverEvents")
      local nametab = StringSplit1(eventNames, "___")
      local num = obevents:GetEventsNum()
      local listener_list = self.listener_list
      for i = 1, num do
        local obevent = obevents:GetEventByIndex(i - 1)
        if obevent then
          local param = _G.observer_event_table(obevent)
          local silence_list = listener_list[nametab[i]]
          if silence_list and 0 < #silence_list then
            for k = 1, #silence_list do
              _G.GameVM.threadpool:work(silence_list[k], param)
            end
          end
        end
      end
      return ErrorCode.OK
    end
    
    function _G.__json_trigger__(msgid, content)
      local listener_list = self.listener_list
      local l = listener_list[msgid]
      if l then
        local silence_list, functional_lang = unpack(l)
        if functional_lang then
          scriptsupport.trigger(msgid, silence_list, content)
        end
        if silence_list and 0 < #silence_list then
          for i, v in ipairs(silence_list) do
            scriptsupport.trigger(msgid, v, content)
          end
        end
        return ErrorCode.OK, functional_lang and 2 or 1
      else
        return ErrorCode.FAILED
      end
    end
    
    function _G.__dev_to_game_removelisten__(msg)
      if self.listener_list[msg] then
        self.listener_list[msg] = nil
      end
    end
  end,
  tick = function(self)
  end,
  call = function(self, servicename, methodname, ...)
    local c = self.registry[servicename] and self.registry[servicename][methodname]
    if c then
      local threadflag, lang = unpack(c)
      if threadflag == 0 then
        local str = scriptsupport.call(servicename, methodname, lang, msg)
        local data = json2table(str)
        if next(data) then
          return unpack(data)
        else
          return ErrorCode.OK
        end
      elseif threadpool.running then
        local timeout = 10
        local seq = gen_gid()
        scriptsupport.send(table2json({
          0,
          servicename,
          methodname,
          seq,
          threadpool:now(),
          {
            ...
          }
        }), lang)
        return threadpool:wait(seq, timeout)
      else
        return ErrorCode.FAILED, "call not in thread"
      end
    else
      return ErrorCode.FAILED, "no such method"
    end
  end,
  dofile = function(self, file)
    file = file or "./res/luascript/scriptsupport/lua/test.lua"
    if not file:match("^%./") then
      file = "./" .. file
    end
    local f = io.open(file, "r")
    if f then
      local str = f:read("*a")
      f:close()
      local lang = 0
      if file:match("%.py") then
        lang = 1
      else
        if file:match("%.js") then
          lang = 2
        else
        end
      end
      threadpool:work(function()
        scriptsupport.dostring(str, lang)
      end)
      return ErrorCode.OK, " run  " .. file .. " ok"
    else
      return ErrorCode.FAILED, "file not found " .. file
    end
  end,
  dostring = function(self, str, lang)
    lang = lang or 0
    scriptsupport.dostring(str, lang)
    return ErrorCode.OK, " dofile ok "
  end,
  dohttp = function(self, url)
    while not ns_http do
      threadpool:wait(0)
    end
    if not url:match("/") then
      url = url:gsub("%.lua", "")
      local updateurl = LuaInterface:geturl()
      updateurl = updateurl:gsub("/$", "")
      url = updateurl .. "/" .. url .. ".lua"
    end
    local timeout = 120
    local seq = gen_gid()
    ns_http.func.rpc_string(url, function(ret)
      threadpool:notify(seq, ErrorCode.OK, ret)
    end)
    local code, str = threadpool:wait(seq, timeout)
    if code == ErrorCode.OK and str then
      local lang = 0
      if url:match("%.py") then
        lang = 1
      else
        if url:match("%.js") then
          lang = 2
        else
        end
      end
      return self:dostring(str, lang)
    end
    return ErrorCode.FAILED
  end,
  trigger = function(self, msgid, obevent)
    local param = _G.observer_event_table(obevent)
    local listener_list = self.listener_list
    local silence_list = listener_list[msgid]
    if silence_list and 0 < #silence_list then
      for i = 1, #silence_list do
        _G.GameVM.threadpool:work(silence_list[i], param)
      end
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  snap = function(self, name)
    name = name or "default"
    self.snap_list[name] = {
      registry = delegate(function()
        local t = {}
        for k, v in pairs(self.registry) do
          t[k] = v
        end
        return t
      end),
      listener_list = delegate(function()
        local t = {}
        for k, v in pairs(self.listener_list) do
          t[k] = v
        end
        return t
      end)
    }
    self:trigger("on.snap.take", name)
    return ErrorCode.OK, "snap ok"
  end,
  restore = function(self, name)
    name = name or "default"
    local snap = self.snap_list[name]
    if snap then
      local registry = snap.registry
      if registry then
        self.registry = registry
      end
      local listener_list = snap.listener_list
      if listener_list then
        self.listener_list = listener_list
      end
      self.snap_list[name] = nil
      self:trigger("on.snap.restore", name)
      return ErrorCode.OK, "snap restore ok"
    else
      return ErrorCode.FAILED, "no such snap"
    end
  end,
  reg_event_listen = function(self, msg)
    scriptsupport.reg_event_listen(msg)
  end,
  unreg_event_listen = function(self, msg)
    scriptsupport.unreg_event_listen(msg)
  end,
  clear_event_listen = function(self)
    scriptsupport.clear_event_listen()
  end
}, class.ServiceBase)
