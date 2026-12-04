local TerrainEditEventHandler = Class("TerrainEditEventHandler")
local instance

function TerrainEditEventHandler:GetInst()
  if instance == nil then
    instance = ClassList.TerrainEditEventHandler.instance()
  end
  return instance
end

function TerrainEditEventHandler:Init()
  self.eventFunc = {}
  self.handlers = {}
  self:InitHandlers()
end

function TerrainEditEventHandler:InitHandlers()
  self:regByEventTab(self:GetEvents())
end

function TerrainEditEventHandler:ClearUp()
  self.eventFunc = {}
  for _, handler in ipairs(self.handlers) do
    handler:OnExit()
  end
  self.handlers = {}
end

function TerrainEditEventHandler:GetEvents()
  local events = {}
  return events
end

function TerrainEditEventHandler:regEvent(eventName, callFunc)
  local tmpTab = self.eventFunc[eventName] or {}
  for _, value in ipairs(tmpTab) do
    if value == callFunc then
      return
    end
  end
  table.insert(tmpTab, callFunc)
  self.eventFunc[eventName] = tmpTab
end

function TerrainEditEventHandler:unRegEvent(eventName, callFunc)
  local tmpTab = self.eventFunc[eventName] or {}
  for index, value in ipairs(tmpTab) do
    if value == callFunc then
      table.remove(tmpTab, index)
      break
    end
  end
end

function TerrainEditEventHandler:regByEventTab(eventKeyAndCallBackTab)
  for key, value in pairs(eventKeyAndCallBackTab or {}) do
    self:regEvent(key, value)
  end
end

function TerrainEditEventHandler:unregByEventTab(eventKeyAndCallBackTab)
  for key, value in pairs(eventKeyAndCallBackTab or {}) do
    self:unRegEvent(key, value)
  end
end

function TerrainEditEventHandler:dispatcher(eventName, ...)
  if eventName == nil then
    print("event is nil,", debug.traceback())
    return
  end
  local tarTab = self.eventFunc[eventName] or {}
  for _, callFunc in ipairs(tarTab) do
    callFunc(eventName, ...)
  end
end

function TerrainEditEventHandler:delayDispatcher(eventName, ...)
  if eventName == nil then
    print("event is nil,", debug.traceback())
    return
  end
  local a = {
    ...
  }
  threadpool:work(function()
    threadpool:wait(0)
    local tarTab = self.eventFunc[eventName] or {}
    for _, callFunc in ipairs(tarTab) do
      callFunc(eventName, a[1], a[2], a[3], a[4], a[5])
    end
  end)
end
