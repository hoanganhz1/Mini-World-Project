local MAX_HORSE_CHARGE = 80
local m_def, m_horse
local m_skillId = 172
local m_skillvals
local m_needCharge = 0.6666666666666666
local m_ChargePeakTicks = 0
local m_tItemList
local m_cdMaxIsShow = false
local m_JumpHeight = 0
local m_AttackSound, m_LocoMotion

local function IsInWater()
  if m_LocoMotion then
    local cx, cy, cz = CoordDivBlock(m_LocoMotion.m_Position.x, m_LocoMotion.m_Position.y, m_LocoMotion.m_Position.z)
    local groundBlockY = 0
    local isWater = false
    for i = cy, 0, -1 do
      local id = CurWorld:getBlockID(cx, i, cz)
      if id == BLOCK_STILL_WATER or id == BLOCK_FLOW_WATER then
        return true
      end
    end
  end
  return false
end

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  m_LocoMotion = m_horse:getLocoMotion()
  if m_skillvals == nil then
    m_skillvals = DefMgr:getHorseAbilityDef(m_skillId).Effect or {}
    m_tItemList = {}
    local item, itemnum = 0, 0
    for i = 0, 5 do
      item = math.floor(m_skillvals[i] / 1)
      itemnum = math.floor((m_skillvals[i] - item) * 10 + 0.5)
      if item and 0 < item and itemnum and 0 < itemnum then
        table.insert(m_tItemList, {id = item, num = itemnum})
      end
    end
    m_cdMaxIsShow = false
  end
  if m_def then
    local minJumpHeight = m_def.MinJumpHeight
    local maxJumpHeight = m_def.MaxJumpHeight
    math.randomseed(os.time())
    m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
    m_AttackSound = "ent.4610.attack1"
  end
  return true
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

function script.Event.OnTick(context)
  local curCharge = m_horse:getCurCharge()
  m_LocoMotion = m_horse:getLocoMotion()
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
  if not IsInWater() and m_cdMaxIsShow then
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Cake172")
    m_cdMaxIsShow = false
  elseif 0 >= m_horse:getSkillCD(0) and not m_cdMaxIsShow and IsInWater() then
    m_cdMaxIsShow = true
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Cake172")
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
  if m_horse:getWorld() and not m_horse:getWorld():isRemoteMode() then
    if IsInWater() then
      m_horse:playLoopSound(-1, "")
      local t = m_horse:getChargeProgress()
      if t >= m_needCharge and m_horse:getSkillCD(0) <= 0 then
        if IsInWater() then
          ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Cake172")
          ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Throw172")
        end
        
        local function ItemRandom(n, m)
          math.randomseed(os.clock() * math.random(1000000, 90000000) + math.random(1000000, 90000000))
          return math.random(n, m)
        end
        
        if m_tItemList and next(m_tItemList) then
          local index = ItemRandom(1, #m_tItemList)
          if m_tItemList[index] then
            ActorComponentCallModule(m_horse, "DropItemComponent", "dropItem", m_tItemList[index].id or 0, m_tItemList[index].num or 0)
            ActorComponentCallModule(m_horse, "SoundComponent", "playSound", "ent.4649.attack1", 1, 1)
          end
        end
        m_cdMaxIsShow = false
        m_horse:setSkillCD(0, m_skillvals[6])
        m_horse:syncSkillCD2Client(0, m_horse:getSkillCD(0))
      end
    else
      HorseSkillDoJump(m_horse, m_JumpHeight)
    end
  end
  m_horse:setCurCharge(-1)
  return true
end
