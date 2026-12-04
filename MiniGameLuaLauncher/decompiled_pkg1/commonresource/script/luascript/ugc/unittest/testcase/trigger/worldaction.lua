local WorldAction = ClassEx("WorldAction", ClassList.TestCaseBase)

function WorldAction:OnStart()
  if not (GameVM and GameVM.Trigger) or not GameVM.Trigger.World then
    self:Log("WorldAction GameVM is nil")
    self:SetIsSuccessEx(false)
    return
  end
  self:DoDefSpawn()
  self:DoTime()
  self:DoGravity()
  self:DoEffect()
  self:DoWeather()
  self:DoSound()
  self:DoCalculate()
  self:DoRay()
  self:DoPlayer()
  self:DoWorldApi()
end

function WorldAction:DoDefSpawn()
  if not GameVM.Trigger.World.getDefSpawn or not GameVM.Trigger.World.setDefSpawn then
    self:Log("WorldAction:DefSpawn getDefSpawn or setDefSpawn is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local originDefSpawnPos = GameVM.Trigger.World:getDefSpawn()
  if originDefSpawnPos.x == 0 and originDefSpawnPos.z == 0 and originDefSpawnPos.y == -1 then
    self:Log("WorldAction:DefSpawn getDefSpawn ", originDefSpawnPos)
    self:SetIsSuccessEx(false)
    return
  end
  local posX = originDefSpawnPos.x + 10
  local posY = originDefSpawnPos.y + 10
  local posZ = originDefSpawnPos.z + 10
  local newDefSpawnPos = {
    x = posX,
    y = posY,
    z = posZ
  }
  local ret = GameVM.Trigger.World:setDefSpawn(newDefSpawnPos)
  if ret == ErrorCode.FAILED then
    self:Log("WorldAction:DefSpawn setDefSpawn ", newDefSpawnPos)
    self:SetIsSuccessEx(false)
    return
  end
  local pos2 = GameVM.Trigger.World:getDefSpawn()
  if not table.equal(newDefSpawnPos, pos2) then
    self:Log("WorldAction:DefSpawn position ", newDefSpawnPos, pos2)
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.Trigger.World:setDefSpawn(originDefSpawnPos)
  if ret == ErrorCode.FAILED then
    self:Log("WorldAction:DefSpawn setDefSpawn origin ", originDefSpawnPos)
    self:SetIsSuccessEx(false)
    return
  end
  self:Log("WorldAction:DefSpawn true")
  self:SetIsSuccessEx(true)
end

function WorldAction:DoTime()
  if not (GameVM.Trigger.World.getHours and GameVM.Trigger.World.setWorldTime) or not GameVM.Trigger.World.getWorldTime then
    self:Log("DoTime getHours or setWorldTime or getWorldTime is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local curHour = GameVM.Trigger.World:getHours()
  if curHour == nil then
    self:Log("DoTime getHours fail")
    self:SetIsSuccessEx(false)
    return
  end
  curHour = curHour + 4
  local ret = GameVM.Trigger.World:setWorldTime(curHour)
  if not ret then
    self:Log("DoTime setWorldTime fail")
    self:SetIsSuccessEx(false)
    return
  end
  local nowHour = GameVM.Trigger.World:getHours()
  if nowHour ~= curHour then
    self:Log("DoTime setWorldTime not equal hours fail")
    self:SetIsSuccessEx(false)
    return
  end
  local worldTime = GameVM.Trigger.World:getWorldTime()
  local curtime = 0
  curtime = WorldMgr:getGameRuleValue(GAMEMAKER_RULE.GMRULE_CURTIME, curtime)
  if worldTime ~= curtime then
    self:Log("DoTime getWorldTime fail")
    self:SetIsSuccessEx(false)
    return
  end
  self:Log("DoTime true")
  self:SetIsSuccessEx(true)
end

function WorldAction:DoGravity()
  if not GameVM.Trigger.World.setGravity or not GameVM.Trigger.World.getGravity then
    self:Log("DoGravity setGravity or getGravity is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local originGravityFactor = GameVM.Trigger.World:getGravity()
  if originGravityFactor < 0.1 or 10 < originGravityFactor then
    self:Log("DoGravity getGravity error")
    self:SetIsSuccessEx(false)
    return
  end
  local newGravityFactor = 10
  GameVM.Trigger.World:setGravity(newGravityFactor)
  local tempGravityFactor = GameVM.Trigger.World:getGravity()
  if newGravityFactor ~= tempGravityFactor then
    self:Log("DoGravity setGravity fail")
    self:SetIsSuccessEx(false)
    return
  end
  GameVM.Trigger.World:setGravity(originGravityFactor)
  self:Log("DoGravity success")
  self:SetIsSuccessEx(true)
end

function WorldAction:DoEffect()
  if not (GameVM.Trigger.World.randomParticleEffectID and GameVM.Trigger.World.setEffectScaleOnPosition and GameVM.Trigger.World.stopEffectOnPosition) or not GameVM.Trigger.World.playEffectOnPosition then
    self:Log("DoEffect randomParticleEffectID or setEffectScaleOnPosition or stopEffectOnPosition or playEffectOnPosition is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local particleId = GameVM.Trigger.World:randomParticleEffectID()
  if particleId == 0 then
    self:Log("DoEffect randomParticleEffectID fail")
    self:SetIsSuccessEx(false)
    return
  end
  local particleDef = DefMgr:getParticleDef(particleId)
  if not particleDef then
    self:Log("DoEffect getParticleDef fail")
    self:SetIsSuccessEx(false)
    return
  end
  local particlesPath = GetValidEffectPath(particleDef.EffectName)
  local posX, posY, posZ = CurMainPlayer:getPosition(0, 0, 0)
  posX, posY, posZ = CoordDivBlock(posX, posY, posZ)
  local playEffectPos = {
    x = posX,
    y = posY,
    z = posZ
  }
  CurWorld:playParticleEffect(posX, posY, posZ, particlesPath, 1, 1)
  threadpool:wait(0.2)
  ret = GameVM.Trigger.World:setEffectScaleOnPosition(playEffectPos, particleId, 5)
  if not ret then
    self:Log("DoEffect setEffectScaleOnPosition fail")
    self:SetIsSuccessEx(false)
    return
  end
  threadpool:wait(0.5)
  ret = GameVM.Trigger.World:stopEffectOnPosition(playEffectPos, particleId)
  if not ret then
    self:Log("DoEffect stopEffectOnPosition")
    self:SetIsSuccessEx(false)
    return
  end
  local particleId2 = GameVM.Trigger.World:randomParticleEffectID()
  if particleId2 == 0 then
    self:Log("DoEffect randomParticleEffectID fail 2 ")
    self:SetIsSuccessEx(false)
    return
  end
  local ret = GameVM.Trigger.World:playEffectOnPosition(playEffectPos, particleId2, 1)
  if not ret then
    self:Log("DoEffect playEffectOnPosition fail")
    self:SetIsSuccessEx(false)
    return
  end
  self:Log("DoEffect true")
  self:SetIsSuccessEx(true)
end

function WorldAction:DoWeather()
  if not (GameVM.Trigger.World.randomWeatherID and GameVM.Trigger.World.getWeather) or not GameVM.Trigger.World.setWeather then
    self:Log("DoWeather randomWeatherID or getWeather or setWeather is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local curWeather = 0
  curWeather = WorldMgr:getGameRuleValue(GAMEMAKER_RULE.GMRULE_WEATHER, curWeather)
  local originWeather = GameVM.Trigger.World:getWeather()
  if curWeather ~= originWeather then
    self:Log("DoWeather getWeather fail")
    self:SetIsSuccessEx(false)
    return
  end
  local weatherId = GameVM.Trigger.World:randomWeatherID()
  if weatherId < 0 or 8 < weatherId then
    self:Log("DoWeather randomWeatherID fail")
    self:SetIsSuccessEx(false)
    return
  end
  local nextWeather = (curWeather + 1) % 3
  GameVM.Trigger.World:setWeather(nextWeather)
  local nowWeather = GameVM.Trigger.World:getWeather()
  if nextWeather ~= nowWeather then
    self:Log("DoWeather setWeather fail")
    self:SetIsSuccessEx(false)
    return
  end
  self:Log("DoWeather true")
  self:SetIsSuccessEx(true)
end

function WorldAction:DoSound()
  if not (GameVM.Trigger.World.randomSoundID and GameVM.Trigger.World.stopSoundEffectOnPos) or not GameVM.Trigger.World.playSoundEffectOnPos then
    self:Log("DoSound randomSoundID or stopSoundEffectOnPos or playSoundEffectOnPos is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local soundId = GameVM.Trigger.World:randomSoundID()
  if soundId == 0 then
    self:Log("DoSound randomSoundID fail")
    self:SetIsSuccessEx(false)
    return
  end
  local posX, posY, posZ = CurMainPlayer:getPosition(0, 0, 0)
  posX, posY, posZ = CoordDivBlock(posX, posY, posZ)
  local playSoundPos = {
    x = posX,
    y = posY,
    z = posZ
  }
  local ret = GameVM.Trigger.World:playSoundEffectOnPos(playSoundPos, soundId, 1, 1, false)
  if ErrorCode.FAILED == ret then
    self:Log("DoSound playSoundEffectOnPos fail")
    self:SetIsSuccessEx(false)
    return
  end
  threadpool:wait(1)
  ret = GameVM.Trigger.World:stopSoundEffectOnPos(playSoundPos, soundId)
  if ErrorCode.FAILED == ret then
    self:Log("DoSound stopSoundEffectOnPos fail")
    self:SetIsSuccessEx(false)
    return
  end
  self:Log("DoSound success")
  self:SetIsSuccessEx(true)
end

function WorldAction:DoCalculate()
  if not (GameVM.Trigger.World.xyzToPos and GameVM.Trigger.World.offsetPos and GameVM.Trigger.World.offsetPosVal and GameVM.Trigger.World.calcHorizontalAngle and GameVM.Trigger.World.calcVerticalAngle and GameVM.Trigger.World.calcDirectionByPos2Pos and GameVM.Trigger.World.calcDirectionByCoord and GameVM.Trigger.World.calcDirectionByAngle and GameVM.Trigger.World.normalizeDir and GameVM.Trigger.World.dirToVector) or not GameVM.Trigger.World.calcDirectionToPos then
    self:Log("DoCalculate fail")
    self:SetIsSuccessEx(false)
    return
  end
  local x = 1
  local y = 1
  local z = 1
  local pos = GameVM.Trigger.World:xyzToPos(x, y, z)
  if pos.x ~= x or pos.y ~= y or pos.z ~= z then
    self:Log("DoCalculate xyzToPos fail")
    self:SetIsSuccessEx(false)
    return
  end
  local offsetPos = GameVM.Trigger.World:offsetPos(pos, x, y, z)
  if offsetPos.x ~= pos.x or offsetPos.y ~= pos.y or offsetPos.z ~= pos.z then
    self:Log("DoCalculate offsetPos fail")
    self:SetIsSuccessEx(false)
    return
  end
  local offsetPos1 = GameVM.Trigger.World:offsetPosVal(offsetPos, x, y, z)
  if offsetPos1.x ~= offsetPos.x + x or offsetPos1.y ~= offsetPos.y + y or offsetPos1.z ~= offsetPos.z + z then
    self:Log("DoCalculate offsetPosVal fail")
    self:SetIsSuccessEx(false)
    return
  end
  local srcPos1 = {
    x = 1,
    y = 1,
    z = 1
  }
  local dstPos1 = {
    x = 10,
    y = 10,
    z = 10
  }
  local dstPos2 = {
    x = 1,
    y = -1,
    z = -1
  }
  local ret = GameVM.Trigger.World:calcHorizontalAngle(srcPos1, dstPos1)
  if 0.001 < ret then
    self:Log("DoCalculate calcHorizontalAngle fail 1 ")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.Trigger.World:calcHorizontalAngle(srcPos1, dstPos2)
  if 0.001 < ret - 90 then
    self:Log("DoCalculate calcHorizontalAngle fail 2 ")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.Trigger.World:calcVerticalAngle(srcPos1, dstPos1)
  if 0.001 < ret then
    self:Log("DoCalculate calcVerticalAngle fail 1 ")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.Trigger.World:calcVerticalAngle(srcPos1, dstPos2)
  if 0.001 < ret - 90 then
    self:Log("DoCalculate calcVerticalAngle fail 2 ")
    self:SetIsSuccessEx(false)
    return
  end
  local dirPos1 = {
    x = 5,
    y = 5,
    z = -5
  }
  local dirPos2 = {
    x = -10,
    y = 10,
    z = 10
  }
  local dirRes = GameVM.Trigger.World:calcDirectionByPos2Pos(dirPos1, dirPos2)
  if dirRes.x ~= -15 or dirRes.y ~= 5 or dirRes.z ~= 15 then
    self:Log("DoCalculate calcDirectionByPos2Pos fail ")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.Trigger.World:calcDirectionByCoord(dirPos1)
  if ret.x.x ~= dirPos1.x or ret.x.y ~= dirPos1.y or ret.x.z ~= dirPos1.z then
    self:Log("DoCalculate calcDirectionByCoord fail ")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.Trigger.World:calcDirectionByAngle(0, 0)
  if ret.x ~= 0 or ret.y ~= 0 or ret.z ~= 1 then
    self:Log("DoCalculate calcDirectionByAngle fail ")
    self:SetIsSuccessEx(false)
    return
  end
  local dir = {
    x = 3,
    y = 6,
    z = 6
  }
  ret = GameVM.Trigger.World:dirToVector(dir, 8)
  ret = GameVM.Trigger.World:calcDirectionToPos({
    x = 1,
    y = 1,
    z = 1
  }, dir, 10)
  self:Log("DoCalculate true ")
  self:SetIsSuccessEx(true)
end

function WorldAction:DoRay()
  if not GameVM.Trigger.World.getRayLength or not GameVM.Trigger.World.getRayBlock then
    self:Log("DoRay getRayLength or getRayBlock is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local posX, posY, posZ = CurMainPlayer:getPosition(0, 0, 0)
  posX, posY, posZ = CoordDivBlock(posX, posY, posZ)
  local rayDstPos = {
    x = posX,
    y = posY,
    z = posZ
  }
  local dstY = posY + 10
  local raySrcPos = {
    x = posX,
    y = dstY,
    z = posZ
  }
  local rayRange = 100
  local ret = GameVM.Trigger.World:getRayLength(raySrcPos, rayDstPos, rayRange)
  local rayLength = CurWorld:getRayLength(posX * 100, dstY * 100, posZ * 100, posX * 100, posY * 100, posZ * 100, rayRange * 100)
  if math.abs(ret - rayLength) > 0.01 then
    self:Log("DoRay getRayLength fail")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.Trigger.World:getRayBlock(raySrcPos, FACE_DIRECTION.DIR_NEG_Y, rayRange)
  if not ret then
    self:Log("DoRay getRayBlock fail")
    self:SetIsSuccessEx(false)
    return
  end
  local underfootPos = posY - 1
  local blockId = CurWorld:getBlockID(posX, underfootPos, posZ)
  if ret ~= blockId then
    self:Log("DoRay getRayBlock fail 2 ", ret, blockId)
    self:SetIsSuccessEx(false)
    return
  end
  self:Log("DoRay true")
  self:SetIsSuccessEx(true)
end

function WorldAction:DoPlayer()
  if not GameVM.Trigger.World.getPlayerTotal or not GameVM.Trigger.World.getAllPlayers then
    self:Log("DoPlayer getPlayerTotal or getAllPlayers is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local playerCount = GameVM.Trigger.World:getPlayerTotal()
  if playerCount == 0 then
    self:Log("DoPlayer getPlayerTotal fail")
    self:SetIsSuccessEx(false)
    return
  end
  local group = GameVM.Trigger.World:getAllPlayers()
  if not group then
    self:Log("DoPlayer getAllPlayers fail")
    self:SetIsSuccessEx(false)
    return
  end
  self:Log("DoPlayer true")
  self:SetIsSuccessEx(true)
end

function WorldAction:DoWorldApi()
  if not GameVM.World then
    return
  end
  if not (GameVM.World.isDaytime and GameVM.World.isCustomGame and GameVM.World.isCreativeMode and GameVM.World.isGodMode and GameVM.World.isExtremityMode and GameVM.World.isFreeMode and GameVM.World.isSurviveMode and GameVM.World.isCreateRunMode and GameVM.World.isGameMakerMode) or not GameVM.World.isGameMakerRunMode then
    self:Log("DoWorldApi api is nil 1")
    self:SetIsSuccessEx(false)
    return
  end
  local actorManage = CurWorld:getActorMgr()
  local ret = GameVM.World:isDaytime()
  ret = GameVM.World:isCustomGame()
  ret = GameVM.World:isCreativeMode()
  ret = GameVM.World:isGodMode()
  ret = GameVM.World:isExtremityMode()
  ret = GameVM.World:isFreeMode()
  ret = GameVM.World:isSurviveMode()
  ret = GameVM.World:isCreateRunMode()
  ret = GameVM.World:isGameMakerMode()
  ret = GameVM.World:isGameMakerRunMode()
  if not (GameVM.World.getCameraEditState and GameVM.World.setCameraEditState) or not GameVM.World.getCustomCameraConfig then
    self:Log("DoWorldApi getCameraEditState or setCameraEditState or getCustomCameraConfig is nil")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.World:setCameraEditState(CameraEditState.CAMERA_EDIT_STATE_EDIT)
  if ErrorCode.OK ~= ret then
    self:Log("DoWorldApi setCameraEditState fail")
    self:SetIsSuccessEx(false)
    return
  end
  local editState
  ret, editState = GameVM.World:getCameraEditState()
  if editState ~= CameraEditState.CAMERA_EDIT_STATE_EDIT then
    self:Log("DoWorldApi getCameraEditState fail")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.World:setCameraEditState(CameraEditState.CAMERA_EDIT_STATE_NULL)
  if ErrorCode.OK ~= ret then
    self:Log("DoWorldApi setCameraEditState fail 1 ")
    self:SetIsSuccessEx(false)
    return
  end
  local camereConfig
  ret, camereConfig = GameVM.World:getCustomCameraConfig()
  if ErrorCode.FAILED == ret then
    self:Log("DoWorldApi getCustomCameraConfig fail")
    self:SetIsSuccessEx(false)
    return
  end
  if not camereConfig.getCameraLookDir then
    self:Log("DoWorldApi getCustomCameraConfig fail 2")
    self:SetIsSuccessEx(false)
    return
  end
  local lookDir = camereConfig:getCameraLookDir()
  if type(lookDir) ~= "userdata" then
    self:Log("DoWorldApi getCameraLookDir fail ")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.World.getRangeXZ then
    self:Log("DoWorldApi getRangeXZ is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local sx, sz, ex, ez
  ret, sx, sz, ex, ez = GameVM.World:getRangeXZ()
  if ErrorCode.FAILED == ret then
    self:Log("DoWorldApi getRangeXZ fail")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.World.getActorsByBox then
    self:Log("DoWorldApi getActorsByBox is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local posX, posY, posZ = CurMainPlayer:getPosition(0, 0, 0)
  posX, posY, posZ = CoordDivBlock(posX, posY, posZ)
  local delty = 10
  local exporb = 8
  local num, objArr
  ret, num, objArr = GameVM.World:getActorsByBox(exporb, posX - delty, posY, posZ - delty, posX + delty, posY, posZ + delty)
  if ErrorCode.FAILED == ret then
    self:Log("DoWorldApi getActorsByBox fail")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.World.getAllPlayers or not GameVM.World.randomOnePlayer then
    self:Log("DoWorldApi getAllPlayers or randomOnePlayer is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local playerNum, playerArr
  ret, playerNum, playerArr = GameVM.World:getAllPlayers(0)
  if ErrorCode.FAILED == ret then
    self:Log("DoWorldApi getAllPlayers fail")
    self:SetIsSuccessEx(false)
    return
  end
  local randomUin
  ret, randomUin = GameVM.World:randomOnePlayer()
  if ErrorCode.FAILED == ret then
    self:Log("DoWorldApi randomOnePlayer fail")
    self:SetIsSuccessEx(false)
    return
  end
  if not (GameVM.World.despawnActor and GameVM.World.spawnCreature) or not GameVM.World.despawnCreature then
    self:Log("DoWorldApi despawnActor or spawnCreature or despawnCreature is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local pigObjId
  ret, pigObjId = GameVM.World:spawnCreature(posX + 1, posY, posZ, 3402, 1, false)
  if ErrorCode.FAILED == ret or #pigObjId ~= 1 then
    self:Log("DoWorldApi spawnCreature fail")
    self:SetIsSuccessEx(false)
    return
  end
  local pigActor = actorManage:findMobByWID(pigObjId[1])
  if not pigActor then
    self:Log("DoWorldApi spawnCreature fail 2 ")
    self:SetIsSuccessEx(false)
    return
  end
  threadpool:wait(0.5)
  ret = GameVM.World:despawnCreature(pigObjId[1])
  if ErrorCode.FAILED == ret then
    self:Log("DoWorldApi despawnCreature fail")
    self:SetIsSuccessEx(false)
    return
  end
  pigActor = actorManage:findMobByWID(pigObjId[1])
  if pigActor then
    self:Log("DoWorldApi despawnCreature fail 2 ")
    self:SetIsSuccessEx(false)
    return
  end
  if not (GameVM.World.spawnItem and GameVM.World.despawnItemByBox) or not GameVM.World.despawnItemByObjid then
    self:Log("DoWorldApi spawnItem or despawnItemByBox or despawnItemByObjid is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local itemObjId
  ret, itemObjId = GameVM.World:spawnItem(posX + 2, posY, posZ, 1082, 1)
  if ErrorCode.FAILED == ret then
    self:Log("DoWorldApi spawnItem fail")
    self:SetIsSuccessEx(false)
    return
  end
  local itemEngineObjId
  ret, itemEngineObjId = GameVM.World:spawnItem(posX, posY, posZ + 2, 1089, 1)
  if ErrorCode.FAILED == ret then
    self:Log("DoWorldApi spawnItem fail")
    self:SetIsSuccessEx(false)
    return
  end
  local itemObjActor = actorManage:findActorByWID(itemObjId)
  if not itemObjActor then
    self:Log("DoWorldApi spawnItem fail 1 ")
    self:SetIsSuccessEx(false)
    return
  end
  local itemEngineObjActor = actorManage:findActorByWID(itemEngineObjId)
  if not itemEngineObjActor then
    self:Log("DoWorldApi spawnItem fail 2 ")
    self:SetIsSuccessEx(false)
    return
  end
  threadpool:wait(0.5)
  ret = GameVM.World:despawnItemByObjid(itemObjId)
  if ErrorCode.FAILED == ret then
    self:Log("DoWorldApi despawnItemByObjid fail")
    self:SetIsSuccessEx(false)
    return
  end
  itemObjActor = actorManage:findActorByWID(itemObjId)
  if itemObjActor then
    self:Log("DoWorldApi despawnItemByObjid fail 1 ")
    self:SetIsSuccessEx(false)
    return
  end
  ret = GameVM.World:despawnItemByBox(posX - delty, posY - delty, posZ - delty, posX + delty, posY + delty, posZ + delty)
  if ErrorCode.FAILED == ret then
    self:Log("DoWorldApi despawnItemByBox fail")
    self:SetIsSuccessEx(false)
    return
  end
  threadpool:wait(0.5)
  itemEngineObjActor = actorManage:findActorByWID(itemEngineObjId)
  if itemEngineObjActor then
    self:Log("DoWorldApi despawnItemByBox fail 1 ")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.World.spawnProjectile or not GameVM.World.spawnProjectileByDir then
    self:Log("DoWorldApi spawnProjectile or spawnProjectileByDir is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local backetballId = ActorBasketBall:getitemid()
  local backetballObjId
  ret, backetBallObjId = GameVM.World:spawnProjectileByDir(false, backetballId, posX, posY, posZ, 15, 5, 0, 100)
  if ErrorCode.FAILED == ret then
    self:Log("DoWorldApi spawnProjectileByDir fail")
    self:SetIsSuccessEx(false)
    return
  end
  local backetballActor = actorManage:findActorByWID(backetBallObjId)
  if not backetballActor then
    self:Log("DoWorldApi spawnProjectileByDir fail 2 ")
    self:SetIsSuccessEx(false)
    return
  end
  threadpool:wait(0.5)
  if not (GameVM.World.playParticalEffect and GameVM.World.stopEffectOnPosition and GameVM.World.setEffectScaleOnPosition) or not GameVM.World.randomParticleEffectID then
    self:Log("DoWorldApi playParticalEffect or stopEffectOnPosition or setEffectScaleOnPosition or randomParticleEffectID is nil")
    self:SetIsSuccessEx(false)
    return
  end
  if not (GameVM.World.randomSoundID and GameVM.World.playSoundEffectOnPos) or not GameVM.World.stopSoundEffectOnPos then
    self:Log("DoWorldApi randomSoundID or playSoundEffectOnPos or stopSoundEffectOnPos is nil")
    self:SetIsSuccessEx(false)
    return
  end
  if not GameVM.World.getLightByPos or not GameVM.World.setBlockLightEx then
    self:Log("DoWorldApi getLightByPos or setBlockLightEx is nil")
    self:SetIsSuccessEx(false)
    return
  end
  local lightValue = 13
  CurWorld:setBlockLightEx(posX, posY, posZ, lightValue, true)
  local lightStrong
  ret, lightStrong = GameVM.World:getLightByPos(posX, posY, posZ)
  if ErrorCode.FAILED == ret then
    self:Log("DoWorldApi getLightByPos fail", lightStrong)
    self:SetIsSuccessEx(false)
    return
  end
  self:Log("DoWorldApi true")
  self:SetIsSuccessEx(true)
end

function WorldAction:OnFinish()
end
