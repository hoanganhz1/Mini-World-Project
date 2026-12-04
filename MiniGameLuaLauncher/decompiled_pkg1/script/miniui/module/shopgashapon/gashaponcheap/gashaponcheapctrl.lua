local gashaponCheapCtrl = Class("gashaponCheapCtrl", ClassList.UIBaseCtrl)

function gashaponCheapCtrl:Create(param)
  return ClassList.gashaponCheapCtrl.new(param)
end

function gashaponCheapCtrl:Init(param)
  self.super:Init(param)
  self.define.ID = {
    none = 0,
    dreamId = 10010,
    starId = 10040
  }
  self.define.Lottery = {
    none = 0,
    dreamLottery = 1,
    starLottery = 2
  }
  self.define.Price = {
    none = 0,
    lottery = 1,
    gold = 2,
    free = 3,
    half = 4
  }
  self.define.BtnType = {
    none = 0,
    one = 1,
    five = 2
  }
  self.define.soundPath = "sounds/skin/%s.ogg"
  self.define.FragmentShopType = 3
  self.view_type = self.define.Lottery.dreamLottery
  if param.tabTag == "gashaponExpensive" then
    self.view_type = self.define.Lottery.starLottery
    standReportEvent("22", "SHOP_Starbox", "-", "view")
  else
    standReportEvent("22", "SHOP_Dreambox", "-", "view")
  end
  self.lottery_count = 0
  self.lottery_ani_skip = false
  self.define.ShowSkinSetting = {actorAnim = 100108, actorEffect = 1038}
  self.m_isPlayingEnterAnim = false
end

function gashaponCheapCtrl:Start()
  self.super:Start()
  self.view:InitView(self.view_type)
  self:RegisterAllEvent()
end

function gashaponCheapCtrl:RegisterAllEvent()
  self:RegisterEvent("GIE_MINICOIN_CHANGE")
  self:RegisterEvent("GIE_POKEDEX_CHANGE")
end

function gashaponCheapCtrl:FGUIHandleEvent(eventName)
  local node = GetInst("MiniUIManager"):GetUI("gashaponCheapAutoGen")
  if not node and not node.ctrl then
    return
  end
  local self = node.ctrl
  if arg1 == "GIE_MINICOIN_CHANGE" then
    if self.view then
    end
  elseif arg1 == "GIE_POKEDEX_CHANGE" and self.view then
    self:OnPokedexChangeEvent()
  end
end

function gashaponCheapCtrl:Refresh()
  self.super:Refresh()
  self.lottery_ani_skip = getkv("LotteryAniSkip")
  self.view:UpdateCheckBox(self.lottery_ani_skip)
  GetInst("GashponManger"):ReqWealFareLotteryInfo(true, function(ret)
    if tolua.isnull(self.view.root) then
      return
    end
    local data = ret or {}
    self.model:SetLotteryInfo(data)
    self:RefreshView(data, true)
  end)
end

function gashaponCheapCtrl:Reset()
  self:UnRegisterEvent("GIE_MINICOIN_CHANGE")
  self:UnRegisterEvent("GIE_POKEDEX_CHANGE")
  self:detachAvatarView()
  self.super:Reset()
  if GetInst("MiniUIManager"):IsShown("Exchange_Shop") then
    GetInst("MiniUIManager"):CloseUI("Exchange_ShopAutoGen")
  end
  if GetInst("MiniUIManager"):IsShown("Reward_Preview") then
    GetInst("MiniUIManager"):CloseUI("Reward_PreviewAutoGen")
  end
  self.view:RefreshToPanelPoint(false)
  self.view:ShowItemDesc(false)
  GetMusicManager():PlayStoreSound2D("")
end

ns_welfare_lottery_rewards_config = {}
welfare_lottery_mall_show = {}
welfare_lottery_mall = {}
special_effects_item = {}

function gashaponCheapCtrl:RefreshView(data, isfirst)
  if isfirst then
    ns_welfare_lottery_rewards_config = business_welfare_config.welfare_lottery_rewards or {}
    welfare_lottery_mall_show = business_welfare_config.welfare_lottery_mall_show or {}
    welfare_lottery_mall = business_welfare_config.welfare_lottery_mall or {}
    special_effects_item = business_welfare_config.special_effects_item or {}
  end
  self:RefreshRewardsView(data)
  if isfirst then
    self:RefreshInterfaceView(data)
  end
  self:RefreshProgressView(data)
  self:RefreshMiddleView(data)
  self:standReportViewEvent()
end

function gashaponCheapCtrl:standReportViewEvent()
  if self.view_type == self.define.Lottery.dreamLottery then
    standReportEvent("22", "SHOP_Dreambox", "ShowProbability", "view")
    standReportEvent("22", "SHOP_Dreambox", "jumpflash", "view")
    standReportEvent("22", "SHOP_Dreambox", "Rewardbutton", "view")
    standReportEvent("22", "SHOP_Dreambox", "ShardShopbutton", "view")
    standReportEvent("22", "SHOP_Dreambox", "Exchangestorebutton", "view")
    standReportEvent("22", "SHOP_Dreambox", "addupnumber", "view")
  else
    standReportEvent("22", "SHOP_Starbox", "ShowProbability", "view")
    standReportEvent("22", "SHOP_Starbox", "jumpflash", "view")
    standReportEvent("22", "SHOP_Starbox", "Rewardbutton", "view")
    standReportEvent("22", "SHOP_Starbox", "ShardShopbutton", "view")
    standReportEvent("22", "SHOP_Starbox", "Exchangestorebutton", "view")
    standReportEvent("22", "SHOP_Starbox", "addupnumber", "view")
  end
end

function gashaponCheapCtrl:RefreshRewardsView(data)
  local lottery_times = 0
  local rewards_config = {}
  if self.view_type == self.define.Lottery.dreamLottery then
    lottery_times = data.dream_lottery_times
  else
    lottery_times = data.star_lottery_times
  end
  local hap_pick_rewards = data.hap_pick_rewards
  self.view.widgets.lottery_times:setText(lottery_times)
  if ns_welfare_lottery_rewards_config then
    for k, v in pairs(ns_welfare_lottery_rewards_config) do
      if v.type == self.view_type then
        table.insert(rewards_config, v)
      end
    end
    table.sort(rewards_config, function(a, b)
      return a.index < b.index
    end)
    self.model:SetRewardsConfig(rewards_config)
    self.view:RefreshRewardsList(lottery_times, rewards_config, hap_pick_rewards)
  end
end

function gashaponCheapCtrl:RefreshInterfaceView(data)
  if welfare_lottery_mall_show then
    for k, v in pairs(welfare_lottery_mall_show) do
      if v.type == self.view_type and v.interface == 1 then
        local config_dream_lottery_interface = v
        local random1 = config_dream_lottery_interface.random1 or {}
        local random_id = config_dream_lottery_interface.random_id or {}
        local modid = config_dream_lottery_interface.modid or 181
        self:detachAvatarView()
        self:showAvatarView(modid)
        self.view:ShowInterfaceList(random1, random_id)
      end
    end
  end
end

function gashaponCheapCtrl:RefreshProgressView(data)
  if welfare_lottery_mall then
    for k, v in pairs(welfare_lottery_mall) do
      if v.type == self.view_type then
        local config_lottery = v
        local giftid = config_lottery.giftid
        local luckylimit = config_lottery.luckylimit
        local cur_lucky = luckylimit[1] or 0
        local max_lucky = luckylimit[2] or 100
        if data.lucky_value ~= nil and data.lucky_value[giftid] ~= nil then
          cur_lucky = data.lucky_value[giftid]
        end
        self.view:SetProgressLucky(cur_lucky, max_lucky)
      end
    end
  end
end

function gashaponCheapCtrl:RefreshForUseSkin()
  local skinDisplayCtrl = GetInst("UIManager"):GetCtrl("ShopSkinDisplay", "uiCtrlOpenList")
  if skinDisplayCtrl then
    GetInst("UIManager"):GetCtrl("ShopSkinDisplay"):RefreshForUseSkin()
  end
end

function gashaponCheapCtrl:showAvatarView(modid)
  local skinID = modid or 181
  local skinDef = DefMgr:getRoleSkinDef(skinID)
  if skinDef then
    GetMusicManager():PlayStoreSound2D("")
    GetMusicManager():PlayStoreSound2D(string.format(self.define.soundPath, skinDef.Sound))
  end
  if not self.bodyData then
    self.bodyData = UIActorBodyManager:getSkinBodyWithoutCache(skinID)
    if self.view_type == self.define.Lottery.starLottery then
      self.bodyData:setScale(0.85)
    end
    if not self.view.widgets.avatarLoader.getOrInitModelView then
      return
    end
    local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
    if modelView then
      modelView:attachActorBody(self.bodyData, 0, false)
      self.bodyData:playAnimBySeqId(self.define.ShowSkinSetting.actorAnim)
      local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinID)
      modelView:playEffect(self.define.ShowSkinSetting.actorEffect, 0)
      if skinDef and skinDef.ShowTimeEffect ~= nil then
        modelView:playEffect(skinDef.ShowTimeEffect, 0)
      end
      self.bodyData:setAnimSwitchIsCall(true)
      self:setPlayingEnterAnim(true)
    end
  end
end

function gashaponCheapCtrl:detachAvatarView()
  if self.bodyData then
    local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
    self.bodyData:setAnimSwitchIsCall(false)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:detachActorBody(self.bodyData)
    else
      self.bodyData:detachUIModelView(modelView)
    end
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.bodyData)
    self.bodyData = nil
    self:setPlayingEnterAnim(false)
  end
end

local start_pos = {x = 0, y = 0}
local yawAngle = 0

function gashaponCheapCtrl:avatarLoaderTouchBegin(obj, context)
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  yawAngle = modelView:getCameraYaw()
  start_pos = context:getInput():getPosition()
  context:captureTouch()
end

function gashaponCheapCtrl:avatarLoaderTouchMove(obj, context)
  if self:isPlayingEnterAnim() then
    return
  end
  local cur_pos = context:getInput():getPosition()
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  local deltaX = cur_pos.x - start_pos.x
  local angleX = yawAngle + deltaX
  modelView:setRotateAngle(-angleX)
end

function gashaponCheapCtrl:RefreshMiddleView(data)
  self.lottery_count = self.model:GetLotteryCount(self.view_type)
  self.view:RefreshToPanelPoint(true, self.view_type, self.lottery_count)
  if self.lottery_count > 0 then
    self.model:SetLotteryBtnState(self.define.BtnType.one, self.define.Price.lottery)
    self.view:updatePriceBtnState(self.view_type, self.define.Price.lottery)
  elseif 0 < data.had_free and self.view_type == self.define.Lottery.dreamLottery then
    local price = self.model:GetLotteryPrice(self.view_type, self.define.BtnType.one)
    self.model:SetLotteryBtnState(self.define.BtnType.one, self.define.Price.free)
    self.view:updatePriceBtnState(self.view_type, self.define.Price.free)
  elseif 0 < data.had_half and self.view_type == self.define.Lottery.dreamLottery then
    local price = self.model:GetLotteryPrice(self.view_type, self.define.BtnType.one)
    self.model:SetLotteryBtnState(self.define.BtnType.one, self.define.Price.half)
    self.view:updatePriceBtnState(self.view_type, self.define.Price.half, price / 2, price)
  else
    local price = self.model:GetLotteryPrice(self.view_type, self.define.BtnType.one)
    self.model:SetLotteryBtnState(self.define.BtnType.one, self.define.Price.gold)
    self.view:updatePriceBtnState(self.view_type, self.define.Price.gold, price)
  end
  if self.lottery_count >= 5 then
    self.model:SetLotteryBtnState(self.define.BtnType.five, self.define.Price.lottery)
    self.view:updatePriceBtnFiveState(self.view_type, self.define.Price.lottery)
  else
    local price = self.model:GetLotteryPrice(self.view_type, self.define.BtnType.one)
    local price_five = self.model:GetLotteryPrice(self.view_type, self.define.BtnType.five)
    self.model:SetLotteryBtnState(self.define.BtnType.five, self.define.Price.gold)
    self.view:updatePriceBtnFiveState(self.view_type, self.define.Price.gold, price_five, price * 5)
  end
end

function gashaponCheapCtrl:OnPokedexChangeEvent()
  local data = self.model:GetLotteryInfo()
  self:RefreshMiddleView(data)
  self:RefreshCompRewardsView(data)
end

function gashaponCheapCtrl:RefreshCompRewardsView(data)
  if GetInst("MiniUIManager"):IsShown("Comp_rewards") then
    local Comp_rewards = GetInst("MiniUIManager"):GetUI("Comp_rewardsAutoGen")
    local btn_type = Comp_rewards.ctrl:GetBtnType()
    if btn_type == self.define.BtnType.one then
      local btn_price_type = self.model:GetLotteryBtnState(self.define.BtnType.one)
      local buy_id = self.model:GetLotteryBuyId(self.view_type, self.define.BtnType.one)
      local price = self.model:GetLotteryPrice(self.view_type, self.define.BtnType.one)
      if data.had_half > 0 and self.view_type == self.define.Lottery.dreamLottery then
        price = price / 2
      end
      Comp_rewards.ctrl:RefreshPriceBtnState(self.view_type, btn_type, btn_price_type, price)
    else
      local btn_price_type = self.model:GetLotteryBtnState(self.define.BtnType.five)
      local buy_id = self.model:GetLotteryBuyId(self.view_type, self.define.BtnType.five)
      local price = self.model:GetLotteryPrice(self.view_type, self.define.BtnType.five)
      Comp_rewards.ctrl:RefreshPriceBtnState(self.view_type, btn_type, btn_price_type, price)
    end
  end
end

function gashaponCheapCtrl:Btn_exchangeClick()
  if self.view_type == self.define.Lottery.dreamLottery then
    standReportEvent("22", "SHOP_Dreambox", "Exchangestorebutton", "click")
  else
    standReportEvent("22", "SHOP_Starbox", "Exchangestorebutton", "click")
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ShopGashapon"
  })
  GetInst("MiniUIManager"):OpenUI("Exchange_Shop", "miniui/miniworld/ShopGashapon", "Exchange_ShopAutoGen", {
    exchangeType = self.view_type,
    fullScreen = {Type = "Normal"}
  })
end

function gashaponCheapCtrl:Btn_previewClick()
  if self.view_type == self.define.Lottery.dreamLottery then
    standReportEvent("22", "SHOP_Dreambox", "Rewardbutton", "click")
  else
    standReportEvent("22", "SHOP_Starbox", "Rewardbutton", "click")
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ShopGashapon"
  })
  GetInst("MiniUIManager"):OpenUI("Reward_Preview", "miniui/miniworld/ShopGashapon", "Reward_PreviewAutoGen", {
    rewardType = self.view_type,
    fullScreen = {Type = "Normal"}
  })
end

function gashaponCheapCtrl:Btn_itemshopClick()
  if self.view_type == self.define.Lottery.dreamLottery then
    standReportEvent("22", "SHOP_Dreambox", "ShardShopbutton", "click")
  else
    standReportEvent("22", "SHOP_Starbox", "ShardShopbutton", "click")
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ShopGashapon"
  })
  GetInst("MiniUIManager"):OpenUI("Exchange_Shop", "miniui/miniworld/ShopGashapon", "Exchange_ShopAutoGen", {
    exchangeType = self.define.FragmentShopType,
    fullScreen = {Type = "Normal"}
  })
end

function gashaponCheapCtrl:Btn_ruleClick()
  if self.view_type == self.define.Lottery.dreamLottery then
    standReportEvent("22", "SHOP_Dreambox", "ShowProbability", "click")
  else
    standReportEvent("22", "SHOP_Starbox", "ShowProbability", "click")
  end
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(4765),
    textContent = self:GetRuleContent()
  })
end

function gashaponCheapCtrl:GetRuleContent()
  if get_game_env() >= 10 and business_welfare_config and business_welfare_config.welfare_rule_mul_lang then
    local langCfg
    for i, v in pairs(business_welfare_config.welfare_rule_mul_lang) do
      if v.rule_id == self.view_type then
        langCfg = v
        break
      end
    end
    local ruleContentKey = "rule" .. get_game_lang()
    if langCfg and langCfg[ruleContentKey] then
      local content = langCfg[ruleContentKey]
      content = string.gsub(content, "@", "#")
      content = string.gsub(content, "*n", "\n")
      return content
    end
  end
  return GetS(170115)
end

function gashaponCheapCtrl:GoCharge(needMini)
  local hasCoin = AccountManager:getAccountData():getMiniCoin()
  local lackNum = needMini - hasCoin
  local cost, buyNum = GetPayRealCost(lackNum)
  local text = GetS(453, cost, buyNum)
  
  local function callback(btnName, cost)
    print("GoCharge btnName,cost = ", btnName, cost)
    if btnName == "right" then
      NotEnoughMiniCoinCharge(btnName, cost)
    end
  end
  
  StoreMsgBox(6, text, GetS(456), -1, lackNum, needMini, nil, callback, cost)
  if RechargeSrc ~= nil and RechargeStr ~= nil then
    SetOpenStoreMsgBoxSrc(RechargeSrc, RechargeStr)
    RechargeSrc = nil
    RechargeStr = nil
  end
end

function gashaponCheapCtrl:Btn_lottery1Click(is_from_rewards)
  local minicoinNum = AccountManager:getAccountData():getMiniCoin()
  local btn_price_type = self.model:GetLotteryBtnState(self.define.BtnType.one)
  local buy_id = self.model:GetLotteryBuyId(self.view_type, self.define.BtnType.one)
  local price = self.model:GetLotteryPrice(self.view_type, self.define.BtnType.one)
  local reqParams = {
    act = "welfare_lottery_buy",
    buy_id = buy_id,
    buy_times = 1
  }
  local data = self.model:GetLotteryInfo()
  if self.view_type == self.define.Lottery.dreamLottery then
    if data.had_half > 0 then
      price = price / 2
    end
    if 0 >= data.had_free and minicoinNum < price and 1 > self.lottery_count then
      self:GoCharge(price)
      return
    end
  elseif minicoinNum < price and 1 > self.lottery_count then
    self:GoCharge(price)
    return
  end
  GetInst("GashponManger"):ReqWealFareLottery(reqParams, function(ret)
    if tolua.isnull(self.view.root) then
      return
    end
    local taskMgr = GetInst("UserTaskTriggerManager")
    taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_LotteryOnce, nil, 1)
    local data = ret or {}
    self.model:SetLotteryInfo(data)
    self:RefreshView(data)
    self:ShowRewards(is_from_rewards, self.define.BtnType.one, btn_price_type, price, data)
    self:RefreshCompRewardsView(data)
  end, nil)
end

function gashaponCheapCtrl:Btn_lottery5Click(is_from_rewards)
  local minicoinNum = AccountManager:getAccountData():getMiniCoin()
  local btn_price_type = self.model:GetLotteryBtnState(self.define.BtnType.five)
  local buy_id = self.model:GetLotteryBuyId(self.view_type, self.define.BtnType.five)
  local price = self.model:GetLotteryPrice(self.view_type, self.define.BtnType.five)
  local reqParams = {
    act = "welfare_lottery_buy",
    buy_id = buy_id,
    buy_times = 1
  }
  if minicoinNum < price and self.lottery_count < 5 then
    self:GoCharge(price)
    return
  end
  GetInst("GashponManger"):ReqWealFareLottery(reqParams, function(ret)
    if tolua.isnull(self.view.root) then
      return
    end
    local taskMgr = GetInst("UserTaskTriggerManager")
    taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_LotteryFive, nil, 1)
    local data = ret or {}
    self.model:SetLotteryInfo(data)
    self:RefreshView(data)
    self:ShowRewards(is_from_rewards, self.define.BtnType.five, btn_price_type, price, data)
  end, nil)
end

function gashaponCheapCtrl:ShowRewards(is_from_rewards, btn_type, btn_price_type, price, data, is_show_btn_lottery)
  local param = {}
  param.is_from_rewards = is_from_rewards
  param.view_type = self.view_type
  param.btn_type = btn_type
  param.btn_price_type = btn_price_type
  param.price = price
  param.lottery_ani_skip = self.lottery_ani_skip
  param.is_show_btn_lottery = is_show_btn_lottery
  param.data = data
  param.fullScreen = {Type = "Normal"}
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ShopGashapon"
  })
  GetInst("MiniUIManager"):OpenUI("Comp_rewards", "miniui/miniworld/ShopGashapon", "Comp_rewardsAutoGen", param)
end

function gashaponCheapCtrl:Btn_CheckboxClick(obj, context)
  local selected = obj:isSelected()
  self.lottery_ani_skip = selected
  setkv("LotteryAniSkip", self.lottery_ani_skip)
  local standby1 = 0
  if selected then
    standby1 = 1
  end
  if self.view_type == self.define.Lottery.dreamLottery then
    standReportEvent("22", "SHOP_Dreambox", "jumpflash", "click", {standby1 = standby1})
  else
    standReportEvent("22", "SHOP_Starbox", "jumpflash", "click", {standby1 = standby1})
  end
end

function gashaponCheapCtrl:BtnRewards(obj, context, idx)
  local rewards_config = self.model:GetRewardsConfig()
  local index = rewards_config[idx].index
  local reqParams = {
    act = "welfare_lottery_pick_rewards",
    index = index,
    type = self.view_type
  }
  GetInst("GashponManger"):ReqWealFareLottery(reqParams, function(ret)
    if tolua.isnull(self.view.root) then
      return
    end
    local data = ret or {}
    self.model:SetLotteryInfo(data)
    self:RefreshView(data)
    local items = rewards_config[idx]
    local itemid1 = items.itemid1
    local itemnum1 = items.itemnum1
    data.items = {}
    data.items[1] = {}
    data.items[1][itemid1] = itemnum1
    local price = self.model:GetLotteryPrice(self.view_type, self.define.BtnType.one)
    self:ShowRewards(false, self.define.BtnType.one, btn_price_type, price, data, false)
    if self.view_type == self.define.Lottery.dreamLottery then
      standReportEvent("22", "SHOP_Dreambox", "addupnumber", "click", {standby1 = itemnum1})
    else
      standReportEvent("22", "SHOP_Starbox", "addupnumber", "click", {standby1 = itemnum1})
    end
  end, nil)
end

function gashaponCheapCtrl:OnItemDescShow(obj, context, idx, isRollOver)
  local selectedIndex = self.view.widgets.reward_controller[idx]:getSelectedIndex()
  if selectedIndex == 1 and not isRollOver then
    return
  end
  local rewards_config = self.model:GetRewardsConfig()
  local item = rewards_config[idx]
  self.view:ShowItemDesc(obj, true, item)
end

function gashaponCheapCtrl:OnRewardItemDescShow(obj, context, idx)
  if welfare_lottery_mall_show then
    for k, v in pairs(welfare_lottery_mall_show) do
      if v.type == self.view_type and v.interface == 1 then
        local config_dream_lottery_interface = v
        local random1 = config_dream_lottery_interface.random1 or {}
        local random_id = config_dream_lottery_interface.random_id or {}
        local modid = config_dream_lottery_interface.modid or 181
        local itemid1 = random_id[idx]
        local item = {}
        item.itemid1 = itemid1
        self.view:ShowItemDesc(obj, true, item, idx)
        context:captureTouch()
      end
    end
  end
end

function gashaponCheapCtrl:OnItemDescHide(obj, context, idx)
  self.view:ShowItemDesc(false)
end

function gashaponCheapCtrl:ShowExchangeAni()
  self.view:ShowExchangeAni(self.view_type)
end

function gashaponCheapCtrl:isPlayingEnterAnim()
  return self.m_isPlayingEnterAnim
end

function gashaponCheapCtrl:setPlayingEnterAnim(bValue)
  self.m_isPlayingEnterAnim = bValue
end
