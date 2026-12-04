local AIEditorCmdPlaceBlock = ClassEx("AIEditorCmdPlaceBlock", ClassList.AIEditorCmdBase)

function AIEditorCmdPlaceBlock:Init(param)
  if not param.uuid or not param.dragInfo then
    print("VisualCodeCmdPickUpBlock.param:Error")
  end
  self._cmdData.dragInfo = param.dragInfo
  self._cmdData.uuid = param.uuid
end

function AIEditorCmdPlaceBlock:Execute()
  self.super.Execute(self)
  local uuid = self._cmdData.uuid
  local luaNode = GetInst("AIEditorFactory"):GetLuaNode(uuid)
  if luaNode then
    local param = {
      luaBlock = luaNode,
      dragInfo = self._cmdData.dragInfo
    }
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.PLACE_BLOCK, param)
    luaNode:GetUiNode():release()
  end
end

function AIEditorCmdPlaceBlock:Revoke()
  local cmd = ClassList.AIEditorCmdPickUpBlock.new(self._cmdData)
  cmd:Execute()
end
