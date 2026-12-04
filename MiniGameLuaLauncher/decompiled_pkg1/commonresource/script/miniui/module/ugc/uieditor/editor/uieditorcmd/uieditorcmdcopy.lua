local UIEditorCmdCopy = ClassEx("UIEditorCmdCopy", ClassList.UIEditorCmdBase)

function UIEditorCmdCopy:Execute()
  self:ChooseNodeById(self.params.id)
  local copyData = self.model:copyNode(self.params.copyId)
  self.params.copyId = copyData.id
  self.msgHandler:delayDispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_copy_end)
end

function UIEditorCmdCopy:Revoke()
  self:ChooseNodeById(self.params.copyId)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode.pComponentNode:removeSelf()
    self.model:delNode(param)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_delete, self.params.copyId)
    self:ChooseNodeById(self.params.id)
  end
end

local UIEditorCmdOpPaste = ClassEx("UIEditorCmdOpPaste", ClassList.UIEditorCmdBase)

function UIEditorCmdOpPaste:Execute()
  if self.params.pasteData and self.params.parentId then
    if self.nodeStates then
      self.model:RenewNode(self.parentIndex, self.nodeStates, self.parentId)
      self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step2)
      self:ChooseNodeById(self.params.pasteId)
      return
    end
    local paramsNode = self.model:PasteNode(self.params.pasteData.nodeStates[self.params.optState], self.params.parentId)
    if paramsNode then
      self.params.pasteId = paramsNode.id
      self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step2)
      self:ChooseNodeById(self.params.pasteId)
    else
      self.params.pasteId = nil
    end
  end
end

function UIEditorCmdOpPaste:Revoke()
  if self.params.pasteId then
    local curNode = self.model:getNodeById(self.params.pasteId)
    if curNode then
      curNode.pComponentNode:removeSelf()
      self.parentIndex, self.nodeStates, self.parentId = self.model:delNode(curNode.id)
      self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui)
      self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_delete, curNode.id)
    end
  end
end
