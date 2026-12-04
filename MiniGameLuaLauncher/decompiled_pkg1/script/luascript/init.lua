require("luascript.PkgParam")
local ok, msg = pcall(function()
  if not LuaInterface then
    return
  end
  local filecache = {}
  if not LuaInterface.log then
    function LuaInterface.log()
    end
  end
  local www_dir = LuaInterface and LuaInterface.geturl and LuaInterface:geturl():gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/" or ""
  local mode = 1
  local event_listeners = {}
  if mode == 0 then
    function _G.ResetScreenSize(w, h)
      print("ResetScreenSize ", w, h)
    end
  end
  
  local function loadpackage(pkgname)
    LuaInterface:log(" loadpackage " .. pkgname)
    if LuaInterface and LuaInterface.loadpackage then
      if not filecache[pkgname] then
        local ok, pkg = pcall(LuaInterface.loadpackage, pkgname)
        if not ok then
          filecache[pkgname] = "nil"
        else
          filecache[pkgname] = pkg
        end
      end
      local t = filecache[pkgname]
      if t == "nil" then
        return nil
      end
      return t
    end
  end
  
  local StdioRoot = LuaInterface:getStdioRoot()
  local hotfixsuccess = true
  
  local function loadwwwcache(filename, force, notcheckhotfix)
    if notcheckhotfix then
      if not force and filecache[filename] then
        return filecache[filename][2]
      end
      local pkgname = filename:gsub("%.lua$", ""):gsub("%.", "/"):match("([^/]+)$")
      local path = "luascript/" .. filename:gsub("%.data$", ""):gsub("%.lua$", ""):gsub("%.", "/") .. ".lua"
      local ok = LuaInterface and LuaInterface:loadpackage(path)
      if ok then
        filecache[filename] = {
          ok,
          gPackages[pkgname]
        }
        return filecache[filename][2]
      else
        MiniLog("loadwwwcache loadpackage error", path)
        return nil
      end
      return nil
    else
      return LoadWWWFile(filename, force)
    end
  end
  
  local function LoadWWWFile(filename, force)
    if not force and filecache[filename] then
      return filecache[filename][2]
    end
    local prefix = StdioRoot .. "data/www/" .. www_dir .. LuaInterface:getCltVersion() .. "/"
    filename = filename:gsub("/", ".")
    if hotfixsuccess then
      local cachepath2 = filename:match("%.data2$") and filename or filename .. ".data2"
      local f = io.open(prefix .. cachepath2, "r")
      if f then
        local ss = f:read("*a")
        f:close()
        if ss and 32 < #ss then
          local md5 = string.sub(ss, 1, 32)
          local b64 = string.sub(ss, 33)
          if 0 < #b64 and md5 == g_recharge_md5_related.md5sum(b64, #b64) then
            local str = xxtea.decrypt_unzip(b64, string.len(b64), "b64")
            if str then
              local ok, func = pcall(loadstring, str, filename)
              if ok and func then
                filecache[filename] = {
                  ok,
                  func()
                }
                return filecache[filename][2]
              end
            end
          end
        end
      end
      local cachepath = filename:match("%.data$") and filename or filename .. ".data"
      print("loadwwwcache", cachepath)
      local f = io.open(prefix .. cachepath, "r")
      if f then
        local b64 = f:read("*a")
        f:close()
        if 0 < string.len(b64) then
          local str = xxtea.decrypt_unzip(b64, string.len(b64), "b64")
          if str then
            local ok, func = pcall(loadstring, str, filename)
            if ok and func then
              filecache[filename] = {
                ok,
                func()
              }
              return filecache[filename][2]
            end
          end
        end
      else
      end
    end
    local pkgname = filename:gsub("%.lua$", ""):gsub("%.", "/"):match("([^/]+)$")
    local path = "luascript/" .. filename:gsub("%.data$", ""):gsub("%.lua$", ""):gsub("%.", "/") .. ".lua"
    local ok = LuaInterface and LuaInterface:loadpackage(path)
    if ok then
      filecache[filename] = {
        ok,
        gPackages[pkgname]
      }
      return filecache[filename][2]
    else
      print("loadwwwcache loadpackage error", path)
      return nil
    end
    return nil
  end
  
  local function SaveWWWFile(filename, str)
    if str and string.len(str) > 0 then
      if g_recharge_md5_related and g_recharge_md5_related.md5sum then
        local prefix = StdioRoot .. "data/www/" .. www_dir .. LuaInterface:getCltVersion() .. "/"
        print("SaveWWWFile ", prefix .. filename)
        local md5 = g_recharge_md5_related.md5sum(str, #str)
        local f = io.open(prefix .. filename .. ".data2", "w+")
        if f then
          f:write(md5 .. str)
          f:close()
        else
          print("SaveWWWFile error1 ========== ", prefix .. filename)
        end
      else
        local prefix = StdioRoot .. "data/www/" .. www_dir
        print("origin SaveWWWFile ", prefix .. filename)
        local f = io.open(prefix .. filename .. ".data", "w+")
        if f then
          f:write(str)
          f:close()
        else
          print("SaveWWWFile error2 ========== ", prefix .. filename)
        end
      end
    end
  end
  
  _G.LoadWWWFile = LoadWWWFile
  _G.SaveWWWFile = SaveWWWFile
  _G.loadwwwcache = loadwwwcache
  loadwwwcache("json")
  loadwwwcache("errorcode")
  loadwwwcache("errorcodetostring")
  local config = loadwwwcache("config")
  local threadpool = loadwwwcache("threadpool")
  local container = loadwwwcache("container")
  
  function _G:check_use_new_server()
    return config.flag
  end
  
  LuaInterface:log("xxxxxxxx config.flag = " .. tostring(config and config.flag or false) .. " xxxxxxxxx")
  
  local function http(url, timeout, tick)
    print("ns_http = ", type(ns_http))
    while not ns_http do
      threadpool:wait(0)
    end
    timeout = timeout or config and config.timeout or 30
    local seq = gen_gid()
    ns_http.func.rpc_string(url, function(ret)
      threadpool:notify(seq, ErrorCode.OK, ret)
    end, nil, 2)
    local code, http_result = threadpool:wait(seq, timeout, tick)
    if code == ErrorCode.OK then
      local ok, json = pcall(JSON.decode, JSON, http_result)
      if ok then
        return code, json
      end
      return ErrorCode.FAILED
    end
    return code
  end
  
  local function httpstring(url, timeout, tick)
    while not ns_http do
      threadpool:wait(0)
    end
    timeout = timeout or config and config.timeout or 30
    local seq = gen_gid()
    ns_http.func.rpc_string(url, function(_ret, _http_Code)
      threadpool:notify(seq, ErrorCode.OK, _ret, _http_Code)
    end, nil, 2)
    return threadpool:wait(seq, timeout, tick)
  end
  
  function _G.http_get_with_rpc_2(url, timeout, tick, user_data)
    while not ns_http do
      threadpool:wait(0)
    end
    timeout = timeout or config and config.timeout or 30
    local seq = gen_gid()
    ns_http.func.rpc_string(url, function(ret, user_data, http_code, task_data)
      threadpool:notify(seq, ErrorCode.OK, ret, user_data, http_code, task_data)
    end, user_data, 2)
    local code, http_result, user_data, http_code, task_data = threadpool:wait(seq, timeout, tick)
    local time = os.time()
    print("httphttp os.time bbb = ", os.time(), http_code)
    http_code = http_code or 0
    task_data = task_data or {}
    local http_url = task_data.url
    task_data.http_code = http_code
    task_data.http_url = task_data.url
    print("rpc_2 code=", code, ",http_result=", http_result, ",http_code=", http_code, ",http_url=", http_url)
    if code then
      if code == ErrorCode.OK then
        local ok, json = pcall(JSON.decode, JSON, http_result)
        if ok and json then
          return code, json, task_data
        end
        if ifNetworkStateOK() then
          return 11, "", task_data
        else
          return 3, "", task_data
        end
      else
        return code, "", task_data
      end
    else
      return 10, "", task_data
    end
  end
  
  function _G.http_get_with_rpc(...)
    local ret = {
      http(...)
    }
    if ret[1] ~= ErrorCode.OK then
      return ret[1]
    elseif type(ret[2]) == "table" then
      return unpack(ret[2])
    else
      return ErrorCode.OK
    end
  end
  
  _G.http_get_string_with_rpc = httpstring
  local init_finish = false
  local total_download_num = 0
  local current_download_num = 0
  local download_success_num = 0
  
  function _G.g_check_init_finish()
    return init_finish, current_download_num, total_download_num
  end
  
  function _G.__init__(sec, msec)
    if www_dir == "" then
      if not LuaInterface:io_dir_exsit("./data/www/" .. LuaInterface:getCltVersion()) then
        print("www dir do not exisit")
        LuaInterface:os_mkdir("./data/www/" .. LuaInterface:getCltVersion() .. "/")
      else
        print("www dir already exisit")
      end
    elseif not LuaInterface:io_dir_exsit("./data/www/" .. www_dir:gsub("/$", "") .. "/" .. LuaInterface:getCltVersion()) then
      print("www dir do not exisit")
      LuaInterface:os_mkdir("./data/www/" .. www_dir:gsub("/$", "") .. "/" .. LuaInterface:getCltVersion() .. "/")
    else
      print("www dir already exisit")
    end
    local starttime = msec + sec * 1000
    local env = GetIWorldConfig():getGameData("game_env") or 0
    gIsSingleGame = GetClientInfo():isSingleGame()
    if gIsSingleGame and config then
      config.hotfix = false
      config.standalone = true
    end
    local apiid = LuaInterface and LuaInterface.getApiId and LuaInterface:getApiId() or 0
    if LuaInterface and LuaInterface:isdebug() == true then
      GetClientInfo():setBlockedLogLevel(0)
    end
    
    function _G.print(...)
      if not _G.IsServerBuild then
        return
      end
      if init_finish and apiid ~= 999 then
        if not config or not config.debug then
          return
        end
        if LuaInterface.isdebug and LuaInterface:isdebug() == false then
          return
        else
        end
      end
      local a = {
        ...
      }
      do
        local info = debug.getinfo(2)
        if info then
          table.insert(a, 1, string.format("[%s:%d]", info.short_src or "", info.currentline or 0))
        end
      end
      local m = string.format("[%s.%d][tick:%d][fps:%d]", os.date("%H:%M:%S", threadpool and threadpool:now() or sec), (threadpool and threadpool:msec() or starttime) % 1000, threadpool and threadpool.env and threadpool.env.c or 0, threadpool and threadpool.env and threadpool.env.fps or 0)
      for i, v in ipairs(a) do
        if type(v) == "table" then
          local ss
          if v.toString then
            ss = v:toString()
          elseif table.tostring then
            ss = table.tostring(v)
          else
            ss = tostring(v)
          end
          if 8000 < #ss then
            ss = string.sub(ss, 1, 8000)
          end
          m = m .. ss .. " "
        else
          local ss = tostring(v)
          if 8000 < #ss then
            ss = string.sub(ss, 1, 8000)
          end
          m = m .. ss .. " "
        end
      end
      if 8192 <= #m then
        m = string.sub(m, 1, 8191)
      end
      if #a <= 0 then
        m = "nil"
      end
      LuaInterface:log(m)
    end
    
    print("getStdioRoot = ", StdioRoot)
    if config and config.flag ~= true then
      print("set init_finish true")
      init_finish = true
      return
    end
    local url = LuaInterface:geturl()
    local ok, reason = pcall(function()
      local threadnum = config and config.threadnum or 100
      if threadpool then
        threadpool:init(sec * 1000 + msec, 100)
        threadpool:work(function()
          container = loadwwwcache("container", "force")
          loadwwwcache("json", "force")
          loadwwwcache("errorcode", "force")
          if not _G.IsServerBuild then
            local code, url = http_get_string_with_rpc(LuaInterface:geturl() .. "conn")
            if code == ErrorCode.OK and url then
              local conn_str = "return \"" .. url .. "\"\n"
              SaveWWWFile("conn", xxtea.encrypt_zip(conn_str, #conn_str, "b64"))
            end
          end
          print("before init ==== ", netstate)
          local ok, reason = pcall(container.init, container, config)
          print("after init ==== ", netstate)
          init_finish = true
          print("set init_finish true")
          if not ok then
            print(ok, "XXXXXXXXX container init failed XXXXXXX ", reason)
            assert(false)
          else
            print("========== container init ok ===========")
          end
        end)
      end
    end)
    if not ok then
      print("__init__", ok, reason)
    else
      print("__init__ ok")
    end
  end
  
  local __notify_list__ = {}
  
  function _G.__tick__(sec, msec)
    if not config or not config.flag then
      return
    end
    if __notify_list__[1] then
      for i = 1, 100 do
        local e = table.remove(__notify_list__, 1)
        if not e then
          break
        end
        print("notify:", unpack(e))
        table.insert(e, 2, ErrorCode.OK)
        threadpool:notify(unpack(e))
      end
    end
    if container then
      local ok, reason = pcall(container.tick, container, sec * 1000 + msec)
      if not ok then
        local errorlist = threadpool.env and threadpool.env.errorlist or nil
        print("EXCEPTION", reason, debug.traceback(), errorlist and errorlist[#errorlist] or nil)
      end
    else
      threadpool:update(sec * 1000 + msec)
    end
  end
  
  function _G.__work__(s, f, ...)
    if s:match("OnClick") then
      if type(cb_press_btn) == "function" then
        pcall(cb_press_btn, s)
      end
      if not init_finish then
        if type(ShowGameTips) == "function" then
          ShowGameTips(GetS(354) or "updating... please wait", 3)
        end
        return
      end
      print("\231\130\185\229\135\187", s)
    else
    end
    if config and config.flag and container and container.blocktable and arg1 and container.blocktable[arg1] then
      return
    end
    if config and config.flag and threadpool and threadpool:free_count() > 0 and container then
      local this = this
      local hook = container.hook and container.hook[s]
      if type(hook) == "function" then
        threadpool:work(hook, this, arg1, arg2, arg3, arg4)
      elseif type(hook) == "table" then
        local obj = hook.obj
        local func = obj[hook.method]
        if type(func) == "function" then
          rawset(obj, "cpp", this)
          threadpool:work(func, obj, arg1, arg2, arg3, arg4)
        else
          assert(false)
        end
      else
        threadpool:work(f, ...)
      end
    else
      local ok, reason = pcall(f, ...)
      if not ok then
        print("run ", s, "failed, reason:", reason)
      end
    end
  end
  
  function _G.__notify__(...)
    if 1000 <= #__notify_list__ then
      table.remove(__notify_list__, 1)
    end
    table.insert(__notify_list__, {
      ...
    })
  end
  
  function _G.__event__(eid, ...)
    local f = eid and event_listeners[eid]
    if type(f) == "function" then
      pcall(f, eid, ...)
    end
    if type(container) == "table" and type(container.trigger) == "function" then
      pcall(container.trigger, container, eid, ...)
    end
  end
  
  function _G.__fb_trace__(name, buf)
  end
end)

function _G.FormatPrint(...)
  return ""
end

if not ok and LuaInterface and LuaInterface.log then
  LuaInterface:log(" init failed : " .. msg)
end
