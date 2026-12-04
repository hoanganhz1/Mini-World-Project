if not SSDataClassBase then
  assert(false)
  return
end
if not SSDataClassObjGroup then
  assert(false)
  return
end
_G.SSDataClassPlayerGroup = SSDataClassObjGroup:Class()
SSDataClassPlayerGroup.__index = SSDataClassPlayerGroup

function SSDataClassPlayerGroup:GetMgrObjGroup()
  return SSMgrPlayerGroup
end

function SSDataClassPlayerGroup:GetObjDesc(objid)
  if objid then
    local desc = tostring(objid)
    local playername = SSMgrPlayer and SSMgrPlayer:GetPlayerName(objid)
    if playername then
      desc = desc .. "[" .. playername .. "]"
    end
    return desc
  end
  return "nil"
end
