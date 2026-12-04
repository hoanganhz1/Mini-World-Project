local UIEditorCmdMultPaste = ClassEx("UIEditorCmdMultPaste", ClassList.UIEditorCmdBase)

function UIEditorCmdMultPaste:Init(param)
  self.multNode = param.multNode
  self.recordDatas = nil
  self.uiids = {}
end

function UIEditorCmdMultPaste:ChooseNodeByIdAfter(id)
  if id then
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, {
      id = id,
      noTip = true,
      beforeSetAttr = true,
      canMultSel = true
    })
  end
end

function UIEditorCmdMultPaste:Execute()
  if self.params.pasteData then
    if self.recordDatas then
      local uiids = {}
      for i = #self.recordDatas, 1, -1 do
        local tmpData = self.recordDatas[i]
        self.model:RenewNode(tmpData.parentIndex, tmpData.nodeStates, tmpData.parentId)
        table.insert(uiids, tmpData.id)
      end
      self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step2)
      self:ChooseNodeByIdAfter(uiids)
      self.uiids = uiids
      return
    end
    local uiids = {}
    for _, pasteInfo in ipairs(self.params.pasteData) do
      local paramsNode = self.model:PasteNode(pasteInfo.nodeStates[self.params.optState], pasteInfo.parentId)
      if paramsNode then
        pasteInfo.id = paramsNode.id
        table.insert(uiids, pasteInfo.id)
      else
        pasteInfo.id = nil
      end
    end
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step2)
    self:ChooseNodeByIdAfter(uiids)
    self.uiids = uiids
  end
end

function UIEditorCmdMultPaste:Revoke()
  self.recordDatas = {}
  for i = #self.uiids, 1, -1 do
    local uiid = self.uiids[i]
    local curNode = self.model:getNodeById(uiid)
    if curNode then
      curNode.pComponentNode:removeSelf()
      local parentIndex, nodeStates, parentId = self.model:delNode(curNode.id)
      table.insert(self.recordDatas, {
        parentIndex = parentIndex,
        nodeStates = nodeStates,
        parentId = parentId
      })
    end
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.add_new_ui_node_step2)
end
