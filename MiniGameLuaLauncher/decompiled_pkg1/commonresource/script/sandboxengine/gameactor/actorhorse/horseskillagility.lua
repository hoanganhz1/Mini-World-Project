local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 131
local m_skillvals
local m_jumpState = 0
local m_JumpHeight = 0
local m_ChargePeakTicks = 0
local m_needCharge = 0.75

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  if m_def then
    local minJumpHeight = m_def.MinJumpHeight
    local maxJumpHeight = m_def.MaxJumpHeight
    math.randomseed(os.time())
    m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
  end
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
  local curCharge = m_horse:getCurCharge()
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
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_LocoMotion and m_LocoMotion:getOnGround() then
    m_jumpState = 0
    m_horse:stopAnim(SEQ_DJUMP)
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return true
end

local function HorseSkillDo2Jump(m_horse, m_LocoMotion, m_JumpHeight)
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion then
    local t = 1
    m_LocoMotion.m_Motion.y = m_JumpHeight
    local fdir = Yaw2FowardDir(m_LocoMotion.m_RotateYaw)
    local forwardspeed = 20
    m_LocoMotion.m_Motion.x = m_LocoMotion.m_Motion.x + fdir.x * forwardspeed * t
    m_LocoMotion.m_Motion.z = m_LocoMotion.m_Motion.z + fdir.z * forwardspeed * t
    m_horse:playAnim(SEQ_DJUMP)
  end
end

function script.Event.OnStartCharge(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_LocoMotion and m_LocoMotion:onGround() == false then
    if m_jumpState ~= 1 then
      m_jumpState = 1
      local height = m_skillvals[0] or 160
      HorseSkillDo2Jump(m_horse, m_LocoMotion, height)
    end
    return
  end
  m_horse:setCurCharge(0)
  m_ChargePeakTicks = 0
  return true
end

function script.Event.OnEndCharge(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion and m_LocoMotion:onGround() then
    local t = m_horse:getChargeProgress()
    if t < m_needCharge then
      HorseSkillDoJump(m_horse, m_JumpHeight)
      m_horse:setCurCharge(-1)
    end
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

function script.Event.OnCheckBindPlayer(context)
  return false
end

function script.Event.OnGetFallHurtRate(context)
  return 0
end
