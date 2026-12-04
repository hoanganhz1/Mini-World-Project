local MAX_HORSE_CHARGE = 80
local m_def, m_horse
local m_skillId1 = 174
local m_skillId2 = 175
local m_skillvals1, m_skillvals2
local m_needCharge = 0.6666666666666666
local m_ChargePeakTicks = 0
local m_tItemList
local m_cdMaxIsShow = false
local m_JumpHeight = 0
local m_AttackSound, m_ActorIdList, m_spawnObjid, m_monsterObjid, m_function

function script.Event.OnInit(context)
  m_horse = context:GetParamData().horse
  m_skillvals1 = DefMgr:getHorseAbilityDef(m_skillId1).Effect
  m_skillvals2 = DefMgr:getHorseAbilityDef(m_skillId2).Effect
  m_ActorIdList = {}
  for i = 0, 3 do
    local id = math.floor(m_skillvals2[i])
    table.insert(m_ActorIdList, id)
  end
  m_cdMaxIsShow = false
  m_def = m_horse:getHorseDef()
  local minJumpHeight = m_def.MinJumpHeight
  local maxJumpHeight = m_def.MaxJumpHeight
  math.randomseed(os.time())
  m_JumpHeight = math.random(minJumpHeight, maxJumpHeight)
  if CurMainPlayer and CurMainPlayer:getUin() == m_horse:getAccountBindId() then
    local buffid = math.floor(m_skillvals1[0] / 1000)
    local lv = math.floor(m_skillvals1[0] - buffid * 1000)
    CurMainPlayer:getLivingAttrib():addBuff(buffid, lv)
  end
  return true
end

function script.Event.OnUpdate(context)
  local dtime = context:GetParamData().dtime
  return true
end

function script.Event.OnTick(context)
  local curCharge = m_horse:getCurCharge()
  local m_LocoMotion = m_horse:getLocoMotion()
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
  if 0 >= m_horse:getSkillCD(0) and not m_cdMaxIsShow then
    m_cdMaxIsShow = true
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "Mountain175")
  end
  if 0 >= m_horse:getSkillCD(1) then
    if m_spawnObjid and 0 < m_spawnObjid then
      local spawnActor = CurWorld:getActorMgr():findActorByWID(m_spawnObjid)
      if spawnActor then
        spawnActor:setNeedClear()
      end
    end
    m_spawnObjid = nil
  end
  local buffid = math.floor(m_skillvals1[0] / 1000)
  local lv = math.floor(m_skillvals1[0] - buffid * 1000)
  if CurMainPlayer and CurMainPlayer:getUin() == m_horse:getAccountBindId() and not CurMainPlayer:getLivingAttrib():hasBuff(buffid) then
    CurMainPlayer:getLivingAttrib():addBuff(buffid, lv)
  end
  local actorMgr = CurWorld:getActorMgr()
  if m_monsterObjid and 0 < m_monsterObjid then
    local monsterActor = actorMgr:findActorByWID(m_monsterObjid)
    if not monsterActor or monsterActor:isDead() then
      if m_spawnObjid then
        local spawnActor = actorMgr:findActorByWID(m_spawnObjid)
        if spawnActor then
          ActorComponentCallModule(spawnActor, "EffectComponent", "stopBodyEffectByName", "Ques175")
          ActorComponentCallModule(spawnActor, "EffectComponent", "stopBodyEffectByName", "Excla175")
        end
      end
      m_monsterObjid = nil
    end
  end
  if m_spawnObjid then
    local spawnActor = actorMgr:findActorByWID(m_spawnObjid)
    if spawnActor then
      local target = ActorComponentCallModule(spawnActor, "ToAttackTargetComponent", "getTarget")
      if not target then
        local enemyActor, monsterObjid = FindTarget(m_spawnObjid)
        if enemyActor then
        end
      end
    else
      m_spawnObjid = nil
    end
  end
  m_horse:checkBindPlayer(false)
  m_horse:RefreshRiddenActor()
  return false
end

function script.Event.OnStartCharge(context)
  m_horse:setCurCharge(0)
  m_ChargePeakTicks = 0
  return true
end

function FindTarget(spawnObjid)
  if not spawnObjid or spawnObjid < 0 then
    return
  end
  local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
  player = player or CurMainPlayer
  if not player then
    return
  end
  local m_LocoMotion = player:getLocoMotion()
  local pos = m_horse:getPosition()
  local spawnActor = CurWorld:getActorMgr():findActorByWID(spawnObjid)
  if not spawnActor then
    return
  end
  local radius = m_skillvals2[4] * BLOCK_SIZE
  local height = 3 * BLOCK_SIZE
  local actors = HorseSkillGetCircularActors(spawnActor, radius, height)
  local enemyActors = {}
  for i, pActor in pairs(actors) do
    if not pActor:isDead() and not pActor:needClear() then
      local objid = pActor:getObjId()
      local defid = pActor:getDefID()
      local def = DefMgr:getMonsterDef(defid)
      if def and def.Type and not HorseSkillIsSameTeam(player, pActor) and not HorseSkillIsHorse(pActor) and def.Type == 0 and spawnObjid ~= pActor:getObjId() then
        enemyActors[#enemyActors + 1] = pActor
      end
    end
  end
  local monsterObjid = -1
  local enemyActor
  if 0 < #enemyActors then
    if #enemyActors == 1 then
      enemyActor = enemyActors[1]
    else
      local actorsPos = {}
      for i, actor in pairs(enemyActors) do
        local dp = (spawnActor:getPosition() - actor:getPosition()):toVector3()
        actorsPos[i] = {
          length = dp:LengthSqr(),
          actor = actor
        }
      end
      table.sort(actorsPos, function(a, b)
        return a.length < b.length
      end)
      enemyActor = actorsPos[1].actor
    end
    monsterObjid = enemyActor:getObjId()
    m_monsterObjid = monsterObjid
    ActorComponentCallModule(spawnActor, "ToAttackTargetComponent", "setTarget", enemyActor)
  end
  if monsterObjid == -1 then
    ActorComponentCallModule(spawnActor, "EffectComponent", "playBodyEffectByName", "Ques175")
    ActorComponentCallModule(spawnActor, "EffectComponent", "stopBodyEffectByName", "Excla175")
  else
    ActorComponentCallModule(spawnActor, "EffectComponent", "playBodyEffectByName", "Excla175")
    ActorComponentCallModule(spawnActor, "EffectComponent", "stopBodyEffectByName", "Ques175")
  end
  return enemyActor, monsterObjid
end

function GenerateActor()
  local pos = m_horse:getPosition()
  
  local function ItemRandom(n, m)
    math.randomseed(os.clock() * math.random(1000000, 90000000) + math.random(1000000, 90000000))
    return math.random(n, m)
  end
  
  local index = ItemRandom(1, #m_ActorIdList)
  local spawnActor = CurWorld:getActorMgr():spawnMonsterEx(pos.x + 3 * BLOCK_SIZE, pos.y, pos.z, m_ActorIdList[index])
  spawnActor:SetNeedSaveInChunk(false)
  if not spawnActor then
    return
  end
  local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
  spawnActor:setTamedOwnerUin(player:getUin())
  local spawnObjid = spawnActor:getObjId()
  spawnActor:setIsUseAILua(false)
  spawnActor:addAiTaskAtk(10, 0, true, 1)
  spawnActor:addAiTaskPetFollowOwner(9, 1.8, 700)
  spawnActor:addAiTaskPetWander(9, 1)
  FindTarget(spawnObjid)
  return spawnObjid
end

function script.Event.OnEndCharge(context)
  if m_horse:getWorld() and not m_horse:getWorld():isRemoteMode() then
    local t = m_horse:getChargeProgress()
    if t >= m_needCharge and m_horse:getSkillCD(0) <= 0 then
      ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "Mountain175")
      m_spawnObjid = GenerateActor()
      m_cdMaxIsShow = false
      m_horse:setSkillCD(0, m_skillvals2[6])
      m_horse:setSkillCD(1, m_skillvals2[5])
      m_horse:syncSkillCD2Client(0, m_horse:getSkillCD(0))
      m_horse:syncSkillCD2Client(1, m_horse:getSkillCD(1))
    else
      HorseSkillDoJump(m_horse, m_JumpHeight)
    end
  end
  m_horse:setCurCharge(-1)
  return true
end

function script.Event.OnDestroy(context)
  if CurMainPlayer then
    local buffid = math.floor(m_skillvals1[0] / 1000)
    CurMainPlayer:getLivingAttrib():removeBuff(buffid)
  end
  if m_spawnObjid and 0 < m_spawnObjid and CurWorld then
    local spawnActor = CurWorld:getActorMgr():findActorByWID(m_spawnObjid)
    if spawnActor then
      spawnActor:setNeedClear()
    end
    m_spawnObjid = nil
  end
  if m_function then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "ENTER_WORLD", m_function)
    m_function = nil
  end
end

function script.Event.OnCheckBindPlayer(context)
  return false
end
