local SceneEditorCmdMsg = ClassEx("SceneEditorCmdMsg")

function SceneEditorCmdMsg:Init()
  self.msghandler = GetInst("SceneEditorMsgHandler")
  self.callFuncTab = self:MsgHandlerList()
  self.msghandler:regByEventTab(self.callFuncTab)
end

function SceneEditorCmdMsg:OnExit()
  self.msghandler:unregByEventTab(self.callFuncTab)
end

function SceneEditorCmdMsg:MsgHandlerList()
  local switch = {
    [SceneEditorUIDef.cmd.add] = function(cmd)
      GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(cmd)
    end,
    [SceneEditorUIDef.cmd.back] = function()
      GetInst("SceneEditorCmdManager"):Back()
      GetInst("WorldObjDataManager"):AdjustPlayerPos()
    end,
    [SceneEditorUIDef.cmd.forward] = function()
      GetInst("SceneEditorCmdManager"):Forward()
      GetInst("WorldObjDataManager"):AdjustPlayerPos()
    end
  }
  return switch
end
