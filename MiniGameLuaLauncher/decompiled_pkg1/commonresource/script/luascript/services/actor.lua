if not class then
  return
end

local function ActorComponentCallModule(pActor, componentName, functionName, ...)
  if not pActor then
    print(functionName .. " ActorComponentCallModule pActor null")
    return
  end
  if pActor[functionName] then
    local method = pActor[functionName]
    local ret = {
      method(pActor, ...)
    }
    return unpack(ret)
  else
    local compBase = pActor:GetComponentByName(componentName)
    if compBase then
      local comp = tolua.cast(compBase, componentName)
      if comp and comp[functionName] then
        local method = comp[functionName]
        local ret = {
          method(comp, ...)
        }
        return unpack(ret)
      end
    end
  end
  print(functionName .. "can not find. ActorComponentCallModule failed")
end

return class.define("SSActor", {
  constructor = function(self)
    self.actorlist = {}
    self.facadeList = {}
  end,
  getActorByObjid = function(self, objid, bCheckPlayerOrMob)
    objid = tonumber(objid)
    local actor
    if objid then
      if objid == 0 then
        actor = CurMainPlayer
      else
        if bCheckPlayerOrMob and objid < 4294967296 and WorldMgr and WorldMgr.getPlayerByUin then
          actor = WorldMgr:getPlayerByUin(objid)
          if actor then
            return ErrorCode.OK, actor
          end
        end
        if CurWorld then
          if bCheckPlayerOrMob then
            if objid < 4294967296 then
              actor = CurWorld:getActorMgr():findPlayerByUin(objid)
            else
              actor = CurWorld:getActorMgr():findMobByWID(objid)
            end
            if actor then
              return ErrorCode.OK, actor
            end
          end
          actor = CurWorld:getActorMgr():findActorByWID(objid)
        end
      end
    end
    if actor then
      return ErrorCode.OK, actor
    else
      return ErrorCode.FAILED
    end
  end,
  isPlayer = function(self, objid)
    objid = objid and tonumber(objid)
    if objid and objid < 4294967296 then
      local player
      if WorldMgr and WorldMgr.getPlayerByUin then
        player = WorldMgr:getPlayerByUin(objid)
      elseif CurWorld and CurWorld:getActorMgr() then
        player = CurWorld:getActorMgr():findPlayerByUin(objid)
      end
      if player then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  isMob = function(self, objid)
    objid = objid and tonumber(objid)
    if objid and 4294967296 < objid and CurWorld then
      local actor = CurWorld:getActorMgr():findMobByWID(objid)
      if actor then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getObjType = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local objtype = actor:getObjType()
      return ErrorCode.OK, objtype
    end
    return ErrorCode.FAILED
  end,
  getPosition = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local x, y, z = actor:getPosition(0, 0, 0)
      x = x * 0.01
      y = y * 0.01
      z = z * 0.01
      return ErrorCode.OK, x, y, z
    end
    return ErrorCode.FAILED
  end,
  setPosition = function(self, objid, x, y, z)
    if isTypeError("number", x, y, z) then
      return ErrorCode.FAILED
    end
    x = x and x * 100
    y = y and y * 100
    z = z and z * 100
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      if not (x and y) or not z then
        local srcx, srcy, srcz = actor:getPosition(0, 0, 0)
        x = x or srcx
        y = y or srcy
        z = z or srcz
      end
      actor:setPosition(x, y, z)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  jumpOnce = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      actor:jumpOnce()
      actor:syncJump()
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  killSelf = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      actor:kill()
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getFlying = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local fly = actor:getFlying()
      if fly then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getCurPlaceDir = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local dir = actor:getCurPlaceDir()
      return ErrorCode.OK, dir
    end
    return ErrorCode.FAILED
  end,
  tryMoveToActor = function(self, objid, target_objid, speed)
    if isTypeError("number", target_objid, speed) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor and target_objid and speed then
      actor:tryMoveToActor(target_objid, speed)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  tryMoveToPos = function(self, objid, x, y, z, speed)
    speed = speed or 1
    if isTypeError("number", x, y, z, speed) then
      return ErrorCode.FAILED
    end
    x = x * 100
    y = y * 100
    z = z * 100
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      actor:tryMoveToPos(x, y, z, speed)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  addHP = function(self, objid, hp)
    if isTypeError("number", hp) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor and actor.getLivingAttrib and hp then
      actor:getLivingAttrib():addHP(hp)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getHP = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor and actor.getLivingAttrib then
      local value = actor:getLivingAttrib():getHP()
      return ErrorCode.OK, value
    end
    return ErrorCode.FAILED
  end,
  getMaxHP = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor and actor.getLivingAttrib then
      local value = actor:getLivingAttrib():getMaxHP()
      return ErrorCode.OK, value
    end
    return ErrorCode.FAILED
  end,
  addOxygen = function(self, objid, oxygen)
    if isTypeError("number", oxygen) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor and actor.getLivingAttrib then
      actor:getLivingAttrib():addOxygen(oxygen)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getOxygen = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor and actor.getLivingAttrib then
      local value = actor:getLivingAttrib():getOxygen()
      return ErrorCode.OK, value
    end
    return ErrorCode.FAILED
  end,
  addEnchant = function(self, objid, slot, enchantId, enchantLevel)
    if isTypeError("number", slot, enchantId, enchantLevel) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor and actor.getLivingAttrib then
      local ret = actor:getLivingAttrib():addEnchant(slot, enchantId, enchantLevel)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  removeEnchant = function(self, objid, slot, enchantId)
    if isTypeError("number", slot, enchantId) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor and actor.getLivingAttrib then
      local ret = actor:getLivingAttrib():removeEnchant(slot, enchantId)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  findNearestBlock = function(self, objid, blockid, blockRange)
    if isTypeError("number", blockid, blockRange) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local ret, x, y, z = ActorComponentCallModule(actor, "FindComponent", "findNearestBlock", 0, 0, 0, blockid, blockRange)
      if ret then
        x = x / 100
        y = y / 100
        z = z / 100
        return ErrorCode.OK, x, y, z
      end
    end
    return ErrorCode.FAILED
  end,
  setFaceYaw = function(self, objid, yaw)
    if isTypeError("number", yaw) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      actor:setFaceYaw(yaw, true)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getFaceYaw = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local yaw = actor:getFaceYaw()
      return ErrorCode.OK, yaw
    end
    return ErrorCode.FAILED
  end,
  turnFaceYaw = function(self, objid, offset)
    if isTypeError("number", offset) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local yaw = actor:getFaceYaw()
      yaw = yaw + offset
      actor:setFaceYaw(yaw, true)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setFacePitch = function(self, objid, pitch)
    if isTypeError("number", pitch) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      actor:setFacePitch(pitch)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getFacePitch = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local pitch = actor:getFacePitch()
      return ErrorCode.OK, pitch
    end
    return ErrorCode.FAILED
  end,
  turnFacePitch = function(self, objid, offset)
    if isTypeError("number", offset) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local pitch = actor:getFacePitch()
      pitch = pitch + offset
      actor:setFacePitch(pitch)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  playBodyEffect = function(self, objid, type)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      ActorComponentCallModule(actor, "EffectComponent", "playBodyEffect", type)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  stopBodyEffect = function(self, objid, type)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      ActorComponentCallModule(actor, "EffectComponent", "stopBodyEffect", type)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  playBodyEffectByFile = function(self, objid, filename, sync)
    filename = filename and tostring(filename)
    if type(filename) ~= "string" then
      return ErrorCode.FAILED
    end
    if sync == nil then
      sync = true or sync
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      ActorComponentCallModule(actor, "EffectComponent", "playBodyEffectByName", filename, sync)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  stopBodyEffectByFile = function(self, objid, filename)
    filename = filename and tostring(filename)
    if type(filename) ~= "string" then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      ActorComponentCallModule(actor, "EffectComponent", "stopBodyEffectForTrigger", filename, true)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  playBodyEffectById = function(self, objid, particleId, scale)
    scale = scale or 1
    if isTypeError("number", particleId, scale) then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getParticleDef(particleId)
    if def then
      local name = def.EffectName
      local rt, actor = self:getActorByObjid(objid)
      if actor then
        ActorComponentCallModule(actor, "EffectComponent", "playBodyEffectForTrigger", name, scale, true)
        return ErrorCode.OK
      end
      return ErrorCode.FAILED
    end
  end,
  stopBodyEffectById = function(self, objid, particleId)
    if isTypeError("number", particleId) then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getParticleDef(particleId)
    if def then
      local name = def.EffectName
      return self:stopBodyEffectByFile(objid, name)
    end
  end,
  setBodyEffectScale = function(self, objid, particleId, scale)
    if isTypeError("number", particleId, scale) then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getParticleDef(particleId)
    if def then
      local name = def.EffectName
      local rt, actor = self:getActorByObjid(objid)
      if actor then
        if scale <= 0 then
          scale = 1
        elseif 5 < scale then
          scale = 5
        end
        ActorComponentCallModule(actor, "EffectComponent", "setBodyEffectScale", name, scale)
        return ErrorCode.OK
      end
      return ErrorCode.FAILED
    end
  end,
  getSoundEffectById = function(self, soundId)
    if not soundId then
      return ErrorCode.FAILED
    end
    if type(soundId) == "string" and string.sub(soundId, 1, 2) == "s_" then
      return ErrorCode.OK, soundId
    end
    if DefMgr and DefMgr.getSoundDef then
      local soundDef = DefMgr:getSoundDef(soundId)
      if soundDef then
        local path = soundDef.SoundPath
        local name = string.gsub(path, "/", ".")
        return ErrorCode.OK, name
      end
    end
    if soundId < 0 then
      local path = g_audio_root .. math.abs(soundId)
      return ErrorCode.OK, path
    end
    return ErrorCode.FAILED
  end,
  getSoundEffectNameAndDurationById = function(self, soundId)
    if not soundId then
      return ErrorCode.FAILED
    end
    if type(soundId) == "string" and string.sub(soundId, 1, 2) == "s_" then
      return ErrorCode.OK, soundId, 0
    end
    if DefMgr and DefMgr.getSoundDef then
      local soundDef = DefMgr:getSoundDef(soundId)
      if soundDef then
        local path = soundDef.SoundPath
        local duration = soundDef.Duration
        local name = string.gsub(path, "/", ".")
        return ErrorCode.OK, name, duration
      end
    end
    if soundId < 0 then
      local path = g_audio_root .. math.abs(soundId)
      return ErrorCode.OK, path, 0
    end
    return ErrorCode.FAILED
  end,
  playSoundEffectById = function(self, objid, soundId, volume, pitch, isLoop)
    local ret, actor = self:getActorByObjid(objid)
    local ret, fname, duration = self:getSoundEffectNameAndDurationById(soundId)
    if actor and fname then
      pitch = pitch or 1
      volume = tonumber(volume) * 0.01
      if type(soundId) == "string" and string.sub(soundId, 1, 2) == "s_" or soundId < 0 then
        if CurWorld and CurWorld.getEffectMgr then
          local longSound = LongSound()
          longSound.objid = objid
          longSound.type = SOUND_TYPE_OGG
          longSound.worldId = CurWorld:getCurMapID()
          longSound.pitch = pitch
          longSound.volume = volume
          longSound.isLoop = isLoop
          longSound.duration = duration
          longSound:setPath(fname)
          CurWorld:getEffectMgr():playLongSound3D(longSound)
        else
          return ErrorCode.FAILED
        end
      else
        ActorComponentCallModule(actor, "SoundComponent", "playSoundByTrigger", fname, volume, pitch, isLoop)
      end
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  stopSoundEffectById = function(self, objid, soundId)
    local ret, actor = self:getActorByObjid(objid)
    local ret, fname = self:getSoundEffectById(soundId)
    if objid and soundId then
      if type(soundId) == "string" and string.sub(soundId, 1, 2) == "s_" or soundId < 0 then
        if CurWorld and CurWorld.getEffectMgr then
          CurWorld:getEffectMgr():stopLongSound3D(objid, fname)
        else
          return ErrorCode.FAILED
        end
      else
        ActorComponentCallModule(actor, "SoundComponent", "stopSoundByTrigger", fname)
      end
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  playSound = function(self, objid, name, volume, pitch, flag)
    volume = volume or 1
    pitch = pitch or 1
    flag = flag or 3
    local rt, actor = self:getActorByObjid(objid)
    if actor and name then
      ActorComponentCallModule(actor, "SoundComponent", "playSound", name, volume, pitch, flag)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  playSoundSpecial = function(self, objid, name, type)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      ActorComponentCallModule(actor, "SoundComponent", "playSound", name, type)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  addModAttrib = function(self, objid, attrtype, v)
    if isTypeError("number", attrtype, v) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor and actor.getLivingAttrib then
      local attr = actor:getLivingAttrib()
      if attr then
        attr:addModAttrib(attrtype, v)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getModAttrib = function(self, objid, attrtype)
    if isTypeError("number", attrtype) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor and actor.getLivingAttrib then
      local attr = actor:getLivingAttrib()
      if attr then
        local value = attr:getModAttrib(attrtype)
        return ErrorCode.OK, value
      end
    end
    return ErrorCode.FAILED
  end,
  clearActorWithId = function(self, actorid, bkill)
    if CurWorld and CurWorld:getActorMgr() then
      bkill = bkill or false
      CurWorld:getActorMgr():clearActorsWithId(actorid, bkill)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setTeam = function(self, objid, teamid)
    teamid = tonumber(teamid) or -1
    if teamid and (teamid < 0 or 7 <= teamid) then
      return ErrorCode.FAILED
    end
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED
    end
    local ret, actor = self:getActorByObjid(objid)
    if ret == ErrorCode.OK and self:isMob(objid) == ErrorCode.OK and teamid then
      actor:setTeam(teamid)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getTeam = function(self, objid)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED
    end
    local ret, actor = self:getActorByObjid(objid)
    if ret == ErrorCode.OK and self:isMob(objid) == ErrorCode.OK then
      return ErrorCode.OK, actor:getTeam()
    end
    return ErrorCode.FAILED
  end,
  setAttackType = function(self, objid, attacktype)
    if type(attacktype) ~= "number" then
      return ErrorCode.FAILED
    end
    local ret, actor = self:getActorByObjid(objid)
    if ret == ErrorCode.OK and actor and attacktype then
      local att = actor:getAttrib()
      if att then
        att:setAttackType(attacktype)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setImmuneType = function(self, objid, immunetype, isadd)
    local ret, actor = self:getActorByObjid(objid)
    if ret == ErrorCode.OK and actor and immunetype and isadd ~= nil then
      local att = actor:getAttrib()
      if att then
        att:setImmuneType(immunetype, isadd)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  mountActor = function(self, objid, mountobjid, posindex)
    local rt, actor = self:getActorByObjid(objid)
    if actor and mountobjid and posindex and ActorComponentCallModule(actor, "RiddenComponent", "mountActor", mountobjid, posindex) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setActionAttrState = function(self, objid, actionattr, switch)
    if switch == nil then
      return ErrorCode.FAILED
    end
    local ret, actor = self:getActorByObjid(objid)
    if ret == ErrorCode.OK and actor and actionattr then
      local tdata = {}
      tdata[1] = "mobattr"
      tdata[2] = {
        id = objid,
        attr = actionattr,
        switch = switch
      }
      ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.TRIGGERSTATEATTR, tdata)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getActionAttrState = function(self, objid, actionattr)
    local ret, actor = self:getActorByObjid(objid)
    if ret == ErrorCode.OK and actor and actionattr then
      local switch = ActorComponentCallModule(actor, "ActionAttrStateComponent", "checkActionAttrState", actionattr)
      return ErrorCode.OK, switch
    end
    return ErrorCode.FAILED
  end,
  tryNavigationToPos = function(self, objid, x, y, z, cancontrol, bshowtip)
    if isTypeError("number", x, y, z) then
      return ErrorCode.FAILED
    end
    x = x * 100 + 50
    y = y * 100
    z = z * 100 + 50
    bshowtip = bshowtip or false
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      actor:tryMoveTo(x, y, z, 1, cancontrol, true, bshowtip)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getItemId = function(self, objid)
    local ret, actor = self:getActorByObjid(objid)
    if ret == ErrorCode.OK and actor then
      return ErrorCode.OK, actor:GetItemId()
    end
    return ErrorCode.FAILED
  end,
  getDropItemNum = function(self, objid)
    local ret, actor = self:getActorByObjid(objid)
    if ret == ErrorCode.OK and actor then
      return ErrorCode.OK, ActorComponentCallModule(actor, "DropItemComponent", "getDropItemNum")
    end
    return ErrorCode.FAILED
  end,
  randomActorID = function(self)
    if #self.actorlist == 0 then
      local num = DefMgr:getMonsterDefNum()
      for i = 1, num do
        local def = DefMgr:getMonsterDefByIndex(i - 1)
        if def and 1 <= def.TriggerType and def.TriggerType <= 4 then
          table.insert(self.actorlist, def.ID)
        end
      end
    end
    local size = #self.actorlist
    if 0 < size then
      local ss = tostring(os.time() + math.random(90000)):reverse():sub(1, 6)
      math.randomseed(tonumber(ss))
      local idx = math.random(size)
      local actorid = self.actorlist[idx]
      return ErrorCode.OK, actorid
    end
    return ErrorCode.FAILED
  end,
  getRidingActorObjId = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      return ErrorCode.OK, ActorComponentCallModule(actor, "RiddenComponent", "getRidingActorObjId")
    end
    return ErrorCode.FAILED
  end,
  appendSpeed = function(self, objid, vx, vy, vz)
    if isTypeError("number", vx, vy, vz) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      vx = vx * 100
      vy = vy * 100
      vz = vz * 100
      actor:setMotionChange(vx, vy, vz, true)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setFaceDirection = function(self, objid, vx, vy, vz)
    if isTypeError("number", vx, vy, vz) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      actor:setFaceDir(vx, vy, vz)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getFaceDirection = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local dirx, diry, dirz = actor:getFaceDir(0, 0, 0)
      return ErrorCode.OK, dirx, diry, dirz
    end
    return ErrorCode.FAILED
  end,
  calcDirectionByDirection = function(self, objid, vx, vy, vz)
    if isTypeError("number", vx, vy, vz) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local localmotion = actor:getLocoMotion()
      if localmotion then
        local ret, dirx, diry, dirz = localmotion:getWorldDirectionByDir(vx, vy, vz)
        if ret then
          return ErrorCode.OK, {
            x = dirx,
            y = diry,
            z = dirz
          }
        end
      end
    end
    return ErrorCode.FAILED
  end,
  calcDirectionByAngle = function(self, objid, yaw, pitch)
    if isTypeError("number", yaw, pitch) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local localmotion = actor:getLocoMotion()
      if localmotion then
        local ret, dirx, diry, dirz = localmotion:getWorldDirectionByAngle(yaw, pitch, 0, 0, 0)
        if ret then
          return ErrorCode.OK, {
            x = dirx,
            y = diry,
            z = dirz
          }
        end
      end
    end
    return ErrorCode.FAILED
  end,
  calcDirectionByYawDirection = function(self, objid, vx, vy, vz)
    if isTypeError("number", vx, vy, vz) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local localmotion = actor:getLocoMotion()
      if localmotion then
        local ret, dirx, diry, dirz = localmotion:getWorldDirectionByYawDir(vx, vy, vz)
        if ret then
          return ErrorCode.OK, {
            x = dirx,
            y = diry,
            z = dirz
          }
        end
      end
    end
    return ErrorCode.FAILED
  end,
  calcDirectionByYawAngle = function(self, objid, yaw, pitch)
    if isTypeError("number", yaw, pitch) then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local localmotion = actor:getLocoMotion()
      if localmotion then
        local ret, dirx, diry, dirz = localmotion:getWorldDirectionByYawAngle(yaw, pitch, 0, 0, 0)
        if ret then
          return ErrorCode.OK, {
            x = dirx,
            y = diry,
            z = dirz
          }
        end
      end
    end
    return ErrorCode.FAILED
  end,
  getEyeHeight = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local height = actor:getEyeHeight()
      height = height * 0.01
      return ErrorCode.OK, height
    end
    return ErrorCode.FAILED
  end,
  getEyePosition = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local x, y, z = actor:getPosition(0, 0, 0)
      local vx, vy, vz = actor:getFaceDir(0, 0, 0)
      local w, h = actor:getBodySize(0, 0)
      local height = actor:getEyeHeight()
      local ratio = 1 / math.sqrt(vx * vx + vz * vz) * w
      vx = vx * ratio
      vz = vz * ratio
      x = (x + vx) * 0.01
      y = (y + height) * 0.01
      z = (z + vz) * 0.01
      return ErrorCode.OK, x, y, z
    end
    return ErrorCode.FAILED
  end,
  getBodySize = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local w, h = actor:getBodySize(0, 0)
      w = w * 0.01
      h = h * 0.01
      return ErrorCode.OK, w, h
    end
    return ErrorCode.FAILED
  end,
  playAct = function(self, objid, actid)
    if isTypeError("number", actid) then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getTriggerActDef(actid)
    if def then
      local rt, actor = self:getActorByObjid(objid)
      if actor and actor.playActForTrigger and actor:playActForTrigger(actid) then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  shownickname = function(self, objid, bshow)
    bshow = bshow or false
    local ret, actor = self:getActorByObjid(objid)
    if actor then
      local tdata = {targetid = objid, show = bshow}
      local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.ACTOR_SHOW_NAME, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setnickname = function(self, objid, nickname)
    if type(nickname) ~= "string" then
      return ErrorCode.FAILED
    end
    local ret, actor = self:getActorByObjid(objid)
    if actor and nickname then
      local tdata = {targetid = objid, name = nickname}
      local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.ACTOR_SET_NAME, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getActorFacade = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local facade = ActorComponentCallModule(actor, "ClientActorFuncWrapper", "getActorFacade")
      return ErrorCode.OK, facade
    end
    return ErrorCode.FAILED
  end,
  changeCustomModel = function(self, objid, modleName)
    modleName = tostring(modleName)
    if type(modleName) ~= "string" or modleName == "" then
      return ErrorCode.FAILED
    end
    local rt, actor = self:getActorByObjid(objid)
    if actor then
      local unlock = SSMgrShopModel and SSMgrShopModel:checkModelUnlockInMap(modleName) or false
      if not unlock then
        return ErrorCode.FAILED
      end
      local ix = string.find(modleName, "_")
      if not ix then
        return ErrorCode.FAILED
      end
      local typename = string.sub(modleName, 1, ix - 1)
      local typeID = tonumber(string.sub(modleName, ix + 1))
      if typename == "mob" then
        local mobdef = DefMgr:getMonsterDef(typeID)
        if not mobdef or mobdef.ID ~= typeID then
          return ErrorCode.FAILED
        end
        local horseDef = DefMgr:getHorseDef(typeID)
        if horseDef == nil and mobdef.ScriptDisable == 1 then
          return ErrorCode.FAILED
        end
      elseif typename == "item" or typename == "block" then
        local def = DefMgr:getItemDef(typeID)
        if not def or def.ScriptMasking and def.ScriptMasking == 1 then
          return ErrorCode.FAILED
        end
      elseif typename == "playerskin" then
        local rt, actor2 = self:getActorByObjid(typeID)
        if not actor2 then
          return ErrorCode.FAILED
        end
      end
      if ChangeModelManager and ChangeModelManager:changeCustomModel(objid, modleName) then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  recoverinitialModel = function(self, objid)
    local rt, actor = self:getActorByObjid(objid)
    if actor and ChangeModelManager and ChangeModelManager:recoverinitialModel(objid) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  randomFacadeID = function(self)
    if #self.facadeList == 0 then
      self:OrganizeFacadeList()
    end
    local size = #self.facadeList
    if 0 < size then
      local ss = tostring(os.time() + math.random(90000)):reverse():sub(1, 6)
      math.randomseed(tonumber(ss))
      local idx = math.random(size)
      local actorid = self.facadeList[idx]
      print("randomFacadeID", actorid)
      return ErrorCode.OK, actorid
    end
    return ErrorCode.FAILED
  end,
  OrganizeFacadeList = function(self)
    self.facadeList = {}
    local num = MonsterCsv:getNum()
    for i = 1, num do
      local def = MonsterCsv:getByIndex(i - 1)
      if def and def.Model ~= "" and def.CopyID == 0 and def.ScriptDisable ~= 1 then
        local flag = false
        if def.TriggerType == 1 then
          flag = true
        elseif def.TriggerType == 2 then
          flag = true
        elseif def.TriggerType == 3 or def.TriggerType == 5 then
          flag = true
        elseif def.TriggerType == 4 and def.ID ~= 3122 then
          flag = true
        end
        if flag then
          table.insert(self.facadeList, "mob_" .. def.ID)
        end
      end
    end
    local num = DefMgr:getRoleDefNum()
    local model = math.floor(num / 3)
    for i = 1, model do
      local def = DefMgr:getRoleDef(i, 0)
      if def and AccountManager:getAccountData():getGenuisLv(def.Model) > -1 then
        table.insert(self.facadeList, "role_" .. def.Model)
      end
    end
    local num = RoleSkinCsv:getNum()
    for i = 1, num do
      local skinDef = RoleSkinCsv:getByIndex(i - 1)
      if skinDef and AccountManager:getAccountData():getSkinTime(skinDef.ID) == -1 then
        table.insert(self.facadeList, "skin_" .. skinDef.ID)
      end
    end
    local icount = ChangeModelManager and ChangeModelManager:getAvatorCount() or ResourceCenter:getMapAcatorCount()
    for i = 1, icount do
      local json = ChangeModelManager and ChangeModelManager:getAvatorData(i - 1) or ResourceCenter:getAvatorData(i - 1)
      if json ~= "" then
        local data = json2table(json)
        table.insert(self.facadeList, "avator_" .. data.id)
      end
    end
    local _tab = LoadResourceLibModel(RES_MODEL_CLASS)
    for index, model in ipairs(_tab) do
      table.insert(self.facadeList, model.id)
    end
    _tab = LoadResourceLibModel(MAP_MODEL_CLASS)
    for index, model in ipairs(_tab) do
      table.insert(self.facadeList, model.id)
    end
    _tab = LoadResourceLibModel_UGC()
    for index, model in ipairs(_tab) do
      table.insert(self.facadeList, model.id)
    end
    local num = ItemDefCsv:getNum()
    for i = 1, num do
      local def = ItemDefCsv:get(i - 1)
      if def and def.ScriptMasking and def.ScriptMasking ~= 1 then
        if 1 <= def.TriggerType and def.TriggerType <= 4 and def.CopyID == 0 and def.MeshType ~= 0 then
          if ChangeModelManager:hasMeshBlock(def.ID) then
            local flag = false
            if def.TriggerType == 1 then
              flag = true
            elseif def.TriggerType == 2 then
              flag = true
            elseif def.TriggerType == 3 then
              flag = true
            elseif def.TriggerType == 4 then
              flag = true
            end
            if flag then
              table.insert(self.facadeList, "block_" .. def.ID)
            end
          end
        elseif def.TriggerType >= 6 and def.TriggerType <= 12 and def.ID ~= 12781 and def.Model and def.Model ~= "" and def.CopyID == 0 then
          local flag = false
          if def.TriggerType == 8 then
            flag = true
          elseif def.TriggerType == 10 then
            flag = true
          elseif def.TriggerType == 12 then
            flag = true
          elseif def.TriggerType == 6 or def.TriggerType == 7 or def.TriggerType == 9 then
            flag = true
          end
          if flag then
            table.insert(self.facadeList, "item_" .. def.ID)
          end
        end
      end
    end
  end,
  playerHurt = function(self, objidA, objidB, hp, attackType)
    hp = tonumber(hp)
    if type(hp) ~= "number" then
      return ErrorCode.FAILED
    end
    if objidA == nil or objidB == nil then
      return ErrorCode.FAILED
    end
    local retA, actorA = self:getActorByObjid(objidA)
    local retB, actorB = self:getActorByObjid(objidB)
    if actorA and actorB and 0 < hp and self:isPlayer(objidA) == ErrorCode.OK then
      attackType = attackType or ATTACK_FIXED
      local ret = ActorComponentCallModule(actorB, "AttackedComponent", "attackedFromType", attackType, hp, actorA, true)
      if ret then
        return ret and ErrorCode.OK or ErrorCode.FAILED
      else
        return ActorComponentCallModule(actorB, "AttackedComponent", "attackedFromType_Base", attackType, hp, actorA, true) and ErrorCode.OK or ErrorCode.FAILED
      end
    end
    return ErrorCode.FAILED
  end,
  actorHurt = function(self, objidA, objidB, hp, attackType)
    hp = tonumber(hp)
    if type(hp) ~= "number" then
      return ErrorCode.FAILED
    end
    if objidA == nil or objidB == nil then
      return ErrorCode.FAILED
    end
    local retA, actorA = self:getActorByObjid(objidA)
    local retB, actorB = self:getActorByObjid(objidB)
    if actorA and actorB and 0 < hp and self:isMob(objidA) == ErrorCode.OK then
      attackType = attackType or ATTACK_FIXED
      local ret = ActorComponentCallModule(actorB, "AttackedComponent", "attackedFromType", attackType, hp, actorA, true)
      if ret then
        return ret and ErrorCode.OK or ErrorCode.FAILED
      else
        return ActorComponentCallModule(actorB, "AttackedComponent", "attackedFromType_Base", attackType, hp, actorA, true) and ErrorCode.OK or ErrorCode.FAILED
      end
    end
    return ErrorCode.FAILED
  end,
  ChangePlayerSkin = function(self, objid, uin)
    if type(objid) ~= "number" or type(uin) ~= "number" or uin <= 0 or objid <= 0 then
      return ErrorCode.FAILED
    end
    local off = false
    if ns_version then
      off = check_apiid_ver_conditions_in_cloudsever(ns_version.trigger_skin, false)
    end
    if not off then
      return ErrorCode.FAILED
    end
    if ChangeModelManager:changeCustomModel(objid, "playerskin_" .. uin) then
      return ErrorCode.OK
    end
  end
}, class.ServiceBase)
