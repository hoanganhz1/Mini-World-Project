local GashponManger = Class("GashponManger")
local instance

function GashponManger:GetInst()
  if instance == nil then
    instance = ClassList.GashponManger.instance()
  end
  return instance
end

function GashponManger:Init()
  self.cheapDrawTimes = 0
  self.expensiveDrawTimes = 0
  self.hasFree = 0
  self.Lottery = {
    none = 0,
    dreamLottery = 1,
    starLottery = 2
  }
end

function GashponManger:GetLotteryInfoDate()
  return self.lotteryInfo
end

function GashponManger:ReqWealFareLotteryInfo(isShowLoading, succesCall, failureCall)
  local url = g_http_root .. "/miniw/welfare?"
  local reqParams = {
    act = "welfare_lottery_info"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  if isShowLoading then
    ShowNoTransparentLoadLoop()
  end
  threadpool:work(function()
    ns_http.func.rpc(url, function(ret)
      if isShowLoading then
        HideNoTransparentLoadLoop()
      end
      if ret and ret.ret == ErrorCode.OK then
        local data = ret.data
        self.lotteryInfo = data
        self.cheapDrawTimes = data.dream_lottery_times
        self.expensiveDrawTimes = data.star_lottery_times
        self.hasFree = data.had_free
        if GetInst("ShopConfig"):CommonCheckRedPointCanShow(true) then
          getglobal("MiniLobbyFrameBottomShopRedTag"):Show()
        else
          getglobal("MiniLobbyFrameBottomShopRedTag"):Hide()
        end
        if succesCall then
          succesCall(data)
        end
      else
        if not ret then
          print("---HTTP ERROR--->>ShopService:ReqWealFareLotteryInfo<<---reason:>>param nil<<")
        else
          ShowGameTips(GetS(ret.ret))
        end
        if failureCall then
          failureCall(ret)
        end
      end
    end, nil, nil, false, true)
  end)
end

function GashponManger:ReqWealFareLottery(reqParams, succesCall, failureCall)
  ShowNoTransparentLoadLoop()
  local url = g_http_root .. "/miniw/welfare?"
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  threadpool:work(function()
    ns_http.func.rpc(url, function(ret)
      HideNoTransparentLoadLoop()
      if ret and ret.ret == ErrorCode.OK then
        local data = ret.data
        self.lotteryInfo = data
        self.cheapDrawTimes = data.dream_lottery_times
        self.expensiveDrawTimes = data.star_lottery_times
        self.hasFree = data.had_free
        if GetInst("ShopConfig"):CommonCheckRedPointCanShow(true) then
          getglobal("MiniLobbyFrameBottomShopRedTag"):Show()
        else
          getglobal("MiniLobbyFrameBottomShopRedTag"):Hide()
        end
        if succesCall then
          succesCall(data)
        end
      else
        if not ret then
          print("---HTTP ERROR--->>ShopService:ReqWealFareLotteryInfo<<---reason:>>param nil<<")
        elseif ret.ret == 71003 then
          ShowGameTips(GetS(70583))
        else
          ShowGameTips(GetS(ret.ret))
        end
        if failureCall then
          failureCall(ret)
        end
      end
    end, nil, nil, false, true)
  end)
end

function GashponManger:SetLotteryRewardsConfig()
  self.cheapRewardsConfig = {}
  self.expensiveRewardsConfig = {}
  if ns_business_config.gift_mall then
    local rewardsConfig = ns_business_config.gift_mall.welfare_lottery_rewards
    for key, value in pairs(rewardsConfig or {}) do
      if value.type == self.Lottery.dreamLottery then
        table.insert(self.cheapRewardsConfig, value)
      elseif value.type == self.Lottery.starLottery then
        table.insert(self.expensiveRewardsConfig, value)
      end
    end
  end
  table.sort(self.cheapRewardsConfig, function(a, b)
    return a.times < b.times
  end)
  table.sort(self.expensiveRewardsConfig, function(a, b)
    return a.times < b.times
  end)
end

function GashponManger:GetLotteryRewardsConfig()
  if not (self.cheapRewardsConfig and next(self.cheapRewardsConfig) ~= nil and self.expensiveRewardsConfig) or next(self.expensiveRewardsConfig) == nil then
    self:SetLotteryRewardsConfig()
  end
  return self.cheapRewardsConfig, self.expensiveRewardsConfig
end

function GashponManger:CanGetFreeGashpon()
  return self.hasFree == 1
end

function GashponManger:GetCumulativeRewardTiems()
  local cheapTimes = 0
  local expensiveTimes = 0
  local t_canGetRewardIndex = {}
  local t_lastRewardIndex = {}
  local t_hasGetRewardIndex = self.lotteryInfo and self.lotteryInfo.hap_pick_rewards or {}
  local cheapRewardsConfig, expensiveRewardsConfig = self:GetLotteryRewardsConfig()
  for key, value in pairs(cheapRewardsConfig or {}) do
    if self.cheapDrawTimes >= value.times then
      cheapTimes = cheapTimes + 1
      for key1, value2 in pairs(t_hasGetRewardIndex or {}) do
        if value.index == value2 then
          cheapTimes = cheapTimes - 1
        end
      end
    end
  end
  for key, value in pairs(expensiveRewardsConfig or {}) do
    if self.expensiveDrawTimes >= value.times then
      expensiveTimes = expensiveTimes + 1
      for key1, value2 in pairs(t_hasGetRewardIndex or {}) do
        if value.index == value2 then
          expensiveTimes = expensiveTimes - 1
        end
      end
    end
  end
  return cheapTimes, expensiveTimes
end

function GashponManger:SetItemIcon(loader_icon, items_id)
  local itemDef = DefMgr:getItemDef(items_id)
  if itemDef then
    if itemDef.ShowType == 6 then
      loader_icon:setURL(string.format("ui/gunicons/%d.png", itemDef.ShowId))
    else
      local tex = MiniuiGetItemIconTexture(items_id or 10000)
      if tex then
        loader_icon:setTexture(tex)
      end
    end
  end
end

function GashponManger:isShowBottonShopRedTag()
  local isShow = false
  local hasFreeGashon = self:CanGetFreeGashpon()
  local cheapTimes, expensiveTimes = self:GetCumulativeRewardTiems()
  if hasFreeGashon or 0 < cheapTimes or 0 < expensiveTimes then
    isShow = true
  end
  return isShow
end

function GashponManger:setLanguageTexture(img, textureName)
  local texturePath = "ui/mobile/texture0/bigtex/"
  local hasLangText = {
    [2] = true,
    [3] = true,
    [4] = true,
    [5] = true,
    [7] = true,
    [10] = true,
    [15] = true,
    [16] = true
  }
  local setName = ""
  if hasLangText[get_game_lang()] then
    setName = texturePath .. get_game_lang() .. "_" .. textureName
  else
    setName = texturePath .. textureName
  end
  img:setURL(setName)
end
