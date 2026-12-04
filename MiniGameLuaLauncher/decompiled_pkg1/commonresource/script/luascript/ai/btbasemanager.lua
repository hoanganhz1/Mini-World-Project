if not BTClass then
  assert(false)
  return
end
local BTBaseManagerClass = BTClass:Class("BTBaseManager")

function BTBaseManagerClass:constructor(classname, cfgPath)
  self.classname = classname
  self.cfgPath = cfgPath
  self.cfgs = {}
  self.pool = {}
end

function BTBaseManagerClass:destructor()
  if self.pool then
    for _, ins in pairs(self.pool) do
      ins:delete()
    end
    self.pool = nil
  end
  self.cfgs = nil
end

function BTBaseManagerClass:CreateInstance(id, filename, ...)
  local cfg = self:LoadConfig(filename)
  return self:CreateInstanceByCfg(id, nil, filename, cfg, ...)
end

function BTBaseManagerClass:AIEditCreateInstance(id, defs, filename, ...)
  if LuaInterface and LuaInterface:isdebug() then
    MiniLog("AIEditCreateInstance id ", id)
    MiniLog("AIEditCreateInstance filename ", filename)
  end
  if type(defs) == "table" then
    local cfg = self:LoadAIEditConfig(filename)
    return self:CreateInstanceByCfg(id, defs.id, filename, cfg, ...)
  end
  return nil
end

function BTBaseManagerClass:CreateInstanceByCfg(id, defid, filename, cfg, ...)
  if not cfg then
    return nil
  end
  if self.pool[id] then
    print("BT ERROR : load " .. tostring(self.classname) .. " id is existed! id=" .. tostring(id) .. ", filename=" .. filename)
    return nil
  end
  if not self.classname or not BTClass[self.classname] then
    print("BT ERROR : load instance, class name is error! classname=" .. tostring(self.classname))
    return nil
  end
  local ins = BTClass[self.classname]:new(id, defid, cfg, filename, ...)
  if not ins then
    return nil
  end
  self.pool[id] = ins
  return ins
end

function BTBaseManagerClass:DestroyInstance(id)
  local ins = self.pool[id]
  if ins then
    ins:delete()
    self.pool[id] = nil
  end
end

function BTBaseManagerClass:LoadConfig(filename)
  if type(filename) ~= "string" then
    return nil
  end
  if self.cfgs[filename] then
    return self.cfgs[filename]
  end
  local filepath = self.cfgPath .. "." .. filename
  local path = "luascript/" .. filepath:gsub("%.data$", ""):gsub("%.lua$", ""):gsub("%.", "/") .. ".lua"
  local cfg
  if gFunc_isStdioFileExistFull(path) then
    cfg = BTCommand:LoadConfig(self.cfgPath, filename)
  else
    cfg = BTCommand:LoadConfig(self.extraPath, filename)
  end
  if not cfg then
    return nil
  end
  local hotfixconfig = BehaviorTree_GetHotfixByFileName(filename)
  if hotfixconfig then
    for key, value in pairs(hotfixconfig) do
      cfg[key] = value
    end
  end
  self.cfgs[filename] = cfg
  return cfg
end

function BTBaseManagerClass:LoadAIEditConfig(filename)
  if type(filename) ~= "string" then
    return nil
  end
  if BTCommand:IsAbleUseConfig() and self.cfgs[filename] then
    return self.cfgs[filename]
  end
  local cfg = BTCommand:LoadAIEditConfig(filename)
  if not cfg then
    return nil
  end
  self.cfgs[filename] = cfg
  return cfg
end

function BTBaseManagerClass:GetInstance(id)
  return self.pool[id]
end

function BTBaseManagerClass:AddExtraPath(extraPath)
  self.extraPath = extraPath
end
