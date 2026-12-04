ad_data_new = {
  curADCallBack = nil,
  curAdCallData = nil,
  curADFailedCallBack = nil,
  positionId = 0,
  browserPositionId = 0,
  onlineRoomFailNum = 0,
  fruitInfo = {},
  exchangeNpcTrade = {},
  lostConnectPosId = 0,
  PriorityAdConfig = {
    [26] = {
      adList = {
        {pos = 26, trigger_priority = 999999999},
        {pos = 16, trigger_priority = 999999999},
        {pos = 14, trigger_priority = 999999999}
      }
    },
    allPriorityAdList = {
      26,
      14,
      16,
      5,
      9,
      27,
      51
    },
    allPriorityAdInfo = {}
  },
  allAdList = {
    [1] = {
      5,
      19,
      6,
      7,
      21,
      29,
      51,
      34,
      9,
      27
    },
    [2] = {
      26,
      14,
      16,
      36
    },
    [3] = {20, 37},
    [4] = {
      105,
      17,
      30,
      31,
      101,
      102,
      103,
      104,
      106,
      107,
      108,
      109
    },
    [5] = {
      2,
      17,
      30,
      31
    },
    [6] = {
      32,
      33,
      10
    }
  },
  allSenceIdList = {
    minilobby = 1,
    shop = 2,
    h5 = 3,
    developerMap = 4,
    map = 5,
    activity = 6
  },
  getAdInfoBySence = function(senceId)
    print("ad_data_new getAdInfoBySence senceId = ", senceId)
    if not (senceId and ad_data_new.allAdList) or not ad_data_new.allAdList[senceId] then
      return
    end
    print("ad_data_new getAdInfoBySence posList = ", ad_data_new.allAdList[senceId])
    GetInst("AdService"):GetAdInfo(ad_data_new.allAdList[senceId])
  end,
  getAdLoadStatus = function(position_id)
    local _, platform_id = GetInst("AdService"):GetAdTypeByAdId(position_id)
    if platform_id then
      return Advertisement:hasLoaded(platform_id, tonumber(position_id))
    end
    return false
  end,
  canShow = function(position_id, ad_info, extraInfo, bIgnoreAdLoad)
    print("ad_data_new canShow position_id = ", position_id, ", ad_info = ", ad_info)
    if position_id and ad_info and ad_info.platform_id then
      ad_data_new.positionId = position_id
      if not Advertisement:hasLoaded(ad_info.platform_id, tonumber(position_id)) and not bIgnoreAdLoad then
        print("ad_data_new canShow position_id = ", position_id, " not loaded")
        return false
      end
      if ad_info.finish and ad_info.finish.ts and ad_info.time_interval and ad_info.finish.ts + ad_info.time_interval >= getServerTime() then
        print("ad_data_new canShow position_id = ", position_id, " is coding")
        return false
      end
      if ad_info.is_channel_max == 1 or ad_info.is_position_max == 1 then
        print("ad_data_new canShow position_id = ", position_id, " is limited")
        return false
      end
      if ad_info.finish and ad_info.finish.count and ad_info.num_total and ad_info.finish.count >= ad_info.num_total then
        print("ad_data_new canShow position_id = ", position_id, " is limited")
        return false
      end
      if extraInfo then
        if position_id == 4 then
          if extraInfo.isLock then
            print("ad_data_new canShow position_id = ", position_id, " npc\228\186\164\230\152\147\229\133\145\230\141\162\231\137\169\229\147\129 isLock")
            return false
          elseif extraInfo.tradeType == 1 then
            local rewardValue = 5
            if ad_info.extra and ad_info.extra.type == 1 then
              rewardValue = ad_info.extra.value or 0
            end
            local getNum = math.floor(rewardValue / (extraInfo.price / extraInfo.num))
            if 0 < getNum then
              return true
            end
          else
            print("ad_data_new canShow position_id = ", position_id, " \230\152\159\230\152\159\232\180\173\228\185\176 \232\180\167\229\184\129\231\177\187\229\158\139\233\148\153\232\175\175")
            return false
          end
        elseif position_id == 7 then
          return true
        end
      elseif position_id == 6 then
        local condition = 2
        if ad_info.extra and ad_info.extra.type == 3 then
          condition = ad_info.extra.condition
        end
        print("kekeke position_id", position_id, ad_data_new.onlineRoomFailNum, condition)
        if condition <= ad_data_new.onlineRoomFailNum then
          ad_data_new.onlineRoomFailNum = 0
          return true
        else
          print("ad_data_new canShow position_id = ", position_id, " \232\129\148\230\156\186\229\164\177\232\180\165\239\188\140\232\174\161\230\149\176\230\157\161\228\187\182\228\184\141\230\187\161\232\182\179")
          return false
        end
      else
        return true
      end
      print("ad_data_new canShow position_id = ", position_id, " \229\164\177\232\180\165\229\142\159\229\155\160\230\156\170\231\159\165")
      return false
    else
      print("ad_data_new canShow position_id = ", position_id, " \229\143\130\230\149\176\233\148\153\232\175\175")
      return false
    end
  end,
  getSortAD = function(t_adPosList)
    print("ad_data_new getSortAD adPosList", t_adPosList)
    local priority
    for index = 1, #t_adPosList do
      priority = GetInst("AdService"):GetAdTriggerPriority(t_adPosList[index].pos)
      print("ad_data_new getSortAD position_id = ", t_adPosList[index].pos, ", priority = ", priority)
      if priority then
        t_adPosList[index].trigger_priority = priority
      else
        t_adPosList[index].trigger_priority = 999999999
      end
    end
    table.sort(t_adPosList, function(a, b)
      return a.trigger_priority <= b.trigger_priority
    end)
    return t_adPosList
  end,
  getCanShowAdPosByMainId = function(position_id, needSort)
    if not (position_id and 0 < position_id and ad_data_new.PriorityAdConfig) or not ad_data_new.PriorityAdConfig[position_id] then
      return nil
    end
    local adPosList = ad_data_new.PriorityAdConfig[position_id].adList
    local adPosInfo = ad_data_new.PriorityAdConfig.allPriorityAdInfo
    if not adPosList or not adPosInfo then
      return nil
    end
    if needSort then
      adPosList = ad_data_new.getSortAD(adPosList)
    end
    local position_id
    for i = 1, #adPosList do
      position_id = adPosList[i].pos
      if adPosInfo[position_id] and ad_data_new.canShow(position_id, adPosInfo[position_id]) then
        print("ad_data_new getCanShowAdPosByMainId position_id = ", position_id, " can show")
        return position_id
      end
    end
    print("ad_data_new getCanShowAdPosByMainId none position_id can show")
    return nil
  end,
  refreshAllPriorityAdInfo = function()
    if not ad_data_new.PriorityAdConfig then
      return
    end
    local posList = ad_data_new.PriorityAdConfig.allPriorityAdList
    print("ad_data_new refreshAllPriorityAdInfo", posList)
    GetInst("AdService"):GetAdInfo(posList, function(adInfo)
      print("fym refreshAllPriorityAdInfo callback, adInfo = ", adInfo)
      ad_data_new.PriorityAdConfig.allPriorityAdInfo = {}
      for k, v in pairs(adInfo or {}) do
        ad_data_new.PriorityAdConfig.allPriorityAdInfo[k] = v
      end
    end)
  end,
  GetAdInfoByPosId = function(position_id)
    if ad_data_new.PriorityAdConfig and ad_data_new.PriorityAdConfig.allPriorityAdInfo then
      return ad_data_new.PriorityAdConfig.allPriorityAdInfo[position_id]
    end
    return nil
  end,
  SetAdInfoByPosId = function(position_id, ad_info)
    if ad_data_new.PriorityAdConfig and ad_data_new.PriorityAdConfig.allPriorityAdInfo then
      ad_data_new.PriorityAdConfig.allPriorityAdInfo[position_id] = ad_info
    end
  end
}

function IsAdUseNewLogic(positionId)
  if not (positionId and business_advert_config and business_advert_config.NewAdSystem) or not business_advert_config.NewAdSystem.IsUseNewAdSystem then
    return false
  end
  if business_advert_config.NewAdSystem.IsUseUinList and business_advert_config.NewAdSystem.UinList then
    local uin = AccountManager:getUin()
    return business_advert_config.NewAdSystem.UinList[uin] and business_advert_config.NewAdSystem.AdPositionId[positionId]
  end
  return business_advert_config.NewAdSystem.AdPositionId[positionId]
end

function StatisticsADNew(type, position_id, ad_info, reward, authorUin, mapId, itemId)
  print("StatisticsADNew type = " .. type .. ", position_id = " .. (position_id or ""))
  
  local function callback(ad_info)
    if ad_info == nil then
      print("StatisticsADNew callback ad_info is nil")
      return
    end
    print("StatisticsADNew callback ad_info = " .. (table.tostring and table.tostring(ad_info) or ""))
    local replace_AdIdList = {
      [27] = 40,
      [9] = 41,
      [26] = 42
    }
    if (type == "show" or type == "againshow") and ad_info.platform_id then
      local static_id = 1300
      local replace_AdId = ad_info.position_id
      if type == "againshow" then
        replace_AdId = replace_AdIdList[position_id]
      end
      if authorUin and mapId and itemId then
        statisticsGameEventNew(static_id, ad_info.platform_id, replace_AdId, authorUin, mapId, itemId, GetCurrentCSRoomId())
      elseif position_id == 105 then
        statisticsGameEventNew(static_id, ad_info.platform_id, replace_AdId, authorUin, mapId, "", GetCurrentCSRoomId())
      else
        statisticsGameEventNew(static_id, ad_info.platform_id, replace_AdId, "", "", "", GetCurrentCSRoomId())
      end
      if isSuportNativeAdChannel() and (ad_info.position_id == 15 or ad_info.position_id == "15") then
        SdkAdShow()
      end
    elseif (type == "onclick" or type == "againonclick") and ad_info.platform_id then
      local static_id = 1301
      local replace_AdId = ad_info.position_id
      if type == "againonclick" then
        replace_AdId = replace_AdIdList[position_id]
      end
      if authorUin and mapId and itemId then
        statisticsGameEventNew(static_id, ad_info.platform_id, replace_AdId, authorUin, mapId, itemId, GetCurrentCSRoomId())
      elseif position_id == 105 then
        statisticsGameEventNew(static_id, ad_info.platform_id, replace_AdId, authorUin, mapId, "", GetCurrentCSRoomId())
      else
        statisticsGameEventNew(static_id, ad_info.platform_id, replace_AdId, "", "", "", GetCurrentCSRoomId())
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
      local replace_AdId = ad_info.position_id
      if type == "againfinish" then
        replace_AdId = replace_AdIdList[position_id]
      end
      if rewardName and rewardNum then
        if authorUin and mapId and itemId then
          statisticsGameEventNew(static_id, ad_info.platform_id, replace_AdId, rewardName, rewardNum, authorUin, mapId, itemId, GetCurrentCSRoomId())
        else
          statisticsGameEventNew(static_id, ad_info.platform_id, replace_AdId, rewardName, rewardNum, "", "", "", GetCurrentCSRoomId())
        end
      elseif rewardName then
        if authorUin and mapId and itemId then
          statisticsGameEventNew(static_id, ad_info.platform_id, replace_AdId, rewardName, "", authorUin, mapId, itemId, GetCurrentCSRoomId())
        else
          statisticsGameEventNew(static_id, ad_info.platform_id, replace_AdId, rewardName, "", "", "", "", GetCurrentCSRoomId())
        end
      elseif authorUin and mapId and itemId then
        statisticsGameEventNew(static_id, ad_info.platform_id, replace_AdId, "", "", authorUin, mapId, itemId, GetCurrentCSRoomId())
      elseif position_id == 105 then
        statisticsGameEventNew(static_id, ad_info.platform_id, replace_AdId, "", "", authorUin, mapId, "", GetCurrentCSRoomId())
      else
        statisticsGameEventNew(static_id, ad_info.platform_id, replace_AdId, "", "", "", "", "", GetCurrentCSRoomId())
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
  
  if type == "finish" or type == "againfinish" then
    if ad_info then
      callback(ad_info)
    else
      GetInst("AdService"):GetAdInfo(position_id, callback)
    end
  else
    local _, platform_id = GetInst("AdService"):GetAdTypeByAdId(position_id)
    if platform_id then
      callback({position_id = position_id, platform_id = platform_id})
    end
  end
end

function OnStatisticsAdEvent(type, positionId)
  if IsAdUseNewLogic(positionId) then
    print("OnStatisticsAdEvent positionId = ", positionId, " use StatisticsADNew")
    StatisticsADNew(type, positionId)
  else
    print("OnStatisticsAdEvent positionId = ", positionId, " use StatisticsAD")
    StatisticsAD(type, positionId)
  end
end

function OnReqWatchADRevive(data, btnName)
  print("OnReqWatchADRevive")
  if btnName == nil or btnName == "right" then
    local positionId = data and data.position or 2
    if IsAdUseNewLogic(positionId) then
      local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(positionId)
      if curWatchADType then
        ad_data_new.curADCallBack = OnRespWatchADReviveNew
        ad_data_new.curADFailedCallBack = OnRespWatchADFailNew
        ad_data_new.reviveAdPositionData = data or {}
        GetInst("AdService"):Ad_StartPlay(positionId, function()
          print("\229\185\191\229\145\138\228\189\141" .. positionId .. " Advertisement:request \231\156\139\229\185\191\229\145\138\229\164\141\230\180\187\232\175\183\230\177\130")
          Advertisement:request(curWatchADType, id, positionId)
          local extra = {
            cid = tostring(GetFromMapid()),
            standby3 = positionId
          }
          AD_StandReportEvent("RESURRECTION_POPUP", "AdPlayResurrectionButton", "ad_play", extra)
          AD_StandReportEventActive(data.mapId, data.position)
        end)
      end
    else
      local curWatchADType, id = t_ad_data.getWatchADIDAndType(positionId)
      if curWatchADType then
        t_ad_data.curADCallBack = OnRespWatchADRevive
        t_ad_data.curADFailedCallBack = OnRespWatchADFail
        t_ad_data.reviveAdPositionData = data or {}
        Advertisement:request(curWatchADType, id, positionId)
        AD_StandReportEventActive(data.mapId, data.position)
        local extra = {
          cid = tostring(GetFromMapid()),
          standby3 = positionId
        }
        AD_StandReportEvent("RESURRECTION_POPUP", "AdPlayResurrectionButton", "ad_play", extra)
      end
    end
  end
end

function OnRespWatchADFailNew(result)
  local positionData = ad_data_new.reviveAdPositionData
  local adPosition = positionData and positionData.position or 2
  local authorUin = positionData and positionData.authorUin
  local mapId = positionData and positionData.mapId
  AD_StandReportEventResult(tostring(GetFromMapid()), adPosition, true, result)
end

function OnRespWatchADFail(result)
  local positionData = t_ad_data.reviveAdPositionData
  local adPosition = positionData and positionData.position or 2
  local authorUin = positionData and positionData.authorUin
  local mapId = positionData and positionData.mapId
  AD_StandReportEventResult(tostring(GetFromMapid()), adPosition, true, result)
end

function OnRespWatchADReviveNew()
  local positionData = ad_data_new.reviveAdPositionData
  local adPosition = positionData and positionData.position or 2
  local authorUin = positionData and positionData.authorUin
  local mapId = positionData and positionData.mapId
  print("OnRespWatchADReviveNew positionData = ", positionData)
  if IsAdUseNewLogic(adPosition) then
    GetInst("AdService"):Ad_Finish(adPosition, function(ad_info)
      if adPosition == 105 then
        local finish_info = {
          MapID = tostring(mapId),
          AuthorUin = authorUin,
          BuyerApiID = GetClientInfo():getApiId(),
          BuyerUin = AccountManager:getUin(),
          BuyerCltVersion = GetClientInfo():GetClientVersion(),
          country = get_game_country(),
          eventTime = os.time(),
          cs_roomid = GetCurrentCSRoomId()
        }
        local _extend_data = GetInst("ExternalRecommendMgr") and GetInst("ExternalRecommendMgr"):OrginazeDeveloperParam() or nil
        finish_info.extend_data = _extend_data
        AccountManager:ad_finish(adPosition, finish_info)
        print("\229\185\191\229\145\138\228\189\141" .. adPosition .. " Ad_Finish \231\156\139\229\185\191\229\145\138\229\164\141\230\180\187\229\155\158\232\176\131")
      else
        AccountManager:ad_finish(adPosition)
        print("\229\185\191\229\145\138\228\189\141" .. adPosition .. " Ad_Finish \231\156\139\229\185\191\229\145\138\229\164\141\230\180\187\229\155\158\232\176\131")
      end
      if adPosition == 105 then
        StatisticsADNew("finish", adPosition, ad_info, nil, authorUin, mapId)
      else
        StatisticsADNew("finish", adPosition, ad_info)
      end
      local extra = {
        cid = tostring(GetFromMapid()),
        standby3 = adPosition
      }
      AD_StandReportEvent("RESURRECTION_POPUP", "AdPlayResurrectionButton", "ad_complete", extra)
      AD_StandReportEventResult(tostring(GetFromMapid()), adPosition)
      if ClientCurGame.getMainPlayer then
        if ClientCurGame and ClientCurGame:getMainPlayer():revive(adPosition) then
          GetInst("MiniUIManager"):CloseUI("DeathFrameAutoGen", true)
        end
        local adConfig = ns_version.revive
        if adConfig and adConfig.ad_reward_switch and adConfig.ad_reward_switch == 1 and adPosition ~= 105 then
          local url = g_http_root .. "miniw/business?"
          local reqParams = {
            act = "revive_ad_reward",
            ad_id = adPosition,
            survival = CurMainPlayer:getSurviveDay()
          }
          local paramStr, md5 = http_getParamMD5(reqParams)
          url = table.concat({
            url,
            paramStr,
            "&md5=",
            md5
          })
          
          local function callback(ret)
            print("kgq revive_ad_reward ret", ret)
            ShowLoadLoopFrame(false)
            if ret and ret.ret == 0 and ClientCurGame and ClientCurGame.getMainPlayer and ClientCurGame:getMainPlayer() then
              local itemData = ret.data
              local prop = {
                ItemId = itemData.itemid,
                ItemNum = itemData.itemnum,
                IsWareHouse = itemData.iswarehouse
              }
              standReportEvent(409, "RESURRECTION_NEW_INTERFACE", "-", "view")
              ReceiveItemLogic(prop, nil, 409, "RESURRECTION_NEW_GETREWARD")
            elseif ret and ret.ret and tonumber(ret.ret) == -47 then
              ShowGameTips(GetS(756))
            elseif not (ret and ret.ret) or not TipsByHttpTimeCheckError(ret.ret) then
              ShowGameTipsWithoutFilter(GetS(3718))
            end
          end
          
          ShowLoadLoopFrame(true, "ad_logic:miniw/business?act=revive_ad_reward")
          ns_http.func.rpc(url, callback, nil, nil, true, true)
        elseif ad_data_new.reviveAdPositionData and ad_data_new.reviveAdPositionData.resid and ad_data_new.reviveAdPositionData.resid > 0 then
          ClientCurGame:getMainPlayer():gainItems(ad_data_new.reviveAdPositionData.resid, ad_data_new.reviveAdPositionData.resnum, 1)
        end
      end
    end)
  end
  ad_data_new.reviveAdPositionData = nil
end

function OnRespWatchADRevive()
  local positionData = t_ad_data.reviveAdPositionData
  local adPosition = positionData and positionData.position or 2
  local authorUin = positionData and positionData.authorUin
  local mapId = positionData and positionData.mapId
  print("OnRespWatchADRevive positionData = ", positionData)
  if adPosition == 105 then
    local finish_info = {
      MapID = tostring(mapId),
      AuthorUin = authorUin,
      BuyerApiID = GetClientInfo():getApiId(),
      BuyerUin = AccountManager:getUin(),
      BuyerCltVersion = GetClientInfo():GetClientVersion(),
      country = get_game_country(),
      eventTime = os.time(),
      cs_roomid = GetCurrentCSRoomId()
    }
    local _extend_data = GetInst("ExternalRecommendMgr") and GetInst("ExternalRecommendMgr"):OrginazeDeveloperParam() or nil
    finish_info.extend_data = _extend_data
    AccountManager:ad_finish(adPosition, finish_info)
  else
    AccountManager:ad_finish(adPosition)
  end
  if adPosition == 105 then
    StatisticsAD("finish", adPosition, nil, authorUin, mapId)
  else
    StatisticsAD("finish", adPosition)
  end
  local extra = {
    cid = tostring(GetFromMapid()),
    standby3 = adPosition
  }
  AD_StandReportEvent("RESURRECTION_POPUP", "AdPlayResurrectionButton", "ad_complete", extra)
  AD_StandReportEventResult(tostring(GetFromMapid()), adPosition)
  if ClientCurGame.getMainPlayer then
    if ClientCurGame and ClientCurGame:getMainPlayer():revive(adPosition) then
      GetInst("MiniUIManager"):CloseUI("DeathFrameAutoGen", true)
    end
    local adConfig = ns_version.revive
    if adConfig and adConfig.ad_reward_switch and adConfig.ad_reward_switch == 1 and adPosition ~= 105 then
      local url = g_http_root .. "miniw/business?"
      local reqParams = {
        act = "revive_ad_reward",
        ad_id = adPosition,
        survival = CurMainPlayer:getSurviveDay()
      }
      local paramStr, md5 = http_getParamMD5(reqParams)
      url = table.concat({
        url,
        paramStr,
        "&md5=",
        md5
      })
      
      local function callback(ret)
        print("kgq revive_ad_reward ret", ret)
        ShowLoadLoopFrame(false)
        if ret and ret.ret == 0 and ClientCurGame and ClientCurGame.getMainPlayer and ClientCurGame:getMainPlayer() then
          local itemData = ret.data
          local prop = {
            ItemId = itemData.itemid,
            ItemNum = itemData.itemnum,
            IsWareHouse = itemData.iswarehouse
          }
          standReportEvent(409, "RESURRECTION_NEW_INTERFACE", "-", "view")
          ReceiveItemLogic(prop, nil, 409, "RESURRECTION_NEW_GETREWARD")
        elseif ret and ret.ret and tonumber(ret.ret) == -47 then
          ShowGameTips(GetS(756))
        elseif not (ret and ret.ret) or not TipsByHttpTimeCheckError(ret.ret) then
          ShowGameTipsWithoutFilter(GetS(3718))
        end
      end
      
      ShowLoadLoopFrame(true, "ad_logic:miniw/business?act=revive_ad_reward")
      ns_http.func.rpc(url, callback, nil, nil, true, true)
    elseif t_ad_data.reviveAdPositionData and t_ad_data.reviveAdPositionData.resid and t_ad_data.reviveAdPositionData.resid > 0 then
      ClientCurGame:getMainPlayer():gainItems(t_ad_data.reviveAdPositionData.resid, t_ad_data.reviveAdPositionData.resnum, 1)
    end
  end
  t_ad_data.reviveAdPositionData = nil
end

function OnReqWatchADRefreshNpcTrade(data, btnName)
  print("OnReqWatchADRefreshNpcTrade")
  if btnName == nil or btnName == "right" then
    local position_id = 3
    if IsAdUseNewLogic(position_id) then
      local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
      if curWatchADType then
        ad_data_new.curADCallBack = OnRespWatchADRefreshNpcTrade
        GetInst("AdService"):Ad_StartPlay(position_id, function()
          Advertisement:request(curWatchADType, id, position_id)
        end)
      end
    else
      local curWatchADType, id = t_ad_data.getWatchADIDAndType(3)
      if curWatchADType then
        t_ad_data.curADCallBack = OnRespWatchADRefreshNpcTrade
        Advertisement:request(curWatchADType, id, 3)
      end
    end
  end
end

function OnRespWatchADRefreshNpcTrade()
  print("OnRespWatchADRefreshNpcTrade")
  local position_id = 3
  if IsAdUseNewLogic(position_id) then
    GetInst("AdService"):Ad_Finish(position_id, function(ad_info)
      AccountManager:ad_finish(position_id)
      StatisticsADNew("finish", position_id, ad_info)
      CurMainPlayer:npcTrade(0, 0, true)
    end)
  else
    AccountManager:ad_finish(3)
    StatisticsAD("finish", 3)
    CurMainPlayer:npcTrade(0, 0, true)
  end
end

function OnReqWatchADExchangeNpcTrade(data, btnName)
  print("OnReqWatchADExchangeNpcTrade")
  if btnName == nil or btnName == "right" then
    local position_id = 4
    if IsAdUseNewLogic(position_id) then
      local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
      if curWatchADType then
        ad_data_new.exchangeNpcTrade.index = data.index
        ad_data_new.exchangeNpcTrade.num = data.num
        ad_data_new.curADCallBack = OnRespWatchADExchangeNpcTrade
        GetInst("AdService"):Ad_StartPlay(position_id, function()
          Advertisement:request(curWatchADType, id, position_id)
        end)
      end
    else
      local curWatchADType, id = t_ad_data.getWatchADIDAndType(4)
      if curWatchADType then
        t_ad_data.exchangeNpcTrade.index = data.index
        t_ad_data.exchangeNpcTrade.num = data.num
        t_ad_data.curADCallBack = OnRespWatchADExchangeNpcTrade
        Advertisement:request(curWatchADType, id, 4)
      end
    end
  end
end

function OnRespWatchADExchangeNpcTrade()
  print("OnRespWatchADExchangeNpcTrade")
  if ad_data_new.exchangeNpcTrade and next(ad_data_new.exchangeNpcTrade) ~= nil then
    print(ad_data_new.exchangeNpcTrade)
    local position_id = 4
    if IsAdUseNewLogic(position_id) then
      GetInst("AdService"):Ad_Finish(position_id, function(ad_info)
        AccountManager:ad_finish(position_id)
        CurMainPlayer:npcTrade(1, ad_data_new.exchangeNpcTrade.index, true, ad_data_new.exchangeNpcTrade.num)
        local IitemId = ClientBackpack:getGridItem(ad_data_new.exchangeNpcTrade.index)
        local def = ItemDefCsv:get(IitemId)
        local text = GetS(3595, def.Name, ad_data_new.exchangeNpcTrade.num)
        StatisticsADNew("finish", position_id, ad_info, {
          Name = def.Name,
          Num = ad_data_new.exchangeNpcTrade.num
        })
        ShowGameTips(text, 1)
        ad_data_new.exchangeNpcTrade = {}
      end)
    else
      AccountManager:ad_finish(4)
      CurMainPlayer:npcTrade(1, t_ad_data.exchangeNpcTrade.index, true, t_ad_data.exchangeNpcTrade.num)
      local IitemId = ClientBackpack:getGridItem(t_ad_data.exchangeNpcTrade.index)
      local def = ItemDefCsv:get(IitemId)
      text = GetS(3595, def.Name, t_ad_data.exchangeNpcTrade.num)
      StatisticsAD("finish", 4, {
        Name = def.Name,
        Num = t_ad_data.exchangeNpcTrade.num
      })
      ShowGameTips(text, 1)
      t_ad_data.exchangeNpcTrade = {}
    end
  end
end

function OnReqWatchADShortenFruitTime(data, btnName)
  print("OnReqWatchADShortenFruitTime", data)
  if btnName == nil or btnName == "right" then
    local position_id = 5
    if IsAdUseNewLogic(position_id) then
      local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
      if curWatchADType then
        ad_data_new.fruitInfo.fruitIndex = data.fruitIndex
        ad_data_new.curADCallBack = OnRespWatchADShortenFruitTime
        ad_data_new.curADFailedCallBack = OnRespWatchADShortenFruitTimeFailNew
        GetInst("AdService"):Ad_StartPlay(position_id, function()
          print("\229\185\191\229\145\138\228\189\1415 \232\175\183\230\177\130\230\146\173\230\148\190\229\185\191\229\145\138")
          Advertisement:request(curWatchADType, id, position_id)
          AD_StandReportEventActive(0, position_id)
        end)
      end
    else
      local curWatchADType, id = t_ad_data.getWatchADIDAndType(5)
      if curWatchADType then
        t_ad_data.fruitInfo.fruitIndex = data.fruitIndex
        t_ad_data.curADCallBack = OnRespWatchADShortenFruitTime
        t_ad_data.curADFailedCallBack = OnRespWatchADFail
        Advertisement:request(curWatchADType, id, 5)
        AD_StandReportEventActive(0, 5)
      end
    end
  end
end

function OnRespWatchADShortenFruitTimeFailNew(result)
  AD_StandReportEventResult(0, 5, true, result)
end

function OnRespWatchADShortenFruitTimeFail(result)
  AD_StandReportEventResult(0, 5, true, result)
end

function OnRespWatchADShortenFruitTime()
  print("OnRespWatchADShortenFruitTime")
  local position_id = 5
  if IsAdUseNewLogic(position_id) then
    GetInst("AdService"):Ad_Finish(position_id, function(ad_info)
      print("AdService Ad_Finish callback", ad_info)
      if ad_data_new.fruitInfo and next(ad_data_new.fruitInfo) ~= nil then
        print(ad_data_new.fruitInfo)
        local oldInfo = ad_data_new.GetAdInfoByPosId(position_id)
        if oldInfo and oldInfo.extra then
          ShowGameTips(GetS(4974, SecondTransforDesc(oldInfo.extra.value or 0)))
        elseif ad_info and ad_info.bouns and ad_info.bouns.reward_num_add and ad_info.extra and ad_info.extra.value then
          ShowGameTips(GetS(4974, SecondTransforDesc(ad_info.extra.value - ad_info.bouns.reward_num_add)))
        end
        ad_data_new.SetAdInfoByPosId(position_id, ad_info)
        local data = ad_data_new.fruitInfo
        AccountManager:ad_finish(position_id, data)
        StatisticsADNew("finish", position_id, ad_info)
        UpdateOneFruit(data.fruitIndex + 1)
        ad_data_new.fruitInfo = {}
        FruitInfoRequestChestReqResult()
        local chestInfosNum = HomeChestMgr:getChestInfosNum()
        UpdateAllFruit(chestInfosNum)
        AD_StandReportEventResult(0, position_id)
      end
    end)
  elseif t_ad_data.fruitInfo and next(t_ad_data.fruitInfo) ~= nil then
    print(t_ad_data.fruitInfo)
    local data = t_ad_data.fruitInfo
    local ad_info = AccountManager:ad_position_info(5)
    AccountManager:ad_finish(5, data)
    StatisticsAD("finish", 5)
    UpdateOneFruit(data.fruitIndex + 1)
    t_ad_data.fruitInfo = {}
    FruitInfoRequestChestReqResult()
    local chestInfosNum = HomeChestMgr:getChestInfosNum()
    UpdateAllFruit(chestInfosNum)
    AD_StandReportEventResult(0, 5)
    if ad_info and ad_info.extra then
      ShowGameTips(GetS(4974, SecondTransforDesc(ad_info.extra.value or 0)))
    end
  end
end

function OnReqWatchADRSConnectLost(data, btnName)
  print("OnReqWatchADRSConnectLost")
  if btnName == nil or btnName == "right" then
    local position_id = data
    if IsAdUseNewLogic(position_id) then
      local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
      if curWatchADType then
        getglobal("RSConnectLostFrame"):Hide()
        ad_data_new.curADCallBack = OnRespWatchADRSConnectLost
        GetInst("AdService"):Ad_StartPlay(position_id, function()
          Advertisement:request(curWatchADType, id, position_id)
        end)
        if position_id == 8 then
          RSConnectLostFrameConfirmBtn_OnClick()
        end
      end
    else
      local curWatchADType, id = t_ad_data.getWatchADIDAndType(data)
      if curWatchADType then
        getglobal("RSConnectLostFrame"):Hide()
        t_ad_data.curADCallBack = OnRespWatchADRSConnectLost
        Advertisement:request(curWatchADType, id, data)
        if data == 8 then
          RSConnectLostFrameConfirmBtn_OnClick()
        end
      end
    end
  end
end

function OnRespWatchADRSConnectLost()
  print("OnRespWatchADRSConnectLost")
  local position_id = ad_data_new.lostConnectPosId
  if IsAdUseNewLogic(position_id) then
    GetInst("AdService"):Ad_Finish(position_id, function(ad_info)
      local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
      if curWatchADType and id then
        if position_id == 6 then
          AccountManager:ad_finish(position_id, {platform_id = id})
        else
          AccountManager:ad_finish(position_id)
        end
        StatisticsADNew("finish", position_id, ad_info)
        getglobal("RSConnectLostFrame"):Hide()
        ad_data_new.lostConnectPosId = 0
      end
    end)
  else
    local position = t_ad_data.lostConnectPosId
    if position == 6 then
      local _, id = t_ad_data.getWatchADIDAndType(6)
      local adPlatform = {platform_id = id}
      AccountManager:ad_finish(position, adPlatform)
    else
      AccountManager:ad_finish(position)
    end
    StatisticsAD("finish", position)
    getglobal("RSConnectLostFrame"):Hide()
    t_ad_data.lostConnectPosId = 0
  end
end

function OnReqWatchADGetMiniBean(data, btnName)
  print("OnReqWatchADGetMiniBean")
  if btnName == nil or btnName == "right" then
    local position_id = 7
    if IsAdUseNewLogic(position_id) then
      local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
      if curWatchADType then
        ad_data_new.curADCallBack = OnRespWatchADGetMiniBean
        ad_data_new.curADFailedCallBack = OnRespWatchADGetMiniBeanFail
        GetInst("AdService"):Ad_StartPlay(position_id, function()
          Advertisement:request(curWatchADType, id, position_id)
          AD_StandReportEventActive("0", position_id)
        end)
      end
    else
      local curWatchADType, id = t_ad_data.getWatchADIDAndType(7)
      if curWatchADType then
        t_ad_data.curADCallBack = OnRespWatchADGetMiniBean
        t_ad_data.curADFailedCallBack = OnRespWatchADGetMiniBeanFail
        Advertisement:request(curWatchADType, id, 7)
        AD_StandReportEventActive("0", position_id)
      end
    end
  end
end

function OnRespWatchADGetMiniBeanFail(result)
  local position_id = 7
  AD_StandReportEventResult("0", position_id, true, result)
end

function OnRespWatchADGetMiniBean()
  print("OnRespWatchADGetMiniBean")
  local position_id = 7
  if IsAdUseNewLogic(position_id) then
    GetInst("AdService"):Ad_Finish(position_id, function(ad_info)
      AccountManager:ad_finish(position_id)
      StatisticsADNew("finish", position_id, ad_info)
      print("NotifyShareOrWatchAD WatchAD")
      NotifyShareOrWatchAD(2)
      AD_StandReportEventResult("0", position_id)
    end)
  else
    AccountManager:ad_finish(7)
    StatisticsAD("finish", 7)
    AD_StandReportEventResult("0", 7)
    print("NotifyShareOrWatchAD WatchAD")
    NotifyShareOrWatchAD(2)
  end
end

function OnReqWatchADActivityFrame()
  print("OnReqWatchADActivityFrame")
  local position_id = 10
  if IsAdUseNewLogic(position_id) then
    local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
    if curWatchADType then
      StatisticsADNew("show", position_id)
      if AccountManager.ad_show then
        AccountManager:ad_show(position_id)
      end
      GetInst("AdService"):Ad_Show(position_id)
      GetInst("AdService"):Ad_StartPlay(position_id, function()
        ad_data_new.curADCallBack = OnRespWatchADActivityFrame
        GetInst("AdService"):GetAdInfo(position_id, function(ad_info)
          if ad_info and ad_info.extra then
            Advertisement:request(curWatchADType, id, position_id, ad_info.extra.value or 0)
          end
        end)
      end)
    end
  else
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(10)
    if curWatchADType then
      StatisticsAD("show", 10)
      if AccountManager.ad_show then
        AccountManager:ad_show(10)
      end
      local rewardValue = AccountManager:ad_position_info(10).extra.value
      t_ad_data.curADCallBack = OnRespWatchADActivityFrame
      Advertisement:request(curWatchADType, id, 10, rewardValue)
    end
  end
end

function OnRespWatchADActivityFrame()
  print("OnRespWatchADActivityFrame")
  local position_id = 10
  if IsAdUseNewLogic(position_id) then
    GetInst("AdService"):Ad_Finish(position_id, function()
      AccountManager:ad_finish(position_id)
    end)
  else
    AccountManager:ad_finish(10)
  end
end

function OnReqWatchADLuckSquarePlayAd(position_id, callBack, reportEventCallBackTbl)
  print("OnRespWatchADLuckSquarePlayAd position_id = ", position_id)
  if IsAdUseNewLogic(position_id) then
    local function failCallback(resultCode)
      AD_StandReportEventResult(0, position_id, true, resultCode)
    end
    
    GetInst("AdService"):Ad_StartPlay(position_id, function()
      local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
      ad_data_new.curADCallBack = OnRespWatchADLuckSquarePlayAd
      ad_data_new.curADFailedCallBack = failCallback
      ad_data_new.curAdCallData = {
        position_id = position_id,
        callBack = callBack,
        reportEventCallBackTbl = reportEventCallBackTbl
      }
      StatisticsADNew("onclick", position_id)
      if reportEventCallBackTbl and reportEventCallBackTbl.click then
        reportEventCallBackTbl.click()
      end
      local isSuccess = Advertisement:request(curWatchADType, id, position_id)
      if isSuccess == 0 or isSuccess == 2 then
        ShowGameTipsWithoutFilter(GetS(4972))
      end
      AD_StandReportEventActive(0, position_id)
      if reportEventCallBackTbl and reportEventCallBackTbl.ad_play then
        reportEventCallBackTbl.ad_play()
      end
    end)
  else
    local function failCallback(resultCode)
      AD_StandReportEventResult(0, position_id, true, resultCode)
    end
    
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(position_id)
    t_ad_data.curADCallBack = OnRespWatchADLuckSquarePlayAd
    t_ad_data.curADFailedCallBack = failCallback
    t_ad_data.curAdCallData = {
      position_id = position_id,
      callBack = callBack,
      reportEventCallBackTbl = reportEventCallBackTbl
    }
    statisticsGameEventNew(1301, id, position_id, "", "", "", GetCurrentCSRoomId())
    if reportEventCallBackTbl and reportEventCallBackTbl.click then
      reportEventCallBackTbl.click()
    end
    local isSuccess = Advertisement:request(curWatchADType, id, position_id)
    if isSuccess == 0 or isSuccess == 2 then
      ShowGameTipsWithoutFilter(GetS(4972))
    end
    AD_StandReportEventActive(0, position_id)
    if reportEventCallBackTbl and reportEventCallBackTbl.ad_play then
      reportEventCallBackTbl.ad_play()
    end
  end
end

function OnRespWatchADLuckSquarePlayAd(data)
  print("OnRespWatchADLuckSquarePlayAd data = ", data)
  local position_id = data.position_id or 0
  local callBack = data.callBack or nil
  local reportEventCallBackTbl = data.reportEventCallBackTbl or nil
  AD_StandReportEventResult(0, position_id)
  if IsAdUseNewLogic(position_id) then
    GetInst("AdService"):Ad_Finish(position_id, function(ad_info)
      if reportEventCallBackTbl and reportEventCallBackTbl.ad_complete then
        reportEventCallBackTbl.ad_complete()
      end
      if IsAdReportUseNewLogic(position_id) then
        if ad_info and ad_info.rewards and ad_info.rewards.ret == ErrorCode.OK then
          if position_id == 32 then
            if gIsDailyPageLuckySquareNodeValid() then
              GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePlayAdvert, {
                IsAdReportUseNewLogic = true,
                data = ad_info.rewards
              })
            else
              LuckSquare_RequestEnterGameCB(ad_info.rewards)
            end
          elseif position_id == 33 then
            GetInst("UIManager"):GetCtrl("LuckSquareRevive"):RequestWatchAdReviveCB(ad_info.rewards, 1)
          end
        end
      elseif position_id == 32 then
        if gIsDailyPageLuckySquareNodeValid() then
          GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePlayAdvert, {IsAdReportUseNewLogic = false})
        else
          LuckSquare_RequestEnterGame(true, 1)
        end
      elseif position_id == 33 then
        GetInst("UIManager"):GetCtrl("LuckSquareRevive"):RequestWatchAdRevive(1)
      end
      if callBack then
        callBack()
      end
    end, {type = 1})
  else
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(position_id)
    statisticsGameEventNew(1302, id, position_id, "", "", "", "", "", GetCurrentCSRoomId())
    threadpool:work(function()
      AccountManager:ad_finish(position_id, {platform_id = id})
    end)
    if reportEventCallBackTbl and reportEventCallBackTbl.ad_complete then
      reportEventCallBackTbl.ad_complete()
    end
    if position_id == 32 then
      if gIsDailyPageLuckySquareNodeValid() then
        GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePlayAdvert, {IsAdReportUseNewLogic = false})
      else
        LuckSquare_RequestEnterGame(true, 1)
      end
    elseif position_id == 33 then
      GetInst("UIManager"):GetCtrl("LuckSquareRevive"):RequestWatchAdRevive(1)
    end
    if callBack then
      callBack()
    end
  end
end
