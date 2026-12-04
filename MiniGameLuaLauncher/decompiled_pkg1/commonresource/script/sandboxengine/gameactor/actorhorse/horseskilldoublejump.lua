local MAX_HORSE_CHARGE = 80
local m_horse, m_def
local m_jumpState = 0
local m_needCharge = 0.1
local m_maxUpSpeed = 220
local m_maxForwordSpeed = 160
local m_gravityDownRate = 0.7
local m_gravityUpRate = 1
local m_prePos
local m_moveTick = 0

local function PlayEffect(m_horse)
  local pWorld = m_horse:getWorld()
  if pWorld then
    local x, y, z = m_horse:getPosition(0, 0, 0)
    pWorld:getEffectMgr():playParticleEffectAsync("particles/xukongbowen.ent", x, y, z, 40)
  end
end

local function GetEnergyCostByRide(m_horse)
  return 1
end

local function GetEnergyCostByJump(m_horse)
  local t = m_horse:getChargeProgress()
  local energy = 7 * t + 3
  return energy
end

local function CostEnergy(m_horse, costType)
  local cost = 0
  if costType == 1 then
    cost = GetEnergyCostByRide(m_horse)
  elseif costType == 2 then
    cost = GetEnergyCostByJump(m_horse)
  end
  local curEnergy = ActorComponentCallModule(m_horse, "VacantComponent", "getCurVacantEnergy") or 0
  ActorComponentCallModule(m_horse, "VacantComponent", "setCurVacantEnergy", curEnergy - cost)
end

local function HorseSkillJump(m_horse, maxForwordSpeed, maxUpSpeed)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion and m_LocoMotion:getOnGround() then
    local t = m_horse:getChargeProgress()
    m_LocoMotion.m_Motion.y = (maxUpSpeed - 40) * t + 40
    local fdir = Yaw2FowardDir(m_LocoMotion.m_RotateYaw)
    m_LocoMotion.m_Motion.x = m_LocoMotion.m_Motion.x + fdir.x * maxForwordSpeed * t
    m_LocoMotion.m_Motion.z = m_LocoMotion.m_Motion.z + fdir.z * maxForwordSpeed * t
    if maxUpSpeed <= m_LocoMotion.m_Motion.y then
      m_LocoMotion.m_Motion.y = maxUpSpeed
    end
    if maxForwordSpeed <= m_LocoMotion.m_Motion.x then
      m_LocoMotion.m_Motion.x = maxForwordSpeed
    end
    if maxForwordSpeed <= m_LocoMotion.m_Motion.z then
      m_LocoMotion.m_Motion.z = maxForwordSpeed
    end
    m_horse:playAnim(SEQ_JUMP)
    PlayEffect(m_horse)
    CostEnergy(m_horse, 2)
  end
end

local function HorseSkillDoubleJump(m_horse, maxForwordSpeed, maxUpSpeed)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion then
    local t = m_horse:getChargeProgress()
    m_LocoMotion.m_Motion.y = m_LocoMotion.m_Motion.y + maxUpSpeed * t
    local fdir = Yaw2FowardDir(m_LocoMotion.m_RotateYaw)
    m_LocoMotion.m_Motion.x = m_LocoMotion.m_Motion.x + fdir.x * maxForwordSpeed * t
    m_LocoMotion.m_Motion.z = m_LocoMotion.m_Motion.z + fdir.z * maxForwordSpeed * t
    if maxUpSpeed <= m_LocoMotion.m_Motion.y then
      m_LocoMotion.m_Motion.y = maxUpSpeed
    end
    if maxForwordSpeed <= m_LocoMotion.m_Motion.x then
      m_LocoMotion.m_Motion.x = maxForwordSpeed
    end
    if maxForwordSpeed <= m_LocoMotion.m_Motion.z then
      m_LocoMotion.m_Motion.z = maxForwordSpeed
    end
    m_horse:playAnim(SEQ_DJUMP)
    PlayEffect(m_horse)
    CostEnergy(m_horse, 2)
  end
end

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  local luaConstants = LuaConstants:get()
  if luaConstants then
    m_maxUpSpeed = luaConstants.voidWildElk_maxUpSpeed or 220
    m_maxForwordSpeed = luaConstants.voidWildElk_maxForwordSpeed or 160
    m_gravityDownRate = luaConstants.voidWildElk_gravityDownRate or 0.7
    m_gravityUpRate = luaConstants.voidWildElk_gravityUpRate or 0.7
  end
  local m_LocoMotion = m_horse:getLocoMotion()
  m_LocoMotion = tolua.cast(m_LocoMotion, "HorseLocomotion")
  if m_LocoMotion and m_LocoMotion.setSpecialGravity then
    m_LocoMotion:setSpecialGravity(m_gravityUpRate, m_gravityDownRate)
  end
  return true
end

function script.Event.OnUpdate(context)
  return true
end

function script.Event.OnTick(context)
  if m_horse:getWorld():isRemoteMode() == false then
    m_prePos, m_moveTick = moveCostVacantEnergyTick(m_horse, m_prePos, m_moveTick)
  end
  local curCharge = m_horse:getCurCharge()
  if 0 <= curCharge then
    curCharge = curCharge + MAX_HORSE_CHARGE / 40
    if curCharge >= MAX_HORSE_CHARGE then
      curCharge = MAX_HORSE_CHARGE
    end
    m_horse:setCurCharge(curCharge)
  end
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_LocoMotion and m_LocoMotion:getOnGround() then
    m_jumpState = 0
    m_horse:stopAnim(SEQ_JUMP)
    m_horse:stopAnim(SEQ_DJUMP)
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnStartCharge(context)
  if m_jumpState ~= 1 then
    m_horse:setCurCharge(0)
  end
  return true
end

function script.Event.OnEndCharge(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion then
    local t = m_horse:getChargeProgress()
    if t >= m_needCharge then
      if m_LocoMotion:onGround() then
        HorseSkillJump(m_horse, m_maxForwordSpeed, m_maxUpSpeed)
      elseif m_jumpState ~= 1 then
        m_jumpState = 1
        HorseSkillDoubleJump(m_horse, m_maxForwordSpeed, m_maxUpSpeed)
      end
    end
  end
  m_horse:setCurCharge(-1)
  return true
end

function script.Event.OnSetRiddenByActor(context)
  local acotr = context:GetParamData().actor
  local idx = context:GetParamData().idx
  return true
end

function script.Event.OnHorseMounted(context)
end

function script.Event.OnHorseDismounted(context)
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

function script.Event.OnCheckBindPlayer(context)
  return false
end

function script.Event.OnGetFallHurtRate(context)
  return 0
end

function script.Event.OnDestroy(context)
  return true
end
