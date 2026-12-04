local __IModuleBase = {}

function __IModuleBase:onRecycle()
  self.m_szModuleName = "__IModuleBase"
  self.m_bIsExecute = false
end

function __IModuleBase:GetModuleName()
  return self.m_szModuleName
end

function __IModuleBase:OnInit()
  error(self.m_szClassName + "@" + tostring(self):sub(8) + " has not implemented OnInit().")
  return true
end

function __IModuleBase:OnAwake()
  error(self.m_szClassName + "@" + tostring(self):sub(8) + " has not implemented OnAwake().")
  return true
end

function __IModuleBase:OnFixedTick()
  error(self.m_szClassName + "@" + tostring(self):sub(8) + " has not implemented OnFixedTick().")
  return true
end

function __IModuleBase:OnUpdate(dtime)
  error(self.m_szClassName + "@" + tostring(self):sub(8) + " has not implemented OnUpdate(dtime).")
  return true
end

function __IModuleBase:OnShut()
  error(self.m_szClassName + "@" + tostring(self):sub(8) + " has not implemented OnShut().")
  return true
end

function _G.IModuleBase(szClassName)
  if not szClassName then
    error("IModuleBase should have been created with a specify name.")
    szClassName = "IModuleBase"
  end
  local Module = ClassesCache:obtain(szClassName, __IModuleBase)
  Module.m_szModuleName = szClassName
  return Module
end
