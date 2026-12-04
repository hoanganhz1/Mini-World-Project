g_MonsterEatMutate = {
  [466] = {
    {16, 3421}
  },
  [467] = {
    {16, 3423}
  },
  [468] = {
    {20, 3424}
  }
}
g_ButterflyToItemID = {
  [3885] = 144,
  [3886] = 145,
  [3887] = 146,
  [3888] = 147,
  [3889] = 148,
  [3890] = 149,
  [3255] = 200421
}

function getButterFlyChangeBlockIdRandom(targetId)
  local butterFly_ChangeBlockIDs = {
    [224] = {
      308,
      313,
      309,
      302,
      310,
      301,
      311,
      300,
      303,
      304,
      307,
      312,
      312,
      200417
    }
  }
  local tab = butterFly_ChangeBlockIDs[targetId] or {}
  local idx = math.random(1, table.getn(tab))
  return tab[idx] or 0
end

local function ActorComponentCallModule(pActor, componentName, functionName, ...)
  if not pActor then
    print(functionName .. " ActorComponentCallModule pActor null")
    assert(0)
    return
  end
  if pActor[functionName] then
    local method = pActor[functionName]
    local ret = {
      method(pActor, ...)
    }
    return ret[1]
  else
    local compBase = pActor:GetComponentByName(componentName)
    if compBase then
      local comp = tolua.cast(compBase, componentName)
      if comp and comp[functionName] then
        local method = comp[functionName]
        local ret = {
          method(comp, ...)
        }
        return ret[1]
      end
    end
  end
  print(functionName .. "can not find. ActorComponentCallModule failed")
  assert(0)
end

function MonsterMutate(monsterid, blockid)
  if g_MonsterEatMutate[blockid] ~= nil then
    local prob = math.random(0, 100)
    local probtable = g_MonsterEatMutate[blockid]
    for i = 1, #probtable do
      if prob < probtable[i][1] then
        return probtable[i][2]
      else
        prob = prob - probtable[i][1]
      end
    end
  end
  return 0
end

TamedAnimal_RequestReview = -1

function Chicken_OnTick(mob)
  if mob:isAdult() then
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 12052, 1)
  end
end

function Penguin_OnTick(mob)
  if mob:isAdult() then
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 12053, 1)
  end
end

function Nian_OnTick(mob)
  local prob = math.random(0, 10)
  if prob < 3 then
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 12567, 1)
    ActorComponentCallModule(mob, "SoundComponent", "playSound", "ent.3606.egg", 1, 1)
  elseif prob < 7 then
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 12568, 1)
    ActorComponentCallModule(mob, "SoundComponent", "playSound", "ent.3606.egg", 1, 1)
  elseif prob < 9 then
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 12837, 1)
    ActorComponentCallModule(mob, "SoundComponent", "playSound", "ent.3606.egg", 1, 1)
  end
end

function InitBreedingItem()
  MobAddBreedingItem(0, 0, 0)
  MobAddBreedingItem(3400, 11534, 2)
  MobAddBreedingItem(3813, 11534, 2)
  MobAddBreedingItem(3401, 11534, 2)
  MobAddBreedingItem(3812, 11534, 2)
  MobAddBreedingItem(3891, 11534, 1)
  MobAddBreedingItem(3402, 11534, 2)
  MobAddBreedingItem(3402, 11535, 2)
  MobAddBreedingItem(3811, 11534, 2)
  MobAddBreedingItem(3811, 11535, 2)
  MobAddBreedingItem(3403, 228, 3)
  MobAddBreedingItem(3403, 11534, 2)
  MobAddBreedingItem(3814, 11534, 2)
  MobAddBreedingItem(3246, 228, 3)
  MobAddBreedingItem(3246, 11534, 2)
  MobAddBreedingItem(3247, 228, 3)
  MobAddBreedingItem(3247, 11534, 2)
  MobAddBreedingItem(3412, 11535, 2)
  MobAddBreedingItem(3405, 11535, 1)
  MobAddBreedingItem(3820, 11535, 1)
  MobAddBreedingItem(3823, 11534, 1)
  MobAddBreedingItem(3406, 11535, 2)
  MobAddBreedingItem(3406, 11535, 1)
  MobAddBreedingItem(3818, 11535, 1)
  MobAddBreedingItem(3409, 11535, 2)
  MobAddBreedingItem(3819, 11535, 2)
  MobAddBreedingItem(3411, 11534, 2)
  MobAddBreedingItem(3411, 11535, 2)
  MobAddBreedingItem(3817, 11534, 1)
  MobAddBreedingItem(3817, 11535, 1)
  MobAddBreedingItem(3410, 11534, 1)
  MobAddBreedingItem(3410, 11535, 1)
  MobAddBreedingItem(3421, 11534, 2)
  MobAddBreedingItem(3893, 11534, 2)
  MobAddBreedingItem(3422, 11534, 1)
  MobAddBreedingItem(3423, 11534, 2)
  MobAddBreedingItem(3894, 11534, 2)
  MobAddBreedingItem(3870, 11534, 2)
  MobAddBreedingItem(3870, 11535, 2)
  MobAddBreedingItem(3895, 11534, 2)
  MobAddBreedingItem(3895, 11535, 2)
  MobAddBreedingItem(3871, 11534, 1)
  MobAddBreedingItem(3871, 11535, 1)
  MobAddBreedingItem(3407, 11535, 2)
  MobAddBreedingItem(3809, 11535, 1)
  MobAddBreedingItem(3248, 11535, 2)
  MobAddBreedingItem(3250, 11535, 2)
  MobAddBreedingItem(3252, 11535, 2)
  MobAddBreedingItem(3249, 11535, 1)
  MobAddBreedingItem(3251, 11535, 1)
  MobAddBreedingItem(3253, 11535, 1)
  MobAddBreedingItem(3408, 11535, 1)
  MobAddBreedingItem(3810, 11535, 1)
  MobAddBreedingItem(3414, 12500, 1)
  MobAddBreedingItem(3415, 12500, 1)
  MobAddBreedingItem(3600, 12520, 2)
  MobAddBreedingItem(3600, 12518, 2)
  MobAddBreedingItem(3600, 12519, 2)
  MobAddBreedingItem(3600, 12703, 2)
  MobAddBreedingItem(3600, 12704, 2)
  MobAddBreedingItem(3850, 12520, 2)
  MobAddBreedingItem(3850, 12518, 2)
  MobAddBreedingItem(3850, 12519, 2)
  MobAddBreedingItem(3850, 12703, 2)
  MobAddBreedingItem(3850, 12704, 2)
  MobAddBreedingItem(3509, 980, 1)
  MobAddBreedingItem(3124, 12553, 1)
  MobAddBreedingItem(3125, 12557, 1)
  MobAddBreedingItem(3126, 12552, 1)
  MobAddBreedingItem(3430, 11329, 1)
  MobAddBreedingItem(3431, 11329, 1)
  MobAddBreedingItem(3432, 11329, 1)
  MobAddBreedingItem(3433, 12503, 1)
  MobAddBreedingItem(3434, 12503, 1)
  MobAddBreedingItem(3435, 12503, 1)
  MobAddBreedingItem(3436, 11211, 1)
  MobAddBreedingItem(3437, 11211, 1)
  MobAddBreedingItem(3438, 11211, 1)
  MobAddBreedingItem(3439, 241, 1)
  MobAddBreedingItem(3440, 241, 1)
  MobAddBreedingItem(3441, 241, 1)
  MobAddBreedingItem(3442, 228, 1)
  MobAddBreedingItem(3443, 228, 1)
  MobAddBreedingItem(3444, 228, 1)
  MobAddBreedingItem(3445, 12520, 1)
  MobAddBreedingItem(3446, 12520, 1)
  MobAddBreedingItem(3447, 12520, 1)
  MobAddBreedingItem(3454, 12521, 1)
  MobAddBreedingItem(3455, 12521, 1)
  MobAddBreedingItem(3456, 12521, 1)
  MobAddBreedingItem(3457, 236, 1)
  MobAddBreedingItem(3458, 236, 1)
  MobAddBreedingItem(3459, 236, 1)
  MobAddBreedingItem(3460, 11404, 1)
  MobAddBreedingItem(3461, 11404, 1)
  MobAddBreedingItem(3462, 11404, 1)
  MobAddBreedingItem(3469, 12517, 1)
  MobAddBreedingItem(3470, 12517, 1)
  MobAddBreedingItem(3471, 12517, 1)
  MobAddBreedingItem(3478, 302, 1)
  MobAddBreedingItem(3479, 302, 1)
  MobAddBreedingItem(3480, 302, 1)
  MobAddBreedingItem(3483, 236, 1)
  MobAddBreedingItem(3484, 236, 1)
  MobAddBreedingItem(3485, 236, 1)
  MobAddBreedingItem(3486, 11310, 1)
  MobAddBreedingItem(3487, 11310, 1)
  MobAddBreedingItem(3488, 236, 1)
  MobAddBreedingItem(3489, 236, 1)
  MobAddBreedingItem(3490, 12521, 1)
  MobAddBreedingItem(3491, 12521, 1)
  MobAddBreedingItem(3491, 12705, 1)
  MobAddBreedingItem(3491, 12706, 1)
  MobAddBreedingItem(3492, 12521, 1)
  MobAddBreedingItem(3492, 12705, 1)
  MobAddBreedingItem(3492, 12706, 1)
  MobAddBreedingItem(3495, 12500, 1)
  MobAddBreedingItem(3496, 12500, 1)
  MobAddBreedingItem(3497, 12500, 1)
  MobAddBreedingItem(4500, 236, 1)
  MobAddBreedingItem(4501, 236, 1)
  MobAddBreedingItem(4502, 236, 1)
  MobAddBreedingItem(4503, 236, 1)
  MobAddBreedingItem(4504, 12515, 1)
  MobAddBreedingItem(4505, 12515, 1)
  MobAddBreedingItem(4506, 12515, 1)
  MobAddBreedingItem(4507, 12515, 1)
  MobAddBreedingItem(4509, 11329, 1)
  MobAddBreedingItem(4510, 11329, 1)
  MobAddBreedingItem(4512, 12525, 1)
  MobAddBreedingItem(4513, 12525, 1)
  MobAddBreedingItem(4514, 12525, 1)
  MobAddBreedingItem(4515, 12525, 1)
  MobAddBreedingItem(4517, 11329, 1)
  MobAddBreedingItem(4518, 11329, 1)
  MobAddBreedingItem(4520, 11329, 1)
  MobAddBreedingItem(4521, 11329, 1)
  MobAddBreedingItem(4523, 11329, 1)
  MobAddBreedingItem(4525, 12525, 1)
  MobAddBreedingItem(4526, 12525, 1)
  MobAddBreedingItem(4528, 12520, 1)
  MobAddBreedingItem(4529, 12520, 1)
  MobAddBreedingItem(4531, 12519, 1)
  MobAddBreedingItem(4532, 12519, 1)
  MobAddBreedingItem(4533, 12519, 1)
  MobAddBreedingItem(4535, 11326, 1)
  MobAddBreedingItem(4536, 11326, 1)
  MobAddBreedingItem(4537, 11326, 1)
  MobAddBreedingItem(4539, 12565, 1)
  MobAddBreedingItem(4540, 12565, 1)
  MobAddBreedingItem(4541, 12565, 1)
  MobAddBreedingItem(4543, 12527, 1)
  MobAddBreedingItem(4544, 12527, 1)
  MobAddBreedingItem(4545, 12527, 1)
  MobAddBreedingItem(4547, 12574, 1)
  MobAddBreedingItem(4548, 12574, 1)
  MobAddBreedingItem(4550, 12549, 1)
  MobAddBreedingItem(4551, 12549, 1)
  MobAddBreedingItem(4553, 12601, 1)
  MobAddBreedingItem(4554, 12601, 1)
  MobAddBreedingItem(4556, 12518, 1)
  MobAddBreedingItem(4560, 12531, 1)
  MobAddBreedingItem(4561, 12531, 1)
  MobAddBreedingItem(4562, 12531, 1)
  MobAddBreedingItem(4564, 12530, 1)
  MobAddBreedingItem(4565, 12530, 1)
  MobAddBreedingItem(4566, 12530, 1)
  MobAddBreedingItem(4572, 302, 1)
  MobAddBreedingItem(4573, 302, 1)
  MobAddBreedingItem(4574, 302, 1)
  MobAddBreedingItem(4580, 12520, 1)
  MobAddBreedingItem(4580, 12703, 1)
  MobAddBreedingItem(4580, 12704, 1)
  MobAddBreedingItem(4581, 12520, 1)
  MobAddBreedingItem(4581, 12703, 1)
  MobAddBreedingItem(4581, 12704, 1)
  MobAddBreedingItem(4583, 12508, 1)
  MobAddBreedingItem(4584, 12508, 1)
  MobAddBreedingItem(4585, 12508, 1)
  MobAddBreedingItem(4587, 12516, 1)
  MobAddBreedingItem(4588, 12516, 1)
  MobAddBreedingItem(4590, 12500, 1)
  MobAddBreedingItem(4591, 12500, 1)
  MobAddBreedingItem(4592, 12500, 1)
  MobAddBreedingItem(4594, 12500, 1)
  MobAddBreedingItem(4595, 12500, 1)
  MobAddBreedingItem(4596, 12500, 1)
  MobAddBreedingItem(4598, 11310, 1)
  MobAddBreedingItem(4602, 12610, 1)
  MobAddBreedingItem(4603, 12610, 1)
  MobAddBreedingItem(4606, 12525, 1)
  MobAddBreedingItem(4607, 12525, 1)
  MobAddBreedingItem(4608, 12525, 1)
  MobAddBreedingItem(4610, 11599, 1)
  MobAddBreedingItem(4611, 11599, 1)
  MobAddBreedingItem(4612, 11599, 1)
  MobAddBreedingItem(4614, 12525, 1)
  MobAddBreedingItem(4615, 12525, 1)
  MobAddBreedingItem(4616, 12525, 1)
  MobAddBreedingItem(4619, 12522, 1)
  MobAddBreedingItem(4620, 12522, 1)
  MobAddBreedingItem(4624, 12601, 1)
  MobAddBreedingItem(4625, 12601, 1)
  MobAddBreedingItem(4628, 11599, 1)
  MobAddBreedingItem(4629, 11599, 1)
  MobAddBreedingItem(4632, 12500, 1)
  MobAddBreedingItem(4633, 12500, 1)
  MobAddBreedingItem(4634, 12500, 1)
  MobAddBreedingItem(4636, 12503, 1)
  MobAddBreedingItem(4637, 12503, 1)
  MobAddBreedingItem(3912, 763, 1)
  MobAddBreedingItem(3912, 11534, 2)
  MobAddBreedingItem(3913, 11534, 2)
  MobAddBreedingItem(4644, 11310, 1)
  MobAddBreedingItem(4645, 12503, 1)
  MobAddBreedingItem(4648, 12500, 1)
  MobAddBreedingItem(4650, 12503, 1)
  MobAddBreedingItem(4654, 11226, 1)
  MobAddBreedingItem(4656, 12500, 1)
  MobAddBreedingItem(4660, 12516, 1)
  MobAddBreedingItem(4662, 12518, 1)
  MobAddBreedingItem(3910, 11534, 2)
  MobAddBreedingItem(3911, 11534, 2)
  MobAddBreedingItem(3254, 11534, 2)
  MobAddBreedingItem(3254, 200411, 1)
  MobAddBreedingItem(3413, 11535, 2)
  MobAddBreedingItem(3818, 11535, 2)
  MobAddBreedingItem(3914, 11535, 1)
  MobAddBreedingItem(3416, 11534, 1)
  MobAddBreedingItem(3417, 11534, 1)
  MobAddBreedingItem(3822, 11534, 1)
  MobAddBreedingItem(3881, 11535, 1)
  MobAddBreedingItem(3882, 11534, 1)
  MobAddBreedingItem(3883, 11534, 1)
  MobAddBreedingItem(3884, 11534, 1)
  MobAddBreedingItem(3624, 12719, 2)
  MobAddBreedingItem(3625, 12719, 1)
end

function InitMobGrowTime()
  MobAddGrowTime(0, 0, 0)
  MobAddGrowTime(3813, -18000, -600)
  MobAddGrowTime(3811, -24000, -1200)
  MobAddGrowTime(3812, -30000, -1800)
  MobAddGrowTime(3814, -24000, -1200)
  MobAddGrowTime(3809, -24000, -1200)
  MobAddGrowTime(3810, -24000, -1200)
  MobAddGrowTime(3819, -18000, -600)
  MobAddGrowTime(3817, -30000, -1800)
  MobAddGrowTime(3820, -30000, -1800)
  MobAddGrowTime(3818, -30000, -1800)
  MobAddGrowTime(3893, -18000, -600)
  MobAddGrowTime(3894, -18000, -600)
  MobAddGrowTime(3895, -24000, -1200)
  MobAddGrowTime(3913, -30000, -1800)
  MobAddGrowTime(3911, -18000, -600)
  MobAddGrowTime(3624, -24000, -1200)
  MobAddGrowTime(3850, -24000, -1200)
end

function InitMobLoveTime()
  MobAddLoveCD(0, 0)
  MobAddLoveCD(3400, 9600)
  MobAddLoveCD(3402, 12000)
  MobAddLoveCD(3401, 14400)
  MobAddLoveCD(3403, 12000)
  MobAddLoveCD(3407, 12000)
  MobAddLoveCD(3408, 12000)
  MobAddLoveCD(3409, 9600)
  MobAddLoveCD(3411, 14400)
  MobAddLoveCD(3412, 14400)
  MobAddLoveCD(3413, 14400)
  MobAddLoveCD(3421, 9600)
  MobAddLoveCD(3423, 9600)
  MobAddLoveCD(3870, 12000)
  MobAddLoveCD(3912, 14400)
  MobAddLoveCD(3910, 9600)
  MobAddLoveCD(3254, 9600)
  MobAddLoveCD(3623, 12000)
  MobAddLoveCD(3600, 12000)
end

function F3407_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:setCanRideByPlayer(false)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiFierce(11, 100, 3)
  actor:addAiTaskTargetHurtee(3, true)
  actor:addAiLeapAtTarget(4, 40, 200, 400)
  actor:addAiTaskAtk(4, 0, true, 1.5)
  actor:addAiMate(2, 1, 1, 1, 822)
  actor:addAiTaskBeg(7, 11302, 800)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskWander(10, 1, 60)
  actor:addAiTaskLookIdle(10, 60)
  actor:addAiTaskTempt(3, 1, 11535, false)
  actor:addAIHungryStatus(10, 20, 100, 1614)
  actor:addAIHungryAtkTarget(6, 3400, 5, 3000)
  actor:addAIHungryAtkTarget(6, 3409, 5, 3000)
  actor:addAIHungryAtkTarget(6, 3813, 5, 3000)
  actor:addAIHungryFollowPlayer(6, 10, true, 1, 1000, 15)
  actor:addAIPickupItemEx(5, 12516, 200, 500, 12, 60)
  actor:addAIPickupItemExItem(12517)
  actor:addAIPickupItemExItem(12518)
  actor:addAIPickupItemExItem(12519)
  actor:addAIPickupItemExItem(12522)
  actor:addAIPickupItemExItem(12523)
  actor:addAIPickupItemExItem(12526)
  actor:addAIPickupItemExItem(12530)
  actor:addAIPickupItemExItem(12531)
  actor:addAIPickupItemExItem(12520)
  actor:addAIPickupItemExItem(12521)
  actor:addAIPickupItemExItem(12524)
  actor:addAIPickupItemExItem(12525)
  actor:addAIPickupItemExItem(12052)
  actor:addAiTaskHungryDigEgg(5, 1185, 200, 1500)
end

function TameAnimal_Interact(mob, player, tame_item, tamed_mob, tame_prob)
  local itemid = player:getCurToolID()
  if itemid ~= tame_item then
    return false
  end
  local bTamed = false
  local itemused = mob:onFeed(itemid) == 1
  if not mob:getAngry() then
    if math.random(1, tame_prob) == 1 then
      mob:mobTamed(player:getUin(), tamed_mob)
      if tamed_mob == 3405 or tamed_mob == 3406 or tamed_mob == 3410 or tamed_mob == 3415 or tamed_mob == 3891 then
        TamedAnimal_RequestReview = 3
      end
      bTamed = true
    else
      mob:playTameEffect(false)
    end
    itemused = true
  end
  if itemused then
    player:shortcutItemUsed()
  end
  return bTamed
end

function F3407_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() and mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
    mob:setAISitting(not mob:getSitting())
    return true
  end
  TameAnimal_Interact(mob, player, 12052, 3408, 3)
  if itemid == 12052 then
    mob:getMobAttrib():addFood(mob:getDef().Food)
    return true
  end
  return false
end

function F3248_SetAi(actor)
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
  actor:addAIHungryStatus(10, 20, 100, 1614)
  actor:addAIHungryAtkTarget(6, 3400, 5, 3000)
  actor:addAIHungryAtkTarget(6, 3409, 5, 3000)
  actor:addAIHungryAtkTarget(6, 3813, 5, 3000)
  actor:addAIHungryFollowPlayer(6, 10, true, 1, 1000, 15)
  actor:addAIPickupItemEx(5, 12516, 200, 500, 12, 60)
  actor:addAIPickupItemEx(5, 12517, 200, 500, 12, 60)
  actor:addAIPickupItemEx(5, 12518, 200, 500, 12, 60)
  actor:addAIPickupItemEx(5, 12519, 200, 500, 12, 60)
  actor:addAIPickupItemEx(5, 12522, 200, 500, 12, 60)
  actor:addAIPickupItemEx(5, 12523, 200, 500, 12, 60)
  actor:addAIPickupItemEx(5, 12526, 200, 500, 12, 60)
  actor:addAIPickupItemEx(5, 12530, 200, 500, 12, 60)
  actor:addAIPickupItemEx(5, 12531, 200, 500, 12, 60)
  actor:addAIPickupItemEx(5, 12520, 200, 500, 12, 60)
  actor:addAIPickupItemEx(5, 12521, 200, 500, 12, 60)
  actor:addAIPickupItemEx(5, 12524, 200, 500, 12, 60)
  actor:addAIPickupItemEx(5, 12525, 200, 500, 12, 60)
  actor:addAIPickupItemEx(5, 12052, 200, 500, 12, 60)
  actor:addAiTaskHungryDigEgg(5, 1185, 200, 1500)
end

function F3248_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() and mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
    mob:setAISitting(not mob:getSitting())
    return true
  end
  TameAnimal_Interact(mob, player, 12052, 3249, 3)
  if itemid == 12052 then
    mob:getMobAttrib():addFood(mob:getDef().Food)
    return true
  end
  return false
end

function F3248_AttackEntityAsMob(mob, actor)
  local cur = ActorComponentCallModule(mob, "VacantComponent", "getCurVacantEnergy") or 0
  ActorComponentCallModule(mob, "VacantComponent", "setCurVacantEnergy", cur - 2)
  return true
end

function F3250_SetAi(actor)
  F3248_SetAi(actor)
end

function F3250_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() and mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
    mob:setAISitting(not mob:getSitting())
    return true
  end
  TameAnimal_Interact(mob, player, 12052, 3251, 3)
  if itemid == 12052 then
    mob:getMobAttrib():addFood(mob:getDef().Food)
    return true
  end
  return false
end

function F3250_AttackEntityAsMob(mob, actor)
  return F3248_AttackEntityAsMob(mob, actor)
end

function F3252_SetAi(actor)
  F3248_SetAi(actor)
end

function F3252_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() and mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
    mob:setAISitting(not mob:getSitting())
    return true
  end
  TameAnimal_Interact(mob, player, 12052, 3253, 3)
  if itemid == 12052 then
    mob:getMobAttrib():addFood(mob:getDef().Food)
    return true
  end
  return false
end

function F3252_AttackEntityAsMob(mob, actor)
  return F3248_AttackEntityAsMob(mob, actor)
end

function F3809_Init(mob)
end

function F3809_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskSit(2)
  actor:addAiLeapAtTarget(3, 40, 200, 400)
  actor:addAiTaskAtk(4, 0, true, 1)
  actor:addAiTaskFollowOwner(5, 2, 1000, 200)
  actor:addAiMate(6, 1)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskBeg(8, 11302, 800)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetOnwnerHurtee(1)
  actor:addAiTaskTargetOnwnerHurter(2)
  actor:addAiTaskTargetHurtee(3, true)
  actor:addAiTaskTargetNonTamed(4, 3403, 200)
  actor:addAiTaskTempt(3, 1, 11535, false)
end

function F3623_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 12719 then
    TameAnimal_Interact(mob, player, 12719, 3625, 1)
    return true
  end
  return false
end

function F3809_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() then
    if itemid ~= 0 and 0 < mob:isBreedItem(itemid) and mob:getAttrib():getHP() < mob:getAttrib():getMaxHP() then
      mob:getAttrib():addHP(DefMgr:getFoodDef(itemid).HealAmount)
      player:shortcutItemUsed()
      return true
    end
    if mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
      mob:setAISitting(not mob:getSitting())
      return true
    end
  elseif itemid == 11302 and not mob:getAngry() then
    player:shortcutItemUsed()
    if math.random(0, 2) == 0 then
      mob:mobTamed(player:getUin(), 3810)
    else
      mob:playTameEffect(false)
    end
    return true
  elseif itemid == 12509 and not mob:isAdult() then
    player:playCurToolSound()
    player:shortcutItemUsed()
    if math.random(1, 5) == 4 then
      mob:setGrowingAge(-1)
    end
    return true
  end
  return false
end

function F3408_SetAi(actor)
  actor.m_directSwitchAni = true
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAITaskToppleOver(0)
  actor:addAITaskSitbyItem(0, 2)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiLeapAtTarget(3, 40, 200, 400)
  actor:addAiTaskAtk(4, 0, true, 2)
  actor:addAiTaskFollowOwner(5, 2, 1000, 200)
  actor:addAiMate(6, 1)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskBeg(8, 11302, 800)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetOnwnerHurtee(1)
  actor:addAiTaskTargetOnwnerHurter(2)
  actor:addAiTaskTargetHurtee(3, true, false)
  actor:addAiTaskTempt(2, 1, 11535, false)
end

function F3408_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() then
    if itemid ~= 0 and 0 < mob:isBreedItem(itemid) and mob:getAttrib():getHP() < mob:getAttrib():getMaxHP() then
      mob:getAttrib():addHP(DefMgr:getFoodDef(itemid).HealAmount)
      player:shortcutItemUsed()
      return true
    end
    if mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
      if not (player:getFlagBit(16) ~= false or mob:getAIToppleOver()) or mob:getAIToppleOver() then
      end
      return true
    end
  end
  return false
end

function F3249_SetAi(actor)
  actor.m_directSwitchAni = true
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAITaskToppleOver(0)
  actor:addAITaskSitbyItem(0, 2)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiLeapAtTarget(3, 40, 200, 400)
  actor:addAiTaskAtk(4, 0, true, 2)
  actor:addAiTaskFollowOwner(5, 2, 1000, 200)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskBeg(8, 11302, 800)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetOnwnerHurtee(1)
  actor:addAiTaskTargetOnwnerHurter(2)
  actor:addAiTaskTargetHurtee(3, true, false)
  actor:addAiTaskTempt(2, 1, 11535, false)
end

function F3249_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() then
    if itemid ~= 0 and 0 < mob:isBreedItem(itemid) and mob:getAttrib():getHP() < mob:getAttrib():getMaxHP() then
      mob:getAttrib():addHP(DefMgr:getFoodDef(itemid).HealAmount)
      player:shortcutItemUsed()
      return true
    end
    if mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
      if not (player:getFlagBit(16) ~= false or mob:getAIToppleOver()) or mob:getAIToppleOver() then
      end
      return true
    end
  end
  return false
end

function F3249_AttackEntityAsMob(mob, actor)
  local cur = ActorComponentCallModule(mob, "VacantComponent", "getCurVacantEnergy") or 0
  ActorComponentCallModule(mob, "VacantComponent", "setCurVacantEnergy", cur - 2)
  return true
end

function F3251_SetAi(actor)
  F3249_SetAi(actor)
end

function F3251_Interact(mob, player)
  return F3249_Interact(mob, player)
end

function F3251_AttackEntityAsMob(mob, actor)
  return F3249_AttackEntityAsMob(mob, actor)
end

function F3253_SetAi(actor)
  F3249_SetAi(actor)
end

function F3253_Interact(mob, player)
  return F3249_Interact(mob, player)
end

function F3253_AttackEntityAsMob(mob, actor)
  return F3249_AttackEntityAsMob(mob, actor)
end

function F3810_Init(mob)
end

function F3810_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAITaskSitbyItem(0, 2)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskSit(2)
  actor:addAiLeapAtTarget(3, 0.4, 200, 400)
  actor:addAiTaskAtk(4, 0, true, 1)
  actor:addAiTaskFollowOwner(5, 2, 1000, 200)
  actor:addAiMate(6, 1)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskBeg(8, 11302, 800)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetOnwnerHurtee(1)
  actor:addAiTaskTargetOnwnerHurter(2)
  actor:addAiTaskTargetHurtee(3, true, false)
  actor:addAiTaskTempt(2, 1, 11535, false)
end

function F4200_Init(mob)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F4200_SetAi(actor)
  actor:addAiTaskPetDanceToPlayer(0, 8000, 2500, 100, 100, 2)
  actor:addAiTaskFollowOwner(2, 2, 500, 300, 1200)
  actor:showSkin("part1", true)
  actor:showSkin("part2", true)
end

function F3810_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() then
    if itemid ~= 0 and 0 < mob:isBreedItem(itemid) and mob:getAttrib():getHP() < mob:getAttrib():getMaxHP() then
      mob:getAttrib():addHP(DefMgr:getFoodDef(itemid).HealAmount)
      player:shortcutItemUsed()
      return true
    end
    if itemid == 12509 and not mob:isAdult() then
      player:playCurToolSound()
      player:shortcutItemUsed()
      if math.random(1, 5) == 4 then
        mob:setGrowingAge(-1)
      end
      return true
    end
    if mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
      mob:setAISitting(not mob:getSitting())
      return true
    end
  end
  return false
end

function F3505_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskPanic(1, 3)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskSit(2)
  actor:addAiLeapAtTarget(3, 40, 200, 400)
  actor:addAiTaskAtk(4, 0, true, 2)
  actor:addAiTaskFollowOwner(5, 2, 1000, 200)
  actor:addAiMate(6, 1)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetHurtee(3, true)
  actor:addAiTaskTargetNearest(4, 0, true, 0)
  actor:addAiTaskTargetNonTamed(5, 3402, 200)
  actor:addAiTaskTargetNonTamed(6, 3403, 200)
  actor:addAiTaskTargetNonTamed(7, 3404, 200)
  actor:addAiTaskTargetNonTamed(8, 3401, 200)
end

function F3505_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() and mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
    mob:setAISitting(not mob:getSitting())
    return true
  end
  return TameAnimalInPanic_Interact(mob, player, 11327, 3506, 3)
end

function F3506_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskSit(2)
  actor:addAiLeapAtTarget(3, 40, 200, 400)
  actor:addAiTaskAtk(4, 0, true, 2)
  actor:addAiTaskFollowOwner(5, 2, 1000, 200)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskBeg(8, 11327, 800)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetOnwnerHurtee(1)
  actor:addAiTaskTargetOnwnerHurter(2)
  actor:addAiTaskTargetHurtee(3, true)
  actor:addAiTaskLayEggs(6, 6000, "ent.3606.egg", 12567, 40, 12568, 40, 12837, 20)
end

function F3506_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() then
    if itemid ~= 0 and 0 < mob:isBreedItem(itemid) and mob:getAttrib():getHP() < mob:getAttrib():getMaxHP() then
      mob:getAttrib():addHP(DefMgr:getFoodDef(itemid).HealAmount)
      player:shortcutItemUsed()
      return true
    end
    if mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
      mob:setAISitting(not mob:getSitting())
      return true
    end
  end
  return false
end

function F3507_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 3)
  actor:addAiTaskWander(9, 1, 60)
end

function F3508_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskPanic(1, 1.3, 0.5)
  actor:addAiTaskSit(2)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskProjectileAttack(4, 1, 20, 60, 1500, 15052, 1, 0, 1)
  actor:addAiTaskFollowOwner(5, 2, 1000, 200)
  actor:addAiMate(6, 1)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetHurtee(2, true)
end

function F3508_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() and mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
    mob:setAISitting(not mob:getSitting())
    return true
  end
  return TameAnimalInPanic_Interact(mob, player, 980, 3509, 3)
end

function TameAnimalInPanic_Interact(mob, player, tame_item, tamed_mob, tame_prob)
  local itemid = player:getCurToolID()
  if itemid ~= tame_item then
    return false
  end
  local itemused = mob:onFeed(itemid) == 1
  if mob:getPanic() then
    if math.random(1, tame_prob) == 1 then
      mob:mobTamed(player:getUin(), tamed_mob)
    else
      mob:playTameEffect(false)
    end
    itemused = true
  end
  if itemused then
    player:shortcutItemUsed()
  end
  return true
end

function F3509_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskSit(2)
  actor:addAiTaskProjectileAttack(4, 1, 20, 60, 1500, 15052, 1, 0, 1)
  actor:addAiTaskFollowOwner(5, 2, 1000, 200)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskBeg(8, 980, 800)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetOnwnerHurtee(1)
  actor:addAiTaskTargetOnwnerHurter(2)
  actor:addAiTaskTargetHurtee(3, true)
end

function F3509_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() and mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
    mob:setAISitting(not mob:getSitting())
    return true
  end
  return false
end

function F3402_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskPanic(2, 1.25)
  actor:addAiMate(3, 1, 3, 5, 822)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskTempt(3, 1, 11535, false)
  actor:addAiTaskSleep(5, 4000, 2000, 11311, 1, 2)
  actor:addAiTaskFollowParent(6, 1.1)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskWatchClosest(8, 600)
  actor:addAiTaskLookIdle(9)
end

local function mobDropItem(mob, player, foodList, dropItemList)
  local ids = dropItemList and dropItemList or {11311}
  local itemid = player:getCurToolID()
  for index, value in ipairs(foodList) do
    if itemid == value then
      local result = ids[math.random(#ids)]
      if math.random(4) == 1 then
        ActorComponentCallModule(mob, "DropItemComponent", "dropItem", result, 1)
        ActorComponentCallModule(mob, "SoundComponent", "playSound", "misc.fart", 1, 1)
      end
      player:shortcutItemUsed()
      return true
    end
  end
end

function F3402_Interact(mob, player)
  local foodList = {236}
  if mobDropItem(mob, player, foodList) then
    return true
  end
  return false
end

function F3811_Init(mob)
end

function F3811_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.25)
  actor:addAiMate(3, 1)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskTempt(3, 1, 11535, false)
  actor:addAiTaskFollowParent(5, 1.1)
  actor:addAiTaskWander(6, 1)
end

function F3105_SetAi(actor)
  actor:addAISavageStandSleep(1, 20, 40, 0.12)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskRestrictSun(2)
  actor:addAiTaskFleeSun(4, 1)
  actor:addAiTaskProjectileAttack(3, 1, 80, 60, 1500, 15050, 1, 0, 1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0, 0, 1)
  actor:addAiTaskTargetSpecificEntity(2, 3121, 10)
  actor:addAIGetSpecialAttackattr(6, 817, 80, 1)
  actor:addAIAttractBlock(2, 1200, 2, 1, 3)
  actor:addAISavageSleep(1)
  actor:addAIWarning(1, 2, 200, 20)
  actor:addAiTaskTargetSpecificEntity(3, 3200, 10)
  actor:addAiTaskTargetSpecificEntity(3, 3201, 10)
  actor:addAiTaskTargetSpecificEntity(3, 3202, 10)
end

function F3101_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanPassClosedWoodenDoors", true)
  actor:addAISavageStandSleep(1, 20, 40, 0.12)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskBreakDoor(1)
  actor:addAiTaskFollowDirection(2, 1.1)
  actor:addAiTaskTargetNearest(2, 0, true, 0, 0, 1)
  actor:addAiTaskAtk(2, 0, false, 1)
  actor:addAiTaskWander(6, 1)
  actor:addAiTaskWatchClosest(7, 800)
  actor:addAiTaskLookIdle(7)
  actor:addAiTaskRide(3, 3407, 3000)
  actor:addAiTaskKickAway(3, 3109, 200, 100)
  actor:addAISavageSleep(1)
  actor:addAIAttractBlock(2, 1200, 2, 1, 3)
  actor:addAIWarning(1, 2, 200, 20)
  actor:addAiTaskTargetSpecificEntity(3, 3200, 10)
  actor:addAiTaskTargetSpecificEntity(3, 3201, 10)
  actor:addAiTaskTargetSpecificEntity(3, 3202, 10)
  actor:addAiTaskAtk_TianGou(1, 0, true, 1.5)
end

function F3101_AttackEntityAsMob(mob, actor)
  if mob:getEquipItem(5) == 0 and mob:isBurning() then
    ActorComponentCallModule(actor, "FireBurnComponent", "setFire", 100, 1)
  end
  return true
end

function MobAddRandomEquipments(mob)
  if math.random() < 0.01125 then
    local quality = 0
    local sumprob = 0
    local r = math.random() * 100
    local probs = {
      4.17,
      8.33,
      4.17,
      0.05
    }
    for i = 1, 4 do
      sumprob = sumprob + probs[i]
      if r < sumprob then
        quality = i
        break
      end
    end
    if quality == 5 then
      mob:addInitEquip(0, 11228)
    else
      local factor2 = 0.25
      for slot = 1, 3 do
        if 0 < slot and factor2 > math.random() then
          break
        end
        local itemid = 12200 + quality * 10 + slot + 1
        mob:addInitEquip(slot, itemid)
      end
    end
  end
end

function F3101_Init(mob)
  mob:setCanPickUpLoot(true)
  MobAddRandomEquipments(mob)
  local factor = 0.01
  if factor > math.random() then
    if math.random(0, 2) == 0 then
      mob:addInitEquip(5, 12003)
    else
      mob:addInitEquip(5, 11003)
    end
  end
end

function F3105_Init(mob)
  mob:setCanPickUpLoot(true)
  MobAddRandomEquipments(mob)
end

function F3106_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanPassClosedWoodenDoors", true)
  actor:addAISavageStandSleep(1, 20, 40, 0.12)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskBreakDoor(1)
  actor:addAiTaskFollowDirection(2, 1.1)
  actor:addAiTaskTargetNearest(2, 0, true, 0, 0, 1)
  actor:addAiTaskAtk(2, 0, false, 1)
  actor:addAiTaskWander(6, 1)
  actor:addAiTaskWatchClosest(7, 800)
  actor:addAiTaskLookIdle(7)
  actor:addAiTaskRide(3, 3407, 3000)
  actor:addAiTaskKickAway(3, 3109, 200, 100)
  actor:addAISavageSleep(1)
  actor:addAIAttractBlock(2, 1200, 2, 1, 3)
  actor:addAIWarning(1, 2, 200, 20)
  actor:addAiTaskTargetSpecificEntity(3, 3200, 10)
  actor:addAiTaskTargetSpecificEntity(3, 3201, 10)
  actor:addAiTaskTargetSpecificEntity(3, 3202, 10)
  actor:addAiTaskAtk_TianGou(1, 0, true, 1.5)
end

function F3102_SetAi(actor)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskBreakDoor(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskAtk(2, 0, false, 1)
  actor:addAiTaskWander(6, 1)
  actor:addAiTaskWatchClosest(7, 800)
  actor:addAiTaskLookIdle(7)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskTargetNearest(2, 0, true, 0, 0, 1)
  actor:addAiTaskMakeTrouble(3, 239, 160, 1, 20, true)
  actor:addAiTaskMakeTrouble(3, 229, 160, 1, 20, true)
  actor:addAiTaskMakeTrouble(3, 230, 160, 1, 20, true)
  actor:addAiTaskMakeTrouble(3, 236, 160, 1, 20, true)
  actor:addAiTaskMakeTrouble(3, 241, 160, 1, 20, true)
  actor:addAiTaskMakeTrouble(3, 724, 160, 1, 20, false)
  actor:addAiTaskMakeTrouble(3, 715, 160, 1, 20, false)
  actor:addAiTaskMakeTrouble(3, 716, 160, 1, 20, false)
  actor:addAIAttractBlock(2, 1200, 2, 1, 3)
  actor:addAISavageSleep(1)
  actor:addAIWarning(1, 2, 200, 20)
  actor:addAiTaskTargetSpecificEntity(3, 3200, 10)
  actor:addAiTaskTargetSpecificEntity(3, 3201, 10)
  actor:addAiTaskTargetSpecificEntity(3, 3202, 10)
  actor:addAiTaskAtk_TianGou(1, 0, true, 1.5)
end

function F3102_AttackEntityAsMob(mob, actor)
  if mob:getEquipItem(5) == 0 and mob:isBurning() then
    ActorComponentCallModule(actor, "FireBurnComponent", "setFire", 100, 1)
  end
  return true
end

function F3102_Init(mob)
end

function F3109_SetAi(actor)
  actor:setAiInvulnerableProb(3)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:setPathHide(1)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskBoomAtk(2)
  actor:addAiTaskWander(5, 0.8)
  actor:addAiTaskWatchClosest(6, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskTargetNearest(1, 0, true, 0, 0, 1)
  actor:addAiTaskTargetHurtee(2, false)
  actor:addAILoveBlock(1, 834, 1, 1)
end

function F3109_AttackEntityAsMob(mob, actor)
  return false
end

function F3109_OnFall(mob, fall)
  local time = mob:getTimeSinceIgnited() + fall * 1.5
  if 25 < time then
    time = 25
  end
  mob:setTimeSinceIgnited(time)
  return true
end

function F3107_SetAi(actor)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskWatchClosest(5, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskTargetHurtee(2, false)
  actor:addAIBatAttack(3, 1, 77, 1, 20)
  actor:addAIBatIdle(4, 7)
  actor:addAiTaskAtk_TianGou(1, 0, true, 1.5)
end

function F3107_IsPotionApplicable(buffid)
  if buffid == 6 then
    return false
  end
  return true
end

function F3267_SetAi(actor)
  F3107_SetAi(actor)
end

function F3267_IsPotionApplicable(buffid)
  return F3107_IsPotionApplicable(buffid)
end

function F3108_SetAi(actor)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiLeapAtTarget(2, 40, 200, 600)
  actor:addAiTaskAtk(3, 0, false, 1)
  actor:addAiTaskWander(4, 0.8)
  actor:addAiTaskWatchClosest(5, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskTargetNearest(1, 0, true, 0.5)
  actor:addAiTaskTargetHurtee(2, false)
  actor:addAiTaskAtk_TianGou(1, 0, true, 1)
end

function F3108_IsPotionApplicable(buffid)
  if buffid == 6 then
    return false
  end
  return true
end

function F3108_AttackEntityAsMob(mob, actor)
  actor:addBuff(6, 1)
  return true
end

function F3401_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskAtk(4, 0, true, 2)
  actor:addAiMate(2, 1.2, 1, 1, 822)
  actor:addAiLoggerHeads(4, 0.8, 12578)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskFollowParent(6, 1.25)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskWatchClosest(8, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetHurtee(3, false, false)
end

function F3401_Interact(mob, player)
  TameAnimal_Interact(mob, player, 12500, 3891, 3)
  local itemid = player:getCurToolID()
  if itemid == 12500 then
    return true
  end
  return false
end

function F3891_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskPanic(1, 2)
  actor:addAiMate(2, 1.2)
  actor:addAiLoggerHeads(4, 0.8, 12578)
  actor:addAiTaskTempt(6, 1.25, 11534, false)
  actor:addAiTaskFollowParent(6, 1.25)
  actor:addAiTaskWatchClosest(8, 600)
  actor:addAiTaskLookIdle(9)
end

function F3261_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskAtk(4, 0, true, 2)
  actor:addAiLoggerHeads(4, 0.8, 12578)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskFollowParent(6, 1.25)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskWatchClosest(8, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetHurtee(3, false, false)
end

function F3261_Interact(mob, player)
  TameAnimal_Interact(mob, player, 12500, 3262, 3)
  local itemid = player:getCurToolID()
  if itemid == 12500 then
    return true
  end
  return false
end

function F3812_Init(mob)
end

function F3812_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 2)
  actor:addAiMate(2, 1)
  actor:addAiTaskTempt(3, 1.25, 11534, false)
  actor:addAiTaskFollowParent(4, 1.25)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskLookIdle(7)
end

function F3812_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 12509 and not mob:isAdult() then
    player:playCurToolSound()
    player:shortcutItemUsed()
    if math.random(1, 4) == 4 then
      mob:setGrowingAge(-1)
    end
    return true
  end
  return false
end

function F3421_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanFly", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskPanic(1, 2)
  actor:setOxygenNeed(false)
  actor:addAIMutateFly(4, 221, 300, 1.6)
  actor:addAIMutateFly(4, 258, 300, 1.6)
  actor:addAIMutateFly(4, 220, 300, 1.6)
  actor:addAIMutateFly(4, 255, 300, 1.6)
  actor:addAIMutateFly(4, 218, 300, 1.6)
  actor:addAiTaskWander(2, 1)
  actor:addAiMate(2, 0.5)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(5)
  actor:addAiTaskTempt(3, 1, 11534, false)
end

function F3421_Interact(mob, player)
  local itemid = player:getCurToolID()
  TameAnimal_Interact(mob, player, 12601, 3422, 10)
  if itemid == 12601 then
    return true
  end
  return false
end

function F3422_SetAi(actor)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskPanic(1, 2)
  actor:addAiMate(2, 1.2, 1, 1, 1019)
  actor:setOxygenNeed(false)
  actor:addAiTaskTempt(3, 1, 12601, false)
  actor:addAiTaskFlyLoveBlock(3, 218, 500, 1.2, 400)
end

function F3423_SetAi(actor)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:setOxygenNeed(false)
  actor:addAIPatrolOnBlock(3, 550, 100, 1)
  actor:addAiMate(2, 1.2, 1, 1, 1019)
  actor:addAiTargetMutate(2, 550, 20, 102001, false, 16)
  actor:addAiTaskAtk(0, 0, true, 1.4)
  actor:addAiTaskTempt(4, 1.25, 269, false)
  actor:addAiTaskTempt(2, 1.25, 12589, false)
  actor:addAiTaskTempt(4, 1.25, 12591, false)
  actor:addAiTaskWander(3, 1)
  actor:addAiTaskTargetHurtee(4, true)
  actor:addAiMate(2, 0.5)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskTargetOnwnerHurter(2)
end

function F3424_SetAi(actor)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:setOxygenNeed(false)
  actor:addAITargetScream(1, 1000)
  actor:addAiTaskTempt(2, 1.4, 1020, false)
end

function F3400_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanFly", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskPanic(1, 1.4)
  actor:addAITargetPanicBuff(3, 1.8, 71001)
  actor:addAiTaskLayEggInNest(2, 1185, 12052, 80, 1185)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskFollowParent(4, 1.1)
  actor:addAiTaskSleep(6, 4000, 100, 0, 1, 2)
  actor:addAiTaskEatFeedBlock(7, 1020, 600)
  actor:addAiTaskWander(11, 1)
  actor:addAiThrob(11, 480, 2)
  actor:addAiTaskWatchClosest(12, 600)
  actor:addAiTaskLookIdle(13)
  actor:addAIEatThenMutate(1, 467, 200, 1.5, 20, 100, 71001, 200)
  actor:addAIEatThenMutate(1, 468, 200, 1.5, 20, 100, 71001, 200)
end

function F3400_OnFall(mob, fall)
  return false
end

function F3813_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanFly", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.4)
  actor:addAiTaskLayEggInNest(2, 1185, 12052, 80, 1185)
  actor:addAiTaskTempt(3, 1, 234, false)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskFollowParent(4, 1.1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskLookIdle(7)
end

function F3893_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanFly", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.4)
  actor:addAiMate(2, 1)
  actor:addAiTaskTempt(3, 1, 255, false)
  actor:addAiTaskFollowParent(4, 1.1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskLookIdle(7)
  actor:addAiTaskTempt(3, 1, 11534, false)
end

function F3894_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanFly", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.4)
  actor:addAiMate(2, 1)
  actor:addAiTaskTempt(3, 1, 220, false)
  actor:addAiTaskFollowParent(4, 1.1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskLookIdle(7)
  actor:addAiTaskTempt(3, 1, 11534, false)
end

function F3895_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanFly", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(4, 1.4)
  actor:addAiMate(2, 1)
  actor:addAiTaskTempt(3, 1, 12601, false)
  actor:addAiTaskFollowParent(4, 1.1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskLookIdle(7)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskTempt(3, 1, 11535, false)
end

function F3813_OnFall(mob, fall)
  return false
end

function F3403_Interact(mob, player)
  local itemid = player:getCurToolID()
  if not GetClientInfo():isMobile() and itemid == 11056 and mob:getSheared() then
    return true
  end
  local curblockid, userdata = Color2BlockInfo(mob:getColor(), 600)
  if itemid == ITEM_SMALL_GLASS_BOTTLE then
    if mob:getFlagBit(ACTORFLAG_AI_MILKING) then
      if mob:getMilkingTimes() > 0 then
        player:playCurToolSound()
        player:shortcutItemUsed()
        mob:setMilkingTimes(mob:getMilkingTimes() - 1)
        local num = player:getBackPack():addItem(ITEM_BOTTLED_MILK, 1)
        mob:setQuiteTick(0)
        mob:setFlagBit(ACTORFLAG_AI_MILKING, false)
        if num ~= 1 then
          ActorComponentCallModule(player, "DropItemComponent", "dropItem", ITEM_BOTTLED_MILK, 1)
        end
      end
    else
      ActorComponentCallModule(mob, "EffectComponent", "playBodyEffect", BODYFX_AI_NEEDREEDS)
    end
    return true
  elseif itemid == 11056 and not mob:getSheared() then
    return false
  elseif 11501 <= itemid and itemid <= 11515 and curblockid - 600 ~= itemid - 11500 then
    mob:setColor(GetColorFromBlockInfo(600 + itemid - 11500, 0))
    player:shortcutItemUsed()
    return true
  end
  return false
end

function F3403_Init(mob)
  mob:getBody():setHeadRotRange(45)
  local rand = math.random(0, 100)
  if rand < 5 then
    mob:setColor(GetColorFromBlockInfo(615, 0))
  elseif rand < 10 then
    mob:setColor(GetColorFromBlockInfo(607, 0))
  elseif rand < 15 then
    mob:setColor(GetColorFromBlockInfo(608, 0))
  elseif rand < 18 then
    mob:setColor(GetColorFromBlockInfo(612, 0))
  elseif 0 == math.random(0, 500) then
    mob:setColor(GetColorFromBlockInfo(606, 0))
  else
    mob:setColor(GetColorFromBlockInfo(600, 0))
  end
end

function F3403_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskPanic(1, 1.25)
  actor:addAiMate(2, 1, 1, 1, 822)
  actor:addAiTaskMilking(3)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskEatLeaf(6, 50, 200)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskWatchClosest(8, 600)
  actor:addAiTaskLookIdle(9)
end

function F3246_Init(mob)
  mob:getBody():setHeadRotRange(45)
end

function F3246_Interact(mob, player)
  local itemid = player:getCurToolID()
  TameAnimal_Interact(mob, player, 200411, 3247, 1)
  if itemid == 200411 then
    return true
  end
  if not GetClientInfo():isMobile() and itemid == 11056 and mob:getSheared() then
    return true
  end
  local curblockid, userdata = Color2BlockInfo(mob:getColor(), 600)
  if itemid == ITEM_SMALL_GLASS_BOTTLE then
    if mob:getFlagBit(ACTORFLAG_AI_MILKING) then
      if mob:getMilkingTimes() > 0 then
        local item_milk = 200412
        player:playCurToolSound()
        player:shortcutItemUsed()
        mob:setMilkingTimes(mob:getMilkingTimes() - 1)
        local num = player:getBackPack():addItem(item_milk, 1)
        mob:setQuiteTick(0)
        mob:setFlagBit(ACTORFLAG_AI_MILKING, false)
        if num ~= 1 then
          ActorComponentCallModule(player, "DropItemComponent", "dropItem", item_milk, 1)
        end
      end
    else
      ActorComponentCallModule(mob, "EffectComponent", "playBodyEffect", BODYFX_AI_NEEDREEDS)
    end
    return true
  end
  return false
end

function F3246_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskPanic(1, 1.25)
  actor:addAiTaskMilking(3)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskEatLeaf(6, 50, 200)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskWatchClosest(8, 600)
  actor:addAiTaskLookIdle(9)
end

function F3247_Init(mob)
  F3246_Init(mob)
end

function F3247_Interact(mob, player)
  local itemid = player:getCurToolID()
  if not GetClientInfo():isMobile() and itemid == 11056 and mob:getSheared() then
    return true
  end
  local curblockid, userdata = Color2BlockInfo(mob:getColor(), 600)
  if itemid == ITEM_SMALL_GLASS_BOTTLE then
    if mob:getFlagBit(ACTORFLAG_AI_MILKING) then
      if mob:getMilkingTimes() > 0 then
        local item_milk = 200412
        player:playCurToolSound()
        player:shortcutItemUsed()
        mob:setMilkingTimes(mob:getMilkingTimes() - 1)
        local num = player:getBackPack():addItem(item_milk, 1)
        mob:setQuiteTick(0)
        mob:setFlagBit(ACTORFLAG_AI_MILKING, false)
        if num ~= 1 then
          ActorComponentCallModule(player, "DropItemComponent", "dropItem", item_milk, 1)
        end
      end
    else
      ActorComponentCallModule(mob, "EffectComponent", "playBodyEffect", BODYFX_AI_NEEDREEDS)
    end
    return true
  end
  return false
end

function F3247_SetAi(actor)
  F3246_SetAi(actor)
end

function F3814_Init(mob)
end

function F3814_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 12509 and not mob:isAdult() then
    player:playCurToolSound()
    player:shortcutItemUsed()
    if math.random(1, 5) == 4 then
      mob:setGrowingAge(-1)
    end
    return true
  end
  return false
end

function F3814_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.25)
  actor:addAiMate(2, 1)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskFollowParent(5, 1.1)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskWatchClosest(8, 600)
  actor:addAiTaskLookIdle(9)
end

function F3501_Init(mob)
end

function F3501_SetAi(actor)
  actor:addAIHoldMonster(0, 3102, 800)
  actor:addAIHoldMonster(0, 3109, 800)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskEarthCoreManRain(2, 8, 8)
  actor:addAiTaskEarthCoreManSteal(3, 120, 400, 1000, -2, 1, 0.12, true)
  actor:addAiTaskTargetNearest(4, 0, true, 0, 0, 1)
  actor:addAiTaskFlyAttack(4, true, 1, 0, 0)
  actor:addAiTaskEarthCoreManLash(4, 300, 1000, 30)
  actor:addAiTaskRandFly(5, 25, 16, 2000)
  actor:addAiTaskLookIdle(5)
end

function F3120_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskAtk(1, 0, true, 1.2)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskWander(4, 1, 60)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskTempt(3, 1, 11204, false)
end

function F3120_Interact(mob, player)
  local ids = {
    12522,
    12518,
    12526,
    12516,
    12527
  }
  local itemid = player:getCurToolID()
  if itemid == 11204 then
    local result = ids[math.random(5)]
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", result, 3)
    player:shortcutItemUsed()
    ActorComponentCallModule(mob, "SoundComponent", "playSound", "ent.3120.deal", 1, 1)
    mob:playInteractionEffect()
  end
  TameAnimal_Interact(mob, player, 11204, 3122, 1)
  if itemid == 11204 then
    return true
  end
  return false
end

function F3122_SetAi(actor)
  actor:addAiTaskTransfiguration(0, 3120, 6000)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskAtk(1, 0, true, 1.2)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskTargetSpecificEntity(2, 3402, 5)
  actor:addAiTaskTargetSpecificEntity(2, 3401, 5)
  actor:addAiTaskTargetSpecificEntity(2, 3403, 5)
  actor:addAiTaskTargetSpecificEntity(2, 3400, 5)
  actor:addAiTaskWander(4, 1, 60)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskTempt(3, 1, 11204, false)
end

function F3122_Interact(mob, player)
  local ids = {
    12522,
    12518,
    12516,
    12527
  }
  local itemid = player:getCurToolID()
  if itemid == 11204 then
    local result = ids[math.random(5)]
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", result, 3)
    player:shortcutItemUsed()
    ActorComponentCallModule(mob, "SoundComponent", "playSound", "ent.3120.deal", 1, 1)
  end
  return false
end

function F3121_SetAi(actor)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskTempt(3, 1, 300, false)
end

function F3130_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskBreakDoor(1)
  actor:addAiTaskAtk(2, 0, false, 1)
  actor:addAiTaskWander(6, 1)
  actor:addAiTaskWatchClosest(7, 800)
  actor:addAiTaskLookIdle(7)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:setImmuneToFire(2)
end

function F3131_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskRestrictSun(2)
  actor:addAiTaskFleeSun(4, 1)
  actor:addAiTaskProjectileAttack(3, 1, 20, 60, 1500, 15051, 1, 100001, 1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:setImmuneToFire(2)
  actor:addAiTaskTargetSpecificEntity(2, 3121, 10)
end

function F3132_SetAi(actor)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskRestrictSun(2)
  actor:addAiTaskFleeSun(4, 1)
  actor:addAiTaskProjectileAttack(3, 1, 20, 60, 1500, 15068, 1, 201002, 3)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:setImmuneToFire(2)
  actor:addAiTaskTargetSpecificEntity(2, 3121, 10)
end

function F3170_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3171_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3172_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3173_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3174_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3175_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3176_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3177_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3178_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3179_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3180_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3181_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3182_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3183_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3184_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3185_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3186_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3187_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3188_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3189_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3190_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3191_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3192_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3193_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3194_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3195_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3196_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3197_SetAi(actor)
  actor:addAiTaskWander(4, 1, 60)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskTargetHurtee(4, true)
end

function F3409_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanFly", true)
  actor:addAiTaskClosestDance(0, 30, 3, 2, 2000, 2, 200)
  actor:addAiTaskFollowDirection(2, 1.1)
  actor:addAiTaskPanic(2, 1.4)
  actor:addAiTaskTempt(3, 1, 11535, false)
  actor:addAiTaskFollowParent(5, 1.1)
  actor:addAiTaskLayEggInNest(2, 1019, 12053, 80, 150028)
  actor:addAiTaskJumpGlissadeAmphibious(7, 50, 70, 10)
  actor:addAiTaskWanderAmphibious(8, 1, 100)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(10)
end

function F3409_OnFall(mob, fall)
  return false
end

function F3819_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanFly", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.4)
  actor:addAiMate(2, 1)
  actor:addAiTaskTempt(3, 1, 11535, false)
  actor:addAiTaskFollowParent(4, 1.1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskLookIdle(7)
end

function F3819_OnFall(mob, fall)
  return false
end

function F3414_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskProjectileAttack(4, 1, 90, 70, 1500, 15053, 0.8, 42003, 1)
  actor:addAiTaskWander(4, 1, 60)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskTempt(3, 1, 12576, false)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiMate(2, 0.5)
  actor:addAiTaskBeg(7, 12500, 600)
end

function F3414_Interact(mob, player)
  local itemid = player:getCurToolID()
  TameAnimal_Interact(mob, player, 12576, 3415, 6)
  if itemid == 12576 then
    return true
  end
  return false
end

function F3415_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskPanic(1, 1.4)
  actor:addAiMate(2, 0.5)
  actor:addAiTaskTempt(3, 1, 12500, false)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskBeg(7, 12500, 600)
end

function F3244_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskProjectileAttack(4, 1, 90, 70, 1500, 15053, 0.8, 42003, 1)
  actor:addAiTaskWander(4, 1, 60)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskTempt(3, 1, 12576, false)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskBeg(7, 12500, 600)
  actor:addAICreateVacantVortex(2, 10)
end

function F3244_Interact(mob, player)
  local itemid = player:getCurToolID()
  TameAnimal_Interact(mob, player, 12576, 3245, 6)
  if itemid == 12576 then
    return true
  end
  return false
end

function F3405_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskPanic(1, 1.4)
  actor:addAiTaskAtk(1, 0, true, 1.2)
  actor:addAiMate(2, 0.5, 1, 1, 822)
  actor:addAiTaskTempt(3, 1, 12546, false)
  actor:addAiTaskTempt(4, 1, 12524, false)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskBeg(7, 12524, 600)
end

function F3406_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskAtk(1, 0, true, 1.5)
  actor:addAiTaskPanic(1, 1.4)
  actor:addAiMate(2, 1, 1, 1, 822)
  actor:addAiTaskTempt(3, 1, 12558, false)
  actor:addAiTaskTempt(4, 1, 12543, false)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskBeg(7, 12543, 600)
end

function F3410_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskPanic(1, 1.4)
  actor:addAiMate(2, 1, 1, 1)
  actor:addAiTaskTempt(3, 1, 11321, false)
  actor:addAiTaskTempt(4, 1, 12508, false)
  actor:addAiTaskWatchClosest(5, 600)
  actor:addAiTaskLookIdle(6, 60)
  actor:addAiTaskBeg(7, 12508, 600)
end

function F3412_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskAtk(1, 0, true, 1.2)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiMate(2, 0.5, 1, 1, 822)
  actor:addAiTaskTempt(3, 1, 11535, false)
  actor:addAiTaskTargetNonTamed(3, 3409, 200)
  actor:addAiLieAndRest(4, 60, 400, 500, 30, 30)
  actor:addAiTaskWander(4, 1, 60)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskWatchClosest(6, 600)
  actor:addAiTaskBeg(7, 12520, 600)
  actor:addAiTaskTempt(3, 1, 11535, false)
end

function F3412_Interact(mob, player)
  local itemid = player:getCurToolID()
  TameAnimal_Interact(mob, player, 12520, 3405, 20)
  TameAnimal_Interact(mob, player, 12703, 3405, 20)
  TameAnimal_Interact(mob, player, 12704, 3405, 20)
  if itemid == 12520 or itemid == 12703 or itemid == 12704 then
    return true
  end
  return false
end

function F3413_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskPanic(1, 1.4, 0.4)
  actor:addAiTaskTargetHurtee(2, true)
  actor:addAiLeapAtTarget(3, 50, 200, 500)
  actor:addAiTaskTargetNearest(3, 0, true, 0, 0.8)
  actor:addAiTaskAtk(3, 0, true, 1.2)
  actor:addAiTaskTargetNonTamed(4, 3400, 200)
  actor:addAiTaskTargetNonTamed(4, 3401, 200)
  actor:addAiTaskTargetNonTamed(4, 3402, 200)
  actor:addAiTaskTargetNonTamed(4, 3403, 200)
  actor:addAiTaskWander(5, 1, 40)
  actor:addAiTaskLookIdle(6, 60)
  actor:addAiTaskWatchClosest(7, 1800)
  actor:addAiTaskBeg(8, 12543, 600)
  actor:addAiTaskTempt(3, 1, 11535, false)
  actor:addAiMate(2, 1, 1, 1, 822)
end

function F3413_Interact(mob, player)
  TameAnimal_Interact(mob, player, 12543, 3406, 20)
  local itemid = player:getCurToolID()
  if itemid == 12543 then
    return true
  end
  return false
end

function F3411_Interact(mob, player)
  TameAnimal_Interact(mob, player, 12508, 3410, 15)
  local itemid = player:getCurToolID()
  if itemid == 12508 then
    return true
  end
  return false
end

function F3820_Init(mob)
end

function F3820_SetAi(actor)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskPanic(2, 1.4)
  actor:addAiTaskTempt(3, 1.2, 12524, false)
  actor:addAiTaskFollowParent(4, 1.2)
  actor:addAiTaskWander(5, 1, 60)
  actor:addAiTaskWatchClosest(5, 600)
  actor:addAiTaskLookIdle(5, 60)
  actor:addAiTaskTempt(3, 1, 11535, false)
end

function F3820_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 12509 and not mob:isAdult() then
    player:playCurToolSound()
    player:shortcutItemUsed()
    if math.random(1, 5) == 4 then
      mob:setGrowingAge(-1)
    end
    return true
  end
  return false
end

function F3818_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskPanic(1, 1.4)
  actor:addAiTaskTempt(2, 1.2, 12543, false)
  actor:addAiTaskTempt(3, 1, 11535, false)
  actor:addAiTaskFollowParent(3, 1.2)
  actor:addAiTaskWander(4, 1, 60)
  actor:addAiTaskWatchClosest(4, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3817_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskPanic(2, 1.4)
  actor:addAiTaskTempt(3, 1.2, 12508, false)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskTempt(3, 1, 11535, false)
  actor:addAiTaskFollowParent(4, 1.2)
  actor:addAiTaskWander(5, 1, 60)
  actor:addAiTaskWatchClosest(5, 600)
  actor:addAiTaskLookIdle(5, 60)
end

function F3430_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskTempt(2, 1.2, 11302, false)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3431_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiLeapAtTarget(2, 50, 200, 500)
  actor:addAiTaskAtk(3, 0, true, 1.2)
  actor:addAiTaskTempt(4, 1.2, 11302, false)
  actor:addAiTaskWatchClosest(5, 600)
  actor:addAiTaskLookIdle(6, 60)
end

function F3432_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiLeapAtTarget(2, 50, 200, 500)
  actor:addAiTaskAtk(3, 0, true, 1.2)
  actor:addAiTaskTempt(4, 1.2, 11302, false)
  actor:addAiTaskWatchClosest(5, 600)
  actor:addAiTaskLookIdle(6, 60)
end

function F3436_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3437_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3438_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3433_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskTempt(2, 1.2, 12503, false)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3434_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskTempt(2, 1.2, 12503, false)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3435_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskTempt(2, 1.2, 12503, false)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3600_SetAi(actor)
  actor:addAiTaskRandSwim(4, 50, 0, 0)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskFishAttack(3, true, 1.5)
  actor:addAiMate(2, 1, 1, 1, 246)
  actor:addAiTaskFishBeg(3, 1, 800, false)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskTargetNearest(4, 0, true, 0)
end

function F3600_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", true)
end

function F3600_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    mob:dropItem(13600, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3602_SetAi(actor)
  actor:addAiTaskRandSwim(2, 100, 4200, 6200)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskFishAttack(1, true, 1.5)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:addAiTaskTargetNonTamed(3, 3623, 200)
  actor:addAiTaskTargetNonTamed(3, 3624, 200)
end

function F3602_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3602_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13602, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3604_SetAi(actor)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAIFishSwarm(2, 25)
end

function F3604_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3604_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13604, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3605_SetAi(actor)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3605_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3605_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13605, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3606_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3606_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3606_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13606, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3607_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3607_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3607_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13607, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3608_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3608_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3608_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13608, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3609_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3609_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3609_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13609, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3610_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3610_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3610_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13610, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3611_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3611_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3611_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13611, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3612_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3612_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3612_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13612, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3613_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3613_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3613_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13613, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3614_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3614_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3614_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13614, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3615_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3615_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3615_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13615, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3616_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3616_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3616_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13616, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3617_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3617_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3617_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13617, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3618_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3618_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3618_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13618, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3619_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishSwarm(2, 25)
end

function F3619_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3619_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11058 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 13619, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3850_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(2, 25, 0, 0)
  actor:addAiTaskFishBeg(1, 1, 800, false)
end

function F3850_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3626_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(3, 25, 5000, 6200)
  actor:addAiTaskFishAttack(2, true, 2)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:addAIFishSwimToSurface(1, 25)
  actor:addAiTaskTargetHurtee(2, true)
end

function F3263_SetAi(actor)
  F3626_SetAi(actor)
end

function F3627_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(3, 25, 5200, 6200)
  actor:addAiTaskFearPlayer(2, 400, 2)
  actor:addAIFishFly(1, 25, 500, 0.2, 0.2)
end

function F3628_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanSwimming", true)
  actor:addAiTaskRandSwim(5, 25, 0, 0)
  actor:addAiTaskFishAttack(2, true, 1.5)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAIFishHoveringAround(3, 1)
end

function F3266_SetAi(actor)
  F3628_SetAi(actor)
end

function F3439_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3440_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3441_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3454_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3455_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3456_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3457_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3458_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3459_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3460_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3461_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3462_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3469_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3470_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3471_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3478_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3479_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3480_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3483_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3484_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3485_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3486_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3487_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3488_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3489_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3490_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3491_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3492_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3495_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3496_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3497_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F4500_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F4501_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F4502_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F4503_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskPanic(1, 1.2)
  actor:addAiTaskWatchClosest(3, 600)
  actor:addAiTaskLookIdle(4, 60)
end

function F3416_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:setAiInvulnerableProb(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiLeapAtTarget(3, 40, 200, 400)
  actor:addAITaskSpecialAct(4, 300, 200, ACTORFLAG_AI_EAT)
  actor:addAiTaskBeg(7, 251, 800)
  actor:addAiTaskTempt(5, 1, 11534, false)
  actor:addAiTaskWander(8, 1)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAITaskFearItem(0, 2, 12526, 600)
end

function F3416_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 12526 then
    mob:addAITaskDissolvedByItem(0, 2, 30)
    return true
  elseif itemid == 11311 then
    player:shortcutItemUsed()
    mob:setPandaRunAwayTick(120)
    return true
  else
    TameAnimal_Interact(mob, player, 251, 3417, 30)
    if itemid == 251 then
      return true
    end
    return false
  end
end

function F3417_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAITaskToppleOver(0)
  actor:setAiInvulnerableProb(1)
  actor:addAITaskHungry(1, 2000)
  actor:addAITaskSpecialAct(2, 0, 200, ACTORFLAG_AI_EAT, 11312)
  actor:addAiTaskSwimming(2)
  actor:addAiTaskFollowDirection(2, 1.1)
  actor:addAiLeapAtTarget(3, 40, 200, 400)
  actor:addAiTaskFollowOwner(5, 2, 1000, 200)
  actor:addAiTaskBeg(7, 251, 800)
  actor:addAiTaskTempt(5, 1, 251, false)
  actor:addAiTaskWander(8, 1)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:showSkin("part1", true)
  actor:addAITaskFearItem(0, 2, 12526, 600)
end

function F3417_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 12526 then
    mob:addAITaskDissolvedByItem(0, 2, 30)
    return true
  elseif itemid == 11311 then
    player:shortcutItemUsed()
    mob:setPandaRunAwayTick(120)
    return true
  elseif mob:getTamed() then
    if mob:getTamedOwnerID() == player:getUin() and 251 == itemid and not mob:getAIToppleOver() then
      player:shortcutItemUsed()
      mob:setFlagBit(ACTORFLAG_AI_EAT, true)
      return true
    elseif not mob:getFlagBit(ACTORFLAG_SIT) and not mob:getFlagBit(ACTORFLAG_AI_EAT) then
      mob:setAIToppleOver(not mob:getAIToppleOver())
      return true
    end
  end
  return true
end

function F3418_SetAi(actor)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskFlyAttack(2, true, 1.5, 44, 1)
  actor:addAiTaskRandFly(4, 25, 16, 2000)
  actor:addAiTaskFlyLoveBlock(3, 133, 500, 1.2, 400)
  actor:addAiTaskFlyLoveBlock(3, 300, 500, 1.2, 400)
  actor:addAiTaskFlyBeg(2, 300, 800, false)
  actor:addAiTaskFlyAttract(3, 1000, 500, 15)
end

function CanSpawnMob(monsterid, world, x, y, z)
  if not WorldMgr then
    return true
  end
  local riddleBirdID = 3897
  local festvialSavageID = 3106
  local fantomId = 3917
  local hour = WorldMgr:getHours()
  if monsterid == riddleBirdID then
    if (18 <= hour or hour <= 6) and FesivialActivity:MidAutumnIsOpened() and FesivialActivity:IsSurviveMode() and FesivialActivity:GetMidAutumnConfig().riddleBird then
      local air = world:isBlockAir(x, y, z)
      local cube = world:isBlockNormalCube(x, y + 1, z)
      return true
    else
      return false
    end
  elseif monsterid == festvialSavageID then
    if (18 <= hour or hour <= 6) and FesivialActivity:MidAutumnIsOpened() and FesivialActivity:IsSurviveMode() and FesivialActivity:GetMidAutumnConfig().festvialSavage then
      return true
    else
      return false
    end
  elseif monsterid == fantomId then
    if 0 <= hour and hour <= 6 then
      return true
    else
      return false
    end
  end
  return true
end

function F3106_Init(actor)
  if not FesivialActivity:MidAutumnIsOpened() then
    actor:setNeedClear(0)
  end
end

function F3897_Init(actor)
  local flyMob = tolua.cast(actor, "ClientFlyMob")
  flyMob:setHpProgressBarOffsetY(50)
  if not FesivialActivity:MidAutumnIsOpened() then
    actor:setNeedClear(0)
  end
  if not CurWorld then
    return
  end
  local x, y, z = 1, 1, 1
  x, y, z = actor:getPosition(x, y, z)
  local height = 3
  for i = height, 0, -1 do
    if CurWorld:getBlockID(x, y + height, z) == 0 then
      actor:setPosition(x, y + height, z)
      return
    end
  end
end

function F3897_SetAi(actor)
  actor:addAiTaskRandFly(2, 25, 10, 2000)
  actor:addAiTaskFlyAttract(1, 400, 200, 150000000, 1, 1)
end

function F3897_LoadData(actor, str)
  str = str or ""
  g_F3897Data = g_F3897Data or {}
  local data = JSON:decode(str) or {}
  if not data or not data.guessID then
    local config = FesivialActivity:GetMidAutumnConfig().riddles
    data.guessID = math.random(1, #config)
  end
  g_F3897Data[actor:getObjId()] = data
end

function F3897_GetLuaData(objId)
  g_F3897Data = g_F3897Data or {}
  if not g_F3897Data[objId] then
    local data = {}
    local config = FesivialActivity:GetMidAutumnConfig().riddles
    data.guessID = math.random(1, #config)
    g_F3897Data[objId] = data
  end
  return g_F3897Data[objId]
end

function F3897_SaveData(actor)
  g_F3897Data = g_F3897Data or {}
  local str = JSON:encode(g_F3897Data[actor:getObjId()]) or ""
  return str
end

g_F3897TempFlag = {}

function F3897_Interact(mob, player)
  local objId = mob:getObjId()
  if g_F3897TempFlag[objId] then
    local curPlayer = CurWorld:getActorMgr():findActorByWID(g_F3897TempFlag[objId].objId)
    if curPlayer and curPlayer:getObjId() ~= player:getObjId() then
      return true
    end
    if g_F3897TempFlag[objId].answer then
      return true
    end
  end
  g_F3897TempFlag[objId] = {
    objId = player:getObjId()
  }
  F3897_GetLuaData(objId)
  if not player:hasUIControl() then
    FestivalMgr:handlePlayerInteractRiddleBird(player, "MiniUIRiddlesMain", JSON:encode({objId = objId}))
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ingame"
    })
    local riddlesUI = GetInst("MiniUIManager"):GetUI("MiniUIRiddlesMain")
    if not riddlesUI or not riddlesUI.rootNode:isVisible() then
      GetInst("MiniUIManager"):OpenUI("main_lanternriddle", "miniui/miniworld/ingame", "MiniUIRiddlesMain", {objId = objId})
    end
  end
  return true
end

function RiddleBird_PlayerAnswer(player, mob, answer)
  local actorID = mob:getObjId()
  if player:getWorld():isRemoteMode() then
    FestivalMgr:answerRiddleBird(player, actorID, answer)
  else
    local mob = CurWorld:getActorMgr():findActorByWID(actorID)
    if not mob then
      return
    end
    local guessID = g_F3897Data[actorID].guessID
    if not guessID then
      return
    end
    local config = FesivialActivity:GetMidAutumnConfig().riddles
    local riddleData = config[guessID]
    if riddleData.rightAnswer == answer then
      ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 11904, 1)
      mob:playAnimById(100809)
    else
      mob:playAnimById(100810)
    end
    g_F3897TempFlag[actorID].answer = true
    mob:ClearMob(40)
  end
end

function F3897_Release(mob)
  g_F3897Data = g_F3897Data or {}
  g_F3897Data[mob:getObjId()] = nil
  g_F3897TempFlag[mob:getObjId()] = nil
end

function F3897_OnDie(mob)
end

function F3418_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function Butterfly_SetAi(actor)
  actor:addAiTaskFlyPanic(1, 3, 10)
  actor:addAiTaskFlyAttract(2, 1000, 500, 15)
  actor:addAiTaskStayFlower(4, 4, 0.4, 120, 30, 120, 30)
  actor:addAiTaskRandFly(5, 60, 32, 1600)
end

function Butterfly_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11320 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", g_ButterflyToItemID[mob:getDefID()], 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3885_SetAi(actor)
  Butterfly_SetAi(actor)
end

function F3885_Init(mob)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3885_Interact(mob, player)
  return Butterfly_Interact(mob, player)
end

function F3886_SetAi(actor)
  Butterfly_SetAi(actor)
end

function F3886_Init(mob)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3886_Interact(mob, player)
  return Butterfly_Interact(mob, player)
end

function F3887_SetAi(actor)
  Butterfly_SetAi(actor)
end

function F3887_Init(mob)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3887_Interact(mob, player)
  return Butterfly_Interact(mob, player)
end

function F3888_SetAi(actor)
  Butterfly_SetAi(actor)
end

function F3888_Init(mob)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3888_Interact(mob, player)
  return Butterfly_Interact(mob, player)
end

function F3889_SetAi(actor)
  Butterfly_SetAi(actor)
end

function F3889_Init(mob)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3889_Interact(mob, player)
  return Butterfly_Interact(mob, player)
end

function F3890_SetAi(actor)
  Butterfly_SetAi(actor)
end

function F3890_Init(mob)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3890_Interact(mob, player)
  return Butterfly_Interact(mob, player)
end

function F3255_Init(mob)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3255_SetAi(actor)
  actor:addAiTaskChangeBlock(3, 224, 0, 4, 0.1, 480, 180)
  Butterfly_SetAi(actor)
end

function F3255_Interact(mob, player)
  return Butterfly_Interact(mob, player)
end

function F3419_SetAi(actor)
  actor:addAiTaskRandFly(3, 50, 16, 3000)
  actor:addAiTaskFlyBeg(1, 12511, 800, false)
  actor:addAiTaskPanic(2, 3.25, 1.0E-4)
end

function F3419_Init(mob)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setAvoidWater", false)
end

function F3419_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11320 then
    player:shortcutItemUsed()
    player:playCurToolSound()
    ActorComponentCallModule(mob, "DropItemComponent", "dropItem", 748, 1)
    mob:ClearMob()
    return true
  end
  return false
end

function F3270_Init(mob)
  F3419_Init(mob)
end

function F3270_SetAi(actor)
  F3419_SetAi(actor)
end

function F3270_Interact(mob, player)
  return F3419_Interact(mob, player)
end

function F3010_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 3)
  actor:addAiTaskWander(9, 1)
  actor:addAiTaskTempt(5, 1, 12529, false)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
end

function F3011_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 3)
  actor:addAiTaskWander(9, 1)
  actor:addAiTaskTempt(5, 1, 12529, false)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
end

function F3012_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 3)
  actor:addAiTaskWander(9, 1)
  actor:addAiTaskTempt(5, 1, 12529, false)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
end

function F3018_SetAi(actor)
  actor:setOxygenNeed(false)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 3)
  actor:addAiTaskWander(9, 1)
  actor:addAiTaskTempt(5, 1, 12529, false)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
end

function F3019_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskPanic(1, 3)
  actor:addAiTaskWander(9, 1)
  actor:addAiTaskTempt(5, 1, 144, false)
  actor:addAiTaskTempt(5, 1, 145, false)
  actor:addAiTaskTempt(5, 1, 146, false)
  actor:addAiTaskTempt(5, 1, 147, false)
  actor:addAiTaskTempt(5, 1, 148, false)
  actor:addAiTaskTempt(5, 1, 149, false)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
end

function F3021_GetInfo(testId)
  local id = 3021
  local spawnTime = 8
  local attachmentIds = {321, 322}
  local liveTime = 10
  local attachmentId = attachmentIds[math.random(2)]
  return id, spawnTime, liveTime, attachmentId
end

function F3021_SetAi(actor)
end

function F3021_GetInteractItemInfo()
  local interactItemInfo = {
    {
      id = 828,
      name = "\232\136\146\233\128\130\231\154\132\229\186\138",
      num = 2,
      appearProbability = 12,
      awardArea = {"A", "D"},
      awardAreaProbability = {100, 100},
      animId = 0,
      itemType = 1
    },
    {
      id = 12202,
      name = "\231\154\174\232\131\184\231\148\178",
      num = 2,
      appearProbability = 24,
      awardArea = {"A", "D"},
      awardAreaProbability = {100, 50},
      animId = 0,
      itemType = 1
    },
    {
      id = 12543,
      name = "\231\131\164\229\133\168\233\184\161",
      num = 2,
      appearProbability = 36,
      awardArea = {"A", "D"},
      awardAreaProbability = {100, 50},
      animId = 0,
      itemType = 1
    },
    {
      id = 12540,
      name = "\233\149\191\230\157\161\233\186\166\229\140\133",
      num = 2,
      appearProbability = 48,
      awardArea = {"A", "D"},
      awardAreaProbability = {100, 50},
      animId = 0,
      itemType = 1
    },
    {
      id = 820,
      name = "\228\185\166\230\159\156",
      num = 1,
      appearProbability = 60,
      awardArea = {"B", "D"},
      awardAreaProbability = {100, 100},
      animId = 0,
      itemType = 1
    },
    {
      id = 1063,
      name = "\232\147\157\229\155\190\229\183\165\228\189\156\229\143\176",
      num = 1,
      appearProbability = 68,
      awardArea = {"B", "D"},
      awardAreaProbability = {100, 100},
      animId = 0,
      itemType = 1
    },
    {
      id = 13800,
      name = "\232\191\135\229\177\177\232\189\166",
      num = 2,
      appearProbability = 76,
      awardArea = {"B", "D"},
      awardAreaProbability = {100, 50},
      animId = 0,
      itemType = 1
    },
    {
      id = 844,
      name = "\233\135\145\229\188\185\231\176\167",
      num = 1,
      appearProbability = 84,
      awardArea = {"B", "D"},
      awardAreaProbability = {100, 50},
      animId = 0,
      itemType = 1
    },
    {
      id = 748,
      name = "\232\144\164\231\129\171\232\153\171\231\142\187\231\146\131\231\147\182",
      num = 3,
      appearProbability = 92,
      awardArea = {"B", "D"},
      awardAreaProbability = {100, 50},
      animId = 0,
      itemType = 1
    },
    {
      id = 11204,
      name = "\229\173\148\233\155\128\231\159\179",
      num = 1,
      appearProbability = 100,
      awardArea = {"B", "D"},
      awardAreaProbability = {100, 50},
      animId = 0,
      itemType = 1
    },
    {
      id = 11311,
      name = "\229\138\168\231\137\169\232\130\165\230\150\153",
      num = 1,
      appearProbability = 0,
      awardArea = {"E"},
      awardAreaProbability = {100},
      animId = 100158,
      itemType = 2
    },
    {
      id = 12566,
      name = "\229\157\143\230\142\137\231\154\132\233\165\186\229\173\144",
      num = 1,
      appearProbability = 0,
      awardArea = {"E"},
      awardAreaProbability = {100},
      animId = 100158,
      itemType = 2
    },
    {
      id = 11302,
      name = "\229\133\189\233\170\168",
      num = 1,
      appearProbability = 0,
      awardArea = {"F"},
      awardAreaProbability = {100},
      animId = 100168,
      itemType = 2
    },
    {
      id = 12526,
      name = "\229\165\135\230\128\170\231\154\132\232\130\152\229\173\144",
      num = 1,
      appearProbability = 0,
      awardArea = {"F"},
      awardAreaProbability = {100},
      animId = 100168,
      itemType = 2
    },
    {
      id = 12527,
      name = "\232\156\152\232\155\155\232\133\191",
      num = 1,
      appearProbability = 0,
      awardArea = {"F"},
      awardAreaProbability = {100},
      animId = 100168,
      itemType = 2
    },
    {
      id = 12504,
      name = "\232\156\130\229\183\162\231\162\142\231\137\135",
      num = 1,
      appearProbability = 0,
      awardArea = {"G"},
      awardAreaProbability = {100},
      animId = 100131,
      itemType = 2
    },
    {
      id = 12576,
      name = "\230\179\161\230\179\161\231\179\150",
      num = 1,
      appearProbability = 0,
      awardArea = {"G"},
      awardAreaProbability = {100},
      animId = 100131,
      itemType = 2
    },
    {
      id = 12500,
      name = "\233\135\142\230\158\156",
      num = 1,
      appearProbability = 0,
      awardArea = {"G"},
      awardAreaProbability = {100},
      animId = 100131,
      itemType = 2
    }
  }
  return interactItemInfo
end

function F3021_GetAwardItemInfo()
  local awardItemInfo = {
    A = {
      {
        id = 300,
        name = "\229\144\145\233\152\179\232\138\177",
        num = 1,
        probability = 8
      },
      {
        id = 301,
        name = "\228\184\129\233\166\153\232\138\177",
        num = 1,
        probability = 16
      },
      {
        id = 302,
        name = "\230\152\159\232\190\176\232\138\177",
        num = 1,
        probability = 24
      },
      {
        id = 303,
        name = "\233\190\153\232\161\128\232\138\177",
        num = 1,
        probability = 32
      },
      {
        id = 304,
        name = "\233\163\142\228\191\161\229\173\144",
        num = 1,
        probability = 40
      },
      {
        id = 305,
        name = "\233\190\153\231\136\170\232\141\137",
        num = 1,
        probability = 48
      },
      {
        id = 306,
        name = "\233\190\153\232\161\128\230\160\145",
        num = 1,
        probability = 56
      },
      {
        id = 311,
        name = "\229\176\143\231\153\189\232\143\138",
        num = 1,
        probability = 64
      },
      {
        id = 312,
        name = "\233\187\132\233\146\159\232\138\177",
        num = 1,
        probability = 72
      },
      {
        id = 313,
        name = "\233\135\142\232\148\183\232\150\135",
        num = 1,
        probability = 80
      },
      {
        id = 666,
        name = "\231\161\172\231\160\130\229\157\151",
        num = 8,
        probability = 85
      },
      {
        id = 126,
        name = "\233\173\148\229\143\164\229\178\169",
        num = 8,
        probability = 90
      },
      {
        id = 12240,
        name = "\229\176\143\229\189\169\232\155\139",
        num = 10,
        probability = 95
      },
      {
        id = 11810,
        name = "\233\158\141",
        num = 1,
        probability = 100
      }
    },
    B = {
      {
        id = 12550,
        name = "\233\166\153\230\186\162\233\186\166\229\140\133",
        num = 1,
        probability = 6
      },
      {
        id = 12551,
        name = "\233\166\153\230\186\162\232\150\175\230\157\161",
        num = 1,
        probability = 12
      },
      {
        id = 12552,
        name = "\233\166\153\230\186\162\230\150\185\229\141\151\231\147\156\230\180\190",
        num = 1,
        probability = 18
      },
      {
        id = 12553,
        name = "\233\166\153\230\186\162\233\165\188\229\185\178",
        num = 1,
        probability = 24
      },
      {
        id = 12555,
        name = "\233\166\153\230\186\162\233\135\142\232\144\157\229\141\156",
        num = 1,
        probability = 30
      },
      {
        id = 12556,
        name = "\233\166\153\230\186\162\232\165\191\231\147\156\230\177\129",
        num = 1,
        probability = 36
      },
      {
        id = 12557,
        name = "\233\166\153\230\186\162\230\176\180\230\158\156\230\139\188\231\155\152",
        num = 1,
        probability = 42
      },
      {
        id = 12558,
        name = "\233\166\153\230\186\162\231\131\164\233\184\161",
        num = 1,
        probability = 48
      },
      {
        id = 12559,
        name = "\233\166\153\230\186\162\231\137\155\229\160\161",
        num = 1,
        probability = 54
      },
      {
        id = 12560,
        name = "\233\166\153\230\186\162\231\190\138\231\133\178",
        num = 1,
        probability = 60
      },
      {
        id = 12562,
        name = "\233\166\153\230\186\162\229\188\130\229\145\179\232\133\191",
        num = 1,
        probability = 66
      },
      {
        id = 11315,
        name = "\229\156\176\229\191\131\228\185\139\231\156\188",
        num = 1,
        probability = 72
      },
      {
        id = 126,
        name = "\233\173\148\229\143\164\229\178\169",
        num = 24,
        probability = 78
      },
      {
        id = 12240,
        name = "\229\176\143\229\189\169\232\155\139",
        num = 24,
        probability = 84
      },
      {
        id = 11203,
        name = "\232\147\157\233\146\187\231\159\179",
        num = 1,
        probability = 90
      },
      {
        id = 550,
        name = "\232\141\167\229\133\137\230\153\182\229\157\151",
        num = 1,
        probability = 96
      },
      {
        id = 12963,
        name = "\230\152\159\230\152\159\231\164\188\231\155\146",
        num = 1,
        probability = 100
      }
    },
    C = {},
    D = {
      {
        id = 11806,
        name = "\228\191\161\231\186\184",
        num = 1,
        probability = 100
      }
    },
    E = {
      {
        id = 1003002,
        name = "\229\143\152\233\184\161\239\188\13630s\239\188\137",
        num = 1,
        probability = 14
      },
      {
        id = 1004002,
        name = "\229\143\152\231\137\155\239\188\13630s\239\188\137",
        num = 1,
        probability = 21
      },
      {
        id = 1005002,
        name = "\229\143\152\231\190\138\239\188\13630s\239\188\137",
        num = 1,
        probability = 55
      },
      {
        id = 1006002,
        name = "\229\143\152\230\129\182\233\173\148\239\188\13630s\239\188\137",
        num = 1,
        probability = 82
      },
      {
        id = 1007002,
        name = "\229\143\152\231\140\170\239\188\13630s\239\188\137",
        num = 1,
        probability = 94
      },
      {
        id = 1008002,
        name = "\229\143\152\229\155\162\229\173\144\239\188\13630s\239\188\137",
        num = 1,
        probability = 100
      }
    },
    F = {
      {
        id = 38001,
        name = "\229\143\141\229\144\145\239\188\13660s\239\188\137",
        num = 1,
        probability = 14
      },
      {
        id = 33001,
        name = "\231\157\128\231\129\171\239\188\1361\231\186\1674s\239\188\137",
        num = 1,
        probability = 21
      },
      {
        id = 8003,
        name = "\232\191\159\231\188\147\239\188\1363\231\186\1675s\239\188\137",
        num = 3,
        probability = 55
      },
      {
        id = 60001,
        name = "\228\184\173\230\175\146\239\188\1361\231\186\1675s\239\188\137",
        num = 1,
        probability = 82
      },
      {
        id = 42002,
        name = "\230\179\161\230\179\161\239\188\1362\231\186\16715s\239\188\137",
        num = 2,
        probability = 100
      }
    },
    G = {
      {
        id = 6003,
        name = "\232\183\179\233\171\152\233\171\152\239\188\1363\231\186\16760s\239\188\137",
        num = 3,
        probability = 14
      },
      {
        id = 4003,
        name = "\231\150\190\232\183\145\239\188\1363\231\186\167180s\239\188\137",
        num = 3,
        probability = 55
      },
      {
        id = 14003,
        name = "\230\140\150\230\142\152\229\185\184\232\191\144\239\188\1363\231\186\16760s\239\188\137",
        num = 3,
        probability = 82
      },
      {
        id = 3003,
        name = "\231\148\159\229\145\189\230\129\162\229\164\141\239\188\1363\231\186\16745s\239\188\137",
        num = 3,
        probability = 100
      }
    }
  }
  return awardItemInfo
end

function F3021_Get_AES(isInteractable)
  local animIds = {100155}
  local effect = "aixinrenwu"
  local sound = "npc.deal_succeed"
  local animIdEx = 100170
  if isInteractable then
    local animId = animIds[math.random(1, #animIds)]
    return animId, effect, sound
  else
    return animIdEx
  end
end

F3021_CurNeedItemId = 0
F3021_CurNeedItemCount = 0
F3021_CurAnimId = 0

function F3021_GetCurNeedItemId()
  local interactItemInfo = F3021_GetInteractItemInfo()
  local random = math.random(1, 100)
  local itemIndex = 0
  for i = #interactItemInfo, 1, -1 do
    if interactItemInfo[i].appearProbability ~= 0 then
      if 1 < i then
        if random <= interactItemInfo[i].appearProbability and random > interactItemInfo[i - 1].appearProbability then
          itemIndex = i
          break
        end
      else
        itemIndex = i
        break
      end
    end
  end
  if interactItemInfo[itemIndex] then
    F3021_CurNeedItemId = interactItemInfo[itemIndex].id
    F3021_CurNeedItemCount = 0
    return F3021_CurNeedItemId
  else
    return 0
  end
end

function F3021_GetCurNeedItemIdWithOutRandom()
  return F3021_CurNeedItemId
end

function F3021_SetCurNeedItemId(id)
  F3021_CurNeedItemId = id
end

function F3021_SetCurNeedItemCount(count)
  F3021_CurNeedItemCount = count
end

function F3021_GetCurNeedItemCount()
  local maxCount = 0
  local interactItemInfo = F3021_GetInteractItemInfo()
  for i = 1, #interactItemInfo do
    if interactItemInfo[i].id == F3021_CurNeedItemId then
      maxCount = interactItemInfo[i].num
      break
    end
  end
  return F3021_CurNeedItemCount, maxCount
end

function F3021_GetCurAnimId()
  return F3021_CurAnimId
end

function F3021_Interact(mob, player)
  local function getAwardAreaTable(singleItemInfo)
    local awardAreaTable = {}
    
    local singleItemAwardAreas = singleItemInfo.awardArea
    local singleItemAwardProbability = singleItemInfo.awardAreaProbability
    for i = 1, #singleItemAwardAreas do
      local aArea = singleItemAwardAreas[i]
      local aAreaProbability = singleItemAwardProbability[i]
      local randomArea = math.random(1, 100)
      if aAreaProbability >= randomArea then
        table.insert(awardAreaTable, aArea)
      end
    end
    return awardAreaTable
  end
  
  local function checkIsInteractable(itemId, awardAreaTable)
    local isInteractable = false
    if itemId == F3021_CurNeedItemId then
      isInteractable = true
    else
      for i = 1, #awardAreaTable do
        local aArea = awardAreaTable[i]
        if aArea == "E" or aArea == "F" or aArea == "G" then
          isInteractable = true
          break
        end
      end
    end
    return isInteractable
  end
  
  local function getAwardTable(awardAreaTable)
    local awardTable = {}
    for i = 1, #awardAreaTable do
      local awardItemInfo = F3021_GetAwardItemInfo()
      local awardItemArray = awardItemInfo[awardAreaTable[i]]
      local randomAward = math.random(1, 100)
      local awardIndex = 0
      for j = #awardItemArray, 1, -1 do
        if awardItemArray[j].probability ~= 0 then
          if 1 < j then
            if randomAward <= awardItemArray[j].probability and randomAward > awardItemArray[j - 1].probability then
              awardIndex = j
              break
            end
          else
            awardIndex = j
            break
          end
        end
      end
      if awardIndex ~= 0 then
        local award = awardItemArray[awardIndex]
        table.insert(awardTable, award)
      end
    end
    return awardTable
  end
  
  local function checkIsBuffAward(singleItemInfo)
    local isBuffAward = false
    if singleItemInfo.itemType == 2 then
      isBuffAward = true
    end
    return isBuffAward
  end
  
  local function interactItemAwardItem(awardTable)
    local curCount, maxCount = F3021_GetCurNeedItemCount()
    local shortcutNum = player:getCurShortcutItemNum()
    local remainNum = maxCount - curCount
    local canUseNum = shortcutNum
    if shortcutNum > remainNum then
      canUseNum = remainNum
    end
    curCount = curCount + canUseNum
    if curCount == maxCount then
      print("\230\187\191\232\182\179\230\149\176\233\135\143\233\156\128\230\177\130\239\188\140\232\142\183\229\190\151\229\165\150\229\138\177")
      for i = 1, #awardTable do
        local finalAward = awardTable[i]
        if finalAward.id == 11806 then
          local letterDataJson = F3021_GetLetterStr()
          ActorComponentCallModule(mob, "DropItemComponent", "dropSpecialLetterItem", finalAward.id, finalAward.num, letterDataJson)
        else
          ActorComponentCallModule(mob, "DropItemComponent", "dropItem", finalAward.id, finalAward.num)
        end
      end
    end
    F3021_SetCurNeedItemCount(curCount)
    F3021_Statistics(player)
    player:shortcutItemAllUsed(canUseNum)
    local animId, effect, sound = F3021_Get_AES(true)
    mob:getBody():playAnimBySeqId(animId)
    F3021_CurAnimId = animId
    ActorComponentCallModule(mob, "SoundComponent", "playSound", sound, 1, 1)
    ActorComponentCallModule(mob, "EffectComponent", "playBodyEffectByName", "aixinrenwu")
    return true
  end
  
  local function interactBuffAwardItem(singleItemInfo, awardTable)
    F3021_Statistics(player)
    player:shortcutItemUsed(true)
    local finalAward = awardTable[1]
    local buffId = math.floor(finalAward.id / 1000)
    player:getPlayerAttrib():addBuff(buffId, finalAward.num)
    local animId = singleItemInfo.animId
    mob:getBody():playAnimBySeqId(animId)
    F3021_CurAnimId = animId
    return false
  end
  
  local function interactNoNeedItem()
    local animId = F3021_Get_AES(false)
    mob:getBody():playAnimBySeqId(animId)
    F3021_CurAnimId = animId
    return false
  end
  
  local itemid = player:getCurToolID()
  local interactItemInfo = F3021_GetInteractItemInfo()
  local isInteractable = false
  for i = 1, #interactItemInfo do
    if interactItemInfo[i].id == itemid then
      local awardAreaTable = getAwardAreaTable(interactItemInfo[i])
      isInteractable = checkIsInteractable(itemid, awardAreaTable)
      if isInteractable then
        local awardTable = getAwardTable(awardAreaTable)
        local isBuffAward = checkIsBuffAward(interactItemInfo[i])
        if not isBuffAward then
          print("\228\184\142\231\136\177\229\191\131\229\164\167\228\189\191\228\186\164\230\152\147\232\142\183\229\190\151\233\129\147\229\133\183\231\177\187\229\158\139\231\154\132\233\129\147\229\133\183")
          return interactItemAwardItem(awardTable)
        else
          print("\228\184\142\231\136\177\229\191\131\229\164\167\228\189\191\228\186\164\230\152\147\232\142\183\229\190\151BUFF\231\177\187\229\158\139\231\154\132\233\129\147\229\133\183")
          return interactBuffAwardItem(interactItemInfo[i], awardTable)
        end
      end
    end
  end
  if not isInteractable then
    print("\228\184\142\231\136\177\229\191\131\229\164\167\228\189\191\228\186\164\230\152\147\229\174\131\228\184\141\233\156\128\232\166\129\231\154\132\233\129\147\229\133\183")
    return interactNoNeedItem()
  end
end

function F3021_Statistics(player)
  local playerUin = player:getUin()
  local itemId = player:getCurToolID()
  statisticsGameEvent(60001, "%d", playerUin, "%d", itemId)
end

function F3021_GetLetterStr()
  local titles = {
    21562,
    21564,
    21566,
    21568,
    21570,
    21572,
    21574,
    21576,
    21578
  }
  local contents = {
    21563,
    21565,
    21567,
    21569,
    21571,
    21573,
    21575,
    21577,
    21579
  }
  local authorIds = {
    21583,
    21584,
    21585,
    21586,
    21587,
    21588,
    21589,
    21590,
    21590
  }
  local randomIndex = math.random(1, 9)
  local title = GetS(titles[randomIndex])
  local content = GetS(contents[randomIndex])
  local authorName = GetS(authorIds[randomIndex])
  local letterId = randomIndex
  local letterData = {
    title = title,
    context = content,
    authorName = authorName,
    letterId = letterId
  }
  local letterDataJson = JSON:encode(letterData)
  return letterDataJson
end

function F3021_GetEnchantIds()
  local ids = {}
  local enchantNum = DefMgr:getCurAccordEnchantsNum()
  local randomTimes = math.random(1, 5)
  for i = 1, #randomTimes do
    local enchantId = math.random(1, enchantNum)
    local enchantLevel = math.random(1, 5)
    local finalId = enchantId * 100 + enchantLevel
    table.insert(ids, finalId)
  end
  local idsJson = JSON:encode(ids)
  return idsJson
end

function F3103_SetAi(actor)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:setOxygenNeed(false)
  actor:addAiTaskWizardProjectileAttack(3, 1.4, 80, 60, 1500, 15067, 1, 0, 1)
  actor:addAiTaskWizardAttack(2, 0.2, 0, 0, 20, 60, 160, 46, 1, 15)
  actor:addAiTaskWizardFly(4, 50, 16, 0, 1000)
end

function F3110_SetAi(actor)
  actor:setOxygenNeed(false)
  actor:addAiTaskPlayerPanic(5, 4, 500, 40, 40)
  actor:addAiTaskCombine(1, 1.4, 1600, 0, 100, 0.3)
  actor:addAiTaskSeparatePanic(1, 1.4, 300)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskTempt(3, 1, 12553, false)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskProjectileAttack(4, 1, 80, 60, 1500, 15058, 1, 0, 1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskBeg(8, 12553, 800)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskClosestDance(6, 30, 3, 2, 2000, 2, 200, 20)
  actor:addAiTaskMakeTrouble(3, 1045, 160, 1, 20, true)
  actor:addAiTaskMakeTrouble(3, 800, 160, 1, 20, true)
  actor:addAiTaskMakeTrouble(3, 802, 160, 1, 20, true)
end

function F3110_Interact(mob, player)
  TameAnimal_Interact(mob, player, 12553, 3124, 6)
  local itemid = player:getCurToolID()
  if itemid == 12553 then
    return true
  end
  return false
end

function F3124_SetAi(actor)
  actor:setOxygenNeed(false)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskSit(2)
  actor:addAiTaskProjectileAttack(4, 1, 20, 60, 1500, 15058, 1, 0, 1)
  actor:addAiTaskFollowOwner(5, 2, 1000, 200)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskBeg(8, 12553, 800)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetOnwnerHurtee(1)
  actor:addAiTaskTargetOnwnerHurter(2)
  actor:addAiTaskTargetHurtee(3, true)
end

function F3124_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() and mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
    mob:setAISitting(not mob:getSitting())
    return true
  end
  return false
end

function F3111_SetAi(actor)
  actor:setOxygenNeed(false)
  actor:addAiTaskCombine(1, 1.4, 1600, 0, 100, 0.3)
  actor:addAiTaskSeparatePanic(1, 1.4, 300)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskProjectileAttack(4, 1, 80, 60, 1500, 15059, 1, 0, 1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskBeg(8, 12557, 800)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:addAiTaskClosestDance(0, 30, 3, 2, 2000, 2, 200)
end

function F3111_Interact(mob, player)
  TameAnimal_Interact(mob, player, 12557, 3125, 6)
  local itemid = player:getCurToolID()
  if itemid == 12557 then
    return true
  end
  return false
end

function F3125_SetAi(actor)
  actor:setOxygenNeed(false)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskSit(2)
  actor:addAiTaskProjectileAttack(4, 1, 20, 60, 1500, 15059, 1, 0, 1)
  actor:addAiTaskFollowOwner(5, 2, 1000, 200)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskBeg(8, 12557, 800)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetOnwnerHurtee(1)
  actor:addAiTaskTargetOnwnerHurter(2)
  actor:addAiTaskTargetHurtee(3, true)
end

function F3125_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() and mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
    mob:setAISitting(not mob:getSitting())
    return true
  end
  return false
end

function F3112_SetAi(actor)
  actor:setOxygenNeed(false)
  actor:addAITaskBumpAttack(1, 1000, 30, 50, 10, 1, 60, 110, 2)
  actor:addAiTaskCombine(1, 1.4, 1600, 0, 100, 0.3)
  actor:addAiTaskSeparatePanic(1, 1.4, 300)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskAtk(4, 0, true, 2)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskBeg(8, 12552, 800)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:addAiTaskClosestDance(0, 30, 3, 2, 2000, 2, 200)
end

function F3112_Interact(mob, player)
  TameAnimal_Interact(mob, player, 12552, 3126, 6)
  local itemid = player:getCurToolID()
  if itemid == 12552 then
    return true
  end
  return false
end

function F3126_SetAi(actor)
  actor:setOxygenNeed(false)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskSit(2)
  actor:addAiTaskAtk(4, 0, true, 1)
  actor:addAiTaskFollowOwner(5, 2, 1000, 200)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskBeg(8, 12507, 800)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetOnwnerHurtee(1)
  actor:addAiTaskTargetOnwnerHurter(2)
  actor:addAiTaskTargetHurtee(3, true)
end

function F3126_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() and mob:getTamedOwnerID() == player:getUin() and 0 == mob:isBreedItem(itemid) then
    mob:setAISitting(not mob:getSitting())
    return true
  end
  return false
end

function F3113_SetAi(actor)
  actor:setOxygenNeed(false)
  actor:addAiTaskSeparate(1, 30)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskProjectileAttack(4, 1, 80, 60, 1500, 15061, 1, 0, 1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
end

function F3114_SetAi(actor)
  actor:setOxygenNeed(false)
  actor:addAiTaskSeparate(1, 30)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskProjectileAttack(4, 1, 80, 60, 1500, 15062, 1, 0, 3)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
end

function F3115_SetAi(actor)
  actor:setOxygenNeed(false)
  actor:addAiTaskSeparate(1, 30)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskProjectileAttack(4, 1, 80, 60, 1500, 15063, 1, 0, 1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
end

function F3116_SetAi(actor)
  actor:setOxygenNeed(false)
  actor:addAiTaskSeparate(1, 30)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskProjectileAttack(4, 1, 80, 60, 1500, 15064, 1, 0, 1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
end

function F3117_SetAi(actor)
  actor:setOxygenNeed(false)
  actor:addAiTaskSeparate(1, 30)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskProjectileAttack(4, 1, 80, 60, 1500, 15065, 1, 0, 1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
end

function F3118_SetAi(actor)
  actor:setOxygenNeed(false)
  actor:addAiTaskSeparate(1, 30)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskProjectileAttack(4, 1, 80, 60, 1500, 15066, 1, 0, 1)
  actor:addAiTaskWander(5, 1)
  actor:addAiTaskWatchClosest(6, 800)
  actor:addAiTaskLookIdle(6)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
end

function F3511_SetAi(actor)
  actor:setOxygenNeed(false)
  actor:addAiTaskWizardProjectileAttack(4, 1, 80, 60, 1500, 15516, 1, 0, 1)
  actor:addAiTaskGhostBombAttack(3, 1, 80, 60, 1500, 15518, 1, 0, 4)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:addAiTaskWizardFly(5, 50, 16, 4, 2000)
end

function F3512_SetAi(actor)
  actor:setOxygenNeed(false)
  actor:addAiTaskWizardProjectileAttack(4, 1, 80, 60, 1500, 15515, 1, 0, 1)
  actor:addAiTaskGhostIceAttack(3, 1, 80, 60, 1500, 15517, 1, 0, 16)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:addAiTaskWizardFly(5, 50, 16, 4, 2000)
end

function F3513_SetAi(actor)
  actor:setOxygenNeed(false)
  actor:addAiTaskFlyAttack(4, true, 1.5, 44, 1)
  actor:addAiTaskGhostBombAttack(3, 1, 80, 60, 1500, 15063, 1, 0, 6)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:addAiTaskWizardFly(5, 50, 16, 4, 3000)
end

function F3510_Init(actor)
  if actor.setSleep then
    actor:setSleep(100)
    actor:setBeatGround(100, 100, 150, 8, 8, 24)
    actor:setNormalState(300)
  end
end

function F3514_Init(actor)
  if actor.setSleep then
    actor:setSleep(100)
    actor:setAttackNormal(1500, 500, 45, 45)
    actor:setAttackCombo(20, 20, 30, 30, 30)
    actor:setAttackLaser(50, 100)
    actor:setAttackRockwave(200, 300, 30)
    actor:setAttackRevengeroar(20)
    actor:setStun(300)
    actor:setTransformState(600)
    actor:setTotem(24, 64)
  end
end

function FCustomActor_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanFly", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskTargetHurtee(2, true)
  actor:addAiTaskAtk(3, 0, true, 1)
  actor:addAiTaskTempt(3, 1, 1020, false)
  actor:addAiTaskWander(8, 1)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(10)
end

function MobModifyWildmanName(objId)
end

local eqname = {
  "head",
  "breast",
  "leg",
  "shoe",
  "back",
  "hand"
}
local proname = {
  "base",
  "pro",
  "eq"
}

local function getCompareDefId(defId)
  if defId == 3200 or defId == 3202 then
    return true
  end
  if defId == 3237 then
    return false
  end
  if 3233 <= defId and defId <= 3239 then
    return true
  end
  return false
end

function getMobSubModeName(mob, slot, level)
  local strname = ""
  if slot < 1 and 6 < slot then
    return ""
  end
  local equipid = mob:getEquipItem(slot - 1)
  local profess = AIFunctionMgr:getProfession(mob)
  local hairid = AIFunctionMgr:getHairId(mob)
  if (equipid ~= 0 or 0 < level) and slot < 5 then
    local mobtool = DefMgr:getToolDef(equipid)
    strname = string.format("%s_%s_%d", eqname[slot], proname[3], 0 < level and level or mobtool.Level)
  elseif profess ~= 0 and (slot == 1 or slot == 5) then
    strname = string.format("%s_%s_%d", eqname[slot], proname[2], profess)
  elseif slot == 1 then
    local comDefid = getCompareDefId(mob:getDefID())
    strname = string.format("%s_%s_%d", eqname[slot], proname[1], comDefid and hairid or hairid + 3)
  else
    local function func1(defId)
      if defId == 3202 or defId == 3234 or defId == 3239 then
        return true
      end
      return false
    end
    
    local function func2(defId)
      if defId == 3200 or defId == 3237 or defId == 3233 or defId == 3235 then
        return true
      end
      return false
    end
    
    strname = string.format("%s_%s_%d", eqname[slot], proname[1], func1(mob:getDefID()) and 3 or func2(mob:getDefID()) and 1 or 2)
  end
  return strname
end

function MobModleinit(mob)
  mob:showSkin("breast_eq_8", false)
  mob:showSkin("leg_eq_8", false)
  mob:showSkin("shoe_eq_8", false)
  mob:showSkin("head_eq_8", false)
  mob:showSkin("breast_pro_9", false)
  local num = {
    [1] = 7,
    [2] = 6,
    [3] = 6,
    [4] = 6,
    [5] = 6,
    [6] = 2
  }
  for i = 1, 6 do
    for j = 1, 3 do
      for k = 1, num[i] do
        mob:showSkin(string.format("%s_%s_%d", eqname[i], proname[j], k), false)
      end
    end
  end
  for i = 1, 6 do
    mob:showSkin(getMobSubModeName(mob, i, 0), true)
  end
end

function MobCloth(mob, player)
  local mobid = mob:getDefID()
  local itemid = not player and 0 or player:getCurToolID()
  if (mobid == 3200 or mobid == 3201 or mobid == 3202) and itemid ~= 0 then
    if itemid == ITEM_SHEARS then
      AIFunctionMgr:hairCut(mob, math.random(1, 3))
      return
    end
    local mobtool = DefMgr:getToolDef(itemid)
    mob:showSkin(getMobSubModeName(mob, mobtool.Type - 7, 0), false)
    mob:addInitEquip(mobtool.Type - 8, itemid)
  end
end

function setRandHair(mob)
  AIFunctionMgr:setRandHair(mob, 0)
end

function setRandHairColor(mob)
  local rnd = math.random(1, 15)
  local cor = math.random(0, 15)
  AIFunctionMgr:setHairColor(mob, GetColorFromBlockInfo(600 + rnd, cor))
end

function F3200_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setCanPassClosedWoodenDoors", true)
  actor:addAiTaskWatchClosest(7, 800)
end

function F3200_Init(mob)
  MobModleinit(mob)
  AIFunctionMgr:setFoodByTamed(mob, 12502)
  setRandHair(mob)
  setRandHairColor(mob)
end

function F3200_Interact(mob, player)
  local itemid = player:getCurToolID()
  local curblockid, userdata = Color2BlockInfo(mob:getColor(), 600)
  if 11501 <= itemid and itemid <= 11515 and curblockid - 600 ~= itemid - 11500 then
    return true
  end
  return false
end

function F3201_Init(mob)
  MobModleinit(mob)
  AIFunctionMgr:setFoodByTamed(mob, 12502)
  setRandHair(mob)
  setRandHairColor(mob)
end

function F3201_Interact(mob, player)
  local itemid = player:getCurToolID()
  local curblockid, userdata = Color2BlockInfo(mob:getColor(), 600)
  if 11501 <= itemid and itemid <= 11515 and curblockid - 600 ~= itemid - 11500 then
    return true
  end
  return false
end

function F3202_Init(mob)
  MobModleinit(mob)
  AIFunctionMgr:setFoodByTamed(mob, 12502)
  setRandHair(mob)
  setRandHairColor(mob)
end

function F3202_Interact(mob, player)
  local itemid = player:getCurToolID()
  local curblockid, userdata = Color2BlockInfo(mob:getColor(), 600)
  if 11501 <= itemid and itemid <= 11515 and curblockid - 600 ~= itemid - 11500 then
    return true
  end
  return false
end

function F3203_Interact(mob, player)
  if mob then
    local bagContainer = mob:getBags()
    if bagContainer then
      for i = 0, mob:getDef().BagNum - 1 do
        local grid = bagContainer:index2Grid(i)
        if grid then
          local itemId = grid:getItemID()
          if itemId and 0 < itemId then
            local itemCount = grid:getNum()
            if itemId == 11806 then
              local data = grid:getUserDataInt()
              local nameData = grid:getUserdataStr()
              if data then
                local letterDataJson = F3203_GetLetterStr(mob, data, nameData)
                ActorComponentCallModule(mob, "DropItemComponent", "dropSpecialLetterItem", itemId, itemCount, letterDataJson)
                grid:clear()
              end
            else
            end
          end
        end
      end
    end
    mob:dropBagsAll()
    mob:kill()
  end
  return true
end

function F3203_GetLetterStr(mob, reasonType, mobName)
  local titles = {
    35001,
    35002,
    35003
  }
  local contents1 = {
    35011,
    35012,
    35013
  }
  local contents2 = {
    35021,
    35022,
    35023
  }
  local contents3 = {
    35031,
    35032,
    35033
  }
  local contents4 = {
    35041,
    35042,
    35043
  }
  local letterDataJson = ""
  local player = mob:getTamedOwner()
  if player then
    local randomIndex = math.random(1, 9)
    local title = GetS(titles[math.random(1, #titles)], player:getNickname())
    local content = ""
    local content1 = GetS(contents1[math.random(1, #contents1)])
    local content2 = GetS(contents2[math.random(1, #contents2)])
    local content3 = GetS(contents3[math.random(1, #contents3)])
    local content4 = GetS(contents4[math.random(1, #contents4)])
    if reasonType == 1 then
      content = content1 .. content2 .. "\r" .. content3
    else
      content = content1 .. content2 .. "\r" .. content4
    end
    local authorName = mobName
    local letterData = {
      title = title,
      context = content,
      authorName = authorName,
      canSave = 0
    }
    letterDataJson = JSON:encode(letterData)
  end
  return letterDataJson
end

local function setIceBaseHeadBreastBackModelShow(mob, num)
  local head = string.format("%s%d", "head_base_", num)
  mob:showSkin(head, true)
  local breast = "breast_base_1"
  mob:showSkin(breast, true)
end

local function setIceProHeadBreastBackModelShow(mob, num, back_num)
  local head = string.format("%s%d", "head_pro_", num)
  mob:showSkin(head, true)
  local breast = string.format("%s%d", "breast_pro_", num)
  mob:showSkin(breast, true)
  local back = string.format("%s%d", "back_pro_", back_num)
  mob:showSkin(back, true)
end

local function setIceFace(mob, num)
  local face = string.format("%s%d", "face", num)
  mob:showSkin(face, true)
  return face
end

local function MobIceCommonModel(mob)
  mob:showAllSkins(false)
  mob:showSkin("body", true)
  mob:showSkin("shoe_base1", true)
  mob:showSkin("leg_base1", false)
end

local girl = 0
local emoji

local function MobIceModleinit(mob, profession)
  MobIceCommonModel(mob)
  if 0 == profession then
    setIceBaseHeadBreastBackModelShow(mob, 1 + girl)
    if mob:getDefID() == 3234 then
      emoji = setIceFace(mob, 1 + girl)
    else
      emoji = setIceFace(mob, 7 + girl)
    end
  elseif 1 == profession then
    setIceProHeadBreastBackModelShow(mob, 1 + girl, 1)
    emoji = setIceFace(mob, 3 + girl)
  elseif 2 == profession then
    setIceProHeadBreastBackModelShow(mob, 3 + girl, 3)
    emoji = setIceFace(mob, 3 + girl)
  elseif 3 == profession then
    setIceProHeadBreastBackModelShow(mob, 5 + girl, 6)
    emoji = setIceFace(mob, 5 + girl)
  elseif 5 == profession then
    local head = string.format("%s%d", "head_base_", 1 + girl)
    mob:showSkin(head, true)
    local breast = string.format("%s%d", "breast_base_", 1 + girl)
    mob:showSkin(breast, true)
    local back = string.format("%s%d", "back_pro_", 5)
    mob:showSkin(back, true)
    emoji = setIceFace(mob, 1 + girl)
  elseif 6 == profession then
    setIceProHeadBreastBackModelShow(mob, 7 + girl, 8)
    emoji = setIceFace(mob, 1 + girl)
  elseif 7 == profession then
    setIceProHeadBreastBackModelShow(mob, 9 + girl, 9)
    emoji = setIceFace(mob, 7 + girl)
  end
  AIFunctionMgr:setIceGirl(mob, girl)
  AIFunctionMgr:seticedefaultEmoji(mob, emoji)
  girl = girl + 1
  if 2 <= girl then
    girl = 0
  end
end

local function Villager_Init(mob, profession)
  MobIceModleinit(mob, profession)
  setRandHair(mob)
  setRandHairColor(mob)
  AIFunctionMgr:setDemand(mob, 4)
  AIFunctionMgr:setFoodByTamed(mob, 12534)
end

function Villager_Interact(mob, player)
  local itemid = player:getCurToolID()
  local curblockid, userdata = Color2BlockInfo(mob:getColor(), 600)
  if 11501 <= itemid and itemid <= 11515 and curblockid - 600 ~= itemid - 11500 then
    return true
  end
  return false
end

function F3233_Init(mob)
  Villager_Init(mob, 0)
end

function F3233_Interact(mob, player)
  return Villager_Interact(mob, player)
end

function F3234_Init(mob)
  Villager_Init(mob, 0)
end

function F3234_Interact(mob, player)
  return Villager_Interact(mob, player)
end

function F3235_Init(mob)
  mob:addInitEquip(5, 12003, -1, 0)
  AIFunctionMgr:setProfession(mob, 2)
  Villager_Init(mob, 2)
end

function F3235_Interact(mob, player)
  return Villager_Interact(mob, player)
end

function F3236_Init(mob)
  mob:addInitEquip(5, 12050, -1, 0)
  AIFunctionMgr:setProfession(mob, 6)
  Villager_Init(mob, 6)
end

function F3236_Interact(mob, player)
  return Villager_Interact(mob, player)
end

function F3237_Init(mob)
  mob:addInitEquip(5, 11002, -1, 0)
  AIFunctionMgr:addItemToBags(mob, 11022, 1)
  AIFunctionMgr:addItemToBags(mob, 11406, 2)
  AIFunctionMgr:setProfession(mob, 1)
  Villager_Init(mob, 1)
end

function F3237_Interact(mob, player)
  return Villager_Interact(mob, player)
end

function F3238_Init(mob)
  mob:addInitEquip(5, 11613, -1, 0)
  AIFunctionMgr:setProfession(mob, 7)
  Villager_Init(mob, 7)
end

function F3238_Interact(mob, player)
  return Villager_Interact(mob, player)
end

function F3239_Init(mob)
  mob:addInitEquip(5, 800, -1, 0)
  AIFunctionMgr:setProfession(mob, 5)
  Villager_Init(mob, 5)
end

function F3239_Interact(mob, player)
  return Villager_Interact(mob, player)
end

function F3203_SetAi(actor)
  actor:setAiInvulnerableProb(1)
end

function F3870_Init(mob)
  if math.random(0, 1000) < 30 then
    local itemid = RandomUseSpecialItem(3870)
    if 0 < itemid then
      mob:addInitEquip(5, itemid, -1, 0)
    end
  end
end

local bananaId = 11599
local starBananaId = 11600

function F3870_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAIThief(4, 1.3, 400)
  actor:addAIBananaFan(4, 1, 200)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetHurtee(4, true)
  actor:addAiTaskAtk(3, 0, true, 1.3)
  actor:addAiTaskWander(7, 1, 120, true)
  actor:addAIClimbTree(4, 1, 200)
  actor:addAiMate(2, 1, 1, 1, 822)
  actor:addAiTaskTempt(3, 1, 11534, false)
  actor:addAiTaskTempt(3, 1, 11535, false)
end

function F3870_AttackEntityAsMob(mob, actor)
  mob:setFlagBit(ACTORFLAG_AI_ESCAPE, true)
  AIFunctionMgr:stealItem(actor, mob)
  return true
end

local function ReportMonkeyTamedResult(tamed)
  if not AccountManager then
    return
  end
  local worldDesc = AccountManager:getCurWorldDesc()
  if not worldDesc then
    return
  end
  local mapid = 0
  if 0 < worldDesc.fromowid then
    mapid = worldDesc.fromowid
  else
    mapid = worldDesc.worldid
  end
  local isOwnMap = 0
  if (AccountManager:getMultiPlayer() == 0 or IsRoomOwner()) and worldDesc.realowneruin == AccountManager:getUin() then
    isOwnMap = 1
  end
  local mapType = 0
  mapType = worldDesc.worldtype
  local gameMode = 0 < AccountManager:getMultiPlayer() and "multi" or "single"
  local gameLabel = 7
  gameLabel = worldDesc.gameLabel
  local monsterid = 3870
  local behavior = 4
  if tamed then
    behavior = 3
  end
  local eventid = 1109
  statisticsGameEventNew(eventid, tostring(mapid), tostring(isOwnMap), tostring(mapType), gameMode, tostring(gameLabel), tostring(monsterid), tostring(behavior))
end

function F3870_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getCurToolID() ~= 0 then
    if mob:GetMotionType() == IDLE or mob:GetMotionType() == BANANAFAN then
      if starBananaId == itemid then
        AIFunctionMgr:discardEquipItem(mob, 5)
        player:shortcutItemUsed()
        mob:getBody():playAnim(SEQ_MOBEAT)
      else
        return false
      end
    else
      return false
    end
  end
  local tamed = false
  if bananaId == itemid then
    tamed = TameAnimal_Interact(mob, player, itemid, 3871, 7)
    ReportMonkeyTamedResult(tamed)
  elseif starBananaId == itemid then
    tamed = TameAnimal_Interact(mob, player, itemid, 3871, 3)
    ReportMonkeyTamedResult(tamed)
  else
    ReportMonkeyTamedResult(false)
    return false
  end
  return true
end

function F3871_Init(mob)
end

local whistleID = 12580

function F3871_Interact(mob, player)
  local itemId = player:getCurToolID()
  if bananaId == itemId or starBananaId == itemId then
    AIFunctionMgr:rotateFaceToActor(mob, player)
    mob:getBody():playAnim(SEQ_THANKS)
    player:shortcutItemUsed()
    local foodDef = DefMgr:getFoodDef(itemId)
    if foodDef then
      mob:getAttrib():addHP(foodDef.HealAnimal)
    end
    return true
  end
  if mob:getTamedOwnerID() == player:getUin() then
    local param = {
      mobID = mob:getObjId(),
      ownerID = player:getUin()
    }
    player:InteractMobPack("MobInteractBackpack", JSON:encode(param), mob:getObjId())
    return true
  end
  return false
end

function F3871_SetAi(actor)
  actor:showSkin("part1", true)
  actor:addAITaskSitbyItem(0, 2)
  actor:addAiTaskSwimming(1)
  actor:addAiMate(2, 1.2, 1, 1, 822)
  actor:addAiTaskFollowOwner(6, 2, 1000, 200)
  actor:addAIBananaFanTamed(7, 1, 100)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetOnwnerHurtee(3)
  actor:addAiTaskTargetOnwnerHurter(3)
end

function F3872_SetAi(actor)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiTaskBreakDoor(1)
  actor:addAiTaskPanic(1, 3.25, 1.0E-4)
  actor:addAILeopardAtk(2, false, 1, 5, 1000003, 1.3, 3, 20)
  actor:addAiTaskMoveTowardsRestriction(4, 1)
  actor:addAiTaskWander(6, 1)
  actor:addAiTaskWatchClosest(7, 800)
  actor:addAiTaskLookIdle(7)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:addAIWarning(1, 2, 200, 20)
end

function F3268_SetAi(actor)
  F3872_SetAi(actor)
end

function F3873_SetAi(actor)
  actor:setSunHurt(true)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:setOxygenNeed(false)
  actor:addAiTaskWizardProjectileAttack(3, 1.4, 80, 60, 1500, 11589, 1, 0, 1)
  actor:addAiTaskWizardFly(4, 50, 16, 0, 1000)
end

function F3874_SetAi(actor)
  actor:setSunHurt(true)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:setOxygenNeed(false)
  actor:addAiTaskWizardProjectileAttack(3, 1.4, 80, 60, 1500, 11590, 1, 0, 1)
  actor:addAiTaskWizardFly(4, 50, 16, 0, 1000)
end

function F3875_SetAi(actor)
  actor:setSunHurt(true)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:setOxygenNeed(false)
  actor:addAiTaskWizardProjectileAttack(3, 1.4, 80, 60, 1500, 11588, 1, 0, 1)
  actor:addAiTaskWizardFly(4, 50, 16, 0, 1000)
end

function F3876_SetAi(actor)
  actor:setSunHurt(true)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:setOxygenNeed(false)
  actor:addAiTaskWizardProjectileAttack(3, 1.4, 80, 60, 1500, 11587, 1, 0, 1)
  actor:addAiTaskWizardFly(4, 50, 16, 0, 1000)
end

function F3877_SetAi(actor)
  actor:setSunHurt(true)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:setOxygenNeed(false)
  actor:addAiTaskWizardProjectileAttack(3, 1.4, 80, 60, 1500, 11586, 1, 0, 1)
  actor:addAiTaskWizardFly(4, 50, 16, 0, 1000)
end

function F3135_SetAi(actor)
  actor:setSunHurt(true)
  actor:addAiTaskTargetHurtee(1, false)
  actor:addAiTaskTargetNearest(2, 0, true, 0)
  actor:setOxygenNeed(false)
  actor:addAiTaskIceWizardProjectileAttack(3, 1.4, 80, 60, 1500, 11669, 11670, 1, 1037001, 1038002, 1)
  actor:addAiTaskIceWizardFindActor(4, 15)
  actor:addAiTaskIceWizardFly(5, 40, 30, -30, 3000)
end

function F3135_OnDie(mob)
end

function F3517_OnDie(mob)
end

function F10001_SetAi(actor)
  actor:addIdleAnimal(114, 220)
  actor:addIdleAnimal(115, 220)
  actor:addIdleAnimal(116, 220)
  actor:addIdleAnimal(117, 220)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskPetFollowOwner(1, 2.8, 100)
  actor:addAiTaskPetWander(7, 1)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
end

function F10002_SetAi(actor)
  F10001_SetAi(actor)
end

function F10003_SetAi(actor)
  F10001_SetAi(actor)
end

function F10004_SetAi(actor)
  F10001_SetAi(actor)
end

function F10005_SetAi(actor)
  F10001_SetAi(actor)
end

function F10006_SetAi(actor)
  F10001_SetAi(actor)
end

function F10007_SetAi(actor)
  F10001_SetAi(actor)
end

function F10008_SetAi(actor)
  F10001_SetAi(actor)
end

function F10009_SetAi(actor)
  F10001_SetAi(actor)
end

function F10010_SetAi(actor)
  F10001_SetAi(actor)
end

function F10011_SetAi(actor)
  F10001_SetAi(actor)
end

function F10012_SetAi(actor)
  F10001_SetAi(actor)
end

function FHomeRanch_SetAi(actor)
  actor:addIdleAnimal(114, 140)
  actor:addIdleAnimal(117, 140)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAIHomeRankWander(7, 1, 40)
  actor:addAiTaskWatchClosest(9, 400)
  actor:addAiTaskLookIdle(9)
end

function FHomeNpc_SetAi(actor, npcType, moveX, moveZ, scope)
  if actor:getMonsterDef() and actor:getMonsterDef().ID == GetBusinessManInfoNpcId() and CurWorld then
    if CurWorld:isGameMakerMode() then
      standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "MysteriousBusinessman", "view")
    elseif CurWorld:isGameMakerRunMode() then
      standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "MysteriousBusinessman", "view")
    end
  end
  actor:addAIPosWander(2, moveX, moveZ, scope, 1.1, 50)
end

function FHomeChestNpc_ReportEvent(actor)
  if actor:getMonsterDef() and actor:getMonsterDef().ID == GetHomeChestNpcId() then
    if IsMyHomeMap() then
      if CurWorld:isGameMakerMode() then
        standReportEvent("601", "MINI_MY_HOMELAND_EDIT_MAP", "MyHomelandFruitsNPC", "view")
      elseif CurWorld:isGameMakerRunMode() then
        standReportEvent("6", "MINI_MY_HOMELAND_CONTAINER", "MyHomelandFruitsNPC", "view")
      end
    else
      standReportEvent("602", "MINI_MY_HOMELAND_FRIEND_HOMELAND_CONTAINER", "MyHomelandFruitsNPC", "view")
    end
  end
end

function F3881_Init(mob)
  mob:setImmuneAttackType(ATTACK_FIRE)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setWaterMove", false)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setLavaMove", true)
end

function F3881_SetAi(actor)
  actor:addAiTaskTempt(3, 1, 11535, false)
  actor:addAiTaskLavaGrab(10, 1)
end

function F3881_Interact(mob, player)
  local itemid = player:getCurToolID()
  TameAnimal_Interact(mob, player, 12521, 3896, 3)
  TameAnimal_Interact(mob, player, 12705, 3896, 3)
  TameAnimal_Interact(mob, player, 12706, 3896, 3)
  local itemid = player:getCurToolID()
  if itemid == 12521 or itemid == 12705 or itemid == 12706 then
    return true
  end
  return false
end

function F3896_Init(mob)
  mob:setImmuneAttackType(ATTACK_FIRE)
end

function F3882_Init(mob)
  mob:setImmuneAttackType(ATTACK_FIRE)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setWaterMove", false)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setLavaMove", true)
end

function F3882_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAITaskToppleOver(0)
  actor:addAITaskSitbyItem(0, 2)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskFollowDirection(1, 1.1)
  actor:addAiLeapAtTarget(3, 40, 200, 400)
  actor:addAiTaskAtk(4, 0, true, 2)
  actor:addAiTaskFollowOwner(5, 2, 1000, 200)
  actor:addAiMate(6, 1)
  actor:addAiTaskWander(7, 1)
  actor:addAiTaskBeg(8, 11302, 800)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(9)
  actor:addAiTaskTargetOnwnerHurtee(1)
  actor:addAiTaskTargetOnwnerHurter(2)
  actor:addAiTaskTargetHurtee(3, true, false)
end

function F3883_Init(mob)
  mob:setImmuneAttackType(7)
  ActorComponentCallModule(mob, "ClientActorFuncWrapper", "setCanFly", false)
end

function F3883_SetAi(actor)
  actor:addAiTaskOriole(10, 1)
end

function F3884_SetAi(actor)
  actor:addAiTaskFlyFollow(1, 2, 200, 1000)
end

function F3884_Interact(mob, player)
  local itemid = player:getCurToolID()
  if mob:getTamed() and mob:isBreedItem(itemid) == 0 and mob:getTamedOwnerID() == player:getUin() then
    mob:setFallGround(not mob:getFallGround())
    return true
  end
  return false
end

function F3884_ExpressionFeedback(mob)
  ActorComponentCallModule(mob, "EffectComponent", "clearEffectForTrigger")
  mob:playAnimById(100604)
  ActorComponentCallModule(mob, "SoundComponent", "playSound", "ent.3883.tweet", 1, 1, 2)
  local effects = {
    "110086_happy",
    "110086_sing",
    "110086_doubt",
    "110086_cry",
    "110086_angry"
  }
  local effectIndex = math.random(1, #effects)
  if effectIndex > #effects then
    effectIndex = #effects
  elseif effectIndex < 1 then
    effectIndex = 1
  end
  local effect = effects[effectIndex]
  ActorComponentCallModule(mob, "EffectComponent", "playBodyEffectForTrigger", effect)
  local objId = mob:getObjId()
  threadpool:delay(3.5, function()
    if CurWorld then
      local newmob = CurWorld:getActorMgr():findMobByWID(objId)
      if newmob then
        newmob:playAnimById(100100)
        ActorComponentCallModule(newmob, "EffectComponent", "stopBodyEffectForTrigger", effect)
      end
    end
  end)
end

function F3883_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 12526 then
    mob:addAITaskDissolvedByItem(0, 2, 30)
    return true
  else
    TameAnimal_Interact(mob, player, 12603, 3884, 3)
    local itemid = player:getCurToolID()
    if itemid == 12603 then
      return true
    end
    return false
  end
end

function F3892_SetAi(actor)
  actor:addAiTaskSwimming(1)
  actor:addAiTaskTargetHurtee(1, true)
  actor:addAiTaskFollowDirection(2, 1.1)
  actor:addAiTaskTargetNearest(2, 0, true, 0, 0, 1)
  actor:addAiTaskAtk(2, 0, false, 1)
  actor:addAiTaskWander(6, 1)
  actor:addAiTaskWatchClosest(7, 800)
  actor:addAiTaskLookIdle(7)
  actor:addAIWarning(1, 2, 200, 20)
end

function F3892_AttackEntityAsMob(mob, actor)
  return true
end

function F3892_Init(mob)
end

function F3515_SetAi(actor)
  local param = {
    appeal_time = 1000,
    appeal_clear_range = 2000,
    appeal_clear_height = 1000,
    appeal_clear_floor = 500,
    appeal_height_distance = 1000,
    appeal_height_speed = 5,
    appeal_up_end_time = 2000,
    stand_time_out = 10000,
    rush_pre_range_1 = 2000,
    rush_pre_speed_1 = 4,
    rush_pre_time_1 = 1800,
    rush_select_target_time_1 = 600,
    rush_distance_1 = 3000,
    rush_speed_1 = 7,
    rush_speed_1_1 = 9,
    rush_end_time_1 = 1300,
    rush_damage_1 = 40,
    rush_attack_range_1 = 500,
    rush_attack_width_1 = 400,
    rush_knockback_1 = 300,
    rush_knockup_1 = 10,
    rush_destory_block_range_x_1 = 100,
    rush_destory_block_range_y_1 = 100,
    fire_size_x = 200,
    fire_size_z = 200,
    rush_cd_1 = 6000,
    rush_cd_2 = 4000,
    rush_pre_height_2 = 1000,
    rush_pre_speed_2 = 5,
    rush_pre_time_2 = 1000,
    rush_distance_2 = 3000,
    rush_speed_2 = 5,
    rush_end_time_2 = 2000,
    rush_damage_2 = 50,
    rush_attack_range_2 = 600,
    rush_knockback_2 = 100,
    rush_knockup_2 = 10,
    rush_destory_block_range_x_2 = 0,
    rush_destory_block_range_y_2 = 100,
    low_hp = 60,
    shoke_wave_range = 600,
    shoke_wave_damage = 35,
    shoke_wave_height = 100,
    shoke_wave_knockup = 100,
    shoke_wave_knockback = 100,
    shoke_wave_buffLv = 5,
    shoke_wave_buffId = 1009,
    add_fire_pre_time = 2000,
    add_fire_speed = 3,
    add_fire_duration_1 = 5000,
    add_fire_duration_2 = 6000,
    add_fire_end_time = 2000,
    tp_elude_time = 3000,
    tp_elude_damage = 200,
    tp_elude_duration = 1000,
    tp_elude_guard_time = 1000,
    tp_elude_min_range = 1000,
    tp_elude_max_range = 3000,
    tp_elude_effect_time = 3500,
    tp_elude_effect_distance = 300,
    tp_elude_effect_show_range = 100,
    tp_hp_damage = 10,
    tp_hp_speed = 100,
    tp_hp_time = 5000,
    tp_hp_duration = 1000,
    tp_hp_rush_speed = 10,
    tp_hp_buffTime = 5000,
    tp_hp_buffId = 203,
    tp_hp_buffLv = 1,
    tp_hp_start_time = 500,
    tp_hp_suck_hp = 30,
    tp_hp_suck_time = 5,
    tp_hp_suck_hz = 1000,
    tp_hp_suck_transform = 2,
    tp_hp_level_range = 400,
    tp_hp_defense_buffId = 210001,
    tp_hp_defense_buffLv = 1,
    tp_hp_defense_buffTime = 5000,
    tp_hp_show_range = 200,
    tp_hp_offset = 150,
    tp_hp_player_range = 400,
    tp_hp_player_height = 100,
    flee_hp = 10,
    flee_time = 5000
  }
  local str = JSON:encode(param) or ""
  if actor.addAIVacantBoss then
    actor:addAIVacantBoss(1, str)
  end
  FesivialActivity:EndTiangou(-1)
end

function F3516_SetAi(actor)
  local param = {
    BossInitHp = 4000,
    BossAttackStartDistance = 7000,
    BeatGroundDistance = 900,
    BeatGroundFindTime = 500,
    BeatGroundPreTime = 500,
    BeatGroundContinueTime = 500,
    BeatGroundAttackDis = 100,
    BeatGroundAttackHeight = 900,
    BeatGroundAttackWidth = 950,
    BeatGroundAttackBack = 250,
    BeatGroundAttackHp = 35,
    BeatGroundAttackEndTime = 2000,
    BeatGroundFireTime = 5000,
    BeatGroundSkillCD = 3000,
    throwStoneDistance = 8000,
    throwStoneRadius = 350,
    throwStoneAttackBack = 250,
    throwStoneAttackBlockWidth = 600,
    throwStoneSkillCD = 3000,
    throwStoneAttackHp = 30,
    throwStoneFireTime = 5000,
    ShockWaveAttackAllTime = 3000,
    ShockWaveAttackAllHp = 500,
    ShockWaveAttackPreTime = 2000,
    ShockWaveAttackDistance = 1000,
    ShockWaveAttackBack = 250,
    ShockWaveAttackHp = 20,
    CallEarthCoreMansBossDistance = 500,
    CallEarthCoreMansAllHp = 1000,
    CallEarthCoreMansPreTime = 2000,
    CallEarthCoreMansDistance = 6000,
    CallEarthCoreMansNum = 3,
    CallEarthCoreMansBeKillAddHp = 250,
    CallBossAllHp = 1500,
    CallBossInitHp = 1500,
    CallBossPreTime = 5000,
    CallBossLiveTime = 50000,
    CallBossRigorTime = 10000,
    CallBossRecoverHp = 1500,
    CallBossSkillCD = 300000
  }
  local str = JSON:encode(param) or ""
  if actor.addAIVacantBoss2 then
    actor:addAIVacantBoss2(1, str)
  end
  FesivialActivity:EndTiangou(-1)
end

function F3520_SetAi(actor)
  ActorComponentCallModule(actor, "ClientActorFuncWrapper", "setAvoidWater", true)
  actor:addAiTaskSwimming(0)
  actor:addAiTaskTargetNearest(3, 0, true, 0, 0.8)
  actor:addAiTaskAtk(3, 0, true, 1.2)
  actor:addAiTaskLookIdle(6, 60)
  actor:addAiTaskWatchClosest(7, 1800)
  actor:getAttrib():setImmuneToFire(2)
end

function F3899_Init(mob)
  threadpool:delay(2, function()
    mob:playAnimById(100100)
    mob:getBody():playMotion("baoxiang")
  end)
end

function F3899_SetAi(mob)
  mob:setAiInvulnerableProb(1)
end

function F3900_Interact(mob, player)
  return true
end

function F3822_Interact(mob, player)
  local Attrib = mob:getMobAttrib()
  local Food = Attrib:getFood()
  TameAnimal_Interact(mob, player, 12613, 3823, 5)
  local itemid = player:getCurToolID()
  if itemid == 12613 then
    AIFunctionMgr:rotateFaceToActor(mob, player)
    local Def = DefMgr:getFoodDef(12613)
    Attrib:addFood(Def.AddFood)
    return true
  end
  return false
end

function F3823_Interact(mob, player)
  local PackHorse = tolua.cast(mob, "ActorPackHorse")
  local itemId = player:getCurToolID()
  if itemId == 12613 then
    AIFunctionMgr:rotateFaceToActor(mob, player)
    player:shortcutItemUsed()
    local Def = DefMgr:getFoodDef(12613)
    mob:getMobAttrib():addFood(Def.AddFood)
    return true
  end
  if PackHorse:hasSaddle() and PackHorse:isSuitableBox(itemId) ~= 0 then
    if PackHorse:hasRightPack() == 0 then
      player:shortcutItemUsed()
      PackHorse:equipPack(itemId, 1)
      return true
    elseif PackHorse:hasLeftPack() == 0 then
      player:shortcutItemUsed()
      PackHorse:equipPack(itemId, 0)
      return true
    end
  end
  local ret = PackHorse:isCollideWithPack(player)
  local param
  if ret == 1 then
    param = {
      mobID = mob:getObjId(),
      ownerID = player:getUin(),
      indexPage = 1
    }
  elseif ret == 2 then
    param = {
      mobID = mob:getObjId(),
      ownerID = player:getUin(),
      indexPage = 0
    }
  end
  if param ~= nil then
    local OwnerID = mob:getMasterObjId()
    if OwnerID ~= 0 then
      local OwnerMob = mob:getActorMgr():findMobByWID(OwnerID)
      if OwnerMob and OwnerMob:getObjType() == OBJ_TYPE_DESERTBUSINESSMAN then
        local OwnerBusInessMan = tolua.cast(OwnerMob, "ActorDesertBusInessMan")
        OwnerBusInessMan:playerInteractGoods(player:getUin())
      end
    end
    player:InteractMobPack("MobInteractBackpack", JSON:encode(param), mob:getObjId())
  elseif mob:getTamedOwnerID() == player:getUin() and PackHorse:hasSaddle() then
    mob:setSitting(false)
    player:mountActor(mob)
  end
  return true
end

function F3823_OnDie(mob)
  if mob then
    local OwnerID = mob:getMasterObjId()
    if OwnerID ~= 0 then
      local OwnerMob = mob:getActorMgr():findMobByWID(OwnerID)
      if OwnerMob and OwnerMob:getObjType() == OBJ_TYPE_DESERTBUSINESSMAN then
        local OwnerBusInessMan = tolua.cast(OwnerMob, "ActorDesertBusInessMan")
        OwnerBusInessMan:camelDead(mob:getObjId())
      end
    end
    mob:dropBagsAll()
    if mob:getObjType() == OBJ_TYPE_PACKHORSE then
      local PackHorse = tolua.cast(mob, "ActorPackHorse")
      local LeftPackid = PackHorse:hasLeftPack()
      local RightPackid = PackHorse:hasRightPack()
      if LeftPackid ~= 0 then
        ActorComponentCallModule(mob, "DropItemComponent", "dropItem", LeftPackid, 1)
      end
      if RightPackid ~= 0 then
        ActorComponentCallModule(mob, "DropItemComponent", "dropItem", RightPackid, 1)
      end
    end
  end
end

function F3213_Init(mob)
  MobModleinit(mob)
  for i = 1, 6 do
    mob:showSkin(string.format("%s_%s_%d", eqname[i], "eq", 3), true)
  end
  mob:addInitEquip(0, 12221, -1, 0)
  mob:addInitEquip(1, 12222, -1, 0)
  mob:addInitEquip(2, 12223, -1, 0)
  mob:addInitEquip(3, 12224, -1, 0)
  mob:addInitEquip(5, 12003, -1, 0)
end

function F3521_Interact(mob, player)
  if mob then
    local itemGetNum = player:getBackPack():addItem(11655, 1)
    if itemGetNum ~= 1 then
      player:dropItem(11655, 1)
    end
    mob:setNeedClear()
  end
  return true
end

function F3230_SetAi(actor)
  actor:setAiInvulnerableProb(1)
end

function F3231_SetAi(actor)
  actor:setAiInvulnerableProb(1)
end

function F3220_Init(mob)
  local initPro = {
    weapon = {
      {2200, 11002},
      {3700, 11003},
      {4350, 11004},
      {6550, 12002},
      {8050, 12003},
      {8850, 12004},
      {9500, 12010},
      {10000, 12063}
    },
    rune = {
      {2000, 601},
      {4000, 701},
      {4500, 1001},
      {6000, 1101},
      {10000, 1501}
    }
  }
  local num = math.random(0, 10000)
  local weaponId = 0
  for _, value in ipairs(initPro.weapon) do
    if num <= value[1] then
      weaponId = value[2]
      break
    end
  end
  local runeId = 0
  for _, value in ipairs(initPro.rune) do
    if num <= value[1] then
      runeId = value[2]
      break
    end
  end
  local data = GridRuneItemData:new_local()
  data.rune_id = runeId
  data.item_id = 11603
  data.rune_val0 = 1
  data.rune_val1 = 1
  mob:addInitEquip_byRune(5, weaponId, data, 0)
end

function F3221_Init(mob)
  F3220_Init(mob)
end

function F3912_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == ITEM_SMALL_GLASS_BOTTLE then
    if mob:getFlagBit(ACTORFLAG_AI_MILKING) then
      if mob:getMilkingTimes() > 0 then
        player:playCurToolSound()
        player:shortcutItemUsed()
        mob:setMilkingTimes(mob:getMilkingTimes() - 1)
        local num = player:getBackPack():addItem(ITEM_BOTTLED_MILK, 1)
        if num ~= 1 then
          ActorComponentCallModule(player, "DropItemComponent", "dropItem", ITEM_BOTTLED_MILK, 1)
        end
        if mob:getMilkingTimes() == 0 then
          ActorComponentCallModule(mob, "EffectComponent", "stopBodyEffect", BODYFX_MILKING)
        end
      else
        ActorComponentCallModule(mob, "EffectComponent", "playBodyEffect", BODYFX_FORBIDDEN)
        ActorComponentCallModule(mob, "EffectComponent", "stopBodyEffect", BODYFX_MILKING)
        ActorComponentCallModule(mob, "SoundComponent", "playSound", "ent.3912.jet", 1, 1)
      end
    else
      ActorComponentCallModule(mob, "EffectComponent", "playBodyEffect", "mob_3912_2")
    end
    return true
  end
  return false
end

function F3912_Init(mob)
  mob:showSkin("part1", true)
  local yak = tolua.cast(mob, "ActorYak")
  if yak then
    yak:SetMaxMilkCD(1800)
    yak:SetMaxHornGrowCD(6000)
  end
end

function F3915_Init(mob)
  if not mob:isFirstCreate() then
    return
  end
  local equipid = {12069, 12316}
  local rate = {30, 10}
  local randNum = math.random(100)
  local total = 0
  local isBiger = false
  for k, v in pairs(rate) do
    total = v + total
    if randNum < total then
      AIFunctionMgr:addItemToBags(mob, equipid[k], 1)
      AIFunctionMgr:equipWeapon(mob, equipid[k], 1)
      if equipid[k] == 12316 then
        isBiger = true
        local dp = 40
        local att = mob:getAttrib()
        att:setMaxHP(att:getMaxHP() + dp)
        att:setHP(att:getHP() + dp)
      end
      break
    end
  end
  if isBiger then
    mob:setCustomScale(2.1)
  else
    mob:setCustomScale(1.5)
  end
end

function F3915_OnDie(mob)
end

function F3910_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11226 then
    player:shortcutItemUsed()
    mob:setEaten(true)
    return true
  end
  return false
end

function F3254_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11226 then
    player:shortcutItemUsed()
    mob:setEaten(true)
    return true
  end
  return false
end

function F3911_Interact(mob, player)
  local itemid = player:getCurToolID()
  if itemid == 11226 then
    player:shortcutItemUsed()
    mob:setEaten(true)
    return true
  end
  return false
end

function F3911_Init(mob)
  if mob then
    mob:setCustomScale(0.6)
  end
end

function F3917_SetAi(actor)
  voidFantomAi(actor)
end

function F3918_SetAi(actor)
  voidFantomAi(actor)
end

function F3917_SetAi(actor)
  voidFantomAi(actor)
end

function voidFantomAi(actor)
  actor:addAiTaskWatchClosest(9, 600)
  actor:addAiTaskLookIdle(10, 60)
end

function MobScrpitNodeInit(mob)
  MiniLog("MobScrpitNodeInit")
  if mob:getDef().ID == 3400 then
  end
end

g_voidMonsterDef = {
  3929,
  3930,
  3931,
  3932,
  3933
}
g_voidMonsterGenWeight = {
  850,
  300,
  350,
  250,
  250
}

function GetVoidMonsterDef()
  if not g_voidMonsterDef or #g_voidMonsterDef < 1 then
    return ""
  end
  local res = g_voidMonsterDef[1]
  for index = 2, #g_voidMonsterDef do
    res = res .. "," .. g_voidMonsterDef[index]
  end
  return res
end

function GetVoidMonsterWeightDef()
  if not g_voidMonsterGenWeight or #g_voidMonsterGenWeight < 1 then
    return ""
  end
  local res = g_voidMonsterGenWeight[1]
  for index = 2, #g_voidMonsterGenWeight do
    res = res .. "," .. g_voidMonsterGenWeight[index]
  end
  return res
end

g_voidMonsterDifficultDef = {
  {
    difficultLevel = 1,
    teamInfos = {
      {
        name = "\233\152\159\228\188\1411",
        id = 3917,
        proportion = 100,
        monster = {
          {ID = 3929, count = 2},
          {ID = 3931, count = 1},
          {ID = 3935, count = 1}
        }
      }
    }
  },
  {
    difficultLevel = 2,
    teamInfos = {
      {
        name = "\233\152\159\228\188\1412",
        proportion = 65,
        id = 3917,
        monster = {
          {ID = 3929, count = 2},
          {ID = 3931, count = 1},
          {ID = 3935, count = 1}
        }
      },
      {
        name = "\233\152\159\228\188\1413",
        proportion = 25,
        id = 3918,
        monster = {
          {ID = 3929, count = 1},
          {ID = 3930, count = 1},
          {ID = 3931, count = 2},
          {ID = 3935, count = 2}
        }
      },
      {
        name = "\233\152\159\228\188\1414",
        proportion = 10,
        id = 3919,
        monster = {
          {ID = 3929, count = 1},
          {ID = 3930, count = 1},
          {ID = 3931, count = 1},
          {ID = 3932, count = 1},
          {ID = 3935, count = 1},
          {ID = 3928, count = 1}
        }
      }
    }
  },
  {
    difficultLevel = 3,
    teamInfos = {
      {
        name = "\233\152\159\228\188\1412",
        proportion = 0,
        id = 3917,
        monster = {
          {ID = 3929, count = 2},
          {ID = 3931, count = 1},
          {ID = 3935, count = 1}
        }
      },
      {
        name = "\233\152\159\228\188\1413",
        proportion = 75,
        id = 3918,
        monster = {
          {ID = 3929, count = 1},
          {ID = 3930, count = 1},
          {ID = 3931, count = 2},
          {ID = 3935, count = 2}
        }
      },
      {
        name = "\233\152\159\228\188\1414",
        proportion = 25,
        id = 3919,
        monster = {
          {ID = 3929, count = 1},
          {ID = 3930, count = 1},
          {ID = 3931, count = 1},
          {ID = 3932, count = 1},
          {ID = 3935, count = 1},
          {ID = 3928, count = 1}
        }
      }
    }
  }
}

function GetSiegeDifficultInfo(siegeMgr)
  if type(siegeMgr) ~= "userdata" or type(siegeMgr.CreateSiegeDifficultInfo) ~= "function" or type(siegeMgr.GetSiegeDifficultInfo) ~= "function" then
    return false
  end
  if type(g_voidMonsterDifficultDef) ~= "table" then
    return false
  end
  local difficultCount = #g_voidMonsterDifficultDef
  siegeMgr:CreateSiegeDifficultInfo(difficultCount)
  for index, difficultInfo in ipairs(g_voidMonsterDifficultDef) do
    local siegeDifficultInfo = siegeMgr:GetSiegeDifficultInfo(index - 1)
    siegeDifficultInfo.difficultLevel = difficultInfo.difficultLevel
    local teamInfos = difficultInfo.teamInfos
    if type(siegeDifficultInfo.CreateMonsterTeamInfo) ~= "function" or type(siegeDifficultInfo.GetMonsterTeamInfo) ~= "function" then
      return false
    end
    siegeDifficultInfo:CreateMonsterTeamInfo(#teamInfos)
    for teamIndex, teamInfo in ipairs(teamInfos) do
      local monsterTeamInfo = siegeDifficultInfo:GetMonsterTeamInfo(teamIndex - 1)
      monsterTeamInfo.teamName = teamInfo.name
      monsterTeamInfo.proportion = teamInfo.proportion
      monsterTeamInfo.fantomId = teamInfo.id
      local monsterInfos = teamInfo.monster
      if type(monsterTeamInfo.CreateMonsterInfo) ~= "function" or type(monsterTeamInfo.GetMonsterInfo) ~= "function" then
        return false
      end
      monsterTeamInfo:CreateMonsterInfo(#monsterInfos)
      for monsterIndex, monsterDef in ipairs(monsterInfos) do
        local monsterInfo = monsterTeamInfo:GetMonsterInfo(monsterIndex - 1)
        monsterInfo.monsterID = monsterDef.ID
        monsterInfo.monsterCount = monsterDef.count
      end
    end
  end
  return true
end

function F3241_Init(mob)
  if mob then
    mob:setAiInvulnerableProb(1)
  end
end

function F3242_Init(mob)
  if mob then
    mob:setAiInvulnerableProb(1)
  end
end

local function doMonsterDieReport(mob)
end

function F3103_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3110_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3111_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3112_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3220_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3221_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3224_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3225_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3226_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3227_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3892_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3130_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3131_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3821_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3628_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3629_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3630_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3881_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3113_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3114_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3115_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3116_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3117_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3118_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3132_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3511_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3512_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3513_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3824_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3829_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3873_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3874_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3875_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3876_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3877_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3502_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3503_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3504_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3514_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3515_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3516_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3825_OnDie(mob)
  doMonsterDieReport(mob)
end

function F3878_OnDie(mob)
  doMonsterDieReport(mob)
end

local styleBiome = {
  [1039] = 1,
  [1002] = 2,
  [1013] = 2,
  [1019] = 3,
  [1008] = 4,
  [1056] = 4,
  [1057] = 4,
  [1058] = 4,
  [1059] = 4,
  [1060] = 4,
  [1061] = 4,
  [1062] = 4,
  [1063] = 4,
  [1010] = 4,
  [1016] = 4
}
setmetatable(styleBiome, {
  __index = function(t, k)
    return 0
  end
})
local handle_F3022_BODYSHOW

function F3022_Init(mob)
  if not mob or not mob:getBody() then
    return
  end
  local trader = tolua.cast(mob, "ActorTravelingTrader")
  if trader then
    local biomeId = trader:GetCurBiomeId(0, 0, 0)
    trader:SetModelStyle(styleBiome[biomeId])
  end
  if CurWorld and CurWorld:isRemoteMode() then
    handle_F3022_BODYSHOW = SandboxLuaMsg:SubscibeMsgHandle(SANDBOX_LUAMSG_NAME.Survive.ACOTRBODY_SHOW, function(content)
      if content and mob:getObjId() == content.actorId then
        mob:getBody():show(content.b)
      end
    end)
  end
end

function F3022_Release(mob)
  if not mob then
    return
  end
  if CurWorld and CurWorld:isRemoteMode() and handle_F3022_BODYSHOW then
    SandboxLuaMsg:unSubscibeMsgHandle(handle_F3022_BODYSHOW)
    handle_F3022_BODYSHOW = nil
  end
end

function F3022_Interact(mob, player)
  if not mob or not player then
    return false
  end
  local trader = tolua.cast(mob, "ActorTravelingTrader")
  if not trader then
    return false
  end
  local hungerState = trader:GetHungerState()
  if hungerState == 1 then
    local ret = trader:GiveFood(player)
    if ret then
      trader:SetHungerState(2, true)
    end
    return ret
  else
    local biomeId, px, py, pz = trader:GetCurBiomeId(0, 0, 0)
    MiniLog("[\230\137\147\229\188\128\229\149\134\229\186\151\231\149\140\233\157\162]", biomeId, px, py, pz)
    local param = {
      actorItemID = 3022,
      objID = player:getObjId(),
      terrainID = biomeId,
      x = px,
      y = py,
      z = pz,
      goodsData = GetInst("NpcTradeStoreMgr"):GetNpcTradeData()
    }
    if player == CurMainPlayer then
      GetInst("NpcTradeStoreMgr"):OpenNpcTraderStore(param)
    else
      SandboxLuaMsg.sendToClient(player:getUin(), SANDBOX_LUAMSG_NAME.Survive.NPC_TRADE_OPENUI, param)
    end
    return true
  end
end

function F3917_Init(mob)
  mob:showAllSkins(false)
  mob:showSkin("body1", true)
end

function F3918_Init(mob)
  mob:showAllSkins(false)
  mob:showSkin("body2", true)
end

function F3919_Init(mob)
  mob:showAllSkins(false)
  mob:showSkin("body3", true)
end
