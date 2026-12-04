if not class then
  return
end
return class.define("ApiItem", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  getItemName = function(self, itemid)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.item.getItemName(itemid)
  end,
  getItemId = function(self, objid)
    local ret, itemid = self.Mini.actor.getItemId(objid)
    if ret ~= ErrorCode.OK then
      return ret
    end
    itemid = SSClassMainManager:TransfomCurrent2Origin(__modpacketid__, "item", itemid)
    return ErrorCode.OK, itemid
  end,
  getDropItemNum = function(self, objid)
    return self.Mini.actor.getDropItemNum(objid)
  end,
  randomItemID = function(self)
    local ret, itemid = self.Mini.item.randomItemID()
    if ret ~= ErrorCode.OK then
      return ret
    end
    itemid = SSClassMainManager:TransfomCurrent2Origin(__modpacketid__, "item", itemid)
    return ErrorCode.OK, itemid
  end,
  randomProjectileID = function(self)
    local ret, itemid = self.Mini.item.randomProjectileID()
    if ret ~= ErrorCode.OK then
      return ret
    end
    itemid = SSClassMainManager:TransfomCurrent2Origin(__modpacketid__, "item", itemid)
    return ErrorCode.OK, itemid
  end,
  getItemDesc = function(self, itemid)
    if not itemid or type(itemid) ~= "number" then
      return ErrorCode.FAILED
    end
    itemid = SSClassMainManager:TransfomCurrent2Origin(__modpacketid__, "item", itemid)
    local ret, str = self.Mini.item.getItemDesc(itemid)
    return ret, ret == ErrorCode.OK and str or ""
  end,
  GetAttr = function(self, itemid, attr)
    if not itemid or type(itemid) ~= "number" then
      return ErrorCode.FAILED
    end
    itemid = SSClassMainManager:TransfomCurrent2Origin(__modpacketid__, "item", itemid)
    return self.Mini.item.GetAttr(itemid, attr)
  end,
  playAct = function(self, objid, animid, playmode)
    return self.Mini.item.playAct(objid, animid, playmode)
  end
}, class.Actor)
