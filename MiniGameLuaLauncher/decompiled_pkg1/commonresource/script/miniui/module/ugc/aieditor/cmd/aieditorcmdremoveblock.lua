local AIEditorCmdRemoveBlock = ClassEx("AIEditorCmdRemoveBlock", ClassList.AIEditorCmdBase)

function AIEditorCmdRemoveBlock:Init(param)
  if not param.cfg or not param.uuid then
    print("AIEditorCmdRemoveBlock.param:Error")
  end
  self._cmdData.cfg = table.clone(param.cfg)
  self._cmdData.uuid = param.uuid
  self._cmdData.isClearAll = param.isClearAll
end

function AIEditorCmdRemoveBlock:Execute()
  self.super.Execute(self)
  local luaNode = GetInst("AIEditorFactory"):GetLuaNode(self._cmdData.uuid)
  if luaNode then
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.CLICK_EMPTY)
    luaNode:RemoveFromParent()
    luaNode:GetUiNode():release()
    luaNode:RemoveNode()
    local project = GetInst("AIProjectManager"):GetCurProject()
    project:DeleteNodeByUUID(luaNode:GetUUID())
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SYNC_BLOCK_RECT)
    if luaNode:IsNode() then
      self._msgHandler:dispatcher(AIDefine.msg.REFRESH_ALLNODE_RUNIDX)
    end
  end
end

function AIEditorCmdRemoveBlock:Revoke()
  local cmd = ClassList.AIEditorCmdAddBlock.new(self._cmdData)
  cmd:Execute()
end
