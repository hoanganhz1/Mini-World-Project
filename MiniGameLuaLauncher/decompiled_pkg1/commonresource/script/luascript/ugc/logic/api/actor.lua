if not class then
  return
end
return class.define("ApiActor", {
  constructor = function(self)
    self.Mini = wrapper.stub
    self.ObjTypeTosGameActorType = {}
    for key, value in pairs(GameActorTypeToObjType) do
      local actortypes = self.ObjTypeTosGameActorType[value] or {}
      actortypes[key] = true
      self.ObjTypeTosGameActorType[value] = actortypes
    end
  end,
  isPlayer = function(self, objid)
    return self.Mini.actor.isPlayer(objid)
  end,
  isMob = function(self, objid)
    return self.Mini.actor.isMob(objid)
  end,
  getObjType = function(self, objid)
    local ret, gameobjtype = self.Mini.actor.getObjType(objid)
    if ret == ErrorCode.OK then
      local objtype = GameActorTypeToObjType[gameobjtype]
      if objtype then
        return ErrorCode.OK, objtype
      end
    end
    return ErrorCode.FAILED
  end,
  isInAir = function(self, objid)
    return self.Mini.actor.getFlying(objid)
  end,
  getPosition = function(self, objid)
    return self.Mini.actor.getPosition(objid)
  end,
  getPositionV2 = function(self, objid)
    local ret, x, y, z = self.Mini.actor.getPosition(objid)
    if ret == ErrorCode.OK then
      return ErrorCode.OK, {
        x = x,
        y = y,
        z = z
      }
    end
    return ret
  end,
  setPosition = function(self, objid, x, y, z)
    return self.Mini.actor.setPosition(objid, x, y, z)
  end,
  jump = function(self, objid)
    return self.Mini.actor.jumpOnce(objid)
  end,
  killSelf = function(self, objid)
    return self.Mini.actor.killSelf(objid)
  end,
  getCurPlaceDir = function(self, objid)
    return self.Mini.actor.getCurPlaceDir(objid)
  end,
  tryMoveToActor = function(self, self_objid, target_objid, speed)
    return self.Mini.actor.tryMoveToActor(self_objid, target_objid, speed)
  end,
  tryMoveToPos = function(self, objid, x, y, z, speed)
    return self.Mini.actor.tryMoveToPos(objid, x, y, z, speed)
  end,
  addBuff = function(self, objid, buffid, bufflv, customticks)
    return GameVM.Buff:addBuff(objid, buffid, bufflv, customticks)
  end,
  hasBuff = function(self, objid, buffid)
    return GameVM.Buff:hasBuff(objid, buffid, -1)
  end,
  removeBuff = function(self, objid, buffid)
    return GameVM.Buff:removeBuff(objid, buffid)
  end,
  clearAllBuff = function(self, objid)
    return GameVM.Buff:clearAllBuff(objid)
  end,
  clearAllBadBuff = function(self, objid)
    return GameVM.Buff:clearAllBadBuff(objid)
  end,
  getBuffList = function(self, objid)
    return GameVM.Buff:getBuffList(objid)
  end,
  getBuffLeftTick = function(self, objid, buffid)
    return GameVM.Buff:getBuffLeftTick(objid, buffid)
  end,
  addHP = function(self, objid, hp)
    return self.Mini.actor.addHP(objid, hp)
  end,
  getHP = function(self, objid)
    return self.Mini.actor.getHP(objid)
  end,
  getMaxHP = function(self, objid)
    return self.Mini.actor.getMaxHP(objid)
  end,
  addOxygen = function(self, objid, oxygen)
    return self.Mini.actor.addOxygen(objid, oxygen)
  end,
  getOxygen = function(self, objid)
    return self.Mini.actor.getOxygen(objid)
  end,
  addEnchant = function(self, objid, slot, enchantId, enchantLevel)
    return self.Mini.actor.addEnchant(objid, slot, enchantId, enchantLevel)
  end,
  removeEnchant = function(self, objid, slot, enchantId)
    return self.Mini.actor.removeEnchant(objid, slot, enchantId)
  end,
  findNearestBlock = function(self, objid, blockid, blockRange)
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.actor.findNearestBlock(objid, blockid, blockRange)
  end,
  setFaceYaw = function(self, objid, yaw)
    return self.Mini.actor.setFaceYaw(objid, yaw)
  end,
  getFaceYaw = function(self, objid)
    return self.Mini.actor.getFaceYaw(objid)
  end,
  turnFaceYaw = function(self, objid, offset)
    return self.Mini.actor.turnFaceYaw(objid, offset)
  end,
  setFacePitch = function(self, objid, pitch)
    return self.Mini.actor.setFacePitch(objid, pitch)
  end,
  getFacePitch = function(self, objid)
    return self.Mini.actor.getFacePitch(objid)
  end,
  turnFacePitch = function(self, objid, offset)
    return self.Mini.actor.turnFacePitch(objid, offset)
  end,
  playBodyEffect = function(self, objid, type)
    return self.Mini.actor.playBodyEffect(objid, type)
  end,
  stopBodyEffect = function(self, objid, type)
    return self.Mini.actor.stopBodyEffect(objid, type)
  end,
  playBodyEffectByFile = function(self, objid, filename, sync)
    return self.Mini.actor.playBodyEffectByFile(objid, filename, sync)
  end,
  stopBodyEffectByFile = function(self, objid, filename)
    return self.Mini.actor.stopBodyEffectByFile(objid, filename)
  end,
  playSound = function(self, objid, name, volume, pitch, flag)
    return self.Mini.actor.playSound(objid, name, volume, pitch, flag)
  end,
  playSoundSpecial = function(self, objid, name, type)
    return self.Mini.actor.playSoundSpecial(objid, name, type)
  end,
  clearActorWithId = function(self, actorid, bkill)
    actorid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "actor", actorid)
    return self.Mini.actor.clearActorWithId(actorid, bkill)
  end,
  setAttackType = function(self, objid, attacktype)
    return self.Mini.actor.setAttackType(objid, attacktype)
  end,
  setImmuneType = function(self, objid, immunetype, enable)
    return self.Mini.actor.setImmuneType(objid, immunetype, enable)
  end,
  mountActor = function(self, objid, mountobjid, posindex)
    return self.Mini.actor.mountActor(objid, mountobjid, posindex)
  end,
  setActionAttrState = function(self, objid, actionattr, switch)
    return self.Mini.actor.setActionAttrState(objid, actionattr, switch)
  end,
  getActionAttrState = function(self, objid, actionattr)
    return self.Mini.actor.getActionAttrState(objid, actionattr)
  end,
  tryNavigationToPos = function(self, objid, x, y, z, cancontrol, bshowtip)
    bshowtip = bshowtip or false
    return self.Mini.actor.tryNavigationToPos(objid, x, y, z, cancontrol, bshowtip)
  end,
  randomActorID = function(self)
    local ret, actorid = self.Mini.actor.randomActorID()
    if ret ~= ErrorCode.OK then
      return ErrorCode.FAILED
    end
    actorid = SSClassMainManager:TransfomCurrent2Origin(__modpacketid__, "actor", actorid)
    return ErrorCode.OK, actorid
  end,
  getRidingActorObjId = function(self, objid)
    return self.Mini.actor.getRidingActorObjId(objid)
  end,
  playBodyEffectById = function(self, objid, particleId, scale)
    return self.Mini.actor.playBodyEffectById(objid, particleId, scale)
  end,
  stopBodyEffectById = function(self, objid, particleId)
    return self.Mini.actor.stopBodyEffectById(objid, particleId)
  end,
  setBodyEffectScale = function(self, objid, particleId, scale)
    return self.Mini.actor.setBodyEffectScale(objid, particleId, scale)
  end,
  playSoundEffectById = function(self, objid, soundId, volume, pitch, isLoop)
    return self.Mini.actor.playSoundEffectById(objid, soundId, volume, pitch, isLoop)
  end,
  stopSoundEffectById = function(self, objid, soundId)
    return self.Mini.actor.stopSoundEffectById(objid, soundId)
  end,
  appendSpeed = function(self, objid, x, y, z)
    if self:isPlayer(objid) == ErrorCode.OK then
      return self.Mini.player.appendSpeed(objid, x, y, z)
    end
    return self.Mini.actor.appendSpeed(objid, x, y, z)
  end,
  setFaceDirection = function(self, objid, x, y, z)
    return self.Mini.actor.setFaceDirection(objid, x, y, z)
  end,
  getFaceDirection = function(self, objid)
    return self.Mini.actor.getFaceDirection(objid)
  end,
  calcDirectionByDirection = function(self, objid, x, y, z)
    return self.Mini.actor.calcDirectionByDirection(objid, x, y, z)
  end,
  calcDirectionByAngle = function(self, objid, yaw, pitch)
    return self.Mini.actor.calcDirectionByAngle(objid, yaw, pitch)
  end,
  calcDirectionByYawDirection = function(self, objid, x, y, z)
    return self.Mini.actor.calcDirectionByYawDirection(objid, x, y, z)
  end,
  calcDirectionByYawAngle = function(self, objid, yaw, pitch)
    return self.Mini.actor.calcDirectionByYawAngle(objid, yaw, pitch)
  end,
  getEyeHeight = function(self, objid)
    return self.Mini.actor.getEyeHeight(objid)
  end,
  getEyePosition = function(self, objid)
    return self.Mini.actor.getEyePosition(objid)
  end,
  getBodySize = function(self, objid)
    return self.Mini.actor.getBodySize(objid)
  end,
  playAct = function(self, objid, actid)
    if self:isPlayer(objid) == ErrorCode.OK then
      return self.Mini.player.playAct(objid, actid)
    end
    return self.Mini.actor.playAct(objid, actid)
  end,
  shownickname = function(self, objid, bshow)
    return self.Mini.actor.shownickname(objid, bshow)
  end,
  setnickname = function(self, objid, nickname)
    if not nickname then
      return ErrorCode.FAILED
    end
    return self.Mini.actor.setnickname(objid, nickname)
  end,
  getActorFacade = function(self, objid)
    return self.Mini.actor.getActorFacade(objid)
  end,
  changeCustomModel = function(self, objid, modleName)
    if modleName == nil or modleName == "" then
      return ErrorCode.FAILED
    end
    return self.Mini.actor.changeCustomModel(objid, modleName)
  end,
  recoverinitialModel = function(self, objid)
    return self.Mini.actor.recoverinitialModel(objid)
  end,
  randomFacadeID = function(self)
    local ret, actorid = self.Mini.actor.randomFacadeID()
    if ret ~= ErrorCode.OK then
      return ErrorCode.FAILED
    end
    return ErrorCode.OK, actorid
  end,
  playerHurt = function(self, objidA, objidB, hp, attackType)
    return self.Mini.actor.playerHurt(objidA, objidB, hp, attackType)
  end,
  actorHurt = function(self, objidA, objidB, hp, attackType)
    return self.Mini.actor.actorHurt(objidA, objidB, hp, attackType)
  end,
  playerHurtArea = function(self, objidA, areaid, hp, attackType)
    local _, players = GameVM.Trigger.Area:getAreaPlayersObjs(areaid)
    local _, creatures = GameVM.Trigger.Area:getAreaCreaturesObjs(areaid)
    if players then
      for _, objidB in ipairs(players) do
        self:playerHurt(objidA, objidB, hp, attackType)
      end
    end
    if creatures then
      for _, objidB in ipairs(creatures) do
        self:playerHurt(objidA, objidB, hp, attackType)
      end
    end
    return ErrorCode.OK
  end,
  actorHurtArea = function(self, objidA, areaid, hp, attackType)
    local _, players = GameVM.Trigger.Area:getAreaPlayersObjs(areaid)
    local _, creatures = GameVM.Trigger.Area:getAreaCreaturesObjs(areaid)
    if players then
      for _, objidB in ipairs(players) do
        self:actorHurt(objidA, objidB, hp, attackType)
      end
    end
    if creatures then
      for _, objidB in ipairs(creatures) do
        self:actorHurt(objidA, objidB, hp, attackType)
      end
    end
    return ErrorCode.OK
  end,
  ChangePlayerSkin = function(self, objid, uin)
    objid = tonumber(objid)
    uin = tonumber(uin)
    return self.Mini.actor.ChangePlayerSkin(objid, uin)
  end
}, class.Base)
