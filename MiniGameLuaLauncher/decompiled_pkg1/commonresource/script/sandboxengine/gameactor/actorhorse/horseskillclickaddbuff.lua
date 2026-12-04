local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 195
local m_skillvals, m_def
local m_JumpHeight = 0
local m_LocoMotion
local m_isFloating = false
local m_jumpState = 0
local m_spaceTime = 0

local function getSkillId(defId)
  if defId == 4679 or defId == 4680 then
    return 195
  elseif defId == 4683 or defId == 4684 then
    return 199
  end
  return 120
end

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  m_skillId = getSkillId(m_def.ID)
  if m_skillvals == nil then
    m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  end
  m_LocoMotion = m_horse:getLocoMotion()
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
  local buffid = math.floor(m_skillvals[0] / 1000)
  if m_horse:getLivingAttrib():hasBuff(buffid) then
    return
  end
  local lvBuff = math.floor(m_skillvals[0] - buffid * 1000)
  m_horse:getLivingAttrib():addBuff(buffid, lvBuff)
end

function script.Event.OnStartCharge(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_LocoMotion then
    m_spaceTime = 0
    m_jumpState = m_jumpState + 1
    if m_jumpState == 2 and 0 >= m_horse:getSkillCD(0) then
      m_jumpState = 0
      if m_isFloating and not m_LocoMotion:onGround() then
        m_isFloating = false
      else
        m_isFloating = true
        AddBuffToHorse()
        m_horse:setSkillCD(0, m_skillvals[1])
        m_horse:syncSkillCD2Client(0, m_horse:getSkillCD(0))
        if m_skillId == 195 then
          ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "light195")
        elseif m_skillId == 199 then
          ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "fly199")
        end
      end
    end
  end
  return true
end

function script.Event.OnEndCharge(context)
  HorseSkillDoJump(m_horse, m_JumpHeight)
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
