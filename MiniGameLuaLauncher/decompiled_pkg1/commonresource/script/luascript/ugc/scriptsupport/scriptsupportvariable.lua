if not class then
  return
end
class.define("ScriptSupportVariable", {
  constructor = function(self)
    self.cache = {}
    self.msgpack = loadwwwcache("MessagePack")
    if self.msgpack then
      self.msgpack.set_number("float")
      self.msgpack.set_array("without_hole")
    end
    self.StdioRoot = LuaInterface:getStdioRoot()
  end,
  os_mkdir = function(cpath)
    local path_tb = {}
    local new_path
    for strx in string.gmatch(cpath, "([^'/']+)") do
      if strx ~= nil then
        table.insert(path_tb, strx)
      end
    end
    for idx, val in ipairs(path_tb) do
      if idx == 1 then
        new_path = val
      else
        new_path = new_path .. "/" .. val
      end
      if not LuaInterface:io_dir_exsit(prefix) then
        LuaInterface:os_mkdir(prefix)
      end
    end
  end,
  data_to_file = function(self, owid, data, fname, dir)
    if not owid or not data then
      return false
    end
    fname = fname or "temp.data"
    local prefix = string.format("data/w%s/", tostring(owid))
    if dir ~= nil then
      local newdir = string.gsub(dir, "^/*(.-)/*$", "%1")
      prefix = prefix .. newdir .. "/"
    end
    if not gFunc_isStdioDirExist(prefix) then
      gFunc_makeStdioDir(prefix)
    end
    local pkgdata = self.msgpack.pack(data)
    local b64str = ScriptSupportCtrl:encrypt(pkgdata)
    if b64str then
      local file = io.open(self.StdioRoot .. prefix .. fname, "w+")
      if file then
        file:write(b64str)
        file:close()
        return true
      end
    else
      return false
    end
  end,
  file_to_data = function(self, owid, fname, dir)
    if not owid or not fname then
      return nil
    end
    local prefix = string.format("data/w%s/", tostring(owid))
    if dir ~= nil then
      local newdir = string.gsub(dir, "^/*(.-)/*$", "%1")
      prefix = prefix .. newdir .. "/"
    end
    local file = io.open(self.StdioRoot .. prefix .. fname, "r")
    if file then
      local b64str = file:read("*a")
      file:close()
      local pkgdata = ScriptSupportCtrl:decrypt(b64str)
      local data = self.msgpack.unpack(pkgdata)
      return data
    end
    return nil
  end,
  saveVariableData = function(self, owid, data)
    local fname = "varlib_arch.data"
    local vardir = "/ss/trigger_vars/"
    return self:data_to_file(owid, data, fname, vardir)
  end,
  loadVariableData = function(self, owid)
    local fname = "varlib_arch.data"
    local vardir = "/ss/trigger_vars/"
    return self:file_to_data(owid, fname, vardir)
  end,
  loadVariableStrx = function(self, owid)
    if not owid then
      return
    end
    local fname = "varlib_arch.data"
    local vardir = "/ss/trigger_vars/"
    local newdir = string.gsub(dir, "^/*(.-)/*$", "%1")
    local prefix = string.format("data/w%s/%s/", tostring(owid), newdir)
    local file = io.open(self.StdioRoot .. prefix .. fname, "r")
    if file then
      local b64str = file:read("*a")
      file:close()
      local pkgdata = ScriptSupportCtrl:decrypt(b64str)
      return pkgdata
    end
  end
}, class.ServiceBase)
_G.ScriptSupportVariable = class.ScriptSupportVariable.new()
