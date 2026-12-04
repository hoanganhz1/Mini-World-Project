local SceneEditorShortcutMsg = ClassEx("SceneEditorShortcutMsg")

function SceneEditorShortcutMsg:Init()
  self.msghandler = GetInst("SceneEditorMsgHandler")
  self.callFuncTab = self:MsgHandlerList()
  self.msghandler:regByEventTab(self.callFuncTab)
end

function SceneEditorShortcutMsg:OnExit()
  self.msghandler:unregByEventTab(self.callFuncTab)
end

function SceneEditorShortcutMsg:MsgHandlerList()
  return {}
end
