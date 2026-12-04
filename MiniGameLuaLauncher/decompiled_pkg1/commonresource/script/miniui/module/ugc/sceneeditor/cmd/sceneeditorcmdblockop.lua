local SceneEditorCmdBlockOp = ClassEx("SceneEditorCmdBlockOp", ClassList.SceneEditorCmdBase)

function SceneEditorCmdBlockOp:Init(param)
  self._cmdData.idx = param.cmdIdx
  self._cmdData.cmdType = param.cmdType
  print("new SceneEditorCmdBlockOp", self._cmdData)
  if self._cmdData.idx == 0 then
    self.isEnable = false
  end
end

function SceneEditorCmdBlockOp:Execute()
  UGCCmdMgr:Execute(self._cmdData.cmdType, self._cmdData.idx)
end

function SceneEditorCmdBlockOp:Revoke()
  UGCCmdMgr:Revoke(self._cmdData.cmdType, self._cmdData.idx)
end

function SceneEditorCmdBlockOp:Remove()
  UGCCmdMgr:RemoveCmd(self._cmdData.cmdType, self._cmdData.idx)
  print("RemoveCmd", self._cmdData.idx)
  self.super.Remove(self)
end
