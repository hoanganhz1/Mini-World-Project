local SceneTreeCmdSyncAllReferNode = ClassEx("SceneTreeCmdSyncAllReferNode", ClassList.SceneEditorCmdBase)

function SceneTreeCmdSyncAllReferNode:Init(param)
  self._cmdData.oldData = param.oldData
  self._cmdData.newData = param.newData
end

function SceneTreeCmdSyncAllReferNode:Execute()
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if type(self._cmdData.newData) == "table" then
    for i = 1, #self._cmdData.newData do
      local data = self._cmdData.newData[i]
      if data then
        local oldNode = proj:GetNodeByInstanceId(data.instanceid)
        if oldNode then
          proj:DeleteNodes({oldNode})
          local newNode = GetInst("SceneProjectMgr"):UnSerializeObject(data.nodecfg)
          proj:CreateInstancesFromNode(newNode, true)
          newNode.uuid = data.uuid or newNode.uuid
          local pos = newNode:GetLocalPosition()
          if data.parent then
            local parant = proj:GetNodeByInstanceId(data.parent)
            if parant then
              newNode:SetParent(parant, data.index)
            end
          else
            GetInst("SceneTreeInterface"):AttachProjectRootScene(newNode, data.index)
          end
          newNode:SetPosition(pos.x, pos.y, pos.z)
        end
      end
    end
    local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
    msgHandler:dispatcher(SceneTreeDefine.common.cmd_update)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_cmd)
  end
end

function SceneTreeCmdSyncAllReferNode:Revoke()
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if type(self._cmdData.oldData) == "table" then
    for i = 1, #self._cmdData.oldData do
      local data = self._cmdData.oldData[i]
      if data then
        local oldNode = proj:GetNodeByInstanceId(data.instanceid)
        if oldNode then
          proj:DeleteNodes({oldNode})
          local newNode = GetInst("SceneProjectMgr"):UnSerializeObject(data.nodecfg)
          proj:CreateInstancesFromNode(newNode, true)
          newNode.uuid = data.uuid or newNode.uuid
          local pos = newNode:GetLocalPosition()
          if data.parent then
            local parant = proj:GetNodeByInstanceId(data.parent)
            if parant then
              newNode:SetParent(parant, data.index)
            end
          else
            GetInst("SceneTreeInterface"):AttachProjectRootScene(newNode, data.index)
          end
          newNode:SetPosition(pos.x, pos.y, pos.z)
        end
      end
    end
    local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
    msgHandler:dispatcher(SceneTreeDefine.common.cmd_update)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_cmd)
  end
end

function SceneTreeCmdSyncAllReferNode:Remove()
  self.super:Remove()
end
