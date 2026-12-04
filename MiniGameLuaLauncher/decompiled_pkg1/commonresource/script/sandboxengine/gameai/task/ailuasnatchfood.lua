AILuaSnatchFood = {}
local OutOfAI = 0
local Move2Target = 1
local Move2Relax = 2
local OnRelax = 3
local MoveFollow = 4
AILuaSnatchFood.m_Stage = OutOfAI
AILuaSnatchFood.iMutex = 3
AILuaSnatchFood.m_pMobActor = nil
AILuaSnatchFood.m_TickNum = 4
AILuaSnatchFood.m_TickCount = 0
AILuaSnatchFood.m_bPriority = 0
AILuaSnatchFood.m_isRunning = false
AILuaSnatchFood.m_TakeFoodId = 0
AILuaSnatchFood.m_TakeFoodAddUp = 0
AILuaSnatchFood.m_TakeFoodPos = WCoord()
AILuaSnatchFood.m_BindItemObjId = 0
AILuaSnatchFood.m_RelaxTick = 5
AILuaSnatchFood.m_RelaxEndAge = 0
AILuaSnatchFood.m_PathFindTimer = 0
AILuaSnatchFood.m_Speed = 0
AILuaSnatchFood.m_DelayTick = 0
AILuaSnatchFood.m_FollowObj = nil
AILuaSnatchFood.livingLocomotion = nil
AILuaSnatchFood.m_Probability = 0
AILuaSnatchFood.m_StageTick = 0
AILuaSnatchFood.m_soundTick = 0
AILuaSnatchFood.m_snatchTick = 0
AILuaSnatchFood.m_lastSnatchAge = -500
AILuaSnatchFood.m_Hp = 100

function AILuaSnatchFood:new(pActor, bPriority, tickNum, relaxTick, speed, probability, snatchTick)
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
  newclass.m_DelayTick = 0
  newclass.m_Probability = probability
  newclass.m_soundTick = 0
  newclass.m_snatchTick = snatchTick
  newclass.m_Hp = pActor:getAttrib():getHP()
  if pActor then
    newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  end
  return newclass
end

function AILuaSnatchFood:willRun()
  if self.m_pMobActor == nil then
    return false
  end
  if self.m_pMobActor:getAge() - AILuaSnatchFood.m_lastSnatchAge < self.m_snatchTick and self.m_snatchTick ~= 0 then
    return false
  end
  if 0 < self.m_DelayTick then
    self.m_DelayTick = self.m_DelayTick - 1
    return false
  end
  self.m_FollowObj = nil
  local findRange = self.m_pMobActor:getViewDist()
  local objId = AIFunctionMgr:selectNearPlayerWithFoodInTheHand(self.m_pMobActor, findRange)
  if objId <= 0 then
    return false
  end
  self.m_FollowObj = AIFunctionMgr:getActorByObjId(self.m_pMobActor, objId)
  if not self.m_FollowObj then
    return false
  end
  if BlockUtil:GenRandomInt(99) < self.m_Probability then
    self.m_RelaxPos = nil
    self.m_Stage = Move2Target
    self.m_checkFoodTick = 15
    self.m_checkRestTick = 15
    self.m_checkMoveTick = 15
    self.m_Hp = self.m_pMobActor:getAttrib():getHP()
    return true
  end
  return false
end

function AILuaSnatchFood:continueRun()
  if self.m_pMobActor:getAge() - AILuaSnatchFood.m_lastSnatchAge < self.m_snatchTick and self.m_snatchTick ~= 0 then
    if self.m_BindItemObjId ~= 0 then
      AIFunctionMgr:unbindItemFromActor(self.m_pMobActor, self.m_BindItemObjId)
      self.m_BindItemObjId = 0
    end
    return false
  end
  if self.m_Stage == OutOfAI then
    if self.m_BindItemObjId ~= 0 then
      AIFunctionMgr:unbindItemFromActor(self.m_pMobActor, self.m_BindItemObjId)
      self.m_BindItemObjId = 0
    end
    self.m_DelayTick = 400
    AILuaSnatchFood.m_lastSnatchAge = self.m_pMobActor:getAge()
    return false
  end
  if self.m_FollowObj == nil or self.m_FollowObj:isDead() or self.m_FollowObj:needClear() then
    if self.m_BindItemObjId ~= 0 then
      AIFunctionMgr:unbindItemFromActor(self.m_pMobActor, self.m_BindItemObjId)
      self.m_BindItemObjId = 0
    end
    AILuaSnatchFood.m_lastSnatchAge = self.m_pMobActor:getAge()
    return false
  end
  return true
end

function AILuaSnatchFood:isInterruptible()
  return false
end

function AILuaSnatchFood:start()
end

function AILuaSnatchFood:reset()
end

function AILuaSnatchFood:Move2Target()
  if self.m_checkMoveTick > 0 then
    self.m_checkMoveTick = self.m_checkMoveTick - 1
  else
    self.m_Stage = OutOfAI
  end
  if self.m_FollowObj == nil or self.m_FollowObj:isDead() or self.m_FollowObj:needClear() or self.m_FollowObj:isInWater() then
    self.m_Stage = OutOfAI
    return
  else
    local findRange = self.m_pMobActor:getViewDist()
    local objId = AIFunctionMgr:selectNearPlayerWithFoodInTheHand(self.m_pMobActor, findRange)
    tmp_FollowObj = AIFunctionMgr:getActorByObjId(self.m_pMobActor, objId)
    if not tmp_FollowObj or tmp_FollowObj ~= self.m_FollowObj then
      self.m_Stage = OutOfAI
      return
    end
    local foodId, useTime, addFood = AIFunctionMgr:getFoodIdInTheHand(self.m_FollowObj, 0, 0)
    if foodId <= 0 then
      self.m_FollowObj = nil
      self.m_Stage = OutOfAI
      return
    end
    if 0 < self.m_checkFoodTick then
      self.m_checkFoodTick = self.m_checkFoodTick - 1
    else
      self.m_Stage = OutOfAI
    end
    if self.m_FollowObj == nil then
      self.m_Stage = OutOfAI
    end
    self.m_pMobActor:setLookAt(self.m_FollowObj, 30, self.m_pMobActor:getVerticalFaceSpeed())
    if self.m_FollowObj == nil then
      self.m_Stage = OutOfAI
    end
    local sqrDist = self.m_pMobActor:getSquareDistToActor(self.m_FollowObj)
    local targetPos = self.m_FollowObj:getLocoMotion():getPosition()
    self.livingLocomotion.m_HasTarget = true
    self.livingLocomotion.m_MoveTarget.x = targetPos.x
    self.livingLocomotion.m_MoveTarget.y = targetPos.y
    self.livingLocomotion.m_MoveTarget.z = targetPos.z
    self.livingLocomotion:setBehaviorOn(2048)
    local animId = 100101
    if self.m_pMobActor:getBody():getNowPlaySeqID() ~= animId then
      self.m_pMobActor:playAnimById(animId)
    end
    if sqrDist < 6400 then
      self.m_Stage = Move2Relax
      self.m_checkRestTick = 15
      return
    end
  end
end

function AILuaSnatchFood:Move2Relax()
  if self.m_checkRestTick > 0 then
    self.m_checkRestTick = self.m_checkRestTick - 1
  else
    self.m_Stage = OutOfAI
  end
  if self.m_RelaxPos == nil then
    local animId = 100899
    if self.m_pMobActor:getBody():getNowPlaySeqID() ~= animId then
      self.m_pMobActor:playAnimById(animId)
    end
    if self.m_FollowObj == nil then
      self.m_Stage = OutOfAI
    end
    local findRange = self.m_pMobActor:getViewDist()
    local objId = AIFunctionMgr:selectNearPlayerWithFoodInTheHand(self.m_pMobActor, findRange)
    tmp_FollowObj = AIFunctionMgr:getActorByObjId(self.m_pMobActor, objId)
    if not tmp_FollowObj or tmp_FollowObj ~= self.m_FollowObj then
      self.m_Stage = OutOfAI
      return
    end
    local foodId, useTime, addFood = AIFunctionMgr:getFoodIdInTheHand(self.m_FollowObj, 0, 0)
    if self.m_FollowObj == nil or foodId <= 0 then
      self.m_Stage = OutOfAI
      return
    end
    local index_tmp = self.m_FollowObj:getCurShortcut() + self.m_FollowObj:getShortcutStartIndex()
    self.m_FollowObj:getBackPack():removeItem(index_tmp, 1)
    self.m_TakeFoodId = foodId
    self.m_TakeFoodAddUp = addFood
    self.m_BindItemObjId = AIFunctionMgr:bindItemToActor(self.m_pMobActor, foodId, 508)
    self.m_TakeFoodPos = self.m_pMobActor:getPosition()
    self.m_RelaxPos = AIFunctionMgr:findNearestRelaxBlockPos(self.m_pMobActor, self.m_TakeFoodPos, 9)
    self.livingLocomotion.m_HasTarget = true
    self.livingLocomotion.m_MoveTarget.x = self.m_RelaxPos.x
    self.livingLocomotion.m_MoveTarget.y = self.m_RelaxPos.y
    self.livingLocomotion.m_MoveTarget.z = self.m_RelaxPos.z
  else
    local sqrDist = self.m_pMobActor:getSquareDistToPos(self.m_RelaxPos.x, self.m_RelaxPos.y, self.m_RelaxPos.z)
    if sqrDist < 100 then
      self.m_Stage = OnRelax
      self.m_RelaxEndAge = self.m_pMobActor:getAge() + self.m_RelaxTick
      self.m_soundTick = 0
      self.checkRelaxTick = 10
      return
    end
  end
end

function AILuaSnatchFood:OnRelax()
  if self.checkRelaxTick and self.checkRelaxTick > 0 then
    self.checkRelaxTick = self.checkRelaxTick - 1
  else
    self.m_Stage = OutOfAI
  end
  if self.m_TakeFoodId then
    AIFunctionMgr:addFullUp(self.m_FollowObj, self.m_TakeFoodAddUp)
    self.m_TakeFoodId = 0
    self.m_TakeFoodAddUp = 0
  end
  local animId = 100903
  if self.m_pMobActor:getBody():getNowPlaySeqID() ~= animId then
    self.m_pMobActor:playAnimById(animId)
  end
  if 0 >= self.m_soundTick then
    self.m_soundTick = 4
    ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3622.laugh1", 1, 1)
  end
  if self.m_pMobActor:getAge() > self.m_RelaxEndAge then
    self.m_Stage = OutOfAI
    return
  end
end

function AILuaSnatchFood:update()
  if self.m_pMobActor:getAge() - AILuaSnatchFood.m_lastSnatchAge < self.m_snatchTick and self.m_snatchTick ~= 0 then
    self.m_Stage = OutOfAI
  end
  if self.m_pMobActor:getAttrib():getHP() ~= self.m_Hp and 0 < self.m_TakeFoodId then
    self.m_Hp = self.m_pMobActor:getAttrib():getHP()
    ActorComponentCallModule(self.m_pMobActor, "DropItemComponent", "dropItem", self.m_TakeFoodId, 1)
    if self.m_BindItemObjId ~= 0 then
      AIFunctionMgr:unbindItemFromActor(self.m_pMobActor, self.m_BindItemObjId)
      self.m_BindItemObjId = 0
    end
    self.m_Stage = OutOfAI
    self.m_TakeFoodId = 0
    return
  end
  if self.m_Stage == Move2Target then
    self:Move2Target()
  elseif self.m_Stage == Move2Relax then
    self:Move2Relax()
  elseif self.m_Stage == OnRelax then
    self:OnRelax()
  else
    self.m_Stage = OutOfAI
    return
  end
end

function AILuaSnatchFood:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaSnatchFood:getMutexBits()
  return self.iMutex
end

function AILuaSnatchFood:canInterruptInteract()
  return false
end

function AILuaSnatchFood:canInterruptedByInteract()
  return false
end

function AILuaSnatchFood:getMotionType()
  return FOLLOW_OWNER
end
