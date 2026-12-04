local SceneEditorTreeMenusCtrl = Class("SceneEditorTreeMenusCtrl", ClassList.UIBaseCtrl)

function SceneEditorTreeMenusCtrl:Create(param)
  return ClassList.SceneEditorTreeMenusCtrl.new(param)
end

function SceneEditorTreeMenusCtrl:Init(param)
  self.super:Init(param)
end

function SceneEditorTreeMenusCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function SceneEditorTreeMenusCtrl:Refresh()
  self.super:Refresh()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
end

function SceneEditorTreeMenusCtrl:Reset()
  self.super:Reset()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function SceneEditorTreeMenusCtrl:FGUIHandleEvent(eventName)
end

function SceneEditorTreeMenusCtrl:PrepareShowBtns()
  local items = {}
  self.define.menuItems = items
  local curNode = GetInst("SceneEditorUIDataCenter"):GetCurNode()
  if curNode then
    table.insert(items, 1, {
      mType = SceneEditorUIDef.treeMenuType.del,
      btn = nil
    })
    table.insert(items, {
      mType = SceneEditorUIDef.treeMenuType.package,
      btn = nil
    })
  end
  table.insert(items, {
    mType = SceneEditorUIDef.treeMenuType.tool,
    btn = nil
  })
end

function SceneEditorTreeMenusCtrl:regClickEvent()
  for _, menuItem in ipairs(self.define.menuItems) do
    GetInst("MiniUIEventDispatcher"):addEventListener(menuItem.btn, UIEventType_Click, function(obj, context)
      self:ClickBtn(menuItem)
      context:stopPropagation()
    end)
  end
end

function SceneEditorTreeMenusCtrl:ClickBtn(menuItem)
  local switch = {
    [SceneEditorUIDef.treeMenuType.del] = function()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.tree_node.data_del)
    end,
    [SceneEditorUIDef.treeMenuType.package] = function()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.tree_node.data_become_preftab)
    end,
    [SceneEditorUIDef.treeMenuType.tool] = function()
      GetInst("MiniUIManager"):ShowUI("SceneEditorPanelAutoGen")
    end
  }
  if menuItem.mType and switch[menuItem.mType] then
    switch[menuItem.mType]()
    self:MaskClick()
  else
    assert("no mType")
  end
end

function SceneEditorTreeMenusCtrl:MaskClick()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.ui_event.ui_tree_menu_hide)
end

function SceneEditorTreeMenusCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.ui_event.ui_tree_menu_pop] = function(param)
      self:PrepareShowBtns()
      self.view:ShowContent(param)
      self:regClickEvent()
    end,
    [SceneEditorUIDef.ui_event.ui_tree_menu_hide] = function(param)
      self.view:ContentVisible(false)
    end
  }
  return switch
end
