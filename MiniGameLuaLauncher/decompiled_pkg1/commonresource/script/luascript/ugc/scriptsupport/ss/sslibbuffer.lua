if not SSClassVar then
  assert(false)
  return
end
if not SSClassIO then
  assert(false)
  return
end
if not SSClassResource then
  assert(false)
  return
end
if not ScriptSupportCtrl then
  assert(false)
  return
end
if not ScriptSupportVariable then
  assert(false)
  return
end
_G.SSLibClassBuffer = SSClassResource:Class()
SSLibClassBuffer.__index = SSLibClassBuffer
SSLibClassBuffer.vartype = nil
SSLibClassBuffer.datapool = nil

function SSLibClassBuffer:Instance(vartype, ssvarPool)
  if not ssvarPool then
    return nil
  end
  local ins = SSClassResource.Instance(self)
  ins.ssvarPool = ssvarPool
  ins.vartype = vartype
  return ins
end

function SSLibClassBuffer:InitData()
  self.datapool = {}
end

function SSLibClassBuffer:Clean()
  for _, ssvar in pairs(self.datapool) do
    ssvar:Decrement()
  end
  SSClassResource.Clean(self)
end

function SSLibClassBuffer:NewVar(val)
  local ssvar = self.ssvarPool:NewVar(self.vartype, val)
  if not ssvar then
    return nil
  end
  local keyid = ssvar:GetValue()
  if type(keyid) ~= "number" then
    return nil
  end
  ssvar:Increment()
  self.datapool[keyid] = ssvar
  return keyid
end

function SSLibClassBuffer:DelVar(keyid)
  local ssvar = self.datapool[keyid]
  if not ssvar then
    return false
  end
  ssvar:Decrement()
  self.datapool[keyid] = nil
  return true
end

function SSLibClassBuffer:LeaveWorld(owid, reset)
  self:Clean()
  SSClassResource.LeaveWorld(self, owid, reset)
end
