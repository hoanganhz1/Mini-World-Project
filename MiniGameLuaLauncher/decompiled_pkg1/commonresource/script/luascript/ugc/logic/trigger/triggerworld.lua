if not class then
  return
end
class.define("TriggerWorld", {
  constructor = function(self)
  end,
  hasxyz = function(self, pos)
    if not pos then
      return false
    end
    if isTypeError("number", tonumber(pos.x), tonumber(pos.y), tonumber(pos.z)) then
      return false
    end
    return true
  end,
  CurHour = {
    get = function(self)
      return self:getHours()
    end,
    set = function(self, val)
      self:setWorldTime(val)
    end
  },
  getDefSpawn = function(self)
    local ret, x, y, z = GameVM.Spawnport:getSpawnPoint()
    if ret == ErrorCode.OK then
      return {
        x = x,
        y = y,
        z = z
      }
    end
    return {
      x = 0,
      y = -1,
      z = 0
    }
  end,
  setDefSpawn = function(self, pos)
    if pos and pos.x and pos.y and pos.z then
      return GameVM.Spawnport:setSpawnPoint(pos.x, pos.y, pos.z)
    end
    return ErrorCode.FAILED
  end,
  xyzToPos = function(self, x, y, z)
    return {
      x = x,
      y = y,
      z = z
    }
  end,
  offsetPos = function(self, pos, x, y, z)
    if not self:hasxyz(pos) then
      return {
        x = x,
        y = y,
        z = z
      }
    end
    pos.x = pos.x + x
    pos.y = pos.y + y
    pos.z = pos.z + z
    return pos
  end,
  offsetPosVal = function(self, pos, x, y, z)
    if not self:hasxyz(pos) then
      return {
        x = x,
        y = y,
        z = z
      }
    end
    local x2 = pos.x + x
    local y2 = pos.y + y
    local z2 = pos.z + z
    return {
      x = x2,
      y = y2,
      z = z2
    }
  end,
  getHours = function(self)
    local ret, hour = GameVM.World:getHours()
    if ret == ErrorCode.OK then
      return hour
    end
  end,
  getWorldTime = function(self)
    return GameVM.GameRule.CurTime
  end,
  getWeather = function(self)
    return GameVM.GameRule.Weather
  end,
  getPlayerTotal = function(self)
    local ret, total = GameVM.World:getPlayerTotal()
    if ret == ErrorCode.OK then
      return total
    end
  end,
  getAllPlayers = function(self)
    local ret, num, arr = GameVM.World:getAllPlayers()
    if ret ~= ErrorCode.OK then
      return
    end
    return GameVM.Trigger.PlayerGroup:createTempGroup(arr)
  end,
  getGravity = function(self)
    return GameVM.GameRule.GravityFactor
  end,
  setWeather = function(self, weather)
    GameVM.GameRule.Weather = weather
  end,
  setGravity = function(self, gravity)
    gravity = tonumber(gravity)
    if gravity then
      gravity = math.max(0.1, gravity)
      gravity = math.min(10, gravity)
      GameVM.GameRule.GravityFactor = gravity
    end
  end,
  setMidJoin = function(self, val)
    GameVM.GameRule.AllowMidwayJoin = val and 1 or 0
    return true
  end,
  setWorldTime = function(self, time)
    if time then
      return GameVM.World:setHours(time) == ErrorCode.OK
    end
  end,
  getRayLength = function(self, posSrc, posDst, distance)
    if not self:hasxyz(posSrc) or not self:hasxyz(posDst) then
      return -1
    end
    local ok, length = GameVM.World:getRayLength(posSrc.x, posSrc.y, posSrc.z, posDst.x, posDst.y, posDst.z, distance)
    if ok == ErrorCode.OK then
      return length
    end
  end,
  getRayBlock = function(self, posSrc, direction, distance)
    if not self:hasxyz(posSrc) then
      return 0
    end
    local ok, blockid = GameVM.World:getRayBlock(posSrc.x, posSrc.y, posSrc.z, direction, distance)
    if ok == ErrorCode.OK then
      return blockid
    end
  end,
  calcDistance = function(self, posSrc, posDst)
    local ok, length = GameVM.World:calcDistance(posSrc, posDst)
    if ok == ErrorCode.OK then
      return length
    end
  end,
  calcHorizontalAngle = function(self, posSrc, posDst)
    if not self:hasxyz(posSrc) or not self:hasxyz(posDst) then
      return -1
    end
    local posSrc_h = {
      x = posSrc.x,
      z = posSrc.z
    }
    local posDst_h = {
      x = posDst.x,
      z = posDst.z
    }
    local PosMul = posSrc_h.x * posDst_h.x + posSrc_h.z * posDst_h.z
    local pos_distance = math.sqrt(posSrc_h.x ^ 2 + posSrc_h.z ^ 2) * math.sqrt(posDst_h.x ^ 2 + posDst_h.z ^ 2)
    local v_degree = -1
    if pos_distance ~= 0 then
      local costheta = PosMul * (1 / pos_distance)
      v_degree = math.deg(math.acos(costheta))
    end
    return v_degree
  end,
  calcVerticalAngle = function(self, posSrc, posDst)
    if not self:hasxyz(posSrc) or not self:hasxyz(posDst) then
      return -1
    end
    local posSrc_v = {
      x = posSrc.x,
      y = posSrc.y
    }
    local posDst_v = {
      x = posDst.x,
      y = posDst.y
    }
    local PosMul = posSrc_v.x * posDst_v.x + posSrc_v.y * posDst_v.y
    local pos_distance = math.sqrt(posSrc_v.x ^ 2 + posSrc_v.y ^ 2) * math.sqrt(posDst_v.x ^ 2 + posDst_v.y ^ 2)
    local v_degree = -1
    if pos_distance ~= 0 then
      local costheta = PosMul * (1 / pos_distance)
      v_degree = math.deg(math.acos(costheta))
    end
    return v_degree
  end,
  playEffectOnPosition = function(self, pos, particleId, scale)
    if not self:hasxyz(pos) then
      return false
    end
    local x = pos.x
    local y = pos.y
    local z = pos.z
    scale = scale or 1
    if not (x and y and z) or not particleId then
      return false
    end
    GameVM.Trigger:setLastCreateEffectId(particleId)
    return GameVM.World:playParticalEffect(x, y, z, particleId, scale) == ErrorCode.OK
  end,
  stopEffectOnPosition = function(self, pos, particleId)
    if not self:hasxyz(pos) then
      return false
    end
    local x = pos.x
    local y = pos.y
    local z = pos.z
    if not (x and y and z) or not particleId then
      return false
    end
    return GameVM.World:stopEffectOnPosition(x, y, z, particleId) == ErrorCode.OK
  end,
  setEffectScaleOnPosition = function(self, pos, particleId, scale)
    if not self:hasxyz(pos) then
      return false
    end
    local x = pos.x
    local y = pos.y
    local z = pos.z
    if not (x and y and z and particleId) or not scale then
      return false
    end
    return GameVM.World:setEffectScaleOnPosition(x, y, z, particleId, scale) == ErrorCode.OK
  end,
  randomParticleEffectID = function(self)
    local ret, particleId = GameVM.World:randomParticleEffectID()
    if ret == ErrorCode.OK then
      return particleId
    end
    return 0
  end,
  playSoundEffectOnPos = function(self, pos, soundId, volume, pitch, isLoop)
    if not self:hasxyz(pos) then
      return false
    end
    return GameVM.World:playSoundEffectOnPos(pos, soundId, volume, pitch, isLoop) == ErrorCode.OK
  end,
  stopSoundEffectOnPos = function(self, pos, soundId)
    if not self:hasxyz(pos) then
      return false
    end
    return GameVM.World:stopSoundEffectOnPos(pos, soundId) == ErrorCode.OK
  end,
  calcDirectionByPos2Pos = function(self, pos1, pos2)
    if not self:hasxyz(pos1) or not self:hasxyz(pos2) then
      return {
        x = -1,
        y = -1,
        z = -1
      }
    end
    local x = pos2.x - pos1.x
    local y = pos2.y - pos1.y
    local z = pos2.z - pos1.z
    return {
      x = x,
      y = y,
      z = z
    }
  end,
  calcDirectionByCoord = function(self, x, y, z)
    return {
      x = x,
      y = y,
      z = z
    }
  end,
  calcDirectionByAngle = function(self, yaw, pitch)
    yaw = math.rad(yaw)
    pitch = math.rad(pitch)
    local y = math.sin(pitch)
    local k = math.cos(pitch)
    local x = k * math.sin(yaw)
    local z = k * math.cos(yaw)
    return {
      x = x,
      y = y,
      z = z
    }
  end,
  normalizeDir = function(self, dir)
    if not self:hasxyz(dir) then
      return {
        x = -1,
        y = -1,
        z = -1
      }
    end
    local delta = 1 / math.sqrt(dir.x * dir.x + dir.y * dir.y + dir.z * dir.z)
    local x = dir.x * delta
    local y = dir.y * delta
    local z = dir.z * delta
    return {
      x = x,
      y = y,
      z = z
    }
  end,
  dirToVector = function(self, dir, length)
    if not self:hasxyz(dir) then
      return {
        x = -1,
        y = -1,
        z = -1
      }
    end
    local vector = self:normalizeDir(dir)
    vector.x = vector.x * length
    vector.y = vector.y * length
    vector.z = vector.z * length
    return vector
  end,
  calcDirectionToPos = function(self, pos, dir, length)
    if not self:hasxyz(pos) or not self:hasxyz(dir) then
      return {
        x = -1,
        y = -1,
        z = -1
      }
    end
    local vector = self:dirToVector(dir, length)
    local x = pos.x + vector.x
    local y = pos.y + vector.y
    local z = pos.z + vector.z
    return {
      x = x,
      y = y,
      z = z
    }
  end,
  getEventAdname = function(self)
    return CurEventParam.EventADName
  end,
  randomSoundID = function(self)
    local ret, soundid = GameVM.World:randomSoundID()
    if ret == ErrorCode.OK then
      return soundid
    end
    return 0
  end,
  randomWeatherID = function(self)
    local ret, weatherid = GameVM.World:randomWeatherID()
    if ret == ErrorCode.OK then
      return weatherid
    end
    return 0
  end,
  getBuildingblockSetTxt = function(self, blockid, defaultStr)
    return GameVM.World:getBuildingblockSetTxt(blockid, defaultStr)
  end,
  SetGroupWeather = function(self, groupid, weatherid)
    return GameVM.World:SetGroupWeather(groupid, weatherid)
  end,
  GetGroupWeather = function(self, groupid)
    local ret, weather = GameVM.World:GetGroupWeather(groupid)
    if ret == ErrorCode.OK then
      return weather
    end
  end,
  getDate = function(self, key, enum)
    local ret, str = ErrorCode.FAILED
    if key == "local" then
      if enum == nil then
        ret, str = GameVM.World:getLocalDateString()
      else
        ret, str = GameVM.World:getLocalDate(enum)
      end
    elseif key == "server" then
      if enum == nil then
        ret, str = GameVM.World:getServerDateString()
      else
        ret, str = GameVM.World:getServerDate(enum)
      end
    end
    return str
  end,
  getDateFromTime = function(self, time, enum)
    local ret, str = ErrorCode.FAILED, ""
    if enum == nil then
      ret, str = GameVM.World:getDateStringFromTime(time)
    else
      ret, str = GameVM.World:getDateFromTime(time, enum)
    end
    return str
  end,
  GetStringLength = function(self, str)
    if str and type(str) == "string" then
      return string.len(str)
    end
    return 0
  end,
  SetTimeVanishingSpeed = function(self, time)
    return GameVM.World:SetTimeVanishingSpeed(time)
  end,
  SetSkyBoxTemplate = function(self, value)
    return GameVM.World:SetSkyBoxTemplate(value)
  end,
  SetSkyBoxMaps = function(self, itype, url)
    return GameVM.World:SetSkyBoxMaps(itype, url)
  end,
  SetSkyBoxColor = function(self, time, itype, color)
    return GameVM.World:SetSkyBoxColor(time, itype, color)
  end,
  SetSkyBoxAttr = function(self, time, itype, value)
    return GameVM.World:SetSkyBoxAttr(time, itype, value)
  end,
  SetSkyBoxParticleParam = function(self, itype, value)
    return GameVM.World:SetSkyBoxParticleParam(itype, value)
  end,
  SetSkyBoxFilterTemplate = function(self, playerid, value)
    return GameVM.World:SetSkyBoxFilter(playerid, SKYBOXFILTER.TEMPLATE, value)
  end,
  SetSkyBoxFilterColor = function(self, playerid, value)
    return self:SetSkyBoxFilter(playerid, SKYBOXFILTER.COLOR, value)
  end,
  SetSkyBoxFilter = function(self, playerid, itype, value)
    return GameVM.World:SetSkyBoxFilter(playerid, itype, value)
  end,
  SetSkyBoxFilterLUT = function(self, playerid, value)
    return GameVM.World:SetSkyBoxFilter(playerid, SKYBOXFILTER.LUT, value)
  end,
  SetSkyBoxSwitch = function(self, time, itype, value)
    return GameVM.World:SetSkyBoxSwitch(time, itype, value)
  end,
  SetSkyBoxFilterSwitch = function(self, playerid, itype, value)
    return GameVM.World:SetSkyBoxFilterSwitch(playerid, itype, value)
  end
}, class.Base)
class.define("TriggerWorldValue", {
  constructor = function(self, val)
    self.m_val = val
  end,
  Position = {
    get = function(self)
      return self.m_val
    end,
    set = function(self, val)
      self.m_val = val
      return ErrorCode.OK
    end
  },
  SpawnPosition = {
    get = function(self)
      return GameVM.Trigger.World:getDefSpawn()
    end,
    set = function(self, val)
      GameVM.Trigger.World:setDefSpawn(val)
      return ErrorCode.OK
    end
  }
}, class.Base)
