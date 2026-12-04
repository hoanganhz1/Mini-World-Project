local SceneEditorCmdList = ClassEx("SceneEditorCmdList", ClassList.SceneEditorCmdBase)

function SceneEditorCmdList:Init(param)
  self._cmdData.list = {}
end

function SceneEditorCmdList:Execute()
  for _, cmd in ipairs(self._cmdData.list) do
    cmd:Execute()
  end
end

function SceneEditorCmdList:Revoke()
  for i = #self._cmdData.list, 1, -1 do
    local cmd = self._cmdData.list[i]
    cmd:Revoke()
  end
end

function SceneEditorCmdList:AddAndExecteSubCmds(cmdTab, notExecte)
  for _, cmd in ipairs(cmdTab) do
    table.insert(self._cmdData.list, cmd)
    if not notExecte and not cmd:HasExecute() then
      cmd:Execute()
    end
  end
end

function SceneEditorCmdList:AddSubCmd(cmd)
  if cmd.Init then
    cmd = {cmd}
  end
  self:AddAndExecteSubCmds(cmd, true)
end

function SceneEditorCmdList:AddAndExecteSubCmd(cmd)
  if cmd.Init then
    cmd = {cmd}
  end
  self:AddAndExecteSubCmds(cmd)
end
