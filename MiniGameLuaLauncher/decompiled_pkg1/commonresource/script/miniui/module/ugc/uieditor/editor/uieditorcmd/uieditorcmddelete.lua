local UIEditorCmdDelete = ClassEx("UIEditorCmdDelete", ClassList.UIEditorCmdBase)

function UIEditorCmdDelete:Execute()
  local curNode = self.model:getNodeById(self.params.deleteId)
  if curNode then
    self:ChooseNodeById(self.params.id)
    curNode.pComponentNode:removeSelf()
    self.parentIndex, self.nodeStates, self.parentId = self.model:delNode(curNode.id)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_delete, curNode.id)
  end
end

function UIEditorCmdDelete:Revoke()
  self.model:RenewNode(self.parentIndex, self.nodeStates, self.parentId)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step2)
end
