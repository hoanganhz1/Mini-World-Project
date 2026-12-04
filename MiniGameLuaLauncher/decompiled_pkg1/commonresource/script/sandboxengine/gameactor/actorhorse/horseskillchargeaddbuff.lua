local MAX_HORSE_CHARGE = 80
local m_horse
local m_skillId = 120
local m_skillvals
local GAME_TICK_TIME = 0.05
local m_ChargePeakTicks = 0
local BLOCK_SIZE = 100
local m_def
local m_JumpHeight = 0
local m_cdMaxIsShow = false
local MAX_RIDDEN_NUM = 4
local m_bIsShowingChargeEffect = false

local function getSkillId(defId)
  if defId == 4592 then
    return 128
  elseif defId == 4680 then
    return 196
  elseif defId == 4684 then
    return 200
  end
  return 120
end

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_def = m_horse:getHorseDef()
  m_skillId = getSkillId(m_def.ID)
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
  m_horse:RefreshRiddenActor()
  if m_skillId == 120 and m_horse:getCurCharge() <= 0 and m_bIsShowingChargeEffect then
    m_bIsShowingChargeEffect = false
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Magic119")
  end
  local m_Body = m_horse:getBody()
  if m_horse:getWorld() and m_Body and m_Body:isLoaded() and 0 >= m_horse:getSkillCD(0) and not m_cdMaxIsShow then
    m_cdMaxIsShow = true
    if m_skillId == 120 then
      ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Crystal119")
    elseif m_skillId == 128 then
      ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Duck128")
    elseif m_skillId == 200 then
      ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "light200")
    end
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
  if m_skillId == 120 and not m_horse:getWorld():isRemoteMode() and 0 >= m_horse:getSkillCD(0) then
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Magic119")
    m_bIsShowingChargeEffect = true
  end
  return true
end

local function isEffectiveOnPlayer(buffData)
  local t_buff = {
    [1007001] = true
  }
  return t_buff[buffData]
end

local function GetBuffData()
  local t_BuffList = {}
  local totalWeight = 0
  if m_skillId == 120 then
    for i = 1, 6 do
      local srcData = m_skillvals[i]
      if not srcData or srcData == 0 then
        break
      end
      local buffID = math.floor(srcData)
      local weight = totalWeight + (srcData - buffID) * 1000
      totalWeight = weight
      table.insert(t_BuffList, {buffID = buffID, weight = weight})
    end
  end
  if 0 < #t_BuffList then
    local val = math.random(totalWeight)
    for i = 1, #t_BuffList do
      if val <= t_BuffList[i].weight then
        return t_BuffList[i].buffID
      end
    end
  end
  return nil
end

local function AddBuffToPlayer(buffid, lv)
  for i = 1, MAX_RIDDEN_NUM do
    local player = tolua.cast(m_horse:getRiddenByActor(i - 1), "ClientPlayer")
    if player then
      player:getLivingAttrib():addBuff(buffid, lv)
    end
  end
end

local function doSkillSleep()
  local radius = m_skillvals[0] * BLOCK_SIZE
  local height = m_skillvals[1] * BLOCK_SIZE
  local actors = HorseSkillGetCircularActors(m_horse, radius, height)
  local enemyActors = {}
  local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
  for i, pActor in ipairs(actors) do
    if not pActor:isDead() and not pActor:needClear() and not HorseSkillIsSameTeam(player, pActor) and pActor:getObjType() == OBJ_TYPE_MONSTER then
      table.insert(enemyActors, pActor)
    end
  end
  local buffid, lv
  if m_skillId == 200 then
    HorseSkillSortByHp(enemyActors, true)
    buffid = math.floor(m_skillvals[3] / 1000)
    lv = math.floor(m_skillvals[3] - buffid * 1000)
  else
    buffid = math.floor(m_skillvals[2] / 1000)
    lv = math.floor(m_skillvals[2] - buffid * 1000)
  end
  for i = 1, 3 do
    local maxNum = #enemyActors
    if maxNum <= 0 then
      break
    end
    local index = math.random(1, maxNum)
    local actor = enemyActors[index]
    local living = tolua.cast(actor, "ActorLiving")
    if living then
      living:getLivingAttrib():addBuff(buffid, lv)
    end
    table.remove(enemyActors, index)
  end
end

local function AddBuffToHorse()
  local buffid = math.floor(m_skillvals[0] / 1000)
  if m_horse:getLivingAttrib():hasBuff(buffid) then
    return
  end
  local lvBuff = math.floor(m_skillvals[0] - buffid * 1000)
  m_horse:getLivingAttrib():addBuff(buffid, lvBuff)
end

function script.Event.OnEndCharge(context)
  local curCharge = m_horse:getCurCharge()
  if not m_horse:getWorld():isRemoteMode() then
    if m_skillId == 120 then
      m_bIsShowingChargeEffect = false
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Magic119")
    end
    if 66 < curCharge and m_horse:getSkillCD(0) <= 0 then
      if m_skillId == 120 then
        ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Crystal119")
        ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Light119")
        local monsterDef = m_horse:getDef()
        if monsterDef and monsterDef.AttackSound then
          ActorComponentCallModule(m_horse, "SoundComponent", "playSound", monsterDef.AttackSound, 1, 1)
        end
        m_cdMaxIsShow = false
        local buffData = GetBuffData()
        local buffid = math.floor(buffData / 1000)
        local lv = math.floor(buffData - buffid * 1000)
        if isEffectiveOnPlayer(buffData) then
          AddBuffToPlayer(buffid, lv)
        else
          m_horse:getLivingAttrib():addBuff(buffid, lv)
        end
        m_horse:setSkillCD(0, m_skillvals[0])
        m_horse:syncSkillCD2Client(0, m_skillvals[0])
      elseif m_skillId == 128 then
        ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Duck128")
        m_cdMaxIsShow = false
        doSkillSleep()
        m_horse:setSkillCD(0, m_skillvals[3])
        m_horse:syncSkillCD2Client(0, m_skillvals[3])
      elseif m_skillId == 196 then
        ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "water196")
        m_cdMaxIsShow = false
        AddBuffToHorse()
        m_horse:setSkillCD(0, m_skillvals[1])
        m_horse:syncSkillCD2Client(0, m_skillvals[1])
      elseif m_skillId == 200 then
        m_cdMaxIsShow = false
        ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "light200")
        ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "star200")
        m_cdMaxIsShow = false
        doSkillSleep()
        m_horse:setSkillCD(0, m_skillvals[2])
        m_horse:syncSkillCD2Client(0, m_skillvals[2])
      end
    end
  elseif 66 < curCharge and m_horse:getSkillCD(0) <= 0 then
    m_cdMaxIsShow = false
    if m_skillId == 196 then
      m_horse:setSkillCD(0, m_skillvals[1])
    elseif m_skillId == 200 then
      m_horse:syncSkillCD2Client(0, m_skillvals[1])
    else
      m_horse:setSkillCD(0, m_skillvals[3])
    end
  end
  HorseSkillDoJump(m_horse, m_JumpHeight)
  m_horse:setCurCharge(-1)
  return true
end

function script.Event.OnUpdateRiddenBodyAnim(context)
  local actor = context:GetParamData().actor
  if not actor then
    return -1
  end
  local index = m_horse:findRiddenIndex(actor)
  print("kgq OnUpdateRiddenBodyAnim index", index)
  if index == 1 then
    return SEQ_STAND
  end
  return -1
end
