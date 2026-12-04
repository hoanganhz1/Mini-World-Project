local UIEditorCmdMultAttrChange = ClassEx("UIEditorCmdMultAttrChange", ClassList.UIEditorCmdBase)

function UIEditorCmdMultAttrChange:Init(param)
  self.multNode = param.multNode
end

function UIEditorCmdMultAttrChange:ChooseNodeById(id, currentNode)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, {
    id = id,
    noTip = true,
    beforeSetAttr = true,
    canMultSel = true
  })
end

function UIEditorCmdMultAttrChange:SetData(data)
  local multNode = self.multNode
  if multNode._mergeZoneNode and not tolua.isnull(multNode._mergeZoneNode.rootNode) then
    multNode._mergeZoneNode:ApapterNewRect(data)
    multNode:SyncUINodeFromLookComponent()
  end
end
