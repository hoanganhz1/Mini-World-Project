local HomeLandService = Class("HomeLandService")
local instance

function HomeLandService:GetInst()
  if instance == nil then
    instance = ClassList.HomeLandService.instance()
  end
  return instance
end

function HomeLandService:Init()
  self.define = {}
  self.data = {}
  self.reqAllBackpackCallbackCnt = 0
  self.hasReqAllBackpackData = false
end

function HomeLandService:ClearServerData()
end

function HomeLandService:GetDef()
  return self.define
end

function HomeLandService:GetData(tab, key)
  if not tab or not key then
    return {}
  end
  local data = self.data[tab]
  if not data then
    return {}
  end
  return data[key]
end

function HomeLandService:Getserver()
  if not self.serverurl then
    self.serverurl = g_http_common
  end
  return self.serverurl
end

local RespFunction = {
  get_bag_data = function(ret, userdata)
    HomeLandService:RespBackpackDataByType(ret, userdata)
  end,
  building_bag_buy = function(ret, userdata)
    HomeLandService:RespBuyGoods(ret, userdata)
  end,
  building_bag_sell = function(ret, userdata)
    HomeLandService:RespSellGoods(ret, userdata)
  end,
  pet_all_get_info = function(ret, userdata)
    HomeLandService:RespAllPetInfo(ret, userdata)
  end,
  get_all_pet_info_by_uin = function(ret, userdata)
    HomeLandService:RespFriendAllPetInfo(ret, userdata)
  end,
  pet_development = function(ret, userdata)
    HomeLandService:ResqPetEvolution(ret, userdata)
  end,
  pet_synthesis = function(ret, userdata)
    HomeLandService:RespSynthesisPet(ret, userdata)
  end,
  pet_free = function(ret, userdata)
    HomeLandService:ResqPetRelease(ret, userdata)
  end,
  pet_training = function(ret, userdata)
    HomeLandService:ResqPetGroom(ret, userdata)
  end,
  get_all_pet_explore_info = function(ret, userdata)
    HomeLandService:ResqAllPetExploreInfo(ret, userdata)
  end,
  get_all_pet_explore_info_by_uin = function(ret, userdata)
    HomeLandService:ResqAllPetExploreInfo(ret, userdata)
  end,
  pet_explore_start = function(ret, userdata)
    HomeLandService:ResqPetExploreStartInfo(ret, userdata)
  end,
  pet_explore_end = function(ret, userdata)
    HomeLandService:ResqPetExploreEndInfo(ret, userdata)
  end,
  pet_feed = function(ret, userdata)
    HomeLandService:ResqPetFeed(ret, userdata)
  end,
  pet_carry = function(ret, userdata)
    HomeLandService:ResqSummonPet(ret, userdata)
  end,
  Homeland_MobEgg_OnUse = function(ret, userdata)
    HomeLandService:RespHomelandMobEgg_OnUse(ret, userdata)
  end,
  Homeland_Rank_Info = function(ret, userdata)
    HomeLandService:RespHomelandRankInfo(ret, userdata)
  end,
  Homeland_Rank_Next_Unlock = function(ret, userdata)
    HomeLandService:RespHomelandRankNextUnlock(ret, userdata)
  end,
  Homeland_DropItem_Pickup = function(ret, userdata)
    HomeLandService:RespHomelandRankDropItemPickUp(ret, userdata)
  end,
  Homeland_Rank_Breed_Harvest = function(ret, userdata)
    HomeLandService:RespHomelandRankBreedHarvest(ret, userdata)
  end,
  Homeland_Rank_Breed_EnterMature = function(ret, userdata)
    HomeLandService:RespHomelandRankBreedEnterMature(ret, userdata)
  end,
  craft_info = function(ret, userdata)
    HomeLandService:ResqProducerInfo(ret, userdata)
  end,
  craft_ask = function(ret, userdata)
    HomeLandService:ResqProducerAsk(ret, userdata)
  end,
  dismantle_ask = function(ret, userdata)
    HomeLandService:ResqDismantleAsk(ret, userdata)
  end,
  shop_info = function(ret, userdata)
    HomeLandService:RespFarmShopItemList(ret, userdata)
  end,
  shop_buy = function(ret, userdata)
    HomeLandService:RespFarmShopBuyItem(ret, userdata)
  end,
  shop_sell = function(ret, userdata)
    HomeLandService:RespFarmShopSellItem(ret, userdata)
  end,
  farm_info = function(ret, userdata)
    HomeLandService:RespFarmInfo(ret, userdata)
  end,
  farm_unlock = function(ret, userdata)
    HomeLandService:RespFarmUnlock(ret, userdata)
  end,
  farm_sow_seed = function(ret, userdata)
    HomeLandService:RespFarmPlant(ret, userdata)
  end,
  farm_fertilization = function(ret, userdata)
    HomeLandService:RespFarmFertilize(ret, userdata)
  end,
  farm_harvest = function(ret, userdata)
    HomeLandService:RespFarmHarvest(ret, userdata)
  end,
  farm_change_state = function(ret, userdata)
    HomeLandService:RespFarmlandChangeState(ret, userdata)
  end,
  prayer_info = function(ret, userdata)
    HomeLandService:ResqPrayInfo(ret, userdata)
  end,
  prayer_update = function(ret, userdata)
    HomeLandService:ResqPrayUpdate(ret, userdata)
  end,
  prayer_tree_open = function(ret, userdata)
    HomeLandService:ResqPrayTreeOpen(ret, userdata)
  end,
  prayer_tree_close = function(ret, userdata)
    HomeLandService:ResqPrayTreeClose(ret, userdata)
  end,
  prayer_tree_op = function(ret, userdata)
    HomeLandService:ResqPrayOp(ret, userdata)
  end,
  draw_info = function(ret, userdata)
    HomeLandService:RespDrawInfo(ret, userdata)
  end,
  try_draw = function(ret, userdata)
    HomeLandService:RespTryDraw(ret, userdata)
  end,
  building_info = function(ret, userdata)
    HomeLandService:RespBuildingInfo(ret, userdata)
  end,
  building_extend = function(ret, userdata)
    HomeLandService:RespBuildingExtend(ret, userdata)
  end,
  set_manor_operation = function(ret, userdata)
    HomeLandService:ResqSetHomeLandManorOperation(ret, userdata)
  end,
  use_playing_item = function(ret, userdata)
    HomeLandService:RespUsePlayingItem(ret, userdata)
  end,
  use_playing_items = function(ret, userdata)
    HomeLandService:RespUsePlayingItems(ret, userdata)
  end,
  get_unlock_groupreward = function(ret, userdata)
    HomeLandService:RespGetUnlockGroupReward(ret, userdata)
  end,
  building_bag_unlock = function(ret, userdata)
    HomeLandService:RespBuildingBagUnlock(ret, userdata)
  end,
  building_bag_unlock_clean_firstshow = function(ret, userdata)
    HomeLandService:RespBuildingBagUnlockCleanFirstShow(ret, userdata)
  end,
  collect_book_info = function(ret, userdata)
    HomeLandService:RespCollectUnlockInfo(ret, userdata)
  end,
  collect_book_info_by_uin = function(ret, userdata)
    HomeLandService:RespCollectUnlockInfo(ret, userdata)
  end,
  get_draw_notice = function(ret, userdata)
    HomeLandService:RespHomelandGetDrawNotice(ret, userdata)
  end,
  building_bag_info_opp = function(ret, userdata)
    HomeLandService:RespBuildingBagInfoOpp(ret, userdata)
  end,
  pet_free_by_bag = function(ret, userdata)
    HomeLandService:ResqPetReleaseByBag(ret, userdata)
  end,
  recycle_goods = function(ret, userdata)
    HomeLandService:ResqRecoverCropOrAnimal(ret, userdata)
  end,
  get_mystical_info_by_uin = function(ret, userdata)
    HomeLandService:RespMysticalBusinessManInfo(ret, userdata)
  end,
  task_info = function(ret, userdata)
    HomeLandService:RespTaskInfo(ret, userdata)
  end,
  task_finish = function(ret, userdata)
    HomeLandService:RespTaskTaskFinish(ret, userdata)
  end,
  task_commit = function(ret, userdata)
    HomeLandService:RespTaskCommit(ret, userdata)
  end,
  farm_land_close = function(ret, userdata)
    HomeLandService:RespFarmReset(ret, userdata)
  end,
  farm_land_open = function(ret, userdata)
    HomeLandService:RespFarmOpen(ret, userdata)
  end,
  breed_feed_fodder = function(ret, userdata)
    HomeLandService:RespHomelandFeedFodder(ret, userdata)
  end,
  farm_unlock_new = function(ret, userdata)
    HomeLandService:RespHomelandFarmUnlock(ret, userdata)
  end,
  task_giveup = function(ret, userdata)
    HomeLandService:RespHomelandTaskGiveup(ret, userdata)
  end,
  task_set_daily_showid = function(ret, userdata)
    HomeLandService:RespHomelandTaskSetDaily(ret, userdata)
  end,
  get_upgrade_award = function(ret, userdata)
    HomeLandService:RespHomelandGetUpgradeAward(ret, userdata)
  end
}
local RespErrorFunction = {
  get_bag_data = function(ret, userdata)
    HomeLandService:ResqErrorBackpackDataByType(ret, userdata)
  end,
  prayer_info = function(ret, userdata)
    HomeLandService:ResqErrorPrayInfo(ret, userdata)
  end,
  prayer_update = function(ret, userdata)
    HomeLandService:ResqErrorPrayUpdate(ret, userdata)
  end,
  building_bag_info_opp = function(ret, userdata)
    HomeLandService:RespErrorBuildingBagInfoOpp(ret, userdata)
  end,
  Homeland_DropItem_Pickup = function(ret, userdata)
    HomeLandService:RespErrorHomelandRankDropItemPickUp(ret, userdata)
  end,
  craft_ask = function(ret, userdata)
    HomeLandService:RespErrorProducerAsk(ret, userdata)
  end,
  recycle_goods = function(ret, userdata)
    HomeLandService:ResqRecoverCropOrAnimalErr(ret, userdata)
  end,
  farm_land_open = function(ret, userdata)
    HomeLandService:RespFarmOpenErr(ret, userdata)
  end,
  farm_land_close = function(ret, userdata)
    HomeLandService:RespFarmCloseErr(ret, userdata)
  end,
  breed_feed_fodder = function(ret, userdata)
    HomeLandService:RespHomelandFeedFodderErr(ret, userdata)
  end,
  dismantle_ask = function(ret, userdata)
    HomeLandService:ResqDismantleAskErr(ret, userdata)
  end,
  task_finish = function(ret, userdata)
    HomeLandService:RespTaskTaskFinishErr(ret, userdata)
  end,
  task_commit = function(ret, userdata)
    HomeLandService:RespTaskCommitErr(ret, userdata)
  end
}
local IgnoreProcessRespDataFunction = {
  get_draw_notice = true,
  get_bag_data = true,
  building_bag_info_opp = true,
  use_playing_item = true,
  use_playing_items = true
}

function HomeLandService:RequestHomeNetwork(params, callbacktype, userdata)
  local url = self:Getserver() .. "miniw/manor?"
  for key, val in pairs(params) do
    url = url .. tostring(key) .. "=" .. tostring(val) .. "&"
  end
  url = url .. http_getS1Map(true)
  local session_id = get_session_id()
  local log_id = get_log_id()
  local scene_id = get_scene_id()
  url = url .. "&session_id=" .. session_id .. "&log_id=" .. log_id .. "&scene_id=" .. scene_id
  print("[my_print]: RequestHomeNetwork", url)
  
  local function callback(ret, userdata)
    ShowLoadLoopFrame(false)
    print("callbacktype", callbacktype)
    print("HomeLandService ret = ", ret, "...", userdata)
    if ret then
      if ret.ret == 0 then
        if not IgnoreProcessRespDataFunction[callbacktype] then
          self:ProcessNetworkRespData(ret, callbacktype)
        end
        if RespFunction[callbacktype] then
          RespFunction[callbacktype](ret, userdata)
        end
      elseif RespErrorFunction[callbacktype] then
        RespErrorFunction[callbacktype](ret, userdata)
      else
        ns_error_msg.show(ret, 3, true)
      end
    else
      ShowGameTipsWithoutFilter(GetS(3112), 3)
      print("\229\174\182\229\155\173\229\141\143\232\174\174\232\175\183\230\177\130\239\188\140\230\156\141\229\138\161\229\153\168\230\151\160\232\191\148\229\155\158:" .. url)
    end
  end
  
  threadpool:work(function()
    ns_http.func.rpc(url, callback, userdata, GetHomeLandHttpPri(), true)
  end)
end

function HomeLandService:ProcessNetworkRespData(ret, callbacktype)
  if not ret or ret.ret ~= 0 then
    return
  end
  local data = ret.data or {}
  for _, v in pairs(data.coin_items or {}) do
    if v.id == 10013 then
      local curManorCoin = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
      GetInst("HomeLandDataManager"):SetMasterHomeCoin(curManorCoin + v.num)
    end
  end
  if data.building_bag_items and next(data.building_bag_items) then
    GetInst("HomeLandDataManager"):UpdateBackpackItemDatas(data.building_bag_items)
  end
  if data.playing_bag_items and next(data.playing_bag_items) then
    GetInst("HomeLandDataManager"):UpdateBackpackItemDatas(data.playing_bag_items)
  end
  if data.petData and next(data.petData) then
    GetInst("HomeLandDataManager"):AddPetData(data.petData)
  end
  if data.exp then
    MasterHomeAddExp(data.exp)
  end
  local rmData = ret.rm_data or {}
  print("return callbacktype:", callbacktype)
  if rmData.rm_bag_items and next(rmData.rm_bag_items) then
    print(rmData.rm_bag_items)
    GetInst("HomeLandDataManager"):DeleteBackpackItemDatas(rmData.rm_bag_items)
  end
  for _, v in pairs(rmData.rm_coins or {}) do
    if v.id == 10013 then
      local curManorCoin = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
      GetInst("HomeLandDataManager"):SetMasterHomeCoin(curManorCoin - v.num)
    end
  end
  local task_notify = ret.task_notify or {}
  if task_notify and next(task_notify) then
    GetInst("HomeLandGuideTaskManager"):TaskNotify(task_notify)
  end
end

function HomeLandService:GetIsHasReqAllBackpackData()
  return self.hasReqAllBackpackData or false
end

function HomeLandService:SetIsHasReqAllBackpackData(has)
  self.hasReqAllBackpackData = has
end

function HomeLandService:ReqAllBackpackData(callback)
  local backpackType = GetInst("HomeLandDataManager").define.backpackType
  self:SetIsHasReqAllBackpackData(false)
  GetInst("HomeLandDataManager"):ResetTraverseBlockCaches()
  
  local function ReqCallback(ret, userdata)
    if ret and ret.ret == 0 then
      self.reqAllBackpackCallbackCnt = self.reqAllBackpackCallbackCnt + 1
      if self.reqAllBackpackCallbackCnt >= 2 then
        self.reqAllBackpackCallbackCnt = 0
        self.hasReqAllBackpackData = true
        if callback then
          callback(ret, userdata)
        end
      end
    elseif callback then
      callback(ret, userdata)
    end
  end
  
  self.reqAllBackpackCallbackCnt = 0
  self:ReqBackpackDataByType(backpackType.CreateType, {}, ReqCallback)
  self:ReqBackpackDataByType(backpackType.PlayType, {}, ReqCallback)
end

function HomeLandService:ReqBackpackDataByType(backpackType, subTypeIdList, callback)
  if self.hasReqAllBackpackData then
    if callback then
      local userdata = {}
      userdata.backpackType = backpackType
      userdata.subTypeIdList = subTypeIdList
      callback(userdata)
    end
    return
  end
  local params = {}
  params.act = "get_bag_data"
  local bt = 0
  local st = 0
  if not subTypeIdList or not next(subTypeIdList) then
    params.all = 1
  else
    local tmpList = ""
    for _, v in pairs(subTypeIdList) do
      if tmpList == "" then
        tmpList = tmpList .. v
      else
        tmpList = tmpList .. "," .. v
      end
      if math.mod(v, 1000) == 0 then
        bt = 1
      else
        st = 2
      end
    end
    params.list = tmpList
  end
  local backpackTypeEnum = GetInst("HomeLandDataManager").define.backpackType
  if backpackType == backpackTypeEnum.CreateType then
    params.bag_type = "building_bag"
  elseif backpackType == backpackTypeEnum.PlayType then
    params.bag_type = "playing_bag"
    params.good_type = 0
    if bt + st == 1 then
      params.good_type = 1
    elseif bt + st == 2 then
      params.good_type = 2
    elseif bt + st == 3 then
      params.good_type = 0
    end
  end
  local userdata = {}
  userdata.backpackType = backpackType
  userdata.subTypeIdList = subTypeIdList
  userdata.callback = callback
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:HomeLandService:ReqBackpackDataByType")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespBackpackDataByType(ret, userdata)
  print("RespBackpackDataByType111", ret)
  local backpackTypeEnum = GetInst("HomeLandDataManager").define.backpackType
  if userdata.backpackType == backpackTypeEnum.CreateType then
    GetInst("HomeLandDataManager"):SetBackpackTypeDatas(userdata.backpackType, userdata.subTypeIdList, ret.data.items)
  elseif userdata.backpackType == backpackTypeEnum.PlayType then
    GetInst("HomeLandDataManager"):SetBackpackTypeDatas(userdata.backpackType, userdata.subTypeIdList, ret.data.items)
  end
  if userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:ResqErrorBackpackDataByType(ret, userdata)
  ns_error_msg.show(ret, 3)
  if userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:ReqBuildingBagInfoOpp(oppUin, callback)
  local params = {}
  params.act = "building_bag_info_opp"
  params.opp_uin = oppUin
  local userdata = {}
  userdata.opp_uin = oppUin
  userdata.callback = callback
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:HomeLandService:ReqBuildingBagInfoOpp")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespBuildingBagInfoOpp(ret, userdata)
  GetInst("HomeLandDataManager"):SetFriendCreateBagData(ret.data.items)
  if userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:RespErrorBuildingBagInfoOpp(ret, userdata)
  ns_error_msg.show(ret, 3)
  if userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:ReqBuyGoods(itemId, num, costItemList, callback)
  local params = {}
  params.act = "building_bag_buy"
  params.id = itemId
  params.num = num
  params.costitems_list = ""
  for k, v in pairs(costItemList or {}) do
    if params.costitems_list == "" then
      params.costitems_list = v.sid .. "," .. v.itemId .. "," .. v.num
    else
      params.costitems_list = params.costitems_list .. "," .. v.sid .. "," .. v.itemId .. "," .. v.num
    end
  end
  local userdata = {}
  userdata.callback = callback
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:HomeLandService:ReqBuyGoods")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespBuyGoods(ret, userdata)
  if userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:ReqSellGoods(items, callback)
  local items_list = ""
  for k, v in pairs(items or {}) do
    if items_list == "" then
      items_list = v.sid .. "," .. v.id .. "," .. v.num
    else
      items_list = items_list .. "," .. v.sid .. "," .. v.id .. "," .. v.num
    end
  end
  local params = {}
  params.act = "building_bag_sell"
  params.items_list = items_list
  local userdata = {}
  userdata.items = items
  userdata.callback = callback
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqSellGoods")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespSellGoods(ret, userdata)
  if userdata.callback then
    userdata.callback()
  end
end

function HomeLandService:RespHomelandMobEgg_OnUse(ret, userdata)
  ShowLoadLoopFrame(false)
  local player = GetGameInfo():GetHostPlayer()
  print("HomeLandService:RespHomelandMobEgg_OnUse")
  print("ret=", ret)
  HomeLandService:UpdateRankAnimalNumber(1)
  if player and WorldMgr and WorldMgr:getWorld(0) then
    local homeland = {
      stage = ret.data.animal_stage,
      serverid = ret.data.animal_server_id,
      SowTime = ret.data.sow_time,
      GrowthTime = ret.data.GrowthTime,
      SeedID = ret.data.animal_seed_id,
      FeedTime = ret.data.feed_time
    }
    HomeLandService:HomeLandMobEgg_OnUse(player, WorldMgr:getWorld(0), userdata.posX, userdata.posY, userdata.posZ, homeland)
    NewBattlePassEventOnTrigger("homelandbreed")
  end
end

function HomeLandService:HomeLandMobEgg_OnUse(player, world, x, y, z, homeland)
  local monsterId = homeland.SeedID - 10000
  local animalDef = DefMgr:getHomeAnimalDef(homeland.SeedID)
  if animalDef and animalDef.ChildMonsterID > 0 then
    monsterId = animalDef.ChildMonsterID
    print("HomeLandMobEgg_OnUse", player:getCurToolID(), monsterId)
  end
  if MonsterCsv:get(monsterId) == nil then
    return false
  end
  local x1 = x * BLOCK_SIZE + BLOCK_SIZE / 2
  local y1 = y * BLOCK_SIZE + BLOCK_SIZE
  local z1 = z * BLOCK_SIZE + BLOCK_SIZE / 2
  local mob = world:getActorMgr():spawnMonster(x1, y1, z1, monsterId, -1, 1)
  if mob ~= nil then
    mob:setHomeLandServerId(homeland.serverid)
    mob:setPersistance(true)
    local current_rank_info = GetInst("HomeLandDataManager"):getCurrentRankInfo()
    print("getCurrentRankInfo", current_rank_info)
    ShowGameTipsWithoutFilter(GetS(41309, current_rank_info.AnimalNum, current_rank_info.AnimalMaxNum))
    local animaldata = RankAnimalData()
    animaldata.SeedID = homeland.SeedID
    animaldata.GrowthTime = homeland.GrowthTime
    animaldata.FeedTime = homeland.FeedTime or 0
    animaldata.SowTime = homeland.SowTime
    animaldata.Stage = 1
    animaldata.ClientID = mob:getObjId()
    HomelandCallModuleScript("HomelandRanchModule", "updateHomeLandLivesList", homeland.serverid, animaldata)
    HomelandCallModuleScript("HomelandRanchModule", "SyncHomeLandRanchInfosToClient", 0, homeland.serverid)
  end
  return true
end

function HomeLandService:RespHomelandRankInfo(ret, userdata)
  print("HomeLandService:RespHomelandRankInfo(ret, userdata)", ret)
  GetInst("HomeLandDataManager"):SetNextRankInfo(ret.next_ranch_info or {})
  local current_rank_info = {
    AnimalMaxNum = ret.data.RaiseNum,
    AnimalNum = ret.data.hasRaiseNum or 0,
    Level = ret.data.pastureLv
  }
  GetInst("HomeLandDataManager"):setCurrentRankInfo(current_rank_info)
  HomelandCallModuleScript("HomelandRanchModule", "ClearHomeLandRanch")
  local animal_list = ret.data.animal_list or {}
  HomeLandService:UpdateRankAnimalsInScene(animal_list, ret.data.pastureLv)
end

function HomeLandService:UpdateRankAnimalsInScene(animal_list, pastureLv)
  animal_list = animal_list or {}
  for i, v in ipairs(animal_list) do
    local animaldata = RankAnimalData()
    animaldata.SeedID = v.animal_seed_id
    animaldata.GrowthTime = v.GrowthTime
    animaldata.FeedTime = v.feed_time or 0
    animaldata.SowTime = v.sow_time
    animaldata.Stage = v.animal_stage
    animaldata.ClientID = 0
    animaldata.FooderTime = v.fooder_time or 0
    animaldata.FooderTimeStart = v.fooder_time_start or 0
    local def = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", v.fooder_item_id)
    if def then
      animaldata.FooderDesc = def.Function1_val1 or 0
      animaldata.FooderLevel = def.Function1_val4 or 0
      animaldata.FooderInterval = def.Function1_val2 or 0
    end
    HomelandCallModuleScript("HomelandRanchModule", "updateHomeLandLivesList", v.animal_server_id, animaldata)
    local oneAnimal = {}
    oneAnimal.GrowthTime = v.GrowthTime
    oneAnimal.FeedTime = v.feed_time
    oneAnimal.SowTime = v.sow_time
    oneAnimal.ServerId = v.animal_server_id
    oneAnimal.Stage = v.animal_stage
    oneAnimal.SeedId = v.animal_seed_id
    for _, val in ipairs(v.manure_list) do
      local dropdata = RankAnimalDropData()
      dropdata.ItemID = val.id
      dropdata.ClientID = 0
      for j = 1, val.num do
        HomelandCallModuleScript("HomelandRanchModule", "updateHomeLandLivesDropList", v.animal_server_id, dropdata, false)
      end
    end
  end
  HomelandCallModuleScript("HomelandRanchModule", "setIsUpdatedByServer", true)
  local lang_now = get_game_lang()
  local nexLevelData = GetInst("HomeLandDataManager"):GetNextRankInfo()
  local dataStruct = ""
  if nexLevelData and nexLevelData.PastureLv and pastureLv < nexLevelData.PastureLv then
    dataStruct = SignManagerGetInstance():DataStruct_Init(GetS(41568, nexLevelData.NeedHomeLv), lang_now)
  else
    dataStruct = SignManagerGetInstance():DataStruct_Init(GetS(41569, pastureLv), lang_now)
  end
  local jsonstr = JSON:encode(dataStruct)
  HomelandCallModuleScript("HomelandRanchModule", "initHomelandRank", jsonstr)
end

function HomeLandService:RespHomelandRankNextUnlock(ret, userdata)
  print("HomeLandService:RespHomelandRankNextUnlock(ret, userdata)", ret)
  local lang_now = get_game_lang()
  local dataStruct = ""
  local nexLevelData = GetInst("HomeLandDataManager"):GetNextRankInfo()
  if nexLevelData and nexLevelData.PastureLv and nexLevelData.PastureLv > ret.PastureLv then
    dataStruct = SignManagerGetInstance():DataStruct_Init(GetS(41568, nexLevelData.NeedHomeLv), lang_now)
  else
    dataStruct = SignManagerGetInstance():DataStruct_Init(GetS(41569, ret.PastureLv), lang_now)
  end
  local jsonstr = JSON:encode(dataStruct)
  HomelandCallModuleScript("HomelandRanchModule", "initHomelandRank", jsonstr)
  HomelandCallModuleScript("HomelandCommonModule", "setRegionConfig", HOMELAND_CHUNK_TYPE_RANK, ret.PastureLv or 1)
  local current_rank_info = GetInst("HomeLandDataManager"):getCurrentRankInfo()
  local next_rank_info = GetInst("HomeLandDataManager"):GetNextRankInfo()
  local AnimalMaxNum = next_rank_info.RaiseNum or 4
  current_rank_info.AnimalMaxNum = AnimalMaxNum
  current_rank_info.Level = ret.PastureLv
  GetInst("HomeLandDataManager"):setCurrentRankInfo(current_rank_info)
  if ret.next_ranch_info and next(ret.next_ranch_info) then
    GetInst("HomeLandDataManager"):SetNextRankInfo(ret.next_ranch_info)
  else
    GetInst("HomeLandDataManager"):SetNextRankInfo({})
  end
  if userdata and userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:RespHomelandRankDropItemPickUp(ret, userdata)
  HomelandCallModuleScript("HomelandRanchModule", "destroyHomeLandLives", userdata.AnimalServerID, userdata.ActorID)
  print("RespHomelandRankDropItemPickUp", ret)
  print(userdata)
  local itemList = {}
  local data = ret.data
  if data.playing_bag_items and #data.playing_bag_items > 0 then
    for i = 1, #data.playing_bag_items do
      local itemData = {}
      itemData.itemID = data.playing_bag_items[i].item_id
      itemData.num = data.playing_bag_items[i].goods_num
      table.insert(itemList, itemData)
    end
  end
  if data.building_bag_items and 0 < #data.building_bag_items then
    for i = 1, #data.building_bag_items do
      local itemData = {}
      itemData.itemID = data.building_bag_items[i].id
      itemData.num = data.building_bag_items[i].num
      table.insert(itemList, itemData)
    end
  end
  GetInst("UIManager"):GetCtrl("HomeMain"):StartPlayHarvestAnim(itemList)
  for _, v in ipairs(itemList) do
    local itemdef = ItemDefCsv:get(v.itemID)
    if itemdef then
      ShowGameTipsWithoutFilter(GetS(41319, itemdef.Name, v.num))
    end
  end
end

function HomeLandService:RespErrorHomelandRankDropItemPickUp(ret, userdata)
  HomelandCallModuleScript("HomelandRanchModule", "ItemPickUpFailed", userdata.ActorID)
end

function HomeLandService:RespHomelandFeedFodder(ret, userdata)
  local def = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", userdata.FoodID)
  local animaldata = RankAnimalData()
  local data = ret.data.animal_info
  if data then
    animaldata.SeedID = data.animal_seed_id
    animaldata.GrowthTime = data.GrowthTime
    animaldata.FeedTime = data.feed_time or 0
    animaldata.SowTime = data.sow_time
    animaldata.Stage = data.animal_stage
    animaldata.ClientID = tonumber(userdata.ClientID)
    animaldata.FooderTime = data.fooder_time or 0
    animaldata.FooderTimeStart = data.fooder_time_start or 0
    if def then
      animaldata.FooderDesc = def.Function1_val1 or 0
      animaldata.FooderLevel = def.Function1_val4 or 0
      animaldata.FooderInterval = def.Function1_val2 or 0
    end
    HomelandCallModuleScript("HomelandRanchModule", "updateHomeLandLivesList", userdata.AnimalServerID, animaldata)
    if 0 < AccountManager:getMultiPlayer() then
      if IsRoomClient() then
        HomelandCallModuleScript("HomelandRanchModule", "SyncHomeLandRanchOneAnimalFooderInfosToHost", data.animal_server_id)
      else
        HomelandCallModuleScript("HomelandRanchModule", "SyncHomeLandRanchInfosToClient", 0, data.animal_server_id)
      end
    end
  end
  if ret.data.status and AccountManager:getMultiPlayer() == 0 then
    if ret.data.status == 44 then
    elseif ret.data.status == 60 then
      HomelandCallModuleScript("HomelandRanchModule", "spawnNewAnimal", userdata.AnimalServerID, userdata.posX, userdata.posY, userdata.posZ, true)
    elseif ret.data.status == 70 then
      HomelandCallModuleScript("HomelandRanchModule", "destroyHomeLandLives", userdata.AnimalServerID, userdata.ActorID)
      ShowGameTips(GetS(41524), 3)
      return
    end
  else
    ShowGameTips(GetS(41513), 3)
    NewBattlePassEventOnTrigger("homelandfeed")
  end
end

function HomeLandService:RespHomelandFeedFodderErr(ret, userdata)
  ns_error_msg.show(ret, 3, true)
end

function HomeLandService:RespHomelandRankBreedHarvest(ret, userdata)
  HomelandCallModuleScript("HomelandRanchModule", "destroyHomeLandLives", userdata.AnimalServerID, userdata.ActorID)
  HomeLandService:UpdateRankAnimalNumber(-1)
  local itemList = {}
  local data = ret.data
  if data.playing_bag_items and #data.playing_bag_items > 0 then
    for i = 1, #data.playing_bag_items do
      local itemData = {}
      itemData.itemID = data.playing_bag_items[i].item_id
      itemData.num = data.playing_bag_items[i].goods_num
      table.insert(itemList, itemData)
    end
  end
  if data.building_bag_items and 0 < #data.building_bag_items then
    for i = 1, #data.building_bag_items do
      local itemData = {}
      itemData.itemID = data.building_bag_items[i].id
      itemData.num = data.building_bag_items[i].num
      table.insert(itemList, itemData)
    end
  end
  GetInst("UIManager"):GetCtrl("HomeMain"):StartPlayHarvestAnim(itemList)
  for _, v in ipairs(itemList) do
    local itemdef = ItemDefCsv:get(v.itemID)
    if itemdef then
      ShowGameTipsWithoutFilter(GetS(41319, itemdef.Name, v.num))
    end
  end
end

function HomeLandService:RespHomelandRankBreedEnterMature(ret, userdata)
  local animaldata = RankAnimalData()
  local data = ret.data
  animaldata.SeedID = data.animal_seed_id
  animaldata.GrowthTime = data.GrowthTime
  animaldata.FeedTime = data.feed_time or 0
  animaldata.SowTime = data.sow_time
  animaldata.Stage = data.animal_stage
  animaldata.ClientID = tonumber(userdata.ClientID)
  HomelandCallModuleScript("HomelandRanchModule", "updateHomeLandLivesList", userdata.AnimalServerID, animaldata)
  HomelandCallModuleScript("HomelandRanchModule", "spawnNewAnimal", userdata.AnimalServerID, userdata.posX, userdata.posY, userdata.posZ, true)
  HomelandCallModuleScript("HomelandRanchModule", "SyncHomeLandRanchInfosToClient", 0, userdata.AnimalServerID)
end

function HomeLandService:RespHomelandFarmUnlock(ret, userdata)
  local ctrl = GetInst("UIManager"):GetCtrl("FarmlandUnlock")
  ctrl:FreshView(ret.land_num)
  HomelandCallModuleScript("HomelandFarmModule", "updateFarmReclaMationNum", ret.land_num or 0)
  HomelandCallModuleScript("HomelandFarmModule", "initFarmlandUnlockSign", GetS(41509, math.max(ret.land_num - ret.land_num_unlock, 0)))
end

function HomeLandService:ReqOpenGoods()
end

function HomeLandService:UpdateRankAnimalNumber(num)
  local current_rank_info = GetInst("HomeLandDataManager"):getCurrentRankInfo()
  local Animal_Num = current_rank_info.AnimalNum or 0
  if Animal_Num + num > current_rank_info.AnimalMaxNum then
    Animal_Num = current_rank_info.AnimalMaxNum
  elseif Animal_Num + num < 0 then
    Animal_Num = 0
  else
    Animal_Num = Animal_Num + num
  end
  current_rank_info.AnimalNum = Animal_Num
  GetInst("HomeLandDataManager"):setCurrentRankInfo(current_rank_info)
end

function HomeLandService:ReqDrawInfo(seriesid, callback)
  local params = {}
  params.act = "draw_info"
  params.seriesid = seriesid
  local userdata = {}
  userdata.seriesid = seriesid
  userdata.callback = callback
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqDrawInfo")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespDrawInfo(ret, userdata)
  if userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:ReqTryDraw(seriesid, seatid, costItemList, buyNum, callback)
  local params = {}
  params.act = "try_draw"
  params.seriesid = seriesid
  params.seatid = seatid
  params.costitems_list = ""
  params.name = gFunc_urlEscape(AccountManager:getNickName())
  for k, v in pairs(costItemList or {}) do
    if params.costitems_list == "" then
      params.costitems_list = v.sid .. "," .. v.itemId .. "," .. v.num
    else
      params.costitems_list = params.costitems_list .. "," .. v.sid .. "," .. v.itemId .. "," .. v.num
    end
  end
  local userdata = {}
  userdata.seriesid = seriesid
  userdata.seatid = seatid
  userdata.buyNum = buyNum
  userdata.callback = callback
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqTryDraw")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespTryDraw(ret, userdata)
  if userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:ReqBuildingInfo(callback)
  local params = {}
  params.act = "building_info"
  local userdata = {}
  userdata.callback = callback
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqBuildingInfo")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespBuildingInfo(ret, userdata)
  if userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:ReqBuildingExtend(costItemList, callback)
  local params = {}
  params.act = "building_extend"
  params.costitems_list = ""
  for _, v in pairs(costItemList or {}) do
    if params.costitems_list == "" then
      params.costitems_list = v.sid .. "," .. v.itemId .. "," .. v.num
    else
      params.costitems_list = params.costitems_list .. "," .. v.sid .. "," .. v.itemId .. "," .. v.num
    end
  end
  local userdata = {}
  userdata.callback = callback
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqBuildingExtend")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespBuildingExtend(ret, userdata)
  if userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:UseItemByNotHomeLandFunc(player, itemId, num)
  if player:getUin() == AccountManager:getUin() then
    local iteminfo = GetInst("HomeLandDataManager"):GetBackpackItemData(itemId)
    local sid = 0
    if iteminfo and 0 < #iteminfo then
      sid = iteminfo[1].goods_id
      GetInst("HomeLandService"):ReqUsePlayingItem(itemId, sid, num, nil)
    else
      return false
    end
  elseif IsRoomOwner() then
    player:syncUseItemByHomeLand(itemId, num)
  end
  return true
end

function HomeLandService:ReqUsePlayingItem(itemId, sid, num2, callback)
  local pet_name
  local pet_id, pet_state, num, pet_quality = GetInst("PetPlayDataManager"):GetFunctionInfo(itemId)
  print("pet_id, pet_state, pet_quality", pet_id, pet_state, pet_quality, ",itemId=", itemId)
  if 0 < pet_id and pet_state and pet_quality then
    local petDef = DefMgr:getPetDef(pet_id, pet_state, pet_quality)
    if petDef then
      print("petDef.MonsterID", petDef.MonsterID)
      local monsterDef = MonsterCsv:get(petDef.MonsterID)
      pet_name = monsterDef.Name
    end
    num = num or num2
  else
    num = num2
  end
  local params = {}
  params.act = "use_playing_item"
  params.goods_id = sid
  params.goods_num = num
  if pet_name then
    params.petName = pet_name
  end
  print("[HomeLandService:ReqUsePlayingItem]\229\174\182\229\155\173\229\134\133\228\189\191\231\148\168\233\129\147\229\133\183 params is ", params)
  local userdata = {}
  userdata.sid = sid
  userdata.num = num
  userdata.itemId = itemId
  userdata.callbacktype = params.act
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespUsePlayingItem(ret, userdata)
  if ret and ret.ret == 0 then
    local callbacktype = userdata.callbacktype
    if ret.rm_data then
      local tmpRet = {}
      tmpRet.ret = 0
      tmpRet.rm_data = ret.rm_data
      self:ProcessNetworkRespData(tmpRet, callbacktype)
    end
    for k, v in pairs(ret.data or {}) do
      if v and v.ret == 0 then
        self:ProcessNetworkRespData(v, callbacktype)
      end
    end
    local task_notify = ret.task_notify or {}
    if task_notify and next(task_notify) then
      GetInst("HomeLandGuideTaskManager"):TaskNotify(task_notify)
    end
  end
  if userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:ReqUsePlayingItems(listTab, callback)
  local params = {}
  params.act = "use_playing_items"
  params.goods_list = ""
  for k, v in pairs(listTab or {}) do
    if params.goods_list == "" then
      params.goods_list = v.sid .. "_" .. v.num
    else
      params.goods_list = params.goods_list .. "," .. v.sid .. "_" .. v.num
    end
  end
  local userdata = {}
  userdata.callbacktype = params.act
  userdata.goods_list = params.goods_list
  userdata.listTab = listTab
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespUsePlayingItems(ret, userdata)
  if ret and ret.ret == 0 then
    local callbacktype = userdata.callbacktype
    for k, v in pairs(ret.data or {}) do
      if v and v.ret == 0 then
        self:ProcessNetworkRespData(v, callbacktype)
      end
    end
    local task_notify = ret.task_notify or {}
    if task_notify and next(task_notify) then
      GetInst("HomeLandGuideTaskManager"):TaskNotify(task_notify)
    end
  end
  if userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:ReqGetUnlockGroupReward(id, callback)
  local params = {}
  params.act = "get_unlock_groupreward"
  params.groupid = id
  local userdata = {}
  userdata.groupid = id
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespGetUnlockGroupReward(ret, userdata)
  updateItemUnlockInfoGroupRewardById(userdata.groupid, 2)
  if userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:ReqBuildingBagUnlock(id, isMiniBean, itemplace, costItemList, callback)
  local params = {}
  params.act = "building_bag_unlock"
  params.id = id
  params.is_minibean = isMiniBean or false
  params.costitems_list = ""
  for _, v in pairs(costItemList or {}) do
    if params.costitems_list == "" then
      params.costitems_list = v.sid .. "," .. v.itemId .. "," .. v.num .. "," .. itemplace
    else
      params.costitems_list = params.costitems_list .. "," .. v.sid .. "," .. v.itemId .. "," .. v.num .. "," .. itemplace
    end
  end
  local userdata = {}
  userdata.id = id
  userdata.is_minibean = isMiniBean
  userdata.itemplace = itemplace
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ReqPokedexUnlock(id, isMiniDian, itemplace, costItemList, callback)
  local params = {}
  params.act = "building_bag_unlock"
  params.id = id
  params.is_minidian = isMiniDian
  params.costitems_list = ""
  for _, v in pairs(costItemList or {}) do
    if params.costitems_list == "" then
      params.costitems_list = v.sid .. "," .. v.itemId .. "," .. v.num .. "," .. itemplace
    else
      params.costitems_list = params.costitems_list .. "," .. v.sid .. "," .. v.itemId .. "," .. v.num .. "," .. itemplace
    end
  end
  local userdata = {}
  userdata.id = id
  userdata.is_minidian = isMiniDian
  userdata.itemplace = itemplace
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespBuildingBagUnlock(ret, userdata)
  updateItemUnlockInfoItemsById(userdata.id, true)
  BpReportEventOnHold("itembook")
  if userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:ReqBuildingBagUnlockCleanFirstShow(callback)
  local params = {}
  params.act = "building_bag_unlock_clean_firstshow"
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespBuildingBagUnlockCleanFirstShow(ret, userdata)
  if userdata.callback then
    userdata.callback()
  end
end

function HomeLandService:ReqManorData(nField, callback, op_uin)
  local data_field = nField or "all"
  local url = string.format("%s/miniw/manor?act=get_manor_data&data_field=%s", self:Getserver(), data_field)
  if op_uin then
    url = url .. "&op_uin=" .. op_uin
  else
    url = url .. "&op_uin=nil"
  end
  
  local function callback_(ret, userdata)
    self:RespManorData(ret, userdata)
    if type(callback) == "function" then
      callback(ret, userdata)
    end
  end
  
  url = url .. "&" .. http_getS1Map(true)
  local session_id = get_session_id()
  local log_id = get_log_id()
  local scene_id = get_scene_id()
  url = url .. "&session_id=" .. session_id .. "&log_id=" .. log_id .. "&scene_id=" .. scene_id
  ns_http.func.rpc(url, callback_, data_field, GetHomeLandHttpPri(), true)
end

function HomeLandService:RespManorData(ret, userdata)
  print("HomeLandService:RespManorData(ret, userdata)")
  print(ret)
  print(userdata)
  if ret then
    if ret.ret ~= 0 then
    end
  else
    ShowGameTipsWithoutFilter(GetS(3516), 3)
    print("@server no reply!!!act=get_manor_data", 3)
  end
end

function HomeLandService:EnterFriendHomeEventReport(op_uin)
  local url = string.format("%s/miniw/manor?act=visit_manor", self:Getserver())
  if op_uin then
    url = url .. "&op_uin=" .. op_uin
  end
  url = url .. "&" .. http_getS1Map(true)
  local session_id = get_session_id()
  local log_id = get_log_id()
  local scene_id = get_scene_id()
  url = url .. "&session_id=" .. session_id .. "&log_id=" .. log_id .. "&scene_id=" .. scene_id
  ns_http.func.rpc(url, nil, nil, nil, true)
end

function HomeLandService:ReqAllPetInfo(callback)
  local params = {}
  params.act = "pet_all_get_info"
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespAllPetInfo(ret, userdata)
  GetInst("HomeLandDataManager"):SetPetUpperLimit(ret.limit)
  GetInst("HomeLandDataManager"):SetAllPetData(ret.data)
  if userdata and userdata.callback then
    userdata.callback(ret.data)
  end
  HomelandCallModuleScript("HomelandPetModule", "clearSummonPet")
  if ret.data then
    local hasFollowPet = false
    for _, v in ipairs(ret.data) do
      local petDef = DefMgr:getPetDef(v.pet_id, v.pet_state, v.pet_quality)
      local monsterDef = MonsterCsv:get(petDef.MonsterID)
      local petData = HomelandPetData()
      petData.MonsterID = petDef.MonsterID
      petData.ServerID = v.pet_server_id
      petData.x = 0
      petData.y = 0
      petData.z = 0
      petData.petName = v.pet_name or monsterDef and monsterDef.Name or ""
      HomelandCallModuleScript("HomelandPetModule", "initHomelandPetInfo", petData)
      if v.pet_play_state == 3 and petDef then
        hasFollowPet = true
        HomelandCallModuleScript("HomelandPetModule", "setSummonPet", v.pet_server_id, petDef.MonsterID, v.pet_id, v.pet_state, v.pet_quality, v.pet_name or monsterDef and monsterDef.Name or "")
      end
    end
    if not hasFollowPet then
      HomelandCallModuleScript("HomelandPetModule", "setSummonPet", "", 0, 0, 0, 0, "")
    end
    HomelandCallModuleScript("HomelandCommonModule", "loadHomeLandFBS")
  end
end

function HomeLandService:ReqFriendAllPetInfo(callback, uin)
  local params = {}
  params.act = "get_all_pet_info_by_uin"
  params.op_uin = uin
  local userdata = {}
  userdata.callback = callback
  userdata.uin = uin
  self:RequestHomeNetwork(params, params.act, userdata, uin)
end

function HomeLandService:RespFriendAllPetInfo(ret, userdata)
  GetInst("HomeLandDataManager"):SetFriendAllPetData(ret.data)
  GetInst("HomeLandDataManager"):SetFriendPetUpperLimit(ret.limit)
  if userdata and userdata.callback then
    userdata.callback(ret.data)
  end
end

function HomeLandService:ReqSynthesisPet(goodsid, goodsnum, callback)
  local params = {}
  params.act = "pet_synthesis"
  params.goods_id = goodsid
  params.goods_num = goodsnum
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespSynthesisPet(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data)
  end
end

function HomeLandService:ReqPetDevelopment(pet_serverid, callback)
  local params = {}
  params.act = "pet_development"
  params.pet_server_id = pet_serverid
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqPetEvolution(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data)
  end
end

function HomeLandService:ReqPetRelease(pet_serverid, callback)
  local params = {}
  params.act = "pet_free"
  params.pet_server_id = pet_serverid
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqPetRelease(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data, ret.pet_server_id)
  end
end

function HomeLandService:ReqPetGroom(pet_serverid, goods_id, goods_num, action, callback)
  local params = {}
  params.act = "pet_training"
  params.pet_server_id = pet_serverid
  params.goods_id = goods_id
  params.goods_num = goods_num
  params.action = action or 0
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqPetGroom(ret, userdata)
  if userdata and userdata.callback then
    if ret.data then
      ret.data.action = ret.action
    end
    userdata.callback(ret.data)
  end
end

function HomeLandService:ReqAllPetExploreInfo(callback, uin)
  local params = {}
  if uin then
    params.act = "get_all_pet_explore_info_by_uin"
    params.op_uin = uin
  else
    params.act = "get_all_pet_explore_info"
  end
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqAllPetExploreInfo(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data, ret.explore_list)
  end
end

function HomeLandService:ReqPetExploreStartInfo(callback, serial_num, explore_id, pet_server_id, explore_goods, feed_goods_list)
  local params = {}
  params.act = "pet_explore_start"
  params.serial_num = serial_num
  params.explore_id = explore_id
  params.pet_server_id = pet_server_id
  if explore_goods then
    params.explore_goods = explore_goods
  end
  if feed_goods_list then
    params.feed_goods_list = feed_goods_list
  end
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqPetExploreStartInfo(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data, ret.pet_info)
  end
end

function HomeLandService:ReqPetExploreEndInfo(explore_id, serial_num, callback)
  local params = {}
  params.act = "pet_explore_end"
  params.explore_id = explore_id
  params.serial_num = serial_num
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqPetExploreEndInfo(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data, ret.pet_info, ret.explore_list, ret.exp, ret.completely)
  end
  print("my_print ResqPetExploreEndInfo:", TableToStr(ret))
  print("my_print ResqPetExploreEndInfo:", ret.exp, ret.completely)
end

function HomeLandService:ReqPetFeed(pet_server_id, goods_id, goods_num)
  local params = {}
  params.act = "pet_feed"
  params.pet_server_id = pet_server_id
  params.goods_id = goods_id
  params.goods_num = goods_num
  local userdata = {}
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqPetFeed(ret, userdata)
  if ret and ret.data and ret.data.pet_server_id then
    GetInst("HomeLandDataManager"):UpdatePetData(ret.data)
    HomelandCallModuleScript("HomelandPetModule", "feedPet", ret.data.pet_server_id)
  end
end

function HomeLandService:ReqSummonPet(pet_server_id, pet_carry_state, callback, userdatas)
  local params = {}
  params.act = "pet_carry"
  params.pet_server_id = pet_server_id
  params.pet_carry_state = pet_carry_state
  local userdata = userdatas or {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqSummonPet(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data)
  end
  if userdata.CarryState == 3 then
    GetInst("HomeLandDataManager"):UpdatePetDataCarryState(HomelandCallModuleScript("HomelandPetModule", "getSummonPet"), 0)
    GetInst("HomeLandDataManager"):UpdatePetDataCarryState(userdata.Serverid, 3)
  elseif userdata.CarryState == 0 then
    GetInst("HomeLandDataManager"):UpdatePetDataCarryState(userdata.Serverid, 0)
  end
  local monsterDef = MonsterCsv:get(userdata.MonsterID)
  if monsterDef or userdata.MonsterID == 0 then
    CurMainPlayer:summonPet(userdata.MonsterID, userdata.Serverid, userdata.Petid, userdata.PetState, userdata.PetQuality, userdata.PetName or monsterDef and monsterDef.Name or "")
    if userdata.CarryState == 3 then
      ShowGameTipsWithoutFilter(GetS(41694, userdata.PetName), 3)
    end
  end
end

function HomeLandService:ReqProducerInfo(subType, craftType)
  local params = {}
  params.act = "craft_info"
  params.craft = 1
  params.secondtabs = subType
  local userdata = {}
  userdata.subType = subType
  userdata.craftType = craftType
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqProducerInfo")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqProducerInfo(ret, userdata)
  if ret then
    if userdata.craftType == "stove" then
      GetInst("UIManager"):GetCtrl("HomelandStove"):OnNotifyUnlockDataComplete(ret.data, userdata)
    elseif userdata.craftType == "fodder" then
      GetInst("UIManager"):GetCtrl("HomelandFodder"):OnNotifyUnlockDataComplete(ret.data, userdata)
    elseif userdata.craftType == "disassemble" then
      GetInst("MiniUIManager"):GetUI("MiniUIFurnitureMain"):OnNotifyUnlockDataComplete(ret.data, userdata)
    else
      GetInst("UIManager"):GetCtrl("HomeProducer"):OnNotifyUnlockDataComplete(ret.data, userdata)
    end
  end
end

function HomeLandService:ReqSpecialFurnitureInfo(shopType, tradeType, subType, craftType, owneruin)
  local params = {}
  params.act = "shop_info"
  params.trade = string.format("%d_%d_%d", shopType, tradeType, subType)
  if owneruin ~= "" then
    params.home_id = owneruin
  end
  local userdata = {}
  userdata.craftType = craftType
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqSpecialFurnitureInfo")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ReqProducerAsk(itemid, list, r_items, craftType, costType, costNum, num, level)
  local params = {}
  params.act = "craft_ask"
  params.id = itemid
  params.num = num or 1
  params.costitems_list = list
  params.cooking_bench_level = level or 1
  local userdata = {}
  userdata.removeItems = r_items
  userdata.craftType = craftType
  userdata.costType = costType
  userdata.costNum = costNum
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqProducerAsk")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqProducerAsk(ret, userdata)
  if ret then
    if userdata.craftType == "stove" then
      GetInst("UIManager"):GetCtrl("HomelandStove"):OnNotifyProducerSucceed(ret.data, userdata)
    elseif userdata.craftType == "fodder" then
      GetInst("UIManager"):GetCtrl("HomelandFodder"):OnNotifyProducerSucceed(ret.data, userdata)
    else
      GetInst("UIManager"):GetCtrl("HomeProducer"):OnNotifyProducerSucceed(ret.data, userdata)
    end
  end
end

function HomeLandService:ReqDismantleAsk(itemid, list, r_items, craftType, costType, costNum, num)
  local params = {}
  params.act = "dismantle_ask"
  params.id = itemid
  params.num = num or 1
  params.costitems_list = list
  local userdata = {}
  userdata.removeItems = r_items
  userdata.craftType = craftType
  userdata.costType = costType
  userdata.costNum = costNum
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqDismantleAsk")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqDismantleAsk(ret, userdata)
  if ret and ret.ret == 0 then
    GetInst("MiniUIManager"):GetUI("MiniUIFurnitureMain"):OnNotifyDismantleSucceed(ret.data, userdata)
  end
end

function HomeLandService:ResqDismantleAskErr(ret, userdata)
  if ret and ret.ret ~= 0 then
    GetInst("MiniUIManager"):GetUI("MiniUIFurnitureMain"):OnNotifyDismantleFailed(ret.data, userdata)
  end
end

function HomeLandService:RespErrorProducerAsk(ret, userdata)
  if not ret or userdata.craftType == "stove" then
  elseif userdata.craftType == "fodder" then
  else
    GetInst("UIManager"):GetCtrl("HomeProducer"):OnNotifyProducerError(ret.data, userdata)
  end
  ns_error_msg.show(ret, 3, true)
end

function HomeLandService:ReqCollectUnlockInfo(uin)
  local params = {}
  if uin then
    params.act = "collect_book_info_by_uin"
    params.op_uin = uin
  else
    params.act = "collect_book_info"
  end
  params.all = 1
  local userdata = {}
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqCollectUnlockInfo")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespCollectUnlockInfo(ret, userdata)
  if ret and ret.data then
    GetInst("UIManager"):GetCtrl("HomelandArchive"):getArchiveInfoCallback(ret.data)
  end
end

function HomeLandService:RespHomelandGetDrawNotice(ret, userdata)
  print("[my_print]:RespHomelandGetDrawNotice-:", TableToStr(ret))
  if ret and ret.ret == 0 then
    local data = ret.data or ""
    
    local function StringToTable(str)
      local _result = loadstring("return " .. str)
      return _result()
    end
    
    if type(ret.data) == "string" then
      data = StringToTable(ret.data or "")
    end
    local notis = data.notis or {}
    local len = #notis
    local tempNotis = {}
    for i = len, 1, -1 do
      table.insert(tempNotis, data.notis[i])
    end
    local tempPrizePlayerList = {}
    for i = 1, len do
      local notice = tempNotis[i]
      local _, _, name, itemId, num, rank = string.find(notice, "(.+),(.+),(.+),(.+)")
      local node = {}
      node.name = name and unescape(name) or ""
      node.itemId = itemId and tonumber(itemId) or 0
      node.itemNum = num and tonumber(num) or 0
      node.rank = rank and tonumber(rank) or 0
      local homeDef = DefMgr:getHomeItemDef(node.itemId)
      if homeDef and homeDef.Quality and (homeDef.Quality == 2 or homeDef.Quality == 3) then
        table.insert(tempPrizePlayerList, node)
      end
    end
    GetInst("HomeLandDataManager"):SetPrizeNotices({
      notis = tempPrizePlayerList,
      pos = data.pos or 0
    })
  end
  if userdata.callback then
    userdata.callback()
  end
end

function HomeLandService:ReqFarmShopItemList(shopType, tradeType, subType, callback, homeId, recipe)
  local params = {}
  params.act = "shop_info"
  params.trade = string.format("%d_%d_%d", shopType, tradeType, subType)
  if homeId then
    params.home_id = homeId
  end
  if recipe then
    params.is_every_recipe = recipe
  end
  local userdata = {}
  userdata.callback = callback
  userdata.subType = subType
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqFarmShopItemList")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespFarmShopItemList(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(userdata.subType, ret.data, ret.manorcoin)
  end
  if ret.ret == 0 and userdata.craftType == "specialfurniture" then
    GetInst("MiniUIManager"):GetUI("MiniUISpecialFurnitureMain"):OnNotifySpecialFurnitureInfoComplete(ret.data, userdata)
  end
end

function HomeLandService:ReqFarmShopBuyItem(shopType, subType, itemid, num, callback)
  local params = {}
  params.act = "shop_buy"
  params.trade = string.format("%d_0_%d", shopType, subType)
  params.shop_id = itemid
  params.shop_num = num
  local userdata = {}
  userdata.callback = callback
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqFarmShopBuyItem")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ReqSpecialShopBuyItem(shopType, subType, itemid, num, callback, owneruin, recipe)
  local params = {}
  params.act = "shop_buy"
  params.trade = string.format("%d_0_%d", shopType, subType)
  params.shop_id = itemid
  params.shop_num = num
  params.is_discount = 1
  if owneruin and owneruin ~= "" then
    params.home_id = owneruin
  end
  if recipe then
    params.is_every_recipe = recipe
  end
  local userdata = {}
  userdata.callback = callback
  ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqSpecialShopBuyItem")
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespFarmShopBuyItem(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data)
  end
end

function HomeLandService:ReqFarmShopSellItem(shopType, subType, itemid, num, manorUin, callback)
  local ret, costItemList = GetInst("HomeLandDataManager"):GetBackpackCostList(itemid, num)
  if ret then
    local params = {}
    params.act = "shop_sell"
    params.trade = string.format("%d_1_%d", shopType, subType)
    params.goods_id = costItemList[1].sid
    params.goods_num = costItemList[1].num
    params.home_id = manorUin
    local userdata = {}
    userdata.callback = callback
    userdata.sid = params.goods_id
    userdata.num = params.goods_num
    userdata.itemid = itemid
    userdata.uin = GetMyUin()
    ShowLoadLoopFrame(true, "file:HomeLandService -- func:ReqFarmShopSellItem")
    self:RequestHomeNetwork(params, params.act, userdata)
  end
end

function HomeLandService:RespFarmShopSellItem(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret, userdata)
  end
end

function HomeLandService:ReqFarmInfo(callback)
  local params = {}
  params.act = "farm_info"
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespFarmInfo(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data)
  end
end

function HomeLandService:ReqFarmUnlock(farmlandId, callback)
  local params = {}
  params.act = "farm_unlock"
  params.farmlandid = farmlandId
  local userdata = {}
  userdata.farmlandid = farmlandId
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ReqNewFarmUnlock(callback)
  local params = {}
  params.act = "farm_unlock_new"
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespFarmUnlock(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.FarmlandID)
  end
end

function HomeLandService:ReqFarmReset(farmlandId, goodsID, callback)
  local params = {}
  params.act = "farm_land_close"
  params.farmlandid = farmlandId
  params.goodsID = goodsID
  local userdata = {}
  userdata.farmlandid = farmlandId
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespFarmReset(ret, userdata)
  local num = 0
  if ret.max_land_num and ret.now_land_num then
    num = ret.max_land_num - ret.now_land_num
  end
  local FarmlandID = userdata.farmlandid
  HomelandCallModuleScript("HomelandFarmModule", "updateFarmReclaMationNum", ret.max_land_num or 0)
  HomelandCallModuleScript("HomelandFarmModule", "resetFarmLand", FarmlandID)
  if ret and ret.toolinfo then
    GetInst("HomeLandDataManager"):UpdatePlayBagItemPropetry(ret.toolinfo)
  end
  local farmNum = DefMgr and DefMgr:getFamrInfoDefNum() or 0
  if 0 < farmNum and FarmlandID < farmNum - 1 then
    HomelandCallModuleScript("HomelandFarmModule", "initFarmlandUnlockSign", GetS(41509, num))
  end
  ShowGameTips(GetS(41523, num), 3)
  standReportEvent("6", "MINI_MY_HOMELAND_FARMING_AREA", "FarmReduce", "click", {standby1 = 1, standby2 = num})
end

function HomeLandService:RespFarmCloseErr(ret, userdata)
  local num = HomelandCallModuleScript("HomelandFarmModule", "getFarmLandNum")
  standReportEvent("6", "MINI_MY_HOMELAND_FARMING_AREA", "FarmReduce", "click", {standby1 = 1, standby2 = num})
  ns_error_msg.show(ret, 3, true)
end

function HomeLandService:ReqFarmOpen(farmlandId, goodsID, callback)
  local params = {}
  params.act = "farm_land_open"
  params.farmlandid = farmlandId
  params.goodsID = goodsID
  local userdata = {}
  userdata.farmlandid = farmlandId
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespFarmOpen(ret, userdata)
  local num = 0
  if ret.max_land_num and ret.now_land_num then
    num = ret.max_land_num - ret.now_land_num
  end
  local FarmlandID = userdata.farmlandid
  HomelandCallModuleScript("HomelandFarmModule", "updateFarmReclaMationNum", ret.max_land_num or 0)
  HomelandCallModuleScript("HomelandFarmModule", "unLockFarmLand", FarmlandID)
  if ret and ret.toolinfo then
    GetInst("HomeLandDataManager"):UpdatePlayBagItemPropetry(ret.toolinfo)
  end
  local farmNum = DefMgr and DefMgr:getFamrInfoDefNum() or 0
  if 0 < farmNum and FarmlandID < farmNum - 1 then
    HomelandCallModuleScript("HomelandFarmModule", "initFarmlandUnlockSign", GetS(41509, num))
  end
  ShowGameTips(GetS(41522, num), 3)
  standReportEvent("6", "MINI_MY_HOMELAND_FARMING_AREA", "FarmAdd", "click", {
    standby1 = 1,
    standby2 = ret.max_land_num
  })
end

function HomeLandService:RespFarmOpenErr(ret, userdata)
  local num = HomelandCallModuleScript("HomelandFarmModule", "getFarmLandNum")
  standReportEvent("6", "MINI_MY_HOMELAND_FARMING_AREA", "FarmAdd", "click", {standby1 = 0, standby2 = num})
  ns_error_msg.show(ret, 3, true)
end

function HomeLandService:ReqFarmPlant(farmlandId, seed_server_id, seedId, callback)
  local params = {}
  params.act = "farm_sow_seed"
  params.farmlandid = farmlandId
  params.corp_seed_id = seed_server_id
  local userdata = {}
  userdata.farmlandid = farmlandId
  userdata.callback = callback
  userdata.seed_server_id = seed_server_id
  userdata.seedID = seedId
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespFarmPlant(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data)
  end
end

function HomeLandService:ReqFarmFertilize(seed_server_id, manure_server_id, manure_id, manure_num, callback)
  local params = {}
  params.act = "farm_fertilization"
  params.seed_server_id = seed_server_id
  params.manure_id = manure_server_id
  params.manure_num = manure_num
  local userdata = {}
  userdata.manure_id = manure_id
  userdata.manure_server_id = manure_server_id
  userdata.num = manure_num
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespFarmFertilize(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data)
  end
end

function HomeLandService:ReqFarmHarvest(farmlandId, seed_server_id, callback)
  local params = {}
  params.act = "farm_harvest"
  params.seed_server_id = seed_server_id
  params.farmlandid = farmlandId
  local userdata = {}
  userdata.callback = callback
  userdata.farmlandId = farmlandId
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespFarmHarvest(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data, userdata.farmlandId)
  end
end

function HomeLandService:ReqFarmlandChangeState(farmlandId, seed_server_id, callback)
  local params = {}
  params.act = "farm_change_state"
  params.seed_server_id_list = seed_server_id
  local userdata = {}
  userdata.callback = callback
  userdata.farmlandId = farmlandId
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespFarmlandChangeState(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data, userdata.farmlandId)
  end
end

function HomeLandService:ReqPrayInfo(uin)
  local params = {}
  params.act = "prayer_info"
  local userdata = {}
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqPrayInfo(ret, userdata)
  print("ResqPrayInfoResqPrayInfo", ret)
  if ret and ret.data and ret.data.tree then
    local owner = ret.data.tree.owner
    local stage = ret.data.tree.stage
    local id = ret.data.tree.tree_server_id
    SendTreeDataToClinet(stage, id, tonumber(owner))
    UpdateTreeData(ret.data.tree, true)
  end
end

function HomeLandService:ResqErrorPrayInfo(ret, userdata)
  SendTreeDataToClinet(-1, "", 0)
end

function HomeLandService:ReqPrayUpdate(id)
  local params = {}
  params.act = "prayer_update"
  params.tree_server_id = id
  local userdata = {}
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqPrayUpdate(ret, userdata)
  if ret and ret.data and ret.data then
    UpdateTreeData(ret.data)
  end
end

function HomeLandService:ResqErrorPrayUpdate(ret, userdata)
  SendTreeDataToClinet(-1, "", 0)
  ns_error_msg.show(ret, 3)
end

function HomeLandService:ReqPrayTreeOpen(id)
  local params = {}
  params.act = "prayer_tree_open"
  params.tree_server_id = id
  local userdata = {}
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqPrayTreeOpen(ret, userdata)
  if ret and ret.data and ret.data then
    UpdateTreeData(ret.data)
  end
end

function HomeLandService:ReqPrayTreeClose(id)
  local params = {}
  params.act = "prayer_tree_close"
  params.tree_server_id = id
  local userdata = {}
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqPrayTreeClose(ret, userdata)
  if ret and ret.data and ret.data then
    UpdateTreeData(ret.data)
  end
end

function HomeLandService:ReqPrayOp(id, uin)
  local params = {}
  params.act = "prayer_tree_op"
  params.tree_server_id = id
  params.op_uin = uin
  local userdata = {}
  userdata.op_uin = uin
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqPrayOp(ret, userdata)
  if ret and ret.msg == "ok" then
    ShowGameTipsWithoutFilter(GetS(41303), 3)
  end
end

function HomeLandService:ReqSetHomeLandManorOperation(paramsTable)
  paramsTable = paramsTable or {}
  local params = {}
  params.act = "set_manor_operation"
  params.online_access = paramsTable.online_access
  local userdata = {}
  userdata.op_uin = paramsTable.op_uin
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqSetHomeLandManorOperation(ret, userdata)
  print("HomeLandService:ResqSetHomeLandManorOperation->", tostring(HomeLandSysSetCall))
  if HomeLandSysSetCall then
    HomeLandSysSetCall("ResqSetHomeLandManorOperation", ret, userdata)
  end
end

function HomeLandService:ReqSetHomeLandManorData(paramsTable)
  local params = paramsTable
  params.act = "set_manor_data"
  self:RequestHomeNetwork(params, params.act, paramsTable)
end

function HomeLandService:ReqPetReleaseByBag(goods_id, goods_num, callback)
  local params = {}
  params.act = "pet_free_by_bag"
  params.goods_id = goods_id
  params.goods_num = goods_num
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqPetReleaseByBag(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data)
  end
end

function HomeLandService:ReqRecoverCropOrAnimal(itemID, serverID, toolID, goodsID, objID, farmID, callback)
  local params = {}
  params.act = "recycle_goods"
  params.serverID = serverID
  params.toolID = toolID
  params.goodsID = goodsID
  params.farmID = farmID
  local userdata = {}
  userdata.callback = callback
  userdata.itemID = itemID
  userdata.objID = objID
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:ResqRecoverCropOrAnimal(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data, ret.toolinfo, userdata)
  end
end

function HomeLandService:ReqMysticalBusinessManInfo(opUin, callback)
  local params = {}
  params.act = "get_mystical_info_by_uin"
  params.op_uin = opUin
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespMysticalBusinessManInfo(ret, userdata)
  if userdata and userdata.callback then
    userdata.callback(ret.data)
  end
end

function HomeLandService:ResqRecoverCropOrAnimalErr(ret, userdata)
end

function HomeLandService:ReqTaskInfo(callback)
  local params = {}
  params.act = "task_info"
  params.all = 1
  local userdata = {}
  userdata.callback = callback
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespTaskInfo(ret, userdata)
  GetInst("HomeLandGuideTaskManager"):NotifyRspTaskInfo(ret.data)
end

function HomeLandService:ReqTaskFinishInfo(id, v)
  local params = {}
  params.act = "task_finish"
  params.id = id
  if v then
    params.value = v
  end
  local userdata = {}
  userdata.id = id
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespTaskTaskFinish(ret, userdata)
  GetInst("HomeLandGuideTaskManager"):NotifyRspTaskFinish(ret, userdata)
end

function HomeLandService:RespTaskTaskFinishErr(ret, userdata)
end

function HomeLandService:ReqTaskCommit(id)
  local params = {}
  params.act = "task_commit"
  params.id = id
  local userdata = {}
  userdata.id = id
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespTaskCommit(ret, userdata)
  GetInst("HomeLandGuideTaskManager"):NotifyRspTaskCommit(ret.data, userdata)
end

function HomeLandService:RespTaskCommitErr(ret, userdata)
end

function HomeLandService:ReqHomelandTaskGiveup(id)
  local params = {}
  params.act = "task_giveup"
  params.id = id
  local userdata = {}
  userdata.id = id
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespHomelandTaskGiveup(ret, userdata)
  if ret and ret.msg == "success" then
    GetInst("HomeLandGuideTaskManager"):UpdateDailyGiveupNum(userdata.id)
    standReportEvent("631", "MINI_MY_HOMELAND_DAILYTASKLIST", "Task", "click", {
      standby1 = userdata.id,
      standby2 = 0
    })
    GetInst("MiniUIManager"):CloseUI("MiniUITaskMain")
  end
end

function HomeLandService:ReqHomelandTaskSetDaily(id)
  local params = {}
  params.act = "task_set_daily_showid"
  params.id = id
  local userdata = {}
  userdata.id = id
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespHomelandTaskSetDaily(ret, userdata)
  if ret and ret.msg == "success" then
    local id = userdata.id
    GetInst("HomeLandGuideTaskManager"):UpdateDailySetDaily(id)
    standReportEvent("631", "MINI_MY_HOMELAND_DAILYTASKLIST", "Task", "click", {standby1 = id, standby2 = 1})
    standReportEvent("631", "MINI_MY_HOMELAND_DAILYTASK", "TaskList", "click", {standby1 = id})
    GetInst("MiniUIManager"):CloseUI("MiniUITaskMain")
  end
end

function HomeLandService:ReqHomelandGetUpgradeAward(level, subType)
  local params = {}
  params.act = "get_upgrade_award"
  params.get_level = level
  local userdata = {}
  userdata.level = level
  userdata.type = subType
  self:RequestHomeNetwork(params, params.act, userdata)
end

function HomeLandService:RespHomelandGetUpgradeAward(ret, userdata)
  if ret and userdata.subType == "homeLevel" then
    GetInst("UIManager"):GetCtrl("HomeLevel"):OnNotifyAwardSucc(ret.data, userdata)
  end
end
