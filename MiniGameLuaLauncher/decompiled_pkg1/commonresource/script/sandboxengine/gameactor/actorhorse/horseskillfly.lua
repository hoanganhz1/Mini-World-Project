local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 21
local m_skillvals
local m_fEnergy = 0
local GAME_TICK_TIME = 0.05
local m_ChargePeakTicks = 0
local m_bStopFlySound = false
local m_def
local m_needCharge = -1
local m_JumpHeight = 0
local m_skillJumpTbl = {
  [4550] = {
    skillId = 94,
    needCharge = 0.6666666666666666,
    fallHurtRate = 0.5
  },
  [4551] = {
    skillId = 94,
    needCharge = 0.6666666666666666,
    fallHurtRate = 0.5
  },
  [4553] = {
    skillId = 98,
    needCharge = 0.6666666666666666,
    fallHurtRate = 0.5
  },
  [4554] = {
    skillId = 98,
    needCharge = 0.6666666666666666,
    fallHurtRate = 0.5
  },
  [4573] = {
    skillId = 112,
    needCharge = 0.6666666666666666,
    fallHurtRate = 0.5
  },
  [4574] = {
    skillId = 112,
    needCharge = 0.6666666666666666,
    fallHurtRate = 0.5
  },
  [4587] = {
    skillId = 123,
    needCharge = 0.6666666666666666,
    fallHurtRate = 0.5
  },
  [4588] = {
    skillId = 123,
    needCharge = 0.6666666666666666,
    fallHurtRate = 0.5
  },
  [4615] = {
    skillId = 147,
    needCharge = 0.6666666666666666,
    fallHurtRate = 0.5
  },
  [4616] = {
    skillId = 147,
    needCharge = 0.6666666666666666,
    fallHurtRate = 0.5
  },
  [4632] = {
    skillId = 158,
    needCharge = 0.6666666666666666,
    fallHurtRate = 0.5
  },
  [4633] = {
    skillId = 158,
    needCharge = 0.6666666666666666,
    fallHurtRate = 0.5
  },
  [4634] = {
    skillId = 158,
    needCharge = 0.6666666666666666,
    fallHurtRate = 0.5
  }
}

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  if m_def then
    local minJumpHeight = m_def.MinJumpHeight
    local maxJumpHeight = m_def.MaxJumpHeight
    math.randomseed(os.time())
    m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
    local jumpData = m_skillJumpTbl[m_def.ID]
    if jumpData then
      if jumpData.skillId then
        m_skillId = jumpData.skillId
      end
      if jumpData.needCharge then
        m_needCharge = jumpData.needCharge
      end
    end
  end
  local abilityDef = DefMgr:getHorseAbilityDef(m_skillId)
  if abilityDef then
    m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  end
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  if m_horse:isFloatageing() then
    local m_Body = m_horse:getBody()
    local m_LocoMotion = m_horse:getLocoMotion()
    if m_Body and m_LocoMotion then
      local pos = m_LocoMotion:getFramePosition()
      m_Body:setPosition(pos)
      local t = m_LocoMotion.m_TickPosition.m_TickOffsetTime / GAME_TICK_TIME
      local yaw = m_LocoMotion.m_PrevRotateYaw + (m_LocoMotion.m_RotateYaw - m_LocoMotion.m_PrevRotateYaw) * t
      local pitch = m_LocoMotion.m_PrevRotatePitch + (m_LocoMotion.m_RotationPitch - m_LocoMotion.m_PrevRotatePitch) * t
      m_horse:setBodyRotation(yaw, -pitch, 0)
    end
  end
  return true
end

local function doFloatage()
  if m_horse == nil then
    return false
  end
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_LocoMotion and m_LocoMotion:getOnGround() and m_fEnergy <= 0 then
    m_horse:setFloatingStatus(false)
    m_horse:setFlagBit(ACTORFLAG_FLOATAGE, false)
    if m_horse.setHorseFlagBit then
      m_horse:setHorseFlagBit(FLYING, false)
    end
  end
  local riddenby = m_horse:getRiddenByActor()
  if riddenby then
    local locomove = riddenby:getLocoMotion()
    local locomove = tolua.cast(locomove, "LivingLocoMotion")
    if locomove then
      if 0 < m_fEnergy then
        m_LocoMotion.m_Motion.y = m_skillvals[0]
      else
        m_LocoMotion.m_Motion.y = m_skillvals[1]
      end
      local turnSpeed = m_skillvals[5] * m_skillvals[6]
      local forwardSpeed = m_skillvals[5] - turnSpeed
      if forwardSpeed <= 0 then
        forwardSpeed = m_skillvals[5]
      end
      if 0 < locomove.m_MoveForward then
        forwardSpeed = forwardSpeed + m_skillvals[3]
      elseif 0 > locomove.m_MoveForward then
        forwardSpeed = forwardSpeed - m_skillvals[4]
      end
      local fdir = Yaw2FowardDir(m_LocoMotion.m_RotateYaw)
      m_LocoMotion.m_Motion.x = fdir.x * forwardSpeed
      m_LocoMotion.m_Motion.z = fdir.z * forwardSpeed
      local fdir1 = Yaw2FowardDir(locomove.m_RotateYaw)
      m_LocoMotion.m_Motion.x = m_LocoMotion.m_Motion.x + fdir1.x * turnSpeed
      m_LocoMotion.m_Motion.z = m_LocoMotion.m_Motion.z + fdir1.z * turnSpeed
    end
  end
  m_horse:toDoMoveStep()
  m_LocoMotion:setRotatePitch(0)
  local dpos = Rainbow.Vector3f()
  dpos.x = m_LocoMotion.m_Motion.x
  dpos.y = 0
  dpos.z = m_LocoMotion.m_Motion.z
  local m_PreRotateYaw = m_LocoMotion.m_RotateYaw
  m_LocoMotion:setMoveDir(dpos)
  local YawMod = math.fmod(m_LocoMotion.m_RotateYaw - m_PreRotateYaw, 360)
  if 180 <= YawMod then
    YawMod = YawMod - 360
  elseif YawMod < -180 then
    YawMod = YawMod + 360
  end
  if 20 < YawMod then
    m_LocoMotion.m_RotateYaw = m_PreRotateYaw + 20
  elseif YawMod < -20 then
    m_LocoMotion.m_RotateYaw = m_PreRotateYaw - 20
  end
  m_fEnergy = m_fEnergy - 1
end

local function playFlyEffect()
  print("kgq playFlyEffect")
  if m_def then
    if m_skillId == 94 then
      ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "cloud94")
    elseif m_skillId == 123 then
      ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Light123")
    elseif m_skillId == 147 then
      ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Cloud147")
    end
  end
end

local function stopFlyEffect()
  print("kgq stopFlyEffect")
  if m_def then
    if m_skillId == 94 then
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "cloud94")
    elseif m_skillId == 123 then
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Light123")
    elseif m_skillId == 147 then
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Cloud147")
    end
  end
end

function script.Event.OnTick()
  local curCharge = m_horse:getCurCharge()
  local m_LocoMotion = m_horse:getLocoMotion()
  if 0 <= curCharge then
    if 10 <= m_ChargePeakTicks then
      curCharge = curCharge - MAX_HORSE_CHARGE / 40
      if curCharge < 0 then
        curCharge = 0
      end
    else
      curCharge = curCharge + MAX_HORSE_CHARGE / 20
      if curCharge >= MAX_HORSE_CHARGE then
        curCharge = MAX_HORSE_CHARGE
        m_ChargePeakTicks = m_ChargePeakTicks + 1
      end
    end
    m_horse:setCurCharge(curCharge)
  end
  if m_horse:getFlying() and m_LocoMotion:onGround() then
    m_horse:setFlying(false)
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", 18)
  end
  if m_horse:isFloatageing() then
    if m_LocoMotion and m_LocoMotion:onGround() and m_fEnergy <= 0 then
      m_horse:setFloatingStatus(false)
      m_horse:setFlagBit(ACTORFLAG_FLOATAGE, false)
      if m_horse.setHorseFlagBit then
        m_horse:setHorseFlagBit(FLYING, false)
      end
      if m_horse:getWorld():isRemoteMode() == false then
        stopFlyEffect()
        m_bStopFlySound = true
      end
    end
    doFloatage()
  elseif m_LocoMotion and m_LocoMotion:onGround() and m_horse:getFlagBit(ACTORFLAG_FLOATAGE) then
    m_horse:setFlagBit(ACTORFLAG_FLOATAGE, false)
    if m_horse.setHorseFlagBit then
      m_horse:setHorseFlagBit(FLYING, false)
    end
  end
  if m_bStopFlySound and m_horse:checkDecayLoopSound() then
    m_bStopFlySound = false
    ActorComponentCallModule(m_horse, "SoundComponent", "playLoopSound", -1, "")
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnStartCharge(context)
  if m_horse:getLocoMotion():onGround() == false then
    return
  end
  m_horse:setCurCharge(0)
  m_ChargePeakTicks = 0
  return true
end

function script.Event.OnEndCharge(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion and m_LocoMotion:onGround() then
    local t = m_horse:getChargeProgress()
    if t > m_needCharge then
      m_fEnergy = 20 * m_skillvals[2] * t
      m_horse:setFloatingStatus(true)
      m_horse:setFlagBit(ACTORFLAG_FLOATAGE, true)
      if m_horse.setHorseFlagBit then
        m_horse:setHorseFlagBit(FLYING, true)
      end
      playFlyEffect()
      local monsterDef = m_horse:getDef()
      if monsterDef and monsterDef.AttackSound then
        ActorComponentCallModule(m_horse, "SoundComponent", "playLoopSound", 0, monsterDef.AttackSound)
      end
      if m_skillId == 147 then
        ActorComponentCallModule(m_horse, "SoundComponent", "playLoopSound", 0, "ent.4614.attack1")
      end
    else
      HorseSkillDoJump(m_horse, m_JumpHeight)
    end
  end
  m_horse:setCurCharge(-1)
  return true
end

function script.Event.OnSetRiddenByActor(context)
  local acotr = context:GetParamData().actor
  local idx = context:GetParamData().idx
  return true
end

function script.Event.OnUpdateHorseBodyAnim(context)
  return -1
end

function script.Event.OnUpdateRiddenBodyAnim(context)
  if m_def and m_def.ID == 4587 or m_def.ID == 4588 then
    return SEQ_STAND
  end
  return -1
end

function script.Event.OnGetRiddenBindPos(context)
  local actor = context:GetParamData().actor
  return {
    x = 0,
    y = 0,
    z = 0
  }
end

function script.Event.OnHorseMounted(context)
end

function script.Event.OnHorseDismounted(context)
end

function script.Event.OnUseSkill(context)
  return true
end

function script.Event.OnGetFallHurtRate(context)
  if m_def then
    local jumpData = m_skillJumpTbl[m_def.ID]
    if jumpData and jumpData.fallHurtRate then
      return jumpData.fallHurtRate
    end
  end
  return -1
end
