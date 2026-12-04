if not SSDataClassBase then
  assert(false)
  return
end
_G.SSDataClassBlockType = SSDataClassBase:Class()
SSDataClassBlockType.__index = SSDataClassBlockType

function SSDataClassBlockType:GetValueDesc(val)
  val = val or self.value
  val = tonumber(val)
  if val then
    local desc = tostring(val)
    local definfo = DefMgr:getBlockDef(val)
    if definfo then
      desc = desc .. "(" .. definfo.Name .. ")"
    end
    return desc
  end
end
