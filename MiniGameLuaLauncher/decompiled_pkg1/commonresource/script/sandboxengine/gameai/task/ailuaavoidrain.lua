AILuaAvoidRain = {}
local OutOfAI = 0
local Move2Ship = 1
local Move2Land = 2
local Move2ShipBlock = 3
local Move2LandBlock = 4
local OnRelax = 5
local OnIdle = 6
AILuaAvoidRain.m_Stage = OutOfAI
AILuaAvoidRain.iMutex = 3
AILuaAvoidRain.m_pMobActor = nil
AILuaAvoidRain.m_TickNum = 4
AILuaAvoidRain.m_TickCount = 0
AILuaAvoidRain.m_bPriority = 0
AILuaAvoidRain.m_isRunning = false
AILuaAvoidRain.m_TargetShipId = 0
AILuaAvoidRain.m_TargetShipBlock = WCoord()
AILuaAvoidRain.m_TargetLandPos = WCoord()
AILuaAvoidRain.m_TargetLandBlock = WCoord()
AILuaAvoidRain.m_PathFindTimer = 0
AILuaAvoidRain.m_Speed = 0
AILuaAvoidRain.m_DelayTick = 0
AILuaAvoidRain.m_FollowObj = nil
AILuaAvoidRain.livingLocomotion = nil
AILuaAvoidRain.m_Probability = 0
AILuaAvoidRain.m_soundTick = 0
AILuaAvoidRain.m_BlockIds = {}
AILuaAvoidRain.m_landPoints = {
  {-10, 0},
  {-5, 5},
  {0, 10},
  {5, 5},
  {10, 0},
  {5, -5},
  {0, -10},
  {-5, -5},
  {0, 0}
}
local relaxBiomes = {
  BIOME_BEACH,
  BIOME_ISLAND_SHORE_DESERT,
  BIOME_ISLAND_SHORE_REDSOIL,
  BIOME_ISLAND_SHORE_REEF
}
local biomeStr = table.concat(relaxBiomes, "|")

function AILuaAvoidRain:new(pActor, bPriority, tickNum, relaxTick, speed, probability)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_RelaxTick = relaxTick
  newclass.m_TickCount = 0
  newclass.m_PathFindTimer = 0
  newclass.m_Speed = speed
  newclass.m_DelayTick = 2
  newclass.m_Probability = probability
  newclass.m_landPoints = {
    {-10, 0},
    {-5, 5},
    {0, 10},
    {5, 5},
    {10, 0},
    {5, -5},
    {0, -10},
    {-5, -5},
    {0, 0}
  }
  newclass.m_BlockIds = {
    15,
    16,
    123,
    132,
    415,
    1059,
    584,
    3,
    4,
    11,
    12,
    13,
    14,
    5,
    6,
    0,
    1200
  }
  newclass.m_soundTick = 0
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  return newclass
end

function AILuaAvoidRain:IsInTable(value)
  for k, v in ipairs(self.m_BlockIds) do
    if v == value then
      return true
    end
  end
  return false
end

function AILuaAvoidRain:turnStage(stage)
  self:onStageEnd()
  self.m_Stage = stage
  self:onStageStart()
end

function AILuaAvoidRain:onStageEnd()
end

function AILuaAvoidRain:onStageStart()
end

function AILuaAvoidRain:willRun()
  if self.m_pMobActor == nil then
    return false
  end
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 2
  if not AIFunctionMgr:isInTempest(self.m_pMobActor) then
    return false
  end
  self:turnStage(OnIdle)
  self:tickOnIdle()
  if self.m_Stage ~= OnIdle then
    return true
  end
  return false
end

function AILuaAvoidRain:continueRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return true
  end
  self.m_DelayTick = 2
  if self.m_Stage == OutOfAI then
    return false
  end
  if not AIFunctionMgr:isInTempest(self.m_pMobActor) then
    self:turnStage(OutOfAI)
    return false
  end
  if self.m_Stage == OnIdle then
    return false
  end
  return true
end

function AILuaAvoidRain:isInterruptible()
  return true
end

function AILuaAvoidRain:start()
  self.m_PathFindTimer = self.m_pMobActor:getAge()
end

function AILuaAvoidRain:reset()
  self.m_FollowObj = nil
  self.m_pMobActor:getNavigator():clearPathEntity()
  self.m_soundTick = 0
end

function AILuaAvoidRain:update()
  if self.m_soundTick <= 0 then
    self.m_soundTick = 12
    if self.m_pMobActor:getBody():getNowPlaySeqID() == 100101 then
      ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3622.chirp2", 1, 1)
    end
  end
  self.m_soundTick = self.m_soundTick - 1
  if self.m_Stage == OutOfAI then
    return false
  end
  if self.m_Stage == Move2Ship then
  end
  if self.m_Stage == Move2ShipBlock then
  end
  if self.m_Stage == Move2Land then
    return self:tickMove2Land()
  end
  if self.m_Stage == Move2LandBlock then
    return self:tickMove2LandBlock()
  end
  if self.m_Stage == OnRelax then
    return self:tickOnRelax()
  end
  if self.m_Stage == OnIdle then
    return self:tickOnIdle()
  end
  return false
end

function AILuaAvoidRain:tickMove2Ship()
  if self.m_TargetShipId == 0 then
    self:turnStage(OnIdle)
    return
  end
  local ship = AIFunctionMgr:getActorByObjId(self.m_pMobActor, self.m_TargetShipId)
  if ship == nil then
    self:turnStage(OnIdle)
    return
  end
  local animId = 100101
  if self.m_pMobActor:getBody():getNowPlaySeqID() ~= animId then
    self.m_pMobActor:playAnimById(animId)
  end
  local isInShipArea = AIFunctionMgr:isXZInVehicleArea(self.m_pMobActor, ship)
  if isInShipArea then
    local viewDis = self.m_pMobActor:getViewDist()
    local relaxBlockPos = AIFunctionMgr:findVehicleActorLocalBlockToRelax(self.m_pMobActor, viewDis)
    if not relaxBlockPos:isZero() then
      self.m_TargetShipBlock = relaxBlockPos
      self:turnStage(Move2ShipBlock)
      return
    end
  end
  local targetPos = ship:getPosition()
  local targetMotion = AIFunctionMgr:getActorMotion(ship)
  self.livingLocomotion.m_HasTarget = true
  self.livingLocomotion.m_MoveTarget.x = targetPos.x + targetMotion.x
  self.livingLocomotion.m_MoveTarget.y = targetPos.y + targetMotion.y
  self.livingLocomotion.m_MoveTarget.z = targetPos.z + targetMotion.z
end

function AILuaAvoidRain:tickMove2ShipBlock()
  if self.m_TargetShipId == 0 then
    self:turnStage(OnIdle)
    return
  end
  local ship = AIFunctionMgr:getActorByObjId(self.m_pMobActor, self.m_TargetShipId)
  if ship == nil then
    self:turnStage(OnIdle)
    return
  end
  local animId = 100101
  if self.m_pMobActor:getBody():getNowPlaySeqID() ~= animId then
    self.m_pMobActor:playAnimById(animId)
  end
  local targetPos = ship:convertWCoord(self.m_TargetShipBlock)
  local targetMotion = AIFunctionMgr:getActorMotion(ship)
  targetPos.x = targetPos.x + targetMotion.x
  targetPos.y = targetPos.y + targetMotion.y
  targetPos.z = targetPos.z + targetMotion.z
  local sqrtDis = self.m_pMobActor:getSquareDistToPos(targetPos.x, targetPos.y, targetPos.z)
  if sqrtDis < 2500 then
    self:turnStage(OnRelax)
    return
  end
  self.livingLocomotion.m_HasTarget = true
  self.livingLocomotion.m_MoveTarget.x = targetPos.x
  self.livingLocomotion.m_MoveTarget.y = targetPos.y
  self.livingLocomotion.m_MoveTarget.z = targetPos.z
end

function AILuaAvoidRain:tickMove2Land()
  local targetPos = self.m_TargetLandPos
  local sqrtDis = self.m_pMobActor:getSquareDistToPos(targetPos.x, targetPos.y, targetPos.z)
  local animId = 100101
  if self.m_pMobActor:getBody():getNowPlaySeqID() ~= animId then
    self.m_pMobActor:playAnimById(animId)
  end
  if sqrtDis < 250000 then
    local pos = self.m_pMobActor:getLocoMotion():getPosition()
    local tmp = false
    for i = 1, 9 do
      if tmp == false and BlockUtil:GenRandomInt(100) < 25 then
        local x_1, y_1, z_1 = CoordDivBlock(pos.x + self.m_landPoints[i][1] * 100, pos.y, pos.z + self.m_landPoints[i][2] * 100)
        local topHeight = self.m_pMobActor:getWorld():getTopHeight(x_1, z_1)
        if topHeight <= pos.y / 100 then
          local blockid = self.m_pMobActor:getWorld():getBlockID(x_1, topHeight - 1, z_1)
          if not self:IsInTable(blockid) and topHeight ~= 0 then
            self.m_DelayTick = math.random(2, 10)
            self.m_TargetPos = WCoord()
            self.m_TargetPos.x = x_1
            self.m_TargetPos.y = topHeight
            self.m_TargetPos.z = z_1
            self.m_TargetLandBlock.x = self.m_TargetPos.x * 100
            self.m_TargetLandBlock.y = self.m_TargetPos.y * 100
            self.m_TargetLandBlock.z = self.m_TargetPos.z * 100
            self.flyLocomotion:setBehaviorOn(2048)
            tmp = true
            self:turnStage(Move2LandBlock)
            return
          end
        end
      end
    end
  end
  self.livingLocomotion.m_HasTarget = true
  self.livingLocomotion.m_MoveTarget.x = targetPos.x
  self.livingLocomotion.m_MoveTarget.y = targetPos.y
  self.livingLocomotion.m_MoveTarget.z = targetPos.z
end

function AILuaAvoidRain:tickMove2LandBlock()
  local targetPos = self.m_TargetLandBlock
  local sqrtDis = self.m_pMobActor:getSquareDistToPos(targetPos.x, targetPos.y, targetPos.z)
  if sqrtDis < 250000 then
    self:turnStage(OnRelax)
    return
  end
  local animId = 100101
  if self.m_pMobActor:getBody():getNowPlaySeqID() ~= animId then
    self.m_pMobActor:playAnimById(animId)
  end
  self.livingLocomotion.m_HasTarget = true
  self.livingLocomotion.m_MoveTarget.x = targetPos.x
  self.livingLocomotion.m_MoveTarget.y = targetPos.y
  self.livingLocomotion.m_MoveTarget.z = targetPos.z
end

function AILuaAvoidRain:tickOnRelax()
  local targetPos = self.m_TargetLandBlock
  local sqrtDis = self.m_pMobActor:getSquareDistToPos(targetPos.x, targetPos.y, targetPos.z)
  if sqrtDis < 2000000 then
    self.flyLocomotion.m_HasTarget = true
    local pos = self.m_pMobActor:getLocoMotion():getPosition()
    self.flyLocomotion.m_MoveTarget.x = pos.x
    self.flyLocomotion.m_MoveTarget.y = pos.y - 100
    self.flyLocomotion.m_MoveTarget.z = pos.z
    self.m_TargetLandBlock.x = pos.x
    self.m_TargetLandBlock.y = pos.y - 100
    self.m_TargetLandBlock.z = pos.z
  end
  local animId = 100912
  if self.m_pMobActor:getBody():getNowPlaySeqID() ~= animId then
    self.m_pMobActor:playAnimById(animId)
  end
end

function AILuaAvoidRain:tickOnIdle()
  local viewDis = self.m_pMobActor:getViewDist()
  local landPos = AIFunctionMgr:findNearBiomeBlock(self.m_pMobActor, viewDis / BLOCK_SIZE, biomeStr)
  if not landPos:isZero() then
    local tx, ty, tz = BlockCenterCoord(landPos.x, landPos.y, landPos.z)
    self.m_TargetLandPos.x = tx
    self.m_TargetLandPos.y = ty
    self.m_TargetLandPos.z = tz
    self:turnStage(Move2Land)
    return
  end
end

function AILuaAvoidRain:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaAvoidRain:getMutexBits()
  return self.iMutex
end

function AILuaAvoidRain:canInterruptInteract()
  return false
end

function AILuaAvoidRain:canInterruptedByInteract()
  return true
end

function AILuaAvoidRain:getMotionType()
  return FLY_STAY_BLOCK
end
