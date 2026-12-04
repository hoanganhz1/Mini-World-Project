if not class then
  return
end
return class.define("FlatBuffers", {
  OnInit = function(self)
  end,
  schema = function(self, str, filepath)
    if type(str) ~= "string" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    if str == "local" then
      local fb_list = {
        "FlatSaveCommon.fbs",
        "Account.fbs",
        "WorldCreate.fbs",
        "WorldSave.fbs",
        "AccountData.fbs",
        "PlayHistory.fbs",
        "WorldDesc.fbs",
        "WorldUpload.fbs ",
        "ChunkSave.fbs",
        "WorldAchievement.fbs",
        "WorldRole.fbs"
      }
      flatbuffers.schema = {}
      flatbuffers.parsers = {}
      for i, path in ipairs(fb_list) do
        local f = io.open("../build/" .. path, "r")
        local s = f:read("*a")
        f:close()
        flatbuffers.schema[path] = s
        local root_type = s:match("root_type%s+([^;]+)")
        if root_type then
          root_type = root_type:gsub("%s", "")
          print("root_type = ", root_type)
          local parser = flatbuffers.parser(path)
          print("parser = ", parser)
          flatbuffers.parsers["Create" .. root_type] = parser
          flatbuffers.parsers["Get" .. root_type] = parser
        end
      end
      print(flatbuffers.parsers)
    else
      flatbuffers.schema = flatbuffers.schema or {}
      flatbuffers.parsers = flatbuffers.parsers or {}
      if filepath then
        flatbuffers.schema[filepath] = str
      end
      local root_type = str:match("root_type%s+([^;]+)")
      if root_type then
        root_type = root_type:gsub("%s", "")
        do
          local origin = flatbuffers.parsers["Create" .. root_type]
          if origin then
            flatbuffers.delete(origin)
            flatbuffers.parsers["Create" .. root_type] = nil
            flatbuffers.parsers["Get" .. root_type] = nil
          end
        end
        print("root_type = ", root_type)
        local parser = flatbuffers.parser(path)
        print("parser = ", parser)
        flatbuffers.parsers["Create" .. root_type] = parser
        flatbuffers.parsers["Get" .. root_type] = parser
      end
    end
    return ErrorCode.OK
  end,
  chunk2json = function(self, owid, x, z, mapid)
    owid = owid and tonumber(owid)
    x = x and tonumber(x)
    z = z and tonumber(z)
    mapid = mapid or 0
    if type(owid) ~= "number" or type(x) ~= "number" or type(z) ~= "number" or type(mapid) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    if not flatbuffers.parsers or not flatbuffers.parsers.GetChunkSave then
      local code = self:schema("local")
      if code ~= ErrorCode.OK then
        return code
      end
    end
    local json = flatbuffers.chunk(owid, x, z, mapid)
    if json then
      return ErrorCode.OK, json
    end
    return ErrorCode.FAILED
  end,
  chunk2file = function(self, owid, x, z, mapid, filepath)
    owid = owid and tonumber(owid)
    x = x and tonumber(x)
    z = z and tonumber(z)
    mapid = mapid or 0
    if type(owid) ~= "number" or type(x) ~= "number" or type(z) ~= "number" or type(mapid) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    filepath = filepath or string.format("chunk_%d_%d_%d_%d.json", owid, x, z, mapid)
    if not flatbuffers.parsers or not flatbuffers.parsers.GetChunkSave then
      local code = self:schema("local")
      if code ~= ErrorCode.OK then
        return code
      end
    end
    local json = flatbuffers.chunk(owid, x, z, mapid)
    if json then
      local f = io.open(filepath, "w+")
      if f then
        return ErrorCode.OK
      else
        return ErrorCode.FAILED, string.format(" can not open %s", tostring(filepath))
      end
    end
    return ErrorCode.FAILED, string.format("chunk to json failed, owid:%d, x:%d, z:%d ", owid, x, z)
  end,
  summary2json = function(self, owid, x, z, mapid)
    owid = owid and tonumber(owid)
    x = x and tonumber(x)
    z = z and tonumber(z)
    mapid = mapid or 0
    if type(owid) ~= "number" or type(x) ~= "number" or type(z) ~= "number" or type(mapid) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    if not flatbuffers.parsers or not flatbuffers.parsers.GetChunkSave then
      local code = self:schema("local")
      if code ~= ErrorCode.OK then
        return code
      end
    end
    local json = flatbuffers.summary(owid, x, z, mapid)
    if json then
      return ErrorCode.OK, json
    end
    return ErrorCode.FAILED
  end,
  world2json = function(self)
  end
}, class.ServiceBase)
