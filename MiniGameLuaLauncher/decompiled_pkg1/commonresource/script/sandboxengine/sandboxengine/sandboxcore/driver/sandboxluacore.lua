if not SandboxClass then
  assert(false)
  return
end
local SandboxLuaCore = SandboxClass:Class("SandboxLuaCore")

function SandboxLuaCore:constructor(driver)
  self.driver = driver
end

function SandboxLuaCore:GetEventMgr(sandboxobj)
  if sandboxobj then
    return sandboxobj:Event()
  else
    return self.driver:GetManagers():GetEventDispatcherMgr()
  end
end

function SandboxLuaCore:GetSchedulerMgr(sandboxobj)
  if sandboxobj then
    return sandboxobj:SchedulerMgr()
  else
    return self.driver:GetManagers():GetSchedulerMgr()
  end
end

function SandboxLuaCore:GetLuaDirector()
  return self.driver:GetLua()
end

function SandboxLuaCore:Tick(elapse)
  self.driver:Tick(elapse)
end

function SandboxLuaCore:ErrorLog(msg)
  print("<SANDBOXCOREDRIVER ERROR> " .. msg)
end

function SandboxLuaCore:GetLocalGt(obj)
  if not obj then
    return nil
  end
  local localgt = SandboxLua.localGt[obj]
  if not localgt then
    localgt = {}
    SandboxLua.localGt[obj] = localgt
  end
  return localgt
end

function SandboxLuaCore:GetObjScriptDatas(obj, def)
  local id = obj and obj._ID
  if not id or id <= 0 then
    return nil
  end
  local scriptDatas = SandboxLua.scriptDatas[id]
  if not scriptDatas then
    scriptDatas = def or {}
    SandboxLua.scriptDatas[id] = scriptDatas
  end
  return scriptDatas
end

function SandboxCoreInit(driver)
  _G.SandboxLua = {
    core = SandboxClass.SandboxLuaCore:new(driver),
    scheduler = SandboxClass.SandboxLuaSchedulerMgr:new(),
    eventDispatcher = SandboxClass.SandboxLuaDispatcherMgr:new(),
    luaPlugin = SandboxClass.SandboxLuaPluginMgr:new(),
    filecaches = {},
    localGt = {},
    scriptDatas = {}
  }
end

function SandboxCoreRelease()
  if _G.SandboxLua then
    if _G.SandboxLua.core then
      _G.SandboxLua.core:delete()
    end
    if _G.SandboxLua.scheduler then
      _G.SandboxLua.scheduler:delete()
    end
    if _G.SandboxLua.eventDispatcher then
      _G.SandboxLua.eventDispatcher:delete()
    end
    if _G.SandboxLua.luaPlugin then
      _G.SandboxLua.luaPlugin:delete()
    end
  end
  _G.SandboxLua = nil
end

function SandboxCoreStartSandbox()
  SandboxOverrideOldUiShow()
end
