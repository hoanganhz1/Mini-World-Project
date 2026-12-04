local UIEditorCmdMultChangeParent = ClassEx("UIEditorCmdMultChangeParent", ClassList.UIEditorCmdBase)

function UIEditorCmdMultChangeParent:Init(param)
  self.multNode = param.multNode
end

function UIEditorCmdMultChangeParent:SetData(data)
  if not data then
    return
  end
  for i, oneData in ipairs(data) do
    self.model:changeParent(oneData.move, oneData.to, oneData.index)
  end
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_change_node_parent_ok)
end
