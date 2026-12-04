if not class then
  return
end
return class.define("ApiWorld", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  destroy = function(self)
  end,
  isDaytime = function(self)
    return self.Mini.world.isDaytime()
  end,
  isCustomGame = function(self)
    return self.Mini.world.isCustomGame()
  end,
  isCreativeMode = function(self)
    return self.Mini.world.isCreativeMode()
  end,
  isGodMode = function(self)
    return self.Mini.world.isGodMode()
  end,
  isExtremityMode = function(self)
    return self.Mini.world.isExtremityMode()
  end,
  isFreeMode = function(self)
    return self.Mini.world.isFreeMode()
  end,
  isSurviveMode = function(self)
    return self.Mini.world.isSurviveMode()
  end,
  isCreateRunMode = function(self)
    return self.Mini.world.isCreateRunMode()
  end,
  isGameMakerMode = function(self)
    return self.Mini.world.isGameMakerMode()
  end,
  isGameMakerRunMode = function(self)
    return self.Mini.world.isGameMakerRunMode()
  end,
  getHours = function(self)
    return self.Mini.world.getHours()
  end,
  setHours = function(self, hour)
    return self.Mini.world.setHours(hour)
  end,
  getCameraEditState = function(self)
    return self.Mini.world.getCameraEditState()
  end,
  setCameraEditState = function(self, state)
    return self.Mini.world.setCameraEditState(state)
  end,
  getCustomCameraConfig = function(self)
    return self.Mini.world.getCustomCameraConfig()
  end,
  getRangeXZ = function(self)
    return self.Mini.world.getRangeXZ()
  end,
  getRayLength = function(self, srcx, srcy, srcz, dstx, dsty, dstz, distance)
    return self.Mini.world.getRayLength(srcx, srcy, srcz, dstx, dsty, dstz, distance)
  end,
  getRayBlock = function(self, srcx, srcy, srcz, face, distance)
    local ret, blockid = self.Mini.world.getRayBlock(srcx, srcy, srcz, face, distance)
    if ret ~= ErrorCode.OK then
      return ret
    end
    blockid = SSClassMainManager:TransfomCurrent2Origin(__modpacketid__, "block", blockid)
    return ErrorCode.OK, blockid
  end,
  getActorsByBox = function(self, objtype, x1, y1, z1, x2, y2, z2)
    if objtype == nil or isTypeError("number", x1, y1, z1) then
      return ErrorCode.FAILED
    end
    x2 = x2 or x1 + 1
    y2 = y2 or y1 + 1
    z2 = z2 or z1 + 1
    
    local function appendArray(allarr, ret, num, array)
      local total = #allarr
      if ret ~= ErrorCode.OK then
        return total, allarr
      end
      for _, v in ipairs(array) do
        total = total + 1
        allarr[total] = v
      end
      return total, allarr
    end
    
    local world = self.Mini.world
    local total = 0
    local allarr = {}
    local actortypes = _G.GameVM.Actor.ObjTypeTosGameActorType[objtype]
    if actortypes then
      if type(actortypes) == "table" then
        for v in pairs(actortypes) do
          total, allarr = appendArray(allarr, world.getActorsByBox(v, x1, y1, z1, x2, y2, z2))
        end
      else
        total, allarr = appendArray(allarr, world.getActorsByBox(actortypes, x1, y1, z1, x2, y2, z2))
      end
    end
    return ErrorCode.OK, total, allarr
  end,
  getPlayerTotal = function(self, alive)
    return self.Mini.world.getPlayerTotal(alive)
  end,
  getAllPlayers = function(self, alive)
    return self.Mini.world.getAllPlayers(alive)
  end,
  randomOnePlayer = function(self, alive)
    return self.Mini.world.randomOnePlayer(alive)
  end,
  despawnActor = function(self, objid)
    return self.Mini.world.despawnActor(objid)
  end,
  spawnCreature = function(self, x, y, z, actorid, num, trigger)
    actorid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "actor", actorid)
    return self.Mini.world.spawnMob(x, y, z, actorid, num, trigger)
  end,
  despawnCreature = function(self, objid)
    return self.Mini.world.despawnActor(objid)
  end,
  spawnItem = function(self, x, y, z, itemid, num)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.world.spawnItem(x, y, z, itemid, num)
  end,
  despawnItemByBox = function(self, x1, y1, z1, x2, y2, z2)
    return self.Mini.world.despawnItemByBox(x1, y1, z1, x2, y2, z2)
  end,
  despawnItemByObjid = function(self, objid)
    return self.Mini.world.despawnActor(objid)
  end,
  spawnProjectile = function(self, shooter, itemid, x, y, z, dstx, dsty, dstz, speed)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.world.spawnProjectile(shooter, itemid, x, y, z, dstx, dsty, dstz, speed)
  end,
  spawnProjectileByDir = function(self, shooter, itemid, x, y, z, dirx, diry, dirz, speed)
    local dstx, dsty, dstz = x + dirx, y + diry, z + dirz
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.world.spawnProjectile(shooter, itemid, x, y, z, dstx, dsty, dstz, speed)
  end,
  calcDistance = function(self, pos1, pos2)
    if not (type(pos1) == "table" and pos1.x and pos1.y) or not pos1.z then
      return ErrorCode.FAILED
    end
    if not (type(pos2) == "table" and pos2.x and pos2.y) or not pos2.z then
      return ErrorCode.FAILED
    end
    return self.Mini.world.calcDistance(pos1.x, pos1.y, pos1.z, pos2.x, pos2.y, pos2.z)
  end,
  playParticalEffect = function(self, x, y, z, particleId, scale)
    return self.Mini.world.playParticleEffect(x, y, z, particleId, scale)
  end,
  stopEffectOnPosition = function(self, x, y, z, particleId)
    return self.Mini.world.stopParticleEffectOnPos(x, y, z, particleId)
  end,
  setEffectScaleOnPosition = function(self, x, y, z, particleId, scale)
    return self.Mini.world.setParticleEffectScale(x, y, z, particleId, scale)
  end,
  randomParticleEffectID = function(self)
    return self.Mini.world.randomParticleEffectID()
  end,
  playSoundEffectOnPos = function(self, pos, soundId, volume, pitch, isLoop)
    if not (type(pos) == "table" and pos.x and pos.y) or not pos.z then
      return ErrorCode.FAILED
    end
    return self.Mini.world.playSoundEffectOnPos(pos, soundId, volume, pitch, isLoop)
  end,
  stopSoundEffectOnPos = function(self, pos, soundId)
    if not (type(pos) == "table" and pos.x and pos.y) or not pos.z then
      return ErrorCode.FAILED
    end
    return self.Mini.world.stopSoundEffectOnPos(pos, soundId)
  end,
  getLightByPos = function(self, x, y, z)
    return self.Mini.world.getLightByPos(x, y, z)
  end,
  setBlockLightEx = function(self, x, y, z, lv)
    return self.Mini.world.setBlockLightEx(x, y, z, lv)
  end,
  randomSoundID = function(self)
    return self.Mini.world.randomSoundID()
  end,
  randomWeatherID = function(self)
    return self.Mini.world.randomWeatherID()
  end,
  getBuildingblockSetTxt = function(self, blockid, defaultStr)
    return self.Mini.world.getBuildingblockSetTxt(blockid, defaultStr)
  end,
  getLocalDate = function(self, enum)
    local time = os.time()
    if enum == EVENTDATE.YEAR then
      return ErrorCode.OK, tonumber(os.date("%Y", time))
    elseif enum == EVENTDATE.MONTH then
      return ErrorCode.OK, tonumber(os.date("%m", time))
    elseif enum == EVENTDATE.DAY then
      return ErrorCode.OK, tonumber(os.date("%d", time))
    elseif enum == EVENTDATE.HOUR then
      return ErrorCode.OK, tonumber(os.date("%H", time))
    elseif enum == EVENTDATE.MINUTE then
      return ErrorCode.OK, tonumber(os.date("%M", time))
    elseif enum == EVENTDATE.SECOND then
      return ErrorCode.OK, tonumber(os.date("%S", time))
    elseif enum == EVENTDATE.TIMESTAMP then
      return ErrorCode.OK, tonumber(time)
    end
    return ErrorCode.FAILED, 0
  end,
  getLocalDateString = function(self)
    local time = os.date("%Y-%m-%d %H:%M:%S", os.time())
    return ErrorCode.OK, time
  end,
  getServerDate = function(self, enum)
    local time = getServerTime and getServerTime()
    if not time then
      return ErrorCode.FAILED, 0
    end
    if enum == EVENTDATE.YEAR then
      return ErrorCode.OK, tonumber(os.date("%Y", time))
    elseif enum == EVENTDATE.MONTH then
      return ErrorCode.OK, tonumber(os.date("%m", time))
    elseif enum == EVENTDATE.DAY then
      return ErrorCode.OK, tonumber(os.date("%d", time))
    elseif enum == EVENTDATE.HOUR then
      return ErrorCode.OK, tonumber(os.date("%H", time))
    elseif enum == EVENTDATE.MINUTE then
      return ErrorCode.OK, tonumber(os.date("%M", time))
    elseif enum == EVENTDATE.SECOND then
      return ErrorCode.OK, tonumber(os.date("%S", time))
    elseif enum == EVENTDATE.TIMESTAMP then
      return ErrorCode.OK, tonumber(time)
    end
    return ErrorCode.FAILED, 0
  end,
  getServerDateString = function(self)
    local time = getServerTime and getServerTime()
    if not time then
      return ErrorCode.FAILED, ""
    end
    return ErrorCode.OK, os.date("%Y-%m-%d %H:%M:%S", time)
  end,
  getDateFromTime = function(self, time, enum)
    if type(time) ~= "number" then
      return ErrorCode.FAILED, 0
    end
    if time < 0 then
      time = 0
    end
    local ret = 0
    if enum == EVENTDATE.YEAR then
      ret = os.date("%Y", time)
    elseif enum == EVENTDATE.MONTH then
      ret = os.date("%m", time)
    elseif enum == EVENTDATE.DAY then
      ret = os.date("%d", time)
    elseif enum == EVENTDATE.HOUR then
      ret = os.date("%H", time)
    elseif enum == EVENTDATE.MINUTE then
      ret = os.date("%M", time)
    elseif enum == EVENTDATE.SECOND then
      ret = os.date("%S", time)
    elseif enum == EVENTDATE.TIMESTAMP then
      ret = time
    end
    ret = tonumber(ret)
    return ErrorCode.OK, ret
  end,
  getDateStringFromTime = function(self, time)
    if type(time) ~= "number" then
      return ErrorCode.FAILED, 0
    end
    if time < 0 then
      time = 0
    end
    local ret = os.date("%Y-%m-%d %H:%M:%S", time)
    return ErrorCode.OK, ret
  end,
  SetTimeVanishingSpeed = function(self, speed)
    return self.Mini.world.SetTimeVanishingSpeed(speed)
  end,
  GetSkyBoxtime = function(self, time)
    if type(time) ~= "number" then
      return ErrorCode.FAILED
    end
    if time < 0 then
      local ret, num = self:getHours()
      if ret == ErrorCode.OK then
        time = num
      else
        return ErrorCode.FAILED
      end
    end
    local set = {
      4,
      6,
      8,
      12,
      16,
      18,
      20,
      24
    }
    local dt = 0
    for i = 1, #set do
      if time < set[i] then
        break
      else
        dt = set[i]
      end
    end
    if dt == 24 then
      dt = 0
    end
    return ErrorCode.OK, dt
  end,
  SetSkyBoxTemplate = function(self, value)
    return self.Mini.world.SetSkyBoxTemplate(value)
  end,
  SetSkyBoxMaps = function(self, itype, url)
    return self.Mini.world.SetSkyBoxMaps(itype, url)
  end,
  SetSkyBoxColor = function(self, time, itype, color)
    local ret, dt = self:GetSkyBoxtime(time)
    if ret == ErrorCode.OK then
      return self.Mini.world.SetSkyBoxColor(dt, itype, color)
    end
    return ErrorCode.FAILED
  end,
  SetSkyBoxAttr = function(self, time, itype, value)
    local ret, dt = self:GetSkyBoxtime(time)
    if ret == ErrorCode.OK then
      return self.Mini.world.SetSkyBoxAttr(dt, itype, value)
    end
    return ErrorCode.FAILED
  end,
  SetSkyBoxParticleParam = function(self, itype, value)
    return self.Mini.world.SetSkyBoxParticleParam(itype, value)
  end,
  SetSkyBoxFilter = function(self, playerid, itype, value)
    return self.Mini.world.SetSkyBoxFilter(playerid, itype, value)
  end,
  SetSkyBoxSwitch = function(self, time, itype, value)
    local ret, dt = self:GetSkyBoxtime(time)
    if ret == ErrorCode.OK then
      return self.Mini.world.SetSkyBoxSwitch(dt, itype, value)
    end
    return ErrorCode.FAILED
  end,
  SetSkyBoxFilterSwitch = function(self, playerid, itype, value)
    return self.Mini.world.SetSkyBoxFilterSwitch(playerid, itype, value)
  end,
  SetGroupWeather = function(self, groupid, weatherid)
    return self.Mini.world.SetGroupWeather(groupid, weatherid)
  end,
  GetGroupWeather = function(self, groupid)
    return self.Mini.world.GetGroupWeather(groupid)
  end
}, class.Base)
