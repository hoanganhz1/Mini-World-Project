local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 155
local m_skillvals, m_def
local m_JumpHeight = 0
local m_canCrack = false
local m_LocoMotion
local m_fSkillCD = 0
local m_CrackDelayTime = 0

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect
  m_def = m_horse:getHorseDef()
  local minJumpHeight = m_def.MinJumpHeight
  local maxJumpHeight = m_def.MaxJumpHeight
  math.randomseed(os.time())
  m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
  m_LocoMotion = m_horse:getLocoMotion()
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

local function doFloatage()
  if m_horse == nil then
    return false
  end
  local riddenby = m_horse:getRiddenByActor()
  if riddenby then
    local locomove = riddenby:getLocoMotion()
    local locomove = tolua.cast(locomove, "LivingLocoMotion")
    if locomove then
      m_LocoMotion.m_Motion.y = -50
    end
  end
  m_LocoMotion:doMoveStep(m_LocoMotion.m_Motion)
end

function script.Event.OnTick(context)
  if 0 < m_fSkillCD then
    m_fSkillCD = m_fSkillCD - 0.05
  end
  local locaMotion = m_horse:getLocoMotion()
  if m_canCrack and locaMotion:onGround() then
    m_CrackDelayTime = m_CrackDelayTime + 1
    if m_canCrack and 5 <= m_CrackDelayTime then
      m_CrackDelayTime = 0
      m_canCrack = false
    end
    if not m_canCrack then
      if not CheckPlayerActionState(ENABLE_DESTROYBLOCK) or RentPermitsMgr:GetPermitValue(AccountManager:getUin(), CS_PERMIT_DESTROY_BLOCK) ~= 1 then
        local uin = m_horse:getAccountBindId()
        if CurMainPlayer and CurMainPlayer:getUin() == uin then
          ShowGameTipsWithoutFilter(GetS(14003), 3)
        end
        ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Fly155")
        return
      end
      local postemp = locaMotion:getPosition()
      local x, y, z
      x, y, z = CoordDivBlock(postemp.x, postemp.y, postemp.z)
      y = y - 1
      local retblocks = {
        {
          x + 1,
          y,
          z + 1
        },
        {
          x + 1,
          y,
          z - 1
        },
        {
          x + 1,
          y,
          z
        },
        {
          x - 1,
          y,
          z
        },
        {
          x - 1,
          y,
          z + 1
        },
        {
          x - 1,
          y,
          z - 1
        },
        {
          x,
          y,
          z - 1
        },
        {
          x,
          y,
          z + 1
        },
        {
          x,
          y,
          z
        }
      }
      for key, value in pairs(retblocks) do
        local workPos = WCoord()
        workPos.x = value[1]
        workPos.y = value[2]
        workPos.z = value[3]
        CurWorld:destroyBlock(workPos.x, workPos.y, workPos.z, true)
      end
      ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Fly156")
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Fly155")
    end
  end
  m_horse:RefreshRiddenActor()
  return true
end

function script.Event.OnStartCharge(context)
  if m_fSkillCD <= 0 and not m_LocoMotion:onGround() then
    m_fSkillCD = m_skillvals[0]
    doFloatage()
    m_canCrack = true
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Fly155")
    if not m_horse:getWorld():isRemoteMode() then
    end
  end
  return true
end

function script.Event.OnEndCharge(context)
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

function script.Event.OnGetFallHurtRate(context)
  return 0.2
end

function script.Event.OnPlayWalkOnLiquidEffect(context)
  local isWater = context:GetParamData().iswater
  return true
end

function script.Event.OnCanWalkOnLiquid(context)
  local isWater = context:GetParamData().iswater
  return 0
end
