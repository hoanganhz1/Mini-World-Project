local ShopRechargeModel = Class("ShopRechargeModel", ClassList.UIBaseModel)

function ShopRechargeModel:Create(param)
  return ClassList.ShopRechargeModel.new(param)
end

function ShopRechargeModel:Init()
  self.data.miniCoinList = {}
  self.miniCoinAskForList = {}
  self.data.rechargeLimitAndTotal = nil
end

function ShopRechargeModel:GetMiniCoinList()
  return self.data.miniCoinList
end

function ShopRechargeModel:GetMiniCoinListNum()
  return #self.data.miniCoinList
end

function ShopRechargeModel:GetMiniCoinTabByIndex(index)
  if self.data.miniCoinList and self.data.miniCoinList[index] then
    return self.data.miniCoinList[index]
  end
  return nil
end

function ShopRechargeModel:GetFirstRechargeGiftId()
  local firstRechargeGiftId = self.define.ns_ma.server_config[self.define.firstRechargeData.index][1].gift[1].id
  local firstRechargeStat = self.define.ns_ma.reward_list[self.define.firstRechargeData.id].stat
  return firstRechargeGiftId, firstRechargeStat
end

function ShopRechargeModel:SetMonthRechargeData(monthRechargeData)
  self.data.rechargeLimitAndTotal = monthRechargeData
end

function ShopRechargeModel:GetMonthRechargeData()
  return self.data.rechargeLimitAndTotal
end

function ShopRechargeModel:GetMiniCoinDataByIndex(index)
  if GetClientInfo():getApiId() == 5 then
    index = index + 13
  end
  return DefMgr:getMiniCoinDefByIndex(index)
end

function ShopRechargeModel:InsertMiniCoinData(miniCoinDef)
  if self:CanLoadMiniCoin(miniCoinDef) and not self:IsMiniCoinUnavailble(miniCoinDef) then
    if miniCoinDef.Order and miniCoinDef.Order > 0 then
      local orderIndex = 0
      for idx = 1, miniCoinDef.Order do
        local index = miniCoinDef.Order + 1 - idx
        if self.data.miniCoinList[index] and 0 < self.data.miniCoinList[index].Order then
          orderIndex = index + 1
          break
        end
      end
      if orderIndex == 0 then
        if self.data.miniCoinList[1] and 0 < self.data.miniCoinList[1].Order then
          table.insert(self.data.miniCoinList, miniCoinDef.Order, miniCoinDef)
        else
          table.insert(self.data.miniCoinList, 1, miniCoinDef)
        end
      elseif 0 < orderIndex then
        table.insert(self.data.miniCoinList, orderIndex, miniCoinDef)
      else
        table.insert(self.data.miniCoinList, miniCoinDef)
      end
    else
      table.insert(self.data.miniCoinList, miniCoinDef)
    end
  end
  self:CopyToMiniCoinAskForList()
end

function ShopRechargeModel:CopyToMiniCoinAskForList()
  for i = 1, #self.data.miniCoinList do
    local data = self.data.miniCoinList[i]
    local copyData = {
      ID = data.ID,
      Name = data.Name,
      IconId = data.IconId,
      Num = data.Num,
      Cost = data.Cost,
      Desc = data.Desc,
      IsHide = data.IsHide,
      Tag = data.Tag
    }
    if copyData.ID == 12 or copyData.ID == 13 then
      copyData.Desc = ""
    end
    self.miniCoinAskForList[i] = copyData
  end
end

function ShopRechargeModel:LoadMiniCoinList()
  self.data.miniCoinList = {}
  local num = DefMgr:getMiniCoinNum()
  local commodityID = GetGPCommodityID()
  for i = 1, num do
    local miniCoinDef = self:GetMiniCoinDataByIndex(i - 1)
    local gpinfo = self:GetGPCommodityInfo()
    local coinIndex = miniCoinDef.ID
    if gpinfo and commodityID[coinIndex] and gpinfo[commodityID[coinIndex]] then
      miniCoinDef.GPCost = gpinfo[commodityID[coinIndex]]
    end
    self:InsertMiniCoinData(miniCoinDef)
  end
  table.sort(self.data.miniCoinList, function(a, b)
    if a.Order ~= 0 and b.Order ~= 0 then
      if a.Order < b.Order then
        return true
      end
    elseif a.Order > b.Order then
      return true
    elseif a.Order == b.Order and a.ID < b.ID then
      return true
    end
    return false
  end)
  self:AddMiniCoinPorduct()
  if if_show_miniCoin_friendPay() then
    self:AddMiniCoinAskForItem()
  end
  self:GetUnlimitedCfg()
  self.define.miniCoinList = nil
  self.define.miniCoinList = copy_table(self.data.miniCoinList)
end

function ShopRechargeModel:GetGPCommodityInfo()
  if not IsUseGooglePlayGoods() then
    return nil
  end
  if self.data.GPCommodityInfo and self.data.GPCommodityInfo ~= {} then
    return self.data.GPCommodityInfo
  end
  self.data.GPCommodityInfo = {}
  if not GetClientInfo():isAndroid() then
    return nil
  end
  local info = InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("GetGoogleGoodsLocalPrice"):setSignature("()Ljava/lang/String;"):build():invokeStatic():getString()
  local ok, info = pcall(JSON.decode, JSON, info)
  if not ok or info == nil or info == "" or info == "{}" then
    return nil
  end
  self.define.GPCommodityInfoUsable = true
  self.data.GPCommodityInfo = info
  return info
end

function ShopRechargeModel:IsMiniCoinUnavailble(miniCoinDef)
  local shop_recharge = ns_shop_config2.shop_recharge
  if shop_recharge and shop_recharge.double_reward and check_apiid_ver_conditions(shop_recharge.double_reward) then
    local double_reward = shop_recharge.double_reward
    local apiId = GetClientInfo():getApiId()
    local config
    if GetClientInfo():isApple() then
      if 300 <= apiId then
        config = double_reward.minicoin_ios_en
      else
        config = double_reward.minicoin_ios
      end
    elseif 300 <= apiId and apiId <= 399 then
      if apiId == 345 or apiId == 346 then
        config = double_reward.minicoin_ios_en
      else
        config = double_reward.minicoin_google
      end
    elseif apiId == 410 or apiId == 402 or apiId == 411 then
      config = double_reward.minicoin_google
    else
      config = double_reward.minicoin
    end
    if config then
      for i = 1, #config do
        if config[i].id == miniCoinDef.ID and config[i].open == 0 then
          return true
        end
      end
    end
  end
  return false
end

function ShopRechargeModel:CanLoadMiniCoin(miniCoinDef)
  if miniCoinDef == nil then
    return false
  end
  local alreadyNum = AccountManager:getAccountData():getAlreadyBuyNum(miniCoinDef.PurchaseLimitID)
  if miniCoinDef.IsHide then
    return false
  end
  if miniCoinDef.PurchaseLimitID > 0 and alreadyNum >= miniCoinDef.BuyNum then
    return false
  end
  if GetClientInfo():getApiId() ~= 6 and GetClientInfo():getApiId() ~= 5 and not SdkManager:hasTPPay() and miniCoinDef.Cost > 30 then
    return false
  end
  return true
end

function ShopRechargeModel:AddMiniCoinPorduct()
  if not isAbroadEvn() and if_show_shop_subscription() then
    local data = GetInst("ShopDataManager"):GetRechargeProductInfo()
    local status = GetInst("ShopDataManager"):GetMiniCoinSubscribeStatus()
    for index = 1, #data do
      if next(status) then
        if status[index] == 0 then
          table.insert(self.data.miniCoinList, data[index])
        end
      else
        table.insert(self.data.miniCoinList, data[index])
      end
    end
  end
end

function ShopRechargeModel:AddMiniCoinAskForItem()
  if ns_shop_config2 and ns_shop_config2.demand_minicoin_conf and ns_shop_config2.demand_minicoin_conf.cfg then
    local cfg = ns_shop_config2.demand_minicoin_conf.cfg
    local miniCoinDef = {
      Name = GetS(30305),
      IconId = cfg.IconId,
      Num = 0,
      Cost = 0,
      Desc = GetS(30306),
      IsHide = cfg.IsHide,
      Tag = self.define.buyItemTag.askfor
    }
    table.insert(self.data.miniCoinList, miniCoinDef)
  end
end

function ShopRechargeModel:GetMiniCoinAskForList()
  return self.miniCoinAskForList
end

function ShopRechargeModel:GetRechargeLimitAndTotal()
  local limit_rule = ns_version.anti_addiction and ns_version.anti_addiction.limit_rule
  local idCardInfo = AccountManager:idcard_info()
  if not idCardInfo then
    self:SetMonthRechargeData(nil)
    return nil
  elseif limit_rule and idCardInfo.age and idCardInfo.age >= 0 and idCardInfo.age < 18 then
    for k, v in ipairs(limit_rule) do
      if v.age_control then
        local age_control = v.age_control
        for _, v in ipairs(age_control) do
          if v.age and idCardInfo.age >= v.age.min and idCardInfo.age <= v.age.max then
            if v.pay and v.pay.amount and 0 < v.pay.amount then
              local recharge_month_total = 0
              local recharge_curmonth = AccountManager.account.leveldb and AccountManager.account.leveldb.recharge_curmoth
              local displace = limit_rule and limit_rule.policyAgeControlurl and limit_rule.policyAgeControlurl.displace or 10
              if recharge_curmonth and recharge_curmonth.minimoney then
                recharge_month_total = recharge_curmonth.minimoney / displace
              end
              local monthRechargeData = {
                total = recharge_month_total,
                limit = v.pay.amount
              }
              self:SetMonthRechargeData(monthRechargeData)
              return monthRechargeData
            else
              self:SetMonthRechargeData(nil)
              return nil
            end
          end
        end
      end
    end
  end
end

function ShopRechargeModel:CheckRechargeGuide()
  local Normal_rechageguide_apiids = ns_version.anti_addiction and ns_version.anti_addiction.Normal_rechageguide_apiids
  if Normal_rechageguide_apiids and type(Normal_rechageguide_apiids) == "string" then
    local finder = "," .. GetClientInfo():getApiId() .. ","
    local ret = string.find("," .. Normal_rechageguide_apiids .. ",", finder)
    if ret then
      self.define.bShowRechargeGuide = true
    end
  end
end

function ShopRechargeModel:GetUnlimitedCfg()
  local cfg = copy_table(ns_shop_config2.unlimited_data)
  if cfg and check_apiid_ver_conditions(cfg) then
    cfg.Num = 0
    cfg.Cost = 0
    cfg.Desc = ""
    cfg.Name = ""
    cfg.ProductID = 0
    cfg.ID = 0
    cfg.Tag = 5
    cfg.IsHide = 0
    cfg.IconId = 0
    table.insert(self.data.miniCoinList, cfg)
  end
end
