local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 100
local m_skillvals
local GAME_TICK_TIME = 0.05
local m_ChargePeakTicks = 0

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
end

function script.Event.OnUseSkill(context)
  local skillCD = m_horse:getSkillCD(0)
  if skillCD <= 0 then
    local pWorld = m_horse:getWorld()
    if pWorld then
      local x, y, z = m_horse:getPosition(0, 0, 0)
      y = y + 20
      pWorld:getEffectMgr():playParticleEffectAsync("particles/horse_4556_3.ent", x, y, z, 100)
    end
    local monsterDef = m_horse:getDef()
    if monsterDef and monsterDef.AttackSound then
      ActorComponentCallModule(m_horse, "SoundComponent", "playSound", monsterDef.AttackSound, 1, 1)
    end
    m_horse:setSkillCD(0, m_skillvals[0])
    m_horse:syncSkillCD2Client(0, m_skillvals[0])
  end
  return true
end

function script.Event.OnHorseMounted(context)
  OnActorHorseMounted(true)
end

function script.Event.OnHorseDismounted(context)
  OnActorHorseMounted(false)
end
