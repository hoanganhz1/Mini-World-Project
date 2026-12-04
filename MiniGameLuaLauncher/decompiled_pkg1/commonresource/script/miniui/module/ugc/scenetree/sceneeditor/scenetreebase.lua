local SceneTreeBase = ClassEx("SceneTreeBase", ClassList.SceneObject)

function SceneTreeBase:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Empty.type
  self.uuid = param.uuid
  self.uin = param.uin
  self.name = "NewSceneTree"
  self.libdir = nil
  self.nodeindex = 0
  self.createtime = os.time()
  self.modifytime = self.createtime
  self.nodecount = 0
  self.componentcount = 0
  self.version = SceneTreeDefine.Version
  self.instance_node_map = {}
  self.dirty = false
  self.forcesave = false
end

local function CopyMember(src, desc, serializetype)
  if serializetype ~= SceneTreeDefine.SerializeType.NodeCopy then
    desc.uuid = src.uuid and src.uuid or desc.uuid
    desc.createtime = src.createtime and src.createtime or desc.createtime
    desc.modifytime = src.modifytime and src.modifytime or desc.modifytime
  end
  desc.uin = src.uin and src.uin or desc.uin
  desc.nodeindex = src.nodeindex and src.nodeindex or desc.nodeindex
  desc.nodecount = src.nodecount and src.nodecount or desc.nodecount
  desc.componentcount = src.componentcount and src.componentcount or desc.componentcount
  desc.version = src.version and src.version or desc.version
end

function SceneTreeBase:SetForceSave(force)
  self.forcesave = force
end

function SceneTreeBase:SetDirty(dirty)
  self.dirty = dirty
end

function SceneTreeBase:IsDirty()
  return self.dirty
end

function SceneTreeBase:ReportDirty()
  self.dirty = true
end

function SceneTreeBase:HasPropertyChanged()
  return false
end

function SceneTreeBase:UpdateVersion()
  self.version = SceneTreeDefine.Version
end

function SceneTreeBase:SerializeTo(desc, serializetype)
  CopyMember(self, desc, serializetype)
  ClassList.SceneObject.SerializeTo(self, desc, serializetype)
end

function SceneTreeBase:UnSerialize(cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  ClassList.SceneObject.UnSerialize(self, cfg)
end

function SceneTreeBase:AllObject(objects)
  table.insert(objects, self)
end

function SceneTreeBase:GetNodeCount(node)
  if not node then
    return 0
  end
  local count = 1
  if not node.children then
    return count
  end
  for i = 1, #node.children do
    local temp = self:GetNodeCount(node.children[i])
    count = count + temp
  end
  return count
end

function SceneTreeBase:CalculateObjectCount(objects)
  self.nodecount = 0
  self.componentcount = 0
  for i = 1, #objects do
    if GetInst("SceneTreeInterface"):IsSceneNode(objects[i]) then
      self.nodecount = self.nodecount + 1
    elseif GetInst("SceneTreeInterface"):IsSceneComponent(objects[i]) then
      self.componentcount = self.componentcount + 1
    end
  end
end

function SceneTreeBase:ReCalculateIndex()
  local objects = {}
  local maxindex = 0
  self:AllObject(objects)
  for i = 1, #objects do
    local obj = objects[i]
    if obj and obj.index and maxindex < obj.index then
      maxindex = obj.index
    end
  end
  self.nodeindex = maxindex
end

function SceneTreeBase:SetLibDir(libdir)
  self.libdir = libdir
end

function SceneTreeBase:OnLoaded()
end

function SceneTreeBase:OnCreated()
end

function SceneTreeBase:OnSave()
end

function SceneTreeBase:OnDeleted()
end

function SceneTreeBase:ToTable()
  local luaTable = {}
  self:CopyMember(self, luaTable)
  return luaTable
end

function SceneTreeBase:ToJson()
  local luaTable = self:ToTable()
  return GetInst("SceneTreeFileMgr"):table2json(luaTable)
end

function SceneTreeBase:InitFromTable(cfg, mode)
  if not cfg then
    return false
  end
end

function SceneTreeBase:CreateInstances()
end

function SceneTreeBase:CreateInstancesFromNode(node, bRetainId, inprefab)
  if not node then
    return
  end
  local objects = {}
  node:AllNode(objects)
  for i = 1, #objects do
    local object = objects[i]
    if object.instanceparam then
      local objid = bRetainId and object.instanceid or nil
      local gameObject = GetInst("SceneTreeInterface"):CreateGameObjectFromSceneNode(object, objid, inprefab)
      local localposition = object:GetLocalPosition()
      local localscale = object:GetScale()
      local localRotation = object:GetRotation()
      self:NodeBindInstance(object, gameObject, object.instanceparam)
      object:SetPosition(localposition.x, localposition.y, localposition.z)
      object:SetScale(localscale.x, localscale.y, localscale.z)
      object:SetRotation(localRotation.x, localRotation.y, localRotation.z)
    end
  end
end

function SceneTreeBase:MergeNodeStaticInfo(src, desc)
  if not src or not desc then
    return false
  end
  self:CopyStaticInfo(src, desc)
  if src.children and desc.children then
    for i = 1, #desc.children do
      if src.children[i] then
        self:MergeNodeStaticInfo(src.children[i], desc.children[i])
      else
        self:ChangeNodeIndex(desc.children[i], SceneTreeDefine.CoptNodeMode.PrefabInstance)
      end
    end
  end
end

function SceneTreeBase:CopyStaticInfo(src, desc)
  desc.index = src.index and src.index or desc.index
  desc.instanceid = src.instanceid and src.instanceid or desc.instanceid
  desc.uuid = src.uuid and src.uuid or desc.uuid
  desc.name = src.name and src.name or desc.name
end

function SceneTreeBase:MergeNodeComponentCfg(node)
  if not node then
    return false
  end
end

function SceneTreeBase:CreateNode(nodetype, parent, index)
  local param = {}
  param.uuid = GetInst("SceneTreeUUIDMgr"):GenUUIDBase()
  if index then
    param.index = index
  else
    param.index = self:GetNodeIndex()
  end
  local node = ClassList.SceneNode.new(param)
  node:SetParent(parent)
  return node
end

function SceneTreeBase:CreateNodeFromNode(srcnode, copymode, index)
  local nodecfg = {}
  srcnode:SerializeTo(nodecfg, SceneTreeDefine.SerializeType.NodeCopy)
  local newNode = self:CreateNode(SceneTreeDefine.NodeType.Empty, nil, index)
  newNode:UnSerialize(srcnode)
  copymode = copymode or SceneTreeDefine.CoptNodeMode.NormalCopy
  return newNode
end

function SceneTreeBase:ChangeNodeIndex(node, copymode)
  if not node then
    return
  end
  if "table" ~= type(node) then
    return
  end
  if node.__type__ and node.__type__ == SceneTreeDefine.DataType.Node.type then
    node.index = self:GetNodeIndex()
    if not copymode or copymode == SceneTreeDefine.CoptNodeMode.NormalCopy then
    end
    if copymode and copymode == SceneTreeDefine.CoptNodeMode.PrefabInstance then
      node:SetInstanceId(nil)
    end
    if node.children then
      for i = 1, #node.children do
        self:ChangeNodeIndex(node.children[i], copymode)
      end
    end
  end
end

function SceneTreeBase:DeleteNode(node, deleteds)
  if not node then
    return false
  end
  local instanceid = tostring(node:GetInstanceId())
  if not instanceid then
    return false
  end
  if deleteds[instanceid] then
    return false
  end
  for i = #node.children, 1, -1 do
    self:DeleteNode(node.children[i], deleteds)
  end
  if not node:GetInstanceObj() and not self:IsTopNode(node) then
    return false
  end
  local instanceid = tostring(node:GetInstanceId())
  if self.instance_node_map[tostring(instanceid)] then
    self.instance_node_map[tostring(instanceid)] = nil
  end
  node:Destroy()
  deleteds[instanceid] = true
  return false
end

function SceneTreeBase:DeleteNodes(nodes)
  if not nodes or not nodes[1] then
    return false
  end
  local deleteds = {}
  local ignores = {}
  for i = 1, #nodes do
    if self:CheckInList(nodes[i].parent, nodes) then
      ignores[i] = true
    end
  end
  for i = 1, #nodes do
    if not ignores[i] then
      self:DeleteNode(nodes[i], deleteds)
    end
  end
  return true
end

function SceneTreeBase:CopyNodes(nodes)
  if not nodes or not nodes[1] then
    return false
  end
  local copieds = {}
  local newNodes = {}
  local ignores = {}
  for i = 1, #nodes do
    if self:CheckInList(nodes[i].parent, nodes) then
      ignores[i] = true
    end
  end
  local isPrefab = GetInst("SceneTreeInterface"):IsScenePrefab(self)
  for i = 1, #nodes do
    if not ignores[i] then
      local newnode = self:CopyNode(nodes[i], copieds)
      if newnode then
        local localposition = newnode:GetLocalPosition()
        table.insert(newNodes, newnode)
        self:NodeSetParent(newnode, nodes[i]:GetParent())
        self:CreateInstancesFromNode(newnode, false, isPrefab)
        if nodes[i]:GetInstanceObj() and nodes[i]:GetInstanceObj():GetActor() then
          if ClientGameMgr:getCurGame():getName() == "UGCModeGame" then
            local adsortType = ClientGameMgr:getCurGame():GetAdsorptionType()
            local actor = nodes[i]:GetInstanceObj():GetActor()
            local vector = ClientGameMgr:getCurGame():GetSelectBoundSize()
            local lookDir = CurMainPlayer:getLookDir()
            local pos = {
              x = localposition.x,
              y = localposition.y,
              z = localposition.z
            }
            if math.abs(lookDir.z) > math.abs(lookDir.x) then
              if lookDir.z > 0 then
                pos.x = pos.x + vector.x
              else
                pos.x = pos.x - vector.x
              end
            elseif lookDir.x > 0 then
              pos.z = pos.z - vector.z
            else
              pos.z = pos.z + vector.z
            end
            if adsortType == SceneEditorUIDef.adsorbMode.mesh then
              local x, y, z = CoordDivBlock(pos.x, pos.y, pos.z)
              pos = {
                x = x * 100 + 50,
                y = pos.y,
                z = z * 100 + 50
              }
            end
            newnode:SetPosition(pos.x, pos.y, pos.z)
          else
            newnode:SetPosition(localposition.x + 200, localposition.y + 0, localposition.z)
          end
        else
          newnode:SetPosition(localposition.x + 200, localposition.y + 0, localposition.z)
        end
      end
    end
  end
  return true, newNodes
end

function SceneTreeBase:CopyNode(node, copieds)
  local nodeindex = node:GetIndex()
  if copieds[nodeindex] then
    return nil
  end
  node:GetAllNodeIndex(copieds)
  local newnode = self:CreateNodeFromNode(node, SceneTreeDefine.CoptNodeMode.NormalCopy, 0)
  self:ChangeNodeIndex(newnode, SceneTreeDefine.CoptNodeMode.NormalCopy)
  local name = newnode:GetName()
  name = self:CopyName(name, newnode:GetIndex())
  newnode:SetName(name)
  return newnode
end

function SceneTreeBase:CopyName(name, nodeindex)
  local s, e, number = string.find(name, "(%d+)")
  if number and number ~= "" then
    number = tonumber(number) + 1
    name = string.sub(name, 1, s - 1)
  else
    number = 1
  end
  number = nodeindex
  name = name .. number
  return name
end

function SceneTreeBase:CheckInList(node, list)
  if not node then
    return false
  end
  for i = 1, #list do
    if node == list[i] then
      return true
    end
  end
  local parent = node:GetParent()
  if not parent then
    return false
  end
  return self:CheckInList(parent, list)
end

function SceneTreeBase:GroupNodes(nodes)
  if not nodes or not nodes[1] then
    return nil
  end
  if #nodes == 1 then
    return nil
  end
  local ignores = {}
  for i = 1, #nodes do
    if self:CheckInList(nodes[i].parent, nodes) then
      ignores[i] = true
    end
  end
  if #nodes - #ignores <= 1 then
    return nil
  end
  local emptyNodePos = {
    x = 0,
    y = 0,
    z = 0
  }
  local poscount = 0
  for i = #nodes, 1, -1 do
    local worldpos = nodes[i]:GetInstanceWorldPosition()
    poscount = poscount + 1
    emptyNodePos.x = emptyNodePos.x + worldpos.x
    emptyNodePos.y = emptyNodePos.y + worldpos.y
    emptyNodePos.z = emptyNodePos.z + worldpos.z
    nodes[i].SortInTree = self:GetNodeSortInTree(nodes[i])
  end
  emptyNodePos.x = emptyNodePos.x / poscount
  emptyNodePos.y = emptyNodePos.y / poscount
  emptyNodePos.z = emptyNodePos.z / poscount
  table.sort(nodes, function(a, b)
    return a.SortInTree < b.SortInTree
  end)
  local emptynode
  for i = 1, #nodes do
    if not ignores[i] then
      if not emptynode then
        local emptyactor = Services.NodeService.CreateGameObjectDefault(ObjType.Empty)
        emptynode = self:CreateNode(SceneTreeDefine.NodeType.Empty, nodes[i].parent)
        emptynode:SetName(GetS(300578))
        self:NodeBindInstance(emptynode, emptyactor, {
          objtype = ObjType.Empty,
          meshtype = 0
        })
        emptynode:SetWorldPosition(emptyNodePos.x, emptyNodePos.y, emptyNodePos.z)
      end
      self:NodeSetParent(nodes[i], emptynode)
    end
  end
  return emptynode
end

function SceneTreeBase:UnGroupNode(nodes, bRetainParent)
  if not nodes then
    return nil
  end
  local node = nodes[1]
  if not (node and node.children) or not node.parent then
    return nil
  end
  local returnnodes = {}
  for i = 1, #node.children do
    table.insert(returnnodes, node.children[i])
  end
  for i = 1, #returnnodes do
    self:NodeSetParent(returnnodes[i], node.parent)
  end
  if not bRetainParent then
    node:SetParent(nil)
    local instanceid = tostring(node:GetInstanceId())
    if self.instance_node_map[tostring(instanceid)] then
      self.instance_node_map[tostring(instanceid)] = nil
    end
    node:Destroy(true)
  end
  return returnnodes
end

function SceneTreeBase:NodeSetParent(node, parent, index)
  if not node then
    return false
  end
  node:SetParent(parent, index)
  return true
end

function SceneTreeBase:MoveNodeTo(srcnode, targetnode, mode)
  if not (srcnode and targetnode) or not mode then
    return false
  end
  if srcnode == targetnode then
    return false
  end
  if mode == SceneTreeDefine.NodeMoveMode.AsChild then
    self:NodeSetParent(srcnode, targetnode)
  else
    local parent = targetnode:GetParent()
    if not parent then
      return false
    end
    local sort = parent:GetChildSort(targetnode)
    if not sort then
      return false
    end
    if mode == SceneTreeDefine.NodeMoveMode.Down then
      sort = sort + 1
    end
    if srcnode:GetParent() == parent and sort == srcnode:GetSortInParent() then
      return
    end
    self:NodeSetParent(srcnode, parent, sort)
  end
  return true
end

function SceneTreeBase:FindAllNodeRefer(PrefabUUID)
end

function SceneTreeBase:FindAllNodeReferByNode(node, PrefabUUID, NodeList)
  if not node then
    return nil
  end
  node:FindNodesByPrefabUUID(PrefabUUID, NodeList)
end

function SceneTreeBase:NodeBindInstance(node, instance, param)
  if not node or not instance then
    return false
  end
  local instanceid = node:BindInstance(instance, param)
  if not instanceid or instanceid == 0 then
    return false
  end
  instanceid = tostring(instanceid)
  self.instance_node_map[instanceid] = node
  return true
end

function SceneTreeBase:AddNodeToBindMap(node, instanceid)
  self.instance_node_map[tostring(instanceid)] = node
end

function SceneTreeBase:NodeDisBindInstance(node)
  local instanceid = node:GetInstanceId()
  if not instanceid or 0 == instanceid then
    return
  end
  node:DisBindInstance()
  self.instance_node_map[tostring(instanceid)] = nil
  return true
end

function SceneTreeBase:GetNodeByInstanceId(instanceid)
  local node = self.instance_node_map[tostring(instanceid)]
  return node
end

function SceneTreeBase:GetNodeSortInTree(root, node)
  if not root or not node then
    return 0
  end
  local sort = 0
  local GetChildSort
  
  function GetChildSort(parent, child)
    sort = sort + 1
    if parent == child then
      return true
    end
    if not parent.children or not parent.children[1] then
      return false
    end
    for i = 1, #parent.children do
      if GetChildSort(parent.children[i], child) then
        return true
      end
    end
    return false
  end
  
  GetChildSort(root, node)
  return sort
end

function SceneTreeBase:GetNodeIndex()
  self.nodeindex = self.nodeindex + 1
  return self.nodeindex
end
