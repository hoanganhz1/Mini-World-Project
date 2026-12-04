local UIEditorCmdAddTemplateNode = ClassEx("UIEditorCmdAddTemplateNode", ClassList.UIEditorCmdBase)

function UIEditorCmdAddTemplateNode:Execute()
  local newNodeData = self.model:addTemplateModel(self.params)
  if newNodeData then
    self.params.id = newNodeData.id
    newNodeData.pComponentNode:CalGlobalRect()
  end
  self.msgHandler:delayDispatcher(UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step2)
end

function UIEditorCmdAddTemplateNode:Revoke()
  self:ChooseNodeById(self.params.id)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode.pComponentNode:removeSelf()
    self.model:delNode(self.params.id)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_delete, self.params.id)
  end
end
