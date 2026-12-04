local ShopGiftCtrl = Class("ShopGiftCtrl", ClassList.UIBaseCtrl)

function ShopGiftCtrl:Create(param)
  return ClassList.ShopGiftCtrl.new(param)
end

function ShopGiftCtrl:Init(param)
  self.define.skinTag = {
    [1] = {
      pic = "label_shop_hot",
      nameId = 21671
    },
    [2] = {
      pic = "label_shop_time",
      nameId = 3156
    },
    [3] = {
      pic = "label_shop_new",
      nameId = 30059
    },
    [4] = {
      pic = "label_shop_sale",
      nameId = 9003
    }
  }
  self.define.costType = {
    none = 0,
    coin = 1,
    bean = 2,
    prop = 3
  }
  self.define.propMaxNum = 5
  self.define.flagType = {
    ORDINARY = 1,
    RARE = 2,
    PRECIOUS = 3,
    LEGEND = 4,
    PERPETUAL = 5,
    EXPERIENCE = 6,
    MUST = 7
  }
  self.define.tagCfg = {
    {
      back = "label_information_green",
      text = GetS(41005)
    },
    {
      back = "label_share_download2",
      text = GetS(41006)
    },
    {
      back = "label_share_purple2",
      text = GetS(41007)
    },
    {
      back = "label_information_share",
      text = GetS(41008)
    },
    {
      back = "label_information_purple",
      text = GetS(71047)
    },
    {
      back = "label_information_download",
      text = GetS(71048)
    },
    {
      back = "label_information_red",
      text = GetS(71046)
    }
  }
  self.define.ListView = {
    cellCountOfRow = 2,
    cellWidth = 357.5,
    cellHeight = 97
  }
  self.define.GiftType = {
    NORMAL = 0,
    LOTTERY = 1,
    SEL_GIFT = 2,
    PET_GIFT = 3
  }
  self.define.costName = {
    coin = GetS(74),
    bean = GetS(372)
  }
  self.define.costId = {coin = 10002, bean = 10000}
  self.define.maxLuckyVal = 100
  self.define.giftID = 0
  self.define.adFrame = {
    adPosition = 28,
    animId = 100108,
    effect = {
      stopId = 1038,
      path = "particles/shop_unlock.ent",
      posX = 0,
      posY = 80,
      posZ = 150,
      effectSizeW = 600,
      effectSizeH = 360
    },
    actorScale = 0.95,
    actorViewScale = 0.2,
    sound = "sounds/ui/info/shop_unlock.ogg"
  }
  self.giftAds = nil
  self.define.costStyle = {
    MiniCoin = 1,
    MiniBean = 2,
    DirectBuy = 3
  }
end

function ShopGiftCtrl:OnCloseAdFrame()
  self.view:HideAdFrame()
end

function ShopGiftCtrl:OnPlayAd()
  local adPosition = self.giftAds or 28
  local curWatchADType, id = t_ad_data.getWatchADIDAndType(adPosition)
  self:OnCloseAdFrame()
  if curWatchADType and id then
    statisticsGameEventNew(1301, id, adPosition, "", "", "", GetCurrentCSRoomId())
    AD_StandReportEventShow("0", adPosition, true)
    
    local function adPlayFinish()
      threadpool:wait(0)
      local adPlatform = {platform_id = id}
      local code, result = AccountManager:ad_finish(adPosition, adPlatform)
      g_ASLog("giftAd OnPlayAd code,result = ", code, result)
      local list = {}
      local index = 1
      if result then
        for i, v in ipairs(result) do
          list[index] = {
            id = v[1],
            num = v[2]
          }
          index = index + 1
        end
      end
      g_ASLog("giftAd OnPlayAd code,result = ", code, list)
      if code == 0 then
        SetGameRewardFrameInfo(GetS(3020), list, "")
      end
      statisticsGameEventNew(1302, id, adPosition, "", "", "", "", "", GetCurrentCSRoomId())
      AD_StandReportEventResult("0", adPosition)
      local taskMgr = GetInst("UserTaskTriggerManager")
      taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_WatchAD, adPosition, 1)
    end
    
    local function adPlayFail(resultCode)
      AD_StandReportEventResult("0", adPosition, true, resultCode)
    end
    
    t_ad_data.curADCallBack = adPlayFinish
    t_ad_data.curADFailedCallBack = adPlayFail
    local isSuccess = Advertisement:request(curWatchADType, id, adPosition)
    AD_StandReportEventActive("0", adPosition)
    print("OnPlayAd isSuccess = ", isSuccess)
  end
end

function ShopGiftCtrl:Refresh()
  standReportEvent("22", "SHOP_PREFERENCE_GIFTPACK", "-", "view")
  GetInst("ShopService"):ReqShopGiftLimitPurcharseStatus()
  if not self:CheckLimitInfoTime() then
    GetInst("ShopService"):ReqUserLuckyVal(function()
      self:Refresh()
    end)
    return
  end
  self.model:LoadGiftDataList()
  if #self.model:GetGiftDataList() > 0 then
    GetInst("ShopService"):ReqGiftConfig(function(data)
      if self and self.UpdateGiftConfig then
        self:UpdateGiftConfig(data)
      end
    end)
  end
  HideMiniLobbyGiftRedTag()
  local redPointCount = GetInst("ShopConfig"):GetCfgByKey("redPointCount") or 1
  if 0 < redPointCount then
    setkv("shop_gift_redpoint_time", os.time())
    setkv("shop_gift_redpoint_count", redPointCount)
    GetInst("ShopConfig"):SetCfgByKey("redPointCount", 0)
  end
  self.define.isRefresh = true
  MiniLog("ShopgiftCtrl GIE_PAY_RESULT register")
  self:RegisterEvent("GIE_PAY_RESULT")
  self:AddGameEvent()
end

function ShopGiftCtrl:Reset()
  MiniLog("ShopGiftCtrlExt Reset")
  self:UnRegisterEvent("GIE_PAY_RESULT")
  self:RemoveGameEvent()
end

function ShopGiftCtrl:RemoveGameEvent()
  if self.PayResultCallback then
    UnsubscribeGameEvent(nil, GameEventType.PayResult, self.payResultCallback)
  end
end

function ShopGiftCtrl:AddGameEvent()
  self.payResultCallback = SubscribeGameEvent(nil, GameEventType.PayResult, function(context)
    NewEventBridgeOldEvent(GameEventType.PayResult, context)
    arg1 = GameEventType.PayResult
    threadpool:work(function()
      self:HandleEvent()
    end)
  end)
end

function ShopGiftCtrl:HandleEvent()
  DebugRechargePrint("testGooglePay ShopGiftCtrlExt HandleEvent")
  if arg1 == "GIE_PAY_RESULT" then
    local eventD = GameEventQue:getCurEvent()
    local result = eventD.body.paydata.result
    local productId = eventD.body.paydata.productId
    local signature = eventD.body.paydata.tradeId
    local apiId = GetClientInfo():GetAppId()
    DebugRechargePrint("testGooglePay payResult param  eventD = ", eventD)
    DebugRechargePrint("testGooglePay payResult param  result = ", result)
    DebugRechargePrint("testGooglePay payResult param  productId = ", productId)
    DebugRechargePrint("testGooglePay payResult param  signature = ", signature)
    DebugRechargePrint("testGooglePay payResult param  apiId = ", apiId)
    HideNoTransparentLoadLoop()
    local MessageBoxFrame = getglobal("MessageBoxFrame")
    WaitShowPayMessageBox = 0
    if MessageBoxFrame:IsShown() and (MessageBoxFrame:GetClientString() == "\229\133\133\229\128\188\229\174\162\230\136\183\231\171\175\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131" or MessageBoxFrame:GetClientString() == "\229\186\148\231\148\168\229\174\157\230\148\175\228\187\152\230\148\182\228\184\141\229\136\176\229\155\158\232\176\131") then
      MessageBoxFrame:Hide()
    end
    if result == 0 or result == 2 or result == 3 or result == 4 then
      if result == 2 then
        ShowGameTips(GetS(727), 3)
      elseif result == 3 then
        ShowGameTips(GetS(6569), 3)
      elseif result == 4 then
        ShowGameTips(GetS(6568), 3)
      end
      AccountManager:getAccountData():notifyServerClearCharge()
      if self.chargefailCallBack then
        self.chargefailCallBack()
        self.chargefailCallBack = nil
      end
    elseif result == 1 then
      local function onSendProdResult(ret_data)
        print("ShopGiftCtrlExt NotifyGiftServerCharge ret_data = ", ret_data)
        
        if self and self.BuyGiftSucc then
          self:BuyGiftSucc(ret_data)
        end
        local isLimitPurcharse = ret_data.limitation
        if isLimitPurcharse then
          GetInst("ShopService"):UpdateLimigGiftIds(ret_data.gift_id)
        end
      end
      
      NotifyGiftServerCharge(payProductId, onSendProdResult)
    elseif result == 5 then
      DebugRechargePrint("GIE_PAY_RESULT gift GoogleOrderQuery finish, No unconsume")
    end
  end
end

function ShopGiftCtrl:Show()
  if not self.define.isRefresh then
    self.model:ManageGiftData(function()
      if self and self.InitGiftView then
        self:InitGiftView()
      end
    end)
  else
    self.define.isRefresh = false
  end
  statisticsInGameToStr(42081, -1, get_userset_lang())
end

function ShopGiftCtrl:InitGiftView()
  local num = #self.model:GetGiftDataList()
  if num == 0 then
    self.view:ShowGiftNullView()
  else
    self.view:HideGiftNullView()
    self.view:UpdateGiftListView()
  end
end

function ShopGiftCtrl:UpdateGiftConfig(data)
  if not data then
    return
  end
  self.model:ManageGiftData(function()
    if self and self.InitGiftView then
      self:InitGiftView()
    end
  end)
end

function ShopGiftCtrl:LimitBuyHandle(giftID)
  local data = self.model:GetGiftDataByID(giftID)
  if not data then
    return
  end
  local typeLimitInfo = GetInst("ShopDataManager"):GetUserLotteryGiftLimit(data.limittime)
  data.limitUsed = typeLimitInfo.buy_list and typeLimitInfo.buy_list[data.giftitem_id].times or 0
  if data.limittime and data.limittime > 0 then
    if data.limitUsed >= data.limit then
      if self and self.UpdateGiftConfig then
        self:UpdateGiftConfig(data)
      end
      if data.limitshow == 0 then
        local index = self.model:GetGiftKeyByID(giftID)
        if 0 < index then
          self.model:RemoveGiftByIndex(index)
        end
      end
    end
    self:InitGiftView()
  end
end

function ShopGiftCtrl:BuyGiftSucc(data)
  if not data then
    return
  end
  local giftID = data.gift_id or -1
  if giftID == -1 then
    return -1
  end
  self:OnShopGiftBuyGiftFrameCloseBtnClicked()
  
  local function onConfirmBtnClick()
    if data.sourcedata and data.sourcedata.ads and not GetClientInfo():isPC() then
      self.giftAds = data.sourcedata.ads
      self.view:ShowAdFrame(data.sourcedata.ads)
    else
      print("onConfirmBtnClick not found ads param or PC = ", GetClientInfo():isPC())
    end
    self.model:ManageGiftData(function()
      if self and self.InitGiftView then
        self:InitGiftView()
      end
    end)
  end
  
  local param = {
    isShow = true,
    awardData = data.items,
    callFunc = onConfirmBtnClick
  }
  GetInst("UIManager"):Open("ShopLotteryGift", param)
  if data.sourcedata and data.sourcedata.giftitem_id and CheckActivityTriggerConfigEventContent(2009, data.sourcedata.giftitem_id) then
    ActivityTriggerReportEvent(2009, 1, data.sourcedata.giftitem_id)
  end
  self:LimitBuyHandle(giftID)
end

function ShopGiftCtrl:OnShopGiftBuyGiftFrameCloseBtnClicked()
  self.view:ShowBuyGiftFrame(false)
  self.model:SetBuyGiftIndex(0)
  self.define.giftID = 0
end

function ShopGiftCtrl:OnShopGiftOwnedBtnClicked()
  local index = this:GetParentFrame():GetClientID() + 1
  local data = self.model:GetGiftDataByIndex(index)
  if not data then
    return
  end
  self:ShowBuyGiftFrameByID(data.ID)
end

function ShopGiftCtrl:GetGiftItemString(data)
  local itemStr = ""
  local MAX_ITEM_NUM = 5
  if data.propData then
    for index = 1, MAX_ITEM_NUM do
      if data.propData[index] then
        itemStr = itemStr .. string.format("%d_%d", data.propData[index].id, data.propData[index].count)
        if data.propData[index + 1] then
          itemStr = itemStr .. ","
        end
      end
    end
  end
  return itemStr
end

function ShopGiftCtrl:BuyLotteryGift(data)
  if AccountManager.is_iteminfo_full and AccountManager:is_iteminfo_full() then
    StashIsFullTips()
    return
  end
  local buyNum = self.view:getSlideNum()
  
  local function succ_callback(ret_data)
    GetInst("ShopDataManager"):UpdateUserLotteryGiftLimit(data.limittime, data.giftitem_id, buyNum)
    if self and self.BuyGiftSucc then
      standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT", "Buy", "purchase_succeed", {
        standby1 = data.giftitem_id,
        standby2 = self.view and self.view:GetLotteryGiftExtraNum() or 0
      })
      ret_data.sourcedata = data
      self:BuyGiftSucc(ret_data)
    end
  end
  
  local function fail_callback()
    standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT", "Buy", "purchase_failed", {
      standby1 = data.giftitem_id,
      standby2 = self.view and self.view:GetLotteryGiftExtraNum() or 0
    })
  end
  
  local kickItems = ""
  if data.ownedItems then
    kickItems = table.concat(data.ownedItems, ",")
  end
  GetInst("ShopService"):ReqShopGifBuyGift(data.giftitem_id, buyNum, succ_callback, fail_callback, kickItems)
end

function ShopGiftCtrl:BuyFailReportEvent(data)
  if data.GiftType == self.define.GiftType.PET_GIFT then
    standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT", "Buy", "purchase_failed", {
      standby1 = data.ID,
      standby2 = self.view and self.view:GetLotteryGiftExtraNum() or 0
    })
    return
  end
  if data.GiftType == self.define.GiftType.LOTTERY then
    standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT", "Buy", "purchase_failed", {
      standby1 = data.ID,
      standby2 = self.view and self.view:GetLotteryGiftExtraNum() or 0
    })
    return
  end
  if data.GiftType == self.define.GiftType.NORMAL then
    standReportEvent("22", "SHOP_PREFERENCE_ORDINARYBUY", "BuyNow", "purchase_failed", {
      standby1 = data.ID,
      standby2 = self:GetGiftItemString(data)
    })
    return
  end
  if data.GiftType == self.define.GiftType.SEL_GIFT then
    local itemId = self.view:GetSelGiftItemProp().propId
    local buyNum = self.view:GetSliderRealNum()
    standReportEvent("22", "SHOP_PREFERENCE_OPTIONALGIFT", "BuyNow", "purchase_failed", {
      standby1 = data.ID,
      standby2 = itemId,
      standby3 = buyNum
    })
    return
  end
end

function ShopGiftCtrl:OnBuyGiftFrameBuyBtnClicked(cost)
  local index = self.model:GetBuyGiftIndex()
  local data = self.model:GetGiftDataByIndex(index)
  if not data then
    return
  end
  local buyCount = self.view:getSlideNum()
  local singlePrice = data.price
  if data.disCountPrice then
    singlePrice = data.disCountPrice
  end
  local needNum = cost or singlePrice * buyCount
  local hasNum = 0
  local costName = ""
  local costId = 0
  if data.pricetype == self.define.costType.coin then
    hasNum = AccountManager:getAccountData():getMiniCoin()
    costName = self.define.costName.coin
    costId = self.define.costId.coin
  elseif data.pricetype == self.define.costType.bean then
    local state = CheckMiniBean(needNum)
    if state == 0 then
      ShowGameTips(GetS(4775), 3)
      self:OnShopGiftBuyGiftFrameCloseBtnClicked()
      getglobal("BeanConvertFrame"):Show()
      return
    end
    hasNum = AccountManager:getAccountData():getMiniBean()
    costName = self.define.costName.bean
    costId = self.define.costId.bean
  elseif data.pricetype == self.define.costStyle.DirectBuy then
    self:onDirectBuyGift(data)
    return
  end
  if needNum <= hasNum then
    if GetClientInfo() and GetClientInfo():getNetworkState() == 0 then
      ShowGameTips(GetS(9287))
      return
    end
    self:BuyLotteryGift(data)
  else
    if data.pricetype == self.define.costType.coin then
      local lackNum = needNum - hasNum
      local cost, buyNum = GetPayRealCost(lackNum)
      local text = GetS(453, cost, buyNum)
      
      local function invokeRecharge(btnName, cost)
        NotEnoughMiniCoinCharge(btnName, cost)
        local apiId = GetClientInfo():getApiId()
        if apiId ~= 999 and btnName == "right" and GetClientInfo():isPC() then
          self:OnShopGiftBuyGiftFrameCloseBtnClicked()
        end
      end
      
      StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, invokeRecharge, cost)
    elseif data.pricetype == self.define.costType.bean then
      ShowGameTips(GetS(4775), 3)
      self:OnShopGiftBuyGiftFrameCloseBtnClicked()
      getglobal("BeanConvertFrame"):Show()
    end
    self:BuyFailReportEvent(data)
  end
end

function ShopGiftCtrl:Hide()
  self.define.isRefresh = false
end

function ShopGiftCtrl:onDirectBuyGift(data)
  ShowNoTransparentLoadLoop()
  print("ShopGiftCtrl_onDirectBuyGift data = ", data)
  if GetClientInfo() and GetClientInfo():getNetworkState() == 0 then
    ShowGameTips(GetS(9287))
    return
  end
  local apiId = GetClientInfo():GetAppId()
  local payType = 0
  local amount = data.price / 100
  local payItemName = data.giftname
  local tradeId = 15
  local itemId = 0
  local realId = data.realid
  local giftId = data.giftid
  if SdkManager:hasTPPay() then
    if apiId == 1 or IsMiniCps(apiId) or apiId == 310 then
      SetPayInfo(payItemName, amount, tradeId, 1)
      getglobal("ChoosePayTypeFrame"):Show()
      return
    end
    payType = 1
  elseif apiId ~= 4 and apiId ~= 5 and apiId ~= 6 and not IsIosPlatform() then
    if GetClientInfo():getImsi() == 0 then
      ShowGameTips(GetS(967), 3)
      return
    elseif GetClientInfo():getImsi() == 1 then
      ShowGameTips(GetS(885), 3)
      return
    end
  end
  if apiId == 126 then
    AccountManager:data_update()
    local default = "2983030041"
    local qid = GetClientInfo():getEnterParam("uid")
    qid = qid or default
    local sign = gFunc_getmd5(itemId .. amount .. qid)
    local exts = {
      amount = amount,
      item_id = itemId,
      sign = sign
    }
    local _, json = pcall(JSON.encode, JSON, exts)
    local encode_exts = ns_http.func.base64_encode(json)
    local url = ClientUrl:GetUrlString("HttpPayOrder360", "gkey=mnsj&skey=S1") .. "&exts=" .. encode_exts
    GetClientInfo():go360PayUrl(url)
    self:ReqNewBattlePassRechargeStatus()
    return
  elseif apiId == 122 then
    AccountManager:data_update()
    http_openBrowserUrl(ClientUrl:GetUrlString("HttpPayOrder7k7k", "s=1&uid=") .. GetClientInfo():getEnterParam("userid") .. "&item_pay=" .. amount .. "&item_id=" .. itemId .. "&goodsName=" .. payItemName)
    self:ReqNewBattlePassRechargeStatus()
    return
  elseif apiId == 102 then
    AccountManager:data_update()
    GetClientInfo():SendProductPayInfoToWeGameSDK(tradeId, payItemName, amount)
    local orderstring = GetClientInfo():getEnterParam("order_new")
    ShowLoadingIndicator()
    if orderstring ~= "" then
      AccountManager:wegame_order_new(orderstring)
      for i = 1, 15 do
        if GetClientInfo():WeGamePayWindowShow() then
          while true do
            if GetClientInfo():WeGamePayWindowShow() == false then
              HideLoadingIndicator()
              return
            end
            threadpool:wait(0.1)
          end
        end
        threadpool:wait(1)
      end
      HideLoadingIndicator()
    else
      ShowGameTips("orderstring is nil", 3)
    end
    HideLoadingIndicator()
    return
  elseif apiId == 402 then
    AccountManager:data_update()
    GetClientInfo():SendProductPayInfoToSteam(tradeId, payItemName, amount)
    local orderstring = GetClientInfo():getEnterParam("steam_order_new")
    ShowLoadingIndicator()
    if orderstring ~= "" then
      if AccountManager:steam_order_new(orderstring) then
        for i = 1, 15 do
          if GetClientInfo():SteamTranWindowClose() == true then
            HideLoadingIndicator()
            return
          end
          threadpool:wait(1)
        end
        ShowGameTips(GetS(724), 3)
      else
        ShowGameTips(GetS(727), 3)
      end
    else
      ShowGameTips("orderstring is nil", 3)
    end
    HideLoadingIndicator()
    return
  end
  if CheckIsGoogleBilling40Enable and CheckIsGoogleBilling40Enable() and GoogleNewPay then
    ShopInterface_miniCoinBuying = true
    ShopInterface_googlePayParam = {
      name = payItemName,
      money = amount,
      tradeid = tradeId,
      payType = payType,
      isBuyingGift = true,
      realId = realId,
      giftId = giftId
    }
    MiniLog("Buy Gift try GoogleNewPay", ShopInterface_miniCoinBuying, name, money, tradeid, payType, realId, giftId)
    GoogleNewPay(tradeId)
    return
  elseif not CheckChannelPayOrder() then
    ShopInterface_PayParam = {
      name = name,
      money = amount,
      tradeid = tradeid,
      payType = payType
    }
    return
  end
end

function ShopGiftCtrl:OnBuySelGiftFrameBuyBtnClicked()
  local index = self.model:GetBuyGiftIndex()
  local data = self.model:GetGiftDataByIndex(index)
  local cost = self.view:GetSelGiftItemProp().cost
  local buyNum = self.view:GetSliderRealNum()
  self:OnBuyGiftFrameBuyBtnClicked(cost * buyNum)
  standReportEvent("22", "SHOP_PREFERENCE_OPTIONALGIFT", "BuyNow", "click", {
    standby1 = data.ID,
    standby2 = data.propData[1].id,
    standby3 = buyNum
  })
end

function ShopGiftCtrl:RefreshItem(item, param)
  if item and param then
    self.view:UpdateItem(item, param)
  end
end

function ShopGiftCtrl:UpdateCellInfo(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", "ShopGiftTableViewItem" .. uiidx, "ShopGiftItemTemplate", "ShopGiftTableView")
  else
    cell:Show()
  end
  local index = idx + 1
  local data = self.model:GetGiftDataByIndex(index)
  self:RefreshItem(cell, {data = data, index = index})
  standReportEvent("22", "SHOP_PREFERENCE_GIFTPACK", "GiftButton", "view", {
    slot = idx + 1,
    standby1 = data.ID,
    standby2 = data.GiftType
  })
  return cell
end

function ShopGiftCtrl:ShowBuyGiftFrameByID(gid)
  if not gid or not tonumber(gid) then
    return
  end
  local giftID = tonumber(gid)
  local index = self.model:GetGiftKeyByID(giftID)
  local data = self.model:GetGiftDataByID(giftID)
  if index == 0 or not data then
    return
  end
  if self:GetGiftIsSoldOut(data) then
    return
  end
  statisticsInGameToStr(42082, -1, get_userset_lang(), data.ID)
  self.define.giftID = giftID
  self.model:SetBuyGiftIndex(index)
  self.view:ShowBuyGiftFrame(true, data)
end

function ShopGiftCtrl:GetGiftIsSoldOut(param)
  if param.limittime and param.limittime > 0 then
    if param.limitUsed < param.limit then
      return false
    else
      return true
    end
  end
  return false
end

function ShopGiftCtrl:GetCellCount()
  return #self.model:GetGiftDataList()
end

function ShopGiftCtrl:GetCellSize(idx)
  local w, h = 260, 350
  local column = idx % 4
  local offset_x = column * w + 18
  local offset_y = 8
  return offset_x, offset_y, w, h
end

function ShopGiftCtrl:OnGiftItemClicked(cell)
  if not cell then
    return
  end
  local index = cell:GetClientID() + 1
  local data = self.model:GetGiftDataByIndex(index)
  if data.isOwnedAllGrops then
    return
  end
  if not self.model:GetGiftBuyEnabled(data) then
    return
  end
  standReportEvent("22", "SHOP_PREFERENCE_GIFTPACK", "GiftButton", "click", {
    slot = index,
    extra_id = data.giftid,
    standby1 = data.giftid,
    extra_id_type = data.pricetype
  })
  if data and data.limitStatus and data.limitStatus > 0 and data.buyTime >= data.limitCount then
    return
  end
  statisticsInGameToStr(42082, -1, get_userset_lang(), data.giftid)
  self.model:UpdateGiftData(data)
  self.model:SetBuyGiftIndex(index)
  self.view:ShowBuyGiftFrame(true, data)
end

function ShopGiftCtrl:RecycleCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end

function ShopGiftCtrl:OnBuyLotteryGiftFramePresentBtnClicked()
  repeat
    local giftData = self.model:GetGiftDataByIndex(self.model:GetBuyGiftIndex())
    if giftData then
      standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT", "GiftToFriend", "click", {
        standby1 = giftData.ID
      })
      if not (GetInst("HomeLandDataManager"):GetMasterHomeLevel() >= (giftData.Homelevel or 0)) then
      end
      GetInst("UIManager"):Open("ShopFriendGift", {
        fromType = "PrizeGift",
        buyNum = self.view:getSlideNum()
      })
      do
        local sfgCtrl = GetInst("UIManager"):GetCtrl("ShopFriendGift")
        sfgCtrl.model:SetGiftType(g_enum_comm.FriendGiftType.LOTTERT_GIFT)
        local data = {
          ID = giftData.Beitem,
          giftID = giftData.ID,
          COST = giftData.price,
          num = self.view:getSlideNum()
        }
        sfgCtrl.model:SetGiftData(data)
        sfgCtrl.model:SetFrameType(sfgCtrl.define.FrameType.BESTOWAL)
        sfgCtrl:Refresh()
      end
      do break end -- pseudo-goto
      ShowGameTipsWithoutFilter("\229\174\182\229\155\173" .. (giftData.Homelevel or 0) .. "\231\186\167\228\187\165\228\184\138\230\137\141\229\143\175\228\187\165\232\191\155\232\161\140\232\181\160\233\128\129")
      this:Disable(true)
    end
  until true
end

function ShopGiftCtrl:OnBuyLotteryGiftFrameBuyBtnClicked()
  if GiftShopDynamicCtrl:IsUse() then
    LotteryGiftDynamicCtrl:BuyGift()
  else
    self:OnBuyGiftFrameBuyBtnClicked()
  end
end

function ShopGiftCtrl:OnBuyGiftFrameAddBtnClicked()
  if not GiftShopDynamicCtrl:IsUse() then
    self.view:updateSlideNum(self.view:getSlideNum() + 1)
  else
    local value = LotteryGiftDynamicView:getSlideNum()
    LotteryGiftDynamicView:updateSlideNum(value + 1)
  end
end

function ShopGiftCtrl:OnBuyGiftFrameSubBtnClicked()
  if not GiftShopDynamicCtrl:IsUse() then
    self.view:updateSlideNum(self.view:getSlideNum() - 1)
  else
    local value = LotteryGiftDynamicView:getSlideNum()
    LotteryGiftDynamicView:updateSlideNum(value - 1)
  end
end

function ShopGiftCtrl:UpdatePrizeCellInfo(tableview, idx)
  local index = self.model:GetBuyGiftIndex()
  local giftData = self.model:GetGiftDataByIndex(index)
  return self.view:updatePrizeCell(tableview, idx, giftData.propData[idx + 1])
end

function ShopGiftCtrl:GetPrizeCellNum(tableview)
  local index = self.model:GetBuyGiftIndex()
  local giftData = self.model:GetGiftDataByIndex(index)
  if giftData and giftData.propData then
    return #giftData.propData
  else
    return 0
  end
end

function ShopGiftCtrl:GetPrizeCellSize(tableview, idx)
  return idx * 182 + (idx + 0.5) * 20, 0, 182, 182
end

function ShopGiftCtrl:OnPrizeCellOnClicked(tableview, cell)
  self:OnLotteryListViewClicked()
end

function ShopGiftCtrl:RecyclePrizeCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end

function ShopGiftCtrl:scrollToIndex(index)
end

function ShopGiftCtrl:ShopGiftLotteryGiftNumBarClicked()
  if GiftShopDynamicCtrl:IsUse() then
    local value = LotteryGiftDynamicView:getSlideNum()
    value = value < 1 and 1 or value
    LotteryGiftDynamicView:updateSlideNum(value)
  else
    local value = self.view:getSlideNum()
    value = value < 1 and 1 or value
    self.view:updateSlideNum(value)
  end
end

function ShopGiftCtrl:hideGiftFrame()
  self.view:ShowBuyGiftFrame(false)
end

function ShopGiftCtrl:UpdateSelGiftCell(tableview, idx)
  local index = self.model:GetBuyGiftIndex()
  local giftData = self.model:GetGiftDataByIndex(index)
  local propData = giftData.propData[idx + 1]
  local itemOwnNum = AccountManager:getAccountData():getAccountItemNum(propData.id)
  local standby2Str = self:GetUnSelGiftString(giftData, propData.id)
  standReportEvent("22", "SHOP_PREFERENCE_OPTIONALGIFT", "Choice", "view", {
    slot = idx + 1,
    standby1 = string.format("%d_%d", propData.propId, itemOwnNum),
    standby2 = standby2Str,
    standby3 = giftData.ID
  })
  return self.view:UpdateSelGiftCell(tableview, idx, propData)
end

function ShopGiftCtrl:GetSelGiftCellCount()
  return self:GetPrizeCellNum(nil)
end

function ShopGiftCtrl:GetSelGiftCellSize(tableView, index)
  local def = self.define.ListView
  local column = math.mod(index, def.cellCountOfRow)
  return column * def.cellWidth, 16, def.cellWidth, def.cellHeight
end

function ShopGiftCtrl:OnSelBuyGiftFrameAddBtnClicked()
  local giftIdx = self.model:GetBuyGiftIndex()
  local giftData = self.model:GetGiftDataByIndex(giftIdx)
  local itemProp = self.view:GetSelGiftItemProp()
  standReportEvent("22", "SHOP_PREFERENCE_OPTIONALGIFT", "NumberRightButton", "click", {
    standby1 = itemProp.propId
  })
  self.view:UpdateSelGiftSliderNum(self.view:GetSelGiftSlideNum() + 1, giftData)
end

function ShopGiftCtrl:OnSelBuyGiftFrameSubBtnClicked()
  local giftIdx = self.model:GetBuyGiftIndex()
  local giftData = self.model:GetGiftDataByIndex(giftIdx)
  local itemProp = self.view:GetSelGiftItemProp()
  standReportEvent("22", "SHOP_PREFERENCE_OPTIONALGIFT", "NumberLeftButton", "click", {
    standby1 = itemProp.propId
  })
  self.view:UpdateSelGiftSliderNum(self.view:GetSelGiftSlideNum() - 1, giftData)
end

function ShopGiftCtrl:ShopSelGiftNumBarClicked()
  local giftIdx = self.model:GetBuyGiftIndex()
  local giftData = self.model:GetGiftDataByIndex(giftIdx)
  self.view:UpdateSelGiftSliderNum(self.view:GetSelGiftSlideNum(), giftData)
end

function ShopGiftCtrl:ShopSelGiftListItemBtnClicked()
  local index = this:GetClientID()
  self:SelectGiftItemByIndex(index + 1)
end

function ShopGiftCtrl:SelectGiftItemByIndex(itemIdx)
  print("ShopGiftCtrl:SelectGiftItemByIndex" .. itemIdx)
  local giftIdx = self.model:GetBuyGiftIndex()
  local giftData = self.model:GetGiftDataByIndex(giftIdx)
  if giftData.propData and #giftData.propData > 0 then
    self.view:SelectGiftItem(giftData, itemIdx)
  end
end

function ShopGiftCtrl:GetUnSelGiftString(data, propId)
  local itemStr = ""
  local MAX_ITEM_NUM = 5
  if data.propData then
    for index = 1, MAX_ITEM_NUM do
      if data.propData[index] and propId ~= data.propData[index].id then
        itemStr = itemStr .. string.format("%d_%d", data.propData[index].id, AccountManager:getAccountData():getAccountItemNum(data.propData[index].id))
        if data.propData[index + 1] then
          itemStr = itemStr .. ","
        end
      end
    end
  end
  return itemStr ~= "" and itemStr or "0"
end

function ShopGiftCtrl:OnSelGiftItemClicked(cell)
  if not cell then
    return
  end
  local index = cell:GetClientID() + 1
  self:SelectGiftItemByIndex(index)
  local index = self.model:GetBuyGiftIndex()
  local data = self.model:GetGiftDataByIndex(index)
  local itemProp = self.view:GetSelGiftItemProp()
  local itemOwnNum = AccountManager:getAccountData():getAccountItemNum(itemProp.propId)
  local standby2Str = self:GetUnSelGiftString(data, itemProp.propId)
  standReportEvent("22", "SHOP_PREFERENCE_OPTIONALGIFT", "Choice", "click", {
    slot = index,
    standby1 = string.format("%d_%d", itemProp.propId, itemOwnNum),
    standby2 = standby2Str,
    standby3 = data.ID
  })
end

function ShopGiftCtrl:OnSelBuyGiftFrameMaxBtnClicked()
  local index = self.model:GetBuyGiftIndex()
  local data = self.model:GetGiftDataByIndex(index)
  local itemProp = self.view:GetSelGiftItemProp()
  local hasNum = 0
  if data.costType == self.define.costType.coin then
    hasNum = AccountManager:getAccountData():getMiniCoin()
  elseif data.costType == self.define.costType.bean then
    hasNum = AccountManager:getAccountData():getMiniBean()
  elseif data.costType == self.define.costType.prop then
    local itemDef = ItemDefCsv:get(data.itemID)
    hasNum = AccountManager:getAccountData():getAccountItemNum(data.itemID)
  end
  local max = math.floor(hasNum / itemProp.cost)
  if max > itemProp.max then
    max = itemProp.max
  end
  standReportEvent("22", "SHOP_PREFERENCE_OPTIONALGIFT", "Max", "click", {
    standby1 = itemProp.propId,
    standby2 = max
  })
  local maxSliderNum = math.floor(max / itemProp.min)
  self.view:MaxSelGiftSlideNum(data, maxSliderNum)
end

function ShopGiftCtrl:OnLotteryListViewClicked()
  local index = self.model:GetBuyGiftIndex()
  local giftData = self.model:GetGiftDataByIndex(index)
  local str_items = self:GetGiftItemString(giftData)
  standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT", "Drag", "click", {standby1 = str_items})
end

function ShopGiftCtrl:shopLotteryGiftLuckValTipsOnClicked()
  self.view:showShopLotteryGiftLuckValTips()
end

function ShopGiftCtrl:shopLotteryGiftTipAreaOnClicked()
  self.view:hideShopLotteryGiftLuckValTips()
end

function ShopGiftCtrl:CheckLimitInfoTime()
  local zeroTime = GetInst("TimerUtil"):GetZeroTime()
  local svrTime = {}
  for i = 1, 3 do
    local typeLimitInfo = GetInst("ShopDataManager"):GetUserLotteryGiftLimit(i)
    svrTime[i] = GetInst("TimerUtil"):GetZeroTime()
  end
  local enable = zeroTime.day == svrTime[1].day
  enable = enable and zeroTime.week == svrTime[2].week
  enable = enable and zeroTime.month == svrTime[3].month
  return enable
end
