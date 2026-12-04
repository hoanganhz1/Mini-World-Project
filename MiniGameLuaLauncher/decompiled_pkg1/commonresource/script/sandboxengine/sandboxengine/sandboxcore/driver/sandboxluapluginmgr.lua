if not SandboxClass then
  assert(false)
  return
end
local SandboxLuaPluginMgr = SandboxClass:Class("SandboxLuaPluginMgr")

function SandboxLuaPluginMgr:constructor()
  self.nextHandle = 1
  self.invalidHandle = 0
end

function SandboxLuaPluginMgr:NewLuaCodeHandle()
  local newhandle = self.nextHandle
  self.nextHandle = self.nextHandle + 1
  return newhandle
end

function SandboxLuaPluginMgr:LoadFile(filepath)
  local ret = SandboxLua.core:GetLuaDirector():LoadLuaFile(filepath)
  if not ret then
    SandboxLua.core:ErrorLog("LOAD LUA FILE ERROR! filepath = " .. tostring(filepath))
    return nil
  end
  return SandboxLua.filecaches[filepath]
end

function SandboxLuaPluginMgr:LoadScript(luascript)
  local ok, func = pcall(loadstring, luascript)
  if not ok then
    SandboxLua.core:ErrorLog("LOAD LUA SCRIPT ERROR! luascript = " .. string.sub(luascript, 0, 10) .. ", errorcode = " .. tostring(func))
    return nil
  end
  return func
end

local function createEvent(object, eventname, eventparam)
  SandboxLua.eventDispatcher:CreateEvent(object, eventname)
end

local function regEvent(object, eventname, callbackFunction)
  if type(eventname) == "string" and type(callbackFunction) == "function" then
    SandboxLua.eventDispatcher:SubscribeEvent(object, eventname, object, callbackFunction)
  else
    SandboxLua.core:ErrorLog("event reg params is invalid! key=" .. tostring(eventname) .. ", type(value)=" .. type(callbackFunction))
  end
end

local function addMethod(object, methodname, val)
  local fullname = "SetModule" .. methodname
  for k, _ in pairs(val) do
    local func = object[fullname]
    if func then
      func(object, k)
    else
      SandboxLua.core:ErrorLog("script addMethod FAILED! methodname=" .. tostring(methodname) .. ", obj type=" .. tolua.type(object))
    end
  end
end

function SandboxLuaPluginMgr:Bind(object, codefunc, inherit)
  local globalGt = _G
  local localGt = object and SandboxLua.core:GetLocalGt(object) or {}
  
  local function loadSuper(super, scriptFile, protectedParam)
    local superinherit = {myself = super, protectedParam = protectedParam}
    self:BindLuaFile(object, scriptFile, superinherit)
  end
  
  local protectedParam = inherit and inherit.protectedParam or {}
  local scriptDatas = inherit and inherit.myself or SandboxLua.core:GetObjScriptDatas(object, {
    this = object,
    UseEvent = {},
    Event = {},
    Method = {}
  })
  local super = {
    UseEvent = {},
    Event = {},
    Method = {}
  }
  local scriptapi = {
    this = object,
    UseEvent = scriptDatas.UseEvent,
    Event = scriptDatas.Event,
    Method = setmetatable({}, {
      __index = function(_, key)
        local methods = scriptDatas.Method[key] or {}
        scriptDatas.Method[key] = methods
        return setmetatable({}, {
          __index = function(_, key2)
            return methods[key2]
          end,
          __newindex = function(_, key2, val)
            methods[key2] = val
          end
        })
      end,
      __newindex = function(_, key, val)
        local methods = scriptDatas.Method[key] or {}
        scriptDatas.Method[key] = methods
        methods[""] = val
      end
    }),
    Emit = function(...)
      SandboxLua.eventDispatcher:Emit(object, ...)
    end
  }
  setmetatable(scriptapi, {
    __index = function(_, key)
      if key == "Super" then
        return super
      end
    end,
    __newindex = function(_, key, value)
      if key == "Super" then
        if type(value) == "string" then
          loadSuper(super, value, protectedParam)
          scriptDatas.super = super
        else
          SandboxLua:ErrorLog("load file failed! Super path = " .. tostring(value))
        end
      end
    end
  })
  local api = {
    script = scriptapi,
    _G = setmetatable({}, {
      __index = function(_, k)
        local v = localGt[k]
        if v ~= nil then
          return v
        end
        return globalGt[k]
      end,
      __newindex = function(_, k, v)
        localGt[k] = v
      end
    })
  }
  local scriptGt = setmetatable({}, {
    __index = function(t, key)
      local apiv = api[key]
      if apiv then
        return apiv
      end
      local v = protectedParam[key]
      if v ~= nil then
        return v
      end
      local v2 = localGt[key]
      if v2 ~= nil then
        return v2
      end
      return globalGt[key]
    end,
    __newindex = function(t, key, value)
      if api[key] then
        return
      end
      protectedParam[key] = value
    end
  })
  setfenv(codefunc, scriptGt)
  local ok, errorlog = pcall(codefunc)
  if not ok then
    SandboxLua.core:ErrorLog("load failed! " .. tostring(errorlog))
    return false
  end
  
  local function useEventForSelf(eventContainer, callback, usedData)
    usedData = usedData or {}
    local selfData = scriptDatas[eventContainer]
    for k, v in pairs(selfData) do
      if not usedData[k] then
        usedData[k] = true
        callback(object, k, v)
      end
    end
    local mysuper = scriptDatas.super
    while mysuper do
      local superData = mysuper[eventContainer]
      for k, v in pairs(superData) do
        if not usedData[k] then
          usedData[k] = true
          callback(object, k, v)
        end
      end
      mysuper = mysuper.super
    end
  end
  
  if not inherit then
    local usedCreateEvent = {}
    useEventForSelf("UseEvent", createEvent, usedCreateEvent)
    useEventForSelf("Event", createEvent, usedCreateEvent)
    useEventForSelf("Event", regEvent)
    useEventForSelf("Method", addMethod)
  end
  return true
end

function SandboxLuaPluginMgr:BindLuaCode(object, luacode)
  local func = self:LoadScript(luacode)
  if not func then
    return false
  end
  return self:Bind(object, func)
end

function SandboxLuaPluginMgr:BindLuaFile(object, luafile, ...)
  local func = self:LoadFile(luafile)
  if not func then
    return false
  end
  return self:Bind(object, func, ...)
end

function SandboxLuaPluginMgr:BindFunction(object, scriptFunction)
  return self:Bind(object, scriptFunction)
end

function SandboxLuaPluginMgr:ExecMethod(object, methodname, key, ...)
  key = key or ""
  local scriptData = SandboxLua.core:GetObjScriptDatas(object)
  local this = scriptData and scriptData.this
  local methods = scriptData and scriptData.Method
  local method = methods and methods[methodname]
  local func = method and method[key]
  if this and func then
    return func(this, ...)
  end
end
