if not SSDataClassBase then
  assert(false)
  return
end
_G.SSDataClassCreature = SSDataClassBase:Class()
SSDataClassCreature.__index = SSDataClassCreature

function SSDataClassCreature:SyncData(val)
  self.value = val
end
