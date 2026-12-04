local NewBattlePassService = Class("NewBattlePassService")
local instance

function NewBattlePassService:GetInst()
  if instance == nil then
    instance = ClassList.NewBattlePassService.instance()
  end
  return instance
end

function NewBattlePassService:Init()
end

function NewBattlePassService:LoadBattlePassSeasonInfo(isClick, notuse_cache)
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    ShowGameTipsWithoutFilter(GetS(55788))
    return
  end
  
  local function callback(ret)
    if not g_HttpMergeData.get_season_info then
      g_HttpMergeData.get_season_info = {}
    end
    g_HttpMergeData.get_season_info.data = ret
    g_HttpMergeData.get_season_info.time = os.time()
    if isClick then
      ShowLoadLoopFrame(false)
    end
    if type(ret) == "string" then
      ret = safe_string2table(ret)
    end
    if ret and ret.ret and ret.ret == 0 then
      if IsHandleBuyBPCardSuccessCallBack then
        IsHandleBuyBPCardSuccessCallBack = false
        local _uiCtrl = GetInst("UIManager"):GetCtrl("NewBattlePassReward")
        if _uiCtrl then
          _uiCtrl:BuyBPCardSuccessCallBack()
        end
      end
      local nType = 0
      if ret.redpoint and 0 < ret.redpoint then
        nType = 1
      elseif ret.missionpoint and 0 < ret.missionpoint then
        nType = 2
      end
      GetInst("MinilobbyPupTextMgr"):CheckBattlePassTextTip(nType)
      local BPDataMgr = GetInst("NewBattlePassDataManager")
      BPDataMgr:UpdateBPPlayerInfo(ret)
      if getglobal("NewBattlePass"):IsShown() then
        GetInst("UIManager"):GetCtrl("NewBattlePass"):UpdateBPPlayerInfo()
      end
      if GetNewBpABResult() then
        local ui = GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl")
        if ui then
          ui:ShowSeasonInfo()
          ui:InitRewardList()
        end
      end
      local configCurSeasonId = BPDataMgr:GetCurSeasonId()
      local playerCurSeasonId, name = BPDataMgr:GetBPSeasonInfo()
      if 0 < playerCurSeasonId then
        if configCurSeasonId ~= playerCurSeasonId then
        end
      else
        Log("LoadBattlePassSeasonInfo_error")
        if isClick then
          ShowGameTipsWithoutFilter(GetS(35206))
        end
      end
    else
      Log("LoadBattlePassSeasonInfo_error")
      if isClick then
        if ret and ret.ret == 1 then
          ShowGameTipsWithoutFilter(GetS(55787))
        elseif ret and ret.ret == 24 then
          ShowGameTipsWithoutFilter(GetS(55787))
        elseif ret and ret[1] and ret[1].ret == 23 then
          ShowGameTipsWithoutFilter(GetS(55788))
        else
          ShowGameTipsWithoutFilter(GetS(32218))
        end
      end
    end
  end
  
  if isClick then
    ShowLoadLoopFrame(true, "LoadBattlePassSeasonInfo_loading")
  end
  if g_HttpMergeData.get_season_info and g_HttpMergeData.get_season_info.data and not notuse_cache then
    if type(g_HttpMergeData.get_season_info.data) == "string" then
      g_HttpMergeData.get_season_info.data = safe_string2table(g_HttpMergeData.get_season_info.data)
    end
    callback(g_HttpMergeData.get_season_info.data, true)
  else
    local url = g_http_root .. "/miniw/battlepass?&act=get_season_info&" .. http_getS1()
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
end

function NewBattlePassService:GetBPPlayerSeasonRewardInfo()
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    return
  end
  local userData = {
    reqUin = AccountManager:getUin()
  }
  
  local function callback(ret, userData)
    ShowLoadLoopFrame(false)
    if userData and userData.reqUin ~= AccountManager:getUin() then
      LogRedDot("BP\230\130\166\228\186\171\229\141\161-[GetBPPlayerSeasonRewardInfo]\228\184\138\230\138\165\228\187\187\229\138\161\232\191\155\229\186\166 \229\164\177\232\180\165 \232\175\183\230\177\130\232\180\166\229\143\183\228\184\141\228\184\128\232\135\180 reqUin=", userData.reqUin)
      return
    end
    if ret and ret.ret and ret.ret == 0 and ret.reward_list then
      GetInst("NewBattlePassDataManager"):SetBPPlayerRewardState(ret.reward_list)
      if getglobal("NewBattlePassReward"):IsShown() then
        GetInst("UIManager"):GetCtrl("NewBattlePassReward"):InitRewardListView()
      end
      GetInst("NewBattlePassDataManager"):UpdateRewardRedDot(ret.reward_list)
      if GetNewBpABResult() then
        local ui = GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl")
        if ui then
          ui:InitRewardList()
        end
      end
    elseif ret and ret.ret and ret.ret == 1 then
      Log("season is over")
    else
      Log("get_reward_statusinfo error")
    end
    local eventMgr = GetInst("eventMgr")
    eventMgr:dispatch(EnumGameEvent.BattlePass_OnGetRewardInfo)
  end
  
  ShowLoadLoopFrame(true, "get_reward_statusinfo loading")
  local url
  if GetNewBpABResult() then
    url = g_http_root .. "/miniw/battlepass?&act=get_reward_statusinfo_oversea&" .. http_getS1()
  else
    url = g_http_root .. "/miniw/battlepass?&act=get_reward_statusinfo&" .. http_getS1()
  end
  ns_http.func.rpc(url, callback, userData, nil, true)
end

function NewBattlePassService:GetBPPlayerAllReward()
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    return
  end
  
  local function callback(ret)
    ShowLoadLoopFrame(false)
    if ret and ret.ret and ret.ret == 0 then
      if GetNewBpABResult() then
        if GetInst("MiniUIManager"):IsShown("MiniUIBattlePassCtrl") then
          GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl"):ReceivedAllSuccessCallBack()
        end
      else
        GetInst("UIManager"):GetCtrl("NewBattlePassReward"):ReceivedAllSuccessCallBack()
      end
      GetInst("NewBattlePassService"):GetBPPlayerSeasonRewardInfo()
    else
      Log("get_all_rewards error")
      ShowGameTipsWithoutFilter(GetS(35206))
    end
  end
  
  ShowLoadLoopFrame(true, "get_all_rewards loading")
  local url
  if GetNewBpABResult() then
    url = g_http_root .. "/miniw/battlepass?&act=get_all_rewards_oversea&" .. http_getS1()
  else
    url = g_http_root .. "/miniw/battlepass?&act=get_all_rewards&" .. http_getS1()
  end
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function NewBattlePassService:GetBPPlayerReward(level, type, id, rewardInfo)
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    return
  end
  
  local function callback(ret)
    ShowLoadLoopFrame(false)
    if ret and ret.ret and ret.ret == 0 then
      if ret.reward_list then
        GetInst("NewBattlePassDataManager"):SetBPPlayerRewardState(ret.reward_list)
      end
      if getglobal("NewBattlePassReward"):IsShown() then
        GetInst("UIManager"):GetCtrl("NewBattlePassReward"):ReceivedSuccessCallBack()
      end
      if GetInst("MiniUIManager"):IsShown("MiniUIBattlePassCtrl") then
        GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl"):ReceivedSuccessCallBack()
      end
    else
      Log("receive_reward error")
      ShowGameTipsWithoutFilter(GetS(35206))
    end
  end
  
  if rewardInfo then
    ShowLoadLoopFrame(true, "receive_reward loading")
    local info = string.format("level=%d&type=%d&id=%d&itemid=%d&num=%d&", level, type, id, rewardInfo.ItemId, rewardInfo.ItemNum)
    local url
    if GetNewBpABResult() then
      url = g_http_root .. "/miniw/battlepass?&act=receive_reward_oversea&" .. info .. http_getS1()
    else
      url = g_http_root .. "/miniw/battlepass?&act=receive_reward&" .. info .. http_getS1()
    end
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
end

function NewBattlePassService:GetBPPlayerExchangeInfo()
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    return
  end
  
  local function callback(ret)
    ShowLoadLoopFrame(false)
    if ret and ret.ret and ret.ret == 0 and ret.list then
      local BPDataMgr = GetInst("NewBattlePassDataManager")
      BPDataMgr:SetBPPlayerExchangeState(ret.list)
      if ret.integral then
        BPDataMgr:SetBPPlayerScore(ret.integral)
      end
      if getglobal("NewBattlePassExchange"):IsShown() then
        GetInst("UIManager"):GetCtrl("NewBattlePassExchange").view:Refresh()
      end
    else
      Log("get_goods_status error")
      ShowGameTipsWithoutFilter(GetS(35206))
    end
  end
  
  ShowLoadLoopFrame(true, "get_goods_status loading")
  local url = g_http_root .. "/miniw/battlepass?&act=get_goods_status&" .. http_getS1()
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function NewBattlePassService:GetBPPlayerExchange(goodId, itemId, itemNum, needScore)
  if not check_apiid_ver_conditions(ns_shop_config2.battle_pass_sell) then
    return
  end
  local reportData = {
    standby1 = itemId,
    standby2 = itemNum,
    standby3 = needScore,
    slot = goodId
  }
  
  local function callback(ret)
    ShowLoadLoopFrame(false)
    local purchaseType = ret.ret == 0 and "purchase_succeed" or "purchase_failed"
    standReportEvent("55", "NEW_BP_EXCHANGE", "Exchange", purchaseType, reportData)
    if ret and ret.ret and ret.ret == 0 and ret.list then
      local BPDataMgr = GetInst("NewBattlePassDataManager")
      BPDataMgr:SetBPPlayerExchangeState(ret.list)
      if ret.integral then
        BPDataMgr:SetBPPlayerScore(ret.integral)
      end
      if getglobal("NewBattlePassExchange"):IsShown() then
        GetInst("UIManager"):GetCtrl("NewBattlePassExchange"):ExchangeSuccessCallBack()
      end
    elseif ret and ret.ret and ret.ret == 28 then
      ShowGameTipsWithoutFilter(GetS(70440))
    elseif ret and ret.ret and ret.ret == 29 then
      ShowGameTipsWithoutFilter(GetS(70441))
    elseif ret and ret.ret and ret.ret == 30 then
      ShowGameTipsWithoutFilter(GetS(70442))
    else
      Log("points_exchange error")
      ShowGameTipsWithoutFilter(GetS(35206))
    end
  end
  
  if goodId and itemId and itemNum and needScore then
    ShowLoadLoopFrame(true, "points_exchange loading")
    local info = string.format("goodid=%d&itemid=%d&num=%d&integral=%d&", goodId, itemId, itemNum, needScore)
    local url = g_http_root .. "/miniw/battlepass?&act=points_exchange&" .. info .. http_getS1()
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
end
