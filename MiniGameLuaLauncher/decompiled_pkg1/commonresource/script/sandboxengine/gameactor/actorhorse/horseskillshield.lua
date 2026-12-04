local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 23
local m_skillvals
local GAME_TICK_TIME = 0.05
local m_ChargePeakTicks = 0
local m_shieldCoolingTicks = 0
local m_aureoleIsShow = false
local m_shieldIsShow = false
local m_shieldLife = 0
local m_CheckUINTicks = 0

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

function script.Event.OnTick()
  local curCharge = m_horse:getCurCharge()
  local m_LocoMotion = m_horse:getLocoMotion()
  local m_Body = m_horse:getBody()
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
  if 0 < m_shieldCoolingTicks then
    m_shieldCoolingTicks = m_shieldCoolingTicks - 1
  end
  if m_shieldCoolingTicks == 0 and m_aureoleIsShow == false then
    if m_Body then
      m_aureoleIsShow = true
    end
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "horse_3460_ready")
  end
  if m_shieldIsShow == false then
    local buffid = 1009
    local num = m_horse:getLivingAttrib():getBuffNum()
    if 0 < num then
      for i = 0, num do
        local shieldBuff = m_horse:getLivingAttrib():getBuffInfo(i)
        if shieldBuff.buffid == buffid and 0 < shieldBuff.ticks then
          m_horse:getLivingAttrib():removeBuff(buffid)
          ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "horse_3460_ready")
          m_shieldLife = m_horse:getBuffAttrValues(shieldBuff.def, 22)
          m_horse:getLivingAttrib():addBuffOnLoad(shieldBuff.buffid, shieldBuff.bufflv, shieldBuff.ticks)
          m_aureoleIsShow = false
          m_shieldIsShow = true
        end
      end
    else
      local def
      if m_horse:getLivingAttrib():isNewStatus() then
        def = DefMgr:getStatusDef(buffid)
      else
        def = DefMgr:getBuffDef(buffid)
      end
      local consumeTick = m_skillvals[1] * 20 - m_shieldCoolingTicks
      if def and consumeTick < def.EffectTicks then
        m_horse:getLivingAttrib():addBuffOnLoad(buffid, 1, def.EffectTicks - consumeTick)
        ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "horse_3460_ready")
        m_aureoleIsShow = false
        m_shieldIsShow = true
        m_shieldLife = m_horse:getBuffAttrValues(def, 22)
      end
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
  local curCharge = m_horse:getCurCharge()
  local t = m_horse:getChargeProgress()
  if 1 <= curCharge and curCharge < 27 and m_shieldCoolingTicks <= 0 then
    local buffid = 1009
    m_horse:getLivingAttrib():addBuff(buffid, 1)
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "horse_3460_ready")
    local index = m_horse:getLivingAttrib():getBuffIndex(buffid)
    local shieldBuff = m_horse:getLivingAttrib():getBuffInfo(index)
    m_shieldCoolingTicks = m_skillvals[1] * 20
    m_shieldLife = m_horse:getBuffAttrValues(shieldBuff.def, 22)
    m_aureoleIsShow = false
    m_shieldIsShow = true
  end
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
  return true
end

function script.Event.OnAttackedFrom(context)
  local atkdata = context:GetParamData().atkdata
  local attacker = context:GetParamData().attacker
  local buffid = 1009
  local ap = atkdata.atkpoints
  if atkdata.fromplayer then
    ap = ap + 1 * LuaConstants:get().kongshou_shanghai_beilv
  end
  if atkdata.atktype ~= 1 and m_horse:getAttrib():getHurtResistantTime() > 10 and ap <= m_horse:getAttrib():getMaxHurtInResistant() then
    return 0
  end
  local iAttackType
  if attacker and attacker:getAttrib() then
    iAttackType = attacker:getAttrib():getAttackType(atkdata.atktype)
  else
    iAttackType = atkdata.atktype
  end
  if m_horse:getAttrib():hasImmuneType(m_horse:getAttrib():getImmuneTypeByAttackType(iAttackType)) == false and 0 < m_shieldLife and m_horse:getLivingAttrib():hasBuff(buffid) then
    if ap >= m_shieldLife then
      atkdata.atkpoints = atkdata.atkpoints - m_shieldLife
      m_shieldLife = 0
    else
      m_shieldLife = m_shieldLife - ap
      return 0
    end
    if m_shieldLife <= 0 then
      m_horse:getLivingAttrib():removeBuff(buffid)
    end
  end
  return 1
end

function script.Event.OnCheckBindPlayer(context)
  local isinit = context:GetParamData().isinit
  local owner = m_horse:getWorld():getActorMgr():findPlayerByUin(m_horse:getAccountBindId())
  if owner == nil or owner:getSquareDistToActor(this) > 2560000 then
    m_CheckUINTicks = m_CheckUINTicks + 1
    if 20 < m_CheckUINTicks then
      m_horse:setNeedClear()
    end
  else
    m_CheckUINTicks = 0
    if isinit then
      owner:updateAccountHorse(m_horse:getHorseDef().ID, m_horse:getAttrib():getHP(), 0, m_shieldCoolingTicks)
    else
      owner:updateAccountHorse(m_horse:getHorseDef().ID, m_horse:getAttrib():getHP(), 1, m_shieldCoolingTicks)
    end
  end
  return true
end
