local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 107
local m_skillvals
local GAME_TICK_TIME = 0.05
local m_ChargePeakTicks = 0
local BLOCK_SIZE = 100
local m_def
local m_cdMaxIsShow = false
local m_JumpHeight = 0
local m_buffMaxNum = 3
local m_bUseSkill = false
local m_nUseSkillTick = 0

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  m_cdMaxIsShow = false
  m_bUseSkill = false
  m_nUseSkillTick = 0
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

local function doUseSkill(m_horse)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion then
    local pWorld = m_horse:getWorld()
    if not pWorld then
      return false
    end
    local pos = m_horse:getPosition()
    pWorld:getEffectMgr():playParticleEffectAsync("particles/Break107.ent", pos.x, pos.y, pos.z, 200, m_LocoMotion.m_RotateYaw, 0, true, 0)
    if m_horse.m_Def then
      ActorComponentCallModule(m_horse, "SoundComponent", "playSound", m_horse.m_Def.AttackSound, 1, 1, 1)
    end
    local radius = m_skillvals[3] * BLOCK_SIZE
    local height = 1 * BLOCK_SIZE
    local actors = HorseSkillGetCircularActors(m_horse, radius, height)
    local enemyActors = {}
    local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
    for i, pActor in ipairs(actors) do
      if not pActor:isDead() and not pActor:needClear() and not HorseSkillIsSameTeam(player, pActor) and pActor:getObjType() == OBJ_TYPE_MONSTER and player:canHurtActor(pActor) then
        enemyActors[#enemyActors + 1] = pActor
      end
    end
    HorseSkillSortByHp(enemyActors, true)
    for i, pActor in ipairs(enemyActors) do
      if 1 < i then
        break
      end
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
      ActorComponentCallModule(pActor, "AttackedComponent", "attackedFrom", atkdata, m_horse)
    end
  end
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
  if m_bUseSkill then
    m_nUseSkillTick = m_nUseSkillTick + 1
    if 5 <= m_nUseSkillTick then
      m_nUseSkillTick = 0
      m_bUseSkill = false
      doUseSkill(m_horse)
    end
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
  return true
end

function script.Event.OnEndCharge(context)
  HorseSkillDoJump(m_horse, m_JumpHeight)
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

function script.Event.OnHorseMounted(context)
  OnActorHorseMounted(true)
end

function script.Event.OnHorseDismounted(context)
  OnActorHorseMounted(false)
end

function script.Event.OnUseSkill(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion and m_horse:getSkillCD(0) <= 0 then
    local pWorld = m_horse:getWorld()
    if not pWorld then
      return false
    end
    HorseSkillDoRush(m_horse, m_skillvals[2] * BLOCK_SIZE)
    m_bUseSkill = true
    m_nUseSkillTick = 0
    m_horse:setSkillCD(0, m_skillvals[0])
    m_horse:syncSkillCD2Client(0, m_horse:getSkillCD(0))
    return true
  end
  return false
end

function script.Event.OnAttackedFrom(context)
  local atkdata = context:GetParamData().atkdata
  local attacker = context:GetParamData().attacker
  return -1
end

function script.Event.OnCheckBindPlayer(context)
  return false
end
