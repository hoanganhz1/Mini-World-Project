local SceneEditorMsgHandler = Class("SceneEditorMsgHandler")
local instance

function SceneEditorMsgHandler:GetInst()
  if instance == nil then
    instance = ClassList.SceneEditorMsgHandler.instance()
  end
  return instance
end

function SceneEditorMsgHandler:Init()
  self.eventFunc = {}
  self.handlers = {}
end

function SceneEditorMsgHandler:InitHandlers()
  table.insert(self.handlers, ClassList.SceneEditorCommonMsg.new())
  table.insert(self.handlers, ClassList.SceneEditorTreeNodeMsg.new())
  table.insert(self.handlers, ClassList.SceneEditorCmdMsg.new())
  table.insert(self.handlers, ClassList.SceneEditorInpectorMsg.new())
  table.insert(self.handlers, ClassList.SceneEditorObjOperateMsg.new())
end

function SceneEditorMsgHandler:ClearUp()
  self.eventFunc = {}
  for _, handler in ipairs(self.handlers) do
    handler:OnExit()
  end
  self.handlers = {}
end

function SceneEditorMsgHandler:regEvent(eventName, callFunc)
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

function SceneEditorMsgHandler:unRegEvent(eventName, callFunc)
  if not eventName or not callFunc then
    return
  end
  local tmpTab = self.eventFunc[eventName] or {}
  tmpTab[callFunc] = nil
end

function SceneEditorMsgHandler:regByEventTab(eventKeyAndCallBackTab)
  if not UGCModeMgr or not UGCModeMgr:IsEditing() then
    return
  end
  for key, value in pairs(eventKeyAndCallBackTab or {}) do
    self:regEvent(key, value)
  end
end

function SceneEditorMsgHandler:unregByEventTab(eventKeyAndCallBackTab)
  for key, value in pairs(eventKeyAndCallBackTab or {}) do
    self:unRegEvent(key, value)
  end
end

function SceneEditorMsgHandler:dispatcher(eventName, ...)
  if eventName == nil then
    print("event is nil,", debug.traceback())
    return
  end
  local tarTab = self.eventFunc[eventName] or {}
  for callFunc, value in pairs(tarTab) do
    callFunc(eventName, ...)
  end
end

function SceneEditorMsgHandler:delayDispatcher(eventName, ...)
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
