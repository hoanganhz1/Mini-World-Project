local AIEditorCmdunLink = ClassEx("AIEditorCmdunLink", ClassList.AIEditorCmdBase)

function AIEditorCmdunLink:Init(param)
  if not param.beginUUID or not param.targetUUID then
    print("AIEditorCmdunLink.param:Error")
  end
  self._cmdData.beginUUID = param.beginUUID
  self._cmdData.targetUUID = param.targetUUID
end

function AIEditorCmdunLink:Execute()
  self.super.Execute(self)
  local linkInfo = {
    beginUUID = self._cmdData.beginUUID,
    targetUUID = self._cmdData.targetUUID
  }
  local project = GetInst("AIProjectManager"):GetCurProject()
  project:SetNodeParentByUUID(self._cmdData.targetUUID, nil)
  local luaNode = GetInst("AIEditorFactory"):GetLuaNode(self._cmdData.beginUUID)
  if luaNode then
    luaNode:removeChild(self._cmdData.targetUUID)
  end
  self._msgHandler:dispatcher(AIDefine.msg.REMOVE_LINE, linkInfo)
  self._msgHandler:dispatcher(AIDefine.msg.REFRESH_ALLNODE_RUNIDX)
end

function AIEditorCmdunLink:Revoke()
  local cmd = ClassList.AIEditorCmdLink.new(self._cmdData)
  cmd:Execute()
end
