if not SandboxClass then
  assert(false)
  return
end

local function onInit(context)
  local paramData = context:GetParamData()
end

local function PreTick(context)
  local paramData = context:GetParamData()
  local gameState = LuaGameRuntime:getGameState()
  if gameState ~= LuaGameRuntime.GameState.GameState_RecordPause and ClientGameMgr:getCurGame() then
    ClientGameMgr:getCurGame():prepareTick()
  end
end

local function Tick(context)
  local paramData = context:GetParamData()
  local gameState = LuaGameRuntime:getGameState()
  if (gameState ~= LuaGameRuntime.GameState.GameState_RecordPause or GetRecordPkgManager():isRecordVideo()) and ClientGameMgr:getCurGame() then
    ClientGameMgr:getCurGame():tick()
  end
end

local function FrameUpdate(context)
  local paramData = context:GetParamData()
  if not PlatformUtility:isPureServer() and ClientGameMgr:getCurGame() then
    ClientGameMgr:getCurGame():update(paramData.deltaTime * GetRecordPkgManager():getSpeed())
  end
end

local LuaClientGameMgr = SandboxClass:Class("LuaClientGameMgr")

function LuaClientGameMgr:constructor()
end

function LuaClientGameMgr:destructor()
end

function LuaClientGameMgr:onPreTick(deltaTime)
  local gameState = LuaGameRuntime:getGameState()
  if gameState ~= LuaGameRuntime.GameState.GameState_RecordPause and ClientGameMgr:getCurGame() then
    ClientGameMgr:getCurGame():prepareTick()
  end
end

function LuaClientGameMgr:onTick(deltaTime)
  local gameState = LuaGameRuntime:getGameState()
  if (gameState ~= LuaGameRuntime.GameState.GameState_RecordPause or GetRecordPkgManager():isRecordVideo()) and ClientGameMgr:getCurGame() then
    ClientGameMgr:getCurGame():tick()
  end
end

function LuaClientGameMgr:onFrameUpdate(deltaTime)
  if not PlatformUtility:isPureServer() and ClientGameMgr:getCurGame() then
    ClientGameMgr:getCurGame():update(deltaTime * GetRecordPkgManager():getSpeed())
  end
end

_G.LuaClientGameMgr = SandboxClass.LuaClientGameMgr:new()
