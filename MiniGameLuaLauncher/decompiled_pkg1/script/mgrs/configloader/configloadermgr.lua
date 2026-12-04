local loader = Class("ConfigLoaderMgr")
local configNameTable = {}
local configPathTable = {}
local configTable = {}

function loader:Init()
  for i, v in pairs(DynamicConfigName) do
    table.insert(configNameTable, v)
  end
  for i, v in ipairs(configNameTable) do
    self:LoadConfig(v)
  end
end

function loader:LoadConfig(configName)
  local tempName = configName
  SandboxLua.eventDispatcher:CreateEvent(nil, "EVENT_DYNAMIC_CONFIG_UPDATE_" .. configName)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "EVENT_DYNAMIC_CONFIG_UPDATE_" .. configName, function(context)
    self:OnGetFilePath(context, tempName)
  end)
  self:ParseFile(configName)
end

function loader:GetConfigPath(configName)
  local path
  if configPathTable[configName] then
    path = configPathTable[configName]
  else
    path = GetInst("DynamicConfigManager"):getPath(configName)
  end
  return path
end

function loader:ParseFile(configName)
  local path = self:GetConfigPath(configName)
  if string.endswith(path, ".json") then
    local f = assert(io.open(LuaInterface:getStdioRoot() .. path, "r"))
    local content = f:read("*all")
    f:close()
    configTable[configName] = json2table(content)
  end
  if string.endswith(path, ".lua") then
    local config = require(path)
    configTable[configName] = config
  end
end

function loader:OnGetFilePath(context, configName)
  local paramData = context:GetParamData()
  configPathTable[configName] = paramData.path
  if paramData.isNewest == true and configName then
    self:ParseFile(configName)
  end
end

function loader:GetConfig(configName)
  return configTable[configName]
end

if not _G.ConfigLoaderMgr then
  _G.ConfigLoaderMgr = loader.new()
  _G.ConfigLoaderMgr:Init()
end
