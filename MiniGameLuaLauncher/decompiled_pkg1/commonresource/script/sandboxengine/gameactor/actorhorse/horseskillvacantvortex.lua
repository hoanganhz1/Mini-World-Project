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
local m_enterActorObjid = 0
local m_moveFace
local m_chargeTime = 2.5
local m_minCostEnergy = 4
local m_maxCostEnergy = 20
local m_prePos
local m_moveTick = 0
local m_vortexEndAnimTick = 0
local m_preEndCharge = false
local m_vortexMoveSpeed = 40

local function getCostEnergy(curCharge)
  return curCharge / MAX_HORSE_CHARGE * m_maxCostEnergy
end

local function stopEnterActorMove()
  local enterActor = CurWorld:getActorMgr():findActorByWID(m_enterActorObjid)
  if enterActor and enterActor:getLocoMotion() then
    ActorComponentCallModule(enterActor, "ClientActorFuncWrapper", "setCanMove", false)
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
  if LuaConstants:get().vacantVortex_MoveSpeed then
    m_vortexMoveSpeed = LuaConstants:get().vacantVortex_MoveSpeed
  end
  if LuaConstants:get().vacantVortex_maxCostEnergy then
    m_maxCostEnergy = LuaConstants:get().vacantVortex_maxCostEnergy
  end
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

function script.Event.OnMoveLocoMotionEntityWithHeading(context)
  local strafing = context:GetParamData().strafing
  local forward = context:GetParamData().forward
  if m_horse:isInCharge() then
    return true
  end
  return false
end

function script.Event.OnTick()
  if m_horse:getWorld():isRemoteMode() == false then
    m_prePos, m_moveTick = moveCostVacantEnergyTick(m_horse, m_prePos, m_moveTick)
  end
  local curCharge = m_horse:getCurCharge()
  if not m_preEndCharge and 0 <= curCharge then
    m_chargeDelta = m_chargeDelta + MAX_HORSE_CHARGE / (m_chargeTime * 20)
    curCharge = m_chargeDelta
    if curCharge >= MAX_HORSE_CHARGE then
      curCharge = MAX_HORSE_CHARGE
      m_chargeDelta = MAX_HORSE_CHARGE
    end
    m_horse:setCurCharge(curCharge)
    if not m_horse:getBody():hasAnimPlaying(SEQ_VACANTVORTEX_CREATE) then
      m_horse:playAnim(SEQ_VACANTVORTEX_CREATE)
    end
    if getCostEnergy(curCharge) >= m_minCostEnergy and getCostEnergy(curCharge) < m_maxCostEnergy then
      if m_enterActorObjid == 0 and m_horse:getWorld():isRemoteMode() == false then
        m_enterActorObjid, m_moveFace = VacantVortexStartMove(m_horse, m_moveFace, m_enterActorObjid, m_vortexMoveSpeed)
      end
      if m_enterActorObjid ~= 0 then
        m_enterActorObjid, m_moveFace = VacantVortexStartMove(m_horse, m_moveFace, m_enterActorObjid, m_vortexMoveSpeed)
      end
    else
      stopEnterActorMove()
    end
  end
  m_horse:RefreshRiddenActor()
  if m_preEndCharge and m_horse:getWorld():isRemoteMode() == false and m_enterActorObjid ~= 0 then
    local animEnd = false
    animEnd, m_vortexEndAnimTick = VacantVortexEndAnimTick(m_horse, m_vortexEndAnimTick, m_enterActorObjid)
    stopEnterActorMove()
    if animEnd then
      local costEnergy = math.max(m_minCostEnergy, getCostEnergy(m_chargeDelta))
      local cur = ActorComponentCallModule(m_horse, "VacantComponent", "getCurVacantEnergy") or 0
      ActorComponentCallModule(m_horse, "VacantComponent", "setCurVacantEnergy", cur - costEnergy)
      VacantVortexEndMove(m_horse, m_enterActorObjid)
      m_enterActorObjid = 0
      m_moveFace = nil
      m_preEndCharge = false
      m_vortexEndAnimTick = 0
    end
  end
  return true
end

function script.Event.OnStartCharge(context)
  if m_horse:getLocoMotion():onGround() == false then
    return
  end
  if m_preEndCharge then
    return
  end
  m_horse:setCurCharge(0)
  m_chargeDelta = 0
  ActorComponentCallModule(m_horse, "SoundComponent", "stopSoundByTrigger", "ent.3415.tuanzi_suck")
  ActorComponentCallModule(m_horse, "SoundComponent", "playSoundByTrigger", "ent.3415.tuanzi_suck", 1, 1, false)
  m_enterActorObjid = 0
  return true
end

function script.Event.OnEndCharge(context)
  ActorComponentCallModule(m_horse, "SoundComponent", "stopSoundByTrigger", "ent.3415.tuanzi_suck")
  local m_LocoMotion = m_horse:getLocoMotion()
  local curCharge = m_horse:getCurCharge()
  local m_Def = m_horse:getDef()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion then
    if 66 < curCharge and m_horse:getSkillCD(0) <= 0 then
      m_cdMaxIsShow = false
      m_horse:setSkillCD(0, m_skillvals[2])
      m_horse:syncSkillCD2Client(0, m_horse:getSkillCD(0))
    end
    if m_enterActorObjid ~= 0 then
      m_preEndCharge = true
    else
      if m_horse:getBody():hasAnimPlaying(SEQ_VACANTVORTEX_CREATE) then
        m_horse:playAnim(SEQ_STAND)
      end
      m_horse:setCurCharge(-1)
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
