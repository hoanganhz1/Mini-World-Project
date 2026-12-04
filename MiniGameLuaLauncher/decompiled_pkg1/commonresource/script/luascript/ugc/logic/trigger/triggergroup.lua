if not class then
  return
end
class.define("TriggerGroup", {
  constructor = function(self)
    self.SCOPE_RATE = 100000000
    self.VARCFG_RATE = 10000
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
  ID2Type = function(self, libvarid)
    local tmpconfg = math.floor(libvarid / self.SCOPE_TMPGROUP)
    if tmpconfg == 2 then
      return VARTYPE.PLAYERGROUP
    elseif tmpconfg == 1 then
      return VARTYPE.CREATUREGROUP
    end
    local varcfg = math.floor(libvarid / self.VARCFG_RATE)
    varcfg = varcfg % self.VARCFG_RATE
    if self.CFGTOVARTYPE[varcfg] then
      return self.CFGTOVARTYPE[varcfg]
    else
      return GameVM.Valuegroup:getRunLibType(libvarid)
    end
  end,
  getGroupValueByNo = function(self, objs, index)
    local libvarid = objs[1]
    local uin = objs[2]
    local ret, obj = GameVM.Valuegroup:getGroupValueByNo(self:ID2Type(libvarid), libvarid, index, uin)
    if ret == ErrorCode.OK then
      return obj
    end
    return nil
  end,
  setGroupValueByNo = function(self, objs, index, value)
    local libvarid = objs[1]
    local uin = objs[2]
    if type(value) == "table" and value.stype then
      value = value.val
    end
    return GameVM.Valuegroup:setGroupValueByNo(self:ID2Type(libvarid), libvarid, index, value, uin)
  end,
  insertInGroup = function(self, objs, value)
    local libvarid = objs[1]
    local uin = objs[2]
    if type(value) == "table" and value.stype then
      value = value.val
    end
    if value == nil then
      return ErrorCode.FAILED
    end
    return GameVM.Valuegroup:insertInGroup(self:ID2Type(libvarid), libvarid, value, uin)
  end,
  removeValueByIndex = function(self, objs, value)
    local libvarid = objs[1]
    local uin = objs[2]
    return GameVM.Valuegroup:removeValueByIndex(self:ID2Type(libvarid), libvarid, value, uin)
  end,
  removeValueByValue = function(self, objs, value)
    local libvarid = objs[1]
    local uin = objs[2]
    if type(value) == "table" and value.stype then
      value = value.val
    end
    if value == nil then
      return ErrorCode.FAILED
    end
    return GameVM.Valuegroup:removeValueByValue(self:ID2Type(libvarid), libvarid, value, uin)
  end,
  clearGroup = function(self, objs)
    local libvarid = objs[1]
    local uin = objs[2]
    return GameVM.Valuegroup:clearGroup(self:ID2Type(libvarid), libvarid, uin)
  end,
  getGrouplength = function(self, objs)
    local libvarid = objs[1]
    local uin = objs[2]
    local ret, num = GameVM.Valuegroup:getGrouplength(self:ID2Type(libvarid), libvarid, uin)
    return num
  end,
  getGroupRandomPos = function(self, libvarid)
    local ret, val = GameVM.Valuegroup:getGroupRandomValue(VARTYPE.SITEGROUP, libvarid)
    return val
  end,
  getGroupRandomArea = function(self, libvarid)
    local ret, val = GameVM.Valuegroup:getGroupRandomValue(VARTYPE.AREAGROUP, libvarid)
    return val
  end,
  getGroupRandomNumber = function(self, libvarid)
    local ret, val = GameVM.Valuegroup:getGroupRandomValue(VARTYPE.NUMBERGROUP, libvarid)
    return val
  end,
  getGroupRandomString = function(self, libvarid)
    local ret, val = GameVM.Valuegroup:getGroupRandomValue(VARTYPE.STRINGGROUP, libvarid)
    return val
  end,
  getGroupRandomBool = function(self, libvarid)
    local ret, val = GameVM.Valuegroup:getGroupRandomValue(VARTYPE.BOOLEANGROUP, libvarid)
    return val
  end,
  getGroupRandomBlock = function(self, libvarid)
    local ret, val = GameVM.Valuegroup:getGroupRandomValue(VARTYPE.BLOCKTYPEGROUP, libvarid)
    return val
  end,
  getGroupRandomItem = function(self, libvarid)
    local ret, val = GameVM.Valuegroup:getGroupRandomValue(VARTYPE.ITEMTYPEGROUP, libvarid)
    return val
  end,
  getGroupRandomActor = function(self, libvarid)
    local ret, val = GameVM.Valuegroup:getGroupRandomValue(VARTYPE.CREATURETYPEGROUP, libvarid)
    return val
  end,
  getGroupRandomTimer = function(self, libvarid)
    local ret, val = GameVM.Valuegroup:getGroupRandomValue(VARTYPE.TIMERGROUP, libvarid)
    return val
  end,
  getGroupRandomEffect = function(self, libvarid)
    local ret, val = GameVM.Valuegroup:getGroupRandomValue(VARTYPE.EFFECTTYPEGROUP, libvarid)
    return val
  end,
  insertAnyValue = function(self, objs, no, val)
    local libvarid = objs[1]
    local uin = objs[2]
    if type(val) == "table" and val.stype then
      val = val.val
    end
    local ret = GameVM.Valuegroup:insertAnyValue(self:ID2Type(libvarid), libvarid, no, val, uin)
    return ret
  end,
  deleteValueByNo = function(self, objs, no)
    local libvarid = objs[1]
    local uin = objs[2]
    local ret = GameVM.Valuegroup:deleteValueByNo(self:ID2Type(libvarid), libvarid, no, uin)
    return ret
  end,
  deleteValue = function(self, objs, val)
    local libvarid = objs[1]
    local uin = objs[2]
    if type(val) == "table" and val.stype then
      val = val.val
    end
    local ret = GameVM.Valuegroup:deleteValue(self:ID2Type(libvarid), libvarid, val, uin)
    return ret
  end,
  clearNoValue = function(self, objs)
    local libvarid = objs[1]
    local uin = objs[2]
    local ret = GameVM.Valuegroup:clearNoValue(self:ID2Type(libvarid), libvarid, uin)
    return ret
  end,
  addGroup = function(self, objs, objs2)
    local libvarid = objs[1]
    local uin = objs[2]
    local libvarid2 = objs2[1]
    local uin2 = objs2[2]
    local ret = GameVM.Valuegroup:addGroup(self:ID2Type(libvarid), libvarid, self:ID2Type(libvarid2), libvarid2, uin, uin2)
    return ret
  end,
  removeGroup = function(self, objs, objs2)
    local libvarid = objs[1]
    local uin = objs[2]
    local libvarid2 = objs2[1]
    local uin2 = objs2[2]
    local ret = GameVM.Valuegroup:removeGroup(self:ID2Type(libvarid), libvarid, self:ID2Type(libvarid2), libvarid2, uin, uin2)
    return ret
  end,
  deleteGroup = function(self, objs, objs2)
    local libvarid = objs[1]
    local uin = objs[2]
    local libvarid2 = objs2[1]
    local uin2 = objs2[2]
    local ret = GameVM.Valuegroup:deleteGroup(self:ID2Type(libvarid), libvarid, self:ID2Type(libvarid2), libvarid2, uin, uin2)
    return ret
  end,
  insertGroup = function(self, objs, no, objs2)
    local libvarid = objs[1]
    local uin = objs[2]
    local libvarid2 = objs2[1]
    local uin2 = objs2[2]
    local ret = GameVM.Valuegroup:insertGroup(self:ID2Type(libvarid), libvarid, no, self:ID2Type(libvarid2), libvarid2, uin, uin2)
    return ret
  end,
  replaceVlue = function(self, objs, oldval, newval)
    local libvarid = objs[1]
    local uin = objs[2]
    if type(oldval) == "table" and oldval.stype then
      oldval = oldval.val
    end
    if type(newval) == "table" and newval.stype then
      newval = newval.val
    end
    local ret = GameVM.Valuegroup:replaceValue(self:ID2Type(libvarid), libvarid, oldval, newval, uin)
    return ret
  end,
  sortGroup = function(self, objs, type)
    local libvarid = objs[1]
    local uin = objs[2]
    local ret = GameVM.Valuegroup:sortGroup(self:ID2Type(libvarid), libvarid, type, uin)
    return ret
  end,
  hasValue = function(self, objs, val)
    local libvarid = objs[1]
    local uin = objs[2]
    if type(val) == "table" and val.stype then
      val = val.val
    end
    local ret = GameVM.Valuegroup:hasValue(self:ID2Type(libvarid), libvarid, val, uin)
    return ret == ErrorCode.OK
  end,
  hasValueByNo = function(self, objs, no)
    local libvarid = objs[1]
    local uin = objs[2]
    local ret = GameVM.Valuegroup:hasValueByNo(self:ID2Type(libvarid), libvarid, no, uin)
    return ret == ErrorCode.OK
  end,
  getCountByValue = function(self, objs, val)
    local libvarid = objs[1]
    local uin = objs[2]
    if type(val) == "table" and val.stype then
      val = val.val
    end
    local ret, num = GameVM.Valuegroup:getCountByValue(self:ID2Type(libvarid), libvarid, val, uin)
    return num
  end,
  getNoByValue = function(self, objs, val)
    local libvarid = objs[1]
    local uin = objs[2]
    if type(val) == "table" and val.stype then
      val = val.val
    end
    local ret, num = GameVM.Valuegroup:getNoByValue(self:ID2Type(libvarid), libvarid, val, uin)
    return num
  end,
  getNumGroupMaxValue = function(self, libvarid)
    local ret, num = GameVM.Valuegroup:getSpcialValue(libvarid, 1)
    return num
  end,
  getNumGroupMinValue = function(self, libvarid)
    local ret, num = GameVM.Valuegroup:getSpcialValue(libvarid, 0)
    return num
  end,
  getAllObjs = function(self, objs, playerid)
    local libvarid = objs
    playerid = playerid or 0
    if type(objs) == "table" then
      libvarid = objs[1]
      playerid = objs[2] or 0
    end
    local ret, objs = GameVM.Valuegroup:getAllObjs(libvarid, playerid or 0)
    return objs or {}
  end
}, class.Base)
class.define("TriggerValueGroupVar", {
  constructor = function(self, pgroupid, no)
    self.pgroupid = pgroupid
    self.no = no
  end,
  NO = {
    get = function(self)
      if self.pgroupid and self.no then
        return Trigger.Group:getGroupValueByNo({
          self.pgroupid
        }, self.no)
      end
    end,
    set = function(self, val)
      if self.pgroupid and self.no then
        Trigger.Group:setGroupValueByNo({
          self.pgroupid
        }, self.no, val)
      end
    end
  }
}, class.Base)
class.define("TriggerValuePrivateGroupVar", {
  constructor = function(self, playerid, pgroupid, no)
    self.playerid = playerid
    self.pgroupid = pgroupid
    self.no = no
  end,
  NO = {
    get = function(self)
      if self.pgroupid and self.no then
        return Trigger.Group:getGroupValueByNo({
          self.pgroupid,
          self.playerid
        }, self.no)
      end
    end,
    set = function(self, val)
      if self.pgroupid and self.no then
        Trigger.Group:setGroupValueByNo({
          self.pgroupid,
          self.playerid
        }, self.no, val)
      end
    end
  },
  libID = {
    get = function(self)
      if self.pgroupid and self.playerid then
        local ret, id = GameVM.Valuegroup:getTempVarid(self.pgroupid, self.playerid)
        return id
      end
    end,
    set = function(self, val)
    end
  }
}, class.Base)
