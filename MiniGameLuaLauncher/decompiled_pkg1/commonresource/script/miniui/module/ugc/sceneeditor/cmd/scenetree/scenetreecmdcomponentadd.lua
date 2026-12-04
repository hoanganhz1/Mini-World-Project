local SceneTreeCmdComponent = ClassEx("SceneTreeCmdComponent", ClassList.SceneEditorCmdBase)

function SceneTreeCmdComponent:Init(param)
  self._cmdData = param
  self._cmdData.objId = param.objId
  self._cmdData.componentId = param.componentId
  self._cmdData.componentCfg = param.componentCfg
end

function SceneTreeCmdComponent:AddComponent()
  if not self._cmdData.componentId or not self._cmdData.objId then
    return
  end
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(self._cmdData.objId)
  if sceneNode then
    local component = sceneNode:GetComponentByName(self._cmdData.componentId)
    if component then
    else
      if self._cmdData.componentCfg then
        component = sceneNode:CreateComponentByCfg(self._cmdData.componentCfg)
      else
        component = sceneNode:CreateComponent(self._cmdData.componentId)
      end
      if component then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Set_ComponentList_ShrikData, {
          componentId = self._cmdData.componentId,
          shrink = true
        })
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Layer_2_Back)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Update_ObjectList_View, {
          objId = self._cmdData.objId
        })
      end
    end
  end
end

function SceneTreeCmdComponent:RemoveComponent()
  if not self._cmdData.componentId or not self._cmdData.objId then
    return
  end
  if UGCGetInst("RuleMgr"):IsCanRemoveComponent(self._cmdData.objId, self._cmdData.componentId) then
    local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
    local sceneNode = SceneProject:GetNodeByInstanceId(self._cmdData.objId)
    if sceneNode and sceneNode:DeleteComponentByName(self._cmdData.componentId) then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Set_ComponentList_ShrikData, {
        componentId = self._cmdData.componentId,
        shrink = nil
      })
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Notify_Layer_2_Back)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Update_ObjectList_View, {
        objId = self._cmdData.objId
      })
    end
  else
    ShowGameTips(GetS(300539))
  end
end

function SceneTreeCmdComponent:Remove()
  self.super:Remove()
end

local SceneTreeCmdComponentAdd = ClassEx("SceneTreeCmdComponentAdd", ClassList.SceneTreeCmdComponent)

function SceneTreeCmdComponentAdd:Init(param)
  self.super:Init(param)
end

function SceneTreeCmdComponentAdd:Execute()
  self:AddComponent()
end

function SceneTreeCmdComponentAdd:Revoke()
  self:RemoveComponent()
end

function SceneTreeCmdComponentAdd:Remove()
  self.super:Remove()
end

local SceneTreeCmdComponentRemove = ClassEx("SceneTreeCmdComponentRemove", ClassList.SceneTreeCmdComponent)

function SceneTreeCmdComponentRemove:Init(param)
  if param.componentId and not param.componentCfg then
    local objId = GetInst("ParamsManager"):GetObjId()
    local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
    local sceneNode = SceneProject:GetNodeByInstanceId(objId)
    if sceneNode then
      local component = sceneNode:GetComponentByName(param.componentId)
      if component then
        param.componentCfg = {}
        component:SerializeTo(param.componentCfg, SceneTreeDefine.SerializeType.ComponentMerge)
      end
    end
  end
  self.super:Init(param)
end

function SceneTreeCmdComponentRemove:Execute()
  self:RemoveComponent()
end

function SceneTreeCmdComponentRemove:Revoke()
  self:AddComponent()
end

function SceneTreeCmdComponentRemove:Remove()
  self.super:Remove()
end
