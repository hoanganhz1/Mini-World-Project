local UIStageCustomEventMgr = SandboxClass:Class("UIStageCustomEventMgr")

function UIStageCustomEventMgr:constructor()
  self.eventArray = {}
end

function UIStageCustomEventMgr:destructor()
  for key, value in pairs(self.eventArray) do
    if value.callbackHandle then
      SandboxLua.eventDispatcher:UnsubscribeEvent(UIStageObj, key, value.callbackHandle)
    end
  end
  self.eventArray = nil
end

function UIStageCustomEventMgr:RegisterEvent(eventName, object)
  if not UIStageObj then
    Log("UIStageCustomEventMgr:RegisterEvent(eventName, object) --- error: UIStageObj is nil")
    return
  end
  if not self.eventArray[eventName] then
    SandboxLua.eventDispatcher:CreateEvent(UIStageObj, eventName)
    self.eventArray[eventName] = {}
    self.eventArray[eventName].objectArray = {}
    if eventName ~= "FrameUpdate" then
      self.eventArray[eventName].callbackHandle = SandboxLua.eventDispatcher:SubscribeEvent(UIStageObj, eventName, function(context)
        self:onCustomEvent(eventName, context)
      end)
    end
  end
  table.insert(self.eventArray[eventName].objectArray, object)
end

function UIStageCustomEventMgr:UnregisterEvent(eventName, object)
  if self.eventArray[eventName] then
    for i = #self.eventArray[eventName].objectArray, 1, -1 do
      if object == self.eventArray[eventName].objectArray[i] then
        table.remove(self.eventArray[eventName].objectArray, i)
      end
    end
  end
end

function UIStageCustomEventMgr:UnregisterAllEventOf(object)
  for eventName, _ in pairs(self.eventArray) do
    self:UnregisterEvent(eventName, object)
  end
end

function UIStageCustomEventMgr:onCustomEvent(eventName, context)
  if self.eventArray[eventName] then
    for _, object in ipairs(self.eventArray[eventName].objectArray) do
      if object.onCustomEvent then
        object:onCustomEvent(eventName, context)
      end
    end
  end
end

function UIStageCustomEventMgr:onFrameUpdateCustomEvent(deltatime)
  if self.eventArray.FrameUpdate then
    for _, object in ipairs(self.eventArray.FrameUpdate.objectArray) do
      if object.onFrameUpdate then
        object:onFrameUpdate(deltatime)
      end
    end
  end
end

_G.UIStageCustomEventMgr = UIStageCustomEventMgr:new()
