local SceneEditorNode = ClassEx("SceneEditorNode")

function SceneEditorNode:Init(param)
  self.Id = param.Id
  self.Type = param.Type
  self.Name = param.Name
  self.parent = nil
  self.RefPrefabId = 0
  self.ObjId = 0
  self.ComponentIndex = 1
  self.ChildrenList = {}
  self.ComponentList = {}
  self.VirtualNode = nil
end

function SceneEditorNode:GetParent()
  return self.parent
end

function SceneEditorNode:GetChildrenCount()
  return #self.ChildrenList
end

function SceneEditorNode:GetChildByIndex(index)
  return self.ChildrenList[index]
end

function SceneEditorNode:CreateComponent(Type, ComponentName, ScriptParam)
  local NewComp = self:AddComponent(Type, ComponentName, ScriptParam)
  if self:GetVirtualNode() then
    self:GetVirtualNode():AddComponent(ComponentName)
  end
  return NewComp
end

function SceneEditorNode:DeleteComponentById(ComponentId)
  for i = 1, #self.ComponentList do
    if self.ComponentList[i].Id == ComponentId then
      table.remove(self.ComponentList, i)
      return true
    end
  end
  return false
end

function SceneEditorNode:GetComponentCount()
  return #self.ComponentList
end

function SceneEditorNode:GetComponentByIndex(index)
  return self.ComponentList[index]
end

function SceneEditorNode:GetComponentById(ComponentId)
  for i = 1, #self.ComponentList do
    if self.ComponentList[i].Id == ComponentId then
      return self.ComponentList[i]
    end
  end
  return nil
end

function SceneEditorNode:GetComponentByName(ComponentName)
  for i = 1, #self.ComponentList do
    if self.ComponentList[i].Name == ComponentName then
      return self.ComponentList[i]
    end
  end
  return nil
end

function SceneEditorNode:ParseByParam(param)
  self.Id = param.Id
  self.Type = param.Type
  self.Name = param.Name
  self.RefPrefabId = param.RefPrefabId
  self.ObjId = param.ObjId
  self.ComponentIndex = param.ComponentIndex
  self.ComponentList = {}
  if param.ComponentList then
    for i = 1, #param.ComponentList do
      local ComponentData = param.ComponentList[i]
      self:CreateComponentByParam(ComponentData)
    end
  end
  self.ChildrenList = {}
  if param.ChildrenList then
    for i = 1, #param.ChildrenList do
      local ChildData = param.ChildrenList[i]
      self:CreateChildByParam(ChildData)
    end
  end
end

function SceneEditorNode:SaveMember()
  local MemberList = {}
  MemberList.Id = self.Id
  MemberList.Type = self.Type
  MemberList.Name = self.Name
  MemberList.RefPrefabId = self.RefPrefabId
  MemberList.ObjId = self.ObjId
  MemberList.ComponentIndex = self.ComponentIndex
  if self.ComponentList and #self.ComponentList > 0 then
    MemberList.ComponentList = {}
    for i = 1, #self.ComponentList do
      local ComMember = self.ComponentList[i]:SaveMember()
      table.insert(MemberList.ComponentList, ComMember)
    end
  end
  if self.ChildrenList and 0 < #self.ChildrenList then
    MemberList.ChildrenList = {}
    for i = 1, #self.ChildrenList do
      local ChildMember = self.ChildrenList[i]:SaveMember()
      table.insert(MemberList.ChildrenList, ChildMember)
    end
  end
  return MemberList
end

function SceneEditorNode:ParseBySerializeStr(SerializeStr)
  self.Name = "xxx"
end

function SceneEditorNode:ToSerializeStr()
  local SerializeStr = "111"
  return SerializeStr
end

function SceneEditorNode:CreateChildByParam(param)
  local ChildNode = self:NewNode()
  ChildNode:ParseByParam(param)
  self:AddChild(ChildNode)
  return ChildNode
end

function SceneEditorNode:DeleteChild(ChildId)
  for i = 1, #self.ChildrenList do
    local Child = self.ChildrenList[i]
    if Child and Child.Id == ChildId then
      table.remove(self.ChildrenList, i)
      return true
    end
  end
  return false
end

function SceneEditorNode:DeleteChildByIndex(index)
  if self.ChildrenList[index] then
    table.remove(self.ChildrenList, index)
  end
end

function SceneEditorNode:CascadeDeleteChildById(ChildId)
  for i = 1, self.ChildrenList do
    if self.ChildrenList[i] then
      if self.ChildrenList[i].Id == ChildId then
        table.remove(self.ChildrenList[i], i)
        return true
      else
        local ret = self.ChildrenList[i]:CascadeDeleteChildById(ChildId)
        if ret then
          return true
        end
      end
    end
  end
  return false
end

function SceneEditorNode:CreateComponentBySerializeStr(SerializeStr)
end

function SceneEditorNode:CreateComponentByParam(param)
  local NewComponent = self:NewComponent()
  NewComponent:ParseByParam(param)
  self:InsertComponent(NewComponent)
end

function SceneEditorNode:OnComponentParamModified(ComponentName, key, value)
  print("OnComponentParamModified: ComponentName = ", ComponentName, ", key = ", key, ", value = ", value)
  if self:GetVirtualNode() then
    local data = {}
    data[key] = value
    self:GetVirtualNode():CallOnPropertysChange(ComponentName, data)
  end
end

function SceneEditorNode:NewNode()
  local param = {Id = 0, Name = "NewNode"}
  local NewNode = ClassList.SceneEditorNode.new(param)
  return NewNode
end

function SceneEditorNode:AddChild(ChildNode)
  table.insert(self.ChildrenList, ChildNode)
  ChildNode.parent = self
end

function SceneEditorNode:GenComponentId()
  local NewId = self.ComponentIndex
  self.ComponentIndex = self.ComponentIndex + 1
  return NewId
end

function SceneEditorNode:NewComponent()
  local param = {}
  local NewComponent = ClassList.SceneEditorComponent.new(param)
  return NewComponent
end

function SceneEditorNode:AddComponent(Type, ComponentName, ScriptParam)
  local NewComp = self:NewComponent()
  local Id = self:GenComponentId()
  NewComp:SetId(Id)
  NewComp:SetType(Type)
  NewComp:SetName(ComponentName)
  NewComp:SetScriptParam(ScriptParam)
  self:InsertComponent(NewComp)
  return NewComp
end

function SceneEditorNode:InsertComponent(component)
  table.insert(self.ComponentList, component)
  component:SetOwner(self)
  return Component
end

function SceneEditorNode:SetId(strId)
  self.Id = strId
end

function SceneEditorNode:GetId()
  return self.Id
end

function SceneEditorNode:GetType()
  return self.Type
end

function SceneEditorNode:SetType(Type)
  self.Type = Type
end

function SceneEditorNode:SetRefPrefabId(RefPrefabId)
  self.RefPrefabId = RefPrefabId
end

function SceneEditorNode:GetRefPrefabId()
  return self.RefPrefabId
end

function SceneEditorNode:SetObjId(ObjId)
  self.ObjId = ObjId
end

function SceneEditorNode:GetObjId()
  return self.ObjId
end

function SceneEditorNode:SetVirtualNode(VirtualNode)
  self.VirtualNode = VirtualNode
end

function SceneEditorNode:GetVirtualNode()
  if not self.VirtualNode then
    self.VirtualNode = GetInst("ComponentsMgr"):GetVirtualNode(self.ObjId)
  end
  return self.VirtualNode
end

function SceneEditorNode:SetName(Name)
  self.Name = Name
end

function SceneEditorNode:GetName()
  return self.Name
end
