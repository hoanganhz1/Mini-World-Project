function getTreeColorChangeInterval()
  return 20
end

g_DangerItemsForBan = {
  834,
  1000,
  11052,
  11055,
  717,
  12280,
  12284,
  12823,
  12824,
  12825,
  12826,
  12285,
  15506,
  15519,
  1062,
  1063,
  1064,
  12296,
  12297,
  12298,
  15007,
  15008,
  15528,
  1080,
  10500,
  10501,
  930,
  1066,
  132,
  500,
  835,
  1757,
  11551,
  11552,
  11553,
  11560,
  11561,
  11562,
  15050,
  15051,
  15052,
  15053,
  15054,
  15055,
  15056,
  15057,
  15058,
  15059,
  15060,
  15061,
  15062,
  15063,
  15064,
  15065,
  15066,
  15067,
  15068,
  15069,
  15070,
  15071,
  15072,
  15508,
  15520,
  5,
  6,
  11638,
  15505,
  15512,
  15513,
  15514,
  15515,
  15516,
  15517,
  15518,
  15519,
  15509,
  15510,
  15511,
  13502,
  13503,
  13504,
  13510,
  13511,
  13512,
  13513,
  13514,
  13515,
  13516,
  13878,
  15507,
  906,
  11654,
  11554,
  11555,
  11556,
  11557,
  11558,
  11559,
  11563,
  11564,
  11565,
  11566,
  11567,
  11568,
  10119,
  200389
}
local FlamenIds = {
  3873,
  3874,
  3875,
  3876,
  3877
}
local VoidWildFoxIds = {
  3248,
  3250,
  3252
}

local function GetRandomVoidWildFoxId()
  local rand = math.random(1, 100)
  local indx = #VoidWildFoxIds
  if rand <= 60 then
    indx = 1
  elseif rand <= 90 then
    indx = 2
  end
  return VoidWildFoxIds[indx]
end

function ReplaceGridItem(player, index, newitem)
  local bp = player:getBackPack()
  if bp:getGridNum(index) <= 1 then
    bp:replaceItemByNum(index, newitem, 1)
  else
    bp:removeItem(index, 1)
    if 1 > bp:addItem(newitem, 1) then
      player:throwItem(newitem, 1)
    end
  end
end

function IsFirstSetPlayResetBtnMp(val, hasrole)
  if val == 0 and not hasrole then
    return true
  end
  return false
end

g_MonsterToEgg = {
  [3400] = 13400,
  [3401] = 13401,
  [3402] = 13402,
  [3403] = 13403,
  [3409] = 13409,
  [3421] = 13421,
  [3423] = 13423,
  [3424] = 13424,
  [3419] = 13419,
  [3418] = 13418,
  [3881] = 13881,
  [3883] = 13883,
  [3885] = 13885,
  [3886] = 13886,
  [3887] = 13887,
  [3888] = 13888,
  [3889] = 13889,
  [3890] = 13890,
  [3891] = 13426,
  [3410] = 13427,
  [3405] = 13428,
  [3406] = 13429,
  [3882] = 13430,
  [3884] = 13431,
  [3408] = 13432,
  [3871] = 13433,
  [3426] = 13434,
  [3422] = 13435,
  [3124] = 13436,
  [3125] = 13437,
  [3126] = 13438,
  [3200] = 13439,
  [3201] = 13440,
  [3202] = 13441,
  [3415] = 13442,
  [3896] = 13430,
  [3870] = 13870,
  [3895] = 13895,
  [3910] = 13910
}
g_EggToMonster = (function(tmap)
  local result = {}
  for k, v in pairs(tmap) do
    result[v] = k
  end
  return result
end)(g_MonsterToEgg)
g_VillageEggs = {
  [13439] = true,
  [13440] = true,
  [13441] = true
}

function MonsterToEgg(monsterID)
  local egg = g_MonsterToEgg[monsterID]
  if egg ~= nil then
    return egg
  else
    return 0
  end
end

function PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if not world:canPlaceBlockAt(x, y, z, blockid, player) then
    return NeighborBlock(x, y, z, dir)
  end
  return x, y, z
end

function BucketEmpty_OnUse(player, world, x, y, z, dir)
  local id = world:getBlockID(x, y, z)
  local ret = 1
  local newitem = 0
  if world:getBlockData(x, y, z) == 0 and (id == BLOCK_STILL_LAVA or id == BLOCK_FLOW_LAVA) then
    newitem = ITEM_TITANIUM_BUCKET_LAVA
    world:setBlockAll(x, y, z, 0, 0)
  end
  if 0 < newitem then
    local index = player:getCurShortcut() + player:getShortcutStartIndex()
    if not WorldMgr:isGodMode() then
      ReplaceGridItem(player, index, newitem)
    end
    return true, 0
  end
  return false, 1
end

function BucketEmpty_OnUse_ByProgressFinish(player, world, x, y, z, dir)
  local id = world:getBlockID(x, y, z)
  local ret = 1
  local newitem = 0
  if world:getBlockData(x, y, z) == 0 then
    if id == BLOCK_STILL_WATER or id == BLOCK_FLOW_WATER then
      newitem = ITEM_BUCKET_WATER
    elseif id == BLOCK_STILL_HONEY or id == BLOCK_FLOW_HONEY then
      newitem = ITEM_BUCKET_HONEY
    elseif id == BLOCK_HIVE_FULL then
      newitem = ITEM_BUCKET_HONEY
    end
  end
  if 0 < newitem then
    local index = player:getCurShortcut() + player:getShortcutStartIndex()
    if not WorldMgr:isGodMode() then
      ReplaceGridItem(player, index, newitem)
    end
    if id == BLOCK_HIVE_FULL then
      world:setBlockAll(x, y, z, BLOCK_HIVE_EMPTY, 0)
    else
      world:setBlockAll(x, y, z, 0, 0)
    end
    ret = 0
  end
  return true, ret
end

function TitaniumBucketEmpty_OnUse_ByProgressFinish(player, world, x, y, z, dir)
  local id = world:getBlockID(x, y, z)
  local ret = 1
  local newitem = 0
  if world:getBlockData(x, y, z) == 0 and (id == BLOCK_STILL_LAVA or id == BLOCK_FLOW_LAVA) then
    newitem = ITEM_TITANIUM_BUCKET_LAVA
  end
  if 0 < newitem then
    local index = player:getCurShortcut() + player:getShortcutStartIndex()
    if not WorldMgr:isGodMode() then
      ReplaceGridItem(player, index, newitem)
    end
    if id == BLOCK_HIVE_FULL then
      world:setBlockAll(x, y, z, BLOCK_HIVE_EMPTY, 0)
    else
      world:setBlockAll(x, y, z, 0, 0)
    end
    ret = 0
  end
  return true, ret
end

function Rice_OnUse(user, world, x, y, z, dir)
  local ret = 1
  if world:getBlockID(x, y, z) == BLOCK_STILL_WATER and world:getBlockID(x, y + 1, z) == 0 then
    local id = world:getBlockID(x, y - 1, z)
    if id == BLOCK_DIRT or id == BLOCK_GRASS or id == BLOCK_FARMLAND or id == BLOCK_SAND or id == BLOCK_REDSOIL or id == BLOCK_SOLIDSAND then
      world:setBlockAll(x, y + 1, z, 234, 0)
      if user then
        user:shortcutItemUsed()
      end
      ret = 0
    end
    return true, ret
  end
  return false, ret
end

function BucketEmpty_AutoUse(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow)
  local x = world:coordDivBlock(posX)
  local y = world:coordDivBlock(posY)
  local z = world:coordDivBlock(posZ)
  local id = world:getBlockID(x, y, z)
  local newitem = 0
  if world:getBlockData(x, y, z) == 0 then
    if id == BLOCK_STILL_WATER or id == BLOCK_FLOW_WATER then
      newitem = ITEM_BUCKET_WATER
    elseif id == BLOCK_STILL_LAVA or id == BLOCK_FLOW_LAVA then
      newitem = ITEM_BUCKET_LAVA
    end
  end
  if 0 < newitem then
    world:setBlockAll(x, y, z, 0, 0)
    if grid:getNum() == 1 then
      grid:setItem(newitem, 1)
      return -1
    else
      local itemid = grid:getItemID()
      world:getActorMgr():throwItemMotion(posX, posY, posZ, itemid, dirX, dirY, dirZ, shooterObjIdHigh, shooterObjIdLow)
      return 1
    end
  end
  return 0
end

function WoodenBucketEmpty_OnUse(player, world, x, y, z, dir)
  return false, 1
end

function SmallGlassBottle_OnUse_ByProgressFinish(player, world, x, y, z, dir)
  local id = world:getBlockID(x, y, z)
  local ret = 1
  local newitem = 0
  if world:getBlockData(x, y, z) == 3 then
    if id == BLOCK_STILL_VENOM or id == BLOCK_FLOW_VENOM then
      newitem = ITEM_VENOM_BOTTLE
    end
  elseif id == BLOCK_STILL_WATER or id == BLOCK_FLOW_WATER then
    if 0 < world:getBlockData(x, y, z) then
      return false, 1
    else
      newitem = ITEM_WOODEN_BUCKET_WATER
    end
  elseif id == BLOCK_STILL_HONEY or id == BLOCK_FLOW_HONEY then
    if 0 < world:getBlockData(x, y, z) then
      return false, 1
    else
      newitem = 12511
    end
  end
  if newitem == 0 then
    return false, ret
  elseif 0 < newitem then
    local index = player:getCurShortcut() + player:getShortcutStartIndex()
    if not WorldMgr:isGodMode() then
      ReplaceGridItem(player, index, newitem)
    end
    world:setBlockAll(x, y, z, 0, 0)
    ret = 0
  end
  return true, ret
end

function WoodenBucketEmpty_OnUse_ByProgressFinish(player, world, x, y, z, dir)
  local id = world:getBlockID(x, y, z)
  local ret = 1
  local newitem = 0
  if world:getBlockData(x, y, z) == 0 then
    if id == BLOCK_STILL_WATER or id == BLOCK_FLOW_WATER then
      newitem = ITEM_WOODEN_BUCKET_WATER
    elseif id == BLOCK_STILL_LAVA or id == BLOCK_FLOW_LAVA then
      newitem = -1
    end
  end
  if newitem == 0 then
    return false, ret
  elseif 0 < newitem then
    local index = player:getCurShortcut() + player:getShortcutStartIndex()
    if not WorldMgr:isGodMode() then
      ReplaceGridItem(player, index, newitem)
    end
    world:setBlockAll(x, y, z, 0, 0)
    ret = 0
  elseif not WorldMgr:isGodMode() then
    local bp = player:getBackPack()
    local index = player:getCurShortcut() + player:getShortcutStartIndex()
    bp:removeItem(index, 1)
    player:consumeItemOnTrigger(ITEM_WOODEN_BUCKET, 1)
    if GetClientInfo():isPureServer() then
      local smoke = getglobal("ItemUseEffectBurnedWoodenBucket")
      smoke:SetUVAnimation(40, false)
      smoke:Show()
    end
  end
  return true, ret
end

function WoodenBucketWater_OnUse(player, world, x, y, z, dir)
  local currMapId = world:getCurMapID()
  if 0 < currMapId and currMapId ~= 2 then
    player:postInfoTips(5)
    return false, 1
  end
  local blockid = world:getBlockID(x, y, z)
  if blockid == BLOCK_COLOR_PALETTE_STAND or blockid == BLOCK_COLOR_PALETTE_HANG then
    return false, 1
  end
  return WoodenBucket_OnUse(player, world, x, y, z, dir, BLOCK_FLOW_WATER)
end

function WoodenBucket_OnUse(player, world, x, y, z, dir, fluid_id)
  if g_CanUseBucket then
    local x1, y1, z1 = NeighborBlock(x, y, z, dir)
    local solid = world:isBlockSolid(x1, y1, z1)
    local liquid = world:isBlockLiquid(x1, y1, z1)
    if world:getBlockID(x1, y1, z1) == 0 or not solid then
      if not solid and not liquid then
        world:destroyBlock(x1, y1, z1, true)
      end
      if world.GetBlockTemperatureAndLevel then
        local pos = WCoord()
        pos.x = x1
        pos.y = y1
        pos.z = z1
        local temp = 0
        local level = 4
        temp, level = world:GetBlockTemperatureAndLevel(world, pos, temp, level)
        pos.x = x1 * BLOCK_SIZE + BLOCK_SIZE / 2
        pos.y = y1 * BLOCK_SIZE
        pos.z = z1 * BLOCK_SIZE + BLOCK_SIZE / 2
        if level == 1 then
          fluid_id = BLOCK_ICE
          world:getEffectMgr():playSound(pos, "misc.freeze", 1, 1)
        elseif level == 7 then
          fluid_id = 0
          world:getEffectMgr():playParticleEffectAsync("particles/evaporate.ent", pos, 100, BlockMaterialUtil:GenRandomFloat() * 360, 0)
        end
      end
      world:setBlockAll(x1, y1, z1, fluid_id, 0)
      local index = player:getCurShortcut() + player:getShortcutStartIndex()
      if not WorldMgr:isGodMode() then
        ReplaceGridItem(player, index, ITEM_SMALL_GLASS_BOTTLE)
      end
      return true, 0
    end
    return false, 1
  else
    return false, 1
  end
end

function Bucket_AutoUse(world, x, y, z, dir, grid)
  local itemid = grid:getItemID()
  local fluid_id = BLOCK_FLOW_LAVA
  if itemid == ITEM_BUCKET_WATER then
    fluid_id = BLOCK_FLOW_WATER
  end
  if itemid == ITEM_BUCKET_HONEY then
    fluid_id = BLOCK_FLOW_HONEY
  end
  local solid = world:isBlockSolid(x, y, z)
  local liquid = world:isBlockLiquid(x, y, z)
  if world:getBlockID(x, y, z) == 0 or not solid then
    if not solid and not liquid then
      world:destroyBlock(x, y, z, true)
    end
    world:setBlockAll(x, y, z, fluid_id, 0)
    grid:setItem(ITEM_BUCKET, 1)
    return -1
  end
  return 0
end

g_CanUseBucket = true

function EnableUseBucket()
  threadpool:delay(1, function()
    g_CanUseBucket = true
  end)
end

function DisableUseBucket()
  g_CanUseBucket = false
end

function Bucket_OnUse(player, world, x, y, z, dir, fluid_id, bucketType)
  if g_CanUseBucket then
    x1, y1, z1 = NeighborBlock(x, y, z, dir)
    solid = world:isBlockSolid(x1, y1, z1)
    liquid = world:isBlockLiquid(x1, y1, z1)
    if world:getBlockID(x1, y1, z1) == 0 or not solid then
      if not solid and not liquid then
        world:destroyBlock(x1, y1, z1, true)
      end
      world:setBlockAll(x1, y1, z1, fluid_id, 0)
      index = player:getCurShortcut() + player:getShortcutStartIndex()
      if not WorldMgr:isGodMode() then
        ReplaceGridItem(player, index, bucketType or ITEM_BUCKET)
      end
      return true, 0
    end
  end
  return false, 1
end

function Bottle_OnUse(player, world, x, y, z, dir)
  local blockid = world:getBlockID(x, y, z)
  local newitemid = 0
  if blockid == BLOCK_PLANTSPACE_CLOUD then
    newitemid = 11095
  elseif blockid == BLOCK_STILL_WATER or blockid == BLOCK_FLOW_WATER then
    newitemid = ITEM_WOODEN_BUCKET_WATER
  elseif blockid == BLOCK_STILL_HONEY or blockid == BLOCK_FLOW_HONEY then
    newitemid = 12511
  elseif blockid == BLOCK_HIVE_FULL then
    world:setBlockAll(x, y, z, BLOCK_HIVE_EMPTY, 0)
    newitemid = 12511
  end
  if 0 < newitemid then
    if blockid ~= BLOCK_HIVE_FULL then
      if newitemid == ITEM_WOODEN_BUCKET_WATER or newitemid == 12511 then
        if world:getBlockData(x, y, z) == 0 then
          world:setBlockAll(x, y, z, 0, 0)
        else
          return false, 1
        end
      else
        world:setBlockAll(x, y, z, 0, 0)
      end
    end
    index = player:getCurShortcut() + player:getShortcutStartIndex()
    if not WorldMgr:isGodMode() then
      ReplaceGridItem(player, index, newitemid)
    end
    return true, 0
  end
  if blockid == BLOCK_COLOR_PALETTE_STAND or blockid == BLOCK_COLOR_PALETTE_HANG then
    return false, 1
  end
  local newitem = 0
  if blockid == BLOCK_STILL_VENOM or blockid == BLOCK_FLOW_VENOM then
    if world:getBlockData(x, y, z) == 3 then
      newitem = ITEM_VENOM_BOTTLE
    end
  elseif blockid == BLOCK_STILL_WATER or blockid == BLOCK_FLOW_WATER then
    if 0 < world:getBlockData(x, y, z) then
    else
      newitem = ITEM_WOODEN_BUCKET_WATER
    end
  elseif blockid ~= BLOCK_STILL_HONEY and blockid ~= BLOCK_FLOW_HONEY or 0 < world:getBlockData(x, y, z) then
  else
    newitem = 12511
  end
  if newitem == 0 and world:getBlockID(x, y + 1, z) == 0 then
    world:setBlockAll(x, y + 1, z, 28, 0)
    player:shortcutItemUsed()
    return true, 0
  end
  return false, 1
end

function CloudBottle_OnUse(player, world, x, y, z, dir)
  x1, y1, z1 = NeighborBlock(x, y, z, dir)
  if world:isBlockAir(x1, y1, z1) then
    world:setBlockAll(x1, y1, z1, BLOCK_PLANTSPACE_CLOUD, 0)
    index = player:getCurShortcut() + player:getShortcutStartIndex()
    if not WorldMgr:isGodMode() then
      ReplaceGridItem(player, index, ITEM_SMALL_GLASS_BOTTLE)
    end
    return true
  end
  return false
end

function BottledHoney_OnUse(player, world, x, y, z, dir)
  return Bucket_OnUse(player, world, x, y, z, dir, BLOCK_FLOW_HONEY, ITEM_SMALL_GLASS_BOTTLE)
end

function BucketWater_OnUse(player, world, x, y, z, dir)
  local currMapId = world:getCurMapID()
  if 0 < currMapId and currMapId ~= 2 then
    player:postInfoTips(5)
    return false, 1
  end
  return Bucket_OnUse(player, world, x, y, z, dir, BLOCK_FLOW_WATER)
end

function BucketLava_OnUse(player, world, x, y, z, dir)
  return Bucket_OnUse(player, world, x, y, z, dir, BLOCK_FLOW_LAVA)
end

function BucketHoney_OnUse(player, world, x, y, z, dir)
  return Bucket_OnUse(player, world, x, y, z, dir, BLOCK_FLOW_HONEY)
end

function TitaniumBucketWater_OnUse(player, world, x, y, z, dir)
  local currMapId = world:getCurMapID()
  if 0 < currMapId and currMapId ~= 2 then
    player:postInfoTips(5)
    return false, 1
  end
  return Bucket_OnUse(player, world, x, y, z, dir, BLOCK_FLOW_WATER, ITEM_TITANIUM_BUCKET)
end

function TitaniumBucketLava_OnUse(player, world, x, y, z, dir)
  return Bucket_OnUse(player, world, x, y, z, dir, BLOCK_FLOW_LAVA, ITEM_TITANIUM_BUCKET)
end

function TitaniumBucketHoney_OnUse(player, world, x, y, z, dir)
  return Bucket_OnUse(player, world, x, y, z, dir, BLOCK_FLOW_HONEY, ITEM_TITANIUM_BUCKET)
end

function FlintSteel_OnUse(player, world, x, y, z, dir)
  return false, 1
end

function FlintSteel_OnUse_ByProgressFinish(player, world, x, y, z, dir)
  player:shortcutItemUsed()
  local x1, y1, z1 = NeighborBlock(x, y, z, dir)
  if CanBlockBurnWithOxygen(world, x1, y1, z1) then
    world:setBlockAll(x1, y1, z1, 500, 0)
    return true, 0
  end
  return false, 1
end

function LilyPad_OnUse(player, world, x, y, z, dir)
  local id = world:getBlockID(x, y, z)
  local ret = 1
  if id == BLOCK_STILL_WATER and world:getBlockID(x, y + 1, z) == 0 then
    world:setBlockAll(x, y + 1, z, player:getCurToolID(), DIR_NEG_Y)
    player:shortcutItemUsed()
    world:setBlockData(x, y + 1, z, math.random(0, 7))
    ret = 0
  end
  return true, ret
end

function WaterLily_OnUse(player, world, x, y, z, dir)
  local id = world:getBlockID(x, y, z)
  local ret = 1
  if id == BLOCK_STILL_WATER and world:getBlockID(x, y + 1, z) == 0 then
    world:setBlockAll(x, y + 1, z, player:getCurToolID(), math.random(0, 2) + math.random(0, 1) * 4)
    player:shortcutItemUsed()
    ret = 0
  end
  return true, ret
end

function IsTreesOrFlowersBlock(id)
  return 212 <= id and id <= 217 or 300 <= id and id <= 313
end

function IsCropsBlock(id)
  return id == 229 or id == 236 or id == 241
end

function GetHoeRange(itemid)
  local toolDef = DefMgr:getToolDef(itemid)
  if toolDef.Level == 3 or toolDef.Level == 5 then
    return 1
  elseif toolDef.Level == 4 then
    return 2
  else
    return 0
  end
end

function HarvestWithHoe(user, world, cx, cy, cz, range)
  local count = 0
  for x = cx - range, cx + range do
    for z = cz - range, cz + range do
      local id = world:getBlockID(x, cy, z)
      if IsCropsBlock(id) and world:getBlockData(x, cy, z) >= 7 then
        world:destroyBlock(x, cy, z, true)
        user:updateTaskSysProcess(TASKSYS_DESTORY_BLOCK, id)
        count = count + 1
        if count == 1 then
          user:playBlockDigSound(id, x, cy, z)
        end
      end
    end
  end
  return count
end

function SowingWithHoe(user, world, cx, cy, cz, range)
  local count = 0
  for x = cx - range, cx + range do
    for z = cz - range, cz + range do
      local id = world:getBlockID(x, cy, z)
      if id == BLOCK_FARMLAND and world:canPlaceBlockAt(x, cy + 1, z, 229, user) then
        if user:removeItemInNormalPack(11400, 1) == 0 then
          return count
        end
        world:setBlockAll(x, cy + 1, z, 229, 0)
        count = count + 1
        if count == 1 then
          user:playBlockPlaceSound(229, x, cy + 1, z)
        end
      end
    end
  end
  return count
end

function HarvestWithScoop(user, world, cx, cy, cz, range)
  local count = 0
  for x = cx - range, cx + range do
    for z = cz - range, cz + range do
      local id = world:getBlockID(x, cy, z)
      if IsTreesOrFlowersBlock(id) and world:getBlockData(x, cy, z) >= 7 then
        world:destroyBlock(x, cy, z, true)
        count = count + 1
        if count == 1 then
          user:playBlockDigSound(id, x, cy, z)
        end
      end
    end
  end
  return count
end

function SowingWithScoop(user, world, cx, cy, cz, range)
  local count = 0
  return count
end

function Hoe_OnUse(user, world, x, y, z, dir)
  local id = world:getBlockID(x, y, z)
  local curtool = user:getCurToolID()
  local ret = 1
  local toolDef = DefMgr:getToolDef(curtool)
  if toolDef == nil then
    return false, ret
  end
  if id == BLOCK_DIRT or id == BLOCK_GRASS then
  elseif id == BLOCK_FARMLAND then
    if toolDef.Level == 5 and SowingWithHoe(user, world, x, y, z, GetHoeRange(curtool)) > 0 then
      user:addCurToolDuration(-1)
    end
    return true, ret
  elseif id == BLOCK_GRASS_WOOD_GRAY then
  elseif IsCropsBlock(id) then
    if 0 < HarvestWithHoe(user, world, x, y, z, GetHoeRange(curtool)) then
      user:addCurToolDuration(-1)
    end
    return true, ret
  end
  return false, ret
end

function Hoe_OnUse_ByProgressFinish(user, world, x, y, z, dir)
  local id = world:getBlockID(x, y, z)
  local curtool = user:getCurToolID()
  local ret = 1
  local toolDef = DefMgr:getToolDef(curtool)
  if toolDef == nil then
    return false, ret
  end
  if id == BLOCK_DIRT or id == BLOCK_GRASS then
    if dir ~= DIR_NEG_Y and world:isBlockAir(x, y + 1, z) then
      world:setBlockAll(x, y, z, BLOCK_FARMLAND, 0)
      user:playBlockPlaceSound(BLOCK_FARMLAND, x, y, z)
      user:addCurToolDuration(-1)
      ret = 0
    end
    return true, ret
  elseif id == BLOCK_GRASS_WOOD_GRAY then
    if dir ~= DIR_NEG_Y and world:isBlockAir(x, y + 1, z) then
      world:setBlockAll(x, y, z, BLOCK_GRASS_WOOD_GRAY_FARMLAND, 3)
      user:playBlockPlaceSound(BLOCK_GRASS_WOOD_GRAY_FARMLAND, x, y, z)
      user:addCurToolDuration(-1)
      ret = 0
    end
    return true, ret
  elseif id == BLOCK_REDSOIL then
    if dir ~= DIR_NEG_Y and world:isBlockAir(x, y + 1, z) then
      world:setBlockAll(x, y, z, BLOCK_FARMLAND_RED, 0)
      user:playBlockPlaceSound(BLOCK_FARMLAND_RED, x, y, z)
      user:addCurToolDuration(-1)
      ret = 0
    end
    return true, ret
  end
  return false, ret
end

function Scoop_OnUse(user, world, x, y, z, dir)
  local id = world:getBlockID(x, y, z)
  local curtool = user:getCurToolID()
  local toolDef = DefMgr:getToolDef(curtool)
  local ret = 1
  if toolDef == nil then
    return false, ret
  end
  if id == BLOCK_DIRT or id == BLOCK_GRASS then
  elseif id == BLOCK_PLANTSPACE_SOIL then
  elseif id == BLOCK_BURYLAND then
    if toolDef.Level == 5 and SowingWithScoop(user, world, x, y, z, GetHoeRange(curtool)) > 0 then
      user:addCurToolDuration(-1)
    end
    return true, ret
  elseif IsTreesOrFlowersBlock(id) then
    if 0 < HarvestWithScoop(user, world, x, y, z, GetHoeRange(curtool)) then
      user:addCurToolDuration(-1)
    end
    return true, ret
  end
  return false, ret
end

function Scoop_OnUse_ByProgressFinish(user, world, x, y, z, dir)
  local id = world:getBlockID(x, y, z)
  local curtool = user:getCurToolID()
  local toolDef = DefMgr:getToolDef(curtool)
  local ret = 1
  if toolDef == nil then
    return false, ret
  end
  if id == BLOCK_DIRT or id == BLOCK_GRASS then
    if dir ~= DIR_NEG_Y and world:isBlockAir(x, y + 1, z) then
      world:setBlockAll(x, y, z, BLOCK_BURYLAND, 0)
      user:playBlockPlaceSound(BLOCK_BURYLAND, x, y, z)
      user:addCurToolDuration(-1)
      ret = 0
    end
    return true, ret
  elseif id == BLOCK_SNOWPANE then
    if dir ~= DIR_NEG_Y and world:isBlockAir(x, y + 1, z) then
      world:setBlockAll(x, y, z, 0, 0)
      user:playBlockPlaceSound(BLOCK_BURYLAND, x, y, z)
      user:addCurToolDuration(-1)
      ret = 0
    end
    return true, ret
  elseif id == BLOCK_DIRT_FREEZE then
    if dir ~= DIR_NEG_Y and world:isBlockAir(x, y + 1, z) then
      world:setBlockAll(x, y, z, BLOCK_DIRT_FREEZE_PIT, 0)
      user:playBlockPlaceSound(BLOCK_BURYLAND, x, y, z)
      user:addCurToolDuration(-1)
      ret = 0
    end
    return true, ret
  elseif id == BLOCK_PLANTSPACE_SOIL then
    if dir ~= DIR_NEG_Y and world:isBlockAir(x, y + 1, z) then
      world:setBlockAll(x, y, z, BLOCK_PLANTSPACE_BURYLAND, 0)
      user:playBlockPlaceSound(BLOCK_BURYLAND, x, y, z)
      user:addCurToolDuration(-1)
      ret = 0
    end
    return true, ret
  elseif id == BLOCK_REDSOIL then
    if dir ~= DIR_NEG_Y and world:isBlockAir(x, y + 1, z) then
      world:setBlockAll(x, y, z, BLOCK_FARMLAND_PIT, 0)
      user:playBlockPlaceSound(BLOCK_FARMLAND_PIT, x, y, z)
      user:addCurToolDuration(-1)
      ret = 0
    end
    return true, ret
  end
  return false, ret
end

function SprinklerEmpty_OnUse(player, world, x, y, z, dir)
  local id = world:getBlockID(x, y, z)
  local newitem = 0
  if world:getBlockData(x, y, z) == 0 and (id == BLOCK_STILL_WATER or id == BLOCK_FLOW_WATER) then
    newitem = ITEM_SPRINKLER
  end
  if player.doSomeChangeAfterEmptySprinklerOnUse then
    player:doSomeChangeAfterEmptySprinklerOnUse(newitem)
  end
  return false, 0
end

function GetSprinkleModelTextureIndex(leftCount)
  if not leftCount then
    return 5
  end
  local texIndex = 5
  if 15 < leftCount then
    texIndex = 5
  elseif 10 < leftCount and leftCount <= 15 then
    texIndex = 4
  elseif 5 < leftCount and leftCount <= 10 then
    texIndex = 3
  elseif 3 < leftCount and leftCount <= 5 then
    texIndex = 2
  else
    texIndex = 1
  end
  return texIndex
end

function Sprinkler_OnUse(player, world, x, y, z, dir)
  local opX, opY, opZ = x, y, z
  local id = world:getBlockID(opX, opY, opZ)
  if id ~= BLOCK_FARMLAND and id ~= BLOCK_BURYLAND and id ~= BLOCK_FARMLAND_PIT and id ~= BLOCK_FARMLAND_RED then
    opX, opY, opZ = x, y - 1, z
    id = world:getBlockID(opX, opY, opZ)
  end
  print("Sprinkler_OnUse", id)
  if id == BLOCK_FARMLAND or id == BLOCK_BURYLAND or id == BLOCK_FARMLAND_PIT or id == BLOCK_FARMLAND_RED then
    local blockdata = world:getBlockData(opX, opY, opZ)
    if blockdata == 0 then
      world:setBlockData(opX, opY, opZ, 15)
      local containerMgr = world:getContainerMgr()
      if containerMgr then
        local container = containerMgr:getContainer(opX, opY, opZ)
        if container then
          tolua.cast(container, "FarmlandContainer")
          if container then
            local curWorldTime = WorldMgr:getWorldTime()
            container:setWetWorldTime(curWorldTime)
            container:setWetBy(1)
          end
        end
      end
      if player.doSomeChangeAfterSprinklerOnUse then
        player:doSomeChangeAfterSprinklerOnUse()
      end
      return true, 0
    end
  end
  return false, 1
end

function Reeds_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return
  end
  if world:canPlaceBlockAt(x, y + 1, z, 228, player) then
    world:setBlockAll(x, y + 1, z, 228, 0)
    player:playBlockPlaceSound(228, x, y + 1, z)
    player:shortcutItemUsed()
    return true
  end
  return false
end

function Seed_OnUse(user, world, x, y, z, dir, plantid)
  if dir == DIR_POS_Y and world:canPlaceBlockAt(x, y + 1, z, plantid, user) then
    world:setBlockAll(x, y + 1, z, plantid, 0)
    if user then
      user:playBlockPlaceSound(plantid, x, y + 1, z)
      user:shortcutItemUsed()
    end
    return true, 0
  end
  return false, 1
end

function WheatSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 229)
end

function Carrots_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 236)
end

function Potato_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 241)
end

function PumpkinSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 231)
end

function MelonSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 240)
end

function FruitTreeSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 212)
end

function LarchSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 213)
end

function ArborSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 382)
end

function GenWoodSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 259)
end

function PeachTreeSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 256)
end

function PoplarSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 214)
end

function RedwoodSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 215)
end

function WalNutSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 217)
end

function PhoebeSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 216)
end

function CottonSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 469)
end

function MushroomBrown_OnUse(user, world, x, y, z, dir)
  if Seed_OnUse(user, world, x, y, z, dir, 464) then
    world:setBlockData(x, y + 1, z, 0)
    return true, 0
  end
  return false, 1
end

function MushroomRed_OnUse(user, world, x, y, z, dir)
  if Seed_OnUse(user, world, x, y, z, dir, 464) then
    world:setBlockData(x, y + 1, z, 4)
    return true, 0
  end
  return false, 1
end

function MushroomMagenta_OnUse(user, world, x, y, z, dir)
  if Seed_OnUse(user, world, x, y, z, dir, 464) then
    world:setBlockData(x, y + 1, z, 8)
    return true, 0
  end
  return false, 1
end

function VoidTree_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 200409)
end

function Cocoa_OnUse(player, world, x, y, z, dir)
  if dir == DIR_POS_Y then
    return false, 1
  end
  if world:getBlockID(x, y, z) ~= BLOCK_LEAVE_JUNGLE then
    return false, 1
  end
  x1, y1, z1 = NeighborBlock(x, y, z, dir)
  if world:canPlaceBlockAt(x1, y1, z1, 237, player) then
    newdir = ReverseDirection(dir)
    if newdir == DIR_POS_Y then
      newdir = DIR_NEG_Y
    end
    world:setBlockAll(x1, y1, z1, 237, newdir)
    player:playBlockPlaceSound(237, x1, y1, z1)
    player:shortcutItemUsed()
    return true, 0
  end
  return false, 1
end

function Pincone_OnUse(player, world, x, y, z, dir)
  x1, y1, z1 = NeighborBlock(x, y, z, dir)
  if world:canPlaceBlockAt(x1, y1, z1, 249, player) then
    newdir = ReverseDirection(dir)
    if newdir == DIR_POS_Y then
      newdir = DIR_NEG_Y
    end
    world:setBlockAll(x1, y1, z1, 249, newdir)
    player:playBlockPlaceSound(249, x1, y1, z1)
    player:shortcutItemUsed()
    return true, 0
  end
  return false, 1
end

function Oxygen_Fruit_OnUse(player, world, x, y, z, dir)
  if dir == DIR_POS_Y then
    return false, 1
  end
  if world:getBlockID(x, y, z) ~= BLOCK_PLANTSPACE_WOODS and world:getBlockID(x, y, z) ~= BLOCK_PLANTSPACE_HASLEAF_WOODS then
    return false, 1
  end
  x1, y1, z1 = NeighborBlock(x, y, z, dir)
  if world:canPlaceBlockAt(x1, y1, z1, 1051, player) then
    newdir = ReverseDirection(dir)
    if newdir == DIR_POS_Y then
      newdir = DIR_NEG_Y
    end
    world:setBlockAll(x1, y1, z1, 1051, newdir)
    player:playBlockPlaceSound(1051, x1, y1, z1)
    player:shortcutItemUsed()
    return true, 0
  end
  return false, 1
end

function BonePowder_OnUse(player, world, x, y, z, dir)
  if world:fertilizeBlock(x, y, z, 11311, player:getObjId()) then
    player:shortcutItemUsed()
  end
  return true, 2
end

function Snow_OnUse(player, world, x, y, z, dir)
  local slabid = world:getBlockID(x, y, z)
  local nx, ny, nz = x, y, z
  if slabid == 115 then
    blockdata = world:getBlockData(x, y, z)
    if blockdata < 3 then
      world:setBlockData(x, y, z, blockdata + 1)
      player:playBlockPlaceSound(115, x, y, z)
      player:shortcutItemUsed()
      return true, 0
    end
  end
  nx, ny, nz = NeighborBlock(x, y, z, dir)
  local curid = world:getBlockID(nx, ny, nz)
  if curid == 115 then
    blockdata = world:getBlockData(nx, ny, nz)
    if blockdata < 3 then
      world:setBlockData(nx, ny, nz, blockdata + 1)
      player:playBlockPlaceSound(115, nx, ny, nz)
      player:shortcutItemUsed()
      return true, 0
    end
  end
  return false, 1
end

function Sitdog_OnUse(player, world, x, y, z, dir)
  local use = player:getFlagBit(16)
  if use then
    player:setFlagBit(16, false)
  else
    player:setFlagBit(16, true)
  end
  if ActorComponentCallModule then
    ActorComponentCallModule(player, "SoundComponent", "stopSoundByTrigger", "misc.dogwhistle")
    ActorComponentCallModule(player, "SoundComponent", "playSound", "misc.dogwhistle", 1, 1)
  else
    player:playSound("misc.dogwhistle", 1, 1)
  end
  player:shortcutItemUsed()
  return true, 2
end

function Slab_OnUse(player, world, x, y, z, dir)
  slabid = player:getCurToolID()
  if world:getBlockID(x, y, z) == slabid then
    blockdata = world:getBlockData(x, y, z)
    if dir == DIR_POS_Y and (blockdata == 0 or blockdata == 3 or blockdata == 5) or dir == DIR_NEG_Y and (blockdata == 1 or blockdata == 4 or blockdata == 6) then
      if blockdata == 0 or blockdata == 1 then
        world:setBlockData(x, y, z, blockdata + 5, 19)
      elseif blockdata == 3 or blockdata == 4 then
        world:setBlockData(x, y, z, blockdata - 3, 19)
      else
        world:setBlockData(x, y, z, 2, 19)
      end
      player:playBlockPlaceSound(slabid, x, y, z)
      player:shortcutItemUsed()
      return true, 0
    end
  end
  nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, slabid)
  curid = world:getBlockID(nx, ny, nz)
  if curid == slabid then
    blockdata = world:getBlockData(nx, ny, nz)
    if blockdata ~= 2 then
      if blockdata == 0 or blockdata == 1 then
        world:setBlockData(nx, ny, nz, blockdata + 5, 19)
      elseif blockdata == 3 or blockdata == 4 then
        world:setBlockData(nx, ny, nz, blockdata - 3, 19)
      else
        world:setBlockData(nx, ny, nz, 2, 19)
      end
      player:playBlockPlaceSound(slabid, nx, ny, nz)
      player:shortcutItemUsed()
      return true, 0
    end
  end
  return false, 1
end

function TriangleBlock_OnUse(player, world, x, y, z, dir)
  local ret = false
  local triangleB = player:getCurToolID()
  local blockdata = world:getBlockData(x, y, z)
  local blockdir = bit.band(blockdata, 3)
  if world:getBlockID(x, y, z) == triangleB and blockdata < 8 and (blockdata < 4 and dir == DIR_POS_Y or 4 <= blockdata and dir == DIR_NEG_Y or dir == blockdir) then
    world:setBlockData(x, y, z, blockdata + 8)
    player:playBlockPlaceSound(triangleB, x, y, z)
    player:shortcutItemUsed()
    return true, 0
  end
  return ret, 1
end

function TriangleHorizontalSlab_OnUse(player, world, x, y, z, dir)
  local ret = false
  local toolId = player:getCurToolID()
  local blockid = world:getBlockID(x, y, z)
  local blockdata = world:getBlockData(x, y, z)
  local updown = bit.band(blockdata, 4)
  local blockdir = bit.band(blockdata, 3)
  if (blockid == toolId or blockid - 1 == toolId or blockid - 1000 == toolId) and (updown == 4 and dir == DIR_NEG_Y or updown == 0 and dir == DIR_POS_Y or dir == blockdir) then
    if blockdata < 8 then
      world:setBlockData(x, y, z, blockdata + 8)
      player:playBlockPlaceSound(toolId, x, y, z)
      player:shortcutItemUsed()
      return true, 0
    elseif blockid == toolId then
      if 160000 <= blockid and 160000 <= toolId then
        world:setBlockAll(x, y, z, blockid + 1000, blockdata - 8)
      else
        world:setBlockAll(x, y, z, blockid + 1, blockdata - 8)
      end
      player:playBlockPlaceSound(toolId, x, y, z)
      player:shortcutItemUsed()
      return true, 0
    end
  end
  return ret, 1
end

function TriangleVerticalSlab_OnUse(player, world, x, y, z, dir)
  local ret = false
  local toolId = player:getCurToolID()
  local blockid = world:getBlockID(x, y, z)
  local blockdata = world:getBlockData(x, y, z)
  local updown = bit.band(blockdata, 4)
  local blockdir = bit.band(blockdata, 3)
  if (blockid == toolId or blockid - 1 == toolId or blockid - 1000 == toolId) and (updown == 4 and dir == DIR_NEG_Y or updown == 0 and dir == DIR_POS_Y or dir == blockdir) then
    if blockdata < 8 then
      world:setBlockData(x, y, z, blockdata + 8)
      player:playBlockPlaceSound(toolId, x, y, z)
      player:shortcutItemUsed()
      return true, 0
    elseif blockid == toolId then
      if 160000 <= blockid and 160000 <= toolId then
        if blockid + 1000 == 169004 then
          world:setBlockAll(x, y, z, 0, blockdata - 8)
        else
          world:setBlockAll(x, y, z, blockid + 1000, blockdata - 8)
        end
      else
        world:setBlockAll(x, y, z, blockid + 1, blockdata - 8)
      end
      player:playBlockPlaceSound(toolId, x, y, z)
      player:shortcutItemUsed()
      return true, 0
    end
  end
  return ret, 1
end

function ArcBlock_OnUse(player, world, x, y, z, dir)
  local ret = false
  local arcB = player:getCurToolID()
  local blockdata = world:getBlockData(x, y, z)
  local blockdir = bit.band(blockdata, 3)
  if world:getBlockID(x, y, z) == arcB and blockdata < 8 and (blockdata < 4 and dir == DIR_POS_Y or 4 <= blockdata and dir == DIR_NEG_Y or dir == blockdir) then
    world:setBlockData(x, y, z, blockdata + 8)
    player:playBlockPlaceSound(arcB, x, y, z)
    player:shortcutItemUsed()
    return true, 0
  end
  return ret, 1
end

function ArcHorizontalSlab_OnUse(player, world, x, y, z, dir)
  local ret = false
  local toolId = player:getCurToolID()
  local blockid = world:getBlockID(x, y, z)
  local blockdata = world:getBlockData(x, y, z)
  local updown = bit.band(blockdata, 4)
  local blockdir = bit.band(blockdata, 3)
  if (blockid == toolId or blockid - 1 == toolId or blockid - 1000 == toolId) and (updown == 4 and dir == DIR_NEG_Y or updown == 0 and dir == DIR_POS_Y or dir == blockdir) then
    if blockdata < 8 then
      world:setBlockData(x, y, z, blockdata + 8)
      player:playBlockPlaceSound(toolId, x, y, z)
      player:shortcutItemUsed()
      return true, 0
    elseif blockid == toolId then
      if 160000 <= blockid and 160000 <= toolId then
        world:setBlockAll(x, y, z, blockid + 1000, blockdata - 8)
      else
        world:setBlockAll(x, y, z, blockid + 1, blockdata - 8)
      end
      player:playBlockPlaceSound(toolId, x, y, z)
      player:shortcutItemUsed()
      return true, 0
    end
  end
  return ret, 1
end

function ArcVerticalSlab_OnUse(player, world, x, y, z, dir)
  local ret = false
  local toolId = player:getCurToolID()
  local blockid = world:getBlockID(x, y, z)
  local blockdata = world:getBlockData(x, y, z)
  local updown = bit.band(blockdata, 4)
  local blockdir = bit.band(blockdata, 3)
  if (blockid == toolId or blockid - 1 == toolId or blockid - 1000 == toolId) and (updown == 4 and dir == DIR_NEG_Y or updown == 0 and dir == DIR_POS_Y or dir == blockdir) then
    if blockdata < 8 then
      world:setBlockData(x, y, z, blockdata + 8)
      player:playBlockPlaceSound(toolId, x, y, z)
      player:shortcutItemUsed()
      return true, 0
    elseif blockid == toolId then
      if 160000 <= blockid and 160000 <= toolId then
        world:setBlockAll(x, y, z, blockid + 1000, blockdata - 8)
      else
        world:setBlockAll(x, y, z, blockid + 1, blockdata - 8)
      end
      player:playBlockPlaceSound(toolId, x, y, z)
      player:shortcutItemUsed()
      return true, 0
    end
  end
  return ret, 1
end

function VerticalSlab_OnUse(player, world, x, y, z, dir)
  local ret = false
  local slabid = player:getCurToolID()
  local blockdata = world:getBlockData(x, y, z)
  if world:getBlockID(x, y, z) == slabid and blockdata < 8 then
    local blockdir = bit.band(blockdata, 3)
    if dir == blockdir then
      world:setBlockData(x, y, z, blockdata + 8)
      player:playBlockPlaceSound(slabid, x, y, z)
      player:shortcutItemUsed()
      return true, 0
    end
  end
  return ret, 1
end

function VaryVerticalSlab_OnUse(player, world, x, y, z, dir)
  local ret = false
  local slabid = player:getCurToolID()
  local blockdata = world:getBlockData(x, y, z)
  local h = bit.band(blockdata, 12)
  if world:getBlockID(x, y, z) == slabid and h ~= 12 then
    local blockdir = bit.band(blockdata, 3)
    if dir == blockdir then
      world:setBlockData(x, y, z, blockdata + 4)
      player:playBlockPlaceSound(slabid, x, y, z)
      player:shortcutItemUsed()
      return true, 0
    end
  end
  return ret, 1
end

function Door_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true, 1
  end
  local doorid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, doorid)
  if not world:canPlaceBlockAt(nx, ny, nz, doorid, player) then
    return true, 1
  end
  local placedir = player:getCurPlaceDir()
  local lx, ly, lz = LeftOnPlaceDir(nx, ny, nz, placedir)
  local rx, ry, rz = RightOnPlaceDir(nx, ny, nz, placedir)
  local left_nc = 0
  local right_nc = 0
  if world:isBlockNormalCube(lx, ly, lz) then
    left_nc = left_nc + 1
  end
  if world:isBlockNormalCube(lx, ly + 1, lz) then
    left_nc = left_nc + 1
  end
  if world:isBlockNormalCube(rx, ry, rz) then
    right_nc = right_nc + 1
  end
  if world:isBlockNormalCube(rx, ry + 1, rz) then
    right_nc = right_nc + 1
  end
  local leftdoor = world:getBlockID(lx, ly, lz) == doorid or world:getBlockID(lx, ly + 1, lz) == doorid
  local rightdoor = world:getBlockID(rx, ry, rz) == doorid or world:getBlockID(rx, ry + 1, rz) == doorid
  local updata = 4
  if left_nc < right_nc or leftdoor and not rightdoor then
    updata = updata + 0
  else
    updata = updata + 1
  end
  if doorid == 1834 or doorid == 1853 or doorid == 1868 or doorid == 1879 then
    updata = 4
  end
  world:setBlockAll(nx, ny + 1, nz, doorid, updata)
  world:setBlockAll(nx, ny, nz, doorid, placedir)
  player:playBlockPlaceSound(doorid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function Door_OnCreate(world, blockid, x, y, z, dir)
  dir = (dir == DIR_POS_Y or dir == DIR_NEG_Y) and DIR_NEG_Z or dir
  local lx, ly, lz = LeftOnPlaceDir(x, y, z, dir)
  local rx, ry, rz = RightOnPlaceDir(x, y, z, dir)
  local left_nc = 0
  local right_nc = 0
  if world:isBlockNormalCube(lx, ly, lz) then
    left_nc = left_nc + 1
  end
  if world:isBlockNormalCube(lx, ly + 1, lz) then
    left_nc = left_nc + 1
  end
  if world:isBlockNormalCube(rx, ry, rz) then
    right_nc = right_nc + 1
  end
  if world:isBlockNormalCube(rx, ry + 1, rz) then
    right_nc = right_nc + 1
  end
  local leftdoor = world:getBlockID(lx, ly, lz) == blockid or world:getBlockID(lx, ly + 1, lz) == blockid
  local rightdoor = world:getBlockID(rx, ry, rz) == blockid or world:getBlockID(rx, ry + 1, rz) == blockid
  local updata = 4
  if left_nc < right_nc or leftdoor and not rightdoor then
    updata = updata + 0
  else
    updata = updata + 1
  end
  world:setBlockAll(x, y + 1, z, blockid, updata)
  world:setBlockAll(x, y, z, blockid, dir)
  return true
end

function Screen_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true, 1
  end
  local screenid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, screenid)
  if not world:canPlaceBlockAt(nx, ny, nz, screenid, player) then
    return true, 1
  end
  local placedir = player:getCurPlaceDir()
  local lx, ly, lz = LeftOnPlaceDir(nx, ny, nz, placedir)
  local rx, ry, rz = RightOnPlaceDir(nx, ny, nz, placedir)
  local left_nc = 0
  local right_nc = 0
  if world:isBlockNormalCube(lx, ly, lz) then
    left_nc = left_nc + 1
  end
  if world:isBlockNormalCube(lx, ly + 1, lz) then
    left_nc = left_nc + 1
  end
  if world:isBlockNormalCube(rx, ry, rz) then
    right_nc = right_nc + 1
  end
  if world:isBlockNormalCube(rx, ry + 1, rz) then
    right_nc = right_nc + 1
  end
  local updata = 4
  if left_nc < right_nc then
    updata = updata + 0
  else
    updata = updata + 1
  end
  world:setBlockAll(nx, ny + 1, nz, screenid, updata)
  world:setBlockAll(nx, ny, nz, screenid, placedir)
  player:playBlockPlaceSound(screenid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function Screen_OnCreate(world, blockid, x, y, z, dir)
  dir = (dir == DIR_POS_Y or dir == DIR_NEG_Y) and DIR_NEG_Z or dir
  local lx, ly, lz = LeftOnPlaceDir(x, y, z, dir)
  local rx, ry, rz = RightOnPlaceDir(x, y, z, dir)
  local left_nc = 0
  local right_nc = 0
  if world:isBlockNormalCube(lx, ly, lz) then
    left_nc = left_nc + 1
  end
  if world:isBlockNormalCube(lx, ly + 1, lz) then
    left_nc = left_nc + 1
  end
  if world:isBlockNormalCube(rx, ry, rz) then
    right_nc = right_nc + 1
  end
  if world:isBlockNormalCube(rx, ry + 1, rz) then
    right_nc = right_nc + 1
  end
  local updata = 4
  if left_nc < right_nc then
    updata = updata + 0
  else
    updata = updata + 1
  end
  world:setBlockAll(x, y + 1, z, blockid, updata)
  world:setBlockAll(x, y, z, blockid, dir)
  return true
end

function CanPutWindows(world, x, y, z, blockid, player)
  if not world:canPlaceBlockAt(x, y, z, blockid, player) then
    return false
  end
  if world:getBlockID(x, y + 1, z) == blockid and world:getBlockID(x, y - 1, z) == blockid then
    return false
  end
  if world:getBlockID(x + 1, y, z) == blockid and world:getBlockID(x - 1, y, z) == blockid then
    return false
  end
  if world:getBlockID(x, y, z + 1) == blockid and world:getBlockID(x, y, z - 1) == blockid then
    return false
  end
  if world:getBlockID(x, y, z + 1) == blockid and world:getBlockID(x, y, z + 2) == blockid then
    return false
  end
  if world:getBlockID(x, y, z - 1) == blockid and world:getBlockID(x, y, z - 2) == blockid then
    return false
  end
  if world:getBlockID(x + 1, y, z) == blockid and world:getBlockID(x + 2, y, z) == blockid then
    return false
  end
  if world:getBlockID(x - 1, y, z) == blockid and world:getBlockID(x - 2, y, z) == blockid then
    return false
  end
  if world:getBlockID(x, y + 1, z) == blockid and world:getBlockID(x, y + 2, z) == blockid then
    return false
  end
  if world:getBlockID(x, y - 1, z) == blockid and world:getBlockID(x, y - 2, z) == blockid then
    return false
  end
  return true
end

function IsWindowsBlock(blockid)
  return blockid == 555 or blockid == 556 or blockid == 1229 or blockid == 1230 or blockid == 150023 or blockid == 390012
end

function XWindows_OnUse(player, world, x, y, z, dir)
  local windowid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, windowid)
  local blockid = world:getBlockID(nx, ny, nz)
  if IsWindowsBlock(blockid) then
    return false, 1
  end
  local ret = 1
  local downData = world:getBlockData(nx, ny - 1, nz)
  local placedir = player:getCurPlaceDir()
  if world:getBlockID(nx, ny, nz) == windowid then
    player:playBlockPlaceSound(windowid, nx, ny, nz)
    player:shortcutItemUsed()
    return true, 0
  end
  local data = 0
  if world:getBlockID(nx, ny - 1, nz) == windowid and bit.band(downData, 3) == placedir then
    if bit.band(downData, 4) ~= 0 then
      data = 0
    else
      data = 4
    end
  else
    local bData = world:getBlockData(nx, ny + 1, nz)
    if world:getBlockID(nx, ny + 1, nz) == windowid and bit.band(bData, 3) == placedir then
      if bit.band(bData, 4) ~= 0 then
        bData = 0
      else
        bData = 4
      end
      world:setBlockAll(nx, ny + 1, nz, windowid, placedir + bData)
    end
  end
  if 3 < placedir then
    placedir = 0
  end
  world:setBlockAll(nx, ny, nz, windowid, placedir + data)
  ret = 0
  player:playBlockPlaceSound(windowid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, ret
end

function Windows_OnUse(player, world, x, y, z, dir)
  local windowid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, windowid)
  local blockid = world:getBlockID(nx, ny, nz)
  if IsWindowsBlock(blockid) then
    return false, 1
  end
  local ret = 1
  if world:getBlockID(nx, ny - 1, nz) == windowid then
    if world:getBlockID(nx, ny - 2, nz) == windowid then
      return true, ret
    end
    world:setBlockAll(nx, ny, nz, windowid, world:getBlockData(nx, ny - 1, nz))
    ret = 0
  elseif world:getBlockID(nx, ny + 1, nz) == windowid then
    if world:getBlockID(nx, ny + 2, nz) == windowid then
      return true, ret
    end
    world:setBlockAll(nx, ny, nz, windowid, world:getBlockData(nx, ny + 1, nz))
    ret = 0
  else
    local placedir = player:getCurPlaceDir()
    local lx, ly, lz = LeftOnPlaceDir(nx, ny, nz, placedir)
    local rx, ry, rz = RightOnPlaceDir(nx, ny, nz, placedir)
    local left_nc = 0
    local right_nc = 0
    if world:isBlockNormalCube(lx, ly, lz) then
      left_nc = left_nc + 1
    end
    if world:isBlockNormalCube(lx, ly + 1, lz) then
      left_nc = left_nc + 1
    end
    if world:isBlockNormalCube(rx, ry, rz) then
      right_nc = right_nc + 1
    end
    if world:isBlockNormalCube(rx, ry + 1, rz) then
      right_nc = right_nc + 1
    end
    local leftdoor = world:getBlockID(lx, ly, lz) == windowid
    local rightdoor = world:getBlockID(rx, ry, rz) == windowid
    local updata = 0
    if left_nc < right_nc or leftdoor and not rightdoor then
      updata = updata + 0
    else
      updata = updata + 4
    end
    if 3 < placedir then
      placedir = 0
    end
    world:setBlockAll(nx, ny, nz, windowid, placedir + updata)
    ret = 0
  end
  player:playBlockPlaceSound(windowid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, ret
end

function Windows_OnCreate(world, blockid, x, y, z, dir)
  dir = (dir == DIR_POS_Y or dir == DIR_NEG_Y) and DIR_NEG_Z or dir
  if world:getBlockID(x, y - 1, z) == blockid then
    world:setBlockAll(x, y, z, blockid, world:getBlockData(x, y - 1, z))
    return true
  end
  if world:getBlockID(x, y + 1, z) == blockid then
    world:setBlockAll(x, y, z, blockid, world:getBlockData(x, y + 1, z))
    return true
  end
  local lx, ly, lz = LeftOnPlaceDir(x, y, z, dir)
  local rx, ry, rz = RightOnPlaceDir(x, y, z, dir)
  local left_nc = 0
  local right_nc = 0
  if world:isBlockNormalCube(lx, ly, lz) then
    left_nc = left_nc + 1
  end
  if world:isBlockNormalCube(lx, ly + 1, lz) then
    left_nc = left_nc + 1
  end
  if world:isBlockNormalCube(rx, ry, rz) then
    right_nc = right_nc + 1
  end
  if world:isBlockNormalCube(rx, ry + 1, rz) then
    right_nc = right_nc + 1
  end
  local leftdoor = world:getBlockID(lx, ly, lz) == blockid
  local rightdoor = world:getBlockID(rx, ry, rz) == blockid
  local updata = 0
  if left_nc < right_nc or leftdoor and not rightdoor then
    updata = updata + 0
  else
    updata = updata + 4
  end
  if 3 < dir then
    dir = 0
  end
  world:setBlockAll(x, y, z, blockid, dir + updata)
  return true
end

function Bed_OnUse(player, world, x, y, z, dir)
  if world:getCurMapID() == 1 then
  end
  if dir ~= DIR_POS_Y then
    return true, 1
  end
  local blockid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 1
  end
  local placedir = player:getCurPlaceDir()
  local nx2, ny2, nz2 = NeighborBlock(nx, ny, nz, ReverseDirection(placedir))
  if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, player) then
    return true, 1
  end
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  world:setBlockAll(nx2, ny2, nz2, blockid, placedir + 4)
  player:playBlockPlaceSound(828, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function Bed_OnCreate(world, blockid, x, y, z, dir)
  dir = (dir == DIR_POS_Y or dir == DIR_NEG_Y) and DIR_NEG_Z or dir
  local nx2, ny2, nz2 = NeighborBlock(x, y, z, ReverseDirection(dir))
  world:setBlockAll(x, y, z, blockid, dir)
  world:setBlockAll(nx2, ny2, nz2, blockid, dir + 4)
  return true
end

function DriverSeat_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true
  end
  local blockid = player:getCurToolID()
  nx, ny, nz = NeighborBlock(x, y, z, dir)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true
  end
  local ret1 = -100
  local bNeedCal = true
  if VehicleMgr then
    ret1 = VehicleMgr:checkIfSpecialBlockCanPlace(player, blockid, nx, ny, nz, bNeedCal)
    bNeedCal = false
    if ret1 ~= -100 then
      return true
    end
  end
  placedir = player:getCurPlaceDir()
  nx2, ny2, nz2 = NeighborBlock2(nx, ny, nz, ReverseDirection(placedir))
  if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, player) then
    return true
  end
  local ret2 = -100
  if VehicleMgr then
    ret2 = VehicleMgr:checkIfSpecialBlockCanPlace(player, blockid, nx2, ny2, nz2, bNeedCal)
    bNeedCal = false
    if ret2 ~= -100 then
      return true
    end
  end
  world:setBlockAll(nx2, ny2, nz2, blockid, placedir + 4)
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  player:playBlockPlaceSound(828, nx, ny, nz)
  player:shortcutItemUsed()
  return true
end

function DriverSeat_OnCreate(world, blockid, x, y, z, dir)
  return Bed_OnCreate(world, blockid, x, y, z, dir)
end

function Catapult_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true, 1
  end
  local blockid = player:getCurToolID()
  nx, ny, nz = NeighborBlock(x, y, z, dir)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 1
  end
  placedir = player:getCurPlaceDir()
  nx2, ny2, nz2 = NeighborBlock(nx, ny, nz, ReverseDirection(placedir))
  if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, player) then
    return true, 1
  end
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  world:setBlockAll(nx2, ny2, nz2, blockid, placedir + 4)
  player:playBlockPlaceSound(828, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function Catapult_OnCreate(world, blockid, x, y, z, dir)
  return Bed_OnCreate(world, blockid, x, y, z, dir)
end

function Totem_OnUse(player, world, x, y, z, dir)
  if world:getCurMapID() > 0 then
    local stringId = 9064
    if world:getCurMapID() == 1 then
      stringId = 9064
    else
      stringId = 20209
    end
    player:postInfoTips(stringId)
    return true, 1
  end
  local blockid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if 0 == world:canPlace(nx, ny, nz) then
    return true, 1
  end
  local placedir = player:getCurPlaceDir()
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  player:playBlockPlaceSound(828, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function TotemGarnish_OnUse(player, world, x, y, z, dir)
  local blockid = player:getCurToolID()
  nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if 0 == world:canPlace(nx, ny, nz) then
    return true, 1
  end
  placedir = player:getCurPlaceDir()
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  player:playBlockPlaceSound(828, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function StorageBoxGrade(world, x, y, z, blockid)
  if world:getBlockID(x, y, z) ~= blockid then
    return 0
  end
  if world:getBlockID(x - 1, y, z) == blockid then
    return 2
  end
  if world:getBlockID(x + 1, y, z) == blockid then
    return 2
  end
  if world:getBlockID(x, y, z - 1) == blockid then
    return 2
  end
  if world:getBlockID(x, y, z + 1) == blockid then
    return 2
  end
  if world:getBlockID(x, y - 1, z) == blockid then
    return 2
  end
  if world:getBlockID(x, y + 1, z) == blockid then
    return 2
  end
  return 1
end

function StorageBox_OnUse(player, world, x, y, z, dir)
  local curtool = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, curtool)
  if not world:canPlaceBlockAt(nx, ny, nz, curtool, player) then
    return false, 1
  end
  local placedir = player:getCurPlaceDir()
  world:setBlockAll(nx, ny, nz, curtool, placedir)
  player:shortcutItemUsed()
  return true, 0
end

function StorageBox_OnCreate(world, blockid, x, y, z, dir)
  dir = (dir == DIR_POS_Y or dir == DIR_NEG_Y) and DIR_NEG_Z or dir
  world:setBlockAll(x, y, z, blockid, dir)
  return true
end

function StorageBIGBox_OnUse(player, world, x, y, z, dir)
  local curtool = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, curtool)
  if not world:canPlaceBlockAt(nx, ny, nz, curtool, player) then
    return false, 1
  end
  local nx2, ny2, nz2
  local placedir = player:getCurPlaceDir()
  local data1, data2 = placedir, placedir + 4
  if curtool == 1180 then
    nx2, ny2, nz2 = RightOnPlaceDir(nx, ny, nz, placedir)
    if not world:canPlaceBlockAt(nx2, ny2, nz2, curtool, player) then
      nx2, ny2, nz2 = LeftOnPlaceDir(nx, ny, nz, placedir)
      data1, data2 = data2, data1
      if not world:canPlaceBlockAt(nx2, ny2, nz2, curtool, player) then
        return false, 1
      end
    end
  elseif curtool == 1181 or curtool == 390008 then
    nx2, ny2, nz2 = nx, ny + 1, nz
    if not world:canPlaceBlockAt(nx2, ny2, nz2, curtool, player) then
      nx2, ny2, nz2 = nx, ny - 1, nz
      data1, data2 = data2, data1
      if not world:canPlaceBlockAt(nx2, ny2, nz2, curtool, player) then
        return false, 1
      end
    end
  end
  world:setBlockAll(nx, ny, nz, curtool, data1)
  world:setBlockAll(nx2, ny2, nz2, curtool, data2)
  player:playBlockPlaceSound(curtool, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function StorageBIGBox_OnCreate(world, blockid, x, y, z, dir)
  local function isH2SzieBlock(id)
    if id == 582 or id == 722 or id == 720 or id == 883 or id == 828 or id == 884 or id == 885 or id == 1180 then
      return true
    end
    return false
  end
  
  local function isV2SzieBlock(id)
    local def = DefMgr:getBlockDef(id, false)
    if def and def.Height >= 2 then
      return true
    end
    return false
  end
  
  if blockid == 1180 then
    dir = (dir == DIR_POS_Y or dir == DIR_NEG_Y) and DIR_NEG_Z or dir
    local cenid = world:getBlockID(x, y, z)
    if isH2SzieBlock(cenid) or isV2SzieBlock(cenid) then
      world:destroyBlockEx(x, y, z, false)
    end
    local nx2, ny2, nz2 = RightOnPlaceDir(x, y, z, dir)
    local rightid = world:getBlockID(nx2, ny2, nz2)
    local lx2, ly2, lz2 = LeftOnPlaceDir(x, y, z, dir)
    local leftid = world:getBlockID(lx2, ly2, lz2)
    if rightid == 0 then
      world:setBlockAll(x, y, z, blockid, dir)
      world:setBlockAll(nx2, ny2, nz2, blockid, dir + 4)
    elseif leftid == 0 then
      world:setBlockAll(x, y, z, blockid, dir + 4)
      world:setBlockAll(lx2, ly2, lz2, blockid, dir)
    else
      local x1, y2, z2 = nx2, ny2, nz2
      if isV2SzieBlock(rightid) then
        world:destroyBlockEx(nx2, ny2, nz2, false)
        x1, y2, z2 = nx2, ny2, nz2
      elseif isV2SzieBlock(leftid) then
        world:destroyBlockEx(lx2, ly2, lz2, false)
        x1, y2, z2 = lx2, ly2, lz2
      end
      world:setBlockAll(x, y, z, blockid, dir)
      world:setBlockAll(x1, y2, z2, blockid, dir + 4)
    end
  elseif blockid == 1181 or blockid == 390008 then
    local updata = (dir == DIR_POS_Y or dir == DIR_NEG_Y) and DIR_NEG_Z or dir
    local cenid = world:getBlockID(x, y, z)
    if isH2SzieBlock(cenid) or isV2SzieBlock(cenid) then
      world:destroyBlockEx(x, y, z, false)
    end
    local nx2, ny2, nz2 = x, y + 1, z
    local upid = world:getBlockID(nx2, ny2, nz2)
    local dx2, dy2, dz2 = x, y - 1, z
    local downid = world:getBlockID(dx2, dy2, dz2)
    local x1, y2, z2 = nx2, ny2, nz2
    if upid ~= 0 and isV2SzieBlock(upid) then
      world:destroyBlockEx(nx2, ny2, nz2, false)
      x1, y2, z2 = nx2, ny2, nz2
      world:setBlockAll(x, y, z, blockid, dir)
      world:setBlockAll(x1, y2, z2, blockid, dir + 4)
    elseif downid ~= 0 and isV2SzieBlock(downid) then
      world:destroyBlockEx(dx2, dy2, dz2, false)
      x1, y2, z2 = dx2, dy2, dz2
      world:setBlockAll(x, y, z, blockid, dir + 4)
      world:setBlockAll(x1, y2, z2, blockid, dir)
    elseif downid == 0 then
      world:setBlockAll(x, y, z, blockid, updata + 4)
      world:setBlockAll(x, y - 1, z, blockid, updata)
    elseif upid == 0 then
      world:setBlockAll(x, y, z, blockid, updata)
      world:setBlockAll(x, y + 1, z, blockid, updata + 4)
    end
  end
  return true
end

function Furnace_OnUse(player, world, x, y, z, dir)
  nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, 802)
  if not world:canPlaceBlockAt(nx, ny, nz, 802, player) then
    return false
  end
  placedir = player:getCurPlaceDir()
  world:setBlockAll(nx, ny, nz, 802, placedir)
  player:playBlockPlaceSound(802, nx, ny, nz)
  player:shortcutItemUsed()
  return true
end

function BombDir_OnUse(player, world, x, y, z, dir)
  local bx, by, bz = CoordDivBlock(player:getPosition(0, 0, 0))
  local itemdef = DefMgr:getItemDef(player:getCurToolID())
  player:placeBlock(itemdef.MeshType, bx, by, bz, DIR_POS_Y, 0, 0, 0)
  return true, 0
end

function TrainCar_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  local blockid = world:getBlockID(x, y, z)
  if blockid == BLOCK_RAIL or blockid == BLOCK_RAIL_ACCEL then
    local dx, dy, dz = player:getFaceDir(0, 0, 0)
    local cart = ActorTrainCar:create(itemid, world, x * 100 + 50, y * 100 + 50, z * 100 + 50, dx, dy, dz)
    player:playBlockPlaceSound(blockid, x, y, z)
    player:shortcutItemUsed()
    return true, 2
  end
  return false, 2
end

function TrainCar_AutoUse(world, x, y, z, dx, dy, dz, itemid)
  local blockid = world:getBlockID(x, y, z)
  if blockid == BLOCK_RAIL or blockid == BLOCK_RAIL_ACCEL then
    local cart = ActorTrainCar:create(itemid, world, x * 100 + 50, y * 100 + 50, z * 100 + 50, dx, dy, dz)
    return 1
  end
  return 0
end

function Boat_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  local blockid = world:getBlockID(x, y, z)
  if blockid == BLOCK_STILL_WATER or blockid == BLOCK_FLOW_WATER then
    local boat = ActorBoat:create(itemid, world, x * 100 + 50, y * 100 + 150, z * 100 + 50)
    player:playBlockPlaceSound(blockid, x, y, z)
    player:shortcutItemUsed()
    return true, 2
  end
  return false, 2
end

function Boat_AutoUse(world, x, y, z, dir, itemid)
  local blockid = world:getBlockID(x, y, z)
  if blockid == 0 then
    blockid = world:getBlockID(x, y - 1, z)
  end
  if blockid == BLOCK_STILL_WATER or blockid == BLOCK_FLOW_WATER then
    local boat = ActorBoat:create(itemid, world, x * 100 + 50, y * 100 + 150, z * 100 + 50)
    return 1
  end
  return 0
end

function RiverLantern_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  local blockid = world:getBlockID(x, y, z)
  if blockid == BLOCK_STILL_WATER or blockid == BLOCK_FLOW_WATER then
    local boat = ActorRiverLantern:create(itemid, world, x * 100 + 50, y * 100 + 150, z * 100 + 50)
    player:playBlockPlaceSound(blockid, x, y, z)
    player:shortcutItemUsed()
    return true, 2
  end
  return false, 2
end

function RiverLantern_AutoUse(world, x, y, z, dir, itemid)
  local blockid = world:getBlockID(x, y, z)
  if blockid == 0 then
    blockid = world:getBlockID(x, y - 1, z)
  end
  if blockid == BLOCK_STILL_WATER or blockid == BLOCK_FLOW_WATER then
    local boat = ActorRiverLantern:create(itemid, world, x * 100 + 50, y * 100 + 150, z * 100 + 50)
    return 1
  end
  return 0
end

function getBallRealCratePos(x, y, z, dir)
  local t = {
    [DIR_NEG_X] = {
      offsetX = -50,
      offsetY = 50,
      offsetZ = 50
    },
    [DIR_POS_X] = {
      offsetX = 60,
      offsetY = 50,
      offsetZ = 50
    },
    [DIR_NEG_Z] = {
      offsetX = 50,
      offsetY = 50,
      offsetZ = -50
    },
    [DIR_POS_Z] = {
      offsetX = 50,
      offsetY = 50,
      offsetZ = 50
    },
    [DIR_NEG_Y] = {
      offsetX = 50,
      offsetY = -50,
      offsetZ = 50
    },
    [DIR_POS_Y] = {
      offsetX = 50,
      offsetY = 150,
      offsetZ = 50
    }
  }
  x = x * 100 + t[dir].offsetX
  y = y * 100 + t[dir].offsetY
  z = z * 100 + t[dir].offsetZ
  return {
    x = x,
    y = y,
    z = z
  }
end

function Ball_OnUse(player, world, x, y, z, dir)
  local pos = getBallRealCratePos(x, y, z, dir)
  ActorBall:create(world, pos.x, pos.y, pos.z)
  player:shortcutItemUsed()
  return true, 2
end

function BasketBall_OnUse(player, world, x, y, z, dir)
  local pos = getBallRealCratePos(x, y, z, dir)
  ActorBasketBall:create(world, player, pos.x, pos.y, pos.z)
  player:shortcutItemUsed()
  return true, 2
end

function Item_AutoUse(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow)
  local itemid = grid:getItemID()
  local x = world:coordDivBlock(posX)
  local y = world:coordDivBlock(posY)
  local z = world:coordDivBlock(posZ)
  if itemid == ITEM_BOAT then
    return Boat_AutoUse(world, x, y, z, dir, itemid)
  elseif itemid == ITEM_TRAINCAR or itemid == ITEM_TRAINCAR_HEAD then
    return TrainCar_AutoUse(world, x, y, z, dirX, dirY, dirZ, itemid)
  elseif itemid == 13808 then
    return RiverLantern_AutoUse(world, x, y, z, dir, itemid)
  elseif itemid == ITEM_BUCKET_WATER or itemid == ITEM_BUCKET_LAVA then
    return Bucket_AutoUse(world, x, y, z, dir, grid)
  end
  return 0
end

function Ball_AutoUse(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow)
  local s = 400
  ActorBall:create(world, posX, posY, posZ, dirX * s, dirY * s, dirZ * s)
  return 1
end

function BasketBall_AutoUse(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow)
  local s = 400
  ActorBasketBall:create(world, nil, posX, posY, posZ, dirX * s, dirY * s, dirZ * s)
  return 1
end

function Notice_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  local itemid1 = 0
  local itemid2 = 0
  if itemid == BLOCK_SIGNS_STAND or itemid == BLOCK_SIGNS_HANG then
    itemid1 = BLOCK_SIGNS_STAND
    itemid2 = BLOCK_SIGNS_HANG
  else
    itemid1 = math.floor(itemid / 2) * 2
    itemid2 = itemid1 + 1
  end
  local nx, ny, nz = NeighborBlock(x, y, z, dir)
  local face = ReverseDirection(dir)
  local ret = 1
  if dir == DIR_POS_Y then
    player:placeBlock(itemid1, nx, ny, nz, DIR_NEG_Y)
    player:playBlockPlaceSound(itemid1, nx, ny, nz)
    ret = 0
  elseif dir ~= DIR_NEG_Y then
    player:placeBlock(itemid2, nx, ny, nz, face)
    player:playBlockPlaceSound(itemid2, nx, ny, nz)
    ret = 0
  end
  return true, ret
end

function EnderEye_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  player:createEnderEye()
  player:shortcutItemUsed()
  return true, 2
end

function Firework_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  if IsInHomeLandMap and IsInHomeLandMap() and not GetInst("HomeLandService"):UseItemByNotHomeLandFunc(player, itemid, 1) then
    return false, 2
  end
  if itemid == 12831 then
    player:createFirework(0, 999)
  elseif itemid == 12832 then
    player:createFirework(0, 4999)
  elseif itemid == 12833 then
    player:createFirework(2, 0)
  elseif itemid == 12834 then
    player:createFirework(1, 0)
  elseif itemid == 12835 then
    player:createFirework(3, 0)
  elseif itemid == 12830 then
    player:createFirework(4, 0)
  elseif itemid == 12828 then
    player:createFirework(5, 0)
  elseif itemid == 12827 then
    player:createFirework(5, 1)
  elseif itemid == 12750 then
    player:createFirework(6, 0)
  elseif itemid == 12781 then
    player:createFirework(7, 0)
  elseif itemid == 15528 then
    player:createFirework(8, 0)
  elseif itemid == 12751 then
    player:createFirework(9, 0)
  elseif itemid == 12752 then
    player:createFirework(10, 0)
  end
  player:shortcutItemUsed()
  return true, 2
end

function TPScroll_OnUse(player, world, x, y, z, dir)
  player:teleportHome()
  player:shortcutItemUsed()
  return true, 2
end

function MobEgg_OnUse_base(player, world, x, y, z, dir, monsterId)
  local itemDef = DefMgr:getItemDef(player:getCurToolID())
  if itemDef and itemDef.InvolvedID > 0 then
    monsterId = itemDef.InvolvedID
    print("MobEgg_OnUse", player:getCurToolID(), itemDef.InvolvedID, monsterId)
  end
  if DefMgr:getMonsterDef(monsterId) == nil then
    return false, 2, 0
  end
  local objId = 0
  local x1 = x * BLOCK_SIZE + BLOCK_SIZE / 2
  local y1 = y * BLOCK_SIZE + BLOCK_SIZE
  local z1 = z * BLOCK_SIZE + BLOCK_SIZE / 2
  local mob = world:getActorMgr():spawnMonster(x1, y1, z1, monsterId)
  if mob ~= nil then
    mob:setPersistance(true)
    player:shortcutItemUsed()
    objId = mob:getObjId()
    if mob:GetComponentByName("VacantComponent") then
      ActorComponentCallModule(mob, "VacantComponent", "setIsUseItemToChange", true)
    end
  end
  local NoviceTaskInterface = GetInst("NoviceTaskInterface")
  if NoviceTaskInterface and monsterId == 3401 then
    NoviceTaskInterface:SubmitTaskFinish(4016, 1)
  end
  return true, 2, objId
end

function MobEgg_OnUse(player, world, x, y, z, dir)
  local curtoolId = player:getCurToolID()
  local monsterId = g_EggToMonster[curtoolId]
  if monsterId == nil then
    if curtoolId == 13248 then
      monsterId = GetRandomVoidWildFoxId()
    else
      monsterId = curtoolId - 10000
    end
  end
  return MobEgg_OnUse_base(player, world, x, y, z, dir, monsterId)
end

function FlamenEgg_OnUse(player, world, x, y, z, dir)
  local randidx = math.random(1, #FlamenIds)
  local monsterId = FlamenIds[randidx]
  return MobEgg_OnUse_base(player, world, x, y, z, dir, monsterId)
end

function AquaticEgg_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  local x1 = x * BLOCK_SIZE + BLOCK_SIZE / 2
  local y1 = y * BLOCK_SIZE + BLOCK_SIZE
  local z1 = z * BLOCK_SIZE + BLOCK_SIZE / 2
  local mob = world:getActorMgr():spawnMonster(x1, y1 - 100, z1, itemid - 10000)
  if mob ~= nil then
    mob:setPersistance(true)
    player:shortcutItemUsed()
    if mob:GetComponentByName("VacantComponent") then
      ActorComponentCallModule(mob, "VacantComponent", "setIsUseItemToChange", true)
    end
  end
  if itemid == 13628 then
    SharkSpawnReport(2)
  end
  return true, 2
end

function FishItem_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  local x1 = x * BLOCK_SIZE + BLOCK_SIZE / 2
  local y1 = y * BLOCK_SIZE + BLOCK_SIZE
  local z1 = z * BLOCK_SIZE + BLOCK_SIZE / 2
  if world:getActorMgr():spawnMonster(x1, y1, z1, itemid - 10000) then
    player:shortcutItemUsed()
  end
  return true
end

function SnowBall_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  if IsInHomeLandMap and IsInHomeLandMap() and not GetInst("HomeLandService"):UseItemByNotHomeLandFunc(player, itemid, 1) then
    return false, 2
  end
  player:throwBall(itemid)
  player:shortcutItemUsed()
  return true, 2
end

function FireRocket_OnUse(player, world, x, y, z, dir)
  player:moveItemInner(player:getShortcutStartIndex() + player:getCurShortcut(), EQUIP_START_INDEX + 4, 1)
  if ActorComponentCallModule then
    ActorComponentCallModule(player, "SoundComponent", "playSound", "item.12822.launch", 1, 1)
  else
    player:playSound("item.12822.launch", 1, 1)
  end
  return true, 2
end

function Moss_OnUse(player, world, x, y, z, dir)
  local toolId = player:getCurToolID()
  local ret = false
  local blockId = world:getBlockID(x, y, z)
  local placedir = player:getCurPlaceDir()
  local blockdata = world:getBlockData(x, y, z)
  if blockId == 397 then
    world:setBlockAll(x, y, z, 262, blockdata)
    player:playBlockPlaceSound(toolId, x, y, z)
    player:shortcutItemUsed()
    return true, 0
  elseif blockId == 262 then
    local level = bit.band(blockdata, 8)
    if level == 0 then
      world:setBlockData(x, y, z, bit.bor(blockdata, 8))
      player:playBlockPlaceSound(toolId, x, y, z)
      player:shortcutItemUsed()
    end
    return true, 0
  end
  return ret, 1
end

function Gun_OnUse(player, world, x, y, z, dir)
  player:throwBall(0)
  return true
end

function BattleHorn_OnUse(player, world, x, y, z, dir)
  player:battleHornVillager()
  if ActorComponentCallModule then
    ActorComponentCallModule(player, "SoundComponent", "playSound", "item.12711.battlehorn", 1, 1)
  else
    player:playSound("item.12711.battlehorn", 1, 1)
  end
  return true
end

function Horn_OnUse(player, world, x, y, z, dir)
  local mobnum = player:selectAllCacheMobsNum(3401, 0, 1600)
  if mobnum == 0 then
    if ActorComponentCallModule then
      ActorComponentCallModule(player, "SoundComponent", "playSound", "misc.horn", 1, 1)
    else
      player:playSound("misc.horn", 1, 1)
    end
    return true, 2
  end
  if 64 < mobnum then
    mobnum = 64
  end
  for t = 0, mobnum - 1 do
    local mob = player:getCacheMob(t)
    mob:tryMoveToXYZ(x, y, z, 2)
  end
  if ActorComponentCallModule then
    ActorComponentCallModule(player, "SoundComponent", "playSound", "misc.horn", 1, 1)
  else
    player:playSound("misc.horn", 1, 1)
  end
  player:shortcutItemUsed()
  return true, 2
end

function AccountItem_OnUse(player, world, x, y, z, dir)
  local grid_index = player:getCurShortcut() + player:getShortcutStartIndex()
  local itemid = player:getCurToolID()
  AccountItemUse(grid_index, itemid, player)
  return true, 2
end

function Paper_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  if itemid == ITEM_LETTERS and player:isPlayerControl() then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/adventure"
    })
    GetInst("MiniUIManager"):OpenUI("lettersFramePage", "miniui/miniworld/adventure/", "lettersFramePageAutoGen", {})
    LettersFrame_OnShow()
  end
  return true, 2
end

function Book_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  if itemid == ITEM_BOOK and player:isPlayerControl() then
    print("Book_OnUse2", itemid)
    getglobal("BookFrame"):Show()
  end
  return true, 2
end

function BigShafa_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true, 1
  end
  local blockid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 1
  end
  local placedir = player:getCurPlaceDir()
  local nx2, ny2, nz2 = RightOnPlaceDir(nx, ny, nz, placedir)
  if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, player) then
    return true, 1
  end
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  world:setBlockAll(nx2, ny2, nz2, blockid, placedir + 4)
  player:playBlockPlaceSound(828, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function MusicPu_OnUse(player, world, x, y, z, dir)
  if not ResourceCenterMidiEntryIsOpen() then
    ShowGameTips(GetS(120101))
    return true, 2
  end
  local itemid = player:getCurToolID()
  local grid_index = player:getCurShortcut() + player:getShortcutStartIndex()
  local userdata = ClientBackpack:getGridUserdataStr(grid_index)
  local tab = JSON:decode(userdata)
  if itemid == ITEM_MUSIC_PU and player:isPlayerControl() then
    GetInst("ResourceService"):ReqAddOtherRes(tab.ori_uin, tab.ori_id, function(data)
      if data.ret == 0 then
        g_MusicItemLogical:useMusicYuePu(itemid, grid_index, 1)
        local str = string.format(GetS(130033), tab.yqname or GetS(4896))
        ShowGameTips(str)
      elseif data.msg == "error_same_res_md5" then
        ShowGameTips(GetS(130030))
      else
        ShowGameTips(data.msg)
      end
    end)
  end
  return true, 2
end

function Instruction_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  if itemid == ITEM_INSTRUCTION and player:isPlayerControl() then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/common_comp",
      "miniui/miniworld/adventure",
      "miniui/miniworld/MessageBox"
    })
    GetInst("MiniUIManager"):OpenUI("signalParserFrame", "miniui/miniworld/adventure", "signalParserFrameAutoGen", {ge})
  end
  return true, 2
end

function MapEdit_OnUse(player, world, x, y, z, dir)
  if WorldMgr and (WorldMgr:isGameMakerRunMode() or WorldMgr:isCreateRunMode()) then
    return false, 2
  end
  if GetRecordPkgManager():isRecordPlaying() then
    return true, 2
  end
  local itemid = player:getCurToolID()
  if itemid == ITEM_MAPEDIT and player:isPlayerControl() then
    local isPlayerCtrlExist = MapEditManager:IsPlayerCtrlExist()
    if isPlayerCtrlExist then
      local uin = AccountManager:getUin()
      if not PermitsCallModuleScript("canPermit", uin, itemid, CS_PERMIT_PLACE_BLOCK) then
        if PermitsCallModuleScript("isHost", uin) then
          notifyAuthorityGameInfo2Player(uin, PLAYER_NOTIFYINFO_TIPS, 9725, CS_PERMIT_PLACE_BLOCK)
        else
          notifyAuthorityGameInfo2Player(uin, PLAYER_NOTIFYINFO_TIPS, 9720, CS_PERMIT_PLACE_BLOCK)
        end
        return false, 2
      end
      local isStartMapEdit = MapEditManager:GetIsStartEdit()
      if not isStartMapEdit then
        local param = {disableOperateUI = true}
        if not GetInst("MiniUIManager"):IsShown("MapEditAutoGen") then
          GetInst("MiniUIManager"):AddPackage({
            "miniui/miniworld/ugc_mapEdit"
          })
          GetInst("MiniUIManager"):OpenUI("MapEditMainFrame", "miniui/miniworld/ugc_mapEdit", "MapEditAutoGen", param)
        end
        standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_terraineditor")
      else
        MapEditManager:ExcuteCmdWithRBClicked()
        if GetInst("MiniUIManager"):GetCtrl("MapEdit") then
          GetInst("MiniUIManager"):GetCtrl("MapEdit"):MapEditUseStatistics()
        end
      end
    end
  end
  return true, 2
end

function CustomCamera_OnUse(player, world, x, y, z, dir)
  if AccountManager:getMultiPlayer() == 0 then
    CameraFrameShow()
  end
  return true, 2
end

function Item_AutoUse(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir)
  local itemid = grid:getItemID()
  local x = world:coordDivBlock(posX)
  local y = world:coordDivBlock(posY)
  local z = world:coordDivBlock(posZ)
  if itemid == ITEM_BOAT then
    return Boat_AutoUse(world, x, y, z, dir, itemid)
  elseif itemid == ITEM_TRAINCAR or itemid == ITEM_TRAINCAR_HEAD then
    return TrainCar_AutoUse(world, x, y, z, dirX, dirY, dirZ, itemid)
  elseif itemid == 13808 then
    return RiverLantern_AutoUse(world, x, y, z, dir, itemid)
  elseif itemid == ITEM_BUCKET_WATER or itemid == ITEM_BUCKET_LAVA then
    return Bucket_AutoUse(world, x, y, z, dir, grid)
  end
  return 0
end

function CrabEgg_OnUse(player, world, x, y, z, dir)
  local curtoolId = player:getCurToolID()
  local monsterId = g_EggToMonster[curtoolId]
  if monsterId == nil then
    monsterId = curtoolId - 10000
  end
  return MobEgg_OnUse_base(player, world, x, y, z, dir, monsterId)
end

function F3623_Init(mob)
  if math.random(1, 10) == 1 then
    tolua.cast(mob, "ActorHippocampus"):setIsMother(true)
    tolua.cast(mob, "ActorHippocampus"):refreshModel()
  end
end

function HippocampusEgg_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  local x1 = x * BLOCK_SIZE + BLOCK_SIZE / 2
  local y1 = y * BLOCK_SIZE + BLOCK_SIZE
  local z1 = z * BLOCK_SIZE + BLOCK_SIZE / 2
  local mob = world:getActorMgr():spawnMonster(x1, y1 - 100, z1, itemid - 10000)
  if mob ~= nil then
    mob:setPersistance(true)
    player:shortcutItemUsed()
  end
  return true, 2
end

function MobEgg_AutoUse_base(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow, monsterId, mob_check)
  local itemid = grid:getItemID()
  local itemDef = DefMgr:getItemDef(itemid)
  if itemid == 13248 then
    monsterId = GetRandomVoidWildFoxId()
  elseif itemDef and itemDef.InvolvedID > 0 then
    monsterId = itemDef.InvolvedID
  end
  if DefMgr:getMonsterDef(monsterId) == nil then
    return
  end
  if nil == mob_check then
    mob_check = true
  end
  local mob = world:getActorMgr():spawnMonster(posX, posY, posZ, monsterId, -1, 0, "", mob_check)
  if mob ~= nil then
    mob:setPersistance(true)
    if mob:GetComponentByName("VacantComponent") then
      ActorComponentCallModule(mob, "VacantComponent", "setIsUseItemToChange", true)
    end
    return 1
  end
  return -1
end

function MobEgg_AutoUse(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow, durable, speedRate, mob_check)
  local itemid = grid:getItemID()
  local monsterId = itemid - 10000
  return MobEgg_AutoUse_base(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow, monsterId, mob_check)
end

function FlamenEgg_AutoUse(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow)
  local randidx = math.random(1, #FlamenIds)
  local monsterId = FlamenIds[randidx]
  return MobEgg_AutoUse_base(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow, monsterId)
end

function ShootArrow_Auto(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow)
  world:shootArrowAuto(posX, posY, posZ, dirX, dirY, dirZ, shooterObjIdHigh, shooterObjIdLow)
  return 1
end

function ShootProjectile_Auto(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow, durable, speedRate, mob_check)
  local itemid = grid:getItemID()
  if nil == durable then
    durable = -1
  end
  if nil == speedRate then
    speedRate = 1
  end
  world:shootProjectileAuto(itemid, posX, posY, posZ, dirX, dirY, dirZ, shooterObjIdHigh, shooterObjIdLow, durable, speedRate)
  return 1
end

function ShootProjectileDurable_Auto(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow, durable)
  local itemid = grid:getItemID()
  world:shootProjectileAuto(itemid, posX, posY, posZ, dirX, dirY, dirZ, shooterObjIdHigh, shooterObjIdLow, durable)
  return 1
end

function ShootImpulse_Auto(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow)
  local itemid = grid:getItemID()
  world:shootImpulseAuto(itemid, posX, posY, posZ, dirX, dirY, dirZ, shooterObjIdHigh, shooterObjIdLow)
  return 1
end

function ThrowItem_Auto(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow)
  local itemid = grid:getItemID()
  world:throwItemAuto(itemid, posX, posY, posZ, dirX, dirY, dirZ, shooterObjIdHigh, shooterObjIdLow)
  return 1
end

function Firework_Create(world, grid, posX, posY, posZ, dirX, dirY, dirZ, dir, shooterObjIdHigh, shooterObjIdLow)
  local fireType, fireData, result
  local itemid = grid:getItemID()
  if itemid == 12829 then
    return 0
  else
    result = 1
    if itemid == 12831 then
      fireType = 0
      fireData = 999
    elseif itemid == 12832 then
      fireType = 0
      fireData = 4999
    elseif itemid == 12833 then
      fireType = 2
      fireData = 0
    elseif itemid == 12834 then
      fireType = 1
      fireData = 0
    elseif itemid == 12830 then
      fireType = 4
      fireData = 0
    elseif itemid == 12828 then
      fireType = 5
      fireData = 0
    elseif itemid == 12835 then
      fireType = 3
      fireData = 0
    elseif itemid == 12750 then
      fireType = 6
      fireData = 0
    elseif itemid == 12781 then
      fireType = 7
      fireData = 0
    elseif itemid == 15528 then
      fireType = 8
      fireData = 0
    end
  end
  world:createActorFirework(posX, posY, posZ, dirX, dirY, dirZ, fireType, fireData)
  return result
end

function Rocket_OnUse(player, world, x, y, z, dir)
  local dx, dy, dz = player:getFaceDir(0, 0, 0)
  local rocket = ActorRocket:create(world, x * 100 + 50, y * 100 + 100, z * 100 + 50, dx, dy, dz)
  player:shortcutItemUsed()
  if rocket then
    if ActorComponentCallModule then
      ActorComponentCallModule(rocket, "EffectComponent", "playBodyEffectByName", "acchorse", true)
      ActorComponentCallModule(rocket, "SoundComponent", "playSound", "ent.3803.drop", 1, 1)
    else
      rocket:playBodyEffectByName("acchorse", true)
      rocket:playSound("ent.3803.drop", 1, 1)
    end
  end
  return true, 2
end

function MagicWand_OnUse(player, world, x, y, z, dir)
  local index = player:getCurShortcut() + player:getShortcutStartIndex()
  if not WorldMgr:isGodMode() then
    ReplaceGridItem(player, index, ITEM_SMALL_GLASS_BOTTLE)
  end
  return player:useMagicWand(), 2
end

function Vehicle_OnUse(player, world, x, y, z, dir)
  if VehicleMgr then
    VehicleMgr:createVehicleWithItem(player, x, y, z, dir, player:getCurShortcut() + player:getShortcutStartIndex())
  end
  return true, 2
end

function CurItemStatistics(itemid, playerid)
  if itemid == ITEM_VEHICLE_LINK_TOOL then
    local gameType = AccountManager:getMultiPlayer() > 0 and "multi" or "single"
    local ownMap = "0"
    local worldDesc = AccountManager:getCurWorldDesc()
    if (AccountManager:getMultiPlayer() == 0 or IsRoomOwner()) and worldDesc and worldDesc.realowneruin == AccountManager:getUin() then
      ownMap = "1"
    end
    local staTime = getkv("last_use_VehicleLinkTool_timeStatistics") or 0
    local nowTime = os.date("%d", AccountManager:getSvrTime())
    if nowTime ~= staTime then
      setkv("last_use_VehicleLinkTool_timeStatistics", nowTime)
    end
  end
end

function CustomModelPackingTool_OnUse(player, world, x, y, z, dir)
  Log("CustomModelPackingTool_OnUse ======================================")
  if WorldMgr and not WorldMgr:isGodMode() then
    ShowGameTips(GetS(16016))
    return false, 2
  end
  local itemid = player:getCurToolID()
  if itemid == ITEM_CUSTOMMODELPACKING_TOOL and player:isPlayerControl() then
    if not CustomModelPacking:isStartPacking() then
      local param = {disableOperateUI = true}
      if GetInst("MiniUIManager"):GetCtrl("PackingCM") then
        local ctrl = GetInst("MiniUIManager"):GetCtrl("PackingCM")
        ctrl:OnShow()
      else
        GetInst("MiniUIManager"):OpenUI("packingCM", "miniui/miniworld/ugc_packingCM", "PackingCMAutoGen", {disableOperateUI = true})
      end
      standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_miniaturecombine")
    else
      CustomModelPacking:excuteCmdWithRBClicked()
    end
  end
  return true, 2
end

function ItemPlace_OnBlock(itemId)
  Log("===========ItemPlace_OnBlock=======:" .. itemId)
  if itemId == ITEM_BLOCKMODELCRAFT then
    standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_modelbench")
  elseif itemId == ITEM_ITEMMODELCRAFT then
    standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_itembench")
  elseif itemId == ITEM_CUSTOMMODELMAKER then
    standReportEvent("2001", "MINI_MINEMAP_GAME_1", "", "develop_custombench")
  end
end

function VillageTotem_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return false, 1
  end
  local totemid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, totemid)
  local sx, sy, sz = NeighborBlock(nx, ny, nz, dir)
  if not world:canPlaceBlockAt(nx, ny, nz, totemid, player) then
    return false, 1
  end
  local updata = player:getCurPlaceDir()
  world:setBlockAll(nx, ny + 2, nz, totemid, updata + 8)
  world:setBlockAll(nx, ny + 1, nz, totemid, updata + 4)
  world:setBlockAll(nx, ny, nz, totemid, updata)
  player:playBlockPlaceSound(totemid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function VillageTotem_OnCreate(world, blockid, x, y, z, dir)
  local updata = dir
  world:setBlockAll(x, y + 2, z, blockid, updata + 8)
  world:setBlockAll(x, y + 1, z, blockid, updata + 4)
  world:setBlockAll(x, y, z, blockid, updata)
  return true
end

function VillagerFlag_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return false, 1
  end
  local totemid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, totemid)
  local id = world:getBlockID(x, y, z)
  if id == 115 then
    world:setBlockAll(x, y, z, 0, 0)
    ny = ny - 1
  end
  if not world:canPlaceBlockAt(nx, ny, nz, totemid, player) then
    return false, 1
  end
  local updata = player:getCurPlaceDir()
  world:setBlockAll(nx, ny + 1, nz, totemid, updata + 4)
  world:setBlockAll(nx, ny, nz, totemid, updata)
  player:playBlockPlaceSound(totemid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function VillagerFlag_OnCreate(world, blockid, x, y, z, dir)
  local updata = dir
  world:setBlockAll(x, y + 1, z, blockid, updata + 4)
  world:setBlockAll(x, y, z, blockid, updata)
  return true
end

function SetTwoBlockSizeData(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true, 1
  end
  local blockid = player:getCurToolID()
  nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 1
  end
  placedir = player:getCurPlaceDir()
  if DIR_POS_Y == placedir or DIR_NEG_Y == placedir then
    local eee = 1
  end
  nx2, ny2, nz2 = RightOnPlaceDir(nx, ny, nz, placedir)
  if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, player) then
    return true, 1
  end
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  world:setBlockAll(nx2, ny2, nz2, blockid, placedir + 4)
  player:playBlockPlaceSound(blockid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function SetTwoBlockSizeDataInWall(player, world, x, y, z, dir)
  if dir == DIR_POS_Y or dir == DIR_NEG_Y then
    return true, 1
  end
  local blockid = player:getCurToolID()
  nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 1
  end
  placedir = player:getCurPlaceDir()
  nx2, ny2, nz2 = RightOnPlaceDir(nx, ny, nz, placedir)
  if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, player) then
    return true, 1
  end
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  world:setBlockAll(nx2, ny2, nz2, blockid, placedir + 4)
  player:playBlockPlaceSound(blockid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function SetFourBlockSizeDataSquareInWall(player, world, x, y, z, dir)
  if dir == DIR_POS_Y or dir == DIR_NEG_Y then
    return true, 1
  end
  local blockid = player:getCurToolID()
  nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 1
  end
  if not world:canPlaceBlockAt(nx, ny + 1, nz, blockid, player) then
    return true, 1
  end
  placedir = player:getCurPlaceDir()
  nx2, ny2, nz2 = RightOnPlaceDir(nx, ny, nz, placedir)
  if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, player) then
    return true, 1
  end
  if not world:canPlaceBlockAt(nx2, ny2 + 1, nz2, blockid, player) then
    return true, 1
  end
  world:setBlockAll(nx2, ny2 + 1, nz2, blockid, placedir + 12)
  world:setBlockAll(nx, ny + 1, nz, blockid, placedir + 8)
  world:setBlockAll(nx2, ny2, nz2, blockid, placedir + 4)
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  player:playBlockPlaceSound(blockid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function SetBlockUpAndDown(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true, 1
  end
  local windowid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, windowid)
  if not world:canPlaceBlockAt(nx, ny, nz, windowid, player) then
    return true, 1
  end
  local placedir = player:getCurPlaceDir()
  world:setBlockAll(nx, ny + 1, nz, windowid, placedir + 4)
  world:setBlockAll(nx, ny, nz, windowid, placedir)
  player:playBlockPlaceSound(windowid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function SetBlockUpAndDown2(player, world, x, y, z, dir)
  local windowid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, windowid)
  local placedir = player:getCurPlaceDir()
  if not world:canPlaceBlockAt(nx, ny, nz, windowid, player) then
    return true, 1
  end
  if not world:canPlaceBlockAt(nx, ny + 1, nz, windowid, player) and not world:canPlaceBlockAt(nx, ny - 1, nz, windowid, player) then
    return true, 1
  end
  if world:canPlaceBlockAt(nx, ny + 1, nz, windowid, player) then
    world:setBlockAll(nx, ny, nz, windowid, placedir)
    world:setBlockAll(nx, ny + 1, nz, windowid, placedir + 4)
  else
    world:setBlockAll(nx, ny - 1, nz, 1378, placedir + 4)
    world:setBlockAll(nx, ny, nz, 1378, placedir)
  end
  player:playBlockPlaceSound(windowid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function SetFourBlockSizeRectangle(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true, 1
  end
  local blockid = player:getCurToolID()
  nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 1
  end
  placedir = player:getCurPlaceDir()
  if DIR_POS_Y == placedir or DIR_NEG_Y == placedir then
    placedir = DIR_POS_X
  end
  nx2, ny2, nz2 = RightOnPlaceDir(nx, ny, nz, placedir)
  if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, player) then
    return true, 1
  end
  if not world:canPlaceBlockAt(nx2, ny2 + 1, nz2, blockid, player) or not world:canPlaceBlockAt(nx, ny + 1, nz, blockid, player) then
    return true, 1
  end
  if blockid == 1234 and (not world:canPlaceBlockAt(nx2, ny2 + 2, nz2, blockid, player) or not world:canPlaceBlockAt(nx, ny + 2, nz, blockid, player)) then
    return true, 1
  end
  world:setBlockAll(nx, ny, nz, blockid, placedir + 8)
  world:setBlockAll(nx2, ny2, nz2, blockid, placedir + 8 + 4)
  world:setBlockAll(nx2, ny2 + 1, nz2, blockid, placedir + 4)
  world:setBlockAll(nx, ny + 1, nz, blockid, placedir)
  if blockid == 1234 then
    world:setBlockAll(nx2, ny2 + 2, nz2, blockid, placedir + 4)
    world:setBlockAll(nx, ny + 2, nz, blockid, placedir)
  end
  player:playBlockPlaceSound(blockid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function SetFourBlockSizeRectangle_OnCreate(world, blockid, x, y, z, placedir)
  local nx, ny, nz = PlaceBlockOnUse(nil, world, x, y, z, placedir, blockid)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, nil) then
    return false
  end
  if DIR_POS_Y == placedir or DIR_NEG_Y == placedir then
    placedir = DIR_POS_X
  end
  local nx2, ny2, nz2 = RightOnPlaceDir(nx, ny, nz, placedir)
  if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, nil) then
    return false
  end
  if not world:canPlaceBlockAt(nx2, ny2 + 1, nz2, blockid, nil) or not world:canPlaceBlockAt(nx, ny + 1, nz, blockid, nil) then
    return false
  end
  if blockid == 1234 and (not world:canPlaceBlockAt(nx2, ny2 + 2, nz2, blockid, nil) or not world:canPlaceBlockAt(nx, ny + 2, nz, blockid, nil)) then
    return false
  end
  world:setBlockAll(nx, ny, nz, blockid, placedir + 8)
  world:setBlockAll(nx2, ny2, nz2, blockid, placedir + 8 + 4)
  world:setBlockAll(nx2, ny2 + 1, nz2, blockid, placedir + 4)
  world:setBlockAll(nx, ny + 1, nz, blockid, placedir)
  if blockid == 1234 then
    world:setBlockAll(nx2, ny2 + 2, nz2, blockid, placedir + 4)
    world:setBlockAll(nx, ny + 2, nz, blockid, placedir)
  end
  return true
end

function SetLong3Width2Height1BlockSize(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true, 1
  end
  local blockid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 1
  end
  placedir = player:getCurPlaceDir()
  local nx2, ny2, nz2 = RightOnPlaceDir(nx, ny, nz, placedir)
  if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, player) then
    return true, 1
  end
  local wx1, wy1, wz1 = NeighborBlock(nx, ny, nz, ReverseDirection(placedir))
  if not world:canPlaceBlockAt(wx1, wy1, wz1, blockid, player) then
    return true, 1
  end
  local wx2, wy2, wz2 = NeighborBlock(nx2, ny2, nz2, ReverseDirection(placedir))
  if not world:canPlaceBlockAt(wx2, wy2, wz2, blockid, player) then
    return true, 1
  end
  local wx3, wy3, wz3 = NeighborBlock(wx1, wy1, wz1, ReverseDirection(placedir))
  if not world:canPlaceBlockAt(wx3, wy3, wz3, blockid, player) then
    return true, 1
  end
  local wx4, wy4, wz4 = NeighborBlock(wx2, wy2, wz2, ReverseDirection(placedir))
  if not world:canPlaceBlockAt(wx4, wy4, wz4, blockid, player) then
    return true, 1
  end
  print("place dir ", placedir)
  world:setBlockAll(nx, ny, nz, blockid, 1)
  world:setBlockAll(nx2, ny2, nz2, blockid, 2)
  world:setBlockAll(wx1, wy1, wz1, blockid, 3)
  world:setBlockAll(wx2, wy2, wz2, blockid, 4)
  world:setBlockAll(wx3, wy3, wz3, blockid, 5)
  world:setBlockAll(wx4, wy4, wz4, blockid, 6)
  player:playBlockPlaceSound(blockid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function SetLong2Width1Height1BlockSize(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true, 1
  end
  local blockid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 1
  end
  placedir = player:getCurPlaceDir()
  local wx1, wy1, wz1 = NeighborBlock(nx, ny, nz, ReverseDirection(placedir))
  if not world:canPlaceBlockAt(wx1, wy1, wz1, blockid, player) then
    return true, 1
  end
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  world:setBlockAll(wx1, wy1, wz1, blockid, placedir + 4)
  player:playBlockPlaceSound(blockid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function SetLong3Width1Height2BlockSize(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true, 0
  end
  local blockid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 0
  end
  placedir = player:getCurPlaceDir()
  local nx2, ny2, nz2 = RightOnPlaceDir(nx, ny, nz, placedir)
  if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, player) then
    return true, 0
  end
  local nx3, ny3, nz3 = RightOnPlaceDir(nx2, ny2, nz2, placedir)
  if not world:canPlaceBlockAt(nx3, ny3, nz3, blockid, player) then
    return true, 0
  end
  local wx1, wy1, wz1 = NeighborBlock(nx, ny, nz, dir)
  if not world:canPlaceBlockAt(wx1, wy1, wz1, blockid, player) then
    return true, 0
  end
  local wx2, wy2, wz2 = NeighborBlock(nx2, ny2, nz2, dir)
  if not world:canPlaceBlockAt(wx2, wy2, wz2, blockid, player) then
    return true, 0
  end
  local wx3, wy3, wz3 = NeighborBlock(nx3, ny3, nz3, dir)
  if not world:canPlaceBlockAt(wx3, wy3, wz3, blockid, player) then
    return true, 0
  end
  world:setBlockAll(wx1, wy1, wz1, blockid, placedir)
  world:setBlockAll(wx2, wy2, wz2, blockid, placedir)
  world:setBlockAll(wx3, wy3, wz3, blockid, placedir)
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  world:setBlockAll(nx2, ny2, nz2, blockid, placedir)
  world:setBlockAll(nx3, ny3, nz3, blockid, placedir)
  player:playBlockPlaceSound(blockid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function BlockHuaXiaoLou_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true
  end
  local placedir = player:getCurPlaceDir()
  local blockid = player:getCurToolID()
  local nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 0
  end
  local nx2, ny2, nz2 = NeighborBlock(nx, ny, nz, ReverseDirection(placedir))
  if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, player) then
    return true, 0
  end
  local nx3, ny3, nz3 = NeighborBlock(nx2, ny2, nz2, dir)
  if not world:canPlaceBlockAt(nx3, ny3, nz3, blockid, player) then
    return true, 0
  end
  world:setBlockAll(nx, ny, nz, blockid, placedir + 4 + 8)
  world:setBlockAll(nx2, ny2, nz2, blockid, placedir + 8)
  world:setBlockAll(nx3, ny3, nz3, blockid, placedir)
  player:playBlockPlaceSound(blockid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function HalfCabinet_OnUse(player, world, x, y, z, dir)
  local ret = false
  slabid = player:getCurToolID()
  local placedir = player:getCurPlaceDir()
  if world:getBlockID(x, y, z) == slabid then
    blockdata = world:getBlockData(x, y, z)
    local modelID = math.floor(blockdata / 4)
    if dir == DIR_POS_Y and modelID == 0 or dir == DIR_NEG_Y and modelID == 1 then
      world:setBlockData(x, y, z, placedir + 8)
      player:playBlockPlaceSound(slabid, x, y, z)
      player:shortcutItemUsed()
      return true, 0
    end
  end
  nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, slabid)
  curid = world:getBlockID(nx, ny, nz)
  if curid == slabid then
    blockdata = world:getBlockData(nx, ny, nz)
    local modelID = math.floor(blockdata / 4)
    if modelID == 0 or modelID == 1 then
      world:setBlockData(nx, ny, nz, placedir + 8)
      player:playBlockPlaceSound(slabid, nx, ny, nz)
      player:shortcutItemUsed()
      return true, 0
    end
  end
  return ret, 1
end

function PetEgg_OnUse(player, world, x, y, z, dir)
  if IsMyHomeMap and IsMyHomeMap() then
    local function callback(ret, userdata)
      if ret and ret.data then
        local functionIdCfgEnum = GetInst("HomeLandConfig").define.functionIdCfg
        
        for _, v in pairs(ret.data or {}) do
          if v.ret == 0 then
            local findGetPet = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(userdata.itemId, functionIdCfgEnum.GetPet)
            if findGetPet then
              player:shortcutItemUsed()
              if v.data and v.data.petData and next(v.data.petData) then
                local petName = ""
                local petDef = DefMgr:getPetDef(v.data.petData.pet_id, v.data.petData.pet_state, v.data.petData.pet_quality)
                if petDef then
                  local monsterDef = DefMgr:getMonsterDef(petDef.MonsterID)
                  if monsterDef then
                    petName = v.data.petData.examine_state and v.data.petData.pet_name or monsterDef.Name
                    HomelandCallModuleScript("HomelandPetModule", "spawnPet", monsterDef.ID, v.data.petData.pet_server_id, petName, false, petDef.PetID, petDef.Stage, petDef.PetQuality, x, y + 1, z)
                    HomelandCallModuleScript("HomelandPetModule", "updateHomelandPetData", v.data.petData.pet_server_id, petName, monsterDef.ID, petDef.PetID, petDef.Stage, petDef.PetQuality, x, y + 1, z, false)
                    HomelandCallModuleScript("HomelandCommonModule", "saveHomeLandFBS")
                  end
                end
                ShowGameTipsWithoutFilter(GetS(41490, petName))
              end
            end
          end
        end
      end
    end
    
    local itemId = player:getCurToolID()
    local iteminfo = GetInst("HomeLandDataManager"):GetBackpackItemData(itemId)
    local sid = 0
    if iteminfo and 0 < #iteminfo then
      sid = iteminfo[1].goods_id
      resetLogIdAndSceneId()
      GetInst("HomeLandService"):ReqUsePlayingItem(itemId, sid, 1, callback)
    end
  end
  return true, 2
end

function Homeland_TeaTable_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true, 1
  end
  local blockid = player:getCurToolID()
  nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 1
  end
  placedir = player:getCurPlaceDir()
  nx2, ny2, nz2 = RightOnPlaceDir(nx, ny, nz, placedir)
  if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, player) then
    return true, 1
  end
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  world:setBlockAll(nx2, ny2, nz2, blockid, placedir + 4)
  player:playBlockPlaceSound(blockid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function HomelandSculpture_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return true, 1
  end
  local blockid = player:getCurToolID()
  nx, ny, nz = PlaceBlockOnUse(player, world, x, y, z, dir, blockid)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 1
  end
  if not world:canPlaceBlockAt(nx, ny + 1, nz, blockid, player) then
    return true, 1
  end
  placedir = player:getCurPlaceDir()
  if blockid == 1748 then
    nx2, ny2, nz2 = RightOnPlaceDir(nx, ny, nz, placedir)
    if not world:canPlaceBlockAt(nx2, ny2, nz2, blockid, player) then
      return true, 1
    end
    if not world:canPlaceBlockAt(nx2, ny2 + 1, nz2, blockid, player) then
      return true, 1
    end
    world:setBlockAll(nx2, ny2 + 1, nz2, blockid, placedir + 12)
    world:setBlockAll(nx2, ny2, nz2, blockid, placedir + 4)
  end
  world:setBlockAll(nx, ny + 1, nz, blockid, placedir + 8)
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  player:playBlockPlaceSound(blockid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

local hammerTool2Block = {
  [11613] = 781,
  [11614] = 782,
  [11615] = 783,
  [11616] = 784
}

function Hammer_OnUse(player, world, x, y, z, dir)
  if dir == DIR_NEG_Y then
    return true, 1
  end
  local toolid = player:getCurToolID()
  local blockid = hammerTool2Block[toolid]
  if not blockid then
    return true, 1
  end
  local nx, ny, nz = NeighborBlock(x, y, z, dir)
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return true, 1
  end
  local placedir = player:getCurPlaceDir()
  if placedir < DIR_NEG_X or placedir > DIR_POS_Z then
    placedir = DIR_NEG_X
  end
  if dir ~= DIR_POS_Y then
    placedir = placedir + 4
  end
  world:setBlockAll(nx, ny, nz, blockid, placedir)
  player:playBlockPlaceSound(blockid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

local hammer2sound = {
  [11613] = {
    [100] = "music.instrument.C2_1",
    [104] = "music.instrument.C2_2",
    [106] = "music.instrument.C2_3",
    [123] = "music.instrument.C2_4",
    [114] = "music.instrument.C2_5",
    [124] = "music.instrument.C2_6",
    [116] = "music.instrument.C2_7",
    default = "music.note.drum8"
  },
  [11614] = {
    [100] = "music.instrument.C3_1",
    [104] = "music.instrument.C3_2",
    [106] = "music.instrument.C3_3",
    [123] = "music.instrument.C3_4",
    [114] = "music.instrument.C3_5",
    [124] = "music.instrument.C3_6",
    [116] = "music.instrument.C3_7",
    default = "music.note.drum8"
  },
  [11615] = {
    [100] = "music.instrument.C4_1",
    [104] = "music.instrument.C4_2",
    [106] = "music.instrument.C4_3",
    [123] = "music.instrument.C4_4",
    [114] = "music.instrument.C4_5",
    [124] = "music.instrument.C4_6",
    [116] = "music.instrument.C4_7",
    default = "music.note.drum8"
  },
  [11616] = {
    [100] = "music.instrument.C5_1",
    [104] = "music.instrument.C5_2",
    [106] = "music.instrument.C5_3",
    [123] = "music.instrument.C5_4",
    [114] = "music.instrument.C5_5",
    [124] = "music.instrument.C5_6",
    [116] = "music.instrument.C5_7",
    default = "music.note.drum8"
  }
}

function Hammer_OnClickBlock(player, itemid, blockid, x, y, z)
  if not (itemid and blockid) or not hammer2sound[itemid] then
    return
  end
  local soundPath = hammer2sound[itemid][blockid] or hammer2sound[itemid].default
  if ActorComponentCallModule then
    ActorComponentCallModule(player, "SoundComponent", "playSound", soundPath, 1, 1)
  else
    player:playSound(soundPath, 1, 1)
  end
end

function Holographic_OnUse(player, world, x, y, z, dir)
  local itemID = player:getCurToolID()
  if itemID == 12011 then
    GetInst("UIManager"):Open("HolographicCartoon")
  else
    return false
  end
  return true
end

function SanJiaoMen_OnUse(player, world, x, y, z, dir)
  if not CurMainPlayer or not player then
    return false
  end
  if CurMainPlayer:getObjId() ~= player:getObjId() then
    return false
  end
  local srcStarStationID = 0
  local destMapID = world and world:getCurMapID() or 0
  local destStarStationList = GetInst("StarStationManager"):GetDestStarStationTransferList(srcStarStationID, destMapID)
  local list = {}
  for index, station in ipairs(destStarStationList) do
    if 0 < station.starStationID then
      table.insert(list, station)
    end
  end
  if #list == 0 then
    ShowGameTips(GetS(21497), 3)
    return false
  end
  local param = {
    destMapID = destMapID,
    srcStarStationID = srcStarStationID,
    destStarStationList = list,
    isSanjiaomen = true
  }
  GetInst("StarStationManager"):openStarStationView(2, param)
  return false
end

local balalaSkinBuffID = {
  [12301] = 98,
  [12302] = 98,
  [12303] = 98,
  [12304] = 98,
  [12305] = 98,
  [12306] = 98,
  [12307] = 98
}
local balalaSkinBuffLevel = {
  [12301] = 2,
  [12302] = 3,
  [12303] = 4,
  [12304] = 5,
  [12305] = 6,
  [12306] = 7,
  [12307] = 8
}
local buffIDNoSkin = {
  [12301] = 98,
  [12302] = 98,
  [12303] = 98,
  [12304] = 98,
  [12305] = 98,
  [12306] = 98,
  [12307] = 98
}
local buffIDDress = {
  [12301] = 98,
  [12302] = 98,
  [12303] = 98,
  [12304] = 98,
  [12305] = 98,
  [12306] = 98,
  [12307] = 98
}
local balalaSkinId = {
  [12301] = 141,
  [12302] = 143,
  [12303] = 144,
  [12304] = 145,
  [12305] = 156,
  [12306] = 155,
  [12307] = 154
}
local isBalalaSkinID = {
  [141] = 1,
  [143] = 1,
  [144] = 1,
  [145] = 1,
  [156] = 1,
  [155] = 1,
  [154] = 1
}
local balalaTipStr = {
  [12301] = 40806,
  [12302] = 40807,
  [12303] = 40808,
  [12304] = 40809,
  [12305] = 40810,
  [12306] = 40811,
  [12307] = 40812
}
local PLAYER_NOTIFYINFO_TIPS = 1
local soundPath = {
  [12301] = "buff.buff_balala_xiaolan",
  [12302] = "buff.buff_balala_meiqi",
  [12303] = "buff.buff_balala_meixue",
  [12304] = "buff.buff_balala_youle",
  [12305] = "buff.buff_balala_caili",
  [12306] = "buff.buff_balala_qiaoling",
  [12307] = "buff.buff_balala_xiaomin"
}

function Balala_UseSkill(player, world, clientParam)
  local itemID = player:getCurToolID()
  
  local function HasBuff()
    if player:getLivingAttrib():hasBuff(balalaSkinBuffID[itemID], balalaSkinBuffLevel[itemID]) then
      return true
    end
    return false
  end
  
  local skinTime = 0
  if player == CurMainPlayer then
    skinTime = AccountManager:getAccountData():getSkinTime(balalaSkinId[itemID])
  else
    local skinTimeJson = JSON:decode(clientParam)
    skinTime = skinTimeJson.skinTime
  end
  if skinTime == 0 then
    player:getLivingAttrib():addBuff(buffIDNoSkin[itemID], 1)
    player:notifyGameInfo2Self(PLAYER_NOTIFYINFO_TIPS, balalaTipStr[itemID])
    if ActorComponentCallModule then
      ActorComponentCallModule(player, "SoundComponent", "playSound", soundPath[itemID], 1, 1)
    else
      player:playSound(soundPath[itemID], 1, 1)
    end
  else
    local curSkinID = player:getBody():getSkinID()
    if balalaSkinId[itemID] == curSkinID then
      player:getLivingAttrib():addBuff(buffIDDress[itemID], 1)
      player:notifyGameInfo2Self(PLAYER_NOTIFYINFO_TIPS, 40805)
      if ActorComponentCallModule then
        ActorComponentCallModule(player, "SoundComponent", "playSound", soundPath[itemID], 1, 1)
      else
        player:playSound(soundPath[itemID], 1, 1)
      end
    else
      player:getLivingAttrib():addBuff(balalaSkinBuffID[itemID], balalaSkinBuffLevel[itemID])
    end
  end
  player:playAnim(0)
end

function GetBalalaSkinTime(itemID)
  local skinTime = AccountManager:getAccountData():getSkinTime(balalaSkinId[itemID])
  return JSON:encode({itemID = itemID, skinTime = skinTime})
end

function Erhu_OnUse(player, world, x, y, z, dir)
  PlayErhuEffect(player)
  return true, 0
end

function OpenMiniClub(player, world, x, y, z, dir)
  print("---wzlog---OpenMiniClub start")
  if CurWorld and not CurWorld:isGameMakerMode() then
    print("---wzlog---OpenMiniClub not isGameMakerMode")
    return false
  end
  if AccountManager and AccountManager:getMultiPlayer() > 0 then
    print("---wzlog---OpenMiniClub getMultiPlayer > 0")
    return false
  end
  if CurWorld and CurWorld:isGameMakerToolMode() then
    print("---wzlog---OpenMiniClub isGameMakerToolMode")
    return false
  end
  print("---wzlog---OpenMiniClub AddMiniClubPos start")
  local blockId = string.format("%s_%s_%s_miniclub", x, y, z)
  GetInst("MiniClubInterface"):AddMiniClubPos(blockId, x, y, z, dir)
  print("---wzlog---OpenMiniClub AddMiniClubPos end")
  GetInst("MiniUIManager"):CloseUI("MiniClubAreaSetAutoGen")
  UIPackage:addPackage("miniui/miniworld/common")
  UIPackage:addPackage("miniui/miniworld/common_comp")
  GetInst("MiniUIManager"):OpenUI("MiniClubAreaSet", "miniui/miniworld/musicclub", "MiniClubAreaSetAutoGen")
  print("---wzlog---OpenMiniClub OpenUI end")
  return true
end

function MiniClub_OnUse(player, world, x, y, z, dir)
  if CurWorld and CurWorld:isGameMakerToolMode() then
    print("---wzlog---MiniClub_OnUse isGameMakerToolMode")
    return false, 0
  end
  if if_can_use_music_block() then
    print("---wzlog---MiniClub_OnUse if_can_use_music_block 1")
    local curtool = player:getCurToolID()
    local placedir = player:getCurPlaceDir()
    local nx, ny, nz = NeighborBlock(x, y, z, dir)
    local nx2, ny2, nz2 = RightOnPlaceDir(nx, ny, nz, placedir)
    print("---wzlog---MiniClub_OnUse if_can_use_music_block 2")
    if world:getBlockID(nx2, ny2, nz2) == curtool then
      return false, 0
    end
    print("---wzlog---MiniClub_OnUse if_can_use_music_block 3")
    local data1, data2 = placedir, placedir + 4
    world:setBlockAll(nx, ny, nz, curtool, data1)
    world:setBlockAll(nx2, ny2, nz2, curtool, data2)
    player:playBlockPlaceSound(curtool, nx, ny, nz)
    player:shortcutItemUsed()
    print("---wzlog---MiniClub_OnUse if_can_use_music_block 4")
    OpenMiniClub(player, world, nx, ny, nz, placedir)
    print("---wzlog---MiniClub_OnUse if_can_use_music_block 5")
    return false, 0
  end
  print("---wzlog---MiniClub_OnUse if_can_use_music_block false")
  return true, 0
end

function CloudPortal_OnUse(player, world, x, y, z, dir)
  local item_canused = if_can_use_cportal_block()
  if item_canused then
    local curtool = player:getCurToolID()
    local placedir = player:getCurPlaceDir()
    local nx, ny, nz = NeighborBlock(x, y, z, dir)
    local nx2, ny2, nz2
    nx2, ny2, nz2 = RightOnPlaceDir(nx, ny, nz, placedir)
    local data1, data2 = placedir, placedir + 4
    world:setBlockAll(nx, ny, nz, curtool, data1)
    world:setBlockAll(nx2, ny2, nz2, curtool, data2)
    player:playBlockPlaceSound(curtool, nx, ny, nz)
    player:shortcutItemUsed()
    return false, 0
  end
  return true, 0
end

function CactusSeed_OnUse(player, world, x, y, z, dir)
  if dir == DIR_POS_Y and world:canPlaceBlockAt(x, y + 1, z, 458, player) then
    world:setBlockAll(x, y + 1, z, 458, 0)
    if player then
      player:shortcutItemUsed()
    end
    return true, 0
  end
  return false, 1
end

function PopulusSeed_OnUse(user, world, x, y, z, dir)
  return Seed_OnUse(user, world, x, y, z, dir, 476)
end

function OstrichEgg_OnUse(player, world, x, y, z, dir)
  local id = world:getBlockID(x, y, z)
  if id == 1019 then
    world:destroyBlock(x, y, z, false)
    world:setBlockAll(x, y, z, 462, 0)
    player:shortcutItemUsed()
  end
  return true, 0
end

function Leather_OnUse(player, world, x, y, z, dir)
  local repairOk = WorldCanvas:repair(player, world, x, y, z)
  if repairOk then
    player:shortcutItemUsed()
    return true, 0
  end
  return false, 0
end

function Canvas_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  local stage = 0
  if itemid == 11912 then
    stage = 1
  elseif itemid == 11913 then
    stage = 2
  else
    stage = 0
  end
  player:placeBlock(484, x, y + 1, z, DIR_NEG_Y, 0, 0, 0, false, false, stage)
  return true, 0
end

function NewCoralPolyp_OnUse(player, world, x, y, z, dir)
  if dir == DIR_POS_Y and world:canPlaceBlockAt(x, y + 1, z, BLOCK_CORAL_LARVA, player) then
    world:setBlockAll(x, y + 1, z, BLOCK_CORAL_LARVA, math.random(0, 3))
    player:playBlockPlaceSound(BLOCK_CORAL_LARVA, x, y + 1, z)
    player:shortcutItemUsed()
    return true, 0
  end
  local id = world:getBlockID(x, y, z)
  if id == BLOCK_HORN_CORAL_BLEACHING or id == BLOCK_BUBBLE_CORAL_BLEACHING or id == BLOCK_TURBAN_CORAL_BLEACHING or id == BLOCK_TREE_CORAL_BLEACHING then
    local blockdata = world:getBlockData(x, y, z)
    world:setBlockAll(x, y, z, id - 1, blockdata)
    player:shortcutItemUsed()
    return true, 0
  end
  return false, 1
end

function NewCoralLarva_OnUse(player, world, x, y, z, dir)
  if dir == DIR_POS_Y and world:canPlaceBlockAt(x, y + 1, z, BLOCK_CORAL_LARVA, player) then
    world:setBlockAll(x, y + 1, z, BLOCK_CORAL_LARVA, math.random(0, 3))
    player:playBlockPlaceSound(BLOCK_CORAL_LARVA, x, y + 1, z)
    player:shortcutItemUsed()
    return true, 0
  end
  return false, 1
end

function NewCoral_OnUse(player, world, x, y, z, dir)
  local blockid = player:getCurToolID()
  if dir == DIR_POS_Y and world:canPlaceBlockAt(x, y + 1, z, blockid, player) then
    local typ = math.random(0, 1)
    local placedir = math.random(0, 5)
    placedir = placedir * 2
    world:setBlockAll(x, y + 1, z, blockid, placedir + typ)
    player:playBlockPlaceSound(blockid, x, y + 1, z)
    player:shortcutItemUsed()
    return true, 0
  end
  return false, 1
end

function NewCoralLarva_OnUse(player, world, x, y, z, dir)
  local blockid = player:getCurToolID()
  if dir == DIR_POS_Y and world:canPlaceBlockAt(x, y + 1, z, blockid, player) then
    world:setBlockAll(x, y + 1, z, blockid, math.random(0, 3))
    player:playBlockPlaceSound(blockid, x, y + 1, z)
    player:shortcutItemUsed()
    return true, 0
  end
  return false, 1
end

function SetBlockSawtooth(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return false, 1
  end
  local windowid = player:getCurToolID()
  local nx, ny, nz = NeighborBlock(x, y, z, dir)
  if not world:canPlaceBlockAt(nx, ny, nz, windowid, player) then
    return false, 1
  end
  local placedir = player:getCurPlaceDir()
  world:setBlockAll(nx, ny, nz, windowid, placedir)
  player:playBlockPlaceSound(windowid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function PoseidonStatue_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return false, 1
  end
  local totemid = player:getCurToolID()
  local nx, ny, nz = NeighborBlock(x, y, z, dir)
  if not world:canPlaceBlockAt(nx, ny, nz, totemid, player) then
    return false, 1
  end
  local updata = player:getCurPlaceDir()
  world:setBlockAll(nx, ny + 1, nz, totemid, updata + 4)
  world:setBlockAll(nx, ny, nz, totemid, updata)
  player:playBlockPlaceSound(totemid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function PoseidonStatue_OnCreate(world, blockid, x, y, z, dir)
  local updata = dir
  world:setBlockAll(x, y + 1, z, blockid, updata + 4)
  world:setBlockAll(x, y, z, blockid, updata)
  return true
end

function PoseidonStatueBad_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return false, 1
  end
  local totemid = player:getCurToolID()
  local nx, ny, nz = NeighborBlock(x, y, z, dir)
  if not world:canPlaceBlockAt(nx, ny, nz, totemid, player) then
    return false, 1
  end
  local updata = player:getCurPlaceDir()
  world:setBlockAll(nx, ny + 1, nz, totemid, updata + 4)
  world:setBlockAll(nx, ny, nz, totemid, updata)
  player:playBlockPlaceSound(totemid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function PoseidonStatueBad_OnCreate(world, blockid, x, y, z, dir)
  local updata = dir
  world:setBlockAll(x, y + 1, z, blockid, updata + 4)
  world:setBlockAll(x, y, z, blockid, updata)
  return true
end

function Cocount_OnUse(player, world, x, y, z, dir)
  if dir ~= DIR_POS_Y then
    return false, 1
  end
  local nx, ny, nz = NeighborBlock(x, y, z, dir)
  if not player then
    if world:canPlaceBlockAt(nx, ny, nz, 292) then
      world:setBlockAll(nx, ny, nz, 292, 0)
      return true, 0
    else
      return false, 1
    end
  end
  local windowid = player:getCurToolID()
  print("Cocount_OnUse", windowid)
  if not world:canPlaceBlockAt(nx, ny, nz, windowid, player) then
    return false, 1
  end
  local placedir = player:getCurPlaceDir()
  world:setBlockAll(nx, ny, nz, 292, 0)
  print("Cocount_OnUs111e", windowid)
  player:playBlockPlaceSound(292, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function UseSeaSpiritStone(player, world, x, y, z, dir)
  if not player or not world then
    return true, 0
  end
  player:getLivingAttrib():addBuff(1025, 1)
  player:setSkillCD(ITEM_SEA_SPIRIT_STONE, 30)
  player:syncSkillCD(ITEM_SEA_SPIRIT_STONE, 30)
  if not WorldMgr:isGodMode() then
    local bp = player:getBackPack()
    local index = player:getCurShortcut() + player:getShortcutStartIndex()
    bp:removeItem(index, 1)
    player:consumeItemOnTrigger(ITEM_WOODEN_BUCKET, 1)
    player:updateTaskSysProcess(TASKSYS_USE_ITEM, ITEM_SEA_SPIRIT_STONE)
  end
  TransformStoneUseReport()
  return true, 0
end

function Grayleaf_OnUse(player, world, x, y, z, dir)
  local id = player:getCurToolID()
  local nx, ny, nz = NeighborBlock(x, y, z, dir)
  local placedir = player:getCurPlaceDir()
  local blockid = 0
  if id == ITEM_FRESH_FRUIT then
    blockid = 324
  elseif id == ITEM_OXY_FRUIT then
    blockid = 327
  elseif id == ITEM_REDWOOD then
    blockid = 328
  elseif id == ITEM_WALNUT then
    blockid = 329
  elseif id == ITEM_PEACH then
    blockid = 330
  elseif id == ITEM_POPLAR then
    blockid = 331
  end
  if not world:canPlaceBlockAt(nx, ny, nz, blockid, player) then
    return false, 1
  end
  world:setBlockAll(nx, ny, nz, blockid, 0)
  player:playBlockPlaceSound(blockid, nx, ny, nz)
  player:shortcutItemUsed()
  return true, 0
end

function TreasureDrift_OnUse(player, world, x, y, z, dir)
  if world and not world:isRemoteMode() then
    local grid = player:getBackPack():index2Grid(player:getCurShortcut() + player:getShortcutStartIndex())
    local dataStr = ""
    if grid then
      dataStr = grid:getUserDataStrLua()
    end
    SurviveReport_TreasureGetReport(dataStr, player:getUin(), 1)
    player:shortcutItemUsed()
    player:gainItemsUserdata(12617, 1, dataStr, 1)
    player:gainItems(11320, 1)
  end
  return true, 0
end

function TreasureMap_OnUse(player, world, x, y, z, dir)
  local x, z, dataStr
  local grid = player:getBackPack():index2Grid(player:getCurShortcut() + player:getShortcutStartIndex())
  if grid then
    local str = grid:getUserdataStr()
    dataStr = str
    if str and 0 < #str then
      local _, _, _, cx, cz = string.find(str, "^(%d?)x(-?%d*)z(-?%d*)")
      if cx and cz then
        x = tonumber(cx)
        z = tonumber(cz)
      end
    end
  end
  if x and z then
  else
    return false, 1
  end
  if player:isPlayerControl() and x and z then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_ingame"
    })
    GetInst("MiniUIManager"):OpenUI("TreasureMainMap", "miniui/miniworld/treasureMap", "TreasureMainMapAutoGen", {x = x, z = z})
    SurviveReport_TreasureGetReport(dataStr, player:getUin(), 2)
  end
  return true, 2
end

function TerrainMap_OnUse(player, world, x, y, z, dir)
  local x, z, t, dataStr
  local grid = player:getBackPack():index2Grid(player:getCurShortcut() + player:getShortcutStartIndex())
  if grid then
    local str = grid:getUserdataStr()
    if str and 0 < #str then
      local info = JSON:decode(str)
      x = info.x
      z = info.z
      t = info.t
    end
  end
  if x and z then
  else
    return false, 1
  end
  if player:isPlayerControl() and x and z then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/adventure",
      "miniui/miniworld/common",
      "miniui/miniworld/treasureMap"
    })
    GetInst("MiniUIManager"):OpenUI("TerrainMap", "miniui/miniworld/adventure/", "TerrainMapAutoGen", {
      x = x,
      z = z,
      t = t
    })
  end
  return true, 2
end

function ColorPalette_OnUse(player, world, x, y, z, dir)
  local itemid = player:getCurToolID()
  local itemid1 = 0
  local itemid2 = 0
  local ret = 1
  if itemid == BLOCK_COLOR_PALETTE_STAND or itemid == BLOCK_COLOR_PALETTE_HANG then
    itemid1 = BLOCK_COLOR_PALETTE_STAND
    itemid2 = BLOCK_COLOR_PALETTE_HANG
    local grid = player:getBackPack():index2Grid(player:getCurShortcut() + player:getShortcutStartIndex())
    local str
    if grid then
      local tempstr = grid:getUserdataStr()
      str = tempstr
    end
    local nx, ny, nz = NeighborBlock(x, y, z, dir)
    local face = dir
    local placedir = player:getCurPlaceDir()
    if dir == DIR_POS_Y then
      player:placeBlock(itemid1, nx, ny, nz, placedir)
      player:playBlockPlaceSound(itemid1, nx, ny, nz)
      ret = 0
    elseif dir ~= DIR_NEG_Y then
      local blockid = world:getBlockID(x, y, z)
      if blockid == BLOCK_COLOR_PALETTE_STAND or blockid == BLOCK_COLOR_PALETTE_HANG then
        player:placeBlock(itemid1, nx, ny, nz, placedir)
        player:playBlockPlaceSound(itemid1, nx, ny, nz)
      else
        player:placeBlock(itemid2, nx, ny, nz, face)
        player:playBlockPlaceSound(itemid2, nx, ny, nz)
      end
      ret = 0
    end
    if str then
      local containerMgr = world:getContainerMgr()
      if containerMgr then
        local container = containerMgr:getContainer(nx, ny, nz)
        if container then
          tolua.cast(container, "WorldColorPaletteContainer")
          if container then
            container:SetColorSaveData(str)
          end
        end
      end
    end
  end
  return true, ret
end

function IsDyeableBlockLua(blockId)
  if type(blockId) == "number" then
    return 600 <= blockId and blockId <= 682 or 1120 <= blockId and blockId <= 1135 or 1206 <= blockId and blockId <= 1222 or 1900 <= blockId and blockId <= 1983
  end
end

function Dye_OnUse(player, world, x, y, z, dir)
  local blockid = world:getBlockID(x, y, z)
  if IsDyeableBlockLua(blockid) then
    local itemid = player:getCurToolID()
    local color = DefMgr:GetDyeColor(itemid)
    local id, data = Color2BlockInfo(color, blockid)
    world:destroyBlock(x, y, z, false)
    world:setBlockAll(x, y, z, id, data, 2)
    player:shortcutItemUsed()
    if not WorldMgr:isGodMode() then
      player:getBackPack():addItem(11320, 1)
    end
    if id ~= blockid then
      local param = {}
      param.eventobjid = player:getUin()
      param.blockid = blockid
      param.x = x
      param.y = y
      param.z = z
      ScriptSupport_TriggerEvent("Block.ChangeColor", param)
    end
  elseif blockid == BLOCK_PERISTELE or blockid == BLOCK_TOP_PERISTELE then
    local itemid = player:getCurToolID()
    local color = DefMgr:GetDyeColor(itemid)
    local containerMgr = world:getContainerMgr()
    if containerMgr then
      local container = containerMgr:getContainer(x, y, z)
      if container and container:getObjType() == OBJ_TYPE_PERISTELE then
        local blockContainer = tolua.cast(container, "PeristeleContainer")
        if blockContainer then
          blockContainer:setColor(color)
          blockContainer:markRelativeBlocksForUpdate()
        end
      end
    end
    player:shortcutItemUsed()
    if not WorldMgr:isGodMode() then
      player:getBackPack():addItem(11320, 1)
    end
  end
  return true, 0
end

function ProjectileCreateActor(actorName, num, x, y, z, attackerId)
  if actorName == "ActorPortal" and CurWorld and attackerId and 0 < attackerId then
    local player = CurWorld:getActorMgr():findPlayerByUin(attackerId)
    if not player then
      return
    end
    local portalTarget = ActorPortal:create(CurWorld._cptr or CurWorld, x, y, z, false)
    local px, py, pz = player:getPosition(0, 0, 0)
    local face = Yaw2FowardDir(player:getFaceYaw())
    local portalSrc = ActorPortal:create(CurWorld._cptr or CurWorld, px + face.x * 250, py, pz + face.z * 250, true)
    portalSrc:setPortal(portalTarget)
    portalTarget:setPortal(portalSrc)
    portalSrc:setBound(250, 40)
    portalTarget:setBound(250, 40)
    portalSrc:setExistTime(5)
    portalTarget:setExistTime(5)
    portalSrc:setTeleportCd(1.5)
    portalTarget:setTeleportCd(1.5)
  else
  end
end

function IceCrystalShroomSeed_OnUse(player, world, x, y, z, dir)
  if dir == DIR_POS_Y and world:canPlaceBlockAt(x, y + 1, z, 150007, player) then
    world:setBlockAll(x, y + 1, z, 150007, math.random(0, 3))
    player:playBlockPlaceSound(150007, x, y + 1, z)
    player:shortcutItemUsed()
    return true, 0
  end
  return false, 1
end

function IceCrystalFernSeed_OnUse(player, world, x, y, z, dir)
  if dir == DIR_POS_Y and world:canPlaceBlockAt(x, y + 1, z, 150010, player) then
    world:setBlockAll(x, y + 1, z, 150010, math.random(0, 3))
    player:playBlockPlaceSound(150010, x, y + 1, z)
    player:shortcutItemUsed()
    return true, 0
  end
  return false, 1
end

function BushSeed_OnUse(player, world, x, y, z, dir)
  local blockid = world:getBlockID(x, y, z)
  if blockid == 121 then
    return Seed_OnUse(player, world, x, y, z, dir, 762)
  else
    return Seed_OnUse(player, world, x, y, z, dir, 380)
  end
end

function WinterFlowerSeed_OnUse(player, world, x, y, z, dir)
  local plantid = 760
  local blockid = world:getBlockID(x, y, z)
  if blockid == BLOCK_DIRT_FREEZE_PIT then
    return Seed_OnUse(player, world, x, y, z, dir, plantid)
  elseif blockid == BLOCK_BURYLAND or blockid == BLOCK_FARMLAND_PIT or blockid == BLOCK_PLANTSPACE_BURYLAND then
    world:setBlockAll(x, y + 1, z, plantid, 0)
    player:playBlockPlaceSound(plantid, x, y + 1, z)
    player:shortcutItemUsed()
    world:destroyBlock(x, y + 1, z, true)
    return true, 1
  else
    return true, 1
  end
end

function Dummy_OnUse(player, world, x, y, z, dir)
  local nx, ny, nz = NeighborBlock(x, y, z, dir)
  if world:isBlockAir(nx, ny, nz) and world:isBlockAir(nx, ny + 1, nz) then
    local placeDir = player:getCurPlaceDir()
    world:setBlockAll(nx, ny, nz, 200001, placeDir)
    world:setBlockAll(nx, ny + 1, nz, 200001, 8 + placeDir)
    player:shortcutItemUsed()
    return true, 1
  end
  return true, 0
end

function ManualEmitter_OnUse(player, world, x, y, z, dir)
  local nx, ny, nz = NeighborBlock(x, y, z, dir)
  local placeDir = ReverseDirection(player:getCurPlaceDir())
  local dirX = DIR_POS_X
  local dirY = DIR_POS_Y
  local dirZ = DIR_POS_Z
  if placeDir == DIR_NEG_X then
    nx = nx - 1
  end
  if placeDir == DIR_POS_Y or placeDir == DIR_NEG_Y then
    return true, 1
  end
  if placeDir == DIR_NEG_Z then
    nz = nz - 1
  end
  for offsetx = 0, 1 do
    for offsety = 0, 1 do
      for offsetz = 0, 1 do
        local aimx = NeighborBlockXYZ(nx, dirX, offsetx)
        local aimy = NeighborBlockXYZ(ny, dirY, offsety)
        local aimz = NeighborBlockXYZ(nz, dirZ, offsetz)
        if not world:canPlaceBlockAt(aimx, aimy, aimz, 200002) then
          return true, 1
        end
      end
    end
  end
  local offsetDir = placeDir
  local dirHD = {
    bit.band(offsetDir, 1) * 8,
    bit.band(offsetDir, 2) * 4
  }
  local offsetx = 1
  local offsety = 1
  local offsetz = 1
  while 0 <= offsety do
    offsetx = 1
    while 0 <= offsetx do
      offsetz = 1
      while 0 <= offsetz do
        local aimx = NeighborBlockXYZ(nx, dirX, offsetx)
        local aimy = NeighborBlockXYZ(ny, dirY, offsety)
        local aimz = NeighborBlockXYZ(nz, dirZ, offsetz)
        world:setBlockAll(aimx, aimy, aimz, 200002, offsetx + offsetz * 2 + offsety * 4 + dirHD[offsety + 1])
        offsetz = offsetz - 1
      end
      offsetx = offsetx - 1
    end
    offsety = offsety - 1
  end
  player:shortcutItemUsed()
  return true, 0
end

function GetFertilizerValueByItemId(itemid)
  if itemid == 11311 then
    return 5
  end
  return 0
end

local function PileCheck(world, disx, disy, disz, placeBlockx, placeBlocky, placeBlockz, dir)
  disx = disx - 1
  disy = disy - 1
  disz = disz - 1
  if disx < 0 then
    disx = 0
  end
  if disy < 0 then
    disy = 0
  end
  if disz < 0 then
    disz = 0
  end
  local bottomx = placeBlockx
  local bottomy = placeBlocky
  local bottomz = placeBlockz
  if dir == DIR_POS_X then
  elseif dir == DIR_NEG_X then
    bottomx = placeBlockx - disx
  elseif dir == DIR_POS_Z then
  else
    bottomz = placeBlockz - disz
  end
  local aimx = 0
  local aimy = 0
  local aimz = 0
  for offsetx = 0, disx do
    for offsety = 0, disy do
      for offsetz = 0, disz do
        aimx = bottomx + offsetx
        aimy = bottomy + offsety
        aimz = bottomz + offsetz
        if not world:canPlaceBlockAt(aimx, aimy, aimz, 200102) then
          return false
        end
      end
    end
  end
  return true
end

local function isMonsterStatueId(id)
  if 200012 <= id and id <= 200100 then
    return true
  end
  return false
end

local function PilePlace(world, disx, disy, disz, placeBlockx, placeBlocky, placeBlockz, dir, blockid)
  disx = disx - 1
  disy = disy - 1
  disz = disz - 1
  if disx < 0 then
    disx = 0
  end
  if disy < 0 then
    disy = 0
  end
  if disz < 0 then
    disz = 0
  end
  local bottomx = placeBlockx
  local bottomy = placeBlocky
  local bottomz = placeBlockz
  if dir == DIR_POS_X then
  elseif dir == DIR_NEG_X then
    bottomx = placeBlockx - disx
  elseif dir == DIR_POS_Z then
  else
    bottomz = placeBlockz - disz
  end
  local aimx = 0
  local aimy = bottomy
  local aimz = 0
  local bottomid = 200102
  local centerid = 200103
  local topid = 200101
  local specialId = blockid
  if disy <= 0 then
    bottomid = 200104
    if isMonsterStatueId(blockid) then
      bottomid = 200107
    end
  elseif isMonsterStatueId(blockid) then
    bottomid = 200105
  end
  local blockdata = 0
  for offsetx = 0, disx do
    for offsetz = 0, disz do
      blockdata = 0
      if offsetx ~= 0 or offsetz ~= 0 then
        aimx = bottomx + offsetx
        aimz = bottomz + offsetz
        if offsetx < disx then
          blockdata = blockdata + 1
        end
        if 0 < offsetx then
          blockdata = blockdata + 2
        end
        if offsetz < disz then
          blockdata = blockdata + 4
        end
        if 0 < offsetz then
          blockdata = blockdata + 8
        end
        world:setBlockAll(aimx, aimy, aimz, bottomid, blockdata, 2)
      end
    end
  end
  world:setBlockAll(bottomx, aimy, bottomz, specialId, dir, 2)
  local centeryMax = disy - 1
  for offsetx = 0, disx do
    for offsety = 1, centeryMax do
      for offsetz = 0, disz do
        blockdata = 0
        aimx = bottomx + offsetx
        aimz = bottomz + offsetz
        aimy = bottomy + offsety
        if disx > offsetx then
          blockdata = blockdata + 1
        end
        if 0 < offsetx then
          blockdata = blockdata + 2
        end
        if disz > offsetz then
          blockdata = blockdata + 4
        end
        if 0 < offsetz then
          blockdata = blockdata + 8
        end
        world:setBlockAll(aimx, aimy, aimz, centerid, blockdata, 2)
      end
    end
  end
  if 0 < disy then
    aimy = disy + bottomy
    for offsetx = 0, disx do
      for offsetz = 0, disz do
        blockdata = 0
        aimx = bottomx + offsetx
        aimz = bottomz + offsetz
        if disx > offsetx then
          blockdata = blockdata + 1
        end
        if 0 < offsetx then
          blockdata = blockdata + 2
        end
        if disz > offsetz then
          blockdata = blockdata + 4
        end
        if 0 < offsetz then
          blockdata = blockdata + 8
        end
        world:setBlockAll(aimx, aimy, aimz, topid, blockdata, 2)
      end
    end
  end
  return true, bottomx, bottomy, bottomz
end

local function StatueTileRangeBlock(bottomx, bottomy, bottomz, world, disx, disy, disz, blockid)
  disx = disx - 1
  disz = disz - 1
  local aimx
  local aimy = bottomy
  local aimz
  local blockdata = 0
  for offsetx = 0, disx do
    for offsetz = 0, disz do
      blockdata = 0
      aimx = bottomx + offsetx
      aimz = bottomz + offsetz
      if offsetx < disx then
        blockdata = blockdata + 1
      end
      if 0 < offsetx then
        blockdata = blockdata + 2
      end
      if offsetz < disz then
        blockdata = blockdata + 4
      end
      if 0 < offsetz then
        blockdata = blockdata + 8
      end
      world:setBlockAll(aimx, aimy, aimz, blockid, blockdata, 2)
    end
  end
end

local function PileUseHandle(player, world, x, y, z, dir, disx, disy, disz)
  if not player then
    return
  end
  local id = player:getCurToolID()
  local nx, ny, nz = NeighborBlock(x, y, z, dir)
  local placeDir = ReverseDirection(player:getCurPlaceDir())
  local ret, bottomx, bottomy, bottomz
  if isMonsterStatueId(id) then
    if not PileCheck(world, disx, disy + 1, disz, nx, ny, nz, placeDir) then
      return true, 1
    end
    ret, bottomx, bottomy, bottomz = PilePlace(world, disx, disy, disz, nx, ny + 1, nz, placeDir, id)
    if not ret then
      return true, 1
    end
    StatueTileRangeBlock(bottomx, bottomy - 1, bottomz, world, disx, disy, disz, 200106)
  else
    if not PileCheck(world, disx, disy, disz, nx, ny, nz, placeDir) then
      return true, 1
    end
    ret, bottomx, bottomy, bottomz = PilePlace(world, disx, disy, disz, nx, ny, nz, placeDir, id)
    if not ret then
      return true, 1
    end
  end
  player:shortcutItemUsed()
  return true, 0
end

function PileUseX1Y1Z1(player, world, x, y, z, dir)
  return PileUseHandle(player, world, x, y, z, dir, 1, 1, 1)
end

function PileUseX1Y2Z1(player, world, x, y, z, dir)
  return PileUseHandle(player, world, x, y, z, dir, 1, 2, 1)
end

function PileUseX2Y2Z2(player, world, x, y, z, dir)
  return PileUseHandle(player, world, x, y, z, dir, 2, 2, 2)
end

function PileUseX3Y3Z3(player, world, x, y, z, dir)
  return PileUseHandle(player, world, x, y, z, dir, 3, 3, 3)
end

function NormalItemUse(player, world, x, y, z, dir)
  local nx, ny, nz = NeighborBlock(x, y, z, dir)
  if world:isBlockAir(nx, ny, nz) then
    local id = player:getCurToolID()
    local placeDir = player:getCurPlaceDir()
    world:setBlockAll(nx, ny, nz, id, placeDir)
    player:shortcutItemUsed()
    return true, 0
  end
  return true, 1
end
