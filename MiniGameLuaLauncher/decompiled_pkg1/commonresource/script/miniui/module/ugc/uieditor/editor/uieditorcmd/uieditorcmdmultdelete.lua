local UIEditorCmdMultDelete = ClassEx("UIEditorCmdMultDelete", ClassList.UIEditorCmdBase)

function UIEditorCmdMultDelete:Init(param)
  self.multNode = param.multNode
  self.recordDatas = nil
end

function UIEditorCmdMultDelete:Execute()
  if self.params.uiids then
    self.recordDatas = {}
    for _, uiid in ipairs(self.params.uiids) do
      local curNode = self.model:getNodeById(uiid)
      if curNode then
        curNode.pComponentNode:removeSelf()
        local parentIndex, nodeStates, parentId = self.model:delNode(curNode.id)
        table.insert(self.recordDatas, 1, {
          parentIndex = parentIndex,
          nodeStates = nodeStates,
          parentId = parentId
        })
      end
    end
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step2)
  end
end

function UIEditorCmdMultDelete:Revoke()
  if self.recordDatas then
    for _, tmpData in ipairs(self.recordDatas) do
      self.model:RenewNode(tmpData.parentIndex, tmpData.nodeStates, tmpData.parentId)
    end
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step2)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, {
      id = self.params.uiids,
      noTip = true,
      beforeSetAttr = true,
      canMultSel = true
    })
    return
  end
end
