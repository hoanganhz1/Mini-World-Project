local UGCSelectorMsgHandler = Class("UGCSelectorMsgHandler")
local instance

function UGCSelectorMsgHandler:GetInst()
  if instance == nil then
    instance = ClassList.UGCSelectorMsgHandler.instance()
  end
  return instance
end

function UGCSelectorMsgHandler:Init()
  self.eventFunc = {}
  self.handlers = {}
end

function UGCSelectorMsgHandler:InitHandlers()
  self:ClearUp()
end

function UGCSelectorMsgHandler:ClearUp()
  self.eventFunc = {}
  for _, handler in ipairs(self.handlers) do
    handler:OnExit()
  end
  self.handlers = {}
end

function UGCSelectorMsgHandler:regEvent(eventName, callFunc)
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

function UGCSelectorMsgHandler:unRegEvent(eventName, callFunc)
  if not eventName or not callFunc then
    return
  end
  local tmpTab = self.eventFunc[eventName] or {}
  tmpTab[callFunc] = nil
end

function UGCSelectorMsgHandler:regByEventTab(eventKeyAndCallBackTab)
  for key, value in pairs(eventKeyAndCallBackTab or {}) do
    self:regEvent(key, value)
  end
end

function UGCSelectorMsgHandler:unregByEventTab(eventKeyAndCallBackTab)
  for key, value in pairs(eventKeyAndCallBackTab or {}) do
    self:unRegEvent(key, value)
  end
end

function UGCSelectorMsgHandler:dispatcher(eventName, ...)
  if eventName == nil then
    print("event is nil,", debug.traceback())
    return
  end
  local tarTab = self.eventFunc[eventName] or {}
  for callFunc, value in pairs(tarTab) do
    callFunc(eventName, ...)
  end
end

function UGCSelectorMsgHandler:delayDispatcher(eventName, ...)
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
