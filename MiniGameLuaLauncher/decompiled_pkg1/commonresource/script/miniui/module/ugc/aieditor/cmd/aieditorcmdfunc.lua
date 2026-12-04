local AIEditorCmdFunc = ClassEx("AIEditorCmdFunc", ClassList.AIEditorCmdBase)

function AIEditorCmdFunc:Init(param)
  if not param.executeFunc or not param.revokeFunc then
    print("AIEditorCmdFunc.param:Error")
  end
  self._cmdData.executeFunc = param.executeFunc
  self._cmdData.revokeFunc = param.revokeFunc
  self._cmdData.executeParam = param.executeParam
  self._cmdData.revokeParam = param.revokeParam
end

function AIEditorCmdFunc:Execute()
  self.super.Execute(self)
  self._cmdData.executeFunc(self._cmdData.executeParam)
end

function AIEditorCmdFunc:Revoke()
  self._cmdData.revokeFunc(self._cmdData.revokeParam)
end
