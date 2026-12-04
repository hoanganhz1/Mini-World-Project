if not class then
  return
end
class.define("TriggerVarLib2", {
  constructor = function(self)
    self.SCOPE_RATE = 100000000
    self.VARCFG_RATE = 10000
    self.CFGTOVARTYPE = {
      [1002] = VARTYPE.POSITION,
      [1001] = VARTYPE.AREAINS,
      [1005] = VARTYPE.NUMBER,
      [1010] = VARTYPE.STRING,
      [1014] = VARTYPE.BOOLEAN,
      [1018] = VARTYPE.PLAYER,
      [1019] = VARTYPE.PLAYERGROUP,
      [1025] = VARTYPE.BLOCKTYPE,
      [1028] = VARTYPE.ITEMTYPE,
      [1031] = VARTYPE.CREATURE,
      [1032] = VARTYPE.ACTORID,
      [1033] = VARTYPE.CREATUREGROUP,
      [1040] = VARTYPE.TIMER,
      [1045] = VARTYPE.EFFECTTYPE
    }
  end,
  getGlobalVarWithKey = function(self, libvarid)
    local ret, val = GameVM.VarLib2:getGlobalVar(libvarid)
    if ret == ErrorCode.OK then
      return val
    end
  end,
  setGlobalVarWithKey = function(self, libvarid, val)
    return GameVM.VarLib2:setGlobalVar(libvarid, val) == ErrorCode.OK
  end,
  getPrivateVarWithKey = function(self, libvarid, uin)
    local ret, val = GameVM.VarLib2:getPlayerVar(uin, libvarid)
    if ret == ErrorCode.OK then
      return val
    end
  end,
  setPrivateVarWithKey = function(self, libvarid, uin, val)
    return GameVM.VarLib2:setPlayerVar(uin, libvarid, val) == ErrorCode.OK
  end
}, class.Base)
class.define("TriggerVarLibVar2", {
  constructor = function(self, key, uin)
    self.key = key
    self.uin = uin
  end,
  Data = {
    get = function(self)
      if self.key then
        local varlib = VarLib2 or GameVM.VarLib2
        local ret, val = varlib:getGlobalVar(self.key)
        if ret == ErrorCode.OK then
          return val
        end
      end
    end,
    set = function(self, val)
      if self.key then
        local varlib = VarLib2 or GameVM.VarLib2
        return varlib:setGlobalVar(self.key, val) == ErrorCode.OK
      end
    end
  },
  PrivateData = {
    get = function(self)
      if self.key and self.uin then
        local varlib = VarLib2 or GameVM.VarLib2
        local ret, val = varlib:getPlayerVar(self.uin, self.key)
        if ret == ErrorCode.OK then
          return val
        end
      end
    end,
    set = function(self, val)
      if self.key and self.uin and self.key and self.uin then
        local varlib = VarLib2 or GameVM.VarLib2
        local ret, val = varlib:setPlayerVar(self.uin, self.key, val)
        if ret == ErrorCode.OK then
          return val
        end
      end
    end
  }
}, class.Base)
