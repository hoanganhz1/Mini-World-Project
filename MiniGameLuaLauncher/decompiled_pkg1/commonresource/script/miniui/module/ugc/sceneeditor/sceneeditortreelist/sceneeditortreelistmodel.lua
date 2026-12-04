local SceneEditorTreeListModel = Class("SceneEditorTreeListModel", ClassList.UIBaseModel)

function SceneEditorTreeListModel:Create(param)
  return ClassList.SceneEditorTreeListModel.new(param)
end

function SceneEditorTreeListModel:Init(param)
  self.super:Init(param)
end

function SceneEditorTreeListModel:GetTreeNodeData()
  local root = GetInst("SceneEditorUIDataCenter"):GetRootNode()
  self.define.NodeList = {}
  local data = self:GetChildrenFromNode(root)
  return data
end

function SceneEditorTreeListModel:GetChildrenFromNode(node)
  local childrenNum = node:GetChildrenCount()
  local childrenList = {}
  for index = 1, childrenNum do
    local childNode = node:GetChildByIndex(index)
    if childNode then
      local children = self:GetChildrenFromNode(childNode)
      table.insert(childrenList, {node = childNode, children = children})
      self.define.NodeList[childNode:GetId()] = childNode
    else
      print("GetChildrenFromNode child index is nil", index)
    end
  end
  return 0 < #childrenList and childrenList or nil
end
