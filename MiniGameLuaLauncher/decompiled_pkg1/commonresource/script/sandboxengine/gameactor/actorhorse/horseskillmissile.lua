local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 16
local m_skillvals
local GAME_TICK_TIME = 0.05
local m_ChargePeakTicks = 0
local m_fAttackTime = 0
local m_fRoomTime = 0

function script.Event.OnInit(context)
  m_horse = tolua.cast(context:GetParamData().horse, "ActorShapeShiftHorse")
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  local m_Body = m_horse:getBody()
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_Body and m_LocoMotion then
    local pos = m_LocoMotion:getFramePosition()
    m_Body:setPosition(pos)
    local t = m_LocoMotion.m_TickPosition.m_TickOffsetTime / GAME_TICK_TIME
    local yaw = m_LocoMotion.m_PrevRotateYaw + (m_LocoMotion.m_RotateYaw - m_LocoMotion.m_PrevRotateYaw) * t
    local pitch = m_LocoMotion.m_PrevRotatePitch + (m_LocoMotion.m_RotationPitch - m_LocoMotion.m_PrevRotatePitch) * t
    m_horse:setBodyRotation(yaw, -pitch, 0)
  end
  if 0 < m_fRoomTime then
    m_fRoomTime = m_fRoomTime - dtime
    if m_fRoomTime <= 0 then
      m_fRoomTime = 0
      local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
      if player == nil then
        return
      end
      local playerControl = tolua.cast(player, "PlayerControl")
      if playerControl then
        playerControl:getCamera():disableZoom()
      end
    end
  end
  return true
end

local function MissileAttack()
  local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
  local m_LocoMotion = m_horse:getLocoMotion()
  
  local function func()
    local projectile = ProjectileFactory:throwItemByActor(m_horse:getWorld(), m_horse, m_skillvals[1], m_skillvals[2], false, false)
    if projectile then
      projectile:setShootingActor(player)
      local project = tolua.cast(projectile:getLocoMotion(), "ProjectileLocoMotion")
      local motion = project.m_Motion
      local scale = 1 / motion:Length()
      local x = motion.x * scale
      local z = motion.z * scale
      projectile.m_StartPos = m_LocoMotion:getPosition()
      projectile:setPosition(math.floor(projectile.m_StartPos.x + x * m_skillvals[3]), math.floor(projectile.m_StartPos.y + m_skillvals[4]), math.floor(projectile.m_StartPos.z + z * m_skillvals[3]))
      project:gotoPosition(project:getPosition(), m_LocoMotion.m_RotateYaw, m_LocoMotion.m_RotationPitch)
    end
  end
  
  func()
  m_horse:playAnim(44)
  m_horse.m_fSkillCD[1] = m_skillvals[0]
  m_fRoomTime = m_skillvals[5]
  local playerControl = tolua.cast(player, "PlayerControl")
  if playerControl then
    playerControl:getCamera():setZoomInOut(playerControl:getCamera():getFov() + 15, 5, 5)
  end
  ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "horsechange_missile")
  local m_Def = m_horse:getDef()
  if m_Def then
    ActorComponentCallModule(m_horse, "SoundComponent", "playSound", m_Def.AttackSound, 1, 1, 6)
  end
  m_horse:syncSkillCD2Client(1, m_horse.m_fSkillCD[1])
end

function script.Event.OnTick()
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
  if 0 < m_fAttackTime then
    m_fAttackTime = m_fAttackTime - 0.05
    if m_fAttackTime < 0 then
      MissileAttack()
    end
  end
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnStartCharge(context)
  if m_horse:getLocoMotion():onGround() == false then
    return
  end
  m_horse:setCurCharge(0)
  m_ChargePeakTicks = 0
  return true
end

function script.Event.OnEndCharge(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  local t = m_horse:getChargeProgress()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion and m_LocoMotion:onGround() then
    m_LocoMotion.m_Motion.y = (m_horse:getMaxJumpHeight() - 40) * t + 40
    local fdir = Yaw2FowardDir(m_LocoMotion.m_RotateYaw)
    local forwardspeed = 20
    m_LocoMotion.m_Motion.x = m_LocoMotion.m_Motion.x + fdir.x * forwardspeed * t
    m_LocoMotion.m_Motion.z = m_LocoMotion.m_Motion.z + fdir.z * forwardspeed * t
    m_horse:playAnim(4)
  end
  m_horse:setCurCharge(-1)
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
  if m_fAttackTime <= 0 and 0 >= m_horse.m_fSkillCD[1] then
    m_fAttackTime = 0.3
  end
  return true
end

function script.Event.OnCheckBindPlayer(context)
  return true
end
