local MAX_HORSE_CHARGE = 80
local m_ChargePeakTicks = 0
local m_JumpHeight = 0
local m_horse
local m_skillId = 161
local m_skillvals
local GAME_TICK_TIME = 0.05
local SKILL_CHECK_TIME = 0.25
local m_timeCnt = 0
local m_radius = 800
local m_pEnemyActors = {}
local m_needCharge = 0.6666666666666666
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
  if m_skillvals == nil then
    m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
    if m_skillvals[0] then
      m_radius = m_skillvals[0] * BLOCK_SIZE
    end
  end
  return true
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

local function freezingFieldSkill()
  local lastEnemyActor = m_pEnemyActors
  m_pEnemyActors = {}
  local actors = HorseSkillGetCircularActors(m_horse, m_radius, m_radius)
  local cnt = 0
  for _, pActor in ipairs(actors) do
    if not pActor:isDead() and not pActor:needClear() then
      local defid = pActor:getDefID()
      local def = DefMgr:getMonsterDef(defid)
      if def and def.Type and def.Type == 0 and cnt < 5 then
        local objid = pActor:getObjId()
        m_pEnemyActors[objid] = pActor
        cnt = cnt + 1
      end
    end
  end
  if CurWorld then
    local actorMgr = CurWorld:getActorMgr()
    for objid, _ in pairs(lastEnemyActor) do
      local pActor = actorMgr:findActorByWID(objid)
      if pActor then
        local living = tolua.cast(pActor, "ActorLiving")
        if not living then
          return
        end
        local livAtr = living:getLivingAttrib()
        if not m_pEnemyActors[objid] and livAtr:hasBuff(2001, 1) then
          livAtr:removeBuff(2001)
        end
      end
    end
    for objid, _ in pairs(m_pEnemyActors) do
      local pActor = actorMgr:findActorByWID(objid)
      if pActor then
        local living = tolua.cast(pActor, "ActorLiving")
        if not living then
          return
        end
        local livAtr = living:getLivingAttrib()
        if not livAtr:hasBuff(2001, 1) then
          livAtr:addBuff(2001, 1)
        end
      end
    end
  end
end

function script.Event.OnTick(context)
  if CurWorld and m_horse:needClear() then
    local actorMgr = CurWorld:getActorMgr()
    for objid, _ in pairs(m_pEnemyActors) do
      local pActor = actorMgr:findActorByWID(objid)
      if pActor and not pActor:isDead() and not pActor:needClear() then
        local living = tolua.cast(pActor, "ActorLiving")
        if not living then
          return
        end
        local livAtr = living:getLivingAttrib()
        if livAtr:hasBuff(2001, 1) then
          livAtr:removeBuff(2001)
        end
      end
    end
    m_horse:RefreshRiddenActor()
    return true
  end
  m_timeCnt = m_timeCnt + GAME_TICK_TIME
  if m_timeCnt > SKILL_CHECK_TIME then
    freezingFieldSkill()
    m_timeCnt = 0
  end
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
    m_chargeProgress = curCharge / MAX_HORSE_CHARGE
    m_horse:setCurCharge(curCharge)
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
  HorseSkillDoJump(m_horse, m_JumpHeight)
  m_horse:setCurCharge(-1)
  m_chargeProgress = 0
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
