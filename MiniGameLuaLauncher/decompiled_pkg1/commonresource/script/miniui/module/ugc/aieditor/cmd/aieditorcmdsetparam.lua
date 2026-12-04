local AIEditorCmdSetParam = ClassEx("AIEditorCmdSetParam", ClassList.AIEditorCmdBase)

function AIEditorCmdSetParam:Init(param)
  if not (param.uuid and param.oldValue) or not param.newValue then
    print("AIEditorCmdSetParam.param:Error")
  end
  self._cmdData.uuid = param.uuid
  self._cmdData.oldValue = param.oldValue
  self._cmdData.newValue = param.newValue
end

function AIEditorCmdSetParam:Execute()
  self.super.Execute(self)
  local luaNode = GetInst("AIEditorFactory"):GetLuaNode(self._cmdData.uuid)
  if luaNode then
    luaNode:SetSelectedParamsEx(self._cmdData.newValue)
  end
end

function AIEditorCmdSetParam:Revoke()
  local luaNode = GetInst("AIEditorFactory"):GetLuaNode(self._cmdData.uuid)
  if luaNode then
    luaNode:SetSelectedParamsEx(self._cmdData.oldValue)
  end
end
