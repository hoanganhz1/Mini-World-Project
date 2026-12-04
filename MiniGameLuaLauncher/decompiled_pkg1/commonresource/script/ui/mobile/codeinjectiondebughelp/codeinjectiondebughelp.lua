package.loaded["ui/mobile/codeInjectionDebugHelp/ssDecrypt/decrypt.lua"] = nil
require("ui/mobile/codeInjectionDebugHelp/ssDecrypt/decrypt.lua")
local CodeInjectDebugHelp = {
  s_profilerFPS = {},
  s_profilerFPSSampleFlag = 0
}

function CodeInjectDebugHelp:HotFixMvcAll(pOnlyFunction)
  for k, v in pairs(ClassList) do
    self:HotFixMvcClass(k, pOnlyFunction)
  end
end

function CodeInjectDebugHelp:HotFixMvc(pName, pOnlyFunction, pTempNames)
  self:HotFixMvcClass(pName .. "Ctrl", pOnlyFunction)
  self:HotFixMvcClass(pName .. "View", pOnlyFunction)
  self:HotFixMvcClass(pName .. "Model", pOnlyFunction)
  GetInst("UIManager"):Close(pName)
  GetInst("UIManager"):DelCtrl(pName)
  GetInst("UIManager"):resetPathLoadState(pName)
  UIFrameMgr:DeleteFrameByName(pName)
  if pTempNames and type(pTempNames) == "table" then
    for k, v in pairs(pTempNames) do
      UIFrameMgr:DeleteTemplateByName(v)
    end
  end
end

function CodeInjectDebugHelp:HotFixMvcClass(pClassName, pOnlyFunction)
  if ClassList[pClassName] then
    local _classFilePath = ClassList[pClassName].___classPath___
    local _oriClass = ClassList[pClassName]
    ClassList[pClassName] = nil
    dofile(_classFilePath)
    for k, v in pairs(ClassList[pClassName]) do
      if pOnlyFunction then
        if type(v) == "function" then
          _oriClass[k] = v
        else
        end
      else
        _oriClass[k] = v
      end
    end
    ClassList[pClassName] = _oriClass
  end
end

function CodeInjectDebugHelp:Print(...)
  print("_______CodeInjectDebugHelp_______:", ...)
end

function CodeInjectDebugHelp:SetUpvalue(pOld, pNew)
  local index = 1
  repeat
    index = index + 1
    local n, v = debug.getupvalue(pOld, index)
    if not n then
      index = 0
    else
      debug.setupvalue(pNew, index, v)
    end
  until index == 0
end

function CodeInjectDebugHelp:SetFiltString(...)
  self.m_printFiltStrs = {
    ...
  }
  table.insert(self.m_printFiltStrs, "_______CodeInjectDebugHelp_______")
end

function CodeInjectDebugHelp:AddFiltString(...)
  local args = {
    ...
  }
  for k, v in pairs(args) do
    table.insert(self.m_printFiltStrs, v)
  end
end

function CodeInjectDebugHelp:profilerTestInject()
  function AccelKey_F1()
    local profiler = require("ui/mobile/codeInjectionDebugHelp/profiler.lua")
    
    local overrides = {sortMode = 1, fW = 70}
    profiler.configuration(overrides)
    profiler.start()
  end
  
  function AccelKey_F2()
    local profiler = require("ui/mobile/codeInjectionDebugHelp/profiler.lua")
    profiler.stop()
    profiler.report("profiler.log")
  end
  
  function AccelKey_F3()
    self.s_profilerFPSSampleFlag = 0
    self.s_profilerFPS = {}
    threadpool:work(function()
      while self.s_profilerFPSSampleFlag == 0 do
        table.insert(self.s_profilerFPS, GameUI:GetFrameRate())
        threadpool:wait(1)
      end
    end)
  end
  
  function AccelKey_Backpack()
    self.s_profilerFPSSampleFlag = 1
    local fpsStr = table.concat(self.s_profilerFPS, ",")
    local min = 100000
    local max = 0
    local total = 0
    for k, v in pairs(self.s_profilerFPS) do
      total = total + v
      if v < min then
        min = v
      end
      if v > max then
        max = v
      end
    end
    cclog("demonyanddddddd")
    cclog("fpsSampler:", fpsStr, [[

min:]], min, "max:", max, [[

average:]], total / #self.s_profilerFPS)
  end
end

function g_DHPrintPrintFilt(...)
  local args = {
    ...
  }
  CodeInjectDebugHelp.m_printFiltStrs = CodeInjectDebugHelp.m_printFiltStrs or {
    "_______CodeInjectDebugHelp_______",
    "error"
  }
  for k, v in pairs(args) do
    if type(v) == "string" then
      for kk, vv in pairs(CodeInjectDebugHelp.m_printFiltStrs) do
        if string.find(v, vv) then
          return true
        end
      end
    end
  end
  return false
end

function CodeInjectDebugHelp:EventRegistCheck()
  if not g_eventCount then
    g_eventCount = {}
  end
  if not g_SubscribeGameEvent then
    g_SubscribeGameEvent = SubscribeGameEvent
  end
  
  function SubscribeGameEvent(...)
    local info = debug.getinfo(2)
    local _path = info.source
    local _line = info.currentline or 0
    local args = {
      ...
    }
    if g_eventCount[args[2]] == nil then
      g_eventCount[args[2]] = 0
    end
    g_eventCount[args[2]] = g_eventCount[args[2]] + 1
    if "GE_TASK_OBJECTIVE_UPDATE" == args[2] then
      cclog("demon____GE_TASK_OBJECTIVE_UPDATE:", _path, _line)
    end
    return g_SubscribeGameEvent(...)
  end
  
  if not g_UnsubscribeGameEvent then
    g_UnsubscribeGameEvent = UnsubscribeGameEvent
  end
  
  function UnsubscribeGameEvent(...)
    local _path = debug.getinfo(2, "S").source
    local args = {
      ...
    }
    if g_eventCount[args[2]] == nil then
      g_eventCount[args[2]] = 0
    end
    g_eventCount[args[2]] = g_eventCount[args[2]] - 1
    return g_UnsubscribeGameEvent(...)
  end
  
  cclog("demon_______________________________________________")
  for k, v in pairs(g_eventCount) do
    cclog("demon__", k, ":__________:", v)
  end
end

return CodeInjectDebugHelp
