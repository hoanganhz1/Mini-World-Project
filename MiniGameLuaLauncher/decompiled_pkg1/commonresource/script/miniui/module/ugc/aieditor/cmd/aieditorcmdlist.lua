local AIEditorCmdList = ClassEx("AIEditorCmdList", ClassList.AIEditorCmdBase)

function AIEditorCmdList:Init(param)
  self._cmdData.list = {}
end

function AIEditorCmdList:Execute()
  for _, cmd in ipairs(self._cmdData.list) do
    cmd:Execute()
  end
end

function AIEditorCmdList:Revoke()
  for i = #self._cmdData.list, 1, -1 do
    local cmd = self._cmdData.list[i]
    cmd:Revoke()
  end
end

function AIEditorCmdList:AddAndExecteSubCmds(cmdTab, notExecte, index)
  local newIndex = index
  for _, cmd in ipairs(cmdTab) do
    if index then
      table.insert(self._cmdData.list, newIndex, cmd)
      newIndex = newIndex + 1
    else
      table.insert(self._cmdData.list, cmd)
    end
    if not notExecte and not cmd:HasExecute() then
      cmd:Execute()
    end
  end
end

function AIEditorCmdList:AddSubCmd(cmd, index)
  if cmd.Init then
    cmd = {cmd}
  end
  self:AddAndExecteSubCmds(cmd, true, index)
end

function AIEditorCmdList:AddAndExecteSubCmd(cmd, index)
  if cmd.Init then
    cmd = {cmd}
  end
  self:AddAndExecteSubCmds(cmd, false, index)
end
