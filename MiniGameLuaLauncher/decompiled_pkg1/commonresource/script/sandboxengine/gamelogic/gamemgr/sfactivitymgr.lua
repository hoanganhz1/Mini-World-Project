if not SandboxClass then
  assert(false)
  return
end

local function Tick(context)
  local paramData = context:GetParamData()
  local gameState = LuaGameRuntime:getGameState()
  if gameState ~= LuaGameRuntime.GameState.GameState_RecordPause then
    SFActivityMgr:onTick(0)
  end
end

local LuaSFActivityMgr = SandboxClass:Class("LuaSFActivityMgr")

function LuaSFActivityMgr:constructor()
end

function LuaSFActivityMgr:destructor()
end

function LuaSFActivityMgr:onTick(deltaTime)
  local gameState = LuaGameRuntime:getGameState()
  if gameState ~= LuaGameRuntime.GameState.GameState_RecordPause then
    SFActivityMgr:onTick(0)
  end
end

_G.LuaSFActivityMgr = SandboxClass.LuaSFActivityMgr:new()
