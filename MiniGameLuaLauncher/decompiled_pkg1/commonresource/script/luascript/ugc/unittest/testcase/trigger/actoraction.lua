local ActorAction = ClassEx("ActorAction", ClassList.TestCaseBase)

function ActorAction:getHost()
  local playerid = GameVM.Trigger.Player:getHost()
  if not playerid or playerid == 0 then
    self:Log("ERROR GameVM.Trigger.Player:getHost Faile")
    self:SetIsSuccessEx(false)
  end
  return playerid
end

function ActorAction:getMobID()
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
  return self.mobid
end

function ActorAction:getFaceDirection()
  local objid = self:getMobID()
  local dir = GameVM.Trigger.Actor:getFaceDirection(objid)
  if not dir then
    self:SetIsSuccessEx(false)
    self:Log("Error GameVM.Trigger.Actor:getFaceDirection ", objid)
  end
end

function ActorAction:calcDirectionByDirection()
  local objid = self:getMobID()
  local dir = GameVM.Trigger.Actor:calcDirectionByDirection(objid, 1, 1, 1)
  if not dir then
    self:SetIsSuccessEx(false)
    self:Log("ERROR  GameVM.Trigger.Actor:calcDirectionByDirection ")
  end
end

function ActorAction:calcDirectionByAngle()
  local objid = self:getMobID()
  local dir = GameVM.Trigger.Actor:calcDirectionByAngle(objid, 20, 20)
  if not dir then
    self:SetIsSuccessEx(false)
    self:Log("ERROR  GameVM.Trigger.Actor:calcDirectionByAngle ")
  end
end

function ActorAction:calcDirectionByYawDirection()
  local objid = self:getMobID()
  local dir = GameVM.Trigger.Actor:calcDirectionByYawDirection(objid, 1, 1, 1)
  if not dir then
    self:SetIsSuccessEx(false)
    self:Log("ERROR  GameVM.Trigger.Actor:calcDirectionByYawDirection, dir: ", dir)
  end
end

function ActorAction:calcDirectionByYawAngle()
  local objid = self:getMobID()
  local dir = GameVM.Trigger.Actor:calcDirectionByYawAngle(objid, 1, 1)
  if not dir then
    self:SetIsSuccessEx(false)
    self:Log("ERROR  GameVM.Trigger.Actor:calcDirectionByYawAngle, dir: ", dir)
  end
end

function ActorAction:appendSpeed()
  local objid = self:getMobID()
  threadpool:wait(2)
  local pos = GameVM.Trigger.Actor:getPosition(objid)
  local ret = GameVM.Trigger.Actor:appendSpeed(objid, {
    x = 1,
    y = 0,
    z = 0
  }, 2)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("Warn GameVM.Trigger.Actor:appendSpeed1 ", ret)
  end
  threadpool:wait(1)
  local pos1 = GameVM.Trigger.Actor:getPosition(objid)
  if pos.x == pos1.x then
    self:SetIsSuccessEx(false)
    self:Log("Error GameVM.Trigger.Actor:appendSpeed ", pos, pos1)
  end
end

function ActorAction:getActorFacade()
  local player = self:getHost()
  local face = GameVM.Trigger.Actor:getActorFacade(player)
  if not face then
    self:Log("Error GameVM.Trigger.Actor:getActorFacade ")
  end
end

function ActorAction:playerHurt()
  local player = self:getHost()
  local pos = GameVM.Trigger.Player:getPosition(player)
  local ret, objid = GameVM.World:spawnCreature(pos.x + 1, pos.y + 1, pos.z + 1, 3402, 1)
  if ret == ErrorCode.OK then
    objid = objid[#objid]
  end
  threadpool:wait(1)
  local val1 = GameVM.Trigger.Creature:getAttribute(objid, 2)
  local ret = GameVM.Trigger.Actor:playerHurt(player, objid, 10, 1)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR  GameVM.Trigger.Actor:playerHurt ", ret, objid)
  end
  threadpool:wait(0.5)
  local val2 = GameVM.Trigger.Creature:getAttribute(objid, 2)
  if val1 - val2 == 0 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR  GameVM.Trigger.Actor:playerHurt2 ", objid, val1, val2)
  end
end

function ActorAction:actorHurt()
  local player = self:getHost()
  local objid = self:getMobID()
  local val1 = GameVM.Trigger.Creature:getAttribute(objid, 2)
  local ret = GameVM.Trigger.Actor:actorHurt(objid, objid, 10, 1)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR  GameVM.Trigger.Actor:actorHurt")
  end
  threadpool:wait(0.5)
  local val2 = GameVM.Trigger.Creature:getAttribute(objid, 2)
  if val1 - val2 == 0 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR  GameVM.Trigger.Actor:actorHurt2  ", val1, val2)
  end
end

function ActorAction:playerHurtArea()
  local player = self:getHost()
  local objid = self:getMobID()
  local pos = GameVM.Trigger.Actor:getPosition(objid)
  local areaid = GameVM.Trigger.Area:createAreaRect(pos, 3, 3, 3)
  local val1 = GameVM.Trigger.Creature:getAttribute(objid, 2)
  local ret = GameVM.Trigger.Actor:playerHurtArea(player, areaid, 10, 1)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("Warn GameVM.Trigger.Actor:playerHurtArea ")
  end
  threadpool:wait(0.5)
  local val2 = GameVM.Trigger.Creature:getAttribute(objid, 2)
  if val1 - val2 == 0 then
    self:SetIsSuccessEx(false)
    self:Log("Error GameVM.Trigger.Actor:playerHurtArea2  ", val1, val2)
  end
end

function ActorAction:actorHurtArea()
  local player = self:getHost()
  local objid = self:getMobID()
  local pos = GameVM.Trigger.Actor:getPosition(player)
  local areaid = GameVM.Trigger.Area:createAreaRect(pos, 3, 3, 3)
  local val1 = GameVM.Trigger.Player:getPlayerAttr(player, 2)
  local ret = GameVM.Trigger.Actor:actorHurtArea(objid, areaid, 10, 1)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("Warn GameVM.Trigger.Actor:actorHurtArea ")
  end
  threadpool:wait(0.5)
  local val2 = GameVM.Trigger.Player:getPlayerAttr(player, 2)
  if val1 - val2 == 0 then
    self:SetIsSuccessEx(false)
    self:Log("Error GameVM.Trigger.Actor:actorHurtArea  ", val1, val2)
  end
end

function ActorAction:IsPlayer()
  local player = self:getHost()
  local objid = self:getMobID()
  if ErrorCode.OK ~= GameVM.Actor:isPlayer(player) or ErrorCode.OK == GameVM.Actor:isPlayer(objid) then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:isPlayer ")
  end
end

function ActorAction:IsMob()
  local player = self:getHost()
  local objid = self:getMobID()
  if ErrorCode.OK == GameVM.Actor:isMob(player) or ErrorCode.OK ~= GameVM.Actor:isMob(objid) then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:isMob ")
  end
end

function ActorAction:GetObjType()
  local player = self:getHost()
  local pos = GameVM.Trigger.Actor:getPosition(player)
  local ret, objType = GameVM.Actor:getObjType(player)
  if objType ~= OBJ_TYPE.OBJTYPE_PLAYER then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getObjType: OBJ_TYPE.OBJTYPE_PLAYER")
  end
  local objid = self:getMobID()
  local ret, objType = GameVM.Actor:getObjType(objid)
  if objType ~= OBJ_TYPE.OBJTYPE_CREATURE then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getObjType: OBJ_TYPE.OBJTYPE_CREATURE")
  end
  local ret, objid = GameVM.World:spawnProjectile(nil, 13425, pos.x, pos.y, pos.z, pos.x, pos.y, pos.z + 8)
  local ret, objType = GameVM.Actor:getObjType(objid)
  if objType ~= OBJ_TYPE.OBJTYPE_MISSILE then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getObjType: OBJ_TYPE.OBJTYPE_MISSILE")
  end
  local testItemType = 11410
  pos.x = math.floor(pos.x)
  pos.y = math.floor(pos.y)
  pos.z = math.floor(pos.z + 8)
  local objid = GameVM.Trigger.Item:createDropItem(pos, 2, testItemType)
  local ret, objType = GameVM.Actor:getObjType(objid)
  if objType ~= OBJ_TYPE.OBJTYPE_DROPITEM then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getObjType: OBJ_TYPE.OBJTYPE_DROPITEM")
  end
end

function ActorAction:IsInAir()
  local player = self:getHost()
  local ret1 = GameVM.Actor:isInAir(player)
  GameVM.Trigger.Player:changPlayerMoveType(player, MOVETYPE.FLY)
  local ret2 = GameVM.Actor:isInAir(player)
  if ErrorCode.OK == ret1 or ErrorCode.OK ~= ret2 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:isInAir ")
  end
  GameVM.Trigger.Player:changPlayerMoveType(player, MOVETYPE.IDLE)
end

function ActorAction:Jump()
  local player = self:getHost()
  threadpool:wait(2)
  local pos = GameVM.Trigger.Actor:getPosition(player)
  local height = pos.y
  GameVM.Actor:jump(player)
  local isJump = false
  for i = 1, 5 do
    local pos = GameVM.Trigger.Actor:getPosition(player)
    if height < pos.y then
      isJump = true
      break
    end
    threadpool:wait(0.1)
  end
  if not isJump then
    self:SetIsSuccessEx(false)
    self:Log("ERROR Player Jump GameVM.Actor:jump  ")
  end
end

function ActorAction:KillSelf()
  local objid = self:getMobID()
  threadpool:wait(1)
  local ret = GameVM.Actor:killSelf(objid)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:killSelf1 ")
  end
  threadpool:wait(6)
  local actorid = GameVM.Trigger.Creature:getActorID(objid)
  if actorid then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:killSelf2 ", actorid)
  end
end

function ActorAction:GetCurPlaceDir()
  local objid = self:getMobID()
  threadpool:wait(0.5)
  local ret = GameVM.Actor:getCurPlaceDir(objid)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getCurPlaceDir ")
  end
end

function ActorAction:TryMoveToActor()
end

function ActorAction:TryMoveToPos()
end

function ActorAction:TestHP()
  local player = self:getHost()
  local maxHp = GameVM.Trigger.Player:getPlayerAttr(player, PLAYERATTR.MAX_HP)
  local maxHunger = GameVM.Trigger.Player:getPlayerAttr(player, PLAYERATTR.CUR_HUNGER)
  if not maxHunger then
    self:SetIsSuccessEx(false)
    self:Log("ERROR getPlayerAttr \233\156\128\232\166\129\229\136\135\230\141\162\233\165\165\233\165\191\229\128\188", maxHunger)
    return
  end
  local ret, actorMaxHP = GameVM.Actor:getMaxHP(player)
  if ErrorCode.OK ~= ret or maxHp ~= actorMaxHP then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getMaxHP ")
  end
  GameVM.Trigger.Player:setPlayerAttr(player, PLAYERATTR.CUR_HUNGER, math.floor(maxHunger / 2))
  GameVM.Trigger.Player:setPlayerAttr(player, PLAYERATTR.CUR_HP, 1)
  local ret, oldHP = GameVM.Actor:getHP(player)
  if ErrorCode.OK ~= ret or 1 ~= oldHP then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getHP ")
  end
  GameVM.Actor:addHP(player, 10)
  local ret, newHP = GameVM.Actor:getHP(player)
  if ErrorCode.OK ~= ret or 11 ~= newHP then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:addHP ")
  end
  GameVM.Trigger.Player:setPlayerAttr(player, PLAYERATTR.CUR_HUNGER, maxHunger)
  GameVM.Trigger.Player:setPlayerAttr(player, PLAYERATTR.CUR_HP, maxHp)
end

function ActorAction:TestOxygen()
  local player = self:getHost()
  local ret, maxOxygen = GameVM.Actor:getOxygen(player)
  GameVM.Trigger.Player:setPlayerAttr(player, PLAYERATTR.CUR_OXYGEN, 1)
  local ret, oldOxygen = GameVM.Actor:getOxygen(player)
  if ErrorCode.OK ~= ret or 1 ~= oldOxygen then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getOxygen ")
  end
  GameVM.Actor:addOxygen(player, 2)
  local ret, newOxygen = GameVM.Actor:getOxygen(player)
  if ErrorCode.OK ~= ret or oldOxygen >= newOxygen then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:addOxygen ")
  end
  GameVM.Trigger.Player:setPlayerAttr(self.playerid, PLAYERATTR.CUR_OXYGEN, maxOxygen)
end

function ActorAction:TestEnchant()
  local player = self:getHost()
  GameVM.Backpack:setGridItem(player, 1006, 12221, 1)
  local ret, equipid = GameVM.Trigger.Player:actEquipUpByResID(player, 12221)
  local ret = GameVM.Actor:addEnchant(player, EQUIP_SLOT_TYPE.EQUIP_HEAD, 16, 1)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:addEnchant ")
  end
  local ret = GameVM.Actor:removeEnchant(player, EQUIP_SLOT_TYPE.EQUIP_HEAD, 16)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:removeEnchant ")
  end
  GameVM.Trigger.Player:actEquipOffByEquipID(player, equipid)
  GameVM.Backpack:clearAllPack(player)
end

function ActorAction:FindNearestBlock()
  local player = self:getHost()
  local pos = self.CommTools:GetPlayPos()
  pos = {
    x = math.floor(pos.x),
    y = math.floor(pos.y),
    z = math.floor(pos.z)
  }
  GameVM.Trigger.Block:createBlock(pos, 200)
  local ret, x, y, z = GameVM.Actor:findNearestBlock(player, 200, 5)
  if ErrorCode.OK ~= ret or x ~= pos.x / 100 or y ~= pos.y / 100 or z ~= pos.z / 100 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:findNearestBlock ")
  end
  GameVM.Trigger.Block:destroyBlock(pos)
end

function ActorAction:TestFace()
  local player = self:getHost()
  local ret = GameVM.Actor:setFaceYaw(player, 45)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:setFaceYaw ")
  end
  local ret, yaw = GameVM.Actor:getFaceYaw(player)
  if ErrorCode.OK ~= ret or 45 ~= yaw then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getFaceYaw ")
  end
  local ret = GameVM.Actor:turnFaceYaw(player, 45)
  local ret, yaw = GameVM.Actor:getFaceYaw(player)
  if ErrorCode.OK ~= ret or 90 ~= yaw then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:turnFaceYaw ")
  end
end

function ActorAction:PlayEffect()
  local player = self:getHost()
  local ret = GameVM.Actor:playBodyEffect(player, ACTORBODY_EFFECT.BODYFX_FIRE)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:playBodyEffect ")
  end
  local ret = GameVM.Actor:stopBodyEffect(player, ACTORBODY_EFFECT.BODYFX_FIRE)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:stopBodyEffect ")
  end
  local ret = GameVM.Actor:playBodyEffectByFile(player, "aixinrenwu", true)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:playBodyEffectByFile ")
  end
  local ret = GameVM.Actor:stopBodyEffectByFile(player, "aixinrenwu")
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:stopBodyEffectByFile ")
  end
  local ret = GameVM.Actor:playBodyEffectById(player, 1000, 1)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:playBodyEffectById ")
  end
  local ret = GameVM.Actor:setBodyEffectScale(player, 1000, 2)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:setBodyEffectScale ")
  end
  local ret = GameVM.Actor:stopBodyEffectById(player, 1000)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:stopBodyEffectById ")
  end
end

function ActorAction:PlaySound()
  local player = self:getHost()
  local ret = GameVM.Actor:playSound(player, "starcount1")
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:playSound1 ")
  end
  local ret = GameVM.Actor:playSound(player, "blocks.stone", GSOUND_TYPE.GSOUND_WALK)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:playSound2 ")
  end
  local ret = GameVM.Actor:playSoundEffectById(player, 10000, 1, 1, false)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:playSoundEffectById ")
  end
  local ret = GameVM.Actor:stopSoundEffectById(player, 10000)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:stopSoundEffectById ")
  end
end

function ActorAction:ClearActorWithId()
  local pos = GameVM.Trigger.Player:getPosition(0)
  local ret, objid = GameVM.World:spawnCreature(pos.x + 10, pos.y + 1, pos.z + 10, 3107, 1)
  if ret == ErrorCode.OK then
    GameVM.Creature:setTeam(objid, 0)
  end
  objid = objid[1]
  threadpool:wait(0.5)
  GameVM.Actor:clearActorWithId(3107, true)
  threadpool:wait(5)
  local actorid = GameVM.Trigger.Creature:getActorID(objid)
  if actorid then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:ClearActorWithId1 ")
  end
  local type = GameVM.Actor:getObjType(objid)
  if type ~= ErrorCode.FAILED then
    self:SetIsSuccessEx(false)
    self:Log("Error GameVM.Actor:ClearActorWithId2")
  end
end

function ActorAction:SetAttackandImmuneType()
  local pos = GameVM.Trigger.Player:getPosition(0)
  local ret, objid = GameVM.World:spawnCreature(pos.x + 3, pos.y + 1, pos.z + 2, 3107, 1)
  if ret == ErrorCode.OK then
    GameVM.Creature:setTeam(objid, 0)
  end
  objid = objid[1]
  GameVM.Trigger.Creature:setAttackType(objid, 4)
  local playerid = self:getHost()
  local ret = GameVM.Actor:setImmuneType(playerid, 4, true)
  if ret ~= 0 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setImmuneType1 ")
  end
  local val1 = GameVM.Trigger.Player:getPlayerAttr(playerid, CREATUREATTR.CUR_HP)
  threadpool:wait(4)
  local val2 = GameVM.Trigger.Player:getPlayerAttr(playerid, CREATUREATTR.CUR_HP)
  if val1 ~= val2 then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:setImmuneType2 ", val1, val2)
  end
  threadpool:wait(4)
  GameVM.Actor:setImmuneType(playerid, 4, false)
  GameVM.World:despawnActor(objid)
end

function ActorAction:MountActor()
  GameVM.World:setHours(21)
  local pos = self.CommTools:GetPlayPos()
  local ret, objs = GameVM.World:spawnCreature(pos.x + 5, pos.y, pos.z + 5, 3101, 1, false)
  if not ret or not objs[1] then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:mountActor1 ")
  end
  local ret, objs2 = GameVM.World:spawnCreature(pos.x + 6, pos.y + 6, pos.z + 6, 3407, 1, false)
  if not ret or not objs2[1] then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Trigger.Player:mountActor2 ")
  end
  local ret = GameVM.Actor:mountActor(objs[1], objs2[1], 0)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:mountActor3 ")
  end
  local ret, objid = GameVM.Actor:getRidingActorObjId(objs[1])
  if objid ~= objs2[1] then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getRidingActorObjId4 ", objid)
  end
  threadpool:wait(1)
  local ret = GameVM.Actor:mountActor(objs[1], 0, 0)
  if ret ~= ErrorCode.OK then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:mountActor4 ")
  end
  threadpool:wait(1)
  local ret, objid = GameVM.Actor:getRidingActorObjId(objs[1])
  if 0 < objid then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getRidingActorObjId5 ", objid)
  end
  threadpool:wait(1)
  if objs and objs[1] then
    GameVM.World:despawnActor(objs[1])
  end
  if objs and objs2[1] then
    GameVM.World:despawnActor(objs2[1])
  end
  GameVM.World:setHours(12)
end

function ActorAction:SetActionAttrState()
  local playerid = self:getHost()
  for i = 0, 11 do
    local ret = GameVM.Actor:setActionAttrState(playerid, 2 ^ i, false)
    if ret ~= ErrorCode.OK then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Actor:setActionAttrState ")
    end
    threadpool:wait(0.5)
    local ret, state = GameVM.Actor:getActionAttrState(playerid, 2 ^ i)
    if state ~= false then
      self:SetIsSuccessEx(false)
      self:Log("ERROR GameVM.Actor:getActionAttrState ")
    end
    GameVM.Actor:setActionAttrState(playerid, 2 ^ i, true)
  end
end

function ActorAction:TryNavigationToPos()
  local player = self:getHost()
  local pos = GameVM.Trigger.Actor:getPosition(player)
  GameVM.Actor:tryNavigationToPos(player, pos.x + 10, pos.y, pos.z + 10, false, false)
  local success = false
  for i = 1, 20 do
    local tmpPos = GameVM.Trigger.Actor:getPosition(player)
    local distance = GameVM.Trigger.World:calcDistance(tmpPos, pos)
    if distance < 1 then
      success = true
      break
    end
    threadpool:wait(0.5)
  end
  if not success then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:TryNavigationToPos ")
  end
  threadpool:wait(5)
end

function ActorAction:RandomActorID()
  local ret, randomActorID = GameVM.Actor:randomActorID()
  if ErrorCode.OK ~= ret or not DefMgr:getMonsterDef(randomActorID) then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:randomActorID ", randomActorID)
  end
end

function ActorAction:GetBodyAttr()
  local player = self:getHost()
  local ret = GameVM.Actor:getEyeHeight(player)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getEyeHeight ")
  end
  local ret = GameVM.Actor:getEyePosition(player)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getEyePosition ")
  end
  local ret = GameVM.Actor:getBodySize(player)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:getBodySize ")
  end
end

function ActorAction:PlayAct()
  local player = self:getHost()
  local ret = GameVM.Actor:playAct(player, 1)
  if not ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:playAct1 ")
  end
  local objid = self:getMobID()
  local ret = GameVM.Actor:playAct(objid, 1)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:playAct2 ")
  end
end

function ActorAction:SetNickName()
  local objid = self:getMobID()
  local ret = GameVM.Actor:setnickname(objid, "testSetNickName")
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:setnickname ")
  end
  local ret = GameVM.Actor:shownickname(objid, false)
  if ErrorCode.OK ~= ret then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:shownickname ")
  end
end

function ActorAction:ChangeCustomModel()
  local player = self:getHost()
  GameVM.Actor:changeCustomModel(player, "skin_2")
  threadpool:wait(1)
  local newId = GameVM.Trigger.Actor:getActorFacade(player)
  if newId ~= "skin_2" then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:changeCustomModel ")
  end
  GameVM.Actor:recoverinitialModel(player)
  local initialId = GameVM.Trigger.Actor:getActorFacade(player)
  if initialId == "skin_2" then
    self:SetIsSuccessEx(false)
    self:Log("ERROR GameVM.Actor:recoverinitialModel ")
  end
end

function ActorAction:ChangeCustomModel2()
  local horses = {}
  local icont = MonsterCsv:getNum()
  for i = 1, icont do
    local def = MonsterCsv:getByIndex(i - 1)
    if def then
      local horseDef = DefMgr:getHorseDef(def.ID)
      if horseDef and horseDef.HorseType == 3 then
        table.insert(horses, def.ID)
      end
    end
  end
  table.sort(horses, function(a, b)
    return b < a
  end)
  local player = self:getHost()
  for i = 1, #horses do
    GameVM.Actor:changeCustomModel(player, "mob_" .. horses[i])
    ShowGameTips("" .. horses[i], 3)
    threadpool:wait(4)
  end
end

function ActorAction:OnStart()
  self:getFaceDirection()
  self:calcDirectionByDirection()
  self:calcDirectionByAngle()
  self:calcDirectionByYawDirection()
  self:calcDirectionByYawAngle()
  self:appendSpeed()
  self:getActorFacade()
  self:actorHurtArea()
  self:playerHurtArea()
  threadpool:wait(3)
  self:actorHurt()
  self:playerHurt()
  threadpool:wait(3)
  self:IsPlayer()
  self:IsMob()
  self:GetObjType()
  self:IsInAir()
  self:Jump()
  self:KillSelf()
  self:GetCurPlaceDir()
  self:TryMoveToActor()
  self:TryMoveToPos()
  self:TestHP()
  self:TestOxygen()
  self:TestEnchant()
  self:FindNearestBlock()
  self:TestFace()
  self:PlayEffect()
  self:PlaySound()
  self:ClearActorWithId()
  self:SetAttackandImmuneType()
  self:SetActionAttrState()
  self:TryNavigationToPos()
  self:RandomActorID()
  self:MountActor()
  self:GetBodyAttr()
  self:PlayAct()
  self:SetNickName()
  self:ChangeCustomModel()
end

function ActorAction:OnFinish()
  if self.mobid then
    GameVM.World:despawnActor(self.mobid)
    self.mobid = nil
  end
end
