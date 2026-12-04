local MiniUIEventDispatcher = Class("MiniUIEventDispatcher", ClassList.MiniUIFunction)
local instance

function MiniUIEventDispatcher:GetInst()
  instance = instance or ClassList.MiniUIEventDispatcher.instance()
  return instance
end

function MiniUIEventDispatcher:Init()
  self.luaComponents = GetInst("MiniUISceneMgr"):getLuaSupport():GetLuaEventDispatcher()
  self.key2Type = {}
end

function MiniUIEventDispatcher:addEventListener(obj, uiEventType, callback, playEffectSound)
  uiEventType = uiEventType or UIEventType_Click
  if not obj then
    return
  end
  local newindex = self:newCount()
  local key = newindex
  self.key2Type[key] = uiEventType
  if playEffectSound then
    local function newCallback(...)
      GetMusicManager():PlaySound2D("sounds/ui/button/button_click.ogg", 1)
      
      callback(...)
    end
    
    self:setCallback(key, newCallback)
  else
    self:setCallback(key, callback)
  end
  self.luaComponents:addEventListener(obj, key, uiEventType)
  return key
end

function MiniUIEventDispatcher:removeEventListener(obj, key)
  if obj and self:checkCallback(key) then
    self:clearCallback(key)
    self.luaComponents:removeEventListener(obj, key, self.key2Type[key])
    self.key2Type[key] = nil
  end
end

function MiniUIEventDispatcher_response(obj, key, context)
  GetInst("MiniUIEventDispatcher"):response(obj, key, context)
end

function MiniUIEventDispatcher:response(obj, key, context)
  GetInst("ReportGameLuaErrManager"):TryCatchErrAndReport(function()
    self:runCallback(key, obj, context)
  end)
end

function MiniUIEventDispatcher:addGameEventListener(obj, gameEventName, callback)
  gameEventName = gameEventName or ""
  if not obj then
    return
  end
  local newindex = self:newCount()
  local key = newindex
  self.key2Type[key] = gameEventName
  self:setCallback(key, callback)
  self.luaComponents:addGameEventListener(obj, key, gameEventName)
  return key
end

function MiniUIEventDispatcher:addEventListenerWithCaller(obj, uiEventType, callback, caller)
  local function invokeFunc(...)
    callback(caller, ...)
  end
  
  return self:addEventListener(obj, uiEventType, invokeFunc)
end

function MiniUIEventDispatcher:removeGameEventListener(obj, key)
  if obj and self:checkCallback(key) then
    self:clearCallback(key)
    self.luaComponents:removeGameEventListener(obj, key, self.key2Type[key])
    self.key2Type[key] = nil
  end
end

function MiniUIEventDispatcher_responseGameEvent(obj, key, eventName)
  GetInst("MiniUIEventDispatcher"):responseGameEvent(obj, key, eventName)
end

function MiniUIEventDispatcher:responseGameEvent(obj, key, eventName)
  self:runCallback(key, obj, eventName)
end

function MiniUIEventDispatcher:hasGameEventListener(obj, eventType)
  if not obj then
    return false
  end
  return self.luaComponents:hasEventListener(obj, eventType)
end
