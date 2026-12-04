local UIEditorCmdManager = Class("UIEditorCmdManager")

function UIEditorCmdManager:Init(param)
  self.cmdStack = {}
  self.cmdCancelStack = {}
  self.MAX_REVOKE_SIZE = 20
end

function UIEditorCmdManager:ExecuteCmd(cmd)
  if cmd then
    cmd:InitData()
    cmd:Execute()
    if #self.cmdStack >= self.MAX_REVOKE_SIZE then
      table.remove(self.cmdStack, 1)
    end
    if self:IsCanCancelRevoke() then
      self.cmdCancelStack = {}
    end
    table.insert(self.cmdStack, cmd)
  end
end

function UIEditorCmdManager:Revoke()
  if self.cmdCancelStack == nil then
    self.cmdCancelStack = {}
  end
  if self:IsCanRevoke() then
    local cmd = table.remove(self.cmdStack, #self.cmdStack)
    cmd:Revoke()
    table.insert(self.cmdCancelStack, cmd)
  end
end

function UIEditorCmdManager:CancelRevoke()
  if self:IsCanCancelRevoke() then
    local cmd = table.remove(self.cmdCancelStack, #self.cmdCancelStack)
    cmd:Execute()
    table.insert(self.cmdStack, cmd)
  end
end

function UIEditorCmdManager:IsCanRevoke()
  return #self.cmdStack > 0
end

function UIEditorCmdManager:IsCanCancelRevoke()
  if self.cmdCancelStack then
    return #self.cmdCancelStack > 0
  end
  return false
end
