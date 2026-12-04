if not class then
  return
end
return class.define("SSBuff", {
  getActor = function(self, objid)
    local actor
    if type(objid) ~= "number" then
      return nil
    end
    if objid and 0 < objid then
      if objid < 4294967296 and WorldMgr and WorldMgr.getPlayerByUin then
        actor = WorldMgr:getPlayerByUin(objid)
        if actor then
          return actor
        end
      end
      local ActorMgr = CurWorld and CurWorld:getActorMgr()
      if ActorMgr then
        if objid < 4294967296 then
          actor = ActorMgr:findPlayerByUin(objid)
        else
          actor = ActorMgr:findMobByWID(objid)
        end
        actor = actor or ActorMgr:findActorByWID(objid)
      end
    end
    return actor
  end,
  getBuffInfo = function(self, objid, buffid)
    local actor = self:getActor(objid)
    if actor and actor.getLivingAttrib then
      local index = actor:getLivingAttrib():getBuffIndex(buffid)
      if index < 0 then
        return nil
      end
      return actor:getLivingAttrib():getBuffInfo(index)
    end
    return nil
  end,
  isCustomBuff = function(self, buffid)
    buffid = tonumber(buffid)
    if buffid and DefMgr and DefMgr.isCustomStatus and DefMgr:isCustomStatus(buffid) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  addBuff = function(self, objid, buffid, bufflv, customticks)
    bufflv = bufflv or 0
    customticks = customticks or -1
    if isTypeError("number", buffid, bufflv, customticks) then
      return ErrorCode.FAILED
    end
    local actor = self:getActor(objid)
    if actor then
      actor:getLivingAttrib():addBuff(buffid, bufflv, customticks)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  removeBuff = function(self, objid, buffid)
    if "number" ~= type(buffid) then
      return ErrorCode.FAILED
    end
    local actor = self:getActor(objid)
    if actor and actor.getLivingAttrib then
      actor:getLivingAttrib():removeBuff(buffid, false)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  clearAllBuff = function(self, objid)
    local actor = self:getActor(objid)
    if actor and actor.getLivingAttrib then
      actor:getLivingAttrib():clearBuff()
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  clearAllBadBuff = function(self, objid)
    local actor = self:getActor(objid)
    if actor and actor.getLivingAttrib then
      actor:getLivingAttrib():clearAllBadBuff()
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  hasBuff = function(self, objid, buffid, bufflv)
    bufflv = bufflv or -1
    if "number" ~= type(buffid) and "number" ~= type(bufflv) then
      return ErrorCode.FAILED
    end
    local actor = self:getActor(objid)
    if actor and actor.getLivingAttrib then
      local rt = actor:getLivingAttrib():hasBuff(buffid, bufflv)
      if rt then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getBuffList = function(self, objid)
    local actor = self:getActor(objid)
    if actor and actor.getLivingAttrib then
      local num = actor:getLivingAttrib():getBuffNum()
      local array = {}
      local arrnum = 0
      for index = 1, num do
        local buffinfo = actor:getLivingAttrib():getBuffInfo(index - 1)
        if buffinfo then
          arrnum = arrnum + 1
          array[arrnum] = buffinfo.buffid
        end
      end
      return ErrorCode.OK, arrnum, array
    end
    return ErrorCode.FAILED
  end,
  getBuffNumByBuffid = function(self, objid, buffid)
    if "number" ~= type(buffid) then
      return ErrorCode.FAILED
    end
    local actor = self:getActor(objid)
    if actor and actor.getLivingAttrib then
      local num = actor:getLivingAttrib():getBuffNumById(buffid)
      return ErrorCode.OK, num
    end
    return ErrorCode.FAILED
  end,
  getBuffIndex = function(self, objid, buffid)
    if "number" ~= type(buffid) then
      return ErrorCode.FAILED
    end
    local actor = self:getActor(objid)
    if actor and actor.getLivingAttrib then
      local index = actor:getLivingAttrib():getBuffIndex(buffid)
      index = index < 0 and index or index + 1
      return ErrorCode.OK, index
    end
    return ErrorCode.FAILED
  end,
  getBuffLeftTick = function(self, objid, buffid)
    if "number" ~= type(buffid) then
      return ErrorCode.FAILED
    end
    local buffinfo = self:getBuffInfo(objid, buffid)
    if buffinfo then
      return ErrorCode.OK, buffinfo.ticks
    end
    return ErrorCode.FAILED
  end,
  getBuffName = function(self, objid, buffid)
    if "number" ~= type(buffid) then
      return ErrorCode.FAILED
    end
    local buffinfo = self:getBuffInfo(objid, buffid)
    if buffinfo then
      local buffname = buffinfo.def.Name
      return ErrorCode.OK, buffname
    end
    return ErrorCode.FAILED
  end,
  GetBuffDefName = function(self, buffid)
    if "number" ~= type(buffid) then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getStatusDef(buffid)
    if def then
      return ErrorCode.OK, def.Name
    end
    return ErrorCode.FAILED, ""
  end,
  GetBuffDefDesc = function(self, buffid)
    if "number" ~= type(buffid) then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getStatusDef(buffid)
    if def then
      return ErrorCode.OK, def.Desc
    end
    return ErrorCode.FAILED, ""
  end
}, class.ServiceBase)
