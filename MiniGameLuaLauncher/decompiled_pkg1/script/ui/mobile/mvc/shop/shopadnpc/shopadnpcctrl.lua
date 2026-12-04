local ShopAdNpcCtrl = Class("ShopAdNpcCtrl", ClassList.UIBaseCtrl)

function ShopAdNpcCtrl:Create(param)
  return ClassList.ShopAdNpcCtrl.new(param)
end

function ShopAdNpcCtrl:Init(param)
  self.define.btnConfig = {
    [1] = {
      tabId = 1,
      nameTxt = GetS(191),
      reportCID = "ADVERTISERS_NEW_RECOMMEND"
    },
    [2] = {
      tabId = 2,
      nameTxt = GetS(3013),
      reportCID = "ADVERTISERS_NEW_EQUIPMENT"
    },
    [3] = {
      tabId = 3,
      nameTxt = GetS(21220),
      reportCID = "ADVERTISERS_NEW_MATERIAL"
    },
    [4] = {
      tabId = 4,
      nameTxt = GetS(3757),
      reportCID = "ADVERTISERS_NEW_FOOD"
    },
    [5] = {
      tabId = 5,
      nameTxt = GetS(3129)
    },
    [6] = {
      tabId = 6,
      nameTxt = GetS(86007),
      reportCID = "ADVERTISERS_NEW_ACTIVITYSHOP"
    }
  }
  self.define.ProgressReward = {
    Bar_Height = 348,
    Cell_Width = 52,
    Space_Width = 34
  }
  self.define.ConstConfig = {
    GoodCell_Rows = 4,
    GoodCell_Cols = 2,
    GoodCell_Width = 140,
    GoodCell_Height = 183,
    GoodCell_TemplateName = "GoodItemTemplate",
    GoodList_Width = 606,
    GoodList_Height = 388,
    GoodList_Name = "ShopAdNpcGoodList"
  }
  self.define.PriceType = {
    [0] = {itemId = 10000, icon = "icon_bean"},
    [1] = {itemId = 10009, icon = "icon10009"},
    [2] = {itemId = 10002, icon = "icon_coin"},
    [3] = {
      itemId = 14001,
      icon = "icon_xingxing"
    },
    [4] = {
      itemId = 11904,
      icon = "items/icon11904.png"
    }
  }
  self.define.RewardBtnStatus = {
    NotReach = 0,
    CanReceive = 1,
    Received = 2
  }
  self.define.reportEvent = {
    ADVERTISERS_NEW_TOP = {
      "-",
      "RefreshButton",
      "Close"
    },
    ADVERTISERS_NEW_LEFT_TAB = {
      "-",
      "Recommend",
      "Equipment",
      "Material",
      "Food",
      "StoreHouse"
    },
    ADVERTISERS_NEW_RIGHT_PROGRESS = {"Question"},
    ADVERTISERS_NEW_RECOMMEND = {"-"},
    ADVERTISERS_NEW_ACTIVITYSHOP = {"-"}
  }
end

function ShopAdNpcCtrl:Start()
end

function ShopAdNpcCtrl:Refresh()
  local selectId = self.model:IsCelebrationOpen() and 6 or 1
  self.model:SetCurSelectTabId(selectId)
  self:GetServeData()
  self:ReportViewEvent()
  self:AutoRefreshGoodTimerCtrl()
  self.view:ResetTabGroup(self.model:IsCelebrationOpen())
  self.view:ResetUI()
  self.view:UpdateTabBtnUI(selectId)
  self.view:UpdateListView()
  self.view:RefreshActivityIconNum()
end

function ShopAdNpcCtrl:Reset()
  self:StopAutoRefreshTimer()
  self.model:ResetData()
end

function ShopAdNpcCtrl:ReportViewEvent()
  for key, value in pairs(self.define.reportEvent) do
    for i = 1, #value do
      standReportEvent(407, key, value[i], "view")
    end
  end
end

function ShopAdNpcCtrl:CloseBtn_OnClick(isClicked)
  if isClicked then
    standReportEvent(407, "ADVERTISERS_NEW_TOP", "Close", "click")
  end
  HideMTipsInfo()
  ShowLoadLoopFrame(false)
  GetInst("UIManager"):Close(self.define.uiName)
end

function ShopAdNpcCtrl:TabBtn_OnClick()
  local cID = "ADVERTISERS_NEW_LEFT_TAB"
  local reportEvent = self.define.reportEvent[cID]
  local id = this:GetClientID()
  local lastTabId = self.model:GetCurSelectTabId()
  if lastTabId ~= id then
    self.view:UpdateTabBtnUI(id, lastTabId)
    self.model:SetCurSelectTabId(id)
    if id == self.define.btnConfig[5].tabId then
      standReportEvent(407, cID, reportEvent[id + 1], "click")
      local shoptabDta = GetInst("ShopDataManager"):getTabData()
      ShopJumpTabView(shoptabDta.warehouse, 10)
    else
      standReportEvent(407, cID, reportEvent[id + 1], "click")
      local reportCID = self.define.btnConfig[id].reportCID
      standReportEvent(407, reportCID, "-", "view")
      self.model:SetReportPropButtonState(true)
      self.view:UpdateListView()
    end
  end
end

function ShopAdNpcCtrl:HelpBtn_OnClick()
  standReportEvent(407, "ADVERTISERS_NEW_RIGHT_PROGRESS", "Question", "click")
  local tipFrame, tipBkg, content = self.view:GetTipFrameUI()
  if tipFrame:IsShown() then
    tipFrame:Hide()
  else
    tipFrame:Show()
    content:SetText(GetS(70585))
    tipBkg:SetPoint("right", this:GetName(), "left", -10, 0)
  end
end

function ShopAdNpcCtrl:HideTipFrame()
  local tipFrame, tipBkg, content = self.view:GetTipFrameUI()
  tipFrame:Hide()
end

function ShopAdNpcCtrl:Activity_HelpBtn_OnClick()
  local tipFrame = self.view:GetActivityTipFrameUI()
  if tipFrame:IsShown() then
    tipFrame:Hide()
  else
    tipFrame:Show()
  end
end

function ShopAdNpcCtrl:HideActivityTipFrame()
  local tipFrame = self.view:GetActivityTipFrameUI()
  tipFrame:Hide()
end

function ShopAdNpcCtrl:AutoRefreshGoodTimerCtrl()
  local HOUR24 = 86400
  local HOUR = 3600
  local now = getServerTime()
  local lastRefreshTime = getkv("AdNpc_GoodsID_RefreshTime") or 0
  local nextRefreshTime = getkv("AdNpc_GoodsID_NextRefreshTime") or -1
  if HOUR24 <= now - lastRefreshTime or os.date("%d", now) ~= os.date("%d", lastRefreshTime) or 0 < nextRefreshTime and now >= nextRefreshTime then
    for i = 1, 4 do
      self.model:GetRandomGoodList(i, true)
    end
    setkv("AdNpc_GoodsID_RefreshTime", now)
  end
  local today_refresh_list = self.model:GetAutoRefreshGoodTime()
  if not today_refresh_list or not next(today_refresh_list) then
    self.view:SetAutoRefreshGoodTime("00:00")
    return
  end
  local timeInfo = today_refresh_list[1]
  for i = 1, #today_refresh_list do
    if now <= today_refresh_list[i][1] then
      timeInfo = today_refresh_list[i]
      setkv("AdNpc_GoodsID_NextRefreshTime", timeInfo[1])
      break
    end
  end
  self.view:SetAutoRefreshGoodTime(timeInfo[3])
  if now < timeInfo[1] and timeInfo[1] - now <= HOUR / 2 then
    local timerId = threadpool:timer(1800, 1, function()
      if getServerTime() >= timeInfo[1] then
        for i = 1, 4 do
          self.model:GetRandomGoodList(i, true)
        end
        self.view:UpdateListView()
        setkv("AdNpc_GoodsID_RefreshTime", getServerTime())
        self:StopAutoRefreshTimer()
        self:AutoRefreshGoodTimerCtrl()
      end
    end)
    self.model:SetAutoRefreshTimerId(timerId)
  end
end

function ShopAdNpcCtrl:StopAutoRefreshTimer()
  local timerId = self.model:GetAutoRefreshTimerId()
  if timerId and 0 < timerId then
    threadpool:kick(timerId)
    self.model:SetAutoRefreshTimerId(0)
  end
end

function ShopAdNpcCtrl:RefreshBtn_OnClick()
  standReportEvent(407, "ADVERTISERS_NEW_TOP", "RefreshButton", "click")
  local confirmUI = self.view:GetRefreshGoodConfirmUI()
  if confirmUI then
    confirmUI:Show()
    local info = self.model:GetManualRefreshGoodInfo()
    if info and info.PriceType and info.Price then
      local config = self.define.PriceType[info.PriceType]
      self.view:UpdateRefreshGoodConfirmUI(info.Price, config.icon)
      standReportEvent(407, "ADVERTISERS_NEW_REFRESHTIME", "-", "view")
      standReportEvent(407, "ADVERTISERS_NEW_REFRESHTIME", "Refresh", "view", {
        standby1 = info.Price,
        standby2 = info.PriceType
      })
      standReportEvent(407, "ADVERTISERS_NEW_REFRESHTIME", "Advert", "view")
      standReportEvent(407, "ADVERTISERS_NEW_REFRESHTIME", "Close", "view")
    end
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(31)
    statisticsGameEventNew(1300, id or "", 31, "", "", "", GetCurrentCSRoomId())
  end
end

function ShopAdNpcCtrl:RefreshGoodListCloseBtn_OnClick()
  local confirmUI = self.view:GetRefreshGoodConfirmUI()
  if confirmUI then
    confirmUI:Hide()
    standReportEvent(407, "ADVERTISERS_NEW_REFRESHTIME", "Close", "click")
  end
end

function ShopAdNpcCtrl:RefreshGoodListLogicHandle()
  local function callback(ret)
    ShowLoadLoopFrame(false)
    
    if ret and ret.ret == 0 then
      local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
      if ctrl then
        local tabId = ctrl.model:GetCurSelectTabId()
        ctrl.model:GetRandomGoodList(tabId, true)
        ctrl.view:UpdateListView()
        ctrl:RefreshGoodListCloseBtn_OnClick()
        local info = ctrl.model:GetManualRefreshGoodInfo()
        standReportEvent(407, "ADVERTISERS_NEW_REFRESHTIME", "Refresh", "purchase_succeed", {
          standby1 = info.Price,
          standby2 = info.PriceType
        })
      end
    else
      local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
      if ctrl then
        local info = ctrl.model:GetManualRefreshGoodInfo()
        standReportEvent(407, "ADVERTISERS_NEW_REFRESHTIME", "Refresh", "purchase_failed", {
          standby1 = info.Price,
          standby2 = info.PriceType
        })
      end
      if ret and ret.ret and not TipsByHttpTimeCheckError(ret.ret) then
        ShowGameTipsWithoutFilter(GetS(21598))
      end
    end
  end
  
  local info = self.model:GetManualRefreshGoodInfo()
  local url = g_http_root .. "miniw/business?"
  local reqParams = {
    act = "refresh_goods",
    pricetype = info.PriceType,
    price = info.Price
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ShowLoadLoopFrame(true, "ShopAdNpcCtrl:RefreshGoodListLogicHandle business?act=refresh_goods")
  ns_http.func.rpc(url, callback, nil, nil, true, true)
end

function ShopAdNpcCtrl:RefreshGoodListBuyBtn_OnClick()
  if not ClientCurGame:isInGame() then
    return
  end
  if getglobal("LoadLoopFrame"):IsShown() then
    return
  end
  local info = self.model:GetManualRefreshGoodInfo()
  standReportEvent(407, "ADVERTISERS_NEW_REFRESHTIME", "Refresh", "click", {
    standby1 = info.Price,
    standby2 = info.PriceType
  })
  if self:IsCanBuy(info) then
    if info.PriceType == 3 then
      if CurMainPlayer and CurMainPlayer.newAdNpcAddExp then
        ShowLoadLoopFrame(true, "ShopAdNpcCtrl:RefreshGoodListBuyBtn_OnClick expend star")
        CurMainPlayer:newAdNpcAddExp(1, -1 * info.Price)
      end
    else
      self:RefreshGoodListLogicHandle()
    end
  else
    standReportEvent(407, "ADVERTISERS_NEW_REFRESHTIME", "Refresh", "purchase_failed", {
      standby1 = info.Price,
      standby2 = info.PriceType
    })
  end
end

function ShopAdNpcCtrl:RefreshGoodListAdFreeBtn_OnClick()
  if not ClientCurGame:isInGame() then
    return
  end
  standReportEvent(407, "ADVERTISERS_NEW_REFRESHTIME", "Advert", "click")
  local ad_position = 31
  if t_ad_data.canShow(ad_position) then
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(ad_position)
    if curWatchADType then
      standReportEvent(407, "ADVERTISERS_NEW_REFRESHTIME", "Advert", "ad_play")
      statisticsGameEventNew(1301, id or "", ad_position, "", "", "", GetCurrentCSRoomId())
      
      function t_ad_data.curADCallBack()
        local ad_position = 31
        threadpool:wait(0)
        AccountManager:ad_finish(ad_position)
        standReportEvent(407, "ADVERTISERS_NEW_REFRESHTIME", "Advert", "ad_complete")
        local curWatchADType, id = t_ad_data.getWatchADIDAndType(ad_position)
        statisticsGameEventNew(1302, id or "", ad_position, "", "", "", GetCurrentCSRoomId())
        local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
        if ctrl then
          local tabId = ctrl.model:GetCurSelectTabId()
          ctrl.model:GetRandomGoodList(tabId, true)
          ctrl.view:UpdateListView()
          ctrl:RefreshGoodListCloseBtn_OnClick()
        end
      end
      
      Advertisement:request(curWatchADType, id, ad_position)
    end
  else
    ShowGameTips(GetS(4980), 3)
  end
end

function ShopAdNpcCtrl:BuyBtn_OnClick()
  local index = this:GetClientID()
  local id = this:GetClientUserData(1)
  local tabId = self.model:GetCurSelectTabId()
  local goodList = self.model:GetGoodListByTabId(tabId)
  if goodList and goodList[id] then
    local goodInfo = goodList[id]
    local reportCID = self.define.btnConfig[tabId].reportCID
    local eventTb = {
      slot = index + 1,
      standby1 = goodInfo.ItemId,
      standby2 = goodInfo.ItemNum,
      standby3 = goodInfo.Price .. "-" .. goodInfo.PriceType
    }
    standReportEvent(407, reportCID, "PropButton", "click", eventTb)
    local PriceID = self.define.PriceType[goodInfo.PriceType].itemId
    local param = {
      propDef = {
        ID = goodInfo.ItemId,
        Num = goodInfo.ItemNum,
        PriceID = PriceID,
        Cost = goodInfo.Price,
        PriceType = goodInfo.PriceType
      },
      btnInfo = {
        [0] = {
          btnYpe = "close",
          callback = self.BuyGoodCloseBtn_OnClick
        },
        [1] = {
          btnType = "buy",
          callback = self.BuyGoodBtn_OnClick
        }
      }
    }
    local isOpenAd = self.model:IsCurChanelHasAd()
    if goodInfo.IsAdGood ~= 0 and isOpenAd then
      param.btnInfo[2] = {
        btnType = "ad",
        callback = self.WatchAdBtn_OnClick
      }
    end
    local info = {
      ItemId = goodInfo.ItemId,
      ItemNum = goodInfo.ItemNum,
      ItemType = goodInfo.ItemType,
      IsWareHouse = goodInfo.IsWareHouse,
      PriceType = goodInfo.PriceType,
      Price = goodInfo.Price,
      ID = id
    }
    self.model:SetCurSelectGoodInfo(info)
    if goodInfo.IsAdGood == 2 then
      self:WatchAdBtn_OnClick()
    else
      GetInst("UIManager"):Open("ShopItemBuy")
      GetInst("UIManager"):GetCtrl("ShopItemBuy"):UpdateCtrl(param)
    end
    standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "-", "view", {
      standby1 = goodInfo.ItemId
    })
    standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "Close", "view")
    standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "Buy", "view", {
      standby1 = goodInfo.ItemId,
      standby2 = goodInfo.Num,
      standby3 = goodInfo.PriceType
    })
    if goodInfo.IsAdGood ~= 0 and isOpenAd then
      local curWatchADType, id = t_ad_data.getWatchADIDAndType(30)
      statisticsGameEventNew(1300, id or "", 30, "", "", "", GetCurrentCSRoomId())
      standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "AdPlay", "view", {
        standby1 = goodInfo.ItemId
      })
    end
  end
end

function ShopAdNpcCtrl:IsCanBuy(propDef)
  local hasNum = 0
  if propDef.PriceType == 0 then
    hasNum = AccountManager:getAccountData():getMiniBean()
    if hasNum < propDef.Price then
      ShowGameTipsWithoutFilter(GetS(4775), 3)
      return false
    end
  elseif propDef.PriceType == 1 then
    hasNum = AccountManager:getAccountData():getADPoint()
    if hasNum < propDef.Price then
      ShowGameTipsWithoutFilter(GetS(30123), 3)
      return false
    end
  elseif propDef.PriceType == 2 then
    hasNum = AccountManager:getAccountData():getMiniCoin()
    if hasNum < propDef.Price then
      ShowGameTipsWithoutFilter(GetS(456), 3)
      return false
    end
  elseif propDef.PriceType == 3 then
    hasNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
    if hasNum < propDef.Price then
      ShowGameTipsWithoutFilter(GetS(555), 3)
      return false
    end
  elseif propDef.PriceType == 4 then
    hasNum = tonumber(self.view.ActivityIconNum:GetText()) or ClientBackpack:getItemCountInNormalPack(self.define.PriceType[propDef.PriceType].itemId)
    if hasNum < propDef.Price then
      ShowGameTipsWithoutFilter(GetS(609), 3)
      return false
    end
  end
  return true
end

function ShopAdNpcCtrl:BuyGoodCloseBtn_OnClick()
  standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "Close", "click")
end

function ShopAdNpcCtrl:ShowBuyGood(ret)
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
  if ctrl then
    local tabId = ctrl.model:GetCurSelectTabId()
    local propDef = ctrl.model:GetCurSelectGoodInfo()
    local eventTb = {
      standby1 = propDef.ItemId,
      standby2 = propDef.ItemNum,
      standby3 = propDef.PriceType
    }
    if ret then
      if propDef.IsWareHouse == 0 then
        if propDef.PriceType == 3 then
          ctrl:SetRewardFrame(propDef)
          ctrl.view:RefreshActivityIconNum(propDef.Price, -1)
        elseif CurMainPlayer and CurMainPlayer.onBuyAdNpcGood then
          CurMainPlayer:onBuyAdNpcGood(tabId, propDef.ID)
          ctrl:SetRewardFrame(propDef)
        end
      else
        ReceiveItemLogic(propDef, 10, 407, "ADVERTISERS_NEW_GETREWARD")
      end
      ctrl:UpdateExtralRewardInfo(ret)
      NewBattlePassEventOnTrigger("buyitembynpc")
    else
      ctrl:SetRewardFrame(propDef)
      ctrl.view:RefreshActivityIconNum(propDef.Price, -1)
    end
    ctrl.model:UpdateRandomGoodList(tabId, propDef.ID, -1)
    ctrl.view:UpdateListView()
    standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "Buy", "purchase_succeed", eventTb)
  end
end

function ShopAdNpcCtrl:ProcessBuyLogicSuccess(tabId, goodId)
  print("ShopAdNpcCtrl:ProcessBuyLogicSuccess(tabId, goodId)", tabId, goodId)
  local goodList = self.model:GetGoodListByTabId(tabId)
  DebugTools.printTable(goodList, "goodlist")
  if goodList and goodList[goodId] then
    local goodInfo = goodList[goodId]
    local propDef = self.model:GetCurSelectGoodInfo()
    if propDef.ID ~= goodId then
      local info = {
        ItemId = goodInfo.ItemId,
        ItemNum = goodInfo.ItemNum,
        ItemType = goodInfo.ItemType,
        IsWareHouse = goodInfo.IsWareHouse,
        PriceType = goodInfo.PriceType,
        Price = goodInfo.Price,
        ID = goodId
      }
      self.model:SetCurSelectGoodInfo(info)
    end
    self:BuyGoodLogicHandle()
  end
end

function ShopAdNpcCtrl:BuyGoodLogicHandle()
  local function callback(ret)
    ShowLoadLoopFrame(false)
    
    if ret and ret.ret == 0 then
      local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
      if ctrl then
        ctrl:ShowBuyGood(ret)
      end
    else
      if not TipsByHttpTimeCheckError(ret.ret) then
        ShowGameTipsWithoutFilter(GetS(3718))
      end
      local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
      if ctrl then
        local propDef = ctrl.model:GetCurSelectGoodInfo()
        local eventTb = {
          standby1 = propDef.ItemId,
          standby2 = propDef.ItemNum,
          standby3 = propDef.PriceType
        }
        standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "Buy", "purchase_failed", eventTb)
      end
    end
  end
  
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
  local propDef = ctrl.model:GetCurSelectGoodInfo()
  local url = g_http_root .. "miniw/business?"
  local reqParams = {
    act = "purchase_goods",
    itemid = propDef.ItemId,
    itemnum = propDef.ItemNum,
    itemtype = propDef.ItemType,
    iswarehouse = propDef.IsWareHouse,
    pricetype = propDef.PriceType,
    price = propDef.Price
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ShowLoadLoopFrame(true, "ShopAdNpcCtrl:BuyGoodLogicHandle business?act=purchase_goods")
  ns_http.func.rpc(url, callback, nil, nil, true, true)
end

function ShopAdNpcCtrl:BuyGoodBtn_OnClick()
  if not ClientCurGame:isInGame() then
    return
  end
  if getglobal("LoadLoopFrame"):IsShown() then
    return
  end
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
  local propDef = ctrl.model:GetCurSelectGoodInfo()
  local eventTb = {
    standby1 = propDef.ItemId,
    standby2 = propDef.ItemNum,
    standby3 = propDef.PriceType
  }
  standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "Buy", "click", eventTb)
  if ctrl:IsCanBuy(propDef) then
    local tabId = ctrl.model:GetCurSelectTabId()
    if propDef.PriceType == 3 or propDef.Price == 4 then
      ShowLoadLoopFrame(true, "ShopAdNpcCtrl:BuyGoodBtn_OnClick expend star")
      local ret = CurMainPlayer:tryBuyAdNpcGood(tabId, propDef.ID)
      if ret ~= 2 then
        OnBuyAdShopResult(tabId, propDef.ID, ret)
      end
    else
      ctrl:BuyGoodLogicHandle()
    end
  else
    standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "Buy", "purchase_failed", eventTb)
  end
end

function ShopAdNpcCtrl:WatchAdBtn_OnClick()
  if not ClientCurGame:isInGame() then
    return
  end
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
  local propDef = ctrl.model:GetCurSelectGoodInfo()
  standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "AdPlay", "click", {
    standby1 = propDef.ItemId
  })
  local ad_position = 30
  if t_ad_data.canShow(ad_position) then
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(ad_position)
    if curWatchADType then
      function t_ad_data.curADCallBack()
        threadpool:wait(0)
        
        AccountManager:ad_finish(ad_position)
        local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
        if ctrl then
          local function callback(ret)
            ShowLoadLoopFrame(false)
            
            if ret and ret.ret == 0 then
              local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
              local propDef = ctrl.model:GetCurSelectGoodInfo()
              if propDef and propDef.IsWareHouse == 0 then
                if CurMainPlayer and CurMainPlayer.onBuyAdNpcGood then
                  CurMainPlayer:onBuyAdNpcGood(tabId, propDef.ID)
                  ctrl:SetRewardFrame(propDef)
                end
              else
                ReceiveItemLogic(propDef, 10, 407, "ADVERTISERS_NEW_GETREWARD")
              end
              local tabId = ctrl.model:GetCurSelectTabId()
              ctrl.model:UpdateRandomGoodList(tabId, propDef.ID, -1)
              ctrl.view:UpdateListView()
              if ctrl.model:IsCelebrationOpen() and propDef.ItemId == 11904 then
                ctrl.view:RefreshActivityIconNum(propDef.ItemNum, 1)
              else
                ctrl:UpdateExtralRewardInfo(ret)
              end
              NewBattlePassEventOnTrigger("buyitembynpc")
            elseif not TipsByHttpTimeCheckError(ret.ret) then
              ShowGameTipsWithoutFilter(GetS(3718))
            end
          end
          
          local propDef = ctrl.model:GetCurSelectGoodInfo()
          local url = g_http_root .. "miniw/business?"
          local reqParams = {
            act = "purchase_goods",
            itemid = propDef.ItemId,
            itemnum = propDef.ItemNum,
            itemtype = propDef.ItemType,
            iswarehouse = propDef.IsWareHouse,
            pricetype = 4,
            price = 0
          }
          local paramStr, md5 = http_getParamMD5(reqParams)
          url = table.concat({
            url,
            paramStr,
            "&md5=",
            md5
          })
          ShowLoadLoopFrame(true, "ShopAdNpcCtrl:WatchAdBtn_OnClick business?act=purchase_goods")
          ns_http.func.rpc(url, callback, nil, nil, true, true)
          local curWatchADType, id = t_ad_data.getWatchADIDAndType(30)
          statisticsGameEventNew(1302, id or "", 30, "", "", "", GetCurrentCSRoomId())
          standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "AdPlay", "ad_complete", {
            standby1 = propDef.ItemId
          })
        end
      end
      
      Advertisement:request(curWatchADType, id, ad_position)
      statisticsGameEventNew(1301, id or "", ad_position, "", "", "", GetCurrentCSRoomId())
      standReportEvent(407, "ADVERTISERS_NEW_ITEMDETAILS", "AdPlay", "ad_play", {
        standby1 = propDef.ItemId
      })
    end
  else
    ShowGameTips(GetS(4980), 3)
  end
end

function ShopAdNpcGoodList_tableCellAtIndex(tableView, idx)
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
  local curTabId = ctrl.model:GetCurSelectTabId()
  local config = ctrl.define.ConstConfig
  local view_name = config.GoodList_Name
  local cell_tmpl = config.GoodCell_TemplateName
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = view_name .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, cell_tmpl, view_name)
  else
    cell:Show()
  end
  local isOpenAd = ctrl.model:IsCurChanelHasAd()
  local good_list = ctrl.model:GetGoodListByTabId(curTabId)
  local goodsId = ctrl.model:GetRandomGoodList(curTabId, false)
  if goodsId[idx + 1] and goodsId[idx + 1].ID and good_list[goodsId[idx + 1].ID] then
    ctrl.view:GoodList_ResetCellItemData(cell, good_list[goodsId[idx + 1].ID], goodsId[idx + 1].State, idx, isOpenAd)
  end
  if ctrl.model:GetReportPropButtonState() and good_list[goodsId[idx + 1].ID] then
    local info = good_list[goodsId[idx + 1].ID]
    local reportCID = ctrl.define.btnConfig[curTabId].reportCID
    local eventTb = {
      slot = idx + 1,
      standby1 = info.ItemId,
      standby2 = info.ItemNum,
      standby3 = info.Price .. "-" .. info.PriceType
    }
    standReportEvent(407, reportCID, "PropButton", "view", eventTb)
  end
  if ctrl.model:GetShowGoodNum(curTabId) == idx + 1 then
    ctrl.model:SetReportPropButtonState(false)
  end
  return cell
end

function ShopAdNpcGoodList_numberOfCellsInTableView(tableView)
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
  local curTabId = ctrl.model:GetCurSelectTabId()
  return ctrl.model:GetShowGoodNum(curTabId)
end

function ShopAdNpcGoodList_tableCellSizeForIndex(tableView, idx)
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
  local config = ctrl.define.ConstConfig
  local colidx = math.mod(idx, config.GoodCell_Rows)
  local posX = colidx * (config.GoodCell_Width + 15)
  return posX, 20, config.GoodCell_Width, config.GoodCell_Height
end

function ShopAdNpcGoodList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopAdNpcCtrl:UpdateExtralRewardInfo(info)
  self.model:SetServerData(info)
  local reward_data_list = self.model:GetCurRewardData()
  self.view:UpdateProgressRewardUI(reward_data_list, info.purchase_count, info.end_time)
  if CurMainPlayer and CurMainPlayer.UploadCheckInfo2Host and reward_data_list then
    CurMainPlayer:UploadCheckInfo2Host(1, table2json(reward_data_list))
  end
end

function ShopAdNpcCtrl:GetServeData()
  local url = g_http_root .. "miniw/business?"
  local reqParams = {
    act = "merchant_reward_statusinfo"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  
  local function callback(ret)
    ShowLoadLoopFrame(false)
    if ret and ret.ret == 0 then
      GetInst("UIManager"):GetCtrl("ShopAdNpc"):UpdateExtralRewardInfo(ret)
    end
  end
  
  ShowLoadLoopFrame(true, "ShopAdNpcCtrl:GetServeData business?act=merchant_reward_statusinfo")
  ns_http.func.rpc(url, callback, nil, nil, true, true)
end

function ShopAdNpcCtrl:GetExtralReward(info, id)
  if not ClientCurGame:isInGame() then
    return
  end
  local url = g_http_root .. "miniw/business?"
  local reqParams = {
    act = "get_merchant_reward",
    id = id,
    itemid = info.itemid,
    itemnum = info.itemnum,
    iswarehouse = info.iswarehouse
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  
  local function callback(ret)
    ShowLoadLoopFrame(false)
    if not CurMainPlayer or not WorldMgr then
      return
    end
    if ret and ret.ret == 0 then
      local ctrl = GetInst("UIManager"):GetCtrl("ShopAdNpc")
      ctrl.view:ResetProgressRewardCellUI(id, 3)
      local prop = {
        ItemId = info.itemid,
        ItemNum = info.itemnum,
        IsWareHouse = info.iswarehouse
      }
      local send = false
      if info.iswarehouse == 0 then
        if not WorldMgr:isRemote() then
          CurMainPlayer:gainItems(info.itemid, info.itemnum)
        elseif ctrl.model:IsAntiPlugInFuncCanUse() and ret.orderid then
          SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.GLOBAL.SHOP_ADNPC_REWARD_TOHOST, {
            order_id = ret.orderid or 0
          })
        elseif CurMainPlayer and CurMainPlayer.GetAdShopExtraItemReward then
          CurMainPlayer:GetAdShopExtraItemReward(id, info.itemid, info.itemnum)
        end
        ctrl:SetRewardFrame(prop)
      else
        ReceiveItemLogic(prop, 10, 407, "ADVERTISERS_NEW_GETREWARD")
      end
      ctrl:UpdateExtralRewardInfo(ret)
    elseif not (ret and ret.ret) or not TipsByHttpTimeCheckError(ret.ret) then
      ShowGameTipsWithoutFilter(GetS(3718))
    end
  end
  
  ShowLoadLoopFrame(true, "ShopAdNpcCtrl:GetExtralReward business?act=get_merchant_reward")
  ns_http.func.rpc(url, callback, nil, nil, true, true)
end

function ShopAdNpcCtrl:OnMouseEnter_PCShowReward()
  local id = this:GetClientID()
  local rewardData = self.model:GetCurRewardData()
  if rewardData and rewardData[id] and rewardData[id].itemid then
    SetMTipsInfo(-1, this:GetName(), true, rewardData[id].itemid)
  end
end

function ShopAdNpcCtrl:OnMouseLeave_PCShowReward()
  HideMTipsInfo()
end

function ShopAdNpcCtrl:ShowRewardPC_OnClick()
  local id = this:GetClientID()
  local status = self.model:GetRewardBtnStatusById(id)
  local rewardData = self.model:GetCurRewardData()
  if rewardData and rewardData[id] and rewardData[id].itemid then
    if status == self.define.RewardBtnStatus.CanReceive and rewardData and rewardData[id] and rewardData[id].itemid then
      self:GetExtralReward(rewardData[id], id)
    end
    local purchase_count = self.model:GetPurchaseCount()
    local eventTb = {
      standby1 = status,
      standby2 = rewardData[id].itemid,
      standby3 = purchase_count .. "/" .. rewardData[id].count
    }
    standReportEvent(407, "ADVERTISERS_NEW_RIGHT_PROGRESS", "Reward" .. id, "click", eventTb)
  end
end

function ShopAdNpcCtrl:ShowRewardMobile_OnClick()
  local id = this:GetClientID()
  local status = self.model:GetRewardBtnStatusById(id)
  local rewardData = self.model:GetCurRewardData()
  if rewardData and rewardData[id] and rewardData[id].itemid then
    if status == self.define.RewardBtnStatus.CanReceive then
      self:GetExtralReward(rewardData[id], id)
    else
      SetMTipsInfo(-1, this:GetName(), true, rewardData[id].itemid)
    end
    local purchase_count = self.model:GetPurchaseCount()
    local eventTb = {
      standby1 = status,
      standby2 = rewardData[id].itemid,
      standby3 = purchase_count .. "/" .. rewardData[id].count
    }
    standReportEvent(407, "ADVERTISERS_NEW_RIGHT_PROGRESS", "Reward" .. id, "click", eventTb)
  end
end

function ShopAdNpcCtrl:ShowRewardMobile_MouseUp()
  if GetClientInfo():isMobile() then
    HideMTipsInfo()
  end
end

function ShopAdNpcCtrl:ShowRewardMobile_MouseDownUpdate()
  if arg1 >= 0.5 and GetClientInfo():isMobile() then
    local id = this:GetClientID()
    local rewardData = self.model:GetCurRewardData()
    if rewardData and rewardData[id] and rewardData[id].itemid then
      SetMTipsInfo(-1, this:GetName(), true, rewardData[id].itemid)
    end
  end
end

function ShopAdNpcCtrl:SetRewardFrame(propDef)
  local list = {
    {
      id = propDef.ItemId,
      num = propDef.ItemNum
    }
  }
  SetGameRewardFrameInfo(GetS(3160), list, "", function()
    standReportEvent(407, "ADVERTISERS_NEW_GETREWARD", "Sure", "click")
  end)
  standReportEvent(407, "ADVERTISERS_NEW_GETREWARD", "-", "view", {
    standby1 = propDef.ItemId,
    standby2 = propDef.ItemNum
  })
  standReportEvent(407, "ADVERTISERS_NEW_GETREWARD", "Sure", "view")
end

function ShopAdNpcCtrl:ShowPropMobile_MouseDownUpdate()
  if arg1 >= 0.5 and GetClientInfo():isMobile() then
    SetMTipsInfo(-1, this:GetName(), true, 11904)
  end
end

function ShopAdNpcCtrl:ShowPropMobile_MouseUp()
  if GetClientInfo():isMobile() then
    HideMTipsInfo()
  end
end

function ShopAdNpcCtrl:OnMouseEnter_PCShowProp()
  SetMTipsInfo(-1, this:GetName(), true, 11904)
end

function ShopAdNpcCtrl:OnMouseLeave_PCShowProp()
  HideMTipsInfo()
end
