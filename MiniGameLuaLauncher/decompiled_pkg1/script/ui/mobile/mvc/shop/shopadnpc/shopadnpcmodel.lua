local ShopAdNpcModel = Class("ShopAdNpcModel", ClassList.UIBaseModel)

function ShopAdNpcModel:Create(param)
  return ClassList.ShopAdNpcModel.new(param)
end

function ShopAdNpcModel:Init()
  self:ResetData()
  self:InitConfigData()
end

function ShopAdNpcModel:ResetData()
  self.data.CurSelectTabId = 1
  self.data.CurSelectGoodInfo = {}
  self.data.AutoRefreshTimerId = 0
  self.data.IsNeedReportPropButton = true
end

function ShopAdNpcModel:IsCurChanelHasAd()
  local isOpenAd = false
  if ns_data.server_advert_config and ns_data.server_advert_config.adnpc_cfg then
    local apiids = ns_data.server_advert_config.adnpc_cfg.ad_apiids
    if check_apiid_ver_conditions({apiids = apiids}) then
      isOpenAd = true
    end
  end
  return isOpenAd
end

function ShopAdNpcModel:IsAdNPCFuncCanUse()
  if ns_data.server_advert_config and ns_data.server_advert_config.adnpc_cfg and check_apiid_ver_conditions(ns_data.server_advert_config) and ns_data.server_advert_config.switch == 1 then
    return true
  end
  return false
end

function ShopAdNpcModel:IsAntiPlugInFuncCanUse()
  if ns_data.server_advert_config and ns_data.server_advert_config.adnpc_cfg and check_apiid_ver_conditions(ns_data.server_advert_config) and ns_data.server_advert_config.adnpc_cfg.anti_plugin_switch then
    return true
  end
  return false
end

function ShopAdNpcModel:IsCelebrationOpen()
  local festivalTimes = ns_data.server_advert_config.festivalTimes
  if festivalTimes == nil then
    return false
  end
  local curTime = AccountManager:getSvrTime()
  if not (festivalTimes.BeginTime and festivalTimes.EndTime) or festivalTimes.BeginTime > 0 and festivalTimes.EndTime > 0 and (curTime < festivalTimes.BeginTime or curTime > festivalTimes.EndTime) then
    return false
  end
  return true
end

function ShopAdNpcModel:InitConfigData()
  local NpcAd_Config = ns_data.server_advert_config.adnpc_cfg
  if NpcAd_Config == nil then
    return
  end
  self.data.GoodList = {}
  for i = 1, #NpcAd_Config.good_list do
    local value = NpcAd_Config.good_list[i]
    local tabId = value.ItemType + 1
    if self.data.GoodList[tabId] == nil then
      self.data.GoodList[tabId] = {}
      self.data.GoodList[tabId].WeightSum = 0
      self.data.GoodList[tabId].Count = 0
    end
    table.insert(self.data.GoodList[tabId], value.ID, value)
    self.data.GoodList[tabId].WeightSum = value.ItemWeight + self.data.GoodList[tabId].WeightSum
    self.data.GoodList[tabId].Count = self.data.GoodList[tabId].Count + 1
  end
end

function ShopAdNpcModel:SetServerData(info)
  self.data.ServerData = info or {
    refresh_time = 0,
    purchase_count = 0,
    reward_list = {}
  }
end

function ShopAdNpcModel:GetCurRewardData()
  if self.data.ServerData then
    return self.data.ServerData.reward_list
  end
  return nil
end

function ShopAdNpcModel:GetRewardBtnStatusById(id)
  if self.data.ServerData and self.data.ServerData.reward_list[id] then
    return self.data.ServerData.reward_list[id].status
  end
  return 0
end

function ShopAdNpcModel:GetPurchaseCount()
  if self.data.ServerData then
    return self.data.ServerData.purchase_count
  end
  return 0
end

function ShopAdNpcModel:SetCurSelectTabId(id)
  self.data.CurSelectTabId = id
end

function ShopAdNpcModel:GetCurSelectTabId()
  return self.data.CurSelectTabId
end

function ShopAdNpcModel:SetCurSelectGoodInfo(info)
  self.data.CurSelectGoodInfo = info
end

function ShopAdNpcModel:GetCurSelectGoodInfo()
  return self.data.CurSelectGoodInfo
end

function ShopAdNpcModel:GetGoodListByTabId(tabId)
  return self.data.GoodList[tabId]
end

function ShopAdNpcModel:GetShowGoodNum(tabId)
  if self.data.GoodList[tabId] and self.data.GoodList[tabId].Count then
    if self.data.GoodList[tabId].Count < 8 then
      return self.data.GoodList[tabId].Count
    elseif tabId == 6 then
      return self.data.GoodList[tabId].Count
    else
      return 8
    end
  end
  return 0
end

function ShopAdNpcModel:GetAutoRefreshGoodTime()
  local NpcAd_Config = ns_data.server_advert_config.adnpc_cfg
  if NpcAd_Config == nil then
    return
  end
  local today_refresh_list = {}
  local autoInfo = NpcAd_Config.refresh_good_list.auto
  if autoInfo and 0 < #autoInfo then
    for i = 1, #autoInfo do
      local timeInfo = GetFutureTime(0, autoInfo[i])
      today_refresh_list[i] = {
        timeInfo,
        autoInfo[i],
        os.date("%H:%M", timeInfo)
      }
    end
  end
  return today_refresh_list
end

function ShopAdNpcModel:GetManualRefreshGoodInfo()
  local NpcAd_Config = ns_data.server_advert_config.adnpc_cfg
  if NpcAd_Config == nil then
    return
  end
  return NpcAd_Config.refresh_good_list.manual
end

function ShopAdNpcModel:GetActivityGoodList(tabId)
  local goodsId = {}
  local good_list = self.data.GoodList[tabId]
  local isOpenAd = self:IsCurChanelHasAd()
  for index, value in pairs(good_list) do
    if type(value) == "table" and (isOpenAd or value.IsAdGood ~= 2) then
      table.insert(goodsId, value)
    end
  end
  table.sort(goodsId, function(a, b)
    return a.ItemWeight > b.ItemWeight
  end)
  return goodsId
end

function ShopAdNpcModel:GetRandomGoodList(tabId, isManual)
  if tabId == 6 then
    local goodsId = self:GetActivityGoodList(tabId)
    return goodsId
  end
  local history = getkv("AdNpc_GoodsID_History") or {
    [1] = {createTime = 0, idList = nil},
    [2] = {createTime = 0, idList = nil},
    [3] = {createTime = 0, idList = nil},
    [4] = {createTime = 0, idList = nil},
    [5] = {createTime = 0, idList = nil}
  }
  local isNeedRandom = false
  if isManual or history[tabId] == nil or next(history[tabId]) == nil then
    isNeedRandom = true
  end
  local randomList = {}
  if isNeedRandom then
    local list = self.data.GoodList[tabId] or {}
    local i = 1
    for _, value in pairs(list) do
      if type(value) == "table" then
        local weight = value.ItemWeight + math.random(1, list.WeightSum)
        randomList[i] = {
          ID = value.ID,
          State = 1,
          ItemWeight = weight
        }
        i = i + 1
      end
    end
    table.sort(randomList, function(a, b)
      return a.ItemWeight > b.ItemWeight
    end)
    history[tabId] = randomList
    setkv("AdNpc_GoodsID_History", history)
    self:SetReportPropButtonState(true)
  else
    randomList = history[tabId]
  end
  return randomList
end

function ShopAdNpcModel:UpdateRandomGoodList(tabId, ID, State)
  local history = getkv("AdNpc_GoodsID_History")
  if history and history[tabId] then
    for i = 1, #history[tabId] do
      if history[tabId][i].ID == ID then
        history[tabId][i].State = State
        break
      end
    end
    setkv("AdNpc_GoodsID_History", history)
  end
end

function ShopAdNpcModel:SetAutoRefreshTimerId(timerId)
  self.data.AutoRefreshTimerId = timerId
end

function ShopAdNpcModel:GetAutoRefreshTimerId()
  return self.data.AutoRefreshTimerId
end

function ShopAdNpcModel:SetReportPropButtonState(isNeed)
  self.data.IsNeedReportPropButton = isNeed
end

function ShopAdNpcModel:GetReportPropButtonState()
  return self.data.IsNeedReportPropButton
end
