local SceneEditorTreeListAutoGen = Class("SceneEditorTreeListAutoGen", ClassList.MiniUICommonNodeClass)
local SceneEditorTreeListCtrl, SceneEditorTreeListModel, SceneEditorTreeListView = GetInst("MiniUIManager"):GetMVC("SceneEditorTreeListAutoGen")

function SceneEditorTreeListAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SceneEditorTreeListAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function SceneEditorTreeListAutoGen:onShow()
  self.ctrl:Refresh()
end

function SceneEditorTreeListAutoGen:onHide()
  self.ctrl:Reset()
end

function SceneEditorTreeListAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SceneEditorTreeListCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.treeList, UIEventType_ClickItem, function(obj, context)
    if self.TreeListClickItem then
      self:TreeListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.treeList, "GTree.treeNodeRender", function(comp, node, obj)
    if self.TreeListItemRenderer then
      self:TreeListItemRenderer(comp, node, obj)
    end
  end)
end

function SceneEditorTreeListView:GetHandleNodes()
  self.widgets = {}
  self.widgets.treeList = self.root:getChild("treeList")
  self.widgets.n6 = self.root:getChild("n6")
  self.widgets.n0 = self.root:getChild("n0")
  self.widgets.n7 = self.root:getChild("n7")
  self.widgets.n9 = self.root:getChild("n9")
end
