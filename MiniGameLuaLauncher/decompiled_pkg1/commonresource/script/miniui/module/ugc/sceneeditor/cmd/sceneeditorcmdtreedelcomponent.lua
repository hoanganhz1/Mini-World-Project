local SceneEditorCmdTreeDelComponent = ClassEx("SceneEditorCmdTreeDelComponent", ClassList.SceneEditorCmdBase)

function SceneEditorCmdTreeDelComponent:Init(param)
  local curNode = self._dataCenter:GetCurNode()
  if not curNode then
    self.isEnable = false
    return
  end
  local curProject = self._dataCenter:GetProject()
  self._cmdData.curNode = curNode
  self._cmdData.project = curProject
  self._cmdData.parentNode = curNode:GetParent()
end

function SceneEditorCmdTreeDelComponent:Execute()
  self._cmdData.project:DeleteNode(self._cmdData.curNode)
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.ui_node_refresh)
end

function SceneEditorCmdTreeDelComponent:Revoke()
  self._cmdData.parentNode:CreateChildByParam(self._cmdData.curNode)
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.ui_node_refresh)
end

function SceneEditorCmdTreeDelComponent:Remove()
  self.super:Remove()
end
