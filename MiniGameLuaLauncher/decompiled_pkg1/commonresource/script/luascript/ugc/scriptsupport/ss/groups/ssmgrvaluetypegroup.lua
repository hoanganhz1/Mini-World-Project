if not SSDataClassBase then
  assert(false)
  return
end
if not SSMgrClassBase then
  assert(false)
  return
end
_G.SSMgrValueTypeGroup = SSMgrClassBase:Class()
SSMgrValueTypeGroup.__index = SSMgrValueTypeGroup
SSMgrValueTypeGroup.MaxGroupPos = 100000
SSMgrValueTypeGroup.GroupidBeg = 0
SSMgrValueTypeGroup.CurGroupid = nil
SSMgrValueTypeGroup.datapool = nil

function SSMgrValueTypeGroup:Instance(groupidBeg)
  local ins = SSMgrClassBase.Instance(self)
  ins.GroupidBeg = groupidBeg or SSMgrValueTypeGroup.GroupidBeg
  return ins
end

function SSMgrValueTypeGroup:InitData()
  self.CurGroupid = self.GroupidBeg or 0
  self.datapool = {}
  SSMgrClassBase.InitData(self)
end

function SSMgrValueTypeGroup:Clean()
  self.CurGroupid = self.GroupidBeg or 0
  self.datapool = {}
  SSMgrClassBase.Clean(self)
end

function SSMgrValueTypeGroup:CalcNewGroupid()
  local newgroupid = self.CurGroupid
  repeat
    newgroupid = newgroupid + 1
  until not self.datapool[newgroupid]
  return newgroupid
end

function SSMgrValueTypeGroup:NewGroup(data, vartype)
  local newgroupid = self:CalcNewGroupid()
  if self:NewGroupByGroupid(newgroupid, data, vartype) then
    return newgroupid
  end
end

function SSMgrValueTypeGroup:DataNormalize(data)
  local groupdata = {}
  if type(data) == "table" then
    for k, objid in pairs(data) do
      k = tonumber(k)
      if k and objid ~= nil and 0 < k and k <= self.MaxGroupPos then
        if type(objid) == "table" and objid.ix then
          groupdata[objid.ix] = {
            val = objid.val
          }
        elseif type(objid) == "table" then
          groupdata[k] = {
            val = objid.val
          }
        else
          groupdata[k] = {val = objid}
        end
      end
    end
  end
  return groupdata
end

function SSMgrValueTypeGroup:NewGroupByGroupid(groupid, data, vartype)
  groupid = tonumber(groupid)
  if not groupid then
    return false
  end
  if self.datapool[groupid] then
    if self.datapool[groupid].vartype == vartype then
      local groupdata = self:DataNormalize(data)
      self.datapool[groupid].data = groupdata
    else
      print("error oldtype != newtype")
    end
    return false
  end
  local groupdata = self:DataNormalize(data)
  local groupinfo = {
    id = groupid,
    data = groupdata,
    vartype = vartype
  }
  self.datapool[groupid] = groupinfo
  self.CurGroupid = groupid
  if vartype == SSClassVar.VARTYPE.AREAGROUP then
    self:CreateSaveArea(groupinfo.data)
  end
  return true
end

function SSMgrValueTypeGroup:DelGroup(groupid)
  if not self.datapool[groupid] then
    return false
  end
  self.datapool[groupid] = nil
  return true
end

function SSMgrValueTypeGroup:GetData(groupid)
  local groupinfo = self.datapool[groupid]
  if groupinfo then
    return groupinfo.data
  end
  return nil
end

function SSMgrValueTypeGroup:GetDataInfo(groupid)
  local groupinfo = self.datapool[groupid]
  if groupinfo then
    return groupinfo
  end
  return nil
end

function SSMgrValueTypeGroup:SetData(groupid, groupdata)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return false
  end
  local groupdata = self:DataNormalize(groupdata)
  groupinfo.data = groupdata
  return true
end

function SSMgrValueTypeGroup:AddObjid(groupid, objid)
  if objid == nil then
    return false
  end
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return false
  end
  if groupinfo.vartype == SSClassVar.VARTYPE.SITEGROUP or groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP or groupinfo.vartype == SSClassVar.VARTYPE.TIMERGROUP then
    if groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP then
      local areadata = SSMgrArea and SSMgrArea:GetAreaData(objid)
      if areadata then
        local obj = {id = objid, data = areadata}
        objid = obj
      else
        return false
      end
    end
    for i = 1, #groupinfo.data do
      if table.equal(groupinfo.data[i].val, objid) then
        return true
      end
    end
  end
  local nextgroupno = #groupinfo.data + 1
  if nextgroupno > self.MaxGroupPos then
    return false
  end
  table.insert(groupinfo.data, {val = objid})
  return true
end

function SSMgrValueTypeGroup:RemoveObjid(groupid, objid)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return false
  end
  for i, groupno in pairs(groupinfo.data) do
    if groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP then
      if groupno.id == objid then
        groupinfo.data[i].val = nil
      end
    elseif table.equal(groupno.val, objid) then
      groupinfo.data[i].val = nil
    end
  end
  return true
end

function SSMgrValueTypeGroup:RemoveIndex(groupid, index)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return false
  end
  index = (index == nil or index <= 0) and 1 or index
  index = math.floor(index)
  groupinfo.data[index] = {}
  return true
end

function SSMgrValueTypeGroup:Clear(groupid)
  local groupinfo = self.datapool[groupid]
  if groupinfo then
    groupinfo.data = {}
    return true
  end
  return false
end

function SSMgrValueTypeGroup:GetCount(groupid)
  local groupdata = self:GetData(groupid)
  if not groupdata then
    return nil
  end
  local count = 0
  for k, v in pairs(groupdata) do
    if v.val ~= nil then
      count = count + 1
    end
  end
  return count
end

function SSMgrValueTypeGroup:GetAllObjs(groupid)
  local groupdata = self:GetData(groupid)
  if not groupdata then
    return nil
  end
  local objs = {}
  for _, objid in pairs(groupdata) do
    if objid.val ~= nil then
      table.insert(objs, objid.val)
    end
  end
  return objs
end

function SSMgrValueTypeGroup:GetCountUniqueness(groupid)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  local count = 0
  local vartype = groupinfo.vartype
  local objididxs = groupinfo.data
  local arr = {}
  if objididxs then
    for ix, obj in pairs(objididxs) do
      if obj.val then
        if vartype == SSClassVar.VARTYPE.SITEGROUP or vartype == SSClassVar.VARTYPE.AREAGROUP or vartype == SSClassVar.VARTYPE.TIMERGROUP then
          arr[obj.val] = ix
        else
          count = count + 1
        end
      end
    end
  end
  if vartype == SSClassVar.VARTYPE.SITEGROUP or vartype == SSClassVar.VARTYPE.AREAGROUP or vartype == SSClassVar.VARTYPE.TIMERGROUP then
    count = 0
    for k, v in pairs(arr) do
      count = count + 1
    end
  end
  return count
end

function SSMgrValueTypeGroup:GetAllObjsUniqueness(groupid)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  if groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP then
    local obj = {}
    for _, value in ipairs(groupinfo.data) do
      if value and value.id then
        table.insert(obj, value.id)
      elseif value and value.val and value.val.id then
        table.insert(obj, value.val.id)
      end
    end
    return obj
  else
    local objs = {}
    local objididxs = groupinfo.data
    if objididxs then
      for k, v in pairs(objididxs) do
        if v.val ~= nil then
          table.insert(objs, v.val)
        end
      end
      return objs
    else
      print("SS ERROR! mgr objgroup, get all uniqueness failed!", groupid)
    end
  end
  return nil
end

function SSMgrValueTypeGroup:GetObjidByNo(groupid, groupno)
  groupno = tonumber(groupno)
  groupid = tonumber(groupid)
  if not groupno or not groupid then
    return false
  end
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  for k, v in pairs(groupinfo.data) do
    if k == groupno then
      if groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP and v.val and v.val.id then
        return v.val.id
      else
        return v.val
      end
    end
  end
  return nil
end

function SSMgrValueTypeGroup:SetObjidByNo(groupid, groupno, objid)
  groupno = tonumber(groupno)
  groupid = tonumber(groupid)
  if not groupno or not groupid then
    return false
  end
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return false
  end
  if groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP then
    local areadata = SSMgrArea and SSMgrArea:GetAreaData(objid)
    if areadata then
      if areadata then
        local obj = {id = objid, data = areadata}
        objid = obj
      end
    else
      objid = nil
    end
  end
  for k, v in pairs(groupinfo.data) do
    if k == groupno then
      groupinfo.data[k].val = objid
      return true
    end
  end
  table.insert(groupinfo.data, groupno, {val = objid})
  return true
end

function SSMgrValueTypeGroup:CheckObjIn(groupid, objid)
  if objid == nil then
    return false
  end
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return false
  end
  for k, v in pairs(groupinfo.data) do
    if groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP and v.val and v.val.id == objid then
      return true
    elseif table.equal(v.val, objid) then
      return true
    end
  end
  return false
end

function SSMgrValueTypeGroup:GetObjNos(groupid, objid)
  objid = tonumber(objid)
  if not objid then
    return false
  end
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  local arr = {}
  for k, v in pairs(groupinfo.data) do
    if groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP then
      if v.val.id == objid then
        table.insert(arr, k)
      end
    elseif v.val == objid then
      table.insert(arr, k)
    end
  end
  return arr
end

function SSMgrValueTypeGroup:GetAllActiveNos(groupid)
  local arr = {}
  local groupdata = self:GetData(groupid)
  if groupdata then
    for k, v in pairs(groupdata) do
      if v.val ~= nil then
        table.insert(arr, k)
      end
    end
  end
  return arr
end

function SSMgrValueTypeGroup:RandomObj(groupid)
  local arr = self:GetAllActiveNos(groupid)
  local size = #arr
  if size == 0 then
    return nil
  end
  local randi = math.random(1, size)
  local groupno = arr[randi]
  return self:GetObjidByNo(groupid, groupno)
end

function SSMgrValueTypeGroup:ReloadGroup(groupid, groupdata, vartype)
  if not groupid then
    print("SS ERROR! mgr objgroup, reload group, params is failed!", groupid, groupdata)
    return false
  end
  if self.datapool[groupid] then
    return self:SetData(groupid, groupdata)
  end
  return self:NewGroupByGroupid(groupid, groupdata, vartype)
end

function SSMgrValueTypeGroup:CreateSaveArea(data)
  for k, v in pairs(data) do
    local val = v.val
    local areadata = val and SSMgrArea and SSMgrArea:NewByAreaid(val.id, val.data)
  end
end

function SSMgrValueTypeGroup:insertValue(groupid, no, val)
  if no then
    no = math.floor(no)
    if no <= 0 then
      no = 1
    end
  end
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  if groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP then
    local areadata = SSMgrArea and SSMgrArea:GetAreaData(val)
    if areadata then
      local obj = {id = val, data = areadata}
      val = obj
    else
      return nil
    end
  end
  if groupinfo.data[no] == nil then
    self:SetObjidByNo(groupid, no, val)
  else
    table.insert(groupinfo.data, no, {val = val})
  end
  return ErrorCode.OK
end

function SSMgrValueTypeGroup:deleteValByNo(groupid, no)
  if not no then
    return nil
  end
  no = math.floor(no)
  if no <= 0 then
    no = 1
  end
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  if groupinfo.data[no] then
    table.remove(groupinfo.data, no)
    return ErrorCode.OK
  end
  return ErrorCode.FAILED
end

function SSMgrValueTypeGroup:deleteAllValue(groupid, val)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  local succ = false
  for i = #groupinfo.data, 1, -1 do
    if groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP then
      if groupinfo.data[i].id == val then
        table.remove(groupinfo.data, i)
        succ = true
      end
    elseif table.equal(groupinfo.data[i].val, val) then
      table.remove(groupinfo.data, i)
      succ = true
    end
  end
  return succ == true and ErrorCode.OK, ErrorCode.FAILED
end

function SSMgrValueTypeGroup:clearNilValue(groupid)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  local values = {}
  for i = #groupinfo.data, 1, -1 do
    if groupinfo.data[i].val ~= nil then
      table.insert(values, groupinfo.data[i])
    end
  end
  groupinfo.data = copy_table(values)
  return ErrorCode.OK
end

function SSMgrValueTypeGroup:mergeGroup(groupid1, groupid2)
  local groupinfo = self.datapool[groupid1]
  local groupinfo2 = self.datapool[groupid2]
  if not (groupinfo and groupinfo2) or groupinfo.vartype ~= groupinfo2.vartype then
    return ErrorCode.FAILED
  end
  local tabs = copy_table(groupinfo2.data)
  for k, v in pairs(tabs) do
    if v.val ~= nil then
      local isexit = false
      if groupinfo.vartype == SSClassVar.VARTYPE.SITEGROUP or groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP or groupinfo.vartype == SSClassVar.VARTYPE.TIMERGROUP then
        for i, j in pairs(groupinfo.data) do
          if table.equal(j.val, v.val) then
            isexit = true
          end
        end
      end
      if not isexit then
        if type(v.val) == "table" then
          table.insert(groupinfo.data, {
            val = copy_table(v.val)
          })
        else
          table.insert(groupinfo.data, {
            val = v.val
          })
        end
      end
    end
  end
  return ErrorCode.OK
end

function SSMgrValueTypeGroup:removeValues(groupid1, groupid2)
  local groupinfo = self.datapool[groupid1]
  local groupinfo2 = self.datapool[groupid2]
  if not (groupinfo and groupinfo2) or groupinfo.vartype ~= groupinfo2.vartype then
    return ErrorCode.FAILED
  end
  local tabs = copy_table(groupinfo2.data)
  for k, v in pairs(tabs) do
    if v.val ~= nil then
      for i, j in pairs(groupinfo.data) do
        if table.equal(j.val, v.val) then
          j.val = nil
          break
        end
      end
    end
  end
  return ErrorCode.OK
end

function SSMgrValueTypeGroup:deleteValues(groupid1, groupid2)
  local groupinfo = self.datapool[groupid1]
  local groupinfo2 = self.datapool[groupid2]
  if not (groupinfo and groupinfo2) or groupinfo.vartype ~= groupinfo2.vartype then
    return ErrorCode.FAILED
  end
  local tabs = copy_table(groupinfo2.data)
  for k, v in pairs(tabs) do
    for i, j in pairs(groupinfo.data) do
      if table.equal(j.val, v.val) or j.val == nil and v.val == nil then
        table.remove(groupinfo.data, i)
        break
      end
    end
  end
  return ErrorCode.OK
end

function SSMgrValueTypeGroup:insertValues(groupid1, no, groupid2)
  if no then
    no = math.floor(no)
    if no <= 0 then
      no = 1
    end
  end
  local groupinfo = self.datapool[groupid1]
  local groupinfo2 = self.datapool[groupid2]
  if not (groupinfo and groupinfo2) or groupinfo.vartype ~= groupinfo2.vartype then
    return ErrorCode.FAILED
  end
  local tabs = copy_table(groupinfo2.data)
  for k, v in pairs(tabs) do
    if v.val ~= nil then
      if groupinfo.data[no] == nil then
        groupinfo.data[no] = {
          val = v.val
        }
      else
        table.insert(groupinfo.data, no, {
          val = v.val
        })
      end
      no = no + 1
    end
  end
  return ErrorCode.OK
end

function SSMgrValueTypeGroup:replaceValue(groupid1, oldval, newval)
  local groupinfo = self.datapool[groupid1]
  if not groupinfo then
    return nil
  end
  local succ = false
  for k, v in pairs(groupinfo.data) do
    if groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP and v.id == oldval then
      local areadata = SSMgrArea and SSMgrArea:GetAreaData(newval)
      if areadata then
        local obj = {id = newval, data = areadata}
        groupinfo.data[k] = obj
        succ = true
      end
    elseif v.val == oldval then
      v.val = newval
      succ = true
    end
  end
  return succ == true and ErrorCode.OK or ErrorCode.FAILED
end

function SSMgrValueTypeGroup:sortGroupValue(groupid, sortType)
  self:clearNilValue(groupid)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  if groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP or groupinfo.vartype == SSClassVar.VARTYPE.SITEGROUP or groupinfo.vartype == SSClassVar.VARTYPE.BOOLEANGROUP then
    return ErrorCode.OK
  end
  table.sort(groupinfo.data, function(a, b)
    if sortType == true then
      if type(a.val) == "string" and type(b.val) == "string" and #a.val ~= #b.val then
        return #a.val < #b.val
      end
      return a.val < b.val
    end
    if type(a.val) == "string" and type(b.val) == "string" and #a.val ~= #b.val then
      return #a.val > #b.val
    end
    return a.val > b.val
  end)
  return ErrorCode.OK
end

function SSMgrValueTypeGroup:getValueCount(groupid, val)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  local icount = 0
  for k, v in pairs(groupinfo.data) do
    if groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP and v.val.id == val then
      icount = icount + 1
    elseif table.equal(v.val, val) then
      icount = icount + 1
    end
  end
  return ErrorCode.OK, icount
end

function SSMgrValueTypeGroup:getValueNo(groupid, val)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  for k, v in pairs(groupinfo.data) do
    if groupinfo.vartype == SSClassVar.VARTYPE.AREAGROUP and v.val.id == val then
      return true, k
    elseif table.equal(v.val, val) then
      return true, k
    end
  end
  return nil
end

function SSMgrValueTypeGroup:getSpcValue(groupid, type)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  if groupinfo.vartype ~= SSClassVar.VARTYPE.NUMBERGROUP then
    return ErrorCode.FAILED
  end
  local val
  for k, v in pairs(groupinfo.data) do
    if val == nil then
      val = v.val
    end
    if type == 1 and val < v.val then
      val = v.val
    elseif type ~= 1 and val > v.val then
      val = v.val
    end
  end
  return ErrorCode.OK, val
end

function SSMgrValueTypeGroup:hasValueNo(groupid, no)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  local obj = groupinfo.data[no]
  return obj and obj.val and ErrorCode.OK or ErrorCode.FAILED
end
