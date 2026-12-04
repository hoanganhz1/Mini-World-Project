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
  if GameNetMgr then
    GameNetMgr:tick()
  end
end

local LuaGameNetMgr = SandboxClass:Class("LuaGameNetMgr")

function LuaGameNetMgr:constructor()
end

function LuaGameNetMgr:destructor()
end

function LuaGameNetMgr:onTick(deltaTime)
  if GameNetMgr then
    GameNetMgr:tick()
  end
end

_G.LuaGameNetMgr = SandboxClass.LuaGameNetMgr:new()
