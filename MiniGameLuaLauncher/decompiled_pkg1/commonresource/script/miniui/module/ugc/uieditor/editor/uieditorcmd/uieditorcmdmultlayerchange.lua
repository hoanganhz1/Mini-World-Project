local UIEditorCmdMultLayerChange = ClassEx("UIEditorCmdMultLayerChange", ClassList.UIEditorCmdBase)

function UIEditorCmdMultLayerChange:Init(param)
  self.multNode = param.multNode
end

function UIEditorCmdMultLayerChange:SetData(data)
  for i, info in ipairs(data) do
    self.model:changeParent(info.uiid, info.parentId, info.index)
  end
  self.multNode:RefreshLayerCtrlState()
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_change_node_parent_ok)
end

function UIEditorCmdMultLayerChange:ChooseNodeById(id, currentNode)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, {
    id = id,
    noTip = true,
    beforeSetAttr = true,
    canMultSel = true
  })
end
