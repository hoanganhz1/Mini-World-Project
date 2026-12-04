local this = script.this
local Super = tolua.cast(this, "FluidBlockMaterial")
this.m_AdjacentSources = 0
this.m_FlowCost = {}
this.localFunc = {}

local function blockBlocksFlow(pworld, blockpos)
  local blockid = pworld:getBlockID(blockpos)
  return BlockDefCsv:get(blockid).BlockFlow > 0
end

this.localFunc.blockBlocksFlow = blockBlocksFlow

local function calculateFlowCost(pworld, blockpos, accumulatedCost, previousDirectionOfFlow)
  local cost = 1000
  for dir = 0, 3 do
    if ReverseDirection(dir) ~= previousDirectionOfFlow then
      local ng = NeighborCoord(blockpos, dir)
      if not blockBlocksFlow(pworld, ng) and (Super:isBuddyBlockID(pworld:getBlockID(ng)) or pworld:getBlockData(ng) ~= 0) then
        if not blockBlocksFlow(pworld, ng + BlockUtil:GenerateWCoord(0, -1, 0)) then
          return accumulatedCost
        end
        if accumulatedCost < 4 then
          local tmpcost = this.localFunc.calculateFlowCost(pworld, ng, accumulatedCost + 1, dir)
          if cost > tmpcost then
            cost = tmpcost
          end
        end
      end
    end
  end
  return cost
end

this.localFunc.calculateFlowCost = calculateFlowCost

local function liquidCanDisplaceBlock(pworld, blockpos)
  if pworld:getCurMapID() == MAPID_MENGYANSTAR then
    return false
  end
  local blockid = pworld:getBlockID(blockpos)
  if Super:isBuddyBlockID(blockid) then
    return false
  elseif Super:isLava(blockid) then
    return false
  elseif Super:isHoney(blockid) then
    return false
  else
    return not this.localFunc.blockBlocksFlow(pworld, blockpos)
  end
end

this.localFunc.liquidCanDisplaceBlock = liquidCanDisplaceBlock

local function getOptimalFlowDirections(optimaldir, pworld, blockpos)
  optimaldir = optimaldir or {}
  for dir = 0, 3 do
    this.m_FlowCost[dir] = 1000
    local ng = NeighborCoord(blockpos, dir)
    if not blockBlocksFlow(pworld, ng) and (not Super:isBuddyBlockID(pworld:getBlockID(ng)) or pworld:getBlockData(ng) ~= 0) then
      if blockBlocksFlow(pworld, ng + BlockUtil:GenerateWCoord(0, -1, 0)) then
        this.m_FlowCost[dir] = this.localFunc.calculateFlowCost(pworld, ng, 1, dir)
      else
        this.m_FlowCost[dir] = 0
      end
    end
  end
  local mincost = this.m_FlowCost[0]
  for i = 1, 3 do
    if mincost > this.m_FlowCost[i] then
      mincost = this.m_FlowCost[i]
    end
  end
  for dir = 0, 3 do
    optimaldir[dir] = this.m_FlowCost[dir] == mincost
  end
  return optimaldir
end

this.localFunc.getOptimalFlowDirections = this.localFunc.getOptimalFlowDirections

local function getSmallestFlowDecay(pworld, blockpos, minvalue)
  local v = Super:getFlowDecay(pworld, blockpos)
  if v < 0 then
    return minvalue
  else
    if v == 0 then
      this.m_AdjacentSources = this.m_AdjacentSources + 1
    end
    if 8 <= v then
      v = 0
    end
    return 0 <= minvalue and minvalue <= v and minvalue or v
  end
end

this.localFunc.getSmallestFlowDecay = getSmallestFlowDecay

local function updateFlow(pworld, blockpos)
  local blockdata = pworld:getBlockData(blockpos)
  pworld:setBlockAll(blockpos, this.m_BlockResID - 1, blockdata, 2)
end

this.localFunc.updateFlow = updateFlow

local function flowIntoBlock(pworld, blockpos, blockdata)
  local blockid = pworld:getBlockID(blockpos)
  if this.localFunc.liquidCanDisplaceBlock(pworld, blockpos) then
    if 0 < blockid then
      if Super:isLava(this.m_BlockResID) then
        Super:triggerLavaMixEffects(pworld, blockpos)
      else
        local sender = tolua.cast(this, "SandboxObject")
        if sender then
          sender:ExecMethod("DropBlockAsItem", pworld, blockpos, pworld:getBlockData(blockpos), BLOCK_MINE_NOTOOL, 1)
        end
      end
    end
    pworld:setBlockAll(blockpos, this.m_BlockResID, blockdata)
  elseif blockid == BLOCK_BONFIRE then
    BlockBonfire:putOutBonfire(pworld, blockpos)
  end
end

this.localFunc.flowIntoBlock = flowIntoBlock

function script.Method.OnInit(_)
  this.m_AdjacentSources = 0
end

function script.Method.OnRelease(_)
end

function script.Method.BlockAdded(_, pworld, blockpos)
  Super:onBlockAdded(pworld, blockpos)
  if pworld:getBlockID(blockpos) == this.m_BlockResID then
    pworld:getBlockTickMgr():scheduleBlockUpdate(blockpos, this.m_BlockResID, Super:getTickInterval())
  end
end

function script.Method.BlockTick(_, pworld, blockpos)
  local downpos = blockpos + BlockUtil:GenerateWCoord(0, -1, 0)
  local olddecay = Super:getFlowDecay(pworld, blockpos)
  local step = 1
  if Super:isLava(this.m_BlockResID) or Super:isHoney(this.m_BlockResID) then
    step = 3
  end
  local nexttick = Super:getTickInterval()
  local curdecay
  if 0 < olddecay then
    this.m_AdjacentSources = 0
    local mindecay = -1000
    for dir = 0, 3 do
      mindecay = getSmallestFlowDecay(pworld, NeighborCoord(blockpos, dir), mindecay)
    end
    curdecay = mindecay + step
    if 8 <= curdecay or mindecay < 0 then
      curdecay = -1
    end
    local updecay = Super:getFlowDecay(pworld, blockpos + BlockUtil:GenerateWCoord(0, 1, 0))
    if 0 <= updecay then
      if 8 <= updecay then
        curdecay = updecay
      else
        curdecay = updecay + 8
      end
    end
    if this.m_AdjacentSources >= 2 and Super:isWater(this.m_BlockResID) then
      local downmtl = pworld:getBlockMaterial(downpos)
      if downmtl:isSolid() then
        curdecay = 0
      elseif Super:isBuddyBlockID(downmtl.m_BlockResID) and pworld:getBlockData(downpos) == 0 then
        curdecay = 0
      end
    end
    if Super:isLava(this.m_BlockResID) and olddecay < 8 and curdecay < 8 and olddecay < curdecay and BlockUtil:GenRandomInt(0, 3) ~= 0 then
      nexttick = nexttick * 4
    end
    if curdecay == olddecay then
      updateFlow(pworld, blockpos)
    else
      olddecay = curdecay
      if curdecay < 0 then
        pworld:setBlockAir(blockpos)
      else
        pworld:setBlockData(blockpos, curdecay)
        pworld:getBlockTickMgr():scheduleBlockUpdate(blockpos, this.m_BlockResID, nexttick)
        pworld:notifyBlockSides(blockpos, this.m_BlockResID)
      end
    end
  else
    updateFlow(pworld, blockpos)
  end
  if liquidCanDisplaceBlock(pworld, downpos) then
    if Super:isLava(this.m_BlockResID) and Super:isWater(pworld:getBlockID(downpos)) then
      pworld:setBlockAll(downpos, BLOCK_STONE, 0)
      return
    end
    if 8 <= olddecay then
      flowIntoBlock(pworld, downpos, olddecay)
    else
      flowIntoBlock(pworld, downpos, olddecay + 8)
    end
  elseif 0 <= olddecay and (olddecay == 0 or blockBlocksFlow(pworld, downpos)) then
    local optimaldir = {}
    optimaldir = getOptimalFlowDirections(optimaldir, pworld, blockpos)
    curdecay = olddecay + step
    if 8 <= olddecay then
      curdecay = 1
    end
    if 8 <= curdecay then
      return
    end
    for dir = 0, 3 do
      if optimaldir[dir] then
        flowIntoBlock(pworld, NeighborCoord(blockpos, dir), curdecay)
      end
    end
  end
end
