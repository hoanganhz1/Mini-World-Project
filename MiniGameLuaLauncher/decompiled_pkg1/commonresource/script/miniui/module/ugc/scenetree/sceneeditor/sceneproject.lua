local SceneProject = ClassEx("SceneProject", ClassList.SceneTreeBase)

function SceneProject:Init(param)
  self.__type__ = SceneTreeDefine.DataType.AssetScene.type
  self.name = "NewProject"
  self.scene = nil
end

function SceneProject:SerializeTo(desc, serializetype)
  if not self.forcesave and not self.dirty then
    return
  end
  serializetype = serializetype or SceneTreeDefine.SerializeType.NormalSerialize
  ClassList.SceneTreeBase.SerializeTo(self, desc, serializetype)
  if self.scene then
    desc.scene = {}
    self.scene:SerializeTo(desc.scene, serializetype, self.forcesave)
  end
  self.forcesave = false
  self.dirty = false
end

function SceneProject:UnSerialize(cfg)
  ClassList.SceneTreeBase.UnSerialize(self, cfg)
  if cfg.scene then
    self.scene = ClassList.SceneScene.new({})
    self.scene:UnSerialize(cfg.scene)
    self.scene:InitProject(self)
  end
end

function SceneProject:CalculateNodeCount()
  local count = self:GetNodeCount(self.scene)
  self.nodecount = count
  return count
end

function SceneProject:SetupBindMap()
  self.scene:AddToBindMap(self)
end

function SceneProject:AllObject(objects)
  ClassList.SceneTreeBase.AllObject(self, objects)
  if SceneTreeDefine.Version == SceneTreeDefine.Version_1 and self.scene then
    self.scene:AllObject(objects)
  end
end

function SceneProject:CopyMember(src, desc)
end

function SceneProject:CreateInstances()
  self:CreateInstancesFromNode(self.scene, true)
end

function SceneProject:OnCreated()
  self:InitScene()
end

function SceneProject:OnLoaded()
end

function SceneProject:InitScene()
  local param = {}
  param.uuid = GetInst("SceneTreeUUIDMgr"):GenUUIDBase()
  param.project = self
  self.scene = ClassList.SceneScene.new(param)
end

function SceneProject:GetScene()
  return self.scene
end

function SceneProject:ToTable()
  local luaTable = {}
  self:CopyMember(self, luaTable)
  return luaTable
end

function SceneProject:ToJson()
  local luaTable = self:ToTable()
  return GetInst("SceneTreeFileMgr"):table2json(luaTable)
end

function SceneProject:InitFromTable(cfg, mode)
  if not cfg then
    return false
  end
end

function SceneProject:CreateNode(nodetype, parent, index)
  if parent == nil then
    parent = self.scene
  end
  local node = ClassList.SceneTreeBase.CreateNode(self, nodetype, parent, index)
  return node
end

function SceneProject:FindNodeByIndex(index)
  if not self.scene then
    return nil
  end
  return self.scene:FindNodeByIndex(index)
end

function SceneProject:FindAllNodeRefer(PrefabUUID, NodeList)
  self:FindAllNodeReferByNode(self.scene, PrefabUUID, NodeList)
end

function SceneProject:IsTopNode(node)
  if not node then
    return false
  end
  if node.parent and node.parent == self.scene then
    return true
  end
  return false
end

function SceneProject:GetNodeSortInTree(node)
  local sort = ClassList.SceneTreeBase.GetNodeSortInTree(self, self.scene, node)
  return sort
end

function SceneProject:HasComponent(compname)
  if not self.scene then
    return false
  end
  return self.scene:HasComponent(compname)
end
