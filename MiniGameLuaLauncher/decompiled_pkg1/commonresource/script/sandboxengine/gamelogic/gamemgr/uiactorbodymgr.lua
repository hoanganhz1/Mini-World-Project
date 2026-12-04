if not SandboxClass then
  assert(false)
  return
end

local function FrameUpdate(context)
  local paramData = context:GetParamData()
  if not PlatformUtility:isPureServer() and LuaGameRuntime:getNeedShowGameUI() and UIActorBodyManager then
    UIActorBodyManager:update(paramData.deltaTime)
  end
end

local LuaUIActorBodyMgr = SandboxClass:Class("LuaUIActorBodyMgr")

function LuaUIActorBodyMgr:constructor()
end

function LuaUIActorBodyMgr:destructor()
end

function LuaUIActorBodyMgr:onFrameUpdate(deltaTime)
  if not PlatformUtility:isPureServer() and LuaGameRuntime:getNeedShowGameUI() and UIActorBodyManager then
    UIActorBodyManager:update(deltaTime)
  end
end

_G.LuaUIActorBodyMgr = SandboxClass.LuaUIActorBodyMgr:new()
