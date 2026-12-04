local AIEditorCmdAddBlock = ClassEx("AIEditorCmdAddBlock", ClassList.AIEditorCmdBase)

function AIEditorCmdAddBlock:Init(param)
  if not param.cfg or not param.uuid then
    print("AIEditorCmdAddBlock.param:Error")
  end
  self._cmdData.cfg = table.clone(param.cfg)
  self._cmdData.uuid = param.uuid
  self._isFromTemp = param.isFromTemp
end

function AIEditorCmdAddBlock:Execute()
  self.super.Execute(self)
  local cfg = self._cmdData.cfg
  if not cfg then
    return
  end
  local data = {
    defCfg = cfg,
    uuid = self._cmdData.uuid
  }
  local luaNode = GetInst("AIEditorFactory"):AddNode(data)
  luaNode:SetKeyVal(VisualCodeDef.blockFlgKey.touchDrag, true)
  luaNode:GetUiNode():retain()
  if self._cmdData.uuid ~= luaNode:GetUUID() then
    print("AIEditorCmdAddBlock id :Error")
  end
end

function AIEditorCmdAddBlock:Revoke()
  local cmd = ClassList.AIEditorCmdRemoveBlock.new(self._cmdData)
  cmd:Execute()
end
