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
    LuaWebSocketMgr:LuaWebSockettick()
    OWorldList:getInstance():tickOWReqDownload()
    AccountFBData:getInstance():saveUinData()
  end
end

local LuaCSMgr = SandboxClass:Class("LuaCSMgr")

function LuaCSMgr:constructor()
end

function LuaCSMgr:destructor()
end

function LuaCSMgr:onTick(deltaTime)
  local gameState = LuaGameRuntime:getGameState()
  if gameState ~= LuaGameRuntime.GameState.GameState_RecordPause then
    LuaWebSocketMgr:LuaWebSockettick()
    OWorldList:getInstance():tickOWReqDownload()
    AccountFBData:getInstance():saveUinData()
  end
end

_G.LuaCSMgr = SandboxClass.LuaCSMgr:new()
