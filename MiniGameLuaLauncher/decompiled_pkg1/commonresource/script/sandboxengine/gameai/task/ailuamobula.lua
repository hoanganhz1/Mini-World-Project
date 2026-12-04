AILuaMobula = {}
AILuaMobula.iMutex = 0
AILuaMobula.m_pMobActor = nil
AILuaMobula.m_TickNum = 1
AILuaMobula.m_TickCount = 0
AILuaMobula.m_bPriority = 0
AILuaMobula.m_isRunning = false
AILuaMobula.m_BlockId_L_1 = 632
AILuaMobula.m_BlockId_R_1 = 665
AILuaMobula.m_BlockId_L_2 = 862
AILuaMobula.m_BlockId_R_2 = 877
AILuaMobula.m_BlockId_L_3 = 1206
AILuaMobula.m_BlockId_R_3 = 1222
AILuaMobula.m_BlockId_L_4 = 1924
AILuaMobula.m_BlockId_R_4 = 1959
AILuaMobula.m_ValidPos = WCoord()
AILuaMobula.m_Attack = false
AILuaMobula.m_Rest = false
AILuaMobula.m_foundStone = false
AILuaMobula.m_Target = nil
AILuaMobula.m_Dist = 1600
AILuaMobula.m_AttackCD = 0
AILuaMobula.m_swimTick = 0
AILuaMobula.m_Resting = false
AILuaMobula.m_DelayTick = 0
AILuaMobula.m_way = 0
AILuaMobula.m_AttackRestCD = 0
AILuaMobula.livingLocomotion = nil
AILuaMobula.m_FishHp = 100
AILuaMobula.m_BlockIds = {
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
  17,
  18
}

function AILuaMobula:new(pActor, bPriority, tickNum, dist)
  local newclass = {}
  setmetatable(newclass, self)
  self.__index = self
  newclass.m_pMobActor = pActor
  newclass.m_bPriority = bPriority
  newclass.m_TickNum = tickNum
  newclass.m_Dist = dist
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
    17,
    18
  }
  newclass.livingLocomotion = tolua.cast(pActor:getLocoMotion(), "LivingLocoMotion")
  newclass.m_FishHp = pActor:getAttrib():getHP()
  newclass.m_DelayTick = 3
  return newclass
end

function AILuaMobula:willRun()
  return true
end

function AILuaMobula:randSwim()
  local time = AIFunctionMgr:GetTime()
  if 6 < time and time < 18 and self.m_Attack == false and self.m_Rest == false and self.m_swimTick == 0 or 0 < self.m_DelayTick and self.m_swimTick == 0 and self.m_Attack == false then
    local ret, x, y, z = self.livingLocomotion:findRandTargetBlock(0, 0, 0, 15, 5, nil)
    self.m_ValidPos:setElement(x, y, z)
    if self.m_pMobActor:getBody():getNowPlaySeqID() ~= 100100 then
      self.m_pMobActor:playAnimById(100100)
    end
    self.livingLocomotion.m_HasTarget = true
    self.m_Resting = false
    self.livingLocomotion.m_MoveTarget = self.m_ValidPos
    self.m_swimTick = 5
    self.livingLocomotion:setBehaviorOn(16)
  end
end

function AILuaMobula:checkBlock(blockid1)
  for k, v in ipairs(self.m_BlockIds) do
    if v == blockid1 then
      return true
    end
  end
  return false
end

function AILuaMobula:checkGlass(blockid1, blockid2, blockid3, blockid4)
  if blockid1 >= self.m_BlockId_L_1 and blockid1 <= self.m_BlockId_R_1 or blockid2 >= self.m_BlockId_L_1 and blockid2 <= self.m_BlockId_R_1 or blockid3 >= self.m_BlockId_L_1 and blockid3 <= self.m_BlockId_R_1 or blockid4 >= self.m_BlockId_L_1 and blockid4 <= self.m_BlockId_R_1 then
    return true
  end
  if blockid1 >= self.m_BlockId_L_2 and blockid1 <= self.m_BlockId_R_2 or blockid2 >= self.m_BlockId_L_2 and blockid2 <= self.m_BlockId_R_2 or blockid3 >= self.m_BlockId_L_2 and blockid3 <= self.m_BlockId_R_2 or blockid4 >= self.m_BlockId_L_2 and blockid4 <= self.m_BlockId_R_2 then
    return true
  end
  if blockid1 >= self.m_BlockId_L_3 and blockid1 <= self.m_BlockId_R_3 or blockid2 >= self.m_BlockId_L_3 and blockid2 <= self.m_BlockId_R_3 or blockid3 >= self.m_BlockId_L_3 and blockid3 <= self.m_BlockId_R_3 or blockid4 >= self.m_BlockId_L_3 and blockid4 <= self.m_BlockId_R_3 then
    return true
  end
  if blockid1 >= self.m_BlockId_L_4 and blockid1 <= self.m_BlockId_R_4 or blockid2 >= self.m_BlockId_L_4 and blockid2 <= self.m_BlockId_R_4 or blockid3 >= self.m_BlockId_L_4 and blockid3 <= self.m_BlockId_R_4 or blockid4 >= self.m_BlockId_L_4 and blockid4 <= self.m_BlockId_R_4 then
    return true
  end
  return false
end

function AILuaMobula:findBlock()
  local pos = self.livingLocomotion:getPosition()
  local tmpDist = 99999
  local tmpPos = WCoord()
  local isTheBlock = false
  local way = 0
  for i = 1, 8 do
    if 0 < pos.y / 100 - i then
      local blockid1 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100, pos.y / 100 - i, pos.z / 100)
      if blockid1 ~= 3 and blockid1 ~= 4 then
        local blockid2 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 + 1, pos.y / 100 - i, pos.z / 100)
        local blockid3 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100, pos.y / 100 - i, pos.z / 100 - 1)
        local blockid4 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 + 1, pos.y / 100 - i, pos.z / 100 - 1)
        if blockid2 ~= 3 and blockid3 ~= 3 and blockid4 ~= 3 then
          local pos_tmp = WCoord()
          pos_tmp:setElement(pos.x, pos.y - i * 100, pos.z)
          local dist = pos_tmp - self.livingLocomotion:getPosition()
          if tmpDist > dist:length() and isTheBlock == false then
            tmpPos:setElement(pos.x, pos.y - i * 100 - 50, pos.z)
            tmpDist = dist:length()
            way = 1
          end
          if self:checkGlass(blockid1, blockid2, blockid3, blockid4) then
            if isTheBlock == true then
              if tmpDist > dist:length() then
                tmpPos:setElement(pos.x, pos.y - i * 100 - 30, pos.z)
                tmpDist = dist:length()
                way = 1
              end
            elseif isTheBlock == false then
              tmpPos:setElement(pos.x, pos.y - i * 100 - 30, pos.z)
              tmpDist = dist:length()
              isTheBlock = true
              way = 1
            end
          end
        end
      end
    end
    if pos.x then
      local blockid1 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 + i, pos.y / 100, pos.z / 100)
      if blockid1 ~= 3 and blockid1 ~= 4 then
        local blockid2 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 + i, pos.y / 100, pos.z / 100 - 1)
        local blockid3 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 + i, pos.y / 100 - 1, pos.z / 100)
        local blockid4 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 + i, pos.y / 100 - 1, pos.z / 100 - 1)
        if blockid2 ~= 3 and blockid3 ~= 3 and blockid4 ~= 3 then
          local pos_tmp = WCoord()
          pos_tmp:setElement(pos.x + i * 100, pos.y, pos.z)
          local dist = pos_tmp - self.livingLocomotion:getPosition()
          if tmpDist > dist:length() and isTheBlock == false then
            tmpPos:setElement(pos.x + i * 100 + 20, pos.y, pos.z)
            tmpDist = dist:length()
            way = 2
          end
          if self:checkGlass(blockid1, blockid2, blockid3, blockid4) then
            if isTheBlock == true then
              if tmpDist >= dist:length() then
                tmpPos:setElement(pos.x + i * 100 + 20, pos.y, pos.z)
                tmpDist = dist:length()
                way = 2
              end
            elseif isTheBlock == false then
              tmpPos:setElement(pos.x + i * 100 + 20, pos.y, pos.z)
              tmpDist = dist:length()
              isTheBlock = true
              way = 2
            end
          end
        end
      end
    end
    if pos.x then
      local blockid1 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 - i, pos.y / 100, pos.z / 100)
      if blockid1 ~= 3 and blockid1 ~= 4 then
        local blockid2 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 - i, pos.y / 100, pos.z / 100 + 1)
        local blockid3 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 - i, pos.y / 100 - 1, pos.z / 100)
        local blockid4 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 - i, pos.y / 100 - 1, pos.z / 100 + 1)
        if blockid2 ~= 3 and blockid3 ~= 3 and blockid4 ~= 3 then
          local pos_tmp = WCoord()
          pos_tmp:setElement(pos.x - i * 100, pos.y, pos.z)
          local dist = pos_tmp - self.livingLocomotion:getPosition()
          if tmpDist > dist:length() and isTheBlock == false then
            tmpPos:setElement(pos.x - i * 100 + 50, pos.y, pos.z)
            tmpDist = dist:length()
            way = 3
          end
          if self:checkGlass(blockid1, blockid2, blockid3, blockid4) then
            if isTheBlock == true then
              if tmpDist >= dist:length() then
                tmpPos:setElement(pos.x - i * 100 + 50, pos.y, pos.z)
                tmpDist = dist:length()
                way = 3
              end
            elseif isTheBlock == false then
              tmpPos:setElement(pos.x - i * 100 + 50, pos.y, pos.z)
              tmpDist = dist:length()
              isTheBlock = true
              way = 3
            end
          end
        end
      end
    end
    if pos.z then
      local blockid1 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100, pos.y / 100, pos.z / 100 + i)
      if blockid1 ~= 3 and blockid1 ~= 4 then
        local blockid2 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 + 1, pos.y / 100, pos.z / 100 + i)
        local blockid3 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 + 1, pos.y / 100 - 1, pos.z / 100 + i)
        local blockid4 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100, pos.y / 100 - 1, pos.z / 100 + i)
        if blockid2 ~= 3 and blockid3 ~= 3 and blockid4 ~= 3 then
          local pos_tmp = WCoord()
          pos_tmp:setElement(pos.x, pos.y, pos.z + i * 100)
          local dist = pos_tmp - self.livingLocomotion:getPosition()
          if tmpDist > dist:length() and isTheBlock == false then
            tmpPos:setElement(pos.x, pos.y, pos.z + i * 100)
            tmpDist = dist:length()
            way = 4
          end
          if self:checkGlass(blockid1, blockid2, blockid3, blockid4) then
            if isTheBlock == true then
              if tmpDist >= dist:length() then
                tmpPos:setElement(pos.x, pos.y, pos.z + i * 100)
                tmpDist = dist:length()
                way = 4
              end
            elseif isTheBlock == false then
              tmpPos:setElement(pos.x, pos.y, pos.z + i * 100)
              tmpDist = dist:length()
              isTheBlock = true
              way = 4
            end
          end
        end
      end
    end
    if pos.z then
      local blockid1 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100, pos.y / 100, pos.z / 100 - i)
      if blockid1 ~= 3 and blockid1 ~= 4 then
        local blockid2 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 - 1, pos.y / 100, pos.z / 100 - i)
        local blockid3 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100 - 1, pos.y / 100 - 1, pos.z / 100 - i)
        local blockid4 = self.m_pMobActor:getWorld():getBlockID(pos.x / 100, pos.y / 100 - 1, pos.z / 100 - i)
        if blockid2 ~= 3 and blockid3 ~= 3 and blockid4 ~= 3 then
          local pos_tmp = WCoord()
          pos_tmp:setElement(pos.x, pos.y, pos.z - i * 100)
          local dist = self.livingLocomotion:getPosition() - pos_tmp
          if tmpDist > dist:length() and isTheBlock == false then
            tmpPos:setElement(pos.x, pos.y, pos.z - i * 100 + 50)
            tmpDist = dist:length()
            way = 5
          end
          if self:checkGlass(blockid1, blockid2, blockid3, blockid4) then
            if isTheBlock == true then
              if tmpDist >= dist:length() then
                tmpPos:setElement(pos.x, pos.y, pos.z - i * 100 + 50)
                tmpDist = dist:length()
                way = 5
              end
            elseif isTheBlock == false then
              tmpPos:setElement(pos.x, pos.y, pos.z - i * 100 + 50)
              tmpDist = dist:length()
              isTheBlock = true
              way = 5
            end
          end
        end
      end
    end
  end
  if tmpDist ~= 99999 then
    local blockid1 = self.m_pMobActor:getWorld():getBlockID(tmpPos.x / 100, tmpPos.y / 100, tmpPos.z / 100)
    if self:checkBlock(blockid1) then
      return false, way
    end
    self.m_ValidPos = tmpPos
    return true, way
  end
  return false, way
end

function AILuaMobula:checkTarget()
  local close_pTarget
  close_pTarget = self.m_pMobActor:getActorMgr():selectNearPlayerDefault(self.livingLocomotion:getPosition(), self.m_Dist)
  if close_pTarget ~= nil and self.m_Rest == false and not CurWorld:isGodMode() and self.m_Attack == false and self.m_Target == nil and close_pTarget:getLivingAttrib():hasBuff(999) == false then
    self.m_Target = close_pTarget
    self.m_Attack = true
  elseif close_pTarget ~= nil and self.m_Rest == true and not CurWorld:isGodMode() and self.m_Attack == false and self.m_Target == nil and close_pTarget:getLivingAttrib():hasBuff(999) == false then
    local dist = close_pTarget:getLocoMotion():getPosition() - self.livingLocomotion:getPosition()
    local pos_tmp = close_pTarget:getLocoMotion():getPosition()
    local blockid = self.m_pMobActor:getWorld():getBlockID(pos_tmp.x / 100, pos_tmp.y / 100, pos_tmp.z / 100)
    if dist:length() <= self.m_Dist and self.m_Resting == false and blockid ~= 0 then
      self.m_Target = close_pTarget
      self.m_Attack = true
      self.m_Rest = false
      self.m_Resting = false
      self.m_foundStone = false
      self.livingLocomotion.m_MoveTarget = self.m_Target:getLocoMotion():getPosition()
      self.livingLocomotion:setBehaviorOn(16)
      self.livingLocomotion.m_HasTarge = true
    elseif self.m_Resting == true and dist:length() <= 200 and blockid ~= 0 then
      self.m_Target = close_pTarget
      self.m_Attack = true
      self.m_Rest = false
      self.m_Resting = false
      self.m_foundStone = false
      self.livingLocomotion.m_MoveTarget = self.m_Target:getLocoMotion():getPosition()
      self.livingLocomotion.m_HasTarge = true
      self.livingLocomotion:setBehaviorOn(16)
    end
  end
end

function AILuaMobula:rest()
  local time = AIFunctionMgr:GetTime()
  if (time <= 6 or 18 <= time) and self.m_Attack == false and self.m_Rest == false and self.m_swimTick == 0 and self.m_DelayTick == 0 then
    self.m_Rest = true
  elseif 6 < time and time < 18 or (time <= 6 or 18 <= time) and self.m_Attack == true then
    self.m_Rest = false
    self.m_foundStone = false
    self.m_Resting = false
  end
  if self.m_Rest == true and self.m_foundStone == false then
    local ret, way = self:findBlock()
    if ret == true then
      self.livingLocomotion.m_MoveTarget = self.m_ValidPos
      self.m_way = way
      self.m_foundStone = true
      self.m_swimTick = 10
    else
      local pos = self.livingLocomotion:getPosition()
      local ret, x, y, z = self.livingLocomotion:findRandTargetBlock(0, 0, 0, 30, 5, nil)
      self.livingLocomotion.m_HasTarget = true
      if y > pos.y and 3000 < y then
        y = pos.y
      end
      self.m_ValidPos:setElement(x, y, z)
      if self.m_pMobActor:getBody():getNowPlaySeqID() ~= 100100 then
        self.m_pMobActor:playAnimById(100100)
      end
      self.livingLocomotion.m_MoveTarget = self.m_ValidPos
      self.m_swimTick = 10
    end
  end
  if self.m_Rest == true and self.m_foundStone == true and self.m_swimTick == 0 and self.m_Resting == false then
    self.m_foundStone = false
    self.m_DelayTick = 3
    self.m_Rest = false
  end
  local pos = self.livingLocomotion:getPosition()
  local dist_tmp = pos - self.m_ValidPos
  if self.m_Rest == true and dist_tmp:length() < 200 and self.m_Resting == false then
    if self.m_way == 1 then
      if self.m_pMobActor:getBody():getNowPlaySeqID() ~= 100890 then
        self.m_pMobActor:getBody():stopAllAnim()
        self.m_pMobActor:playAnim(SEQ_MOUBULA_REST_DOWN, false, 127, 0)
        self.livingLocomotion.m_HasTarget = false
        self.livingLocomotion:setBehaviorOff(16)
      end
    elseif self.m_pMobActor:getBody():getNowPlaySeqID() ~= 100891 then
      self.m_pMobActor:getBody():stopAllAnim()
      self.m_pMobActor:playAnim(SEQ_MOUBULA_REST_UP, false, 127, 0)
    end
    self.m_Resting = true
  end
  if self.m_Resting == true and self.m_foundStone == true then
    self.livingLocomotion.m_MoveTarget = self.m_ValidPos
    local blockid1 = self.m_pMobActor:getWorld():getBlockID(self.m_ValidPos.x / 100, self.m_ValidPos.y / 100, self.m_ValidPos.z / 100)
    if dist_tmp:length() >= 200 or self:checkBlock(blockid1) then
      self.livingLocomotion:setBehaviorOn(16)
      self.m_Resting = false
      self.m_foundStone = false
      self.m_Rest = false
      self.livingLocomotion.m_HasTarget = true
      local ret, x, y, z = self.livingLocomotion:findRandTargetBlock(0, 0, 0, 30, 5, nil)
      self.m_ValidPos:setElement(x, y, z)
      self.livingLocomotion.m_MoveTarget = self.m_ValidPos
      self.m_swimTick = 5
      if self.m_pMobActor:getBody():getNowPlaySeqID() ~= 100100 then
        self.m_pMobActor:playAnimById(100100)
      end
    end
  end
end

function AILuaMobula:BeenAtk()
  if self.m_pMobActor and self.m_Attack == false and self.m_pMobActor:getAttrib():getHP() ~= self.m_FishHp then
    self.m_Target = self.m_pMobActor:getBeHurtTarget()
    if self.m_pMobActor:getActorMgr():selectNearPlayerDefault(self.livingLocomotion:getPosition(), self.m_Dist) == self.m_Target and CurWorld:isGodMode() then
      self.m_Target = nil
    elseif self.m_Target ~= nil then
      self.m_FishHp = self.m_pMobActor:getAttrib():getHP()
      self.m_Attack = true
      self.m_Rest = false
      if self.m_pMobActor:getBody():getNowPlaySeqID() ~= 100104 then
        self.m_pMobActor:playAnimById(100104)
      end
      self.m_Resting = false
      self.m_foundStone = false
      self.m_Target = self.m_pMobActor:getBeHurtTarget()
      self.livingLocomotion.m_MoveTarget = self.m_Target:getLocoMotion():getPosition()
      self.livingLocomotion:setBehaviorOn(16)
      self.livingLocomotion.m_HasTarget = true
    end
  end
end

function AILuaMobula:tickManager()
  if self.m_AttackCD > 0 then
    self.m_AttackCD = self.m_AttackCD - 1
  end
  if 0 < self.m_AttackRestCD then
    self.m_AttackRestCD = self.m_AttackRestCD - 1
  end
  if 0 < self.m_swimTick then
    self.m_swimTick = self.m_swimTick - 1
  end
  if 0 < self.m_DelayTick then
    self.m_DelayTick = self.m_DelayTick - 1
  end
end

function AILuaMobula:attack()
  if nil == self.m_Target or self.m_Target:needClear() then
    self.m_Target = nil
    self.m_Attack = false
  end
  if self.m_Attack == true and self.m_pMobActor:getActorMgr():selectNearPlayerDefault(self.livingLocomotion:getPosition(), self.m_Dist) == self.m_Target and CurWorld:isGodMode() then
    self.m_Target = nil
    self.m_Attack = false
  end
  if self.m_Rest == false and self.m_Attack == true and self.m_Target then
    local target_pos = self.m_Target:getLocoMotion():getPosition()
    local blockid = self.m_pMobActor:getWorld():getBlockID(target_pos.x / 100, target_pos.y / 100, target_pos.z / 100)
    local dist = self.m_Target:getLocoMotion():getPosition() - self.livingLocomotion:getPosition()
    if blockid == 0 then
      self.m_Target = nil
      self.m_Attack = false
    elseif dist:length() > 300 then
      self.livingLocomotion.m_MoveTarget = self.m_Target:getLocoMotion():getPosition()
      if self.m_pMobActor:getBody():getNowPlaySeqID() ~= 100104 then
        self.m_pMobActor:playAnimById(100104)
      end
    elseif dist:length() <= 300 then
      local hp = self.m_pMobActor:getAttrib():getHP()
      local maxHp = self.m_pMobActor:getAttrib():getMaxHP()
      if hp <= maxHp / 2 and self.m_AttackCD == 0 and self.m_AttackRestCD == 0 then
        self.m_pMobActor:attackActor(self.m_Target, SEQ_MOUBULA_TAIL_ATTACK)
        self.m_AttackCD = 600
        self.m_Target:getLivingAttrib():addBuff(1017, 1)
        self.m_AttackRestCD = 5
      elseif self.m_AttackRestCD == 0 then
        self.m_AttackRestCD = 5
        self.m_pMobActor:attackActor(self.m_Target, 2)
      end
    end
  end
end

function AILuaMobula:continueRun()
  return true
end

function AILuaMobula:isInterruptible()
  return true
end

function AILuaMobula:exposed()
end

function AILuaMobula:start()
  if self.m_Resting == false then
    self.livingLocomotion.m_HasTarget = true
    self.livingLocomotion:setBehaviorOn(16)
  end
end

function AILuaMobula:reset()
end

function AILuaMobula:update()
  self:tickManager()
  self:randSwim()
  self:rest()
  self:checkTarget()
  self:BeenAtk()
  self:attack()
end

function AILuaMobula:setMutexBits(iMutex)
  self.iMutex = iMutex
end

function AILuaMobula:getMutexBits()
  return self.iMutex
end

function AILuaMobula:canInterruptInteract()
  return false
end

function AILuaMobula:canInterruptedByInteract()
  return true
end

function AILuaMobula:getMotionType()
  return IDLE
end
