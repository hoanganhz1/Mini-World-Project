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
  ReportMgr:update(paramData.deltaTime)
end

local LuaHttpReportMgr = SandboxClass:Class("LuaHttpReportMgr")

function LuaHttpReportMgr:constructor()
end

function LuaHttpReportMgr:destructor()
end

function LuaHttpReportMgr:onTick(deltaTime)
  ReportMgr:update(deltaTime)
end

_G.LuaHttpReportMgr = SandboxClass.LuaHttpReportMgr:new()
