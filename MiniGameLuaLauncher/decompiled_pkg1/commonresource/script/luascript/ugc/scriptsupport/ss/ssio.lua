if not loadwwwcache then
  assert(false)
  return
end
if not ScriptSupportCtrl then
  assert(false)
  return
end
_G.SSClassIO = {}
SSClassIO.__index = SSClassIO
SSClassIO.config = nil
SSClassIO.datapack = nil
SSClassIO.datapack = delegate(function()
  local msgpack = loadwwwcache("MessagePack")
  if msgpack and ScriptSupportCtrl then
    msgpack.set_number("float")
    msgpack.set_array("without_hole")
    if msgpack.setPackerDecimal then
      msgpack.setPackerDecimal(msgpack)
    end
    return {
      fpack = function(data)
        local packet = data and msgpack.pack(data)
        return packet and ScriptSupportCtrl:encrypt(packet)
      end,
      funpack = function(packet)
        local data = ScriptSupportCtrl:decrypt(packet)
        return data and data ~= "" and msgpack.unpack(data)
      end
    }
  end
  return {
    fpack = function(data)
      print("SS ERROR! IO fpack failed!")
      return nil
    end,
    funpack = function(packet)
      print("SS ERROR! IO funpack failed!")
      return nil
    end
  }
end)

function SSClassIO:Instance(filename)
  local ins = {}
  setmetatable(ins, self)
  ins.config = {
    filename = filename or nil,
    lock = true
  }
  return ins
end

function SSClassIO:_getCurDir(owid, modpacketid)
  owid = owid or ScriptSupportCtrl:getCurOwid()
  if not owid then
    return nil
  end
  if modpacketid then
    local path = ScriptSupportSetting:getMapDirPath(owid, modpacketid)
    if not path then
      print("SS ERROR! IO, get modpacket path failed! uuid=" .. tostring(modpacketid))
      return ""
    end
    return path .. "ss/vardata/"
  end
  if AccountManager and AccountManager.getSpecialType and 1 == AccountManager:getSpecialType() then
    return "data/homegarden/homegarden_map/w" .. tostring(owid) .. "/ss/vardata/"
  end
  return "data/w" .. tostring(owid) .. "/ss/vardata/"
end

function SSClassIO:_file_backup(dir, filename)
  local filepath = dir .. filename
  if ScriptSupportCtrl:checkFileExist(filepath) then
    local tempdir = dir .. "tmp/"
    local newfilepath = tempdir .. filename
    ScriptSupportCtrl:createDirectory(tempdir)
    if ScriptSupportCtrl:checkFileExist(newfilepath) then
      ScriptSupportCtrl:delFile(newfilepath)
    end
    ScriptSupportCtrl:renameFile(filepath, newfilepath)
  end
end

function SSClassIO:_check_backup(dir, filename)
  local newfilepath = dir .. "tmp/" .. filename
  return ScriptSupportCtrl:checkFileExist(newfilepath)
end

function SSClassIO:WriteFile(filepath, datas)
  local content
  if self.datapack.fpack then
    content = self.datapack.fpack(datas)
  end
  if not content then
    print("SS ERROR! datas can not pack! datas", datas)
    return false
  end
  local file = io.open(LuaInterface:getStdioRoot() .. filepath, "w")
  if not file then
    print("SS ERROR! file can not write! filepath=" .. tostring(filepath))
    return false
  end
  file:write(content)
  file:close()
  return true
end

function SSClassIO:ReadFile(filepath)
  local file = io.open(LuaInterface:getStdioRoot() .. filepath, "r")
  if not file then
    return nil
  end
  local content = file:read("*a")
  file:close()
  if not content then
    return nil
  end
  if self.datapack.funpack then
    return self.datapack.funpack(content) or {}
  end
  return nil
end

function SSClassIO:Save(owid, datas, modpacketid)
  if self.config.lock == false then
    print("SS ERROR! IO save failed!")
    return false
  end
  owid = owid or ScriptSupportCtrl:getCurOwid()
  self.config.lock = false
  local content
  local ret = false
  local savedata = {
    owid = owid,
    modpacketid = modpacketid,
    data = datas
  }
  if self.datapack.fpack then
    content = self.datapack.fpack(savedata)
  end
  local dir = self:_getCurDir(owid, modpacketid)
  if not dir then
    print("SS ERROR! IO save dir failed!")
    return false
  end
  ScriptSupportCtrl:createDirectory(dir)
  local filename = self.config.filename
  if content and filename then
    self:_file_backup(dir, filename)
    local filepath = dir .. filename
    local file = io.open(LuaInterface:getStdioRoot() .. filepath, "w")
    if file then
      file:write(content)
      file:close()
      ret = true
    end
  else
    print("SS ERROR! IO content is nil!", content, filename)
  end
  self.config.lock = true
  return ret
end

function SSClassIO:Load(owid, modpacketid)
  if self.config.lock == false then
    print("SS ERROR! IO load failed")
    return
  end
  self.config.lock = false
  local content, savedata, datas
  local dir = self:_getCurDir(owid, modpacketid)
  if not dir then
    print("SS ERROR! IO load dir failed")
    return
  end
  local filename = self.config.filename
  if filename then
    local filepath = filename and dir .. filename
    local file = io.open(LuaInterface:getStdioRoot() .. filepath, "r")
    if file then
      content = file:read("*a")
      file:close()
    elseif self:_check_backup(dir, filename) then
    end
  else
    print("SS ERROR! IO load filename failed")
  end
  if content and self.datapack.funpack then
    savedata = self.datapack.funpack(content) or {}
    if savedata.modpacketid then
      if savedata.modpacketid == modpacketid then
        datas = savedata.data
      end
    elseif savedata.owid then
      datas = savedata.data
    else
      datas = savedata
    end
  end
  if not datas then
    print("SSClassIO, IO load datas failed")
  end
  self.config.lock = true
  return datas
end

function SSClassIO:PackContent(datas, uin)
  if not datas then
    return nil
  end
  local content
  local savedata = {uin = uin, data = datas}
  if self.datapack.fpack then
    content = self.datapack.fpack(savedata)
  end
  if not content then
    print("SSClassIO, IO pick datas failed")
    print(debug.traceback())
  end
  return content
end

function SSClassIO:UnPackContent(content, uin)
  local datas
  if content and self.datapack.funpack then
    savedata = self.datapack.funpack(content) or {}
    if savedata.uin then
      datas = savedata.data
    end
  end
  if not datas then
    print("SSClassIO, IO unpick content failed")
    print(debug.traceback())
  end
  return datas
end
