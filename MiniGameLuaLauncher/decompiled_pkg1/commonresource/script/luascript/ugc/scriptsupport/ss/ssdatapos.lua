if not SSDataClassBase then
  assert(false)
  return
end
_G.SSDataClassPos = SSDataClassBase:Class()
SSDataClassPos.__index = SSDataClassPos

function SSDataClassPos:Normalize(val)
  if not self:CheckValAvailable(val) then
    return nil
  end
  return {
    x = math.floor(val.x),
    y = math.floor(val.y),
    z = math.floor(val.z)
  }
end

function SSDataClassPos:CheckValAvailable(val)
  if type(val) ~= "table" then
    return false
  end
  if not (val.x and val.y) or not val.z then
    return false
  end
  return true
end

function SSDataClassPos:CheckSame(val1, val2)
  val1 = self:Normalize(val1)
  val2 = self:Normalize(val2)
  if not val1 or not val2 then
    return false
  end
  return self:CheckPosSame(val1, val2)
end

function SSDataClassPos:GetValueDesc(val)
  val = val or self.value
  if type(val) == "table" then
    return "{x=" .. tostring(val.x) .. ", y=" .. tostring(val.y) .. ", z=" .. tostring(val.z) .. "}"
  end
end

function SSDataClassPos:CheckPosSame(val1, val2)
  return val1.x == val2.x and val1.y == val2.y and val1.z == val2.z
end
