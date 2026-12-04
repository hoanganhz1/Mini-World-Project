local SceneTreeMainView = Class("SceneTreeMainView", ClassList.UIBaseView)

function SceneTreeMainView:Create(param)
  return ClassList.SceneTreeMainView.new(param)
end

function SceneTreeMainView:Init(param)
  self.root = param.root
end

function SceneTreeMainView:InitView()
  self.widgets = {}
  self.widgets.main = self.root
  self.widgets.treeFrame = self.root:getChild("treeFrame")
  self.widgets.title = self.widgets.treeFrame:getChild("title")
  self.widgets.itemList = self.widgets.treeFrame:getChild("itemList")
  self.widgets.menuFrame = self.root:getChild("menu")
  self.widgets.hideOperateFrame = self.root:getChild("operation")
  self.widgets.showOperateFrame = self.widgets.treeFrame:getChild("operation")
  self.widgets.btn = {}
  self.widgets.btn.multiselect = self.widgets.treeFrame:getChild("btnMultiselect")
  self.widgets.btn.shrink = self.widgets.treeFrame:getChild("shrinkBtn")
  self.widgets.btn.empty = self.widgets.treeFrame:getChild("btn_empty")
  self.widgets.btn.triggernew = self.widgets.treeFrame:getChild("triggernew")
  self.widgets.btn.mask = self.root:getChild("mask")
  self.widgets.btn.cancel = self.widgets.treeFrame:getChild("btnCancel")
  self.widgets.btn.entry = self.root:getChild("entry")
  self.widgets.btn.revoke1 = self.widgets.hideOperateFrame:getChild("button_revoke")
  self.widgets.btn.recovery1 = self.widgets.hideOperateFrame:getChild("button_recovery")
  self.widgets.btn.revoke2 = self.widgets.showOperateFrame:getChild("button_revoke")
  self.widgets.btn.recovery2 = self.widgets.showOperateFrame:getChild("button_recovery")
  self.widgets.menu = {}
  self.widgets.menu.btn1 = self.widgets.menuFrame:getChild("btn1")
  self.widgets.menu.btn2 = self.widgets.menuFrame:getChild("btn2")
  self.widgets.menu.btn3 = self.widgets.menuFrame:getChild("btn3")
  self.widgets.menu.btn4 = self.widgets.menuFrame:getChild("btn4")
  self.widgets.menu.btn5 = self.widgets.menuFrame:getChild("btn5")
  self.widgets.menu.btn6 = self.widgets.menuFrame:getChild("btn6")
  self.controller = self.widgets.treeFrame:getController("c1")
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(3)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
  self:CloseView()
end

function SceneTreeMainView:ShowView(isShrink)
  self.root:setVisible(true)
  self.widgets.btn.mask:setVisible(false)
  self:FreshShrink(isShrink)
  if isShrink then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.DEFAULT)
  else
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.SCENETREE_SIDEBAR)
  end
end

function SceneTreeMainView:CloseView()
  self.widgets.treeFrame:setVisible(false)
  self.widgets.btn.mask:setVisible(false)
end

function SceneTreeMainView:ShowEntry()
  self.widgets.btn.entry:setVisible(true)
  self.widgets.hideOperateFrame:setVisible(true)
  if self.root:isVisible() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.DEFAULT)
  end
end

function SceneTreeMainView:CloseEntry()
  self.widgets.btn.entry:setVisible(false)
  self.widgets.hideOperateFrame:setVisible(false)
  if self.widgets.treeFrame:isVisible() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.SCENETREE_SIDEBAR)
  end
end

function SceneTreeMainView:FreshView(sceneNode, sceneTreeMode, isShrink)
  if not sceneNode then
    return
  end
  self:FreshShrink(isShrink)
  self:FreshTitle(sceneNode.name)
  self:FreshCancelBtn(sceneTreeMode)
  self:FreshMultiBtn(sceneTreeMode)
end

function SceneTreeMainView:FreshTitle(name)
  self.widgets.title:setText(name)
end

function SceneTreeMainView:FreshCancelBtn(sceneTreeMode)
  if sceneTreeMode == SceneTreeDefine.SceneTreeMode.SortOrder then
    self.controller:setSelectedIndex(1)
  else
    self.controller:setSelectedIndex(0)
  end
end

function SceneTreeMainView:FreshMultiBtn(sceneTreeMode)
  if sceneTreeMode == SceneTreeDefine.SceneTreeMode.MultiSelect then
    self.widgets.btn.multiselect:setTitle(GetS(3777))
  else
    self.widgets.btn.multiselect:setTitle(GetS(300047))
  end
end

function SceneTreeMainView:FreshShrink(isShrink)
  if isShrink then
    self.widgets.treeFrame:setVisible(false)
    self.widgets.btn.entry:setVisible(true)
  else
    self.widgets.treeFrame:setVisible(true)
    self.widgets.btn.entry:setVisible(false)
  end
end

function SceneTreeMainView:GetChildNum(sceneNode)
  if sceneNode and sceneNode.children and #sceneNode.children > 0 then
    local count = #sceneNode.children
    for i, v in ipairs(sceneNode.children) do
      count = count + self:GetChildNum(v)
    end
    return count
  end
  return 0
end

function SceneTreeMainView:OpenMenu(pos, openType, isRoot, level, hideAsChild)
  self.widgets.btn.mask:setVisible(true)
  self.widgets.menuFrame:setVisible(true)
  local width = self.widgets.menuFrame:getWidth()
  local height = self.widgets.menuFrame:getHeight()
  local fullScreenSize = UIEditorDef:getRootSize()
  local y = pos.y
  if pos.y + height > fullScreenSize.height then
    y = pos.y - height
  end
  self.widgets.menuFrame:setPosition(pos.x - width, y)
  local menuTypeController = self.widgets.menuFrame:getController("c1")
  if openType == SceneTreeDefine.SceneTreeMode.Normal then
    if isRoot then
      menuTypeController:setSelectedIndex(1)
    else
      menuTypeController:setSelectedIndex(0)
    end
  elseif isRoot then
    menuTypeController:setSelectedIndex(3)
  else
    menuTypeController:setSelectedIndex(2)
  end
  local btnAsChild = self.widgets.menuFrame:getChild("btn6")
  if 5 <= level or hideAsChild then
    btnAsChild:setAlpha(0.7)
    btnAsChild:setTouchable(false)
  else
    btnAsChild:setAlpha(1)
    btnAsChild:setTouchable(true)
  end
end

function SceneTreeMainView:CloseMenu()
  self.widgets.btn.mask:setVisible(false)
  self.widgets.menuFrame:setVisible(false)
end

function SceneTreeMainView:OnListItemClicked(node, isSelected)
  local nodeChild = node:getChild("child")
  local selectcontroller = nodeChild:getController("c1")
  if isSelected then
    selectcontroller:setSelectedIndex(1)
  else
    selectcontroller:setSelectedIndex(0)
  end
end
