if not class then
  return
end
return class.define("Area", {
  constructor = function(self)
  end,
  hasxyz = function(self, pos)
    if not pos then
      return false
    end
    if isTypeError("number", tonumber(pos.x), tonumber(pos.y), tonumber(pos.z)) then
      return false
    end
    return true
  end,
  createAreaRect = function(self, pos, dim)
    if not self:hasxyz(pos) or not self:hasxyz(dim) then
      return ErrorCode.FAILED
    end
    if not SSDataClassPos:CheckValAvailable(pos) or not SSDataClassPos:CheckValAvailable(dim) then
      return ErrorCode.FAILED
    end
    local posbeg = {
      x = pos.x - dim.x,
      y = pos.y - dim.y,
      z = pos.z - dim.z
    }
    local posend = {
      x = pos.x + dim.x,
      y = pos.y + dim.y,
      z = pos.z + dim.z
    }
    return self:createAreaRectByRange(posbeg, posend)
  end,
  createAreaRectByRange = function(self, posBeg, posEnd)
    if not self:hasxyz(posBeg) or not self:hasxyz(posEnd) then
      return ErrorCode.FAILED
    end
    local areadata = {posbeg = posBeg, posend = posEnd}
    local SSLibBufferArea = SSMgrResource and SSMgrResource:GetBufferAreaIns()
    if SSLibBufferArea then
      local keyid = SSLibBufferArea:NewVar(areadata)
      if keyid then
        return ErrorCode.OK, keyid
      end
    end
    return ErrorCode.FAILED
  end,
  destroyArea = function(self, areaid)
    local SSLibBufferArea = SSMgrResource and SSMgrResource:GetBufferAreaIns()
    if SSLibBufferArea then
      local ok = SSLibBufferArea:DelVar(areaid)
      if ok then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  createAreaRectForTemp = function(self, posBeg, posEnd)
    if not self:hasxyz(posBeg) or not self:hasxyz(posEnd) then
      return ErrorCode.FAILED
    end
    local areadata = {posbeg = posBeg, posend = posEnd}
    local SSVarPool = SSMgrResource and SSMgrResource:GetVarPoolIns()
    local ssvar = SSVarPool and SSVarPool:NewVar(SSClassVar.VARTYPE.AREAINS, areadata)
    if ssvar then
      local areaid = ssvar:GetValue()
      return ErrorCode.OK, areaid
    end
    return ErrorCode.FAILED
  end,
  getAreaByPos = function(self, pos)
    if not self:hasxyz(pos) then
      return ErrorCode.FAILED
    end
    if not SSDataClassPos:CheckValAvailable(pos) then
      return ErrorCode.FAILED
    end
    if SSMgrArea then
      local areaid = SSMgrArea:FindAreaByPos(pos)
      if areaid then
        return ErrorCode.OK, areaid
      end
    end
    return ErrorCode.FAILED
  end,
  offsetArea = function(self, areaid, x, y, z)
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    if SSMgrArea and areaid then
      local areadata = SSMgrArea:AreaMove(areaid, x, y, z)
      if areadata then
        local SSVarPool = SSMgrResource and SSMgrResource:GetVarPoolIns()
        local ssvar = SSVarPool and SSVarPool:NewVar(SSClassVar.VARTYPE.AREAINS, areadata)
        if ssvar then
          local areaid = ssvar:GetValue()
          return ErrorCode.OK, areaid
        end
      end
    end
    return ErrorCode.FAILED
  end,
  expandArea = function(self, areaid, x, y, z)
    if isTypeError("number", tonumber(x), tonumber(y), tonumber(z)) then
      return ErrorCode.FAILED
    end
    if SSMgrArea and areaid then
      local areadata = SSMgrArea:AreaScale(areaid, x, y, z)
      if areadata then
        local SSVarPool = SSMgrResource and SSMgrResource:GetVarPoolIns()
        local ssvar = SSVarPool and SSVarPool:NewVar(SSClassVar.VARTYPE.AREAINS, areadata)
        if ssvar then
          local areaid = ssvar:GetValue()
          return ErrorCode.OK, areaid
        end
      end
    end
    return ErrorCode.FAILED
  end,
  getAreaCenter = function(self, areaid)
    if SSMgrArea and areaid then
      local pos = SSMgrArea:CalcAreaCenterPos(areaid)
      if pos then
        return ErrorCode.OK, pos
      end
    end
    return ErrorCode.FAILED
  end,
  getAreaRectLength = function(self, areaid)
    if SSMgrArea and areaid then
      local areadata = SSMgrArea:GetAreaData(areaid)
      if areadata then
        local posbeg = areadata.posbeg
        local posend = areadata.posend
        local lenx = posend.x - posbeg.x + 1
        local leny = posend.y - posbeg.y + 1
        local lenz = posend.z - posbeg.z + 1
        return ErrorCode.OK, lenx, leny, lenz
      end
    end
    return ErrorCode.FAILED
  end,
  getAreaRectRange = function(self, areaid)
    if SSMgrArea and areaid then
      local areadata = SSMgrArea:GetAreaData(areaid)
      if areadata then
        return ErrorCode.OK, areadata.posbeg, areadata.posend
      end
    end
    return ErrorCode.FAILED
  end,
  getRandomPos = function(self, areaid)
    if SSMgrArea and areaid then
      local areadata = SSMgrArea:GetAreaData(areaid)
      if areadata then
        local posbeg = areadata.posbeg
        local posend = areadata.posend
        local pos = {
          x = math.random(posbeg.x, posend.x),
          y = math.random(posbeg.y, posend.y),
          z = math.random(posbeg.z, posend.z)
        }
        return ErrorCode.OK, pos
      end
    end
    return ErrorCode.FAILED
  end,
  objInArea = function(self, areaid, objid)
    if CurWorld and areaid then
      local actor = CurWorld:getActorMgr():findActorByWID(objid)
      if actor then
        local x, y, z = actor:getPosition(0, 0, 0)
        local pos = {
          x = x * 0.01,
          y = y * 0.01,
          z = z * 0.01
        }
        return self:posInArea(pos, areaid)
      end
    end
    return ErrorCode.FAILED
  end,
  blockInArea = function(self, areaid, blockid)
    if SSMgrArea and areaid and blockid then
      local ret = SSMgrArea:FindBlock(areaid, blockid)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  posInArea = function(self, pos, areaid)
    if not self:hasxyz(pos) then
      return ErrorCode.FAILED
    end
    if SSMgrArea and areaid then
      local ok = SSMgrArea:CheckPosInside(areaid, pos)
      if ok then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getAreaPlayers = function(self, areaid)
    if SSMgrArea and areaid then
      local num = SSMgrArea:LockAllObj_Player(areaid)
      if 0 <= num then
        local playerlist = {}
        for i = 1, num do
          table.insert(playerlist, SSMgrArea:GetLockedObj(i - 1))
        end
        SSMgrArea:UnlockAllObjsInAreaRange()
        return ErrorCode.OK, playerlist
      end
    end
    return ErrorCode.FAILED
  end,
  getAreaCreatures = function(self, areaid)
    if SSMgrArea and areaid then
      local num = SSMgrArea:LockAllObj_Creature(areaid)
      if 0 <= num then
        local playerlist = {}
        for i = 1, num do
          table.insert(playerlist, SSMgrArea:GetLockedObj(i - 1))
        end
        SSMgrArea:UnlockAllObjsInAreaRange()
        return ErrorCode.OK, playerlist
      end
    end
    return ErrorCode.FAILED
  end,
  fillBlock = function(self, areaid, blockid, face)
    if not blockid then
      return ErrorCode.FAILED
    end
    local def = DefMgr:getItemDef(blockid)
    if not def or def.ScriptMasking and def.ScriptMasking == 1 then
      return ErrorCode.FAILED
    end
    face = face or 0
    if SSMgrArea and areaid then
      SSMgrArea:FillAreaByBlock(areaid, blockid, face)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  clearAllBlock = function(self, areaid, blockid, n)
    blockid = blockid or 0
    n = n or 0
    if SSMgrArea and areaid and blockid then
      SSMgrArea:ClearAllBlock(areaid, blockid, n)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  cloneArea = function(self, areaid, deststartpos)
    if type(areaid) ~= "number" or not self:hasxyz(deststartpos) then
      return ErrorCode.FAILED
    end
    if SSMgrArea then
      local x, y, z = math.floor(deststartpos.x), math.floor(deststartpos.y), math.floor(deststartpos.z)
      SSMgrArea:CopyAllBlockToArea(areaid, x, y, z)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getPosOffset = function(self, srcpos, dim)
    if not self:hasxyz(srcpos) or not self:hasxyz(dim) then
      return ErrorCode.FAILED
    end
    return ErrorCode.OK, {
      x = srcpos.x + dim.x,
      y = srcpos.y + dim.y,
      z = srcpos.z + dim.z
    }
  end,
  replaceAreaBlock = function(self, areaid, srcblockid, destblockid, face)
    local def = DefMgr:getItemDef(destblockid)
    if not def or def.ScriptMasking and def.ScriptMasking == 1 then
      return ErrorCode.FAILED
    end
    face = face or 0
    if SSMgrArea then
      SSMgrArea:replaceAreaBlock(areaid, srcblockid, destblockid, face)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  areaRangeAjust = function(self, posbeg, posend)
    if not self:hasxyz(posbeg) or not self:hasxyz(posend) then
      return ErrorCode.FAILED
    end
    local areadata = {posbeg = posbeg, posend = posend}
    areadata = SSDataClassArea:Normalize(areadata)
    if areadata then
      return areadata.posbeg, areadata.posend
    end
  end,
  blockInAreaRange = function(self, blockid, posbeg, posend)
    posbeg, posend = self:areaRangeAjust(posbeg, posend)
    if SSMgrArea and posbeg and posend then
      local ret = SSMgrArea:blockInAreaRange(blockid, posbeg.x, posbeg.y, posbeg.z, posend.x, posend.y, posend.z)
      if ret then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getAllObjsInAreaRange = function(self, posbeg, posend, objtypeidx)
    posbeg, posend = self:areaRangeAjust(posbeg, posend)
    if SSMgrArea and posbeg and posend then
      local num = SSMgrArea:LockAllObjsInAreaRange(posbeg.x, posbeg.y, posbeg.z, posend.x, posend.y, posend.z, objtypeidx)
      if 0 <= num then
        local objs = {}
        for i = 1, num do
          local objid = SSMgrArea:getLockedObjInAreaRange(i - 1)
          table.insert(objs, objid)
        end
        SSMgrArea:UnlockAllObjsInAreaRange()
        return ErrorCode.OK, objs
      end
    end
    return ErrorCode.FAILED
  end,
  getAllObjsInAreaRangByTypes = function(self, posbeg, posend, objtypeidxs)
    if not objtypeidxs or type(objtypeidxs) ~= "table" then
      return ErrorCode.FAILED
    end
    local objtypeidx = 0
    for _, oidx in ipairs(objtypeidxs) do
      objtypeidx = objtypeidx + 2 ^ oidx
    end
    if objtypeidx == 0 then
      return ErrorCode.FAILED
    end
    posbeg, posend = self:areaRangeAjust(posbeg, posend)
    if SSMgrArea and posbeg and posend then
      local num = SSMgrArea:LockAllObjsInAreaRange_Types(posbeg.x, posbeg.y, posbeg.z, posend.x, posend.y, posend.z, objtypeidx)
      if 0 <= num then
        local objs = {}
        for i = 1, num do
          local objid = SSMgrArea:getLockedObjInAreaRange(i - 1)
          table.insert(objs, objid)
        end
        SSMgrArea:UnlockAllObjsInAreaRange()
        return ErrorCode.OK, objs
      end
    end
    return ErrorCode.FAILED
  end,
  fillBlockAreaRange = function(self, posbeg, posend, blockid, face)
    local def = DefMgr:getItemDef(blockid)
    if not def or def.ScriptMasking and def.ScriptMasking == 1 then
      return ErrorCode.FAILED
    end
    face = face or 0
    posbeg, posend = self:areaRangeAjust(posbeg, posend)
    if SSMgrArea and posbeg and posend then
      SSMgrArea:FillAreaRangeByBlock(posbeg.x, posbeg.y, posbeg.z, posend.x, posend.y, posend.z, blockid, face)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  clearAllBlockAreaRange = function(self, posbeg, posend, blockid)
    posbeg, posend = self:areaRangeAjust(posbeg, posend)
    if SSMgrArea and posbeg and posend then
      SSMgrArea:ClearAllBlockAreaRange(posbeg.x, posbeg.y, posbeg.z, posend.x, posend.y, posend.z, blockid)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  DestroyAllBlock = function(self, areaid, blockid, n, candrop)
    blockid = blockid or 0
    n = n or 0
    if candrop == nil then
      candrop = true
    end
    if SSMgrArea and areaid and blockid then
      SSMgrArea:DestroyAllBlock(areaid, blockid, n, candrop)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  DestroyBlockAreaRange = function(self, posbeg, posend, blockid, n, candrop)
    blockid = blockid or 0
    n = n or 0
    if candrop == nil then
      candrop = true
    end
    posbeg, posend = self:areaRangeAjust(posbeg, posend)
    if SSMgrArea and posbeg and posend then
      SSMgrArea:DestroyBlockAreaRange(posbeg.x, posbeg.y, posbeg.z, posend.x, posend.y, posend.z, blockid, n, candrop)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  cloneAreaRange = function(self, posbeg, posend, deststartpos)
    posbeg, posend = self:areaRangeAjust(posbeg, posend)
    if SSMgrArea and posbeg and posend then
      local x, y, z = math.floor(deststartpos.x), math.floor(deststartpos.y), math.floor(deststartpos.z)
      SSMgrArea:CopyAllBlockAreaRangeToArea(posbeg.x, posbeg.y, posbeg.z, posend.x, posend.y, posend.z, x, y, z)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  replaceAreaRangeBlock = function(self, posbeg, posend, srcblockid, destblockid, face, inair)
    local def = DefMgr:getItemDef(destblockid)
    if not def or def.ScriptMasking and def.ScriptMasking == 1 then
      return ErrorCode.FAILED
    end
    if inair == nil or type(inair) ~= "boolean" then
      inair = true
    end
    face = face or 0
    posbeg, posend = self:areaRangeAjust(posbeg, posend)
    if SSMgrArea and posbeg and posend then
      SSMgrArea:replaceAreaRangeBlock(posbeg.x, posbeg.y, posbeg.z, posend.x, posend.y, posend.z, srcblockid, destblockid, face, inair)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
