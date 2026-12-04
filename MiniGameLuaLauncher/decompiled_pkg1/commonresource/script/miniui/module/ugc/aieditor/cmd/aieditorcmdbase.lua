local AIEditorCmdBase = ClassEx("AIEditorCmdBase")

function AIEditorCmdBase:Init(param)
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._cmdData = {}
  self.isEnable = true
  self.notAddCmdList = false
  self.hasExecute = false
  if type(param) == "table" then
    if param.notAddCmdList ~= nil then
      self.notAddCmdList = param.notAddCmdList
    end
    if param.isEnable ~= nil then
      self.isEnable = param.isEnable
    end
  end
end

function AIEditorCmdBase:Execute()
  self.hasExecute = true
  if self.className == "VisualCodeCmdRemoveBlock" then
  else
  end
end

function AIEditorCmdBase:Revoke()
end

function AIEditorCmdBase:Remove()
  self._cmdData = {}
end

function AIEditorCmdBase:Enable()
  return self.isEnable
end

function AIEditorCmdBase:NotAdd()
  return self.notAddCmdList
end

function AIEditorCmdBase:HasExecute()
  return self.hasExecute
end

function AIEditorCmdBase:Commit(execute)
  if execute then
    GetInst("AIEditorCmdManager"):AddAndExecuteCmd(self)
  else
    GetInst("AIEditorCmdManager"):AddCmd(self)
  end
end
