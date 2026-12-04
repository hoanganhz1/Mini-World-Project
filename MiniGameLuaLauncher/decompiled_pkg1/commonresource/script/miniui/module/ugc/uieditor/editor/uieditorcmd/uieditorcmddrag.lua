local UIEditorCmdDrag = ClassEx("UIEditorCmdDrag", ClassList.UIEditorCmdBase)

function UIEditorCmdDrag:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    curNode:SetWidth(data.width)
    curNode:SetHeight(data.height)
    curNode:SetPositionX(data.x)
    curNode:SetPositionY(data.y)
    curNode.pComponentNode:setSize(data.width, data.height)
    curNode.pComponentNode:setPosition(data.x, data.y)
    curNode.pComponentNode:changeSelPos()
    curNode.pComponentNode:CalGlobalRect()
    curNode:SyncToRelativePos()
    curNode:SyncToRelativeSize()
    self.editorCtrl:changeChildAttrBySizeChange()
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end, {
      width = data.width,
      height = data.height,
      x = data.x,
      y = data.y
    })
  end
end
