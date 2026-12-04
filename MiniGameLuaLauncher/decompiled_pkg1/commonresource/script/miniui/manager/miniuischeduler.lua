local MiniUIScheduler = Class("MiniUIScheduler", ClassList.MiniUIFunction)
local instance
MiniUIScheduler.t_traceback = {}

function MiniUIScheduler:GetInst()
  instance = instance or ClassList.MiniUIScheduler.instance()
  return instance
end

function MiniUIScheduler:Init()
  self.luaScheduler = GetInst("MiniUISceneMgr"):getLuaSupport():GetLuaScheduler()
end

function MiniUIScheduler:reg(arg1, ...)
  local arg1type = type(arg1)
  if arg1type == "function" then
    return self:regGloabel(arg1, ...)
  elseif arg1type == "userdata" then
    return self:regPrivate(arg1, ...)
  end
end

function MiniUIScheduler:regGloabel(callback, interval, repeatTimes, delay, paused)
  interval = interval or 0.02
  repeatTimes = repeatTimes or 4294967295
  if repeatTimes < 0 then
    repeatTimes = 4294967295
  end
  delay = delay or 0
  paused = paused and true or false
  local newindex = self:newCount()
  local key = "MiniUIScheduler_" .. tostring(newindex)
  self:setCallback(key, callback)
  if checkLuaSchedulerLog() then
    local traceback = debug.traceback()
    self.t_traceback[key] = {traceback = traceback, time = 0}
  end
  self.luaScheduler:schedule(key, interval, repeatTimes, delay, paused)
  return key
end

function MiniUIScheduler:regPrivate(obj, callback, interval, repeatTimes, delay, paused)
  local this = self
  local handleScheduler = self:regGloabel(callback, interval, repeatTimes, delay, paused)
  GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Exit, function()
    this:unreg(handleScheduler)
  end)
  return handleScheduler
end

function MiniUIScheduler:unreg(key)
  if self:checkCallback(key) then
    self:clearCallback(key)
    self.luaScheduler:unschedule(key)
    self.t_traceback[key] = nil
  end
end

function MiniUIScheduler:canPrintWarningLog(key)
  if not checkLuaSchedulerLog() then
    return false
  end
  local canPrintLog = true
  local interval = ns_version and ns_version.lua_scheduler_log_cfg and ns_version.lua_scheduler_log_cfg.same_print_interval or 3
  if self.t_traceback[key] then
    canPrintLog = interval < g_curtime - self.t_traceback[key].time
    if canPrintLog then
      self.t_traceback[key].time = g_curtime
    end
  end
  return canPrintLog
end

function MiniUIScheduler_response(key, dt)
  GetInst("MiniUIScheduler"):response(key, dt)
end

function MiniUIScheduler:response(key, dt)
  local canPrintLog = self:canPrintWarningLog(key)
  if canPrintLog then
    MiniLogWarning("MiniUIScheduler response runCallback begin key", key)
    MiniLogWarning("MiniUIScheduler", self.t_traceback[key].traceback)
  end
  self:runCallback(key, dt)
  if canPrintLog then
    MiniLogWarning("MiniUIScheduler response runCallback end", key)
  end
end
