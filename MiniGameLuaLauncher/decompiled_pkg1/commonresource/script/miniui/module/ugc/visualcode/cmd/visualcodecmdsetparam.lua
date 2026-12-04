local VisualCodeCmdSetParam = ClassEx("VisualCodeCmdSetParam", ClassList.VisualCodeCmdBase)

function VisualCodeCmdSetParam:Init(param)
  if not (param.id and param.oldValue) or not param.newValue then
    print("VisualCodeCmdSetParam.param:Error")
  end
  self._cmdData.id = param.id
  self._cmdData.oldValue = param.oldValue
  self._cmdData.newValue = param.newValue
end

function VisualCodeCmdSetParam:Execute()
  self.super.Execute(self)
  local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(self._cmdData.id)
  if luaNode then
    luaNode:SetSelectedParamsEx(self._cmdData.newValue)
  end
end

function VisualCodeCmdSetParam:Revoke()
  local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(self._cmdData.id)
  if luaNode then
    luaNode:SetSelectedParamsEx(self._cmdData.oldValue)
  end
end
