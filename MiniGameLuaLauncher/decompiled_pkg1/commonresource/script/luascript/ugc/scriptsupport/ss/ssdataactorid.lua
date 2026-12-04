if not SSDataClassBase then
  assert(false)
  return
end
_G.SSDataClassActorid = SSDataClassBase:Class()
SSDataClassActorid.__index = SSDataClassActorid

function SSDataClassActorid:GetValueDesc(val)
  val = val or self.value
  val = tonumber(val)
  if val then
    local desc = tostring(val)
    local definfo = DefMgr:getMonsterDef(val)
    if definfo then
      desc = desc .. "(" .. definfo.Name .. ")"
    end
    return desc
  end
end
