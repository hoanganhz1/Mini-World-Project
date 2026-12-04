local UIEditorCmdKeyBind = ClassEx("UIEditorCmdKeyBind", ClassList.UIEditorCmdBase)

function UIEditorCmdKeyBind:SetData(data)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    self.model:setKeyBind(data.keyCode)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_btn_key_bind, data.keyCode)
  end
end
