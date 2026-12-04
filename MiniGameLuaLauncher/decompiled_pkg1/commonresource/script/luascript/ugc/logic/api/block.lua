if not class then
  return
end
return class.define("ApiBlock", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  listento = function(self, eid, func)
  end,
  isSolidBlock = function(self, x, y, z)
    return self.Mini.block.isSolidBlock(x, y, z)
  end,
  isLiquidBlock = function(self, x, y, z)
    return self.Mini.block.isLiquidBlock(x, y, z)
  end,
  isAirBlock = function(self, x, y, z)
    return self.Mini.block.isAirBlock(x, y, z)
  end,
  getBlockID = function(self, x, y, z)
    local ret, blockid = self.Mini.block.getBlockID(x, y, z)
    if ret ~= ErrorCode.OK then
      return ret
    end
    blockid = SSClassMainManager:TransfomCurrent2Origin(__modpacketid__, "block", blockid)
    return ErrorCode.OK, blockid
  end,
  setBlockAll = function(self, x, y, z, blockid, data)
    data = data or 0
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.block.setBlockAll(x, y, z, blockid, data, 3)
  end,
  getBlockData = function(self, x, y, z)
    return self.Mini.block.getBlockData(x, y, z)
  end,
  destroyBlock = function(self, x, y, z, dropitem)
    return self.Mini.block.destroyBlock(x, y, z, dropitem)
  end,
  placeBlock = function(self, blockid, x, y, z, face, color)
    face = face or 0
    color = color or -1
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.block.placeBlock(blockid, x, y, z, face, color)
  end,
  replaceBlock = function(self, blockid, x, y, z, face, color)
    face = face or 0
    color = color or -1
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.block.replaceBlock(blockid, x, y, z, face, color)
  end,
  setBlockAllForUpdate = function(self, x, y, z, blockid)
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.block.setBlockAll(x, y, z, blockid, 0, 1)
  end,
  setBlockAllForNotify = function(self, x, y, z, blockid)
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.block.setBlockAll(x, y, z, blockid, 0, 2)
  end,
  setBlockSettingAttState = function(self, blockid, attrtype, switch)
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.block.setBlockSettingAttState(blockid, attrtype, switch)
  end,
  getBlockSettingAttState = function(self, blockid, attrtype)
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.block.getBlockSettingAttState(blockid, attrtype)
  end,
  getBlockSwitchStatus = function(self, pos)
    if not pos then
      return ErrorCode.FAILED
    end
    return self.Mini.block.getBlockSwitchStatus(pos.x, pos.y, pos.z)
  end,
  setBlockSwitchStatus = function(self, pos, isactive)
    if not pos then
      return ErrorCode.FAILED
    end
    return self.Mini.block.setBlockSwitchStatus(pos.x, pos.y, pos.z, isactive)
  end,
  convertBlockDirToData = function(self, blockid, data, dir)
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.block.convertBlockDirToData(blockid, data, dir)
  end,
  getBlockDataByDir = function(self, blockid, dir)
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.block.getBlockDataByDir(blockid, dir)
  end,
  getBlockPowerStatus = function(self, pos)
    if not pos then
      return ErrorCode.FAILED
    end
    return self.Mini.block.getBlockPowerStatus(pos.x, pos.y, pos.z)
  end,
  randomBlockID = function(self)
    local ret, blockid = self.Mini.block.randomBlockID()
    if ret ~= ErrorCode.OK then
      return ret
    end
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return ErrorCode.OK, blockid
  end,
  GetBlockDefName = function(self, blockid)
    if blockid and type(blockid) == "number" then
      blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
      return self.Mini.block.GetBlockDefName(blockid)
    end
    return ErrorCode.FAILED
  end,
  GetBlockDefDesc = function(self, blockid)
    if blockid and type(blockid) == "number" then
      blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
      return self.Mini.block.GetBlockDefDesc(blockid)
    end
    return ErrorCode.FAILED
  end,
  GetBlockFacade = function(self, blockid)
    if blockid and type(blockid) == "number" then
      blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
      return ErrorCode.OK, "block_" .. blockid
    end
    return ErrorCode.FAILED
  end,
  PlayAct = function(self, x, y, z, animid, playmode)
    return self.Mini.block.PlayAct(x, y, z, animid, playmode)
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
    return self.Mini.block.ReplaceBluePrint(x, y, z, blueprint, angle, mirror, placeMode)
  end
}, class.Base)
