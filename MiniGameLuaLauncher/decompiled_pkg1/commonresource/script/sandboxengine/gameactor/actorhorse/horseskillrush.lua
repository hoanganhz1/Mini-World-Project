local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 15
local m_skillvals
local GAME_TICK_TIME = 0.05
local m_ChargePeakTicks = 0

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
  return true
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
  local actors
  actors = tolua.cast(actors, "std::vector<ClientActor*>")
  local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
  if player == nil then
    return false
  end
  local m_LocoMotion = m_horse:getLocoMotion()
  local oldpos = m_horse:getPosition()
  local box = CollideAABB()
  box.dim:setElement(m_LocoMotion.m_BoundSize, m_LocoMotion.m_BoundHeight, m_LocoMotion.m_BoundSize)
  local postemp = m_LocoMotion:getPosition()
  box.pos.x = postemp.x - box.dim.x / 2
  box.pos.y = postemp.y - m_LocoMotion.m_yOffset
  box.pos.z = postemp.z - box.dim.z / 2
  local dir = Yaw2FowardDir(m_LocoMotion.m_RotateYaw)
  dir.y = 0.02
  local mvec = WCoord(dir * (m_skillvals[2] * 100))
  local colnormal = Rainbow.Vector3f()
  local t = m_horse:getWorld():moveBox(box, mvec, colnormal)
  local atkdata = OneAttackData()
  atkdata.damage_armor = true
  atkdata.atktype = 8
  atkdata.atkpoints = m_skillvals[1]
  atkdata.enchant_atk = 0
  atkdata.buff_atk = 0
  atkdata.critical = false
  atkdata.knockback = 0
  atkdata.knockup = 0
  atkdata.fromplayer = player
  atkdata.knockback = 0.5
  atkdata.knockup = 0.5
  m_horse:AttackFacedActors(dir, t * mvec:length(), 80, atkdata)
  local realmove = mvec * t
  m_horse:setMotionChange(realmove:toVector3(), true)
  m_horse.m_fSkillCD[0] = m_skillvals[0]
  m_horse:setZoomByUseSkill()
  ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "horsechange_attack")
  if m_horse.m_Def then
    ActorComponentCallModule(m_horse, "SoundComponent", "playSound", m_horse.m_Def.AttackSound, 1, 1, 6)
  end
  m_horse:syncSkillCD2Client(0, m_horse.m_fSkillCD[0])
  return true
end

function script.Event.OnCheckBindPlayer(context)
  return true
end
