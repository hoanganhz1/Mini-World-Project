local SceneTreeCmdNodeCombo = ClassEx("SceneTreeCmdNodeCombo", ClassList.SceneEditorCmdBase)

function SceneTreeCmdNodeCombo:Init(param)
  self._cmdData.emptyNode = param.emptyNode
  self._cmdData.childNodes = param.childNodes
  self._cmdData.parent = param.parent
  self._cmdData.index = param.index
end

function SceneTreeCmdNodeCombo:Execute()
  if not self._cmdData.childNodes then
    return
  end
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if not proj then
    return
  end
  local newNode = self._cmdData.emptyNode
  proj:CreateInstancesFromNode(newNode, true)
  local pos = newNode:GetLocalPosition()
  if self._cmdData.parent then
    local parant = proj:GetNodeByInstanceId(self._cmdData.parent)
    if parant then
      newNode:SetParent(parant, self._cmdData.index)
    end
  else
    GetInst("SceneTreeInterface"):AttachProjectRootScene(newNode, self._cmdData.index)
  end
  newNode:SetPosition(pos.x, pos.y, pos.z)
  for index, value in ipairs(self._cmdData.childNodes) do
    local node = proj:GetNodeByInstanceId(value)
    if node then
      node:SetParent(newNode)
    end
  end
  local objid = newNode:GetInstanceId()
  if objid then
    NotifyWorldObjCreate(2, 9)
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, objid)
    local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
    msgHandler:dispatcher(SceneTreeDefine.common.create_node, {
      listNodes = self._cmdData.childNodes
    })
  end
end

function SceneTreeCmdNodeCombo:Revoke()
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if not proj then
    return
  end
  local id = self._cmdData.emptyNode:GetInstanceId()
  local node = proj:GetNodeByInstanceId(id)
  if node then
    local listNodes = {}
    table.insert(listNodes, node)
    local children = proj:UnGroupNode(listNodes)
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
    NotifyWorldObjCreate(2, 9)
    for _, value in ipairs(children) do
      local objid = value:GetInstanceId()
      if objid then
        ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, objid, true)
      end
    end
    local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
    msgHandler:dispatcher(SceneTreeDefine.common.delete_node, {
      listNodes = self._cmdData.childNodes
    })
  end
end

function SceneTreeCmdNodeCombo:Remove()
  self.super:Remove()
end
