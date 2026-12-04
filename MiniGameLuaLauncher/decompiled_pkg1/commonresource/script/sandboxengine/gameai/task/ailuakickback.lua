AILuaKickBack = {}
AILuaKickBack.iMutex = 1
AILuaKickBack.m_pMobActor = nil
AILuaKickBack.m_TickNum = 4
AILuaKickBack.m_TickCount = 0
AILuaKickBack.m_bPriority = 0
AILuaKickBack.m_isRunning = false
AILuaKickBack.m_BehindPlayer = 0
AILuaKickBack.m_StandTick = 0
AILuaKickBack.m_BackDist = 0
AILuaKickBack.m_PlayerID = 0
AILuaKickBack.m_PlayerCount = 0
AILuaKickBack.m_DelayTick = 0
AILuaKickBack.m_Attacking = 0

function AILuaKickBack:new(pActor, bPriority, tickNum, standTick, backDist)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_StandTick = standTick
  newclass.m_BackDist = backDist
  newclass.m_PlayerID = 0
  newclass.m_PlayerCount = 0
  newclass.m_DelayTick = 5
  newclass.m_Attacking = 0
  return newclass
end

function AILuaKickBack:willRun()
  if self.m_DelayTick > 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return
  end
  self.m_DelayTick = 5
  local locoMotion = self.m_pMobActor:getLocoMotion()
  local dir = Yaw2FowardDir(locoMotion.m_RotateYaw)
  local backpos = WCoord()
  backpos:setElement(dir.x * locoMotion.m_BoundSize / 2, 0, dir.z * locoMotion.m_BoundSize / 2)
  local Player = self.m_pMobActor:getActorMgr():selectNearPlayerDefault(locoMotion:getPosition() - backpos, 150)
  if Player then
    local playerID = Player:getUin()
    local playerDir = Player:getLocoMotion():getPosition() - locoMotion:getPosition()
    local dotMultiply = (playerDir.x * -dir.x + playerDir.z * -dir.z) / math.sqrt(playerDir.x * playerDir.x + playerDir.z * playerDir.z)
    if dotMultiply >= math.cos(math.rad(45)) then
      if self.m_PlayerID == 0 or self.m_PlayerID ~= playerID then
        self.m_PlayerID = playerID
        self.m_PlayerCount = self.m_pMobActor:getAge()
      elseif self.m_pMobActor:getAge() - self.m_PlayerCount > self.m_StandTick then
        return true
      end
    end
  end
  return false
end

function AILuaKickBack:continueRun()
  if self.m_Attacking ~= 0 then
    return true
  end
  return false
end

function AILuaKickBack:isInterruptible()
  return true
end

function AILuaKickBack:start()
  local Player = self.m_pMobActor:getActorMgr():findPlayerByUin(self.m_PlayerID)
  if Player then
    if self.m_pMobActor:getLocoMotion().m_RotateYaw > 0 then
      self.m_pMobActor:getLocoMotion().m_RotateYaw = self.m_pMobActor:getLocoMotion().m_RotateYaw - 180
    else
      self.m_pMobActor:getLocoMotion().m_RotateYaw = self.m_pMobActor:getLocoMotion().m_RotateYaw + 180
    end
    local dir = Yaw2FowardDir(self.m_pMobActor:getLocoMotion().m_RotateYaw)
    local Dir = Player:getLocoMotion():getPosition() - self.m_pMobActor:getLocoMotion():getPosition()
    local dotMultiply = (Dir.x * dir.x + Dir.z * dir.z) / Dir:xzLength()
    if dotMultiply >= math.cos(math.rad(20)) then
      self.m_Attacking = self.m_pMobActor:getAge()
      self.m_pMobActor:playAnim(SEQ_ATTACK)
    end
  end
end

function AILuaKickBack:reset()
  self.m_PlayerID = 0
  self.m_PlayerCount = 0
end

function AILuaKickBack:update()
  if self.m_pMobActor:getAge() - self.m_Attacking > 10 then
    local Player = self.m_pMobActor:getActorMgr():findPlayerByUin(self.m_PlayerID)
    if Player then
      local dir = Yaw2FowardDir(self.m_pMobActor:getLocoMotion().m_RotateYaw)
      local setmotion = Rainbow.Vector3f()
      setmotion.x = dir.x * self.m_BackDist
      setmotion.y = 0
      setmotion.z = dir.z * self.m_BackDist
      Player:setMotionChange(setmotion, true)
      self.m_pMobActor:doActualAttack(Player)
      self.m_pMobActor:playAnim(0)
      self.m_Attacking = 0
      ActorComponentCallModule(self.m_pMobActor, "ToAttackTargetComponent", "setTarget", nil)
      self.m_pMobActor:setBeHurtTarget(nil)
    end
  end
end

function AILuaKickBack:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaKickBack:getMutexBits()
  return self.iMutex
end

function AILuaKickBack:canInterruptInteract()
  return false
end

function AILuaKickBack:canInterruptedByInteract()
  return true
end

function AILuaKickBack:getMotionType()
  return ATK_MELEE
end
