if not class then
  return
end
class.define("TriggerItem", {
  constructor = function(self)
    self.lastProjectileId = nil
  end,
  checkDropItemNum = function(self, itemid1, itemnum1, itemid2, itemnum2)
    if itemid1 == itemid2 and itemnum1 == itemnum2 then
      return true
    end
    return false
  end,
  checkIfItemInBoxArea = function(self, pos, startpos, dim)
    if not (pos and startpos) or not dim then
      return
    end
    local minx = dim.x > 0 and startpos.x or startpos.x + dim.x
    local miny = 0 < dim.y and startpos.y or startpos.y + dim.y
    local minz = 0 < dim.z and startpos.z or startpos.z + dim.z
    local maxx = dim.x > 0 and startpos.x + dim.x or startpos.x
    local maxy = 0 < dim.y and startpos.y + dim.y or startpos.y
    local maxz = 0 < dim.z and startpos.z + dim.z or startpos.z
    if minx <= pos.x and maxx >= pos.x and miny <= pos.y and maxy >= pos.y and minz <= pos.z and maxz >= pos.z then
      return true
    end
    return false
  end,
  CompareItemid = function(self, itemid, itemid2)
    if itemid == nil or itemid == nil then
      return false
    end
    return itemid == itemid2
  end,
  createItemToStorageBox = function(self, itemid, num, pos)
    local x, y, z = pos.x, pos.y, pos.z
    GameVM.WorldContainer:addItemToContainer(x, y, z, itemid, num)
    GameVM.Trigger:setLastCreateItemId(itemid)
  end,
  despawnItemFromStorageBox = function(self, pos, num, itemid)
    local x, y, z = pos.x, pos.y, pos.z
    GameVM.WorldContainer:removeContainerItemByID(x, y, z, itemid, num)
  end,
  clearStorageBox = function(self, pos)
    local x, y, z = pos.x, pos.y, pos.z
    GameVM.WorldContainer:clearContainer(x, y, z)
  end,
  createProjectile = function(self, pos, itemid, dirpos, speed)
    if not pos or not dirpos then
      return false
    end
    GameVM.World:spawnProjectile(nil, itemid, pos.x, pos.y, pos.z, dirpos.x, dirpos.y, dirpos.z, speed)
    self.lastProjectileId = itemid
  end,
  createProjectileForPlayer = function(self, pos, playerid, itemid, dirpos, speed)
    self.lastProjectileId = itemid
    return self:createProjectileForActor(pos, playerid, itemid, dirpos, speed)
  end,
  createProjectileForActor = function(self, pos, objid, itemid, dirpos, speed)
    if not pos or not dirpos then
      return false
    end
    self.lastProjectileId = itemid
    return GameVM.World:spawnProjectile(objid, itemid, pos.x, pos.y, pos.z, dirpos.x, dirpos.y, dirpos.z, speed) == ErrorCode.OK
  end,
  destroyProjectile = function(self, objid)
    GameVM.World:despawnCreature(objid)
  end,
  createDropItem = function(self, pos, num, itemid)
    if not pos or not itemid then
      return false
    end
    num = num or 1
    if num <= 0 then
      return 0
    end
    local ret, objid = GameVM.World:spawnItem(pos.x, pos.y, pos.z, itemid, num)
    if ret == ErrorCode.OK then
      GameVM.Trigger:setLastCreateItemId(itemid)
      return objid
    end
    return 0
  end,
  destroyDropItem = function(self, objid)
    GameVM.World:despawnItemByObjid(objid)
  end,
  setCD = function(self, playerid, itemid, cd)
    GameVM.Player:setSkillCD(playerid, itemid, cd)
  end,
  enterCD = function(self, playerid, itemid)
    GameVM.Player:setSkillCD(playerid, itemid)
  end,
  getPosition = function(self, objid)
    local ret, x, y, z = GameVM.Actor:getPosition(objid)
    if ret == ErrorCode.OK then
      local pos = {
        x = x,
        y = y,
        z = z
      }
      return pos
    end
  end,
  setPosition = function(self, objid, pos)
    local x = pos.x
    local y = pos.y
    local z = pos.z
    GameVM.Actor:setPosition(objid, x, y, z)
  end,
  getItemNum = function(self, objid)
    local ret, num = GameVM.Item:getDropItemNum(objid)
    if ret == ErrorCode.OK then
      return num
    end
    return 0
  end,
  getEventItemNum = function(self, data)
    return data and data.EventTargetItemNum or CurEventParam.EventTargetItemNum
  end,
  getItemName = function(self, itemid)
    local ret, itemname = GameVM.Item:getItemName(itemid)
    if ret == ErrorCode.OK then
      return itemname
    end
    return ""
  end,
  getItemID = function(self, objid)
    local ret, itemid = GameVM.Item:getItemId(objid)
    if ret == ErrorCode.OK then
      return itemid
    end
    return 0
  end,
  playBodyEffectById = function(self, objid, particleId, scale)
    GameVM.Trigger:setLastCreateEffectId(particleId)
    return GameVM.Actor:playBodyEffectById(objid, particleId, scale)
  end,
  stopBodyEffectById = function(self, playerid, particleId)
    return GameVM.Actor:stopBodyEffectById(playerid, particleId)
  end,
  setBodyEffectScale = function(self, playerid, particleId, scale)
    return GameVM.Actor:setBodyEffectScale(playerid, particleId, scale)
  end,
  createProjectileByObjDir = function(self, objid, dir, itemid, speed)
    if not dir then
      return false
    end
    local ret, x, y, z = GameVM.Actor:getPosition(objid)
    if ret ~= ErrorCode.OK then
      return false
    end
    local ret, height = GameVM.Actor:getEyeHeight(objid)
    if ret == ErrorCode.OK then
      y = y + height
    end
    local ret, w, h = GameVM.Actor:getBodySize(objid)
    if ret == ErrorCode.OK and (dir.x ~= 0 or dir.z ~= 0) then
      local ratio = 1 / math.sqrt(dir.x * dir.x + dir.z * dir.z) * (w + 0.2)
      x = x + dir.x * ratio
      z = z + dir.z * ratio
    end
    return GameVM.World:spawnProjectileByDir(objid, itemid, x, y, z, dir.x, dir.y, dir.z, speed) == ErrorCode.OK
  end,
  randomItemID = function(self)
    local ret, itemid = GameVM.Item:randomItemID()
    if ret == ErrorCode.OK then
      return itemid
    end
    return 0
  end,
  randomProjectileID = function(self)
    local ret, actorid = GameVM.Item:randomProjectileID()
    if ret == ErrorCode.OK then
      return actorid
    end
    return 0
  end,
  getLastProjectileId = function(self)
    return self.lastProjectileId
  end,
  PlayAct = function(self, objid, animid, playmode)
    return GameVM.Item:playAct(objid, animid, playmode) == ErrorCode.OK
  end,
  getItemDesc = function(self, itemid)
    local ret, str = GameVM.Item:getItemDesc(itemid)
    return ret == ErrorCode.OK and str or ""
  end,
  GetAttr = function(self, itemid, attr)
    local ret, value = GameVM.Item:GetAttr(itemid, attr)
    if ret == ErrorCode.OK then
      return value
    end
    return 0
  end,
  CheckItem = function(self, itemid)
    return itemid
  end
}, class.Base)
class.define("TriggerItemVar", {
  constructor = function(self, objid)
    self.objid = objid
  end,
  Position = {
    get = function(self)
      if self.objid then
        return GameVM.Trigger.Item:getPosition(self.objid)
      end
    end,
    set = function(self, val)
      if self.objid then
        GameVM.Trigger.Item:setPosition(self.objid, val)
      end
    end
  }
}, class.Base)
