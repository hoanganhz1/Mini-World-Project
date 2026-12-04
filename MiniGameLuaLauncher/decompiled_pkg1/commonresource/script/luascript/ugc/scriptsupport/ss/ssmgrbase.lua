if not SSClassResource then
  assert(false)
  return
end
_G.SSMgrClassBase = SSClassResource:Class()
SSMgrClassBase.__index = SSMgrClassBase

function SSMgrClassBase:Class()
  return SSClassResource.Class(self)
end

function SSMgrClassBase:Instance(savefile)
  return SSClassResource.Instance(self, savefile)
end

function SSMgrClassBase:InitData()
  SSClassResource.InitData(self)
end

function SSMgrClassBase:Clean()
  SSClassResource.Clean(self)
end
