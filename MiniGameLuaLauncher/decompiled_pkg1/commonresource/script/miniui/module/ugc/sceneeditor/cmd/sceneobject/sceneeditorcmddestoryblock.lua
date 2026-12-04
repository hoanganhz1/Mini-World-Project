local SceneEditorCmdDestoryBlock = ClassEx("SceneEditorCmdDestoryBlock", ClassList.SceneEditorCmdBase)

function SceneEditorCmdDestoryBlock:Init(param)
  self._cmdData.idx = param.cmdIdx
  if self._cmdData.idx == 0 then
    self.isEnable = false
  end
end

function SceneEditorCmdDestoryBlock:Execute()
  UGCBlockCmdMgr:DestoryBlockCmd(self._cmdData.idx)
end

function SceneEditorCmdDestoryBlock:Revoke()
  UGCBlockCmdMgr:PlaceBlockCmd(self._cmdData.idx)
end

function SceneEditorCmdDestoryBlock:Remove()
  UGCBlockCmdMgr:RemoveCmd(self._cmdData.idx)
  print("RemoveCmd", self._cmdData.idx)
  self.super.Remove(self)
end
