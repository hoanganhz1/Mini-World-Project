if not class then
  return
end
return class.define("ApiArea", {
  constructor = function(self)
    self.Mini = wrapper.stub
    self.ObjTypeToIdx = {
      [OBJ_TYPE.OBJTYPE_PLAYER] = 0,
      [OBJ_TYPE.OBJTYPE_CREATURE] = 1,
      [OBJ_TYPE.OBJTYPE_DROPITEM] = 2,
      [OBJ_TYPE.OBJTYPE_MISSILE] = 3
    }
  end,
  createAreaRect = function(self, pos, dim)
    return self.Mini.area.createAreaRect(pos, dim)
  end,
  createAreaRectByRange = function(self, posBeg, posEnd)
    return self.Mini.area.createAreaRectByRange(posBeg, posEnd)
  end,
  destroyArea = function(self, areaid)
    return self.Mini.area.destroyArea(areaid)
  end,
  createAreaRectForTemp = function(self, posBeg, posEnd)
    return self.Mini.area.createAreaRectForTemp(posBeg, posEnd)
  end,
  getAreaByPos = function(self, pos)
    return self.Mini.area.getAreaByPos(pos)
  end,
  offsetArea = function(self, areaid, x, y, z)
    return self.Mini.area.offsetArea(areaid, x, y, z)
  end,
  expandArea = function(self, areaid, x, y, z)
    return self.Mini.area.expandArea(areaid, x, y, z)
  end,
  getAreaCenter = function(self, areaid)
    return self.Mini.area.getAreaCenter(areaid)
  end,
  getAreaRectLength = function(self, areaid)
    return self.Mini.area.getAreaRectLength(areaid)
  end,
  getAreaRectRange = function(self, areaid)
    return self.Mini.area.getAreaRectRange(areaid)
  end,
  getRandomPos = function(self, areaid)
    return self.Mini.area.getRandomPos(areaid)
  end,
  objInArea = function(self, areaid, objid)
    return self.Mini.area.objInArea(areaid, objid)
  end,
  blockInArea = function(self, areaid, blockid)
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.area.blockInArea(areaid, blockid)
  end,
  posInArea = function(self, pos, areaid)
    return self.Mini.area.posInArea(pos, areaid)
  end,
  getAreaPlayers = function(self, areaid)
    return self.Mini.area.getAreaPlayers(areaid)
  end,
  getAreaCreatures = function(self, areaid)
    return self.Mini.area.getAreaCreatures(areaid)
  end,
  fillBlock = function(self, areaid, blockid, face)
    face = face or 0
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.area.fillBlock(areaid, blockid, face)
  end,
  clearAllBlock = function(self, areaid, blockid)
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.area.clearAllBlock(areaid, blockid)
  end,
  cloneArea = function(self, areaid, deststartpos)
    return self.Mini.area.cloneArea(areaid, deststartpos)
  end,
  getPosOffset = function(self, srcpos, dim)
    return self.Mini.area.getPosOffset(srcpos, dim)
  end,
  replaceAreaBlock = function(self, areaid, srcblockid, destblockid, face)
    face = face or 0
    srcblockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", srcblockid)
    destblockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", destblockid)
    return self.Mini.area.replaceAreaBlock(areaid, srcblockid, destblockid, face)
  end,
  blockInAreaRange = function(self, blockid, posbeg, posend)
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.area.blockInAreaRange(blockid, posbeg, posend)
  end,
  getAllObjsInAreaRange = function(self, posbeg, posend, objtype)
    local objtypeidx = self.ObjTypeToIdx[objtype]
    if not objtypeidx then
      return ErrorCode.FAILED
    end
    return self.Mini.area.getAllObjsInAreaRange(posbeg, posend, objtypeidx)
  end,
  getAllObjsInAreaRangeByObjTypes = function(self, posbeg, posend, objtypes)
    if not objtypes then
      return ErrorCode.FAILED
    end
    local objtypeidxs = {}
    if type(objtypes) == "table" then
      for _, val in ipairs(objtypes) do
        local oidx = self.ObjTypeToIdx[val]
        if oidx then
          table.insert(objtypeidxs, oidx)
        end
      end
    else
      local oidx = self.ObjTypeToIdx[objtypes]
      if oidx then
        table.insert(objtypeidxs, oidx)
      end
    end
    if not next(objtypeidxs) then
      return ErrorCode.FAILED
    end
    return self.Mini.area.getAllObjsInAreaRangByTypes(posbeg, posend, objtypeidxs)
  end,
  getAllPlayersInAreaRange = function(self, posbeg, posend)
    return self:getAllObjsInAreaRange(posbeg, posend, OBJ_TYPE.OBJTYPE_PLAYER)
  end,
  getAllCreaturesInAreaRange = function(self, posbeg, posend)
    return self:getAllObjsInAreaRange(posbeg, posend, OBJ_TYPE.OBJTYPE_CREATURE)
  end,
  fillBlockAreaRange = function(self, posbeg, posend, blockid, face)
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.area.fillBlockAreaRange(posbeg, posend, blockid, face)
  end,
  clearAllBlockAreaRange = function(self, posbeg, posend, blockid)
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.area.clearAllBlockAreaRange(posbeg, posend, blockid)
  end,
  DestroyBlockAreaRange = function(self, posbeg, posend, blockid)
    blockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", blockid)
    return self.Mini.area.DestroyBlockAreaRange(posbeg, posend, blockid)
  end,
  cloneAreaRange = function(self, posbeg, posend, deststartpos)
    return self.Mini.area.cloneAreaRange(posbeg, posend, deststartpos)
  end,
  replaceAreaRangeBlock = function(self, posbeg, posend, srcblockid, destblockid, face, inair)
    srcblockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", srcblockid)
    destblockid = SSClassMainManager:TransfomOrigin2Current(__modpacketid__, "block", destblockid)
    return self.Mini.area.replaceAreaRangeBlock(posbeg, posend, srcblockid, destblockid, face, inair)
  end
}, class.Base)
