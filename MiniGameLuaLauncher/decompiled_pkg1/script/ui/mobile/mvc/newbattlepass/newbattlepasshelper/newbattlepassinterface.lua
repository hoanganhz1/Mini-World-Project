local function CheckTable(tab)
  local bTable = type(tab) == "table"
  
  return bTable
end

function LoadBattlePassBasicConf(isReLoad)
  if not (not isReLoad and ns_battle_pass_conf) or not ns_battle_pass_conf.battle_pass then
    WWW_file_battle_pass_config()
  end
end

function NewBattlePass_IsCanOpenBP(isClick)
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  if not BPDataMgr:GetBPConfBySeasonId() then
    if isClick then
      ShowLoadLoopFrame(true, "LoadBattlePassBasicConf loading")
    end
    LoadBattlePassBasicConf()
    local waitTime = 0
    while true do
      if not (not BPDataMgr:GetBPConfBySeasonId() and waitTime < 10) or BPDataMgr:GetBPConfBySeasonId() then
        break
      end
      threadpool:wait(0.1)
      waitTime = waitTime + 1
    end
    if isClick then
      ShowLoadLoopFrame(false)
    end
    if not ns_battle_pass_conf.battle_pass then
      print("LoadBattlePassBasicConf error")
      if isClick then
        ShowGameTipsWithoutFilter(GetS(35206))
      end
      return false
    end
  end
  if not BPDataMgr:IsCurSeasonOpen() then
    if isClick then
      ShowGameTipsWithoutFilter(GetS(55787))
    end
    return false
  end
  if not BPDataMgr:GetBPPlayerInfo() then
    GetInst("NewBattlePassDataManager"):ResetBPPlayerInfo()
    GetInst("NewBattlePassService"):LoadBattlePassSeasonInfo(isClick, true)
  end
  local wait = 1
  while true do
    if not (wait < 10) or BPDataMgr:GetBPPlayerInfo() or BPDataMgr:GetBPPlayerInfo() then
      break
    end
    threadpool:wait(0.5)
    wait = wait + 1
  end
  if not BPDataMgr:GetBPPlayerInfo() and (not g_HttpMergeData.get_season_info or not g_HttpMergeData.get_season_info.data) then
    print("LoadBattlePassSeasonInfo_error")
    if isClick then
      ShowGameTipsWithoutFilter(GetS(35206))
    end
    return false
  end
  local configCurSeasonId = BPDataMgr:GetCurSeasonId()
  local playerCurSeasonId, name = BPDataMgr:GetBPSeasonInfo()
  if playerCurSeasonId == nil then
    return false
  end
  if configCurSeasonId == 0 or playerCurSeasonId == 0 or configCurSeasonId ~= playerCurSeasonId then
    print("LoadBattlePassSeasonInfo_error", playerCurSeasonId, configCurSeasonId)
    if isClick then
      ShowGameTipsWithoutFilter(GetS(32218))
    end
    return false
  end
  return true
end

function NewBattlePass_SwitchChildPanel(openUiName, closeUIName, param)
  if closeUIName and getglobal(closeUIName) then
    GetInst("UIManager"):Close(closeUIName)
  end
  if openUiName and getglobal(openUiName) then
    GetInst("UIManager"):Open(openUiName, param)
  end
end

function CheckBPNewSeasonIsNeedPopUp()
  if ns_shop_config2.battle_pass_sell and check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    local isNeedPopUp = false
    local curTime = getServerNow()
    local eject = ns_shop_config2.battle_pass_sell.eject
    local lastPopupTime = getkv("BPNewSeasonShowTime") or 0
    local MINUTE = 60
    local HOUR = MINUTE * 60
    local DAY = HOUR * 24
    local WEEK = DAY * 7
    if not eject or eject == 0 then
    elseif eject == 1 then
      local curSeasonInfo = GetInst("NewBattlePassDataManager"):GetBPConfBySeasonId()
      if curTime >= curSeasonInfo.OpenTime and curTime < curSeasonInfo.EndTime and lastPopupTime < curSeasonInfo.OpenTime then
        isNeedPopUp = true
      end
    elseif eject == 2 then
      if WEEK <= curTime - lastPopupTime then
        isNeedPopUp = true
      else
        local week = os.date("%W", curTime)
        local lastWeek = os.date("%W", lastPopupTime)
        if week ~= lastWeek then
          isNeedPopUp = true
        end
      end
    elseif eject == 3 then
      if DAY <= curTime - lastPopupTime then
        isNeedPopUp = true
      else
        local day = os.date("%d", curTime)
        local lastDay = os.date("%d", lastPopupTime)
        if day ~= lastDay then
          isNeedPopUp = true
        end
      end
    elseif eject == 4 then
      local year = os.date("%Y", curTime)
      local lastYear = os.date("%Y", lastPopupTime)
      if year > lastYear then
        isNeedPopUp = true
      elseif year ~= lastYear then
        local month = os.date("%m", curTime)
        local lastMouth = os.date("%m", lastPopupTime)
        if month > lastMouth then
          isNeedPopUp = true
        end
      end
    end
    local isOpening = GetInst("NewBattlePassDataManager"):IsCurSeasonOpen()
    if isNeedPopUp and isOpening then
      setkv("BPNewSeasonShowTime", curTime)
      GetInst("UIManager"):Open("NewBPSeasonShow")
    end
  end
end

function NewBattlePass_getActorBody()
  if getglobal("NewBattlePass"):IsShown() and GetInst("UIManager"):GetCtrl("NewBattlePass") then
    return GetInst("UIManager"):GetCtrl("NewBattlePass").view:getActorBody()
  end
end

function NewBattlePass_ShowRewardInfo(type, rewardData, id)
  if rewardData and getglobal("NewBattlePass"):IsShown() and GetInst("UIManager"):GetCtrl("NewBattlePass") then
    GetInst("UIManager"):GetCtrl("NewBattlePass").view:ShowRewardInfo(type, rewardData, id)
  end
end

function NewBattlePass_BuyBPCardSuccessCallBack()
  IsHandleBuyBPCardSuccessCallBack = true
  GetInst("UIManager"):GetCtrl("NewBattlePass"):BuyBPCardSuccessCallBack()
  if GetNewBpABResult() then
    GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl"):BuyBPCardSuccessCallBack()
  end
end

function NewBattlePass_AddExpSuccessCallBack(exp)
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  local beforeLevel = BPDataMgr:GetBPPlayerCurLevel()
  BPDataMgr:SetBPPlayerExp(exp)
  BPDataMgr:UpdateBPPlayerExpAndLevel(true)
  if getglobal("NewBattlePass"):IsShown() then
    GetInst("UIManager"):GetCtrl("NewBattlePass"):UpdateBPPlayerInfo()
  end
  if GetNewBpABResult() then
    local ui = GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl")
    ui:ShowSeasonInfo()
  end
  if getglobal("NewBattlePassReward"):IsShown() or GetNewBpABResult() then
    GetInst("NewBattlePassService"):GetBPPlayerSeasonRewardInfo()
  end
  local curLevel = BPDataMgr:GetBPPlayerCurLevel()
  if beforeLevel < curLevel and not getglobal("NewBPLevelUp"):IsShown() then
    GetInst("UIManager"):Open("NewBPLevelUp")
  end
end

function GetShouldShowModel(rewardData, bHasCard, curlevel)
  local modeldata, lv, state
  local inst = GetInst("NewBattlePassDataManager")
  local temp = {}
  for level, data in pairs(rewardData) do
    if data.PayReward then
      for key, value in pairs(data.PayReward) do
        if value.ItemType == 1 then
          table.insert(temp, {
            Level = data.Level,
            Data = value,
            ID = key
          })
        end
      end
    end
    if data.AddedReward then
      for key, value in pairs(data.AddedReward) do
        local str = split(data.ItemType or "", ",")
        for index = 1, #str do
          if tonumber(str[index]) == 1 then
            table.insert(temp, {
              Level = data.Level,
              Data = value,
              ID = key
            })
          end
        end
      end
    end
  end
  if not bHasCard then
    state = inst:GetBPPlayerRewardStateByLevel(temp[1].Level, temp[1].ID)
    return temp[1].Data, temp[1].Level, state
  elseif curlevel > temp[#temp].Level then
    state = inst:GetBPPlayerRewardStateByLevel(temp[#temp].Level, temp[#temp].ID)
    return temp[#temp].Data, temp[#temp].Level, state
  else
    for index = 1, #temp do
      state = inst:GetBPPlayerRewardStateByLevel(temp[index].Level, temp[index].ID)
      if curlevel <= temp[index].Level and state ~= 1 then
        modeldata = temp[index].Data
        lv = temp[index].Level
      end
    end
  end
  return modeldata, lv, state
end

local t_ReportNewBattlePassCache = {NewBattlePassTimerId = nil}

function CheckNewBPHoldTask()
  if mapservice and mapservice.unlockedModsPulled then
    BpReportEventOnHold("materialmod", true)
  elseif #mapservice.materialmods == 0 then
    function RespNewBPMaterialMods(ret)
      ns_data.server_plugin = ret
      
      RespMaterialMods(ns_data.server_plugin)
      ReqUnlockedMaterialMods()
    end
    
    ReqMaterialMods(RespNewBPMaterialMods)
  else
    ReqUnlockedMaterialMods()
  end
  if ns_data.itemUnlockedInfo and next(ns_data.itemUnlockedInfo) then
    BpReportEventOnHold("itembook", true)
  else
    WWW_get_building_bag_unlock_info()
  end
  local idCardInfo = AccountManager:idcard_info()
  if idCardInfo then
    BpReportEventOnHold("authid", true)
  end
  if AccountManager.hasBindedEmail and AccountManager:hasBindedEmail() == 1 then
    BpReportEventOnHold("authmail", true)
  end
  if AccountManager.hasBindedPhone and AccountManager:hasBindedPhone() == 1 then
    BpReportEventOnHold("authphone", true)
  end
  BpReportEventOnHold("myfriendnum", true)
end

function BpReportEventOnHold(sType, isAll)
  local t_TaskTypeId = {
    materialmod = 203,
    itembook = 303,
    authid = 401,
    authphone = 402,
    authmail = 403,
    myfriendnum = 803
  }
  local num = 0
  local iType = 2
  local taskTypeId
  if isAll then
    if sType == "materialmod" then
      if mapservice and CheckTable(mapservice.unlockedModUuids) then
        for key, value in pairs(mapservice.unlockedModUuids) do
          if value then
            num = num + 1
          end
        end
      else
        return
      end
    elseif sType == "itembook" then
      if ns_data.itemUnlockedInfo and CheckTable(ns_data.itemUnlockedInfo.items) then
        for key, value in pairs(ns_data.itemUnlockedInfo.items or {}) do
          if value == true then
            num = num + 1
          end
        end
      else
        return
      end
    elseif sType == "myfriendnum" then
      if friendservice and CheckTable(friendservice.myfrienduins) then
        for key, value in pairs(friendservice.myfrienduins) do
          num = num + 1
        end
      else
        return
      end
    elseif sType == "authid" or sType == "authphone" or sType == "authmail" then
      num = 1
    end
  else
    num = 1
    iType = 1
  end
  if t_TaskTypeId[sType] and 0 < num then
    ReportNewBattlePassEvent(t_TaskTypeId[sType], num, iType)
  end
end

function OpenNewBPPersistentTask()
  ReportNewBattlePassEvent(602, 0, 1)
end

function OpenNewBPPersistentTaskInGame()
  if not CurWorld then
    return
  end
  if not _G.BPPersistentWork then
    _G.BPPersistentWork = true
    threadpool:work(function()
      while ClientCurGame and ClientCurGame:isInGame() do
        threadpool:wait(3)
        BPReportPlayerMove()
        BpReportSurviveDay()
      end
      _G.BPPersistentWork = nil
    end)
  end
end

function CloseNewBPPersistentTaskInGame()
  t_ReportNewBattlePassCache.LastPos = nil
  t_ReportNewBattlePassCache.LastSurviveDay = nil
  t_ReportNewBattlePassCache.SneakStartTime = nil
end

function NewBattlePassEventOnTrigger(sType, val, extendData)
  if sType == "WeatherChanged" then
    if val == 1 then
      ReportNewBattlePassEvent(115, 1, 1)
    elseif val == 2 then
      ReportNewBattlePassEvent(114, 1, 1)
    end
  elseif sType == "fall" then
    ReportNewBattlePassEvent(121, 1, 1)
    if val == 1 then
      ReportNewBattlePassEvent(122, 1, 1)
    end
  elseif sType == "interactactor" then
    BpReportInteractActor(val, extendData)
  elseif sType == "ondie" then
    BpReportOnDie(val)
  elseif sType == "tamedvillage" then
    ReportNewBattlePassEvent(126, 1, 1)
  elseif sType == "tamedmob" then
    BpReportTameMob(val)
  elseif sType == "feed" then
    BpReportFeedMob(val, extendData)
  elseif sType == "Craft" then
    BpReportCraft(val, extendData)
  elseif sType == "eatfood" then
    ReportNewBattlePassEvent(141, 1, 1)
  elseif sType == "starchange" then
    if 0 < val then
      ReportNewBattlePassEvent(151, val, 1)
    elseif val < 0 then
      ReportNewBattlePassEvent(152, -val, 1)
    end
  elseif sType == "sendchat" then
    ReportNewBattlePassEvent(153, 1, 1)
  elseif sType == "playact" then
    ReportNewBattlePassEvent(154, 1, 1)
  elseif sType == "horseegg" then
    ReportNewBattlePassEvent(130, 1, 1)
  elseif sType == "homechestwater" then
    ReportNewBattlePassEvent(301, 1, 1)
  elseif sType == "homechestworms" then
    ReportNewBattlePassEvent(302, 1, 1)
  elseif sType == "downloadmap" then
    ReportNewBattlePassEvent(201, 1, 1)
  elseif sType == "collectmap" then
    ReportNewBattlePassEvent(202, 1, 1)
  elseif sType == "pickupitem" then
    BpReportPickUpItem(val, extendData)
  elseif sType == "homelandplant" then
    BpReportHomelandPlant(val)
  elseif sType == "homelandbreed" then
    ReportNewBattlePassEvent(308, 1, 1)
  elseif sType == "homelandfeed" then
    ReportNewBattlePassEvent(309, 1, 1)
  elseif sType == "petexplore" then
    ReportNewBattlePassEvent(310, 1, 1)
  elseif sType == "adwatch" then
    ReportNewBattlePassEvent(501, 1, 1)
  elseif sType == "openfruit" then
    if val then
      ReportNewBattlePassEvent(505, val, 1)
    else
      ReportNewBattlePassEvent(505, 1, 1)
    end
  elseif sType == "opengoldfruit" then
    if val then
      ReportNewBattlePassEvent(506, val, 1)
    else
      ReportNewBattlePassEvent(506, 1, 1)
    end
  elseif sType == "mulgame" then
    ReportNewBattlePassEvent(701, 1, 1)
  elseif sType == "deliverhunk" then
    ReportNewBattlePassEvent(702, 1, 1)
  elseif sType == "publish" then
    ReportNewBattlePassEvent(801, 1, 1)
  elseif sType == "prize" then
    ReportNewBattlePassEvent(802, 1, 1)
  elseif sType == "share" then
    ReportNewBattlePassEvent(804, 1, 1)
  elseif sType == "visitplayerCenter" then
    ReportNewBattlePassEvent(805, 1, 1)
  elseif sType == "buyitembynpc" then
    ReportNewBattlePassEvent(124, 1, 1)
  end
end

function NewBattlePass_CheckIsUpgradeCanShow(isFromMiniLobby)
  local config = ns_shop_config2.BattlepassNotice
  if not (config and config.upgrade_popup_open) or config.upgrade_popup_open ~= 1 then
    return
  end
  if getglobal("NewBattlePass"):IsShown() or GetInst("MiniUIManager"):IsShown("Comp_upgradeAutoGen") then
    return
  end
  
  local function callBack()
    local cfg = GetInst("BPMissionCfg")
    local BPDataMgr = GetInst("NewBattlePassDataManager")
    local playerinfo = BPDataMgr:GetBPPlayerInfo()
    if not playerinfo then
      return
    end
    local beforeLevel = BPDataMgr:GetBPPlayerCurLevel() or 1
    local upgradeLevel = cfg:GetMissionCanUpGradeLevel() or 1
    local configLevel = BPDataMgr:getConfigLevel() or 1
    if beforeLevel > configLevel or upgradeLevel > configLevel then
      return
    end
    local config_times = config.upgrade_popup_times or 1
    local lastNotiLevel = getkv("newbattlepassupgradelevel") or 1
    if upgradeLevel < lastNotiLevel then
      lastNotiLevel = 1
      setkv("newbattlepassupgradelevel", 1)
    end
    print("upgradeLevel = ", upgradeLevel, "beforeLevel = ", beforeLevel, " lastNotiLevel = ", lastNotiLevel)
    if beforeLevel < upgradeLevel and upgradeLevel > lastNotiLevel and upgradeLevel % config_times == 0 and (getglobal("MiniLobbyFrame"):IsShown() or GetInst("MainV2Config"):isUseMainV2() and GetInst("MiniUIManager"):IsShown("MainV2LobbyCtrl")) then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/C_Cardupgrade"
      })
      GetInst("MiniUIManager"):OpenUI("Comp_upgrade", "miniui/miniworld/C_Cardupgrade", "Comp_upgradeAutoGen")
      setkv("newbattlepassupgradelevel", upgradeLevel)
    end
  end
  
  if NewMissionFinished then
    NewMissionFinished = nil
    ReqBattlePassMissionStatusInfos(callBack, nil, true)
  else
    callBack()
  end
end

function NewBattlePass_AddNeedNumCallBack()
  if getglobal("NewBattlePass") and getglobal("NewBattlePass"):IsShown() then
    return
  end
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  local cfg = GetInst("BPMissionCfg")
  local beforeLevel = BPDataMgr:GetBPPlayerCurLevel()
  local upgradeLevel = cfg:GetMissionCanUpGradeLevel()
  local lastNotiLevel = getkv("newbattlepassupgradelevel") or 1
  
  local function popUI()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/C_Cardupgrade"
    })
    GetInst("MiniUIManager"):OpenUI("Comp_upgrade", "miniui/miniworld/C_Cardupgrade", "Comp_upgradeAutoGen")
    setkv("newbattlepassupgradelevel", upgradeLevel)
  end
  
  if ns_shop_config2 and ns_shop_config2.BattlepassNotice and ns_shop_config2.BattlepassNotice.upgrade_popup_open == 1 and beforeLevel < upgradeLevel and upgradeLevel > lastNotiLevel and upgradeLevel % ns_shop_config2.BattlepassNotice.upgrade_popup_times == 0 then
    if not getglobal("MiniLobbyFrame"):IsShown() then
      if not _G.b_battlepasspopup then
        threadpool:work(function()
          _G.b_battlepasspopup = true
          while true do
            threadpool:wait(1)
            if getglobal("MiniLobbyFrame"):IsShown() then
              popUI()
              return
            end
          end
          _G.b_battlepasspopup = nil
        end)
      end
    else
      popUI()
    end
  end
end

function GetBPTaskTypeIDByBiomeType(biomeType)
  if biomeType == BIOME_PLAINS then
    return 101
  elseif biomeType == BIOME_DESERT or biomeType == BIOME_DESERT_HILLS then
    return 102
  elseif biomeType == BIOME_FOREST or biomeType == BIOME_FOREST_HILLS then
    return 103
  elseif biomeType == BIOME_SWAMPLAND then
    return 104
  elseif biomeType == BIOME_OCEAN or biomeType == BIOME_DEEPOCEAN then
    return 105
  elseif biomeType == BIOME_EXTREMEHILLS then
    return 106
  elseif biomeType == BIOME_TAIGA or biomeType == BIOME_TAIGA_HILLS then
    return 107
  elseif biomeType == BIOME_JUNGLE or biomeType == BIOME_JUNGLE_HILLS then
    return 108
  elseif biomeType == BIOME_BASIN or biomeType == BIOME_BASIN_EDGE or biomeType == BIOME_BASIN_BAMBOO or biomeType == BIOME_BASIN_PEACH then
    return 109
  elseif biomeType == BIOME_RAINFOREST then
    return 110
  elseif biomeType == BIOME_AIR_PLAINS then
    return 111
  end
  return 0
end

function BPReportPlayerMove()
  if not CurMainPlayer then
    return
  end
  local x, y, z = CurMainPlayer:getPosition(0, 0, 0)
  if not t_ReportNewBattlePassCache.LastPos then
    t_ReportNewBattlePassCache.LastPos = {
      x = x,
      y = y,
      z = z
    }
  end
  local lastPos = t_ReportNewBattlePassCache.LastPos
  local taskTypeId = 0
  local moveDist = math.floor(math.sqrt((x - lastPos.x) * (x - lastPos.x) + (z - lastPos.z) * (z - lastPos.z)) / 100)
  t_ReportNewBattlePassCache.LastPos = {
    x = x,
    y = y,
    z = z
  }
  if 0 < moveDist then
    if CurWorld and CurWorld.getBiomeType then
      local biometype = CurWorld:getBiomeType(math.floor(x / 100), math.floor(z / 100))
      taskTypeId = GetBPTaskTypeIDByBiomeType(biometype)
      if 0 < taskTypeId then
        ReportNewBattlePassEvent(taskTypeId, moveDist, 1)
      end
    end
    if CurMainPlayer:getBody() and CurMainPlayer:getBody():hasAnimPlaying(SEQ_SWIM) then
      taskTypeId = 120
      ReportNewBattlePassEvent(taskTypeId, moveDist, 1)
    end
    taskTypeId = 119
    ReportNewBattlePassEvent(taskTypeId, moveDist, 1)
  end
  local height = math.floor(y / 100)
  if not t_ReportNewBattlePassCache.Highest then
    t_ReportNewBattlePassCache.Highest = 0
  end
  if height > t_ReportNewBattlePassCache.Highest then
    t_ReportNewBattlePassCache.Highest = height
    taskTypeId = 112
    ReportNewBattlePassEvent(taskTypeId, height, 2)
  end
end

function BpReportSurviveDay()
  if CurWorld and CurWorld:isSurviveMode() then
    local day = CurMainPlayer:getSurviveDay()
    if not t_ReportNewBattlePassCache.LastSurviveDay then
      t_ReportNewBattlePassCache.LastSurviveDay = day
    end
    if day > t_ReportNewBattlePassCache.LastSurviveDay then
      local addDay = day - t_ReportNewBattlePassCache.LastSurviveDay
      ReportNewBattlePassEvent(117, addDay, 1)
      t_ReportNewBattlePassCache.LastSurviveDay = day
    end
  end
end

function BPReportSneaking(isOpen)
  if isOpen then
    t_ReportNewBattlePassCache.SneakStartTime = AccountManager:getSvrTime()
  elseif t_ReportNewBattlePassCache.SneakStartTime then
    local addTime = (AccountManager:getSvrTime() - t_ReportNewBattlePassCache.SneakStartTime) / 60
    if 0 < addTime then
      ReportNewBattlePassEvent(118, addTime, 1)
    end
    t_ReportNewBattlePassCache.SneakStartTime = nil
  end
end

function BpReportInteractActor(mobId, sObjId)
  if mobId == 3020 then
    if not t_ReportNewBattlePassCache.AlreadyInteract then
      t_ReportNewBattlePassCache.AlreadyInteract = {}
    end
    if not t_ReportNewBattlePassCache.AlreadyInteract[sObjId] then
      t_ReportNewBattlePassCache.AlreadyInteract[sObjId] = true
      ReportNewBattlePassEvent(123, 1, 1)
    end
  end
end

function BpReportOnDie(mobId)
  local t_ReportInfo = {
    [3502] = 131,
    [3503] = 132,
    [3504] = 133,
    [3878] = 134,
    [3514] = 135,
    [3515] = 136,
    [3516] = 137
  }
  if t_ReportInfo[mobId] then
    ReportNewBattlePassEvent(t_ReportInfo[mobId], 1, 1)
  else
    local mobDef = MonsterCsv:get(mobId)
    if mobDef and mobDef.TriggerType == 2 then
      ReportNewBattlePassEvent(125, 1, 1)
    elseif mobDef and mobDef.TriggerType == 1 then
      ReportNewBattlePassEvent(127, 1, 1)
    end
  end
  Report418Event(1)
end

function BpReportTameMob(mobId)
  ReportNewBattlePassEvent(129, 1, 1)
end

function BpReportFeedMob(foodId, feedType)
  ReportNewBattlePassEvent(128, 1, 1)
end

function BpGetItemType(itemDef)
  local t_Type = {}
  local num = itemDef:getClassificationTypeNum()
  if 0 < num then
    for i = 0, num - 1 do
      if not t_Type[itemDef:getClassificationType(i)] then
        t_Type[itemDef:getClassificationType(i)] = true
      end
    end
  end
  return itemDef.CreateType, t_Type
end

function BpReportCraft(itemId, sNum)
  local num = tonumber(sNum)
  if not num then
    return
  end
  local itemDef = ItemDefCsv:get(itemId)
  if not itemDef then
    return
  end
  local iType, t_subType = BpGetItemType(itemDef)
  local taskTypeId = 0
  if t_subType[12] then
    taskTypeId = 140
  elseif t_subType[13] then
    taskTypeId = 142
  elseif iType == 2 then
    taskTypeId = 143
  elseif t_subType[43] then
    taskTypeId = 146
  elseif t_subType[44] then
    taskTypeId = 148
  elseif t_subType[32] then
    taskTypeId = 149
  elseif t_subType[31] then
    taskTypeId = 150
  end
  ReportNewBattlePassEvent(taskTypeId, num, 1)
end

function BpReportPickUpItem(itemId, sNum)
  local num = tonumber(sNum)
  if not num then
    return
  end
  local t_PuckItemType = {
    [144] = "11323,251",
    [145] = "25,104,105,107,110,112,116,403,406,445,446,505,536,683,684,804,805,806,807,10008,11077,400,401,402,404,405,407,408,409,410,411,412,413,414,415",
    [139] = "229,230,234,239,241,431,432,433,434,435,436,437,438,439,440,441,442,443,444"
  }
  for key, value in pairs(t_PuckItemType) do
    local itemIdTable = string.split(value, ",")
    for _, pickUpId in ipairs(itemIdTable) do
      if tostring(pickUpId) == tostring(itemId) then
        ReportNewBattlePassEvent(key, num, 1)
      end
    end
  end
end

function BpReportHomelandPlant(seedId)
  local t_SeedType = {
    [305] = "62001,62002,62003,62004,62005,62006,62013,62014,62015,62016,62019,62020,62027,62028,62029,62030,62031,62032,62033,62034,62035",
    [306] = "62007,62008,62009,62010,62011,62012,62021,62017"
  }
  for key, value in pairs(t_SeedType) do
    if string.find(value, tostring(seedId)) then
      ReportNewBattlePassEvent(key, 1, 1)
    end
  end
end

function ReportNewBattlePassEvent(taskTypeId, val, iType)
  local cfg = GetInst("BPMissionCfg")
  if not cfg then
    print("kgq BPMissionCfg nil")
    return
  end
  if cfg:GetPullMissionDataCurStep() == cfg.define.missionStep.nopull then
    cfg:InSertReportMissionList({
      taskTypeId = taskTypeId,
      val = val,
      iType = iType
    })
    ReqBattlePassMissionStatusInfos(nil, {
      taskTypeId = taskTypeId,
      val = val,
      iType = iType
    })
  else
    ReportNewBPTask(taskTypeId, val, iType)
  end
end

function ReqReportNewBpEvent(taskTypeId, val, iType, callback)
  print("kgq ReportNewBattlePassEvent taskTypeId", taskTypeId, val, iType)
  LogRedDot("BP\230\130\166\228\186\171\229\141\161[ReqReportNewBpEvent]\228\184\138\230\138\165\228\187\187\229\138\161\232\191\155\229\186\166", gDebugTraceback())
  if not GetInst("BPMissionCfg"):CheckCanReport(taskTypeId) then
    return
  end
  local url = g_http_common .. "/miniw/battlepass?act=report_task_progress"
  url = url .. "&conditionid=" .. taskTypeId
  url = url .. "&value=" .. val
  url = url .. "&type=" .. iType
  url = url .. "&" .. http_getS1()
  ns_http.func.rpc(url, function(data, userData)
    print("ReportNewBattlePassEvent ret", data, userData)
    if not data then
      print("error:ReqReportNewBpEvent data or data[1] is nil! ")
    elseif data and data.ret and data.ret == 0 then
      LogRedDot("BP\230\130\166\228\186\171\229\141\161[ReqReportNewBpEvent]\228\184\138\230\138\165\228\187\187\229\138\161\232\191\155\229\186\166-\229\174\140\230\136\144")
      GetInst("BPMissionCfg"):UpdateMissionCountByConditionID(userData.taskTypeId, userData.val, userData.iType)
      if callback then
        callback(taskTypeId, val, iType)
      end
      NewBattlePass_AddNeedNumCallBack()
    elseif data.ret and data.ret ~= 0 then
      print(data.msg .. string.format("[%d] ", data.ret))
    end
  end, {
    taskTypeId = taskTypeId,
    val = val,
    iType = iType
  }, nil, true)
end

function ReqBatchReportNewBpEvent(batchTask)
  local url = g_http_common .. "/miniw/battlepass?act=report_batchtask_progress"
  local jsonData = JSON:encode(batchTask)
  local base64_encode_jsonStr = ns_http.func.base64_encode(jsonData)
  url = url .. "&batchtask=" .. base64_encode_jsonStr
  url = url .. "&platform=" .. GetClientInfo():getPlatform() .. "&" .. http_getS1()
  local userData = {
    reqUin = AccountManager:getUin()
  }
  ns_http.func.rpc(url, function(ret, user_data)
    if user_data and user_data.reqUin ~= AccountManager:getUin() then
      LogRedDot("BP\230\130\166\228\186\171\229\141\161-[ReqBatchReportNewBpEvent]\228\184\138\230\138\165\228\187\187\229\138\161\232\191\155\229\186\166 \229\164\177\232\180\165 \232\175\183\230\177\130\232\180\166\229\143\183\228\184\141\228\184\128\232\135\180", user_data.reqUin)
      return
    end
    if not ret or type(ret) ~= "table" then
      LogRedDot("BP\230\130\166\228\186\171\229\141\161-[ReqBatchReportNewBpEvent]\228\184\138\230\138\165\228\187\187\229\138\161\232\191\155\229\186\166 \229\164\177\232\180\165 ret=", ret)
      return
    end
    if not ret.ret or ret.ret ~= 0 then
      LogRedDot("BP\230\130\166\228\186\171\229\141\161-[ReqBatchReportNewBpEvent]\228\184\138\230\138\165\228\187\187\229\138\161\232\191\155\229\186\166 \229\164\177\232\180\165 code=", ret, ret.ret)
      return
    end
    for _, v in pairs(batchTask) do
      GetInst("BPMissionCfg"):UpdateMissionCountByConditionID(v.conditionid, v.value, v.type)
    end
    t_ReportNewBattlePassCache.batchtask = {}
    NewBattlePass_AddNeedNumCallBack()
  end, userData, nil, true)
end

function ReportNewBPTask(taskTypeId, val, iType)
  if GetInst("BPMissionCfg"):CheckTaskIsRealTimeSync(taskTypeId) then
    ReqReportNewBpEvent(taskTypeId, val, iType)
  elseif GetInst("BPMissionCfg"):CheckCanReport(taskTypeId) then
    local taskData = {
      conditionid = 0,
      type = 0,
      value = 0
    }
    taskData.conditionid = taskTypeId
    taskData.type = iType
    taskData.value = val
    if not t_ReportNewBattlePassCache.batchtask then
      t_ReportNewBattlePassCache.batchtask = {}
    end
    if not t_ReportNewBattlePassCache.batchtask[taskTypeId] then
      t_ReportNewBattlePassCache.batchtask[taskTypeId] = taskData
    elseif t_ReportNewBattlePassCache.batchtask[taskTypeId].type == 2 then
      t_ReportNewBattlePassCache.batchtask[taskTypeId].value = val
    elseif t_ReportNewBattlePassCache.batchtask[taskTypeId].type == 1 and t_ReportNewBattlePassCache.batchtask[taskTypeId].value then
      t_ReportNewBattlePassCache.batchtask[taskTypeId].value = t_ReportNewBattlePassCache.batchtask[taskTypeId].value + val
    end
    StartNewBPBatchReportThread()
  end
end

function StartNewBPBatchReportThread()
  if not _G.NewBPBatchReportThread then
    local Setting = ns_battle_pass_conf.battle_pass.Setting
    local curSeason = GetInst("NewBattlePassDataManager"):GetCurSeasonId()
    local reprotTime = 60
    if Setting[curSeason] then
      reprotTime = Setting[curSeason].SyncInterval or 60
    end
    _G.NewBPBatchReportThread = threadpool:work(function()
      while true do
        threadpool:wait(reprotTime)
        BatchReportNewBPTask(reprotTime)
      end
      _G.NewBPBatchReportThread = nil
    end)
  else
  end
end

function BatchReportNewBPTask(reprotTime)
  local batchReportTask = {}
  if t_ReportNewBattlePassCache.batchtask then
    for _, v in pairs(t_ReportNewBattlePassCache.batchtask) do
      if v.value and v.value > 0 then
        table.insert(batchReportTask, v)
      end
    end
  end
  if 0 < AccountManager:getUin() and GetInst("BPMissionCfg"):CheckCanReport(602) then
    table.insert(batchReportTask, {
      conditionid = 602,
      type = 1,
      value = reprotTime / 3600
    })
  end
  if next(batchReportTask) then
    ReqBatchReportNewBpEvent(batchReportTask)
  end
end

function BatchReportNewBP()
  if not (ns_battle_pass_conf and ns_battle_pass_conf.battle_pass) or not ns_battle_pass_conf.battle_pass.Setting then
    return
  end
  local Setting = ns_battle_pass_conf.battle_pass.Setting
  local curSeason = GetInst("NewBattlePassDataManager"):GetCurSeasonId()
  local reprotTime = 60
  if Setting[curSeason] then
    reprotTime = Setting[curSeason].SyncInterval or 60
  end
  BatchReportNewBPTask(reprotTime)
end

function ReqBattlePassMissionStatusInfos(callback, callbackParam, notuse_cache)
  local url = g_http_common .. "/miniw/battlepass?act=get_task_statusinfo&" .. http_getS1()
  local cfg = GetInst("BPMissionCfg")
  if not cfg then
    print("[ReqBattlePassMissionStatusInfos]cfg is nil")
    return
  end
  
  local function cb(data, usecache)
    cfg:SetPullMissionDataCurStep(cfg.define.missionStep.nopull)
    if not usecache then
      if not g_HttpMergeData.get_task_statusinfo then
        g_HttpMergeData.get_task_statusinfo = {}
      end
      g_HttpMergeData.get_task_statusinfo.data = data
      g_HttpMergeData.get_task_statusinfo.time = os.time()
    end
    if not data then
      print("error:ReqBattlePassMissionStatusInfos data or data[1] is nil! ")
    elseif data.ret and data.ret == 0 then
      cfg:SetPullMissionDataCurStep(cfg.define.missionStep.pulled)
      GetInst("BPMissionCfg"):UpdateMissionData(data.task)
      if callback then
        callback(data, callbackParam)
      end
      if GetNewBpABResult() then
        local ui = GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl")
        if ui then
          ui:UpdateTaskRedTag()
        end
      end
      local list = cfg:GetReportMissionList()
      for i = 1, #list do
        ReportNewBPTask(list[i].taskTypeId, list[i].val, list[i].iType)
      end
      cfg:ClearReportMissionList()
    elseif data.ret and data.ret ~= 0 then
      print(data.msg .. string.format("[%d]  ", data.ret))
    end
  end
  
  cfg:SetPullMissionDataCurStep(cfg.define.missionStep.pulling)
  if g_HttpMergeData.get_task_statusinfo and g_HttpMergeData.get_task_statusinfo.data and not notuse_cache then
    if type(g_HttpMergeData.get_task_statusinfo.data) == "string" then
      g_HttpMergeData.get_task_statusinfo.data = safe_string2table(g_HttpMergeData.get_task_statusinfo.data)
    end
    cb(g_HttpMergeData.get_task_statusinfo.data, true)
  else
    ns_http.func.rpc(url, cb, nil, nil, true)
  end
end

function ReqBattlePassMiniCoinsPurchaseLevel(callback, level, cost)
  local url = g_http_common .. "/miniw/battlepass?act=purchase_level&" .. http_getS1()
  local params = {value = cost, level = level}
  for k, v in pairs(params) do
    url = url .. "&" .. k .. "=" .. v
  end
  ns_http.func.rpc(url, function(data)
    if not data then
      ShowGameTipsWithoutFilter("error:ReqBattlePassMiniCoinsPurchaseLevel ret or ret[1] is nil!")
    elseif data.ret == 0 then
      if callback then
        callback(data)
      end
    elseif data.ret ~= 0 then
      ShowGameTipsWithoutFilter(data.msg .. string.format("[%d]", data.ret))
    end
  end, nil, nil, true)
end

function GetNewBpABResult()
  return true
end
