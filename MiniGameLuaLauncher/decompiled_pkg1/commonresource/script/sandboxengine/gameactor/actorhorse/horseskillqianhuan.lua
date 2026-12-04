local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 132
local m_skillvals
local GAME_TICK_TIME = 0.05
local m_ChargePeakTicks = 0
local BLOCK_SIZE = 100
local m_def
local m_cdMaxIsShow = false
local m_JumpHeight = 0
local m_buffMaxNum = 4
local m_bUseSkill = false
local m_nUseSkillTick = 0
local enemyActors = {}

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
  m_cdMaxIsShow = false
  return true
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

local function cancelEffect()
  local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
  for i, v in ipairs(enemyActors) do
    if not tolua.isnull(v.pActor) and not v.pActor:isDead() and not v.pActor:needClear() then
      ActorComponentCallModule(v.pActor, "ToAttackTargetComponent", "setTarget", nil)
      v.pActor:setBeHurtTarget(nil)
    end
  end
end

local function resetEffect()
  m_nUseSkillTick = 0
  m_bUseSkill = false
  for i, v in ipairs(enemyActors) do
    if not tolua.isnull(v.pActor) and not v.pActor:isDead() and not v.pActor:needClear() and v.target then
      ActorComponentCallModule(v.pActor, "ToAttackTargetComponent", "setTarget", v.target)
    end
  end
  enemyActors = {}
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
  m_horse:RefreshRiddenActor()
  if m_bUseSkill then
    m_nUseSkillTick = m_nUseSkillTick + 1
    if 200 <= m_nUseSkillTick then
      if m_nUseSkillTick <= 205 then
        cancelEffect()
      else
        resetEffect()
      end
      ActorComponentCallModule(m_horse, "SoundComponent", "playLoopSound", -1, "")
    end
  end
  local m_Body = m_horse:getBody()
  if m_horse:getWorld() and m_Body and 0 >= m_horse:getSkillCD(0) and not m_cdMaxIsShow then
    m_cdMaxIsShow = true
  end
  if m_cdMaxIsShow then
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "fire131")
  else
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "fire131")
  end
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

local randomIndex

function randomIndex(id, count)
  local index = math.random(count)
  if id ~= index then
    return index
  else
    return randomIndex(id, count)
  end
end

function script.Event.OnEndCharge(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  local curCharge = m_horse:getCurCharge()
  local m_Def = m_horse:getDef()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion and 0.75 <= curCharge / MAX_HORSE_CHARGE and m_horse:getSkillCD(0) <= 0 then
    m_cdMaxIsShow = false
    local pWorld = m_horse:getWorld()
    if not pWorld then
      return false
    end
    local pos = m_horse:getPosition()
    pWorld:getEffectMgr():playParticleEffectAsync("particles/attack131.ent", pos.x, pos.y, pos.z, 200, m_LocoMotion.m_RotateYaw, 0, true, 0)
    local m_Def = m_horse:getDef()
    if m_Def and m_Def.AttackSound then
      ActorComponentCallModule(m_horse, "SoundComponent", "playSound", m_Def.AttackSound, 1, 1, 6)
    end
    local radius = m_skillvals[0] * BLOCK_SIZE
    local height = m_skillvals[1] * BLOCK_SIZE
    local actors = HorseSkillGetCircularActors(m_horse, radius, height)
    local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
    local index = 0
    enemyActors = {}
    for i, pActor in ipairs(actors) do
      if not pActor:isDead() and not pActor:needClear() and not HorseSkillIsSameTeam(player, pActor) and pActor:getObjType() == OBJ_TYPE_MONSTER and player:canHurtActor(pActor) and #enemyActors < 4 then
        index = index + 1
        enemyActors[index] = {}
        enemyActors[index].pActor = pActor
        enemyActors[index].target = ActorComponentCallModule(pActor, "ToAttackTargetComponent", "getTarget")
      end
    end
    for i, v in ipairs(enemyActors) do
      if #enemyActors == 1 then
        break
      end
      local id = randomIndex(i, #enemyActors)
      ActorComponentCallModule(v.pActor, "ToAttackTargetComponent", "setTarget", enemyActors[id].pActor)
    end
    m_bUseSkill = true
    m_horse:setSkillCD(0, m_skillvals[2])
    m_horse:syncSkillCD2Client(0, m_horse:getSkillCD(0))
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
