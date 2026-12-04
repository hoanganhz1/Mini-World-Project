if not SandboxClass then
  assert(false)
  return
end

local function onInit(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_EngineInitFinished, paramData.code)
end

local function onLoginGame(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
end

local function onPreLeaveGame(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_PreLeaveRoom, paramData.code)
end

local function onLeaveGame(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  if paramData.code == 1 then
    threadpool:work(function()
      threadpool:wait(0.1)
      MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_LeaveRoom, 0)
    end)
  else
    MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_LeaveRoom, 0)
  end
end

local function onGameLaunchFinish(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_GameLaunchFinished, paramData.code)
end

local function onCreateRoom(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_CreateRoom, paramData.code)
end

local function onJoinCommonEvent(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_JoinCommonEvent, paramData.code)
end

local function onJoinNormalRoom(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_JoinNormalRoom, paramData.code)
end

local function onJoinCloudRoom(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_JoinCloudServerRoom, paramData.code)
end

local function onJoinOneKeyCloudRoom(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_JoinOneKeyCloudRoom, paramData.code, paramData.msg)
end

local function onNewAdventureGame(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_AdventureGame, paramData.code)
end

local function onNewCreatorGame(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_CreatorGame, paramData.code)
end

local function onNewDeveloperGame(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_DeveloperGame, paramData.code)
end

local function onStartStandAloneGame(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_StandAloneGame, paramData.code)
end

local function onEditDeveloperMap(context)
  if not MiniBase then
    return
  end
  local paramData = context:GetParamData()
  MiniBaseManager:dispatchMiniBaseEvent(MiniBaseManager.APP_EditDeveloperMap, paramData.code)
end

local miniBaseEventManager = SandboxClass:Class("MiniBaseEventManager", "SandboxLuaObject")

function miniBaseEventManager:constructor()
  self._super.constructor(self)
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_EngineInit")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_LoginGame")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_PreLeaveGame")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_LeaveGame")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_GameLaunchFinish")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_CreateRoom")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_JoinCommonEvent")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_JoinNormalRoom")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_JoinCloudRoom")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_JoinOneKeyCloudRoom")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_NewAdventureGame")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_NewCreatorGame")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_NewDeveloperGame")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_StartStandAloneGame")
  SandboxLua.eventDispatcher:CreateEvent(nil, "MiniBase_EditDeveloperMap")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_EngineInit", self._sandboxobj, onInit)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_LoginGame", self._sandboxobj, onLoginGame)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_PreLeaveGame", self._sandboxobj, onPreLeaveGame)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_LeaveGame", self._sandboxobj, onLeaveGame)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_GameLaunchFinish", self._sandboxobj, onGameLaunchFinish)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_CreateRoom", self._sandboxobj, onCreateRoom)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_JoinCommonEvent", self._sandboxobj, onJoinCommonEvent)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_JoinNormalRoom", self._sandboxobj, onJoinNormalRoom)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_JoinCloudRoom", self._sandboxobj, onJoinCloudRoom)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_JoinOneKeyCloudRoom", self._sandboxobj, onJoinOneKeyCloudRoom)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_NewAdventureGame", self._sandboxobj, onNewAdventureGame)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_NewCreatorGame", self._sandboxobj, onNewCreatorGame)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_NewDeveloperGame", self._sandboxobj, onNewDeveloperGame)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_StartStandAloneGame", self._sandboxobj, onStartStandAloneGame)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "MiniBase_EditDeveloperMap", self._sandboxobj, onEditDeveloperMap)
end

function miniBaseEventManager:destructor()
end

_G.MiniBaseEventManager = SandboxClass.MiniBaseEventManager:new()
