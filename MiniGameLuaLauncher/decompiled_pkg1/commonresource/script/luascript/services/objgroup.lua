if not class then
  return
end
return class.define("SSObjGroup", {
  constructor = function(self)
  end,
  getVartype = function(self)
    return nil
  end,
  getLibBufferGroup = function(self)
    return nil
  end,
  getMgrGroup = function(self)
    return nil
  end,
  createGroup = function(self, objs)
    objs = objs or {}
    local libBufferGroup = self:getLibBufferGroup()
    if libBufferGroup then
      local groupid = libBufferGroup:NewVar(objs)
      if groupid then
        return ErrorCode.OK, groupid
      end
    end
    return ErrorCode.FAILED
  end,
  destroyGroup = function(self, groupid)
    groupid = tonumber(groupid)
    local libBufferGroup = self:getLibBufferGroup()
    if libBufferGroup and groupid then
      local ok = libBufferGroup:DelVar(groupid)
      if ok then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  createGroupForTemp = function(self, objs)
    objs = objs or {}
    local vartype = self:getVartype()
    if not vartype then
      return ErrorCode.FAILED
    end
    local SSVarPool = SSMgrResource and SSMgrResource:GetVarPoolIns()
    local ssvar = SSVarPool and SSVarPool:NewVar(vartype, objs)
    if ssvar then
      local groupid = ssvar:GetValue()
      return ErrorCode.OK, groupid
    end
    return ErrorCode.FAILED
  end,
  addObjToGroup = function(self, objid, groupid)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      local ok = mgrGroup:AddObjid(groupid, objid)
      if ok then
        GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  removeObjFromGroup = function(self, objid, groupid)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      local ok = mgrGroup:RemoveObjid(groupid, objid)
      if ok then
        GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  clearObjGroup = function(self, groupid)
    groupid = tonumber(groupid)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      local ok = mgrGroup:Clear(groupid)
      if ok then
        GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getObjNum = function(self, groupid)
    groupid = tonumber(groupid)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      local count = mgrGroup:GetCountUniqueness(groupid)
      if count then
        return ErrorCode.OK, count
      end
    end
    return ErrorCode.FAILED
  end,
  getObjIdx = function(self, groupid, objid)
    groupid = tonumber(groupid)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      local arr = mgrGroup:GetObjNos(groupid, objid)
      if arr and arr[1] then
        return ErrorCode.OK, arr[1]
      end
    end
    return ErrorCode.FAILED
  end,
  getObjByIdx = function(self, groupid, index)
    groupid = tonumber(groupid)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid and index then
      local objid = mgrGroup:GetObjidByNo(groupid, index)
      if objid ~= nil then
        return ErrorCode.OK, objid
      end
    end
    return ErrorCode.FAILED
  end,
  setObjByIdx = function(self, groupid, index, objid)
    groupid = tonumber(groupid)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid and index then
      local ret = mgrGroup:SetObjidByNo(groupid, index, objid)
      if ret then
        GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  isObjInGroup = function(self, objid, groupid)
    groupid = tonumber(groupid)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      local ret = mgrGroup:CheckObjIn(groupid, objid)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getAllObjs = function(self, groupid)
    groupid = tonumber(groupid)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      local objs = mgrGroup:GetAllObjsUniqueness(groupid)
      if objs then
        return ErrorCode.OK, objs
      end
    end
    return ErrorCode.FAILED
  end,
  randomObj = function(self, groupid)
    groupid = tonumber(groupid)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      local objid = mgrGroup:RandomObj(groupid)
      if objid then
        return ErrorCode.OK, objid
      end
    end
    return ErrorCode.FAILED
  end,
  removeIndexFromGroup = function(self, index, groupid)
    index = tonumber(index)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid and index then
      local ok = mgrGroup:RemoveIndex(groupid, index)
      if ok then
        GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  insertValue = function(self, groupid, no, val)
    if not no or val == nil then
      return ErrorCode.FAILED
    end
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      local ok = mgrGroup:insertValue(groupid, no, val)
      if ok then
        GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  deleteValByNo = function(self, groupid, no)
    if not no or no == nil then
      return ErrorCode.FAILED
    end
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
      return mgrGroup:deleteValByNo(groupid, no)
    end
    return ErrorCode.FAILED
  end,
  deleteAllValue = function(self, groupid, val)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
      return mgrGroup:deleteAllValue(groupid, val)
    end
    return ErrorCode.FAILED
  end,
  clearNilValue = function(self, groupid)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
      local ok = mgrGroup:clearNilValue(groupid)
      if ok then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  mergeGroup = function(self, groupid, groupid2)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid and groupid2 then
      local ok = mgrGroup:mergeGroup(groupid, groupid2)
      if ok then
        GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  removeValues = function(self, groupid, groupid2)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid and groupid2 then
      local ok = mgrGroup:removeValues(groupid, groupid2)
      if ok then
        GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  deleteValues = function(self, groupid, groupid2)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid and groupid2 then
      local ok = mgrGroup:deleteValues(groupid, groupid2)
      if ok then
        GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  insertValues = function(self, groupid, no, groupid2)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid and groupid2 then
      local ok = mgrGroup:insertValues(groupid, no, groupid2)
      if ok then
        GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  replaceValueToValue = function(self, groupid, oldval, newval)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
      return mgrGroup:replaceValue(groupid, oldval, newval)
    end
    return ErrorCode.FAILED
  end,
  sortGroupValue = function(self, groupid, sortType)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      GameVM.ScriptSupportListenMgr:addChangeVarCount(groupid)
      return mgrGroup:sortGroupValue(groupid, sortType)
    end
    return ErrorCode.FAILED
  end,
  hasValueNo = function(self, groupid, no)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      return mgrGroup:hasValueNo(groupid, no)
    end
    return ErrorCode.FAILED
  end,
  getValueCount = function(self, groupid, val)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      return mgrGroup:getValueCount(groupid, val)
    end
    return ErrorCode.FAILED
  end,
  getValueNo = function(self, groupid, val)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      local ok, num = mgrGroup:getValueNo(groupid, val)
      if ok then
        return ErrorCode.OK, num
      end
    end
    return ErrorCode.FAILED
  end,
  getSpcValue = function(self, groupid, val)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      local ok, num = mgrGroup:getSpcValue(groupid, val)
      if ok then
        return ErrorCode.OK, num
      end
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
