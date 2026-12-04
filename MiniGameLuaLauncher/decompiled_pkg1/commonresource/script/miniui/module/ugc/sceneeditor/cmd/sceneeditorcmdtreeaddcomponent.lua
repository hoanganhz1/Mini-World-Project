local SceneEditorCmdTreeAddComponent = ClassEx("SceneEditorCmdTreeAddComponent", ClassList.SceneEditorCmdBase)

function SceneEditorCmdTreeAddComponent:Init(param)
  local curNode = self._dataCenter:GetCurNode()
  if not curNode then
    self.isEnable = false
    return
  end
  self._cmdData.curNode = curNode
  self._cmdData.comParam = param.comParam
end

function SceneEditorCmdTreeAddComponent:Execute()
  local curNode = self._cmdData.curNode
  local comParam = self._cmdData.comParam
  self._cmdData.newComponent = curNode:CreateComponent(comParam.name, comParam.name, comParam.propertys)
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.ui_node_refresh)
end

function SceneEditorCmdTreeAddComponent:Revoke()
  self._cmdData.curNode:DeleteComponentById(self._cmdData.newComponent:GetId())
  self._msgHandler:dispatcher(SceneEditorUIDef.tree_node.ui_node_refresh)
end

function SceneEditorCmdTreeAddComponent:Remove()
  self.super:Remove()
end
