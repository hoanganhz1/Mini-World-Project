AILuaFindTreasures = {}
local class = AILuaFindTreasures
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
  return -1
end

function class:new(pActor, bPriority, blockid, range, frequency, openTime, speed, digTime)
  local newIns = {}
  setmetatable(newIns, self)
  self.__index = self
  newIns.m_pMobActor = pActor
  newIns.m_bPriority = bPriority
  newIns.m_blockId = blockid
  newIns.m_range = range
  newIns.m_frequency = frequency * 1000
  newIns.m_openTime = openTime * 1000
  newIns.m_speed = speed
  newIns.m_digTickNum = digTime * 4
  newIns.m_lastFindTime = 0
  newIns.m_isOpen = false
  newIns.m_targetPos = WCoord()
  newIns.m_isReachBlock = false
  newIns.m_digTickCount = 0
  newIns.m_isComplete = false
  return newIns
end

function class:willRun()
  if self.m_isOpen then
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
    if CommonUtil:getSystemTick() - self.m_lastFindTime >= self.m_openTime then
      self.m_isOpen = false
      ActorComponentCallModule(self.m_pMobActor, "EffectComponent", "stopBodyEffectByName", "aixin")
    end
  end
  return false
end

function class:start()
  local targetPos = BlockBottomCenter(self.m_targetPos)
  self.m_pMobActor:getNavigator():tryMoveTo(targetPos.x, targetPos.y, targetPos.z, self.m_speed)
  self.m_isReachBlock = false
  self.m_isComplete = false
end

function class:continueRun()
  return not self.m_isComplete
end

function class:update()
  if not self.m_isReachBlock then
    if PosSquareDistanceToPos(self.m_pMobActor:getPosition(), BlockBottomCenter(self.m_targetPos)) <= math.pow(BLOCK_SIZE, 2) then
      self.m_pMobActor:getNavigator():clearPathEntity()
      self.m_isReachBlock = true
      self.m_digTickCount = self.m_digTickNum
      ActorMotionSwitchToAnim_Begin(self.m_pMobActor, SEQ_DOG_PADDLE, self.m_digTickNum * 5)
      ActorComponentCallModule(self.m_pMobActor, "EffectComponent", "playBodyEffectByName", "paoxue")
      ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3914.snowplowing", self.m_pMobActor:getSoundVolume(), self.m_pMobActor:getSoundPitch())
    end
  else
    if not self:CheckDistanceToTarget(2) then
      return
    end
    self.m_digTickCount = self.m_digTickCount - 1
    if self.m_digTickCount <= 0 then
      self.m_isComplete = true
      local genDirection = 45
      local genDistance = BLOCK_SIZE
      local x, y, z = self.m_pMobActor:getFaceDir(0, 0, 0)
      local faceDir = Rainbow.Vector3f(x, 0, z)
      local matrix = Rainbow.Matrix3x3f()
      matrix:SetAxisAngle(Rainbow.Vector3f.yAxis, math.rad(genDirection))
      matrix = Rainbow.Matrix4x4f(matrix)
      local targetDir = matrix:MultiplyVector3(faceDir):GetNormalizedSafe()
      local wcTargetDir = WCoord(targetDir.x * genDistance, targetDir.y * genDistance, targetDir.z * genDistance)
      local genPos = self.m_pMobActor:getPosition()
      genPos = genPos + wcTargetDir
      AIFunctionMgr:GenerateChestItems(self.m_pMobActor, 12731, genPos, BLOCK_SIZE * 0.3)
    end
  end
end

function class:reset()
  self.m_pMobActor:getNavigator():clearPathEntity()
  self.m_lastFindTime = CommonUtil:getSystemTick()
  self.m_targetPos:setElement(0, 0, 0)
  self.m_digTickCount = 0
  self.m_isOpen = false
  self.m_isReachBlock = false
  self.m_isComplete = false
  ActorMotionSwitchToAnim_End(self.m_pMobActor, SEQ_DOG_PADDLE)
  ActorComponentCallModule(self.m_pMobActor, "EffectComponent", "stopBodyEffectByName", "aixin")
  ActorComponentCallModule(self.m_pMobActor, "EffectComponent", "stopBodyEffectByName", "paoxue")
end

function class:TriggerFindTreasures(player)
  if CommonUtil:getSystemTick() - self.m_lastFindTime >= self.m_frequency and not self.m_isOpen then
    if not AILuaManager:HasTaskRunning(self.m_pMobActor:getAILuaKey(), PREY_ON) then
      AIFunctionMgr:rotateFaceToActor(self.m_pMobActor, player)
    end
    player:shortcutItemUsed()
    self.m_lastFindTime = CommonUtil:getSystemTick()
    self.m_isOpen = true
    ActorComponentCallModule(self.m_pMobActor, "EffectComponent", "playBodyEffectByName", "aixin")
    ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3914.praise", self.m_pMobActor:getSoundVolume(), self.m_pMobActor:getSoundPitch())
    NewBattlePassEventOnTrigger("rabbittreasure")
  end
end

function class:CheckDistanceToTarget(multiple)
  if PosSquareDistanceToPos(self.m_pMobActor:getPosition(), BlockBottomCenter(self.m_targetPos)) > math.pow(BLOCK_SIZE * multiple, 2) then
    self.m_isComplete = true
    return false
  end
  return true
end
