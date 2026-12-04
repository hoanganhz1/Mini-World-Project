if not class then
  return
end
class.define("ApiVarLib2", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  getGlobalVar = function(self, libvarid)
    return self.Mini.varlib2.getLibVar(0, libvarid, __modpacketid__)
  end,
  setGlobalVar = function(self, libvarid, val)
    return self.Mini.varlib2.setLibVar(0, libvarid, val, __modpacketid__)
  end,
  getPlayerVar = function(self, playerid, libvarid)
    if not playerid or playerid <= 0 then
      return ErrorCode.FAILED
    end
    return self.Mini.varlib2.getLibVar(playerid, libvarid, __modpacketid__)
  end,
  setPlayerVar = function(self, playerid, libvarid, val)
    if not playerid or playerid <= 0 then
      return ErrorCode.FAILED
    end
    return self.Mini.varlib2.setLibVar(playerid, libvarid, val, __modpacketid__)
  end,
  findGlobalLibvaridByName = function(self, vartype, libvarname)
    return self.Mini.varlib2.findLibvaridByName(true, vartype, libvarname, __modpacketid__)
  end,
  findPlayerLibvaridByName = function(self, vartype, libvarname)
    return self.Mini.varlib2.findLibvaridByName(false, vartype, libvarname, __modpacketid__)
  end,
  getGlobalVarByName = function(self, vartype, libvarname)
    local ret, libvarid = self:findGlobalLibvaridByName(vartype, libvarname)
    if ret == ErrorCode.OK then
      return self:getGlobalVar(libvarid)
    end
    return ErrorCode.FAILED
  end,
  setGlobalVarByName = function(self, vartype, libvarname, val)
    local ret, libvarid = self:findGlobalLibvaridByName(vartype, libvarname)
    if ret == ErrorCode.OK then
      return self:setGlobalVar(libvarid, val)
    end
    return ErrorCode.FAILED
  end,
  getPlayerVarByName = function(self, playerid, vartype, libvarname)
    local ret, libvarid = self:findPlayerLibvaridByName(vartype, libvarname)
    if ret == ErrorCode.OK then
      return self:getPlayerVar(playerid, libvarid)
    end
    return ErrorCode.FAILED
  end,
  setPlayerVarByName = function(self, playerid, vartype, libvarname, val)
    local ret, libvarid = self:findPlayerLibvaridByName(vartype, libvarname)
    if ret == ErrorCode.OK then
      return self:setPlayerVar(playerid, libvarid, val)
    end
    return ErrorCode.FAILED
  end,
  replaceAllLibvarCreatures = function(self, objSrc, objDes)
    return self.Mini.varlib2.replaceAllLibvarCreatures(objSrc, objDes, __modpacketid__)
  end
}, class.Base)
