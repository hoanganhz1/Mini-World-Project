local SceneNode = ClassEx("SceneNode", ClassList.SceneObject)

function SceneNode:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Node.type
  self.index = param.index
  self.name = "\230\150\176\232\138\130\231\130\185"
  self.parent = nil
  self.prefabrefer = nil
  self.children = {}
  self.components = {}
  self.instanceid = nil
  self.instanceparam = {}
  self.instanceobj = nil
  self.dirty = true
  self.IsChanged = false
  self.serializestring = nil
  self.prefab = nil
end

function SceneNode:CopiedMembers(members)
  self:SerializeMembers(members)
  members.parent = false
end

local function CopyMember(src, desc, serializetype)
  desc.index = src.index and src.index or desc.index
  desc.instanceid = src.instanceid and src.instanceid or desc.instanceid
  if src.instanceparam then
    desc.instanceparam = {}
    desc.instanceparam.objtype = src.instanceparam.objtype
    desc.instanceparam.meshtype = src.instanceparam.meshtype
  end
end

function SceneNode:SerializeTo(desc, serializetype)
  serializetype = serializetype or SceneTreeDefine.SerializeType.NormalSerialize
  ClassList.SceneObject.SerializeTo(self, desc, serializetype)
  CopyMember(self, desc, serializetype)
  if self.prefabrefer then
    desc.prefabrefer = {}
    self.prefabrefer:SerializeTo(desc.prefabrefer, serializetype)
  end
  if self.children then
    desc.children = {}
    for i = 1, #self.children do
      local childcfg = {}
      if self.children[i] then
        self.children[i]:SerializeTo(childcfg, serializetype)
        table.insert(desc.children, childcfg)
      end
    end
  end
  if self.components then
    desc.components = {}
    for i = 1, #self.components do
      local temp = {}
      self.components[i]:SerializeTo(temp, serializetype)
      table.insert(desc.components, temp)
    end
  end
end

function SceneNode:UnSerialize(cfg)
  ClassList.SceneObject.UnSerialize(self, cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  self.dirty = false
  if cfg.prefabrefer then
    self.prefabrefer = ClassList.ScenePrefabRefer.new({})
    self.prefabrefer:UnSerialize(cfg.prefabrefer)
  end
  if cfg.components then
    self.components = {}
    for i = 1, #cfg.components do
      local comp = ClassList.SceneComponent.new({})
      comp:OnAddedToNode(self)
      comp:UnSerialize(cfg.components[i])
      table.insert(self.components, comp)
    end
  end
  if cfg.children then
    self.children = {}
    for i = 1, #cfg.children do
      local child = ClassList.SceneNode.new({})
      child:UnSerialize(cfg.children[i])
      table.insert(self.children, child)
      child.parent = self
    end
  end
  self:MergeComponentCfgSimple()
end

function SceneNode:OnUnSerialized()
end

function SceneNode:OnAddToScene()
  if not self:IsReferPrefabRoot() then
    self:DisconnectFromPrefab()
  end
  threadpool:work(function()
    threadpool:wait(0.1)
    self:SetIsChange(false)
  end)
end

function SceneNode:ReportDirty()
  self.dirty = true
  self:SetIsChange(true)
  if self.parent then
    self.parent:ReportDirty()
  end
end

function SceneNode:SetDirty(dirty)
  self.dirty = dirty
end

function SceneNode:IsDirty()
  return self.dirty
end

function SceneNode:SetIsChange(bChange)
  self.IsChanged = bChange
end

function SceneNode:InitSerializeString(jsonstring)
  self.serializestring = jsonstring
end

function SceneNode:GetSerializeString()
  if not (not self.dirty and self.serializestring) or self.serializestring == "" then
    local desc = {}
    self:SerializeTo(desc, SceneTreeDefine.SerializeType.NormalSerialize)
    self.serializestring = GetInst("SceneTreeFileMgr"):table2json(desc)
    self.dirty = false
  end
  return self.serializestring
end

function SceneNode:AddToBindMap(project)
  if self.instanceid and self.instanceparam then
    project:AddNodeToBindMap(self, self.instanceid)
  end
  for i = 1, #self.children do
    self.children[i]:AddToBindMap(project)
  end
end

function SceneNode:ReplaceId(objects)
  if self.parent.__id__ and self.parent.__id__ > 0 then
    self.parent = objects[self.parent.__id__]
  end
  for i = 1, #self.children do
    local child = self.children[i]
    if child.__id__ and child.__id__ > 0 then
      child = objects[child.__id__]
    end
  end
end

function SceneNode:AllObject(objects)
  table.insert(objects, self)
  if self.prefabrefer then
    table.insert(objects, self.prefabrefer)
  end
  if self.children then
    for i = 1, #self.children do
      self.children[i]:AllObject(objects)
    end
  end
  if self.components then
    for i = 1, #self.components do
      self.components[i]:AllObject(objects)
    end
  end
end

function SceneNode:AllNode(objects)
  table.insert(objects, self)
  if self.children then
    for i = 1, #self.children do
      self.children[i]:AllObject(objects)
    end
  end
end

function SceneNode.IsNode()
  return true
end

function SceneNode:GetProject()
  if self.__type__ == SceneTreeDefine.DataType.Scene.type then
    return self:GetProject()
  elseif self.parent then
    return self.parent:GetProject()
  end
  return nil
end

function SceneNode:SetPrefab(prefab)
  self.prefab = prefab
end

function SceneNode:GetPrefab(prefab)
  return self.prefab
end

function SceneNode:BindInstance(instanceobj, param, mode)
  if not instanceobj then
    return 0
  end
  local instanceid = instanceobj:GetId()
  local oldInstanceId = self.instanceid
  self.instanceid = instanceid
  self.instanceobj = instanceobj
  self.instanceparam = param
  self:ReportDirty()
  if not oldInstanceId then
    self:InitInstanceComponent(instanceobj)
  end
  if self:GetInstanceObj() and self.parent and self.parent:GetInstanceObj() then
    local worldposition = self:GetInstanceWorldPosition()
    self:GetInstanceObj():SetParent(self.parent:GetInstanceObj())
    self:SyncObjectPositionToUI()
  end
  return self.instanceid
end

function SceneNode:DisBindInstance()
  self.instanceid = nil
  self.instanceobj = nil
  self.instanceparam = {}
end

function SceneNode:InitInstanceComponent(instanceobj)
  if instanceobj and instanceobj.components then
    local componentNameList = instanceobj:GetComponentList()
    for _, compname in ipairs(componentNameList) do
      if not self:GetComponentByName(compname) then
        local component = self:NewComponent(compname)
        if component then
          self:AddComponent(component)
        end
      end
    end
  end
end

function SceneNode:GetInstanceObj()
  if not self.instanceid then
    return nil
  end
  local obj = Services.NodeService.FindGameObject(self.instanceid)
  return obj
end

function SceneNode:GetInstanceId()
  return self.instanceid
end

function SceneNode:SetInstanceId(instanceid)
  self.instanceid = instanceid
end

function SceneNode:GetInstanceParam()
  return self.instanceparam
end

function SceneNode:SetInstanceParam(param)
  self.instanceparam = param
end

function SceneNode:GetParent()
  return self.parent
end

function SceneNode:SetParent(parent, index)
  if parent then
    if parent == self.parent then
      if index and index > self:GetSortInParent() then
        index = index - 1
      end
    elseif parent:IsPosTerityIn(self) then
      return false
    end
  end
  if self.parent then
    self.parent:RemoveChild(self)
    self.parent = nil
  end
  self.parent = parent
  if self.parent then
    self.parent:AddChild(self, index)
    if self:GetInstanceObj() then
      self:GetInstanceObj():SetParent(self.parent:GetInstanceObj())
      local localposition = self:GetInstanceLocalPosition()
      self:SetPosition(localposition.x, localposition.y, localposition.z)
      self:SyncObjectPositionToUI()
    end
  end
  self:ReportDirty()
  return true
end

function SceneNode:RemoveChild(child)
  for i = 1, #self.children do
    if self.children[i].uuid == child.uuid then
      self.children[i]:OnDeleted()
      table.remove(self.children, i)
      self:ReportDirty()
      return true
    end
  end
  return false
end

function SceneNode:OnDeleted()
  self.parent = nil
end

function SceneNode:Destroy(retainInstanceId)
  if self.parent then
    self.parent:RemoveChild(self)
  end
  if self:GetInstanceObj() then
    self:GetInstanceObj():Destroy()
    if not retainInstanceId then
      self:DisBindInstance()
    end
  end
end

function SceneNode:AddChild(child, index)
  if self:FindChild(child.uuid) then
    return false
  end
  if not index then
    table.insert(self.children, child)
  else
    local count = #self.children
    if index > count + 1 then
      index = count + 1
    end
    table.insert(self.children, index, child)
  end
  return true
end

function SceneNode:IsPosTerityIn(ancestor)
  if not self.parent then
    return false
  end
  if self.parent == ancestor then
    return true
  end
  return self.parent:IsPosTerityIn(ancestor)
end

function SceneNode:GetChildSort(child)
  for i = 1, #self.children do
    if self.children[i] == child then
      return i
    end
  end
  return 0
end

function SceneNode:GetSortInParent()
  if not self.parent then
    return 0
  end
  return self.parent:GetChildSort(self)
end

function SceneNode:GetLevel()
  local level = 1
  local parent = self.parent
  while parent and parent.__type__ ~= SceneTreeDefine.DataType.Scene.type do
    level = level + 1
    parent = parent.parent
  end
  return level
end

function SceneNode:FindNodeByIndex(index)
  if not index then
    return nil
  end
  if self.index == index then
    return self
  end
  for i = 1, #self.children do
    if self.children[i].index == index then
      return self.children[i]
    end
  end
  return nil
end

function SceneNode:FindNodesByPrefabUUID(PrefabUUID, NodeList)
  local refer = self:GetPrefabRefer()
  if refer and refer:GetPrefabUUID() == PrefabUUID then
    table.insert(NodeList, self)
  end
  for i = 1, #self.children do
    self.children[i]:FindNodesByPrefabUUID(PrefabUUID, NodeList)
  end
end

function SceneNode:FindChild(childuuid)
  for i = 1, #self.children do
    if self.children[i].uuid == childuuid then
      return self.children[i]
    end
  end
  return nil
end

function SceneNode:GetAllInstanceID()
  local instanceIDs = {
    self.instanceid
  }
  if #self.children == 0 then
    return instanceIDs
  end
  for i = 1, #self.children do
    local child = self.children[i]
    if child and type(child.GetAllInstanceID) == "function" then
      local ids = child:GetAllInstanceID()
      for j = 1, #ids do
        table.insert(instanceIDs, ids[j])
      end
    end
  end
  return instanceIDs
end

function SceneNode:SetIndex(index)
  self.index = index
  self:ReportDirty()
end

function SceneNode:GetIndex()
  return self.index
end

function SceneNode:GetAllNodeIndex(IndexMap)
  IndexMap[self.index] = true
  for i = 1, #self.children do
    self.children[i]:GetAllNodeIndex(IndexMap)
  end
end

function SceneNode:ReplaceChild(child, node)
  if not child or not node then
    return false
  end
  for i = 1, #self.children do
    if self.children[i] == child then
      self.children[i] = node
      node:SetParent(self)
      child.parent = nil
      local project = self:GetProject()
      if project then
        project:DeleteNode(child)
      end
      return true
    end
  end
  return false
end

function SceneNode:ChildToNode(childrefer)
end

function SceneNode:OnTransformChangedByUI(property, value)
  self:SyncObjectPositionToUI()
end

function SceneNode:SetPosition(x, y, z)
  self:SetTransformProperty("position", x, y, z)
  self:SyncObjectPositionToUI()
  return true
end

function SceneNode:SyncObjectPositionToUI()
  if self:GetInstanceObj() then
    local pos = self:GetInstanceLocalPosition()
    local scale = self:GetInstanceLocalScale()
    local rotation = self:GetInstanceLocalRotation()
    self:SetTransformProperty("position", pos.x, pos.y, pos.z, true)
    self:SetTransformProperty("scale", scale.x, scale.y, scale.z, true)
    self:SetTransformProperty("rotation", rotation.x, rotation.y, rotation.z, true)
  end
  if self.children then
    for i = 1, #self.children do
      self.children[i]:SyncObjectPositionToUI()
    end
  end
end

function SceneNode:GetPosition()
  local position = UgcDeepCopy(self:GetTransformPropertyValue("position"))
  return position
end

function SceneNode:SetScale(x, y, z)
  self:SetTransformProperty("scale", x, y, z)
  self:SyncObjectPositionToUI()
  return true
end

function SceneNode:GetScale()
  local scale = UgcDeepCopy(self:GetTransformPropertyValue("scale"))
  return scale
end

function SceneNode:SetRotation(x, y, z)
  self:SetTransformProperty("rotation", x, y, z)
  self:SyncObjectPositionToUI()
  return true
end

function SceneNode:GetRotation()
  local rotation = UgcDeepCopy(self:GetTransformPropertyValue("rotation"))
  return rotation
end

function SceneNode:GetInstanceWorldPosition()
  local instanceobj = self:GetInstanceObj()
  if not instanceobj then
    return {
      x = 0,
      y = 0,
      z = 0
    }
  end
  return instanceobj:GetWorldPosition()
end

function SceneNode:SetWorldPosition(x, y, z)
  self:SetInstanceWorldPosition(x, y, z)
  local localpostion = self:GetInstanceLocalPosition()
  self:SetPosition(localpostion.x, localpostion.y, localpostion.z)
end

function SceneNode:SetInstanceWorldPosition(x, y, z)
  local instanceobj = self:GetInstanceObj()
  if not instanceobj then
    return false
  end
  instanceobj:SetWorldPosition(x, y, z)
  return true
end

function SceneNode:GetInstanceLocalPosition()
  local instanceobj = self:GetInstanceObj()
  if not instanceobj then
    return {
      x = 0,
      y = 0,
      z = 0
    }
  end
  return instanceobj:GetPosition()
end

function SceneNode:GetInstanceLocalScale()
  local instanceobj = self:GetInstanceObj()
  if not instanceobj then
    return {
      x = 1,
      y = 1,
      z = 1
    }
  end
  return instanceobj:GetScale()
end

function SceneNode:GetInstanceLocalRotation()
  local instanceobj = self:GetInstanceObj()
  local rotation = {
    x = 0,
    y = 0,
    z = 0
  }
  if not instanceobj then
    return rotation
  end
  local euler = instanceobj:GetRotationEuler()
  rotation.x = euler.x
  rotation.y = euler.y
  rotation.z = euler.z
  return rotation
end

function SceneNode:SetTransformProperty(propertyname, x, y, z, onlyUI)
  local Transform = self:GetComponentByName("Transform")
  if not Transform then
    return false
  end
  local property = Transform:GetProperty(propertyname)
  if not property then
    return false
  end
  property:SetXYZ(x, y, z, onlyUI)
  return true
end

function SceneNode:GetTransformPropertyValue(propertyname)
  local Transform = self:GetComponentByName("Transform")
  if not Transform then
    return nil
  end
  local property = Transform:GetProperty(propertyname)
  if not property then
    return nil
  end
  return property:GetValue()
end

function SceneNode:GetLocalPosition()
  local Transform = self:GetComponentByName("Transform")
  local pos = {
    x = 0,
    y = 0,
    z = 0
  }
  if Transform then
    pos = Transform:GetProperty("position"):GetValue()
  end
  return Rainbow.Vector3f(pos.x, pos.y, pos.z)
end

function SceneNode:GetPrefabRefer()
  if not self.prefabrefer then
    return nil
  end
  if not self.prefabrefer:IsPrefabValid() then
    return nil
  end
  return self.prefabrefer
end

function SceneNode:DisconnectFromPrefab()
  self.prefabrefer = nil
  self:ReportDirty()
end

function SceneNode:IsReferPrefabRoot()
  local refer = self:GetPrefabRefer()
  if not refer then
    return false
  end
  return refer:IsReferPrefabRoot()
end

function SceneNode:IsPrefabRoot()
  local prefab = self:GetPrefab()
  if not prefab then
    return false
  end
  if not GetInst("SceneTreeInterface"):IsScenePrefab(prefab) then
    return false
  end
  local rootnode = prefab:GetRoot()
  if not rootnode then
    return false
  end
  if rootnode == self then
    return true
  end
  return false
end

function SceneNode:IsPrefabChanged()
  local prefab = self:GetPrefab()
  if not prefab then
    return false
  end
  return prefab:HasPropertyChanged()
end

function SceneNode:HasPropertyChanged()
  return self.IsChanged
end

function SceneNode:GetPrefabUUID()
  if not self.prefabrefer then
    return nil
  end
  return self.prefabrefer:GetPrefabUUID()
end

function SceneNode:IsReferPrefab(uuid)
  if not uuid then
    return false
  end
  if self.children then
    for i = 1, #self.children do
      local ret = self.children[i]:IsReferPrefab(uuid)
      if ret then
        return true
      end
    end
  end
  local referuuid = self:GetPrefabUUID()
  if not referuuid then
    return false
  end
  if referuuid == uuid then
    return true
  end
  return false
end

function SceneNode:CreatePrefabRefer(PrefabUUID, PrefabRootIndex)
  local param = {}
  param.PrefabUUID = PrefabUUID
  param.PrefabRootIndex = PrefabRootIndex
  param.PrefabNodeIndex = PrefabRootIndex
  local refer = ClassList.ScenePrefabRefer.new(param)
  self.prefabrefer = refer
  self:ReportDirty()
end

function SceneNode:MergeComponentCfg()
end

function SceneNode:MergeComponentCfgSimple()
  if not self.components or not self.components then
    return false
  end
  for i = 1, #self.components do
    local param = GetInst("SceneProjectMgr"):GetComponentParam(self.components[i].name)
    self.components[i]:MergeParam(param)
  end
end

function SceneNode:CreateComponent(compname)
  if not compname then
    return nil
  end
  local component = self:NewComponent(compname)
  if not component then
    return nil
  end
  if not self:AddComponent(component) then
    return nil
  end
  if self:GetInstanceObj() then
    self:GetInstanceObj():AddComponent(compname)
  end
  self:ReportDirty()
  return component
end

function SceneNode:CreateComponentByCfg(cfg)
  if not cfg or not cfg.name then
    return nil
  end
  local component = self:NewComponent(cfg.name)
  if not component then
    return nil
  end
  component:UnSerialize(cfg)
  local param = GetInst("SceneProjectMgr"):GetComponentParam(cfg.name)
  component:MergeParam(param)
  if not self:AddComponent(component) then
    return nil
  end
  local gameObject = self:GetInstanceObj()
  if gameObject then
    local default = {}
    default = component:PropertiesToScriptParam()
    local compextraparam
    if component.name == "Model" then
      compextraparam = {}
      compextraparam.isLoad = true
    elseif comp.name == "Physics" then
      compextraparam = {}
      compextraparam.isLoad = true
    end
    gameObject:AddComponent(component.name, default, nil, false, compextraparam)
  end
  self:ReportDirty()
  return component
end

function SceneNode:DeleteComponent(comp)
  if not comp then
    return false
  end
  return self:DeleteComponentByName(comp.name)
end

function SceneNode:DeleteComponentByName(compname)
  if not compname then
    return false
  end
  for i = 1, #self.components do
    if self.components[i].name == compname then
      self.components[i]:OnDeleted()
      table.remove(self.components, i)
      if self:GetInstanceObj() then
        self:GetInstanceObj():RemoveComponent(compname)
      end
      self:ReportDirty()
      return true
    end
  end
  return false
end

function SceneNode:GetComponents()
  return self.components
end

function SceneNode:GetComponentByName(compname)
  for i = 1, #self.components do
    if self.components[i].name == compname then
      return self.components[i]
    end
  end
  return nil
end

function SceneNode:NewComponent(compname)
  local param = {}
  local component = ClassList.SceneComponent.new(param)
  param = GetInst("SceneProjectMgr"):GetComponentParam(compname)
  component:InitParam(compname, param)
  return component
end

function SceneNode:AddComponent(comp)
  if self:GetComponentByName(comp.name) then
    return false
  end
  if not self.components then
    self.components = {}
  end
  table.insert(self.components, comp)
  comp:OnAddedToNode(self)
  return true
end

function SceneNode:HasComponent(compname)
  if self:GetComponentByName(compname) then
    return true
  end
  if not self.children then
    return false
  end
  for i = 1, #self.children do
    local bRet = self.children[i]:HasComponent(compname)
    if bRet then
      return true
    end
  end
  return false
end
