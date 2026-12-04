if not SSDataClassBase then
  assert(false)
  return
end
_G.SSDataClassItemType = SSDataClassBase:Class()
SSDataClassItemType.__index = SSDataClassItemType

function SSDataClassItemType:GetValueDesc(val)
  val = val or self.value
  val = tonumber(val)
  if val then
    local desc = tostring(val)
    local definfo = DefMgr:getItemDef(val)
    if definfo then
      desc = desc .. "(" .. definfo.Name .. ")"
    end
    return desc
  end
end
