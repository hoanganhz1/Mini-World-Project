if not SSDataClassBase then
  assert(false)
  return
end
_G.SSDataClassString = SSDataClassBase:Class()
SSDataClassString.__index = SSDataClassString
