local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 103
local m_skillvals, m_def
local m_cdMaxIsShow = false
local m_JumpHeight = 0
local m_bFloatageing = false
local m_iPreJumpSkill = -1
local m_LocoMotion
local m_fEnergy = 0
local m_ChargePeakTicks = 0
local m_fAttackTime = 0
local m_fRoomTime = 0
local GAME_TICK_TIME = 0.05
local m_fSkillCD = 0

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  m_cdMaxIsShow = false
  m_def = m_horse:getHorseDef()
  local minJumpHeight = m_def.MinJumpHeight
  local maxJumpHeight = m_def.MaxJumpHeight
  math.randomseed(os.time())
  m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  local m_Body = m_horse:getBody()
  local m_LocoMotion = m_horse:getLocoMotion()
  if 0 < m_fRoomTime then
    m_fRoomTime = m_fRoomTime - dtime
    if m_fRoomTime <= 0 then
      m_fRoomTime = 0
      local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
      if player == nil then
        return
      end
      if player:hasUIControl() then
        local playerControl = tolua.cast(player, "PlayerControl")
        if playerControl then
          playerControl:getCamera():disableZoom()
        end
      end
    end
  end
  return true
end

local function MissileAttack()
  local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
  print("kgq MissileAttack", player:getUin())
  if not m_horse:getWorld():isRemoteMode() then
    print("kgq MissileAttack is host")
    local m_LocoMotion = m_horse:getLocoMotion()
    
    local function func()
      local projectile = ProjectileFactory:throwItemByActor(m_horse:getWorld(), m_horse, m_skillvals[1], m_skillvals[2], false, false)
      if projectile then
        projectile:setShootingActor(player)
        local project = projectile:getLocoMotion()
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
    m_fSkillCD = m_skillvals[0]
    m_fRoomTime = m_skillvals[5]
    local m_Def = m_horse:getDef()
    if m_Def then
      ActorComponentCallModule(m_horse, "SoundComponent", "playSound", m_Def.AttackSound, 1, 1, 6)
    end
    m_horse:syncSkillCD2Client(1, m_fSkillCD)
  end
  if player and player:hasUIControl() then
    print("kgq MissileAttack hasUIControl")
    local playerControl = tolua.cast(player, "PlayerControl")
    if playerControl then
      playerControl:getCamera():setZoomInOut(playerControl:getCamera():getFov() + 15, 5, 5)
    end
  end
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
  if 0 < m_fAttackTime then
    m_fAttackTime = m_fAttackTime - 0.05
    if m_fAttackTime < 0 then
      MissileAttack()
    end
  end
  if 0 < m_fSkillCD then
    m_fSkillCD = m_fSkillCD - 0.05
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnStartCharge(context)
  if m_horse:getLocoMotion():onGround() == false then
    return
  end
  if m_fSkillCD <= 0 then
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffectByName", "Energy103")
  end
  m_horse:setCurCharge(0)
  m_ChargePeakTicks = 0
  return true
end

local function horseJump()
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion and m_LocoMotion:onGround() then
    local t = m_horse:getChargeProgress()
    m_LocoMotion.m_Motion.y = (m_JumpHeight - 40) * t + 40
    local fdir = Yaw2FowardDir(m_LocoMotion.m_RotateYaw)
    local forwardspeed = 20
    m_LocoMotion.m_Motion.x = m_LocoMotion.m_Motion.x + fdir.x * forwardspeed * t
    m_LocoMotion.m_Motion.z = m_LocoMotion.m_Motion.z + fdir.z * forwardspeed * t
    HorseSkillDoJump(m_horse, m_JumpHeight)
  end
end

function script.Event.OnEndCharge(context)
  local curCharge = m_horse:getCurCharge()
  ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffectByName", "Energy103")
  if 66 < curCharge and m_horse:getSkillCD(0) <= 0 then
    if m_fAttackTime <= 0 and m_fSkillCD <= 0 then
      m_fAttackTime = 0.3
    end
  else
    horseJump()
  end
  if 0 < m_fSkillCD then
    horseJump()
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
