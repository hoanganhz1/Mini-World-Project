local VisualCodeCmdAddComments = ClassEx("VisualCodeCmdAddComments", ClassList.VisualCodeCmdBase)

function VisualCodeCmdAddComments:Init(param)
  if not param.id or not param.typ then
    print("VisualCodeCmdAddComments.param")
  end
  self._cmdData = param
end

function VisualCodeCmdAddComments:Execute()
  self.super.Execute(self)
  if self._cmdData.typ == VisualCodeDef.CommentsType.blockComments then
    local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(self._cmdData.id)
    if luaNode then
      local commentsInst = ClassList.CommentsNode.new()
      luaNode:SetCommentsInst(commentsInst)
      commentsInst:InitData(self._cmdData)
      commentsInst:AddComments(self._cmdData)
    end
  elseif self._cmdData.typ == VisualCodeDef.CommentsType.globalComments then
    GetInst("CommentsCreator"):CreateGlobalComments(self._cmdData)
  end
end

function VisualCodeCmdAddComments:Revoke()
  self.super.Execute(self)
  if self._cmdData.typ == VisualCodeDef.CommentsType.blockComments then
    local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(self._cmdData.id)
    if luaNode then
      local commentsInst = luaNode:GetCommentsInst()
      if commentsInst then
        commentsInst:DelComments(self._cmdData)
      end
    end
  elseif self._cmdData.typ == VisualCodeDef.CommentsType.globalComments then
    GetInst("CommentsCreator"):RemoveGlobalComments(self._cmdData)
  end
end
