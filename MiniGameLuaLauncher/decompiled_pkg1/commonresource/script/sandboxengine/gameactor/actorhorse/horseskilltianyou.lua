local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 113
local m_skillvals
local m_ChargePeakTicks = 0
local m_def
local m_cdMaxIsShow = false
local m_JumpHeight = 0

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  m_cdMaxIsShow = false
  m_hp = m_horse:getLivingAttrib():getHP()
  m_def = m_horse:getHorseDef()
  local minJumpHeight = m_def.MinJumpHeight
  local maxJumpHeight = m_def.MaxJumpHeight
  math.randomseed(os.time())
  m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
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
  local m_Body = m_horse:getBody()
  if m_horse:getWorld() and m_Body and m_Body:isLoaded() and 0 >= m_horse:getSkillCD(0) and not m_cdMaxIsShow then
    m_cdMaxIsShow = true
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Birds113")
  end
  return true
end

function script.Event.OnAttackedFrom(context)
  local atkdata = context:GetParamData().atkdata
  local attacker = context:GetParamData().attacker
  if not m_horse then
    return -1
  end
  if 0 < m_horse:getSkillCD(0) then
    return -1
  end
  local curHp = m_horse:getLivingAttrib():getHP()
  local deductHp = atkdata.atkpoints
  if atkdata.fromplayer then
    deductHp = deductHp + 1 * LuaConstants:get().kongshou_shanghai_beilv
  end
  if curHp - deductHp <= m_skillvals[1] then
    m_cdMaxIsShow = false
    m_horse:getLivingAttrib():addHP(m_skillvals[2])
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Birds113")
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Cure113")
    local monsterDef = m_horse:getDef()
    if monsterDef and monsterDef.AttackSound2 then
      ActorComponentCallModule(m_horse, "SoundComponent", "playSound", monsterDef.AttackSound2, 1, 1)
    end
    m_horse:setSkillCD(0, m_skillvals[0])
    m_horse:syncSkillCD2Client(0, m_skillvals[0])
    return 1
  end
  return -1
end
