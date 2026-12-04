local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 152
local m_skillvals
local m_count = 0
local m_skillCd = 0

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  if m_skillvals == nil then
    m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
    m_skillCd = m_skillvals[0]
  end
  return true
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

function script.Event.OnTick(context)
  if m_count ~= 0 then
    local cdtime = m_horse:getSkillCD(0)
    if cdtime <= 0 then
      m_count = 0
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Fire151")
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Fire152")
    end
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnStartCharge(context)
  return true
end

function script.Event.OnEndCharge(context)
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
end

function script.Event.OnUseSkill(context)
  return true
end

function script.Event.OnAttackedFrom(context)
  local atkdata = context:GetParamData().atkdata
  local attacker = context:GetParamData().attacker
  if not m_horse then
    return -1
  end
  m_count = m_count + 1
  if 0 < m_skillCd then
    m_horse:setSkillCD(0, m_skillCd)
    m_horse:syncSkillCD2Client(0, m_skillCd)
  end
  local stopEfcName, playEftName
  if m_count == 1 then
    stopEfcName = "Fire153"
    playEftName = "Fire151"
  elseif m_count == 2 then
    stopEfcName = "Fire151"
    playEftName = "Fire152"
  elseif m_count == 3 then
    stopEfcName = "Fire152"
    playEftName = "Fire153"
  end
  if stopEfcName and playEftName then
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", stopEfcName)
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", playEftName)
  end
  if m_count == 3 then
    m_count = 0
    local deductHp = atkdata.atkpoints
    if atkdata.fromplayer then
      deductHp = deductHp + 1 * LuaConstants:get().kongshou_shanghai_beilv
    else
    end
    if attacker and deductHp and 0 < deductHp then
      ActorComponentCallModule(attacker, "AttackedComponent", "attackedFromType", ATTACK_ANTIINJURY, deductHp, m_horse)
    end
    return 1
  else
    return -1
  end
end

function script.Event.OnGetFallHurtRate(context)
  return -1
end
