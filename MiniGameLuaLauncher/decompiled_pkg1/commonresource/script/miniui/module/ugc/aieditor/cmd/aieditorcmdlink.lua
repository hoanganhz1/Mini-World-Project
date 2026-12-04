local AIEditorCmdLink = ClassEx("AIEditorCmdLink", ClassList.AIEditorCmdBase)

function AIEditorCmdLink:Init(param)
  if not param.beginUUID or not param.targetUUID then
    print("AIEditorCmdLink.param:Error")
  end
  self._cmdData.beginUUID = param.beginUUID
  self._cmdData.targetUUID = param.targetUUID
end

function AIEditorCmdLink:Execute()
  self.super.Execute(self)
  local beginUUID = self._cmdData.beginUUID
  local targetUUID = self._cmdData.targetUUID
  local luaNode = GetInst("AIEditorFactory"):GetLuaNode(beginUUID)
  local targetNode = GetInst("AIEditorFactory"):GetLuaNode(targetUUID)
  if luaNode and targetNode then
    local index = luaNode:GetChildNewIndex(targetNode)
    local project = GetInst("AIProjectManager"):GetCurProject()
    project:SetNodeParentByUUID(targetUUID, beginUUID, index)
    luaNode:AddChild(targetUUID, index)
  end
  local linkInfo = {beginUUID = beginUUID, targetUUID = targetUUID}
  self._msgHandler:dispatcher(AIDefine.msg.SHOW_LINE, linkInfo)
  self._msgHandler:dispatcher(AIDefine.msg.REFRESH_ALLNODE_RUNIDX)
end

function AIEditorCmdLink:Revoke()
  local cmd = ClassList.AIEditorCmdunLink.new(self._cmdData)
  cmd:Execute()
end
