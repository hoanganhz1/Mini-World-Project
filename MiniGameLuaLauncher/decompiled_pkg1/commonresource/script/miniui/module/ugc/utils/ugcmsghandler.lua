local UgcMsgHandler = Class("UgcMsgHandler")
local instance

function UgcMsgHandler:GetInst()
  if instance == nil then
    instance = ClassList.UgcMsgHandler.instance()
  end
  return instance
end

function UgcMsgHandler:Init()
  self.models = {}
  self.baseModelName = "UgcBaseModel"
  self.gameSetting = "gameSetting"
  self.ugcRank = "ugcRank"
  self.uiEdiotr = "uiEdiotr"
  self.gameUI = "gameUI"
  self.toolsBar = "toolsBar"
  self.aiEditor = "aiEditor"
  self.sceneTree = "sceneTree"
end

function UgcMsgHandler:GetGameSetting()
  return self:GetModel(self.gameSetting)
end

function UgcMsgHandler:ClearUpGameSetting()
  return self:ClearUp(self.gameSetting)
end

function UgcMsgHandler:GetRank()
  return self:GetModel(self.ugcRank)
end

function UgcMsgHandler:ClearUpRank()
  return self:ClearUp(self.ugcRank)
end

function UgcMsgHandler:GetToolsBar()
  return self:GetModel(self.toolsBar)
end

function UgcMsgHandler:ClearToolsBar()
  return self:ClearUp(self.toolsBar)
end

function UgcMsgHandler:GetUIEditor()
  return self:GetModel(self.uiEdiotr)
end

function UgcMsgHandler:ClearUIEditor()
  return self:ClearUp(self.uiEdiotr)
end

function UgcMsgHandler:GetAIEditor()
  return self:GetModel(self.aiEditor)
end

function UgcMsgHandler:ClearAIEditor()
  return self:ClearUp(self.aiEditor)
end

function UgcMsgHandler:GetSceneTree()
  return self:GetModel(self.sceneTree)
end

function UgcMsgHandler:ClearSceneTree()
  return self:ClearUp(self.sceneTree)
end

function UgcMsgHandler:GetGameUI()
  return self:GetModel(self.gameUI)
end

function UgcMsgHandler:ClearUpGameUI()
  return self:ClearUp(self.gameUI)
end

function UgcMsgHandler:InitHandlers(modelName)
  if not modelName then
    return
  end
  local model = {
    [self.gameSetting] = function()
    end
  }
  if model[modelName] then
    model[modelName]()
  end
end

function UgcMsgHandler:GetModel(modelName)
  if self.models[modelName] then
    return self.models[modelName]
  end
  self.models[modelName] = {
    eventFunc = {},
    handlers = {},
    dispatcher = function(model, eventName, ...)
      self:__dispatcherByModel(modelName, eventName, ...)
    end,
    delayDispatcher = function(model, eventName, ...)
      self:__delayDispatcherByModel(modelName, eventName, ...)
    end,
    regByEventTab = function(model, eventKeyAndCallBackTab)
      self:__regModelEventByEventTab(modelName, eventKeyAndCallBackTab)
    end,
    unregByEventTab = function(model, eventKeyAndCallBackTab)
      self:__unregModelByEventTab(modelName, eventKeyAndCallBackTab)
    end,
    print = function(model)
      self:_printModel(modelName)
    end
  }
  self:InitHandlers(modelName)
  MiniLog("UgcMsgHandler model open:", modelName)
  return self.models[modelName]
end

function UgcMsgHandler:ClearUp(modelName)
  if not modelName then
    for _, model in pairs(self.models) do
      for _, handler in pairs(model.handlers) do
        handler:OnExit()
      end
    end
    self.models = {}
  else
    local model = self.models[modelName] or {}
    for _, handler in pairs(model.handlers or {}) do
      handler:OnExit()
    end
    self.models[modelName] = nil
    MiniLog("UgcMsgHandler model close:", modelName)
  end
end

function UgcMsgHandler:__regEvent(modelName, eventName, callFunc)
  local model = self:GetModel(modelName)
  local tmpTab = model.eventFunc[eventName] or {}
  if tmpTab[callFunc] then
    return
  end
  tmpTab[callFunc] = true
  model.eventFunc[eventName] = tmpTab
end

function UgcMsgHandler:__unRegEvent(modelName, eventName, callFunc)
  local model = self:GetModel(modelName)
  if not model then
    return
  end
  local tmpTab = model.eventFunc[eventName] or {}
  tmpTab[callFunc] = nil
end

function UgcMsgHandler:__regModelEventByEventTab(modelName, eventKeyAndCallBackTab)
  for key, value in pairs(eventKeyAndCallBackTab or {}) do
    self:__regEvent(modelName, key, value)
  end
end

function UgcMsgHandler:__unregModelByEventTab(modelName, eventKeyAndCallBackTab)
  for key, value in pairs(eventKeyAndCallBackTab or {}) do
    self:__unRegEvent(modelName, key, value)
  end
end

function UgcMsgHandler:_printModel(modelName)
  local model = self:GetModel(modelName)
  if not model then
    MiniLog("not find theModel")
    return
  end
  local tmpTab = model.eventFunc or {}
  MiniLog("UgcMsgHandler Print Model=====>", modelName)
  local count = 0
  for eventName, callBacks in pairs(tmpTab) do
    local num = table.num_pairs(callBacks)
    count = count + num
    MiniLog("eventName", eventName, num)
  end
  MiniLog("UgcMsgHandler Print Model end", count)
end

function UgcMsgHandler:__dispatcherByModel(modelName, eventName, ...)
  if modelName == nil or eventName == nil then
    print("param is Error:", debug.traceback())
    return
  end
  if not self.models[modelName] then
    print("model not exist Error:", debug.traceback())
    return
  end
  local eventFunc = self.models[modelName].eventFunc
  local tarTab = eventFunc[eventName] or {}
  for callFunc, value in pairs(tarTab) do
    callFunc(eventName, ...)
  end
end

function UgcMsgHandler:__delayDispatcherByModel(modelName, eventName, ...)
  if modelName == nil or eventName == nil then
    print("param is Error:", debug.traceback())
    return
  end
  local a = {
    eventName,
    ...
  }
  threadpool:work(function()
    threadpool:wait(0)
    if not self.models[modelName] then
      print("model not exist Error:", debug.traceback())
      return
    end
    local eventFunc = self.models[modelName].eventFunc
    local tarTab = eventFunc[eventName] or {}
    for callFunc, value in pairs(tarTab) do
      callFunc(unpack(a))
    end
  end)
end

function UgcMsgHandler:regByEventTab(eventKeyAndCallBackTab)
  self:__regModelEventByEventTab(self.baseModelName, eventKeyAndCallBackTab)
end

function UgcMsgHandler:unregByEventTab(eventKeyAndCallBackTab)
  self:__unregModelByEventTab(self.baseModelName, eventKeyAndCallBackTab)
end

function UgcMsgHandler:dispatcher(eventName, ...)
  self:__dispatcherByModel(self.baseModelName, eventName, ...)
end

function UgcMsgHandler:delayDispatcher(eventName, ...)
  self:__delayDispatcherByModel(self.baseModelName, eventName, ...)
end
