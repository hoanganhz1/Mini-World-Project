local UIEditorCmdStateCopy = ClassEx("UIEditorCmdStateCopy", ClassList.UIEditorCmdBase)

function UIEditorCmdStateCopy:Execute()
  self.newindex = self.model:CopyPageState(self.params.stateIndex)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_copy)
end

function UIEditorCmdStateCopy:Revoke()
  if self.newindex then
    self.model:DeletePageState(self.newindex, self.params.stateIndex)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_delete_complete, {
      stateIndex = self.model:GetCurrentState()
    })
  end
end

local UIEditorCmdStateRename = ClassEx("UIEditorCmdStateRename", ClassList.UIEditorCmdBase)

function UIEditorCmdStateRename:Execute()
  self.model:PageStateRename(self.params.stateIndex, self.params.newData.name)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_rename, {
    stateIndex = self.params.stateIndex,
    name = self.params.newData.name
  })
end

function UIEditorCmdStateRename:Revoke()
  self.model:PageStateRename(self.params.stateIndex, self.params.oldData.name)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_rename, {
    stateIndex = self.params.stateIndex,
    name = self.params.oldData.name
  })
end

local UIEditorCmdStateSync = ClassEx("UIEditorCmdStateSync", ClassList.UIEditorCmdBase)

function UIEditorCmdStateSync:Execute()
  self:RsetPageState()
  self.stateCache = self.model:SynCurrentNodeState(self.params.id)
end

function UIEditorCmdStateSync:Revoke()
  if self.stateCache then
    self.model:RenewNodeAllState(self.stateCache, self.params.id, self.params.optState)
  end
end

local UIEditorCmdStateDelete = ClassEx("UIEditorCmdStateDelete", ClassList.UIEditorCmdBase)

function UIEditorCmdStateDelete:Execute()
  self.stateCache, self.removeInfo = self.model:DeletePageState(self.params.deleteStateIndex)
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_delete_complete, {
    stateIndex = self.model:GetCurrentState()
  })
  self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, nil)
end

function UIEditorCmdStateDelete:Revoke()
  if self.stateCache then
    self.model:RenewState(self.params.deleteStateIndex, self.removeInfo, self.stateCache)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_copy, {
      stateIndex = self.params.deleteStateIndex
    })
  end
end
