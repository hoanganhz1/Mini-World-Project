if not SandboxClass then
  assert(false)
  return
end

local function onInit(context)
  local paramData = context:GetParamData()
end

local function PreTick(context)
  local paramData = context:GetParamData()
end

local function Tick(context)
  local paramData = context:GetParamData()
end

local function TickEnd(context)
  local paramData = context:GetParamData()
end

local function onStart(context)
  local paramData = context:GetParamData()
end

local function onStop(context)
  local paramData = context:GetParamData()
end

local function onStoping(context)
  local paramData = context:GetParamData()
end

local function onPause(context)
  local paramData = context:GetParamData()
end

local function onResume(context)
  local paramData = context:GetParamData()
end

local function onGameStateChanged(context)
  local paramData = context:GetParamData()
end

local function onUninit(context)
  local paramData = context:GetParamData()
end

local Demo = SandboxClass:Class("Demo", "SandboxLuaObject")

function Demo:constructor()
  self._super.constructor(self)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "Init", self._sandboxobj, onInit)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "PreTick", self._sandboxobj, PreTick)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "TickEnd", self._sandboxobj, TickEnd)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "onStart", self._sandboxobj, onStart)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "onStop", self._sandboxobj, onStop)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "onStoping", self._sandboxobj, onStoping)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "onPause", self._sandboxobj, onPause)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "onResume", self._sandboxobj, onResume)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "GameStateChanged", self._sandboxobj, onGameStateChanged)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "Uninit", self._sandboxobj, onUninit)
end

function Demo:destructor()
end

_G.Demo = SandboxClass.Demo:new()
