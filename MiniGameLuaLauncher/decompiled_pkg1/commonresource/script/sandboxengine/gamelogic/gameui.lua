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
  if gameState ~= LuaGameRuntime.GameState.GameState_RecordPause and LuaGameRuntime:getNeedShowGameUI() and GameUI then
    GameUI:Tick()
  end
end

local function FrameUpdate(context)
  local paramData = context:GetParamData()
  if not PlatformUtility:isPureServer() and LuaGameRuntime:getNeedShowGameUI() and GameUI then
    GameUI:Update(paramData.deltaTime)
  end
end

local LuaGameUI = SandboxClass:Class("LuaGameUI")

function LuaGameUI:constructor()
end

function LuaGameUI:destructor()
  SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "Tick", self.onTickCallback)
end

function LuaGameUI:onTick(deltaTime)
  local gameState = LuaGameRuntime:getGameState()
  if gameState ~= LuaGameRuntime.GameState.GameState_RecordPause and LuaGameRuntime:getNeedShowGameUI() and GameUI then
    GameUI:Tick()
  end
end

function LuaGameUI:onFrameUpdate(deltaTime)
  if not PlatformUtility:isPureServer() and LuaGameRuntime:getNeedShowGameUI() and GameUI then
    GameUI:Update(deltaTime)
  end
end

_G.LuaGameUI = SandboxClass.LuaGameUI:new()
