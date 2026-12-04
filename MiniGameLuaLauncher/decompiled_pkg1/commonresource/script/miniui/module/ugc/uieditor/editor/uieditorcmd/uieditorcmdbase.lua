local UIEditorCmdBase = Class("UIEditorCmdBase")

function UIEditorCmdBase:Init(params)
  self.params = params
  self.editorCtrl = params.editorCtrl
  self.msgHandler = GetInst("UgcMsgHandler"):GetUIEditor()
  self.model = GetInst("UIEditorModelManager"):getCurOpenModel()
end

function UIEditorCmdBase:InitData()
end

function UIEditorCmdBase:Execute()
  self:RsetPageState()
  if not self.params.ignoreChooseNode then
    self:ChooseNodeById(self.params.id)
  end
  self:SetData(self.params.newData)
end

function UIEditorCmdBase:Revoke()
  self:RsetPageState()
  self:ChooseNodeById(self.params.id)
  self:SetData(self.params.oldData)
end

function UIEditorCmdBase:SetData(data)
end

function UIEditorCmdBase:RsetPageState()
  if self.params.optState ~= nil and self.model:GetCurrentState() ~= self.params.optState then
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_set, {
      stateIndex = self.params.optState
    })
  end
end

function UIEditorCmdBase:ChooseNodeById(id, currentNode)
  if id and (not currentNode or currentNode.id ~= id) then
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, {
      id = id,
      noTip = true,
      beforeSetAttr = true
    })
  end
end
