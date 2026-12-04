local config = {
  ["4509"] = {
    "BambooDragonFlyLv0",
    "BambooDragonFlyLv1"
  },
  ["4547"] = {
    "JieZouYaoBai"
  },
  ["4548"] = {
    "JuXingJiaDao"
  },
  ["4550"] = {"Fly"},
  ["4551"] = {
    "Fly",
    "WalkOnWater"
  },
  ["4553"] = {"Fly"},
  ["4554"] = {
    "Fly",
    "MiZuiHuanXiang"
  },
  ["4556"] = {
    "UsePlayEffect"
  },
  ["4561"] = {
    "DiHuangJuAttack"
  },
  ["4562"] = {
    "DiHuangJuAttack",
    "DiHuangJuFly"
  },
  ["4565"] = {"HuYue"},
  ["4566"] = {
    "HuYue",
    "HuXiaoShanLin"
  },
  ["4573"] = {"Fly"},
  ["4574"] = {"Fly", "TianYou"},
  ["4580"] = {"BeAttack"},
  ["4581"] = {
    "BeAttack",
    "QianLiJiangShan"
  },
  ["4585"] = {
    "ChargeAddBuff"
  },
  ["4587"] = {"Fly"},
  ["4588"] = {
    "Fly",
    "RideAddBuff"
  },
  ["4591"] = {
    "WalkOnWater"
  },
  ["4592"] = {
    "WalkOnWater",
    "ChargeAddBuff"
  },
  ["4595"] = {"Agility"},
  ["4596"] = {"Agility", "QianHuan"},
  ["4603"] = {
    "StepOnDuststorm"
  },
  ["4607"] = {"Hover"},
  ["4608"] = {"Hover", "NightSig"},
  ["4611"] = {
    "WalkOnWater"
  },
  ["4612"] = {
    "WalkOnWater",
    "DaGao"
  },
  ["4615"] = {"Fly"},
  ["4616"] = {"Fly"},
  ["4618"] = {"Effects"},
  ["4619"] = {"Sprint"},
  ["4624"] = {"Pilot"},
  ["4625"] = {"Pilot", "Thorns"},
  ["4628"] = {"RabbitLeap"},
  ["4629"] = {
    "RabbitLeap",
    "RabbitCrack"
  },
  ["4633"] = {"Fly"},
  ["4634"] = {"Fly", "PinkSpace"},
  ["4636"] = {
    "FreezingField"
  },
  ["4637"] = {
    "FreezingField",
    "AbsoluteZero"
  },
  ["4646"] = {
    "Teleportation"
  },
  ["4648"] = {"GuluEnergy", "GuluPilot"},
  ["4650"] = {
    "WalkOnWater",
    "Fishing"
  },
  ["4654"] = {"Cloudsea"},
  ["4656"] = {
    "DearHoneyStrong",
    "DearHoneyColdResist"
  },
  ["4665"] = {
    "MusicBoxMoon"
  },
  ["4666"] = {
    "MusicBoxMoon",
    "MusicBoxStar"
  },
  ["4669"] = {
    "ForestBlessings"
  },
  ["4670"] = {
    "ForestBlessings",
    "NaturalResonances"
  },
  ["3245"] = {
    "VacantVortex"
  },
  ["3247"] = {"DoubleJump"},
  ["3262"] = {
    "WowoBeastRush"
  },
  ["4673"] = {
    "ConchShield"
  },
  ["4674"] = {
    "ConchShield",
    "ConchAnger"
  },
  ["4679"] = {
    "ClickAddBuff"
  },
  ["4680"] = {
    "ClickAddBuff",
    "ChargeAddBuff"
  },
  ["4683"] = {
    "ClickAddBuff"
  },
  ["4684"] = {
    "ClickAddBuff",
    "ChargeAddBuff"
  }
}
HorseSkill_Config = {}

function HorseSkillManagerGetConfig(horse)
  if horse == nil then
    return false
  end
  if horse.getHorseDef == nil then
    return
  end
  local id = tostring(horse:getHorseDef().ID or 0)
  if config[id] then
    for _, y in pairs(config[id]) do
      local path = "sandboxengine/gameactor/actorhorse/HorseSkill" .. y .. ".lua"
      horse:setSkillScript(path)
    end
    return true
  end
  return false
end

function HorseSkillDoJump(m_horse, m_JumpHeight)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion and m_LocoMotion:getOnGround() then
    local t = m_horse:getChargeProgress()
    m_LocoMotion.m_Motion.y = (m_JumpHeight - 40) * t + 40
    local fdir = Yaw2FowardDir(m_LocoMotion.m_RotateYaw)
    local forwardspeed = 20
    m_LocoMotion.m_Motion.x = m_LocoMotion.m_Motion.x + fdir.x * forwardspeed * t
    m_LocoMotion.m_Motion.z = m_LocoMotion.m_Motion.z + fdir.z * forwardspeed * t
    m_horse:playAnim(SEQ_JUMP)
  end
end

function HorseSkillDoRush(m_horse, distance)
  local m_LocoMotion = m_horse:getLocoMotion()
  if m_horse:getWorld():isRemoteMode() == false and m_LocoMotion and m_LocoMotion:getOnGround() then
    local m_LocoMotion = m_horse:getLocoMotion()
    local oldpos = m_horse:getPosition()
    local box = CollideAABB()
    box.dim:setElement(m_LocoMotion.m_BoundSize, m_LocoMotion.m_BoundHeight, m_LocoMotion.m_BoundSize)
    local postemp = m_LocoMotion:getPosition()
    box.pos.x = postemp.x - box.dim.x / 2
    box.pos.y = postemp.y - m_LocoMotion.m_yOffset
    box.pos.z = postemp.z - box.dim.z / 2
    local dir = Yaw2FowardDir(m_LocoMotion.m_RotateYaw)
    local halfDis = distance / 2
    dir.x = dir.x * halfDis
    dir.y = dir.y * halfDis
    dir.z = dir.z * halfDis
    local mvec = WCoord(dir)
    local colnormal = Rainbow.Vector3f()
    local t = m_horse:getWorld():moveBox(box, mvec, colnormal)
    local realmove = mvec * t
    m_horse:setMotionChange(realmove:toVector3(), true)
  end
end

function HorseSkillGetCircularActors(m_horse, radius, height, offsetPos)
  local m_LocoMotion = m_horse:getLocoMotion()
  local box = CollideAABB()
  box.dim:setElement(m_LocoMotion.m_BoundSize, m_LocoMotion.m_BoundHeight, m_LocoMotion.m_BoundSize)
  local postemp = offsetPos or m_LocoMotion:getPosition()
  box.pos.x = postemp.x - box.dim.x / 2
  box.pos.y = postemp.y - m_LocoMotion.m_yOffset
  box.pos.z = postemp.z - box.dim.z / 2
  
  local function expand(x, y, z)
    box.pos.x = box.pos.x - x
    box.pos.y = box.pos.y - y
    box.pos.z = box.pos.z - z
    box.dim.x = box.dim.x + x * 2
    box.dim.y = box.dim.y + y * 2
    box.dim.z = box.dim.z + z * 2
  end
  
  expand(radius * 2, height, radius * 2)
  local actors = std.vector_ClientActor__()
  CurWorld:getActorsInBox(actors, box, -1, false)
  local origin
  if offsetPos then
    origin = WCoord()
    origin.x = offsetPos.x
    origin.y = offsetPos.y
    origin.z = offsetPos.z
  else
    origin = m_horse:getPosition()
  end
  local searchActors = {}
  for i = 0, actors:size() - 1 do
    local pActor = actors[i]
    local dp = (pActor:getPosition() - origin):toVector3()
    if dp:LengthSqr() < radius * radius then
      searchActors[#searchActors + 1] = pActor
    end
  end
  return searchActors
end

function HorseSkillIsHorse(pActor)
  if pActor then
    local actortype = pActor:getObjType()
    if actortype == OBJ_TYPE_MONSTER and pActor.getHorseDef then
      local def = pActor:getHorseDef()
      if def then
        return true
      else
        return false
      end
    end
  end
  return false
end

function HorseSkillSortByHp(actors, bDescend)
  table.sort(actors, function(a1, a2)
    local living1 = tolua.cast(a1, "ActorLiving")
    local living2 = tolua.cast(a2, "ActorLiving")
    if bDescend then
      return living1:getLivingAttrib():getHP() < living2:getLivingAttrib():getHP()
    else
      return living1:getLivingAttrib():getHP() > living2:getLivingAttrib():getHP()
    end
  end)
end

function HorseSkillIsSameTeam(player, pActor)
  if not player then
    return false
  end
  local bSameTeam = false
  local bHorse = HorseSkillIsHorse(pActor)
  local actortype = pActor:getObjType()
  if actortype == OBJ_TYPE_ROLE then
    if player:getTeam() == pActor:getTeam() then
      bSameTeam = true
    else
      bSameTeam = false
    end
  elseif bHorse then
    local player2 = tolua.cast(pActor:getRiddenByActor(), "ClientPlayer")
    if player2 then
      if player:getTeam() == player2:getTeam() then
        bSameTeam = true
      else
        bSameTeam = false
      end
    else
      bSameTeam = true
    end
  end
  return bSameTeam
end

function HorseSkillNormalizeDir(dir)
  local delta = 1 / math.sqrt(dir.x * dir.x + dir.y * dir.y + dir.z * dir.z)
  local x = dir.x * delta
  local y = dir.y * delta
  local z = dir.z * delta
  return {
    x = x,
    y = y,
    z = z
  }
end

function HorseSkillDirToVector(dir, length)
  local vector = HorseSkillNormalizeDir(dir)
  vector.x = vector.x * length
  vector.y = vector.y * length
  vector.z = vector.z * length
  return vector
end

function HorseSkillCalcDirectionToPos(pos, dir, length)
  local vector = HorseSkillDirToVector(dir, length)
  local x = pos.x + vector.x
  local y = pos.y + vector.y
  local z = pos.z + vector.z
  return {
    x = x,
    y = y,
    z = z
  }
end

function moveCostVacantEnergyTick(m_horse, m_prePos, m_moveTick, m_maxMoveCostTime, m_moveCostEnergy)
  m_maxMoveCostTime = m_maxMoveCostTime or 100
  m_moveCostEnergy = m_moveCostEnergy or 1
  local player = tolua.cast(m_horse:getRiddenByActor(), "ClientPlayer")
  if player then
    local curPos = m_horse:getPosition()
    if not m_prePos or m_prePos.x ~= curPos.x or m_prePos.z ~= curPos.z then
      m_moveTick = m_moveTick + 1
      m_prePos = {
        x = curPos.x,
        z = curPos.z
      }
      if m_maxMoveCostTime <= m_moveTick then
        m_moveTick = 0
        local cur = ActorComponentCallModule(m_horse, "VacantComponent", "getCurVacantEnergy") or 0
        ActorComponentCallModule(m_horse, "VacantComponent", "setCurVacantEnergy", cur - m_moveCostEnergy)
      end
    end
  end
  return m_prePos, m_moveTick
end

local m_moveFaceTbl = {
  forward = 0,
  forward_up = 1,
  backward = 2,
  up = 3,
  backward_up = 4,
  down = 5,
  center = 6
}

function HorseSkill_IsSolidBlock(blockid)
  local blockDef = BlockDefCsv:get(blockid)
  if blockDef and blockDef.MoveCollide == 1 then
    return true
  end
  return false
end

function VacantVortexStartMove(actor, curMoveFace, enterActorObjid, speed)
  if not tolua.cast(actor, "ClientMob") then
    return 0, curMoveFace
  end
  speed = speed or 40
  local m_LocoMotion = actor:getLocoMotion()
  if not m_LocoMotion then
    return 0, curMoveFace
  end
  if not CurWorld or not CurWorld:getActorMgr() then
    return 0, curMoveFace
  end
  local enterActor
  local deltaPos = HorseSkillNormalizeDir(Yaw2FowardDir(m_LocoMotion.m_RotateYaw))
  if enterActorObjid == 0 then
    local bornPos = WCoord(m_LocoMotion.m_Position.x + deltaPos.x * 1.5 * BLOCK_SIZE, m_LocoMotion.m_Position.y, m_LocoMotion.m_Position.z + deltaPos.z * 1.5 * BLOCK_SIZE)
    local bornBlock = WCoord(CoordDivBlock(bornPos.x, bornPos.y, bornPos.z))
    local bornBlockId = CurWorld:getBlockID(bornBlock)
    if not HorseSkill_IsSolidBlock(bornBlockId) then
      local mob = ActorComponentCallModule(actor, "VacantComponent", "createVacantVortex", 0)
      enterActor = mob
      enterActor:getLocoMotion():gotoPosition(bornPos, m_LocoMotion.m_RotateYaw, m_LocoMotion.m_RotationPitch)
    end
  else
    enterActor = CurWorld:getActorMgr():findActorByWID(enterActorObjid)
  end
  if not tolua.cast(enterActor, "ClientMob") then
    return 0, curMoveFace
  end
  if not enterActor:getLocoMotion() then
    return 0, curMoveFace
  end
  if not actor:getBody():hasAnimPlaying(SEQ_VACANTVORTEX_CREATE) then
    actor:playAnim(SEQ_VACANTVORTEX_CREATE)
  end
  deltaPos = HorseSkillNormalizeDir(Yaw2FowardDir(enterActor:getLocoMotion().m_RotateYaw))
  ActorComponentCallModule(enterActor, "ClientActorFuncWrapper", "setCanMove", true)
  local selfCenterPos = WCoord(CoordDivBlock(enterActor:getLocoMotion().m_Position.x, enterActor:getLocoMotion().m_Position.y, enterActor:getLocoMotion().m_Position.z))
  local selfForward = NeighborCoord(selfCenterPos, ReverseDirection(enterActor:getCurPlaceDir()))
  local backward = NeighborCoord(selfCenterPos, enterActor:getCurPlaceDir())
  local backward_up = TopCoord(backward)
  local down = DownCoord(selfCenterPos)
  local forward_down = DownCoord(selfForward)
  local forward_up = TopCoord(selfForward)
  local up = TopCoord(selfCenterPos)
  local forward_id = CurWorld:getBlockID(selfForward)
  local backward_id = CurWorld:getBlockID(backward)
  local backward_up_id = CurWorld:getBlockID(backward_up)
  local down_id = CurWorld:getBlockID(down)
  local forward_down_id = CurWorld:getBlockID(forward_down)
  local forward_up_id = CurWorld:getBlockID(forward_up)
  local up_id = CurWorld:getBlockID(up)
  if forward_id == BLOCK_UNLOAD then
    curMoveFace = m_moveFaceTbl.center
  elseif down_id ~= BLOCK_AIR then
    curMoveFace = m_moveFaceTbl.forward
    if HorseSkill_IsSolidBlock(forward_id) and not HorseSkill_IsSolidBlock(up_id) then
      curMoveFace = m_moveFaceTbl.up
    end
  elseif down_id == BLOCK_AIR then
    if forward_id ~= BLOCK_AIR and up_id == BLOCK_AIR then
      curMoveFace = m_moveFaceTbl.up
    elseif forward_up_id ~= BLOCK_AIR and up_id == BLOCK_AIR then
      curMoveFace = m_moveFaceTbl.backward_up
    elseif curMoveFace ~= m_moveFaceTbl.forward and curMoveFace ~= m_moveFaceTbl.forward_up and forward_id == BLOCK_AIR and forward_down_id ~= BLOCK_AIR then
      if curMoveFace == m_moveFaceTbl.up then
        curMoveFace = m_moveFaceTbl.forward_up
      else
        curMoveFace = m_moveFaceTbl.forward
      end
    elseif up_id ~= BLOCK_AIR and backward_id == BLOCK_AIR then
      curMoveFace = m_moveFaceTbl.backward
    elseif curMoveFace == m_moveFaceTbl.forward or curMoveFace == m_moveFaceTbl.backward then
      if curMoveFace == m_moveFaceTbl.forward then
        curMoveFace = m_moveFaceTbl.down
      elseif curMoveFace == m_moveFaceTbl.backward then
        curMoveFace = m_moveFaceTbl.center
      end
    end
  end
  if curMoveFace == m_moveFaceTbl.forward then
    enterActor:getLocoMotion().m_Motion.x = deltaPos.x * speed
    enterActor:getLocoMotion().m_Motion.y = 0
    enterActor:getLocoMotion().m_Motion.z = deltaPos.z * speed
  elseif curMoveFace == m_moveFaceTbl.backward then
    enterActor:getLocoMotion().m_Motion.x = -deltaPos.x * speed
    enterActor:getLocoMotion().m_Motion.y = 0
    enterActor:getLocoMotion().m_Motion.z = -deltaPos.z * speed
  elseif curMoveFace == m_moveFaceTbl.up then
    enterActor:getLocoMotion().m_Motion.x = 0
    enterActor:getLocoMotion().m_Motion.y = speed
    enterActor:getLocoMotion().m_Motion.z = 0
  elseif curMoveFace == m_moveFaceTbl.forward_up then
    enterActor:getLocoMotion().m_Motion.x = deltaPos.x * speed
    enterActor:getLocoMotion().m_Motion.y = 0
    enterActor:getLocoMotion().m_Motion.z = deltaPos.z * speed
  elseif curMoveFace == m_moveFaceTbl.backward_up then
    enterActor:getLocoMotion().m_Motion.x = -deltaPos.x * 5
    enterActor:getLocoMotion().m_Motion.y = speed
    enterActor:getLocoMotion().m_Motion.z = -deltaPos.z * 5
  elseif curMoveFace == m_moveFaceTbl.center then
    enterActor:getLocoMotion().m_Motion.x = 0
    enterActor:getLocoMotion().m_Motion.y = 0
    enterActor:getLocoMotion().m_Motion.z = 0
  elseif curMoveFace == m_moveFaceTbl.down then
    enterActor:getLocoMotion().m_Motion.x = 0
    enterActor:getLocoMotion().m_Motion.y = 0
    enterActor:getLocoMotion().m_Motion.z = 0
    for i = 1, 20 do
      local downPosY = selfCenterPos.y - i
      local down_id = CurWorld:getBlockID(selfCenterPos.x, downPosY, selfCenterPos.z)
      if down_id ~= BLOCK_AIR then
        local downPos = WCoord(selfCenterPos.x, downPosY + 1, selfCenterPos.z)
        enterActor:getLocoMotion():setPosition(enterActor:getLocoMotion().m_Position.x, downPos.y * BLOCK_SIZE, enterActor:getLocoMotion().m_Position.z)
        break
      end
    end
  end
  return enterActor:getObjId(), curMoveFace
end

VACANT_VORTEX_END_ANIM_TICK = nil

function GetVacantVortexEndAnimTick()
  if not VACANT_VORTEX_END_ANIM_TICK and LuaConstants and LuaConstants:get().vacantConfig and LuaConstants:get().vacantConfig.vacantVortexEndAnimTick then
    VACANT_VORTEX_END_ANIM_TICK = LuaConstants:get().vacantConfig.vacantVortexEndAnimTick
  end
  return VACANT_VORTEX_END_ANIM_TICK
end

function VacantVortexEndAnimTick(actor, m_vortexEndAnimTick)
  if not actor or not actor:getLocoMotion() then
    return false, m_vortexEndAnimTick
  end
  local animEnd = false
  if not actor:getBody():hasAnimPlaying(SEQ_VACANTVORTEX_END) then
    actor:playAnim(SEQ_VACANTVORTEX_END)
  end
  m_vortexEndAnimTick = m_vortexEndAnimTick + 1
  if m_vortexEndAnimTick >= GetVacantVortexEndAnimTick() then
    m_vortexEndAnimTick = 0
    animEnd = true
    actor:playAnim(SEQ_STAND)
  end
  return animEnd, m_vortexEndAnimTick
end

function VacantVortexEndMove(actor, enterActorObjid)
  local enterActor = CurWorld:getActorMgr():findActorByWID(enterActorObjid)
  if not tolua.cast(actor, "ClientMob") or not tolua.cast(enterActor, "ClientMob") then
    return
  end
  local m_LocoMotion = actor:getLocoMotion()
  if not m_LocoMotion then
    return
  end
  if not enterActor:getLocoMotion() then
    return
  end
  local deltaPos = HorseSkillNormalizeDir(Yaw2FowardDir(enterActor:getLocoMotion().m_RotateYaw))
  local exitActor = ActorComponentCallModule(actor, "VacantComponent", "createVacantVortex", enterActor:getObjId())
  exitActor:getLocoMotion():gotoPosition(WCoord(m_LocoMotion.m_Position.x + deltaPos.x * 1.5 * BLOCK_SIZE, m_LocoMotion.m_Position.y, m_LocoMotion.m_Position.z + deltaPos.z * 1.5 * BLOCK_SIZE), enterActor:getLocoMotion().m_RotateYaw, enterActor:getLocoMotion().m_RotationPitch)
  ActorComponentCallModule(enterActor, "ClientActorFuncWrapper", "setCanMove", false)
  return exitActor:getObjId()
end

function GetVacantVortexTeleportPos(actor, vacantVortex)
  local m_teleportCd = 30
  local m_LocoMotion = vacantVortex:getLocoMotion()
  local deltaPos = HorseSkillNormalizeDir(Yaw2FowardDir(actor:getLocoMotion().m_RotateYaw))
  local teleportPos = WCoord(m_LocoMotion.m_Position.x + deltaPos.x * 1.5 * BLOCK_SIZE, m_LocoMotion.m_Position.y, m_LocoMotion.m_Position.z + deltaPos.z * 1.5 * BLOCK_SIZE)
  local teleportBlockPos = WCoord(CoordDivBlock(teleportPos.x, teleportPos.y, teleportPos.z))
  local blockid = CurWorld:getBlockID(teleportBlockPos)
  if blockid == BLOCK_AIR then
    return teleportPos.x, teleportPos.y, teleportPos.z, m_teleportCd
  end
  return m_LocoMotion.m_Position.x, m_LocoMotion.m_Position.y, m_LocoMotion.m_Position.z, m_teleportCd
end

function OnDizzyTick(m_horse, m_isDizzy, m_dizzyTime, m_dizzyTick)
  if m_isDizzy then
    m_horse:playAnim(SEQ_STAND)
    ActorComponentCallModule(m_horse, "EffectComponent", "playBodyEffect", "mob_3102_2")
    m_dizzyTick = m_dizzyTick + 1
    if m_dizzyTime <= m_dizzyTick then
      m_dizzyTick = 0
      m_isDizzy = false
    end
  else
    ActorComponentCallModule(m_horse, "EffectComponent", "stopBodyEffect", "mob_3102_2")
    m_dizzyTick = 0
  end
  return m_isDizzy, m_dizzyTick
end

function _CoordDivBlock(pos)
  return math.floor(pos / BLOCK_SIZE)
end

function getForWardBlockId(m_horse, m_RotateYaw)
  local deltaPos = HorseSkillNormalizeDir(Yaw2FowardDir(m_RotateYaw))
  local posX = _CoordDivBlock(m_horse:getLocoMotion().m_Position.x + BLOCK_SIZE / 2) * BLOCK_SIZE
  local posY = _CoordDivBlock(m_horse:getLocoMotion().m_Position.y + BLOCK_SIZE / 2) * BLOCK_SIZE
  local posZ = _CoordDivBlock(m_horse:getLocoMotion().m_Position.z + BLOCK_SIZE / 2) * BLOCK_SIZE
  local blockId = CurWorld:getBlockID(CoordDivBlock(posX + deltaPos.x * BLOCK_SIZE, posY, posZ + deltaPos.z * BLOCK_SIZE))
  return blockId
end

function HorseSkill_CheckIsHitBlock(m_horse, m_BoundSize, m_BoundHeight)
  local m_LocoMotion = m_horse:getLocoMotion()
  local m_RotateYaw = m_LocoMotion.m_RotateYaw
  local dir = Yaw2FowardDir(m_LocoMotion.m_RotateYaw)
  local box = CollideAABB()
  m_BoundSize = m_BoundSize or m_LocoMotion.m_BoundSize
  m_BoundHeight = m_BoundHeight or m_LocoMotion.m_BoundHeight
  box.dim:setElement(m_BoundSize, m_BoundHeight, m_BoundSize)
  local postemp = m_LocoMotion:getPosition()
  box.pos.x = postemp.x - box.dim.x / 2 + dir.x * 100
  box.pos.y = postemp.y + m_LocoMotion.m_yOffset
  box.pos.z = postemp.z - box.dim.z / 2 + dir.z * 100
  if m_horse:getWorld():isBoxCollide(box) then
    return true
  end
  local checkDirTbl = {
    -45,
    45,
    0
  }
  for k, checkDir in pairs(checkDirTbl) do
    local blockId = getForWardBlockId(m_horse, m_RotateYaw + checkDir)
    if HorseSkill_IsSolidBlock(blockId) then
      return true
    end
  end
  return false
end
