local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 188
local m_skillvals
local m_ChargePeakTicks = 0
local m_needCharge = 0.6666666666666666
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
  return true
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
  if m_horse:getWorld() and m_Body and 0 >= m_horse:getSkillCD(1) and not m_cdMaxIsShow then
    m_cdMaxIsShow = true
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "light188")
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnStartCharge(context)
  m_horse:setCurCharge(0)
  m_ChargePeakTicks = 0
  return true
end

function script.Event.OnEndCharge(context)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion then
    local t = m_horse:getChargeProgress()
    if t >= m_needCharge and m_horse:getSkillCD(1) <= 0 then
      m_cdMaxIsShow = false
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "light188")
      local pos = m_horse:getPosition()
      m_horse:getWorld():getEffectMgr():playParticleEffectAsync("particles/leaf188.ent", pos.x, pos.y + 30, pos.z, 200, m_LocoMotion.m_RotateYaw, 0, true, 0)
      local radius = m_skillvals[0] * BLOCK_SIZE
      local height = m_skillvals[1] * BLOCK_SIZE
      local actors = HorseSkillGetCircularActors(m_horse, radius, height)
      local enemyActors = {}
      local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
      for i, pActor in ipairs(actors) do
        if not pActor:isDead() and not pActor:needClear() and pActor:getObjType() == OBJ_TYPE_MONSTER and not HorseSkillIsHorse(pActor) then
          enemyActors[#enemyActors + 1] = pActor
        end
      end
      HorseSkillSortByHp(enemyActors, true)
      for i, pActor in ipairs(enemyActors) do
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
      m_horse:setSkillCD(1, m_skillvals[2])
      m_horse:syncSkillCD2Client(1, m_horse:getSkillCD(1))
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
