local main_magicPopupCtrl = Class("main_magicPopupCtrl", ClassList.UIBaseCtrl)

function main_magicPopupCtrl:Create(param)
  return ClassList.main_magicPopupCtrl.new(param)
end

function main_magicPopupCtrl:Init(param)
  self.super:Init(param)
end

function main_magicPopupCtrl:Start()
  self.super:Start()
  self:RegisterEvent("GIE_POKEDEX_CHANGE")
  self.view:InitView()
end

function main_magicPopupCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  self.callback = param.callback
  self.view.root:getController("c1"):setSelectedIndex(param.type)
  if param.type == 0 then
    self.reqCount = 1
    self.itemId = param.itemId
    self.goods = GetInst("MagicForgeActInterface"):GetShopGoodsById(self.itemId)
    self.view:SetExchangeGoods(self.goods)
    self.exCoin = GetInst("MagicForgeActInterface"):GetExchangeCoin()
  elseif param.type == 2 then
    self.view:SetForgePrice()
  elseif param.type == 3 then
    self.view:SetRewardData()
  elseif param.type == 5 then
    self.tipsIndex = 0
    self.view:SetTipDesc(self.tipsIndex)
  elseif param.type == 6 then
    local state, level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
    local items = GetInst("MagicForgeActInterface"):GetRewardByLevel(level)
    self.showBtnList = {}
    self:SetSelectRewardData(#items)
    self:Prop_Click(1)
  elseif param.type == 8 then
    self.lotteryCount = param.lottery or 1
    self.view:SetExchangeLottery(self.lotteryCount)
  end
end

function main_magicPopupCtrl:Reset()
  self.super:Reset()
end

function main_magicPopupCtrl:Remove()
  self.super:Reset()
end

function main_magicPopupCtrl:FGUIHandleEvent(eventName)
  local node = GetInst("MiniUIManager"):GetUI("main_magicPopupAutoGen")
  if not node or not node.ctrl then
    return
  end
  self.exCoin = GetInst("MagicForgeActInterface"):GetExchangeCoin()
end

function main_magicPopupCtrl:Btn_close_starClick()
  GetInst("MiniUIManager"):CloseUI("main_magicPopupAutoGen")
end

function main_magicPopupCtrl:SetExchangeNum()
  local exCount = self.goods.count or 0
  if self.reqCount > self.goods.limit - exCount then
    self.reqCount = self.goods.limit - exCount
  end
  if self.reqCount < 1 then
    self.reqCount = 1
  end
  self.view:SetExchangeCount(self.goods, self.reqCount)
end

function main_magicPopupCtrl:Btn_addClick()
  self.reqCount = self.reqCount + 1
  self:SetExchangeNum()
end

function main_magicPopupCtrl:Btn_reduceClick()
  self.reqCount = self.reqCount - 1
  self:SetExchangeNum()
end

function main_magicPopupCtrl:Btn_minimumblueClick()
  self.reqCount = math.floor(self.exCoin / self.goods.price)
  self:SetExchangeNum()
end

function main_magicPopupCtrl:Btn_buyClick()
  local price = self.goods.price * self.reqCount
  if price > self.exCoin then
    ShowGameTips(GetS(30802))
    return
  end
  ShowNoTransparentLoadLoop()
  local items = {
    [1] = {
      id = self.itemId,
      num = self.reqCount
    }
  }
  GetInst("MagicForgeActService"):ReqForgeExchangeReward(self.itemId, self.reqCount, function(ret)
    HideNoTransparentLoadLoop()
    if ret and ret.ret == 0 and ret.msg then
      standReportEvent("93", "MAIN_PAGE", "ExchangeReward", "click", {
        act_id = 51,
        extra_id = items[1].id,
        extra_id_type = "item",
        standby1 = self.reqCount,
        standby2 = price
      })
      GetInst("MagicForgeActInterface"):OrganizeActivityData(ret.msg)
      if self.callback then
        self.callback()
      end
      GetInst("MiniUIManager"):OpenUI("main_magicReward", "miniui/miniworld/act_51_magic", "main_magicRewardAutoGen", {items = items})
      self:Btn_close_starClick()
    elseif ret and ret.ret == 180103 then
      ShowGameTips(GetS(30802))
    elseif t_ErrorCodeToString[ret.ret] then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[ret.ret]), 3)
    end
  end)
end

function main_magicPopupCtrl:Btn_blue_ptdzClick()
  local state, level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  GetInst("MagicForgeActService"):ReqRandForge(true, function(ret)
    if ret and ret.ret == 0 and ret.msg then
      GetInst("MagicForgeActInterface"):SetCurForgeType(true)
      GetInst("MagicForgeActInterface"):OrganizeActivityData(ret.msg)
      local state, curLevel = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
      standReportEvent("93", "MAIN_PAGE", "success", "click", {
        act_id = 51,
        standby1 = curLevel,
        standby2 = 2,
        standby3 = 1,
        standby4 = tostring(curLevel - level)
      })
      if self.callback then
        self.callback()
      end
      self:Btn_close_starClick()
    elseif t_ErrorCodeToString[ret.ret] then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[ret.ret]), 3)
    end
  end)
end

function main_magicPopupCtrl:Btn_xjdzClick()
  local state, level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  standReportEvent("93", "MAIN_PAGE", "Draw", "click", {
    act_id = 51,
    standby1 = level,
    standby2 = 2,
    standby3 = 2
  })
  local price = GetInst("MagicForgeActInterface"):GetForgePriceByLevel(level)
  if price > GetInst("MagicForgeActInterface"):GetLotteryCoin() then
    self.lotteryCount = price - GetInst("MagicForgeActInterface"):GetLotteryCoin()
    self.view:SetExchangeLottery(self.lotteryCount)
    self.view.root:getController("c1"):setSelectedIndex(8)
    return
  end
  GetInst("MagicForgeActService"):ReqRandForge(false, function(ret)
    if ret and ret.ret == 0 and ret.msg then
      GetInst("MagicForgeActInterface"):SetCurForgeType(false)
      GetInst("MagicForgeActInterface"):OrganizeActivityData(ret.msg)
      local state, curLevel = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
      standReportEvent("93", "MAIN_PAGE", "success", "click", {
        act_id = 51,
        standby1 = curLevel,
        standby2 = 2,
        standby3 = 2,
        standby4 = tostring(curLevel - level)
      })
      if self.callback then
        self.callback()
      end
      self:Btn_close_starClick()
    elseif t_ErrorCodeToString[ret.ret] then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[ret.ret]), 3)
    end
  end)
end

function main_magicPopupCtrl:Btn_blue_lqjlClick()
  local state, level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  local items = GetInst("MagicForgeActInterface"):GetRewardByLevel(level)
  if 1 < #items then
    if GetInst("MagicForgeActInterface"):IsItemOwnedById(items[1].id) then
      self:ReqForgeGetReward(2)
      return
    end
    self.showBtnList = {}
    self:SetSelectRewardData(#items)
    self:Prop_Click(1)
    self.view.root:getController("c1"):setSelectedIndex(6)
  else
    self:ReqForgeGetReward(1)
  end
end

function main_magicPopupCtrl:Btn_rechargeClick()
  local state, level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  local price = self.lotteryCount * GetInst("MagicForgeActInterface"):GetLotteryCoinPrice()
  local hasNum = AccountManager:getAccountData():getMiniCoin()
  local lackNum = price - hasNum
  local cost, buyNum = GetPayRealCost(lackNum)
  threadpool:work(function()
    NotEnoughMiniCoinCharge("right", cost)
  end)
end

function main_magicPopupCtrl:SetSelectRewardData(count)
  self.view.widgets.reward_list:setNumItems(count)
end

function main_magicPopupCtrl:List_propsItemRenderer(comp, idx, obj)
  local state, level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  local reward = GetInst("MagicForgeActInterface"):GetRewardByLevel(level)
  local index = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local icon = item:getChild("loader_props")
  item:getChild("n56"):setText("x" .. reward[index].num)
  pcall(function()
    g_SetItemTexture(icon, reward[index].id)
  end)
  local btn_click = item:getChild("btn_click")
  self:RemoveListener(btn_click)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_click, UIEventType_Click, function(obj, context)
    self:Prop_Click(index)
  end)
  btn_click:setCustomData({
    key = tonumber(key)
  })
  table.insert(self.showBtnList, item)
end

function main_magicPopupCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.eventKey)
  end
end

function main_magicPopupCtrl:Prop_Click(index)
  self.curClick = index
  for i, v in ipairs(self.showBtnList) do
    if i == index then
      v:getController("c1"):setSelectedIndex(1)
    else
      v:getController("c1"):setSelectedIndex(0)
    end
  end
end

function main_magicPopupCtrl:ReqForgeGetReward(index)
  local state, level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  local items = {
    [1] = GetInst("MagicForgeActInterface"):GetRewardByLevel(level)[index]
  }
  GetInst("MagicForgeActService"):ReqForgeGetReward(index, function(ret)
    if ret and ret.ret == 0 and ret.msg then
      standReportEvent("93", "MAIN_PAGE", "RecieveReward", "click", {
        act_id = 51,
        extra_id = items[1].id,
        extra_id_type = "item",
        standby1 = level,
        standby2 = 1
      })
      GetInst("MagicForgeActInterface"):OrganizeActivityData(ret.msg)
      GetInst("MiniUIManager"):OpenUI("main_magicReward", "miniui/miniworld/act_51_magic", "main_magicRewardAutoGen", {items = items})
      if self.callback then
        self.callback()
      end
      self:Btn_close_starClick()
    elseif t_ErrorCodeToString[ret.ret] then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[ret.ret]), 3)
    end
  end)
end

function main_magicPopupCtrl:Btn_blue_lqClick()
  self:ReqForgeGetReward(self.curClick)
end

function main_magicPopupCtrl:Btn_yellowClick()
  local state, level = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
  standReportEvent("93", "MAIN_PAGE", "Draw", "click", {
    act_id = 51,
    standby1 = level,
    standby2 = 1,
    standby3 = 2
  })
  local price = GetInst("MagicForgeActInterface"):GetForgePriceByLevel(level)
  if price > GetInst("MagicForgeActInterface"):GetLotteryCoin() then
    self.lotteryCount = price - GetInst("MagicForgeActInterface"):GetLotteryCoin()
    self.view:SetExchangeLottery(self.lotteryCount)
    self.view.root:getController("c1"):setSelectedIndex(8)
    return
  end
  GetInst("MagicForgeActService"):ReqInitForge(function(ret)
    if ret and ret.ret == 0 and ret.msg then
      GetInst("MagicForgeActInterface"):OrganizeActivityData(ret.msg)
      local state, curLevel = GetInst("MagicForgeActInterface"):GetCurForgeStateAndLevel()
      standReportEvent("93", "MAIN_PAGE", "success", "click", {
        act_id = 51,
        standby1 = curLevel,
        standby2 = 1,
        standby3 = 2,
        standby4 = tostring(curLevel - level)
      })
      if self.callback then
        self.callback()
      end
      self:Btn_close_starClick()
    elseif t_ErrorCodeToString[ret.ret] then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[ret.ret]), 3)
    end
  end)
end

function main_magicPopupCtrl:Btn_buy_lotteryClick()
  local price = self.lotteryCount * GetInst("MagicForgeActInterface"):GetLotteryCoinPrice()
  if price > AccountManager:getAccountData():getMiniCoin() then
    self.view:SetRechargeData(price - AccountManager:getAccountData():getMiniCoin())
    self.view.root:getController("c1"):setSelectedIndex(7)
    return
  end
  local items = {
    [1] = {
      id = GetInst("MagicForgeActInterface"):GetLotteryCoinId(),
      num = self.lotteryCount
    }
  }
  GetInst("MagicForgeActService"):ReqForgeItemExchange(self.lotteryCount, function(ret)
    if ret and ret.ret == 0 then
      GetInst("MiniUIManager"):OpenUI("main_magicReward", "miniui/miniworld/act_51_magic", "main_magicRewardAutoGen", {items = items})
      self:Btn_close_starClick()
    elseif t_ErrorCodeToString[ret.ret] then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[ret.ret]), 3)
    end
  end)
end

function main_magicPopupCtrl:SetLotteryNum()
  if self.lotteryCount < 1 then
    self.lotteryCount = 1
  elseif self.lotteryCount > 999 then
    self.lotteryCount = 999
  end
  self.view:SetExchangeLottery(self.lotteryCount)
end

function main_magicPopupCtrl:Btn_add_lotteryClick()
  self.lotteryCount = self.lotteryCount + 1
  self:SetLotteryNum()
end

function main_magicPopupCtrl:Btn_reduce_lotteryClick()
  self.lotteryCount = self.lotteryCount - 1
  self:SetLotteryNum()
end

function main_magicPopupCtrl:Btn_minimumblue_lotteryClick()
  local ratio = GetInst("MagicForgeActInterface"):GetLotteryCoinPrice()
  self.lotteryCount = math.floor(AccountManager:getAccountData():getMiniCoin() / ratio)
  self:SetLotteryNum()
end

function main_magicPopupCtrl:change_buyNum()
  local buyNum = self.view.widgets.title_count:getText()
  self.reqCount = tonumber(buyNum) or 1
  self:SetExchangeNum()
end

function main_magicPopupCtrl:change_lottery_buyNum()
  local buyNum = self.view.widgets.title_count_lottery:getText()
  self.lotteryCount = tonumber(buyNum) or 1
  self:SetLotteryNum()
end

function main_magicPopupCtrl:Btn_nextClick()
  self.tipsIndex = (self.tipsIndex + 1) % 3
  self.view:SetTipDesc(self.tipsIndex)
end

function main_magicPopupCtrl:Btn_lastClick()
  self.tipsIndex = (self.tipsIndex - 1) % 3
  self.view:SetTipDesc(self.tipsIndex)
end
