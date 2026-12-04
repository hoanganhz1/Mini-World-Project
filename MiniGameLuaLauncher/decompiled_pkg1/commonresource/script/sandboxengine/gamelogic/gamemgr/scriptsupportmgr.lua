if not SandboxClass then
  assert(false)
  return
end

local function Tick(context)
  local paramData = context:GetParamData()
  local gameState = LuaGameRuntime:getGameState()
  if gameState ~= LuaGameRuntime.GameState.GameState_RecordPause and ScriptSupportMgr then
    ScriptSupportMgr:Update(paramData.deltaTime / 1000)
  end
end

local LuaScriptSupportMgr = SandboxClass:Class("LuaScriptSupportMgr")

function LuaScriptSupportMgr:constructor()
end

function LuaScriptSupportMgr:destructor()
end

function LuaScriptSupportMgr:onTick(deltaTime)
  local gameState = LuaGameRuntime:getGameState()
  if gameState ~= LuaGameRuntime.GameState.GameState_RecordPause and ScriptSupportMgr then
    ScriptSupportMgr:Update(deltaTime / 1000)
  end
end

_G.LuaScriptSupportMgr = SandboxClass.LuaScriptSupportMgr:new()
