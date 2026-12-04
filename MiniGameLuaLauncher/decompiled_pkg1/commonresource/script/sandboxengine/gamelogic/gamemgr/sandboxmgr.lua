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
  if SandboxMgr then
    SandboxMgr:tick()
  end
end

local LuaSandboxMgr = SandboxClass:Class("LuaSandboxMgr")

function LuaSandboxMgr:constructor()
end

function LuaSandboxMgr:destructor()
end

function LuaSandboxMgr:onTick(deltaTime)
  if SandboxMgr then
    SandboxMgr:tick()
  end
end

_G.LuaSandboxMgr = SandboxClass.LuaSandboxMgr:new()
