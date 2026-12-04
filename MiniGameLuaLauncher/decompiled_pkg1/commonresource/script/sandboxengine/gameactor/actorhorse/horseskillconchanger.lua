local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 192
local m_skillvals, m_def
local m_JumpHeight = 0
local m_needCharge = 0.6666666666666666
local m_ChargePeakTicks = 0
local GAME_TICK_TIME = 0.05
local SKILL_CHECK_TIME = 0.25
local m_radius = 800
local m_height = 800
local m_repeldis = 0
local m_damage = 0
local m_pEnemyActors = {}
local m_skillCD = 0
local m_cdMaxIsShow = false
local m_chargeProgress = 0

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  if m_def then
    local minJumpHeight = m_def.MinJumpHeight
    local maxJumpHeight = m_def.MaxJumpHeight
    math.randomseed(os.time())
    m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
  end
  m_cdMaxIsShow = false
  if m_skillvals == nil then
    m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
    if m_skillvals[0] then
      m_radius = m_skillvals[0] * BLOCK_SIZE
    end
    if m_skillvals[1] then
      m_height = m_skillvals[1] * BLOCK_SIZE
    end
    if m_skillvals[2] then
      m_skillCD = m_skillvals[2]
    end
    if m_skillvals[3] then
      m_repeldis = m_skillvals[3]
    end
    if m_skillvals[4] then
      m_damage = m_skillvals[4]
    end
  end
  return true
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

local function tideAngerSkill()
  ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "sea192")
  local actors = HorseSkillGetCircularActors(m_horse, m_radius, m_height)
  local enemyActors = {}
  local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
  for i, pActor in ipairs(actors) do
    if not pActor:isDead() and not pActor:needClear() and not HorseSkillIsSameTeam(player, pActor) and (pActor:getObjType() == OBJ_TYPE_MONSTER or pActor:getObjType() == OBJ_TYPE_CREATURE) and player:canHurtActor(pActor) then
      enemyActors[#enemyActors + 1] = pActor
      if 3 <= #enemyActors then
        break
      end
    end
  end
  HorseSkillSortByHp(enemyActors, true)
  for i, pActor in ipairs(enemyActors) do
    local atkdata = OneAttackData()
    atkdata.damage_armor = true
    atkdata.atktype = 0
    atkdata.atkpoints = m_damage
    atkdata.enchant_atk = 0
    atkdata.buff_atk = 0
    atkdata.critical = false
    atkdata.knockback = m_repeldis
    atkdata.knockup = 0
    atkdata.fromplayer = player
    ActorComponentCallModule(pActor, "AttackedComponent", "attackedFrom", atkdata, m_horse)
  end
end

function script.Event.OnTick(context)
  local curCharge = m_horse:getCurCharge()
  m_LocoMotion = m_horse:getLocoMotion()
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
  if 0 >= m_horse:getSkillCD(0) and not m_cdMaxIsShow then
    m_cdMaxIsShow = true
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "light192")
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnStartCharge(context)
  if m_horse:getLocoMotion():onGround() == false then
    return
  end
  m_horse:setCurCharge(0)
  m_ChargePeakTicks = 0
  m_chargeProgress = 0
  return true
end

function script.Event.OnEndCharge(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion and m_LocoMotion:getOnGround() then
    local t = m_horse:getChargeProgress()
    if t > m_needCharge and m_horse:getSkillCD(0) <= 0 then
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "light192")
      tideAngerSkill()
      m_horse:setSkillCD(0, m_skillCD)
      m_horse:syncSkillCD2Client(0, m_horse:getSkillCD(0))
      m_cdMaxIsShow = false
    else
      HorseSkillDoJump(m_horse, m_JumpHeight)
    end
  end
  m_chargeProgress = 0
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
