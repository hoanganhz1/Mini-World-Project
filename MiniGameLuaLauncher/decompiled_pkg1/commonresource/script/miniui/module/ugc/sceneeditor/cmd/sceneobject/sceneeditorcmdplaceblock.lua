local SceneEditorCmdPlaceBlock = ClassEx("SceneEditorCmdPlaceBlock", ClassList.SceneEditorCmdBase)

function SceneEditorCmdPlaceBlock:Init(param)
  self._cmdData.idx = param.cmdIdx
  print("new SceneEditorCmdPlaceBlock", self._cmdData)
  if self._cmdData.idx == 0 then
    self.isEnable = false
  end
end

function SceneEditorCmdPlaceBlock:Execute()
  UGCBlockCmdMgr:PlaceBlockCmd(self._cmdData.idx)
end

function SceneEditorCmdPlaceBlock:Revoke()
  UGCBlockCmdMgr:DestoryBlockCmd(self._cmdData.idx)
end

function SceneEditorCmdPlaceBlock:Remove()
  UGCBlockCmdMgr:RemoveCmd(self._cmdData.idx)
  print("RemoveCmd", self._cmdData.idx)
  self.super.Remove(self)
end
