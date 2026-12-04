if not SandboxClass then
  assert(false)
  return
end

local function FrameUpdate(context)
  local paramData = context:GetParamData()
  if not PlatformUtility:isPureServer() and SdkManager then
    SdkManager:update(paramData.deltaTime)
  end
end

local LuaSdkMgr = SandboxClass:Class("LuaSdkMgr")

function LuaSdkMgr:constructor()
end

function LuaSdkMgr:destructor()
end

function LuaSdkMgr:onFrameUpdate(deltaTime)
  if not PlatformUtility:isPureServer() and SdkManager then
    SdkManager:update(deltaTime)
  end
end

_G.LuaSdkMgr = SandboxClass.LuaSdkMgr:new()
