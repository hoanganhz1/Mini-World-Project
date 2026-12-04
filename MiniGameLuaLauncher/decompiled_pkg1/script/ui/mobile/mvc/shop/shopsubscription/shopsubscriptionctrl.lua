local ShopSubscriptionCtrl = Class("ShopSubscriptionCtrl", ClassList.UIBaseCtrl)

function ShopSubscriptionCtrl:Create(param)
  return ClassList.ShopSubscriptionCtrl.new(param)
end

function ShopSubscriptionCtrl:Init(param)
  self.define.miniGoodsInfo = {
    {
      index = 1,
      lv = "",
      bgName = "board_subscrebe_blue",
      iconpath = "ui/mobile/texture0/bigtex/img_subscribe1.png",
      showColor = {
        41,
        97,
        167
      },
      titlebg = "board_subscribe_title_blue",
      member = "img_member_blue"
    },
    {
      index = 2,
      lv = GetS(70646),
      bgName = "board_subscribe_purple",
      iconpath = "ui/mobile/texture0/bigtex/img_subscribe2.png",
      showColor = {
        90,
        86,
        171
      },
      titlebg = "board_subscribe_title_purple",
      member = "img_member_purple"
    },
    {
      index = 3,
      lv = GetS(70647),
      bgName = "board_subscribe_yellow",
      iconpath = "ui/mobile/texture0/bigtex/img_subscribe3.png",
      showColor = {
        172,
        93,
        0
      },
      titlebg = "board_subscribe_title_yellow",
      member = "img_member_yellow"
    }
  }
  self.define.miniGoodsTimeSlot = {
    {
      index = 1,
      info = GetS(70612),
      priceStringID = 70613
    },
    {
      index = 2,
      info = GetS(70614),
      priceStringID = 70615,
      originalPriceID = 70648
    },
    {
      index = 3,
      info = GetS(70616),
      priceStringID = 70617,
      originalPriceID = 70649
    }
  }
  self.define.curSeletedSubscriptionIndex = 0
  self.define.curSelectedSlot = 0
  self.define.subscriptStatus = {
    tag = {
      expired = 0,
      subscribing = 1,
      unsubscribe = 2
    },
    btn = {
      subscribe = 0,
      receive = 1,
      notreceive = 2
    },
    receiveReward = {
      firstreward = 0,
      showtime = 1,
      discount = 2
    }
  }
  self.define.awardItemID = {}
end

function ShopSubscriptionCtrl:Start()
end

function ShopSubscriptionCtrl:Reset()
  self.define.curSelectedSlot = 1
  self.define.curSeletedSubscriptionIndex = 0
  self.define.awardItemID = {}
  if self.reqSubscriptionStatusThread then
    threadpool:kick(self.reqSubscriptionStatusThread)
    self.reqSubscriptionStatusThread = nil
  end
  self.define.curfee_id = 0
  self:UnRegister()
end

function ShopSubscriptionCtrl:Refresh()
  self:Register()
  self.view:ShowUI()
  GetInst("ShopService"):ReqPlayerSubscriptionStatus(function(ret)
    if ret and ret[1] and ret[1].ret and ret[1].ret == 0 then
      GetInst("ShopDataManager"):SetSubscriptionStatus(ret.data_info)
      local newStatusData = GetInst("ShopDataManager"):GetSubscriptionStatus()
      self.model:SetStatusData(newStatusData)
      self:UpdateSubscribeStatus()
      local reportData = 0
      if ret.data_info and next(ret.data_info) then
        reportData = 1
      end
      standReportEvent("22", "SHOP_SUBSCRIBE", "-", "view", {standby1 = reportData})
    end
  end)
  standReportEvent("22", "SHOP_SUBSCRIBE", "Question", "view")
  standReportEvent("22", "SHOP_SUBSCRIBE", "Privacy", "view")
  standReportEvent("22", "SHOP_SUBSCRIBE", "Automatic", "view")
end

function ShopSubscriptionCtrl:Show()
  self:Register()
  self.view:ShowUI()
  GetInst("ShopService"):ReqPlayerSubscriptionStatus(function(ret)
    if ret and ret[1] and ret[1].ret and ret[1].ret == 0 then
      GetInst("ShopDataManager"):SetSubscriptionStatus(ret.data_info)
      local newStatusData = GetInst("ShopDataManager"):GetSubscriptionStatus()
      self.model:SetStatusData(newStatusData)
      self:UpdateSubscribeStatus()
      local reportData = 0
      if ret.data_info and next(ret.data_info) then
        reportData = 1
      end
      standReportEvent("22", "SHOP_SUBSCRIBE", "-", "view", {standby1 = reportData})
    end
  end)
  standReportEvent("22", "SHOP_SUBSCRIBE", "Question", "view")
  standReportEvent("22", "SHOP_SUBSCRIBE", "Privacy", "view")
  standReportEvent("22", "SHOP_SUBSCRIBE", "Automatic", "view")
end

function ShopSubscriptionCtrl:ShowGroup()
  local showGroup = false
  if ns_shop_config2.shop_subscription and ns_shop_config2.shop_subscription.group and check_apiid_ver_conditions(ns_shop_config2.shop_subscription.group) then
    showGroup = true
  end
  return showGroup
end

function ShopSubscriptionCtrl:Register()
  self:AddGameEvent()
end

function ShopSubscriptionCtrl:AddGameEvent()
  self.payResult = SubscribeGameEvent(nil, GameEventType.PayResult, function(context)
    NewEventBridgeOldEvent(GameEventType.PayResult, context)
    arg1 = GameEventType.PayResult
    self:HandleEvent()
  end)
end

function ShopSubscriptionCtrl:UnRegister()
  UnsubscribeGameEvent(nil, GameEventType.PayResult, self.payResult)
end

function ShopSubscriptionCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if arg1 == "GIE_PAY_RESULT" then
    local eventD = GameEventQue:getCurEvent()
    local result = eventD.body.paydata.result
    local productId = eventD.body.paydata.productId
    local tradeId = eventD.body.paydata.tradeId
    print("merci ShopSubscriptionCtrl GIE_PAY_RESULT ", result, productId, tradeId)
    if GetInst("ShopDataManager"):FindMiniCoinSubscriptionProductID(productId) then
      if result == 1 then
        standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "Buy", "purchase_succeed", {
          standby1 = self.define.curSeletedSubscriptionIndex
        })
        StoreMsgBox(9, GetS(70638), GetS(70637), -4)
        self:ReqSubscriptionStatus()
      else
        standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "Buy", "purchase_failed", {
          standby1 = self.define.curSeletedSubscriptionIndex
        })
        MessageBox(4, GetS(266), nil, nil, true)
      end
    end
  end
end

function ShopSubscriptionCtrl:ReqSubscriptionStatus()
  threadpool:wait(2)
  
  local function func()
    GetInst("ShopService"):ReqPlayerSubscriptionStatus(function(ret)
      if ret and ret[1] and ret[1].ret and ret[1].ret == 0 then
        if ret.data_info and next(ret.data_info) then
          local subscriptionStatus = GetInst("ShopDataManager"):GetOrSubscriptionStatus()
          if not next(subscriptionStatus) then
            if self.reqSubscriptionStatusThread then
              threadpool:kick(self.reqSubscriptionStatusThread)
              self.reqSubscriptionStatusThread = nil
            end
            self.define.curfee_id = 0
            GetInst("ShopDataManager"):SetSubscriptionStatus(ret.data_info)
            local newStatusData = GetInst("ShopDataManager"):GetSubscriptionStatus()
            self.model:SetStatusData(newStatusData)
            self:UpdateSubscribeStatus()
          else
            local count1 = 0
            local count2 = 0
            for k1, v1 in pairs(subscriptionStatus) do
              count1 = count1 + 1
            end
            for k2, v2 in pairs(ret.data_info) do
              count2 = count2 + 1
            end
            if count1 ~= count2 then
              if self.reqSubscriptionStatusThread then
                threadpool:kick(self.reqSubscriptionStatusThread)
                self.reqSubscriptionStatusThread = nil
              end
              self.define.curfee_id = 0
              GetInst("ShopDataManager"):SetSubscriptionStatus(ret.data_info)
              local newStatusData = GetInst("ShopDataManager"):GetSubscriptionStatus()
              self.model:SetStatusData(newStatusData)
              self:UpdateSubscribeStatus()
            else
              local newData = ret.data_info
              if subscriptionStatus[self.define.curfee_id] and newData[self.define.curfee_id] and subscriptionStatus[self.define.curfee_id].VaildTimeStamp ~= newData[self.define.curfee_id].VaildTimeStamp then
                if self.reqSubscriptionStatusThread then
                  threadpool:kick(self.reqSubscriptionStatusThread)
                  self.reqSubscriptionStatusThread = nil
                end
                self.define.curfee_id = 0
                GetInst("ShopDataManager"):SetSubscriptionStatus(ret.data_info)
                local newStatusData = GetInst("ShopDataManager"):GetSubscriptionStatus()
                self.model:SetStatusData(newStatusData)
                self:UpdateSubscribeStatus()
              end
            end
          end
        end
      else
        if self.reqSubscriptionStatusThread then
          threadpool:kick(self.reqSubscriptionStatusThread)
          self.reqSubscriptionStatusThread = nil
        end
        self.define.curfee_id = 0
      end
    end)
  end
  
  self.reqSubscriptionStatusThread = threadpool:timer(10, 2, func, nil)
end

function ShopSubscriptionCtrl:PrivacyPolicyOnClick()
  standReportEvent("22", "SHOP_SUBSCRIBE", "Privacy", "click")
  if gIsSingleGame then
    local msgframe = getglobal("AgreementFrame")
    if msgframe then
      msgframe:SetClientUserData(1, 100504)
      msgframe:SetClientUserData(2, 100502)
      msgframe:Show()
    end
    return
  end
  if arg1 then
    local url = "http://www.mini1.cn/index.php/privacyPolicy"
    local appid = GetClientInfo():getApiId()
    if appid < 300 and arg1 == "\233\154\144\231\167\129\229\141\143\232\174\174" then
      url = "http://www.mini1.cn/index.php/privacyPolicy"
    elseif 300 < appid and arg1 == "Privacy Policy" then
      url = "http://en.mini1.cn/index.php/terms?id=2"
    end
    SdkManager:BrowserShowWebpage(url)
  end
end

function ShopSubscriptionCtrl:AgreementOnClick()
  local url = ns_shop_config2.shop_subscription.agreement_url
  SdkManager:BrowserShowWebpage(url)
  standReportEvent("22", "SHOP_SUBSCRIBE", "Automatic", "click")
end

function ShopSubscriptionCtrl:HelpBtn_OnClicked()
  getglobal("MiniCoinSubscriptionHelpFrame"):Show()
  standReportEvent("22", "SHOP_SUBSCRIBE", "Question", "click")
end

function ShopSubscriptionCtrl:HelpFrame_OnShow()
  local rich = getglobal("MiniCoinSubscriptionHelpFrameBoxContent")
  rich:SetText(GetS(70652), 61, 69, 70)
  rich:ScrollFirst()
end

function ShopSubscriptionCtrl:SubscriptionOnClick()
  local index = this:GetClientID()
  self.define.curSeletedSubscriptionIndex = index
  self.define.curSelectedSlot = 1
  self:ChechRealNameAuth(index)
end

function ShopSubscriptionCtrl:ChechRealNameAuth(index)
  local isOpenRealName = GetInst("ShopConfig"):IsOpenRealNameSubscription()
  if isOpenRealName then
    local showProductData = GetInst("ShopDataManager"):GetShowSinscriptionProductInfo()
    local amount = 0
    if showProductData[index].discount_price then
      amount = showProductData[index].discount_price / 100
    end
    if SdkManager:check_realname_auth(amount) then
      self:ShowGroupSubscription(index)
    end
  else
    self:ShowGroupSubscription(index)
  end
end

function ShopSubscriptionCtrl:ShowGroupSubscription(index)
  if self:ShowGroup() then
    self.view:ShowTimeSlot(true, index)
  else
    self.view:ShowTimeSlotData(index)
    self:OpenSubscriptionExplain(index)
  end
end

function ShopSubscriptionCtrl:OpenSubscriptionExplain(index)
  local tagStatus = self:GetTagStatus()
  if tagStatus[index] then
    standReportEvent("22", "SHOP_SUBSCRIBE", "VipReceive", "click", {
      standby1 = tagStatus[index],
      standby2 = 0,
      standby3 = index
    })
  end
  local timeSlotData = GetInst("ShopDataManager"):GetTimeSlotProductInfo()
  if timeSlotData and next(timeSlotData) then
    local curTimeSlotData = timeSlotData[self.define.curSeletedSubscriptionIndex]
    if curTimeSlotData then
      local curData = curTimeSlotData[self.define.curSelectedSlot]
      local productInfo = self.view:GetTimeSlotContent(self.define.curSelectedSlot)
      self.define.curfee_id = curData.fee_id
      GetInst("UIManager"):Open("ShopSubscriptionExplain", {
        timeSlotData = curData,
        productContent = productInfo,
        reportData = {
          self.define.curSeletedSubscriptionIndex,
          self.define.curSelectedSlot
        }
      })
    end
  end
end

function ShopSubscriptionCtrl:ReceiveRewardOnClick()
  local index = this:GetClientID()
  local newStatusData = self.model:GetStatusData()
  local curData = newStatusData[index]
  if next(curData) then
    local rewardIndex = 0
    local fee_id = 0
    for k1, v1 in pairs(curData) do
      if v1.RewardList then
        for k2, v2 in ipairs(v1.RewardList) do
          if v2.reward_status == 0 then
            rewardIndex = k2
            fee_id = k1
            break
          end
        end
      end
    end
    ShowLoadLoopFrame2(true, "file:ShopSubscriptionCtrl -- ReceiveRewardOnClick")
    print("merci fee_id ", fee_id, rewardIndex)
    GetInst("ShopService"):ReqGetSubscriptionReward(fee_id, rewardIndex, function(ret)
      ShowLoadLoopFrame2(false)
      if ret and ret[1].ret and ret[1].ret == 0 then
        self:ShowFirstReward(index)
        GetInst("ShopDataManager"):SetSubscriptionStatus(ret.data_info)
        local newStatusData = GetInst("ShopDataManager"):GetSubscriptionStatus()
        self.model:SetStatusData(newStatusData)
        self:UpdateSubscribeStatus()
      end
    end)
    local tagStatus = self:GetTagStatus()
    if tagStatus[index] then
      standReportEvent("22", "SHOP_SUBSCRIBE", "VipReceive", "click", {
        standby1 = tagStatus[index],
        standby2 = 1,
        standby3 = index
      })
    end
  end
end

function ShopSubscriptionCtrl:ShowFirstReward(index)
  local firstRewardData = self:GetFirstRewardStatus()
  if firstRewardData[index] == 0 then
    local data = GetInst("ShopDataManager"):GetShowSinscriptionProductInfo()
    local avatarID = 0
    if data and next(data) and data[index].first_puchase_reward.avatar_id then
      avatarID = data[index].first_puchase_reward.avatar_id or 0
      GetInst("UIManager"):Open("ShopGain", {
        gainType = 4,
        id = {avatarID}
      })
    end
  end
end

function ShopSubscriptionCtrl:TimeSlotCloseOnClick()
  standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "Close", "click", {
    standby1 = self.define.curSeletedSubscriptionIndex
  })
  self.view:ShowTimeSlot(false)
end

function ShopSubscriptionCtrl:TimeSlotSureOnClick()
  standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "Sure", "click", {
    standby1 = self.define.curSeletedSubscriptionIndex
  })
  local timeSlotData = GetInst("ShopDataManager"):GetTimeSlotProductInfo()
  if timeSlotData and next(timeSlotData) then
    local curTimeSlotData = timeSlotData[self.define.curSeletedSubscriptionIndex]
    if curTimeSlotData then
      local curData = curTimeSlotData[self.define.curSelectedSlot]
      local productInfo = self.view:GetTimeSlotContent(self.define.curSelectedSlot)
      GetInst("UIManager"):Open("ShopSubscriptionExplain", {
        timeSlotData = curData,
        productContent = productInfo,
        reportData = {
          self.define.curSeletedSubscriptionIndex,
          self.define.curSelectedSlot
        }
      })
    end
  end
end

function ShopSubscriptionCtrl:TimeSlotItemOnClick()
  local index = this:GetClientID()
  self.define.curSelectedSlot = index
  self.view:UpdateTimeSlotStatus(index)
  if index == 3 then
    standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "HalfYearCard", "click", {
      standby1 = self.define.curSeletedSubscriptionIndex
    })
  elseif index == 2 then
    standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "QuarterlyCard", "click", {
      standby1 = self.define.curSeletedSubscriptionIndex
    })
  elseif index == 1 then
    standReportEvent("22", "SHOP_SUBSCRIBE_SELECT", "MonthlyCard", "click", {
      standby1 = self.define.curSeletedSubscriptionIndex
    })
  end
end

function ShopSubscriptionCtrl:OnMouseEnter_PCShow()
  local itemID = this:GetClientID()
  if itemID then
    SetMTipsInfo(-1, this:GetName(), true, itemID)
  end
end

function ShopSubscriptionCtrl:OnMouseLeave_PCShow()
  HideMTipsInfo()
end

function ShopSubscriptionCtrl:ShowMobile_OnClick()
  local itemID = this:GetClientID()
  if itemID then
    local itemDef = DefMgr:getItemDef(itemID)
    if itemDef then
      UpdateTipsFrame(itemDef.Name, 1, itemID, itemID, this:GetName())
    end
    selectCreateItemId = itemID
  end
end

function ShopSubscriptionCtrl:GetTagStatus()
  local newStatus = {}
  local curTime = AccountManager:getSvrTime()
  local newStatusData = self.model:GetStatusData()
  for i, v1 in ipairs(newStatusData) do
    local status = self.define.subscriptStatus.tag.expired
    for _, v2 in pairs(v1) do
      if curTime < v2.VaildTimeStamp then
        if v2.IsFired == 1 then
          status = self.define.subscriptStatus.tag.unsubscribe
          break
        end
        status = self.define.subscriptStatus.tag.subscribing
        break
      else
        status = self.define.subscriptStatus.tag.expired
      end
    end
    newStatus[i] = status
  end
  return newStatus
end

function ShopSubscriptionCtrl:GetBtnStatus()
  local newStatus = {}
  local curTime = AccountManager:getSvrTime()
  local newStatusData = self.model:GetStatusData()
  for i, v1 in ipairs(newStatusData) do
    local status = self.define.subscriptStatus.btn.subscribe
    for _, v2 in pairs(v1) do
      local receiveNum = 0
      local canReceive = false
      if v2.RewardList then
        for _, v3 in ipairs(v2.RewardList) do
          if v3.reward_status == 0 then
            receiveNum = receiveNum + 1
          end
        end
        for _, v3 in ipairs(v2.RewardList) do
          if v3.reward_status == 0 and curTime >= v3.begin_stamp then
            canReceive = true
            break
          end
        end
      end
      if curTime > v2.VaildTimeStamp then
        if 0 < receiveNum then
          if canReceive then
            status = self.define.subscriptStatus.btn.receive
            break
          end
        elseif v2.IsFired == 0 then
          status = self.define.subscriptStatus.btn.notreceive
        else
          status = self.define.subscriptStatus.btn.subscribe
        end
      elseif receiveNum == 0 then
        status = self.define.subscriptStatus.btn.notreceive
      elseif canReceive then
        status = self.define.subscriptStatus.btn.receive
      else
        status = self.define.subscriptStatus.btn.notreceive
      end
    end
    newStatus[i] = status
  end
  return newStatus
end

function ShopSubscriptionCtrl:GetReceiveRewardStatus()
  local newStatus = {}
  local curTime = AccountManager:getSvrTime()
  local newStatusData = self.model:GetStatusData()
  for i, v1 in ipairs(newStatusData) do
    local newData = {
      status = self.define.subscriptStatus.receiveReward.firstreward,
      receiveNum = 0,
      validPeriod = 0,
      nextReceiveRewardTime = 0
    }
    local lastvalidPeriod = {}
    for _, v2 in pairs(v1) do
      table.insert(lastvalidPeriod, v2.VaildTimeStamp)
      if v2.RewardList then
        for _, v3 in ipairs(v2.RewardList) do
          if v3.reward_status == 0 then
            newData.receiveNum = newData.receiveNum + 1
          end
        end
        local rewardCount = 0
        for _, v in ipairs(v2.RewardList) do
          rewardCount = rewardCount + 1
        end
        for _, v3 in ipairs(v2.RewardList) do
          if rewardCount == 1 then
            newData.nextReceiveRewardTime = v3.end_stamp or 0
          elseif v3.reward_status == 0 then
            newData.nextReceiveRewardTime = v3.begin_stamp or 0
            break
          else
            newData.nextReceiveRewardTime = v3.end_stamp or 0
          end
        end
      end
    end
    if next(v1) then
      newData.validPeriod = self:GetTableMaxVal(lastvalidPeriod)
      if curTime < newData.validPeriod then
        newData.status = self.define.subscriptStatus.receiveReward.showtime
      elseif newData.receiveNum == 0 then
        for _, v2 in pairs(v1) do
          if v2.IsFired == 1 then
            newData.status = self.define.subscriptStatus.receiveReward.discount
          else
            newData.status = self.define.subscriptStatus.receiveReward.showtime
          end
        end
      else
        newData.status = self.define.subscriptStatus.receiveReward.showtime
      end
    end
    newStatus[i] = newData
  end
  return newStatus
end

function ShopSubscriptionCtrl:UpdateSubscribeStatus()
  local tagStatus = self:GetTagStatus()
  self.view:UpdateSubscriptionTagStatus(tagStatus)
  local btnStatus = self:GetBtnStatus()
  self.view:UpdateSubscriptionBtnStatus(btnStatus)
  local rewardStatus = self:GetReceiveRewardStatus()
  self.view:UpdateReceiveRewardStatus(rewardStatus)
  for i = 1, #rewardStatus do
    local isfirst = rewardStatus[i].status == 0 and 1 or 0
    if rewardStatus[i].status == 0 then
      local itemid = self.define.awardItemID[i] or 0
      standReportEvent("22", "SHOP_SUBSCRIBE", "VipGive", "view", {
        standby1 = tagStatus[i],
        standby2 = itemid,
        standby3 = i
      })
    end
    standReportEvent("22", "SHOP_SUBSCRIBE", "Vip", "view", {
      standby1 = tagStatus[i],
      standby2 = isfirst,
      standby3 = i
    })
    standReportEvent("22", "SHOP_SUBSCRIBE", "VipReceive", "view", {
      standby1 = tagStatus[i],
      standby2 = btnStatus[i],
      standby3 = i
    })
  end
end

function ShopSubscriptionCtrl:GetTableMaxVal(tab)
  local max
  for _, value in pairs(tab) do
    if max == nil then
      max = value
    end
    if value > max then
      max = value
    end
  end
  return max
end

function ShopSubscriptionCtrl:GetFirstRewardStatus()
  local newStatus = {}
  local newStatusData = self.model:GetStatusData()
  for i, v1 in ipairs(newStatusData) do
    local status = 0
    for _, v2 in pairs(v1) do
      if v2.IsFirstRewardGot and v2.IsFirstRewardGot == 1 then
        status = 1
        break
      end
    end
    newStatus[i] = status
  end
  return newStatus
end
