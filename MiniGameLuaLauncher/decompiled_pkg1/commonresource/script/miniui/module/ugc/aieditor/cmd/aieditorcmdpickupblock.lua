local AIEditorCmdPickUpBlock = ClassEx("AIEditorCmdPickUpBlock", ClassList.AIEditorCmdBase)

function AIEditorCmdPickUpBlock:Init(param)
  if not param.uuid or not param.dragInfo then
    print("AIEditorCmdPickUpBlock.param:Error")
  end
  self._cmdData.uuid = param.uuid
  self._cmdData.dragInfo = param.dragInfo
end

function AIEditorCmdPickUpBlock:Execute()
  self.super.Execute(self)
  local luaNode = GetInst("AIEditorFactory"):GetLuaNode(self._cmdData.uuid)
  if luaNode then
    luaNode:PickUp()
    luaNode:GetUiNode():retain()
    luaNode:RemoveFromParent()
  end
end

function AIEditorCmdPickUpBlock:Revoke()
  local cmd = ClassList.AIEditorCmdPlaceBlock.new(self._cmdData)
  cmd:Execute()
end
