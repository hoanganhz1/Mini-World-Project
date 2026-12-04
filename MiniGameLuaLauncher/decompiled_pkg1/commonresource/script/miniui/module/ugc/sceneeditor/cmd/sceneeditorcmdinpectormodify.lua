local SceneEditorCmdInpectorModify = ClassEx("SceneEditorCmdInpectorModify", ClassList.SceneEditorCmdBase)

function SceneEditorCmdInpectorModify:Init(param)
  local curNode = self._dataCenter:GetCurNode()
  if not curNode then
    self.isEnable = false
    return
  end
  local curProject = self._dataCenter:GetProject()
  self._cmdData.curNode = curNode
  self._cmdData.project = curProject
  self._cmdData.parentNode = curNode:GetParent()
  self._cmdData.id = param.id
  self._cmdData.key = param.key
  self._cmdData.oldValue = param.oldValue
  self._cmdData.newValue = param.newValue
end

function SceneEditorCmdInpectorModify:Execute()
  local component = self._cmdData.curNode:GetComponentById(self._cmdData.id)
  if component then
    component:SetParam(self._cmdData.key, self._cmdData.newValue)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.inspector.ui_refresh)
    if not self.notAddCmdList and component.Name == "Transform" then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.inspector.object_pos_change)
    end
  end
end

function SceneEditorCmdInpectorModify:Revoke()
  local component = self._cmdData.curNode:GetComponentById(self._cmdData.id)
  if component then
    component:SetParam(self._cmdData.key, self._cmdData.oldValue)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.inspector.ui_refresh)
    if not self.notAddCmdList and component.Name == "Transform" then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.inspector.object_pos_change)
    end
  end
end

function SceneEditorCmdInpectorModify:Remove()
  self.super:Remove()
end
