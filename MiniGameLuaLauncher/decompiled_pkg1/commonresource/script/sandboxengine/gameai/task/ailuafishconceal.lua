AILuaFishConceal = {}
AILuaFishConceal.iMutex = 0
AILuaFishConceal.m_pMobActor = nil
AILuaFishConceal.m_TickNum = 1
AILuaFishConceal.m_TickCount = 0
AILuaFishConceal.m_bPriority = 0
AILuaFishConceal.m_isRunning = false
AILuaFishConceal.m_BlockId = 23
AILuaFishConceal.m_Range = 6
AILuaFishConceal.m_TargetPos = nil
AILuaFishConceal.m_AnimTick = 0
AILuaFishConceal.livingLocomotion = nil
AILuaFishConceal.m_ValidPos = WCoord()
AILuaFishConceal.m_Attack = false
AILuaFishConceal.m_SwimHigh = 4200
AILuaFishConceal.m_Hide = false
AILuaFishConceal.m_foundStone = false
AILuaFishConceal.m_StoneContainer = {}
AILuaFishConceal.m_Target = nil
AILuaFishConceal.m_Dist = 1600
AILuaFishConceal.m_DelayTick = 0
AILuaFishConceal.m_DelayAttack = false
AILuaFishConceal.m_ConcealTick = 0
AILuaFishConceal.m_swimTick = 0
AILuaFishConceal.m_FishHp = 500
AILuaFishConceal.m_AttackCD = 5

function AILuaFishConceal:new(pActor, bPriority, tickNum, blockid, dist, SwimHigh)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_TickNum = tickNum
  newclass.m_BlockId = blockid
  newclass.m_isRunning = false
  newclass.m_TargetPos = nil
  newclass.m_ValidPos = WCoord()
  newclass.m_Dist = dist
  newclass.m_SwimHigh = SwimHigh
  newclass.m_FishHp = pActor:getAttrib():getHP()
  newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  return newclass
end

function AILuaFishConceal:willRun()
  return true
end

function AILuaFishConceal:stayInBlock()
  local pos = self.m_pMobActor:getLocoMotion():getPosition()
  local blockid = self.m_pMobActor:getWorld():getBlockID(pos.x / 100, pos.y / 100, pos.z / 100)
  if blockid == self.m_BlockId and #self.m_StoneContainer < 3 and self.m_Hide == false and self.m_Attack == false then
    self.m_Hide = true
    self.m_pMobActor:getLivingAttrib():addBuff(1022, 1, 0)
    self.m_pMobActor:getBody():stopAllAnim()
    self.m_pMobActor:playAnim(SEQ_FISHCONCEAL, false, 127, 0)
    self.m_StoneContainer = {}
    for i = 0, 4 do
      self.m_StoneContainer[i + 1] = {}
      for j = 0, 4 do
        self.m_StoneContainer[i + 1][j + 1] = {}
        for k = 0, 4 do
          blockid = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 - 2 + j, pos.y / 100 + 2 - i, pos.z / 100 + 2 - k)
          if blockid == 4 then
            blockid = 3
          end
          self.m_StoneContainer[i + 1][j + 1][k + 1] = blockid
        end
      end
    end
  end
end

function AILuaFishConceal:tick_manager()
  if self.m_ConcealTick > 0 then
    self.m_ConcealTick = self.m_ConcealTick - 1
  end
  if 0 < self.m_swimTick then
    self.m_swimTick = self.m_swimTick - 1
  end
  if 0 < self.m_DelayTick then
    self.m_DelayTick = self.m_DelayTick - 1
  end
  if 0 < self.m_AttackCD then
    self.m_AttackCD = self.m_AttackCD - 1
  end
  if self.m_Hide == true and self.m_DelayAttack == false then
    if self.m_pMobActor:getBody():getNowPlaySeqID() ~= 100883 then
      self.m_pMobActor:getBody():stopAllAnim()
      self.m_pMobActor:playAnim(SEQ_FISHCONCEAL, false, 127, 0)
    end
    local pos = self.m_pMobActor:getLocoMotion():getPosition()
    local blockid = self.m_pMobActor:getWorld():getBlockID(pos.x / 100, pos.y / 100, pos.z / 100)
    if blockid ~= self.m_BlockId then
      self.m_Hide = false
      self.m_pMobActor:playAnim(SEQ_PLAY_ACT, false, 127, 0)
      self.m_Attack = true
      self.m_foundStone = false
      self.m_DelayAttack = false
      self.livingLocomotion.m_HasTarget = true
    end
  end
end

function AILuaFishConceal:findBottomBlocks(pos, serchid)
  while pos.y > 0 do
    local blockid = self.m_pMobActor:getWorld():getBlockID(pos.x, pos.y, pos.z)
    local pos_tmp = WCoord()
    if blockid ~= 3 and blockid == self.m_BlockId then
      local isFullofStone = true
      for i = 0, 2 do
        for j = 0, 2 do
          for k = 0, 2 do
            blockid = self.m_pMobActor:getWorld():getBlockID(pos.x - 1 + j, pos.y - i, pos.z + 1 - k)
            if blockid ~= self.m_BlockId then
              isFullofStone = false
              return false
            end
          end
        end
      end
      if isFullofStone == true then
        pos_tmp:setElement(pos.x * 100, pos.y * 100, pos.z * 100)
        return true, pos_tmp
      end
    elseif blockid ~= 3 and blockid ~= self.m_BlockId then
      ret_BottomBlock = false
      return false, pos_tmp
    end
    pos.y = pos.y - 1
  end
end

function AILuaFishConceal:Dive_serch_stone()
  if self.m_ConcealTick == 0 and self.m_Hide == false and self.m_Attack == false and self.m_foundStone == true and self.m_DelayAttack == false then
    self.m_foundStone = false
    self.m_Hide = false
    self.m_Attack = false
    self.m_DelayTick = 5
  end
  if self.m_Attack == false and self.m_foundStone == false and self.m_Hide == false then
    local pos = self.m_pMobActor:getLocoMotion():getPosition()
    local ret, x, y, z = self.m_pMobActor:getLocoMotion():findRandTargetBlock(0, 0, 0, 15, 5, nil)
    while ret ~= true and y > self.m_SwimHigh and pos ~= self.m_ValidPos do
      ret, x, y, z = self.m_pMobActor:getLocoMotion():findRandTargetBlock(0, 0, 0, 15, 5, nil)
    end
    if self.m_foundStone == false and self.m_swimTick == 0 and self.m_Attack == false and self.m_ConcealTick == 0 then
      self.m_ValidPos:setElement(x, y, z)
      self.livingLocomotion.m_MoveTarget = self.m_ValidPos
      self.m_swimTick = 5
    end
    local ret_BottomBlock = false
    local pos_set = self.m_pMobActor:getLocoMotion():getPosition() / 100
    local postmp
    ret_BottomBlock, postmp = self:findBottomBlocks(pos_set, self.m_BlockId)
    if ret_BottomBlock == true and self.m_foundStone == false and self.m_ConcealTick == 0 and self.m_DelayTick == 0 then
      self.livingLocomotion.m_MoveTarget = postmp
      self.m_foundStone = true
      self.m_ConcealTick = 10
    end
  end
  if self.m_foundStone == true and self.m_Hide == false and self.m_Attack == false and self.m_ConcealTick > 0 then
    local pos = self.m_pMobActor:getLocoMotion():getPosition()
    pos = self.m_pMobActor:getLocoMotion():getPosition()
    local pos_count = 0
    local blockid = self.m_pMobActor:getWorld():getBlockID(pos.x, pos.y, pos.z)
    while 0 < pos.y - pos_count and blockid ~= self.m_BlockId and pos_count < 1000 do
      blockid = self.m_pMobActor:getWorld():getBlockID(pos.x, pos.y - pos_count, pos.z)
      pos_count = pos_count + 1
    end
    pos = self.m_pMobActor:getLocoMotion():getPosition()
    self.m_ValidPos:setElement(pos.x, pos.y - pos_count, pos.z)
    self.livingLocomotion.m_MoveTarget = self.m_ValidPos
    pos = self.m_pMobActor:getLocoMotion():getPosition()
    blockid = self.m_pMobActor:getWorld():getBlockID(pos.x / 100, pos.y / 100 - 1, pos.z / 100)
    if blockid == self.m_BlockId then
      for i = 0, 2 do
        for j = 0, 2 do
          for k = 0, 2 do
            blockid = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 - 1 + j, pos.y / 100 - 1 - i, pos.z / 100 + 1 - k)
            if blockid ~= self.m_BlockId then
              self.m_foundStone = false
              break
            end
          end
        end
      end
      if self.m_foundStone == true then
        self.m_pMobActor:getLocoMotion():setBound(-1, -1)
        pos = self.m_pMobActor:getLocoMotion():getPosition()
        pos.y = pos.y - 200
        self.livingLocomotion.m_MoveTarget = pos
        ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3630.lightstickfish1", 1, 1)
        self.m_pMobActor:getLocoMotion():setBound(70, 70)
        self.m_Hide = true
        ActorComponentCallModule(self.m_pMobActor, "EffectComponent", "playBodyEffectByName", "sea_31_qianfu")
        self.m_pMobActor:getLivingAttrib():addBuff(1022, 1, 0)
        self.m_pMobActor:getBody():stopAllAnim()
        self.m_pMobActor:playAnim(SEQ_FISHCONCEAL, false, 127, 0)
        pos = self.m_pMobActor:getLocoMotion():getPosition()
        blockid = self.m_pMobActor:getWorld():getBlockID(pos.x / 100, pos.y / 100, pos.z / 100)
        self.m_StoneContainer = {}
        for i = 0, 4 do
          self.m_StoneContainer[i + 1] = {}
          for j = 0, 4 do
            self.m_StoneContainer[i + 1][j + 1] = {}
            for k = 0, 4 do
              blockid = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 - 2 + j, pos.y / 100 + 2 - i, pos.z / 100 + 2 - k)
              if blockid == 4 then
                blockid = 3
              end
              self.m_StoneContainer[i + 1][j + 1][k + 1] = blockid
            end
          end
        end
      end
    else
      local ret_BottomBlock = false
      ret_BottomBlock = self.m_pMobActor:getLocoMotion():findBottomBlock(self.m_BlockId)
      if ret_BottomBlock == false then
        self.m_foundStone = false
      end
    end
  end
end

function AILuaFishConceal:LeaveStone()
  if self.m_Hide == true and self.m_Attack == false and self.m_DelayAttack == false then
    local pos = self.m_pMobActor:getLocoMotion():getPosition()
    local downx, downy, downz = CoordDivBlock(pos.x, pos.y, pos.z)
    if self.m_Hide == true and self.m_DelayAttack == false then
      local close_mob = tolua.cast(self.m_pMobActor:selectNearMob(0, 0, self.m_Dist), "ClientMob")
      local close_pTarget = self.m_pMobActor:getActorMgr():selectNearPlayerDefault(self.m_pMobActor:getLocoMotion():getPosition(), self.m_Dist)
      if close_pTarget and not CurWorld:isGodMode() and close_pTarget:getLivingAttrib():hasBuff(999) == false then
        self.m_Target = close_pTarget
        local dist = self.m_Target:getLocoMotion():getPosition() - self.m_pMobActor:getLocoMotion():getPosition()
        if dist:length() < 400 then
          self.m_DelayTick = 2
          self.m_DelayAttack = true
          self.m_pMobActor:playAnimById(100874)
          self.m_pMobActor:getLocoMotion():setPosition(pos.x, pos.y + 100, pos.z)
        end
      elseif close_mob and close_mob:getDefID() ~= 3630 then
        self.m_Target = close_mob
        local dist = self.m_Target:getLocoMotion():getPosition() - self.m_pMobActor:getLocoMotion():getPosition()
        if dist:length() < 400 then
          self.m_DelayTick = 2
          self.m_DelayAttack = true
          self.m_pMobActor:playAnimById(100874)
          self.m_pMobActor:getLocoMotion():setPosition(pos.x, pos.y + 100, pos.z)
        end
      end
    end
    for i = 0, 4 do
      for j = 0, 4 do
        for k = 0, 4 do
          blockid = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 - 2 + j, pos.y / 100 + 2 - i, pos.z / 100 + 2 - k)
          if blockid == 4 then
            blockid = 3
          end
          if self.m_StoneContainer[i + 1][j + 1][k + 1] ~= blockid and self.m_Hide == true and self.m_DelayAttack == false then
            self.m_DelayAttack = true
            self.m_DelayTick = 2
            self.m_pMobActor:playAnimById(100874)
            self.m_pMobActor:getLocoMotion():setPosition(pos.x, pos.y + 100, pos.z)
            self.livingLocomotion.m_HasTarget = true
            local mob = tolua.cast(self.m_pMobActor:selectNearMob(0, 0, self.m_Dist), "ClientMob")
            local pTarget = self.m_pMobActor:getActorMgr():selectNearPlayerDefault(self.m_pMobActor:getLocoMotion():getPosition(), self.m_Dist)
            if pTarget and not CurWorld:isGodMode() then
              self.m_Target = pTarget
              self.m_Attack = true
              break
            end
            if mob and mob:getDefID() ~= 3630 then
              self.m_Target = mob
              self.m_Attack = true
              break
            end
            self.m_Target = nil
            self.m_Attack = false
            break
          elseif self.m_StoneContainer[i + 1][j + 1][k + 1] ~= blockid and blockid ~= 3 then
            self.m_StoneContainer[i + 1][j + 1][k + 1] = blockid
          end
        end
      end
    end
  end
  if self.m_Hide == false then
    self.m_StoneContainer = {}
  end
  if self.m_DelayAttack == true and self.m_DelayTick == 1 then
    ActorComponentCallModule(self.m_pMobActor, "EffectComponent", "playBodyEffectByName", "sea_31_qianfu")
  end
  if self.m_DelayAttack == true and self.m_DelayTick == 0 then
    self.m_Hide = false
    self.m_Attack = true
    self.m_foundStone = false
    self.m_DelayAttack = false
    ActorComponentCallModule(self.m_pMobActor, "SoundComponent", "playSound", "ent.3630.lightstickfish2", 1, 1)
    self.m_pMobActor:getLocoMotion():setBound(300, 300)
    local pos = self.m_pMobActor:getLocoMotion():getPosition()
    self.m_pMobActor:playAnimById(100100)
    self.m_pMobActor:getLocoMotion():setPosition(pos.x, pos.y + 100, pos.z)
    self.m_pMobActor:getLivingAttrib():removeBuff(1022)
    if self.m_Target == nil then
      self.m_Attack = false
      self.m_DelayTick = 20
    end
    self.livingLocomotion.m_HasTarget = true
  end
end

function AILuaFishConceal:BeenAtk()
  if self.m_Hide ~= true and self.m_pMobActor and self.m_Attack == false and self.m_pMobActor:getAttrib():getHP() ~= self.m_FishHp then
    self.m_Target = self.m_pMobActor:getBeHurtTarget()
    if self.m_pMobActor:getActorMgr():selectNearPlayerDefault(self.m_pMobActor:getLocoMotion():getPosition(), self.m_Dist) == self.m_Target and CurWorld:isGodMode() then
      self.m_Target = nil
    else
      self.m_FishHp = self.m_pMobActor:getAttrib():getHP()
      self.m_Hide = false
      self.m_Attack = true
      self.m_foundStone = false
      self.m_DelayAttack = false
      self.livingLocomotion.m_HasTarget = true
    end
  end
end

function AILuaFishConceal:AtkMobOrPlayer()
  if nil == self.m_Target or self.m_Target:needClear() then
    self.m_Target = nil
    if self.m_Attack == true then
      self.m_DelayTick = 6
    end
    self.m_Attack = false
  end
  if self.m_pMobActor:getActorMgr():selectNearPlayerDefault(self.m_pMobActor:getLocoMotion():getPosition(), self.m_Dist) == self.m_Target and CurWorld:isGodMode() then
    self.m_Target = nil
  end
  if self.m_Attack == true and self.m_Target ~= nil and self.m_AttackCD == 0 then
    local dist = self.m_Target:getLocoMotion():getPosition() - self.m_pMobActor:getLocoMotion():getPosition()
    local target_pos = self.m_Target:getLocoMotion():getPosition()
    local blockid_tmp = self.m_pMobActor:getWorld():getBlockID(target_pos.x / 100, target_pos.y / 100, target_pos.z / 100)
    if target_pos.y > 6200 or blockid_tmp == 0 then
      self.m_Target = nil
      self.m_Attack = false
    elseif dist:length() > 200 then
      self.livingLocomotion.m_MoveTarget = self.m_Target:getLocoMotion():getPosition()
    elseif dist:length() <= 200 then
      self.m_pMobActor:attackActor(self.m_Target, 2)
      local pos = self.m_pMobActor:getLocoMotion():getPosition()
      if pos.y > self.m_SwimHigh then
        self.m_Target = nil
        self.m_pMobActor:setBeHurtTarget(nil)
        self.m_pMobActor:setToAttackTarget(nil)
        self.m_Attack = false
      end
      self.m_AttackCD = 3
    end
  end
  if self.m_Target == nil and self.m_Attack == true then
    self.m_Attack = false
  end
end

function AILuaFishConceal:continueRun()
  return true
end

function AILuaFishConceal:isInterruptible()
  return true
end

function AILuaFishConceal:exposed()
end

function AILuaFishConceal:start()
  local pos = self.m_pMobActor:getLocoMotion():getPosition()
  self.m_ValidPos:setElement(pos.x, pos.y - 100, pos.z)
  local livingLocomotion = tolua.cast(self.m_pMobActor:getLocoMotion(), "LivingLocoMotion")
  self.livingLocomotion.m_MoveTarget = self.m_ValidPos
  self.livingLocomotion.m_HasTarget = true
  self.livingLocomotion:setBehaviorOn(16)
end

function AILuaFishConceal:reset()
end

function AILuaFishConceal:update()
  self:stayInBlock()
  self:tick_manager()
  self:Dive_serch_stone()
  self:LeaveStone()
  self:BeenAtk()
  self:AtkMobOrPlayer()
end

function AILuaFishConceal:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaFishConceal:getMutexBits()
  return self.iMutex
end

function AILuaFishConceal:canInterruptInteract()
  return false
end

function AILuaFishConceal:canInterruptedByInteract()
  return true
end

function AILuaFishConceal:getMotionType()
  return IDLE
end
