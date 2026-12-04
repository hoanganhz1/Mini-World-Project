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
  local isRecordPause = GetRecordPkgManager():isRecordPlaying() and GetRecordPkgManager():isPause()
  if isRecordPause ~= LuaRecordPkgMgr.isRecordPause then
    if isRecordPause then
      LuaGameRuntime:setGameState(LuaGameRuntime.GameState.GameState_RecordPause, false)
    else
      LuaGameRuntime:setGameState(LuaGameRuntime.GameState.GameState_RecordPlaying, false)
    end
    LuaRecordPkgMgr.isRecordPause = isRecordPause
  end
end

local LuaRecordPkgMgr = SandboxClass:Class("LuaRecordPkgMgr")

function LuaRecordPkgMgr:constructor()
end

function LuaRecordPkgMgr:destructor()
end

function LuaRecordPkgMgr:onTick(deltaTime)
  local isRecordPause = GetRecordPkgManager():isRecordPlaying() and GetRecordPkgManager():isPause()
  if isRecordPause ~= LuaRecordPkgMgr.isRecordPause then
    if isRecordPause then
      LuaGameRuntime:setGameState(LuaGameRuntime.GameState.GameState_RecordPause, false)
    else
      LuaGameRuntime:setGameState(LuaGameRuntime.GameState.GameState_RecordPlaying, false)
    end
    LuaRecordPkgMgr.isRecordPause = isRecordPause
  end
end

_G.LuaRecordPkgMgr = SandboxClass.LuaRecordPkgMgr:new()
