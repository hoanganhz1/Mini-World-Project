local __PluginManager = SandboxClass:Class("__PluginManager")

local function __onInit(context)
  PluginManager:OnInit()
end

local function __onStart(context)
  PluginManager:OnAwake()
end

local function __onTick(context)
  PluginManager:OnFixedTick()
end

local function __onFrameUpdate(context)
  local paramData = context:GetParamData()
  PluginManager:OnUpdate()
end

local function __onUninit(context)
  PluginManager:OnShut()
end

function __PluginManager:constructor()
  self.m_onInitCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "Init", __onInit)
  self.m_onStartCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "onStart", __onStart)
  self.m_onUninitCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "Uninit", __onUninit)
  self.m_mPlugins = {}
  self.m_mModules = {}
end

function __PluginManager:destructor()
  SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "Init", self.m_onInitCall)
  SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "onStart", self.m_onStartCall)
  SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "Uninit", self.m_onUninitCall)
end

function __PluginManager:OnInit()
  local mPlugins = self.m_mPlugins
  for szPluginName, p in pairs(mPlugins) do
    p:OnInit()
  end
  return true
end

function __PluginManager:OnAwake()
  local mPlugins = self.m_mPlugins
  for szPluginName, p in pairs(mPlugins) do
    p:OnAwake()
  end
  return true
end

function __PluginManager:OnFixedTick()
  local mPlugins = self.m_mPlugins
  for szPluginName, p in pairs(mPlugins) do
    p:OnFixedTick()
  end
  return true
end

function __PluginManager:OnUpdate(dtime)
  local mPlugins = self.m_mPlugins
  for szPluginName, p in pairs(mPlugins) do
    p:OnUpdate(dtime)
  end
  return true
end

function __PluginManager:OnShut()
  local mPlugins = self.m_mPlugins
  for szPluginName, p in pairs(mPlugins) do
    p:OnShut()
  end
  return true
end

function __PluginManager:Register(plugin)
  if not plugin then
    return false
  end
  local szPluginName = plugin:GetPluginName()
  if self:FindPlugin(szPluginName) then
    return false
  end
  self.m_mPlugins[szPluginName] = plugin
  plugin:Install()
  return true
end

function __PluginManager:Unregister(plugin)
  if not plugin then
    return false
  end
  local p = self.m_mPlugins[plugin:GetPluginName()]
  if not p then
    return false
  end
  self.m_mPlugins[plugin:GetPluginName()] = nil
  p:Uninstall()
  return true
end

function __PluginManager:UnregisterAll()
  local mPlugins = self.m_mPlugins
  for szPluginName, p in pairs(mPlugins) do
    p:Uninstall()
  end
  return true
end

function __PluginManager:FindPlugin(szPluginName)
  if not szPluginName then
    return false
  end
  return self.m_mPlugins[szPluginName] and true or false
end

function __PluginManager:AddModule(szModuleName, module)
  if not szModuleName then
    return false
  end
  if not module then
    return false
  end
  self.m_mModules[szModuleName] = module
  return true
end

function __PluginManager:RemoveModule(szModuleName)
  if not szModuleName then
    return false
  end
  local m = self.m_mModules[szModuleName]
  if not m then
    return false
  end
  self.m_mModules[szModuleName] = nil
  return true
end

_G.PluginManager = SandboxClass.__PluginManager:new()
