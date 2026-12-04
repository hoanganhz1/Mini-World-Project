if not SSClassVar then
  assert(false)
  return
end
if not SSVarClassPool then
  assert(false)
  return
end
if not SSLibClassObj then
  assert(false)
  return
end
if not SSLibClassVar then
  assert(false)
  return
end
if not SSMgrClassBase then
  assert(false)
  return
end
if not SSLibClassBuffer then
  assert(false)
  return
end
if not SSClassPluginAllocate then
  assert(false)
  return
end
_G.SSMgrClassResource = SSMgrClassBase:Class()
SSMgrClassResource.__index = SSMgrClassResource
SSMgrClassResource.curowid = nil
SSMgrClassResource.resources = nil
SSMgrClassResource.SSVarPool = nil
SSMgrClassResource.SSLibObj = nil
SSMgrClassResource.SSLibVar = nil
SSMgrClassResource.SSLibBufferArea = nil
SSMgrClassResource.SSLibBufferPlayerGroup = nil
SSMgrClassResource.SSLibBufferCreatureGroup = nil
SSMgrClassResource.SSLibVarPackets = nil
SSMgrClassResource.SSPluginAllocate = nil

function SSMgrClassResource:Instance()
  local ins = SSMgrClassBase.Instance(self)
  ins:Init()
  ins.SSLibVarPackets = {}
  ins.SSPluginOriginID = {}
  SSClassVar:Init()
  return ins
end

function SSMgrClassResource:InitData()
  self.curowid = nil
  self.resources = {}
  SSMgrClassBase.InitData(self)
end

function SSMgrClassResource:Init()
  local SSVarPool = SSVarClassPool:Instance()
  SSVarPool:OpenAutoSave()
  self.SSVarPool = SSVarPool
  local SSLibObj = SSLibClassObj:Instance(SSVarPool)
  SSLibObj:OpenAutoSave()
  self.SSLibObj = SSLibObj
  table.insert(self.resources, SSLibObj)
  local SSLibVar = SSLibClassVar:Instance(SSVarPool)
  SSLibVar:OpenAutoSave()
  self.SSLibVar = SSLibVar
  table.insert(self.resources, SSLibVar)
  local SSLibBufferArea = SSLibClassBuffer:Instance(SSClassVar.VARTYPE.AREAINS, SSVarPool)
  self.SSLibBufferArea = SSLibBufferArea
  table.insert(self.resources, SSLibBufferArea)
  local SSLibBufferPlayerGroup = SSLibClassBuffer:Instance(SSClassVar.VARTYPE.PLAYERGROUP, SSVarPool)
  self.SSLibBufferPlayerGroup = SSLibBufferPlayerGroup
  table.insert(self.resources, SSLibBufferPlayerGroup)
  local SSLibBufferCreatureGroup = SSLibClassBuffer:Instance(SSClassVar.VARTYPE.CREATUREGROUP, SSVarPool)
  self.SSLibBufferCreatureGroup = SSLibBufferCreatureGroup
  table.insert(self.resources, SSLibBufferCreatureGroup)
  local SSPluginAllocate = SSClassPluginAllocate:Instance()
  self.SSPluginAllocate = SSPluginAllocate
  table.insert(self.resources, SSPluginAllocate)
end

function SSMgrClassResource:EnterWorld(owid, reset)
  if self.curowid then
    print("SS ERROR! mgr res, enter world, is always in the world!", debug.traceback())
    self:LeaveWorld(owid, reset)
  end
  self.SSVarPool:EnterWorld(owid, reset)
  for _, resource in ipairs(self.resources) do
    resource:EnterWorld(owid, reset)
  end
  self.curowid = owid
end

function SSMgrClassResource:LeaveWorld(owid, reset)
  if not self.curowid then
    return
  end
  owid = owid or self.curowid
  self.curowid = nil
  self:CleanModPacket(owid)
  self.SSPluginOriginID = {}
  for _, libvarpacket in pairs(self.SSLibVarPackets) do
    libvarpacket:LeaveWorld(owid, reset)
  end
  for _, resource in ipairs(self.resources) do
    resource:LeaveWorld(owid, reset)
  end
  self.SSVarPool:LeaveWorld(owid, reset)
end

function SSMgrClassResource:ToRunMode(owid, reset)
  for _, resource in ipairs(self.resources) do
    resource:ToRunMode(owid, reset)
  end
  for _, libvarpacket in pairs(self.SSLibVarPackets) do
    libvarpacket:ToRunMode(owid, reset)
  end
  self.SSVarPool:ToRunMode(owid, reset)
end

function SSMgrClassResource:ToEditMode(owid, reset)
  for _, resource in ipairs(self.resources) do
    resource:ToEditMode(owid, reset)
  end
  for _, libvarpacket in pairs(self.SSLibVarPackets) do
    libvarpacket:ToEditMode(owid, reset)
  end
  self.SSVarPool:ToEditMode(owid, reset)
end

function SSMgrClassResource:Tick()
  for _, resource in ipairs(self.resources) do
    resource:Tick()
  end
  for _, libvarpacket in pairs(self.SSLibVarPackets) do
    libvarpacket:Tick()
  end
  self.SSVarPool:Tick()
end

function SSMgrClassResource:TickRunning()
  for _, resource in ipairs(self.resources) do
    resource:TickRunning()
  end
  for _, libvarpacket in pairs(self.SSLibVarPackets) do
    libvarpacket:TickRunning()
  end
  self.SSVarPool:TickRunning()
end

function SSMgrClassResource:Clean()
  for _, resource in ipairs(self.resources) do
    resource:Clean()
  end
  for _, libvarpacket in pairs(self.SSLibVarPackets) do
    libvarpacket:Clean()
  end
  self.SSVarPool:Clean()
end

function SSMgrClassResource:CreateLibVarModPacket(modpacketid)
  local SSVarPool = self:GetVarPoolIns()
  if not SSVarPool then
    print("SS ERROR! resource not loaded! mopacketid=" .. tostring(modpacketid))
    return
  end
  return SSLibClassVar:Instance(SSVarPool, modpacketid)
end

function SSMgrClassResource:SetPluginAllocated(...)
  self.SSPluginAllocate:SetCurrentPluginAllocate(...)
end

function SSMgrClassResource:LoadModPacket(owid, reset, modpacketid)
  owid = owid or self.curowid
  local SSLibVar = self:CreateLibVarModPacket(modpacketid)
  if SSLibVar then
    SSLibVar:OpenAutoSave()
    self.SSLibVarPackets[modpacketid] = SSLibVar
    SSLibVar:Load(owid, reset)
  end
  self.SSPluginAllocate:LoadOriginPluginAllocateForModPacket(owid, modpacketid)
  return true
end

function SSMgrClassResource:ReleaseModPacket(owid, modpacketid)
  owid = owid or self.curowid
  local SSLibVar = self.SSLibVarPackets[modpacketid]
  if SSLibVar then
    SSLibVar:Save(owid)
    self.SSLibVarPackets[modpacketid] = nil
  end
end

function SSMgrClassResource:CleanModPacket(owid)
  owid = owid or self.curowid
  for modpacketid, SSLibVar in pairs(self.SSLibVarPackets) do
    SSLibVar:Save(owid)
  end
  self.SSLibVarPackets = {}
end

function SSMgrClassResource:DeleteModPacket(modpacketid)
  self.SSLibVarPackets[modpacketid] = nil
end

function SSMgrClassResource:ClearVarlibRunData()
  for _, libvarpacket in pairs(self.SSLibVarPackets) do
    for _, v in pairs(libvarpacket.datas) do
      libvarpacket:CleanVarRunData(v)
    end
  end
end

function SSMgrClassResource:GetVarPoolIns()
  return self.SSVarPool
end

function SSMgrClassResource:GetObjLibIns(modpacketid)
  if modpacketid and modpacketid ~= "" then
    return nil
  end
  return self.SSLibObj
end

function SSMgrClassResource:GetVarLibIns(modpacketid)
  if modpacketid and modpacketid ~= "" then
    return self.SSLibVarPackets[modpacketid]
  end
  return self.SSLibVar
end

function SSMgrClassResource:GetBufferAreaIns()
  return self.SSLibBufferArea
end

function SSMgrClassResource:GetBufferPlayerGroupIns()
  return self.SSLibBufferPlayerGroup
end

function SSMgrClassResource:GetBufferCreatureGroupIns()
  return self.SSLibBufferCreatureGroup
end

function SSMgrClassResource:GetPluginAllocate()
  return self.SSPluginAllocate
end
