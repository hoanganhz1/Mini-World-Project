local AIEditorCmdUpdateComments = ClassEx("AIEditorCmdUpdateComments", ClassList.AIEditorCmdBase)

function AIEditorCmdUpdateComments:Init(param)
  if not param.id then
    print("AIEditorCmdUpdateComments.param:Error")
  end
  self._cmdData = param
end

function AIEditorCmdUpdateComments:Execute()
  self.super.Execute(self)
  if self._cmdData.typ == VisualCodeDef.CommentsType.blockComments then
    local luaNode = GetInst("AIEditorFactory"):GetLuaNode(self._cmdData.id)
    if luaNode then
      local commentsInst = luaNode:GetCommentsInst()
      if commentsInst then
        commentsInst:UpdateCommentsForward(self._cmdData)
      end
      luaNode:SyncStageLayerRect()
    end
  elseif self._cmdData.typ == VisualCodeDef.CommentsType.globalComments then
    GetInst("AIEditorCommentsCreator"):UpdateCommentsForward(self._cmdData)
  end
end

function AIEditorCmdUpdateComments:Revoke()
  self.super.Execute(self)
  if self._cmdData.typ == VisualCodeDef.CommentsType.blockComments then
    local luaNode = GetInst("AIEditorFactory"):GetLuaNode(self._cmdData.id)
    if luaNode then
      local commentsInst = luaNode:GetCommentsInst()
      if commentsInst then
        commentsInst:UpdateCommentsBack(self._cmdData)
      end
      luaNode:SyncStageLayerRect()
    end
  elseif self._cmdData.typ == VisualCodeDef.CommentsType.globalComments then
    GetInst("AIEditorCommentsCreator"):UpdateCommentsBack(self._cmdData)
  end
end
