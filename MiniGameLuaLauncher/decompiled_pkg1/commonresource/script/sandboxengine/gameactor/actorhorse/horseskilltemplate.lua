local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 0
local m_skillvals

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  if m_skillvals == nil then
    m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  end
  return true
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

function script.Event.OnTick(context)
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
  return -1
end

function script.Event.OnCheckBindPlayer(context)
  return true
end

function script.Event.OnMoveLocoMotionEntityWithHeading(context)
  local strafing = context.GetParamData().strafing
  local forward = context.GetParamData().forward
  return true
end

function script.Event.OnGetFallHurtRate(context)
  return -1
end

function script.Event.OnPlayWalkOnLiquidEffect(context)
  local isWater = context:GetParamData().iswater
  return true
end

function script.Event.OnCanWalkOnLiquid(context)
  local isWater = context:GetParamData().iswater
  return 0
end
