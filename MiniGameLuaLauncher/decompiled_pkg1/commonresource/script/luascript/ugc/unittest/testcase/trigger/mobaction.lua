local ActionMob = ClassEx("MobAction", ClassList.TestCaseBase)
ActionMob.mobid = nil
local actorManage

function ActionMob:getMobID()
  actorManage = CurWorld:getActorMgr()
  local pos = GameVM.Trigger.Player:getPosition(0)
  local create = false
  if not self.mobid then
    create = true
  else
    local actorid = GameVM.Trigger.Creature:getActorID(self.mobid)
    if not actorid then
      create = true
    end
  end
  if create then
    local ret, objid = GameVM.World:spawnCreature(pos.x, pos.y, pos.z, 3402, 1)
    if ret == ErrorCode.OK then
      self.mobid = objid[#objid]
      GameVM.Creature:setTeam(objid, 0)
    end
  end
  threadpool:wait(0.1)
  return self.mobid
end

function ActionMob:SpawnMob()
  if not actorManage then
    actorManage = CurWorld:getActorMgr()
  end
  local pos = GameVM.Trigger.Player:getPosition(0)
  local ret, objid = GameVM.World:spawnCreature(pos.x, pos.y, pos.z, 3402, 1)
  if ret == ErrorCode.OK then
    GameVM.Creature:setTeam(objid, 0)
  else
    self:SetIsSuccessEx(false)
    self:Log("Error GameVM.Trigger.Creature.SpawnMob")
  end
  local objid = objid[1]
  local teamid = GameVM.Trigger.Creature:getTeam(objid)
  if not teamid or teamid ~= 0 then
    self:SetIsSuccessEx(false)
    self:Log("Error GameVM.Trigger.Creature.getTeam", teamid)
  end
  local actorid = GameVM.Trigger.Creature:getActorID(objid)
  if not actorid or actorid ~= 3402 then
    self:SetIsSuccessEx(false)
    self:Log("Error GameVM.Trigger.Creature.getActorID", actorid)
  end
  GameVM.Trigger.Creature:killActor(objid)
  threadpool:wait(5)
  local type = GameVM.Actor:getObjType(objid)
  if type ~= ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log(" SpawnMob Error GameVM.Actor:killActor  ", objid)
  end
  GameVM.World:despawnActor(objid)
end

function ActionMob:removeActor()
  local pos = GameVM.Trigger.Player:getPosition(0)
  local ret, objid = GameVM.World:spawnCreature(pos.x, pos.y, pos.z, 3402, 1)
  if ret == ErrorCode.OK then
    GameVM.Creature:setTeam(objid, 0)
  else
    self:SetIsSuccessEx(false)
    self:Log("Error GameVM.Trigger.Creature.SpawnMob")
  end
  local objid = objid[1]
  GameVM.Trigger.Creature:removeActor(objid)
  threadpool:wait(1)
  local type = GameVM.Actor:getObjType(objid)
  if type ~= ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("Error removeActor  GameVM.Actor:killActor", objid)
  end
end

function ActionMob:killActorsWithId()
  local pos = GameVM.Trigger.Player:getPosition(0)
  local ret, objid = GameVM.World:spawnCreature(pos.x, pos.y, pos.z, 3402, 3)
  if ret == ErrorCode.OK then
    GameVM.Creature:setTeam(objid, 0)
  else
    self:SetIsSuccessEx(false)
    self:Log("Error GameVM.Trigger.Creature.SpawnMob")
  end
  threadpool:wait(1)
  GameVM.Trigger.Creature:killActorsWithId(3402)
  threadpool:wait(1)
  GameVM.World:despawnActor(objid[1])
end

function ActionMob:removeActorsWithId()
  local pos = GameVM.Trigger.Player:getPosition(0)
  local ret, objid = GameVM.World:spawnCreature(pos.x, pos.y, pos.z, 3402, 3)
  if ret == ErrorCode.OK then
    GameVM.Creature:setTeam(objid, 0)
  else
    self:SetIsSuccessEx(false)
    self:Log("Error GameVM.Trigger.Creature.SpawnMob")
  end
  threadpool:wait(1)
  GameVM.Trigger.Creature:removeActorsWithId(3402)
  threadpool:wait(1)
  GameVM.World:despawnActor(objid[1])
end

function ActionMob:Attr()
  local objid = self:getMobID()
  local setnum = {
    150,
    20,
    10,
    10,
    2,
    1,
    1,
    2,
    1,
    1,
    5,
    5,
    5,
    2,
    10,
    2,
    10,
    2,
    10,
    200,
    2
  }
  local att = {
    1,
    2,
    3,
    5,
    6,
    7,
    8,
    10,
    11,
    13,
    15,
    14,
    16,
    17,
    18,
    19,
    20,
    21
  }
  for i = 1, #att do
    if att[i] ~= 5 and att[i] ~= 7 and att[i] ~= 15 and att[i] ~= 11 then
      local ret2 = GameVM.Creature:setAttr(objid, att[i], setnum[i])
      if ret2 ~= ErrorCode.OK then
        self:Log("Error GameVM.Creature.setAttr ", att[i], setnum[i], i)
      end
      local ret2, num2 = GameVM.Creature:getAttr(objid, att[i])
      if ret2 ~= ErrorCode.OK or num2 ~= setnum[i] then
        self:Log("Error GameVM.Creature.getAttr ", att[i], num2, i)
      end
    end
  end
end

function ActionMob:getActorName()
  local objid = self:getMobID()
  local name = GameVM.Trigger.Creature:getActorName(objid)
  if not name then
    self:Log("Error GameVM.Trigger.Creature.getActorName")
  end
  local mobdef = DefMgr:getMonsterDef(3402)
  if mobdef and mobdef.Name ~= name then
    self:SetIsSuccessEx(false)
    self:Log("Error GameVM.Trigger.Creature.getActorName")
  end
end

function ActionMob:getPosition()
  local pos = GameVM.Trigger.Creature:getPosition(self:getMobID())
  if not pos or not pos.x then
    self:Log("ERROR GameVM.Trigger.Creature:getPosition ")
    self:SetIsSuccessEx(false)
  end
  self:SetIsSuccessEx(true)
  return pos
end

function ActionMob:setPosition()
  local pos = self:getPosition(self:getMobID())
  if not pos or not pos.x then
    self:Log("ERROR GameVM.Trigger.Creature:setPosition1 ")
    self:SetIsSuccessEx(false)
  end
  local pos1 = {
    x = pos.x + 1,
    y = pos.y + 1,
    z = pos.z + 1
  }
  local ret = GameVM.Trigger.Creature:setPosition(self:getMobID(), pos1)
  pos = self:getPosition(self:getMobID())
  if pos.x == pos1.x + 1 and pos.y == pos1.y + 1 and pos.z == pos1.z then
    self:Log("ERROR GameVM.Trigger.Creature:setPosition3 ", pos)
  end
  return pos
end

function ActionMob:getHost()
  local playerid = GameVM.Trigger.Player:getHost()
  if not playerid or playerid == 0 then
    self:Log("ERROR GameVM.Trigger.Player:getHost Faile")
    self:SetIsSuccessEx(false)
  end
  self:SetIsSuccessEx(true)
  return playerid
end

function ActionMob:setAttackType()
  local pos = GameVM.Trigger.Player:getPosition(0)
  local ret, objid = GameVM.World:spawnCreature(pos.x + 3, pos.y + 1, pos.z + 2, 3107, 1)
  if ret == ErrorCode.OK then
    GameVM.Creature:setTeam(objid, 0)
  end
  objid = objid[1]
  threadpool:wait(1)
  GameVM.Trigger.Creature:setAttackType(objid, 4)
  local playerid = self:getHost()
  local ret = GameVM.Trigger.Player:setImmuneAttackType(playerid, 4)
  if ret ~= 0 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setAttackType1 ")
  end
  local val1 = GameVM.Trigger.Player:getPlayerAttr(playerid, CREATUREATTR.CUR_HP)
  threadpool:wait(4)
  local val2 = GameVM.Trigger.Player:getPlayerAttr(playerid, CREATUREATTR.CUR_HP)
  if val1 ~= val2 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setAttackType2 ", val1, val2)
  end
  threadpool:wait(4)
  GameVM.Trigger.Player:removeImmuneAttackType(playerid, 4)
  GameVM.World:despawnActor(objid)
end

function ActionMob:ImmuneAttackType()
  local mobid = self:getMobID()
  
  local function func(iset)
    local ret
    if iset then
      ret = GameVM.Trigger.Creature:setImmuneAttackType(mobid, 9)
    else
      ret = GameVM.Trigger.Creature:removeImmuneAttackType(mobid, 9)
    end
    if ret ~= ErrorCode.OK then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Creature:ImmuneAttackType1 ", iset)
    end
    local val1 = GameVM.Trigger.Creature:getAttribute(mobid, CREATUREATTR.CUR_HP)
    local pos = self:getPosition(mobid)
    local pos1 = {
      x = pos.x + 1,
      y = pos.y + 20,
      z = pos.z + 1
    }
    local ret = GameVM.Trigger.Creature:setPosition(mobid, pos1)
    threadpool:wait(2)
    local val2 = GameVM.Trigger.Creature:getAttribute(mobid, CREATUREATTR.CUR_HP)
    if val1 ~= val2 and iset then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Creature:ImmuneAttackType2 ", val1, val2)
    elseif val1 == val2 and not iset then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Creature:ImmuneAttackType3 ", val1, val2)
    end
  end
  
  func(true)
  threadpool:wait(2)
  func(false)
end

function ActionMob:replaceActor()
  local mobid = self:getMobID()
  local val1 = GameVM.Trigger.Creature:getAttribute(mobid, CREATUREATTR.CUR_HP)
  local ret = GameVM.Trigger.Creature:replaceActor(mobid, 3411, true)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Creature:replaceActor ")
  end
end

function ActionMob:setSettingAttStatus()
  local mobid = self:getMobID()
  for i = 0, 11 do
    local ret = GameVM.Trigger.Creature:setSettingAttStatus(mobid, 2 ^ i, true)
    if ret ~= ErrorCode.OK then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Creature:setSettingAttStatus ")
    end
    local ret = GameVM.Trigger.Creature:getActionAttrStatus(mobid, 2 ^ i)
    if ret ~= true then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Trigger.Creature:getActionAttrStatus ")
    end
  end
end

function ActionMob:setBodyEffect()
  local mobid = self:getMobID()
  local particleid = 1000
  local ret = GameVM.Trigger.Creature:playBodyEffectById(mobid, particleid, 1)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Creature:playBodyEffectById ", particleid)
  end
  threadpool:wait(1)
  local ret = GameVM.Trigger.Creature:setBodyEffectScale(mobid, particleid, 10)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Creature:setBodyEffectScale ", particleid)
  end
  threadpool:wait(1)
  local ret = GameVM.Trigger.Creature:stopBodyEffectById(mobid, particleid)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Creature:stopBodyEffectById ", particleid)
  end
end

function ActionMob:playSoundEffect()
  local mobid = self:getMobID()
  local soundid = 10000
  local ret = GameVM.Trigger.Creature:playSoundEffectById(mobid, soundid, 100, 1, true)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Creature:playBodyEffectById ", soundid)
  end
  threadpool:wait(10)
  local ret = GameVM.Trigger.Creature:stopSoundEffectById(mobid, soundid)
  if ret == ErrorCode.OK then
  else
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Creature:stopSoundEffectById ", soundid)
  end
end

function ActionMob:playAct()
  local mobid = self:getMobID()
  local ret = GameVM.Trigger.Creature:playAct(mobid, 13)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Creature:playAct ", 13)
  end
end

function ActionMob:FaceYaw()
  local mobid = self:getMobID()
  GameVM.Trigger.Creature:setFaceYaw(mobid, 90)
  local ret = GameVM.Trigger.Creature:getFaceYaw(mobid)
  if not ret or ret ~= 90 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Creature:FaceYaw ")
  end
end

function ActionMob:RandomActorID()
  local randomActorID = GameVM.Trigger.Creature:randomActorID()
  local mobdef = DefMgr:getMonsterDef(randomActorID)
  if not mobdef then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Creature:RandomActorID ", randomActorID)
  end
end

function ActionMob:TryMoveToPos()
  local pos = GameVM.Trigger.Player:getPosition(0)
  local ret, objid = GameVM.World:spawnCreature(pos.x + 6, pos.y + 1, pos.z + 6, 3402, 1)
  if ret == ErrorCode.OK then
    GameVM.Creature:setTeam(objid, 0)
  end
  objid = objid[1]
  threadpool:wait(1)
  GameVM.Trigger.Creature:tryMoveToPos(objid, pos)
  local success = false
  for i = 1, 20 do
    local tmpPos = GameVM.Trigger.Creature:getPosition(objid)
    local distance = GameVM.Trigger.World:calcDistance(tmpPos, pos)
    if distance < 1 then
      success = true
      break
    end
    threadpool:wait(0.5)
  end
  if not success then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Creature:tryMoveToPos ")
  end
  GameVM.World:despawnActor(objid)
end

function ActionMob:IsAdult()
  local pos = GameVM.Trigger.Player:getPosition(0)
  local ret, pigId = GameVM.World:spawnCreature(pos.x + 6, pos.y + 1, pos.z + 6, 3402, 1)
  if ret == ErrorCode.OK then
    GameVM.Creature:setTeam(pigId, 0)
  end
  pigId = pigId[1]
  local ret, piggyId = GameVM.World:spawnCreature(pos.x + 6, pos.y + 1, pos.z + 6, 3811, 1)
  if ret == ErrorCode.OK then
    GameVM.Creature:setTeam(piggyId, 0)
  end
  piggyId = piggyId[1]
  threadpool:wait(1)
  local isPigAdult = GameVM.Creature:isAdult(pigId)
  local isPiggyAdult = GameVM.Creature:isAdult(piggyId)
  if ErrorCode.OK ~= isPigAdult or ErrorCode.OK == isPiggyAdult then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:isAdult ")
  end
  GameVM.World:despawnActor(pigId)
  GameVM.World:despawnActor(piggyId)
end

function ActionMob:SetPanic()
  local objid = self:getMobID()
  threadpool:wait(1)
  GameVM.Creature:setPanic(objid, true)
  local pigActor = actorManage:findMobByWID(objid)
  if not pigActor or not pigActor:getPanic() then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setPanic ")
  end
  GameVM.Creature:setPanic(objid, false)
end

function ActionMob:SetAIActive()
  local objid = self:getMobID()
  threadpool:wait(1)
  local posStart = GameVM.Trigger.Creature:getPosition(objid)
  GameVM.Creature:setAIActive(objid, false)
  threadpool:wait(15)
  local posEnd = GameVM.Trigger.Creature:getPosition(objid)
  if posStart.x ~= posEnd.x or posStart.y ~= posEnd.y or posStart.z ~= posEnd.z then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setAIActive ", posStart, posEnd)
  end
  GameVM.Creature:setAIActive(objid, true)
end

function ActionMob:AddModAttrib()
  local mobid = self:getMobID()
  local playerid = self:getHost()
  
  local function func(iset)
    local ret
    if iset then
      ret = GameVM.Creature:addModAttrib(playerid, MODATTRIB_TYPE.MODATTR_DAMAGED_FALLING, 0.8)
    else
      ret = GameVM.Creature:addModAttrib(playerid, MODATTRIB_TYPE.MODATTR_DAMAGED_FALLING, 0)
    end
    if ret ~= ErrorCode.OK then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Creature:addModAttrib ", iset)
    end
  end
  
  func(true)
  threadpool:wait(2)
end

function ActionMob:GetMaxFood()
  local mobid = self:getMobID()
  local ret, maxFood = GameVM.Creature:getMaxFood(mobid)
  if not (ret == ErrorCode.OK and maxFood) or maxFood <= 0 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:getMaxFood ", maxFood)
  end
end

function ActionMob:SetHpRecover()
  local mobid = self:getMobID()
  local ret, oldHpRecover = GameVM.Creature:getHpRecover(mobid)
  if oldHpRecover then
    GameVM.Creature:setHpRecover(mobid, 10)
  end
  local oldMaxHp = GameVM.Trigger.Creature:getAttribute(mobid, CREATUREATTR.MAX_HP)
  local oldHp = 1
  GameVM.Creature:setHP(mobid, oldHp)
  threadpool:wait(4)
  local newHp = GameVM.Trigger.Creature:getAttribute(mobid, CREATUREATTR.CUR_HP)
  if oldHp >= newHp then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setHpRecover ")
  end
  if oldHpRecover then
    GameVM.Creature:setHpRecover(mobid, oldHpRecover)
  end
  GameVM.Creature:setHP(mobid, oldMaxHp)
end

function ActionMob:GetMaxOxygen()
  local mobid = self:getMobID()
  local ret, oldMaxOxygen = GameVM.Creature:getMaxOxygen(mobid)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:getMaxOxygen ", oldMaxOxygen)
  end
end

function ActionMob:SetWalkSpeed()
  local mobid = self:getMobID()
  local ret, oldWalkSpeed = GameVM.Creature:getWalkSpeed(mobid)
  if oldWalkSpeed then
    GameVM.Creature:setWalkSpeed(mobid, oldWalkSpeed * 2)
  end
  local ret, newWalkSpeed = GameVM.Creature:getWalkSpeed(mobid)
  if not (oldWalkSpeed and newWalkSpeed) or oldWalkSpeed * 2 ~= newWalkSpeed then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setWalkSpeed ", oldWalkSpeed, newWalkSpeed)
  end
  if oldWalkSpeed then
    GameVM.Creature:setWalkSpeed(mobid, oldWalkSpeed)
  end
end

function ActionMob:SetSwimSpeed()
  local mobid = self:getMobID()
  local ret, oldSwimSpeed = GameVM.Creature:getSwimSpeed(mobid)
  if oldSwimSpeed then
    GameVM.Creature:setSwimSpeed(mobid, oldSwimSpeed * 2)
  end
  local ret, newSwimSpeed = GameVM.Creature:getSwimSpeed(mobid)
  if not (oldSwimSpeed and newSwimSpeed) or oldSwimSpeed * 2 ~= newSwimSpeed then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setSwimSpeed ", oldSwimSpeed, newSwimSpeed)
  end
  if oldSwimSpeed then
    GameVM.Creature:setSwimSpeed(mobid, oldSwimSpeed)
  end
end

function ActionMob:SetJumpPower()
  local mobid = self:getMobID()
  local ret, oldJumpPower = GameVM.Creature:getJumpPower(mobid)
  if oldJumpPower then
    GameVM.Creature:setJumpPower(mobid, oldJumpPower * 2)
  end
  local ret, newJumpPower = GameVM.Creature:getJumpPower(mobid)
  if not (oldJumpPower and newJumpPower) or oldJumpPower * 2 ~= newJumpPower then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setJumpPower ", oldJumpPower, newJumpPower)
  end
  if oldJumpPower then
    GameVM.Creature:setJumpPower(mobid, oldJumpPower)
  end
end

function ActionMob:GetMass()
  local mobid = self:getMobID()
  local ret, mass = GameVM.Creature:getMass(mobid)
  if not (ret == ErrorCode.OK and mass) or mass <= 0 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:getMass ", mass)
  end
end

function ActionMob:GetDodge()
  local mobid = self:getMobID()
  local ret, dodge = GameVM.Creature:getDodge(mobid)
  if ret ~= ErrorCode.OK or not dodge then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:getDodge ", dodge)
  end
end

function ActionMob:SetPunchAttack()
  local mobid = self:getMobID()
  local ret, oldPunchAttack = GameVM.Creature:getPunchAttack(mobid)
  if oldPunchAttack then
    GameVM.Creature:setPunchAttack(mobid, oldPunchAttack * 2)
  end
  local ret, newPunchAttack = GameVM.Creature:getPunchAttack(mobid)
  if not (oldPunchAttack and newPunchAttack) or oldPunchAttack * 2 ~= newPunchAttack then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setPunchAttack ", oldPunchAttack, newPunchAttack)
  end
  if oldPunchAttack then
    GameVM.Creature:setPunchAttack(mobid, oldPunchAttack)
  end
end

function ActionMob:SetRangeAttack()
  local mobid = self:getMobID()
  local ret, oldRangeAttack = GameVM.Creature:getRangeAttack(mobid)
  if oldRangeAttack then
    GameVM.Creature:setRangeAttack(mobid, oldRangeAttack * 2)
  end
  local ret, newRangeAttack = GameVM.Creature:getRangeAttack(mobid)
  if not (oldRangeAttack and newRangeAttack) or oldRangeAttack * 2 ~= newRangeAttack then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setRangeAttack ", oldRangeAttack, newRangeAttack)
  end
  if oldRangeAttack then
    GameVM.Creature:setRangeAttack(mobid, oldRangeAttack)
  end
end

function ActionMob:SetPunchDefense()
  local mobid = self:getMobID()
  local ret, oldPunchDefense = GameVM.Creature:getPunchDefense(mobid)
  if oldPunchDefense then
    GameVM.Creature:setPunchDefense(mobid, oldPunchDefense * 2)
  end
  local ret, newPunchDefense = GameVM.Creature:getPunchDefense(mobid)
  if not (oldPunchDefense and newPunchDefense) or oldPunchDefense * 2 ~= newPunchDefense then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setPunchDefense ", oldPunchDefense, newPunchDefense)
  end
  if oldPunchDefense then
    GameVM.Creature:setPunchDefense(mobid, oldPunchDefense)
  end
end

function ActionMob:SetRangeDefense()
  local mobid = self:getMobID()
  local ret, oldRangeDefense = GameVM.Creature:getRangeDefense(mobid)
  if oldRangeDefense then
    GameVM.Creature:setRangeDefense(mobid, oldRangeDefense * 2)
  end
  local ret, newRangeDefense = GameVM.Creature:getRangeDefense(mobid)
  if not (oldRangeDefense and newRangeDefense) or oldRangeDefense * 2 ~= newRangeDefense then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setRangeDefense ", oldRangeDefense, newRangeDefense)
  end
  if oldRangeDefense then
    GameVM.Creature:setRangeDefense(mobid, oldRangeDefense)
  end
end

function ActionMob:SetHp()
  local mobid = self:getMobID()
  local oldMaxHp = GameVM.Trigger.Creature:getAttribute(mobid, CREATUREATTR.MAX_HP)
  if oldMaxHp then
    GameVM.Creature:setMaxHp(mobid, oldMaxHp * 2)
  end
  local newMaxHp = GameVM.Trigger.Creature:getAttribute(mobid, CREATUREATTR.MAX_HP)
  if not (oldMaxHp and newMaxHp) or oldMaxHp * 2 ~= newMaxHp then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setMaxHp ", oldMaxHp, newMaxHp)
  end
  local oldHp = GameVM.Trigger.Creature:getAttribute(mobid, CREATUREATTR.CUR_HP)
  local targetHp = math.floor(oldHp / 2)
  if oldHp then
    GameVM.Creature:setHP(mobid, targetHp)
  end
  local newHp = GameVM.Trigger.Creature:getAttribute(mobid, CREATUREATTR.CUR_HP)
  if not (oldHp and newHp) or newHp ~= targetHp then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setHP ", oldHp, newHp)
  end
  if oldMaxHp then
    GameVM.Creature:setMaxHp(mobid, oldMaxHp)
    GameVM.Creature:setHP(mobid, oldMaxHp)
  end
end

function ActionMob:SetOxygen()
  local mobid = self:getMobID()
  local oldOxygen = GameVM.Trigger.Creature:getAttribute(mobid, CREATUREATTR.CUR_OXYGEN)
  local tarOxygen = math.floor(oldOxygen / 2)
  if oldOxygen then
    GameVM.Creature:setOxygen(mobid, tarOxygen)
  end
  local newOxygen = GameVM.Trigger.Creature:getAttribute(mobid, CREATUREATTR.CUR_OXYGEN)
  if not (oldOxygen and newOxygen) or newOxygen ~= tarOxygen then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setOxygen ", oldOxygen, newOxygen)
  end
  if oldOxygen then
    GameVM.Creature:setOxygen(mobid, oldOxygen)
  end
end

function ActionMob:SetOxygenNeed()
  local mobid = self:getMobID()
  local ret = GameVM.Creature:setOxygenNeed(mobid, false)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setOxygenNeed ")
  end
  GameVM.Creature:setOxygenNeed(mobid, true)
end

function ActionMob:GetTamedOwnerID()
  local mobid = self:getMobID()
  local ret, uin = GameVM.Creature:getTamedOwnerID(mobid)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Creature:setOxygenNeed ")
  end
end

function ActionMob:Jump()
  local mobid = self:getMobID()
  threadpool:wait(2)
  local pos = GameVM.Trigger.Actor:getPosition(mobid)
  local height = pos.y
  GameVM.Actor:jump(mobid)
  local isJump = false
  for i = 1, 10 do
    local pos = GameVM.Trigger.Actor:getPosition(mobid)
    if height < pos.y then
      isJump = true
      break
    end
    threadpool:wait(0.1)
  end
  if not isJump then
    self:SetIsSuccessEx(false)
    self:Log("ERROR Mob Jump GameVM.Actor:jump  ")
  end
end

function ActionMob:OnStart()
  self:SpawnMob()
  self:removeActor()
  self:killActorsWithId()
  self:removeActorsWithId()
  self:Attr()
  self:getActorName()
  self:getPosition()
  self:setPosition()
  self:setAttackType()
  self:ImmuneAttackType()
  self:replaceActor()
  self:playSoundEffect()
  self:setBodyEffect()
  self:setSettingAttStatus()
  self:playAct()
  self:FaceYaw()
  self:RandomActorID()
  self:IsAdult()
  self:SetPanic()
  self:SetAIActive()
  self:AddModAttrib()
  self:GetMaxFood()
  self:GetMaxOxygen()
  self:SetWalkSpeed()
  self:SetSwimSpeed()
  self:SetJumpPower()
  self:GetMass()
  self:GetDodge()
  self:SetPunchAttack()
  self:SetRangeAttack()
  self:SetPunchDefense()
  self:SetRangeDefense()
  self:SetHp()
  self:SetOxygen()
  self:Jump()
  self:SetOxygenNeed()
  self:GetTamedOwnerID()
end

function ActionMob:OnFinish()
  if self.mobid then
    GameVM.World:despawnActor(self.mobid)
    self.mobid = nil
  end
end
