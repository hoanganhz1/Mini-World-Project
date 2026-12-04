_G.ScriptSupportConfig = {
  definfo = {debugToggle = false},
  constructor = function(self)
    self.info = {}
    setmetatable(self.info, {
      __index = self.definfo
    })
    self.Func_sync = {}
  end,
  load = function(self, owid)
    self.info = {}
    setmetatable(self.info, {
      __index = self.definfo
    })
    local filepath = self:getFilepath(owid)
    if not filepath then
      return false
    end
    local content = self:readFile(filepath)
    if not content then
      return false
    end
    content = ScriptSupportCtrl:decrypt(content)
    local t = self:contentToInfo(content)
    if not t then
      return false
    end
    self.info = t
    setmetatable(self.info, {
      __index = self.definfo
    })
    self:sync()
    return true
  end,
  save = function(self)
    local filepath = self:getFilepath()
    if not filepath then
      return false
    end
    local content = self:infoToContent(self.info)
    if not content then
      return false
    end
    content = ScriptSupportCtrl:encrypt(content)
    return self:writeFile(filepath, content)
  end,
  sync = function(self, key)
    if key then
      local val = self[key]
      local list = self.Func_sync[key]
      if val and list then
        for _, f in ipairs(list) do
          f(val)
        end
      end
    else
      for key, list in pairs(self.Func_sync) do
        local val = self[key]
        if val then
          for _, f in ipairs(list) do
            f(val)
          end
        end
      end
    end
  end,
  writeFile = function(self, filepath, content)
    if not string.find(filepath, ":") then
      filepath = LuaInterface:getStdioRoot() .. filepath
    end
    local filedata = io.open(filepath, "w")
    if filedata then
      filedata:write(content)
      filedata:close()
      return true
    end
    return false
  end,
  readFile = function(self, filepath)
    if not string.find(filepath, ":") then
      filepath = LuaInterface:getStdioRoot() .. filepath
    end
    local filedata = io.open(filepath, "r")
    if filedata then
      local content = filedata:read("*a")
      filedata:close()
      return content
    end
  end,
  getFilepath = function(self, owid)
    owid = owid or ScriptSupportCtrl:getCurOwid()
    if not owid then
      return
    end
    local filepath = "data/w" .. tostring(owid) .. "/ss/config.lua"
    return filepath
  end,
  infoToContent = function(self, info)
    local code = "return " .. self:tableToContent(info)
    return code
  end,
  contentToInfo = function(self, content)
    return ScriptSupportSetting:SafeReadConfig(content)
  end,
  tableToContent = function(self, info, tab)
    local tabspace = ""
    local tabspacenext = ""
    if tab and 0 < tab then
      tabspace = string.rep("    ", tab)
      tabspacenext = string.rep("    ", tab + 1)
    else
      tabspace = ""
      tabspacenext = "    "
      tab = 0
    end
    local code = "{\n"
    for key, val in pairs(info) do
      local valtype = type(val)
      if valtype == "table" then
        code = code .. tabspacenext .. tostring(key) .. " = " .. self:tableToContent(val, tab + 1)
      else
        code = code .. tabspacenext .. tostring(key) .. " = " .. tostring(val) .. ",\n"
      end
    end
    code = code .. tabspace .. "}\n"
    return code
  end
}
ScriptSupportConfig:constructor()
setmetatable(ScriptSupportConfig, {
  __index = function(self, key)
    if self.definfo[key] ~= nil then
      return self.info[key]
    end
  end,
  __newindex = function(self, key, val)
    print("<ScriptSupportConfig> __newidex key=[" .. tostring(key) .. "], val=[" .. tostring(val) .. "]")
    if self.definfo[key] ~= nil and type(self.definfo[key]) == type(val) then
      if self.info[key] == val then
        return
      end
      self.info[key] = val
      self:save()
      self:sync(key)
      return
    end
    if type(key) == "string" and type(val) == "function" then
      local begi, endi = string.find(key, "AddSync_")
      if begi and endi and endi < #key then
        key = string.sub(key, endi + 1)
      end
      if self.definfo[key] ~= nil then
        self.Func_sync[key] = self.Func_sync[key] or {}
        table.insert(self.Func_sync[key], val)
      end
    end
  end
})
