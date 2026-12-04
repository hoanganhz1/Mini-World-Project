local InspectorMainCtrl = Class("InspectorMainCtrl", ClassList.UIBaseCtrl)

function InspectorMainCtrl:Create(param)
  return ClassList.InspectorMainCtrl.new(param)
end

function InspectorMainCtrl:Init(param)
  self.super:Init(param)
  self._dataCenter = GetInst("SceneEditorUIDataCenter")
  self._msgHandler = GetInst("SceneEditorMsgHandler")
end

function InspectorMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
end

function InspectorMainCtrl:Refresh()
  self.super:Refresh()
end

function InspectorMainCtrl:Reset()
  self.super:Reset()
end

function InspectorMainCtrl:onRemove()
  self.view:onRemove()
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
end

function InspectorMainCtrl:FGUIHandleEvent(eventName)
end

function InspectorMainCtrl:NotifyObjectAxis()
  local curNode = GetInst("SceneEditorUIDataCenter"):GetCurNode()
  if curNode and curNode.ComponentList then
    local Transform = curNode:GetComponentByName("Transform")
    if Transform and Transform.ScriptParam then
      ClientGameMgr:getCurGame():setAxisVisible(true, Transform.Id, Transform.ScriptParam.position.default.x * 100, Transform.ScriptParam.position.default.y * 100, Transform.ScriptParam.position.default.z * 100)
    end
  else
    ClientGameMgr:getCurGame():setAxisVisible(false)
  end
end

function InspectorMainCtrl:EventTab()
  local switch = {
    [SceneEditorUIDef.tree_node.ui_node_select] = function()
      self:FreshView()
      self:NotifyObjectAxis()
    end,
    [SceneEditorUIDef.inspector.ui_refresh] = function()
      self:FreshView()
    end,
    [SceneEditorUIDef.inspector.object_pos_change] = function()
      self:NotifyObjectAxis()
    end
  }
  return switch
end

function InspectorMainCtrl:FreshView()
  local curNode = self._dataCenter:GetCurNode()
  self.view:FreshView(curNode)
end
