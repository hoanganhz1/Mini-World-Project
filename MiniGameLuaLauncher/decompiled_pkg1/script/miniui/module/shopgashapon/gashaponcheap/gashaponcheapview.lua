local gashaponCheapView = Class("gashaponCheapView", ClassList.UIBaseView)

function gashaponCheapView:Create(param)
  return ClassList.gashaponCheapView.new(param)
end

function gashaponCheapView:Init(param)
  self.super:Init(param)
end

function gashaponCheapView:InitView(view_type)
  if view_type == self.define.Lottery.dreamLottery then
    self.widgets.view_controller:setSelectedIndex(0)
    self.widgets.loader_cheap_bg:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_zmlh.png")
    self.widgets.loader_cheap_bg02:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_zmlh04.png")
    self.widgets.loader_img_ShopGashaponbg_zmlh02:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_zmlh02.png")
    self.widgets.loader_ShopGashaponbg_zmlh02:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_zmlh02.png")
    self.widgets.loader_img_ShopGashaponbg_xhzmbg:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_zmlh03.png")
    self.widgets.title_desc:setColor({
      r = 85,
      g = 88,
      b = 191
    })
    local mgr = GetInst("GashponManger")
    mgr:setLanguageTexture(self.widgets.title_loader, "dreamLotteryTitle.png")
  else
    self.widgets.view_controller:setSelectedIndex(1)
    self.widgets.loader_cheap_bg:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_xhlh.png")
    self.widgets.loader_cheap_bg02:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_xhlh04.png")
    self.widgets.loader_img_ShopGashaponbg_zmlh02:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_xhlh02.png")
    self.widgets.loader_ShopGashaponbg_zmlh02:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_xhlh02.png")
    self.widgets.loader_img_ShopGashaponbg_xhzmbg:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_xhlh03.png")
    self.widgets.title_desc:setColor({
      r = 107,
      g = 88,
      b = 186
    })
    local mgr = GetInst("GashponManger")
    mgr:setLanguageTexture(self.widgets.title_loader, "startLotteryTitle.png")
  end
  self.widgets.btn_lottery1:setTitle(GetS(170118))
  self.widgets.btn_lottery5:setTitle(GetS(170119))
  if get_game_env() >= 10 then
    self:OverSeaInitView()
  end
end

function gashaponCheapView:OverSeaInitView()
  local txtList = self.widgets.reward_text_list
  for i, txtItem in ipairs(txtList) do
    txtItem:setVisible(false)
  end
end

function gashaponCheapView:UpdateCheckBox(lottery_ani_skip)
  if lottery_ani_skip then
    self.widgets.btn_Checkbox:setSelected(true)
  else
    self.widgets.btn_Checkbox:setSelected(false)
  end
end

function gashaponCheapView:ShowInterfaceList(random1, random_id)
  print("random1 is ", random1)
  for i = 1, #self.widgets.reward_text_list do
    local item = random1[i] or {}
    if get_game_env() >= 10 and type(item.num) == "number" then
      self.widgets.reward_text_list[i]:setText(GetS(item.num) or "")
    else
      self.widgets.reward_text_list[i]:setText(item.num or "")
    end
    if random_id[i] then
      GetInst("GashponManger"):SetItemIcon(self.widgets.reward_icon_list[i], random_id[i])
    end
  end
end

function gashaponCheapView:RefreshRewardsList(lottery_times, rewards_config, hap_pick_rewards)
  for i = 1, #self.widgets.reward_time_list do
    local config = rewards_config[i]
    if config then
      self.widgets.lottery_times_text[i]:setText(config.times or "")
      GetInst("GashponManger"):SetItemIcon(self.widgets.lottery_times_icon[i], config.itemid1 or 10000)
      self.widgets.lottery_times_num[i]:setText("X" .. (config.itemnum1 or ""))
      if lottery_times >= config.times then
        self.widgets.reward_controller[i]:setSelectedIndex(1)
        for k, v in pairs(hap_pick_rewards) do
          if v == config.index then
            self.widgets.reward_controller[i]:setSelectedIndex(2)
            break
          end
        end
      end
    else
      ShowGameTips(GetS(70711))
    end
  end
end

function gashaponCheapView:updatePriceBtnState(view_type, state, price)
  self.widgets.price_num:setFontSize(24)
  if state == self.define.Price.lottery then
    if view_type == self.define.Lottery.dreamLottery then
      self.widgets.price_icon:setURL("ui://ShopGashapon/c_img/icon_lottery01")
    else
      self.widgets.price_icon:setURL("ui://ShopGashapon/c_img/icon_lottery02")
    end
    self.widgets.price_icon:setVisible(true)
    self.widgets.price_num:setText(1)
    self.widgets.price_discount:setVisible(false)
    self.widgets.price_line:setVisible(false)
  elseif state == self.define.Price.free then
    self.widgets.price_icon:setVisible(true)
    self.widgets.price_icon:setURL("ui://ShopGashapon/c_img/icon_coin")
    self.widgets.price_num:setText(GetS(170120))
    self.widgets.price_num:setFontSize(15)
    self.widgets.price_discount:setVisible(false)
    self.widgets.price_line:setVisible(false)
  elseif state == self.define.Price.half then
    self.widgets.price_icon:setURL("ui://ShopGashapon/c_img/icon_coin")
    self.widgets.price_icon:setVisible(true)
    self.widgets.price_num:setText(price or 60)
    self.widgets.price_discount:setVisible(true)
    self.widgets.price_discount:setText((price or 60) * 2)
    self.widgets.price_line:setVisible(true)
  elseif state == self.define.Price.gold then
    self.widgets.price_icon:setURL("ui://ShopGashapon/c_img/icon_coin")
    self.widgets.price_icon:setVisible(true)
    self.widgets.price_num:setText(price or 120)
    self.widgets.price_discount:setVisible(false)
    self.widgets.price_line:setVisible(false)
  end
end

function gashaponCheapView:updatePriceBtnFiveState(view_type, state, price, price_discount)
  if state == self.define.Price.lottery then
    if view_type == self.define.Lottery.dreamLottery then
      self.widgets.price_icon_five:setURL("ui://ShopGashapon/c_img/icon_lottery01")
    else
      self.widgets.price_icon_five:setURL("ui://ShopGashapon/c_img/icon_lottery02")
    end
    self.widgets.price_icon_five:setVisible(true)
    self.widgets.price_num_five:setText(5)
    self.widgets.price_discount_five:setVisible(false)
    self.widgets.price_line_five:setVisible(false)
  elseif state == self.define.Price.gold then
    self.widgets.price_icon_five:setURL("ui://ShopGashapon/c_img/icon_coin")
    self.widgets.price_icon_five:setVisible(true)
    self.widgets.price_num_five:setText(price or 600)
    self.widgets.price_discount_five:setVisible(true)
    self.widgets.price_discount_five:setText(price_discount or 600)
    self.widgets.price_line_five:setVisible(true)
  end
end

function gashaponCheapView:RefreshToPanelPoint(isShow, view_type, count)
  local miniBean = getglobal("ShopTopPanelMyMiniBean")
  local miniCoin = getglobal("ShopTopPanelMyMiniCoin")
  local miniPoint = getglobal("ShopTopPanelMyMiniPoint")
  local lotteryPoint = getglobal("ShopTopPanelLotteryPoint")
  local lotteryPointIcon = getglobal("ShopTopPanelLotteryPointIcon")
  local lotteryPointFont = getglobal("ShopTopPanelLotteryPointFont")
  local isShowMiniPoint = false
  local advertCfg = GetInst("ShopConfig"):GetCfgByKey("advertCfg")
  if advertCfg and advertCfg.advert and advertCfg.advert == 1 and not GetClientInfo():isPC() then
    isShowMiniPoint = true
  end
  if isShow then
    if isShowMiniPoint then
      miniBean:SetAnchorOffset(218, 30)
    else
      miniBean:SetAnchorOffset(170, 30)
    end
    miniBean:Hide()
    miniPoint:Hide()
    if view_type == self.define.Lottery.dreamLottery then
      lotteryPointIcon:SetTexture("items/icon" .. self.define.ID.dreamId .. ".png")
      lotteryPoint:SetClientUserData(0, 1)
      lotteryPoint:SetClientUserData(1, view_type)
    else
      lotteryPointIcon:SetTexture("items/icon" .. self.define.ID.starId .. ".png")
      lotteryPoint:SetClientUserData(0, 1)
      lotteryPoint:SetClientUserData(1, view_type)
    end
    lotteryPoint:Show()
    lotteryPointFont:SetText(count or 0)
    self:SetMiniCoinPoint(true)
  else
    miniBean:Show()
    if isShowMiniPoint then
      miniBean:SetAnchorOffset(414, 30)
      miniPoint:Show()
    else
      miniBean:SetAnchorOffset(470, 30)
    end
    lotteryPoint:Hide()
    self:SetMiniCoinPoint(isShowMiniPoint)
  end
end

function gashaponCheapView:SetMiniCoinPoint(isShowMiniPoint)
  local miniCoin = getglobal("ShopTopPanelMyMiniCoin")
  if isShowMiniPoint then
    miniCoin:SetPoint("left", "ShopTopPanelMyMiniBean", "right", 32, 0)
  else
    miniCoin:SetPoint("left", "ShopTopPanelMyMiniBean", "right", 80, 0)
  end
end

function gashaponCheapView:SetProgressLucky(value, max)
  if max then
    self.widgets.Progress_lucky:setMax(max)
  end
  if value then
    self.widgets.Progress_lucky:setValue(value)
  end
end

function gashaponCheapView:ShowItemDesc(obj, isShow, item, idx)
  if item == nil or tolua.isnull(item) then
    return
  end
  if isShow then
    local items_id = item.itemid1
    if items_id then
      local loader_res = self.widgets.item_desc:getChild("loader_res")
      local title_res = self.widgets.item_desc:getChild("title_res")
      local title_detail = self.widgets.item_desc:getChild("title_detail")
      local itemDef = DefMgr:getItemDef(items_id)
      GetInst("GashponManger"):SetItemIcon(loader_res, items_id)
      if itemDef then
        title_res:setText(itemDef.Name)
        title_detail:setText(itemDef.Desc)
      end
      local pos_xy = obj:getPosition()
      if idx and 6 < idx then
        self.widgets.item_desc:setPosition(pos_xy.x - 380, pos_xy.y - 177)
      else
        self.widgets.item_desc:setPosition(pos_xy.x, pos_xy.y - 177)
      end
      self.widgets.item_desc:setVisible(true)
    end
  else
    self.widgets.item_desc:setVisible(false)
  end
end

function gashaponCheapView:ShowExchangeAni(view_type)
  self.widgets.ani_exchange_1:setVisible(true)
  self.widgets.ani_exchange_2:setVisible(true)
  self.widgets.ani_exchange_btn:setVisible(true)
  local exchange_ani = self.widgets.ani_exchange_1
  if view_type == self.define.Lottery.dreamLottery then
    local t = self.root:getTransition("t3")
    GetInst("MiniUIComponents"):run(t, "Transition.play", function()
    end)
  elseif view_type == self.define.Lottery.starLottery then
    exchange_ani = self.widgets.ani_exchange_2
    local t = self.root:getTransition("t4")
    GetInst("MiniUIComponents"):run(t, "Transition.play", function()
    end)
  end
end
