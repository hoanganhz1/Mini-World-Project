if not SandboxClass then
  assert(false)
  return
end
local LuaSandboxRuntime = SandboxClass:Class("LuaSandboxRuntime")

function LuaSandboxRuntime:constructor()
  SandboxLua.eventDispatcher:CreateEvent(nil, "Init")
  SandboxLua.eventDispatcher:CreateEvent(nil, "TickEnd")
  SandboxLua.eventDispatcher:CreateEvent(nil, "Uninit")
end

function LuaSandboxRuntime:Init()
  SandboxLua.eventDispatcher:Emit(nil, "Init", MNSandbox.SandboxContext())
end

function LuaSandboxRuntime:Uninit()
  SandboxLua.eventDispatcher:Emit(nil, "Uninit", MNSandbox.SandboxContext())
  SandboxLua.eventDispatcher:DestroyAllEvent()
end

function LuaSandboxRuntime:PreTick(deltaTime)
  if SandboxClass.LuaClientGameMgr then
    LuaClientGameMgr:onPreTick(deltaTime)
  end
end

function LuaSandboxRuntime:Tick(deltaTime)
  if PluginManager then
    PluginManager:OnFixedTick()
  end
  if GetInst("LocalDataManager") then
    GetInst("LocalDataManager"):OnTick()
  end
  if not _G.IsServerBuild and GetInst("ReportGameLuaErrManager") then
    GetInst("ReportGameLuaErrManager"):TickCallFunc()
  end
  if MusicDanceClubManager then
    MusicDanceClubManager:OnFixedTick()
  end
  if SandboxClass.LuaGameUI then
    SandboxClass.LuaGameUI:onTick(deltaTime)
  end
  if SandboxClass.LuaCameraMgr then
    SandboxClass.LuaCameraMgr:onTick(deltaTime)
  end
  if SandboxClass.LuaClientGameMgr then
    SandboxClass.LuaClientGameMgr:onTick(deltaTime)
  end
  if SandboxClass.LuaCSMgr then
    SandboxClass.LuaCSMgr:onTick(deltaTime)
  end
  if SandboxClass.LuaGameNetMgr then
    SandboxClass.LuaGameNetMgr:onTick(deltaTime)
  end
  if SandboxClass.LuaGenCustomModelMgr then
    SandboxClass.LuaGenCustomModelMgr:onTick(deltaTime)
  end
  if SandboxClass.LuaHttpReportMgr then
    SandboxClass.LuaHttpReportMgr:onTick(deltaTime)
  end
  if SandboxClass.LuaRecordPkgMgr then
    SandboxClass.LuaRecordPkgMgr:onTick(deltaTime)
  end
  if SandboxClass.LuaSandboxMgr then
    SandboxClass.LuaSandboxMgr:onTick(deltaTime)
  end
  if SandboxClass.LuaScriptSupportMgr then
    SandboxClass.LuaScriptSupportMgr:onTick(deltaTime)
  end
  if SandboxClass.LuaSFActivityMgr then
    SandboxClass.LuaSFActivityMgr:onTick(deltaTime)
  end
  if SandboxClass.TocManager then
    SandboxClass.TocManager:onTick(deltaTime)
  end
  if SandboxClass.LuaGameRuntime then
    SandboxClass.LuaGameRuntime:onTick(deltaTime)
  end
end

function LuaSandboxRuntime:TickEnd(deltaTime)
  local context = MNSandbox.SandboxContext():SetData_Number("deltaTime", deltaTime)
  SandboxLua.eventDispatcher:Emit(nil, "TickEnd", context)
end

g_curtime = os.time()

function LuaSandboxRuntime:FrameUpdate(deltaTime, bEmitTick)
  g_curtime = os.time()
  if bEmitTick then
    self:Tick(deltaTime)
  end
  if SandboxClass.__PluginManager then
    PluginManager:OnUpdate()
  end
  if UIStageCustomEventMgr then
    UIStageCustomEventMgr:onFrameUpdateCustomEvent(deltaTime)
  end
  if SandboxClass.LuaGameUI then
    SandboxClass.LuaGameUI:onFrameUpdate(deltaTime)
  end
  if SandboxClass.LuaCameraMgr then
    SandboxClass.LuaCameraMgr:onFrameUpdate(deltaTime)
  end
  if SandboxClass.LuaClientGameMgr then
    SandboxClass.LuaClientGameMgr:onFrameUpdate(deltaTime)
  end
  if SandboxClass.LuaGenCustomModelMgr then
    SandboxClass.LuaGenCustomModelMgr:onFrameUpdate(deltaTime)
  end
  if SandboxClass.LuaSdkMgr then
    SandboxClass.LuaSdkMgr:onFrameUpdate(deltaTime)
  end
  if SandboxClass.LuaUIActorBodyMgr then
    SandboxClass.LuaUIActorBodyMgr:onFrameUpdate(deltaTime)
  end
end

_G.LuaSandboxRuntime = SandboxClass.LuaSandboxRuntime:new()
