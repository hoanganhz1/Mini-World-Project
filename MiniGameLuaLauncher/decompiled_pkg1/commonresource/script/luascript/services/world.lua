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

return class.define("World", {
  constructor = function(self)
    self.Particlelist = {}
    self.soundlist = {}
    self.weatherlist = {}
  end,
  info = function(self, worldid)
    local desc = AccountManager:getMyWorldList():findWorldDesc(tonumber(worldid))
    if not desc then
      return ErrorCode.FAILED, string.format("@world get info of world failed", worldid)
    end
    local info = {}
    local keys = {
      "worldid",
      "fromowid",
      "from_tdr",
      "worldtype",
      "worldname",
      "owneruin",
      "realowneruin",
      "ownernick",
      "logintime",
      "createtime",
      "credit",
      "open",
      "closepermits",
      "normalpermits",
      "otherpermits",
      "curplayers",
      "maxplayers",
      "memo",
      "openpushtype",
      "openpushprocess",
      "shareVersion",
      "flag",
      "downloadNum",
      "ownerCltVer",
      "fileSize",
      "realNickName",
      "realModel",
      "ownerIconFrame",
      "ownerIconParts",
      "gameLabel",
      "creditfloat"
    }
    for i, k in ipairs(keys) do
      info[k] = desc[k]
    end
    local createdata = desc.createdata
    info.createdata = {}
    local keys2 = {
      "terrtype",
      "randseed1",
      "randseed2",
      "rolemodel",
      "seedstr",
      "xtiles",
      "ztiles",
      "biomes",
      "flag"
    }
    for i, k in ipairs(keys2) do
      info.createdata[k] = createdata[k]
    end
    return ErrorCode.OK, info
  end,
  list = function(self)
    local list = {}
    local num = AccountManager:getMyWorldList():getNumWorld()
    for i = 0, num - 1 do
      local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i)
      table.insert(list, tostring(worldInfo.worldid))
    end
    return ErrorCode.OK, list
  end,
  enter = function(self, worldid, is_multi_player)
    return ErrorCode.OK
  end,
  leave = function(self)
    return ErrorCode.OK
  end,
  status = function(self)
    return ErrorCode.OK
  end,
  isDaytime = function(self)
    if CurWorld and CurWorld.isDaytime then
      local result = CurWorld:isDaytime()
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getHours = function(self)
    if CurWorld and CurWorld.getWorldHour then
      local result = CurWorld:getWorldHour()
      return ErrorCode.OK, result
    end
    return ErrorCode.FAILED
  end,
  setHours = function(self, hour)
    hour = hour and tonumber(hour)
    if isTypeError("number", hour) then
      return ErrorCode.FAILED
    end
    local timehour = math.floor(hour)
    if timehour <= 0 then
      timehour = 24
    elseif 24 < timehour then
      timehour = 24
    end
    local tdata = {time = timehour}
    ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.WORLD_SET_HOURS, tdata)
    return ErrorCode.OK
  end,
  isCustomGame = function(self)
    if CurWorld and CurWorld.isCustomGame then
      local result = CurWorld:isCustomGame()
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  isCreativeMode = function(self)
    if CurWorld and CurWorld.isCreativeMode then
      local result = CurWorld:isCreativeMode()
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  isGodMode = function(self)
    if CurWorld and CurWorld.isGodMode then
      local result = CurWorld:isGodMode()
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  isExtremityMode = function(self)
    if CurWorld and CurWorld.isExtremityMode then
      local result = CurWorld:isExtremityMode()
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  isFreeMode = function(self)
    if CurWorld and CurWorld.isFreeMode then
      local result = CurWorld:isFreeMode()
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  isSurviveMode = function(self)
    if CurWorld and CurWorld.isSurviveMode then
      local result = CurWorld:isSurviveMode()
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  isCreateRunMode = function(self)
    if CurWorld and CurWorld.isCreateRunMode then
      local result = CurWorld:isCreateRunMode()
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  isGameMakerMode = function(self)
    if CurWorld and CurWorld.isGameMakerMode then
      local result = CurWorld:isGameMakerMode()
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  isGameMakerRunMode = function(self)
    if CurWorld and CurWorld.isGameMakerRunMode then
      local result = CurWorld:isGameMakerRunMode()
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getCameraEditState = function(self)
    local state = CAMERA_EDIT_STATE_NULL
    if CurWorld then
      state = CurWorld:getCameraEditState()
    end
    return ErrorCode.OK, state
  end,
  setCameraEditState = function(self, state)
    if isTypeError("number", state) then
      return ErrorCode.FAILED
    end
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FAILED
    end
    if CurWorld then
      CurWorld:setCameraEditState(state)
    end
    return ErrorCode.OK
  end,
  getCustomCameraConfig = function(self)
    if CurMainPlayer and CurMainPlayer.getCurCameraConfig then
      local config = CurMainPlayer:getCurCameraConfig()
      return ErrorCode.OK, config
    end
    return ErrorCode.FAILED, nil
  end,
  setCameraFov = function(self, objid, fov)
    if isTypeError("number", fov) then
      return ErrorCode.FAILED
    end
    if CurMainPlayer then
      CurMainPlayer:setCameraFov(fov)
    end
    return ErrorCode.OK
  end,
  setCameraRotate = function(self, objid, Yaw, Pitch, mul)
    if self:isTypeError("number", Yaw, Pitch, mul) then
      return ErrorCode.FAILED
    end
    if CurMainPlayer then
      CurMainPlayer:setCameraRotate(Yaw, Pitch, mul)
    end
    return ErrorCode.OK
  end,
  getRangeXZ = function(self)
    if CurWorld and CurWorld.getRangeXZ ~= nil then
      local sx, sz, ex, ez = CurWorld:getRangeXZ(0, 0, 0, 0)
      sx = sx * 0.01
      sz = sz * 0.01
      ex = ex * 0.01
      ez = ez * 0.01
      return ErrorCode.OK, sx, sz, ex, ez
    end
    return ErrorCode.FAILED, 0, 0, 0, 0
  end,
  getRayLength = function(self, srcx, srcy, srcz, dstx, dsty, dstz, distance)
    if not (srcx and srcy and srcz and dstx and dsty and dstz) or not distance then
      return ErrorCode.FAILED
    end
    srcx = srcx and srcx * 100
    srcy = srcy and srcy * 100
    srcz = srcz and srcz * 100
    dstx = dstx and dstx * 100
    dsty = dsty and dsty * 100
    dstz = dstz and dstz * 100
    distance = distance and distance * 100
    if CurWorld and srcx and srcy and srcz and dstx and dsty and dstz and distance then
      local raylen = CurWorld:getRayLength(srcx, srcy, srcz, dstx, dsty, dstz, distance)
      return ErrorCode.OK, raylen
    end
    return ErrorCode.FAILED, 0
  end,
  getRayBlock = function(self, srcx, srcy, srcz, face, distance)
    if not (srcx and srcy and srcz and face) or not distance then
      return ErrorCode.FAILED
    end
    srcx = srcx and srcx * 100
    srcy = srcy and srcy * 100
    srcz = srcz and srcz * 100
    distance = distance and distance * 100
    if CurWorld and srcx and srcy and srcz and distance and face then
      local blockid = CurWorld:getRayBlock(srcx, srcy, srcz, face, distance)
      if blockid < 0 then
        return ErrorCode.FAILED
      end
      return ErrorCode.OK, blockid
    end
    return ErrorCode.FAILED, 0
  end,
  calcDistance = function(self, x1, y1, z1, x2, y2, z2)
    if not (x1 and y1 and z1 and x2 and y2) or not z2 then
      return ErrorCode.FAILED
    end
    local ret = math.sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1) + (z2 - z1) * (z2 - z1))
    return ErrorCode.OK, ret
  end,
  getPlayerTotal = function(self, alive)
    alive = tonumber(alive) or -1
    if ClientCurGame then
      local size = ClientCurGame:requireArrayOfPlayers(-1, alive)
      return ErrorCode.OK, size
    end
    return ErrorCode.FAILED
  end,
  getAllPlayers = function(self, alive)
    alive = tonumber(alive) or -1
    if ClientCurGame then
      local size = ClientCurGame:requireArrayOfPlayers(-1, alive)
      local array = {}
      local num = 0
      for i = 1, size do
        local player = ClientCurGame:getIthPlayerInArray(i - 1)
        if player then
          num = num + 1
          array[num] = player:getUin()
        end
      end
      return ErrorCode.OK, num, array
    end
    return ErrorCode.FAILED
  end,
  randomOnePlayer = function(self, alive)
    alive = alive or -1
    if ClientCurGame then
      local player = ClientCurGame:getRandomPlayer(-1, alive)
      if player then
        local uin = player:getUin()
        return ErrorCode.OK, uin
      end
    end
    return ErrorCode.FAILED
  end,
  despawnActor = function(self, objid)
    objid = objid and tonumber(objid)
    if CurWorld and objid and 0 < objid and CurWorld.despawnActor ~= nil then
      local actor = CurWorld:getActorMgr():findActorByWID(objid)
      if actor then
        if actor.getRiddenByActor then
          local triddenum = ActorComponentCallModule(actor, "RiddenComponent", "getNumRiddenPos")
          local icount = triddenum - 1
          for i = icount, 0, -1 do
            local player = actor:getRiddenByActor(i)
            if player and player.mountActorForTrigger then
              player:mountActorForTrigger(-1, -1)
            end
          end
        end
        CurWorld:despawnActor(objid)
      end
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  spawnMob = function(self, x, y, z, mobid, num, trigger)
    num = num or 1
    if isTypeError("number", x, y, z, mobid, num) then
      return ErrorCode.FAILED
    end
    local mobdef = DefMgr:getMonsterDef(mobid)
    if not mobdef or mobdef.ID ~= mobid then
      return ErrorCode.FAILED
    end
    if trigger == nil then
      trigger = true
    end
    if mobdef.ScriptDisable == 1 then
      return ErrorCode.FAILED
    end
    x = x and x * 100
    y = y and y * 100
    z = z and z * 100
    local objids = {}
    local CurWorld = self:getCurrentWorld()
    if CurWorld then
      local actorMgr = CurWorld:getActorMgr()
      if actorMgr then
        for i = 1, num do
          local mob = actorMgr:spawnMonsterEx(x, y, z, mobid, trigger)
          if mob then
            objids[#objids + 1] = mob:getObjId()
          end
        end
      end
    end
    if objids[1] then
      return ErrorCode.OK, objids
    else
      return ErrorCode.FAILED
    end
  end,
  spawnItem = function(self, x, y, z, itemid, num)
    num = num or 1
    if isTypeError("number", x, y, z, itemid, num) then
      return ErrorCode.FAILED
    end
    local itemdef = DefMgr:getItemDef(itemid)
    if not itemdef or itemdef.ScriptMasking and itemdef.ScriptMasking == 1 then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld and CurWorld.spawnItem ~= nil then
      local objid = CurWorld:spawnItem(x, y, z, itemid, num)
      if 0 < objid then
        local actorMgr = CurWorld and CurWorld.getActorMgr and CurWorld:getActorMgr()
        if actorMgr then
          local actor = actorMgr:findActorByWID(objid)
          if actor then
            local item = tolua.cast(actor, "ClientItem")
            item:SetItemSpawnType(6)
          end
        end
      end
      return ErrorCode.OK, objid
    end
    return ErrorCode.FAILED
  end,
  despawnItemByBox = function(self, x1, y1, z1, x2, y2, z2)
    if isTypeError("number", x1, y1, z1) then
      return ErrorCode.FAILED
    end
    x2 = x2 or x1 + 1
    y2 = y2 or y1 + 1
    z2 = z2 or z1 + 1
    if isTypeError("number", x2, y2, z2) then
      return ErrorCode.FAILED
    end
    if CurWorld and CurWorld.despawnItem ~= nil then
      x1 = x1 * 100
      y1 = y1 * 100
      z1 = z1 * 100
      x2 = x2 * 100
      y2 = y2 * 100
      z2 = z2 * 100
      CurWorld:despawnItem(x1, y1, z1, x2, y2, z2)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getActorsByBox = function(self, type, x1, y1, z1, x2, y2, z2)
    if isTypeError("number", x1, y1, z1) then
      return ErrorCode.FAILED
    end
    type = type or 0
    x2 = x2 or x1 + 1
    y2 = y2 or y1 + 1
    z2 = z2 or z1 + 1
    if isTypeError("number", type, x2, y2, z2) then
      return ErrorCode.FAILED
    end
    if CurWorld and CurWorld.requireArrayOfActors ~= nil then
      x1 = x1 * 100
      y1 = y1 * 100
      z1 = z1 * 100
      x2 = x2 * 100
      y2 = y2 * 100
      z2 = z2 * 100
      local size = CurWorld:requireArrayOfActors(type, x1, y1, z1, x2, y2, z2)
      local array = {}
      local num = 0
      if 0 < size and CurWorld.getIthActorInArray ~= nil then
        for i = 1, size do
          local actor = CurWorld:getIthActorInArray(i - 1)
          if actor then
            num = num + 1
            array[num] = actor:getObjId()
          end
        end
      end
      return ErrorCode.OK, num, array
    end
    return ErrorCode.FAILED
  end,
  spawnProjectile = function(self, shooter, itemid, x, y, z, dstx, dsty, dstz, speed)
    speed = speed and tonumber(speed)
    if isTypeError("number", itemid, x, y, z, dstx, dsty, dstz) then
      return ErrorCode.FAILED
    end
    local dirx = (dstx - x) * 100
    local diry = (dsty - y) * 100
    local dirz = (dstz - z) * 100
    x = x * 100
    y = y * 100
    z = z * 100
    if not CurWorld then
      return ErrorCode.FAILED
    end
    local itemdef = DefMgr:getItemDef(itemid)
    if not itemdef or itemdef.ScriptMasking and itemdef.ScriptMasking == 1 then
      return ErrorCode.FAILED
    end
    if itemid == ActorBasketBall:getitemid() or itemid == ActorBall:getitemid() then
      speed = speed and 0 <= speed and speed or 300
      if dirx ~= 0 or diry ~= 0 or dirz ~= 0 then
        speed = 1 / math.sqrt(dirx * dirx + diry * diry + dirz * dirz) * speed
        dirx = dirx * speed
        diry = diry * speed
        dirz = dirz * speed
      end
      local ball
      if itemid == ActorBasketBall:getitemid() then
        local world = CurWorld._cptr or CurWorld
        ball = ActorBasketBall:create(world, nil, x, y, z, dirx, diry, dirz)
      elseif itemid == ActorBall:getitemid() then
        local world = CurWorld._cptr or CurWorld
        ball = ActorBall:create(world, x, y, z, dirx, diry, dirz)
      end
      if ball then
        return ErrorCode.OK, ball:getObjId()
      end
      return ErrorCode.FAILED
    end
    local actor
    speed = speed or -1
    if shooter then
      local actorMgr = CurWorld and CurWorld.getActorMgr and CurWorld:getActorMgr()
      if not actorMgr then
        return ErrorCode.FAILED
      end
      actor = actorMgr:findActorByWID(shooter)
      if not actor then
        return ErrorCode.FAILED
      end
    end
    local objid = CurWorld:createProjectileWithShooter(itemid, x, y, z, dirx, diry, dirz, speed, actor)
    if 0 < objid then
      return ErrorCode.OK, objid
    end
    return ErrorCode.FAILED
  end,
  playParticleEffect = function(self, x, y, z, particleId, scale)
    if isTypeError("number", x, y, z, particleId) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld and DefMgr then
      local def = DefMgr:getParticleDef(particleId)
      if def then
        local path = GetValidEffectPath(def.EffectName)
        scale = scale or 1
        local time = def.PlayMode == 2 and def.Playtime * 20 or 0
        CurWorld:playParticleEffect(x, y, z, path, scale, time)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  stopParticleEffectOnPos = function(self, x, y, z, particleId)
    if isTypeError("number", x, y, z, particleId) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld and DefMgr then
      local def = DefMgr:getParticleDef(particleId)
      if def then
        local path = GetValidEffectPath(def.EffectName)
        CurWorld:stopParticleEffectOnPos(x, y, z, path)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setParticleEffectScale = function(self, x, y, z, particleId, scale)
    if isTypeError("number", x, y, z, particleId, scale) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld and DefMgr then
      local def = DefMgr:getParticleDef(particleId)
      if def then
        local path = GetValidEffectPath(def.EffectName)
        if scale <= 0 then
          scale = 1
        elseif 5 < scale then
          scale = 5
        end
        CurWorld:setParticleEffectScale(x, y, z, path, scale)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  randomParticleEffectID = function(self)
    if #self.Particlelist == 0 then
      local num = DefMgr:getParticleDefNum()
      for i = 1, num do
        local def = DefMgr:getParticleDefByIndex(i - 1)
        if def and 1 <= def.TriggerType then
          table.insert(self.Particlelist, def.ID)
        end
      end
    end
    local size = #self.Particlelist
    if 0 < size then
      local ss = tostring(os.time() + math.random(90000)):reverse():sub(1, 6)
      math.randomseed(tonumber(ss))
      local idx = math.random(size)
      return ErrorCode.OK, self.Particlelist[idx]
    end
    return ErrorCode.FAILED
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
  playSoundEffectOnPos = function(self, pos, soundId, volume, pitch, isLoop)
    volume = tonumber(volume)
    if isTypeError("number", volume) or isLoop == nil then
      return ErrorCode.FAILED
    end
    local ret, fname, duration = self:getSoundEffectNameAndDurationById(soundId)
    if not pos or not fname then
      return ErrorCode.FAILED
    end
    if CurWorld and CurWorld.playSoundEffect then
      local x = pos.x or 0
      local y = pos.y or 0
      local z = pos.z or 0
      x, y, z = math.floor(x), math.floor(y), math.floor(z)
      pitch = pitch or 1
      volume = tonumber(volume) * 0.01
      if type(soundId) == "string" and string.sub(soundId, 1, 2) == "s_" or soundId < 0 then
        if CurWorld.getEffectMgr then
          local longSound = LongSound()
          longSound.type = SOUND_TYPE_OGG
          longSound.worldId = CurWorld:getCurMapID()
          longSound.pitch = pitch
          longSound.volume = volume
          longSound.isLoop = isLoop
          longSound.duration = duration
          longSound.x = x
          longSound.y = y
          longSound.z = z
          longSound:setPath(fname)
          CurWorld:getEffectMgr():playLongSound3D(longSound)
        else
          return ErrorCode.FAILED
        end
      else
        CurWorld:playSoundEffect(x, y, z, fname, volume, pitch, isLoop)
      end
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  stopSoundEffectOnPos = function(self, pos, soundId)
    if isTypeError("table", pos) then
      return ErrorCode.FAILED
    end
    if CurWorld and CurWorld.stopSoundEffect then
      local x = pos.x or 0
      local y = pos.y or 0
      local z = pos.z or 0
      x, y, z = math.floor(x), math.floor(y), math.floor(z)
      local ret, fname = self:getSoundEffectById(soundId)
      if ret == ErrorCode.OK then
        if type(soundId) == "string" and string.sub(soundId, 1, 2) == "s_" or soundId < 0 then
          if CurWorld.getEffectMgr then
            CurWorld:getEffectMgr():stopLongSound3D(x, y, z, fname)
          else
            return ErrorCode.FAILED
          end
        else
          CurWorld:stopSoundEffect(x, y, z, fname)
        end
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getLightByPos = function(self, x, y, z)
    if isTypeError("number", x, y, z) then
      return ErrorCode.FAILED
    end
    if CurWorld.getBlockLightValue then
      return ErrorCode.OK, CurWorld:getBlockLightValue(x, y, z)
    end
    return ErrorCode.FAILED
  end,
  setBlockLightEx = function(self, x, y, z, lv)
    if isTypeError("number", x, y, z) then
      return ErrorCode.FAILED
    end
    local tdata = {
      x = math.floor(x),
      y = math.floor(y),
      z = math.floor(z),
      lv = lv
    }
    local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.WORLD_SET_LIGHT, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getCurrentWorld = function(self)
    if WorldMgr:IsRentServerHost() then
      return WorldMgr:getWorld(0)
    else
      return CurWorld
    end
  end,
  randomSoundID = function(self)
    if #self.soundlist == 0 then
      local num = DefMgr:getSoundDefNum()
      for i = 1, num do
        local def = DefMgr:getSoundDefByIndex(i - 1)
        if def and 0 < def.ID then
          table.insert(self.soundlist, def.ID)
        end
      end
    end
    local size = #self.soundlist
    if 0 < size then
      local ss = tostring(os.time() + math.random(90000)):reverse():sub(1, 6)
      math.randomseed(tonumber(ss))
      local idx = math.random(size)
      local soundid = self.soundlist[idx]
      return ErrorCode.OK, soundid
    end
    return ErrorCode.FAILED
  end,
  randomWeatherID = function(self)
    if #self.weatherlist == 0 then
      for key, value in pairs(WEATHERSTATUS) do
        table.insert(self.weatherlist, value)
      end
    end
    local size = #self.weatherlist
    if 0 < size then
      local ss = tostring(os.time() + math.random(90000)):reverse():sub(1, 6)
      math.randomseed(tonumber(ss))
      local idx = math.random(size)
      local weatherid = self.weatherlist[idx]
      return ErrorCode.OK, weatherid
    end
  end,
  getBuildingblockSetTxt = function(self, blockid, defaultStr)
    if not blockid then
      return defaultStr
    end
    if ScriptSupportLoad then
      local str = ScriptSupportLoad:GetTranslateString(blockid, defaultStr)
      if str then
        return str
      end
    end
    return defaultStr
  end,
  SetTimeVanishingSpeed = function(self, speed)
    if type(speed) ~= "number" or speed < 0 then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "SetTimeVanishingSpeed"
    tdata[2] = speed
    local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.WORLD_SKYBOX, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetSkyBoxTemplate = function(self, value)
    if type(value) ~= "number" or value < 1 or 9 < value then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "SetSkyBoxTemplate"
    tdata[2] = value
    local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.WORLD_SKYBOX, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetSkyBoxMaps = function(self, itype, url)
    if type(itype) ~= "number" or itype < 1 or 3 < itype or type(url) == "string" and url == "" then
      return ErrorCode.FAILED
    end
    if type(url) ~= "string" and type(url) ~= "number" then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "SetSkyBoxMaps"
    tdata[2] = itype
    tdata[3] = url
    local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.WORLD_SKYBOX, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetSkyBoxColor = function(self, time, itype, color)
    if type(itype) ~= "number" or itype < 1 or 9 < itype or not tonumber(color) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "SetSkyBoxColor"
    tdata[2] = time
    tdata[3] = itype
    tdata[4] = color
    local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.WORLD_SKYBOX, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetSkyBoxAttr = function(self, time, itype, value)
    if type(itype) ~= "number" or itype < 1 or 10 < itype or not tonumber(value) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "SetSkyBoxAttr"
    tdata[2] = time
    tdata[3] = itype
    tdata[4] = value
    local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.WORLD_SKYBOX, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetSkyBoxParticleParam = function(self, itype, value)
    if type(itype) ~= "number" or itype < 1 or 8 < itype or not tonumber(value) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "SetSkyBoxParticleParam"
    tdata[2] = itype
    tdata[3] = value
    local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.WORLD_SKYBOX, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetSkyBoxFilter = function(self, playerid, itype, value)
    if playerid and type(itype) ~= "number" or itype < 1 or 10 < itype or not tonumber(value) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "SetSkyBoxFilter"
    tdata[2] = playerid
    tdata[3] = itype
    tdata[4] = value
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.WORLD_SKYBOX, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetGroupWeather = function(self, groupid, weatherid)
    if type(groupid) ~= "number" or type(weatherid) ~= "number" then
      return ErrorCode.FAILED
    end
    if CurWorld.SetGroupWeather then
      CurWorld:SetGroupWeather(groupid, weatherid)
    end
    return ErrorCode.OK
  end,
  GetGroupWeather = function(self, groupid)
    if type(groupid) ~= "number" then
      return ErrorCode.FAILED
    end
    local weather = 0
    if CurWorld.GetGroupWeather then
      weather = CurWorld:GetGroupWeather(groupid)
    end
    return ErrorCode.OK, weather
  end,
  SetSkyBoxSwitch = function(self, time, itype, value)
    if type(itype) ~= "number" or itype < 1 or 10 < itype or type(value) ~= "boolean" then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "SetSkyBoxSwitch"
    tdata[2] = time
    tdata[3] = itype
    tdata[4] = value
    local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.WORLD_SKYBOX, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SetSkyBoxFilterSwitch = function(self, playerid, itype, value)
    if playerid and type(itype) ~= "number" or itype < 2 or 10 < itype or type(value) ~= "boolean" then
      return ErrorCode.FAILED
    end
    local tdata = {}
    tdata[1] = "SetSkyBoxFilterSwitch"
    tdata[2] = playerid
    tdata[3] = itype
    tdata[4] = value
    local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.WORLD_SKYBOX, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
