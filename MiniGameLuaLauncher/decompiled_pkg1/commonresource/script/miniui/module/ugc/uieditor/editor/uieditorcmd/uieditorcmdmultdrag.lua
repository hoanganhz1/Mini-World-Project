local UIEditorCmdMultDrag = ClassEx("UIEditorCmdMultDrag", ClassList.UIEditorCmdBase)

function UIEditorCmdMultDrag:ChooseNodeByIdAfter(id)
  if id then
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, {
      id = id,
      noTip = true,
      beforeSetAttr = true,
      canMultSel = true
    })
  end
end

function UIEditorCmdMultDrag:ChooseNodeById(id, currentNode)
end

function UIEditorCmdMultDrag:SetData(data)
  for id, tmpData in pairs(data) do
    local nodeData = self.model:getNodeById(id)
    if nodeData then
      nodeData:SetPosition(tmpData.x, tmpData.y)
      nodeData:SetSize(tmpData.width, tmpData.height)
      nodeData.pComponentNode:CalGlobalRect()
      nodeData:SyncToRelativePos()
      nodeData:SyncToRelativeSize()
      self.editorCtrl:changeChildAttrBySizeChange(nodeData)
    end
  end
  self:ChooseNodeByIdAfter(self.params.id)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_update_size, {
    width = data.width,
    height = data.height,
    x = data.x,
    y = data.y
  })
end
