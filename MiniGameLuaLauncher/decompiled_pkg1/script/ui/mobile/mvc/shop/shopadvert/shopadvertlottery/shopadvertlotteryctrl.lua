local ShopAdvertLotteryCtrl = Class("ShopAdvertLotteryCtrl", ClassList.UIBaseCtrl)
local mnw = _G.mnw_my_global

function ShopAdvertLotteryCtrl:Create(param)
  return ClassList.ShopAdvertLotteryCtrl.new(param)
end

function ShopAdvertLotteryCtrl:Init(param)
  self.isPlayingLottery = false
  self.canTouchLotteryBtn = true
  self.canTouchWatchAdBtn = true
  self.define.guide_key = "ShopAdvertLottery_WatchAdTime"
  self.define.awardBgName = {
    "img_icon_custom_gold",
    "img_icon_custom_b",
    "img_icon_custom_v",
    "img_icon_custom_g"
  }
  self.define.CLICK_LIMIT = {INTERVAL = 2.4}
  self.clickTick = 0
  self.define.lotteryStyle = {
    none = 1,
    miniPoint = 2,
    ticket = 3
  }
  self.define.curClickBtnStyle = self.define.lotteryStyle.none
end

function ShopAdvertLotteryCtrl:isExit()
  return not self.view or not self.view.root or not self.view.root:IsShown()
end

function ShopAdvertLotteryCtrl:Start()
end

function ShopAdvertLotteryCtrl:RegisterEvents()
end

function ShopAdvertLotteryCtrl:Open()
  self.view.root:Show()
end

function ShopAdvertLotteryCtrl:Close()
  if self.isPlayingLottery then
    self.view.root:Hide()
  else
    GetInst("UIManager"):Close("ShopAdvertLottery")
  end
end

function ShopAdvertLotteryCtrl:Refresh()
  self.model:InitLotteryCfgInfo()
  local adInfo = self.model:getAdInfo()
  self.view:RefreshAdInfo(adInfo)
  self.view:RefreshGuide(adInfo)
  self.view.root:setUpdateTime(0.1)
  self.view:RefreshUI()
  self:UpdateMiniPoint()
  self:UpdateLotteryTicket()
  self.define.curClickBtnStyle = self.define.lotteryStyle.none
  self.view:ShowLotteryBtn(self.define.lotteryStyle.none)
  self:RefreshLotteryBtnStatus()
  self:ReqCurSetReward()
  standReportEvent("22", "SHOP_WELFARE_DRAW", "-", "view", {
    standby1 = self.model:GetRefreshLeftDay()
  })
  standReportEvent("22", "SHOP_WELFARE_DRAW", "Fishing1", "view", {
    standby1 = self.model:GetBuy1CostNum(),
    standby2 = self.model:getMiniPoint()
  })
  standReportEvent("22", "SHOP_WELFARE_DRAW", "Fishing10", "view", {
    standby1 = self.model:GetBuy10CostNum(),
    standby2 = self.model:getMiniPoint()
  })
  standReportEvent("22", "SHOP_WELFARE_DRAW", "OptionalAwards", "view", {
    standby1 = self.model:GetCurChooseAwardItemId()
  })
  standReportEvent("22", "SHOP_WELFARE_DRAW", "PropButton", "view", {
    standby1 = self.model:GetRefreshLeftDay()
  })
  standReportEvent("22", "SHOP_WELFARE_DRAW", "WatchAD", "view")
  AD_StandReportEventShow("0", adInfo.adPosition, false, 2)
end

function ShopAdvertLotteryCtrl:Reset()
  self.isPlayingLottery = false
  self.canTouchLotteryBtn = true
  self.canTouchWatchAdBtn = true
  self.model:DoReset()
end

function ShopAdvertLotteryCtrl:HandleEvent()
  if self:isExit() then
    return
  end
  mnw.interface:my_print("ShopAdvertLotteryCtrl:HandleEvent ", tostring(arg1))
end

function ShopAdvertLotteryCtrl:HelpBtnClicked()
  local t = {
    title = GetS(30111),
    content = nil,
    list = {}
  }
  self.view:ShowHelpFrame(t)
end

function ShopAdvertLotteryCtrl:HelpFrameCloseBtnClicked()
  self.view:ShowHelpFrame(nil)
end

function ShopAdvertLotteryCtrl:WatchAdBtnClicked()
  if self.canTouchWatchAdBtn ~= true then
    return
  end
  local adinfo = self.model:getAdInfo()
  if adinfo.canWatchAd == false or adinfo.remainingCount <= 0 then
    ShowGameTips(GetS(4980), 3)
    return
  end
  self.view:HideShownGuideFinger()
  self:DoWatchAdAction(47)
  self.canTouchWatchAdBtn = false
  threadpool:delay(1, function()
    self.canTouchWatchAdBtn = true
  end)
end

function ShopAdvertLotteryCtrl:DoWatchAdAction(statisticsAdPos)
  local shopAdvertCtrl = GetInst("UIManager"):GetCtrl("ShopAdvert")
  if shopAdvertCtrl then
    shopAdvertCtrl:PlayAd(nil, nil, false, statisticsAdPos, true)
    local adinfo = self.model:getAdInfo()
    standReportEvent("22", "SHOP_WELFARE_DRAW", "WatchAD", "click", {
      standby1 = adinfo.curCount,
      standby2 = adinfo.totalCount
    })
    standReportEvent("22", "SHOP_WELFARE_DRAW", "WatchAD", "ad_play", {
      standby1 = adinfo.curCount,
      standby2 = adinfo.totalCount
    })
    AD_StandReportEventShow("0", adinfo.adPosition, true, 2)
  end
end

function ShopAdvertLotteryCtrl:SendGetLotteryNotice(pos, cb)
  local function callback(ret)
    if ret then
      local notis = ret.notis or {}
      
      local len = #notis
      local tempNotis = {}
      for i = len, 1, -1 do
        table.insert(tempNotis, notis[i])
      end
      local tempPrizePlayerList = {}
      for i = 1, len do
        local notice = tempNotis[i]
        local _, _, name, itemId, num, rank = string.find(notice, "(.+),(.+),(.+),(.+)")
        local node = {}
        node.name = name and unescape(name) or ""
        node.itemId = itemId and tonumber(itemId) or 0
        node.itemNum = num and tonumber(num) or 0
        node.rank = rank and tonumber(rank) or 0
        table.insert(tempPrizePlayerList, node)
      end
      self.model:setPrizeNotices({
        notis = tempPrizePlayerList,
        pos = ret.pos or 0
      })
      self.my_print("ShopAdvertLotteryCtrl:SendGetLotteryNotice cb:", TableToStr(tempPrizePlayerList), tostring(ret.pos))
    end
    if cb then
      cb()
    end
  end
  
  self:SendHttp(self.model:getLotteryNoticeUrl(pos), callback)
end

function ShopAdvertLotteryCtrl:SendHttp(url, cb)
  self:my_print("ShopAdvertLotteryCtrl:SendHttp url:", url)
  
  local function callback(ret)
    if ret then
      if cb then
        cb(ret)
      end
      self:my_print("ShopAdvertLotteryCtrl:SendHttp ret:", TableToStr(ret))
    else
      self:my_print("url\230\139\188\233\148\153\228\186\134\229\144\167.")
    end
  end
  
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function ShopAdvertLotteryCtrl:Update()
  if self.clickTick > 0 then
    self.clickTick = self.clickTick - 0.1
  end
  if not self.myLastUpdateTime then
    self.myLastUpdateTime = 0
  end
  if not self.myCurUpdateTime then
    self.myCurUpdateTime = 0
  end
  self.myCurUpdateTime = self.myCurUpdateTime + arg1
  if self.myCurUpdateTime - self.myLastUpdateTime > 1 then
    self.myLastUpdateTime = self.myCurUpdateTime
    self.view:RefreshAdInfo(self.model:getAdInfo())
  end
end

function ShopAdvertLotteryCtrl:DoNoticeFrameAnim()
  local rich = self.view:getPrizeText()
  if rich and rich:IsShown() then
    local speed = 2
    local disy = rich:GetDispPos() + speed
    rich:SetDispPos(disy)
    local curPosY = rich:GetDispPos()
    local totoHeight = rich:GetTotalHeight()
    if 0 < totoHeight and curPosY > totoHeight then
      if self.isPlayPrizeNotice then
        self.isPlayPrizeNotice = false
      end
      rich:Hide()
    end
  end
end

function ShopAdvertLotteryCtrl:makePrizeNoticeShowText(notice)
  local text = ""
  local normalColor = "685A46"
  local prizeColor = "0AAA1A"
  if notice then
    local name = notice.name or ""
    local itemId = notice.itemId or 0
    local itemNum = notice.itemNum or 0
    local itemdef = ItemDefCsv:get(itemId)
    if itemdef then
      text = "#c" .. normalColor .. GetS(100611, name, "#n", "#c" .. prizeColor .. itemdef.Name, "x" .. itemNum, "#n" .. "\n")
    else
      text = ""
    end
  end
  return text
end

function ShopAdvertLotteryCtrl:OnFingerUpdate()
  self.view:OnFingerUpdate()
end

function ShopAdvertLotteryCtrl:ShowMiniPointNotEnoughDialog(cost)
  StoreMsgBox(13, GetS(30113), GetS(30123), -6, 0, cost, nil, function(btnName)
    if btnName == "right" then
      if not GetInst("UIManager"):GetCtrl("ShopAdvert") then
        GetInst("UIManager"):Open("ShopAdvert")
        GetInst("UIManager"):Hide("ShopAdvert")
      end
      GetInst("UIManager"):GetCtrl("ShopAdvert"):PlayAdBtnClicked(nil, 26)
    end
  end)
end

function ShopAdvertLotteryCtrl:Buy_OnClicked(buyNum)
  if self.define.curClickBtnStyle == self.define.lotteryStyle.miniPoint then
    standReportEvent("22", "SHOP_WELFARE_DRAW", "Fishing" .. buyNum, "click", {
      standby1 = self.model:GetBuyNumCost(buyNum),
      standby2 = self.model:getMiniPoint()
    })
    local cost = self.model:GetBuyNumCost(buyNum)
    if cost > self.model:getMiniPoint() then
      self:ShowMiniPointNotEnoughDialog(cost)
      return
    end
  elseif self.define.curClickBtnStyle == self.define.lotteryStyle.ticket then
    local ticketNum = self:GetLotteryTicketNum()
    if buyNum > ticketNum then
      ShowGameTips(GetS(30136), 3)
      return
    end
  end
  if self.clickTick > 0 then
    return
  end
  self.clickTick = self.define.CLICK_LIMIT.INTERVAL
  self.view:PlayFireAnimation(function()
    if self.define.curClickBtnStyle == self.define.lotteryStyle.miniPoint then
      self:ReqLottery(buyNum)
    elseif self.define.curClickBtnStyle == self.define.lotteryStyle.ticket then
      self:ReqTicketLottery(buyNum)
    end
  end)
end

function ShopAdvertLotteryCtrl:ChooseReward_OnClicked()
  if self.clickTick > 0 then
    return
  end
  standReportEvent("22", "SHOP_WELFARE_DRAW", "OptionalAwards", "click", {
    standby1 = self.model:GetCurChooseAwardItemId()
  })
  self.cur_temp_choose = nil
  self.view:SetChooseRewardFrameVisible(true)
end

function ShopAdvertLotteryCtrl:ConfirmChooseReward_OnClicked()
  if not self.cur_temp_choose then
    ShowGameTipsWithoutFilter(GetS(70593))
    return
  end
  local cost = self.model:GetChooseAwardCostNum()
  if cost > self.model:getMiniPoint() then
    self:ShowMiniPointNotEnoughDialog(cost)
    return
  end
  self:ReqSetCurReward(self.cur_temp_choose)
  local data = self.model:GetChooseAwardData(self.cur_temp_choose)
  local itemId = data and data.itemId or 0
  standReportEvent("22", "SHOP_WELFARE_OPTIONALAWARDS", "Comfirm", "click", {
    slot = self.cur_choose_award_idx or 0,
    standby1 = self.model:GetChooseAwardCostNum(),
    standby2 = itemId
  })
end

function ShopAdvertLotteryCtrl:RewardDisplayConfirm_OnClicked(cell)
  self.view:SetRewardDisplayFrameVisible(false)
  standReportEvent("22", "SHOP_WELFARE_DRAWREWARD", "Sure", "click", {
    standby1 = self.model:GetTempLotteryDisplayItemIDs()
  })
end

function ShopAdvertLotteryCtrl:CycleScrollView_OnMouseLeave_PC()
  HideMTipsInfo()
end

function ShopAdvertLotteryCtrl:ChooseRewardClose_OnClicked()
  self.view:SetChooseRewardFrameVisible(false)
  self.view:SetBigAwardBtnStatus(false)
  standReportEvent("22", "SHOP_WELFARE_OPTIONALAWARDS", "Close", "click")
end

function ShopAdvertLotteryCtrl:ReqRewardHistory()
  local url = GetInst("UIManager"):GetCtrl("Shop"):MakeUrl(g_http_common):addpath("miniw/business?act=get_lottery_record"):finish()
  print("qiwi ReqRewardHistory:", url)
  ns_http.func.rpc(url, function(ret)
    print("qiwi ReqRewardHistory Rsp:", ret)
    if not ret or not ret[1] then
      print("error:ret or ret[1] is nil!")
      return
    elseif ret[1].ret == 0 then
      local data = ret.data
    end
  end, nil, nil, true)
end

function ShopAdvertLotteryCtrl:ReqSetCurReward(awardid)
  ShowLoadLoopFrame(true, "ReqSetCurReward")
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "choose_award",
    awardid = self.cur_temp_choose
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  print("qiwi ReqSelReward:", url)
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false, "ReqSetCurReward")
    print("qiwi ReqSelReward Rsp:", ret)
    if not ret or not ret[1] then
      print("error:ret or ret[1] is nil!")
      return
    elseif ret[1].ret == 0 then
      local data = ret.data
      self.model:SetCurChooseAward(awardid)
      self.view:SetChooseRewardFrameVisible(false)
      self.view:SetCurSetReward(awardid)
      self.view:SetBigAwardBtnStatus(false)
    end
  end, nil, nil, true, true)
end

function ShopAdvertLotteryCtrl:ReqLottery(times)
  ShowLoadLoopFrame2(true, "ReqLottery")
  local url = g_http_common .. "miniw/business?"
  local reqParams = {act = "do_lottery", times = times}
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  print("qiwi ReqLottery:", url)
  local eventID = times == 1 and "Fishing1" or "Fishing10"
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame2(false, "ReqLottery")
    print("qiwi ReqLottery Rsp:", ret)
    if not ret or not ret[1] then
      print("error:ret or ret[1] is nil!")
      return
    elseif ret[1].ret == 0 then
      local data = ret[2]
      if #data == 0 then
        print("error: ShopAdvertLotteryCtrl ret is empty!")
        return
      end
      self.model:SetTempLotteryDisplayAwardIDs(data)
      self.view:SetRewardDisplayFrameVisible(true, data)
      standReportEvent("22", "SHOP_WELFARE_DRAWREWARD", "-", "view")
      standReportEvent("22", "SHOP_WELFARE_DRAWREWARD", "Sure", "view", {
        standby1 = self.model:GetTempLotteryDisplayItemIDs()
      })
      standReportEvent("22", "SHOP_WELFARE_DRAW", eventID, "purchase_succeed", {
        standby1 = self.model:GetBuy1CostNum(),
        standby2 = self.model:getMiniPoint()
      })
    elseif ret[1].ret ~= 0 then
      standReportEvent("22", "SHOP_WELFARE_DRAW", eventID, "purchase_failed", {
        standby1 = self.model:GetBuy1CostNum(),
        standby2 = self.model:getMiniPoint()
      })
    end
  end, nil, nil, true, true)
end

function ShopAdvertLotteryCtrl:ReqCurSetReward()
  ShowLoadLoopFrame(true, "ReqCurSetReward")
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "get_choose_award_info"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  print("qiwi ReqCurSetReward:", url)
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false, "ReqCurSetReward")
    print("qiwi ReqCurSetReward Rsp:", ret)
    if not ret or not ret[1] then
      print("error:ret or ret[1] is nil!")
      return
    elseif ret[1].ret == 0 then
      local awardid = ret[2] or self.model:GetDefaultChooseAward()
      self.model:SetCurChooseAward(awardid)
      self.view:SetCurSetReward(awardid)
    elseif ret[1].ret ~= 0 then
      print(ret[1].msg)
    end
  end, nil, nil, true, true)
end

function ShopAdvertLotteryCtrl:ReqTicketLottery(times)
  ShowLoadLoopFrame2(true, "ReqTicketLottery")
  local url = g_http_common .. "/miniw/business?act=do_lottery_ticket&times=%d&platform=%s&" .. http_getS1(true)
  url = string.format(url, times, GetClientInfo():getPlatform())
  print("merci ReqTicketLottery:", url)
  threadpool:work(function()
    ns_http.func.rpc(url, function(ret)
      ShowLoadLoopFrame2(false, "ReqTicketLottery")
      print("merci ret ", ret)
      if ret and ret[1] and ret[1].ret and ret[1].ret == 0 then
        local data = ret[2]
        if #data == 0 then
          print("error: ShopAdvertLotteryCtrl ret is empty!")
          return
        end
        threadpool:wait(1)
        self.model:SetTempLotteryDisplayAwardIDs(data)
        self.view:SetRewardDisplayFrameVisible(true, data)
        self:UpdateLotteryTicket()
      end
    end, nil, nil, true)
  end)
end

function ShopAdvertLotteryCtrl:GetLotteryTicketNum()
  local ticketNum = 0
  if ns_minidian_lottery_config and ns_minidian_lottery_config.shop_lottery_cfg then
    local itemId = ns_minidian_lottery_config.shop_lottery_cfg.lottery_ticket_id or 0
    ticketNum = AccountManager:getAccountData():getAccountItemNum(itemId)
  end
  return ticketNum
end

function ShopAdvertLotteryCtrl:GetLotteryTicketItemID()
  local itemId = 0
  if ns_minidian_lottery_config and ns_minidian_lottery_config.shop_lottery_cfg then
    itemId = ns_minidian_lottery_config.shop_lottery_cfg.lottery_ticket_id or 0
  end
  return itemId
end

function ShopAdvertLotteryCtrl:UpdateChooseRewardFrameCell(tableview, idx)
  return self.view:UpdateChooseRewardFrameCell(tableview, idx, {
    itemId = idx + 1
  })
end

function ShopAdvertLotteryCtrl:GetChooseRewardFrameCellCount(tableView)
  return #self.model:GetChooseAwardList()
end

function ShopAdvertLotteryCtrl:GetChooseRewardFrameCellSize(tableView, index)
  local column = 8
  local cellW, cellH = 90, 130
  local interval = 10
  return index * (cellW + interval), cellH, cellW, cellH
end

function ShopAdvertLotteryCtrl:OnChooseRewardFrameItemClicked(cell)
  if not cell then
    return
  end
  local index = cell:GetClientID() + 1
  local awardid = cell:GetClientUserData(0)
  self.cur_temp_choose = awardid
  self.cur_choose_award_idx = index
  local selectIndex = self:GetCurChooseAwardIndex()
  self.view:ChooseRewardFrameItemDetailClicked(index)
  self.view:SetBigAwardBtnStatus(index == selectIndex)
  local awardDef = self:GetChooseAwardData(awardid) or 0
  standReportEvent("22", "SHOP_WELFARE_OPTIONALAWARDS", "PropButton", "click", {
    slot = index,
    standby1 = awardDef.itemId,
    standby2 = self.model:isChooseAwardAlreadyOwned(awardid) and 1 or 2
  })
end

function ShopAdvertLotteryCtrl:OnAnimationUpdate()
  self.view:OnAnimationUpdate()
end

function ShopAdvertLotteryCtrl:OnDisplayRewardItem_OnClick()
  local index = this:GetClientID()
  local itemId = this:GetClientUserData(0)
  SetMTipsInfo(-1, "ShopAdvertLotteryCycleScrollFrameItem" .. index, true, itemId)
  standReportEvent("22", "SHOP_WELFARE_DRAW", "PropButton", "click", {slot = index, standby1 = itemId})
end

function ShopAdvertLotteryCtrl:GetChooseAwardRefreshLeftTime()
  return self.model:GetChooseAwardRefreshLeftTime()
end

function ShopAdvertLotteryCtrl:GetChooseAwardList()
  return self.model:GetChooseAwardList()
end

function ShopAdvertLotteryCtrl:GetBuy1CostNum()
  return self.model:GetBuy1CostNum()
end

function ShopAdvertLotteryCtrl:GetBuy10CostNum()
  return self.model:GetBuy10CostNum()
end

function ShopAdvertLotteryCtrl:GetLotteryAwardList()
  return self.model:GetLotteryAwardList()
end

function ShopAdvertLotteryCtrl:GetAwardData(awardid)
  return self.model:GetAwardData(awardid)
end

function ShopAdvertLotteryCtrl:GetAwardItemID(awardid)
  return self.model:GetAwardItemID(awardid)
end

function ShopAdvertLotteryCtrl:GetAwardRefreshLeftTime()
  return self.model:GetAwardRefreshLeftTime()
end

function ShopAdvertLotteryCtrl:GetChooseAwardData(awardid)
  return self.model:GetChooseAwardData(awardid)
end

function ShopAdvertLotteryCtrl:GetChooseAwardIDByIdx(index)
  return self.model:GetChooseAwardIDByIdx(index)
end

function ShopAdvertLotteryCtrl:GetChooseAwardCostNum()
  return self.model:GetChooseAwardCostNum()
end

function ShopAdvertLotteryCtrl:GetCurChooseAwardIndex()
  return self.model:GetCurChooseAwardIndex()
end

function ShopAdvertLotteryCtrl:GetCurChooseAward()
  return self.model:GetCurChooseAward()
end

function ShopAdvertLotteryCtrl:isChooseAwardAlreadyOwned(awardid)
  return self.model:isChooseAwardAlreadyOwned(awardid)
end

function ShopAdvertLotteryCtrl:RefreshLotteryBtnStatus()
  local buy1_cost = self.model:GetBuy1CostNum()
  local buy10_cost = self.model:GetBuy10CostNum()
  self.view:ShowBuyBtnStatus(buy1_cost, buy10_cost)
end

function ShopAdvertLotteryCtrl:UpdateMiniPoint()
  local miniPoint = self.model:getMiniPoint()
  self.view:UpdateMiniPoint(miniPoint)
end

function ShopAdvertLotteryCtrl:UpdateLotteryTicket()
  local ticketNum = self:GetLotteryTicketNum()
  self.view:UpdateLotteryTicket(ticketNum)
end

function ShopAdvertLotteryCtrl:MiniPointBtn_OnClick()
  self.define.curClickBtnStyle = self.define.lotteryStyle.miniPoint
  self.view:ShowLotteryBtn(self.define.lotteryStyle.miniPoint)
end

function ShopAdvertLotteryCtrl:LotteryTicket_OnClick()
  self.define.curClickBtnStyle = self.define.lotteryStyle.ticket
  self.view:ShowLotteryBtn(self.define.lotteryStyle.ticket)
end

function ShopAdvertLotteryCtrl:Return_OnClick()
  self.define.curClickBtnStyle = self.define.lotteryStyle.none
  self.view:ShowLotteryBtn(self.define.lotteryStyle.none)
end
