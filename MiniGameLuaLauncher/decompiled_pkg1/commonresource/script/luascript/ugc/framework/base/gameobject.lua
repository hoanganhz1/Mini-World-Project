local GameObject = UGCClass("GameObject")
local cjson = require("cjson")

function GameObject:Init()
  self.components = {}
  self.virComponents = {}
  self.componentsIsOffice = {}
  self.componentList = {}
  self.weakData = {}
  setmetatable(self.weakData, {__mode = "kv"})
  self.weakData.gameObjectMgr = UGCGetInst("GameObjectMgr")
  self.weakData.componentsMgr = UGCGetInst("ComponentsMgr")
  self.weakData.gameObject = self
  self.tags = {}
  self.isValid = true
  self.id = 0
  self.objType = -1
  self.isEnterWorld = false
  self.eventListTrigger = {}
  self.eventListActor = {}
  self.eventListCustom = {}
  self.apiCfg = DevApiCfg.gameObject or {}
  self.isEditorMode = false
  if WorldMgr then
    local mode = WorldMgr:getGameMode()
    if mode == WorldType.OWTYPE_GAMEMAKER then
      self.isEditorMode = true
    end
  end
end

function GameObject:GetId()
  return self.id
end

function GameObject:GetObjType()
  return self.objType
end

function GameObject:SetObjType(objType)
  self.objType = objType
end

function GameObject:GetActor()
  return self.actor
end

function GameObject:GetScriptComponet()
  return self.scriptComponet
end

function GameObject:SetScriptComponet(scriptComponet)
  if not scriptComponet then
    return
  end
  self.scriptComponet = scriptComponet
  local actor = scriptComponet:GetActor()
  if actor then
    self.actorNode = Sandbox.SandboxNode.UGCToNode(actor)
    local classType = self.actorNode.ClassType
    self.actor = tolua.cast(actor, classType)
    self.objType = ObjClassType[classType]
    self:RegNotify()
    if self.actor:getWorld() then
      self:OnEnterWorld()
    end
  end
end

function GameObject:GetIsEditorMode()
  return self.isEditorMode
end

local function _FnPcall(isWorkThread, obj, fn, ...)
  local function tfn(...)
    local ok, result
    
    if obj then
      ok, result = pcall(fn, obj, ...)
    else
      ok, result = pcall(fn, ...)
    end
    if not ok then
      Services.DevLog.ErrorLog("Error:", result)
      return nil
    else
      return result
    end
  end
  
  if isWorkThread then
    if _G.GameVM.threadpool then
      return _G.GameVM.threadpool:work(tfn, ...)
    end
  else
    return tfn(...)
  end
end

function GameObject:OnDestroy()
  if self.componentList and self.components then
    local cmp
    for i = 1, #self.componentList do
      local name = self.componentList[i]
      cmp = self.components[name]
      if cmp then
        cmp:SetIsValid(false)
        if cmp.OnDestroy then
          if self.componentsIsOffice[name] then
            _FnPcall(false, cmp, cmp.OnDestroy, false)
          else
            _FnPcall(true, cmp, cmp.OnDestroy, false)
          end
        end
        cmp.gameObject = nil
      end
    end
  end
  self:ClearCore()
  self.isValid = false
  self.notifyFn = nil
  self.weakData = nil
  self.components = nil
  self.componentList = nil
  self.virComponents = nil
  self.virGameObject = nil
  self.updateList = nil
  self.tickList = nil
  self.apiCfg = nil
  self.actor = nil
  self.actorNode = nil
  self.scriptComponet = nil
  self.eventListTrigger = nil
  self.eventListActor = nil
  self.eventListCustom = nil
  self.isEnterWorld = false
  if self.scheduler then
    self.scheduler:ClearAll()
    self.scheduler = nil
  end
end

function GameObject:IsValid()
  return self.isValid
end

function GameObject:SetIsValid(isValid)
  self.isValid = isValid
end

function GameObject:ClearCore()
  if self.notifyEvent then
    self.notifyEvent:Disconnect()
    self.notifyEvent = nil
  end
  if self.notifyEventChangeed then
    self.notifyEventChangeed:Disconnect()
    self.notifyEventChangeed = nil
  end
  if self.actorNode then
    Sandbox.SandboxNode.UGCDeleteNode(self.actorNode)
    self.actorNode = nil
  end
  self.isValid = false
  self.actor = nil
end

function GameObject:OnSave()
  if not self.isValid then
    return
  end
  local cmpData = {}
  local key
  for i = 1, #self.componentList do
    key = self.componentList[i]
    local varData = self:GetComponentSaveData(key, self.components[key])
    table.insert(cmpData, varData)
  end
  local data = {}
  data.c = cmpData
  data.t = {}
  for tag, _ in pairs(self.tags) do
    table.insert(data.t, tag)
  end
  if #data.t == 0 then
    data.t = nil
  end
  local dataStr = cjson.encode(data)
  return dataStr
end

local CmpSavekeyPos = {
  name = 1,
  isEnable = 2,
  propertyData = 3,
  saveData = 4
}
local PropertyDataPos = {
  type = 1,
  name = 2,
  value = 3
}

function GameObject:GetComponentSaveData(name, cmp)
  local tb = {}
  tb[CmpSavekeyPos.name] = name
  if cmp.isEnable == false then
    tb[CmpSavekeyPos.isEnable] = 0
  else
    tb[CmpSavekeyPos.isEnable] = 1
  end
  if self.weakData.componentsMgr then
    local info = self.weakData.componentsMgr:GetComponentInfo(name)
    if info then
      local propertyData = {}
      if info.sortPropertys then
        local tableInsert = table.insert
        local property, pName, pValue
        for i = 1, #info.sortPropertys do
          property = info.sortPropertys[i].property
          pName = info.sortPropertys[i].name
          pValue = cmp[pName]
          if property and property.isNotSave ~= true and pValue ~= nil then
            local pData = {}
            if property.type and property.type.Serialize then
              pData[PropertyDataPos.value] = property.type.Serialize(pValue)
            end
            if pData[PropertyDataPos.value] ~= nil then
              pData[PropertyDataPos.type] = info.sortPropertys[i].type
              pData[PropertyDataPos.name] = pName
              tableInsert(propertyData, pData)
            end
          end
        end
      end
      tb[CmpSavekeyPos.propertyData] = propertyData
      if (info.sourceType == ComponentSourceType.Script or info.sourceType == ComponentSourceType.ScriptPrivate) and cmp.OnSave then
        tb[CmpSavekeyPos.saveData] = _FnPcall(false, cmp, cmp.OnSave)
      end
    end
  end
  return tb
end

function GameObject:LoadComponentSaveData(data)
  if not data then
    return
  end
  local cmpData = {}
  for i = 1, #data do
    local tb = {}
    tb.name = data[i][CmpSavekeyPos.name]
    local isEnable = data[i][CmpSavekeyPos.isEnable]
    if isEnable == 0 then
      tb.isEnable = false
    else
      tb.isEnable = true
    end
    local propertyData = data[i][CmpSavekeyPos.propertyData]
    if propertyData then
      local pDatas = {}
      local type, name, value
      for n = 1, #propertyData do
        type = propertyData[n][PropertyDataPos.type]
        name = propertyData[n][PropertyDataPos.name]
        value = propertyData[n][PropertyDataPos.value]
        if type and name and value ~= nil then
          type = ParamHelper.ParamEnumToType(type)
          if type and type.UnSerialize then
            pDatas[name] = type.UnSerialize(value)
          end
        end
      end
      tb.data = pDatas
    end
    tb.saveData = data[i][CmpSavekeyPos.saveData]
    cmpData[i] = tb
  end
  return cmpData
end

function GameObject:OnLoad(data)
  if not data then
    return
  end
  if data == "" then
    return
  end
  if self.id == 0 and self.actor then
    self.id = self.actor:getObjId()
    if self.weakData.gameObjectMgr then
      self.weakData.gameObjectMgr:SetGameObject(self.id, self)
    end
  end
  local sdata = cjson.decode(data)
  if type(sdata) == "table" then
    local cmpData = self:LoadComponentSaveData(sdata.c)
    if cmpData then
      local cmp
      for i = 1, #cmpData do
        cmp = self:AddComponent(cmpData[i].name, cmpData[i].data or {}, nil, true)
        cmp = cmp or self:GetComponent(cmpData[i].name)
        if cmpData[i].isEnable == false then
          cmp.isEnable = false
        end
        if cmp and cmp.OnLoad then
          _FnPcall(false, cmp, cmp.OnLoad, cmpData[i].saveData)
        end
      end
    end
    if sdata.t then
      for i = 1, #sdata.t do
        self.tags[sdata.t[i]] = true
      end
    end
    self.isEnterWorld = false
    self.weakData.gameObjectMgr:AddStartObject(self)
  end
end

function GameObject:OnEnterWorld()
  if self.isEnterWorld then
    return
  end
  self.isEnterWorld = true
  self.id = self.actor:getObjId()
  if self.weakData.gameObjectMgr then
    self.weakData.gameObjectMgr:SetGameObject(self.id, self)
  end
  if not self:IsCanRunComponent() then
    return
  end
  self:StartAllComponent()
end

function GameObject:StartAllComponent()
  if self.isValid then
    self.isEnterWorld = true
    if self.componentList and self.components then
      local cmp
      for i = 1, #self.componentList do
        cmp = self.components[self.componentList[i]]
        if cmp and cmp.OnStart then
          _FnPcall(true, cmp, cmp.OnStart)
        end
      end
    end
  end
end

function GameObject:OnPause()
  if self.componentList and self.components then
    local cmp
    for i = 1, #self.componentList do
      cmp = self.components[self.componentList[i]]
      if cmp and cmp.OnPause then
        _FnPcall(true, cmp, cmp.OnPause)
      end
    end
  end
end

function GameObject:OnResume()
  if self.componentList and self.components then
    local cmp
    for i = 1, #self.componentList do
      cmp = self.components[self.componentList[i]]
      if cmp and cmp.OnResume then
        _FnPcall(true, cmp, cmp.OnResume)
      end
    end
  end
end

function GameObject:OnUpdate(dt)
  if not self.isValid then
    return
  end
  if self.isEnterWorld then
    if self.scheduler then
      self.scheduler:OnUpdate(dt)
    end
    if self.updateList then
      local list = self.updateList
      for i = 1, #list do
        if list[i]:IsEnable() then
          _FnPcall(false, list[i], list[i].OnUpdate, dt)
        end
      end
    end
  end
end

function GameObject:OnTick(dt)
  if not self.isValid then
    return
  end
  if self.isEnterWorld and self.tickList then
    local list = self.tickList
    for i = 1, #list do
      if list[i]:IsEnable() then
        _FnPcall(false, list[i], list[i].OnTick, dt)
      end
    end
  end
end

function GameObject:IsHasUpdate()
  return self.updateList ~= nil
end

function GameObject:IsHasTick()
  return self.tickList ~= nil
end

function GameObject:AddUpdateComponent(cmp)
  if self.weakData.gameObjectMgr then
    if self.updateList == nil then
      self.updateList = {}
      self.weakData.gameObjectMgr:AddUpdateObj(self)
    end
    if cmp then
      table.insert(self.updateList, cmp)
    end
  end
end

function GameObject:AddTickComponent(cmp)
  if self.weakData.gameObjectMgr then
    if self.tickList == nil then
      self.tickList = {}
      self.weakData.gameObjectMgr:AddTickObj(self)
    end
    table.insert(self.tickList, cmp)
  end
end

function GameObject:RemoveUpdateComponent(cmp)
  if self.updateList then
    for i = 1, #self.updateList do
      if self.updateList[i] == cmp then
        table.remove(self.updateList, i)
        break
      end
    end
  end
end

function GameObject:RemoveTickComponent(cmp)
  if self.tickList then
    for i = 1, #self.tickList do
      if self.tickList[i] == cmp then
        table.remove(self.tickList, i)
        break
      end
    end
  end
end

function GameObject:OnCollide(event)
  if self.eventListActor and self.isValid and event.pTarget then
    local events = self.eventListActor[ObjectEvent.OnCollide]
    if events then
      for i = 1, #events do
        if events[i].cmp:IsEnable() then
          if self.componentsIsOffice[events[i].cmp:GetName()] then
            _FnPcall(false, events[i].cmp, events[i].fn, ObjectEvent.OnCollide, event.pTarget, event.bTrigger, event.bEnter, event.point, event.normal, event.impulse)
          else
            _FnPcall(true, events[i].cmp, events[i].fn, ObjectEvent.OnCollide, event.pTarget:getObjId(), event.bTrigger, event.bEnter, event.point, event.normal, event.impulse)
          end
        end
      end
    end
  end
end

function GameObject:AddChild(child)
  if child and child.actor and self.isValid and self.actor then
    child.actor:SetNodeParent(self.actor)
  end
end

function GameObject:GetChild(name)
  if self.actorNode then
    local child = self.actorNode:FindFirstChild(name)
    if child and self.weakData.gameObjectMgr then
      local classType = child.ClassType
      if ObjClassType[classType] then
        local childC = Sandbox.SandboxNode.ToActor(child, child.ClassType)
        return self.weakData.gameObjectMgr:GetGameObject(childC:getObjId())
      end
    end
  end
end

function GameObject:GetChildren()
  local list = {}
  if self.actorNode then
    local children = self.actorNode.Children
    if children and self.weakData.gameObjectMgr then
      for i = 1, #children do
        local classType = children[i].ClassType
        if ObjClassType[classType] then
          local childC = Sandbox.SandboxNode.ToActor(children[i], children[i].ClassType)
          local obj = self.weakData.gameObjectMgr:GetGameObject(childC:getObjId())
          if obj then
            table.insert(list, obj)
          end
        end
      end
    end
  end
  return list
end

function GameObject:GetParent()
  if self.actorNode then
    local parent = self.actorNode.parent
    if parent and self.weakData.gameObjectMgr then
      local classType = parent.ClassType
      if ObjClassType[classType] then
        local parentC = Sandbox.SandboxNode.ToActor(parent, parent.ClassType)
        return self.weakData.gameObjectMgr:GetGameObject(parentC:getObjId())
      end
    end
  end
end

function GameObject:SetParent(parent)
  if self.actor then
    if parent == nil then
      self.actor:SetNodeParent(nil)
    elseif parent and parent.actor and self.isValid then
      self.actor:SetNodeParent(parent.actor)
    end
  end
end

function GameObject:GetComponentByName(name)
  if name and self.actor then
    local cmp = self.actor:GetComponentByName(name)
    cmp = tolua.cast(cmp, name)
    return cmp
  end
end

function GameObject:CreateComponentByFactory(name)
  if name and self.actor then
    local cmp = self.actor:CreateComponentByFactory(name, name)
    cmp = tolua.cast(cmp, name)
    return cmp
  end
end

function GameObject:GetPhysicsComponent()
  if self.actor then
    return self.actor:getPhysicsComponent()
  end
end

function GameObject:AddComponent(name, defaulData, info, isLoad, extraparam)
  if not (not self.components[name] and self.isValid) or not self.weakData.componentsMgr then
    return nil
  end
  if info == nil then
    info = self.weakData.componentsMgr:GetComponentInfo(name)
  end
  if info then
    local cmp
    if not isLoad and info.propertys and defaulData == nil then
      defaulData = {}
      for key, value in pairs(info.propertys) do
        if defaulData[key] == nil then
          defaulData[key] = self.weakData.componentsMgr:CopyParamValue(value.default, value.type, value.itemType)
        end
      end
    end
    
    local function fn()
      if info.sourceType == ComponentSourceType.ScriptPrivate or info.sourceType == ComponentSourceType.Script then
        self.componentsIsOffice[name] = true
        cmp = info.def(self, defaulData, extraparam)
      else
        cmp = info.def(self:GetVirGameObject(), defaulData)
      end
    end
    
    local ok, result = pcall(fn)
    if not ok then
      Services.DevLog.ErrorLog("components add Error:", result)
    end
    if ok and cmp then
      self.components[name] = cmp
      table.insert(self.componentList, name)
      if self.componentsIsOffice[name] and cmp.OnUpdate then
        self:AddUpdateComponent(cmp)
      end
      if cmp.OnTick then
        self:AddTickComponent(cmp)
      end
      if not isLoad and cmp.OnStart and self:IsCanRunComponent() then
        _FnPcall(true, cmp, cmp.OnStart)
      end
      return cmp
    end
  end
end

function GameObject:ToRunMode()
  if self.isValid then
    self.eventListCustom = {}
    self.eventListTrigger = {}
    self.isEditorMode = false
    self:StartAllComponent()
  end
end

function GameObject:IsCanRunComponent()
  if self.isEnterWorld and self.isValid then
    return not self.isEditorMode
  end
  return false
end

function GameObject:RemoveComponent(name)
  if name then
    local cmp = self.components[name]
    if cmp then
      cmp:SetIsValid(false)
      if cmp.OnUpdate then
        self:RemoveUpdateComponent(cmp)
      end
      if cmp.OnTick then
        self:RemoveTickComponent(cmp)
      end
      self:RemoveCmpEvent(cmp)
      if cmp.OnDestroy then
        if self.componentsIsOffice[name] then
          _FnPcall(false, cmp, cmp.OnDestroy, true)
        else
          _FnPcall(true, cmp, cmp.OnDestroy, true)
        end
      end
      cmp.gameObject = nil
      self.components[name] = nil
      if self.scheduler then
        self.scheduler:ClearByTag(name)
      end
      for i = 1, #self.componentList do
        if self.componentList[i] == name then
          table.remove(self.componentList, i)
          break
        end
      end
    end
    self.virComponents[name] = nil
  end
end

function GameObject:RemoveComponentCC(component)
  if self.actor and component then
    self.actor:RemoveComponent(component)
  end
end

function GameObject:GetComponent(name)
  return self.components and self.components[name]
end

function GameObject:HasComponent(name)
  if self.components then
    return self.components[name] ~= nil
  end
  return false
end

function GameObject:GetComponentList()
  return self.componentList
end

function GameObject:AddTag(tag)
  if type(tag) ~= "string" then
    return
  end
  self.tags[tag] = true
end

function GameObject:RemoveTag(tag)
  if tag == nil then
    return
  end
  self.tags[tag] = nil
end

function GameObject:HasTag(tag)
  if tag == nil then
    return
  end
  return self.tags[tag] ~= nil
end

function GameObject:RegNotify()
  local tb = self.weakData
  self.notifyFn = {}
  self.notifyFn[ActorEventSpecial.OnSave] = self.OnSave
  self.notifyFn[ActorEventSpecial.OnLoad] = self.OnLoad
  self.notifyFn[ActorEventSpecial.OnPause] = self.OnPause
  self.notifyFn[ActorEventSpecial.OnResume] = self.OnResume
  self.notifyFn[ActorEventSpecial.OnEnterWorld] = self.OnEnterWorld
  self.notifyFn[ObjectEvent.OnCollide] = self.OnCollide
  self.notifyEventChangeed = self.actorNode.AncestryChanged:Connect(function(dNode)
    if dNode == nil and tb.gameObject then
      tb.gameObject:OnDestroyNotify()
    end
  end)
end

function GameObject:OnDestroyNotify()
  if self.weakData.gameObjectMgr then
    self.weakData.gameObjectMgr:OnGameObjectDestroy(self.id)
  end
end

function GameObject:OnNotify(event, ...)
  if self.isValid then
    if self.notifyFn[event] then
      return self.notifyFn[event](self, ...)
    end
    self:ReceiveEventList(self.eventListActor, event, ...)
  end
end

function GameObject:ReceiveEvent(event, ...)
  self:ReceiveEventList(self.eventListCustom, event, ...)
end

function GameObject:ReceiveTriggerEvent(event, ...)
  self:ReceiveEventList(self.eventListTrigger, event, ...)
end

function GameObject:ReceiveEventList(list, event, ...)
  if list and self.isValid then
    local events = list[event]
    if events then
      for i = 1, #events do
        if events[i].cmp:IsEnable() then
          if self.componentsIsOffice[events[i].cmp:GetName()] then
            _FnPcall(false, events[i].cmp, events[i].fn, event, ...)
          else
            _FnPcall(true, events[i].cmp, events[i].fn, event, ...)
          end
        end
      end
    end
  end
end

function GameObject:PushEvent(event, ...)
  if event and self.weakData.gameObjectMgr then
    self.weakData.gameObjectMgr:PushEvent(event, ...)
  end
end

function GameObject:PushEventAsync(event, ...)
  if event and self.weakData.gameObjectMgr then
    self.weakData.gameObjectMgr:PushEventAsync(event, ...)
  end
end

function GameObject:AddEvent(event, fn, cmp)
  if event and fn and cmp and self.weakData.gameObjectMgr then
    local events = self.eventListCustom[event]
    if not events then
      events = {}
      self.eventListCustom[event] = events
      self.weakData.gameObjectMgr:RegCustomEvent(event, self)
    end
    table.insert(events, {fn = fn, cmp = cmp})
    return fn
  end
end

function GameObject:AddTriggerEvent(event, fn, cmp)
  if event and fn and cmp and self.weakData.gameObjectMgr then
    local events = self.eventListTrigger[event]
    if not events then
      events = {}
      self.eventListTrigger[event] = events
      self.weakData.gameObjectMgr:RegTriggerEvent(event, self)
    end
    table.insert(events, {fn = fn, cmp = cmp})
    return fn
  end
end

function GameObject:AddActorEvent(event, fn, cmp)
  if event and fn and cmp and self.weakData.gameObjectMgr then
    local events = self.eventListActor[event]
    if not events then
      events = {}
      self.eventListActor[event] = events
      if event == ObjectEvent.OnCollide then
        self.scriptComponet:SetRegistType(event, true)
        local physics = self:GetComponent("Physics")
        if physics then
          physics:ResetPhysicsTypeEvent()
        end
      elseif event == ObjectEvent.OnInteract then
        self.scriptComponet:SetRegistType(event, true)
      end
    end
    table.insert(events, {fn = fn, cmp = cmp})
    return fn
  end
end

function GameObject:IsRegActorEventType(event)
  return self.eventListActor and self.eventListActor[event] ~= nil
end

function GameObject:PushActorEvent(event, ...)
  self:ReceiveEventList(self.eventListActor, event, ...)
end

function GameObject:RemoveEvent(event, fn)
  local lists = {
    self.eventListTrigger,
    self.eventListActor,
    self.eventListCustom
  }
  if event then
    if fn then
      local eventList
      for index = 1, #lists do
        if lists[index] then
          eventList = lists[index][event]
          if eventList then
            for i = #eventList, 1, -1 do
              if eventList.fn == fn then
                table.remove(eventList, i)
                return
              end
            end
          end
        end
      end
    else
      for index = 1, #lists do
        if lists[index] and lists[index][event] then
          lists[index][event] = {}
        end
      end
    end
  elseif fn then
    for index = 1, #lists do
      if lists[index] then
        for key, eventList in pairs(lists[index]) do
          for i = #eventList, 1, -1 do
            if eventList.fn == fn then
              table.remove(eventList, i)
              return
            end
          end
        end
      end
    end
  end
end

function GameObject:RemoveCmpEvent(cmp)
  if not cmp then
    return
  end
  local tabRemove = table.remove
  local lists = {
    self.eventListTrigger,
    self.eventListActor,
    self.eventListCustom
  }
  local list
  for n = 1, #lists do
    list = lists[n]
    if list then
      for i = #list, 1, -1 do
        if list[i].cmp == cmp then
          tabRemove(list, i)
        end
      end
    end
  end
end

function GameObject:GetVirGameObject()
  if not self.virGameObject then
    self:CreateVirGameObject()
  end
  return self.virGameObject
end

function GameObject:CreateVirGameObject()
  local virObj = {}
  local tb = self.weakData
  
  function virObj.AddChild(vir, child)
    if child and tb.gameObjectMgr and tb.gameObject then
      local rObj = tb.gameObjectMgr:GetGameObject(child:GetId())
      if rObj then
        tb.gameObject:AddChild(rObj)
      end
    end
  end
  
  function virObj.GetChild(vir, name)
    if tb.gameObject then
      local child = tb.gameObject:GetChild(name)
      if child then
        return child:GetVirGameObject()
      end
    end
  end
  
  function virObj.GetParent(vir)
    if tb.gameObject then
      local parent = tb.gameObject:GetParent()
      if parent then
        return parent:GetVirGameObject()
      end
    end
  end
  
  function virObj.SetParent(vir, parent)
    if tb.gameObjectMgr and tb.gameObject then
      if parent == nil then
        tb.gameObject:SetParent(nil)
      else
        local rObj = tb.gameObjectMgr:GetGameObject(parent:GetId())
        if rObj then
          tb.gameObject:SetParent(rObj)
        end
      end
    end
  end
  
  function virObj.AddComponent(vir, name)
    if tb.componentsMgr and tb.gameObject then
      local info = tb.componentsMgr:GetComponentInfo(name)
      if info and info.sourceType ~= ComponentSourceType.ScriptPrivate and UGCGetInst("RuleMgr"):IsComponentCanMountToGameObj(tb.gameObject, name) then
        tb.gameObject:AddComponent(name, nil, info)
        return tb.gameObject:GetVirComponent(name)
      end
    end
  end
  
  function virObj.RemoveComponent(vir, name)
    if name == "Transform" then
      return
    end
    if tb.gameObject then
      tb.gameObject:RemoveComponent(name)
    end
  end
  
  function virObj.GetComponent(vir, name)
    if tb.gameObject then
      return tb.gameObject:GetVirComponent(name)
    end
  end
  
  function virObj.GetChildren(vir)
    if not tb.gameObject then
      return {}
    end
    local children = tb.gameObject:GetChildren()
    local list = {}
    if children then
      for i = 1, #children do
        list[i] = children[i]:GetVirGameObject()
      end
    end
    return list
  end
  
  for key, value in pairs(self.apiCfg) do
    if virObj[key] == nil and value == true and type(self[key]) == "function" then
      virObj[key] = function(vir, ...)
        if tb.gameObject then
          return tb.gameObject[key](tb.gameObject, ...)
        end
      end
    end
  end
  self.virGameObject = virObj
end

function GameObject:GetVirComponent(name)
  if self.virComponents[name] then
    return self.virComponents[name]
  else
    return self:CreateVirComponent(name)
  end
end

function GameObject:CreateVirComponent(name)
  local cmp = self.components[name]
  if not cmp then
    return nil
  end
  local virCmp = {}
  local openList = {}
  if self.weakData.componentsMgr then
    local info = self.weakData.componentsMgr:GetComponentInfo(name)
    if info and info.propertys then
      for key, value in pairs(info.propertys) do
        if value.isPrivate ~= true then
          openList[key] = true
        end
      end
    end
  end
  
  function openList.SetEnable(vir, ...)
    return cmp.SetEnable(cmp, ...)
  end
  
  function openList.IsEnable(vir, ...)
    return cmp.IsEnable(cmp, ...)
  end
  
  setmetatable(virCmp, {
    __index = function(t, key)
      if openList[key] then
        if openList[key] == true then
          return cmp[key]
        else
          return openList[key]
        end
      end
    end,
    __newindex = function(t, key, val)
      if openList[key] == true then
        cmp[key] = val
      end
    end
  })
  self.virComponents[name] = virCmp
  return virCmp
end

function GameObject:SetTaskIsPauseByTag(tag, isPause)
  if self.scheduler and tag then
    local list = self.scheduler:GetTaskByTag(tag)
    for i = 1, #list do
      if isPause then
        list[i]:Pause()
      else
        list[i]:Resume()
      end
    end
  end
end

function GameObject:DoTaskInTime(cmp, fn, time)
  if not self.scheduler then
    self.scheduler = UGCClassList.Scheduler()
    self.scheduler:SetErrorFn(function(tag, error)
      Services.DevLog.ErrorLog(tag, error)
    end)
  end
  local task = self.scheduler:DoTaskInTime(fn, time, cmp.__className_ or "")
  if not cmp:IsEnable() then
    task:Pause()
  end
  if self.updateList == nil then
    self:AddUpdateComponent(nil)
  end
  return task
end

function GameObject:DoPeriodicTask(cmp, fn, time, delayTime, num)
  if not self.scheduler then
    self.scheduler = UGCClassList.Scheduler()
    self.scheduler:SetErrorFn(function(tag, error)
      Services.DevLog.ErrorLog(tag, error)
    end)
    if self.updateList == nil then
      self:AddUpdateComponent(nil)
    end
  end
  local task = self.scheduler:DoPeriodicTask(fn, time, delayTime, num, cmp.__className_ or "")
  if not cmp:IsEnable() then
    task:Pause()
  end
  return task
end

function GameObject:Destroy()
  if self.actorNode then
    self.actorNode:Destroy()
  end
end

function GameObject:Pause()
  if self.actor then
    self.actor:Pause()
  end
end

function GameObject:Resume()
  if self.actor then
    self.actor:Resume()
  end
end

function GameObject:IsPause()
  if self.actor then
    return self.actor:IsPause()
  end
end

function GameObject:GetPosition()
  if self.actor then
    local pos = self.actor:GetLocalPosition()
    return Mini.Vec3(pos.x, pos.y, pos.z)
  end
end

function GameObject:SetPosition(x, y, z)
  if self.actor then
    if type(x) == "table" or type(x) == "userdata" then
      self.actor:SetLocalPostion(x.x, x.y, x.z)
      return
    end
    if x and y and z then
      self.actor:SetLocalPostion(x, y, z)
    end
  end
end

function GameObject:GetWorldPosition()
  if self.actor then
    local pos = self.actor:GetWorldPosition()
    return Mini.Vec3(pos.x, pos.y, pos.z)
  end
end

function GameObject:SetWorldPosition(x, y, z)
  if self.actor then
    if type(x) == "table" or type(x) == "userdata" then
      self.actor:SetWorldPosition(x.x, x.y, x.z)
      return
    end
    if x and y and z then
      self.actor:SetWorldPosition(x, y, z)
    end
  end
end

function GameObject:GetRotationEuler()
  if self.actor then
    return self.actor:GetLocalRotationEuler()
  end
end

function GameObject:GetWorldRotationEuler()
  if self.actor then
    return self.actor:GetWorldRotationEuler()
  end
end

function GameObject:SetWorldRotationEuler(x, y, z)
  if self.actor then
    return self.actor:SetWorldRotationEuler(x, y, z)
  end
end

function GameObject:SetRotationEuler(x, y, z)
  if self.actor then
    self.actor:SetLocalRotationEuler(x, y, z)
  end
end

function GameObject:GetRotation()
  if self.actor then
    return self.actor:GetLocalRotationEuler()
  end
end

function GameObject:GetWorldRotation()
  if self.actor then
    return self.actor:GetWorldRotation()
  end
end

function GameObject:SetRotation(x, y, z, w)
  if self.actor then
    if type(x) == "userdata" then
      if x.x and x.y and x.z and x.w then
        self.actor:SetLocalRotationEuler(x)
      end
      return
    end
    if x and y and z and w then
      local quat = Rainbow.Quaternionf(x, y, z, w)
      self.actor:SetLocalRotationEuler(quat)
    end
  end
end

function GameObject:SetRotationAroundPosition(x, y, z, posx, posy, posz)
  if self.actor and x and y and z and posx and posy and posz then
    self.actor:SetRotationAroundPosition(x, y, z, posx, posy, posz)
  end
end

function GameObject:SetLocalAroundPosition(x, y, z, posx, posy, posz)
  if self.actor and x and y and z and posx and posy and posz then
    self.actor:SetLocalAroundPosition(x, y, z, posx, posy, posz)
  end
end

function GameObject:SetScale(x, y, z)
  if self.actor then
    if type(x) == "table" and x.x and x.y and x.z then
      self.actor:SetLocalScale(self:CheckScaleZero(x.x), self:CheckScaleZero(x.y), self:CheckScaleZero(x.z))
      self.actor:UpdateAutoTiling()
      return
    end
    if x and y and z then
      self.actor:SetLocalScale(self:CheckScaleZero(x), self:CheckScaleZero(y), self:CheckScaleZero(z))
      self.actor:UpdateAutoTiling()
    end
  end
end

function GameObject:CheckScaleZero(value)
  if value <= 0.1 then
    return 0.1
  end
  return value
end

function GameObject:GetScale()
  if self.actor then
    return self.actor:GetLocalScale()
  end
end

function GameObject:SetWorldScale(x, y, z)
  if self.actor then
    if type(x) == "table" and x.x and x.y and x.z then
      self.actor:SetWorldScale(self:CheckScaleZero(x.x), self:CheckScaleZero(x.y), self:CheckScaleZero(x.z))
      self.actor:UpdateAutoTiling()
      return
    end
    if x and y and z then
      self.actor:SetWorldScale(self:CheckScaleZero(x), self:CheckScaleZero(y), self:CheckScaleZero(z))
      self.actor:UpdateAutoTiling()
    end
  end
end

function GameObject:GetWorldScale()
  if self.actor then
    return self.actor:GetWorldScale()
  end
end

function GameObject:RemoveActorBody()
  if self.actor then
    self.actor:RemoveActorBody()
  end
end
