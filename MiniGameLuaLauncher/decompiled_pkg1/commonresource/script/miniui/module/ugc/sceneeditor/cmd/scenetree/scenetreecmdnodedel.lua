local SceneTreeCmdNodeDel = ClassEx("SceneTreeCmdNodeDel", ClassList.SceneEditorCmdBase)

function SceneTreeCmdNodeDel:Init(param)
  self._cmdData.nodesInfo = param.nodesInfo
end

function SceneTreeCmdNodeDel:Execute()
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if not proj then
    return
  end
  if type(self._cmdData.nodesInfo) == "table" then
    local listNodes = {}
    for i = 1, #self._cmdData.nodesInfo do
      local data = self._cmdData.nodesInfo[i]
      if data then
        local node = proj:GetNodeByInstanceId(data.id)
        table.insert(listNodes, node)
      end
    end
    if proj and listNodes and 0 < #listNodes then
      proj:DeleteNodes(listNodes)
      ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
      local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
      msgHandler:dispatcher(SceneTreeDefine.common.delete_node, {listNodes = listNodes})
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_cmd)
    end
  end
end

function SceneTreeCmdNodeDel:Revoke()
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if type(self._cmdData.nodesInfo) == "table" then
    local isInPrefab = false
    if GetInst("SceneTreeInterface"):IsScenePrefab(proj) then
      isInPrefab = true
    end
    local listNodes = {}
    for i = 1, #self._cmdData.nodesInfo do
      local data = self._cmdData.nodesInfo[i]
      if data and data.projectUuid == proj.uuid then
        local newNode = proj:CreateNode(SceneTreeDefine.NodeType.Empty)
        newNode:UnSerialize(data.nodecfg)
        proj:CreateInstancesFromNode(newNode, true, isInPrefab)
        local pos = newNode:GetInstanceLocalPosition()
        local scale = newNode:GetInstanceLocalScale()
        local localRotation = newNode:GetRotation()
        if data.parent then
          local parant = proj:GetNodeByInstanceId(data.parent)
          if parant then
            newNode:SetParent(parant, data.index)
          end
        else
          GetInst("SceneTreeInterface"):AttachProjectRootScene(newNode, data.index)
        end
        newNode:SetRotation(localRotation.x, localRotation.y, localRotation.z)
        newNode:SetPosition(pos.x, pos.y, pos.z)
        newNode:SetScale(scale.x, scale.y, scale.z)
        table.insert(listNodes, newNode)
      end
    end
    if 0 < #listNodes then
      local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
      msgHandler:dispatcher(SceneTreeDefine.common.create_node, {listNodes = listNodes})
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_cmd)
      ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
      for _, node in ipairs(listNodes) do
        local id = node:GetInstanceId()
        ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, id, true)
      end
    end
  end
end

function SceneTreeCmdNodeDel:Remove()
  self.super:Remove()
end
