local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 178
local m_skillvals
local m_ChargePeakTicks = 0
local m_def
local m_JumpHeight = 0
local m_cdMaxIsShow = false

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  local minJumpHeight = m_def.MinJumpHeight
  local maxJumpHeight = m_def.MaxJumpHeight
  math.randomseed(os.time())
  m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
  m_cdMaxIsShow = false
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
  if m_horse:getWorld() and m_Body and m_Body:isLoaded() and 0 >= m_horse:getSkillCD(0) and not m_cdMaxIsShow then
    m_cdMaxIsShow = true
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "SleepBear178")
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

local function AddBuffToPlayer(buffid, lv)
  local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
  if player then
    player:getLivingAttrib():addBuff(buffid, lv)
  end
end

function script.Event.OnEndCharge(context)
  local curCharge = m_horse:getCurCharge()
  if 66 < curCharge and m_horse:getSkillCD(0) <= 0 then
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "SleepBear178")
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "MerryBear178")
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Shield178")
    m_cdMaxIsShow = false
    local buffid = math.floor(m_skillvals[0] / 1000)
    local lv = math.floor(m_skillvals[0] - buffid * 1000)
    AddBuffToPlayer(buffid, lv)
    m_horse:getLivingAttrib():addBuff(buffid, lv)
    m_horse:setSkillCD(0, m_skillvals[1])
  end
  if not m_horse:getWorld():isRemoteMode() then
    m_horse:syncSkillCD2Client(0, m_skillvals[1])
  end
  HorseSkillDoJump(m_horse, m_JumpHeight)
  m_horse:setCurCharge(-1)
  return true
end

function script.Event.OnUpdateRiddenBodyAnim(context)
  return -1
end
