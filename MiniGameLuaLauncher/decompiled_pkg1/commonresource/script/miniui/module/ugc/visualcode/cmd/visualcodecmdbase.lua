local VisualCodeCmdBase = ClassEx("VisualCodeCmdBase")

function VisualCodeCmdBase:Init(param)
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._cmdData = {}
  self.isEnable = true
  self.notAddCmdList = false
  self.hasExecute = false
  if type(param) == "table" then
    if param.notAddCmdList ~= nil then
      self.notAddCmdList = param.notAddCmdList
    end
    if param.isEnable ~= nil then
      self.isEnable = param.isEnable
    end
  end
end

function VisualCodeCmdBase:Execute()
  self.hasExecute = true
  if self.className == "VisualCodeCmdRemoveBlock" then
  else
  end
end

function VisualCodeCmdBase:Revoke()
end

function VisualCodeCmdBase:Remove()
  self._cmdData = {}
end

function VisualCodeCmdBase:Enable()
  return self.isEnable
end

function VisualCodeCmdBase:NotAdd()
  return self.notAddCmdList
end

function VisualCodeCmdBase:HasExecute()
  return self.hasExecute
end

function VisualCodeCmdBase:Commit(execute)
  if execute then
    GetInst("VisualCodeCmdManager"):AddAndExecuteCmd(self)
  else
    GetInst("VisualCodeCmdManager"):AddCmd(self)
  end
end
