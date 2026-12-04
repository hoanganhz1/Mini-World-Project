if not class then
  return
end
return class.define("ApiBackpack", {
  constructor = function(self)
    self.wrapper = wrapper
    self.Mini = self.wrapper.stub
  end,
  getBackpackBarIDRange = function(self, bartype)
    return self.Mini.backpack.getBackpackBarIDRange(bartype)
  end,
  getBackpackBarSize = function(self, bartype)
    return self.Mini.backpack.getBackpackBarSize(bartype)
  end,
  setGridItem = function(self, playerid, gridid, itemid, num, durability)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.backpack.setGridItem(playerid, gridid, itemid, num, durability)
  end,
  removeGridItem = function(self, playerid, gridid, num)
    return self.Mini.backpack.removeGridItem(playerid, gridid, num)
  end,
  removeGridItemByItemID = function(self, playerid, itemid, num)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.backpack.removeGridItemByItemID(playerid, itemid, num)
  end,
  clearPack = function(self, playerid, bartype)
    return self.Mini.backpack.clearPack(playerid, bartype)
  end,
  clearAllPack = function(self, playerid)
    return self.Mini.backpack.clearAllPack(playerid)
  end,
  moveGridItem = function(self, playerid, gridsrc, griddst, num)
    return self.Mini.backpack.moveGridItem(playerid, gridsrc, griddst, num)
  end,
  swapGridItem = function(self, playerid, gridsrc, griddst)
    return self.Mini.backpack.swapGridItem(playerid, gridsrc, griddst)
  end,
  enoughSpaceForItem = function(self, playerid, itemid, num)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.backpack.enoughSpaceForItem(playerid, itemid, num)
  end,
  calcSpaceNumForItem = function(self, playerid, itemid)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.backpack.calcSpaceNumForItem(playerid, itemid)
  end,
  getBackpackBarValidList = function(self, playerid, bartype)
    return self.Mini.backpack.getBackpackBarValidList(playerid, bartype)
  end,
  getBackpackBarItemList = function(self, playerid, bartype)
    return self.Mini.backpack.getBackpackBarItemList(playerid, bartype)
  end,
  hasItemByBackpackBar = function(self, playerid, bartype, itemid)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.backpack.hasItemByBackpackBar(playerid, bartype, itemid)
  end,
  getItemNumByBackpackBar = function(self, playerid, bartype, itemid)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.backpack.getItemNumByBackpackBar(playerid, bartype, itemid)
  end,
  getGridItemID = function(self, playerid, gridid)
    return self.Mini.backpack.getGridItemID(playerid, gridid)
  end,
  getGridItemName = function(self, playerid, gridid)
    return self.Mini.backpack.getGridItemName(playerid, gridid)
  end,
  getGridStack = function(self, playerid, gridid)
    return self.Mini.backpack.getGridStack(playerid, gridid)
  end,
  getGridDurability = function(self, playerid, gridid)
    return self.Mini.backpack.getGridDurability(playerid, gridid)
  end,
  getGridEnchantList = function(self, playerid, gridid)
    return self.Mini.backpack.getGridEnchantList(playerid, gridid)
  end,
  getGridToolType = function(self, playerid, gridid)
    return self.Mini.backpack.getGridToolType(playerid, gridid)
  end,
  addItem = function(self, playerid, itemid, num)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.backpack.addItem(playerid, itemid, num)
  end,
  discardItem = function(self, playerid, gridid, num)
    return self.Mini.backpack.discardItem(playerid, gridid, num)
  end,
  getGridNum = function(self, playerid, gridid)
    return self.Mini.backpack.getGridNum(playerid, gridid)
  end,
  actEquipUpByResID = function(self, playerid, itemid)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.backpack.actEquipUpByResID(playerid, itemid)
  end,
  actEquipOffByEquipID = function(self, playerid, equipid)
    return self.Mini.backpack.actEquipOffByEquipID(playerid, equipid)
  end,
  actCreateEquip = function(self, playerid, itemid)
    itemid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "item", itemid)
    return self.Mini.backpack.actCreateEquip(playerid, itemid)
  end,
  actDestructEquip = function(self, playerid, equipid)
    return self.Mini.backpack.actDestructEquip(playerid, equipid)
  end,
  PlayShortCutIxEffect = function(self, playerid, effectid, scale)
    return self.Mini.backpack.PlayShortCutIxEffect(playerid, effectid, scale)
  end,
  StopShortCutIxEffect = function(self, playerid, effectid)
    return self.Mini.backpack.StopShortCutIxEffect(playerid, effectid)
  end,
  PlayShortCutItemEffect = function(self, playerid, itemid, effectid, scale)
    return self.Mini.backpack.PlayShortCutItemEffect(playerid, itemid, effectid, scale)
  end,
  StopShortCutItemEffect = function(self, playerid, itemid, effectid)
    return self.Mini.backpack.StopShortCutItemEffect(playerid, itemid, effectid)
  end
}, class.Base)
