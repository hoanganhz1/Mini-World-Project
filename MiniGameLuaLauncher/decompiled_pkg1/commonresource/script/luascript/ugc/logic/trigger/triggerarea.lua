if not class then
  return
end
class.define("TriggerArea", {
  constructor = function(self)
  end,
  hasxyz = function(self, pos)
    if isTypeError("table", pos) or isTypeError("number", pos.x, pos.y, pos.z) then
      return false
    end
    return true
  end,
  createAreaRect = function(self, center, lengthx, lengthy, lengthz)
    if not self:hasxyz(center) then
      return
    end
    if isTypeError("number", lengthx, lengthy, lengthz) then
      return
    end
    lengthx = 0 < lengthx and math.floor(lengthx) or 0
    lengthy = 0 < lengthy and math.floor(lengthy) or 0
    lengthz = 0 < lengthz and math.floor(lengthz) or 0
    local centerx = math.floor(center.x)
    local centery = math.floor(center.y)
    local centerz = math.floor(center.z)
    local bx, by, bz = centerx - lengthx, centery - lengthy, centerz - lengthz
    local ex, ey, ez = centerx + lengthx, centery + lengthy, centerz + lengthz
    local posbeg = {
      x = bx,
      y = by,
      z = bz
    }
    local posend = {
      x = ex,
      y = ey,
      z = ez
    }
    local ok, areaid = GameVM.Area:createAreaRectForTemp(posbeg, posend)
    if ok == ErrorCode.OK then
      return areaid
    end
  end,
  destroyArea = function(self, areaid)
  end,
  offsetArea = function(self, areaid, x, y, z)
    if isTypeError("number", x, y, z) then
      return
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if type(areaid) == "table" then
      return self:offsetAreaReal(areaid.posbeg, areaid.posend, x, y, z)
    end
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret == ErrorCode.OK then
      return self:offsetAreaReal(posBeg, posEnd, x, y, z)
    end
  end,
  offsetAreaReal = function(self, posbeg, posend, x, y, z)
    if isTypeError("number", x, y, z) then
      return
    end
    if not self:hasxyz(posbeg) then
      return
    end
    if not self:hasxyz(posend) then
      return
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    posbeg, posend = copy_table(posbeg), copy_table(posend)
    posbeg.x = posbeg.x + x
    posbeg.y = posbeg.y + y
    posbeg.z = posbeg.z + z
    posend.x = posend.x + x
    posend.y = posend.y + y
    posend.z = posend.z + z
    local ok, areaid = GameVM.Area:createAreaRectForTemp(posbeg, posend)
    if ok == ErrorCode.OK then
      return areaid
    end
  end,
  expandArea = function(self, areaid, x, y, z)
    if isTypeError("number", x, y, z) then
      return
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    if type(areaid) == "table" then
      return self:expandAreaReal(areaid.posbeg, areaid.posend, x, y, z)
    end
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret == ErrorCode.OK then
      return self:expandAreaReal(posBeg, posEnd, x, y, z)
    end
  end,
  expandAreaReal = function(self, posbeg, posend, x, y, z)
    if isTypeError("number", x, y, z) then
      return
    end
    if not self:hasxyz(posbeg) then
      return
    end
    if not self:hasxyz(posend) then
      return
    end
    x, y, z = math.floor(x), math.floor(y), math.floor(z)
    posbeg, posend = copy_table(posbeg), copy_table(posend)
    if 0 < x then
      posend.x = posend.x + x
    else
      posbeg.x = posbeg.x + x
    end
    if 0 < y then
      posend.y = posend.y + y
    else
      posbeg.y = posbeg.y + y
    end
    if 0 < z then
      posend.z = posend.z + z
    else
      posbeg.z = posbeg.z + z
    end
    local ok, areaid = GameVM.Area:createAreaRectForTemp(posbeg, posend)
    if ok == ErrorCode.OK then
      return areaid
    end
  end,
  getCenterPos = function(self, areaid)
    if type(areaid) == "table" then
      return self:getCenterPosReal(areaid.posbeg, areaid.posend)
    end
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret == ErrorCode.OK then
      return self:getCenterPosReal(posBeg, posEnd)
    end
  end,
  getCenterPosReal = function(self, posbeg, posend)
    if not self:hasxyz(posbeg) then
      return
    end
    if not self:hasxyz(posend) then
      return
    end
    return {
      x = (posbeg.x + posend.x) * 0.5,
      y = (posbeg.y + posend.y) * 0.5,
      z = (posbeg.z + posend.z) * 0.5
    }
  end,
  getRandomPos = function(self, areaid)
    if type(areaid) == "table" then
      return self:getRandomPosReal(areaid.posbeg, areaid.posend)
    end
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret == ErrorCode.OK then
      return self:getRandomPosReal(posBeg, posEnd)
    end
  end,
  getRandomPosReal = function(self, posbeg, posend)
    if not self:hasxyz(posbeg) then
      return
    end
    if not self:hasxyz(posend) then
      return
    end
    local bx, by, bz = math.floor(posbeg.x), math.floor(posbeg.y), math.floor(posbeg.z)
    local ex, ey, ez = math.floor(posend.x), math.floor(posend.y), math.floor(posend.z)
    return {
      x = math.random(bx, ex),
      y = math.random(by, ey),
      z = math.random(bz, ez)
    }
  end,
  objInArea = function(self, objid, areaid)
    local ret, pos = GameVM.Actor:getPositionV2(objid)
    if ret ~= ErrorCode.OK then
      return false
    end
    return self:posInArea(pos, areaid)
  end,
  posInArea = function(self, pos, areaid)
    if not self:hasxyz(pos) then
      return false
    end
    pos.x = math.floor(pos.x)
    pos.y = math.floor(pos.y)
    pos.z = math.floor(pos.z)
    if type(areaid) == "table" then
      return self:posInAreaReal(pos, areaid.posbeg, areaid.posend)
    end
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret == ErrorCode.OK then
      return self:posInAreaReal(pos, posBeg, posEnd)
    end
    return false
  end,
  posInAreaReal = function(self, pos, posbeg, posend)
    if not (self:hasxyz(pos) and self:hasxyz(posbeg)) or not self:hasxyz(posend) then
      return false
    end
    pos.x = math.floor(pos.x)
    pos.y = math.floor(pos.y)
    pos.z = math.floor(pos.z)
    if not posbeg or not posend then
      return false
    end
    
    local function frange(val, min, max)
      return min <= val and val <= max
    end
    
    return frange(pos.x, posbeg.x, posend.x) and frange(pos.y, posbeg.y, posend.y) and frange(pos.z, posbeg.z, posend.z)
  end,
  blockInArea = function(self, blockid, areaid)
    if type(areaid) == "table" then
      return self:blockInAreaReal(blockid, areaid.posbeg, areaid.posend)
    end
    return GameVM.Area:blockInArea(areaid, blockid) == ErrorCode.OK
  end,
  blockInAreaReal = function(self, blockid, posbeg, posend)
    if not self:hasxyz(posbeg) then
      return false
    end
    if not self:hasxyz(posend) then
      return false
    end
    return GameVM.Area:blockInAreaRange(blockid, posbeg, posend) == ErrorCode.OK
  end,
  getAreaPlayers = function(self, areaid)
    if type(areaid) == "table" then
      return self:getAllPlayersInAreaReal(areaid.posbeg, areaid.posend)
    end
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret == ErrorCode.OK then
      return self:getAllPlayersInAreaReal(posBeg, posEnd)
    end
  end,
  getAllPlayersInAreaReal = function(self, posbeg, posend)
    if not posbeg or not posend then
      return
    end
    local ret, objs = GameVM.Area:getAllPlayersInAreaRange(posbeg, posend)
    if ret == ErrorCode.OK then
      return GameVM.Trigger.PlayerGroup:createTempGroup(objs)
    end
  end,
  getAreaCreatures = function(self, areaid)
    if type(areaid) == "table" then
      return self:getAllCreaturesInAreaReal(areaid.posbeg, areaid.posend)
    end
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret == ErrorCode.OK then
      return self:getAllCreaturesInAreaReal(posBeg, posEnd)
    end
  end,
  getAllCreaturesInAreaReal = function(self, posbeg, posend)
    if not self:hasxyz(posbeg) then
      return false
    end
    if not self:hasxyz(posend) then
      return false
    end
    local ret, objs = GameVM.Area:getAllCreaturesInAreaRange(posbeg, posend)
    if ret == ErrorCode.OK then
      return GameVM.Trigger.CreatureGroup:createTempGroup(objs)
    end
  end,
  fillByBlock = function(self, blockid, areaid, face)
    face = face or 0
    if type(areaid) == "table" then
      return self:fillAreaRealByBlock(blockid, areaid.posbeg, areaid.posend, face)
    end
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret == ErrorCode.OK then
      return self:fillAreaRealByBlock(blockid, posBeg, posEnd, face)
    end
    return false
  end,
  fillAreaRealByBlock = function(self, blockid, posbeg, posend, face)
    if not self:hasxyz(posbeg) or not self:hasxyz(posend) then
      return false
    end
    face = face or 0
    return GameVM.Area:fillBlockAreaRange(posbeg, posend, blockid, face) == ErrorCode.OK
  end,
  clearAllBlock = function(self, areaid, blockid)
    if type(areaid) == "table" then
      return self:clearAreaRealAllBlock(areaid.posbeg, areaid.posend, blockid)
    end
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret == ErrorCode.OK then
      return self:clearAreaRealAllBlock(posBeg, posEnd, blockid)
    end
    return false
  end,
  clearAreaRealAllBlock = function(self, posbeg, posend, blockid)
    if not self:hasxyz(posbeg) or not self:hasxyz(posend) then
      return false
    end
    return GameVM.Area:clearAllBlockAreaRange(posbeg, posend, blockid) == ErrorCode.OK
  end,
  cloneArea = function(self, areaid, deststartpos)
    if not self:hasxyz(deststartpos) then
      return false
    end
    deststartpos.x = math.floor(deststartpos.x)
    deststartpos.y = math.floor(deststartpos.y)
    deststartpos.z = math.floor(deststartpos.z)
    if type(areaid) == "table" then
      return self:cloneAreaReal(areaid.posbeg, areaid.posend, deststartpos)
    end
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret == ErrorCode.OK then
      return self:cloneAreaReal(posBeg, posEnd, deststartpos)
    end
    return false
  end,
  cloneAreaReal = function(self, posbeg, posend, deststartpos)
    if not (self:hasxyz(posbeg) and self:hasxyz(posend)) or not self:hasxyz(deststartpos) then
      return false
    end
    deststartpos.x = math.floor(deststartpos.x)
    deststartpos.y = math.floor(deststartpos.y)
    deststartpos.z = math.floor(deststartpos.z)
    return GameVM.Area:cloneAreaRange(posbeg, posend, deststartpos) == ErrorCode.OK
  end,
  replaceBlockToNewBlock = function(self, areaid, bidsrc, biddst, face)
    face = face or 0
    if bidsrc == biddst then
      return
    end
    if type(areaid) == "table" then
      return self:replaceBlockToNewBlockReal(areaid.posbeg, areaid.posend, bidsrc, biddst, face)
    end
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret == ErrorCode.OK then
      return self:replaceBlockToNewBlockReal(posBeg, posEnd, bidsrc, biddst, face)
    end
    return false
  end,
  replaceBlockToNewBlockReal = function(self, posBeg, posEnd, bidsrc, biddst, face, inair)
    if not self:hasxyz(posBeg) or not self:hasxyz(posEnd) then
      return false
    end
    return GameVM.Area:replaceAreaRangeBlock(posBeg, posEnd, bidsrc, biddst, face, inair) == ErrorCode.OK
  end,
  getAreaPlayersObjs = function(self, areaid)
    local posBeg, posEnd, ret
    if type(areaid) == "table" then
      posBeg, posEnd = areaid.posbeg, areaid.posend
    else
      ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    end
    if posBeg and posEnd then
      return GameVM.Area:getAllPlayersInAreaRange(posBeg, posEnd)
    end
    return ErrorCode.FAILED
  end,
  getAreaCreaturesObjs = function(self, areaid)
    local posBeg, posEnd, ret
    if type(areaid) == "table" then
      posBeg, posEnd = areaid.posbeg, areaid.posend
    else
      ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    end
    if posBeg and posEnd then
      return GameVM.Area:getAllCreaturesInAreaRange(posBeg, posEnd)
    end
    return ErrorCode.FAILED
  end,
  ClearAreaBlock = function(self, areaid)
    self:clearAllBlock(areaid, 0)
  end,
  DestroySpecifyBlockType = function(self, areaid, blockid)
    local posBeg, posEnd
    if type(areaid) == "table" then
      posBeg, posEnd = areaid.posbeg, areaid.posend
    else
      local ret, posBeg1, posEnd1 = GameVM.Area:getAreaRectRange(areaid)
      if ret == ErrorCode.OK then
        posBeg, posEnd = posBeg1, posEnd1
      end
    end
    if not self:hasxyz(posBeg) or not self:hasxyz(posEnd) then
      return false
    end
    return GameVM.Area:DestroyBlockAreaRange(posBeg, posEnd, blockid) == ErrorCode.OK
  end,
  DestroyBlock = function(self, areaid)
    return self:DestroySpecifyBlockType(areaid, 0)
  end,
  ReplaceBlock = function(self, areaid, blockid, face)
    face = face or 0
    local bidsrc = 0
    if bidsrc == blockid then
      return false
    end
    if type(areaid) == "table" then
      return self:replaceBlockToNewBlockReal(areaid.posbeg, areaid.posend, bidsrc, blockid, face, false)
    end
    local ret, posBeg, posEnd = GameVM.Area:getAreaRectRange(areaid)
    if ret == ErrorCode.OK then
      return self:replaceBlockToNewBlockReal(posBeg, posEnd, bidsrc, blockid, face, false)
    end
    return false
  end
}, class.Base)
