if not SSDataClassBase then
  assert(false)
  return
end
_G.SSDataClassNumber = SSDataClassBase:Class()
SSDataClassNumber.__index = SSDataClassNumber

function SSDataClassNumber:Normalize(val)
  return tonumber(val)
end

function SSDataClassNumber:CheckValAvailable(val)
  return tonumber(val) and true or false
end
