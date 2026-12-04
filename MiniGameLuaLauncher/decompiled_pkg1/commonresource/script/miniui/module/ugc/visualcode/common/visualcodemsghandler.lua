local VisualCodeMsgHandler = Class("VisualCodeMsgHandler")
local instance

function VisualCodeMsgHandler:GetInst()
  if instance == nil then
    instance = ClassList.VisualCodeMsgHandler.instance()
  end
  return instance
end

function VisualCodeMsgHandler:Init()
  self.eventFunc = {}
  self.handlers = {}
end

function VisualCodeMsgHandler:InitHandlers()
  self:ClearUp()
  table.insert(self.handlers, ClassList.VisualCodeCommonMsg.new())
end

function VisualCodeMsgHandler:ClearUp()
  self.eventFunc = {}
  for _, handler in ipairs(self.handlers) do
    handler:OnExit()
  end
  self.handlers = {}
end

function VisualCodeMsgHandler:regEvent(eventName, callFunc)
  if not eventName or not callFunc then
    return
  end
  local tmpTab = self.eventFunc[eventName] or {}
  if tmpTab[callFunc] then
    return
  end
  tmpTab[callFunc] = true
  self.eventFunc[eventName] = tmpTab
end

function VisualCodeMsgHandler:unRegEvent(eventName, callFunc)
  if not eventName or not callFunc then
    return
  end
  local tmpTab = self.eventFunc[eventName] or {}
  tmpTab[callFunc] = nil
end

function VisualCodeMsgHandler:regByEventTab(eventKeyAndCallBackTab)
  for key, value in pairs(eventKeyAndCallBackTab or {}) do
    self:regEvent(key, value)
  end
end

function VisualCodeMsgHandler:unregByEventTab(eventKeyAndCallBackTab)
  for key, value in pairs(eventKeyAndCallBackTab or {}) do
    self:unRegEvent(key, value)
  end
end

function VisualCodeMsgHandler:dispatcher(eventName, ...)
  if eventName == nil then
    print("event is nil,", debug.traceback())
    return
  end
  local tarTab = self.eventFunc[eventName] or {}
  for callFunc, value in pairs(tarTab) do
    callFunc(eventName, ...)
  end
end

function VisualCodeMsgHandler:delayDispatcher(eventName, ...)
  if eventName == nil then
    print("event is nil,", debug.traceback())
    return
  end
  local a = {
    eventName,
    ...
  }
  threadpool:work(function()
    threadpool:wait(0)
    local tarTab = self.eventFunc[eventName] or {}
    for callFunc, value in pairs(tarTab) do
      callFunc(unpack(a))
    end
  end)
end
