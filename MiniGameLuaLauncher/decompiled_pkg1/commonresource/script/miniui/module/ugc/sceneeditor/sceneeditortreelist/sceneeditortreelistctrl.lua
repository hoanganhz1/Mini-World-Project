local SceneEditorTreeListCtrl = Class("SceneEditorTreeListCtrl", ClassList.UIBaseCtrl)

function SceneEditorTreeListCtrl:Create(param)
  return ClassList.SceneEditorTreeListCtrl.new(param)
end

function SceneEditorTreeListCtrl:Init(param)
  self.super:Init(param)
end

function SceneEditorTreeListCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:InitUIEvent()
end

function SceneEditorTreeListCtrl:Refresh()
  self.super:Refresh()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
  self:RefreshCallBack()
  VideoControlMgrLua:PlayInGLoader(self.view.widgets.n9, "http://mdownload.mini1.cn/latest/huacheng/5g.mp4", 1000)
end

function SceneEditorTreeListCtrl:Reset()
  self.super:Reset()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
  if self._refreshScheduler then
    GetInst("MiniUIScheduler"):unreg(self._refreshScheduler)
  end
end

function SceneEditorTreeListCtrl:FGUIHandleEvent(eventName)
end

function SceneEditorTreeListCtrl:InitUIEvent()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.treeList, UIEventType_Click, function(obj, context)
    print("treeList UIEventType_Click called")
    if self._isTouchListItem then
      self._isTouchListItem = false
      return
    end
    self:OnButtonSelectDown(obj, context, nil)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ui_event.ui_tree_menu_pop)
    context:stopPropagation()
  end)
end

function SceneEditorTreeListCtrl:RefreshTreeList()
  print("RefreshTreeList begin")
  self.view:ClearList()
  local nodeDatas = self.model:GetTreeNodeData()
  for _, nodeData in ipairs(nodeDatas or {}) do
    self.view:AddTreeNode(nodeData, nil)
  end
  self.view:ExpendNode(GetInst("SceneEditorUIDataCenter"):GetCurNodeId())
end

function SceneEditorTreeListCtrl:TreeListClickItem(obj, context)
  print("TreeListClickItem  called")
  self._isTouchListItem = true
  context:stopPropagation()
end

function SceneEditorTreeListCtrl:TreeListItemRenderer(comp, uiNode, obj)
  self.view:RenderTreeNode(comp, uiNode, obj)
  local cell = uiNode:getCell()
  local selectBtn = cell:getChild("button_select")
  local moreBtn = cell:getChild("button_more")
  local nodeId = uiNode:getData()
  for _, key in ipairs(cell.eventKeys or {}) do
    GetInst("MiniUIEventDispatcher"):clearCallback(key)
  end
  cell.eventKeys = {}
  local moreKey = GetInst("MiniUIEventDispatcher"):addEventListener(moreBtn, UIEventType_Click, function(obj, context)
    self:OnButtonSelectDown(obj, context, nodeId)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ui_event.ui_tree_menu_pop)
    context:stopPropagation()
  end)
  local clickKey = GetInst("MiniUIEventDispatcher"):addEventListener(selectBtn, UIEventType_Click, function(obj, context)
    self:OnButtonSelectDown(obj, context, nodeId)
    context:stopPropagation()
  end)
  cell.eventKeys[#cell.eventKeys + 1] = moreKey
  cell.eventKeys[#cell.eventKeys + 1] = clickKey
  cell.eventKeys[#cell.eventKeys + 1] = clickBeginKey
  cell.eventKeys[#cell.eventKeys + 1] = clickMoveKey
  cell.eventKeys[#cell.eventKeys + 1] = clickEndKey
  cell.eventKeys[#cell.eventKeys + 1] = rightClickKey
end

function SceneEditorTreeListCtrl:OnButtonSelectDown(obj, context, nodeId)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.tree_node.data_select, {id = nodeId})
  print("touch ", nodeId)
end

function SceneEditorTreeListCtrl:RefreshCallBack()
  if not self._refreshScheduler then
    local function func()
      self:RefreshTreeList()
      
      self._refreshScheduler = nil
    end
    
    self._refreshScheduler = GetInst("MiniUIScheduler"):regPrivate(self.view.widgets.n1, func, 0, 0, 0.1)
  end
end

function SceneEditorTreeListCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.tree_node.ui_refresh] = function()
      self:RefreshCallBack()
    end,
    [SceneEditorUIDef.tree_node.ui_node_select] = function()
      self.view:SelectNode(GetInst("SceneEditorUIDataCenter"):GetCurNodeId())
    end
  }
  return switch
end
