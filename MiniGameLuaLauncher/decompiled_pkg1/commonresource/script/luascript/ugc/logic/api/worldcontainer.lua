if not class then
  return
end
return class.define("ApiWorldContainer", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  addFurnace = function(self, x, y, z, blockid)
    return self.Mini.worldcontainer.addFurnace(x, y, z, blockid)
  end,
  removeFurnace = function(self, x, y, z)
    return self.Mini.worldcontainer.removeFurnace(x, y, z)
  end,
  checkFurnace = function(self, x, y, z)
    return self.Mini.worldcontainer.checkFurnace(x, y, z)
  end,
  getFurnaceHeatPercent = function(self, x, y, z, lev)
    lev = lev or 1
    return self.Mini.worldcontainer.getFurnaceHeatPercent(x, y, z, lev)
  end,
  getFurnaceMeltPercent = function(self, x, y, z)
    return self.Mini.worldcontainer.getFurnaceMeltPercent(x, y, z)
  end,
  addStorageBox = function(self, x, y, z, blockid)
    return self.Mini.worldcontainer.addStorageBox(x, y, z, blockid)
  end,
  removeStorageBox = function(self, x, y, z)
    return self.Mini.worldcontainer.removeStorageBox(x, y, z)
  end,
  checkStorage = function(self, x, y, z)
    return self.Mini.worldcontainer.checkStorage(x, y, z)
  end,
  clearStorageBox = function(self, x, y, z)
    return self.Mini.worldcontainer.clearStorageBox(x, y, z)
  end,
  checkStorageEmptyGrid = function(self, x, y, z, itemid)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.worldcontainer.checkStorageEmptyGrid(x, y, z, itemid)
  end,
  setStorageItem = function(self, x, y, z, offset, itemid, num)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.worldcontainer.setStorageItem(x, y, z, offset, itemid, num)
  end,
  getStorageItem = function(self, x, y, z, offset)
    local ret, itemid, itemnum = self.Mini.worldcontainer.getStorageItem(x, y, z, offset)
    if ret ~= ErrorCode.OK then
      return ret
    end
    itemid = SSClassMainManager:TransfomCurrent2Origin(__modpacketid__, "item", itemid)
    return ErrorCode.OK, itemid, itemnum
  end,
  addStorageItem = function(self, x, y, z, itemid, num)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.worldcontainer.addStorageItem(x, y, z, itemid, num)
  end,
  removeStorageItemByID = function(self, x, y, z, itemid, num)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.worldcontainer.removeStorageItemByID(x, y, z, itemid, num)
  end,
  removeStorageItemByIndex = function(self, x, y, z, offset, num)
    return self.Mini.worldcontainer.removeStorageItemByIndex(x, y, z, offset, num)
  end,
  addItemToContainer = function(self, x, y, z, itemid, num)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.worldcontainer.addItemToContainer(x, y, z, itemid, num)
  end,
  removeContainerItemByID = function(self, x, y, z, itemid, num)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.worldcontainer.removeContainerItemByID(x, y, z, itemid, num)
  end,
  clearContainer = function(self, x, y, z)
    return self.Mini.worldcontainer.clearContainer(x, y, z)
  end
}, class.Base)
