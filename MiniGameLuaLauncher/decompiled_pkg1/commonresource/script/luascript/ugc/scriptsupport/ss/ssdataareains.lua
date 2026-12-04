if not SSDataClassBase then
  assert(false)
  return
end
if not SSDataClassPos then
  assert(false)
  return
end
if not SSDataClassArea then
  assert(false)
  return
end
_G.SSDataClassAreaIns = SSDataClassBase:Class()
SSDataClassAreaIns.__index = SSDataClassAreaIns

function SSDataClassAreaIns:Instance(val)
  local value
  if SSDataClassAreaIns:CheckValAvailable(val) then
    value = val
  elseif SSDataClassArea:CheckValAvailable(val) and SSMgrArea then
    value = SSMgrArea:New(val)
  end
  if not value then
    return nil
  end
  local ins = {}
  setmetatable(ins, self)
  ins.value = value
  return ins
end

function SSDataClassAreaIns:Release()
  if self.value and SSMgrArea then
    SSMgrArea:Del(self.value)
  end
end

function SSDataClassAreaIns:Normalize(val)
  if self:CheckValAvailable(val) then
    return nil
  end
  return val
end

function SSDataClassAreaIns:CheckValAvailable(val)
  if type(val) == "number" and 0 < val then
    return true
  end
  return false
end

function SSDataClassArea:GetValueDesc(val)
  val = val or self.value
  if val then
    local desc = tostring(val)
    local areadata = SSMgrArea and SSMgrArea:GetAreaData(val)
    if areadata then
      desc = desc .. "(" .. SSDataClassArea:GetValueDesc(areadata) .. ")"
    end
    return desc
  end
end

function SSDataClassAreaIns:SyncData(val)
  if SSDataClassArea:CheckValAvailable(val) then
    self:ResizeRange(val)
  end
end

function SSDataClassAreaIns:FillSaveData(val)
  val = val or self.value
  if not val then
    return nil
  end
  if SSMgrArea then
    local areadata = SSMgrArea:GetAreaData(val)
    if not areadata then
      print("SS ERROR! data area can not found! areaid=" .. tostring(val))
      return nil
    end
    return {id = val, data = areadata}
  end
  return nil
end

function SSDataClassAreaIns:FillLoadData(val)
  if not val then
    return
  end
  local areaid = val.id
  local areadata = val.data
  if not areaid or not areadata then
    print("SS ERROR! data area fillLoadData val.? is nil", val)
    return
  end
  if SSMgrArea then
    local ret = SSMgrArea:ReloadAreaRect(areaid, areadata)
    if ret then
      return self:Instance(areaid)
    end
  end
  print("SS ERROR! data area fillLoadData failed")
  return
end

function SSDataClassAreaIns:ResizeRange(areadata)
  if SSMgrArea and self.value then
    return SSMgrArea:SetAreaData(self.value, areadata)
  end
  return false
end

function SSDataClassAreaIns:GetAreaData()
  if SSMgrArea and self.value then
    return SSMgrArea:GetAreaData(self.value)
  end
  return nil
end
