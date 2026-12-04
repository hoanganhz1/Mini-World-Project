if not SSDataClassBase then
  assert(false)
  return
end
if not SSDataClassObjGroup then
  assert(false)
  return
end
_G.SSDataList = SSDataClassObjGroup:Class()
SSDataList.__index = SSDataList

function SSDataList:GetMgrObjGroup()
  return SSMgrValueList
end

function SSDataList:GetObjDesc(objid)
  return nil
end

function SSDataList:GetValueDesc(val, vartype)
  val = val or self.value
  vartype = vartype or self.vartype
  if val then
    local desc = ""
    local maxshowcount = 5
    local content = ""
    local Value = {}
    if type(val) == "table" then
      val = val[1]
    end
    local ret, groupdata = self:GetMgrObjGroup():getlistCache(val)
    if groupdata then
      Value = groupdata
    else
      Value = {}
    end
    local icount = 0
    for ix, v in pairs(Value) do
      icount = icount + 1
      if icount <= 5 then
        content = content and content .. "[" .. v.k .. "]" or ""
        if type(v.v) == "table" then
          content = content .. table2json(v.v)
        else
          content = content .. v.v
        end
        content = content and content .. "," or ""
      else
        content = content .. "..."
        break
      end
    end
    if content then
      desc = desc .. "#ce96415{" .. content .. "}#n"
    else
      desc = nil
    end
    return desc
  end
end

function SSDataList:GetItemName(value, itemtype)
  return "nil"
end

function SSDataList:Instance(val, vartype)
  local value = self:GetMgrObjGroup():NewGroup(val, vartype)
  if not value then
    if type(val) == "table" then
      value = val.ogrinid
    else
      value = val
    end
  end
  local ins = {}
  setmetatable(ins, self)
  ins.value = value
  ins.vartype = vartype
  return ins
end

function SSDataList:FillLoadData(val, vartype)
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
      return self:Instance(groupid)
    end
  end
  print("SS ERROR! data objgroup, fillLoadData failed!")
  return
end
