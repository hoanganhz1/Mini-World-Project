local SceneEditorCmdTreeAdd = ClassEx("SceneEditorCmdTreeAdd", ClassList.SceneEditorCmdBase)

function SceneEditorCmdTreeAdd:Init(param)
  local curNode = self._dataCenter:GetCurNode() or self._dataCenter:GetRootNode()
  local curProject = self._dataCenter:GetProject()
  self._cmdData.parentNode = curNode
  self._cmdData.project = curProject
  self._cmdData.objType = param and param.objType
end

function SceneEditorCmdTreeAdd:Execute()
  local newNode = self._cmdData.project:CreateEmptyNode(self._cmdData.parentNode, self._cmdData.objType)
  newNode:SetName("newCmdAdd")
  self._cmdData.newNode = newNode
  print("ComponentList", self._cmdData.objType, #newNode.ComponentList)
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.data_select, {
    id = newNode:GetId()
  })
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.ui_refresh)
end

function SceneEditorCmdTreeAdd:Revoke()
  self._cmdData.project:DeleteNode(self._cmdData.newNode)
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.data_select, {id = nil})
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.ui_refresh)
end

function SceneEditorCmdTreeAdd:Remove()
  self.super:Remove()
end
