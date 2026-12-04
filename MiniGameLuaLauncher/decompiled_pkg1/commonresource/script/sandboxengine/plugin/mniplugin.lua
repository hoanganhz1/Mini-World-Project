local __MNIPlugin = ClassesCache:obtain("__MNIPlugin", IModuleBase("__MNIPlugin"))

function __MNIPlugin:onRecycle()
  self.super.super.onRecycle(self)
  self.m_mModules = {}
end

function __MNIPlugin:OnInit()
  local mModules = self.m_mModules
  for szModuleName, m in pairs(mModules) do
    if not m:OnInit() then
      error(m.m_szClassName + "@" + tostring(self):sub(8) + " errors in OnInit().")
    end
  end
  return true
end

function __MNIPlugin:OnAwake()
  local mModules = self.m_mModules
  for szModuleName, m in pairs(mModules) do
    if not m:OnAwake() then
      error(m.m_szClassName + "@" + tostring(self):sub(8) + " errors in OnAwake().")
    end
  end
  return true
end

function __MNIPlugin:OnFixedTick()
  local mModules = self.m_mModules
  for szModuleName, m in pairs(mModules) do
    if not m:OnFixedTick() then
      error(m.m_szClassName + "@" + tostring(self):sub(8) + " errors in OnFixedTick().")
    end
  end
  return true
end

function __MNIPlugin:OnUpdate(dtime)
  local mModules = self.m_mModules
  for szModuleName, m in pairs(mModules) do
    if not m:OnUpdate(dtime) then
      error(m.m_szClassName + "@" + tostring(self):sub(8) + " errors in OnUpdate().")
    end
  end
  return true
end

function __MNIPlugin:OnShut()
  local mModules = self.m_mModules
  for szModuleName, m in pairs(mModules) do
    if not m:OnShut() then
      error(m.m_szClassName + "@" + tostring(self):sub(8) + " errors in OnShut().")
    end
  end
  return true
end

function __MNIPlugin:AddElement(szModuleName, module)
  if not szModuleName then
    return false
  end
  if not module then
    return false
  end
  self.m_mModules[szModuleName] = module
  return true
end

function __MNIPlugin:RemoveElement(szModuleName)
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

function __MNIPlugin:GetElement(szModuleName)
  if not szModuleName then
    return nil
  end
  return self.m_mModules[szModuleName]
end

function __MNIPlugin:GetPluginName()
  error(self.m_szClassName + "@" + tostring(self):sub(8) + " has not implemented GetPluginName().")
  return "__MNIPlugin"
end

function __MNIPlugin:Install()
  error(self.m_szClassName + "@" + tostring(self):sub(8) + " has not implemented Install().")
end

function __MNIPlugin:Uninstall()
  error(self.m_szClassName + "@" + tostring(self):sub(8) + " has not implemented Uninstall().")
end

function _G.MNIPlugin(szClassName)
  if not szClassName then
    error("MNIPlugin should have been created with a specify name.")
    szClassName = "MNIPlugin"
  end
  return ClassesCache:obtain(szClassName, __MNIPlugin)
end
