local SceneEditorCmdTreeDel = ClassEx("SceneEditorCmdTreeDel", ClassList.SceneEditorCmdBase)

function SceneEditorCmdTreeDel:Init(param)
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

function SceneEditorCmdTreeDel:Execute()
  self._cmdData.project:DeleteNode(self._cmdData.curNode)
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.data_select, {id = nil})
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.ui_refresh)
end

function SceneEditorCmdTreeDel:Revoke()
  self._cmdData.parentNode:CreateChildByParam(self._cmdData.curNode)
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.data_select, {
    id = self._cmdData.curNode:GetId()
  })
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.ui_refresh)
end

function SceneEditorCmdTreeDel:Remove()
  self.super:Remove()
end
