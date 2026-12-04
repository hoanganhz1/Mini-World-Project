local SceneEditorInpectorMsg = ClassEx("SceneEditorInpectorMsg")

function SceneEditorInpectorMsg:Init()
  self.msghandler = GetInst("SceneEditorMsgHandler")
  self.callFuncTab = self:MsgHandlerList()
  self.msghandler:regByEventTab(self.callFuncTab)
end

function SceneEditorInpectorMsg:OnExit()
  self.msghandler:unregByEventTab(self.callFuncTab)
end

function SceneEditorInpectorMsg:MsgHandlerList()
  local switch = {
    [SceneEditorUIDef.inspector.data_modify] = function(eventName, ...)
      local curCmd = ClassList.SceneEditorCmdInpectorModify.new(...)
      GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
    end
  }
  return switch
end
