local ScenetreeCmdNodeSortOrder = ClassEx("ScenetreeCmdNodeSortOrder", ClassList.SceneEditorCmdBase)

function ScenetreeCmdNodeSortOrder:Init(param)
  self._cmdData.oldData = param.oldData
  self._cmdData.newData = param.newData
end

function ScenetreeCmdNodeSortOrder:Execute()
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if not proj then
    return
  end
  if type(self._cmdData.newData) == "table" then
    local listNodes = {}
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
    for i = 1, #self._cmdData.newData do
      local data = self._cmdData.newData[i]
      local instanceid = data.objId or 0
      local parentid = data.parentid or 0
      local sortIndex = data.sortIndex or 1
      local node = proj:GetNodeByInstanceId(instanceid)
      local parent = proj:GetNodeByInstanceId(parentid)
      table.insert(listNodes, node)
      if not parent and GetInst("SceneTreeInterface"):IsSceneProject(proj) then
        parent = proj:GetScene()
      end
      if node and parent then
        local nodeParent = node:GetParent()
        if nodeParent then
          nodeParent:RemoveChild(node)
        end
        node:SetParent(parent, sortIndex)
      end
    end
    NotifyWorldObjCreate(2, 9)
    for i = 1, #self._cmdData.newData do
      local data = self._cmdData.newData[i]
      ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, data.objId, true)
    end
    local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
    msgHandler:dispatcher(SceneTreeDefine.common.delete_node, {listNodes = listNodes})
    msgHandler:dispatcher(SceneTreeDefine.common.create_node, {listNodes = listNodes})
  end
end

function ScenetreeCmdNodeSortOrder:Revoke()
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if not proj then
    return
  end
  if type(self._cmdData.oldData) == "table" then
    local listNodes = {}
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
    for i = 1, #self._cmdData.oldData do
      local data = self._cmdData.oldData[i]
      local instanceid = data.objId or 0
      local parentid = data.parentid or 0
      local sortIndex = data.sortIndex or 1
      local node = proj:GetNodeByInstanceId(instanceid)
      local parent = proj:GetNodeByInstanceId(parentid)
      table.insert(listNodes, node)
      if not parent and GetInst("SceneTreeInterface"):IsSceneProject(proj) then
        parent = proj:GetScene()
      end
      if node and parent then
        local nodeParent = node:GetParent()
        if nodeParent then
          nodeParent:RemoveChild(node)
        end
        node:SetParent(parent, sortIndex)
      end
    end
    NotifyWorldObjCreate(2, 9)
    for i = 1, #self._cmdData.oldData do
      local data = self._cmdData.oldData[i]
      ClientGameMgr:getCurGame():SetCurSelectTriggerObj(9, data.objId, true)
    end
    local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
    msgHandler:dispatcher(SceneTreeDefine.common.delete_node, {listNodes = listNodes})
    msgHandler:dispatcher(SceneTreeDefine.common.create_node, {listNodes = listNodes})
  end
end

function ScenetreeCmdNodeSortOrder:Remove()
  self.super:Remove()
end
