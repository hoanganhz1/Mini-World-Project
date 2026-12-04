local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 104
local m_skillvals, m_def
local m_JumpHeight = 0
local m_bFloatageing = false
local m_iPreJumpSkill = -1
local m_LocoMotion
local m_fEnergy = 0
local m_stayTime = 300
local m_fSkillCD = 0
local ACTORFLAG_FLOATAGE = 28

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  m_def = m_horse:getHorseDef()
  local minJumpHeight = m_def.MinJumpHeight
  local maxJumpHeight = m_def.MaxJumpHeight
  math.randomseed(os.time())
  m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
  m_LocoMotion = m_horse:getLocoMotion()
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

local function doFloatage()
  if m_horse == nil then
    return false
  end
  if m_LocoMotion and m_LocoMotion:getOnGround() and m_fEnergy <= 0 then
    m_horse:setFloatingStatus(false)
    m_horse:setFlagBit(28, false)
  end
  local riddenby = m_horse:getRiddenByActor()
  if riddenby then
    local locomove = riddenby:getLocoMotion()
    local locomove = tolua.cast(locomove, "LivingLocoMotion")
    if locomove then
      m_LocoMotion.m_Motion.y = m_skillvals[1]
      if 0 < m_fEnergy then
        m_LocoMotion.m_Motion.x = 0
        m_LocoMotion.m_Motion.z = 0
      elseif m_fEnergy < 0 and m_fEnergy > -m_stayTime then
        m_LocoMotion.m_Motion.y = 0
      else
        m_LocoMotion.m_Motion.y = m_skillvals[2]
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
    end
  end
  m_LocoMotion:doMoveStep(m_LocoMotion.m_Motion)
  if m_fEnergy <= 0 then
    ActorComponentCallModule(m_horse, "SoundComponent", "playLoopSound", -1, "")
    m_horse:setFlagBit(ACTORFLAG_FLOATAGE, false)
  end
  m_fEnergy = m_fEnergy - 1
end

function script.Event.OnTick(context)
  if 0 < m_iPreJumpSkill then
    m_iPreJumpSkill = m_iPreJumpSkill - 1
    if m_iPreJumpSkill == 0 and m_LocoMotion and not m_LocoMotion:onGround() then
      m_iPreJumpSkill = -1
    end
  end
  if m_bFloatageing then
    if m_LocoMotion and m_LocoMotion:onGround() and m_fEnergy <= 0 then
      m_bFloatageing = false
    end
    doFloatage()
  end
  if 0 < m_fSkillCD then
    m_fSkillCD = m_fSkillCD - 0.05
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnStartCharge(context)
  if 0 <= m_iPreJumpSkill and not m_bFloatageing and m_fSkillCD <= 0 then
    if m_LocoMotion and not m_LocoMotion:onGround() then
      m_fEnergy = 40
      m_fSkillCD = m_skillvals[0]
      m_bFloatageing = true
      if not m_horse:getWorld():isRemoteMode() then
        ActorComponentCallModule(m_horse, "SoundComponent", "playLoopSound", 0, "ent.4559.attack2")
        m_horse:setFlagBit(ACTORFLAG_FLOATAGE, true)
      end
    end
    m_iPreJumpSkill = -1
  end
  return true
end

function script.Event.OnEndCharge(context)
  local t = m_horse:getChargeProgress()
  if m_iPreJumpSkill < 0 then
    m_iPreJumpSkill = 20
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
  return false
end

function script.Event.OnGetFallHurtRate(context)
  return 0.2
end

function script.Event.OnPlayWalkOnLiquidEffect(context)
  local isWater = context:GetParamData().iswater
  return true
end

function script.Event.OnCanWalkOnLiquid(context)
  local isWater = context:GetParamData().iswater
  return 0
end
