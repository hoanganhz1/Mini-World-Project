local SceneTreeMainModel = Class("SceneTreeMainModel", ClassList.UIBaseModel)

function SceneTreeMainModel:Create(param)
  return ClassList.SceneTreeMainModel.new(param)
end

function SceneTreeMainModel:Init(param)
  print("SceneTreeMainModel:init")
  self.incomingParam = param.incomingParam or {}
  self.data = {}
  self.curNode = nil
  self.menuNode = nil
  self.rootParam = nil
  self.isShrink = false
  self.SceneTreeMode = SceneTreeDefine.SceneTreeMode.Normal
  self.selectNodes = {}
  self.targetNode = nil
end

function SceneTreeMainModel:ResetData()
  self.data = {}
  self.curNode = nil
  self.menuNode = nil
  self.rootParam = nil
  self.isShrink = false
  self.SceneTreeMode = SceneTreeDefine.SceneTreeMode.Normal
  self.selectNodes = {}
  self.targetNode = nil
end

function SceneTreeMainModel:UpdateData(param)
  self.curNode = nil
  self.rootParam = param
  self.isShrink = false
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if proj then
    if GetInst("SceneTreeInterface"):IsSceneProject(proj) then
      local scene = proj:GetScene()
      if scene then
        self.curNode = scene:FindChild(param.uuid)
      end
    else
      local root = proj:GetRoot()
      if root and root.uuid == param.uuid then
        self.curNode = root
      end
    end
  end
end

function SceneTreeMainModel:GetCurNode()
  return self.curNode
end

function SceneTreeMainModel:SetEditNode(node)
  self.menuNode = node
end

function SceneTreeMainModel:GetEditNode()
  return self.menuNode
end

function SceneTreeMainModel:GetRootParam()
  return self.rootParam
end

function SceneTreeMainModel:SetSceneTreeMode(mode)
  self.SceneTreeMode = mode
end

function SceneTreeMainModel:GetSceneTreeMode()
  return self.SceneTreeMode
end

function SceneTreeMainModel:getNodeById(id)
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if proj then
    return proj:GetNodeByInstanceId(id)
  end
end

function SceneTreeMainModel:ClearSelectNodes()
  self.selectNodes = {}
end

function SceneTreeMainModel:AddSelectNode(node)
  if not node then
    return
  end
  if not node.GetInstanceId then
    return
  end
  self.selectNodes[node:GetInstanceId()] = node
end

function SceneTreeMainModel:SetSelectNode(node)
  if not node then
    return
  end
  if not node.GetInstanceId then
    return
  end
  self.selectNodes = {}
  self.selectNodes[node:GetInstanceId()] = node
end

function SceneTreeMainModel:GetSelectNode()
  return self.selectNodes
end

function SceneTreeMainModel:IsSelectNode(id)
  if self.selectNodes[id] then
    return true
  end
  return false
end

function SceneTreeMainModel:GetEnableEditNode(opType)
  if opType == SceneTreeDefine.SceneTreeUIOpType.Add then
    local enableEditNode
    local level = 1
    local sort = 0
    for key, v in pairs(self.selectNodes) do
      if not enableEditNode then
        enableEditNode = v
        level = v:GetLevel()
        if v.parant then
          sort = v.parant:GetChildSort(v)
        end
      elseif level > v:GetLevel() then
        enableEditNode = v
        level = v:GetLevel()
        if v.parant then
          sort = v.parant:GetChildSort(v)
        end
      elseif v:GetLevel() == level and v.parant then
        local curSort = v.parant:GetChildSort(v)
        if sort > curSort then
          enableEditNode = v
          sort = curSort
        end
      end
    end
    if not enableEditNode and self.curNode then
      return self.curNode
    end
    return enableEditNode
  elseif opType == SceneTreeDefine.SceneTreeUIOpType.Move then
    local enableEditNodes = {}
    local level = 1
    local sort = 0
    
    local function isFatherInSelect(node)
      if not node then
        return false
      end
      local father = node.parent
      while father and father.__type__ ~= SceneTreeDefine.DataType.Scene.type do
        if self.selectNodes[father:GetInstanceId()] then
          return true
        end
        father = father.parent
      end
      return false
    end
    
    for key, v in pairs(self.selectNodes) do
      if not isFatherInSelect(v) then
        table.insert(enableEditNodes, v)
      end
    end
    return enableEditNodes
  end
end

function SceneTreeMainModel:SetTargetNode(node)
  self.targetNode = node
end

function SceneTreeMainModel:GetTargetNode()
  return self.targetNode
end

function SceneTreeMainModel:SetIsShrink(isShrink)
  self.isShrink = isShrink
end

function SceneTreeMainModel:GetIsShrink()
  return self.isShrink
end
