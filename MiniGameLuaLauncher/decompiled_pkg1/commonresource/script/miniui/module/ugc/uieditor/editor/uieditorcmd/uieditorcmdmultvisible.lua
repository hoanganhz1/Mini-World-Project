local UIEditorCmdMultVisible = ClassEx("UIEditorCmdMultVisible", ClassList.UIEditorCmdBase)

function UIEditorCmdMultVisible:Init(param)
  self.multNode = param.multNode
end

function UIEditorCmdMultVisible:Execute()
  if self.params.uiids then
    self:ChooseNodeById(self.params.id)
    for _, id in ipairs(self.params.uiids) do
      local nodeData = self.model:getNodeById(id)
      if nodeData then
        nodeData.attrs.visible = self.params._visible
        self.editorCtrl:setVisibleCtrl(nodeData)
        self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_hide_and_show_clicked, nodeData)
      end
    end
  end
end

function UIEditorCmdMultVisible:Revoke()
  if self.params.uiids then
    self:ChooseNodeById(self.params.id)
    for _, id in ipairs(self.params.uiids) do
      local nodeData = self.model:getNodeById(id)
      if nodeData then
        nodeData.attrs.visible = not self.params._visible
        self.editorCtrl:setVisibleCtrl(nodeData)
        self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_hide_and_show_clicked, nodeData)
      end
    end
  end
end
