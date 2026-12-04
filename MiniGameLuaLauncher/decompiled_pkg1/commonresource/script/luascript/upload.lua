local function upload(filepath)
  print("\228\184\138\228\188\160\230\150\135\228\187\182 ", filepath, "Uin ")
  
  if threadpool and LuaInterface then
    local Uin = delegate(function()
      local ok, result = pcall(function()
        local msgpack = loadwwwcache("MessagePack")
        if not g_recharge_md5_related then
          return 0
        end
        if not xxtea then
          return
        end
        if not msgpack then
          return
        end
        msgpack.set_number("float")
        msgpack.set_array("without_hole")
        local StdioRoot = LuaInterface:getStdioRoot()
        local prefix = StdioRoot .. "data/account/" .. LuaInterface:geturl():gsub("/$", ""):gsub("/", "_"):gsub(":", "_") .. "/"
        local filename = "current"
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
            return data
          end
        end
        local path = filename:match("%.data$") and filename or filename .. ".data"
        local f = io.open(prefix .. path, "r")
        if f then
          local s = f:read("*a")
          f:close()
          local pkgdata = xxtea.decrypt(s, string.len(s), "b64")
          local data = msgpack.unpack(pkgdata)
          return data
        end
      end)
      print("\228\184\138\228\188\160\230\150\135\228\187\182 ", ok, result)
      return ok and type(result) == "table" and result.Uin or 0
    end)
    print("\228\184\138\228\188\160\230\150\135\228\187\182 has threadpool", filepath, Uin)
    threadpool:work(function()
      if ClientMgr and ClientMgr.zipAndUploadSpecFile and type(filepath) == "string" then
        for i = 1, 300 do
          if mapservice and mapservice.getserver_buginfo then
            break
          end
          threadpool:wait(1)
        end
        if not mapservice or not mapservice.getserver_buginfo then
          return print("\228\184\138\228\188\160\229\156\176\229\157\128\231\188\186\229\164\177")
        end
        print("\228\184\138\228\188\160\230\150\135\228\187\182 \229\188\128\229\167\139\228\184\138\228\188\160 ", filepath)
        for i = 1, 3 do
          print("\228\184\138\228\188\160\230\150\135\228\187\182 wait to start ", i)
          threadpool:wait(1)
        end
        for i = 1, 300 do
          print("\228\184\138\228\188\160\230\150\135\228\187\182 ", g_check_init_finish and g_check_init_finish())
          if g_check_init_finish and g_check_init_finish() then
            break
          end
          threadpool:wait(1)
        end
        print("\228\184\138\228\188\160\230\150\135\228\187\182 call zipAndUploadSpecFile ", filepath, " Uin", Uin, " url ", mapservice.getserver_buginfo())
        GetClientInfo():zipAndUploadSpecFile(Uin, mapservice.getserver_buginfo(), filepath)
        print("\228\184\138\228\188\160\230\150\135\228\187\182 ", filepath)
        return ErrorCode.OK, "ok"
      else
        print("\228\184\138\228\188\160\230\150\135\228\187\182 ClientMgr not ok or filepath not ok", tostring(""), tostring(filepath))
        return ErrorCode.OK
      end
    end)
  else
    print("\228\184\138\228\188\160\230\150\135\228\187\182 do not has threadpool")
  end
end

local file = "mods"
upload(file)
return "upload ok " .. file
