local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 183
local m_skillvals, m_def
local m_JumpHeight = 0
local m_LocoMotion
local m_isFloating = false
local m_jumpState = 0
local m_spaceTime = 0

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  if m_skillvals == nil then
    m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  end
  m_LocoMotion = m_horse:getLocoMotion()
  m_def = m_horse:getHorseDef()
  if m_def then
    local minJumpHeight = m_def.MinJumpHeight
    local maxJumpHeight = m_def.MaxJumpHeight
    math.randomseed(os.time())
    m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
  end
  return true
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

function script.Event.OnTick(context)
  m_spaceTime = m_spaceTime + 1
  if 10 < m_spaceTime then
    m_jumpState = 0
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return true
end

local function AddBuffToHorse()
  local buffid1 = math.floor(m_skillvals[0] / 1000)
  local buffid2 = math.floor(m_skillvals[1] / 1000)
  if m_horse:getLivingAttrib():hasBuff(buffid1) and m_horse:getLivingAttrib():hasBuff(buffid2) then
    return
  end
  local lvBuff1 = math.floor(m_skillvals[0] - buffid1 * 1000)
  local lvBuff2 = math.floor(m_skillvals[1] - buffid2 * 1000)
  m_horse:getLivingAttrib():addBuff(buffid1, lvBuff1)
  m_horse:getLivingAttrib():addBuff(buffid2, lvBuff2)
end

function script.Event.OnStartCharge(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_LocoMotion then
    m_spaceTime = 0
    m_jumpState = m_jumpState + 1
    if m_jumpState == 2 then
      m_jumpState = 0
      if m_isFloating and not m_LocoMotion:onGround() then
        m_isFloating = false
      else
        m_isFloating = true
        ActorComponentCallModule(m_horse, "SoundComponent", "playSound", "ent.4663.attack1", 1, 1, 1)
        AddBuffToHorse()
      end
    end
  end
  return true
end

function script.Event.OnEndCharge(context)
  local t = m_horse:getChargeProgress()
  if not m_isFloating then
    HorseSkillDoJump(m_horse, m_JumpHeight)
  end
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
  return SEQ_SITDOWN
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
  m_isFloating = false
end

function script.Event.OnUseSkill(context)
  return true
end

function script.Event.OnAttackedFrom(context)
  local atkdata = context:GetParamData().atkdata
  local attacker = context:GetParamData().attacker
  return -1
end

function script.Event.OnGetFallHurtRate(context)
  return 0
end
