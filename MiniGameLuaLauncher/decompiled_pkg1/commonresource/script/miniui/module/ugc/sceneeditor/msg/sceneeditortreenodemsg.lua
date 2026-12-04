local SceneEditorTreeNodeMsg = ClassEx("SceneEditorTreeNodeMsg")

function SceneEditorTreeNodeMsg:Init()
  self.msghandler = GetInst("SceneEditorMsgHandler")
  self.callFuncTab = self:MsgHandlerList()
  self.msghandler:regByEventTab(self.callFuncTab)
end

function SceneEditorTreeNodeMsg:OnExit()
  self.msghandler:unregByEventTab(self.callFuncTab)
end

function SceneEditorTreeNodeMsg:MsgHandlerList()
  local switch = {
    [SceneEditorUIDef.tree_node.data_add_object_node] = function(eventName, param)
      local curCmd = ClassList.SceneEditorCmdTreeAdd.new(param)
      GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
    end,
    [SceneEditorUIDef.tree_node.data_del] = function(...)
      local curCmd = ClassList.SceneEditorCmdTreeDel.new()
      GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
    end,
    [SceneEditorUIDef.tree_node.data_select] = function(eventName, param)
      GetInst("SceneEditorUIDataCenter"):SetCurNodeId(param.id)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.tree_node.ui_node_select)
    end,
    [SceneEditorUIDef.tree_node.data_become_preftab] = function(eventName, param)
      local curNode = GetInst("SceneEditorUIDataCenter"):GetCurNode()
      local curProject = GetInst("SceneEditorUIDataCenter"):GetProject()
      if curNode and curProject then
        GetInst("SceneEditorProjectManager"):SaveNode2Prefab(curNode)
      end
    end,
    [SceneEditorUIDef.tree_node.data_add_component] = function(eventName, param)
      local curCmd = ClassList.SceneEditorCmdTreeAddComponent.new(param)
      GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
    end,
    [SceneEditorUIDef.tree_node.data_add_pref] = function(eventName, param)
      local curCmd = ClassList.SceneEditorCmdTreeAddNodeByPref.new(param)
      GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
    end
  }
  return switch
end
