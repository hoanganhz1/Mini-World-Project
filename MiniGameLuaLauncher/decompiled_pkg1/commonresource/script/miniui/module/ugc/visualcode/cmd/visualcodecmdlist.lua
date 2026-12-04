local VisualCodeCmdList = ClassEx("VisualCodeCmdList", ClassList.VisualCodeCmdBase)

function VisualCodeCmdList:Init(param)
  self._cmdData.list = {}
end

function VisualCodeCmdList:Execute()
  for _, cmd in ipairs(self._cmdData.list) do
    cmd:Execute()
  end
end

function VisualCodeCmdList:Revoke()
  for i = #self._cmdData.list, 1, -1 do
    local cmd = self._cmdData.list[i]
    cmd:Revoke()
  end
end

function VisualCodeCmdList:AddAndExecteSubCmds(cmdTab, notExecte)
  for _, cmd in ipairs(cmdTab) do
    table.insert(self._cmdData.list, cmd)
    if not notExecte and not cmd:HasExecute() then
      cmd:Execute()
    end
  end
end

function VisualCodeCmdList:AddSubCmd(cmd)
  if cmd.Init then
    cmd = {cmd}
  end
  self:AddAndExecteSubCmds(cmd, true)
end

function VisualCodeCmdList:AddAndExecteSubCmd(cmd)
  if cmd.Init then
    cmd = {cmd}
  end
  self:AddAndExecteSubCmds(cmd)
end
