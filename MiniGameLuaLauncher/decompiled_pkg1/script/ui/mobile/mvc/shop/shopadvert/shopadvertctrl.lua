local ShopAdvertCtrl = Class("ShopAdvertCtrl", ClassList.UIBaseCtrl)

function ShopAdvertCtrl:Create(param)
  return ClassList.ShopAdvertCtrl.new(param)
end

function ShopAdvertCtrl:Init(param)
  self.define.isFilterAndSortPart = false
  self.define.updateTime = -1
  self.define.listDataTickRefresh = 15
  self.define.isRunTimeThread = false
  self.define.buyDoneSkinId = -1
  self.define.isExposure = -1
  self.define.playBtnisEnable = false
  self.define.tabType = {
    none = 0,
    default = 1,
    shop = 1,
    lottery = 2
  }
  self.define.tabs = {
    {
      index = 1,
      nameID = 30125,
      nColor = {
        191,
        228,
        227
      },
      cColor = {
        76,
        76,
        76
      },
      weightID = "shop"
    },
    {
      index = 2,
      nameID = 30126,
      nColor = {
        191,
        228,
        227
      },
      cColor = {
        76,
        76,
        76
      },
      weightID = "lottery"
    }
  }
  self.define.guide_key = "ShopAdvert_WatchAdTime"
  self.define.taskState = {
    UNFINISH = 0,
    UNGET = 1,
    FINISH_GET = 2
  }
  self.define.taskType = {MINI_POINT = 1, WATCH_AD = 2}
  self.define.shopPartType = {
    skin = 1,
    custom = 2,
    mount = 3,
    role = 4,
    prop = 5
  }
end

function ShopAdvertCtrl:Start()
  UITemplateBaseFuncMgr:registerFunc("ShopAdvertCloseBtn", function()
    self:CloseBtnClicked()
  end)
  UITemplateBaseFuncMgr:registerFunc("ShopAdvertHelpBtn", function()
    self:HelpBtnClicked()
  end)
  self:FilterAndSortPart()
end

function ShopAdvertCtrl:Reset()
  HideMTipsInfo()
end

function ShopAdvertCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  if param then
    if param.param and param.param.tabType then
      self.model:SetCurTabType(param.param.tabType)
    elseif param.tabType then
      self.model:SetCurTabType(param.tabType)
      if param.needReport then
        print("TAG ShopAdvertCtrl:Refresh() needReport ")
        if param.tabType == self.define.tabType.shop then
          standReportEvent("22", "SHOP_WELFARE_FRAME", "WelfareShop", "click")
        elseif param.tabType == self.define.tabType.lottery then
          standReportEvent("22", "SHOP_WELFARE_FRAME", "WelfareDraw", "click")
        end
      end
    end
  end
  self.model:SortTabIndex()
  self.model:ReSetTabSelect()
  threadpool:delay(0.1, function()
    self.view:InitActor(self.model:GetActorViewParam())
  end)
  self.view:InitTopTabPosition()
  self.view:InitPartTab(self.model:GetPartViewData())
  self.view:SelectPartTab(self.model:GetPartViewData())
  self.model:SkinSort()
  self.model:AvatarSort()
  self.model:InitTaskAwardInfo()
  local adInfo = self.model:GetAdInfo()
  self.view:UpdateAdTipInfo(adInfo)
  self.view:UpdateTime(self:GetTimeStr())
  self.define.isRunTimeThread = true
  self:timeTick()
  self.view:RefreshPartListView(true)
  self.view:UpdateMiniPoint(self.model:GetMiniPoint())
  local curWatchADType, id = t_ad_data.getWatchADIDAndType(adInfo.adPosition)
  statisticsGameEventNew(1300, id or "", adInfo.adPosition, "", "", "", GetCurrentCSRoomId())
  self.define.isExposure = 1
  local tabType = self.model:GetCurTabType()
  self:ChangeTab(tabType)
  self:RefreshLotteryRedTag()
  self.view:ShowLotteryBtn(check_apiid_ver_conditions(ns_minidian_lottery_config))
  self.view:ShowExpendAwardIcon()
  self.view:ShowWelfareLottery()
  if IsIosPlatform() then
    local shop_ad_track = ns_shop_config2.shop_ad_track
    if shop_ad_track and check_apiid_ver_conditions(shop_ad_track) and shop_ad_track.Tracking_Options and shop_ad_track.Tracking_Options == 1 then
      local idfa = MINIW__GetIDFA()
      if idfa and idfa == "00000000-0000-0000-0000-000000000000" then
        local value = getkv("shop_ad_track_tipagain")
        if value == nil or value == 1 then
          local now = getServerTime() or 0
          local lastopen = getkv("shop_ad_track_showtime") or 0
          if 86400 <= now - lastopen or os.date("%d", now) ~= os.date("%d", lastopen) then
            GetInst("UIManager"):Open("ShopAdLocate")
            setkv("shop_ad_track_showtime", now)
          end
        end
      end
    end
  end
  self.view:InitTaskAwardPanel()
  standReportEvent("22", "SHOP_WELFARE_FRAME", "-", "view")
  standReportEvent("22", "SHOP_WELFARE_FRAME", "WelfareShop", "view")
  standReportEvent("22", "SHOP_WELFARE_FRAME", "WelfareDraw", "view")
end

function ShopAdvertCtrl:CancelFreeBagRedDot(cell)
  local partIndex = 0
  if cell then
    partIndex = cell:GetClientID() + 1
  end
  if partIndex == 1 and self.model:GetFreeGift() then
    LogRedDot("\229\149\134\229\159\142-\229\185\191\229\145\138-\229\133\141\232\180\185\231\166\143\229\136\169-\229\143\150\230\182\136\231\186\162\231\130\185")
    NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.ShopAdvertFreeBag)
    NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.ShopAdvertFreeBag)
  end
end

function ShopAdvertCtrl:SkinPartBtnClicked()
  self:CancelFreeBagRedDot(this:GetParentFrame())
  GetInst("UIManager"):GetCtrl("Shop"):SkinPartBtnClicked()
  if this then
    local cell = this:GetParentFrame()
    if not cell then
      return
    end
    local partIndex = cell:GetClientID() + 1
    local partInfo = self.model:GetPartIndex(partIndex)
    local itemNum = 1
    if partInfo.Tag == 0 then
      itemNum = partInfo.Num
    end
    standReportEvent("22", "SHOP_WELFARE_SHOP", "PriceButton", "click", {
      standby1 = partInfo.ItemID,
      standby2 = "use"
    })
  end
end

function ShopAdvertCtrl:SkinPartBuyBtnClicked()
  GetInst("UIManager"):GetCtrl("Shop"):SkinPartBuyBtnClicked()
  if this then
    local cell = this:GetParentFrame()
    if not cell then
      return
    end
    local partIndex = cell:GetClientID() + 1
    local partInfo = self.model:GetPartIndex(partIndex)
    local itemNum = 1
    if partInfo.Tag == 0 then
      itemNum = partInfo.Num
    end
    standReportEvent("22", "SHOP_WELFARE_SHOP", "PriceButton", "click", {
      standby1 = partInfo.ItemID,
      standby2 = partInfo.Cost
    })
  end
end

function ShopAdvertCtrl:SkinPartUseBtnClicked()
  self:CancelFreeBagRedDot(this:GetParentFrame())
  GetInst("UIManager"):GetCtrl("Shop"):SkinPartUseBtnClicked()
  if this then
    local cell = this:GetParentFrame()
    if not cell then
      return
    end
    local partIndex = cell:GetClientID() + 1
    local partInfo = self.model:GetPartIndex(partIndex)
    local itemNum = 1
    if partInfo.Tag == 0 then
      itemNum = partInfo.Num
    end
    standReportEvent("22", "SHOP_WELFARE_SHOP", "PriceButton", "click", {
      standby1 = partInfo.ItemID,
      standby2 = "use"
    })
  end
end

function ShopAdvertCtrl:RefreshShopTabRedTag()
  local task_id = self.model:GetFreeGift() and self.model:GetFreeGift().id
  local isShowRed = false
  if task_id and ns_ma.reward_list[task_id] and ns_ma.reward_list[task_id].stat ~= 2 then
    isShowRed = true
  end
  if self.model:HasAwardGet() then
    isShowRed = true
  end
  GetInst("UIManager"):GetCtrl("Shop"):ShowSubTabRedTag(26, isShowRed)
  self.view:UpdateTaskAwardRegTag(self.model:HasAwardGet())
end

function ShopAdvertCtrl:RefreshLotteryRedTag()
  local cfg = GetInst("ShopConfig"):GetNewMiniDianLotteryConfig()
  if not cfg then
    print("error:InitTaskAwardInfo cfg is nil!")
    return
  end
  if not cfg.red_spot then
    print("error:InitTaskAwardInfo cfg.red_spot is nil!")
    return
  end
  local curDay = tonumber(os.date("%Y%m%d", os.time()))
  local count = tonumber(getkv("lottery_tab_redtag")) or curDay
  local isShowRed = false
  local relCount = count - curDay
  local cfgCount = tonumber(cfg.red_spot) or 0
  if check_apiid_ver_conditions(ns_minidian_lottery_config) and 0 <= relCount and relCount < cfgCount then
    isShowRed = true
  end
  if ns_minidian_lottery_config and ns_minidian_lottery_config.lottery_tab and check_apiid_ver_conditions(ns_minidian_lottery_config.lottery_tab) then
    GetInst("UIManager"):GetCtrl("Shop"):ShowSubTabRedTag(27, isShowRed)
  end
end

function ShopAdvertCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ShopAdvertCtrl:HelpBtnClicked()
  getglobal("ShopAdvertHelpFrame"):Show()
  getglobal("ShopAdvertHelpFrameTitleName"):SetText(GetS(30111))
  getglobal("ShopAdvertHelpFrameBoxContent"):SetText(GetS(30119), 73, 70, 63)
  statisticsGameEventNew(42094, get_game_lang())
  standReportEvent("22", "SHOP_WELFARE_SHOP", "Question", "click")
end

function ShopAdvertCtrl:HandleEvent()
end

function ShopAdvertCtrl:Update()
end

function ShopAdvertCtrl:FilterAndSortPart()
  if self.define.isFilterAndSortPart then
    return
  end
  local apiId = GetClientInfo():getApiId()
  local time = os.time()
  if ns_minidian_config and ns_minidian_config.minidian_shop then
    self.define.isFilterAndSortPart = true
    self.model:ClearListPart()
    local skinPartDefs = ns_minidian_config.minidian_shop
    for key, value in ipairs(skinPartDefs) do
      local condition = 0
      if value.ApiId then
        local t = type(value.ApiId)
        if t == "number" then
          if value.ApiId == apiId then
            condition = condition + 1
          end
        elseif t == "string" then
          local temps = loadstring("return {" .. value.ApiId .. "}")()
          for key, value1 in ipairs(temps) do
            if tonumber(value1) == apiId then
              condition = condition + 1
            end
          end
        end
      end
      if value.BeginTime and value.EndTime and time >= value.BeginTime and time < value.EndTime then
        if 0 > self.define.updateTime then
          self.define.updateTime = value.EndTime
        end
        condition = condition + 1
      end
      if condition == 2 and ItemDefCsv:get(value.ItemID) then
        self.model:InsertPart(value.TabId, value)
      end
    end
  end
  if self.define.isFilterAndSortPart == true then
    self.model:ResetTabs()
    self.view:InitPartTab(self.model:GetPartViewData())
    self.view:SelectPartTab(self.model:GetPartViewData())
    self.view:RefreshPartListView()
    self.view:ShowExpendAwardIcon()
    self.view:ShowWelfareLottery()
  end
end

function ShopAdvertCtrl:PartTabBtnClicked()
  local tabIndex = this:GetClientID()
  self.model:SetSelectTabIndex(tabIndex)
  self.view:SelectPartTab(self.model:GetPartViewData())
  if tabIndex == 1 then
    local partInfo = self.model:GetTabSelect(tabIndex)
    if partInfo then
      local skinDef = GetInst("ShopDataManager"):GetSkinDefById(partInfo.Skin)
      self.view:SwitchActor(2, skinDef, partInfo)
    end
  elseif tabIndex == 2 then
    self.view:SwitchActor(1)
  end
  if tabIndex == 1 then
    standReportEvent("22", "SHOP_WELFARE_FRAME", "-", "view")
  elseif tabIndex == 2 then
    standReportEvent("22", "SHOP_WELFARE_FRAME", "-", "view")
  elseif tabIndex == 3 then
    standReportEvent("22", "SHOP_WELFARE_FRAME", "-", "view")
  elseif tabIndex == 4 then
    standReportEvent("22", "SHOP_WELFARE_FRAME", "-", "view")
  end
  statisticsGameEventNew(42095, get_game_lang(), tabIndex)
  self.define.isExposure = tabIndex * 2 + 1
end

function ShopAdvertCtrl:UseSkinPart(partIndex)
  if partIndex == 1 and self.model:GetFreeGift() then
    local task_id = self.model:GetFreeGift().id
    if ns_ma.reward_list[task_id] and ns_ma.reward_list[task_id].stat == 2 then
      ShowGameTips(GetS(3029))
      return
    end
    ns_ma.func.requestAward(task_id)
    if ns_ma.reward_list[task_id] and ns_ma.reward_list[task_id].stat then
      ns_ma.reward_list[task_id].stat = 2
      self.view:RefreshPartListView(true)
    end
    return
  end
  local tabIndex = self.model:GetSelectTabIndex()
  local partInfo = self.model:GetPartIndex(partIndex)
  if tabIndex == 1 then
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(partInfo.Skin)
    self.view:SwitchActor(2, skinDef, partInfo)
    self:UpdateCellUI(partIndex)
    standReportEvent("22", "SHOP_WELFARE_SHOP", "Goods", "click", {
      standby1 = partInfo.ItemID,
      standby2 = "use"
    })
  else
    if tabIndex == 2 then
      local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partInfo.Avatar)
      if partDef then
        local isTryOn = true
        local tryOnSkinParts = self.model:GetTryOnSkinParts()
        for k, v in pairs(tryOnSkinParts) do
          if v.partDef and v.partDef.Part == partDef.Part and v.partDef.ModelID == partDef.ModelID and v.tag and v.tag == partInfo.Tag then
            isTryOn = false
            break
          end
        end
        if isTryOn then
          self:UpdateCellUI(partIndex - 1, true)
          self:TryOnSkinPart(partDef, partInfo.Tag)
          local partInfo = self.model:GetPartIndex(partIndex)
          standReportEvent("22", "SHOP_WELFARE_SHOP", "Goods", "click", {
            standby1 = partInfo.ItemID,
            standby2 = "try"
          })
        else
          self:UpdateCellUI(partIndex - 1, false)
          self:TakeOffSkinPart(partDef, partInfo.Tag)
        end
      end
    else
    end
  end
end

function ShopAdvertCtrl:BuySkinPart(partIndex)
  local tabIndex = self.model:GetSelectTabIndex()
  local partInfo = self.model:GetPartIndex(partIndex)
  local partName = ""
  if tabIndex == 1 then
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(partInfo.Skin)
    if skinDef then
      partName = skinDef.Name
    end
  elseif tabIndex == 2 then
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partInfo.Avatar)
    if partDef and partDef.AstringID ~= "" then
      local itemDef = ItemDefCsv:get(tonumber(partDef.AstringID))
      if itemDef then
        partName = itemDef.Name
      end
    end
  elseif tabIndex == 3 or tabIndex == 4 or tabIndex == 5 then
    local itemDef = ItemDefCsv:get(partInfo.ItemID)
    if itemDef then
      partName = itemDef.Name
    end
  end
  local itemDes
  if partInfo.Tag == 0 then
    itemDes = partName .. "x" .. partInfo.Num
  elseif partInfo.Tag == 1 then
    itemDes = partName .. "(" .. GetS(30088) .. ")" .. "x" .. partInfo.Num
  elseif partInfo.Tag == 2 then
    itemDes = partName .. "(" .. GetS(30101) .. ")" .. "x" .. partInfo.Num
  elseif partInfo.Tag == 3 then
    itemDes = partName .. "(" .. GetS(30090) .. ")" .. "x" .. partInfo.Num
  end
  if self.model:GetFreeGift() then
    self.model:SetBuyIndex(partIndex - 1)
  else
    self.model:SetBuyIndex(partIndex)
  end
  self.view:ShowMsgbox(partInfo.Cost, partInfo.ItemID, itemDes, self.model:GetMiniPoint())
end

function ShopAdvertCtrl:CloseMsgbox()
  self.view:HideMsgbox()
  standReportEvent("22", "SHOP_WELFARE_BUYCONFIRM", "Close", "click")
end

function ShopAdvertCtrl:MsgboxOK()
  standReportEvent("22", "SHOP_WELFARE_BUYCONFIRM", "BuyComfirm", "click")
  local url = g_http_root_map .. "/miniw/php_cmd?act=minidian_exchange&itemid=%d&" .. http_getS1()
  local partInfo = self.model:GetBuyPartInfo()
  if partInfo.Cost > self.model:GetMiniPoint() then
    ShowGameTipsWithoutFilter(GetS(30113))
    return
  end
  if partInfo then
    local uin = AccountManager:getUin()
    url = string.format(url, partInfo.ItemID)
    
    local function BuyCallback(data)
      ShowLoadLoopFrame(false)
      if data then
        if data.ret == 0 then
          self:ReqReportMiniPointCost(partInfo.Cost)
          self:BuySuccess(partInfo)
          statisticsGameEventNew(42097, get_game_lang(), 1)
          return
        else
          ShowGameTipsWithoutFilter(GetS(9286))
          statisticsGameEventNew(42097, get_game_lang(), 2)
          return
        end
      end
      ShowGameTipsWithoutFilter(GetS(9287))
      statisticsGameEventNew(42097, get_game_lang(), 2)
    end
    
    ShowLoadLoopFrame(true, "file:ShopAdvertCtrl -- func:minidian_exchange")
    ns_http.func.rpc(url, BuyCallback, nil, nil, true)
    self.view:HideMsgbox()
  end
end

function ShopAdvertCtrl:BuySuccess(partInfo)
  local tabIndex = self.model:GetSelectTabIndex()
  if tabIndex == 1 then
    self.define.buyDoneSkinId = -1
    if partInfo.Tag == 0 or partInfo.Tag == 2 or partInfo.Tag == 3 then
      ShowGameTipsWithoutFilter(GetS(131))
      return
    elseif partInfo.Tag == 1 then
      self.define.buyDoneSkinId = partInfo.Skin
      self.view:RefreshPartListView(true)
    end
    GetInst("UIManager"):Open("ShopGain", {
      gainType = 3,
      id = partInfo.Skin
    })
  elseif tabIndex == 2 then
    local days
    if partInfo.Tag == 2 then
      days = 4
    elseif partInfo.Tag == 3 then
      days = 1
    elseif partInfo.Tag == 1 then
      local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partInfo.Avatar)
      if partDef then
        local aOwnedData = {
          AuthorUin = partDef.Uin,
          ModelID = partDef.ModelID,
          Part = partDef.Part,
          ExpireTime = -1
        }
        local ownedData = {}
        table.insert(ownedData, aOwnedData)
        GetInst("ShopDataManager"):SetSkinPartOwnedFlag(ownedData)
        self.model:AvatarSort()
        self.view:RefreshPartListView(true)
      end
    end
    GetInst("UIManager"):Open("ShopGain", {
      gainType = 6,
      partId = partInfo.Avatar,
      days = days
    })
  else
    ShowGameTipsWithoutFilter(GetS(131))
  end
end

function ShopAdvertCtrl:ClearBtnClicked()
  self.model:SetTryOnSkinPart(false, nil, nil, nil)
  local shopCtrl = self.model:GetIncomingParam().shopCtrl
  shopCtrl:UseSkin(2, {
    isAll = true,
    body = self.view:GetActor(),
    isUse = false
  })
  local tabIndex = self.model:GetSelectTabIndex()
  if tabIndex == 2 then
    self:CheckSkinPartScale()
  end
  statisticsGameEventNew(42093, get_game_lang())
  standReportEvent("22", "SHOP_WELFARE_SHOP", "Cleanup", "click")
end

function ShopAdvertCtrl:PlayAd(isAgain, changePosId, isNotClick, statisticsAdPos, isLottery)
  local adInfo = self.model:GetAdInfo()
  print("ShopAdvertCtrl:PlayAd isAgain = ", isAgain, ", changePosId = ", changePosId, ", isNotClick = ", isNotClick)
  GameRewardFrameSetMafBtnExtend({task_id = "showad26"})
  self.view:HideShownGuideFinger()
  
  local function statisticaFunc(...)
    if isNotClick ~= true then
      statisticsGameEventNew(...)
    end
  end
  
  local adBtnId = this:GetClientID()
  if changePosId == 44 then
    adBtnId = 3
  elseif changePosId == 45 then
    adBtnId = 4
  end
  if IsAdUseNewLogic(adInfo.adPosition) then
    local curAdPos = ad_data_new.getCanShowAdPosByMainId(26) or adInfo.adPosition
    statisticsAdPos = statisticsAdPos or curAdPos
    local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(curAdPos)
    if isAgain then
      statisticaFunc(1301, id, 42, "", "", "", GetCurrentCSRoomId())
    elseif changePosId then
      statisticaFunc(1301, id, changePosId, "", "", "", GetCurrentCSRoomId())
    else
      statisticaFunc(1301, id, statisticsAdPos, "", "", "", GetCurrentCSRoomId())
    end
    
    local function adPlayFinish(data)
      print("ShopAdvertCtrl:PlayAd adPlayFinish data", data)
      threadpool:wait(0)
      GetInst("AdService"):Ad_Finish(data.adPos, function(ad_info)
        AccountManager:ad_finish(data.adPos, {platform_id = id})
        AD_StandReportEventResult("0", data.adPos)
        ad_data_new.SetAdInfoByPosId(data.adPos, ad_info)
        local shopAdvertCtrl = GetInst("UIManager"):GetCtrl("ShopAdvert")
        local adInfo = shopAdvertCtrl.model:GetAdInfo()
        local miniPoint = shopAdvertCtrl.model:GetMiniPoint()
        shopAdvertCtrl.view:UpdateAdTipInfo(adInfo)
        shopAdvertCtrl.view:UpdateMiniPoint(miniPoint)
        local partInfo = shopAdvertCtrl.model:GetBuyPartInfo()
        if partInfo then
          shopAdvertCtrl.view:UpdateMsgboxBtnText(partInfo.Cost, miniPoint)
        end
        shopAdvertCtrl:ReqReportWatchAd()
        if isLottery then
          standReportEvent("22", "SHOP_WELFARE_SHOP", "WatchAD", "ad_complete", {
            standby1 = adInfo.playAdMaxNum,
            standby2 = adInfo.playAdNum
          })
        else
          standReportEvent("22", "SHOP_WELFARE_DRAW", "WatchAD", "ad_complete", {
            standby1 = adInfo.playAdMaxNum,
            standby2 = adInfo.playAdNum
          })
        end
        standReportEvent("22", "SHOP_WELFARE_BUYCONFIRM", "GetMiniPoint", "ad_complete", {
          standby1 = adInfo.playAdMaxNum,
          standby2 = adInfo.playAdNum
        })
        local adType = 1
        if data.adPos == 14 then
          adType = 2
        elseif data.adPos == 16 then
          adType = 6
        end
        if isAgain then
          statisticaFunc(1302, id, 42, "", "", "", "", "", GetCurrentCSRoomId(), adType)
        elseif changePosId then
          statisticaFunc(1302, id, changePosId, "", "", "", "", "", GetCurrentCSRoomId(), adType)
        else
          statisticaFunc(1302, id, statisticsAdPos, "", "", "", "", "", GetCurrentCSRoomId(), adType)
        end
      end)
    end
    
    local function adPlayFail(result)
      AD_StandReportEventResult("0", curAdPos, true, result)
    end
    
    ad_data_new.curADCallBack = adPlayFinish
    ad_data_new.curADFailedCallBack = adPlayFail
    ad_data_new.curAdCallData = {adPos = curAdPos}
    GetInst("AdService"):Ad_StartPlay(curAdPos, function()
      local isSuccess = Advertisement:request(curWatchADType, id, curAdPos)
      AD_StandReportEventActive("0", curAdPos)
      if isSuccess == 1 then
        statisticaFunc(42092, get_game_lang(), 1, adBtnId)
      else
        statisticaFunc(42092, get_game_lang(), 2, adBtnId)
        GameRewardFrameSetMafBtnExtend(nil)
      end
    end)
  else
    local curAdPos = t_ad_data.getCanShowAdPosByList(adInfo.newAdPos)
    curAdPos = curAdPos or adInfo.adPosition
    statisticsAdPos = statisticsAdPos or curAdPos
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(curAdPos)
    if isAgain then
      statisticaFunc(1301, id, 42, "", "", "", GetCurrentCSRoomId())
    elseif changePosId then
      statisticaFunc(1301, id, changePosId, "", "", "", GetCurrentCSRoomId())
    else
      statisticaFunc(1301, id, statisticsAdPos, "", "", "", GetCurrentCSRoomId())
    end
    
    local function adPlayFinish(data)
      print("kgq adPlayFinish data", data)
      threadpool:wait(0)
      local adPlatform = {platform_id = id}
      AccountManager:ad_finish(data.adPos, adPlatform)
      AD_StandReportEventResult("0", data.adPos)
      self.view:UpdateAdTipInfo(self.model:GetAdInfo())
      self.view:UpdateMiniPoint(self.model:GetMiniPoint())
      local partInfo = self.model:GetBuyPartInfo()
      if partInfo then
        self.view:UpdateMsgboxBtnText(partInfo.Cost, self.model:GetMiniPoint())
      end
      self:ReqReportWatchAd()
      if isLottery then
        standReportEvent("22", "SHOP_WELFARE_SHOP", "WatchAD", "ad_complete", {
          standby1 = adInfo.playAdMaxNum,
          standby2 = adInfo.playAdNum
        })
      else
        standReportEvent("22", "SHOP_WELFARE_DRAW", "WatchAD", "ad_complete", {
          standby1 = adInfo.playAdMaxNum,
          standby2 = adInfo.playAdNum
        })
      end
      standReportEvent("22", "SHOP_WELFARE_BUYCONFIRM", "GetMiniPoint", "ad_complete", {
        standby1 = adInfo.playAdMaxNum,
        standby2 = adInfo.playAdNum
      })
      local adType = 1
      if data.adPos == 14 then
        adType = 2
      elseif data.adPos == 16 then
        adType = 6
      end
      if isAgain then
        statisticaFunc(1302, id, 42, "", "", "", "", "", GetCurrentCSRoomId(), adType)
      elseif changePosId then
        statisticaFunc(1302, id, changePosId, "", "", "", "", "", GetCurrentCSRoomId(), adType)
      else
        statisticaFunc(1302, id, statisticsAdPos, "", "", "", "", "", GetCurrentCSRoomId(), adType)
      end
    end
    
    local function adPlayFail(result)
      AD_StandReportEventResult("0", curAdPos, true, result)
    end
    
    t_ad_data.curADCallBack = adPlayFinish
    t_ad_data.curADFailedCallBack = adPlayFail
    t_ad_data.curAdCallData = {adPos = curAdPos}
    local isSuccess = Advertisement:request(curWatchADType, id, curAdPos)
    AD_StandReportEventActive("0", curAdPos)
    if isSuccess == 1 then
      statisticaFunc(42092, get_game_lang(), 1, adBtnId)
    else
      statisticaFunc(42092, get_game_lang(), 2, adBtnId)
      GameRewardFrameSetMafBtnExtend(nil)
    end
  end
end

function ShopAdvertCtrl:PlayAdBtnClicked(isAgain, changePosId, isNotClick, statisticsAdPos)
  self:PlayAd(isAgain, changePosId, isNotClick, statisticsAdPos)
  local adInfo = self.model:GetAdInfo()
  standReportEvent("22", "SHOP_WELFARE_SHOP", "WatchAD", "click", {
    standby1 = adInfo.playAdMaxNum,
    standby2 = adInfo.playAdNum
  })
  standReportEvent("22", "SHOP_WELFARE_SHOP", "WatchAD", "ad_play", {
    standby1 = adInfo.playAdMaxNum,
    standby2 = adInfo.playAdNum
  })
  standReportEvent("22", "SHOP_WELFARE_BUYCONFIRM", "GetMiniPoint", "ad_play", {
    standby1 = adInfo.playAdMaxNum,
    standby2 = adInfo.playAdNum
  })
  AD_StandReportEventShow("0", adInfo.adPosition, true, 1)
end

function ShopAdvertCtrl:GetPointBtnOnClick()
  self:PlayAdBtnClicked(nil, 43)
  local data = self.model:GetAdInfo()
  local taskCurCount = data.playAdNum
  local taskTotalCount = data.playAdMaxNum
  standReportEvent("22", "SHOP_WELFARE_BUYCONFIRM", "GetMiniPoint", "click", {standby1 = taskCurCount, standby2 = taskTotalCount})
end

function ShopAdvertCtrl:RotateBtnMouseDown()
  local actorView = self.view:GetActorView()
  self.model:SetActorRotateParamByKey("isDrag", false)
  self.model:SetActorRotateParamByKey("isRotate", false)
  self.model:SetActorRotateParamByKey("flag", false)
  self.model:SetActorRotateParamByKey("firstClick", true)
  self.model:SetActorRotateParamByKey("initModelViewAngle", actorView:getModelAngle())
  self.model:SetActorRotateParamByKey("posX", actorView:getActorPosX())
  self.model:SetActorRotateParamByKey("posY", actorView:getActorPosY())
  local argPosX = arg3
  local argPosY = arg4
  local posX = self.model:GetActorRotateParamByKey("posX")
  local posY = self.model:GetActorRotateParamByKey("posY")
  local actorParam = self.model:GetActorViewParam()
  if argPosX > posX - actorParam.actorOffsetPosX and argPosX < posX + actorParam.actorOffsetPosX and argPosY < posY and argPosY > posY - actorParam.actorOffsetPosY then
    if self.animTag then
      threadpool:kick(self.animTag)
      self.animTag = nil
    end
    if not self.animTag then
      self.animTag = threadpool:delay(4, function()
        local curAnimTabType = self.model:GetCurAnimTabType()
        if curAnimTabType == 0 then
          self.view:StopAnim(actorParam.randomAnimId1)
          self.view:StopAnim(actorParam.randomAnimId2)
        end
      end)
    end
  end
end

function ShopAdvertCtrl:RotateBtnMouseMove()
  local actorView = self.view:GetActorView()
  local actorRotateParam = self.model:GetActorRotateParam()
  if not actorRotateParam.initModelViewAngle then
    actorRotateParam.initModelViewAngle = actorView:getModelAngle()
  end
  local posX = actorView:getActorPosX()
  local posY = actorView:getActorPosY()
  local height = actorView:GetRealHeight()
  local width = actorView:GetRealWidth()
  if actorRotateParam.firstClick and math.abs(arg4 - arg2) > math.abs(arg3 - arg1) then
    actorRotateParam.isVertical = true
    actorRotateParam.firstClick = false
  elseif actorRotateParam.firstClick and math.abs(arg4 - arg2) < math.abs(arg3 - arg1) then
    actorRotateParam.isVertical = false
    actorRotateParam.firstClick = false
  end
  if actorRotateParam.isVertical == false and arg1 > posX - height and arg1 < posX + height and arg2 > posY - width and arg2 < posY + width then
    local angleX = (arg1 - arg3) / 2
    angleX = angleX + actorRotateParam.initModelViewAngle.xAngle
    actorView:setModelAngle(true, angleX, actorRotateParam.initModelViewAngle.yAngle, 0)
    actorRotateParam.isRotate = true
  end
end

function ShopAdvertCtrl:RotateBtnMouseDownUpdate()
  if arg1 < 1 then
    return
  end
  local actorRotateParam = self.model:GetActorRotateParam()
  if not actorRotateParam.isRotate then
    if actorRotateParam.isDrag then
      actorRotateParam.isRotate = false
      actorRotateParam.isDrag = true
    else
      actorRotateParam.isRotate = false
      actorRotateParam.isDrag = true
      actorRotateParam.x = arg3
      actorRotateParam.y = arg4
    end
  end
end

function ShopAdvertCtrl:RotateBtnMouseUp()
  self.model:SetActorRotateParamByKey("isDrag", false)
  self.model:SetActorRotateParamByKey("isRotate", false)
  self.model:SetActorRotateParamByKey("isVertical", false)
  self.model:SetActorRotateParamByKey("firstClick", true)
end

function ShopAdvertCtrl:RefreshForUseSkin(param)
  self.view:RefreshPartListView(true)
end

function ShopAdvertCtrl:ListViewCellAtIndex(index)
  return self.view:ListViewCellAtIndex(index)
end

function ShopAdvertCtrl:NumberOfCellsInListView()
  local tabIndex = self.model:GetSelectTabIndex()
  local number = self.model:GetTabCellNumber(tabIndex)
  return number
end

function ShopAdvertCtrl:ListViewCellSizeForIndex(index)
  local def = self.model:GetListViewParam()
  local cellIndex = math.mod(index, def.cellCountOfRow)
  def.width = self.view:GetPartListView():GetRealWidth2()
  def.offsetX = math.modf(def.width / def.cellCountOfRow)
  def.startOffsetX = math.modf((def.width + def.offsetX - def.cellWidth - def.offsetX * def.cellCountOfRow) / 2)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end

function ShopAdvertCtrl:UpdateCell(index)
  index = index + 1
  if index == 1 and self.model:GetFreeGift() then
    local task_id = self.model:GetFreeGift().id
    local hasRedDot = ns_ma.reward_list[task_id] and ns_ma.reward_list[task_id].stat == 1 or false
    if hasRedDot then
      local dataType = NewRedDotConst.E_DataType.ShopAdvertFreeBag
      NewRedDotMgr:UpdateRedDotItem(dataType)
      NewRedDotMgr:RefreshRedDot(dataType)
    end
    return self.view:UpdateFreeBagCell(hasRedDot)
  end
  local tabIndex = self.model:GetSelectTabIndex()
  local partInfo = self.model:GetPartIndex(index)
  if tabIndex == 2 then
    local tryOnSkinParts = self.model:GetTryOnSkinParts()
    return self.view:UpdateCell(tabIndex, index, partInfo, tryOnSkinParts)
  else
    local selcetInfo = self.model:GetTabSelect(tabIndex)
    return self.view:UpdateCell(tabIndex, index, partInfo, selcetInfo)
  end
end

function ShopAdvertCtrl:UpdateCellUI(index, selcet)
  local tabIndex = self.model:GetSelectTabIndex()
  local listView = self.view:GetPartListView()
  if tabIndex == 2 then
    local cell = listView:cellAtIndex(index)
    if selcet == nil then
      local partInfo = self.model:GetPartIndex(index + 1)
      local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partInfo.Avatar)
      if partDef then
        local tryOnSkinParts = self.model:GetTryOnSkinParts()
        local tryOnPartDef = tryOnSkinParts[partDef.Part]
        if cell and tryOnPartDef and partDef.ModelID == tryOnPartDef.ModelID then
          self.view:UpdatePartCellUI(true, cell)
        elseif cell then
          self.view:UpdatePartCellUI(false, cell)
        end
      end
    elseif cell then
      self.view:UpdatePartCellUI(selcet, cell)
    end
  else
    local partInfo = self.model:GetPartIndex(index)
    local selcetInfo = self.model:GetTabSelect(tabIndex)
    if selcetInfo and partInfo.ItemID == selcetInfo.ItemID then
      self.model:SetTabSelect(tabIndex, nil)
      index = -1
    else
      self.model:SetTabSelect(tabIndex, partInfo)
    end
    local number = self.model:GetTabCellNumber(tabIndex)
    for i = 1, number do
      local cell = listView:cellAtIndex(i - 1)
      if cell then
        if index == i then
          self.view:UpdatePartCellUI(true, cell)
        elseif not self.model:GetFreeGift() or i ~= 1 then
          self.view:UpdatePartCellUI(false, cell)
        end
      end
    end
  end
end

function ShopAdvertCtrl:TryOnSkinPart(partDef, tag)
  if not partDef then
    return
  end
  local shieldIndexs = self.model:SetTryOnSkinPart(true, partDef.Part, partDef.ModelID, tag)
  for i = 1, #shieldIndexs do
    local shieldIndex = shieldIndexs[i]
    local partInfo = self.model:GetPartIndex(shieldIndex)
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partInfo.Avatar)
    if partDef then
      local tryOnSkinParts = self.model:GetTryOnSkinParts()
      local tryOnPartDef = tryOnSkinParts[partDef.Part]
      if tryOnPartDef and partDef.ModelID == tryOnPartDef.ModelID then
        self:UpdateCellUI(shieldIndex - 1, true)
      else
        self:UpdateCellUI(shieldIndex - 1, false)
      end
    end
  end
  local animId = self.model:GetAnims(partDef.Part)
  if animId then
    local actorView = self.model:GetActorViewParam()
    self.view:GetActor():stopAllAnim()
    self.view:GetActor():playAnimBySeqId(animId)
    self.view:GetActor():playAnimBySeqId(actorView.actorAnimId)
  end
  local shopCtrl = self.model:GetIncomingParam().shopCtrl
  shopCtrl:UseSkin(2, {
    id = partDef.ModelID,
    body = self.view:GetActor(),
    actorView = self.view:GetActorView(),
    isUse = true
  })
  self:CheckSkinPartScale()
end

function ShopAdvertCtrl:TakeOffSkinPart(partDef, tag)
  if not partDef then
    return
  end
  self.model:SetTryOnSkinPart(false, partDef.Part, partDef.ModelID, tag)
  local shopCtrl = self.model:GetIncomingParam().shopCtrl
  shopCtrl:UseSkin(2, {
    type = partDef.Part,
    body = self.view:GetActor(),
    isUse = false
  })
  self:CheckSkinPartScale()
end

function ShopAdvertCtrl:CheckSkinPartScale()
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local scaleRatio = 1
  for k, v in pairs(tryOnSkinParts) do
    if v.Resize and tonumber(v.Resize) > 0 and scaleRatio > tonumber(v.Resize) then
      scaleRatio = v.Resize
    end
  end
  local actorView = self.model:GetActorViewParam()
  self.view:GetActor():setScale(actorView.actorScale * scaleRatio)
end

function ShopAdvertCtrl:Show()
  self.view:AttachAllActor()
  self.model:SkinSort()
  self.model:AvatarSort()
  self.view:RefreshPartListView(true)
  self.view:UpdateMiniPoint(self.model:GetMiniPoint())
  local adInfo = self.model:GetAdInfo()
  self.view:UpdateAdTipInfo(adInfo)
  self.define.isRunTimeThread = true
  self:timeTick()
  local curWatchADType, id
  if IsAdUseNewLogic(adInfo.adPosition) then
    curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(adInfo.adPosition)
  else
    curWatchADType, id = t_ad_data.getWatchADIDAndType(adInfo.adPosition)
  end
  statisticsGameEventNew(1300, id or "", adInfo.adPosition, "", "", "", GetCurrentCSRoomId())
  self.view:UpdateActor()
  self.define.isExposure = 1
  local tabType = self.model:GetCurTabType()
  self:ChangeTab(tabType)
end

function ShopAdvertCtrl:Hide()
  self.view:DetachAllActor()
  self.define.isRunTimeThread = false
  local lotteryCtrl = GetInst("UIManager"):GetCtrl("ShopAdvertLottery")
  if lotteryCtrl then
    lotteryCtrl:Close()
  end
end

function ShopAdvertCtrl:timeTick()
  threadpool:work(function()
    local duration = 1
    while self.define.isRunTimeThread do
      self.view:UpdateTime(self:GetTimeStr())
      duration = duration - 1
      if self.define.playBtnisEnable == false and duration == 0 then
        self.view:UpdateAdTipInfo(self.model:GetAdInfo())
      end
      if duration <= 0 then
        duration = 1
      end
      if 0 < self.define.isExposure then
        if self.define.isExposure == 2 then
          statisticsGameEventNew(42091, get_game_lang())
          self.define.isExposure = -1
        elseif self.define.isExposure == 4 then
          statisticsGameEventNew(42096, get_game_lang(), 1)
          self.define.isExposure = -1
        elseif self.define.isExposure == 6 then
          statisticsGameEventNew(42096, get_game_lang(), 2)
          self.define.isExposure = -1
        elseif self.define.isExposure == 8 then
          statisticsGameEventNew(42096, get_game_lang(), 3)
          self.define.isExposure = -1
        elseif self.define.isExposure == 10 then
          statisticsGameEventNew(42096, get_game_lang(), 4)
          self.define.isExposure = -1
        elseif self.define.isExposure == 10 then
          statisticsGameEventNew(42096, get_game_lang(), 5)
          self.define.isExposure = -1
        end
        if 0 < self.define.isExposure then
          self.define.isExposure = self.define.isExposure + 1
        end
      end
      threadpool:wait(1)
    end
  end)
end

function ShopAdvertCtrl:GetTimeStr()
  local time = os.time()
  local countdown = self.define.updateTime - time
  if countdown < 0 then
    self.define.updateTime = -1
    if self.define.isFilterAndSortPart == true then
      self.define.isFilterAndSortPart = false
      self:FilterAndSortPart()
      self.define.isFilterAndSortPart = false
      WWW_file_minidian_config()
      self:FilterAndSortPart()
    else
      self.define.listDataTickRefresh = self.define.listDataTickRefresh - 1
      if 0 > self.define.listDataTickRefresh then
        self.define.isFilterAndSortPart = true
        self.define.listDataTickRefresh = 15
      end
    end
    local text = GetS(30100, "00:00:00")
    return text
  end
  local day_s = 86400
  local day = math.modf(countdown / day_s)
  local hd = math.fmod(countdown, day_s)
  local h = math.modf(hd / 3600)
  local md = math.fmod(hd, 3600)
  local m = math.modf(md / 60)
  local s = math.fmod(md, 60)
  local dayText = GetS(3118)
  local time = ""
  if 0 < day then
    time = day .. dayText
  end
  if 9 < h then
    time = time .. h .. ":"
  elseif 0 < h then
    time = time .. "0" .. h .. ":"
  else
    time = time .. "00:"
  end
  if 9 < m then
    time = time .. m .. ":"
  elseif 0 < m then
    time = time .. "0" .. m .. ":"
  else
    time = time .. "00:"
  end
  if 9 < s then
    time = time .. s
  elseif 0 < m then
    time = time .. "0" .. s
  else
    time = time .. "00"
  end
  local text = GetS(30100, time)
  return text
end

function ShopAdvertCtrl:TabBtnClicked()
  local tabType = this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  if tabType ~= curTabType then
    self:ChangeTab(tabType)
  end
  if tabType == self.define.tabType.shop then
    standReportEvent("22", "SHOP_WELFARE_FRAME", "WelfareShop", "click")
  elseif tabType == self.define.tabType.lottery then
    standReportEvent("22", "SHOP_WELFARE_FRAME", "WelfareDraw", "click")
  end
end

function ShopAdvertCtrl:ChangeTab(tabType)
  self.view:HidePage(self.define.tabType.shop)
  self.model:SetCurTabType(tabType)
  self.view:UpdateTab(tabType)
  if tabType == self.define.tabType.shop then
    HideMTipsInfo()
    self.view:RefreshGuide(self.model:GetAdInfo())
    self.view:ShowWelfareShopPage()
    self.view:InitActor(self.model:GetActorViewParam())
    self:RefreshShopTabRedTag()
    standReportEvent("22", "SHOP_WELFARE_SHOP", "-", "view")
    standReportEvent("22", "SHOP_WELFARE_SHOP", "WatchAD", "view")
    standReportEvent("22", "SHOP_WELFARE_SHOP", "Cleanup", "view")
    standReportEvent("22", "SHOP_WELFARE_SHOP", "Question", "view")
    standReportEvent("22", "SHOP_WELFARE_SHOP", "ConsumeReward", "view")
    local position_id = 26
    AD_StandReportEventShow("0", position_id, false, 1)
  end
  local lotteryCtrl = GetInst("UIManager"):GetCtrl("ShopAdvertLottery")
  if tabType == self.define.tabType.lottery then
    GetInst("UIManager"):Open("ShopAdvertLottery")
    if lotteryCtrl then
      lotteryCtrl:Open()
      local curDay = tonumber(os.date("%Y%m%d", os.time()))
      local count = tonumber(getkv("lottery_tab_redtag")) or curDay
      setkv("lottery_tab_redtag", count + 1)
      self:RefreshLotteryRedTag()
    end
  elseif lotteryCtrl then
    GetInst("UIManager"):Close("ShopAdvertLottery")
  end
end

function ShopAdvertCtrl:ReqReportWatchAd()
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "report_watch_ads"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  print("qiwi ReqReportWatchAd:", url)
  ns_http.func.rpc(url, function(ret)
    print("qiwi ReqReportWatchAd Rsp:", ret)
    if not ret or not ret[1] then
      print("error:ret or ret[1] is nil!")
      return
    elseif ret[1].ret == 0 then
      self:RefreshShopTabRedTag()
    elseif ret[1].ret ~= 0 then
    end
  end, nil, nil, true, true)
end

function ShopAdvertCtrl:ReqMiniPointTaskInfos()
  ShowLoadLoopFrame(true, "ReqMiniPointTaskInfos")
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "get_cost_minidot_award_info"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  print("qiwi ReqMiniPointTaskInfos:", url)
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false, "ReqMiniPointTaskInfos")
    print("qiwi ReqMiniPointTaskInfos Rsp:", ret)
    if not ret or not ret[1] then
      print("error: ReqMiniPointTaskInfos ret or ret[1] is nil!")
      return
    elseif ret[1].ret == 0 then
      getglobal("ShopAdvertPage1ActorConsumeGiftBtn"):Show()
      self.model:UpdateTaskAwardProgress(ret)
      self.view:UpdateTaskInfo(ret)
      self:RefreshShopTabRedTag()
    elseif ret[1].ret ~= 0 then
      if not TipsByHttpTimeCheckError(ret[1].ret) then
        ShowGameTipsWithoutFilter(ret[1].msg)
      end
      if ret[1].ret == -7 then
        getglobal("ShopAdvertPage1ActorConsumeGiftBtn"):Hide()
        self.view:SetTaskAwardPanelVisible(false)
      end
    end
  end, nil, nil, true, true)
end

function ShopAdvertCtrl:ReqGetMiniPointTaskReward(taskIdx)
  ShowLoadLoopFrame(true, "ReqGetMiniPointTaskReward")
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "receive_minidot_award",
    taskidx = taskIdx
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  print("qiwi ReqGetMiniPointTaskReward:", url)
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false, "ReqGetMiniPointTaskReward")
    print("qiwi ReqGetMiniPointTaskReward Rsp:", ret)
    if not ret or not ret[1] then
      print("error:ret or ret[1] is nil!")
      return
    elseif ret[1].ret == 0 then
      local awardid = self.model:GetTaskAwardIDByTaskIdx(taskIdx)
      local awardDef = self.model:GetTaskAwardDataByID(awardid)
      SetGameRewardFrameInfo(GetS(3160), {
        {
          id = self.model:GetTaskAwardItemIDByTaskIdx(taskIdx),
          num = awardDef.num
        }
      }, "")
      self.model:UpdateTaskAwardProgress(ret)
      self.view:UpdateTaskInfo(ret)
      self:RefreshShopTabRedTag()
    elseif ret[1].ret == -36 then
      ShowGameTipsWithoutFilter(GetS(70591))
    elseif ret[1].ret == -37 then
      ShowGameTipsWithoutFilter(GetS(70590))
    elseif not TipsByHttpTimeCheckError(ret[1].ret) then
      ShowGameTipsWithoutFilter(ret[1].msg)
    end
  end, nil, nil, true, true)
end

function ShopAdvertCtrl:ReqReportMiniPointCost(cost)
  ShowLoadLoopFrame(true, "ReqReportMiniPointCost")
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "deduct_minidian",
    cost = cost
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  print("qiwi ReqReportMiniPointCost:", url)
  ns_http.func.rpc(url, function(ret)
    ShowLoadLoopFrame(false, "ReqReportMiniPointCost")
    print("qiwi ReqReportMiniPointCost Rsp:", ret)
    if not ret or not ret[1] then
      print("error:ret or ret[1] is nil!")
      return
    elseif ret[1].ret == 0 then
    elseif ret[1].ret ~= 0 then
      print(ret[1].msg)
    end
  end, nil, nil, true, true)
end

function ShopAdvertCtrl:UpdateTaskAwardItemList(data)
end

function ShopAdvertCtrl:ConsumeGiftAwardBtn_OnClicked()
  self:ReqMiniPointTaskInfos()
  self.view:SetTaskAwardPanelVisible(true)
  standReportEvent("22", "SHOP_WELFARE_SHOP", "ConsumeReward", "click")
  local refreshDay = math.ceil(self.model:GetTaskAwardLeftRefreshTime() / 60 / 60 / 24)
  standReportEvent("22", "SHOP_WELFARE_CONSUMEREWARD", "-", "view", {standby1 = refreshDay})
end

function ShopAdvertCtrl:TaskAwardPanelClose_OnClick()
  self.view:SetTaskAwardPanelVisible(false)
end

function ShopAdvertCtrl:GetAward_OnClicked()
  local taskIdx = this:GetClientID()
  self:ReqGetMiniPointTaskReward(taskIdx)
  local costType = self:GetTaskAwardNeedCostType()
  local data = self:GetTaskAwardProgressData(taskIdx)
  local awardid = data.awardid
  local awardDef = self:GetTaskAwardDataByID(awardid)
  local taskCurCount = data.curNum
  local taskTotalCount = data.needNum
  standReportEvent("22", "SHOP_WELFARE_CONSUMEREWARD", "Receive", "click", {
    slot = taskIdx,
    standby1 = awardDef.itemId,
    standby2 = costType,
    standby3 = taskCurCount .. "/" .. taskTotalCount
  })
end

function ShopAdvertCtrl:TaskAwardHelpBtn_OnClicked()
  getglobal("ShopAdvertHelpFrame"):Show()
  getglobal("ShopAdvertHelpFrameTitleName"):SetText(GetS(30111))
  getglobal("ShopAdvertHelpFrameBoxContent"):SetText(GetS(30119), 73, 70, 63)
end

function ShopAdvertCtrl:TaskAwardItem_OnClicked()
  local index = this:GetClientID()
  local itemId = this:GetClientUserData(0)
  local costType = self:GetTaskAwardNeedCostType()
  local data = self:GetTaskAwardProgressData(index)
  local awardid = data.awardid
  local awardDef = self:GetTaskAwardDataByID(awardid)
  local taskCurCount = data.curNum
  local taskTotalCount = data.needNum
  SetMTipsInfo(-1, this:GetName(), true, itemId)
  standReportEvent("22", "SHOP_WELFARE_CONSUMEREWARD", "PropButton", "click", {
    slot = index,
    standby1 = awardDef.itemId,
    standby2 = costType,
    standby3 = taskCurCount .. "/" .. taskTotalCount
  })
end

function ShopAdvertCtrl:OnUpdate()
  self.view:OnUpdate()
end

function ShopAdvertCtrl:OnTaskAwardUpdate()
  self.view:OnTaskAwardFrameUpdate()
end

function ShopAdvertCtrl:GetTaskAwardProgressData(taskIdx)
  return self.model:GetTaskAwardProgressData(taskIdx)
end

function ShopAdvertCtrl:GetTaskAwardNeedCostType()
  return self.model:GetTaskAwardNeedCostType()
end

function ShopAdvertCtrl:GetTaskAwardDataByID(awardid)
  return self.model:GetTaskAwardDataByID(awardid)
end

function ShopAdvertCtrl:GetTaskAwardLeftRefreshTime()
  return self.model:GetTaskAwardLeftRefreshTime()
end

function ShopAdvertCtrl:GetAdInfo()
  return self.model:GetAdInfo()
end
