local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 91
local m_skillvals
local GAME_TICK_TIME = 0.05
local BLOCK_SIZE = 100
local m_def
local m_cdMaxIsShow = false
local m_JumpHeight = 0
local m_buffMaxNum = 3
local m_chargeDelta = 0
local m_chargeTime = 2.5
local m_minCostEnergy = 3
local m_maxCostEnergy = 10
local m_minHitBackDis = 2
local m_maxHitBackDis = 8
local m_hitBackDis = 0
local m_minHurtPoint = 10
local m_maxHurtPoint = 40
local m_hurtPoint = 0
local m_prePos
local m_moveTick = 0
local m_maxRushDis = 7 * BLOCK_SIZE
local m_bRush = false
local m_nRushTick = 0
local m_nRushOnceTick = 0
local m_nRushMaxTick = 16
local m_attackTbl = {}
local m_RushPosY = 0
local m_dizzyTime = 100
local m_dizzyTick = 0

local function getCostEnergy(curCharge)
  return curCharge / MAX_HORSE_CHARGE * m_maxCostEnergy
end

local function getHitBackDis(curCharge)
  return math.max(m_minHitBackDis, curCharge / MAX_HORSE_CHARGE * m_maxHitBackDis)
end

local function getHurtPoint(curCharge)
  return math.max(m_minHurtPoint, curCharge / MAX_HORSE_CHARGE * m_maxHurtPoint)
end

local function doRush(m_horse)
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
    local radius = 1 * BLOCK_SIZE
    local height = 1 * BLOCK_SIZE
    local m_LocoMotion = m_horse:getLocoMotion()
    local box = CollideAABB()
    box.dim:setElement(m_LocoMotion.m_BoundSize, m_LocoMotion.m_BoundHeight, m_LocoMotion.m_BoundSize)
    local postemp = m_LocoMotion:getPosition()
    box.pos.x = postemp.x - box.dim.x / 2
    box.pos.y = postemp.y - m_LocoMotion.m_yOffset
    box.pos.z = postemp.z - box.dim.z / 2
    
    local function expand(x, y, z)
      box.pos.x = box.pos.x - x
      box.pos.y = box.pos.y - y
      box.pos.z = box.pos.z - z
      box.dim.x = box.dim.x + x * 2
      box.dim.y = box.dim.y + y * 2
      box.dim.z = box.dim.z + z * 2
    end
    
    expand(radius, height, radius)
    local actors = std.vector_ClientActor__()
    CurWorld:getActorsInBox(actors, box, -1, false)
    local searchActors = {}
    for i = 0, actors:size() - 1 do
      local pActor = actors[i]
      searchActors[#searchActors + 1] = pActor
    end
    local enemyActors = {}
    local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
    for i, pActor in ipairs(searchActors) do
      if not pActor:isDead() and not pActor:needClear() and not HorseSkillIsSameTeam(player, pActor) and pActor:getObjType() == OBJ_TYPE_MONSTER and player:canHurtActor(pActor) and not m_attackTbl[pActor] then
        m_attackTbl[pActor] = true
        enemyActors[#enemyActors + 1] = pActor
      end
    end
    for i, pActor in ipairs(enemyActors) do
      local atkdata = OneAttackData()
      atkdata.damage_armor = false
      atkdata.atktype = ATTACK_FIXED
      atkdata.atkpoints = m_hurtPoint
      atkdata.enchant_atk = 0
      atkdata.buff_atk = 0
      atkdata.critical = false
      atkdata.fromplayer = nil
      if pActor.SetForcedMove then
        pActor:SetForcedMove(m_hitBackDis, 0, player)
      end
      ActorComponentCallModule(pActor, "AttackedComponent", "attackedFrom", atkdata, m_horse)
    end
  end
end

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  m_cdMaxIsShow = false
  m_def = m_horse:getHorseDef()
  local minJumpHeight = m_def.MinJumpHeight
  local maxJumpHeight = m_def.MaxJumpHeight
  math.randomseed(os.time())
  m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
  if LuaConstants:get().wowo_minHitBackDis then
    m_minHitBackDis = LuaConstants:get().wowo_minHitBackDis
  end
  if LuaConstants:get().wowo_maxHitBackDis then
    m_maxHitBackDis = LuaConstants:get().wowo_maxHitBackDis
  end
  if LuaConstants:get().wowo_minHurtPoint then
    m_minHurtPoint = LuaConstants:get().wowo_minHurtPoint
  end
  if LuaConstants:get().wowo_maxHurtPoint then
    m_maxHurtPoint = LuaConstants:get().wowo_maxHurtPoint
  end
  if LuaConstants:get().wowo_maxRushDis then
    m_maxRushDis = LuaConstants:get().wowo_maxRushDis
  end
  if LuaConstants:get().wowo_dizzyTime then
    m_dizzyTime = LuaConstants:get().wowo_dizzyTime
  end
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

function script.Event.OnMoveLocoMotionEntityWithHeading(context)
  local strafing = context:GetParamData().strafing
  local forward = context:GetParamData().forward
  if m_horse:getFlagBit(ACTORFLAG_AI_BUMP) then
    m_horse:getLocoMotion().m_Motion.x = 0
    m_horse:getLocoMotion().m_Motion.y = 0
    m_horse:getLocoMotion().m_Motion.z = 0
    return true
  elseif m_horse:isInCharge() then
    m_horse:getLocoMotion().m_Motion.x = m_horse:getLocoMotion().m_Motion.x * 0.3
    m_horse:getLocoMotion().m_Motion.z = m_horse:getLocoMotion().m_Motion.z * 0.3
    return false
  else
    return false
  end
end

function script.Event.OnTick()
  if m_horse:getWorld():isRemoteMode() == false then
    m_prePos, m_moveTick = moveCostVacantEnergyTick(m_horse, m_prePos, m_moveTick)
    local m_isDizzy = m_horse:getFlagBit(ACTORFLAG_AI_BUMP)
    m_isDizzy, m_dizzyTick = OnDizzyTick(m_horse, m_isDizzy, m_dizzyTime, m_dizzyTick)
    m_horse:setFlagBit(ACTORFLAG_AI_BUMP, m_isDizzy)
  end
  local curCharge = m_horse:getCurCharge()
  if 0 <= curCharge then
    m_chargeDelta = m_chargeDelta + MAX_HORSE_CHARGE / (m_chargeTime * 20)
    curCharge = m_chargeDelta
    if curCharge >= MAX_HORSE_CHARGE then
      curCharge = MAX_HORSE_CHARGE
    end
    m_horse:setCurCharge(curCharge)
  end
  m_horse:RefreshRiddenActor()
  if m_bRush and m_horse:getWorld():isRemoteMode() == false then
    if m_horse:getLocoMotion().m_Motion.x == 0 and m_horse:getLocoMotion().m_Motion.z == 0 then
      m_bRush = false
    end
    doRush(m_horse)
    m_nRushTick = m_nRushTick + 1
    if m_horse:getLocoMotion():onGround() then
      m_horse:getLocoMotion():setPosition(m_horse:getLocoMotion().m_Position.x, m_RushPosY, m_horse:getLocoMotion().m_Position.z)
    else
      m_horse:getLocoMotion().m_Motion.y = m_horse:getLocoMotion().m_Motion.y - 10
    end
    if HorseSkill_CheckIsHitBlock(m_horse, 100) then
      m_horse:setFlagBit(ACTORFLAG_AI_BUMP, true)
      m_horse:getLocoMotion().m_Motion.x = 0
      m_horse:getLocoMotion().m_Motion.y = 0
      m_horse:getLocoMotion().m_Motion.z = 0
      m_bRush = false
    end
    if m_nRushTick >= m_nRushOnceTick or m_bRush == false then
      m_nRushTick = 0
      m_bRush = false
      m_attackTbl = {}
    end
  end
  return true
end

function script.Event.OnStartCharge(context)
  if m_horse:getLocoMotion():onGround() == false then
    return
  end
  m_horse:setCurCharge(0)
  m_chargeDelta = 0
  return true
end

function script.Event.OnEndCharge(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  local curCharge = m_horse:getCurCharge()
  local m_Def = m_horse:getDef()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion then
    if 66 < curCharge and m_horse:getSkillCD(0) <= 0 then
      m_cdMaxIsShow = false
      m_horse:setSkillCD(0, m_skillvals[2])
      m_horse:syncSkillCD2Client(0, m_horse:getSkillCD(0))
    end
    local costEnergy = getCostEnergy(curCharge)
    if costEnergy >= m_minCostEnergy and costEnergy <= m_maxCostEnergy then
      local cur = ActorComponentCallModule(m_horse, "VacantComponent", "getCurVacantEnergy") or 0
      ActorComponentCallModule(m_horse, "VacantComponent", "setCurVacantEnergy", cur - costEnergy)
      m_bRush = true
      m_nRushTick = 0
      m_hitBackDis = getHitBackDis(curCharge)
      m_hurtPoint = getHurtPoint(curCharge)
      m_RushPosY = m_horse:getLocoMotion().m_Position.y
      doRush(m_horse)
      local rushDis = curCharge / MAX_HORSE_CHARGE * m_maxRushDis
      m_nRushOnceTick = m_nRushMaxTick * rushDis / m_maxRushDis
      HorseSkillDoRush(m_horse, rushDis)
    else
      HorseSkillDoJump(m_horse, m_JumpHeight)
    end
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
end

function script.Event.OnHorseDismounted(context)
  m_horse:setCurCharge(-1)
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
  return true
end
