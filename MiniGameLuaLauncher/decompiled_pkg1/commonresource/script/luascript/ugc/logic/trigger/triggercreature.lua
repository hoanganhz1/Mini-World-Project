if not class then
  return
end
class.define("TriggerCreature", {
  constructor = function(self)
    self.lastCreateCreatureId = nil
    self.lastCreateCreatureObjId = nil
  end,
  getAttribute = function(self, objid, attrtype)
    if not objid or objid == 0 then
      return
    end
    local ret, val = GameVM.Creature:getAttr(objid, attrtype)
    if ret == ErrorCode.OK then
      return val
    end
  end,
  setAttribute = function(self, objid, attrtype, value)
    if not objid or objid == 0 then
      return
    end
    GameVM.Creature:setAttr(objid, attrtype, value)
  end,
  getAttackType = function(self, attacktype)
    return attacktype
  end,
  getCreatureID = function(self, id)
    return id
  end,
  getCreatureInstanceID = function(self, objid)
    return objid
  end,
  getActorID = function(self, objid)
    local ret, actorid = GameVM.Creature:getActorID(objid)
    if ret == ErrorCode.OK then
      return actorid
    end
  end,
  getActorName = function(self, objid)
    local ret, name = GameVM.Creature:getActorName(objid)
    if ret == ErrorCode.OK then
      return name
    end
  end,
  getPosition = function(self, objid)
    local ret, x, y, z = GameVM.Actor:getPosition(objid)
    if ret == ErrorCode.OK then
      return {
        x = x,
        y = y,
        z = z
      }
    end
  end,
  getFaceYaw = function(self, objid)
    local ret, yaw = GameVM.Actor:getFaceYaw(objid)
    if ret == ErrorCode.OK then
      return yaw
    end
  end,
  checkIfCreatureInBoxArea = function(self, objid, startpos, dim)
    local ret, x, y, z = GameVM.Actor:getPosition(objid)
    if ret == ErrorCode.FAILED then
      return false
    end
    local minx = dim.x > 0 and startpos.x or startpos.x + dim.x
    local miny = 0 < dim.y and startpos.y or startpos.y + dim.y
    local minz = 0 < dim.z and startpos.z or startpos.z + dim.z
    local maxx = dim.x > 0 and startpos.x + dim.x or startpos.x
    local maxy = 0 < dim.y and startpos.y + dim.y or startpos.y
    local maxz = 0 < dim.z and startpos.z + dim.z or startpos.z
    if x >= minx and x <= maxx and y >= miny and y <= maxy and z >= minz and z <= maxz then
      return true
    end
    return false
  end,
  getCreatureTeam = function(self, teamid)
    return teamid
  end,
  getGroupIdx = function(self, groupidx)
    return groupidx
  end,
  createActor = function(self, pos, num, actorid, teamid)
    if not pos or not actorid then
      return false
    end
    num = num or 1
    local ret, objid = GameVM.World:spawnCreature(pos.x, pos.y, pos.z, actorid, num)
    if ret == ErrorCode.OK then
      self.lastCreateCreatureId = actorid
      self.lastCreateCreatureObjId = objid[#objid]
      GameVM.Creature:setTeam(objid, teamid)
    end
  end,
  killActor = function(self, objid)
    return GameVM.Actor:killSelf(objid)
  end,
  removeActor = function(self, objid)
    return GameVM.World:despawnActor(objid)
  end,
  killActorsWithId = function(self, actorid)
    return GameVM.Actor:clearActorWithId(actorid, true)
  end,
  removeActorsWithId = function(self, actorid)
    return GameVM.Actor:clearActorWithId(actorid)
  end,
  setAttackType = function(self, objid, attacktype)
    return GameVM.Actor:setAttackType(objid, attacktype)
  end,
  setImmuneAttackType = function(self, objid, immunetype)
    return GameVM.Actor:setImmuneType(objid, immunetype, true)
  end,
  removeImmuneAttackType = function(self, objid, immunetype)
    return GameVM.Actor:setImmuneType(objid, immunetype, false)
  end,
  setSettingAttStatus = function(self, objid, attrtype, bopen)
    if not attrtype then
      return
    end
    return GameVM.Actor:setActionAttrState(objid, attrtype, bopen)
  end,
  getActionAttrStatus = function(self, objid, attrtype)
    if not attrtype then
      return
    end
    local ret, toggle = GameVM.Actor:getActionAttrState(objid, attrtype)
    if ret == ErrorCode.OK then
      return toggle
    end
  end,
  playBodyEffect = function(self, objid, attrtype)
    GameVM.Actor:playBodyEffect(objid, attrtype)
  end,
  setFaceYaw = function(self, objid, yaw)
    GameVM.Actor:setFaceYaw(objid, yaw)
  end,
  setPosition = function(self, objid, pos)
    if not objid or not pos then
      return
    end
    GameVM.Actor:setPosition(objid, pos.x, pos.y + 1, pos.z)
  end,
  getTeam = function(self, objid)
    local ret, teamid = GameVM.Creature:getTeam(objid)
    if ret == ErrorCode.OK then
      return teamid
    end
    return -1
  end,
  randomActorID = function(self)
    local ret, actorid = GameVM.Actor:randomActorID()
    if ret == ErrorCode.OK then
      return actorid
    end
    return 0
  end,
  tryMoveToPos = function(self, objid, pos)
    GameVM.Actor:tryMoveToPos(objid, pos.x, pos.y, pos.z)
  end,
  playBodyEffectById = function(self, objid, particleId, scale)
    GameVM.Trigger:setLastCreateEffectId(particleId)
    return GameVM.Actor:playBodyEffectById(objid, particleId, scale)
  end,
  stopBodyEffectById = function(self, objid, particleId)
    return GameVM.Actor:stopBodyEffectById(objid, particleId)
  end,
  setBodyEffectScale = function(self, objid, particleId, scale)
    return GameVM.Player:setBodyEffectScale(objid, particleId, scale)
  end,
  playSoundEffectById = function(self, objid, soundId, volume, pitch, isLoop)
    return GameVM.Actor:playSoundEffectById(objid, soundId, volume, pitch, isLoop)
  end,
  stopSoundEffectById = function(self, objid, soundId)
    return GameVM.Actor:stopSoundEffectById(objid, soundId)
  end,
  playAct = function(self, objid, actid)
    actid = tonumber(actid)
    return GameVM.Creature:playAct(objid, actid) == ErrorCode.OK
  end,
  getLastCreateCreatureId = function(self)
    return self.lastCreateCreatureId
  end,
  getLastCreateCreatureObjId = function(self)
    return self.lastCreateCreatureObjId
  end,
  setTeam = function(self, objid, teamid)
    return GameVM.Creature:setTeam(objid, teamid)
  end,
  replaceActor = function(self, objid, actorid, hp)
    return GameVM.Creature:replaceActor(objid, actorid, hp)
  end,
  GetMonsterDefName = function(self, blockid)
    local ret, name = GameVM.Creature:GetMonsterDefName(blockid)
    if ret == ErrorCode.OK then
      return name
    end
    return ""
  end,
  GetMonsterDefDesc = function(self, blockid)
    local ret, desc = GameVM.Creature:GetMonsterDefDesc(blockid)
    if ret == ErrorCode.OK then
      return desc
    end
    return ""
  end
}, class.Base)
class.define("TriggerCreatureVar", {
  constructor = function(self, objid, attr)
    self.objid = objid
    self.attr = attr
  end,
  AttrData = {
    get = function(self)
      if self.objid and self.attr then
        return GameVM.Trigger.Creature:getAttribute(self.objid, self.attr)
      end
    end,
    set = function(self, val)
      if self.objid and self.attr then
        GameVM.Trigger.Creature:setAttribute(self.objid, self.attr, val)
      end
    end
  }
}, class.TriggerActor)
