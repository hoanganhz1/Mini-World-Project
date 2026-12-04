if not SSDataClassBase then
  assert(false)
  return
end
_G.SSDataClassObjGroup = SSDataClassBase:Class()
SSDataClassObjGroup.__index = SSDataClassObjGroup

function SSDataClassObjGroup:GetMgrObjGroup()
  return nil
end

function SSDataClassObjGroup:Instance(val, vartype)
  local value
  if SSDataClassObjGroup:CheckValAvailable(val) then
    value = self:Normalize(val)
  elseif type(val) == "table" and self:GetMgrObjGroup() then
    value = self:GetMgrObjGroup():NewGroup(val, vartype)
  end
  if not value then
    if val then
      print("SS ERROR! data objgroup, val -> value failed!", val)
    end
    return nil
  end
  local ins = {}
  setmetatable(ins, self)
  ins.value = value
  ins.vartype = vartype
  return ins
end

function SSDataClassObjGroup:Release()
  if self.value and self:GetMgrObjGroup() then
    self:GetMgrObjGroup():DelGroup(self.value)
  end
end

function SSDataClassObjGroup:Normalize(val)
  if not self:CheckValAvailable(val) then
    return nil
  end
  return tonumber(val)
end

function SSDataClassObjGroup:CheckValAvailable(val)
  val = tonumber(val)
  return val and 0 < val or false
end

function SSDataClassObjGroup:GetObjDesc(objid)
  if objid then
    return tostring(objid)
  end
  return "nil"
end

function SSDataClassObjGroup:GetValueDesc(val, vartype)
  val = val or self.value
  if val then
    local desc = tostring(val)
    local groupdata = self:GetMgrObjGroup() and self:GetMgrObjGroup():GetData(val)
    if groupdata then
      local maxshowcount = 5
      local icount = 0
      local content = ""
      for k, v in pairs(groupdata) do
        icount = icount + 1
        if maxshowcount <= icount then
          content = content .. "..."
          break
        else
          if type(v) == "table" then
            content = content and content .. "[" .. k .. "]" or ""
            content = content .. (tostring(v.val) or "nil")
          else
            content = content .. (self:GetObjDesc(v) or "nil")
          end
          content = content and content .. "," or ""
        end
      end
      if content then
        desc = desc .. "#ce96415{" .. content .. "}#n"
      end
    end
    return desc
  end
end

function SSDataClassObjGroup:SyncData(val)
  print("SS ERROR! data objgroup, syncData be triggered!", val)
end

function SSDataClassObjGroup:FillSaveData(val)
  val = val or self.value
  if not val then
    return nil
  end
  if self:GetMgrObjGroup() then
    local groupdata = self:GetMgrObjGroup():GetData(val)
    if not groupdata then
      print("SS ERROR! objgroup can not found! val=" .. tostring(val))
      return nil
    end
    return {id = val, data = groupdata}
  end
  return nil
end

function SSDataClassObjGroup:FillLoadData(val, vartype)
  if not val then
    return
  end
  local groupid = val.id
  local groupdata = val.data
  if not groupid or not groupdata then
    print("SS ERROR! data objgroup, val.? is nil!", val)
    return
  end
  if self:GetMgrObjGroup() then
    local ret = self:GetMgrObjGroup():ReloadGroup(groupid, groupdata, vartype)
    if ret then
      return self:Instance(groupid, vartype)
    end
  end
  print("SS ERROR! data objgroup, fillLoadData failed!")
  return
end
