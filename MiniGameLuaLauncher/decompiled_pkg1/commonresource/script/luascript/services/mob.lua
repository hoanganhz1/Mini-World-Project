if not class then
  return
end
return class.define("Mob", {
  CREATUREATTR = {
    MAX_HP = 1,
    CUR_HP = 2,
    HP_RECOVER = 3,
    MAX_HUNGER = 5,
    CUR_HUNGER = 6,
    MAX_OXYGEN = 7,
    CUR_OXYGEN = 8,
    RECOVER_OXYGEN = 9,
    WALK_SPEED = 10,
    RUN_SPEED = 11,
    SWIN_SPEED = 13,
    JUMP_POWER = 14,
    WEIGHT = 15,
    DODGE = 16,
    ATK_MELEE = 17,
    ATK_REMOTE = 18,
    DEF_MELEE = 19,
    DEF_REMOTE = 20,
    DIMENSION = 21,
    LEVEL = 23,
    DEF_CHAOS = 24,
    PACK_SIZE = 25,
    VIEW_DISTANCE = 26,
    BODY_LERP_SPEED = 27,
    ATK_PHYSICAL = 28,
    ATK_MAGIC = 29,
    DEF_PHYSICAL = 30,
    DEF_MAGIC = 31,
    ENABLE_MOVE = 1,
    ENABLE_ATTACK = 32,
    ENABLE_BEATTACKED = 64,
    ENABLE_BEKILLED = 128,
    ENABLE_PICKUP = 256,
    ENABLE_DEATHDROPITEM = 512
  },
  getActorByObjid = function(self, objid)
    objid = tonumber(objid)
    if type(objid) ~= "number" then
      return ErrorCode.FAILED
    end
    local actor
    if objid and CurWorld then
      actor = CurWorld:getActorMgr():findActorByWID(objid)
    end
    if actor then
      return ErrorCode.OK, actor
    else
      return ErrorCode.FAILED
    end
  end,
  isAdult = function(self, objid)
    objid = tonumber(objid)
    if CurWorld and objid then
      local actor = CurWorld:getActorMgr():findMobByWID(objid)
      if actor then
        local ret = actor:isAdult()
        if ret then
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  setOxygenNeed = function(self, objid, v)
    objid = tonumber(objid)
    v = v and true or false
    if CurWorld and objid then
      local actor = CurWorld:getActorMgr():findMobByWID(objid)
      if actor then
        actor:setOxygenNeed(v)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getTamedOwnerID = function(self, objid)
    objid = tonumber(objid)
    if CurWorld and objid then
      local actor = CurWorld:getActorMgr():findMobByWID(objid)
      if actor then
        local uin = actor:getTamedOwnerID()
        return ErrorCode.OK, uin
      end
    end
    return ErrorCode.FAILED
  end,
  setPanic = function(self, objid, v)
    objid = tonumber(objid)
    v = v and true or false
    if CurWorld and objid then
      local actor = CurWorld:getActorMgr():findMobByWID(objid)
      if actor then
        actor:setPanic(v)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setAIActive = function(self, objid, v)
    objid = tonumber(objid)
    v = v and true or false
    if CurWorld then
      local actor = CurWorld:getActorMgr():findMobByWID(objid)
      if actor then
        actor:setAIActive(v)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getActorID = function(self, objid)
    objid = tonumber(objid)
    if CurWorld and objid then
      local actor = CurWorld:getActorMgr():findMobByWID(objid)
      if actor then
        local actorid = actor:getDefID()
        return ErrorCode.OK, actorid
      end
    end
    return ErrorCode.FAILED
  end,
  getActorName = function(self, objid)
    local ret, actorid = self:getActorID(objid)
    if ret ~= ErrorCode.OK then
      return ret
    end
    local mobdef = DefMgr:getMonsterDef(actorid)
    if mobdef then
      local name = mobdef.Name
      return ErrorCode.OK, name
    end
    return ErrorCode.FAILED
  end,
  getAtt = function(self, objid, atttype)
    if type(atttype) ~= "number" then
      return ErrorCode.FAILED
    end
    local ret, actor = self:getActorByObjid(objid)
    if ret == ErrorCode.OK and actor and actor:getBody() then
      local att = actor:getAttrib()
      if atttype == self.CREATUREATTR.MAX_HP then
        return ret, att:getMaxHP()
      elseif atttype == self.CREATUREATTR.CUR_HP then
        return ret, att:getHP()
      elseif atttype == self.CREATUREATTR.HP_RECOVER then
        return ret, att:getHPRecover()
      elseif atttype == self.CREATUREATTR.WALK_SPEED then
        return ret, att:getSpeedAtt(Actor_Walk_Speed)
      elseif atttype == self.CREATUREATTR.RUN_SPEED then
        return ret, att:getSpeedAtt(Actor_Walk_Speed)
      elseif atttype == self.CREATUREATTR.SWIN_SPEED then
        return ret, att:getSpeedAtt(Actor_Swim_Speed)
      elseif atttype == self.CREATUREATTR.JUMP_POWER then
        return ret, att:getSpeedAtt(Actor_Jump_Speed)
      elseif atttype == self.CREATUREATTR.WEIGHT then
        return ret, actor:getMass()
      elseif atttype == self.CREATUREATTR.DODGE then
        return ret, actor:getAiInvulnerableProb()
      elseif atttype == self.CREATUREATTR.DIMENSION then
        return ret, actor:getCustomScale()
      elseif atttype == self.CREATUREATTR.VIEW_DISTANCE then
        return ret, actor:getViewDist() / BLOCK_SIZE
      elseif atttype == self.CREATUREATTR.BODY_LERP_SPEED then
        return ret, actor:getBody():getBodyLerpSpeed()
      elseif CurWorld then
        actor = CurWorld:getActorMgr():findMobByWID(objid)
        if actor and actor:getMobAttrib() then
          local attmob = actor:getMobAttrib()
          if atttype == self.CREATUREATTR.MAX_HUNGER then
            return ret, attmob:getMaxFood()
          elseif atttype == self.CREATUREATTR.CUR_HUNGER then
            return ret, attmob:getFood()
          elseif atttype == self.CREATUREATTR.MAX_OXYGEN then
            return ret, attmob:getMaxOxygen()
          elseif atttype == self.CREATUREATTR.CUR_OXYGEN then
            return ret, attmob:getOxygen()
          elseif atttype == self.CREATUREATTR.ATK_MELEE then
            return ret, attmob:getAttackBaseLua(0)
          elseif atttype == self.CREATUREATTR.ATK_REMOTE then
            return ret, attmob:getAttackBaseLua(1)
          elseif atttype == self.CREATUREATTR.DEF_MELEE then
            return ret, attmob:getArmorBaseLua(0)
          elseif atttype == self.CREATUREATTR.DEF_REMOTE then
            return ret, attmob:getArmorBaseLua(1)
          elseif atttype == self.CREATUREATTR.ATK_PHYSICAL then
            return ret, attmob:getAttackPhysical()
          elseif atttype == self.CREATUREATTR.ATK_MAGIC then
            return ret, attmob:getAttackElem()
          elseif atttype == self.CREATUREATTR.DEF_PHYSICAL then
            return ret, attmob:getDefPhysical()
          elseif atttype == self.CREATUREATTR.DEF_MAGIC then
            return ret, attmob:getDefElem()
          end
        end
      end
    end
    return ErrorCode.FAILED
  end,
  setAtt = function(self, objid, val, atttype)
    if type(atttype) ~= "number" or type(val) ~= "number" then
      return ErrorCode.FAILED
    end
    local ret, actor = self:getActorByObjid(objid)
    if ret == ErrorCode.OK and actor and actor:getBody() then
      local att = actor:getAttrib()
      if atttype == self.CREATUREATTR.MAX_HP then
        val = math.max(val, 0)
        att:setMaxHP(val)
        return ret
      elseif atttype == self.CREATUREATTR.CUR_HP then
        val = math.max(val, 0)
        att:setHP(val)
        return ret
      elseif atttype == self.CREATUREATTR.HP_RECOVER then
        val = math.max(val, 0)
        att:setHPRecover(val)
        return ret
      elseif atttype == self.CREATUREATTR.WALK_SPEED then
        att:setSpeedAtt(Actor_Walk_Speed, val)
        return ret
      elseif atttype == self.CREATUREATTR.RUN_SPEED then
        return ret
      elseif atttype == self.CREATUREATTR.SWIN_SPEED then
        att:setSpeedAtt(Actor_Swim_Speed, val)
        return ret
      elseif atttype == self.CREATUREATTR.JUMP_POWER then
        att:setSpeedAtt(Actor_Jump_Speed, val)
        return ret
      elseif atttype == self.CREATUREATTR.DODGE then
        actor:setDodge(val)
        return ret
      elseif atttype == self.CREATUREATTR.DIMENSION then
        if val <= 0 then
          return ErrorCode.FAILED
        end
        actor:setCustomScale(val)
        actor:updateScale()
        return ret
      elseif atttype == self.CREATUREATTR.VIEW_DISTANCE then
        if val <= 0 then
          return ErrorCode.FAILED
        end
        actor:setViewDist(val)
        return ret
      elseif atttype == self.CREATUREATTR.BODY_LERP_SPEED then
        if val <= 0 then
          return ErrorCode.FAILED
        end
        actor:getBody():setBodyLerpSpeed(val)
        return ret
      elseif CurWorld then
        actor = CurWorld:getActorMgr():findMobByWID(objid)
        if actor and actor:getMobAttrib() then
          local attmob = actor:getMobAttrib()
          if atttype == self.CREATUREATTR.CUR_HUNGER then
            val = math.max(val, 0)
            attmob:setFood(val)
            return ret
          elseif atttype == self.CREATUREATTR.CUR_OXYGEN then
            val = math.max(val, 0)
            attmob:setOxygen(val)
            return ret
          elseif atttype == self.CREATUREATTR.ATK_MELEE then
            attmob:setAttackBaseLua(0, val)
            return ret
          elseif atttype == self.CREATUREATTR.ATK_REMOTE then
            attmob:setAttackBaseLua(1, val)
            return ret
          elseif atttype == self.CREATUREATTR.DEF_MELEE then
            attmob:setArmorBaseLua(0, val)
            return ret
          elseif atttype == self.CREATUREATTR.DEF_REMOTE then
            attmob:setArmorBaseLua(1, val)
            return ret
          elseif atttype == self.CREATUREATTR.ATK_PHYSICAL then
            attmob:setAttackPhysical(val)
            return ret
          elseif atttype == self.CREATUREATTR.ATK_MAGIC then
            attmob:setAttackElem(val)
            return ret
          elseif atttype == self.CREATUREATTR.DEF_PHYSICAL then
            attmob:setDefPhysical(val)
            return ret
          elseif atttype == self.CREATUREATTR.DEF_MAGIC then
            attmob:setDefElem(val)
            return ret
          end
        end
      end
    end
    return ErrorCode.FAILED
  end,
  GetMonsterDefName = function(self, actorid)
    if type(actorid) ~= "number" then
      return ErrorCode.FAILED
    end
    local mobdef = DefMgr:getMonsterDef(actorid)
    if mobdef then
      local name = mobdef.Name
      return ErrorCode.OK, name
    end
    return ErrorCode.FAILED
  end,
  GetMonsterDefDesc = function(self, actorid)
    if type(actorid) ~= "number" then
      return ErrorCode.FAILED
    end
    local mobdef = DefMgr:getMonsterDef(actorid)
    if mobdef then
      return ErrorCode.OK, mobdef.Desc
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
