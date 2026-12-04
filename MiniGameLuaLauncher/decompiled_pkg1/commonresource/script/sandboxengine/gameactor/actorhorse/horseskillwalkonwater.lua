local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 95
local m_skillvals
local m_fEnergy = 0
local GAME_TICK_TIME = 0.05
local m_ChargePeakTicks = 0
local m_bStopFlySound = false
local m_def
local m_needCharge = -1
local m_JumpHeight = 0

local function getSkillId(defId)
  if defId == 4591 or defId == 4592 then
    return 127
  elseif defId == 4611 or defId == 4612 then
    return 143
  elseif defId == 4650 then
    return 171
  end
  return 95
end

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  m_skillId = getSkillId(m_def.ID)
  local abilityDef = DefMgr:getHorseAbilityDef(m_skillId)
  if abilityDef then
    m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  end
end

function script.Event.OnPlayWalkOnLiquidEffect(context)
  print("kgq OnPlayWalkOnLiquidEffect")
  if not m_horse then
    return false
  end
  local pWorld = m_horse:getWorld()
  if not pWorld then
    return false
  end
  local isWater = context:GetParamData().iswater
  if not isWater then
    return false
  end
  if m_skillId == 95 then
    local x, y, z = m_horse:getPosition(0, 0, 0)
    y = y + 20
    pWorld:getEffectMgr():playParticleEffectAsync("particles/cloud94.ent", x, y, z, 20)
  elseif m_skillId == 143 then
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Cloud143")
  end
  return true
end

function script.Event.OnCanWalkOnLiquid(context)
  local isWater = context:GetParamData().iswater
  print("kgq OnCanWalkOnLiquid isWater", isWater)
  if isWater then
    return 1
  end
  return 0
end
