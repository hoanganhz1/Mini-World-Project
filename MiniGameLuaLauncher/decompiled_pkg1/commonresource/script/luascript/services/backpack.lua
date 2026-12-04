if not class then
  return
end
return class.define("Backpack", {
  constructor = function(self)
    self.BACKPACK_TYPE = {
      SHORTCUT = 1,
      INVENTORY = 2,
      EQUIP = 3
    }
  end,
  getBackpackObj = function(self, playerid)
    playerid = playerid and tonumber(playerid)
    if type(playerid) ~= "number" then
      return nil
    end
    local player
    if WorldMgr and WorldMgr.getPlayerByUin then
      player = WorldMgr:getPlayerByUin(playerid)
    elseif CurWorld and CurWorld:getActorMgr() then
      player = CurWorld:getActorMgr():findPlayerByUin(playerid)
    end
    if player then
      return player:getBackPack()
    end
    return nil
  end,
  getBackpackBarIDRange = function(self, bartype)
    if bartype == self.BACKPACK_TYPE.SHORTCUT then
      local start = ClientBackpack and ClientBackpack:getShortcutStartIndex() or SHORTCUT_START_INDEX
      return ErrorCode.OK, start, start + 7
    elseif bartype == self.BACKPACK_TYPE.INVENTORY then
      return ErrorCode.OK, 0, 29
    elseif bartype == self.BACKPACK_TYPE.EQUIP then
      return ErrorCode.OK, 8000, 8004
    end
    return ErrorCode.FAILED
  end,
  getBackpackBarSize = function(self, bartype)
    local ret, begid, endid = self:getBackpackBarIDRange(bartype)
    if ret == ErrorCode.OK then
      return ErrorCode.OK, endid - begid + 1
    end
    return ErrorCode.FAILED
  end,
  setGridItem = function(self, playerid, gridid, itemid, num, durability)
    num = num or 1
    durability = durability or -1
    if isTypeError("number", playerid, gridid, itemid, num, durability) then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getItemDef(itemid)
    if not def or def.ScriptMasking and def.ScriptMasking == 1 then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack then
      local gridobj = backpack:index2Grid(gridid)
      if gridobj then
        local num = gridobj:setItem(itemid, num, durability)
        if 0 < num then
          if backpack.afterChangeGrid then
            backpack:afterChangeGrid(gridid)
          end
          return ErrorCode.OK
        end
      end
    end
    return ErrorCode.FAILED
  end,
  removeGridItem = function(self, playerid, gridid, num)
    num = num or 9999999
    if isTypeError("number", playerid, gridid) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and gridid then
      backpack:removeItem(gridid, num)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  removeGridItemByItemID = function(self, playerid, itemid, num)
    num = num or 9999999
    if isTypeError("number", playerid, itemid, num) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and itemid then
      local grid = backpack:index2Grid(MOUSE_PICKITEM_INDEX)
      if grid and grid:getItemID() == itemid then
        local shutitemNum = grid:getNum()
        if num <= shutitemNum then
          shutitemNum = num
          num = 0
        else
          num = num - shutitemNum
        end
        backpack:removeItem(MOUSE_PICKITEM_INDEX, shutitemNum)
      end
      if 0 < num then
        num = backpack:removeItemInNormalPack(itemid, num)
      end
      return ErrorCode.OK, num
    end
    return ErrorCode.FAILED
  end,
  clearPack = function(self, playerid, bartype, reason)
    if isTypeError("number", playerid, bartype) then
      return ErrorCode.FAILED
    end
    local ret, begid = self:getBackpackBarIDRange(bartype)
    if ret == ErrorCode.OK then
      local backpack = self:getBackpackObj(playerid)
      if backpack then
        backpack:clearPackByType(begid, reason or "developer_default")
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  clearAllPack = function(self, playerid, reason)
    if isTypeError("number", playerid) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack then
      backpack:clearPack(reason or "developer_default")
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  moveGridItem = function(self, playerid, gridsrc, griddst, num)
    num = num or 99999999
    if isTypeError("number", playerid, gridsrc, griddst, num) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and gridsrc and griddst then
      local ret = backpack:moveItem(gridsrc, griddst, num)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  swapGridItem = function(self, playerid, gridsrc, griddst)
    if isTypeError("number", playerid, gridsrc, griddst) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and gridsrc and griddst then
      backpack:swapItem(gridsrc, griddst)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  enoughSpaceForItem = function(self, playerid, itemid, num)
    num = num or 1
    if isTypeError("number", playerid, itemid, num) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and itemid then
      local rt = backpack:enoughGridForItem(itemid, num)
      if rt then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  calcSpaceNumForItem = function(self, playerid, itemid)
    if isTypeError("number", playerid, itemid) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and itemid then
      local num = backpack:enoughGridForItemMaxNum(itemid, 0)
      return ErrorCode.OK, num
    end
    return ErrorCode.FAILED
  end,
  getBackpackBarValidList = function(self, playerid, bartype)
    if isTypeError("number", playerid, bartype) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack then
      local ret, begid, endid = self:getBackpackBarIDRange(bartype)
      if ret ~= ErrorCode.OK then
        return ErrorCode.FAILED
      end
      local arr = {}
      local num = 0
      for gridid = begid, endid do
        local itemid = backpack:getGridItem(gridid)
        if 0 < itemid then
          num = num + 1
          arr[num] = gridid
        end
      end
      return ErrorCode.OK, num, arr
    end
    return ErrorCode.FAILED
  end,
  getBackpackBarItemList = function(self, playerid, bartype)
    if isTypeError("number", playerid, bartype) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack then
      local ret, begid, endid = self:getBackpackBarIDRange(bartype)
      if ret ~= ErrorCode.OK then
        return ErrorCode.FAILED
      end
      local items = {}
      for gridid = begid, endid do
        local itemid = backpack:getGridItem(gridid)
        if 0 < itemid then
          items[itemid] = true
        end
      end
      local arr = {}
      local num = 0
      for itemid in pairs(items) do
        num = num + 1
        arr[num] = itemid
      end
      return ErrorCode.OK, num, arr
    end
    return ErrorCode.FAILED
  end,
  hasItemByBackpackBar = function(self, playerid, bartype, itemid)
    if isTypeError("number", playerid, bartype, itemid) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and itemid then
      local ret, begid, endid = self:getBackpackBarIDRange(bartype)
      if ret ~= ErrorCode.OK then
        return ErrorCode.FAILED, nil
      end
      for gridid = begid, endid do
        if itemid == backpack:getGridItem(gridid) then
          return ErrorCode.OK, gridid
        end
      end
    end
    return ErrorCode.FAILED, nil
  end,
  getItemNumByBackpackBar = function(self, playerid, bartype, itemid)
    if isTypeError("number", playerid, bartype, itemid) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and itemid then
      local ret, begid, endid = self:getBackpackBarIDRange(bartype)
      if ret ~= ErrorCode.OK then
        return ErrorCode.FAILED
      end
      local num = 0
      local arr = {}
      local arridx = 1
      for gridid = begid, endid do
        local gridobj = backpack:index2Grid(gridid)
        if gridobj and gridobj:getItemID() == itemid then
          num = num + gridobj:getNum()
          arr[arridx] = gridid
          arridx = arridx + 1
        end
      end
      return ErrorCode.OK, num, arr
    end
    return ErrorCode.FAILED
  end,
  getGridItemID = function(self, playerid, gridid)
    if isTypeError("number", playerid, gridid) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and gridid then
      local gridobj = backpack:index2Grid(gridid)
      if gridobj then
        local itemid = gridobj:getItemID()
        local num = gridobj:getNum()
        return ErrorCode.OK, itemid, num
      end
    end
    return ErrorCode.FAILED
  end,
  getGridItemName = function(self, playerid, gridid)
    if isTypeError("number", playerid, gridid) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and gridid then
      local name = backpack:getGridItemName(gridid)
      return ErrorCode.OK, name
    end
    return ErrorCode.FAILED
  end,
  getGridStack = function(self, playerid, gridid)
    if isTypeError("number", playerid, gridid) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and gridid then
      local gridobj = backpack:index2Grid(gridid)
      if gridobj then
        local num = gridobj:getNum()
        local maxstack = gridobj:getMaxStack()
        return ErrorCode.OK, num, maxstack
      end
    end
    return ErrorCode.FAILED
  end,
  getGridDurability = function(self, playerid, gridid)
    if isTypeError("number", playerid, gridid) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and gridid then
      local durcur = backpack:getGridDuration(gridid)
      local durmax = backpack:getGridMaxDuration(gridid)
      return ErrorCode.OK, durcur, durmax
    end
    return ErrorCode.FAILED
  end,
  getGridEnchantList = function(self, playerid, gridid)
    if isTypeError("number", playerid, gridid) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and gridid then
      local arr = {}
      local num = backpack:getGridEnchantNum(gridid)
      if 0 < num then
        for index = 1, num do
          arr[index] = backpack:getGridEnchantId(gridid, index - 1)
        end
      end
      return ErrorCode.OK, num, arr
    end
    return ErrorCode.FAILED
  end,
  getGridToolType = function(self, playerid, gridid)
    if isTypeError("number", playerid, gridid) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and gridid then
      local type = backpack:getGridToolType(gridid)
      return ErrorCode.OK, type
    end
    return ErrorCode.FAILED
  end,
  addItem = function(self, playerid, itemid, num)
    if isTypeError("number", playerid, itemid, num) then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getItemDef(itemid)
    if not def or def.ScriptMasking and def.ScriptMasking == 1 then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack then
      local successNum = backpack:addItem(itemid, num)
      return ErrorCode.OK, successNum
    end
    return ErrorCode.FAILED
  end,
  discardItem = function(self, playerid, gridid, num)
    if isTypeError("number", playerid, gridid, num) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and gridid and num then
      backpack:discardItem(gridid, num)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getGridNum = function(self, playerid, gridid)
    if isTypeError("number", playerid, gridid) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and gridid then
      local num = backpack:getGridNum(gridid)
      return ErrorCode.OK, num
    end
    return ErrorCode.FAILED
  end,
  actEquipUpByResID = function(self, playerid, resid)
    if isTypeError("number", playerid, resid) then
      return ErrorCode.FAILED
    end
    if resid <= 0 then
      return ErrorCode.FAILED
    end
    local has = false
    local frompos
    local topos = 0
    has, frompos = self:hasItemByBackpackBar(playerid, self.BACKPACK_TYPE.SHORTCUT, resid)
    if has == ErrorCode.FAILED then
      has, frompos = self:hasItemByBackpackBar(playerid, self.BACKPACK_TYPE.INVENTORY, resid)
    end
    if has == ErrorCode.FAILED or frompos == nil then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack then
      local offest = {
        [8] = 0,
        [9] = 1,
        [10] = 2,
        [11] = 3,
        [16] = 4
      }
      local dragitemtype = backpack:getGridToolType(frompos)
      if offest[dragitemtype] then
        topos = EQUIP_START_INDEX + offest[dragitemtype]
      else
        return ErrorCode.FAILED
      end
      if 0 < topos then
        if backpack:index2Grid(topos) then
          backpack:swapItem(frompos, topos)
        else
          backpack:moveItem(frompos, topos, 1)
        end
        return ErrorCode.OK, topos
      end
    end
    return ErrorCode.FAILED
  end,
  actEquipOffByEquipID = function(self, playerid, equipid)
    equipid = equipid and tonumber(equipid)
    if isTypeError("number", playerid, equipid) then
      return ErrorCode.FAILED
    end
    local backpack = self:getBackpackObj(playerid)
    if backpack and equipid then
      equipid = equipid + EQUIP_START_INDEX
      if equipid < 8000 or 8004 < equipid then
        return ErrorCode.FAILED
      end
      local dragitemtype = backpack:getGridToolType(equipid)
      if 0 < dragitemtype then
        local has = false
        local topos
        has, topos = self:hasItemByBackpackBar(playerid, self.BACKPACK_TYPE.SHORTCUT, 0)
        if has == ErrorCode.FAILED then
          has, topos = self:hasItemByBackpackBar(playerid, self.BACKPACK_TYPE.INVENTORY, 0)
        end
        if topos ~= nil then
          backpack:moveItem(equipid, topos, 1)
        else
          backpack:discardItem(equipid, 1)
        end
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  actCreateEquip = function(self, playerid, resid)
    if isTypeError("number", playerid, resid) then
      return ErrorCode.FAILED
    end
    local player
    if WorldMgr and WorldMgr.getPlayerByUin then
      player = WorldMgr:getPlayerByUin(playerid)
    elseif CurWorld and CurWorld:getActorMgr() then
      player = CurWorld:getActorMgr():findPlayerByUin(playerid)
    end
    if player and resid then
      if player:isEquipByResID(resid) == false then
        local backpack = self:getBackpackObj(playerid)
        local itemDef = DefMgr:getToolDef(resid)
        if itemDef then
          local tarpos = -1
          local offest = {
            [8] = 0,
            [9] = 1,
            [10] = 2,
            [11] = 3,
            [16] = 4
          }
          if offest[itemDef.Type] then
            tarpos = EQUIP_START_INDEX + offest[itemDef.Type]
          else
            return ErrorCode.FAILED
          end
          local has = false
          local topos = 0
          has, topos = self:hasItemByBackpackBar(playerid, self.BACKPACK_TYPE.SHORTCUT, 0)
          if has == ErrorCode.FAILED then
            has, topos = self:hasItemByBackpackBar(playerid, self.BACKPACK_TYPE.INVENTORY, 0)
          end
          if has == ErrorCode.OK then
            backpack:moveItem(tarpos, topos, 1)
          else
            backpack:discardItem(tarpos, 1)
          end
          backpack:addItemToEquip(resid, tarpos, 1)
          return ErrorCode.OK
        end
      else
        local succ, num = self:addItem(playerid, resid, 1)
        if succ == ErrorCode.OK and 0 < num then
          return ErrorCode.OK
        else
          local x, y, z = player:getPosition(0, 0, 0)
          local ret, objid = CurWorld:spawnItem(x / 100, y / 100, z / 100, resid, 1)
          if ret == ErrorCode.OK then
            return ErrorCode.OK
          end
        end
      end
    end
    return ErrorCode.FAILED
  end,
  actDestructEquip = function(self, playerid, equipid)
    if isTypeError("number", playerid, equipid) then
      return ErrorCode.FAILED
    end
    if 0 <= equipid and equipid <= 4 then
      local backpack = self:getBackpackObj(playerid)
      if backpack then
        backpack:removeItemFromEquip(equipid + EQUIP_START_INDEX, 1)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  PlayShortCutIxEffect = function(self, playerid, effectid, scale)
    if isTypeError("number", playerid, effectid, scale) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    table.insert(tdata, "SetPlayerShortcutIxEffect")
    table.insert(tdata, playerid)
    local def = DefMgr:getParticleDef(effectid)
    if def then
      table.insert(tdata, def.EffectName)
      table.insert(tdata, scale)
      local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.ITEM_PLAY_MOTION, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  StopShortCutIxEffect = function(self, playerid, effectid)
    if isTypeError("number", playerid, effectid) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    table.insert(tdata, "StopPlayerShortcutIxEffect")
    table.insert(tdata, playerid)
    local def = DefMgr:getParticleDef(effectid)
    if def then
      table.insert(tdata, def.EffectName)
      local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.ITEM_PLAY_MOTION, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  PlayShortCutItemEffect = function(self, playerid, itemid, effectid, scale)
    if isTypeError("number", playerid, itemid, effectid, scale) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    table.insert(tdata, "SetPlayerShortcutItemEffect")
    table.insert(tdata, playerid)
    table.insert(tdata, itemid)
    local def = DefMgr:getParticleDef(effectid)
    if def then
      table.insert(tdata, def.EffectName)
      table.insert(tdata, scale)
      local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.ITEM_PLAY_MOTION, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  StopShortCutItemEffect = function(self, playerid, itemid, effectid)
    if isTypeError("number", playerid, itemid, effectid) then
      return ErrorCode.FAILED
    end
    local tdata = {}
    table.insert(tdata, "StopPlayerShortcutItemEffect")
    table.insert(tdata, playerid)
    table.insert(tdata, itemid)
    local def = DefMgr:getParticleDef(effectid)
    if def then
      table.insert(tdata, def.EffectName)
      local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.ITEM_PLAY_MOTION, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
