local this = script.this
local Super = tolua.cast(this, "ModelBlockMaterial")
this.localFunc = {}

function this.localFunc.getPlantGrowRate(pworld, blockpos, resid)
  local rate = 1
  local x = blockpos.x
  local y = blockpos.y
  local z = blockpos.z
  local blockid1 = pworld:getBlockID(x, y, z - 1)
  local blockid2 = pworld:getBlockID(x, y, z + 1)
  local blockid3 = pworld:getBlockID(x - 1, y, z)
  local blockid4 = pworld:getBlockID(x + 1, y, z)
  local blockid5 = pworld:getBlockID(x - 1, y, z - 1)
  local blockid6 = pworld:getBlockID(x + 1, y, z - 1)
  local blockid7 = pworld:getBlockID(x + 1, y, z + 1)
  local blockid8 = pworld:getBlockID(x - 1, y, z + 1)
  local adj_x = blockid3 == resid or blockid4 == resid
  local adj_z = blockid1 == resid or blockid2 == resid
  local corner = blockid5 == resid or blockid6 == resid or blockid7 == resid or blockid8 == resid
  for i = x - 1, x + 1 do
    for j = z - 1, z + 1 do
      local downid = pworld:getBlockID(i, y - 1, j)
      local tmprate = 0
      if downid == BLOCK_FARMLAND or downid == BLOCK_BURYLAND then
        tmprate = 1
        if 0 < pworld:getBlockData(i, y - 1, j) then
          tmprate = 3
        end
      elseif downid == BLOCK_GRASS_WOOD_GRAY_FARMLAND then
        tmprate = 5
      end
      if i ~= x or j ~= z then
        tmprate = tmprate / 4
      end
      rate = rate + tmprate
    end
  end
  if corner or adj_x and adj_z then
    rate = rate / 2
  end
  return rate
end

function script.Method.OnInit(_)
end

function script.Method.OnRelease(_)
end

function script.Method.OnNotify(_, pworld, blockpos, blockid)
  local downid = pworld:getBlockID(DownCoord(blockpos))
  if downid == 0 or pworld:getBlockMaterial(DownCoord(blockpos)):isReplaceable() then
    Super:dropBlockAsItem(pworld, blockpos)
    pworld:setBlockAir(blockpos)
  end
end

function script.Method.CanStayOnPos(_, pworld, blockpos)
  local downpos = DownCoord(blockpos)
  local blockid = pworld:getBlockID(downpos)
  if blockid == this.m_BlockResID then
    return true
  end
  return blockid == BLOCK_BURYLAND or blockid == BLOCK_DIRT or blockid == BLOCK_GRASS or blockid == this.m_BlockResID
end

function script.Method.BlockTick(_, pworld, blockpos)
  local down = DownCoord(blockpos)
  if pworld:getBlockID(down) == this.m_BlockResID then
    return
  end
  local suitFruitPoses = {}
  local dirs = {}
  if this.localFunc.checkSuitableFruitPos(pworld, blockpos, suitFruitPoses, dirs) then
    pworld:setBlockData(blockpos, 0, 0)
    return
  end
  local rate = this.localFunc.getPlantGrowRate(pworld, blockpos, this.m_BlockResID)
  if BlockUtil:GenRandomInt(0, 25 / rate) == 0 then
    local blockdata = pworld:getBlockData(blockpos)
    if blockdata < 7 then
      blockdata = blockdata + 1
      pworld:setBlockData(blockpos, blockdata, 2)
    elseif 0 < suitFruitPoses.size() then
      local randomIndex = BlockUtil:GenRandomInt(0, suitFruitPoses.size() - 1)
      if randomIndex < 0 or randomIndex >= suitFruitPoses.size() then
        return
      end
      local pos = suitFruitPoses[randomIndex]
      pworld:setBlockAll(pos, BLOCK_BANANA, dirs[randomIndex])
      pworld:setBlockData(blockpos, 0, 2)
    end
  end
end
