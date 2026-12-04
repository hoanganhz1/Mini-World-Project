g_F3407Data = 0

function F3828_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:setCanRideByPlayer(false)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskTargetHurtee(3, true)
  actor:addAiLeapAtTarget(4, 40, 200, 400)
  actor:addAiTaskAtk(4, 0, true, 1.5)
  actor:addAiTaskBeg(7, 11302, 800)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskWander(10, 1, 60)
  actor:addAiTaskLookIdle(10, 60)
  actor:addAiTaskTempt(3, 1, 11535, false)
  actor:addAiTaskTargetNonTamed(4, 3822, 50)
  actor:addAITargetFollowingPlayer(3, 2, false, 1)
  actor:AITaskTargetSimilar(6, 3407, 200, 16)
end

function F3264_SetAILua(actor, AITask, AITaskTarget)
  F3828_SetAILua(actor, AITask, AITaskTarget)
end

function F3621_SetAILua(actor, AITask, AITaskTarget)
  local AIAngryAtkBack = AILuaCrabAttack:new(actor, 1, 1, 1, 600, 0)
  AITask:addTask(AIAngryAtkBack)
  actor:addAiTaskWander(4, 1.4, 3)
  local AIHideInBlock = AILuaCrabHideInBlock:new(actor, 4, 1, 110, 6, 20)
  AITask:addTask(AIHideInBlock)
  local AIHideInBlock2 = AILuaCrabHideInBlock:new(actor, 4, 1, 346, 6, 20)
  AITask:addTask(AIHideInBlock2)
end

function F3824_SetAILua(actor, AITask, AITaskTarget)
  local AIHideInBlock = AILuaHideInBlock:new(actor, 2, 1, {29, 106}, 6)
  AITask:addTask(AIHideInBlock)
  actor:addAIAtkDestroyBlockTarget(1, 6)
  local AIFearItem = AILuaFearItem:new(actor, 1, 1, 448, 1600)
  AITask:addTask(AIFearItem)
  local AIFearItem1 = AILuaFearItem:new(actor, 1, 1, 11310, 1600)
  AITask:addTask(AIFearItem1)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setWaterMove", false)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskTargetHurtee(3, true)
  actor:addAiTaskAtk(4, 0, true, 1.5)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:addAiTaskWander(8, 1, 20)
  actor:addAILoveBlock(5, 446, 5, 1)
  actor:addAILoveBlock(5, 450, 5, 1)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAIDigBlock(2, 1, 1600, 462, 1, 200, 0, 0)
  actor:addAiTaskTargetNonTamed(4, 3411, 50)
  local AIFleeSun = AILuaFleeSun:new(actor, 6, 1)
  AITask:addTask(AIFleeSun)
  local AIFleeLight = AILuaFleeLight:new(actor, 7, 1)
  AITask:addTask(AIFleeLight)
end

function F3829_OnSpawn(mob)
  local mobBody = mob:getBody()
  if mobBody then
    threadpool:delay(0.1, function()
      mobBody:show(false)
    end)
    threadpool:delay(1, function()
      mob:playAnim(SEQ_SCORPION_DIRLLOUT)
      mobBody:show(true)
      ActorComponentCallModule(mob, "SoundComponent", "playSound", "ent.3825.drill", 1, 1)
    end)
    threadpool:delay(1.8, function()
      mob:stopAnim(SEQ_SCORPION_DIRLLOUT)
    end)
  end
end

function F3824_OnShow(mob)
  mob:setIsHideStatus(false)
  mob:playAnim(SEQ_SCORPION_DIRLLOUT)
  ActorComponentCallModule(mob, "SoundComponent", "playSound", "ent.3825.drill", 1, 1)
  if mob:getBody() then
    mob:getBody():show(true, true)
  end
  threadpool:delay(0.3, function()
    mob:stopAnim(SEQ_SCORPION_DIRLLOUT)
  end)
end

function F3829_SetAILua(actor, AITask, AITaskTarget)
  local AITargetDragPlayer = AILuaTargetDragPlayer:new(actor, 1, 4, 200, 600)
  AITask:addTask(AITargetDragPlayer)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskTargetHurtee(3, true)
  actor:addAiTaskAtk(4, 0, true, 1.5)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:addAiTaskWander(10, 1, 20)
  actor:addAiTaskWatchClosest(4, 600)
end

function F3829_OnDie(mob)
  if mob then
    mob:playAnim(SEQ_SCORPION_DIE)
  end
end

function F3825_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
  actor:addAiTaskWander(10, 1, 20)
  actor:addAiTaskWatchClosest(4, 1600)
end

function F3822_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskWander(7, 1, 20)
  local AITempt = AILuaTempt:new(actor, 6, 2, 1, 11534, false)
  AITask:addTask(AITempt)
  local AIHungryEatBlock = AILuaHungryEatBlock:new(actor, 5, 2, 50, 461, 1500, 50)
  AITask:addTask(AIHungryEatBlock)
  local AIHungryEatBlock = AILuaHungryEatBlock:new(actor, 5, 2, 50, 242, 1500, 50)
  AITask:addTask(AIHungryEatBlock)
  local AIDrinkWater = AILuaDrinkWater:new(actor, 6, 1, 3000, 20)
  AITask:addTask(AIDrinkWater)
  local AIIdleSit = AILuaIdleSit:new(actor, 7, 1, 30000, 120000, 30)
  AITask:addTask(AIIdleSit)
  local AISitInSandStorm = AILuaSitInSandStorm:new(actor, 4, 1)
  AITask:addTask(AISitInSandStorm)
  local AIProjectileAttack = AILuaProjectileAttack:new(actor, 3, 1, 1500, 1, 15075, 1, 0, 1)
  AITask:addTask(AIProjectileAttack)
  local AITargetAngry = AILuaTargetAngry:new(actor, 2, 1, 3)
  AITask:addTask(AITargetAngry)
  local AIAngryAtkBack = AILuaAngryAtkBack:new(actor, 2, 1, 1, 200)
  AITask:addTask(AIAngryAtkBack)
end

function F3823_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
  local AISitInSandStorm = AILuaSitInSandStorm:new(actor, 4, 1)
  AITask:addTask(AISitInSandStorm)
  local AIFollowActor = AILuaFollowActor:new(actor, 5, 1, 1)
  AITask:addTask(AIFollowActor)
  local AICamelStandInPos = AILuaCamelStandInPos:new(actor, 5, 1, 1)
  AITask:addTask(AICamelStandInPos)
  local AIIdleSit = AILuaIdleSit:new(actor, 7, 1, 30000, 120000, 30)
  AITask:addTask(AIIdleSit)
  local AIAngryPanic = AILuaAngryPanic:new(actor, 2, 1, 1)
  AITask:addTask(AIAngryPanic)
  local AITargetAngry = AILuaTargetAngry:new(actor, 3, 1, 3)
  AITask:addTask(AITargetAngry)
  local AIProjectileAttack = AILuaProjectileAttack:new(actor, 3, 1, 1500, 1, 15075, 1, 0, 1)
  AITask:addTask(AIProjectileAttack)
  local AIKickBack = AILuaKickBack:new(actor, 6, 1, 30, 200)
  AITask:addTask(AIKickBack)
  actor:addAiTaskWatchClosest(9, 600)
end

function F3826_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  local AIAbsorbSand = AILuaAbsorbSand:new(actor, 2, 1, 10)
  AITask:addTask(AIAbsorbSand)
  local AIHitByWater = AILuaHitByWater:new(actor, 2, 1)
  AITask:addTask(AIHitByWater)
  local AIAtkInDist = AILuaAtkInDist:new(actor, 3, 1, 1000, 1, 15074, 1, 0, 1)
  AITask:addTask(AIAtkInDist)
  actor:addAiTaskTargetNearest(4, 0, true, 0, 0, 1)
end

function F3827_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  local AIAbsorbSand = AILuaAbsorbSand:new(actor, 1, 1, 10)
  AITask:addTask(AIAbsorbSand)
  local AIHitByWater = AILuaHitByWater:new(actor, 1, 1)
  AITask:addTask(AIHitByWater)
  local AIAtkInDist = AILuaAtkInDist:new(actor, 2, 1, 1000, 1, 15074, 1, 0, 1)
  AITask:addTask(AIAtkInDist)
  actor:addAiTaskTargetOnwnerHurtee(3)
  actor:addAiTaskTargetOnwnerHurter(4)
  actor:addAiTaskTargetHurtee(3, true, false)
  actor:addAiTaskFollowOwner(6, 2, 1000, 200)
end

function F3411_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(3, 1.1)
  actor:addAiTaskWander(5, 1.4, 20)
  actor:addAiTaskLookIdle(6, 60)
  actor:addAiTaskWatchClosest(7, 600)
  actor:addAiTaskBeg(8, 12508, 600)
  actor:addAiTaskTempt(3, 1, 11535, false)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskAtk(2, 0, true, 1.5)
  actor:addAiTaskLayEggInNest(2, 1019, 462, 30, 462)
  actor:addAiTaskEatFeedBlock(4, 1753, 5)
  local AIShedPanic = AILuaShedPanic:new(actor, 3, 1, 1.4, 11303, 30, 3)
  AITask:addTask(AIShedPanic)
  local AISitNearBlock = AILuaSitNearBlock:new(actor, 4, 1, 1600, 462, 30)
  AITask:addTask(AISitNearBlock)
end

function F3825_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
end

function F3224_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
  actor:addAiTaskTargetHurtee(3, true)
  local AILuaSeaSpiritCharacter = AILuaSeaSpiritCharacter:new(actor, 1, 1, 10, 5)
  AITask:addTask(AILuaSeaSpiritCharacter)
  local AILuaSeaSpiritGuard = AILuaSeaSpiritGuard:new(actor, 1, 1, 56, 10)
  AITask:addTask(AILuaSeaSpiritGuard)
  local AILuaSeaSpiritAtkMelee = AILuaSeaSpiritAtkMelee:new(actor, 2, 1, 3, 5, 1.5)
  AITask:addTask(AILuaSeaSpiritAtkMelee)
  local AILuaSeaSpiritDash = AILuaSeaSpiritDash:new(actor, 3, 1, 6, 10, 1.5, 1, 10, 10)
  AITask:addTask(AILuaSeaSpiritDash)
  local AILuaSeaSpiritAtkRemote = AILuaSeaSpiritAtkRemote:new(actor, 4, 1, 16, 11652, 1)
  AITask:addTask(AILuaSeaSpiritAtkRemote)
end

function F3630_SetAILua(actor, AITask, AITaskTarget)
  local AILuaFishConceal = AILuaFishConceal:new(actor, 1, 1, 23, 1600, 4200)
  AITask:addTask(AILuaFishConceal)
end

function F3629_SetAILua(actor, AITask, AITaskTarget)
  local AILuaMobula = AILuaMobula:new(actor, 1, 1, 1600)
  AITask:addTask(AILuaMobula)
end

function F3622_SetAILua(actor, AITask, AITaskTarget)
  local AILuaRandomFly = AILuaRandomFly:new(actor, 3, 1, 5, 15, 20, 60, 10)
  AITask:addTask(AILuaRandomFly)
  local AILuaBirdRest = AILuaBirdRest:new(actor, 3, 1, 50)
  AITask:addTask(AILuaBirdRest)
  local ai = AILuaStealFishBlock:new(actor, 2, 1, 1192, 10)
  AITask:addTask(ai)
  local ai = AILuaSnatchFood:new(actor, 1, 1, 10, 1, 10, 1000)
  AITask:addTask(ai)
  local ai = AILuaAvoidRain:new(actor, 0, 1, 10, 1, 100)
  AITask:addTask(ai)
  actor:addAIBirdFishing(1, 25, 5)
  local aiLuaSeaGullPanic = AILuaSeaGullPanic:new(actor, -1, 1, 1, 11311, 30, 3)
  AITask:addTask(aiLuaSeaGullPanic)
  local aILuaSeaGullDisturbFishing = AILuaSeaGullDisturbFishing:new(actor, 2, 1, 5, 24000)
  AITask:addTask(aILuaSeaGullDisturbFishing)
end

function F3225_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  local AILuaShipProjectileAttack = AILuaShipProjectileAttack:new(actor, 4, 1, true, 1500, 1, 11424, 1, 0, 1)
  AITask:addTask(AILuaShipProjectileAttack)
  local AILuaPirateShipRushStrikeBoat = AILuaPirateShipRushStrikeBoat:new(actor, 3, 1, 1.5, 2000)
  AITask:addTask(AILuaPirateShipRushStrikeBoat)
  local AILuaTargetOnSea = AILuaTargetOnSea:new(actor, 2, 1, 100)
  AITask:addTask(AILuaTargetOnSea)
  local AILuaShipPanic = AILuaShipPanic:new(actor, 1, 1, 20, 1.2, 2000)
  AITask:addTask(AILuaShipPanic)
  local AILuaShipWander = AILuaShipWander:new(actor, 5, 1, 20, 2000)
  AITask:addTask(AILuaShipWander)
end

function F3226_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  local AILuaShipProjectileAttack = AILuaShipProjectileAttack:new(actor, 4, 1, false, 1500, 1, 11424, 1, 0, 2)
  AITask:addTask(AILuaShipProjectileAttack)
  local AILuaPirateShipRushStrikeBoat = AILuaPirateShipRushStrikeBoat:new(actor, 3, 1, 1.5, 2000)
  AITask:addTask(AILuaPirateShipRushStrikeBoat)
  local AILuaTargetOnSea = AILuaTargetOnSea:new(actor, 2, 1, 100)
  AITask:addTask(AILuaTargetOnSea)
  local AILuaShipPanic = AILuaShipPanic:new(actor, 1, 1, 20, 1.2, 2000)
  AITask:addTask(AILuaShipPanic)
  local AILuaShipWander = AILuaShipWander:new(actor, 5, 1, 20, 2000)
  AITask:addTask(AILuaShipWander)
end

function F3625_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskPanic(1, 1.25)
end

function F3624_SetAILua(actor, AITask, AITaskTarget)
  local ai = AILuaLittleHippocampusFollow:new(actor, 3, 5, 3623, 50)
  AITask:addTask(ai)
  local ai = AILuaLittleHippocampusFollow:new(actor, 3, 5, 3625, 50)
  AITask:addTask(ai)
  local ai = AILuaLittleHippocampusAttack:new(actor, 1, 5)
  AITask:addTask(ai)
  local ai = AILuaHippocampusHide:new(actor, 4, 5, 100, {3626, 3628}, 10)
  AITask:addTask(ai)
  local ai = AILuaAquaticFindBlock:new(actor, 3, 1, 246, 10, 100, 100889, true)
  AITask:addTask(ai)
  local ai = AILuaAquaticFindBlock:new(actor, 3, 1, 245, 10, 100, 100889, true)
  AITask:addTask(ai)
  for i = 486, 493 do
    local ai = AILuaAquaticFindBlock:new(actor, 3, 1, i, 10, 100, 100889)
    AITask:addTask(ai)
  end
  actor:addAiTaskFishBeg(2, 12719, 800, false)
end

function F3621_SetAILua(actor, AITask, AITaskTarget)
  local AIAngryAtkBack = AILuaCrabAttack:new(actor, 1, 1, 1, 600, 0)
  AITask:addTask(AIAngryAtkBack)
  actor:addAiTaskWander(4, 1.4, 3)
  local AIHideInBlock = AILuaCrabHideInBlock:new(actor, 4, 1, 110, 6, 20)
  AITask:addTask(AIHideInBlock)
  local AIHideInBlock2 = AILuaCrabHideInBlock:new(actor, 4, 1, 346, 6, 20)
  AITask:addTask(AIHideInBlock2)
end

function F3623_SetAILua(actor, AITask, AITaskTarget)
  local ai = AILuaAquaticFindBlock:new(actor, 3, 4, 246, 10, 100, 100889, true)
  AITask:addTask(ai)
  local ai = AILuaAquaticFindBlock:new(actor, 3, 4, 245, 10, 100, 100889, true)
  AITask:addTask(ai)
  for i = 486, 493 do
    local ai = AILuaAquaticFindBlock:new(actor, 3, 4, i, 10, 100, 100889)
    AITask:addTask(ai)
  end
  local ai = AILuaAquaticWander:new(actor, 5, 4, 80, 5)
  AITask:addTask(ai)
  local ai = AILuaHippocampus:new(actor, 1, 1, 1, 100, true)
  AITask:addTask(ai)
  local ai = AILuaHippocampusHide:new(actor, 3, 1, 100, {3626, 3628}, 10)
  AITask:addTask(ai)
  actor:addAiTaskFishBeg(2, 12719, 800, false)
end

function F3227_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  local AILuaShipProjectileAttack = AILuaShipProjectileAttack:new(actor, 4, 1, false, 1500, 1, 15076, 1, 0, 3)
  AITask:addTask(AILuaShipProjectileAttack)
  local AILuaPirateShipRushStrikeBoat = AILuaPirateShipRushStrikeBoat:new(actor, 3, 1, 1.5, 2000)
  AITask:addTask(AILuaPirateShipRushStrikeBoat)
  local AILuaTargetOnSea = AILuaTargetOnSea:new(actor, 2, 1, 100)
  AITask:addTask(AILuaTargetOnSea)
  local AILuaSpawnBombShip = AILuaSpawnBombShip:new(actor, 1, 1, 20, 2, 50)
  AITask:addTask(AILuaSpawnBombShip)
  local AILuaShipPanic = AILuaShipPanic:new(actor, 1, 1, 20, 1.2, 2000)
  AITask:addTask(AILuaShipPanic)
  local AILuaShipWander = AILuaShipWander:new(actor, 5, 1, 20, 2000)
  AITask:addTask(AILuaShipWander)
end

function F3269_SetAILua(actor, AITask, AITaskTarget)
  F3225_SetAILua(actor, AITask, AITaskTarget)
end

function F3272_SetAILua(actor, AITask, AITaskTarget)
  F3226_SetAILua(actor, AITask, AITaskTarget)
end

function F3273_SetAILua(actor, AITask, AITaskTarget)
  F3227_SetAILua(actor, AITask, AITaskTarget)
end

function F3228_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  local AILuaShipSelfExplosion = AILuaShipSelfExplosion:new(actor, 1, 1, 500, 5, 400, 2)
  AITask:addTask(AILuaShipSelfExplosion)
end

function F3916_SetAILua(actor, AITask, AITaskTarget)
  local AILuaSnowManPanic = AILuaSnowManPanic:new(actor, 2, 2, 100)
  AITask:addTask(AILuaSnowManPanic)
  local AILuaSnowManFollow = AILuaSnowManFollow:new(actor, 1, 2, 1)
  AITask:addTask(AILuaSnowManFollow)
end

function F3914_SetAILua(actor, AITask, AITaskTarget)
  AITask:RestTickRate(2, 1)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  local aiConfig = {
    function(priority)
      AITask:addTask(AILuaPanic:new(actor, priority, 10, 1.5))
    end,
    function(priority)
      AITask:addTask(AILuaFindTreasures:new(actor, priority, BLOCK_SNOWPANE, 7, 60, 30, 1.2, 5))
    end,
    function(priority)
      AITask:addTask(AILuaPreyOn:new(actor, priority - 1, BLOCK_THICK_WITHERED, 10, 150, 50, 1.2, 5, 1, 3))
    end,
    function(priority)
      actor:addAiTaskTempt(priority, 1, 11535, false)
    end,
    function(priority)
      AITask:addTask(AILuaWanderIdle:new(actor, priority, SEQ_SITCHAIR, 50, 240, 150))
    end,
    function(priority)
      actor:addAiTaskWander(priority, 1, 10)
    end
  }
  for i, v in ipairs(aiConfig) do
    v(i)
  end
end

function F3914_Interact(mob, player)
  local itemId = player:getCurToolID()
  if itemId == 12532 then
    AILuaManager:TryCallAllTasks(mob:getAILuaKey(), "TriggerFindTreasures", player)
  end
  return true
end

function F3910_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  AITask:addTask(AILuaSnowHareSeeMobPanic:new(actor, 2, 1, 13, 300, 2, 3914))
  AITask:addTask(AILuaSnowHareSeeMobPanic:new(actor, 2, 1, 13, 300, 2, 3407))
  AITask:addTask(AILuaSnowHarePanic:new(actor, 2, 1, 13, 300, 2))
  AITask:addTask(AILuaPlayLookAround:new(actor, 5, 1, 50, 2400, 40))
  AITask:addTask(AILuaEatBlock:new(actor, 6, 1, 224, 1300, 50, 3000))
  local AITempt = AILuaTempt:new(actor, 3, 2, 1, 11534, false)
  AITask:addTask(AITempt)
  actor:addAiTaskEatFeedBlock(4, 1753, 5)
  actor:addAiTaskWander(7, 1, 2)
  actor:addAiMate(2, 1, 2, 5)
end

function F3254_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  AITask:addTask(AILuaSnowHareSeeMobPanic:new(actor, 2, 1, 13, 300, 2, 3914))
  AITask:addTask(AILuaSnowHareSeeMobPanic:new(actor, 2, 1, 13, 300, 2, 3407))
  AITask:addTask(AILuaSnowHarePanic:new(actor, 2, 1, 13, 300, 2))
  AITask:addTask(AILuaPlayLookAround:new(actor, 5, 1, 50, 2400, 40))
  AITask:addTask(AILuaEatBlock:new(actor, 6, 1, 224, 1300, 50, 3000))
  local AITempt = AILuaTempt:new(actor, 3, 2, 1, 11534, false)
  AITask:addTask(AITempt)
  actor:addAiTaskEatFeedBlock(4, 1753, 5)
  actor:addAiTaskWander(7, 1, 2)
  actor:addAiMate(2, 1, 2, 5)
end

function F3911_SetAILua(actor, AITask, AITaskTarget)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  AITask:addTask(AILuaSnowHareSeeMobPanic:new(actor, 2, 1, 13, 300, 2, 3914))
  AITask:addTask(AILuaSnowHareSeeMobPanic:new(actor, 2, 1, 13, 300, 2, 3407))
  AITask:addTask(AILuaSnowHarePanic:new(actor, 2, 1, 13, 300, 2))
  AITask:addTask(AILuaPlayLookAround:new(actor, 6, 1, 50, 2400, 40))
  AITask:addTask(AILuaEatBlock:new(actor, 5, 1, 224, 1300, 50, 3000))
  local AITempt = AILuaTempt:new(actor, 3, 2, 1, 11534, false)
  AITask:addTask(AITempt)
  actor:addAiTaskEatFeedBlock(4, 1753, 5)
  actor:addAiTaskWander(7, 1, 2)
end
