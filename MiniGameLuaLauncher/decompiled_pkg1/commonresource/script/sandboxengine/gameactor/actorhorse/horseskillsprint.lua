local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 150
local m_skillvals
local m_fEnergy = 0
local GAME_TICK_TIME = 0.05
local m_ChargePeakTicks = 0
local m_bStopFlySound = false
local m_def
local m_needCharge = -1
local m_JumpHeight = 0
local m_playEffect = false
local m_playEffect2 = false

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  if m_def then
    local minJumpHeight = m_def.MinJumpHeight
    local maxJumpHeight = m_def.MaxJumpHeight
    math.randomseed(os.time())
    m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
  end
  local abilityDef = DefMgr:getHorseAbilityDef(m_skillId)
  if abilityDef then
    m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  end
  m_cdMaxIsShow = false
  m_bUseSkill = false
  m_nUseSkillTick = 0
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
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
  local t = m_horse:getChargeProgress()
  local value = math.floor(t * 6)
  if m_playEffect and 1 <= value and 0 >= m_horse:getSkillCD(0) then
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "fire150")
    m_playEffect = false
  end
  if 0 >= m_horse:getSkillCD(0) and not m_playEffect2 then
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "start150")
    m_playEffect2 = true
  elseif 0 < m_horse:getSkillCD(0) and m_playEffect2 then
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "start150")
    m_playEffect2 = false
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnStartCharge(context)
  if m_horse:getLocoMotion():onGround() == false then
    return
  end
  m_playEffect = true
  m_horse:setCurCharge(0)
  m_ChargePeakTicks = 0
  return true
end

function script.Event.OnEndCharge(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion and m_LocoMotion:onGround() then
    local t = m_horse:getChargeProgress()
    local a = m_horse:getCurCharge()
    local value = math.floor(t * 6)
    if 0 < value and 0 >= m_horse:getSkillCD(0) then
      m_horse:setSkillCD(0, m_skillvals[1])
      m_horse:syncSkillCD2Client(0, m_horse:getSkillCD(0))
      HorseSkillDoRush(m_horse, value * m_skillvals[0] * BLOCK_SIZE)
      ActorComponentCallModule(m_horse, "SoundComponent", "playLoopSound", 0, "ent.4618.attack1")
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "fire150")
    else
      HorseSkillDoJump(m_horse, m_JumpHeight)
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "fire150")
    end
  end
  m_playEffect = false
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
  return SEQ_STAND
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
  if m_horse and m_horse:getSkillCD(0) <= 0 then
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "start150")
  end
end

function script.Event.OnHorseDismounted(context)
end

function script.Event.OnUseSkill(context)
  return true
end

function script.Event.OnGetFallHurtRate(context)
  return -1
end
