local SceneEditorTreeListView = Class("SceneEditorTreeListView", ClassList.UIBaseView)

function SceneEditorTreeListView:Create(param)
  return ClassList.SceneEditorTreeListView.new(param)
end

function SceneEditorTreeListView:Init(param)
  self.super:Init(param)
end

function SceneEditorTreeListView:InitView()
  self.root:makeFullScreen()
  self.uiNodeList = {}
  self.treelist = tolua.cast(self.widgets.treeList, "miniui.GTree")
end

function SceneEditorTreeListView:ContentVisible(visible)
  self.treelist:setVisible(visible)
  self.widgets.n6:setVisible(visible)
  self.widgets.n0:setVisible(visible)
  self.widgets.n7:setVisible(visible)
  self.widgets.n9:setVisible(visible)
end

function SceneEditorTreeListView:ClearList()
  self.uiNodeList = {}
  self.treelist:removeChildrenToPool()
end

function SceneEditorTreeListView:AddTreeNode(nodeData, root)
  root = root or self.treelist:getRootNode()
  local nodeId = nodeData.node:GetId()
  local topNode = GTreeNode:create(true)
  topNode:setData(nodeId)
  root:addChild(topNode)
  self.uiNodeList[nodeId] = topNode
  for _, childNode in ipairs(nodeData.children or {}) do
    self:AddTreeNode(childNode, topNode)
  end
end

function SceneEditorTreeListView:ExpendNode(nodeId)
  local uiNode = self.uiNodeList[nodeId]
  if uiNode then
    print("ExpendNode", nodeId)
    self.treelist:selectNode(uiNode)
  end
end

function SceneEditorTreeListView:RenderTreeNode(comp, uiNode, obj)
  local cell = uiNode:getCell()
  local nodeID = uiNode:getData()
  local nodeData = self.define.NodeList[nodeID]
  if nodeData then
    self:RefreshTreeCellSelect(uiNode)
    cell:setText(nodeID)
    local arrrow = cell:getChild("arrow")
    arrrow:setVisible(nodeData:GetChildrenCount() > 0)
  end
end

function SceneEditorTreeListView:RefreshTreeCellSelect(uiNode)
  local nodeId = uiNode:getData()
  local color = {
    r = 255,
    g = 255,
    b = 255
  }
  if nodeId == GetInst("SceneEditorUIDataCenter"):GetCurNodeId() then
    color = {
      r = 33,
      g = 182,
      b = 255
    }
    self.curSelNode = nodeId
  end
  local bkg = uiNode:getCell():getChild("bkg")
  bkg:setColor(color)
end

function SceneEditorTreeListView:SelectNode(nodeId)
  if self.curSelNode then
    local uiNode = self.uiNodeList[self.curSelNode]
    if uiNode then
      self:RefreshTreeCellSelect(uiNode)
    end
  end
  local uiNode = self.uiNodeList[nodeId]
  if uiNode then
    self:RefreshTreeCellSelect(uiNode)
  end
end
