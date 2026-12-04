local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 92
local m_skillvals
local GAME_TICK_TIME = 0.05
local m_ChargePeakTicks = 0
local BLOCK_SIZE = 100
local m_def
local m_cdMaxIsShow = false
local m_JumpHeight = 0
local m_buffMaxNum = 3

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  m_cdMaxIsShow = false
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
  local m_Body = m_horse:getBody()
  if m_horse:getWorld() and m_Body and 0 >= m_horse:getSkillCD(0) and not m_cdMaxIsShow then
    m_cdMaxIsShow = true
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Circle92")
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
  local m_LocoMotion = m_horse:getLocoMotion()
  local curCharge = m_horse:getCurCharge()
  local m_Def = m_horse:getDef()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion and 66 < curCharge and m_horse:getSkillCD(0) <= 0 then
    m_cdMaxIsShow = false
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Circle92")
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Note92")
    if m_horse.m_Def then
      ActorComponentCallModule(m_horse, "SoundComponent", "playSound", m_horse.m_Def.AttackSound, 1, 1, 1)
    end
    local radius = m_skillvals[0] * BLOCK_SIZE
    local height = m_skillvals[1] * BLOCK_SIZE
    local actors = HorseSkillGetCircularActors(m_horse, radius, height)
    local targetActors = {}
    local enemyActors = {}
    local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
    for i, pActor in ipairs(actors) do
      if not pActor:isDead() and not pActor:needClear() then
        if HorseSkillIsSameTeam(player, pActor) then
          targetActors[#targetActors + 1] = pActor
        elseif pActor:getObjType() == OBJ_TYPE_MONSTER then
          enemyActors[#enemyActors + 1] = pActor
        end
      end
    end
    HorseSkillSortByHp(targetActors, true)
    for i, pActor in ipairs(targetActors) do
      if i > m_buffMaxNum then
        break
      end
      local buffid = math.floor(m_skillvals[3] / 1000)
      local lv = math.floor(m_skillvals[3] - buffid * 1000)
      local living = tolua.cast(pActor, "ActorLiving")
      if living then
        living:getLivingAttrib():addBuff(buffid, lv)
      end
    end
    HorseSkillSortByHp(enemyActors, true)
    for i, pActor in ipairs(enemyActors) do
      if i > m_buffMaxNum then
        break
      end
      local buffid = math.floor(m_skillvals[4] / 1000)
      local lv = math.floor(m_skillvals[4] - buffid * 1000)
      local living = tolua.cast(pActor, "ActorLiving")
      if living then
        living:getLivingAttrib():addBuff(buffid, lv)
      end
    end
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
  return SEQ_STAND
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
