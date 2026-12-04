local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 117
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
  m_horse:setCurCharge(-1)
  return true
end

local function AddBuffToRangeActors()
  local m_LocoMotion = m_horse:getLocoMotion()
  local pWorld = m_horse:getWorld()
  if pWorld and pWorld:isRemoteMode() == false and m_LocoMotion then
    local cd = m_horse:getSkillCD(0)
    print("AddBuffToRangeActors cd:", cd)
    if cd <= 0 then
      local BuffMaxNum = 3
      m_cdMaxIsShow = false
      if m_horse.m_Def then
        ActorComponentCallModule(m_horse, "SoundComponent", "playSound", m_horse.m_Def.AttackSound2, 1, 1, 1)
      end
      local radius = m_skillvals[3] * BLOCK_SIZE
      local height = m_skillvals[4] * BLOCK_SIZE
      local centerPos = HorseSkillCalcDirectionToPos(m_horse:getPosition(), Yaw2FowardDir(m_LocoMotion.m_RotateYaw), BLOCK_SIZE * m_skillvals[2])
      pWorld:getEffectMgr():playParticleEffectAsync("particles/Mountain117.ent", centerPos.x, centerPos.y, centerPos.z, 200, 0, 0, true, 0)
      local actors = HorseSkillGetCircularActors(m_horse, radius, height, centerPos)
      local targetActors = {}
      local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
      for i, pActor in ipairs(actors) do
        if not pActor:isDead() and not pActor:needClear() and not HorseSkillIsSameTeam(player, pActor) and pActor:getObjType() == OBJ_TYPE_MONSTER then
          targetActors[#targetActors + 1] = pActor
        end
      end
      HorseSkillSortByHp(targetActors, true)
      for i, pActor in ipairs(targetActors) do
        if BuffMaxNum < i then
          break
        end
        local buffid = math.floor(m_skillvals[1] / 1000)
        local lv = math.floor(m_skillvals[1] - buffid * 1000)
        local living = tolua.cast(pActor, "ActorLiving")
        if living then
          living:getLivingAttrib():addBuff(buffid, lv)
        end
      end
      m_horse:setSkillCD(0, m_skillvals[0])
      m_horse:syncSkillCD2Client(0, m_horse:getSkillCD(0))
    end
  end
end

function script.Event.OnUseSkill(context)
  if m_skillId == 117 then
    AddBuffToRangeActors()
  end
  return true
end

function script.Event.OnHorseMounted(context)
  OnActorHorseMounted(true)
end

function script.Event.OnHorseDismounted(context)
  OnActorHorseMounted(false)
end
