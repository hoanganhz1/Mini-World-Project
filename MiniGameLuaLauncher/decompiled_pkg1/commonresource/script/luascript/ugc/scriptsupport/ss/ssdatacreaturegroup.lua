if not SSDataClassBase then
  assert(false)
  return
end
if not SSDataClassObjGroup then
  assert(false)
  return
end
_G.SSDataClassCreatureGroup = SSDataClassObjGroup:Class()
SSDataClassCreatureGroup.__index = SSDataClassCreatureGroup

function SSDataClassCreatureGroup:GetMgrObjGroup()
  return SSMgrCreatureGroup
end
