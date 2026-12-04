local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 169
local m_skillvals, m_def
local m_JumpHeight = 0
local m_LocoMotion
local m_isFloating = false
local m_jumpState = 0
local m_spaceTime = 0
local m_curFlyHeight = 0
local UPDIST = 25
local m_maxFlyHeight = 0
local MAX_UPDIST = 0
local MAXIN_WATERTIME = 40
local m_inWaterTime = MAXIN_WATERTIME
local ACTORFLAG_FLOATAGE = 28
local m_isPlayWarning = false

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  if m_skillvals == nil then
    m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
    if m_skillvals[0] then
      MAX_UPDIST = m_skillvals[0] * BLOCK_SIZE / 2
      m_curFlyHeight = m_skillvals[0] + 1
    else
      MAX_UPDIST = 250
      m_curFlyHeight = 6
    end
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

local function stopEffect()
  if not m_isFloating then
    return
  end
  m_isFloating = false
  m_jumpState = 0
  if m_horse then
    ActorComponentCallModule(m_horse, "SoundComponent", "playLoopSound", -1, "")
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Cloud168")
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffectByName", "Danger151")
    m_isPlayWarning = false
  end
end

local function doFloatage()
  if m_horse == nil then
    return false
  end
  local riddenby = m_horse:getRiddenByActor()
  if riddenby and CurWorld then
    local cx, cy, cz = CoordDivBlock(m_LocoMotion.m_Position.x, m_LocoMotion.m_Position.y, m_LocoMotion.m_Position.z)
    local groundBlockY = 0
    local isWaterOrLava = false
    for i = cy, 0, -1 do
      local id = CurWorld:getBlockID(cx, i, cz)
      if id == BLOCK_STILL_WATER or id == BLOCK_FLOW_WATER or id == BLOCK_STILL_LAVA or id == BLOCK_FLOW_LAVA then
        isWaterOrLava = true
        break
      elseif id ~= BLOCK_AIR then
        groundBlockY = i
        isWaterOrLava = false
        break
      end
    end
    if m_LocoMotion then
      local distY = cy - groundBlockY - m_curFlyHeight
      if distY < 0 then
        m_LocoMotion.m_Motion.y = UPDIST
      elseif 0 < distY then
        m_LocoMotion.m_Motion.y = -UPDIST
      else
        m_LocoMotion.m_Motion.y = 0
      end
      if isWaterOrLava then
        m_LocoMotion.m_Motion.y = 0
      end
      m_LocoMotion:doMoveStep(m_LocoMotion.m_Motion)
    end
    if isWaterOrLava then
      if not m_isPlayWarning then
        ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffectByName", "Danger151")
        m_isPlayWarning = true
      end
      m_inWaterTime = m_inWaterTime - 1
      if m_inWaterTime <= 0 then
        stopEffect()
      end
    else
      if m_isPlayWarning then
        ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffectByName", "Danger151")
      end
      m_inWaterTime = MAXIN_WATERTIME
      m_isPlayWarning = false
    end
  else
    stopEffect()
  end
end

function script.Event.OnTick(context)
  if m_isFloating then
    if m_maxFlyHeight > BLOCK_SIZE then
      m_maxFlyHeight = m_maxFlyHeight - UPDIST
      m_LocoMotion.m_Motion.y = UPDIST
      m_LocoMotion:doMoveStep(m_LocoMotion.m_Motion)
    else
      doFloatage()
    end
  end
  m_spaceTime = m_spaceTime + 1
  if 10 < m_spaceTime then
    m_jumpState = 0
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnStartCharge(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_LocoMotion then
    m_spaceTime = 0
    m_jumpState = m_jumpState + 1
    if m_jumpState == 2 then
      m_jumpState = 0
      if m_isFloating and not m_LocoMotion:onGround() then
        stopEffect()
      else
        m_maxFlyHeight = MAX_UPDIST
        m_isFloating = true
        m_inWaterTime = MAXIN_WATERTIME
        ActorComponentCallModule(m_horse, "SoundComponent", "playLoopSound", 0, "ent.4624.attack1")
        ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Cloud168")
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
  stopEffect()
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
