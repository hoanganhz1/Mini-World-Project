if not SandboxClass then
  assert(false)
  return
end
local LuaGameRuntime = SandboxClass:Class("LuaGameRuntime")

function LuaGameRuntime:constructor()
  self.GameState = {
    GameState_Start = 0,
    GameState_Init = 1,
    GameState_ModuleLoading = 2,
    GameState_ResLoading = 3,
    GameState_Logining = 4,
    GameState_EnterGameMain = 5,
    GameState_EnterGame = 6,
    GameState_RecordPlaying = 7,
    GameState_RecordPause = 8,
    GameState_Reconnecting = 9,
    GameState_Pause = 10,
    GameState_Resume = 11,
    GameState_LeaveGame = 12,
    GameState_Stop = 13,
    GameState_Uninit = 14,
    GameState_End = 15
  }
  self.ExtraGameState = {}
  self.gameState = self.GameState.GameState_Start
  self.GAME_TICK_MSEC = 50
  self.gameTickAccum = 0
  self.printMemTick = 0
  self.FLAG_CLEAR_TARGET = 2
  self.lastDown = false
  self.VK_F6 = 117
  self.needShowGameUI = GameModuleCfg.GameUI
  SandboxLua.eventDispatcher:CreateEvent(nil, "onStart")
  SandboxLua.eventDispatcher:CreateEvent(nil, "onStop")
  SandboxLua.eventDispatcher:CreateEvent(nil, "onStoping")
  SandboxLua.eventDispatcher:CreateEvent(nil, "onPause")
  SandboxLua.eventDispatcher:CreateEvent(nil, "onResume")
  SandboxLua.eventDispatcher:CreateEvent(nil, "GameStateChanged")
end

local function onInit(context)
end

local function PreTick(context)
end

local function Tick(context)
  if _G.SandboxLua.scheduler then
    _G.SandboxLua.scheduler:AutoreleaseLuaSchedulers()
  end
end

function LuaGameRuntime:Init()
end

local function releaseLuaG()
  local GName = {
    "BTManager",
    "BBManager",
    "BTTaskMgr",
    "MobEventMgr",
    "LoginDemo",
    "ActorHorsCommon",
    "Demo",
    "GameLoadingSystem",
    "ModEditorMgr",
    "ModMgr",
    "LuaGameUI",
    "LuaCameraMgr",
    "LuaClientGameMgr",
    "LuaCSMgr",
    "LuaGameNetMgr",
    "LuaGenCustomModelMgr",
    "LuaHttpReportMgr",
    "LuaRecordPkgMgr",
    "LuaSandboxMgr",
    "LuaScriptSupportMgr",
    "LuaSdkMgr",
    "LuaSFActivityMgr",
    "LuaUIActorBodyMgr",
    "TocManager",
    "LuaCraftMgr",
    "CSOWorldMgr",
    "LuaPlayerInputHelper",
    "LuaGameRuntime",
    "InitSystem",
    "CurWorld",
    "ChangeModelManager",
    "GraphicsManager",
    "TriggerObjLibMgr",
    "LivingToolMgr",
    "WorldMgr",
    "MapConvertManager",
    "WorldStringTranslateMgr",
    "PluginManager",
    "SandboxCoreMgr",
    "LuaBlockMaterialFactory",
    "BlockUtil",
    "SandboxLuaMsg",
    "LuaSandboxRuntime",
    "MiniBaseEventManager",
    "LoginDemo",
    "UGCMapResourceInterface"
  }
  for k, v in pairs(GName) do
    if _G[v] and type(_G[v].delete) == "function" then
      _G[v]:delete()
      _G[v] = nil
    end
  end
end

function LuaGameRuntime:onTick(deltatime)
  if _G.SandboxLua.scheduler then
    _G.SandboxLua.scheduler:AutoreleaseLuaSchedulers()
  end
end

function LuaGameRuntime:Uninit()
  SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "Tick", self.onTickCallback)
  releaseLuaG()
end

function LuaGameRuntime:onStart()
  SandboxLua.eventDispatcher:Emit(nil, "onStart", MNSandbox.SandboxContext())
end

function LuaGameRuntime:onStop()
  SandboxLua.eventDispatcher:Emit(nil, "onStop", MNSandbox.SandboxContext())
end

function LuaGameRuntime:onStoping()
  SandboxLua.eventDispatcher:Emit(nil, "onStoping", MNSandbox.SandboxContext())
end

function LuaGameRuntime:onPause()
  SandboxLua.eventDispatcher:Emit(nil, "onPause", MNSandbox.SandboxContext())
end

function LuaGameRuntime:onResume()
  SandboxLua.eventDispatcher:Emit(nil, "onResume", MNSandbox.SandboxContext())
end

function LuaGameRuntime:setGameState(newState, bEmitEvent)
  if not self:IsGameStateRegistered(newState) then
    return false
  end
  if newState == self.gameState then
    return false
  end
  if bEmitEvent == nil then
    bEmitEvent = true
  end
  if bEmitEvent then
    local context = MNSandbox.SandboxContext():SetData_Number("oldGameState", self.gameState):SetData_Number("newGameState", newState)
    SandboxLua.eventDispatcher:Emit(nil, "GameStateChanged", context)
  end
  self.gameState = newState
  return true
end

function LuaGameRuntime:getGameState()
  return self.gameState
end

function LuaGameRuntime:setNeedShowGameUI(needShowGameUI)
  self.needShowGameUI = needShowGameUI and GameModuleCfg.GameUI
end

function LuaGameRuntime:getNeedShowGameUI()
  return self.needShowGameUI
end

function LuaGameRuntime:registerExtraGameState(gameState)
  if self:IsGameStateRegistered(gameState) then
    return false
  end
  table.insert(self.ExtraGameState, gameState)
  return true
end

function LuaGameRuntime:IsGameStateRegistered(gameState)
  if type(gameState) ~= "number" then
    return false
  end
  for k, v in pairs(self.GameState) do
    if v == gameState then
      return true
    end
  end
  for k, v in pairs(self.ExtraGameState) do
    if v == gameState then
      return true
    end
  end
  return false
end

function LuaGameRuntime:unregisterExtraGameState(gameState)
  for k, v in pairs(self.ExtraGameState) do
    if v == gameState then
      table.remove(self.ExtraGameState, k)
      return true
    end
  end
  return false
end

function LuaGameRuntime:unregisterAllExtraGameState(gameState)
  self.ExtraGameState = {}
end

_G.LuaGameRuntime = SandboxClass.LuaGameRuntime:new()
