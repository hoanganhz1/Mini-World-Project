local TreeViewScene = Class("TreeViewScene", ClassList.MiniUISceneTemplate)

function TreeViewScene:load(param)
  UIPackage:addPackage("miniui/demo/TreeView")
  local _view = UIPackage:createObject("TreeView", "Main")
  self.scene = UIScene:create()
  self.scene:getRoot():addChild(_view)
  Director:getInstance():replaceScene(self.scene)
end

function TreeViewScene:continueInit(param)
  local _root = self.scene:getRoot()
  local _view = _root:getChildAt(0)
  if not _view then
    return
  end
  local _tree1 = tolua.cast(_view:getChild("tree"), "miniui.GTree")
  GetInst("MiniUIEventDispatcher"):addEventListener(_tree1, UIEventType_ClickItem, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("TreeViewScene"):onClickNode(context)
  end)
  local _tree2 = tolua.cast(_view:getChild("tree2"), "miniui.GTree")
  GetInst("MiniUIEventDispatcher"):addEventListener(_tree2, UIEventType_ClickItem, function(obj, context)
    GetInst("MiniUISceneMgr"):getSceneInst("TreeViewScene"):onClickNode(context)
  end)
  GetInst("MiniUIComponents"):setCallback(_tree2, "GTree.treeNodeRender", function(comp, node, obj)
    GetInst("MiniUISceneMgr"):getSceneInst("TreeViewScene"):renderTreeNode(node, obj)
  end)
  local topNode = GTreeNode:create(true)
  topNode:setData("I'm a top node")
  _tree2:getRootNode():addChild(topNode)
  for i = 1, 5 do
    local node = GTreeNode:create()
    node:setData("Hello " .. i - 1)
    topNode:addChild(node)
  end
  local aFolderNode = GTreeNode:create(true)
  aFolderNode:setData("A folder node")
  topNode:addChild(aFolderNode)
  for i = 1, 5 do
    local node = GTreeNode:create()
    node:setData("Good " .. i - 1)
    aFolderNode:addChild(node)
  end
  for i = 1, 3 do
    local node = GTreeNode:create()
    node:setData("World " .. i - 1)
    topNode:addChild(node)
  end
  local anotherTopNode = GTreeNode:create()
  anotherTopNode:setData({
    "I'm a top node too",
    "ui://TreeView/heart"
  })
  _tree2:getRootNode():addChild(anotherTopNode)
end

function TreeViewScene:onClickNode(context)
  local node = tolua.cast(context:getData(), "miniui.GButton")
  Log("click node " .. node:getText())
end

function TreeViewScene:renderTreeNode(node, obj)
  local btn = node:getCell()
  if node:isFolder() then
    btn:setText(node:getData())
  elseif "table" == type(node:getData()) then
    btn:setIcon(node:getData()[2])
    btn:setText(node:getData()[1])
  else
    btn:setIcon("ui://TreeView/file")
    btn:setText(node:getData())
  end
end
