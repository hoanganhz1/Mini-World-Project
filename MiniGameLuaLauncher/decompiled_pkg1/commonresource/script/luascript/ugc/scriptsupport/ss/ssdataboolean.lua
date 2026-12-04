if not SSDataClassBase then
  assert(false)
  return
end
_G.SSDataClassBoolean = SSDataClassBase:Class()
SSDataClassBoolean.__index = SSDataClassBoolean
