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
  local gameState = LuaGameRuntime:getGameState()
  if gameState ~= LuaGameRuntime.GameState.GameState_RecordPause and CameraMgr then
    CameraMgr:tick()
  end
end

local function FrameUpdate(context)
  local paramData = context:GetParamData()
  if not PlatformUtility:isPureServer() and CameraMgr and GetGameInfo():IsInGame() then
    CameraMgr:update(paramData.deltaTime)
  end
end

local LuaCameraMgr = SandboxClass:Class("LuaCameraMgr")

function LuaCameraMgr:constructor()
end

function LuaCameraMgr:destructor()
end

function LuaCameraMgr:onTick(deltaTime)
  local gameState = LuaGameRuntime:getGameState()
  if gameState ~= LuaGameRuntime.GameState.GameState_RecordPause and CameraMgr then
    CameraMgr:tick()
  end
end

function LuaCameraMgr:onFrameUpdate(deltaTime)
  if not PlatformUtility:isPureServer() and CameraMgr and GetGameInfo():IsInGame() then
    CameraMgr:update(deltaTime)
  end
end

_G.LuaCameraMgr = SandboxClass.LuaCameraMgr:new()
