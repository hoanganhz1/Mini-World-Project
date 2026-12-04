local SceneTreeCmdNodeRename = ClassEx("SceneTreeCmdNodeRename", ClassList.SceneEditorCmdBase)

function SceneTreeCmdNodeRename:Init(param)
  self._cmdData.id = param.id
  self._cmdData.uuid = param.uuid
  self._cmdData.oldName = param.oldName
  self._cmdData.newName = param.newName
end

function SceneTreeCmdNodeRename:Execute()
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if not proj then
    return
  end
  local node = proj:GetNodeByInstanceId(self._cmdData.id)
  if node then
    node:SetName(self._cmdData.newName)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_cmd)
    local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
    msgHandler:dispatcher(SceneTreeDefine.common.rename_node)
  end
end

function SceneTreeCmdNodeRename:Revoke()
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if not proj then
    return
  end
  local node = proj:GetNodeByInstanceId(self._cmdData.id)
  if node then
    node:SetName(self._cmdData.oldName)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_cmd)
    local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
    msgHandler:dispatcher(SceneTreeDefine.common.rename_node)
  end
end

function SceneTreeCmdNodeRename:Remove()
  self.super:Remove()
end
