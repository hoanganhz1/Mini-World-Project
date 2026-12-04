t_ad_data = {
  curADCallBack = nil,
  curAdCallData = nil,
  curADFailedCallBack = nil,
  onlineRoomFailNum = 0,
  positionId = 0,
  browserPositionId = 0,
  lostConnectPosId = 0,
  exchangeNpcTrade = {},
  fruitInfo = {},
  reviveAdPositionData = {},
  triggerID = {},
  entryType = "",
  startTime = 0,
  getAdLoadStatus = function(position)
    if AccountManager.ad_position_info then
      local ad_info = AccountManager:ad_position_info(position)
      if ad_info then
        return Advertisement:hasLoaded(ad_info.platform_id, tonumber(position))
      end
    end
    return false
  end,
  canShow = function(position, extraInfo, bIgnoreAdLoad)
    local ad_info
    if AccountManager.ad_position_info then
      ad_info = AccountManager:ad_position_info(position)
    end
    print("kekeke ad_info", ad_info)
    if ad_info then
      t_ad_data.positionId = position
      if not Advertisement:hasLoaded(ad_info.platform_id, tonumber(position)) and not bIgnoreAdLoad then
        print("kekeke ad_info not hasLoaded", t_ad_data.positionId)
        return false
      end
      if ad_info.iscoding or ad_info.position_id == nil or ad_info.platform_id == nil then
        print("kekeke ad_info iscoding or position_id or platform_id nil ")
        return false
      elseif extraInfo then
        if position == 4 then
          if extraInfo.isLock then
            return false
          elseif extraInfo.tradeType == 1 then
            local rewardValue = 5
            if ad_info.extra and ad_info.extra.type == 1 then
              rewardValue = ad_info.extra.value
            end
            local getNum = math.floor(rewardValue / (extraInfo.price / extraInfo.num))
            if 0 < getNum then
              return true
            end
          else
            return false
          end
        elseif position == 7 then
          return true
        end
      elseif position == 6 then
        local condition = 2
        if ad_info.extra and ad_info.extra.type == 3 then
          condition = ad_info.extra.condition
        end
        print("kekeke position", t_ad_data.onlineRoomFailNum, condition)
        if condition <= t_ad_data.onlineRoomFailNum then
          t_ad_data.onlineRoomFailNum = 0
          return true
        else
          return false
        end
      else
        return true
      end
    else
      return false
    end
  end,
  getWatchADIDAndType = function(position)
    local ad_info = AccountManager:ad_position_info(position)
    if ad_info and ad_info.type and ad_info.platform_id then
      local type = tostring(ad_info.type)
      return type, ad_info.platform_id
    else
      print("kekeke ad_type or ad_platform_id is nil")
      return nil, nil
    end
  end,
  SortTriggerAD = function(positionId)
    if #t_ad_data.triggerID ~= 0 then
      return
    end
    local ad_info
    if AccountManager.ad_position_info then
      for index = 1, #positionId do
        ad_info = AccountManager:ad_position_info(positionId[index])
        if ad_info then
          if ad_info.trigger_priority then
            table.insert(t_ad_data.triggerID, ad_info)
          else
            t_ad_data.triggerID = positionId
            return
          end
        end
      end
      table.sort(t_ad_data.triggerID, function(a, b)
        local r = false
        local proa = a.trigger_priority > 0 and a.trigger_priority or 100000000
        local prob = b.trigger_priority > 0 and b.trigger_priority or 100000000
        r = proa < prob
        if proa == prob then
          r = tonumber(a.position_id) < tonumber(b.position_id)
        end
        return r
      end)
    end
  end,
  getCurrentTriggerID = function()
    local finish = true
    if AccountManager.ad_position_info then
      for key, value in pairs(t_ad_data.triggerID) do
        local ad_info = AccountManager:ad_position_info(value.position_id)
        if ad_info then
          local limit = ad_info.num_total
          local count = ad_info.finish.count
          if limit > count then
            finish = false
          end
        end
        if tonumber(value.position_id) == 107 then
          return finish, 107
        end
        if t_ad_data.canShow(tonumber(value.position_id)) then
          return finish, tonumber(value.position_id)
        end
      end
    end
    return finish, nil
  end,
  getSortAD = function(t_adPosList)
    local ad_info
    local t = {}
    if AccountManager.ad_position_info then
      for index = 1, #t_adPosList do
        ad_info = AccountManager:ad_position_info(t_adPosList[index].pos)
        print("kgq getCanShowAdPosByList getSortAD", ad_info)
        if ad_info and ad_info.trigger_priority then
          t_adPosList[index].trigger_priority = ad_info.trigger_priority
        else
          t_adPosList[index].trigger_priority = 999999999
        end
      end
      table.sort(t_adPosList, function(a, b)
        return a.trigger_priority <= b.trigger_priority
      end)
      return t_adPosList
    end
    return t_adPosList
  end,
  getCanShowAdPosByList = function(t_adPosList, needSort)
    print("kgq getCanShowAdPosByList t_adPosList", t_adPosList)
    if needSort then
      t_adPosList = t_ad_data.getSortAD(t_adPosList)
    end
    if AccountManager.ad_position_info then
      for i = 1, #t_adPosList do
        local adPos = tonumber(t_adPosList[i].pos)
        if adPos then
          local ad_info = AccountManager:ad_position_info(adPos)
          print("kgq getCanShowAdPosByList ad_info", ad_info)
          if ad_info and t_ad_data.canShow(adPos) then
            return adPos
          end
        end
      end
    end
    return nil
  end
}

function GetFromMapid()
  if WorldMgr and WorldMgr.getFromWorldID then
    return WorldMgr:getFromWorldID()
  end
  do return 0 end
  local mapid = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local owid = CurWorld:getOWID()
    local desc = AccountManager:findWorldDesc(owid)
    if desc then
      mapid = desc.fromowid == 0 and desc.worldid or desc.fromowid
    end
  else
    mapid = DeveloperFromOwid
  end
  return mapid
end

function StatisticsAD(type, position, reward, authorUin, mapId, itemId)
  Log("StatisticsAD type:" .. type .. ", position:" .. (position or ""))
  local ad_info
  if AccountManager.ad_position_info then
    ad_info = AccountManager:ad_position_info(position)
  end
  if ad_info == nil then
    Log("StatisticsAD ad_info is nil")
    return
  end
  Log("StatisticsAD ad_info = " .. (table.tostring and table.tostring(ad_info) or ""))
  if (type == "show" or type == "againshow") and ad_info.platform_id then
    local static_id = 1300
    local position_id = ad_info.position_id
    if type == "againshow" then
      if position == 27 then
        position_id = 40
      elseif position == 9 then
        position_id = 41
      elseif position == 26 then
        position_id = 42
      end
    end
    if authorUin and mapId and itemId then
      statisticsGameEventNew(static_id, ad_info.platform_id, position_id, authorUin, mapId, itemId, GetCurrentCSRoomId())
    elseif position == 105 then
      statisticsGameEventNew(static_id, ad_info.platform_id, position_id, authorUin, mapId, "", GetCurrentCSRoomId())
    else
      statisticsGameEventNew(static_id, ad_info.platform_id, position_id, "", "", "", GetCurrentCSRoomId())
    end
    if isSuportNativeAdChannel() and (ad_info.position_id == 15 or ad_info.position_id == "15") then
      SdkAdShow()
    end
  elseif (type == "onclick" or type == "againonclick") and ad_info.platform_id then
    local static_id = 1301
    local position_id = ad_info.position_id
    if type == "againonclick" then
      if position == 27 then
        position_id = 40
      elseif position == 9 then
        position_id = 41
      end
    end
    if authorUin and mapId and itemId then
      statisticsGameEventNew(static_id, ad_info.platform_id, position_id, authorUin, mapId, itemId, GetCurrentCSRoomId())
    elseif position == 105 then
      statisticsGameEventNew(static_id, ad_info.platform_id, position_id, authorUin, mapId, "", GetCurrentCSRoomId())
    else
      statisticsGameEventNew(static_id, ad_info.platform_id, position_id, "", "", "", GetCurrentCSRoomId())
    end
  elseif (type == "finish" or type == "againfinish") and ad_info.platform_id then
    local rewardName, rewardNum
    if ad_info.extra then
      if ad_info.extra.type == 1 or ad_info.extra.type == "1" then
        rewardName = "npc_trade"
        if reward then
          rewardName = rewardName .. reward.Name
          rewardNum = reward.Num
        end
      elseif ad_info.extra.type == 2 or ad_info.extra.type == "2" then
        rewardName = "Shortening_fruit_growth_time"
        rewardNum = ad_info.extra.value
      elseif ad_info.extra.type == 3 or ad_info.extra.type == "3" then
        rewardName = "Online_Failure_Reward"
        rewardNum = ad_info.extra.value
      elseif ad_info.extra.type == 4 or ad_info.extra.type == "4" then
        rewardName = "Situ_Revive"
      elseif ad_info.extra.type == 5 or ad_info.extra.type == "5" then
        rewardName = "NPC_Refresh_Goods"
      elseif ad_info.extra.type == 6 or ad_info.extra.type == "6" then
        rewardName = "Share_Reward_MiniBean"
      end
    end
    local static_id = 1302
    local position_id = ad_info.position_id
    if type == "againfinish" then
      if position == 27 then
        position_id = 40
      elseif position == 9 then
        position_id = 41
      end
    end
    if rewardName and rewardNum then
      if authorUin and mapId and itemId then
        statisticsGameEventNew(static_id, ad_info.platform_id, position_id, rewardName, rewardNum, authorUin, mapId, itemId, GetCurrentCSRoomId())
      else
        statisticsGameEventNew(static_id, ad_info.platform_id, position_id, rewardName, rewardNum, "", "", "", GetCurrentCSRoomId())
      end
    elseif rewardName then
      if authorUin and mapId and itemId then
        statisticsGameEventNew(static_id, ad_info.platform_id, position_id, rewardName, "", authorUin, mapId, itemId, GetCurrentCSRoomId())
      else
        statisticsGameEventNew(static_id, ad_info.platform_id, position_id, rewardName, "", "", "", "", GetCurrentCSRoomId())
      end
    elseif authorUin and mapId and itemId then
      statisticsGameEventNew(static_id, ad_info.platform_id, position_id, "", "", authorUin, mapId, itemId, GetCurrentCSRoomId())
    elseif position == 105 then
      statisticsGameEventNew(static_id, ad_info.platform_id, position_id, "", "", authorUin, mapId, "", GetCurrentCSRoomId())
    else
      statisticsGameEventNew(static_id, ad_info.platform_id, position_id, "", "", "", "", "", GetCurrentCSRoomId())
    end
  elseif type == "load" and ad_info.platform_id then
    if not (authorUin and mapId) or itemId then
    else
    end
  elseif type == "ready" and ad_info.platform_id then
    if not (authorUin and mapId) or itemId then
    else
    end
    threadpool:notify("ad.info.loadresult")
  elseif type == "loadfail" and ad_info.platform_id then
    threadpool:notify("ad.info.loadresult")
  end
end

function OnWatchADResult(result)
  MiniLog("OnWatchADResult result = ", result)
  if result == PLAYAD_SUCCESS then
    NewBattlePassEventOnTrigger("adwatch")
    if t_ad_data.curADCallBack then
      t_ad_data.curADCallBack(t_ad_data.curAdCallData)
    elseif ad_data_new.curADCallBack then
      ad_data_new.curADCallBack(ad_data_new.curAdCallData)
    end
    MiniLog("on watch ad t_ad_data.positionId id is", t_ad_data.positionId)
    local taskMgr = GetInst("UserTaskTriggerManager")
    if tonumber(t_ad_data.positionId) ~= 28 then
      if isMiniBeanShare then
        taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_WatchAD, 7, 1)
        isMiniBeanShare = false
      else
        MiniLog("trigger task", t_ad_data.positionId)
        taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_WatchAD, t_ad_data.positionId, 1)
      end
    end
  elseif t_ad_data.curADFailedCallBack then
    t_ad_data.curADFailedCallBack(result)
  elseif ad_data_new.curADFailedCallBack then
    ad_data_new.curADFailedCallBack(result)
  elseif result == PLAYAD_FAILED then
    ShowGameTips(GetS(4972), 3)
  elseif result == PLAYAD_UNPREPARED then
    ShowGameTips(GetS(4980))
  elseif result == REQAD_CONFIG_FAILED then
    ShowGameTips(GetS(4973), 3)
  elseif result == REQAD_SDK_FAILED then
    ShowGameTips(GetS(4977), 3)
  else
    ShowGameTips(GetS(4980), 3)
  end
  t_ad_data.curADCallBack = nil
  t_ad_data.curAdCallData = nil
  ad_data_new.curADCallBack = nil
  ad_data_new.curAdCallData = nil
end

function OnReqWatchADDeveloperShop(data, btnName, entryType, mapId)
  Log("OnReqWatchADDeveloperShop")
  if btnName == nil or btnName == "right" then
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(101)
    if curWatchADType then
      t_ad_data.curADCallBack = OnResWatchADDeveloperShop
      t_ad_data.curADFailedCallBack = OnResWatchADDeveloperShopFail
      t_ad_data.entryType = entryType
      t_ad_data.mapId = mapId
      local authUin, mapId, itemId = getCurItemSimpleInfos()
      StatisticsAD("load", 101, nil, authUin, mapId, itemId)
      local ret = Advertisement:request(curWatchADType, id, 101)
      AD_StandReportEventActive(mapId, 101)
      if GetClientInfo():getApiId() == 999 then
        local uin = AccountManager:getUin() or 0
        if DeveloperAdCheckerUser(uin) then
          Advertisement:onRespWatchAdForAudit(1001)
          Log("999 developer ad store success")
        end
        return
      end
      if ret ~= 0 and ret ~= 2 then
        StatisticsAD("ready", 101, nil, authUin, mapId, itemId)
        if mapId == nil or mapId == 0 then
          mapId = GetFromMapid()
        end
        local extra = {
          cid = tostring(mapId),
          standby3 = 101
        }
        if "DeveloperStore" == t_ad_data.entryType then
          standReportEvent("6001", "PROP_DETAILS", "AdPurchaseButton", "ad_play", extra)
        end
        if "TopPurchaseInMap" == t_ad_data.entryType or "TopPurchaseInMapOnline" == t_ad_data.entryType then
          standReportEvent("1003", "FAST_PURCHASE_POPUP", "AdPurchaseButton", "ad_play", extra)
        end
      end
    end
  end
end

function OnResWatchADDeveloperShop()
  Log("OnResWatchADDeveloperShop")
  DeveloperStoreAdGetItem(false, t_ad_data.entryType)
  getglobal("DeveloperStoreBuyItemFrame"):Hide()
  AD_StandReportEventResult(t_ad_data.mapId, 101)
end

function OnResWatchADDeveloperShopFail(result)
  AD_StandReportEventResult(t_ad_data.mapId, 101, true, result)
end

function OnReqWatchADGetPassPort(data, btnName)
  if btnName == nil or btnName == "right" then
    if GetClientInfo():getApiId() == 5 then
      ShowGameTips(GetS(100512), 3)
      return
    end
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(103)
    if curWatchADType then
      t_ad_data.curADCallBack = OnRespWatchADGetPassPort
      local authUin, mapId, itemId = getCurItemSimpleInfos()
      StatisticsAD("load", 103, nil, authUin, mapId, itemId)
      local ret = Advertisement:request(curWatchADType, id, 103)
      if GetClientInfo():getApiId() == 999 then
        local uin = AccountManager:getUin() or 0
        if DeveloperAdCheckerUser(uin) then
          Advertisement:onRespWatchAdForAudit(1001)
          Log("999 developer ad passport success")
        end
        return
      end
      if ret ~= 0 and ret ~= 2 then
        StatisticsAD("ready", 103, nil, authUin, mapId, itemId)
        AD_StandReportEvent("MAP_PASS_POPUP", "AdPlayPurchase", "ad_play", {
          cid = tostring(mapId),
          standby3 = 103
        })
      end
    end
  end
end

function OnRespWatchADGetPassPort()
  DeveloperStoreAdGetItem(true, DeveloperStoreAdGetItem)
  local authUin, mapId, itemId = getCurItemSimpleInfos()
  StatisticsAD("finish", 103, nil, authUin, mapId, itemId)
  AD_StandReportEvent("MAP_PASS_POPUP", "AdPlayPurchase", "ad_complete", {
    cid = tostring(mapId),
    standby3 = 103
  })
end

function PcTriggerAdFinish(adid)
  t_ad_data.curADCallBack = nil
  t_ad_data.curADFailedCallBack = nil
  local mapid = GetFromMapid()
  SetPlayerPurchaseFlag(true, 4, 1)
  StatisticsAD("finish", adid, nil, "", mapid, "")
  local ret = AccountManager:ad_finish(adid, StatisticsParam or {})
  if ret == ErrorCode.OK then
    if t_ad_data.successCallBack then
      t_ad_data.successCallBack()
    end
  elseif t_ad_data.failedCallBack then
    t_ad_data.failedCallBack(ret)
  end
end

function ad_trigger_tip_switch()
  local is_trigger_tip_on = false
  if ns_version then
    is_trigger_tip_on = check_apiid_ver_conditions(ns_version.ad_trigger_tips_switch, false)
  end
  return is_trigger_tip_on
end

function TriggerToPlayAD(adid, StatisticsParam, SuccessCallback, failedCallBack)
  local result = false
  local is_ad_trigger_tip_on = ad_trigger_tip_switch()
  
  local function success_callBack()
    print("success_callBack ret: ")
    t_ad_data.curADCallBack = nil
    t_ad_data.curADFailedCallBack = nil
    local mapid = GetFromMapid()
    SetPlayerPurchaseFlag(true, 4, 1)
    StatisticsAD("finish", adid, nil, "", mapid, "")
    AD_StandReportEventResult(mapid, adid)
    if StatisticsParam then
      StatisticsParam.mapid = tostring(mapid)
    end
    local ret = AccountManager:ad_finish(adid, StatisticsParam or {})
    print("AccountManager:ad_finish: ret: ", ret)
    print("AccountManager:ad_finish: ErrorCode.OK:", ErrorCode.OK)
    if ret == ErrorCode.OK then
      if SuccessCallback then
        SuccessCallback()
      end
    elseif failedCallBack then
      failedCallBack(ret)
    end
  end
  
  local function failed_callBack(ret)
    print("failed_callBack ret: ", ret)
    t_ad_data.curADCallBack = nil
    t_ad_data.curADFailedCallBack = nil
    local mapid = GetFromMapid()
    AD_StandReportEventResult(mapid, adid, true, ret)
    if is_ad_trigger_tip_on then
      ShowGameTips(GetS(32002))
      if failedCallBack then
        failedCallBack()
      end
    else
      MessageBox(4, GetS(32002), function()
        if failedCallBack then
          failedCallBack()
        end
      end)
    end
  end
  
  local curWatchADType, id = t_ad_data.getWatchADIDAndType(adid)
  if curWatchADType then
    t_ad_data.curADCallBack = success_callBack
    t_ad_data.curADFailedCallBack = failed_callBack
    local mapid = GetFromMapid()
    StatisticsAD("onclick", adid, nil, "", mapid, "")
    if GetClientInfo():isPC() then
      if adid == 106 then
        t_ad_data.successCallBack = SuccessCallback
        t_ad_data.failedCallBack = failedCallBack
        GetInst("UIManager"):Open("PcAdvertisement", {from = "trigger"})
      end
    elseif adid == 107 then
      local addinfo = AccountManager:ad_position_info(adid)
      local url
      if addinfo and addinfo.AD_URL and #addinfo.AD_URL > 0 then
        local ok, json = pcall(JSON.decode, JSON, addinfo.AD_URL)
        if ok then
          local tab = {}
          for key, value in pairs(json) do
            table.insert(tab, value)
          end
          local len = #json
          if #tab == 1 then
            url = tab[1]
          else
            url = tab[math.random(1, #tab)]
          end
        end
      end
      if url then
        g_openBrowserUrlAuth(url)
        success_callBack()
        result = true
      else
        if is_ad_trigger_tip_on then
          ShowGameTips(GetS(32002))
          failedCallBack()
        else
          MessageBox(4, GetS(32002), function()
            failedCallBack()
          end)
        end
        failed_callBack()
      end
    else
      Advertisement:request(curWatchADType, id, adid)
      local mapid = GetFromMapid()
      AD_StandReportEventActive(mapid, adid)
      result = true
    end
  elseif curWatchADType == nil then
    if is_ad_trigger_tip_on then
      ShowGameTips(GetS(32003))
      if failedCallBack then
        failedCallBack()
      end
    else
      MessageBox(4, GetS(32003), function()
        if failedCallBack then
          failedCallBack()
        end
      end)
    end
  else
    failed_callBack()
  end
  return result
end

function TriggerToPlayADWithMsgbox(adname, _successCallback, _failedCallBack, msg)
  if IsStandAloneMode("") then
    return
  end
  local uin = AccountManager:getUin() or 0
  local failedCallBack = _failedCallBack or function()
  end
  local exData = {
    standby1 = msg or "",
    standby2 = 1,
    cid = tostring(GetFromMapid())
  }
  if is_ad_trigger_tip_on then
    exData.standby2 = 2
  else
    exData.standby2 = 1
  end
  local gameType = "1003"
  print("TriggerToPlayADWithMsgbox", msg, gameType)
  
  local function successCallback()
    print("TriggerToPlayADWithMsgbox successCallback")
    if _successCallback then
      _successCallback()
    end
    exData.standby3 = t_ad_data.positionId
    standReportEvent(gameType, "AD_POPUP", "AdPlayButton", "ad_complete", exData)
  end
  
  if GetClientInfo():getApiId() == 5 then
    ShowGameTips(GetS(100512), 3)
    failedCallBack()
    return
  end
  if type(adname) ~= "string" then
    ShowGameTips("ADError:adname is not string")
    failedCallBack()
    return
  end
  local colorAdName = adname or ""
  if not string.find(colorAdName, "#c", 1, true) then
    colorAdName = "#cFFDA0A" .. colorAdName
  end
  colorAdName = colorAdName .. "#n"
  local is_ad_trigger_tip_on = ad_trigger_tip_switch()
  if GetClientInfo():getApiId() == 999 and GetClientInfo():isPC() and DeveloperAdCheckerUser(uin) then
    if is_ad_trigger_tip_on then
      if GetInst("MiniUIManager"):IsShown("TopPurchaseInMapAutoGen") then
        GetInst("MiniUIManager"):CloseUI("TopPurchaseInMapAutoGen")
      end
      if GetInst("MiniUIManager"):IsShown("TriggerAdInMapAutoGen") then
        GetInst("MiniUIManager"):CloseUI("TriggerAdInMapAutoGen")
      end
      local paramAdInMap = {
        disableOperateUI = true,
        adname = colorAdName,
        okCall = successCallback,
        cancelCall = failedCallBack
      }
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/ugc_triggerAdInMap"
      })
      GetInst("MiniUIManager"):OpenUI("TriggerAdInMapMainFrame", "miniui/miniworld/ugc_triggerAdInMap", "TriggerAdInMapAutoGen", paramAdInMap)
    else
      MessageBoxFrame2:Open(2, GetS(4022), GetS(32001, colorAdName), function(btn)
        if btn == "right" then
          successCallback()
        else
          failedCallBack()
        end
      end)
    end
    return
  end
  if GetClientInfo():isPC() then
    t_ad_data.SortTriggerAD({106})
  else
    t_ad_data.SortTriggerAD({
      102,
      106,
      107,
      108
    })
  end
  if #t_ad_data.triggerID == 0 and GetClientInfo():isPC() then
    if is_ad_trigger_tip_on then
      ShowGameTips(GetS(32004))
      failedCallBack()
    else
      MessageBox(4, GetS(32004), function()
        standReportEvent("1003", "MINI_GAMEROOM_GAME_1", "AdLimitButton", "click")
        failedCallBack()
      end)
    end
    standReportEvent("1003", "MINI_GAMEROOM_GAME_1", "AdLimitButton", "view")
    return
  end
  local finish, adid = t_ad_data.getCurrentTriggerID()
  exData.standby3 = adid or 999
  if finish then
    if is_ad_trigger_tip_on then
      ShowGameTips(GetS(32003))
      failedCallBack()
      standReportEvent(gameType, "AD_LIMIT_POPUP", "-", "view", exData)
    else
      MessageBox(4, GetS(32003), function()
        standReportEvent("1003", "MINI_GAMEROOM_GAME_1", "AdLimitButton", "click")
        standReportEvent(gameType, "AD_LIMIT_POPUP", "ConfirmButton", "click", exData)
        failedCallBack()
      end)
      standReportEvent("1003", "MINI_GAMEROOM_GAME_1", "AdLimitButton", "view")
      standReportEvent(gameType, "AD_LIMIT_POPUP", "-", "view", exData)
      standReportEvent(gameType, "AD_LIMIT_POPUP", "ConfirmButton", "view", exData)
    end
    return
  end
  if not adid or not t_ad_data.getWatchADIDAndType(adid) then
    if is_ad_trigger_tip_on then
      ShowGameTips(GetS(32002))
      failedCallBack()
      standReportEvent(gameType, "AD_GET_FAIL", "-", "view", exData)
    else
      MessageBox(4, GetS(32002), function()
        failedCallBack()
        standReportEvent(gameType, "AD_GET_FAIL", "ConfirmButton", "click", exData)
      end)
      standReportEvent(gameType, "AD_GET_FAIL", "-", "view", exData)
      standReportEvent(gameType, "AD_GET_FAIL", "ConfirmButton", "view", exData)
    end
    return
  end
  local mapid = GetFromMapid()
  if mapid == 0 then
    ShowGameTips("ADError:mapid get failed")
    failedCallBack()
    return
  end
  local adinfo = {
    mapid = mapid,
    triggername = adname,
    cs_roomid = GetCurrentCSRoomId()
  }
  local _extend_data = GetInst("ExternalRecommendMgr") and GetInst("ExternalRecommendMgr"):OrginazeDeveloperParam() or nil
  adinfo.extend_data = _extend_data
  StatisticsAD("show", adid, nil, "", mapid, "")
  AD_StandReportEventShow(mapid, adid)
  if is_ad_trigger_tip_on then
    if GetInst("MiniUIManager"):IsShown("TopPurchaseInMapAutoGen") then
      GetInst("MiniUIManager"):CloseUI("TopPurchaseInMapAutoGen")
    end
    if GetInst("MiniUIManager"):IsShown("TriggerAdInMapAutoGen") then
      GetInst("MiniUIManager"):CloseUI("TriggerAdInMapAutoGen")
    end
    local paramAdInMap = {
      disableOperateUI = true,
      adname = colorAdName,
      okCall = function()
        local ret = TriggerToPlayAD(adid, adinfo, successCallback, failedCallBack)
        standReportEvent(gameType, "AD_POPUP", "AdPlayButton", "click", exData)
        if ret then
          standReportEvent(gameType, "AD_POPUP", "AdPlayButton", "ad_play", exData)
        end
      end,
      cancelCall = function()
        failedCallBack()
        standReportEvent(gameType, "AD_POPUP", "CancleButton", "click", exData)
      end
    }
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_triggerAdInMap"
    })
    GetInst("MiniUIManager"):OpenUI("TriggerAdInMapMainFrame", "miniui/miniworld/ugc_triggerAdInMap", "TriggerAdInMapAutoGen", paramAdInMap)
    standReportEvent(gameType, "AD_POPUP", "-", "view", exData)
    standReportEvent(gameType, "AD_POPUP", "AdPlayButton", "view", exData)
    standReportEvent(gameType, "AD_POPUP", "CancleButton", "view", exData)
  else
    MessageBoxFrame2:Open(2, GetS(4022), GetS(32001, colorAdName), function(btn)
      if btn == "right" then
        local ret = TriggerToPlayAD(adid, adinfo, successCallback, failedCallBack)
        standReportEvent(gameType, "AD_POPUP", "AdPlayButton", "click", exData)
        AD_StandReportEventShow(mapid, adid, true)
        if ret then
          standReportEvent(gameType, "AD_POPUP", "AdPlayButton", "ad_play", exData)
        end
      else
        failedCallBack()
        standReportEvent(gameType, "AD_POPUP", "CancleButton", "click", exData)
      end
    end)
    standReportEvent(gameType, "AD_POPUP", "-", "view", exData)
    standReportEvent(gameType, "AD_POPUP", "AdPlayButton", "view", exData)
    standReportEvent(gameType, "AD_POPUP", "CancleButton", "view", exData)
  end
end

_G.SSTriggerADList = {}

local function TriggerToPlayADPop()
  table.remove(SSTriggerADList, 1)
  local adinfo = SSTriggerADList[1]
  if adinfo then
    TriggerToPlayADWithMsgbox(adinfo.adname, adinfo.successCallback, adinfo.failedCallBack, adinfo.msg)
  end
end

function TriggerToPlayADPush(adname, successCallback, failedCallBack, msg)
  local funcSuccess = successCallback or function()
  end
  local funcFailed = failedCallBack or function()
  end
  
  function successCallback()
    funcSuccess()
    TriggerToPlayADPop()
  end
  
  function failedCallBack()
    funcFailed()
    TriggerToPlayADPop()
  end
  
  local curtime = os.time()
  local idx = 1
  while idx <= #SSTriggerADList do
    if curtime - SSTriggerADList[idx].time >= 30 then
      table.remove(SSTriggerADList, idx)
    else
      idx = idx + 1
    end
  end
  local adinfo = {
    adname = adname,
    successCallback = successCallback,
    failedCallBack = failedCallBack,
    time = curtime,
    msg = msg
  }
  table.insert(SSTriggerADList, adinfo)
  local is_ad_trigger_tip_on = ad_trigger_tip_switch()
  if 1 < #SSTriggerADList then
    if is_ad_trigger_tip_on then
      TriggerToPlayADPop()
    end
    return
  end
  TriggerToPlayADWithMsgbox(adname, successCallback, failedCallBack, msg)
end

function OnReqWatchAD21ReceiveAwards()
  print("OnReqWatchAD21ReceiveAwards")
  
  local function WatchAD21ReceiveAwards()
    print("call WatchAD21ReceiveAwards")
    StatisticsAD("finish", 21)
    AccountManager:ad_finish(21)
    LobbyFrame21ADBtnCanShow()
  end
  
  local curWatchADType, id = t_ad_data.getWatchADIDAndType(21)
  if curWatchADType then
    print("curWatchADType=" .. curWatchADType .. ", id=" .. id)
    t_ad_data.curADCallBack = WatchAD21ReceiveAwards
    StatisticsAD("onclick", 21)
    Advertisement:request(curWatchADType, id, 21)
  else
    print("no curWatchADType")
  end
end

function getServerCanshowAdvertisement(positionId)
  return t_ad_data.canShow(positionId)
end

function getDeveloperShopGoodCanshowAdvertisement(positionId)
  return t_ad_data.canShow(positionId)
end

function OnReqWatchAdBrowser(positionId, param)
  g_ASLog("OnReqWatchAdBrowser", param)
  StatisticsAD("onclick", positionId)
  ZhaiYueActivity:OnReqActivityAd()
  local ret = -1
  if t_ad_data.canShow(positionId) then
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(positionId)
    if curWatchADType then
      t_ad_data.browserPositionId = positionId
      t_ad_data.curADCallBack = OnRespWatchAdBrowser
      ret = Advertisement:request(curWatchADType, id, positionId)
    end
  end
  return ret
end

function OnRespWatchAdBrowserFail(resultCode)
  MiniLog("h5 ad play fail.")
  AD_StandReportEventResult("0", t_ad_data.browserPositionId, true, resultCode)
end

function OnRespWatchAdBrowser()
  g_ASLog("OnRespWatchAdBrowser")
  ZhaiYueActivity:TriggerViewAd()
  AccountManager:ad_finish(t_ad_data.browserPositionId)
  StatisticsAD("finish", t_ad_data.browserPositionId)
  AD_StandReportEventResult("0", t_ad_data.browserPositionId)
  Advertisement:onPlaySuccess(t_ad_data.browserPositionId)
end

function OnReqWatchADMarketActivity()
  Log("OnReqWatchADMarketActivity")
  local curWatchADType, id = t_ad_data.getWatchADIDAndType(11)
  if curWatchADType then
    StatisticsAD("show", 11)
    if AccountManager.ad_show then
      AccountManager:ad_show(11)
    end
    local rewardValue = AccountManager:ad_position_info(11).extra.value
    t_ad_data.curADCallBack = OnRespWatchADMarketActivity
    Advertisement:request(curWatchADType, id, 11, rewardValue)
  end
end

function OnRespWatchADMarketActivity()
  Log("OnRespWatchADMarketActivity")
  AccountManager:ad_finish(11)
end

function OnReqWatchADDownMap()
  Log("OnReqWatchADDownMap")
  local curWatchADType, id = t_ad_data.getWatchADIDAndType(12)
  if curWatchADType then
    StatisticsAD("show", 12)
    if AccountManager.ad_show then
      AccountManager:ad_show(12)
    end
    local rewardValue = AccountManager:ad_position_info(12).extra.value
    t_ad_data.curADCallBack = OnRespWatchADDownMap
    Advertisement:request(curWatchADType, id, 12, rewardValue)
  end
end

function OnRespWatchADDownMap()
  Log("OnRespWatchADDownMap")
  AccountManager:ad_finish(12)
end

function OnReqWatchADByResourceShopUnlockGoods(callBack)
  print("OnReqWatchADByResourceShopUnlockGoods")
  
  local function ad_finishCallBack()
    StatisticsAD("finish", 104)
    AD_StandReportEventResult("0", 104)
    AccountManager:ad_finish(104)
    if callBack then
      callBack()
    end
  end
  
  local function ad_playFailCallback(result)
    AD_StandReportEventResult("0", 104, true, result)
  end
  
  local curWatchADType, id = t_ad_data.getWatchADIDAndType(104)
  if curWatchADType then
    t_ad_data.curADCallBack = ad_finishCallBack
    t_ad_data.curADFailedCallBack = ad_playFailCallback
    StatisticsAD("onclick", 104)
    AD_StandReportEventShow("0", 104, true)
    local ret = Advertisement:request(curWatchADType, id, 104)
    AD_StandReportEventActive("0", 104)
    if ret ~= 0 and ret ~= 2 then
      StatisticsAD("ready", 104)
    end
  end
end

function isSuportNativeAdChannel()
  Log("isSuportNativeAdChannel")
  local apiid = GetClientInfo():getApiId()
  return apiid == 36 or apiid == 13 or IsAndroidBlockark()
end

function getSdkAdInfo()
  Log("getSdkAdInfo")
  if GetClientInfo():getApiId() == 13 then
    return Advertisement:getInfo(1004, 15)
  elseif GetClientInfo():getApiId() == 36 then
    Log("Advertisement:getInfo")
    return Advertisement:getInfo(1010, 15)
  elseif IsAndroidBlockark() then
    return Advertisement:getInfo(1015, 15)
  end
  return ""
end

function SdkAdShow()
  Log("SdkAdShow")
  if GetClientInfo():getApiId() == 13 then
    Advertisement:show(1004, 15)
  elseif GetClientInfo():getApiId() == 36 then
    Log("Advertisement:show")
    Advertisement:show(1010, 15)
  elseif IsAndroidBlockark() then
    Advertisement:show(1015, 15)
  end
end

function SdkAdOnClick()
  Log("SdkAdOnClick")
  if GetClientInfo():getApiId() == 13 then
    Advertisement:click(1004, 15)
  elseif GetClientInfo():getApiId() == 36 then
    Log("Advertisement:click")
    Advertisement:click(1010, 15)
  elseif IsAndroidBlockark() then
    Advertisement:click(1015, 15)
  end
  AccountManager:ad_finish(15)
end

function AD_StandReportEvent(cID, oID, event, eventTb)
  standReportEvent("1003", cID, oID, event, eventTb)
end

function AD_StandReportEventShow(cid, ad_id, isClick, slot)
  if not isAbroadEvn() then
    return
  end
  local curWatchADType, platformId = GetInst("AdService"):GetAdTypeByAdId(ad_id)
  print("curWatchADType, platformId=", curWatchADType, platformId)
  local eventTb = {}
  eventTb.cid = cid
  eventTb.standby1 = ad_id
  eventTb.standby2 = curWatchADType
  eventTb.standby4 = Ad_GetAdSourceIdByPosition(ad_id)
  eventTb.slot = slot or ""
  local event_code = "view"
  if isClick then
    event_code = "click"
  else
  end
  standReportEvent("0", "ADS_PREPAGE", "page", event_code, eventTb)
  ad_report_log("standReportEventAD:", "0", "ADS_PREPAGE", "page", event_code, eventTb)
end

function AD_StandReportEventActive(cid, ad_id)
  if not isAbroadEvn() then
    return
  end
  local curWatchADType, platformId = GetInst("AdService"):GetAdTypeByAdId(ad_id)
  ad_report_log("curWatchADType, platformId=", curWatchADType, platformId)
  local eventTb = {}
  eventTb.cid = cid
  eventTb.standby1 = ad_id
  eventTb.standby2 = curWatchADType
  eventTb.standby3 = {}
  eventTb.standby3.platform_id = platformId
  eventTb.standby3.channel_id = GetClientInfo():getApiId()
  eventTb.standby4 = Ad_GetAdSourceIdByPosition(ad_id)
  standReportEvent("0", "ADS_CONTENT", "ad_content", "active", eventTb)
  ad_report_log("standReportEventAD:", "0", "ADS_CONTENT", "ad_content", "active", eventTb)
  t_ad_data.startTime = os.time()
end

function AD_StandReportEventResult(cid, ad_id, isFailed, failCode)
  if not isAbroadEvn() then
    return
  end
  local curWatchADType, platformId = GetInst("AdService"):GetAdTypeByAdId(ad_id)
  ad_report_log("curWatchADType, platformId=", curWatchADType, platformId)
  local eventTb = {}
  eventTb.cid = cid
  eventTb.standby1 = ad_id
  eventTb.standby2 = curWatchADType
  eventTb.standby3 = {}
  eventTb.standby3.platform_id = platformId
  eventTb.standby3.channel_id = GetClientInfo():getApiId()
  eventTb.standby4 = Ad_GetAdSourceIdByPosition(ad_id)
  if curWatchADType == 1 then
    eventTb.standby3.ad_play_dur = os.time() - t_ad_data.startTime
  end
  local event_code = "success"
  if isFailed then
    event_code = "failed"
    eventTb.standby3.fail_code = failCode
  end
  standReportEvent("0", "ADS_CONTENT", "ad_content", event_code, eventTb)
  ad_report_log("standReportEventAD:", "0", "ADS_CONTENT", "ad_content", event_code, eventTb)
end

function ad_report_log(...)
  if GetClientInfo():isAndroid() then
    g_ASLog("ad-log:", ...)
  else
    print(...)
  end
end

function WatchAbByCanViewTask(ad_position, bClickAgain)
  bClickAgain = bClickAgain or true
  
  local function adCallback(data)
    local ad_position = data.ad_position
    
    local function triggerTask()
      local taskMgr = GetInst("UserTaskTriggerManager")
      taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_WatchADNow, tonumber(ad_position), 1)
      MiniLogError("OnWatchFinishCallback TriggerUserTask UserTaskReportType_WatchADNow", tonumber(ad_position))
    end
    
    triggerTask()
  end
  
  if IsAdUseNewLogic(ad_position) then
    local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(ad_position)
    if curWatchADType then
      if bClickAgain then
        StatisticsAD("againonclick", ad_position)
      else
        StatisticsAD("onclick", ad_position)
      end
      MiniLog("newAdLogic getWatchADIDAndType adPosition,curWatchADType,id = ", ad_position, curWatchADType, id)
      ad_data_new.curADCallBack = adCallback
      ad_data_new.curAdCallData = {ad_position = ad_position, bClickAgain = bClickAgain}
      MiniLog("WatchAdByPosition:WatchAD Advertisement:request start ,ad_position = ", ad_position)
      Advertisement:request(curWatchADType, id, ad_position)
    else
      MiniLog("WatchAdByPosition:WatchAD newAdLogic no curWatchADType")
    end
  else
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(ad_position)
    if curWatchADType then
      MiniLog("getWatchADIDAndType adPosition,curWatchADType,id = ", ad_position, curWatchADType, id)
      t_ad_data.curADCallBack = adCallback
      t_ad_data.curAdCallData = {ad_position = ad_position, bClickAgain = bClickAgain}
      if bClickAgain then
        StatisticsAD("againonclick", ad_position)
      else
        StatisticsAD("onclick", ad_position)
      end
      Advertisement:request(curWatchADType, id, ad_position)
      MiniLog("WatchAdByPositionTask Advertisement request adPosition = ", ad_position)
    else
      MiniLog("WatchAdByPosition:WatchAD no curWatchADType")
    end
  end
end

function WatchAdByPositionTask(ad_position, bClickAgain)
  MiniLogError("WatchAdByPosition:WatchAD ad_position = " .. (ad_position and ad_position or "nil"))
  bClickAgain = bClickAgain or true
  if IsAdUseNewLogic(ad_position) then
    local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(ad_position)
    if curWatchADType then
      if bClickAgain then
        StatisticsAD("againonclick", ad_position)
      else
        StatisticsAD("onclick", ad_position)
      end
      MiniLog("newAdLogic getWatchADIDAndType adPosition,curWatchADType,id = ", ad_position, curWatchADType, id)
      ad_data_new.curADCallBack = OnWatchFinishCallback
      ad_data_new.curAdCallData = {ad_position = ad_position, bClickAgain = bClickAgain}
      GetInst("AdService"):Ad_StartPlay(ad_position, function()
        MiniLog("WatchAdByPosition:WatchAD Advertisement:request start ,ad_position = ", ad_position)
        Advertisement:request(curWatchADType, id, ad_position)
      end)
    else
      MiniLog("WatchAdByPosition:WatchAD newAdLogic no curWatchADType")
    end
  else
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(ad_position)
    if curWatchADType then
      MiniLog("getWatchADIDAndType adPosition,curWatchADType,id = ", ad_position, curWatchADType, id)
      t_ad_data.curADCallBack = OnWatchFinishCallback
      t_ad_data.curAdCallData = {ad_position = ad_position, bClickAgain = bClickAgain}
      if bClickAgain then
        StatisticsAD("againonclick", ad_position)
      else
        StatisticsAD("onclick", ad_position)
      end
      Advertisement:request(curWatchADType, id, ad_position)
      MiniLog("WatchAdByPositionTask Advertisement request adPosition = ", ad_position)
    else
      MiniLog("WatchAdByPosition:WatchAD no curWatchADType")
    end
  end
end

function OnWatchFinishCallback(data)
  MiniLog("WatchAdByPosition:OnWatchFinishCallback call cb_requestAward_ad_got", table2json(data))
  local ad_position = data.ad_position
  
  local function triggerTask()
    local taskMgr = GetInst("UserTaskTriggerManager")
    taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_WatchADNow, tonumber(ad_position), 1)
    MiniLogError("OnWatchFinishCallback TriggerUserTask UserTaskReportType_WatchADNow", tonumber(ad_position))
  end
  
  if IsAdUseNewLogic(ad_position) then
    GetInst("AdService"):Ad_Finish(ad_position, function(ad_info)
      if data.bClickAgain then
        StatisticsADNew("againfinish", ad_position, ad_info)
      else
        StatisticsADNew("finish", ad_position, ad_info)
      end
      ad_data_new.SetAdInfoByPosId(ad_position, ad_info)
      local _, id = GetInst("AdService"):GetAdTypeByAdId(ad_position)
      local code, result = AccountManager:ad_finish(ad_position, {platform_id = id})
      local list = {}
      local index = 1
      if result then
        for i, v in ipairs(result) do
          list[index] = {
            id = v[1],
            num = v[2]
          }
          index = index + 1
        end
      end
      triggerTask()
    end)
  else
    if data.bClickAgain then
      StatisticsAD("againfinish", data.ad_position)
    else
      StatisticsAD("finish", data.ad_position)
    end
    local _, id = t_ad_data.getWatchADIDAndType(data.ad_position)
    local adPlatform = {platform_id = id}
    local code, result = AccountManager:ad_finish(data.ad_position, adPlatform)
    local list = {}
    local index = 1
    if result then
      for i, v in ipairs(result) do
        list[index] = {
          id = v[1],
          num = v[2]
        }
        index = index + 1
      end
    end
    triggerTask()
  end
end

function Ad_GetAdSourceIdByPosition(ad_position)
  MiniLog("Ad_GetAdSourceIdByPosition ad_position = ", ad_position)
  local adSourceId = ""
  if GetClientInfo():isAndroid() then
    adSourceId = InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("getAdSource"):setSignature("(I)Ljava/lang/String;"):addInt(tonumber(ad_position)):build():invokeStatic():getString()
    MiniLog("Ad_GetAdSourceIdByPosition android adSourceId = ", ad_position, adSourceId)
  elseif GetClientInfo():isApple() then
    if SdkManager.getAdSourceName then
      adSourceId = SdkManager:getAdSourceName(tonumber(ad_position))
    end
    MiniLog("Ad_GetAdSourceIdByPosition apple adSourceId = ", ad_position, adSourceId)
  end
  return adSourceId
end

function Ad_IsAdCanClick(ad_position)
  local ad_info = GetInst("AdService"):GetAdInfoByPosId(ad_position)
  if IsAdUseNewLogic(ad_position) then
    return ad_data_new.canShow(ad_position, ad_info)
  else
    return t_ad_data.canShow(ad_position, ad_info)
  end
end
