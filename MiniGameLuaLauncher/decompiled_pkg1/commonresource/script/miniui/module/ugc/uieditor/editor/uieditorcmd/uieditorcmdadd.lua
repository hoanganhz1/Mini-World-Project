local UIEditorCmdAdd = ClassEx("UIEditorCmdAdd", ClassList.UIEditorCmdBase)

function UIEditorCmdAdd:Execute()
  local newNodeData = self.model:addNewNode(self.params.param, self.params.id)
  if newNodeData then
    self.params.id = newNodeData.id
  end
  self.msgHandler:delayDispatcher(UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step2)
end

function UIEditorCmdAdd:Revoke()
  self:ChooseNodeById(self.params.id)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode.pComponentNode:removeSelf()
    self.model:delNode(self.params.id)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_delete, self.params.id)
  end
end
