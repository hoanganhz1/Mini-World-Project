if not class then
  return
end
if not class.ApiActor then
  return
end
return class.define("ApiCreature", {
  constructor = function(self)
    self.wrapper = wrapper
    self.Mini = self.wrapper.stub
  end,
  getAttr = function(self, objid, attrtype)
    return self.Mini.mob.getAtt(objid, attrtype)
  end,
  setAttr = function(self, objid, attrtype, val)
    return self.Mini.mob.setAtt(objid, val, attrtype)
  end,
  isAdult = function(self, objid)
    return self.Mini.mob.isAdult(objid)
  end,
  setOxygenNeed = function(self, objid, v)
    return self.Mini.mob.setOxygenNeed(objid, v)
  end,
  getTamedOwnerID = function(self, objid)
    return self.Mini.mob.getTamedOwnerID(objid)
  end,
  setPanic = function(self, objid, v)
    return self.Mini.mob.setPanic(objid, v)
  end,
  setAIActive = function(self, objid, v)
    return self.Mini.mob.setAIActive(objid, v)
  end,
  getActorID = function(self, objid)
    local ret, actorid = self.Mini.mob.getActorID(objid)
    if ret ~= ErrorCode.OK then
      return ret
    end
    actorid = SSClassMainManager:TransfomCurrent2Origin(__modpacketid__, "actor", actorid)
    return ErrorCode.OK, actorid
  end,
  getActorName = function(self, objid)
    return self.Mini.mob.getActorName(objid)
  end,
  addModAttrib = function(self, objid, attrtype, value)
    return self.Mini.actor.addModAttrib(objid, attrtype, value)
  end,
  getModAttrib = function(self, objid, attrtype)
    return self.Mini.actor.getModAttrib(objid, attrtype)
  end,
  setTeam = function(self, objids, teamid)
    local typeobj = type(objids)
    if typeobj == "table" then
      local ret = ErrorCode.OK
      for _, objid in ipairs(objids) do
        local ret1 = self.Mini.actor.setTeam(objid, teamid)
        if ret1 ~= ErrorCode.OK then
          ret = ret1
        end
      end
      return ret
    elseif typeobj == "number" then
      return self.Mini.actor.setTeam(objids, teamid)
    end
  end,
  getTeam = function(self, objid)
    return self.Mini.actor.getTeam(objid)
  end,
  getMaxFood = function(self, objid)
    return self.Mini.mob.getAtt(objid, CREATUREATTR.MAX_HUNGER)
  end,
  getFood = function(self, objid)
    return self.Mini.mob.getAtt(objid, CREATUREATTR.CUR_HUNGER)
  end,
  setFood = function(self, objid, val)
    return self.Mini.mob.setAtt(objid, val, CREATUREATTR.CUR_HUNGER)
  end,
  getHpRecover = function(self, objid)
    return self.Mini.mob.getAtt(objid, CREATUREATTR.HP_RECOVER)
  end,
  getMaxOxygen = function(self, objid)
    return self.Mini.mob.getAtt(objid, CREATUREATTR.MAX_OXYGEN)
  end,
  getWalkSpeed = function(self, objid)
    return self.Mini.mob.getAtt(objid, CREATUREATTR.WALK_SPEED)
  end,
  getSwimSpeed = function(self, objid)
    return self.Mini.mob.getAtt(objid, CREATUREATTR.SWIN_SPEED)
  end,
  getJumpPower = function(self, objid)
    return self.Mini.mob.getAtt(objid, CREATUREATTR.JUMP_POWER)
  end,
  getMass = function(self, objid)
    return self.Mini.mob.getAtt(objid, CREATUREATTR.WEIGHT)
  end,
  getDodge = function(self, objid)
    return self.Mini.mob.getAtt(objid, CREATUREATTR.DODGE)
  end,
  getPunchAttack = function(self, objid)
    return self.Mini.mob.getAtt(objid, CREATUREATTR.ATK_MELEE)
  end,
  getRangeAttack = function(self, objid)
    return self.Mini.mob.getAtt(objid, CREATUREATTR.ATK_REMOTE)
  end,
  getPunchDefense = function(self, objid)
    return self.Mini.mob.getAtt(objid, CREATUREATTR.DEF_MELEE)
  end,
  getRangeDefense = function(self, objid)
    return self.Mini.mob.getAtt(objid, CREATUREATTR.DEF_REMOTE)
  end,
  setMaxHp = function(self, objid, val)
    return self.Mini.mob.setAtt(objid, val, CREATUREATTR.MAX_HP)
  end,
  setHP = function(self, objid, val)
    return self.Mini.mob.setAtt(objid, val, CREATUREATTR.CUR_HP)
  end,
  setHpRecover = function(self, objid, val)
    return self.Mini.mob.setAtt(objid, val, CREATUREATTR.HP_RECOVER)
  end,
  setOxygen = function(self, objid, val)
    return self.Mini.mob.setAtt(objid, val, CREATUREATTR.CUR_OXYGEN)
  end,
  setWalkSpeed = function(self, objid, val)
    return self.Mini.mob.setAtt(objid, val, CREATUREATTR.WALK_SPEED)
  end,
  setSwimSpeed = function(self, objid, val)
    return self.Mini.mob.setAtt(objid, val, CREATUREATTR.SWIN_SPEED)
  end,
  setJumpPower = function(self, objid, val)
    return self.Mini.mob.setAtt(objid, val, CREATUREATTR.JUMP_POWER)
  end,
  setDodge = function(self, objid, val)
    return self.Mini.mob.setAtt(objid, val, CREATUREATTR.DODGE)
  end,
  setPunchAttack = function(self, objid, val)
    return self.Mini.mob.setAtt(objid, val, CREATUREATTR.ATK_MELEE)
  end,
  setRangeAttack = function(self, objid, val)
    return self.Mini.mob.setAtt(objid, val, CREATUREATTR.ATK_REMOTE)
  end,
  setPunchDefense = function(self, objid, val)
    return self.Mini.mob.setAtt(objid, val, CREATUREATTR.DEF_MELEE)
  end,
  setRangeDefense = function(self, objid, val)
    return self.Mini.mob.setAtt(objid, val, CREATUREATTR.DEF_REMOTE)
  end,
  replaceActor = function(self, objidSrc, actorid, replacehp)
    if not objidSrc or not actorid then
      return ErrorCode.FAILED
    end
    local ret, x, y, z = GameVM.Actor:getPosition(objidSrc)
    if ret == ErrorCode.OK then
      local ret1, objidDes = GameVM.World:spawnCreature(x, y, z, actorid, 1, false)
      if ret1 == ErrorCode.OK and objidDes and objidDes[1] then
        objidDes = objidDes[1]
        local ret2, teamid = GameVM.Creature:getTeam(objidSrc)
        if ret2 == ErrorCode.OK then
          GameVM.Creature:setTeam(objidDes, teamid)
        end
        self.Mini.graphics.replaceAllGraphics(objidSrc, objidDes)
        if replacehp == true then
          local ret3, val3 = self:getAttr(objidSrc, CREATUREATTR.MAX_HP)
          local ret4, val4 = self:getAttr(objidSrc, CREATUREATTR.CUR_HP)
          local ret5, val5 = self:getAttr(objidDes, CREATUREATTR.MAX_HP)
          if ret3 == ErrorCode.OK and ret4 == ErrorCode.OK and ret5 == ErrorCode.OK then
            val4 = val4 < 0 and 0 or val4
            self:setAttr(objidDes, CREATUREATTR.CUR_HP, val4 / val3 * val5)
          end
        end
        GameVM.VarLib2:replaceAllLibvarCreatures(objidSrc, objidDes)
        GameVM.World:despawnActor(objidSrc)
        return ret
      end
    end
    return ErrorCode.FAILED
  end,
  GetMonsterDefName = function(self, actorid)
    if actorid and type(actorid) == "number" then
      actorid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "actor", actorid)
      return self.Mini.mob.GetMonsterDefName(actorid)
    end
    return ErrorCode.FAILED
  end,
  GetMonsterDefDesc = function(self, actorid)
    if actorid and type(actorid) == "number" then
      actorid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "actor", actorid)
      return self.Mini.mob.GetMonsterDefDesc(actorid)
    end
    return ErrorCode.FAILED
  end
}, class.ApiActor)
