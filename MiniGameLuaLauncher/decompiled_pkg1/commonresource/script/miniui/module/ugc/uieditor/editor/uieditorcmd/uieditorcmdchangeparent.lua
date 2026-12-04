local UIEditorCmdChangeParent = ClassEx("UIEditorCmdChangeParent", ClassList.UIEditorCmdBase)

function UIEditorCmdChangeParent:Execute()
  self.model:changeParent(self.params.id, self.params.newData.parentId, self.params.newData.index)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_change_node_parent_ok)
end

function UIEditorCmdChangeParent:Revoke()
  self.model:changeParent(self.params.id, self.params.oldData.parentId, self.params.oldData.index)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_change_node_parent_ok)
end
