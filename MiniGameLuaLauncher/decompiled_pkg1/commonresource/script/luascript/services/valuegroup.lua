if not class then
  return
end
if not class.SSObjGroup then
  loadwwwcache("services.objgroup")
end
return class.define("SSValueGroup", {
  constructor = function(self)
    self.vartype = 0
  end,
  getVartype = function(self)
    return self.vartype
  end,
  getLibBufferGroup = function(self)
    return nil
  end,
  getMgrGroup = function(self)
    if self.vartype == SSClassVar.VARTYPE.CREATUREGROUP then
      return SSMgrCreatureGroup
    elseif self.vartype == SSClassVar.VARTYPE.PLAYERGROUP then
      return SSMgrPlayerGroup
    else
      return SSMgrValueGroup
    end
    return nil
  end,
  setVarType = function(self, vartype)
    self.vartype = vartype
  end,
  insertInGroup = function(self, vartype, value, groupid)
    groupid = tonumber(groupid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, groupid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:addObjToGroup(value, groupid)
  end,
  removeValueByIndex = function(self, vartype, libvarid, indx)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:removeIndexFromGroup(indx, libvarid)
  end,
  removeValueByValue = function(self, vartype, libvarid, value)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:removeObjFromGroup(value, libvarid)
  end,
  clearGroup = function(self, vartype, libvarid)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:clearObjGroup(libvarid)
  end,
  getGrouplength = function(self, vartype, libvarid)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    local ret, num = self:getObjNum(libvarid)
    return ret, num
  end,
  getGroupValueByNo = function(self, vartype, libvarid, index)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:getObjByIdx(libvarid, index)
  end,
  setGroupValueByNo = function(self, vartype, libvarid, index, value)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid, index) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:setObjByIdx(libvarid, index, value)
  end,
  getAllGroupItem = function(self, vartype, libvarid)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:getAllObjs(libvarid)
  end,
  getGroupRandomValue = function(self, vartype, libvarid)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:randomObj(libvarid)
  end,
  insertAnyValue = function(self, vartype, libvarid, no, val)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid, no) then
      return ErrorCode.FAILED
    end
    if no <= 0 then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:insertValue(libvarid, no, val)
  end,
  deleteValueByNo = function(self, vartype, libvarid, no)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid, no) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:deleteValByNo(libvarid, no)
  end,
  deleteValue = function(self, vartype, libvarid, val)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:deleteAllValue(libvarid, val)
  end,
  clearNoValue = function(self, vartype, libvarid)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:clearNilValue(libvarid)
  end,
  addGroup = function(self, vartype, libvarid, libvarid2)
    libvarid = tonumber(libvarid)
    libvarid2 = tonumber(libvarid2)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid, libvarid2) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:mergeGroup(libvarid, libvarid2)
  end,
  removeGroup = function(self, vartype, libvarid, libvarid2)
    libvarid = tonumber(libvarid)
    libvarid2 = tonumber(libvarid2)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid, libvarid2) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:removeValues(libvarid, libvarid2)
  end,
  deleteGroup = function(self, vartype, libvarid, libvarid2)
    libvarid = tonumber(libvarid)
    libvarid2 = tonumber(libvarid2)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid, libvarid2) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:deleteValues(libvarid, libvarid2)
  end,
  insertGroup = function(self, vartype, libvarid, no, libvarid2)
    libvarid = tonumber(libvarid)
    libvarid2 = tonumber(libvarid2)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid, libvarid2, no) then
      return ErrorCode.FAILED
    end
    if type(no) ~= "number" or no <= 0 then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:insertValues(libvarid, no, libvarid2)
  end,
  replaceValue = function(self, vartype, libvarid, oldval, newval)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:replaceValueToValue(libvarid, oldval, newval)
  end,
  sortGroup = function(self, vartype, libvarid, sortType)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:sortGroupValue(libvarid, sortType)
  end,
  hasValue = function(self, vartype, libvarid, val)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:isObjInGroup(val, libvarid)
  end,
  hasValueByNo = function(self, vartype, libvarid, no)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid, no) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:hasValueNo(libvarid, no)
  end,
  getCountByValue = function(self, vartype, libvarid, val)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:getValueCount(libvarid, val)
  end,
  getNoByValue = function(self, vartype, libvarid, val)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:getValueNo(libvarid, val)
  end,
  getSpcialValue = function(self, vartype, libvarid, type)
    libvarid = tonumber(libvarid)
    vartype = tonumber(vartype)
    if isTypeError("number", vartype, libvarid) then
      return ErrorCode.FAILED
    end
    self:setVarType(vartype)
    return self:getSpcValue(libvarid, type)
  end,
  getRunLibType = function(self, libvarid)
    libvarid = tonumber(libvarid)
    if isTypeError("number", libvarid) then
      return ErrorCode.FAILED
    end
    local data = SSMgrValueGroup:GetDataInfo(libvarid)
    if data then
      return data.vartype
    end
    data = SSMgrCreatureGroup:GetDataInfo(libvarid)
    if data then
      return SSClassVar.VARTYPE.CREATUREGROUP
    end
    data = SSMgrPlayerGroup:GetDataInfo(libvarid)
    if data then
      return SSClassVar.VARTYPE.PLAYERGROUP
    end
    return 0
  end,
  getAllObjs = function(self, groupid)
    groupid = tonumber(groupid)
    if isTypeError("number", groupid) then
      return ErrorCode.FAILED
    end
    local type = self:getRunLibType(groupid)
    self:setVarType(type)
    local mgrGroup = self:getMgrGroup()
    if mgrGroup and groupid then
      local objs = mgrGroup:GetAllObjsUniqueness(groupid)
      if objs then
        return ErrorCode.OK, objs
      end
    end
    return ErrorCode.FAILED
  end
}, class.SSObjGroup)
