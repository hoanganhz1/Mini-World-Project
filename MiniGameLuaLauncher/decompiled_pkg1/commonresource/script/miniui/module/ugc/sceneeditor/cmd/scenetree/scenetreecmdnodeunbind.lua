local SceneTreeCmdNodeUnBind = ClassEx("SceneTreeCmdNodeUnBind", ClassList.SceneEditorCmdBase)

function SceneTreeCmdNodeUnBind:Init(param)
  self._cmdData.sceneNode = param.sceneNode
  self._cmdData.childrenData = param.childrenData
end

function SceneTreeCmdNodeUnBind:Execute()
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if not proj then
    return
  end
  local childrenData = self._cmdData.childrenData
  local listNodes = {}
  for index, value in ipairs(self._cmdData.childrenData) do
    table.insert(listNodes, value.child)
  end
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if proj and childrenData and 0 < #childrenData then
    if self._cmdData.sceneNode then
      for index, value in ipairs(childrenData) do
        if value.child and value.child:GetInstanceId() then
          value.child:SetParent(self._cmdData.sceneNode)
        end
      end
    else
      proj:DeleteNodes(listNodes)
    end
    NotifyWorldObjCreate(2, 9)
    local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
    msgHandler:dispatcher(SceneTreeDefine.common.delete_node, {listNodes = listNodes})
    GetInst("SceneProjectMgr"):SaveCurProject()
  end
end

function SceneTreeCmdNodeUnBind:Revoke()
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if not proj then
    return
  end
  local childrenData = self._cmdData.childrenData
  local proj = GetInst("SceneProjectMgr"):GetCurProject()
  if proj and childrenData and 0 < #childrenData then
    local listNodes = {}
    for index, value in ipairs(childrenData) do
      value.child:SetParent(value.parent, value.sortIndex)
      table.insert(listNodes, value.child)
    end
    NotifyWorldObjCreate(2, 9)
    local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
    msgHandler:dispatcher(SceneTreeDefine.common.create_node, {listNodes = listNodes})
    GetInst("SceneProjectMgr"):SaveCurProject()
  end
end

function SceneTreeCmdNodeUnBind:Remove()
  self.super:Remove()
end
