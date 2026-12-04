local AIEditorCmdDelComments = ClassEx("AIEditorCmdDelComments", ClassList.AIEditorCmdBase)

function AIEditorCmdDelComments:Init(param)
  if not param.id or not param.typ then
    print("AIEditorCmdDelComments.param:Error")
  end
  self._cmdData = param
end

function AIEditorCmdDelComments:Execute()
  self.super.Execute(self)
  if self._cmdData.typ == VisualCodeDef.CommentsType.blockComments then
    local luaNode = GetInst("AIEditorFactory"):GetLuaNode(self._cmdData.id)
    if luaNode then
      local commentsInst = luaNode:GetCommentsInst()
      if commentsInst then
        commentsInst:DelComments(self._cmdData)
      end
    end
  elseif self._cmdData.typ == VisualCodeDef.CommentsType.globalComments then
    GetInst("AIEditorCommentsCreator"):RemoveGlobalComments(self._cmdData)
  end
end

function AIEditorCmdDelComments:Revoke()
  self.super.Execute(self)
  if self._cmdData.typ == VisualCodeDef.CommentsType.blockComments then
    local luaNode = GetInst("AIEditorFactory"):GetLuaNode(self._cmdData.id)
    if luaNode then
      local commentsInst = ClassList.AIEditorCommentsNode.new()
      luaNode:SetCommentsInst(commentsInst)
      self._cmdData.root = luaNode:GetUiNode()
      commentsInst:InitData(self._cmdData)
      commentsInst:AddComments(self._cmdData)
    end
  elseif self._cmdData.typ == VisualCodeDef.CommentsType.globalComments then
    GetInst("AIEditorCommentsCreator"):CreateGlobalComments(self._cmdData)
  end
end
