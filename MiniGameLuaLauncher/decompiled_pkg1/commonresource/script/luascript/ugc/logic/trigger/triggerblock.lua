if not class then
  return
end
class.define("TriggerBlock", {
  attrGet = {
    [BLOCKATTR.EXPLODE_RESISTANCE] = {}
  },
  attrSet = {
    [BLOCKATTR.EXPLODE_RESISTANCE] = {}
  },
  constructor = function(self)
    self.lastCreateBlockId = nil
  end,
  getBlockAttr = function(self, attrtype, blockid)
    local servicename, funcname = unpack(self.attrGet[attrtype])
    local service = servicename and _G[servicename]
    if service then
      local func = service[funcname]
      if func then
        local ret, value = func(service, blockid)
        if ret == ErrorCode.OK then
          return value
        end
      end
    end
  end,
  setBlockAttr = function(self, attrtype, blockid, value)
    local service, funcname = unpack(self.attrSet[attrtype])
    if service then
      local func = service[funcname]
      if func then
        local ret = func(service, blockid, value)
        if ret == ErrorCode.OK then
          return true
        end
      end
    end
  end,
  getBlocksDistance = function(self, pos1, pos2)
    if not pos1 or not pos2 then
      return false, 0
    end
    if not (pos1.x and pos1.y and pos1.z and pos2.x and pos2.y) or not pos2.z then
      return 0
    end
    local distance = math.sqrt((pos1.x - pos2.x) * (pos1.x - pos2.x) + (pos1.y - pos2.y) * (pos1.y - pos2.y) + (pos1.z - pos2.z) * (pos1.z - pos2.z))
    return distance
  end,
  CompareBlockid = function(self, blockid, blockid2)
    if blockid == nil or blockid2 == nil then
      return false
    end
    return blockid == blockid2
  end,
  getBlockByPos = function(self, pos)
    if not pos then
      return 0
    end
    local ret, id = GameVM.Block:getBlockID(pos.x, pos.y, pos.z)
    if ret == ErrorCode.OK then
      return id
    end
    return 0
  end,
  checkBlockSwitchStatus = function(self, pos)
    if not pos then
      return false
    end
    local ret, status = GameVM.Block:getBlockSwitchStatus(pos)
    if ret == ErrorCode.OK and status then
      return true
    end
    return false
  end,
  checkVCBlockSwitchStatus = function(self, pos, status)
    if not pos then
      return false
    end
    return self:checkBlockSwitchStatus(pos) == status
  end,
  checkIfBlockInBoxArea = function(self, pos, startpos, dim)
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
  getBlockDir = function(self, pos)
    if not pos then
      return 0
    end
    local ret, blockdata = GameVM.Block:getBlockData(pos.x, pos.y, pos.z)
    if ret == ErrorCode.OK then
      local dir = math.floor(blockdata % 4)
      return dir
    end
    return 0
  end,
  getBlockSettingAttState = function(self, blockid, settingatttype)
    local ret, isactive = GameVM.Block:getBlockSettingAttState(blockid, settingatttype)
    if ret == ErrorCode.OK then
      return isactive
    end
    return false
  end,
  createBlock = function(self, pos, blockid, face, color)
    if not pos then
      return false
    end
    local x = pos.x
    local y = pos.y
    local z = pos.z
    if not (x and y) or not z then
      return false
    end
    face = face or 0
    color = color and tonumber(color)
    if GameVM.Block:replaceBlock(blockid, x, y, z, face, color) == ErrorCode.OK then
      self.lastCreateBlockId = blockid
      return true
    end
    return false
  end,
  destroyBlock = function(self, pos)
    if not pos then
      return false
    end
    local x = pos.x
    local y = pos.y
    local z = pos.z
    if not (x and y) or not z then
      return false
    end
    return GameVM.Block:destroyBlock(x, y, z) == ErrorCode.OK
  end,
  destroyBlockDrop = function(self, pos)
    if not pos then
      return false
    end
    local x = pos.x
    local y = pos.y
    local z = pos.z
    if not (x and y) or not z then
      return false
    end
    return GameVM.Block:destroyBlock(x, y, z, true) == ErrorCode.OK
  end,
  replaceBlock = function(self, pos, blockid, face, color)
    if not pos then
      return false
    end
    face = face or 0
    if not (pos and pos.x and pos.y) or not pos.z then
      return false
    end
    color = color and tonumber(color)
    return GameVM.Block:replaceBlock(blockid, pos.x, pos.y, pos.z, face, color) == ErrorCode.OK
  end,
  setBlockSwitchStatus = function(self, pos, isactive)
    if not pos then
      return
    end
    GameVM.Block:setBlockSwitchStatus(pos, isactive)
  end,
  setBlockSettingAttStatus = function(self, blockid, type, isactive)
    GameVM.Block:setBlockSettingAttState(blockid, type, isactive)
  end,
  fillBlockInBoxArea = function(self, blockid, startpos, dim)
    if not startpos or not dim then
      return
    end
    local minx = dim.x > 0 and startpos.x or startpos.x + dim.x
    local miny = 0 < dim.y and startpos.y or startpos.y + dim.y
    local minz = 0 < dim.z and startpos.z or startpos.z + dim.z
    local dimx = math.abs(dim.x) - 1
    local dimy = math.abs(dim.y) - 1
    local dimz = math.abs(dim.z) - 1
    local posx = 0
    local posy = 0
    local posz = 0
    for x = 0, dimx do
      for y = 0, dimy do
        for z = 0, dimz do
          posx = minx + x
          posy = miny + y
          posz = minz + z
          local ret, block = GameVM.Block:getBlockID(posx, posy, posz)
          if ret == ErrorCode.OK and block == 0 then
            GameVM.Block:placeBlock(blockid, posx, posy, posz)
          end
        end
      end
    end
  end,
  clearAllBlockInBoxArea = function(self, startpos, dim)
    if not startpos or not dim then
      return
    end
    local minx = dim.x > 0 and startpos.x or startpos.x + dim.x
    local miny = 0 < dim.y and startpos.y or startpos.y + dim.y
    local minz = 0 < dim.z and startpos.z or startpos.z + dim.z
    local dimx = math.abs(dim.x) - 1
    local dimy = math.abs(dim.y) - 1
    local dimz = math.abs(dim.z) - 1
    local posx = 0
    local posy = 0
    local posz = 0
    for x = 0, dimx do
      for y = 0, dimy do
        for z = 0, dimz do
          posx = minx + x
          posy = miny + y
          posz = minz + z
          GameVM.Block:setBlockAll(posx, posy, posz, 0, 0)
        end
      end
    end
  end,
  copyAreaBlockToAreaBlock = function(self, startpos, dim, destpos, destdim)
    if not (startpos and dim and destpos) or not destdim then
      return
    end
    local minx = dim.x > 0 and startpos.x or startpos.x + dim.x
    local miny = 0 < dim.y and startpos.y or startpos.y + dim.y
    local minz = 0 < dim.z and startpos.z or startpos.z + dim.z
    local dimx = math.abs(dim.x) - 1
    local dimy = math.abs(dim.y) - 1
    local dimz = math.abs(dim.z) - 1
    local disx = destpos.x - startpos.x
    local disy = destpos.y - startpos.y
    local disz = destpos.z - startpos.z
    local posx = 0
    local posy = 0
    local posz = 0
    local tmp = {}
    for x = 0, dimx do
      for y = 0, dimy do
        for z = 0, dimz do
          posx = minx + x
          posy = miny + y
          posz = minz + z
          local ret, blockid = GameVM.Block:getBlockID(posx, posy, posz)
          if ret == ErrorCode.OK then
            local pos = {
              x = posx,
              y = posy,
              z = posz
            }
            local dir = self:getBlockDir(pos)
            tmp[pos] = {blockid = blockid, face = dir}
          end
        end
      end
    end
    for x = 0, dimx do
      for y = 0, dimy do
        for z = 0, dimz do
          posx = minx + x
          posy = miny + y
          posz = minz + z
          local pos = {
            x = posx,
            y = posy,
            z = posz
          }
          local blockinfo = tmp[pos]
          if blockinfo then
            GameVM.Block:placeBlock(blockinfo.blockid, posx + disx, posy + disy, posz + disz, blockinfo.face)
          end
        end
      end
    end
    tmp = nil
  end,
  randomBlockID = function(self)
    local ret, actorid = GameVM.Block:randomBlockID()
    if ret == ErrorCode.OK then
      return actorid
    end
    return 0
  end,
  getLastCreateBlockId = function(self)
    return self.lastCreateBlockId
  end,
  GetBlockDefName = function(self, blockid)
    local ret, name = GameVM.Block:GetBlockDefName(blockid)
    if ret == ErrorCode.OK then
      return name
    end
    return ""
  end,
  GetBlockDefDesc = function(self, blockid)
    local ret, desc = GameVM.Block:GetBlockDefDesc(blockid)
    if ret == ErrorCode.OK then
      return desc
    end
    return ""
  end,
  GetBlockFacade = function(self, blockid)
    local ret, faced = GameVM.Block:GetBlockFacade(blockid)
    if ret == ErrorCode.OK then
      return faced
    end
    return ""
  end,
  PlayAct = function(self, pos, animid, playmode)
    return GameVM.Block:PlayAct(pos.x, pos.y, pos.z, animid, playmode) == ErrorCode.OK
  end,
  ReplaceBluePrint = function(self, pos, blueprint, angle, mirror, placeMode)
    if not pos then
      return
    end
    if not (pos.x and pos.y) or not pos.z then
      return
    end
    if isTypeError("number", pos.x, pos.y, pos.z, angle) then
      return ErrorCode.FAILED
    end
    if isTypeError("boolean", mirror, placeMode) then
      return ErrorCode.FAILED
    end
    if isTypeError("string", blueprint) then
      return ErrorCode.FAILED
    end
    return GameVM.Block:ReplaceBluePrint(pos.x, pos.y, pos.z, blueprint, angle, mirror, placeMode)
  end
}, class.Base)
