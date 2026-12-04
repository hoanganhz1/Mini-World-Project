if not SandboxClass then
  assert(false)
  return
end
local SandboxLuaDispatcherMgr = SandboxClass:Class("SandboxLuaDispatcherMgr")

function SandboxLuaDispatcherMgr:constructor()
end

local function GetEventMgr(sandboxobj)
  if sandboxobj then
    return sandboxobj:Event()
  else
    return SandboxLua.core:GetManagers():GetEventDispatcherMgr()
  end
end

function SandboxLuaDispatcherMgr:CreateEvent(sandboxobj, eventname)
  local eventMgr = SandboxLua.core:GetEventMgr(sandboxobj)
  eventMgr:CreateEventDispatcher(eventname)
end

function SandboxLuaDispatcherMgr:DestroyEvent(sandboxobj, eventname)
  local eventMgr = SandboxLua.core:GetEventMgr(sandboxobj)
  return eventMgr:DestroyEventDispatcher(eventname)
end

function SandboxLuaDispatcherMgr:DestroyAllEvent(sandboxobj)
  local eventMgr = SandboxLua.core:GetEventMgr(sandboxobj)
  eventMgr:DestroyAllDispatchers()
end

function SandboxLuaDispatcherMgr:SubscribeEvent(sandboxobj, eventname, listenobj, callbackFunction, callbackName)
  if type(listenobj) == "function" then
    callbackName = callbackFunction
    callbackFunction = listenobj
    listenobj = nil
  end
  local callback = SandboxLua.scheduler:CreateLuaScheduler(listenobj, callbackFunction, callbackName, eventname)
  if callback:IsValid() then
    local eventMgr = SandboxLua.core:GetEventMgr(sandboxobj)
    local ret = eventMgr:Subscribe(eventname, callback)
    if ret then
      print("SubscribeEvent:", eventname)
      return callback
    end
  end
end

function SandboxLuaDispatcherMgr:UnsubscribeEvent(sandboxobj, eventname, callback)
  if callback == nil then
    return false
  end
  local eventMgr = SandboxLua.core:GetEventMgr(sandboxobj)
  return eventMgr:Unsubscribe(eventname, callback)
end

function SandboxLuaDispatcherMgr:Emit(sandboxobj, eventname, context)
  local eventMgr = SandboxLua.core:GetEventMgr(sandboxobj)
  local result = eventMgr:Emit(eventname, context)
  return result
end
