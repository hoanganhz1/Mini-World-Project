local SceneEditorCmdTreeAddNodeByPref = ClassEx("SceneEditorCmdTreeAddNodeByPref", ClassList.SceneEditorCmdBase)

function SceneEditorCmdTreeAddNodeByPref:Init(param)
  local curNode = self._dataCenter:GetCurNode() or self._dataCenter:GetRootNode()
  local curProject = self._dataCenter:GetProject()
  self._cmdData.parentNode = curNode
  self._cmdData.project = curProject
  self._cmdData.prefParam = param and param.prefParam
end

function SceneEditorCmdTreeAddNodeByPref:Execute()
  local newNode = self._cmdData.project:CreateNodeByPrefab(self._cmdData.parentNode, self._cmdData.prefParam)
  newNode:SetName("newCmdAddPref")
  self._cmdData.newNode = newNode
  print("add prefab node:", self._cmdData.prefParam:GetName())
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.data_select, {
    id = newNode:GetId()
  })
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.ui_refresh)
end

function SceneEditorCmdTreeAddNodeByPref:Revoke()
  self._cmdData.parentNode:DeleteChild(self._cmdData.newNode:GetId())
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.data_select, {id = nil})
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.ui_refresh)
end

function SceneEditorCmdTreeAddNodeByPref:Remove()
  self.super:Remove()
end
