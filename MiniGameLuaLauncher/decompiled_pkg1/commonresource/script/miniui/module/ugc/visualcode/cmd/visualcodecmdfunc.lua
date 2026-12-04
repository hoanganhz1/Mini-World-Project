local VisualCodeCmdFunc = ClassEx("VisualCodeCmdFunc", ClassList.VisualCodeCmdBase)

function VisualCodeCmdFunc:Init(param)
  if not param.executeFunc or not param.revokeFunc then
    print("VisualCodeCmdFunc.param:Error")
  end
  self._cmdData.executeFunc = param.executeFunc
  self._cmdData.revokeFunc = param.revokeFunc
  self._cmdData.executeParam = param.executeParam
  self._cmdData.revokeParam = param.revokeParam
end

function VisualCodeCmdFunc:Execute()
  self.super.Execute(self)
  self._cmdData.executeFunc(self._cmdData.executeParam)
end

function VisualCodeCmdFunc:Revoke()
  self._cmdData.revokeFunc(self._cmdData.revokeParam)
end
