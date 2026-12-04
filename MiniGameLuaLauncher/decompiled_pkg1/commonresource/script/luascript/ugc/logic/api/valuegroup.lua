if not class then
  return
end
class.define("ApiValuegroup", {
  constructor = function(self)
    self.Mini = wrapper.stub
    self.CFGTOVARTYPE = {
      [1019] = VARTYPE.PLAYERGROUP,
      [1033] = VARTYPE.CREATUREGROUP,
      [1062] = VARTYPE.SITEGROUP,
      [1063] = VARTYPE.AREAGROUP,
      [1064] = VARTYPE.NUMBERGROUP,
      [1065] = VARTYPE.STRINGGROUP,
      [1066] = VARTYPE.BOOLEANGROUP,
      [1067] = VARTYPE.BLOCKTYPEGROUP,
      [1068] = VARTYPE.ITEMTYPEGROUP,
      [1069] = VARTYPE.CREATURETYPEGROUP,
      [1070] = VARTYPE.TIMERGROUP,
      [1071] = VARTYPE.EFFECTTYPEGROUP
    }
    self.SCOPE_TMPGROUP = 1000000
  end,
  getTempVarid = function(self, libvarid, playerid)
    playerid = tonumber(playerid)
    if isTypeError("number", libvarid) then
      return ErrorCode.FAILED
    end
    if not playerid or playerid <= 0 then
      local tmpconfg = math.floor(libvarid / self.SCOPE_TMPGROUP)
      if tmpconfg == 2 then
        return ErrorCode.OK, libvarid
      elseif tmpconfg == 1 then
        return ErrorCode.OK, libvarid
      end
      local gvRet, gvId = GameVM.VarLib2:getGlobalVar(libvarid)
      if gvRet ~= ErrorCode.OK then
        local nType = GameVM.Valuegroup:getRunLibType(libvarid)
        if nType ~= 0 then
          return ErrorCode.OK, libvarid
        end
      end
      return gvRet, gvId
    elseif 0 < playerid then
      return GameVM.VarLib2:getPlayerVar(playerid, libvarid)
    end
    return ErrorCode.FAILED
  end,
  getTempVaridByName = function(self, vartype, libname, playerid)
    playerid = tonumber(playerid)
    if not playerid or playerid <= 0 then
      return GameVM.VarLib2:getGlobalVarByName(vartype, libname)
    else
      return GameVM.VarLib2:getPlayerVarByName(playerid, vartype, libname)
    end
    return ErrorCode.FAILED
  end,
  insertInGroup = function(self, vartype, libvarid, value, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.insertInGroup(vartype, value, id)
    end
    return ErrorCode.FAILED
  end,
  removeValueByIndex = function(self, vartype, libvarid, indx, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.removeValueByIndex(vartype, id, indx)
    end
    return ErrorCode.FAILED
  end,
  removeValueByValue = function(self, vartype, libvarid, value, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.removeValueByValue(vartype, id, value)
    end
    return ErrorCode.FAILED
  end,
  clearGroup = function(self, vartype, libvarid, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.clearGroup(vartype, id)
    end
    return ErrorCode.FAILED
  end,
  getGrouplength = function(self, vartype, libvarid, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.getGrouplength(vartype, id)
    end
    return ErrorCode.FAILED
  end,
  getGroupValueByNo = function(self, vartype, libvarid, index, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.getGroupValueByNo(vartype, id, index)
    end
    return ErrorCode.FAILED
  end,
  setGroupValueByNo = function(self, vartype, libvarid, index, value, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.setGroupValueByNo(vartype, id, index, value)
    end
    return ErrorCode.FAILED
  end,
  getAllGroupItem = function(self, vartype, libname, playerid)
    local ret, libvarid = self:getTempVaridByName(vartype, libname, playerid)
    if libvarid and 0 < libvarid then
      return self.Mini.valuegroup.getAllGroupItem(vartype, libvarid)
    end
    return ErrorCode.FAILED, {}
  end,
  insertInGroupByName = function(self, vartype, libname, value, playerid)
    local ret, libvarid = self:getTempVaridByName(vartype, libname, playerid)
    if libvarid then
      return self.Mini.valuegroup.insertInGroup(vartype, value, libvarid)
    end
    return ErrorCode.FAILED
  end,
  removeValueIndexByName = function(self, vartype, libname, indx, playerid)
    local ret, libvarid = self:getTempVaridByName(vartype, libname, playerid)
    if libvarid then
      return self.Mini.valuegroup.removeValueByIndex(vartype, libvarid, indx)
    end
    return ErrorCode.FAILED
  end,
  removeValueByName = function(self, vartype, libname, value, playerid)
    local ret, libvarid = self:getTempVaridByName(vartype, libname, playerid)
    if libvarid then
      return self.Mini.valuegroup.removeValueByValue(vartype, libvarid, value)
    end
    return ErrorCode.FAILED
  end,
  clearGroupByName = function(self, vartype, libname, playerid)
    local ret, libvarid = self:getTempVaridByName(vartype, libname, playerid)
    if libvarid then
      return self.Mini.valuegroup.clearGroup(vartype, libvarid)
    end
    return ErrorCode.FAILED
  end,
  getGrouplengthByName = function(self, vartype, libname, playerid)
    local ret, libvarid = self:getTempVaridByName(vartype, libname, playerid)
    if libvarid then
      return self.Mini.valuegroup.getGrouplength(vartype, libvarid)
    end
    return ErrorCode.FAILED
  end,
  getValueNoByName = function(self, vartype, libname, index, playerid)
    local ret, libvarid = self:getTempVaridByName(vartype, libname, playerid)
    if libvarid then
      return self.Mini.valuegroup.getGroupValueByNo(vartype, libvarid, index)
    end
    return ErrorCode.FAILED
  end,
  setValueNoByName = function(self, vartype, libname, index, value, playerid)
    local ret, libvarid = self:getTempVaridByName(vartype, libname, playerid)
    if libvarid then
      return self.Mini.valuegroup.setGroupValueByNo(vartype, libvarid, index, value)
    end
    return ErrorCode.FAILED
  end,
  getGroupRandomValue = function(self, vartype, libvarid)
    return self.Mini.valuegroup.getGroupRandomValue(vartype, libvarid)
  end,
  insertAnyValue = function(self, vartype, libvarid, no, val, playerid)
    if isTypeError("number", no) then
      return ErrorCode.FAILED
    end
    no = math.floor(no)
    no = 0 < no and no or 1
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.insertAnyValue(vartype, id, no, val)
    end
    return ErrorCode.FAILED
  end,
  deleteValueByNo = function(self, vartype, libvarid, no, playerid)
    if isTypeError("number", no) then
      return ErrorCode.FAILED
    end
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.deleteValueByNo(vartype, id, no)
    end
    return ErrorCode.FAILED
  end,
  deleteValue = function(self, vartype, libvarid, val, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.deleteValue(vartype, id, val)
    end
    return ErrorCode.FAILED
  end,
  clearNoValue = function(self, vartype, libvarid, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.clearNoValue(vartype, id)
    end
    return ErrorCode.FAILED
  end,
  addGroup = function(self, vartype, libvarid, vartype2, libvarid2, playerid, playerid2)
    if vartype ~= vartype2 then
      return ErrorCode.FAILED
    end
    local ret, id = self:getTempVarid(libvarid, playerid)
    local ret, id2 = self:getTempVarid(libvarid2, playerid2)
    if id and id2 then
      return self.Mini.valuegroup.addGroup(vartype, id, id2)
    end
    return ErrorCode.FAILED
  end,
  removeGroup = function(self, vartype, libvarid, vartype2, libvarid2, playerid, playerid2)
    if vartype ~= vartype2 then
      return ErrorCode.FAILED
    end
    local ret, id = self:getTempVarid(libvarid, playerid)
    local ret, id2 = self:getTempVarid(libvarid2, playerid2)
    if id and id2 then
      return self.Mini.valuegroup.removeGroup(vartype, id, id2)
    end
    return ErrorCode.FAILED
  end,
  deleteGroup = function(self, vartype, libvarid, vartype2, libvarid2, playerid, playerid2)
    if vartype ~= vartype2 then
      return ErrorCode.FAILED
    end
    local ret, id = self:getTempVarid(libvarid, playerid)
    local ret, id2 = self:getTempVarid(libvarid2, playerid2)
    if id and id2 then
      return self.Mini.valuegroup.deleteGroup(vartype, id, id2)
    end
  end,
  insertGroup = function(self, vartype, libvarid, no, vartype2, libvarid2, playerid, playerid2)
    if vartype ~= vartype2 then
      return ErrorCode.FAILED
    end
    if isTypeError("number", no) then
      return ErrorCode.FAILED
    end
    no = math.floor(no)
    no = 0 < no and no or 1
    local ret, id = self:getTempVarid(libvarid, playerid)
    local ret, id2 = self:getTempVarid(libvarid2, playerid2)
    if id and id2 then
      return self.Mini.valuegroup.insertGroup(vartype, id, no, id2)
    end
  end,
  replaceValue = function(self, vartype, libvarid, oldval, newval, playerid)
    if oldval == newval then
      return ErrorCode.OK
    end
    if type(oldval) ~= type(newval) then
      return ErrorCode.FAILED
    end
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.replaceValue(vartype, id, oldval, newval)
    end
    return ErrorCode.FAILED
  end,
  sortGroup = function(self, vartype, libvarid, sortType, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      local type = sortType == SORT.UP and true or false
      return self.Mini.valuegroup.sortGroup(vartype, id, type)
    end
    return ErrorCode.FAILED
  end,
  hasValue = function(self, vartype, libvarid, val, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.hasValue(vartype, id, val)
    end
    return ErrorCode.FAILED
  end,
  hasValueByNo = function(self, vartype, libvarid, no, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.hasValueByNo(vartype, id, no)
    end
    return ErrorCode.FAILED
  end,
  getCountByValue = function(self, vartype, libvarid, val, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.getCountByValue(vartype, id, val)
    end
    return ErrorCode.FAILED
  end,
  getNoByValue = function(self, vartype, libvarid, val, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      return self.Mini.valuegroup.getNoByValue(vartype, id, val)
    end
    return ErrorCode.FAILED
  end,
  getSpcialValue = function(self, libvarid, type)
    return self.Mini.valuegroup.getSpcialValue(VARTYPE.NUMBERGROUP, libvarid, type)
  end,
  getRandomValueByName = function(self, vartype, libname, playerid)
    local ret, libvarid = self:getTempVaridByName(vartype, libname, playerid)
    if libvarid then
      return self.Mini.valuegroup.getGroupRandomValue(vartype, libvarid)
    end
  end,
  insertValueByName = function(self, vartype, libname, no, val, playerid)
    if isTypeError("number", no) or val == nil then
      return ErrorCode.FAILED
    end
    no = math.floor(no)
    no = 0 < no and no or 1
    local ret, libvarid = self:getTempVaridByName(vartype, libname, playerid)
    if libvarid then
      return self.Mini.valuegroup.insertAnyValue(vartype, libvarid, no, val)
    end
    return ErrorCode.FAILED
  end,
  deleteNoByName = function(self, vartype, libname, no, playerid)
    if isTypeError("number", no) then
      return ErrorCode.FAILED
    end
    local ret, libvarid = self:getTempVaridByName(vartype, libname, playerid)
    if libvarid then
      return self.Mini.valuegroup.deleteValueByNo(vartype, libvarid, no)
    end
    return ErrorCode.FAILED
  end,
  deleteValueByName = function(self, vartype, libname, val, playerid)
    local ret, libvarid = self:getTempVaridByName(vartype, libname, playerid)
    if libvarid then
      return self.Mini.valuegroup.deleteValue(vartype, libvarid, val)
    end
    return ErrorCode.FAILED
  end,
  clearNoValueByName = function(self, vartype, libname, playerid)
    local ret, libvarid = self:getTempVaridByName(vartype, libname, playerid)
    if libvarid then
      return self.Mini.valuegroup.clearNoValue(vartype, libvarid)
    end
    return ErrorCode.FAILED
  end,
  addGroupByName = function(self, vartype, libname, libname2, playerid, playerid2)
    local ret, id = self:getTempVaridByName(vartype, libname, playerid)
    local ret, id2 = self:getTempVaridByName(vartype, libname2, playerid2)
    if id and id2 then
      return self.Mini.valuegroup.addGroup(vartype, id, id2)
    end
    return ErrorCode.FAILED
  end,
  removeGroupByName = function(self, vartype, libname, libname2, playerid, playerid2)
    local ret, id = self:getTempVaridByName(vartype, libname, playerid)
    local ret, id2 = self:getTempVaridByName(vartype, libname2, playerid2)
    if id and id2 then
      return self.Mini.valuegroup.removeGroup(vartype, id, id2)
    end
    return ErrorCode.FAILED
  end,
  deleteGroupByName = function(self, vartype, libname, libname2, playerid, playerid2)
    local ret, id = self:getTempVaridByName(vartype, libname, playerid)
    local ret, id2 = self:getTempVaridByName(vartype, libname2, playerid2)
    if id and id2 then
      return self.Mini.valuegroup.deleteGroup(vartype, id, id2)
    end
  end,
  insertGroupByName = function(self, vartype, libname, no, libname2, playerid, playerid2)
    if isTypeError("number", no) then
      return ErrorCode.FAILED
    end
    no = math.floor(no)
    no = 0 < no and no or 1
    local ret, id = self:getTempVaridByName(vartype, libname, playerid)
    local ret, id2 = self:getTempVaridByName(vartype, libname2, playerid2)
    if id and id2 then
      return self.Mini.valuegroup.insertGroup(vartype, id, no, id2)
    end
  end,
  replaceValueByName = function(self, vartype, libname, oldval, newval, playerid)
    if oldval == newval then
      return ErrorCode.OK
    end
    if type(oldval) ~= type(newval) then
      return ErrorCode.FAILED
    end
    local ret, id = self:getTempVaridByName(vartype, libname, playerid)
    if id then
      return self.Mini.valuegroup.replaceValue(vartype, id, oldval, newval)
    end
    return ErrorCode.FAILED
  end,
  sortGroupByName = function(self, vartype, libname, sortType, playerid)
    if vartype == VARTYPE.AREAGROUP or vartype == VARTYPE.SITEGROUP then
      return ErrorCode.FAILED
    end
    local ret, id = self:getTempVaridByName(vartype, libname, playerid)
    if id then
      local type = sortType == SORT.UP and true or false
      return self.Mini.valuegroup.sortGroup(vartype, id, type)
    end
    return ErrorCode.FAILED
  end,
  hasValueByName = function(self, vartype, libname, val, playerid)
    local ret, id = self:getTempVaridByName(vartype, libname, playerid)
    if id then
      return self.Mini.valuegroup.hasValue(vartype, id, val)
    end
    return ErrorCode.FAILED
  end,
  hasNoByName = function(self, vartype, libname, no, playerid)
    local ret, id = self:getTempVaridByName(vartype, libname, playerid)
    if id then
      return self.Mini.valuegroup.hasValueByNo(vartype, id, no)
    end
    return ErrorCode.FAILED
  end,
  getValueCountByName = function(self, vartype, libname, val, playerid)
    local ret, id = self:getTempVaridByName(vartype, libname, playerid)
    if id then
      return self.Mini.valuegroup.getCountByValue(vartype, id, val)
    end
    return ErrorCode.FAILED
  end,
  getGroupNoByValue = function(self, vartype, libname, val, playerid)
    local ret, id = self:getTempVaridByName(vartype, libname, playerid)
    if id then
      return self.Mini.valuegroup.getNoByValue(vartype, id, val)
    end
    return ErrorCode.FAILED
  end,
  getSpcialValueByName = function(self, libname, type, playerid)
    local ret, id = self:getTempVaridByName(VARTYPE.NUMBERGROUP, libname, playerid)
    if id then
      return self.Mini.valuegroup.getSpcialValue(VARTYPE.NUMBERGROUP, id, type)
    end
    return ErrorCode.FAILED
  end,
  getRunLibType = function(self, libvarid)
    return self.Mini.valuegroup.getRunLibType(libvarid)
  end,
  getAllObjs = function(self, libvarid, playerid)
    local ret, id = self:getTempVarid(libvarid, playerid)
    if id then
      local ret2, objs = self.Mini.valuegroup.getAllObjs(id)
      if ret2 == ErrorCode.OK then
        return ErrorCode.OK, objs or {}
      end
    end
    return ErrorCode.FAILED, {}
  end
}, class.Base)
