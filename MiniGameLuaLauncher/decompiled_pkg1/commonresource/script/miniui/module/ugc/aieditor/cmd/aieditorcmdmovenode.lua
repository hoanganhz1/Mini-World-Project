local AIEditorCmdMoveNode = ClassEx("AIEditorCmdMoveNode", ClassList.AIEditorCmdBase)

function AIEditorCmdMoveNode:Init(param)
  if not param.uuid or not param.moveInfo then
    print("AIEditorCmdMoveNode.param:Error")
  end
  self._cmdData.uuid = param.uuid
  self._cmdData.moveInfo = param.moveInfo
end

function AIEditorCmdMoveNode:Execute()
  self.super.Execute(self)
  self:ToPos(self._cmdData.moveInfo.endPos)
end

function AIEditorCmdMoveNode:Revoke()
  self:ToPos(self._cmdData.moveInfo.beginPos)
end

function AIEditorCmdMoveNode:ToPos(pos)
  local luaNode = GetInst("AIEditorFactory"):GetLuaNode(self._cmdData.uuid)
  if luaNode then
    luaNode:SetPosition(pos.x, pos.y)
    local project = GetInst("AIProjectManager"):GetCurProject()
    if project then
      local node = project:FindNodeFast(luaNode:GetUUID())
      if node then
        project:SetNodePosition(node, pos.x, pos.y)
      end
    end
  end
end
