AILuaSeaGullDisturbFishing = {}
AILuaSeaGullDisturbFishing.iMutex = 3
AILuaSeaGullDisturbFishing.m_pMobActor = nil
AILuaSeaGullDisturbFishing.m_TickNum = 4
AILuaSeaGullDisturbFishing.m_TickCount = 0
AILuaSeaGullDisturbFishing.m_bPriority = 0
AILuaSeaGullDisturbFishing.m_isRunning = false
AILuaSeaGullDisturbFishing.m_prop = 0
AILuaSeaGullDisturbFishing.m_coldDownTick = 0
AILuaSeaGullDisturbFishing.m_coldDowncount = 0
AILuaSeaGullDisturbFishing.m_target = nil
AILuaSeaGullDisturbFishing.m_targetPlayer = nil

function AILuaSeaGullDisturbFishing:new(pActor, bPriority, tickNum, prop, coldDownTick)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_isRunning = false
  newclass.m_TickNum = tickNum
  newclass.m_TickCount = 0
  newclass.m_prop = prop
  newclass.m_coldDownTick = coldDownTick
  newclass.m_coldDowncount = 0
  newclass.m_target = nil
  newclass.m_targetPlayer = nil
  newclass.m_DelayTick = 0
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  return newclass
end

function AILuaSeaGullDisturbFishing:willRun()
  if self.m_DelayTick >= 0 then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_DelayTick = 3
  if BlockUtil:GenRandomInt(99) < self.m_prop and (self.m_coldDowncount == 0 or self.m_pMobActor:getAge() - self.m_coldDowncount > self.m_coldDownTick) then
    local playerList = std.vector_ClientPlayer__()
    local target
    AIFunctionMgr:selectAllPlayers(playerList, self.m_pMobActor, self.m_pMobActor:getViewDist())
    for i = 0, playerList:size() - 1 do
      local player = playerList[i]
      if player and player:isFishing() and player:getFishResultItemId() ~= 0 and not player:getLivingAttrib():hasBuff(1028, 1) then
        target = player
      end
    end
    if target then
      self.m_target = target:getFishhookObjId()
      self.m_targetPlayer = target:getObjId()
      return true
    end
  end
  return false
end

function AILuaSeaGullDisturbFishing:continueRun()
  if self.m_target == 0 and not self.livingLocomotion.m_HasTarget then
    return false
  end
  if 0 <= self.m_DelayTick then
    self.m_DelayTick = self.m_DelayTick - 1
    return true
  end
  self.m_DelayTick = 2
  if self.m_target ~= 0 then
    local Fishhook = AIFunctionMgr:getActorByObjId(self.m_pMobActor, self.m_target)
    if not Fishhook then
      return false
    end
    local player = AIFunctionMgr:getActorByObjId(self.m_pMobActor, self.m_targetPlayer)
    if not (player and player:isFishing()) or player:getFishResultItemId() == 0 then
      return false
    end
  end
  return true
end

function AILuaSeaGullDisturbFishing:isInterruptible()
  return true
end

function AILuaSeaGullDisturbFishing:start()
  local Fishhook = AIFunctionMgr:getActorByObjId(self.m_pMobActor, self.m_target)
  if Fishhook then
    local pos = Fishhook:getLocoMotion():getPosition()
    self.livingLocomotion.m_HasTarget = true
    self.livingLocomotion.m_MoveTarget.x = pos.x
    self.livingLocomotion.m_MoveTarget.y = pos.y
    self.livingLocomotion.m_MoveTarget.z = pos.z
    self.livingLocomotion:setBehaviorOn(2048)
    self.m_pMobActor:playAnimById(100101)
  end
  self.m_DelayTick = 5
end

function AILuaSeaGullDisturbFishing:reset()
end

function AILuaSeaGullDisturbFishing:update()
  local Fishhook = AIFunctionMgr:getActorByObjId(self.m_pMobActor, self.m_target)
  if Fishhook then
    local pos = Fishhook:getLocoMotion():getPosition()
    local dist = self.m_pMobActor:getSquareDistToPos(pos.x, pos.y, pos.z)
    if dist < 10000 then
      local player = AIFunctionMgr:getActorByObjId(self.m_pMobActor, self.m_targetPlayer)
      if player then
        tolua.cast(player, "ClientPlayer"):clearFishResult()
      end
      self.m_pMobActor:getBody():playAnimBySeqId(100899)
      self.m_pMobActor:getWorld():getEffectMgr():playParticleEffectAsync("particles/sea_18_diaoyu.ent", Fishhook:getLocoMotion():getPosition(), 100, BlockMaterialUtil:GenRandomFloat() * 360, 0, false)
      local dir = Yaw2FowardDir(self.m_pMobActor:getLocoMotion().m_RotateYaw)
      self.livingLocomotion.m_HasTarget = true
      self.livingLocomotion.m_MoveTarget.x = pos.x + dir.x * 2000
      self.livingLocomotion.m_MoveTarget.y = pos.y + 1000
      self.livingLocomotion.m_MoveTarget.z = pos.z + dir.z * 2000
      self.livingLocomotion:setBehaviorOn(2048)
      self.m_coldDowncount = self.m_pMobActor:getAge()
      self.m_target = 0
    else
      self.livingLocomotion.m_HasTarget = true
      self.livingLocomotion.m_MoveTarget.x = pos.x
      self.livingLocomotion.m_MoveTarget.y = pos.y
      self.livingLocomotion.m_MoveTarget.z = pos.z
      self.livingLocomotion:setBehaviorOn(2048)
      self.m_pMobActor:playAnimById(100101)
    end
  end
end

function AILuaSeaGullDisturbFishing:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSeaGullDisturbFishing:getMutexBits()
  return self.iMutex
end

function AILuaSeaGullDisturbFishing:canInterruptInteract()
  return false
end

function AILuaSeaGullDisturbFishing:canInterruptedByInteract()
  return true
end

function AILuaSeaGullDisturbFishing:getMotionType()
  return IDLE
end
