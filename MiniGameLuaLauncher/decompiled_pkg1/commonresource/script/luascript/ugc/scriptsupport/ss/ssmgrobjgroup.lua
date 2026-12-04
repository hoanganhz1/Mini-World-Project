if not SSDataClassBase then
  assert(false)
  return
end
if not SSMgrClassBase then
  assert(false)
  return
end
_G.SSMgrClassObjGroup = SSMgrClassBase:Class()
SSMgrClassObjGroup.__index = SSMgrClassObjGroup
SSMgrClassObjGroup.MaxGroupPos = 100000
SSMgrClassObjGroup.GroupidBeg = 0
SSMgrClassObjGroup.CurGroupid = nil
SSMgrClassObjGroup.datapool = nil

function SSMgrClassObjGroup:Instance(groupidBeg)
  local ins = SSMgrClassBase.Instance(self)
  ins.GroupidBeg = groupidBeg or SSMgrClassObjGroup.GroupidBeg
  return ins
end

function SSMgrClassObjGroup:InitData()
  self.CurGroupid = self.GroupidBeg or 0
  self.datapool = {}
  SSMgrClassBase.InitData(self)
end

function SSMgrClassObjGroup:CalcNewGroupid()
  local newgroupid = self.CurGroupid
  repeat
    newgroupid = newgroupid + 1
  until not self.datapool[newgroupid]
  return newgroupid
end

function SSMgrClassObjGroup:NewGroup(data)
  local newgroupid = self:CalcNewGroupid()
  if self:NewGroupByGroupid(newgroupid, data) then
    return newgroupid
  end
end

function SSMgrClassObjGroup:DataNormalize(data)
  local groupdata = {}
  if type(data) == "table" then
    for k, objid in pairs(data) do
      k = tonumber(k)
      if k and objid and 0 < k and k <= self.MaxGroupPos then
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

function SSMgrClassObjGroup:NewGroupByGroupid(groupid, data)
  groupid = tonumber(groupid)
  if not groupid then
    return false
  end
  if self.datapool[groupid] then
    local groupdata = self:DataNormalize(data)
    self.datapool[groupid].data = groupdata
    return false
  end
  local groupdata = self:DataNormalize(data)
  local groupinfo = {id = groupid, data = groupdata}
  self.datapool[groupid] = groupinfo
  self.CurGroupid = groupid
  return true
end

function SSMgrClassObjGroup:DelGroup(groupid)
  if not self.datapool[groupid] then
    return false
  end
  self.datapool[groupid] = nil
  return true
end

function SSMgrClassObjGroup:GetData(groupid)
  local groupinfo = self.datapool[groupid]
  if groupinfo then
    return groupinfo.data
  end
  return nil
end

function SSMgrClassObjGroup:GetDataInfo(groupid)
  local groupinfo = self.datapool[groupid]
  if groupinfo then
    return groupinfo
  end
  return nil
end

function SSMgrClassObjGroup:SetData(groupid, groupdata)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return false
  end
  local groupdata = self:DataNormalize(groupdata)
  groupinfo.data = groupdata
  return true
end

function SSMgrClassObjGroup:AddObjid(groupid, objid)
  objid = tonumber(objid)
  if not objid then
    return false
  end
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return false
  end
  for i = 1, #groupinfo.data do
    if groupinfo.data[i].val == objid then
      return true
    end
  end
  local nextgroupno = #groupinfo.data + 1
  if nextgroupno > self.MaxGroupPos then
    return false
  end
  table.insert(groupinfo.data, {val = objid})
  return true
end

function SSMgrClassObjGroup:RemoveObjid(groupid, objid)
  objid = tonumber(objid)
  if not objid then
    return false
  end
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return false
  end
  for i, groupno in pairs(groupinfo.data) do
    if groupno.val == objid then
      groupinfo.data[i].val = nil
    end
  end
  return true
end

function SSMgrClassObjGroup:Clean()
  self.CurGroupid = self.GroupidBeg or 0
  self.datapool = {}
  SSMgrClassBase.Clean(self)
end

function SSMgrClassObjGroup:Clear(groupid)
  local groupinfo = self.datapool[groupid]
  if groupinfo then
    groupinfo.data = {}
    return true
  end
  return false
end

function SSMgrClassObjGroup:GetCount(groupid)
  local groupdata = self:GetData(groupid)
  if not groupdata then
    return nil
  end
  local count = 0
  for k, v in pairs(groupdata.data) do
    if v.val ~= nil then
      count = count + 1
    end
  end
  return count
end

function SSMgrClassObjGroup:GetAllObjs(groupid)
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

function SSMgrClassObjGroup:GetCountUniqueness(groupid)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  local count = 0
  local objididxs = groupinfo.data
  if objididxs then
    for _, obj in pairs(objididxs) do
      if obj.val then
        count = count + 1
      end
    end
  else
    print("SS ERROR! mgr objgroup, get uniqueness failed!", groupid)
  end
  return count
end

function SSMgrClassObjGroup:GetAllObjsUniqueness(groupid)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  local objididxs = groupinfo.data
  if objididxs then
    local objs = {}
    for k, v in pairs(objididxs) do
      if v.val ~= nil then
        objs[v.val] = {k}
      end
    end
    local arr = {}
    for k, _ in pairs(objs) do
      table.insert(arr, k)
    end
    return arr
  else
    print("SS ERROR! mgr objgroup, get all uniqueness failed!", groupid)
  end
  return nil
end

function SSMgrClassObjGroup:GetObjidByNo(groupid, groupno)
  local groupdata = self:GetData(groupid)
  if groupdata then
    for k, v in pairs(groupdata) do
      if k == groupno then
        return v.val
      end
    end
  end
end

function SSMgrClassObjGroup:SetObjidByNo(groupid, groupno, objid)
  groupno = tonumber(groupno)
  objid = tonumber(objid)
  if not groupno or not objid then
    return false
  end
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return false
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

function SSMgrClassObjGroup:CheckObjIn(groupid, objid)
  objid = tonumber(objid)
  if not objid then
    return false
  end
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return false
  end
  for k, v in pairs(groupinfo.data) do
    if v.val == objid then
      return true
    end
  end
  return false
end

function SSMgrClassObjGroup:GetObjNos(groupid, objid)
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
    if v.val == objid then
      table.insert(arr, k)
    end
  end
  return arr
end

function SSMgrClassObjGroup:GetAllActiveNos(groupid)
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

function SSMgrClassObjGroup:RandomObj(groupid)
  local arr = self:GetAllActiveNos(groupid)
  local size = #arr
  if size == 0 then
    return nil
  end
  local randi = math.random(1, size)
  local groupno = arr[randi]
  return self:GetObjidByNo(groupid, groupno)
end

function SSMgrClassObjGroup:ReloadGroup(groupid, groupdata)
  if not groupid then
    print("SS ERROR! mgr objgroup, reload group, params is failed!", groupid, groupdata)
    return false
  end
  if self.datapool[groupid] then
    return self:SetData(groupid, groupdata)
  end
  return self:NewGroupByGroupid(groupid, groupdata)
end

function SSMgrClassObjGroup:RemoveIndex(groupid, index)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return false
  end
  index = (index == nil or index <= 0) and 1 or index
  index = math.floor(index)
  groupinfo.data[index] = {}
  return true
end

function SSMgrClassObjGroup:insertValue(groupid, no, val)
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
  if groupinfo.data[no] == nil then
    self:SetObjidByNo(groupid, no, val)
  else
    table.insert(groupinfo.data, no, {val = val})
  end
  return ErrorCode.OK
end

function SSMgrClassObjGroup:deleteValByNo(groupid, no)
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

function SSMgrClassObjGroup:deleteAllValue(groupid, val)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  for i = #groupinfo.data, 1, -1 do
    if table.equal(groupinfo.data[i].val, val) then
      table.remove(groupinfo.data, i)
    end
  end
  return ErrorCode.OK
end

function SSMgrClassObjGroup:clearNilValue(groupid)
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

function SSMgrClassObjGroup:mergeGroup(groupid1, groupid2)
  local groupinfo = self.datapool[groupid1]
  local groupinfo2 = self.datapool[groupid2]
  if not (groupinfo and groupinfo2) or groupinfo.vartype ~= groupinfo2.vartype then
    return ErrorCode.FAILED
  end
  local tabs = copy_table(groupinfo2.data)
  for k, v in pairs(tabs) do
    if v.val ~= nil then
      local isexit = false
      for i, j in pairs(groupinfo.data) do
        if j.val == v.val then
          isexit = true
        end
      end
      if not isexit then
        table.insert(groupinfo.data, {
          val = v.val
        })
      end
    end
  end
  return ErrorCode.OK
end

function SSMgrClassObjGroup:removeValues(groupid1, groupid2)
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

function SSMgrClassObjGroup:deleteValues(groupid1, groupid2)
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
          table.remove(groupinfo.data, i)
        end
      end
    end
  end
  return ErrorCode.OK
end

function SSMgrClassObjGroup:insertValues(groupid1, no, groupid2)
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
  for k, v in pairs(groupinfo2.data) do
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

function SSMgrClassObjGroup:replaceValue(groupid1, oldval, newval)
  local groupinfo = self.datapool[groupid1]
  if not groupinfo then
    return nil
  end
  for k, v in pairs(groupinfo.data) do
    if v.val == oldval then
      v.val = newval
    end
  end
  return ErrorCode.OK
end

function SSMgrClassObjGroup:sortGroupValue(groupid, sortType)
  self:clearNilValue(groupid)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  table.sort(groupinfo.data, function(a, b)
    if sortType == true then
      return a.val < b.val
    end
    return a.val > b.val
  end)
  return ErrorCode.OK
end

function SSMgrClassObjGroup:getValueCount(groupid, val)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  local icount = 0
  for k, v in pairs(groupinfo.data) do
    if v.val == val then
      icount = icount + 1
    end
  end
  return ErrorCode.OK, icount
end

function SSMgrClassObjGroup:getValueNo(groupid, val)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  for k, v in pairs(groupinfo.data) do
    if v.val == val then
      return true, k
    end
  end
  return nil
end

function SSMgrClassObjGroup:getSpcValue(groupid, type)
  return nil
end

function SSMgrClassObjGroup:hasValueNo(groupid, no)
  local groupinfo = self.datapool[groupid]
  if not groupinfo then
    return nil
  end
  local obj = groupinfo.data[no]
  return obj and obj.val and ErrorCode.OK or ErrorCode.FAILED
end
