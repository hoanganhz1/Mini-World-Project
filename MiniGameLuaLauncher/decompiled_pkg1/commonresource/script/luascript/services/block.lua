if not class then
  return
end
return class.define("Block", {
  constructor = function(self)
    self.blocklist = {}
  end,
  is2Sizeblock = function(self, id)
    if id == 582 or id == 722 or id == 883 or id == 828 or id == 884 or id == 885 or id == 1180 then
      return true
    end
    local def = DefMgr:getBlockDef(id, false)
    if def and def.MultiGridsBlockType then
      return true
    end
    return false
  end,
  attr_get = function(self, x, y, z, blockid)
    return ErrorCode.FAILED
  end,
  attr_set = function(self, x, y, z, blockid, data)
    return ErrorCode.FAILED
  end,
  isSolidBlock = function(self, x, y, z)
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld then
      local result = CurWorld:isBlockSolid(x, y, z)
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  isLiquidBlock = function(self, x, y, z)
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld then
      local result = CurWorld:isBlockLiquid(x, y, z)
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  isAirBlock = function(self, x, y, z)
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld then
      local result = CurWorld:isBlockAir(x, y, z)
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getBlockID = function(self, x, y, z)
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld then
      local blockid = CurWorld:getBlockID(x, y, z)
      return ErrorCode.OK, blockid
    end
    return ErrorCode.FAILED
  end,
  setBlockAll = function(self, x, y, z, blockid, data)
    if not blockid then
      return ErrorCode.FAILED
    end
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getItemDef(blockid)
    if not def or def.ScriptMasking and def.ScriptMasking == 1 then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    data = data or 0
    if CurWorld and blockid then
      if self:is2Sizeblock(blockid) then
        CurWorld:setBlockEx(blockid, x, y, z, data)
      else
        CurWorld:setBlockAll(x, y, z, blockid, data, 3)
      end
      CurWorld:OnBlockChangedByManual()
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  destroyBlock = function(self, x, y, z, dropitem)
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    dropitem = dropitem or false
    if CurWorld then
      CurWorld:destroyBlockEx(x, y, z, dropitem)
      CurWorld:OnBlockChangedByManual()
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  placeBlock = function(self, blockid, x, y, z, face, color)
    if not blockid then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getItemDef(blockid)
    if not def or def.ScriptMasking and def.ScriptMasking == 1 then
      return ErrorCode.FAILED
    end
    local blockdef = DefMgr:getBlockDef(blockid)
    if not blockdef or 1 > blockdef.TriggerType and blockdef.TriggerType > 5 then
      return ErrorCode.FAILED
    end
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    face = face or 0
    color = color or -1
    if 0 <= color and IsColorBlock(blockid) then
      local colorStr = string.format("%x", color)
      local lackLen = 6 - string.len(colorStr)
      if 0 < lackLen then
        for i = 1, lackLen do
          colorStr = "0" .. colorStr
        end
      else
        colorStr = string.sub(colorStr, 1, 6)
      end
      color = tonumber(colorStr, 16)
      color = getSimilarColor(color)
      local newblockid, data = GetBlockInfoFromColor(color)
      return self:setBlockAll(x, y, z, newblockid, data)
    else
      local ret, data = self:getBlockDataByDir(blockid, face)
      return self:setBlockAll(x, y, z, blockid, data)
    end
    return ErrorCode.FAILED
  end,
  replaceBlock = function(self, blockid, x, y, z, face, color)
    if not blockid then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getItemDef(blockid)
    if not def or def.ScriptMasking and def.ScriptMasking == 1 then
      return ErrorCode.FAILED
    end
    local blockdef = DefMgr:getBlockDef(blockid)
    if not blockdef or 1 > blockdef.TriggerType and blockdef.TriggerType > 5 then
      return ErrorCode.FAILED
    end
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    face = face or 0
    color = color or -1
    if 0 <= color and IsColorBlock(blockid) then
      local colorStr = string.format("%x", color)
      local lackLen = 6 - string.len(colorStr)
      if 0 < lackLen then
        for i = 1, lackLen do
          colorStr = "0" .. colorStr
        end
      else
        colorStr = string.sub(colorStr, 1, 6)
      end
      color = tonumber(colorStr, 16)
      color = getSimilarColor(color)
      local newblockid, data = GetBlockInfoFromColor(color)
      if CurWorld and newblockid then
        if self:is2Sizeblock(newblockid) then
          CurWorld:setBlockEx(newblockid, x, y, z, data)
        else
          CurWorld:setBlockAll(x, y, z, newblockid, data)
        end
        CurWorld:OnBlockChangedByManual()
        return ErrorCode.OK
      end
    elseif CurWorld and blockid then
      CurWorld:setBlockEx(blockid, x, y, z, face)
      CurWorld:OnBlockChangedByManual()
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setBlockData = function(self, x, y, z, data)
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld then
      CurWorld:setBlockData(x, y, z, data)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getBlockData = function(self, x, y, z)
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld then
      local data = CurWorld:getBlockData(x, y, z)
      return ErrorCode.OK, data
    end
    return ErrorCode.FAILED
  end,
  setBlockSettingAttState = function(self, blockid, atttype, switch)
    if CurWorld then
      local tdata = {}
      tdata[1] = "blockattr"
      tdata[2] = {
        id = blockid,
        attr = atttype,
        switch = switch
      }
      local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.TRIGGERSTATEATTR, tdata)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getBlockSettingAttState = function(self, blockid, atttype)
    if CurWorld then
      return ErrorCode.OK, CurWorld:getBlockSettingAttStatus(blockid, atttype)
    end
    return ErrorCode.FAILED
  end,
  getBlockSwitchStatus = function(self, x, y, z)
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld then
      return ErrorCode.OK, CurWorld:getFuncBlockTrigger(x, y, z)
    end
    return ErrorCode.FAILED
  end,
  setBlockSwitchStatus = function(self, x, y, z, isactive)
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld then
      CurWorld:setFuncBlockTrigger(x, y, z, isactive)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  convertBlockDirToData = function(self, blockid, data, dir)
    if data == 0 then
      return self:getBlockDataByDir(blockid, dir)
    end
    if CurWorld then
      return ErrorCode.OK, CurWorld:convertDirToData(blockid, data, dir)
    end
    return ErrorCode.OK, data
  end,
  getBlockDataByDir = function(self, blockid, dir)
    if CurWorld then
      dir = dir or 0
      return ErrorCode.OK, CurWorld:getBlockDataByDir(blockid, dir)
    end
    return ErrorCode.FAILED
  end,
  getBlockPowerStatus = function(self, x, y, z)
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if CurWorld then
      return ErrorCode.OK, CurWorld:IsBlockInPowered(x, y, z)
    end
    return ErrorCode.FAILED
  end,
  randomBlockID = function(self)
    if #self.blocklist == 0 then
      local num = BlockDefCsv:getNum()
      for i = 1, num do
        local def = BlockDefCsv:get(i - 1, false)
        if def and 0 < def.ID and 1 <= def.TriggerType and def.TriggerType <= 5 then
          local itemdef = DefMgr:getItemDef(def.ID)
          if itemdef and itemdef.ScriptMasking ~= 1 then
            table.insert(self.blocklist, def.ID)
          end
        end
      end
    end
    local size = #self.blocklist
    if 0 < size then
      local ss = tostring(os.time() + math.random(90000)):reverse():sub(1, 6)
      math.randomseed(tonumber(ss))
      local idx = math.random(size)
      local blockid = self.blocklist[idx]
      return ErrorCode.OK, blockid
    end
    return ErrorCode.FAILED
  end,
  GetBlockDefName = function(self, blockid)
    blockid = tonumber(blockid)
    if not blockid then
      return ErrorCode.FAILED
    end
    local blockdef = BlockDefCsv:get(blockid)
    if blockdef then
      return ErrorCode.OK, blockdef.Name
    end
    return ErrorCode.FAILED
  end,
  GetBlockDefDesc = function(self, blockid)
    blockid = tonumber(blockid)
    if not blockid then
      return ErrorCode.FAILED
    end
    local itemdef = DefMgr:getItemDef(blockid)
    if itemdef then
      return ErrorCode.OK, itemdef.Desc
    end
    return ErrorCode.FAILED
  end,
  PlayAct = function(self, x, y, z, animid, playmode)
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z), playmode) then
      return ErrorCode.FAILED
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    local tdata = {}
    table.insert(tdata, "block")
    table.insert(tdata, x)
    table.insert(tdata, y)
    table.insert(tdata, z)
    table.insert(tdata, animid)
    table.insert(tdata, playmode)
    local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.ITEM_PLAY_ANIM, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  ReplaceBluePrint = function(self, x, y, z, blueprint, angle, mirror, placeMode)
    if isTypeError("number", x, y, z, angle) then
      return ErrorCode.FAILED
    end
    if isTypeError("boolean", mirror, placeMode) then
      return ErrorCode.FAILED
    end
    if isTypeError("string", blueprint) then
      return ErrorCode.FAILED
    end
    if UGCBluePrintMgrIns then
      local m = string.split(blueprint, ",")
      if type(m) ~= "table" or #m < 2 then
        return ErrorCode.FAILED
      end
      local typ = tonumber(m[1])
      local key = tostring(m[2])
      UGCBluePrintMgrIns:BuildBluePrintByKeyForTrigger(x, y, z, key, typ, angle or 0, mirror or false, placeMode or false)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
