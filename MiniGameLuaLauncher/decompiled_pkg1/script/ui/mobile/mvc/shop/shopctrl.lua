local ShopCtrl = Class("ShopCtrl", ClassList.UIBaseCtrl)

function ShopCtrl:Create(param)
  return ClassList.ShopCtrl.new(param)
end

function ShopCtrl:Init(param)
  self.define.title = GetS(3745)
  self.define.entryType = {
    none = 0,
    miniLobby = 1,
    homeChest = 2,
    lobby = 3,
    GoldenFruitDetail = 4,
    ResourceShop = 5,
    playerCenter = 6,
    HomelandShop = 7,
    HomelandBackpack = 8,
    noviceWelfare = 9,
    ShopAdNpc = 10,
    inGame = 100
  }
  self.define.newtabs = {}
  self.define.tab_enum = {
    commend = 1,
    subscription = 2,
    gashapon = 3,
    skinLib = 4,
    weapon = 5,
    customSkinLib = 6,
    debris = 7,
    advert = 8,
    role = 9,
    recharge = 10,
    preferential = 11,
    warehouse = 99,
    gashaponCheap = 301,
    gashaponExpensive = 302,
    mountsMall = 303,
    customSkinLibSub = 601,
    ownedCustomSkinLib = 602,
    recommendSkinLib = 603,
    debrisMounts = 701,
    debrisRole = 702,
    wealfareShop = 801,
    wealfareLottery = 802,
    gift = 1101,
    item = 1102,
    sprayPaint = 1103
  }
  self.define.subTabGashapon = {}
  self.define.tabType = GetInst("ShopDataManager"):getTabData()
  self.define.tabsDefine = {
    [self.define.tab_enum.commend] = {
      index = 1,
      tag = "MiniUIShopCommend",
      bHide = false,
      nameID = 191,
      icon = "icon_recommend_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.commend,
      isFgui = true,
      isClearRes = true,
      file = "MiniUIShopCommend",
      pkgpath = "ShopCommend",
      package = {
        "MiniUIShopCommend"
      },
      fullScreen = {Type = "Normal"}
    },
    [self.define.tab_enum.subscription] = {
      index = 13,
      tag = "ShopSubscription",
      bHide = false,
      nameID = 6334,
      icon = "icon_subscribe_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.subscription
    },
    [self.define.tab_enum.gashapon] = {
      index = 14,
      tag = "gashaponCheap",
      bHide = false,
      nameID = 30069,
      icon = "icon_gambling_n",
      isFgui = true,
      isClearRes = true,
      file = "gashaponCheap",
      pkgpath = "ShopGashapon",
      package = {
        "ShopGashapon"
      },
      fullScreen = {Type = "Normal"},
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.gashapon
    },
    [self.define.tab_enum.skinLib] = {
      index = 2,
      tag = "ShopSkinLib",
      bHide = false,
      nameID = 3126,
      icon = "icon_dress_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.skinLib
    },
    [self.define.tab_enum.weapon] = {
      index = 17,
      tag = "ShopWeapon",
      bHide = false,
      nameID = 120200,
      icon = "icon_arms_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.weapon
    },
    [self.define.tab_enum.customSkinLib] = {
      index = 3,
      tag = "ShopCustomSkinLib",
      bHide = false,
      nameID = 9250,
      icon = "icon_custom_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.customSkinLib
    },
    [self.define.tab_enum.debris] = {
      index = 4,
      tag = "ShopMounts",
      bHide = false,
      nameID = 30202,
      icon = "icon_role_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.debris
    },
    [self.define.tab_enum.advert] = {
      index = 11,
      tag = "ShopAdvert",
      bHide = false,
      nameID = 30204,
      icon = "icon_tvgift_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.advert
    },
    [self.define.tab_enum.role] = {
      index = 5,
      tag = "ShopRole",
      bHide = true,
      nameID = 3127,
      icon = "icon_role_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.role
    },
    [self.define.tab_enum.recharge] = {
      index = 7,
      tag = "ShopRecharge",
      bHide = false,
      nameID = 3130,
      icon = "icon_recharge_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.recharge
    },
    [self.define.tab_enum.preferential] = {
      index = 12,
      tag = "ShopPreferential",
      bHide = false,
      nameID = 30203,
      icon = "icon_pack_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.preferential
    },
    [self.define.tab_enum.warehouse] = {
      index = 8,
      tag = "ShopWarehouse",
      bHide = false,
      order = self.define.tab_enum.warehouse
    },
    [self.define.tab_enum.debrisMounts] = {
      index = 22,
      rootTabId = 4,
      tag = "ShopMounts",
      bHide = false,
      nameID = 4788,
      icon = "icon_pet_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.debrisMounts
    },
    [self.define.tab_enum.debrisRole] = {
      index = 5,
      rootTabId = 4,
      tag = "ShopRole",
      bHide = false,
      nameID = 3127,
      icon = "icon_role_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.debrisRole
    },
    [self.define.tab_enum.gift] = {
      index = 9,
      rootTabId = 12,
      tag = "ShopGift",
      bHide = false,
      nameID = 30058,
      icon = "icon_pack_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.gift
    },
    [self.define.tab_enum.item] = {
      index = 6,
      rootTabId = 12,
      tag = "ShopItem",
      bHide = false,
      nameID = 3128,
      icon = "icon_prop_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.item
    },
    [self.define.tab_enum.sprayPaint] = {
      index = 21,
      rootTabId = 12,
      tag = "ShopSprayPaint",
      bHide = false,
      nameID = 30613,
      icon = "icon_Spraypaint_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.sprayPaint
    },
    [self.define.tab_enum.gashaponCheap] = {
      index = 19,
      tag = "gashaponCheap",
      bHide = false,
      nameID = 170112,
      icon = "icon_gambling_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      isFgui = true,
      isClearRes = true,
      file = "gashaponCheap",
      pkgpath = "ShopGashapon",
      package = {
        "ShopGashapon"
      },
      fullScreen = {Type = "Normal"},
      order = self.define.tab_enum.gashaponCheap
    },
    [self.define.tab_enum.gashaponExpensive] = {
      index = 20,
      tag = "gashaponExpensive",
      bHide = false,
      nameID = 170113,
      icon = "icon_gambling_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      isFgui = true,
      isClearRes = true,
      file = "gashaponCheap",
      pkgpath = "ShopGashapon",
      package = {
        "ShopGashapon"
      },
      fullScreen = {Type = "Normal"},
      order = self.define.tab_enum.gashaponExpensive
    },
    [self.define.tab_enum.mountsMall] = {
      index = 15,
      tag = "ShopMountsMall",
      bHide = false,
      nameID = 170114,
      icon = "icon_pet_n",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      order = self.define.tab_enum.mountsMall
    }
  }
  if ns_minidian_lottery_config and ns_minidian_lottery_config.lottery_tab and check_apiid_ver_conditions(ns_minidian_lottery_config.lottery_tab) then
    self.define.tabsDefine[self.define.tab_enum.wealfareShop] = {
      index = 28,
      rootTabId = 11,
      tag = "ShopAdvert",
      bHide = false,
      nameID = 30125,
      icon = "icon_tvgift_n",
      subTabIndex = 1,
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      needReport = true,
      order = self.define.tab_enum.wealfareShop
    }
    self.define.tabsDefine[self.define.tab_enum.wealfareLottery] = {
      index = 29,
      rootTabId = 11,
      tag = "ShopAdvert",
      bHide = false,
      nameID = 30126,
      icon = "icon_tvgift_n",
      subTabIndex = 2,
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      needReport = true,
      order = self.define.tab_enum.wealfareLottery
    }
  else
    self.define.tabsDefine[self.define.tab_enum.wealfareShop] = {
      index = 28,
      rootTabId = 11,
      tag = "ShopAdvert",
      bHide = false,
      nameID = 30125,
      icon = "icon_tvgift_n",
      subTabIndex = 1,
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      needReport = true,
      order = self.define.tab_enum.wealfareShop
    }
  end
  self:GetSkinCustomConfig()
  self.define.skinType = {
    none = 0,
    skin = 1,
    customSkinPart = 2,
    customSkin = 3,
    changeSkin = 4
  }
  self.define.buySkinType = {
    sevenDay = 0,
    thirtyDay = 1,
    forever = 2
  }
  self.define.days = {7, 30}
  self.define.ownedSkinTips = GetS(3119)
  self.define.ownedSkinTipsTime = 3
  self.define.costType = {
    none = 0,
    prop_exCoin = 1,
    coin = 2,
    prop = 3,
    bean = 4,
    prop_exBean = 5,
    exCode = 6,
    activityLimit = 7,
    point = 8,
    advert = 9
  }
  self.define.costName = {
    coin = GetS(74),
    bean = GetS(372),
    point = GetS(23042)
  }
  self.define.costId = {coin = 10002, bean = 10000}
  self.define.dayStr = GetS(3118)
  self.define.foreverStr = GetS(611)
  self.define.buyTips1 = 3801
  self.define.buyTips2 = 3802
  self.define.lackCoin1 = 453
  self.define.lackCoin2 = 456
  self.define.lackProp = 609
  self.define.lackBean = 4775
  self.define.lackTipsTime = 3
  self.define.partBuyFomart = 9254
  self.define.partBuyList = 9249
  self.define.partBuyLineOffset = 280
  self.define.partBuyLineHeight = 42
  self.define.partBuyErrorCode = {
    {17000, 9287},
    {4103, 9288},
    {-1, 9286}
  }
  self.define.viewRefresher = {
    none = 0,
    buySkin = 1,
    useSkin = 2,
    addWishList = 3
  }
  self.define.useSkinSuccess = 615
  self.define.useSkinFailed = 3865
  self.define.cancelUseSkin = 614
  self.define.useCustomSkinSuccess = 9284
  self.define.useCustomSkinFailed = 37
  self.define.cancelUseCustomSkin = 614
  self.define.useCustomSkinStatistics = 20002
  self.define.partCell = {
    minSize = {129, 129},
    maxSize = {132, 132}
  }
  self.REFrom = g_OverseaCusEnum and g_OverseaCusEnum.RewardExhibitionFrom or {}
  self.define.leftTabPlaneHeight = 476
  self.define.ResetCall = nil
  self.isLoadSortTabs = false
end

function ShopCtrl:InitSubTabData()
  self.define.subTabs = {}
  local tabData = GetInst("ShopConfig"):GetStoreTagOrder()
  if not (tabData and tabData.child_order) or not next(tabData.child_order) then
    tabData = GetInst("ShopConfig"):GetStoreTagOrderDefault()
  end
  local orderTag = tabData.child_order
  if orderTag then
    for key, ids in pairs(orderTag) do
      local _mainData = self.define.tabsDefine[key]
      self.define.subTabs[_mainData.index] = {}
      for _, value in ipairs(ids) do
        if self.define.tabsDefine[value] then
          self.define.tabsDefine[value].mainTabOrder = key
          self.define.tabsDefine[value].mainTabIndex = _mainData.index
          table.insert(self.define.subTabs[_mainData.index], self.define.tabsDefine[value])
        end
      end
    end
  end
end

function ShopCtrl:Start()
  print("ShopCtrl:Start")
  self.view:SetTitleText(self.define.title)
  self.view:HideHelpBtn()
  UITemplateBaseFuncMgr:registerFunc("ShopCloseBtn", function()
    self:CloseBtnClicked()
  end)
  self:initLeftPanelTabData()
  self:InitSubTabData()
  if isAbroadEvn() then
    local id = self:GetIdByTabType(self.define.tabType.advert)
    self.define.tabs[id].nameID = 1125
  end
  self:ShowPrizeDraw()
  self:ShowAdvertTab()
  self:ShowMiniCoinSubscriptionTab()
  self:ShowPayTab()
  self:ShowExclusiveTab()
  print("ShopCtrl:initLeftPanelTabData = ", self.define.tabs)
  local leftTabs = self:GetLeftTabs()
  self.view:InitLeftPanel(leftTabs)
  GetInst("ShopService"):DownloadSkinPartRes()
  self:Register()
  if self:IsShopTabCanShow(self.define.tabType.recharge) then
    self:ChangeTab(self.define.tabType.recharge, nil, nil, nil, true)
  end
  CustomMotionMgr:loadResCustomMotion()
  self.view:SetMiniPoint(self.model:GetMiniPoint())
  GetInst("ShopDataManager"):SetAllSinscriptionProductInfo()
end

function ShopCtrl:GetLeftTabs()
  local tabs = deep_copy_table(self.define.tabs)
  for k, v in pairs(tabs) do
    if v.order == 99 then
      table.remove(tabs, k)
      break
    end
  end
  return tabs
end

function ShopCtrl:ShowPrizeDraw()
  local id = self:GetIdByTabType(self.define.tabType.gashapon)
  if self.define.tabs[id] then
    local Config = GetInst("ShopConfig"):GetCfgByKey("prizeDraw")
    print("ShowPrizeDraw config is", Config)
    if not Config then
      self.define.tabs[id].bHide = true
      return
    end
    if if_show_shop_subTabGashapon() then
      self.define.tabs[id].bHide = false
      self.define.tabs[id].nameID = 30069
    else
      if Config.Gashapon and Config.Gashapon == 1 and check_apiid_ver_conditions(Config) then
        self.define.tabs[id].bHide = false
      else
        self.define.tabs[id].bHide = true
        return
      end
      self.define.tabs[id].nameID = 32523
    end
  end
end

function ShopCtrl:initLeftPanelTabData(isRefresh)
  local ok, sortTabs = GetInst("ShopDataManager"):SortShopLeftPanelTabs(self.define.tabsDefine)
  print("\229\149\134\229\159\142\233\161\181\231\173\190\229\174\154\228\185\137 sortTabs=", sortTabs)
  self.define.tabs = sortTabs
  if ok then
    self.isLoadSortTabs = true
    if isRefresh then
      local leftTabs = self:GetLeftTabs()
      self.view:InitLeftPanel(leftTabs)
    end
  end
end

function ShopCtrl:Refresh()
  GetInst("ShopConfig"):CheckFreeBagConfig(ns_ma.skin_freegift, "skin_freegift")
  GetInst("ShopConfig"):CheckFreeBagConfig(ns_ma.advert_freegift, "advert_freegift")
  self:addRedDotListeners()
  if not self.isLoadSortTabs then
    self:initLeftPanelTabData()
    print("ShopCtrl:Refresh initLeftPanelTabData again.")
  end
  self:ShowPrizeDraw()
  self:ShowAdvertTab()
  self:ShowMiniCoinSubscriptionTab()
  self:ShowPayTab()
  self:ShowExclusiveTab()
  local leftTabs = self:GetLeftTabs()
  self.view:InitLeftPanel(leftTabs)
  self:InitSubTabData()
  self.view:InitSubTabGashaponPanel()
  self.view:InitSubTabPanel()
  local incomingParam = self.model:GetIncomingParam()
  self.define.lastMiniCoin = AccountManager:getAccountData():getMiniCoin()
  self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  self.view:SetMiniBeanText(AccountManager:getAccountData():getMiniBean())
  self.view:ManageOnlineShopBtn()
  self.view:ManageMiniLottery()
  self.view:SetMiniPoint(self.model:GetMiniPoint())
  self.view:ShowLastView(false, incomingParam.entryType)
  local tabType = self.model:GetCurTabType()
  if incomingParam and incomingParam.tabType and self:IsHaveTab(incomingParam.tabType) then
    tabType = incomingParam.tabType
  else
    local firstTabType = self:GetShopFirstTabType()
    tabType = firstTabType or self.define.tabType.commend
  end
  self:OnTabRedDotCancel(tabType, incomingParam and incomingParam.param)
  self:ChangeTab(tabType, nil, incomingParam and incomingParam.param)
  if self.releaseTag then
    threadpool:kick(self.releaseTag)
    self.releaseTag = nil
  end
  statisticsGameEventNew(650, "NewStoreFrame")
  self.view:UpdateShopInfoFrame()
  self:OnHandleFirtsEnterShop()
  self:initMiniLotteryLinksData()
  self:RequbscriptionStatus()
  self:ReportShopViewEvent()
  threadpool:work(function()
    GetInst("UserTaskInterface"):UserTaskEventReport("StoreBrowse", 1)
  end)
  GetInst("UserTaskInterface"):OnOpenShop()
  GetInst("SkinDiscountManager"):AutoUseSkinDiscount()
  local leftPanel = getglobal("ShopLeftPanel")
  leftPanel:setCurOffsetY(leftPanel:getCurOffsetY() + 1)
  if getglobal("WaterMark"):IsShown() and ClientCurGame and ClientCurGame:isInGame() then
    getglobal("WaterMark"):Hide()
  end
end

function ShopCtrl:ReportShopViewEvent()
  standReportEvent("22", "SHOP_TOP", "-", "view")
  standReportEvent("22", "SHOP_TOP", "SurroundingShopMall", "view")
  standReportEvent("22", "SHOP_TOP", "MiniBoxDrawing", "view")
  standReportEvent("22", "SHOP_TOP", "MiniCoin", "view", {
    standby1 = AccountManager:getAccountData():getMiniCoin()
  })
  standReportEvent("22", "SHOP_TOP", "MiniBean", "view", {
    standby1 = AccountManager:getAccountData():getMiniBean()
  })
  standReportEvent("22", "SHOP_TOP", "MiniPoint", "view", {
    standby1 = self.model:GetMiniPoint()
  })
  standReportEvent("22", "SHOP_TOP", "WiFi", "view")
  standReportEvent("22", "SHOP_TOP", "Close", "view")
  standReportEvent("22", "SHOP_LEFT_TAB", "-", "view")
  for i, v in pairs(self.define.tabs) do
    if v.bHide ~= true then
      self:ReportTabEvent(v.index, "view")
    end
  end
end

function ShopCtrl:ReportTabEvent(tabType, event_code, isBtnClick)
  if event_code == "click" and not isBtnClick then
    return
  end
  local defTabType = self.define.tabType
  local tapeTypeEvent = {
    [defTabType.commend] = "Recommend",
    [defTabType.skinLib] = "Skin",
    [defTabType.customSkinLib] = "Avatar",
    [defTabType.mounts] = "Fragment",
    [defTabType.recharge] = "Recharge",
    [defTabType.warehouse] = "StoreHouse",
    [defTabType.prizeDraw] = "Gashapon",
    [defTabType.advert] = "Welfare",
    [defTabType.preferential] = "Preference",
    [defTabType.subscription] = "Subscribe",
    [defTabType.gashaponCheap] = "Dreambox",
    [defTabType.gashaponExpensive] = "starsbox",
    [defTabType.weapon] = "Weapon"
  }
  if not tapeTypeEvent[tabType] then
    print("warning: \230\137\190\228\184\141\229\136\176\230\140\135\229\174\154\231\154\132\228\186\139\228\187\182:", tabType)
    return
  end
  if event_code == "view" and (tabType == defTabType.gashaponCheap or tabType == defTabType.gashaponExpensive or tabType == defTabType.mountsMall) then
    return
  end
  standReportEvent("22", "SHOP_LEFT_TAB", tapeTypeEvent[tabType], event_code)
end

function ShopCtrl:SetShopResetCall(call)
  self.define.ResetCall = call
end

function ShopCtrl:Reset()
  if self.define.ResetCall then
    self.define.ResetCall()
    self.define.ResetCall = nil
  end
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.param and incomingParam.param.callback then
    incomingParam.param.callback()
  end
end

function ShopCtrl:ClearCache()
  for i, v in pairs(self.define.tabs) do
    local aTag = v.tag
    if aTag then
      local tagCtrl = GetInst("UIManager"):GetCtrl(aTag)
      if tagCtrl and tagCtrl.ClearCache then
        tagCtrl:ClearCache()
      end
    end
  end
  self.model:ClearTabOpenList()
  self.model:SetCurTabType(self.define.tabType.none)
  UIActorBodyManager:releaseActorBodyWithoutAvatar()
  if not self.releaseTag then
    self.releaseTag = threadpool:delay(10, function()
      if not GetInst("UIManager"):GetCtrl("Shop", "uiCtrlOpenList") then
        local seatInfos = GetInst("ShopDataManager"):GetSkinSeatInfos()
        for i = 1, #seatInfos do
          local aTypeSeatInfos = seatInfos[i]
          for j = 1, #aTypeSeatInfos do
            local aSeatInfo = aTypeSeatInfos[j]
            if aSeatInfo and aSeatInfo.id then
              UIActorBodyManager:releaseAvatarBody(aSeatInfo.id)
            end
          end
        end
      end
    end)
  end
  local prizeCtrl = GetInst("UIManager"):GetCtrl("ShopPrizeDraw")
  if prizeCtrl then
    local ModelID = prizeCtrl:GetAvatarModelID()
    UIActorBodyManager:releaseAvatarBody(ModelID)
  end
end

function ShopCtrl:Register()
  self:RegisterEvent("GIE_POKEDEX_CHANGE")
  self:AddGameEvent()
  
  local function updateMiniPointCallback(data)
    local t = type(data)
    if t == "number" and not GetInst("MiniUIManager"):IsShown("ActivityTimeLimitRecharge") then
      SetGameRewardFrameInfo(GetS(3403), {
        {id = 10009, num = data}
      }, "")
    end
    if AccountManager.data_update then
      AccountManager:data_update()
    end
    local point = self.model:GetMiniPoint()
    self.view:SetMiniPoint(point)
    self.view:ShowMiniPointAnim(point)
    if GetInst("UIManager"):GetCtrl("ShopSkinDisplay") then
      GetInst("UIManager"):GetCtrl("ShopSkinDisplay"):UpdateMiniPoint()
    end
    if GetInst("UIManager"):GetCtrl("ShopMounts") then
      GetInst("UIManager"):GetCtrl("ShopMounts"):RefreshMiniBeanOrMiniPoint()
    end
    if GetInst("UIManager"):GetCtrl("ShopAdvertLottery") then
      GetInst("UIManager"):GetCtrl("ShopAdvertLottery"):UpdateMiniPoint()
    end
  end
  
  local function expendMiniPointCallback()
    if AccountManager.data_update then
      AccountManager:data_update()
    end
    local point = self.model:GetMiniPoint()
    self.view:SetMiniPoint(point)
    self.view:ShowMiniPointAnim(point)
    if GetInst("UIManager"):GetCtrl("ShopSkinDisplay") then
      GetInst("UIManager"):GetCtrl("ShopSkinDisplay"):UpdateMiniPoint()
    end
    if GetInst("UIManager"):GetCtrl("ShopMounts") then
      GetInst("UIManager"):GetCtrl("ShopMounts"):RefreshMiniBeanOrMiniPoint()
    end
    if GetInst("UIManager"):GetCtrl("ShopAdvertLottery") then
      GetInst("UIManager"):GetCtrl("ShopAdvertLottery"):UpdateMiniPoint()
    end
  end
  
  if AccountManager and type(AccountManager.service) == "table" then
    AccountManager.service:listento("adpoint.update", updateMiniPointCallback)
    AccountManager.service:listento("adpoint.update_rm", expendMiniPointCallback)
  end
end

function ShopCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MiniBeanChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniBeanChange, context)
    arg1 = GameEventType.MiniBeanChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.PokedexChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PokedexChange, context)
    arg1 = GameEventType.PokedexChange
    self:HandleEvent()
  end)
end

function ShopCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if arg1 == "GIE_MINICOIN_CHANGE" then
    self.view:ShowMiniCoinAnim()
    if self.define.lastMiniCoin then
      if self.define.lastMiniCoin > AccountManager:getAccountData():getMiniCoin() then
        GetInst("UserTaskInterface"):UserTaskEventReport("UserMiniCoinInShop", 1)
      elseif self.define.lastMiniCoin < AccountManager:getAccountData():getMiniCoin() then
        GetInst("UserTaskInterface"):UserTaskEventReport("Recharge", 1)
      end
      self.define.lastMiniCoin = AccountManager:getAccountData():getMiniCoin()
    end
    self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  elseif arg1 == "GIE_MINIBEAN_CHANGE" then
    self.view:ShowMiniBeanAnim()
    self.view:SetMiniBeanText(AccountManager:getAccountData():getMiniBean())
    if GetInst("UIManager"):GetCtrl("ShopMounts") then
      GetInst("UIManager"):GetCtrl("ShopMounts"):RefreshMiniBeanOrMiniPoint()
    end
  elseif arg1 == "GIE_POKEDEX_CHANGE" and GetInst("MiniUIManager"):GetCtrl("gashaponCheap") then
    GetInst("MiniUIManager"):GetCtrl("gashaponCheap"):FGUIHandleEvent(eventName)
  end
end

function ShopCtrl:Update()
  self.view:UpdateShopInfoTime()
end

function ShopCtrl:CloseBtnClicked()
  standReportEvent("22", "SHOP_TOP", "Close", "click")
  local tabOpenList = self.model:GetTabOpenList()
  local uiTypeEmun = self.model:GetUiTypeEmun()
  for k, v in pairs(tabOpenList) do
    local tabTag = self:GetNewTagByTabType(k)
    local idx, data = self:GetTabIndexAndData(k)
    local curTabTag = data.file or tabTag
    if v == uiTypeEmun.fgui then
      GetInst("MiniUIManager"):CloseUI(curTabTag .. "AutoGen", data.isClearRes)
    elseif v == uiTypeEmun.xml then
      GetInst("UIManager"):Close(tabTag)
      local tabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
      if tabCtrl and tabCtrl.Hide then
        tabCtrl:Hide()
      end
    end
  end
  for i, v in pairs(self.define.tabs) do
    local uiFrame
    if not v.isFgui then
      uiFrame = getglobal(v.tag)
    end
    if uiFrame and uiFrame:IsShown() then
      GetInst("UIManager"):Close(v.tag)
      local tabCtrl = GetInst("UIManager"):GetCtrl(v.tag)
      if tabCtrl and tabCtrl.Hide then
        tabCtrl:Hide()
      end
    end
  end
  self:ClearCache()
  GetInst("UIManager"):Close(self.define.uiName)
  local incomingParam = self.model:GetIncomingParam()
  self.view:ShowLastView(true, incomingParam.entryType, incomingParam.entryframeTableType)
  if incomingParam.entryType ~= 1 then
    RefreshMiniLobbyExRoleView()
  end
  if incomingParam.entryType == self.define.entryType.noviceWelfare and GetInst("UIManager"):GetCtrl("noviceWelfare") and getglobal("noviceWelfare"):IsShown() then
    GetInst("UIManager"):GetCtrl("noviceWelfare"):ShowUI()
    GetInst("UIManager"):GetCtrl("noviceWelfare"):RefreshSkinItemState()
  end
  RefreshMapArchiveListRoleView()
  JsBridge:PopFunction()
  if GetInst("MiniUIManager"):IsShown("GameSprayPaintAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("GameSprayPaint"):Refresh()
  end
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {pageName = "ShopCtrl"})
  if GetInst("MiniUIManager"):IsShown("SkinDiscountTips") then
    GetInst("MiniUIManager"):CloseUI("SkinDiscountTipsAutoGen")
  end
  if not getglobal("WaterMark"):IsShown() and ClientCurGame and ClientCurGame:isInGame() then
    getglobal("WaterMark"):Show()
  end
end

function ShopCtrl:GetIdByTabType(tabType)
  local idx, data = self:GetTabIndexAndData(tabType)
  return idx
end

function ShopCtrl:GetTagByTabType(tabType)
  local idx, data = self:GetTabIndexAndData(tabType)
  return data.tag or ""
end

function ShopCtrl:GetTabIndexAndData(tabType, bSearchNewTag)
  if self.define.tabs then
    for i, v in pairs(self.define.tabs) do
      if tabType == v.index then
        return i, v
      end
    end
  end
  if bSearchNewTag then
    for i, v in pairs(self.define.newtabs) do
      if tabType == v.index then
        return i, v
      end
    end
  end
  if self.define.subTabs then
    for k, v in pairs(self.define.subTabs) do
      for m, n in pairs(v) do
        if tabType == n.index then
          return m, n
        end
      end
    end
  end
  return 0, {}
end

function ShopCtrl:GetTagBySubTabType(subType)
  for k, v in pairs(self.define.subTabs) do
    for _, subtab in pairs(v) do
      if subtab.index == subType then
        return subtab.tag
      end
    end
  end
  return ""
end

function ShopCtrl:GetSubTabGashaponIndexAndData(tabType)
  for i, v in pairs(self.define.subTabGashapon) do
    if tabType == v.index then
      return i, v
    end
  end
  return 0, {}
end

function ShopCtrl:GetTagBySubTabGashaponTabType(tabType)
  for i, v in pairs(self.define.subTabGashapon) do
    if tabType == v.index then
      return v.tag
    end
  end
  return ""
end

function ShopCtrl:GetNewTagByTabType(tabType, param)
  local tabTag = ""
  if tabType == self.define.tabType.exclusive then
    if param and param.subTabType then
      tabTag = self:GetTagByExclusiveTabType(param.subTabType)
    else
      tabTag = "ShopSkinLib"
    end
  elseif tabType == self.define.tabType.gashapon and self.view:CheckSHowSubTabGashapon() then
    if param and param.subTabType then
      tabTag = self:GetTagBySubTabGashaponTabType(param.subTabType)
    elseif self.define.subTabs[tabType] and next(self.define.subTabs[tabType]) then
      tabTag = self.define.subTabs[tabType][1].tag or "gashaponCheap"
    else
      tabTag = "gashaponCheap"
    end
  elseif tabType == self.define.tabType.preferential then
    if param and param.subTabType then
      tabTag = self:GetTagBySubTabType(param.subTabType)
    elseif self.define.subTabs[tabType] and next(self.define.subTabs[tabType]) then
      tabTag = self.define.subTabs[tabType][1].tag or "ShopGift"
    else
      tabTag = "ShopGift"
    end
  elseif tabType == self.define.tabType.weapon then
    tabTag = "ShopWeapon"
  elseif tabType == self.define.tabType.sprayPaint then
    tabTag = "ShopSprayPaint"
  elseif tabType == self.define.tabType.gashaponCheap then
    tabTag = "gashaponCheap"
  elseif tabType == self.define.tabType.gashaponExpensive then
    tabTag = "gashaponExpensive"
  elseif tabType == self.define.tabType.BubbleSell then
    tabTag = "BubbleSell"
  elseif tabType == self.define.tabType.VipEntrySell then
    tabTag = "VipEntrySell"
  elseif tabType == self.define.tabType.role then
    tabTag = "ShopRole"
  else
    tabTag = self:GetTagByTabType(tabType)
  end
  return tabTag
end

function ShopCtrl:PopGetCustomSkinView_BP(reward)
  if 0 < #reward then
    local temp = {}
    for i = 1, #reward do
      local itemID = ItemUseSkinDefTools:getItemIDByAvtModelID(reward[i])
      local tab = {ItemId = itemID, ItemNum = 1}
      table.insert(temp, tab)
    end
    GetInst("UIManager"):Open("NewBPAward", {
      notPopSkinAvatar = true,
      bAddReward = false,
      LevelReward = temp
    })
  else
    print("ShopCtrl:PopGetCustomSkinView #reward = 0")
  end
end

function ShopCtrl:OnHide()
  self:removeRedDotListeners()
  if GetInst("MiniUIManager"):GetUI("SkinShopRecommendCtrl") then
    GetInst("MiniUIManager"):CloseUI("SkinShopRecommendCtrl")
  end
  if GetInst("MiniUIManager"):GetUI("ShopCustomSkinLibv2AutoGen") then
    GetInst("MiniUIManager"):CloseUI("ShopCustomSkinLibv2AutoGen")
  end
  local tabOpenList = self.model:GetTabOpenList()
  local uiTypeEmun = self.model:GetUiTypeEmun()
  for k, v in pairs(tabOpenList) do
    local tabTag = self:GetNewTagByTabType(k)
    local idx, data = self:GetTabIndexAndData(k)
    local curTabTag = data.file or tabTag
    if v == uiTypeEmun.fgui then
      GetInst("MiniUIManager"):CloseUI(curTabTag .. "AutoGen", data.isClearRes)
    elseif v == uiTypeEmun.xml then
      GetInst("UIManager"):Close(tabTag)
      local tabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
      if tabCtrl and tabCtrl.Hide then
        tabCtrl:Hide()
      end
    end
  end
end

function ShopCtrl:GetGashaponByTabType(tabType, param)
  local tabTag = ""
  if tabType == self.define.tabType.gashapon then
    if param and param.subTabType then
      tabTag = self:GetTagByExclusiveTabType(param.subTabType)
    else
      tabTag = "ShopSkinLib"
    end
  elseif tabType == self.define.tabType.weapon then
    tabTag = "ShopWeapon"
  elseif tabType == self.define.tabType.sprayPaint then
    tabTag = "ShopSprayPaint"
  elseif tabType == self.define.tabType.BubbleSell then
    tabTag = "BubbleSell"
  elseif tabType == self.define.tabType.VipEntrySell then
    tabTag = "VipEntrySell"
  else
    tabTag = self:GetTagByTabType(tabType)
  end
  return tabTag
end

function ShopCtrl:ShowAdvertTab()
  local id = self:GetIdByTabType(self.define.tabType.advert)
  if self.define.tabs[id] then
    local advertCfg = GetInst("ShopConfig"):GetCfgByKey("advertCfg")
    if advertCfg and advertCfg.advert and advertCfg.advert == 1 and not GetClientInfo():isPC() then
      self.define.tabs[id].bHide = false
      self.view:SetMiniPointShow(true)
    else
      self.define.tabs[id].bHide = true
      self.view:SetMiniPointShow(false)
    end
  end
end

function ShopCtrl:ShowPayTab()
  if not ShopRechargeTabShowChecked() and self.define.tabs[self:GetIdByTabType(self.define.tabType.recharge)] then
    self.define.tabs[self:GetIdByTabType(self.define.tabType.recharge)].bHide = true
  end
end

function ShopCtrl:ShowMiniCoinSubscriptionTab()
  local id = self:GetIdByTabType(self.define.tabType.subscription)
  if id == 0 then
    return
  end
  local isshow = if_show_shop_subscription()
  if isshow then
    self.define.tabs[id].bHide = false
  else
    self.define.tabs[id].bHide = true
  end
end

function ShopCtrl:ShowExclusiveTab()
  local id = self:GetIdByTabType(self.define.tabType.weapon)
  if self.define.tabs[id] then
    if if_show_weapon() then
      self.define.tabs[id].bHide = false
    else
      self.define.tabs[id].bHide = true
    end
  end
end

function ShopCtrl:ChangeTab(tabType, isBtnClick, param, isExclusiveTabClick, isFirstEnter)
  if not self.define.tabs or not next(self.define.tabs) then
    return
  end
  tabType = tabType or self:GetShopFirstTabType()
  tabType = CheckShopRechargeTab(tabType)
  local tag = self:GetNewTagByTabType(tabType, param)
  if tag == "" then
    tabType = self.define.tabType.commend
  end
  tabType = tonumber(tabType)
  print("ShopCtrl:ChangeTab tabtype = ", tabType)
  self:ReportTabEvent(tabType, "click", isBtnClick)
  if not self:preferentialCot(tabType) then
    return
  end
  if not self:CanChangeTab(tabType) then
    return
  end
  if tabType == self.define.tabType.gashapon or tabType == self.define.tabType.mountsMall or tabType == self.define.tabType.gashaponCheap or tabType == self.define.tabType.gashaponExpensive then
    if not GetInst("UIManager"):CheckUINeedPkg("shopgashapon") then
      return
    end
  elseif tabType == self.define.tabType.advert and not GetInst("UIManager"):CheckUINeedPkg("shopadvert") then
    return
  end
  local tabOpenList = self.model:GetTabOpenList()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local idx, data = self:GetTabIndexAndData(curTabType, true)
    local curTabTag = data.file or data.tag
    if data.isFgui then
      GetInst("MiniUIManager"):CloseUI(curTabTag .. "AutoGen", data.isClearRes)
    else
      curTabTag = self:GetNewTagByTabType(curTabType)
      GetInst("UIManager"):Close(curTabTag)
      local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
      if curTabCtrl and curTabCtrl.Hide then
        curTabCtrl:Hide()
      end
    end
  end
  if isExclusiveTabClick then
    self.view:UpdateExclusiveTab(tabType, isBtnClick)
    self.view:UpdateSubTabGashaponTab(tabType, isBtnClick)
    self.view:UpdateSubTabSelectState(nil, tabType, isBtnClick)
    if tabType == self.define.tabType.weapon then
      standReportEvent("22", "SHOP_GUN_BIGCLASS_IMAGE", "GunTab", "click")
    end
  else
    self.view:UpdateTab(tabType, isBtnClick)
    self.view:CheckSubTabSelected(tabType)
  end
  if tabType ~= self.define.tabType.none then
    local idx, data = self:GetTabIndexAndData(tabType, true)
    local tabTag = data.tag
    if not tabOpenList[tabType] then
      if data.isFgui then
        if tabType == self.define.tabType.gashapon and self.view:CheckSHowSubTabGashapon() then
          local id = self:GetIdByTabType(tabType)
          self.view:ShowSubTabGashaponPanel(id)
          self.view:UpdateLeftPanelTabLocation()
          local subTabType = self.define.tabType.gashapon
          if self.define.subTabGashapon and next(self.define.subTabGashapon) then
            subTabType = self.define.subTabGashapon[1].index
            data = self.define.subTabGashapon[1]
            tabTag = data.tag
          end
          if param and param.subTabType then
            subTabType = param and param.subTabType
            idx, data = self:GetTabIndexAndData(subTabType, true)
            tabTag = data.tag
          end
          self.view:UpdateSubTabGashaponTab(subTabType, isBtnClick)
          self.model:SetCurTabType(subTabType)
          if data.isFgui then
            self:AddCfgPackageList(data.package)
            GetInst("MiniUIManager"):OpenUI(data.file or tabTag, "miniui/miniworld/" .. (data.pkgpath or tabTag), (data.file or tabTag) .. "AutoGen", {
              tabTag = tabTag,
              fullScreen = data.fullScreen
            })
          else
            GetInst("UIManager"):Open(tabTag, {
              shopCtrl = self,
              param = param,
              tabType = param and param.tabType,
              isBtnClick = isBtnClick
            })
          end
          self.model:AddTabToOpenList(subTabType, data.isFgui)
        else
          self:AddCfgPackageList(data.package)
          GetInst("MiniUIManager"):OpenUI(data.file or tabTag, "miniui/miniworld/" .. (data.pkgpath or tabTag), (data.file or tabTag) .. "AutoGen", {
            tabTag = tabTag,
            fullScreen = data.fullScreen
          })
          self.model:AddTabToOpenList(tabType, data.isFgui)
          self.model:SetCurTabType(tabType)
        end
      else
        tabTag = self:GetNewTagByTabType(tabType, param)
        if tabType == self.define.tabType.exclusive then
          local id = self:GetIdByTabType(tabType)
          self.view:ShowExclusivePanel(id)
          self.view:UpdateLeftPanelTabLocation()
          local subTabType = self.define.tabType.skinLib
          if param and param.subTabType then
            subTabType = param and param.subTabType
          end
          self.view:UpdateExclusiveTab(subTabType, isBtnClick)
          self.model:SetCurTabType(subTabType)
          GetInst("UIManager"):Open(tabTag, {
            shopCtrl = self,
            param = param,
            tabType = param and param.tabType,
            isBtnClick = isBtnClick
          })
          self.model:AddTabToOpenList(subTabType)
        elseif self:IsHasSubTab(tabType) then
          local id = self:GetIdByTabType(tabType)
          self.view:ShowSubTabPanel(id, tabType)
          self.view:UpdateLeftPanelTabLocation()
          local subTabType = self.define.subTabs[tabType][1].index or tabType
          tabTag = self.define.subTabs[tabType][1].tag
          print("test SubTabType click = ", subTabType)
          if param then
            if param.subTabType then
              subTabType = param.subTabType
            elseif self.define.subTabs[tabType] and param.tabType then
              for k, v in pairs(self.define.subTabs[tabType]) do
                if v.subTabIndex == param.tabType then
                  subTabType = v.index
                  break
                end
              end
            end
          end
          local subTabIndex
          if self.define.subTabs[tabType][1] then
            subTabIndex = self.define.subTabs[tabType][1].subTabIndex or subTabType
          end
          self.view:UpdateSubTabSelectState(tabType, subTabType, isBtnClick)
          self.model:SetCurTabType(subTabType)
          GetInst("UIManager"):Open(tabTag, {
            shopCtrl = self,
            param = param,
            tabType = param and param.tabType or subTabIndex,
            needReport = data.needReport,
            isBtnClick = isBtnClick
          })
          self.model:AddTabToOpenList(subTabType)
        else
          self.model:SetCurTabType(tabType)
          GetInst("UIManager"):Open(tabTag, {
            shopCtrl = self,
            param = param,
            tabType = param and param.tabType or data.subTabIndex,
            needReport = data.needReport,
            isBtnClick = isBtnClick,
            isFirstEnter = isFirstEnter
          })
          local curTabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
          if curTabCtrl and curTabCtrl.ShowByRefresh then
            curTabCtrl:ShowByRefresh(isBtnClick)
          end
          self.model:AddTabToOpenList(tabType)
          if isBtnClick and tabTag == "ShopGashapon" then
            GetInst("UIManager"):GetCtrl("ShopGashapon"):ChangeTab(2)
          end
        end
        if tabTag == "ShopWeapon" then
          standReportEvent("22", "SHOP_GUN_BIGCLASS_IMAGE", "-", "click")
        end
      end
    elseif data.isFgui then
      self:AddCfgPackageList(data.package)
      GetInst("MiniUIManager"):OpenUI(data.file or tabTag, "miniui/miniworld/" .. (data.pkgpath or tabTag), (data.file or tabTag) .. "AutoGen", {
        tabTag = tabTag,
        fullScreen = data.fullScreen
      })
      self.model:SetCurTabType(tabType)
    else
      tabTag = self:GetNewTagByTabType(tabType, param)
      self.model:SetCurTabType(tabType)
      if tabType == self.define.tabType.exclusive then
        local id = self:GetIdByTabType(tabType)
        self.view:ShowExclusivePanel(id)
        self.view:UpdateLeftPanelTabLocation()
        self.view:UpdateExclusiveTab(tabType, isBtnClick)
        GetInst("UIManager"):Show(tabTag)
        local curTabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
        if curTabCtrl and curTabCtrl.Show then
          curTabCtrl:Show(isBtnClick)
        end
      elseif tabType == self.define.tabType.gashapon and self.view:CheckSHowSubTabGashapon() then
        local id = self:GetIdByTabType(tabType)
        self.view:ShowSubTabGashaponPanel(id)
        self.view:UpdateLeftPanelTabLocation()
        self.view:UpdateSubTabGashaponTab(tabType, isBtnClick)
      elseif self:IsHasSubTab(tabType) then
        local id = self:GetIdByTabType(tabType)
        self.view:ShowSubTabPanel(id, tabType)
        self.view:UpdateLeftPanelTabLocation()
        local subTabType = self.define.subTabs[tabType][1].index or tabType
        self.view:UpdateSubTabSelectState(tabType, subTabType, isBtnClick)
      else
        GetInst("UIManager"):Open(tabTag, {
          shopCtrl = self,
          param = param,
          tabType = param and param.tabType or data.subTabIndex,
          needReport = data.needReport,
          isBtnClick = isBtnClick,
          isFirstEnter = isFirstEnter
        })
        local curTabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
        if curTabCtrl and curTabCtrl.Show then
          curTabCtrl:Show(isBtnClick)
        end
        if curTabCtrl and curTabCtrl.ShowByRefresh then
          curTabCtrl:ShowByRefresh(isBtnClick)
        end
        if tabTag == "ShopCommend" then
          local commendCtrl = GetInst("UIManager"):GetCtrl("ShopCommend")
          if commendCtrl then
            commendCtrl:RefreshForBuySkin()
          end
          local MiniUIShopCommendCtrl = GetInst("UIManager"):GetCtrl("MiniUIShopCommend")
          if MiniUIShopCommendCtrl then
            MiniUIShopCommendCtrl:RefreshForBuySkin()
          end
        end
        if isBtnClick and tabTag == "ShopGashapon" then
          GetInst("UIManager"):GetCtrl("ShopGashapon"):ChangeTab(2)
        end
      end
    end
  end
end

function ShopCtrl:OnTabRedDotCancel(mainTab, params)
  local isSub = false
  local _idx, _data = self:GetTabIndexAndData(mainTab, true)
  local redDotData
  local isMerge = false
  local realDataType
  LogRedDot("\229\149\134\229\159\142-\233\128\137\228\184\173\228\184\187\233\161\181\231\173\190=", GetS(_data.nameID), ",index=", _data.index, ",order=", _data.order)
  if _data and _data.subTabs then
    isSub = true
    local subOrder = _data.subTabs[1].order
    if params and params.subTabType then
      for i, v in ipairs(_data.subTabs) do
        if params.subTabType == v.index then
          subOrder = v.order
          LogRedDot("\229\149\134\229\159\142-\233\128\137\228\184\173\229\173\144\233\161\181\231\173\190=", GetS(v.nameID), ",index=", v.index, ",order=", v.order)
          break
        end
      end
    end
    redDotData, isMerge = GetInst("ShopConfig"):GetNewRedDotData(subOrder)
  else
    redDotData, isMerge = GetInst("ShopConfig"):GetNewRedDotData(_data.order)
  end
  if redDotData then
    if not isMerge then
      realDataType = redDotData.dataType
    else
      realDataType = GetInst("ShopConfig"):ConverMergeToTab(redDotData.dataType)
    end
  end
  if realDataType then
    LogRedDot("\229\143\150\230\182\136\233\128\137\228\184\173\233\161\181\231\173\190\231\186\162\231\130\185 realDataType=", realDataType)
    NewRedDotMgr:CancelRedDotItem(realDataType)
    NewRedDotMgr:RefreshRedDot(realDataType, true)
  end
  if not isSub then
    self:updateRedDot(getglobal(_data.bindBtnName), _data)
  end
end

function ShopCtrl:TabBtnClicked(tab)
  local tabType = tab or this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  if tabType ~= curTabType then
    if tabType == self.define.tabType.exclusive and self.view:GetExclusivePanelDisplayState() then
      self.view:HideExclusivePanel()
      self.view:UpdateLeftPanelTabLocation()
      self.view:UpdateTab(tabType, true)
    elseif tabType == self.define.tabType.gashapon and self.view:GetSubTabGashaponPanelDisplayState() then
      self.view:HideSubTabGashaponPanel()
      self.view:UpdateLeftPanelTabLocation()
      self.view:UpdateTab(tabType, true)
    elseif self:IsHasSubTab(tabType) and self.view:GetSubTabPanelDisplayState(tabType) then
      self.view:HideSubTabPanel(tabType)
      self.view:UpdateLeftPanelTabLocation()
      self.view:UpdateTab(tabType, true)
    else
      self:ChangeTab(tabType, true)
      if tabType == 11 then
        local language = get_game_lang()
        statisticsGameEventNew(42090, language)
      end
    end
    self:OnTabRedDotCancel(tabType)
  end
end

function ShopCtrl:updateRedDot(btn, tabInfo)
  self.view:updateRedDot(btn, tabInfo)
end

function ShopCtrl:IsHasSubTab(tabType)
  return self.define.subTabs[tabType] and next(self.define.subTabs[tabType])
end

function ShopCtrl:IsSubTab(tabType)
  for k, v in pairs(self.define.subTabs) do
    for _, subtab in pairs(v) do
      if subtab.index == tabType then
        return true
      end
    end
  end
  return true
end

function ShopCtrl:WarehouseBtnClicked()
  local tabType = this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  if tabType ~= curTabType then
    self:ChangeTab(tabType, true)
    standReportEvent("2201", "WAREHOUSE_TOP", "-", "view")
  end
end

function ShopCtrl:RefreshCurView(viewRefresher, param)
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self:GetTagByTabType(curTabType)
    local curCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabTag == "MiniUIShopCommend" then
      curCtrl = GetInst("MiniUIManager"):GetCtrl(curTabTag)
    end
    if curCtrl then
      if viewRefresher == self.define.viewRefresher.buySkin then
        if curCtrl.RefreshForBuySkin then
          curCtrl:RefreshForBuySkin(param)
        end
        if curTabTag ~= "ShopCommend" then
          local commendCtrl = GetInst("UIManager"):GetCtrl("ShopCommend")
          if commendCtrl then
            commendCtrl:RefreshForBuySkin()
          end
          local MiniUIShopCommendCtrl = GetInst("UIManager"):GetCtrl("MiniUIShopCommend")
          if MiniUIShopCommendCtrl then
            MiniUIShopCommendCtrl:RefreshForBuySkin()
          end
        end
      elseif viewRefresher == self.define.viewRefresher.useSkin then
        if curCtrl.RefreshForUseSkin then
          curCtrl:RefreshForUseSkin(param)
        end
      elseif viewRefresher == self.define.viewRefresher.addWishList and curCtrl.RefreshForAddWishList then
        curCtrl:RefreshForAddWishList(param)
      end
    elseif (curTabTag == "gashaponCheap" or curTabTag == "gashaponExpensive") and GetInst("MiniUIManager"):GetCtrl("gashaponCheap") then
      GetInst("MiniUIManager"):GetCtrl("gashaponCheap"):RefreshForUseSkin(param)
    end
  else
    local frame = getglobal("ShopSkinDisplay")
    local ShopSkinDisplayCtrl = GetInst("UIManager"):GetCtrl("ShopSkinDisplay")
    if frame:IsShown() and ShopSkinDisplayCtrl and ShopSkinDisplayCtrl.RefreshForUseSkin then
      ShopSkinDisplayCtrl:RefreshForUseSkin(param)
    end
  end
  local newSkinShopCtrl = GetInst("UIManager"):GetCtrl("NewSkinShop")
  if newSkinShopCtrl then
    newSkinShopCtrl:RefreshForBuySkin()
  end
  local newnewSkinShopCtrl = GetInst("UIManager"):GetCtrl("NewNewSkinShop")
  if newnewSkinShopCtrl then
    newnewSkinShopCtrl:RefreshForBuySkin()
  end
end

function ShopCtrl:UseSkin(skinType, param)
  if skinType == self.define.skinType.skin or skinType == self.define.skinType.changeSkin then
    self:UseNormalSkin(param)
  elseif skinType == self.define.skinType.customSkinPart then
    self:UseCustomSkinPart(param)
  elseif skinType == self.define.skinType.customSkin then
    self:UseCustomSkin(param)
  end
end

function ShopCtrl:UseNormalSkin(param)
  local isUsed = param.isUsed
  local skinDef = param.skinDef
  
  local function resetHeadIcon()
    local headPath = getkv("head_pic_cache")
    if headPath and 0 < #headPath and gFunc_isStdioFileExist(headPath) then
      SetMiniLobbyRoleInfoIcon(headPath)
      HeadCtrl:UseNewHead(1, headPath)
    else
      local index = GetHeadIconIndex()
      SetMiniLobbyRoleInfoIcon("ui/roleicons/" .. index .. ".png")
      ns_playercenter.headIndexFile = "ui/roleicons/" .. index .. ".png"
      t_exhibition.playerinfo.headIndexFile = "ui/roleicons/" .. index .. ".png"
      HeadCtrl:UseNewHead(1, "ui/roleicons/" .. index .. ".png")
    end
  end
  
  local function use(skinDef, skinId)
    if ClientCurGame and ClientCurGame:isInGame() then
      local model = AccountManager:getRoleModel()
      local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), skinId)
      local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
      if player then
        CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob())
      end
      UpdataActionShow()
    end
    local tips = 0
    if skinId == 0 then
      tips = self.define.cancelUseSkin
      ShowGameTips(GetS(tips))
    else
      tips = self.define.useSkinSuccess
      ShowGameTipsWithoutFilter(GetS(tips, skinDef.Name))
    end
    GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
    self:RefreshCurView(self.define.viewRefresher.useSkin)
    if GetInst("ShopDataManager"):GetPreSkinOrgSkin(skinDef.ID) then
      if skinId == 0 then
        GetInst("ShopService"):UseChangeSkinHeadFrame(1)
      elseif skinDef.HeadFrames then
        GetInst("ShopService"):UseChangeSkinHeadFrame(skinDef.HeadFrames)
      end
    else
      resetHeadIcon()
    end
  end
  
  if isUsed then
    if AccountManager:useRoleSkinModel(0) then
      use(skinDef, 0)
    end
  elseif AccountManager:useRoleSkinModel(skinDef.ID) then
    use(skinDef, skinDef.ID)
  else
    ShowGameTips(GetS(self.define.useSkinFailed))
  end
end

function ShopCtrl:UseCustomSkinPart(param)
  if param.isUse then
    GetInst("AvatarBodyManager"):AddSkinPart(param)
  else
    GetInst("AvatarBodyManager"):DelSkinPart(param)
  end
  self:RefreshCurView(self.define.viewRefresher.useSkin, {isPart = true})
end

function ShopCtrl:UseCustomSkinInWorld(useSeatID)
  if ClientCurGame and ClientCurGame:isInGame() then
    local model = AccountManager:getRoleModel()
    local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), 0)
    local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
    if player then
      CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob(), useSeatID)
    end
  end
end

function ShopCtrl:UseCustomSkin(param)
  local function arCustomSkinCheck()
  end
  
  local useSeatID = param.skinSeatInfo.def.seatid
  local curSeatID = AccountManager:avatar_seat_current()
  local worldSid
  if useSeatID ~= curSeatID then
    local code = AccountManager:avatar_seat_use(useSeatID)
    if code == ErrorCode.OK then
      GetInst("ShopDataManager"):SetAvatarWearIsChange(true)
      statisticsGameEvent(self.define.useCustomSkinStatistics, "%d", useSeatID)
      HeadCtrl:UseNewHead(2, param.skinSeatInfo.def)
      ShowGameTips(GetS(self.define.useCustomSkinSuccess))
      worldSid = tostring(useSeatID)
    else
      ShowGameTips(GetS(self.define.useCustomSkinFailed))
      worldSid = nil
    end
  else
    local code = AccountManager:avatar_wear_takeoff()
    if code == ErrorCode.OK then
      HeadCtrl:DefaultHead()
      if not param.noTips then
        ShowGameTips(GetS(self.define.cancelUseCustomSkin))
      end
      worldSid = nil
      GetInst("ShopDataManager"):SetAvatarWearIsChange(true)
    else
      ShowGameTips(GetS(self.define.useCustomSkinFailed))
      worldSid = nil
    end
  end
  GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
  self:UseCustomSkinInWorld(worldSid)
  self:RefreshCurView(self.define.viewRefresher.useSkin, {isPart = false})
end

function ShopCtrl:BuySkin(skinType, skinId, buySkinType, otherInfo, eventTb)
  if skinType == self.define.skinType.changeSkin then
    self:BuyChangeSkin(skinId, buySkinType, otherInfo)
  elseif skinType == self.define.skinType.skin then
    local isChangeSkin = GetInst("ShopDataManager"):GetPreSkinOrgSkin(skinId)
    if isChangeSkin then
      self:BuyChangeSkin(skinId, buySkinType, otherInfo)
    else
      self:BuyNormalSkin(skinId, buySkinType, otherInfo)
    end
  elseif skinType == self.define.skinType.customSkinPart then
    self:BuyCustomSkin(skinId, otherInfo, eventTb)
  end
end

function ShopCtrl:BuyChangeSkin(skinId, buySkinType, otherInfo)
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  if skinTime < 0 then
    ShowGameTipsWithoutFilter(GetS(3119), 3)
  else
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
    if skinDef then
      local needNum = skinDef.Price[buySkinType]
      local costType = skinDef.MoneyType[buySkinType]
      local costId = skinDef.ItemID[buySkinType]
      local finalNeedNum = GetInst("SkinDiscountManager"):GetLowestCost(costType, needNum, skinId, buySkinType)
      local hasNum = 0
      local costName = ""
      local costTypeDef = self.define.costType
      if costType == costTypeDef.prop_exCoin or costType == costTypeDef.prop or costType == costTypeDef.prop_exBean then
        hasNum = AccountManager:getAccountData():getAccountItemNum(costId)
        local itemDef = ItemDefCsv:get(costId)
        if itemDef == nil then
          return
        end
        costName = itemDef.Name
        costId = itemDef.ID
      elseif costType == costTypeDef.coin then
        hasNum = AccountManager:getAccountData():getMiniCoin()
        costName = self.define.costName.coin
        costId = self.define.costId.coin
      elseif costType == costTypeDef.bean then
        local state = CheckMiniBean(finalNeedNum)
        if state == 0 then
          self:BuySkinLackBeanCallback()
          return
        end
        hasNum = AccountManager:getAccountData():getMiniBean()
        costName = self.define.costName.bean
        costId = self.define.costId.bean
      end
      if finalNeedNum <= hasNum then
        local tips = ""
        local days = self.define.days[buySkinType + 1]
        if buySkinType == self.define.buySkinType.sevenDay or buySkinType == self.define.buySkinType.thirtyDay then
          tips = days .. self.define.dayStr
        elseif buySkinType == self.define.buySkinType.forever then
          tips = self.define.foreverStr
        end
        local skinName = skinDef.Name .. "(" .. tips .. ")"
        local content = GetS(self.define.buyTips1, costName, needNum, skinName)
        local param = {
          skinId = skinId,
          buySkinType = buySkinType,
          days = days,
          other = otherInfo
        }
        
        local function callback(btnName, param)
          if btnName == "right" and param.skinId then
            local skinDef = GetInst("ShopDataManager"):GetSkinDefById(param.skinId)
            if skinDef then
              local costType = skinDef.MoneyType[param.buySkinType]
              local buyType = param.buySkinType + 1
              GetInst("ShopService"):BuyChangeSkinRequest(param, buyType, costType, function(param)
                GetInst("UIManager"):GetCtrl("Shop"):BuyChangeSkinCallBack(param)
              end)
              print("OwnedSkinsTask \232\180\173\228\185\176\231\137\185\230\174\138\231\154\174\232\130\164\229\144\142\229\143\145\233\128\129\228\187\187\229\138\161 skinId=", param.skinId)
              local taskMgr = GetInst("UserTaskTriggerManager")
              if taskMgr then
                taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_BuySkin, param.skinId, 1)
              end
            end
          end
        end
        
        GetInst("SkinDiscountManager"):OpenSkinBuyMsgBox(5, content, GetS(3802), -4, needNum, needNum, costId, callback, param)
      elseif costType == costTypeDef.coin then
        local lackNum = finalNeedNum - hasNum
        local cost, buyNum = GetPayRealCost(lackNum)
        local text = GetS(453, cost, buyNum)
        
        local function callback(btnName, cost)
          self:BuySkinLackCoinCallback(btnName, cost, otherInfo)
        end
        
        StoreMsgBox(6, text, GetS(456), -1, lackNum, finalNeedNum, nil, callback, cost)
      elseif costType == costTypeDef.prop then
        local lackNum = needNum - hasNum
        local text = skinDef.BuyTips
        local boxType = 8
        if skinDef.BuyTipsType == 2 then
          boxType = 9
        end
        
        local function callback(btnName)
          if btnName == "right" then
            HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
            ShowLoadLoopFrame(true, "file:ShopCtrl -- func:BuyChangeSkin")
            GetInst("UIManager"):Close("ShopSkinDisplay")
          end
        end
        
        StoreMsgBox(boxType, text, GetS(609), costId, lackNum, needNum, nil, callback)
      elseif costType == costTypeDef.bean then
        self:BuySkinLackBeanCallback()
      end
    end
  end
end

function ShopCtrl:BuyChangeSkinCallBack(param)
  if param == nil then
    return
  end
  param.days = param.buySkinType + 1
  self:PopGetNormalSkinView(param)
  if param.other and param.other.changeSkinTag and getglobal("ShopSkinDisplay"):IsShown() and getglobal("ShopSkinDisplayChangeSkinPanel"):IsShown() then
    GetInst("UIManager"):GetCtrl("ShopSkinDisplay").view:BuyChangeSkinSuccessed()
  end
  if CheckActivityTriggerConfigEventContent(2008, param.skinId) then
    ActivityTriggerReportEvent(2008, 1, param.skinId)
  end
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    uploadSkinInfo()
    self:BuyNormalSkinStatistics()
    self:RefreshCurView(self.define.viewRefresher.buySkin)
    if param.other then
      local buyType = 1
      if param.other.uploadType == 2 then
        if param.other.tabType == self.define.tabType.commend then
          buyType = 3
          if param.other.groupIndex ~= nil then
            statisticsInGameToStr(42012, -1, get_userset_lang(), param.other.groupIndex)
          end
          return
        elseif param.other.tabType == self.define.tabType.skinLib then
          buyType = 2
        end
      elseif param.other.uploadType == 1 and param.other.tabType == self.define.tabType.commend then
        buyType = 4
        if param.other.groupIndex ~= nil and param.other.seatIndex ~= nil then
          statisticsInGameToStr(42017, -1, get_userset_lang(), param.other.groupIndex, param.other.seatIndex)
        end
        return
      end
      statisticsInGameToStr(42001, -1, get_userset_lang(), param.skinId, buyType)
    end
  end
end

function ShopCtrl:BuyNormalSkin(skinId, buySkinType, otherInfo)
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  if skinTime < 0 then
    ShowGameTipsWithoutFilter(self.define.ownedSkinTips, self.define.ownedSkinTipsTime)
  else
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
    if skinDef then
      local needNum = skinDef.Price[buySkinType]
      local costType = skinDef.MoneyType[buySkinType]
      local costId = skinDef.ItemID[buySkinType]
      local finalNeedNum = GetInst("SkinDiscountManager"):GetLowestCost(costType, needNum, skinId, buySkinType)
      local hasNum = 0
      local costName = ""
      local costTypeDef = self.define.costType
      if costType == costTypeDef.prop_exCoin or costType == costTypeDef.prop or costType == costTypeDef.prop_exBean then
        hasNum = AccountManager:getAccountData():getAccountItemNum(costId)
        local itemDef = ItemDefCsv:get(costId)
        if itemDef == nil then
          return
        end
        costName = itemDef.Name
        costId = itemDef.ID
      elseif costType == costTypeDef.coin then
        hasNum = AccountManager:getAccountData():getMiniCoin()
        costName = self.define.costName.coin
        costId = self.define.costId.coin
      elseif costType == costTypeDef.bean then
        local state = CheckMiniBean(finalNeedNum)
        if state == 0 then
          self:BuySkinLackBeanCallback()
          return
        end
        hasNum = AccountManager:getAccountData():getMiniBean()
        costName = self.define.costName.bean
        costId = self.define.costId.bean
      end
      if finalNeedNum <= hasNum then
        local tips = ""
        local days = self.define.days[buySkinType + 1]
        if buySkinType == self.define.buySkinType.sevenDay or buySkinType == self.define.buySkinType.thirtyDay then
          tips = days .. self.define.dayStr
        elseif buySkinType == self.define.buySkinType.forever then
          tips = self.define.foreverStr
        end
        local skinName = skinDef.Name .. "(" .. tips .. ")"
        local content = GetS(self.define.buyTips1, costName, needNum, skinName)
        local param = {
          skinId = skinId,
          buySkinType = buySkinType,
          days = days,
          other = otherInfo
        }
        
        local function callback(btnName, param)
          self:BuyNormalSkinCallback(btnName, param)
        end
        
        GetInst("SkinDiscountManager"):OpenSkinBuyMsgBox(5, content, GetS(self.define.buyTips2), -4, needNum, needNum, costId, callback, param)
      elseif costType == costTypeDef.coin then
        local lackNum = finalNeedNum - hasNum
        local cost, buyNum = GetPayRealCost(lackNum)
        local text = GetS(self.define.lackCoin1, cost, buyNum)
        
        local function callback(btnName, cost)
          self:BuySkinLackCoinCallback(btnName, cost, otherInfo)
        end
        
        StoreMsgBox(6, text, GetS(self.define.lackCoin2), -1, lackNum, finalNeedNum, nil, callback, cost)
      elseif costType == costTypeDef.prop then
        local lackNum = needNum - hasNum
        local text = skinDef.BuyTips
        local boxType = 8
        if skinDef.BuyTipsType == 2 then
          boxType = 9
        end
        
        local function callback(btnName)
          if btnName == "right" then
            HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
            ShowLoadLoopFrame(true, "file:ShopCtrl -- func:BuyNormalSkin")
            GetInst("UIManager"):Close("ShopSkinDisplay")
          end
        end
        
        StoreMsgBox(boxType, text, GetS(self.define.lackProp), costId, lackNum, needNum, nil, callback)
      elseif costType == costTypeDef.bean then
        self:BuySkinLackBeanCallback()
      end
    end
  end
end

function ShopCtrl:BuyNormalSkinCallback(btnName, param)
  if btnName == "right" then
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(param.skinId)
    if skinDef then
      local function buySucCallBack()
        self:BuyNormalSkinStatistics()
        
        param.days = param.buySkinType + 1
        self:PopGetNormalSkinView(param)
        self:RefreshCurView(self.define.viewRefresher.buySkin)
        if CheckActivityTriggerConfigEventContent(2008, param.skinId) then
          ActivityTriggerReportEvent(2008, 1, param.skinId)
        end
        print("OwnedSkinsTask \232\180\173\228\185\176\230\153\174\233\128\154\231\154\174\232\130\164\229\144\142\229\143\145\233\128\129\228\187\187\229\138\161 skinId=", param.skinId)
        local taskMgr = GetInst("UserTaskTriggerManager")
        taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_BuySkin, param.skinId, 1)
        if param.other then
          local buyType = 1
          if param.other.uploadType == 2 then
            if param.other.tabType == self.define.tabType.commend then
              buyType = 3
              if param.other.groupIndex ~= nil then
                statisticsInGameToStr(42012, -1, get_userset_lang(), param.other.groupIndex)
              end
              return
            elseif param.other.tabType == self.define.tabType.skinLib then
              buyType = 2
            end
          elseif param.other.uploadType == 1 and param.other.tabType == self.define.tabType.commend then
            buyType = 4
            if param.other.groupIndex ~= nil and param.other.seatIndex ~= nil then
              statisticsInGameToStr(42017, -1, get_userset_lang(), param.other.groupIndex, param.other.seatIndex)
            end
            return
          end
          statisticsInGameToStr(42001, -1, get_userset_lang(), param.skinId, buyType)
        end
      end
      
      local function buyFailCallBack(code)
        ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
      end
      
      if GetInst("SkinDiscountManager"):IsSkinDiscountOpen() then
        local disCountIndex, needNum = GetInst("SkinDiscountManager"):GetSkinDiscountId()
        local costType = skinDef.MoneyType[param.buySkinType]
        local buyType = param.buySkinType + 1
        GetInst("ShopService"):NotifyServerBuySkin(param.skinId, buyType, costType, needNum, disCountIndex, buySucCallBack, buyFailCallBack)
      else
        local code = AccountManager:getAccountData():notifyServerBuySkin(param.skinId, param.buySkinType)
        if code == ErrorCode.OK then
          buySucCallBack()
        else
          buyFailCallBack(code)
        end
      end
    end
  end
end

function ShopCtrl:BuyNormalSkinStatistics()
end

function ShopCtrl:BuyCustomSkin(ids, otherInfo, eventTb)
  local partIds = {}
  for i = 1, #ids do
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(ids[i])
    if partDef and partDef.ownedTime ~= -1 then
      table.insert(partIds, ids[i])
    end
  end
  local hadAdvert = false
  if type(partIds) == "table" and 0 < #partIds then
    local costCoin, costBean, costPoint = self:GetCustomSkinTotalCost(partIds)
    local content = ""
    local lineNum = 0
    local CostCoinSum = 0
    local CostBeanSum = 0
    local CostPointSum = 0
    for i = 1, #partIds do
      local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partIds[i])
      if partDef then
        local costTypeDef = self.define.costType
        local partName = self:GetCustomSkinPartName(partDef)
        if partDef.CostType == costTypeDef.advert then
          hadAdvert = true
        end
        if partDef.CostType == costTypeDef.coin then
          content = content .. GetS(self.define.partBuyFomart, partName, self.define.costName.coin, partDef.Num)
          lineNum = lineNum + 1
          CostCoinSum = CostCoinSum + partDef.Num
        elseif partDef.CostType == costTypeDef.bean then
          content = content .. GetS(self.define.partBuyFomart, partName, self.define.costName.bean, partDef.Num)
          lineNum = lineNum + 1
          CostBeanSum = CostBeanSum + partDef.Num
        elseif partDef.CostType == costTypeDef.point then
          content = content .. GetS(self.define.partBuyFomart, partName, self.define.costName.point, partDef.Num)
          lineNum = lineNum + 1
          CostPointSum = CostPointSum + partDef.Num
        end
      end
    end
    if hadAdvert then
      ShowGameTipsWithoutFilter(GetS(55566))
      ShowGameTipsWithoutFilter(GetS(55567))
      return
    end
    local amountTxt = ""
    if 0 < CostBeanSum or 0 < CostCoinSum then
      amountTxt = GetS(30052)
      if 0 < CostBeanSum then
        amountTxt = amountTxt .. "#c01AA10" .. self.define.costName.bean .. "x" .. CostBeanSum .. "#n"
        lineNum = lineNum + 1
      end
      if 0 < CostCoinSum then
        if 0 < CostBeanSum then
          amountTxt = amountTxt .. ", " .. "#c01AA10" .. self.define.costName.coin .. "x" .. CostCoinSum .. "#n"
        else
          amountTxt = amountTxt .. "#c01AA10" .. self.define.costName.coin .. "x" .. CostCoinSum .. "#n"
        end
        lineNum = lineNum + 1
      end
      if 0 < CostPointSum then
        if 0 < CostBeanSum or 0 < CostCoinSum then
          amountTxt = amountTxt .. ", " .. "#c01AA10" .. self.define.costName.point .. "x" .. CostPointSum .. "#n"
        else
          amountTxt = amountTxt .. "#c01AA10" .. self.define.costName.point .. "x" .. CostPointSum .. "#n"
        end
        lineNum = lineNum + 1
      end
      amountTxt = amountTxt .. "#r"
    end
    content = amountTxt .. content
    content = GetS(self.define.partBuyList, content)
    getglobal("AvatarStoreMsgboxFrameChenDi1"):SetHeight(self.define.partBuyLineHeight * lineNum + self.define.partBuyLineOffset)
    local hasCoin = AccountManager:getAccountData():getMiniCoin()
    local hasBean = AccountManager:getAccountData():getMiniBean()
    local hasPoint = AccountManager:getAccountData():getADPoint()
    self.model:SetCommendAutoPlayUploadInfo(otherInfo)
    if costCoin <= hasCoin and costBean <= hasBean and costPoint <= hasPoint then
      local function callback(btnName, partIds)
        if btnName == "right" then
          self:LaunchBuyCustomSkin(content, partIds, lineNum, eventTb)
        elseif btnName == "left" then
          self:BuyCustomSkinCallback("left", partIds, eventTb)
        end
      end
      
      AvatarStoreMsgBox(6, content, GetS(self.define.buyTips2), -4, 0, 0, self.define.costId.coin, callback, partIds, 38 * lineNum + 70)
      local rBtn = getglobal("AvatarStoreMsgboxFrameRightBtn")
      rBtn:SetPoint(rBtn:GetPoint(), "AvatarStoreMsgboxFrameChenDi1", "bottomright", -80, -23)
    elseif costCoin > hasCoin then
      self:LaunchBuyCustomSkin(content, partIds, lineNum, eventTb, costCoin)
    elseif costBean > hasBean then
      self:LaunchBuyCustomSkin(content, partIds, lineNum, eventTb, costBean)
    elseif costPoint > hasPoint then
      self:ShowMiniPointNotEnough()
    end
  else
    ShowGameTipsWithoutFilter(self.define.ownedSkinTips, self.define.ownedSkinTipsTime)
  end
end

function ShopCtrl:LaunchBuyCustomSkin(content, partIds, lineNum, eventTb)
  self:BuyCustomSkinCallback("right", partIds, eventTb)
end

function ShopCtrl:ShowMiniPointNotEnough()
  if GetClientInfo():isPC() then
    ShowGameTips(GetS(55558))
  else
    local function OnPlayAd()
      local adPosition = 26
      
      local ad_platform_id = 0
      
      local function adPlaySuccess()
        local adPlatform = {platform_id = ad_platform_id}
        local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(adPosition)
        local code, result = AccountManager:ad_finish(adPosition, adPlatform)
        statisticsGameEventNew(1302, id, adPosition, "", "", "", "", "", "customSkinAd")
        AD_StandReportEventResult("0", adPosition)
      end
      
      local function adPlayFailed(resultCode)
        print("===##playCompetitionAd: adPlayFailed")
        AD_StandReportEventResult("0", adPosition, true, resultCode)
      end
      
      if IsAdUseNewLogic(adPosition) then
        local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(adPosition)
        if curWatchADType and id then
          ad_platform_id = id
          statisticsGameEventNew(1301, id, adPosition, "", "", "", GetCurrentCSRoomId())
          AD_StandReportEventShow("0", adPosition, true)
          ad_data_new.curADCallBack = adPlaySuccess
          ad_data_new.curADFailedCallBack = adPlayFailed
          t_ad_data.positionId = adPosition
          GetInst("AdService"):Ad_StartPlay(adPosition, function()
            local isSuccess = Advertisement:request(curWatchADType, id, adPosition)
            AD_StandReportEventActive(0, adPosition)
          end)
        end
      else
        local curWatchADType, id = t_ad_data.getWatchADIDAndType(adPosition)
        if curWatchADType and id then
          ad_platform_id = id
          AD_StandReportEventShow("0", adPosition, true)
          statisticsGameEventNew(1301, id, adPosition, "", "", "", GetCurrentCSRoomId())
          t_ad_data.curADCallBack = adPlaySuccess
          t_ad_data.curADFailedCallBack = adPlayFailed
          local isSuccess = Advertisement:request(curWatchADType, id, adPosition)
          AD_StandReportEventActive(0, adPosition)
        end
      end
    end
    
    MessageBox(76, GetS(55558), function(btn)
      if btn and btn == "right" then
        local adPosition = 26
        if IsAdUseNewLogic(adPosition) then
          isLoaded = ad_data_new.getAdLoadStatus(adPosition)
        else
          isLoaded = t_ad_data.getAdLoadStatus(adPosition)
        end
        if isLoaded then
          OnPlayAd()
        else
          ShowGameTips(GetS(4977))
        end
      end
    end)
  end
end

function ShopCtrl:BuyCustomSkinCallback(btnName, partIds, eventTb)
  if btnName == "right" then
    local costCoin, costBean, costPoint = self:GetCustomSkinTotalCost(partIds)
    if CheckMiniCoin(costCoin) == 0 then
      local hasCoin = AccountManager:getAccountData():getMiniCoin()
      local lackNum = costCoin - hasCoin
      local cost, buyNum = GetPayRealCost(lackNum)
      local text = GetS(self.define.lackCoin1, cost, buyNum)
      
      local function callback(btnName, cost)
        self:BuySkinLackCoinCallback(btnName, cost)
      end
      
      StoreMsgBox(6, text, GetS(self.define.lackCoin2), -1, lackNum, costCoin, nil, callback, cost)
    elseif CheckMiniBean(costBean) == 0 then
      self:BuySkinLackBeanCallback()
    elseif CheckMiniPoint(costPoint) == 0 then
      self:ShowMiniPointNotEnough()
    else
      local needRefresh = false
      local ownedData = {}
      for i = 1, #partIds do
        local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partIds[i])
        if partDef then
          if eventTb then
            eventTb.standby2 = partDef.ModelID
            eventTb.standby3 = partDef.Num
            eventTb.standby6 = nil
            standReportEvent("22", "AVATAR_RECOMMEND_POPUP", "PurchaseAll", "request", eventTb)
          end
          local code, param1, param2 = AccountManager:avatar_skin_buy(partDef.Uin, partDef.ModelID)
          if code == ErrorCode.OK then
            local aOwnedData = {
              AuthorUin = partDef.Uin,
              ModelID = partDef.ModelID,
              Part = partDef.Part,
              ExpireTime = -1
            }
            table.insert(ownedData, aOwnedData)
            needRefresh = true
            statisticsInGameToStr(42043, -1, get_userset_lang())
            local otherInfo = self.model:GetCommendAutoPlayUploadInfo()
            if otherInfo and otherInfo.groupIndex ~= nil and otherInfo.seatIndex ~= nil then
              statisticsInGameToStr(42017, -1, get_userset_lang(), otherInfo.groupIndex, otherInfo.seatIndex)
              self.model:SetCommendAutoPlayUploadInfo(nil)
            end
            if CheckActivityTriggerConfigEventContent(2010, partIds[i]) then
              ActivityTriggerReportEvent(2010, 1, partIds[i])
            end
            if eventTb then
              eventTb.standby2 = partDef.ModelID
              eventTb.standby3 = partDef.Num
              eventTb.standby6 = nil
              standReportEvent("22", "AVATAR_RECOMMEND_POPUP", "PurchaseAll", "success", eventTb)
            end
          else
            if code == self.define.partBuyErrorCode[1][1] then
              ShowGameTips(GetS(self.define.partBuyErrorCode[1][2]))
            elseif code == self.define.partBuyErrorCode[2][1] then
              ShowGameTips(GetS(self.define.partBuyErrorCode[2][2]))
            else
              ShowGameTips(GetS(self.define.partBuyErrorCode[3][2]))
            end
            if eventTb then
              eventTb.standby2 = partDef.ModelID
              eventTb.standby3 = partDef.Num
              eventTb.standby6 = code
              standReportEvent("22", "AVATAR_RECOMMEND_POPUP", "PurchaseAll", "failed", eventTb)
            end
          end
        end
      end
      if needRefresh then
        local miniUIManager = GetInst("MiniUIManager")
        local recommendCtrl = miniUIManager:GetUI("SkinShopRecommendCtrl")
        GetInst("ShopDataManager"):SetSkinPartOwnedFlag(ownedData)
        local isAvatarGroup = false
        if eventTb and eventTb.extra_id_type == "avatar_group" then
          self:PopGetCustomSkinView_BP(partIds)
          isAvatarGroup = true
        else
          self:PopGetCustomSkinView(partIds)
        end
        GetInst("eventMgr"):dispatch(EnumGameEvent.Shop_Skin_Buy_Finish, {
          ret = 0,
          isAvatarGroup = isAvatarGroup,
          partIds = partIds
        })
        self:RefreshCurView(self.define.viewRefresher.buySkin)
        GetInst("ShopDataManager"):UpdateSkinPartOwnedFlag(partIds)
        local customAutoGen = miniUIManager:GetUI("ShopCustomSkinLibv2AutoGen")
        if customAutoGen and customAutoGen.ctrl.FreshListView then
          customAutoGen.ctrl:FreshListView()
        end
        if recommendCtrl and recommendCtrl.RefreshView then
          recommendCtrl:RefreshView()
        end
      end
    end
  elseif btnName == "left" then
    local customSkinSaveCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinSave", "uiCtrlOpenList")
    if not customSkinSaveCtrl then
      self:RefreshCurView(self.define.viewRefresher.addWishList, {partIds = partIds})
    end
  end
  self.model:SetCommendAutoPlayUploadInfo(nil)
end

function ShopCtrl:GetCustomSkinTotalCost(partIds)
  local costCoin = 0
  local costBean = 0
  local costPoint = 0
  for i = 1, #partIds do
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partIds[i])
    local costTypeDef = self.define.costType
    if partDef and partDef.CostType == costTypeDef.coin then
      costCoin = costCoin + partDef.Num
    elseif partDef and partDef.CostType == costTypeDef.bean then
      costBean = costBean + partDef.Num
    elseif partDef and partDef.CostType == costTypeDef.point then
      costPoint = costPoint + partDef.Num
    end
  end
  return costCoin, costBean, costPoint
end

function ShopCtrl:GetCustomSkinPartName(partDef)
  local gameVersion = LuaInterface:getCltVersion()
  local partName = ""
  if partDef and partDef.AstringID ~= "" then
    local itemDef = ItemDefCsv:get(tonumber(partDef.AstringID))
    if itemDef then
      partName = itemDef.Name
    end
  end
  partName = partName .. "(" .. self.define.foreverStr .. ")"
  return partName
end

function ShopCtrl:GetCustomSkinPartDesc(partDef)
  local gameVersion = LuaInterface:getCltVersion()
  local Desc = ""
  if partDef then
    if partDef.Desc and partDef.Desc ~= "" then
      Desc = GetS(tonumber(partDef.Desc))
    else
      local itemDef = ItemDefCsv:get(tonumber(partDef.AstringID))
      if itemDef then
        Desc = itemDef.Desc
      end
    end
  end
  return Desc
end

function ShopCtrl:BuySkinLackCoinCallback(btnName, cost, otherInfo)
  if btnName == "right" then
    if otherInfo and otherInfo.entryType == 11 then
      GetInst("UIManager"):Close("ShopSkinDisplay")
    end
    NotEnoughMiniCoinCharge(btnName, cost)
  end
end

function ShopCtrl:BuySkinLackBeanCallback()
  ShowGameTips(GetS(self.define.lackBean), self.define.lackTipsTime)
  getglobal("BeanConvertFrame"):Show()
end

function ShopCtrl:MiniCoinBtnClicked(lastCtrl)
  if lastCtrl then
    GetInst("UIManager"):Close(lastCtrl.define.uiName)
  end
  self:ChangeTab(self.define.tabType.recharge, true)
  standReportEvent("22", "SHOP_TOP", "MiniCoin", "click", {
    standby1 = AccountManager:getAccountData():getMiniCoin()
  })
end

function ShopCtrl:MiniBeanBtnClicked(lastCtrl)
  getglobal("BeanConvertFrame"):Show()
  standReportEvent("22", "SHOP_TOP", "MiniBean", "click", {
    standby1 = AccountManager:getAccountData():getMiniBean()
  })
end

function ShopCtrl:MiniPointBtnClicked(lastCtrl)
  if lastCtrl then
    GetInst("UIManager"):Close(lastCtrl.define.uiName)
  end
  self:ChangeTab(self.define.tabType.advert, true)
  standReportEvent("22", "SHOP_TOP", "MiniPoint", "click", {
    standby1 = self.model:GetMiniPoint()
  })
end

function ShopCtrl:JumpUrl(skinId)
  if ns_version.skinIDJumpUrlist and skinId ~= nil and ns_version.skinIDJumpUrlist[skinId] and ns_version.skinIDJumpUrlist[skinId].url then
    open_http_link(ns_version.skinIDJumpUrlist[skinId].url)
  end
end

function ShopCtrl:OnlineShopBtnClicked()
  if if_show_onlineshop() then
    statisticsInGameToStr(42061, -1, get_userset_lang())
    open_http_link(ns_version.outer_shop.url)
    standReportEvent("22", "SHOP_TOP", "SurroundingShopMall", "click")
  end
end

function ShopCtrl:initMiniLotteryLinksData()
  self.mini_lottery_links = {}
  if not ns_version.mini_lottery then
    return
  end
  if GetClientInfo():isPC() then
    if not ns_version.mini_lottery.pc_links then
      ShowGameTips("error: mini_lottery.pc_links is nil!")
      return
    end
    if type(ns_version.mini_lottery.pc_links) ~= "table" then
      ShowGameTips("error: mini_lottery.pc_links is not a table!")
      return
    end
    local cfg_list = {}
    for k, url_cfg in pairs(ns_version.mini_lottery.pc_links) do
      if not url_cfg.apiids_list or type(url_cfg.apiids_list) ~= "table" then
        ShowGameTips("error: pc_links.apiids_list is nil or not a table!")
        return url_cfg
      end
      for _, apiid in pairs(url_cfg.apiids_list) do
        cfg_list[apiid] = url_cfg
      end
    end
    self.mini_lottery_links = cfg_list
    return
  end
  if not ns_version.mini_lottery.mobile_links then
    ShowGameTips("error: mini_lottery.mobile_links is nil!")
    return
  end
  if type(ns_version.mini_lottery.mobile_links) ~= "table" then
    ShowGameTips("error: mini_lottery.mobile_links is not a table!")
    return
  end
  local cfg_list = {}
  for k, url_cfg in pairs(ns_version.mini_lottery.mobile_links) do
    if not url_cfg.apiids_list or type(url_cfg.apiids_list) ~= "table" then
      ShowGameTips("error: mobile_links.apiids_list is nil or not a table!")
      return
    end
    for _, apiid in pairs(url_cfg.apiids_list) do
      cfg_list[apiid] = url_cfg
    end
    self.mini_lottery_links = cfg_list
  end
end

function ShopCtrl:OnlineMiniLotteryBtnClicked()
  standReportEvent("22", "SHOP_TOP", "MiniBoxDrawing", "click")
  if not self.mini_lottery_links then
    ShowGameTips("error: mini_lottery_links is nil")
    return
  end
  local linkCfg = self.mini_lottery_links[GetClientInfo():getApiId()]
  if not linkCfg then
    ShowGameTips(string.format("error: not found apiid %s url!", GetClientInfo():getApiId()))
    return
  end
  if linkCfg.isBroswerUrl then
    g_openBrowserUrlAuth(linkCfg.url)
  else
    open_http_link(linkCfg.url)
  end
end

function ShopCtrl:SkinUseBtnClicked()
  local cellIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID() + 1
  local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self:GetTagByTabType(curTabType)
    GetInst("UIManager"):GetCtrl(curTabTag):UseSkin(cellIndex, itemIndex)
  end
end

function ShopCtrl:SkinDetailBtnClicked()
  local cellIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID() + 1
  local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self:GetTagByTabType(curTabType)
    GetInst("UIManager"):GetCtrl(curTabTag):DisplaySkin(cellIndex, itemIndex)
    if curTabType == self.define.tabType.skinLib then
      local skinId = GetInst("UIManager"):GetCtrl(curTabTag):DisplaySkin(cellIndex, itemIndex)
      local seriesTitle = GetInst("UIManager"):GetCtrl("ShopSkinLib"):GetSeriesTitleBySkinID(skinId)
      local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
      local isNotOwn = skinTime == 0
      if isNotOwn then
        standReportEvent("22", "SHOP_SKIN_DRESSHOUSE", "SkinButton", "click", {
          slot = itemIndex,
          standby1 = skinId,
          standby2 = seriesTitle
        })
      else
        standReportEvent("22", "SHOP_SKIN_OWENEDHOUSE", "SkinButton", "click", {slot = itemIndex, standby1 = skinId})
      end
    end
  end
end

function ShopCtrl:SkinJumpPageBtnClicked()
  local cellIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID() + 1
  local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID()
  local curTabType = self.model:GetCurTabType()
  if curTabType == self.define.tabType.skinLib then
    local curTabTag = self:GetTagByTabType(curTabType)
    GetInst("UIManager"):GetCtrl(curTabTag):SkinJumpPageBtnClicked(cellIndex, itemIndex)
  end
end

function ShopCtrl:SkinBtnClicked()
  local cellIndex = this:GetParentFrame():GetClientID() + 1
  local itemIndex = this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local cfgData = GetInst("SkinShopRecommendConfig"):getTabData()
    local SkinCustomStartIdxStartIdx = self:GetSkinCustomStartIdx()
    local totalIndex = cfgData.ownedCustomSkinLib.index + SkinCustomStartIdxStartIdx
    if curTabType == totalIndex and cellIndex == 2 and itemIndex == 1 and GetInst("ShopDataManager"):IsCurrentSeatInfoGotTexture() then
      ShowGameTips(GetS(55582))
      return
    end
    local curTabTag = self:GetTagByTabType(curTabType)
    local skinId = GetInst("UIManager"):GetCtrl(curTabTag):DisplaySkin(cellIndex, itemIndex)
    if skinId and 0 < skinId then
      statisticsInGameToStr(42000, -1, get_userset_lang(), skinId)
    end
    if curTabType == self.define.tabType.skinLib then
      local skinId = GetInst("UIManager"):GetCtrl(curTabTag):DisplaySkin(cellIndex, itemIndex)
      local seriesTitle = GetInst("UIManager"):GetCtrl("ShopSkinLib"):GetSeriesTitleBySkinID(skinId)
      local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
      local isNotOwn = skinTime == 0
      if isNotOwn then
        standReportEvent("22", "SHOP_SKIN_DRESSHOUSE", "Skin", "click", {
          slot = itemIndex,
          standby1 = skinId,
          standby2 = seriesTitle
        })
      else
        standReportEvent("22", "SHOP_SKIN_OWENEDHOUSE", "Skin", "click", {slot = itemIndex, standby1 = skinId})
      end
    end
  end
end

function ShopCtrl:ShowSubTabRedTag(tabType, isShowRedTag)
end

local SkinCustomStartIdxStartIdx = 23

function ShopCtrl:GetSkinCustomStartIdx()
  return SkinCustomStartIdxStartIdx
end

function ShopCtrl:GetSkinCustomConfig()
  local cfgData = GetInst("SkinShopRecommendConfig"):getTabData()
  print("GetSkinCustomConfig data=", cfgData)
  local template = {
    index = 24,
    rootTabId = 3,
    tag = "ShopCustomSkinLib",
    bHide = false,
    nameID = 9175,
    icon = "icon_custom_n",
    subTabIndex = 1,
    nColor = {
      158,
      225,
      231
    },
    cColor = {
      255,
      153,
      63
    },
    needReport = true
  }
  local result = {}
  local startIdx = SkinCustomStartIdxStartIdx
  for k, data in pairs(cfgData) do
    if data.isOpen then
      local t = copy_table(template)
      t.index = startIdx + data.index
      t.nameID = data.nameID
      t.subTabIndex = data.index
      self.define.tabsDefine[data.order] = t
    end
  end
  print("GetSkinCustomConfig result = ", result)
end

function ShopCtrl:SkinBuyBtnClicked(isPointBuy)
  local cellIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID() + 1
  local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self:GetTagByTabType(curTabType)
    print("OwnedSkinsTask \231\130\185\229\135\187\232\180\173\228\185\176 curTabType=", curTabType, ",curTabTag=", curTabTag)
    GetInst("UIManager"):GetCtrl(curTabTag):BuySkin(cellIndex, itemIndex, isPointBuy)
  end
end

function ShopCtrl:PointBuySkin(skinId, AdPosition, position)
  local pointNum = self.model:GetMiniPoint()
  local pointSkinDef = GetInst("ShopConfig"):GetPointSkinCfg(skinId)
  if pointSkinDef == nil then
    return
  end
  AdPosition = AdPosition or 44
  local costNum = pointSkinDef.cost
  if pointNum >= costNum then
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
    if skinDef then
      local costName = GetS(23042)
      local skinName = skinDef.Name .. "(" .. self.define.foreverStr .. ")"
      local content = GetS(self.define.buyTips1, costName, costNum, skinName)
      
      local function callback(btnName)
        if btnName == "right" then
          local param = {
            skinId = skinId,
            buySkinType = self.define.buySkinType.forever,
            days = 1,
            other = nil
          }
          self:PointBuySkinOkOnClicked(skinId, param, position)
        end
      end
      
      StoreMsgBox(12, content, GetS(self.define.buyTips2), -4, costNum, costNum, nil, callback)
    end
  else
    local function callback(btnName)
      if btnName == "right" then
        if not GetInst("UIManager"):GetCtrl("ShopAdvert") then
          GetInst("UIManager"):Open("ShopAdvert")
          
          GetInst("UIManager"):Hide("ShopAdvert")
        end
        local shopAdvertCtrl = GetInst("UIManager"):GetCtrl("ShopAdvert")
        local adInfo = shopAdvertCtrl.model:GetAdInfo()
        if adInfo and adInfo.playAdNum and adInfo.playAdMaxNum and adInfo.playAdNum < adInfo.playAdMaxNum then
          GetInst("UIManager"):GetCtrl("ShopAdvert"):PlayAdBtnClicked(nil, AdPosition)
        else
          ShowGameTipsWithoutFilter(GetS(30120))
        end
      end
    end
    
    local curWatchADType, id
    if IsAdUseNewLogic(26) then
      curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(26)
    else
      curWatchADType, id = t_ad_data.getWatchADIDAndType(26)
    end
    statisticsGameEventNew(1300, id or "", AdPosition, "", "", "", GetCurrentCSRoomId())
    StoreMsgBox(13, GetS(30113), GetS(30123), -6, 0, costNum, nil, callback)
  end
end

function ShopCtrl:PointBuySkinOkOnClicked(skinid, param, position)
  local url = g_http_root_map .. "/miniw/php_cmd?act=minipoint2skin&skinid=%d&position=%d&" .. http_getS1()
  position = position or 1
  url = string.format(url, skinid, position)
  
  local function BuyCallback(data)
    if data then
      if data.ret == 0 then
        threadpool:delay(0.5, function()
          self:PointBuySuccess(param)
        end)
        return
      else
        ShowGameTipsWithoutFilter(GetS(9286))
        return
      end
    end
    ShowGameTipsWithoutFilter(GetS(9287))
  end
  
  ns_http.func.rpc(url, BuyCallback, nil, nil, true)
end

function ShopCtrl:PointBuySuccess(param)
  param.days = param.buySkinType + 1
  self:PopGetNormalSkinView(param)
  threadpool:delay(1, function()
    self:RefreshCurView(self.define.viewRefresher.buySkin)
  end)
end

function ShopCtrl:SkinJumpUrlClicked()
  local cellIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID() + 1
  local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self:GetTagByTabType(curTabType)
    GetInst("UIManager"):GetCtrl(curTabTag):JumpSkinUrl(cellIndex, itemIndex)
  end
end

function ShopCtrl:SkinDeleteBtnClicked()
  local cellIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID() + 1
  local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self:GetTagByTabType(curTabType)
    GetInst("UIManager"):GetCtrl(curTabTag):DeleteSkin(cellIndex, itemIndex)
  end
end

function ShopCtrl:SkinARUploadBtnClicked()
  if not AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.AR_PIC_UPLOAD) then
    return
  end
  local cellIndex = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID() + 1
  local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID()
  local curTabType = self.model:GetCurTabType()
  local cfgData = GetInst("SkinShopRecommendConfig"):getTabData()
  local SkinCustomStartIdxStartIdx = self:GetSkinCustomStartIdx()
  local totalIndex = cfgData.ownedCustomSkinLib.index + SkinCustomStartIdxStartIdx
  if curTabType ~= self.define.tabType.none and curTabType == totalIndex then
    GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):ARUpload(cellIndex, itemIndex, this:GetParentFrame())
  end
end

function ShopCtrl:SkinGroupSwitchBtnClicked()
end

function ShopCtrl:SkinPartUseBtnClicked()
  local cell = this:GetParentFrame()
  local partIndex = cell:GetClientID() + 1
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self:GetTagByTabType(curTabType)
    GetInst("UIManager"):GetCtrl(curTabTag):UseSkinPart(partIndex, this)
  end
end

function ShopCtrl:SkinPartBtnClicked()
  local cell = this
  local partIndex = cell:GetClientID() + 1
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self:GetTagByTabType(curTabType)
    GetInst("UIManager"):GetCtrl(curTabTag):UseSkinPart(partIndex, cell)
  end
end

function ShopCtrl:SkinPartBuyBtnClicked()
  local cell = this:GetParentFrame()
  local partIndex = cell:GetClientID() + 1
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self:GetTagByTabType(curTabType)
    if curTabTag == "ShopCustomSkinLib" then
      local group = cell:GetParentFrame()
      local parentIndex = group:GetClientID()
      GetInst("UIManager"):GetCtrl(curTabTag):BuySkinPart(partIndex, parentIndex, this)
    else
      GetInst("UIManager"):GetCtrl(curTabTag):BuySkinPart(partIndex)
    end
  end
end

function ShopCtrl:SkinPartDeleteBtnClicked()
  local cell = this:GetParentFrame()
  local partIndex = cell:GetClientID() + 1
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self:GetTagByTabType(curTabType)
    if curTabTag == "ShopCustomSkinLib" then
      local group = cell:GetParentFrame()
      local parentIndex = group:GetClientID()
      GetInst("UIManager"):GetCtrl(curTabTag):DeleteSkinPart(partIndex, parentIndex)
    else
      GetInst("UIManager"):GetCtrl(curTabTag):DeleteSkinPart(partIndex)
    end
  end
end

function ShopCtrl:SkinPartJumpBtnClicked()
  local cell = this:GetParentFrame()
  local partIndex = cell:GetClientID() + 1
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self:GetTagByTabType(curTabType)
    if curTabTag == "ShopCustomSkinLib" then
      local group = cell:GetParentFrame()
      local parentIndex = group:GetClientID()
      GetInst("UIManager"):GetCtrl(curTabTag):SkinPartJumpBtnClicked(partIndex, parentIndex)
    end
  end
end

local mouseUpTime, mouseUpName

function ShopCtrl:SkinPartBtnMouseDown()
  this:SetSize(self.define.partCell.minSize[1], self.define.partCell.minSize[2])
  self:SkinPartShowDetails(false)
end

function ShopCtrl:SkinPartBtnMouseDownUpdate()
  if arg1 >= 0.5 and GetClientInfo():isMobile() then
    local parentIndex = this:GetParentFrame():GetClientID()
    local index = this:GetClientID() + 1
    local btnName = this:GetName()
    self:SkinPartShowDetails(true, index, parentIndex, btnName)
  end
end

function ShopCtrl:SkinPartBtnMouseUp()
  this:SetSize(self.define.partCell.maxSize[1], self.define.partCell.maxSize[2])
  if GetClientInfo():isMobile() then
    self:SkinPartShowDetails(false)
  end
  local btnName = this:GetName()
  mouseUpTime = os.time()
  mouseUpName = btnName
end

function ShopCtrl:SkinPartBtnMouseLeave()
  self:SkinPartShowDetails(false)
end

function ShopCtrl:SkinPartBtnMouseEnter()
  local parentIndex = this:GetParentFrame():GetClientID()
  local index = this:GetClientID() + 1
  local btnName = this:GetName()
  if mouseUpName == btnName and 1 >= os.time() - mouseUpTime then
    return
  end
  print("SkinPartBtnMouseEnter: index = ", index, ", btnName = ", btnName)
  self:SkinPartShowDetails(true, index, parentIndex, btnName)
end

function ShopCtrl:GetPartDefByIndexForTipsFrame(index, parentIndex)
  local partDef
  if GetInst("UIManager"):GetCtrl("ShopCustomSkinSave", "uiCtrlOpenList") then
    partDef = GetInst("UIManager"):GetCtrl("ShopCustomSkinSave"):GetPartDefByIndex(index - 1, parentIndex)
  elseif GetInst("UIManager"):GetCtrl("ShopWishList", "uiCtrlOpenList") then
    partDef = GetInst("UIManager"):GetCtrl("ShopWishList"):GetPartDefByIndex(index - 1)
  else
    partDef = GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):GetPartDefByIndex(index)
  end
  return partDef
end

function ShopCtrl:SkinPartShowDetails(isShow, index, parentIndex, btnName)
  print("SkinPartShowDetails: index = ", index, ", btnName = ", btnName)
  if isShow then
    local partDef = self:GetPartDefByIndexForTipsFrame(index, parentIndex)
    if partDef then
      local partName = ""
      if partDef.AstringID ~= "" then
        local itemDef = ItemDefCsv:get(tonumber(partDef.AstringID))
        if itemDef then
          partName = itemDef.Name
        end
      end
      local Name = partName
      local Desc = self:GetCustomSkinPartDesc(partDef)
      local bShowIcon = true
      if partDef.Tag and partDef.Tag == 6 or partDef.Tag == 7 then
        bShowIcon = false
      end
      ShowAvatarTipsFrameEx(btnName, Name, partDef.CostType, partDef.Num, Desc, partDef.ownedTime, partDef.BeginTime, partDef.EndTime, bShowIcon)
    end
  else
    getglobal("AvatarTipsFrame"):Hide()
  end
end

function ShopCtrl:ReSetAllHead()
  Log("NewStoreFrame_ReSetAllHead:")
  local head_path_ = getkv("head_pic_cache")
  if head_path_ and 0 < #head_path_ and gFunc_isStdioFileExist(head_path_) then
    SetMiniLobbyRoleInfoIcon(head_path_)
    HeadCtrl:UseNewHead(1, head_path_)
  else
    local index = GetHeadIconIndex()
    SetMiniLobbyRoleInfoIcon("ui/roleicons/" .. index .. ".png")
    ns_playercenter.headIndexFile = "ui/roleicons/" .. index .. ".png"
    t_exhibition.playerinfo.headIndexFile = "ui/roleicons/" .. index .. ".png"
    HeadCtrl:UseNewHead(1, "ui/roleicons/" .. index .. ".png")
  end
end

function ShopCtrl:PopGetRoleView(param)
  GetInst("UIManager"):Open("ShopGain", {
    gainType = 1,
    id = param.model,
    type = param.type
  })
end

function ShopCtrl:PopGetMountView(param)
  GetInst("UIManager"):Open("ShopGain", {
    gainType = 2,
    id = param.model,
    type = param.type,
    lv = param.lv
  })
end

function ShopCtrl:PopGetNormalSkinView(param)
  GetInst("UIManager"):Open("ShopGain", {
    gainType = 3,
    id = param.skinId,
    days = param.days,
    num = param.num,
    tips = param.tips
  })
end

function ShopCtrl:PopGetCustomSkinView(partIds)
  if GetClientInfo():getIsOverseasVer() and 1 < #partIds then
    ShowMoreRewardExhibition(self.REFrom.SHOP_BUY, partIds)
  else
    local not_pop_avt = false
    for _, partId in pairs(partIds) do
      local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
      if partDef.ItemPresent and partDef.ItemPresent ~= "" then
        local itemDef = ItemDefCsv:get(tonumber(partDef.ItemPresent))
        if itemDef and itemDef.ShowType == 1 then
          GetInst("UIManager"):Open("ShopGain", {
            gainType = 3,
            id = itemDef.ShowId
          })
          not_pop_avt = true
          break
        end
      end
    end
    if not not_pop_avt then
      GetInst("UIManager"):Open("ShopGain", {gainType = 4, id = partIds})
    end
  end
end

function ShopCtrl:PopShareView(param)
  SetShareScene(param.shareType, param.shareType == "Custom" and param.ids or param.model)
  local param1 = {
    id = param.model,
    shareType = param.shareType,
    index = param.index,
    isShare = true
  }
  local action = 1
  local action_url
  if param.shareType == "role" then
    action = 3
    param1.gainType = 1
  elseif param.shareType == "ride" then
    action = 1
    param1.gainType = 2
  elseif param.shareType == "skin" then
    action = 2
    action_url = tostring(param.model)
    param1.gainType = 3
  elseif param.shareType == "Custom" then
    action = 26
    param1.gainType = 3
    param1.isCustomSkin = true
    param1.seatinfo = param.seatinfo
    action_url = ""
  elseif param.shareType == "qrCodeSkin" then
    action = 2
    param1.gainType = 5
    param1.RewardDisplay = param.RewardDisplay
  elseif param.shareType == "paint" then
    param1.gainType = 7
    param1.id = param.id
  elseif param.shareType == "weapon" then
    action = 57
    action_url = param.model
    param1.gainType = 8
    param1.weaponDesc = param.weaponDesc
    param1.weaponName = param.weaponName
    param1.weaponQuality = param.weaponQuality
    param1.weaponOther = param.weaponOther
  end
  ShareToDynamic:SetActionParameter(action, action_url)
  GetInst("UIManager"):Open("ShopGain", param1)
end

function ShopCtrl:IsEnterFromGoldenFruitDetail()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam.entryType and incomingParam.entryType == self.define.entryType.GoldenFruitDetail then
    return true
  end
  return false
end

function ShopCtrl:IsHaveTab(tabType)
  local exist = false
  for key, value in pairs(self.define.tabs) do
    if value.index == tabType and not value.bHide then
      exist = true
    end
  end
  if not exist then
    for key, value in pairs(self.define.subTabs) do
      for _, data in pairs(value) do
        if data.index == tabType and not value.bHide then
          exist = true
        end
      end
    end
  end
  return exist
end

function ShopCtrl:CanChangeTab(tabType)
  local flag = true
  if tabType == self.define.tabType.none then
    flag = false
  elseif tabType == self.define.tabType.gift then
  elseif tabType == self.define.tabType.prizeDraw then
    local prizeDrawCfg = GetInst("ShopConfig"):GetCfgByKey("prizeDraw")
    if not prizeDrawCfg then
      flag = false
    end
    statisticsInGameToStr(42070, -1, get_userset_lang())
  end
  if not flag then
    ShowGameTips(GetS(4085))
  end
  return flag
end

function ShopCtrl:preferentialCot(tabType)
  local flag = true
  if tabType == self.define.tabType.none then
    flag = false
  elseif tabType == self.define.tabType.gift then
  elseif tabType == self.define.tabType.mountsMall and not if_show_shop_subTabGashapon() then
    self:ChangeTab(self.define.tabType.gashapon)
    flag = false
  elseif tabType == self.define.tabType.prizeDraw then
    self:ChangeTab(self.define.tabType.gashapon)
    flag = false
  end
  return flag
end

function ShopCtrl:GetShopFirstTabType()
  local order_conf = GetInst("ShopConfig"):GetStoreTagOrder()
  if not order_conf or not next(order_conf.tag_order) then
    order_conf = GetInst("ShopConfig"):GetStoreTagOrderDefault()
  end
  for k, v in ipairs(self.define.tabs) do
    if not v.bHide then
      return v.index
    end
  end
  return self.define.tabType.commend
end

function ShopCtrl:IsShopTabCanShow(tabType)
  local order_conf = GetInst("ShopConfig"):GetStoreTagOrder()
  if not order_conf or not next(order_conf.tag_order) then
    order_conf = GetInst("ShopConfig"):GetStoreTagOrderDefault()
  end
  local idx = self:GetIdByTabType(tabType)
  local tabData = self.define.tabs[idx]
  if tabData then
    for k, v in pairs(order_conf.tag_order) do
      if tabData.order == tonumber(v) then
        return true
      end
    end
  end
  return false
end

function ShopCtrl:OnHandleFirtsEnterShop()
  local lastTime = getkv("LastEnterShopTime")
  local isFirst = false
  if lastTime == nil then
    isFirst = true
  elseif lastTime and lastTime ~= "" then
    local nowTime = os.date("%Y%m%d", os.time())
    lastTime = os.date("%Y%m%d", lastTime)
    if nowTime and lastTime and 0 < nowTime - lastTime then
      isFirst = true
    end
  end
  if isFirst then
    setkv("LastEnterShopTime", os.time())
    ShowGameTipsWithoutFilter(GetS(21069))
    ShowGameTipsWithoutFilter(GetS(21070))
  end
end

function ShopCtrl:OpenDealGiftFrame(data)
  standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT_USE", "-", "view")
  standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT_USE", "Use", "view")
  standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT_USE", "Later", "view")
  self.view:ShowDealLotteryView(true, data)
end

function ShopCtrl:OnOpenLotteryGiftFrameCloseBtnClicked()
  self.view:ShowDealLotteryView(false)
end

function ShopCtrl:OnOpenLotteryGiftFrameOpenBtnClicked()
  standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT_USE", "Use", "click")
  local giftID = this:GetClientUserData(0)
  local giftNum = this:GetClientUserData(1)
  if giftID and giftNum and 0 < giftID and 0 < giftNum then
    GetInst("ShopService"):ReqUseLotteryGift(giftID, giftNum, function(data, userdata)
      if not data then
        return
      end
      GetInst("ShopService"):ReqUserLuckyVal()
      local param = {
        isShow = true,
        awardData = data.items
      }
      GetInst("UIManager"):Open("ShopLotteryGift", param)
      threadpool:delay(2, function()
        if GetInst("UIManager"):GetCtrl("ShopWareInfo") then
          GetInst("UIManager"):GetCtrl("ShopWareInfo"):OnUpdateUI()
        end
      end)
    end)
  end
  self.view:ShowDealLotteryView(false)
end

function ShopCtrl:OnOpenLotteryGiftFrameWaitBtnClicked()
  standReportEvent("22", "SHOP_PREFERENCE_DRAWGIFT_USE", "Later", "click")
  self.view:ShowDealLotteryView(false)
end

function ShopCtrl:MakeUrl(server)
  local builder = {
    url = server,
    authparams = nil,
    addpath = function(self, _path)
      self.url = self.url .. _path
      return self
    end,
    addparam = function(self, name, value, url_escape)
      if value == nil then
        return self
      end
      value = url_escape and gFunc_urlEscape(value) or value
      local param = tostring(name) .. "=" .. value
      if self.authparams then
        self.authparams = self.authparams .. "&" .. param
      else
        self.authparams = param
      end
      return self
    end,
    finish = function(self)
      if self.authparams then
        self.url = self.url .. "&" .. self.authparams
      end
      self.url = self.url .. "&" .. http_getS1(true)
      return self.url
    end
  }
  return builder
end

function ShopCtrl:RequbscriptionStatus()
  local data = GetInst("ShopDataManager"):GetOrSubscriptionStatus()
  if not next(data) then
    GetInst("ShopService"):ReqPlayerSubscriptionStatus(function(ret)
      print("merci ret ", ret)
      if ret and ret[1] and ret[1].ret and ret[1].ret == 0 then
        GetInst("ShopDataManager"):SetSubscriptionStatus(ret.data_info)
        self:ShowSubscribeExpireTips()
      end
    end)
  end
end

function ShopCtrl:ShowSubscribeExpireTips()
  local lastTime = getkv("SubscripteExpireTime")
  local isFirst = false
  local expirefeeid = GetInst("ShopDataManager"):GetSubscribeExpireStatus()
  if next(expirefeeid) then
    if lastTime == nil then
      isFirst = true
    elseif lastTime and lastTime ~= "" then
      local nowTime = os.date("%Y%m%d", os.time())
      lastTime = os.date("%Y%m%d", lastTime)
      if nowTime and lastTime and tonumber(nowTime) - tonumber(lastTime) > 0 then
        isFirst = true
      end
    end
    if isFirst then
      setkv("SubscripteExpireTime", os.time())
      standReportEvent("22", "SHOP_SUBSCRIBE_OVER", "-", "view")
      standReportEvent("22", "SHOP_SUBSCRIBE_OVER", "Close", "view")
      standReportEvent("22", "SHOP_SUBSCRIBE_OVER", "Sure", "view")
      StoreMsgBox(14, GetS(70642), GetS(70641), -4, "", "", nil, function(btn)
        if btn == "center" then
          global_jump_ui(41)
          standReportEvent("22", "SHOP_SUBSCRIBE_OVER", "Sure", "click")
        end
      end)
    end
  end
end

function ShopCtrl:ExclusiveTabBtnClicked()
  local tabType = this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  if tabType ~= curTabType then
    self:ChangeTab(tabType, true, nil, true)
  end
  self:OnTabRedDotCancel(tabType, nil)
  if tabType == self.define.tabType.role then
    standReportEvent("22", "SHOP_WELFARE_SHOP", "RoleTab", "click", {standby1 = 1})
  elseif tabType == self.define.tabType.sprayPaint then
    standReportEvent("22", "SHOP_WELFARE_SHOP", "GraffitiTab", "click", {standby1 = 1})
  end
end

function ShopCtrl:FragmentBtnClicked(clickType)
  UIPackage:addPackage("miniui/miniworld/common")
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/c_minilobby",
    "miniui/miniworld/c_shop",
    "miniui/miniworld/c_ingame",
    "miniui/miniworld/UIEditor"
  })
  GetInst("MiniUIManager"):OpenUI("shopMountsConvert", "miniui/miniworld/shopMounts", "shopMountsConvertAutoGen", {type = clickType})
  local ShopMountsCtr = GetInst("UIManager"):GetCtrl("ShopMounts")
  local curIndex = ShopMountsCtr and ShopMountsCtr.model:GetCurSelectRideIndex() or 1
  local horseId = ShopMountsCtr and ShopMountsCtr.model:GetRideHorseId(curIndex) or 1
  if clickType == 1 then
    standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "LowerAddButton", "click", {standby1 = horseId})
    getglobal("ShopTopPanelMiddleHorsePointRedTag"):Hide()
  elseif clickType == 2 then
    standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "SeniorAddButton", "click", {standby1 = horseId})
    getglobal("ShopTopPanelHighHorsePointRedTag"):Hide()
  end
end

function ShopCtrl:AddCfgPackageList(list)
  local packages = {}
  for i, v in ipairs(list or {}) do
    table.insert(packages, "miniui/miniworld/" .. v)
  end
  if 0 < #packages then
    GetInst("MiniUIManager"):AddPackage(packages)
  end
end

function ShopCtrl:LotteryBtnClicked(clickType)
  local strList = {
    "cheap_gambling",
    "expensive_gambling"
  }
  local buyNum = this:GetClientUserData(0)
  local buyType = this:GetClientUserData(1)
  local buyTypeStr = strList[buyType] or "cheap_gambling"
  GetInst("buyActivityTicketManger"):OpenBuyActivityTicketView(buyNum, buyTypeStr)
end

function ShopCtrl:WeaponBtnClicked()
  local weaponIndex = this:GetClientID() + 1
  if if_show_shop_weaponStyle() then
    GetInst("UIManager"):GetCtrl("ShopWeapon"):SelectWeapon(weaponIndex)
  else
    GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):SelectWeapon(weaponIndex)
  end
end

function ShopCtrl:WeaponBuyBtnClicked()
  local cell = this:GetParentFrame()
  local weaponIndex = cell:GetClientID() + 1
  if if_show_shop_weaponStyle() then
    GetInst("UIManager"):GetCtrl("ShopWeapon"):BuyWeaponSkin(weaponIndex)
  else
    GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):BuyWeaponSkin(weaponIndex)
  end
end

function ShopCtrl:WeaponDetailBtnClicked()
  local cell = this:GetParentFrame()
  local weaponIndex = cell:GetClientID() + 1
  if if_show_shop_weaponStyle() then
    GetInst("UIManager"):GetCtrl("ShopWeapon"):WeaponDetailBtnClicked(weaponIndex)
  else
    GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):WeaponDetailBtnClicked(weaponIndex)
  end
end

function ShopCtrl:WeaponUseBtnClicked(useType)
  local cell = this:GetParentFrame()
  local weaponIndex = cell:GetClientID() + 1
  if if_show_shop_weaponStyle() then
    GetInst("UIManager"):GetCtrl("ShopWeapon"):WeaponUseBtnClicked(useType, weaponIndex)
  else
    GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):WeaponUseBtnClicked(useType, weaponIndex)
  end
end

function ShopCtrl:ShowOwnerWeaponSortTypePanel()
  GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):ShowOwnerWeaponSortTypePanel()
end

function ShopCtrl:OwnerWeaponSkinTypeBtnClicked()
  local index = this:GetClientID()
  GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):OwnerWeaponSortTypeBtnClicked(index)
end

function ShopCtrl:OwnerWeaponUseBtnClicked(useType)
  local groupIndex = this:GetParentFrame():GetParentFrame():GetClientID() + 1
  local index = this:GetParentFrame():GetClientID()
  GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):OwnerWeaponUseBtnClicked(useType, groupIndex, index)
end

function ShopCtrl:OwnerWeaponCellBtnClicked()
  local groupIndex = this:GetParentFrame():GetClientID() + 1
  local index = this:GetClientID()
  GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):OwnerWeaponCellBtnClicked(groupIndex, index)
end

function ShopCtrl:OwnerWeaponSkinDisplaySwitch()
  local cell = this
  if cell then
    local switchName = this:GetName()
    local state = 0
    local bkg = getglobal(this:GetName() .. "Bkg")
    local point = getglobal(switchName .. "Point")
    if point:GetRealLeft() - bkg:GetRealLeft() > 20 then
      state = 0
    else
      state = 1
    end
    local point = getglobal(switchName .. "Point")
    local uiName = cell:GetName() .. "Name"
    if state == 1 then
      point:SetPoint("right", switchName, "right", 0, 0)
      getglobal(uiName):SetText(GetS(21742))
      ShowGameTips(GetS(self.define.weaponSkinSwitchOpenTip))
    else
      point:SetPoint("left", switchName, "left", 0, 0)
      getglobal(uiName):SetText(GetS(21743))
      ShowGameTips(GetS(self.define.weaponSkinSwitchCloseTip))
    end
    getglobal(uiName):SetPoint("center", switchName .. "Point", "center", 0, 0)
    setkv("weaponskinswitch", state)
    standReportEvent("22", "SHOP_GUN_HAVE", "Exhibition", "click", {standby1 = state})
  end
end

function ShopCtrl:initRedDotDict()
  local E_MergeDataType = NewRedDotConst.E_MergeDataType
  self.mRedDotUIDict = {}
  self.mRedDotUIDict[E_MergeDataType.ShopPreferential] = self.define.tab_enum.preferential
  self.mRedDotUIDict[E_MergeDataType.ShopGashapon] = self.define.tab_enum.gashapon
  self.mRedDotUIDict[E_MergeDataType.ShopCustomSkinLib] = self.define.tab_enum.customSkinLib
  self.mRedDotUIDict[E_MergeDataType.ShopDebris] = self.define.tab_enum.debris
  self.mRedDotUIDict[E_MergeDataType.ShopAdvert] = self.define.tab_enum.advert
  self.mRedDotUIDict[E_MergeDataType.ShopSkin] = self.define.tab_enum.skinLib
end

function ShopCtrl:removeRedDotListeners()
  if self.mRedDotListenerKeys then
    LogRedDot("\229\149\134\229\159\142-\231\167\187\233\153\164\229\164\141\229\144\136\230\149\176\230\141\174\231\154\132\231\186\162\231\130\185\231\155\145\229\144\172")
    for mergeType, key in pairs(self.mRedDotListenerKeys) do
      NewRedDotMgr:UnRegMergeRedDotRefresh(mergeType, key)
    end
  end
  self.mRedDotListenerKeys = {}
end

function ShopCtrl:onUpdateRedDot(uiType, redDotType, redDotNum)
  if not uiType then
    return
  end
  local tabType = self.mRedDotUIDict[uiType]
  if not tabType then
    return
  end
  local data = self.define.tabsDefine[tabType]
  local btn = getglobal(data.bindBtnName)
  self:updateRedDot(btn, data)
end

function ShopCtrl:addRedDotListeners()
  LogRedDot("\229\149\134\229\159\142-\230\183\187\229\138\160\229\164\141\229\144\136\230\149\176\230\141\174\231\154\132\231\186\162\231\130\185\231\155\145\229\144\172")
  self:initRedDotDict()
  self:removeRedDotListeners()
  for mergeType, _ in pairs(self.mRedDotUIDict) do
    local listenerKey = NewRedDotMgr:RegMergeRedDotRefresh(mergeType, cc.handler(self, self.onUpdateRedDot))
    self.mRedDotListenerKeys[mergeType] = listenerKey
  end
end

return ShopCtrl
