local SceneEditorProject = ClassEx("SceneEditorProject")
g_TestProject = {
  Name = "TestProject",
  CreateTime = "111111",
  ModifyTime = "222222",
  RootNode = {
    Name = "\230\160\185\232\138\130\231\130\185",
    Id = 1001,
    ChildrenList = {
      {
        Name = "\229\173\144\232\138\130\231\130\1851",
        CreateTime = "333333",
        ModifyTime = "444444",
        Id = 1010,
        ComponentList = {
          {
            Name = "\229\143\152\230\141\162\231\187\132\228\187\182",
            Id = "Transform",
            ScriptParam = {
              x = 10,
              y = 10,
              z = 10,
              scalex = 1,
              scaley = 1,
              scalez = 1,
              rotationx = 0,
              rotationy = 0,
              rotationz = 0
            }
          },
          {
            Name = "ScriptHelloworld",
            Id = "ScriptHelloworld",
            ScriptParam = {Age = 18, Name = "\229\188\160\228\184\137"}
          }
        }
      },
      {
        Name = "\229\173\144\232\138\130\231\130\1852",
        CreateTime = "333333",
        ModifyTime = "444444",
        Id = 1011
      }
    }
  }
}

function SceneEditorProject:Init(param)
  self.NodeIndex = 1
  self.ProjectId = param.ProjectId
  self.LibDir = param.LibDir
  self.ProjectType = param.ProjectType
  self.RootNode = self:CreateNode(nil, ENTENUM.OBJECT_TYPE.EMPTY)
  self.CreateTime = os.time()
  self.ModifyTime = self.CreateTime
  self.Name = "NewProject"
end

function SceneEditorProject:GetRoot()
  return self.RootNode
end

function SceneEditorProject:CreateEmptyNode(parent, NodeType)
  parent = parent or self.RootNode
  NodeType = NodeType or ENTENUM.OBJECT_TYPE.EMPTY
  local pos = self:GetLookDirPos(5)
  local NewNode = self:CreateNode(parent, NodeType)
  self:OnNodeCreated(NewNode, pos)
  return NewNode
end

function SceneEditorProject:CreateNodeByPrefab(parent, Prefab)
  parent = parent or self.RootNode
  local PrefabRoot = Prefab:GetRoot()
  local ChildCount = PrefabRoot:GetChildrenCount()
  if 0 < ChildCount then
    local FirstNode = PrefabRoot:GetChildByIndex(1)
    if FirstNode then
      local MemberList = FirstNode:SaveMember()
      local NodeType = FirstNode:GetType()
      local NewNode = self:CreateNode(parent, NodeType)
      local NewNodeId = NewNode:GetId()
      NewNode:ParseByParam(MemberList)
      NewNode:SetId(NewNodeId)
      NewNode:SetRefPrefabId(Prefab:GetId())
      for i = 1, count do
        local ChildNode = NewNode:GetChildByIndex(i)
        self:ReAllocNodeIdCascade(ChildNode)
      end
      self:OnNodeCreated(NewNode)
      return NewNode
    end
  end
  return nil
end

function SceneEditorProject:DeleteNodeById(NodeId)
  local Node = self:FindNode(NodeId)
  self:OnNodeDeleted(Node)
  local bRet = self.RootNode:CascadeDeleteChildById(NodeId)
  return bRet
end

function SceneEditorProject:DeleteNode(Node)
  local parent = Node:GetParent()
  if not parent then
    return false
  end
  self:OnNodeDeleted(Node)
  local bRet = parent:DeleteChild(Node:GetId())
  return bRet
end

function SceneEditorProject:FindNode(NodeId)
  if not self.RootNode then
    return
  end
  local func
  
  function func(node)
    local ChildCount = node:GetChildrenCount()
    local tmpNode
    for index = 1, ChildCount do
      local child = node:GetChildByIndex(index)
      if child:GetId() == NodeId then
        tmpNode = child
      else
        tmpNode = func(child)
      end
      if tmpNode then
        break
      end
    end
    return tmpNode
  end
  
  return func(self.RootNode)
end

function SceneEditorProject:GetLookDirPos(distance)
  print("GetLookDirPos:")
  local dir = CurMainPlayer:getLookDir()
  local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
  local pos = {}
  pos.x = x + dir.x * distance
  pos.y = y + dir.y * distance + 100
  pos.z = z + dir.z * distance
  return pos
end

function SceneEditorProject:Load()
  local fullpath = self:GetFullPath()
  local SerializeStr = SceneEditorReadFile(fullpath)
  local ProjectData = SceneEditorDeSerialize(SerializeStr)
  self:ParseByParam(ProjectData)
end

function SceneEditorProject:Save(TempProject)
  print("SceneEditorProject:Save:", self.ProjectId)
  local MemberList = self:SaveMember()
  local SerializeStr = SceneEditorSerialize(MemberList)
  local fullpath = self:GetFullPath()
  SceneEditorSaveFile(fullpath, SerializeStr)
  return true
end

function SceneEditorProject:ParseByParam(param)
  self.ProjectId = param.ProjectId
  self.NodeIndex = param.NodeIndex or 0
  self.LibDir = param.LibDir
  self.ProjectType = param.ProjectType
  self.CreateTime = param.CreateTime
  self.ModifyTime = param.ModifyTime
  self.Name = param.Name
  self.RootNode = self:NewNode(1, ENTENUM.OBJECT_TYPE.EMPTY, "RootNode")
  self.RootNode:ParseByParam(param.RootNode)
end

function SceneEditorProject:SaveMember()
  local MemberList = {}
  MemberList.ProjectId = self.ProjectId
  MemberList.NodeIndex = self.NodeIndex
  MemberList.LibDir = self.LibDir
  MemberList.ProjectType = self.ProjectType
  MemberList.CreateTime = self.CreateTime
  MemberList.ModifyTime = self.ModifyTime
  MemberList.Name = self.Name
  MemberList.RootNode = self.RootNode:SaveMember()
  return MemberList
end

function SceneEditorProject:NewNode(Id, NodeType, Name)
  local param = {
    Id = Id,
    Type = NodeType,
    Name = Name
  }
  local NewNode = ClassList.SceneEditorNode.new(param)
  return NewNode
end

function SceneEditorProject:CreateNode(parent, NodeType)
  local bIsRoot = parent == nil
  local NodeId = self:GenNodeId(bIsRoot)
  local NewNode = self:NewNode(NodeId, NodeType, "NewNode")
  if bIsRoot then
    NewNode:SetName("RootNode")
  else
    parent:AddChild(NewNode)
  end
  return NewNode
end

function SceneEditorProject:ReAllocNodeIdCascade(Node)
  if Node then
    local NodeId = self:GenNodeId(false)
    Node:SetId(NodeId)
    local ChildCount = Node:GetChildrenCount()
    for i = 1, ChildCount do
      local Child = Node:GetChildByIndex(i)
      if Child then
        self:ReAllocNodeIdCascade(Child)
      end
    end
  end
end

function SceneEditorProject:OnNodeCreated(Node, pos)
  if Node:GetObjId() == 0 then
    local objType = Node:GetType()
    local VirtualNode = GetInst("ComponentsMgr"):CreateGameObject(objType)
    if VirtualNode then
      print("OnNodeCreated:xxx")
      local UITextureComponent = VirtualNode:GetComponent("UITextureComponent")
      if UITextureComponent then
        UITextureComponent:SetTexture("10003")
      end
      pos = pos or {
        x = 0,
        y = 0,
        z = 0
      }
      pos.x = math.floor(pos.x / 100)
      pos.y = math.floor(pos.y / 100)
      pos.z = math.floor(pos.z / 100)
      local TransformComponent = VirtualNode:GetComponent("Transform")
      if TransformComponent then
        print(pos)
        TransformComponent:SetLocalPosition(pos.x, pos.y, pos.z)
      end
      Node:SetObjId(VirtualNode._objId)
      Node:SetVirtualNode(VirtualNode)
      local ComponentList = VirtualNode:GetAllComponent()
      for i = 1, #ComponentList do
        local CompName = ComponentList[i].name
        local CompData = GetInst("ComponentsMgr"):GetComponentDataByName(CompName)
        local CompParam = CompData and CompData.propertys or nil
        Node:AddComponent(SceneEditorComponentType.Script, CompName, CompParam)
      end
      local ChildCount = Node:GetChildrenCount()
      for i = 1, ChildCount do
        local Child = Node:GetChildByIndex(i)
        if Child then
          self:OnNodeCreated(Child)
        end
      end
    end
  end
end

function SceneEditorProject:OnNodeDeleted(Node)
  local ObjId = Node:GetObjId()
  local VirtualNode = Node:GetVirtualNode()
  if 0 < ObjId and VirtualNode then
    VirtualNode:DestroyGameObject()
  end
  local ChildCount = Node:GetChildrenCount()
  for i = 1, ChildCount do
    local Child = Node:GetChildByIndex(i)
    if Child then
      self:OnNodeDeleted(Child)
    end
  end
end

function SceneEditorProject:GetId()
  return self.ProjectId
end

function SceneEditorProject:GetType()
  return self.ProjectType
end

function SceneEditorProject:GetCreateTime()
  return self.CreateTime
end

function SceneEditorProject:GetModifyTime()
  return self.ModifyTime
end

function SceneEditorProject:SetModifyTime(ModifyTime)
  self.ModifyTime = ModifyTime
end

function SceneEditorProject:GetName()
  return self.Name
end

function SceneEditorProject:SetName(Name)
  self.Name = Name
end

function SceneEditorProject:GetFullPath()
  local filetype = {"scene", "prefab"}
  local fullpath = self.LibDir .. "/" .. self.ProjectId
  fullpath = fullpath .. "." .. filetype[self.ProjectType]
  return fullpath
end

function SceneEditorProject:GenNodeId(bIsRoot)
  if bIsRoot then
    return 1
  else
    self.NodeIndex = self.NodeIndex + 1
    return self.NodeIndex
  end
end
