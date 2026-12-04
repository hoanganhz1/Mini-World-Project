local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 135
local m_skillvals
local m_ChargePeakTicks = 0
local m_def
local m_cdMaxIsShow = false
local m_JumpHeight = 0

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  m_cdMaxIsShow = false
  local minJumpHeight = m_def.MinJumpHeight
  local maxJumpHeight = m_def.MaxJumpHeight
  math.randomseed(os.time())
  m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

function script.Event.OnTick()
  local buffid = 280
  local curCharge = m_horse:getCurCharge()
  m_LocoMotion = m_horse:getLocoMotion()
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
  local m_Body = m_horse:getBody()
  if m_horse:getWorld() and m_Body then
    if m_horse:getLivingAttrib():hasBuff(buffid) and not m_cdMaxIsShow then
      m_cdMaxIsShow = true
      ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Circle137")
    end
    if not m_horse:getLivingAttrib():hasBuff(buffid) and m_cdMaxIsShow then
      m_cdMaxIsShow = false
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Circle137")
    end
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnAttackedFrom(context)
  local atkdata = context:GetParamData().atkdata
  local attacker = context:GetParamData().attacker
  return -1
end

function script.Event.OnStartCharge(context)
  m_horse:setCurCharge(0)
  m_ChargePeakTicks = 0
  return true
end

function script.Event.OnEndCharge(context)
  if m_horse:getWorld() and not m_horse:getWorld():isRemoteMode() then
    HorseSkillDoJump(m_horse, m_JumpHeight)
  end
  m_horse:setCurCharge(-1)
  return true
end
