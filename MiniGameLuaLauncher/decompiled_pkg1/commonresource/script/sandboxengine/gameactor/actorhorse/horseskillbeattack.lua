local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 116
local m_skillvals
local m_ChargePeakTicks = 0
local m_def
local m_cdMaxIsShow = false
local m_JumpHeight = 0
local t_SkillId = {
  [4580] = 116,
  [4580] = 116
}

local function InitSkillId()
  m_skillId = m_def and t_SkillId[m_def.ID] or m_skillId
end

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  InitSkillId()
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  m_cdMaxIsShow = false
  m_hp = m_horse:getLivingAttrib():getHP()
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
  return true
end

local function doAddMoveSpeedBuff()
  local buffid = math.floor(m_skillvals[1] / 1000)
  local lv = math.floor(m_skillvals[1] - buffid * 1000)
  m_horse:getLivingAttrib():addBuff(buffid, lv)
  ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Cloud116")
  local monsterDef = m_horse:getDef()
  if monsterDef and monsterDef.AttackSound then
    ActorComponentCallModule(m_horse, "SoundComponent", "playSound", m_horse.m_Def.AttackSound, 1, 1)
  end
  m_horse:setSkillCD(0, m_skillvals[0])
  m_horse:syncSkillCD2Client(0, m_skillvals[0])
  return 1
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
  if m_skillId == 116 then
    return doAddMoveSpeedBuff()
  end
  return -1
end
