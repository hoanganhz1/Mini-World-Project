if not SandboxClass then
  assert(false)
  return
end
local SandboxLuaSchedulerMgr = SandboxClass:Class("SandboxLuaSchedulerMgr")

function SandboxLuaSchedulerMgr:constructor()
  self.nextLuaSchedulerHandle = 1
  self.pool = {}
  self.autoreleasePool = {}
end

function SandboxLuaSchedulerMgr:NewLuaSchedulerHandle()
  local newHandle = self.nextLuaSchedulerHandle
  self.nextLuaSchedulerHandle = self.nextLuaSchedulerHandle + 1
  return newHandle
end

function SandboxLuaSchedulerMgr:NewLuaScheduler(luafunction, eventname)
  local newHandle = self:NewLuaSchedulerHandle()
  self.autoreleasePool[newHandle] = {luafunction = luafunction, eventname = eventname}
  return newHandle
end

function SandboxLuaSchedulerMgr:AutoreleaseLuaSchedulers()
  self.autoreleasePool = {}
end

function SandboxLuaSchedulerMgr:RegisterScheduler(luaschedulerHandle)
  local ins = self.pool[luaschedulerHandle]
  if ins then
    ins.refCount = ins.refCount + 1
    return
  end
  local func = self.autoreleasePool[luaschedulerHandle]
  if func then
    self.pool[luaschedulerHandle] = {
      func = func.luafunction,
      eventname = func.eventname,
      refCount = 1
    }
    self.autoreleasePool[luaschedulerHandle] = nil
  end
end

function SandboxLuaSchedulerMgr:UnregisterScheduler(luaschedulerHandle)
  local ins = self.pool[luaschedulerHandle]
  if ins then
    ins.refCount = ins.refCount - 1
    if ins.refCount <= 0 then
      self.autoreleasePool[luaschedulerHandle] = {
        luafunction = ins.func,
        eventname = ins.eventname
      }
      self.pool[luaschedulerHandle] = nil
    end
  end
end

function SandboxLuaSchedulerMgr:Check(luaschedulerHandle)
  return self.pool[luaschedulerHandle] and true or false
end

local function fillParam2Result1(result, k, v)
  if not v or type(k) ~= "string" then
    return nil
  end
  local valuetype = type(v)
  if valuetype == "boolean" then
    result:SetData_Bool(k, v)
  elseif valuetype == "number" then
    result:SetData_Number(k, v)
  elseif valuetype == "string" then
    result:SetData_String(k, v)
  elseif valuetype == "userdata" then
    local usertype = tolua.type(v)
    if usertype then
      result:SetData_Userdata(usertype, k, v)
    end
  end
end

local function fillParam2Result2(result, v)
  if not v then
    return nil
  end
  local valuetype = type(v)
  if valuetype == "boolean" then
    result:SetData_Bool(v)
  elseif valuetype == "number" then
    result:SetData_Number(v)
  elseif valuetype == "string" then
    result:SetData_String(v)
  elseif valuetype == "userdata" then
    local usertype = tolua.type(v)
    if usertype then
      result:SetData_Userdata(usertype, v)
    end
  end
end

local function transParam2Result(success, value)
  local result = MNSandbox.SandboxResult(nil, success)
  if type(value) == "table" then
    for k, v in pairs(value) do
      fillParam2Result1(result, k, v)
    end
  else
    fillParam2Result2(result, value)
  end
  return result
end

SandboxLuaSchedulerMgr.t_printEvnetName = {}

function SandboxLuaSchedulerMgr:canPrintLog(eventname)
  if not checkLuaSchedulerLog() then
    return false
  end
  local canPrintLog = true
  local interval = ns_version and ns_version.lua_scheduler_log_cfg and ns_version.lua_scheduler_log_cfg.same_print_interval or 3
  local curtime = g_curtime
  if self.t_printEvnetName[eventname] then
    canPrintLog = interval < curtime - self.t_printEvnetName[eventname]
    if canPrintLog then
      self.t_printEvnetName[eventname] = curtime
    end
  else
    self.t_printEvnetName[eventname] = curtime
  end
  return canPrintLog
end

function SandboxLuaSchedulerMgr:Invoke(luaschedulerHandle, context)
  local luaContext = MNSandbox.SandboxContext(context)
  local ins = self.pool[luaschedulerHandle]
  local func = ins and ins.func
  if func then
    local canPrint = self:canPrintLog(ins.eventname)
    if ins.eventname and canPrint then
      MiniLogWarning("SandboxLuaSchedulerMgr Invoke callback begin", ins.eventname)
    end
    local rets = {
      func(luaContext)
    }
    if ins.eventname and canPrint then
      MiniLogWarning("SandboxLuaSchedulerMgr Invoke callback end", ins.eventname)
    end
    local retlen = #rets
    local success = true
    local param
    if retlen == 0 then
    elseif retlen == 1 then
      local value1 = rets[1]
      local value1type = type(value1)
      if value1type == "userdata" and tolua.type(rets[1]) == "MNSandbox::SandboxResult" then
        return value1
      elseif value1type == "boolean" then
        success = value1
      else
        success = true
        param = value1
      end
    else
      local value1 = rets[1]
      local value2 = rets[2]
      local value1type = type(value1)
      if value1type == "userdata" and tolua.type(rets[1]) == "MNSandbox::SandboxResult" then
        return value1
      elseif value1type == "boolean" then
        success = value1
      else
        success = value1 ~= false
      end
      param = value2
    end
    return transParam2Result(success, param)
  end
  return MNSandbox.SandboxResult(nil, false)
end

function SandboxLuaSchedulerMgr:CreateLuaScheduler(object, luafunction, name, eventname)
  local schedulerMgr = SandboxLua.core:GetSchedulerMgr(object)
  local luaschedulerHandle = self:NewLuaScheduler(luafunction, eventname)
  local callback = schedulerMgr:CreateScheduler(luaschedulerHandle, name)
  return callback
end

function SandboxLuaSchedulerMgr:DestroyLuaScheduler(object, name)
  local schedulerMgr = SandboxLua.core:GetSchedulerMgr(object)
  local callback = schedulerMgr:GetCallback(name)
  if callback:IsValid() then
    schedulerMgr:DestroyScheduler(callback)
  end
end
