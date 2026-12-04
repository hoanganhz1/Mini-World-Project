if not class then
  return
end
class.define("TriggerActor", {
  constructor = function(self)
  end,
  getPosition = function(self, objid)
    local ret, posx, posy, posz = GameVM.Actor:getPosition(objid)
    if ret == ErrorCode.OK then
      return {
        x = posx,
        y = posy,
        z = posz
      }
    end
  end,
  getFaceDirection = function(self, objid)
    local ret, vx, vy, vz = GameVM.Actor:getFaceDirection(objid)
    if ret == ErrorCode.OK then
      return {
        x = vx,
        y = vy,
        z = vz
      }
    end
  end,
  calcDirectionByDirection = function(self, objid, vx, vy, vz)
    local ret, dir = GameVM.Actor:calcDirectionByDirection(objid, vx, vy, vz)
    if ret == ErrorCode.OK then
      return dir
    end
  end,
  calcDirectionByAngle = function(self, objid, yaw, pitch)
    local ret, dir = GameVM.Actor:calcDirectionByAngle(objid, yaw, pitch)
    if ret == ErrorCode.OK then
      return dir
    end
  end,
  calcDirectionByYawDirection = function(self, objid, vx, vy, vz)
    local ret, dir = GameVM.Actor:calcDirectionByYawDirection(objid, vx, vy, vz)
    if ret == ErrorCode.OK then
      return dir
    end
  end,
  calcDirectionByYawAngle = function(self, objid, yaw, pitch)
    local ret, dir = GameVM.Actor:calcDirectionByYawAngle(objid, yaw, pitch)
    if ret == ErrorCode.OK then
      return dir
    end
  end,
  appendSpeed = function(self, objid, dir, speed, decay)
    if isTypeError("table", dir) or isTypeError("number", objid, dir.x, dir.y, dir.z, speed) then
      return false
    end
    decay = decay or 0
    local vx = dir.x * speed
    local vy = dir.y * speed
    local vz = dir.z * speed
    local ret = GameVM.Actor:appendSpeed(objid, vx, vy, vz)
    return ret == ErrorCode.OK
  end,
  getOrthogonalDirection = function(self, objid, dirtype)
    local face = self:getFaceDirection(objid)
    if not face then
      return
    end
    if dirtype == FACE_DIRECTION.DIR_NEG_X then
      face.x, face.z = -face.z, face.x
      face.y = 0
    elseif dirtype == FACE_DIRECTION.DIR_POS_X then
      face.x, face.z = face.z, -face.x
      face.y = 0
    elseif dirtype == FACE_DIRECTION.DIR_NEG_Z then
      face.x, face.z = -face.x, -face.z
      face.y = 0
    elseif dirtype == FACE_DIRECTION.DIR_POS_Z then
      face.y = 0
    elseif dirtype == FACE_DIRECTION.DIR_NEG_Y then
      face.x, face.z = 0, 0
      face.y = -1
    elseif dirtype == FACE_DIRECTION.DIR_POS_Y then
      face.x, face.z = 0, 0
      face.y = 1
    end
    return face
  end,
  getActorFacade = function(self, objid)
    local ret, facade = GameVM.Actor:getActorFacade(objid)
    if ret == ErrorCode.OK then
      return facade
    end
  end,
  changeCustomModel = function(self, objid, modleName)
    local ret = GameVM.Actor:changeCustomModel(objid, modleName)
    return ret == ErrorCode.OK
  end,
  recoverinitialModel = function(self, objid)
    local ret = GameVM.Actor:recoverinitialModel(objid)
    return ret == ErrorCode.OK
  end,
  randomFacadeID = function(self)
    local ret, actorid = GameVM.Actor:randomFacadeID()
    if ret == ErrorCode.OK then
      return actorid
    end
    return 0
  end,
  playerHurt = function(self, objidA, objidB, hp, attackType)
    local ret = GameVM.Actor:playerHurt(objidA, objidB, hp, attackType)
    return ret == ErrorCode.OK
  end,
  actorHurt = function(self, objidA, objidB, hp, attackType)
    local ret = GameVM.Actor:actorHurt(objidA, objidB, hp, attackType)
    return ret == ErrorCode.OK
  end,
  playerHurtArea = function(self, objidA, areaid, hp, attackType)
    local ret = GameVM.Actor:playerHurtArea(objidA, areaid, hp, attackType)
    return ret == ErrorCode.OK
  end,
  actorHurtArea = function(self, objidA, areaid, hp, attackType)
    local ret = GameVM.Actor:actorHurtArea(objidA, areaid, hp, attackType)
    return ret == ErrorCode.OK
  end,
  CheckActorType = function(self, object, type, istrue)
    if object then
      local ret, actortype = GameVM.Actor:getObjType(object)
      if actortype then
        return actortype == type == istrue
      end
    end
    return false
  end,
  findNearestBlock = function(self, objid, blockid, blockRange)
    if blockRange then
      local ret, x, y, z = GameVM.Actor:findNearestBlock(objid, blockid, blockRange)
      if ret == ErrorCode.OK and x and y and z then
        return {
          x = x * 100,
          y = y * 100,
          z = z * 100
        }
      end
    end
    return {
      x = 0,
      y = 0,
      z = 0
    }
  end,
  GetProjectileShootPlayer = function(self, data)
    data = data or _G.CurEventParam
    if data and data.HelpObjid and data.HelpObjid < 4294967296 then
      return data.HelpObjid
    end
  end,
  GetProjectileShootMob = function(self, data)
    data = data or _G.CurEventParam
    if data and data.HelpObjid and data.HelpObjid >= 4294967296 then
      return data.HelpObjid
    end
  end,
  ChangePlayerSkin = function(self, object, uin)
    return GameVM.Actor:ChangePlayerSkin(object, uin)
  end
}, class.Base)
