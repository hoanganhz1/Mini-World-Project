local bitUtil = require("bit")
AILuaPreyOn = {}
local class = AILuaPreyOn
class.m_MutexBits = 1
class.m_pMobActor = nil
class.m_bPriority = 0
class.m_TickNum = 1
class.m_TickCount = 0
class.m_isRunning = false

function class:setMutexBits(iMutex)
  self.m_MutexBits = iMutex
end

function class:getMutexBits()
  return self.m_MutexBits
end

function class:isInterruptible()
  return true
end

function class:canInterruptInteract()
  return false
end

function class:canInterruptedByInteract()
  return true
end

function class:getMotionType()
  return PREY_ON
end

function class:new(pActor, bPriority, blockid, range, frequency, prob, speed, digTime, mobDis, killTime)
  local newIns = {}
  setmetatable(newIns, self)
  self.__index = self
  newIns.m_pMobActor = pActor
  newIns.m_bPriority = bPriority
  newIns.m_blockId = blockid
  newIns.m_range = range
  newIns.m_frequency = frequency * 1000
  newIns.m_prob = prob
  newIns.m_speed = speed
  newIns.m_digTickNum = digTime * 4
  newIns.m_mobDis = mobDis * BLOCK_SIZE
  newIns.m_killTickNum = killTime * 4
  newIns.m_lastFindTime = CommonUtil:getSystemTick()
  newIns.m_targetPos = WCoord()
  newIns.m_isReachBlock = false
  newIns.m_digTickCount = 0
  newIns.m_mob = nil
  newIns.m_isFindRabbit = false
  newIns.m_killTickCount = 0
  newIns.m_isComplete = false
  return newIns
end

function class:willRun()
  if CommonUtil:getSystemTick() - self.m_lastFindTime >= self.m_frequency and math.random(100) <= self.m_prob then
    self.m_lastFindTime = CommonUtil:getSystemTick()
    local ret, x, y, z = AIFunctionMgr:GetNearestBlockPos(self.m_pMobActor, self.m_blockId, self.m_range, 0, 0, 0)
    if ret then
      local blockId = AIFunctionMgr:GetBlockId(x, y, z)
      if blockId == self.m_blockId then
        self.m_targetPos:setElement(x, y, z)
        local targetPos = BlockBottomCenter(self.m_targetPos)
        ret = self.m_pMobActor:getNavigator():canMoveTo(targetPos.x, targetPos.y, targetPos.z)
        if ret then
          return true
        end
      end
    end
  end
  return false
end

function class:start()
  self.max_timeout = CommonUtil:getSystemTick()
  local targetPos = BlockBottomCenter(self.m_targetPos)
  self.m_pMobActor:getNavigator():tryMoveTo(targetPos.x, targetPos.y, targetPos.z, self.m_speed)
  self.m_isReachBlock = false
  self.m_isFindRabbit = false
  self.m_isComplete = false
end

function class:continueRun()
  if self.m_isComplete then
    return false
  elseif not self.m_isReachBlock and not self.m_isFindRabbit and CommonUtil:getSystemTick() - self.max_timeout >= (self.m_digTickNum + self.m_killTickNum) * 1000 then
    return false
  else
    return true
  end
end

function class:update()
  if not self.m_isReachBlock then
    if PosSquareDistanceToPos(self.m_pMobActor:getPosition(), BlockBottomCenter(self.m_targetPos)) <= math.pow(BLOCK_SIZE * 1.8, 2) then
      self.m_isReachBlock = true
      self.m_pMobActor:getNavigator():clearPathEntity()
      self.m_digTickCount = self.m_digTickNum
      self.m_cur_aniName = SEQ_DOG_PADDLE
      ActorMotionSwitchToAnim_Begin(self.m_pMobActor, SEQ_DOG_PADDLE, (self.m_digTickNum + self.m_killTickNum) * 5)
      ActorComponentCallModule(self.m_pMobActor, "EffectComponent", "playBodyEffectByName", "paoxue")
      ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3914.snowplowing", self.m_pMobActor:getSoundVolume(), self.m_pMobActor:getSoundPitch())
    end
  elseif not self.m_isFindRabbit then
    if not self:CheckDistanceToTarget(3) then
      return
    end
    self.m_digTickCount = self.m_digTickCount - 1
    if self.m_digTickCount <= 0 then
      ActorComponentCallModule(self.m_pMobActor, "EffectComponent", "stopBodyEffectByName", "paoxue")
      self.m_isFindRabbit = true
      local world = self.m_pMobActor:getWorld()
      local blockMaterial = world:getBlockMaterial(self.m_targetPos)
      blockMaterial = tolua.cast(blockMaterial, "BlockThicket")
      if blockMaterial and blockMaterial.hasMob and blockMaterial:hasMob(world, self.m_targetPos) then
        local actorPos = self.m_pMobActor:getPosition()
        local x, y, z = self.m_pMobActor:getFaceDir(0, 0, 0)
        local targetDir = WCoord(x * self.m_mobDis, 0, z * self.m_mobDis)
        actorPos = actorPos + targetDir
        local mob = blockMaterial:dropMob(world, self.m_targetPos)
        if mob then
          self.m_BoundHeight = mob:getLocoMotion().m_BoundHeight
          self.m_BoundSize = mob:getLocoMotion().m_BoundSize
          mob:getLocoMotion():setBound(0, 0)
          self.m_isMinicodeRole = ActorComponentCallModule(mob, "ClientActorFuncWrapper", "isMinicodeRole")
          ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setMinicodeRole", true)
          mob:setPosition(actorPos)
          mob:setAIActive(false)
          mob:getBody():setFreeAnimLayer(true)
          mob:playAnim(SEQ_SNOWHARE_HIDE)
          self.m_mob = mob
          self.m_killTickCount = self.m_killTickNum
          self.m_cur_aniName = SEQ_MOBEAT
          self.m_pMobActor:playAnim(SEQ_MOBEAT)
        else
          self.m_isComplete = true
        end
      else
        self.m_isComplete = true
      end
    end
  else
    if not self:CheckDistanceToTarget(3) then
      return
    end
    self.m_killTickCount = self.m_killTickCount - 1
    if 0 >= self.m_killTickCount then
      if self.m_mob then
        self.m_mob:onDie()
        self.m_mob = nil
      end
      self.m_isComplete = true
    end
  end
end

function class:reset()
  self.m_pMobActor:getNavigator():clearPathEntity()
  self.m_lastFindTime = CommonUtil:getSystemTick()
  self.m_targetPos:setElement(0, 0, 0)
  self.m_digTickCount = 0
  self.m_killTickCount = 0
  self.m_isReachBlock = false
  self.m_isFindRabbit = false
  self.m_isComplete = false
  if self.m_cur_aniName then
    ActorMotionSwitchToAnim_End(self.m_pMobActor, self.m_cur_aniName)
    self.m_cur_aniName = nil
  end
  ActorComponentCallModule(self.m_pMobActor, "EffectComponent", "stopBodyEffectByName", "paoxue")
  if self.m_mob then
    self.m_mob:getLocoMotion():setBound(self.m_BoundHeight, self.m_BoundSize)
    ActorComponentCallModule(self.m_mob, "ClientActorFuncWrapper", "setMinicodeRole", self.m_isMinicodeRole)
    self.m_mob:playAnim(SEQ_STAND)
    self.m_mob:getBody():setFreeAnimLayer(false)
    self.m_mob:setAIActive(true)
    self.m_mob = nil
  end
end

function class:CheckDistanceToTarget(multiple)
  if PosSquareDistanceToPos(self.m_pMobActor:getPosition(), BlockBottomCenter(self.m_targetPos)) > math.pow(BLOCK_SIZE * multiple, 2) then
    self.m_isComplete = true
    return false
  end
  return true
end
