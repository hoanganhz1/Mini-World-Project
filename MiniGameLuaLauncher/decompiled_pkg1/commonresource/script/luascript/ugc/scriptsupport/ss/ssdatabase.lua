_G.SSDataClassBase = {}
SSDataClassBase.__index = SSDataClassBase

function SSDataClassBase:Class()
  local class = {}
  class.__index = class
  setmetatable(class, self)
  return class
end

function SSDataClassBase:Instance(val)
  local value = val and self:Normalize(val)
  if not value then
    return nil
  end
  local ins = {}
  setmetatable(ins, self)
  ins.value = value
  return ins
end

function SSDataClassBase:Release()
end

function SSDataClassBase:Normalize(val)
  if not self:CheckValAvailable(val) then
    return nil
  end
  return val
end

function SSDataClassBase:CheckValAvailable(val)
  return true
end

function SSDataClassBase:GetValue()
  return self.value
end

function SSDataClassBase:GetValueDesc(val)
  if val == nil then
    val = self.value
  end
  if val or val == false then
    return tostring(val)
  end
end

function SSDataClassBase:SyncData(val)
  print("SS ERROR! data base, syncData be triggered")
end

function SSDataClassBase:FillSaveData(val)
  val = val or self.value
  return val
end

function SSDataClassBase:FillLoadData(val)
  return self:Instance(val)
end
