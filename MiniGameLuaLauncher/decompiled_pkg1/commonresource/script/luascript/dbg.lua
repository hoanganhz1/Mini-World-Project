if not LuaInterface then
  return
end
local ok, msg = pcall(function()
  local StdioRoot = LuaInterface:getStdioRoot()
  local www_dir = LuaInterface and LuaInterface.geturl and LuaInterface:geturl():gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/" or ""
  
  local function split(str, mark)
    local a = {}
    for k in str:gmatch("[^" .. mark .. "]+") do
      table.insert(a, k)
    end
    return a
  end
  
  local function loadwwwlines(filename)
    local prefix = StdioRoot .. "data/www/" .. www_dir .. LuaInterface:getCltVersion() .. "/"
    filename = filename:gsub("/", ".")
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
            return split(str, "\n")
          end
        end
      end
    end
    return nil
  end
  
  function _G.g_debugger_get_lua_source(src)
    if not LuaInterface.io_line then
      return
    end
    local lines = loadwwwlines(src)
    if lines then
      return lines
    else
      lines = {}
    end
    if not src:match("res/") then
      src = "res/" .. src
    end
    local f = LuaInterface:io_open(src, "r")
    if f then
      while true do
        local line = LuaInterface:io_line(f)
        if line == "" then
          break
        end
        line = line:gsub([[

$]], "")
        table.insert(lines, line)
      end
      LuaInterface:io_close(f)
    end
    return lines
  end
  
  local ok, msg = pcall(function()
    if threadpool then
      threadpool:work(function()
        for i = 1, 300 do
          print("dbg ", g_check_init_finish and g_check_init_finish())
          if g_check_init_finish and g_check_init_finish() then
            break
          end
          threadpool:wait(1)
        end
        local StdioRoot = LuaInterface:getStdioRoot()
        local logfile = io.open(StdioRoot .. "data/lua.log", "w+")
        repeat
          break -- pseudo-goto
        until true
        _G.g_loglist = {} or nil
        local clientcfg = {}
        _G.print = logfile and function(...)
          local a = {
            ...
          }
          local m = ""
          for i, v in ipairs(a) do
            if type(v) == "table" then
              local ss = table.tostring and table.tostring(v) or tostring(v)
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
          if logfile then
            logfile:write(m .. "\n")
            logfile:flush()
          end
          LuaInterface:log(m)
        end or _G.g_loglist and function(...)
          table.insert(g_loglist, table.tostring({
            ...
          }))
          if #g_loglist > 100 then
            table.remove(g_loglist, 1)
          end
        end or _G.print
        print("test")
        _G.Log = _G.print
        local servicemap = container and container.servicemap
        local client = servicemap and servicemap.client
        if client then
          client.gm = client.gm or class.GM.new(client)
          print(" gm ok")
        end
      end)
    end
  end)
  print(ok, msg)
end)
print("XXXXXXXXX dbg XXXXXXXXXXXX ", ok, msg)
return "ok"
