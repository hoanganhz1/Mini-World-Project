local ScenePrefab = ClassEx("ScenePrefab", ClassList.SceneTreeBase)

function ScenePrefab:Init(param)
  self.__type__ = SceneTreeDefine.DataType.AssetPrefab.type
  self.name = GetS(300576)
  self.root = nil
end

function ScenePrefab:SerializeTo(desc, serializetype)
  serializetype = serializetype or SceneTreeDefine.SerializeType.NormalSerialize
  ClassList.SceneTreeBase.SerializeTo(self, desc, serializetype)
  if self.root then
    desc.root = {}
    self.root:SerializeTo(desc.root, serializetype)
  end
end

function ScenePrefab:UnSerialize(cfg)
  ClassList.SceneTreeBase.UnSerialize(self, cfg)
  if cfg.root then
    self.root = ClassList.SceneNode.new({})
    self.root:UnSerialize(cfg.root)
    self.root:SetPrefab(self)
  end
end

function ScenePrefab:CalculateNodeCount()
  local count = self:GetNodeCount(self.root)
  self.nodecount = count
  return count
end

function ScenePrefab:GetOffsetPositionY()
  if not self.root then
    return 0
  end
  local position = self.root:GetPosition()
  local minY = self:GetMinPositionY(self.root)
  local offset = position.y - minY
  return offset
end

function ScenePrefab:GetMinPositionY(node)
  if not node then
    return 0
  end
  local position = node:GetPosition()
  local offset = 0
  if node.children then
    for i = 1, #node.children do
      local y = self:GetMinPositionY(node.children[i])
      if offset > y then
        offset = y
      end
    end
  end
  offset = position.y + offset
  return offset
end

function ScenePrefab:SetupBindMap()
  self.root:AddToBindMap(self)
end

function ScenePrefab:AllObject(objects)
  ClassList.SceneTreeBase.AllObject(self, objects)
  if self.root then
    self.root:AllObject(objects)
  end
end

function ScenePrefab:OnLoaded()
end

function ScenePrefab:CreateInstances()
  if not self.root then
    return
  end
  local changed = false
  self:CreateInstancesFromNode(self.root, false, true)
  threadpool:work(function()
    threadpool:wait(0.1)
    self.root:SetIsChange(changed)
  end)
end

function ScenePrefab:CreateFromNode(node)
  local project = node:GetProject()
  if project then
    self.name = node:GetName()
    self:InitRootNode(project, node)
    self:ReCalculateIndex()
    node:CreatePrefabRefer(self.uuid, self.root:GetIndex())
    node:SetIsChange(false)
    self.root:SetParent(nil)
    self.root:SetIsChange(false)
    return true
  else
    local prefab = node:GetPrefab()
    if not prefab then
      return false
    end
    self.name = node:GetName()
    self:InitRootNode(prefab, node)
    self:ReCalculateIndex()
    node:SetIsChange(false)
    self.root:SetParent(nil)
    self.root:SetIsChange(false)
    return true
  end
  return false
end

function ScenePrefab:InitRootNode(project, node)
  self.root = self:CreateNodeFromNode(node, SceneTreeDefine.CoptNodeMode.NodeToPrefab)
  self.root.parent = nil
  self.root:SetPrefab(self)
end

function ScenePrefab:SyncFromNode(node)
  return self:CreateFromNode(node)
end

function ScenePrefab:SyncToAllReferNode(noCmd)
  local NodeList = GetInst("SceneProjectMgr"):FindAllNodeRefer(self.uuid)
  if not NodeList then
    return
  end
  local oldData = {}
  local newData = {}
  local newNodeList = {}
  for i = 1, #NodeList do
    local data = {}
    data.instanceid = NodeList[i]:GetInstanceId()
    data.uuid = NodeList[i].uuid
    data.nodecfg = GetInst("SceneProjectMgr"):SerializeObject(NodeList[i])
    local parent = NodeList[i]:GetParent()
    data.parent = parent and parent:GetInstanceId()
    data.index = NodeList[i]:GetSortInParent()
    if data.instanceid then
      table.insert(oldData, data)
    end
    if NodeList[i]:IsReferPrefabRoot() then
      local newNode = self:ResetNode(NodeList[i])
      table.insert(newNodeList, newNode)
    end
  end
  for i = 1, #newNodeList do
    local data = {}
    data.instanceid = newNodeList[i]:GetInstanceId()
    data.uuid = NodeList[i].uuid
    data.nodecfg = GetInst("SceneProjectMgr"):SerializeObject(newNodeList[i])
    local parent = newNodeList[i]:GetParent()
    data.parent = parent and parent:GetInstanceId()
    data.index = newNodeList[i]:GetSortInParent()
    if data.instanceid then
      table.insert(newData, data)
    end
  end
  if self.root then
    self.root:SetIsChange(false)
  end
  if not noCmd then
    local curCmd = ClassList.SceneTreeCmdSyncAllReferNode.new({oldData = oldData, newData = newData})
    GetInst("SceneEditorCmdManager"):AddCmd(curCmd)
  end
end

function ScenePrefab:HasPropertyChanged()
  if not self.root then
    return false
  end
  return self.root:HasPropertyChanged()
end

function ScenePrefab:ResetNode(node)
  local project = node:GetProject()
  if not project then
    return nil
  end
  local srcnode = self.root
  if not srcnode then
    return nil
  end
  local newnode = project:CreateNodeFromNode(srcnode, SceneTreeDefine.CoptNodeMode.NormalCopy)
  project:MergeNodeStaticInfo(node, newnode)
  if not node.parent then
    return nil
  end
  local oldSort = node:GetSortInParent()
  local parent = node:GetParent()
  local position = node:GetPosition() or {
    x = 0,
    y = 700,
    z = 0
  }
  project:DeleteNode(node, {})
  newnode:CreatePrefabRefer(self.uuid, self.root:GetIndex())
  newnode:SetPosition(position.x, position.y, position.z)
  newnode:SetParent(parent, oldSort)
  project:CreateInstancesFromNode(newnode, true)
  newnode:SetIsChange(false)
  return newnode
end

function ScenePrefab:GetRoot()
  return self.root
end

function ScenePrefab:CreateNode(nodetype, parent, index)
  if parent == nil then
  end
  local node = ClassList.SceneTreeBase.CreateNode(self, nodetype, parent, index)
  if not self.root then
    self.root = node
    self.root:SetPrefab(self)
  end
  return node
end

function ScenePrefab:DeleteNode(node, deleteds)
  local isroot = false
  if node == self.root then
    isroot = true
  end
  local ret = ClassList.SceneTreeBase.DeleteNode(self, node, deleteds)
  if isroot then
    self.root = nil
  end
  return ret
end

function ScenePrefab:FindNodeByIndex(index)
  if not self.root then
    return nil
  end
  return self.root:FindNodeByIndex(index)
end

function ScenePrefab:FindAllNodeRefer(PrefabUUID, NodeList)
  self:FindAllNodeReferByNode(self.root, PrefabUUID, NodeList)
end

function ScenePrefab:IsReferPrefab(prefabuuid)
  if not prefabuuid then
    return false
  end
  if self:GetUUID() == prefabuuid then
    return true
  end
  if not self.root then
    return false
  end
  return self.root:IsReferPrefab(prefabuuid)
end

function ScenePrefab:InstantiateNode(parant)
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  local newNode = proj:CreateNodeFromNode(self.root, SceneTreeDefine.CoptNodeMode.PrefabInstance)
  newNode:CreatePrefabRefer(self.uuid, self.root:GetIndex())
  proj:ChangeNodeIndex(newNode, SceneTreeDefine.CoptNodeMode.PrefabInstance)
  if proj then
    proj:CreateInstancesFromNode(newNode, false, true)
    if GetInst("SceneTreeInterface"):IsSceneProject(proj) then
      local scene = proj:GetScene()
      if not parant and scene then
        proj:MoveNodeTo(newNode, scene, SceneTreeDefine.NodeMoveMode.AsChild)
      else
        proj:MoveNodeTo(newNode, parant, SceneTreeDefine.NodeMoveMode.AsChild)
      end
    else
      local root = proj:GetRoot()
      if not parant then
        if root and root and root:GetInstanceObj() then
          proj:MoveNodeTo(newNode, root, SceneTreeDefine.NodeMoveMode.AsChild)
        end
      else
        proj:MoveNodeTo(newNode, parant, SceneTreeDefine.NodeMoveMode.AsChild)
      end
    end
  end
  return newNode
end

function ScenePrefab:IsTopNode(node)
  if not node then
    return false
  end
  if node.parent and node.parent == nil then
    return true
  end
  return false
end

function ScenePrefab:GetNodeSortInTree(node)
  local sort = ClassList.SceneTreeBase.GetNodeSortInTree(self, self.root, node)
  return sort
end

function ScenePrefab:HasComponent(compname)
  if not self.root then
    return false
  end
  return self.root:HasComponent(compname)
end

function ScenePrefab:SnapShot()
  local prefabRoot = self.root
  if not prefabRoot then
    return
  end
  if prefabRoot.instanceid then
    local SceneProjectMgr = GetInst("SceneProjectMgr")
    local owid = UGCGetInst("UGCMgr"):GetCurOwid()
    local path = SceneProjectMgr:GenMapPrefabDir(owid)
    local pngPath = path .. "/" .. self.uuid .. ".png_"
    local writePath = gFunc_getStdioFilepath(pngPath)
    GetInst("SceneTreeInterface"):SnapShotActors(prefabRoot.instanceid, writePath)
  end
end
