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
  if gameState ~= LuaGameRuntime.GameState.GameState_RecordPause then
  end
end

local function FrameUpdate(context)
  local paramData = context:GetParamData()
  local frameCount = GetClientApp():GetFrameCount()
  if not PlatformUtility:isPureServer() and frameCount % 90 == 0 then
    GenCustomModelMgr:gcCustomModel(480000)
  end
end

local LuaGenCustomModelMgr = SandboxClass:Class("LuaGenCustomModelMgr")

function LuaGenCustomModelMgr:constructor()
end

function LuaGenCustomModelMgr:destructor()
end

function LuaGenCustomModelMgr:onTick(deltaTime)
  local gameState = LuaGameRuntime:getGameState()
  if gameState ~= LuaGameRuntime.GameState.GameState_RecordPause then
  end
end

function LuaGenCustomModelMgr:onFrameUpdate(deltaTime)
  local frameCount = GetClientApp():GetFrameCount()
  if not PlatformUtility:isPureServer() and frameCount % 90 == 0 then
    GenCustomModelMgr:gcCustomModel(480000)
  end
end

_G.LuaGenCustomModelMgr = SandboxClass.LuaGenCustomModelMgr:new()
