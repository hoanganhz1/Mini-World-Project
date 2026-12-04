local ShopAdvertLotteryModel = Class("ShopAdvertLotteryModel", ClassList.UIBaseModel)

local function ItemSortFunc(a, b)
  if a.level == b.level then
    return a.itemId < b.itemId
  else
    return a.level < b.level
  end
end

function ShopAdvertLotteryModel:Create(param)
  return ClassList.ShopAdvertLotteryModel.new(param)
end

function ShopAdvertLotteryModel:Init()
  self.data.prizeNotices = {}
  self:InitLotteryCfgInfo()
end

function ShopAdvertLotteryModel:InitLotteryCfgInfo()
  self.lotteryCfg = {}
  self.awardDb = {}
  self.chooseAwardDb = {}
  self.tempLotteryAwardList = {}
  GetInst("ShopConfig"):InitNewMiniDianLotteryConfig()
  local cfg = GetInst("ShopConfig"):GetNewMiniDianLotteryConfig()
  if not cfg then
    print("[error]: InitLotteryCfgInfo: cfg is nil!")
    return
  end
  if not cfg.lottery then
    print("[error]: InitLotteryCfgInfo: cfg.lottery is nil! ")
    return
  end
  if cfg.lottery.awardDef then
    self.awardDb = cfg.lottery.awardDef
  end
  if cfg.lottery.awardDef then
    self.chooseAwardDb = cfg.lottery.chooseAwardDef
  end
  self.lotteryCfg = table.clone(cfg.lottery)
end

function ShopAdvertLotteryModel:GetRefreshLeftDay()
  return math.ceil(self:GetAwardRefreshLeftTime() / 60 / 60 / 24)
end

function ShopAdvertLotteryModel:isChooseAwardAlreadyOwned(awardid)
  local isOwned = false
  local awardDef = self:GetChooseAwardData(awardid)
  local skinId = awardDef.skinId
  if skinId and AccountManager:getAccountData():getSkinTime(skinId) == -1 then
    isOwned = true
  end
  local avatarId = awardDef.avatarId
  if avatarId then
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(avatarId)
    if partDef and partDef.ownedTime == -1 then
      isOwned = true
    end
  end
  local itemId = awardDef.itemId
  if itemId and AccountManager:getAccountData():getAccountItemNum(itemId) > 0 then
    isOwned = true
  end
  return isOwned
end

function ShopAdvertLotteryModel:GetCurChooseAwardIndex()
  if not self.lotteryCfg then
    return 0
  end
  for k, _awardid in pairs(self:GetChooseAwardList()) do
    if self:GetCurChooseAward() == _awardid then
      return k
    end
  end
  return 0
end

function ShopAdvertLotteryModel:GetCurChooseAwardItemId()
  local awardid = self:GetCurChooseAward()
  local data = self:GetChooseAwardData(awardid)
  return data and data.itemId or 0
end

function ShopAdvertLotteryModel:GetCurChooseAward()
  if not self.lotteryCfg then
    return
  end
  return self.lotteryCfg.cur_choose or self:GetDefaultChooseAward()
end

function ShopAdvertLotteryModel:SetCurChooseAward(awardid)
  if not self.lotteryCfg then
    return
  end
  self.lotteryCfg.cur_choose = awardid
end

function ShopAdvertLotteryModel:GetDefaultChooseAward()
  if not self.lotteryCfg then
    return
  end
  return self.lotteryCfg.default_choose
end

function ShopAdvertLotteryModel:GetChooseAwardIDByIdx(index)
  if not self.lotteryCfg then
    return
  end
  if not self.lotteryCfg.chooseAwardList then
    return
  end
  return self.lotteryCfg.chooseAwardList[index]
end

function ShopAdvertLotteryModel:GetChooseAwardList()
  if not self.lotteryCfg then
    return
  end
  return self.lotteryCfg.chooseAwardList
end

function ShopAdvertLotteryModel:GetChooseAwardData(awardid)
  return self.chooseAwardDb[awardid]
end

function ShopAdvertLotteryModel:GetLotteryAwardList()
  return self.lotteryCfg.awardList or {}
end

function ShopAdvertLotteryModel:GetAwardData(awardid)
  if not self.lotteryCfg then
    return
  end
  return self.lotteryCfg.awardDef[awardid]
end

function ShopAdvertLotteryModel:GetAwardItemID(awardid)
  if not self.lotteryCfg then
    return
  end
  if not self.lotteryCfg.awardDef[awardid] then
    return
  end
  return self.lotteryCfg.awardDef[awardid].itemId
end

function ShopAdvertLotteryModel:GetAwardRefreshLeftTime()
  if not self.lotteryCfg then
    return
  end
  if not self.lotteryCfg.end_time then
    return 0
  end
  return self.lotteryCfg.end_time - getServerNow()
end

function ShopAdvertLotteryModel:GetBuy1CostNum()
  return self:GetBuyNumCost(1)
end

function ShopAdvertLotteryModel:GetBuy10CostNum()
  return self:GetBuyNumCost(10)
end

function ShopAdvertLotteryModel:GetBuyNumCost(buyNum)
  if not self.lotteryCfg then
    return self.lotteryCfg.buy1Cost or 0
  end
  if buyNum == 1 then
    return self.lotteryCfg.buy1Cost or 0
  else
    return self.lotteryCfg.buy10Cost or 0
  end
end

function ShopAdvertLotteryModel:GetChooseAwardCostNum()
  if not self.lotteryCfg then
    return
  end
  return self.lotteryCfg.choose_cost
end

function ShopAdvertLotteryModel:GetChooseAwardRefreshLeftTime()
  if not self.lotteryCfg then
    return
  end
  return self.lotteryCfg.choose_end_time - getServerNow()
end

function ShopAdvertLotteryModel:SetTempLotteryDisplayAwardIDs(awardList)
  self.tempLotteryAwardList = awardList
end

function ShopAdvertLotteryModel:GetTempLotteryDisplayItemIDs()
  if not self.tempLotteryAwardList then
    return ""
  end
  local str_items = ""
  for _, awardid in pairs(self.tempLotteryAwardList) do
    local awardDef = self:GetAwardData(awardid)
    awardDef = awardDef or self:GetChooseAwardData(awardid)
    str_items = str_items .. awardDef.itemId .. ","
  end
  return str_items
end

function ShopAdvertLotteryModel:DoReset()
  self.itemListData = nil
end

function ShopAdvertLotteryModel:DoUpdate()
end

function ShopAdvertLotteryModel:getMiniPoint()
  local miniPoint = AccountManager:getAccountData():getADPoint()
  return miniPoint and 0 < miniPoint and miniPoint or 0
end

function ShopAdvertLotteryModel:makeUrl(act, params)
  act = act or ""
  params = params or {}
  local httpRoot = g_http_common
  local url = httpRoot .. "miniw/php_cmd?act=" .. act .. "&"
  for key, val in pairs(params) do
    url = url .. tostring(key) .. "=" .. tostring(val) .. "&"
  end
  url = url .. http_getS1()
  return url
end

function ShopAdvertLotteryModel:getLotteryNoticeUrl(pos)
  local act = "get_minidian_lottery_noti"
  local params = {
    pos = pos or 0
  }
  return self:makeUrl(act, params)
end

function ShopAdvertLotteryModel:setPrizeNotices(list)
  self.data.prizeNotices = list or {}
end

function ShopAdvertLotteryModel:getPrizeNotices()
  return self.data.prizeNotices
end

function ShopAdvertLotteryModel:getAdInfo()
  local adPosition = 26
  local shopAdvertAdInfo = {
    playAdNum = 0,
    playAdMaxNum = 0,
    playAdRemainingNum = 0
  }
  local shopAdvertCtrl = GetInst("UIManager"):GetCtrl("ShopAdvert")
  if shopAdvertCtrl then
    local adInfo = shopAdvertCtrl.model:GetAdInfo()
    if adInfo then
      shopAdvertAdInfo.playAdNum = adInfo.playAdNum or 0
      shopAdvertAdInfo.playAdMaxNum = adInfo.playAdMaxNum or 0
      shopAdvertAdInfo.playAdRemainingNum = adInfo.playAdRemainingNum or 0
      if IsAdUseNewLogic(adPosition) then
        adPosition = ad_data_new.getCanShowAdPosByMainId(adPosition)
      else
        adPosition = t_ad_data.getCanShowAdPosByList(adInfo.newAdPos)
      end
      adPosition = adPosition or 26
    end
  end
  local curCount = shopAdvertAdInfo.playAdNum
  local totalCount = shopAdvertAdInfo.playAdMaxNum
  local remainingCount = shopAdvertAdInfo.playAdRemainingNum
  local normalColor = "657476"
  local countColor = "01C210"
  local text = "#c" .. normalColor .. GetS(30112, tostring(curCount), tostring(totalCount))
  local info = {}
  info.adStr = text
  info.canWatchAd = false
  info.isAdSupport = true
  info.enableTouchBtn = false
  if curCount < totalCount then
    local isSupport = false
    if IsAdUseNewLogic(adPosition) then
      isSupport = ad_data_new.canShow(adPosition, ad_data_new.GetAdInfoByPosId(adPosition))
    else
      isSupport = t_ad_data.canShow(adPosition)
    end
    info.canWatchAd = isSupport
    info.isAdSupport = isSupport
  end
  if info.canWatchAd then
    info.enableTouchBtn = true
  end
  info.curCount = curCount
  info.totalCount = totalCount
  info.adPosition = adPosition
  info.remainingCount = remainingCount
  return info
end
