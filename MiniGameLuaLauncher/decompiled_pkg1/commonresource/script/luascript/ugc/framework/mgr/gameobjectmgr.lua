local GameObjectMgr = UGCClass("GameObjectMgr")
local instance

function GameObjectMgr:GetInst()
  if not instance then
    instance = UGCClassList.GameObjectMgr.instance()
  end
  return instance
end

function GameObjectMgr:Init()
  self:OnInit()
end

local IsUpdate = false

function GameObjectMgr:OnInit()
  self.gameObjects = {}
  self.gameObjectsTmp = {}
  self.invalidGameObjectsList = {}
  self.updateList = {}
  self.tickList = {}
  self.eventList = {}
  self.eventTriggerList = {}
  self.regCustomEventRecord = {}
  self.regSysEventRecord = {}
  self.editorUpdateList = {}
  self.startList = {}
  self.triggerEventEnum = {}
  if TriggerEvent then
    for key, value in pairs(TriggerEvent) do
      self.triggerEventEnum[value] = key
    end
  end
  self.isCanRunComponent = false
  IsUpdate = true
  UGCGetInst("ScriptEnvMgr"):OnInit()
  UGCGetInst("ComponentsMgr"):OnInit()
  UGCGetInst("RuleMgr"):OnInit()
  local ret, seconds, microseconds = CommonUtil:gettimeofday(0, 0)
  local msec = seconds * 1000 + microseconds / 1000
  local now = msec
  threadpool:work(function()
    while IsUpdate do
      ret, seconds, microseconds = CommonUtil:gettimeofday(0, 0)
      msec = seconds * 1000 + microseconds / 1000
      self:OnUpdate((msec - now) / 1000)
      now = msec
      threadpool:wait(0)
    end
  end)
end

function GameObjectMgr:OnEnterWorld()
  if WorldMgr then
    local mode = WorldMgr:getGameMode()
    if mode == WorldType.OWTYPE_GAMEMAKER then
      self.isCanRunComponent = false
      return
    end
  end
  self.isCanRunComponent = true
end

function GameObjectMgr:OnLeaveWorld()
  self:OnClear()
end

function GameObjectMgr:ToRunMode()
  UGCGetInst("ScriptEnvMgr"):ToRunMode()
  self.isCanRunComponent = true
  self.editorUpdateList = {}
  self.startList = {}
  if self.gameObjects then
    for key, gameObj in pairs(self.gameObjects) do
      gameObj:ToRunMode()
    end
  end
end

function GameObjectMgr:OnClear()
  self.tickTimeMs = nil
  self:DestroyAllGameObjectNode()
  self.gameObjects = {}
  self.gameObjectsTmp = {}
  self.updateList = {}
  self.tickList = {}
  self.startList = {}
  self.eventList = {}
  self.eventTriggerList = {}
  self.regSysEventRecord = {}
  self.regCustomEventRecord = {}
  self.invalidGameObjectsList = {}
  self.editorUpdateList = {}
  UGCGetInst("ScriptEnvMgr"):OnClear()
  UGCGetInst("ComponentsMgr"):OnClear()
end

function GameObjectMgr:OnQuitWorld()
  self:DestroyAllGameObjectNode()
  self.gameObjects = nil
  self.gameObjectsTmp = nil
  self.updateList = nil
  self.editorUpdateList = nil
  self.tickList = nil
  self.eventList = nil
  self.eventTriggerList = nil
  self.regSysEventRecord = nil
  self.regCustomEventRecord = nil
  self.triggerEventEnum = nil
  self.invalidGameObjectsList = nil
  self.startList = nil
  IsUpdate = false
  instance = nil
  UGCGetInst("RuleMgr"):OnDestroy()
  UGCGetInst("ComponentsMgr"):OnDestroy()
  UGCGetInst("ScriptEnvMgr"):OnDestroy()
end

function GameObjectMgr:DestroyAllGameObjectNode()
  if self.gameObjects then
    for _, obj in pairs(self.gameObjects) do
      obj:ClearCore()
    end
  end
end

function GameObjectMgr:OnUpdate(dt)
  self:DestroyVailGameObjectList()
  if self.isCanRunComponent then
    if self.startList and #self.startList > 0 then
      for i = 1, #self.startList do
        if self.startList[i]:IsValid() then
          self.startList[i]:StartAllComponent()
        end
      end
      self.startList = {}
    end
    if self.updateList then
      local list = self.updateList
      for i = 1, #list do
        list[i]:OnUpdate(dt)
      end
    end
  elseif self.editorUpdateList then
    local list = self.editorUpdateList
    for i = #list, 1, -1 do
      if list[i].obj:IsValid() and list[i].cmp:IsValid() then
        if list[i].cmp.OnEditUpdate then
          list[i].cmp:OnEditUpdate(dt)
        end
      else
        table.remove(list, i)
      end
    end
  end
end

function GameObjectMgr:OnTick(sec)
  if self.isCanRunComponent then
    if self.tickTimeMs == nil then
      self.tickTimeMs = sec - 50
    end
    local detatime = (sec - self.tickTimeMs) / 1000
    self.tickTimeMs = sec
    if self.tickList then
      local list = self.tickList
      for i = 1, #list do
        list[i]:OnTick(detatime)
      end
    end
  end
end

function GameObjectMgr:AddEditUpdate(obj, cmp)
  if obj and cmp and cmp.OnEditUpdate and self.editorUpdateList then
    table.insert(self.editorUpdateList, {obj = obj, cmp = cmp})
  end
end

function GameObjectMgr:RemoveEditUpdate(cmp)
  if self.editorUpdateList and cmp then
    for i = 1, #self.editorUpdateList do
      if self.editorUpdateList[i].cmp == cmp then
        table.remove(self.editorUpdateList, i)
        break
      end
    end
  end
end

function GameObjectMgr:IsTriggerEvent(eventType)
  if self.triggerEventEnum[eventType] then
    return true
  end
  return false
end

local function handlerData(obj, method, data)
  return function(...)
    return method(obj, data, ...)
  end
end

function GameObjectMgr:RegTriggerEvent(eventType, obj)
  if not self.eventTriggerList then
    return
  end
  local events = self.eventTriggerList[eventType]
  if not events then
    events = {}
    self.eventTriggerList[eventType] = events
  end
  table.insert(events, obj)
  if WorldMgr then
    local mode = WorldMgr:getGameMode()
    if mode == WorldType.OWTYPE_GAMEMAKER_RUN and self:IsTriggerEvent(eventType) and _G.GameVM and _G.GameVM.ScriptSupportEvent and not self.regSysEventRecord[eventType] then
      self.regSysEventRecord[eventType] = _G.GameVM.ScriptSupportEvent:addDynamicEvent(eventType, {
        callback = handlerData(self, self.OnTriggerEvent, eventType)
      })
    end
  end
end

function GameObjectMgr:RegCustomEvent(eventType, obj)
  if not self.eventList or not eventType then
    return
  end
  local events = self.eventList[eventType]
  if not events then
    events = {}
    self.eventList[eventType] = events
  end
  table.insert(events, obj)
  if not self.regCustomEventRecord[eventType] and GameVM and GameVM.Trigger and GameVM.Trigger.VCCommon then
    self.regCustomEventRecord[eventType] = true
    GameVM.ScriptSupportEvent:addBoardCustomEventFunc(tostring(eventType), handlerData(self, self.OnCustomEvent, eventType))
  end
end

function GameObjectMgr:OnTriggerEvent(eventType, ...)
  local events = self.eventTriggerList[eventType]
  if events then
    for i = 1, #events do
      events[i]:ReceiveTriggerEvent(eventType, ...)
    end
  end
end

function GameObjectMgr:OnCustomEvent(eventType, param)
  local events = self.eventList[eventType]
  if events then
    local curEventParam, customEventParams
    if param and param.customdata then
      local customMsgdata = json2table(param.customdata)
      curEventParam = customMsgdata.curparams or {}
      customEventParams = customMsgdata.CustomEventParams or {}
    end
    for i = 1, #events do
      events[i]:ReceiveEvent(eventType, curEventParam, customEventParams)
    end
  end
end

function GameObjectMgr:PushEvent(eventType, ...)
  if GameVM and GameVM.Trigger and GameVM.Trigger.VCCommon then
    GameVM.Trigger.VCCommon:dispatchCustomEvent(tostring(eventType), ...)
  end
end

function GameObjectMgr:PushEventAsync(eventType, ...)
  if GameVM and GameVM.Trigger and GameVM.Trigger.VCCommon then
    GameVM.Trigger.VCCommon:dispatchCustomEventAsync(tostring(eventType), ...)
  end
end

function GameObjectMgr:RemoveObjEvents(obj)
  if self.eventList then
    local lists = {
      self.eventList,
      self.eventTriggerList
    }
    for i = 1, #lists do
      if lists[i] then
        for e, elist in pairs(lists[i]) do
          for n = 1, #elist do
            if elist[n] == obj then
              table.remove(elist, n)
              break
            end
          end
        end
      end
    end
  end
end

function GameObjectMgr:OnGameObjectCreate(scriptComponet)
  if not scriptComponet then
    return
  end
  local obj = UGCClassList.GameObject()
  self.gameObjectsTmp[obj] = true
  obj:SetScriptComponet(scriptComponet)
end

function GameObjectMgr:SetGameObject(id, obj)
  self.gameObjects[id] = obj
  self.gameObjectsTmp[obj] = nil
end

function GameObjectMgr:OnGameObjectDestroy(id)
  if not self.gameObjects then
    return
  end
  local obj = self.gameObjects[id]
  if obj then
    obj:OnDestroy()
    table.insert(self.invalidGameObjectsList, obj)
    self.gameObjects[id] = nil
  end
end

function GameObjectMgr:DestroyVailGameObjectList()
  if self.invalidGameObjectsList and #self.invalidGameObjectsList > 0 then
    local obj
    for n = 1, #self.invalidGameObjectsList do
      obj = self.invalidGameObjectsList[n]
      if obj then
        if obj:IsHasUpdate() then
          for i = 1, #self.updateList do
            if self.updateList[i]:GetId() == obj:GetId() then
              table.remove(self.updateList, i)
              break
            end
          end
        end
        if obj:IsHasTick() then
          for i = 1, #self.tickList do
            if self.tickList[i]:GetId() == obj:GetId() then
              table.remove(self.tickList, i)
              break
            end
          end
        end
        self:RemoveObjEvents(obj)
      end
    end
    self.invalidGameObjectsList = {}
  end
end

function GameObjectMgr:AddUpdateObj(obj)
  table.insert(self.updateList, obj)
end

function GameObjectMgr:AddTickObj(obj)
  table.insert(self.tickList, obj)
end

function GameObjectMgr:AddStartObject(obj)
  if self.startList then
    table.insert(self.startList, obj)
  end
end

function GameObjectMgr:IsHost()
  if AccountManager:getMultiPlayer() == 0 then
    return true
  elseif ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    if GetClientInfo():isPureServer() then
      return true
    end
  elseif IsRoomOwner() then
    return true
  end
  return false
end

function GameObjectMgr:GetGameObject(id)
  id = tonumber(id)
  if id ~= nil then
    return self.gameObjects and self.gameObjects[id]
  end
end
