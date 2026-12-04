local VisualCodeCmdUpdateComments = ClassEx("VisualCodeCmdUpdateComments", ClassList.VisualCodeCmdBase)

function VisualCodeCmdUpdateComments:Init(param)
  if not param.id then
    print("VisualCodeCmdUpdateComments.param:Error")
  end
  self._cmdData = param
end

function VisualCodeCmdUpdateComments:Execute()
  self.super.Execute(self)
  if self._cmdData.typ == VisualCodeDef.CommentsType.blockComments then
    local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(self._cmdData.id)
    if luaNode then
      local commentsInst = luaNode:GetCommentsInst()
      if commentsInst then
        commentsInst:UpdateCommentsForward(self._cmdData)
      end
      luaNode:SyncStageLayerRect()
    end
  elseif self._cmdData.typ == VisualCodeDef.CommentsType.globalComments then
    GetInst("CommentsCreator"):UpdateCommentsForward(self._cmdData)
  end
end

function VisualCodeCmdUpdateComments:Revoke()
  self.super.Execute(self)
  if self._cmdData.typ == VisualCodeDef.CommentsType.blockComments then
    local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(self._cmdData.id)
    if luaNode then
      local commentsInst = luaNode:GetCommentsInst()
      if commentsInst then
        commentsInst:UpdateCommentsBack(self._cmdData)
      end
      luaNode:SyncStageLayerRect()
    end
  elseif self._cmdData.typ == VisualCodeDef.CommentsType.globalComments then
    GetInst("CommentsCreator"):UpdateCommentsBack(self._cmdData)
  end
end
