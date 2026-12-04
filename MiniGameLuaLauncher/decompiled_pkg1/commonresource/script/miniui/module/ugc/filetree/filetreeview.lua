local FileTreeView = Class("FileTreeView", ClassList.UIBaseView)

function FileTreeView:Create(param)
  return ClassList.FileTreeView.new(param)
end

function FileTreeView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameLevel(1)
  end
end

function FileTreeView:GetHandleNodes()
  self.widgets = {}
  self.widgets.tree = self.root:getChild("tree")
  self.widgets.closeBtn = self.root:getChild("closeBtn")
end

function FileTreeView:InitView()
end

function FileTreeView:RefreshUI()
end

function FileTreeView:CreateTreeNode(data, treeNode, index)
  if type(data) ~= "table" then
    return
  end
  local node = GTreeNode:create(data.isFolder)
  if data.isFolder then
    node:setData({
      fileName = data.fileName or "\230\150\176\230\150\135\228\187\182\229\164\185",
      index = index or -1
    })
  else
    node:setData({
      fileName = data.fileName or "\230\150\176\230\150\135\228\187\182",
      index = index or -1
    })
  end
  treeNode:addChild(node)
  return node
end
