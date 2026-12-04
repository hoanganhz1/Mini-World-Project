local ShopCustomSkinLibCtrl = Class("ShopCustomSkinLibCtrl", ClassList.UIBaseCtrl)

function ShopCustomSkinLibCtrl:Create(param)
  return ClassList.ShopCustomSkinLibCtrl.new(param)
end

function ShopCustomSkinLibCtrl:Init(param)
  self.define.tabs = GetInst("SkinShopRecommendConfig"):getTabData()
  self.define.actorView = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      25,
      -320
    },
    actorScale = 1.5,
    actorPosition2 = {
      0,
      -10,
      -320
    },
    actorScale2 = 1.6,
    actorId = 4000,
    seatActorId = 6666,
    actorAnimType = 3,
    actorBodyType = 3,
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    actorRotateAngle = -25,
    actorAnimId = 100100,
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360
  }
  self.define.dress = {
    partTypes = {
      {
        index = 1,
        partType = 10,
        nameID = 9277,
        icon = "icon_custom_all.png",
        oID = "AllTab"
      },
      {
        index = 2,
        partType = 11,
        nameID = 1051,
        icon = "icon_custom_record.png",
        oID = "HistoryTab"
      },
      {
        index = 3,
        partType = 1,
        nameID = 9235,
        icon = "icon_custom_head.png",
        oID = "HeadDressTab"
      },
      {
        index = 4,
        partType = 2,
        nameID = 9236,
        icon = "icon_custom_Expression",
        oID = "ExpressionTab"
      },
      {
        index = 5,
        partType = 3,
        nameID = 9237,
        icon = "icon_custom_mask.png",
        oID = "FacialDecorationTab"
      },
      {
        index = 6,
        partType = 4,
        nameID = 9238,
        icon = "icon_custom_cloth.png",
        oID = "JacketTab"
      },
      {
        index = 7,
        partType = 5,
        nameID = 9278,
        icon = "icon_custom_hands.png",
        oID = "HandDressTab"
      },
      {
        index = 8,
        partType = 6,
        nameID = 9239,
        icon = "icon_custom_pants.png",
        oID = "TrousersTab"
      },
      {
        index = 9,
        partType = 7,
        nameID = 9240,
        icon = "icon_custom_shoes.png",
        oID = "ShoesTab"
      },
      {
        index = 10,
        partType = 8,
        nameID = 9241,
        icon = "icon_custom_back.png",
        oID = "BackDecorationTab"
      },
      {
        index = 11,
        partType = 9,
        nameID = 9279,
        icon = "icon_custom_foot.png",
        oID = "FootprintTab"
      }
    },
    partAnims = {
      100401,
      nil,
      nil,
      100402,
      100403,
      100404,
      nil,
      100405,
      nil
    },
    offsetX = -15,
    offsetY = 12,
    tabHeight = 68
  }
  self.define.skinPartTypeNum = 11
  self.define.skinPartType = {
    none = 0,
    head = 1,
    face = 2,
    mask = 3,
    coat = 4,
    glove = 5,
    pants = 6,
    shoes = 7,
    back = 8,
    footprint = 9
  }
  self.define.arFactory = {
    breakRuleTips1 = 10579,
    breakRuleTips2 = 10580,
    inGameTips = 20226,
    fullSeatTips = 20235,
    statisticsId = 50000
  }
  self.define.wishListEmptyTips = 9280
  self.define.partListView = {
    width = 450,
    height = 543,
    cellCountOfRow = 3,
    startOffsetX = 5,
    offsetX = 147,
    offsetY = 10,
    cellWidth = 132,
    cellHeight = 180
  }
  self.define.part = {
    iconPath = "ui/roleicons/avatar_icon1000_%s.png",
    defaultIconPath = "ui/roleicons/sdjm_bd07_no.png",
    sortBase1 = 1000000,
    sortBase2 = 10000,
    sortBase3 = 100,
    sortBase4 = 1
  }
  self.define.skinListView = {
    width = 1100,
    height = 600,
    titleHeight = 46,
    itemHeight = 300,
    cellCountOfRow = 5,
    titleStartOffsetX = 0,
    titleStartOffsetY = 0,
    itemStartOffsetX = 15,
    itemStartOffsetY = 10,
    offsetX = 147,
    offsetY = 10
  }
  self.define.sortType = {
    default = 1,
    time = 2,
    priceDrop = 3,
    priceRise = 4,
    maleFirst = 5,
    famaleFirst = 6,
    owned = 7,
    minibean = 8,
    minipoint = 9,
    advertobtain = 10
  }
  self.define.sortText = {
    [1] = GetS(30031),
    [2] = GetS(30032),
    [3] = GetS(30033),
    [4] = GetS(30034),
    [5] = GetS(30035),
    [6] = GetS(30036),
    [7] = GetS(55559),
    [8] = GetS(55549),
    [9] = GetS(55556),
    [10] = GetS(55557)
  }
  self.define.dayTimeBase = 86400
  self.define.leftDayTips = 9009
  self.define.specialPriceTips = 950
  self.define.hotSaleTips = 9285
  self.define.limitSaleTips = 21727
  self.define.limitBuyTips = 21816
  self.define.activityGetTips = 21729
  self.define.useBtn = {cancel = 3018, tryOn = 9283}
  self.define.costType = {
    none = 0,
    prop_exCoin = 1,
    coin = 2,
    prop = 3,
    bean = 4,
    prop_exBean = 5,
    point = 8,
    advert = 9
  }
  self.define.seatCostType = {
    none = 0,
    bean = 1,
    coin = 2
  }
  self.define.costIconId = {
    none = 0,
    bean = 10000,
    coin = 10002
  }
  self.define.costTitleId = {
    none = 0,
    bean = 372,
    coin = 74,
    unlock = 9229,
    empty = 20239
  }
  self.define.seat = {
    seatType = {
      none = 0,
      normal = 1,
      ar = 2,
      wear = 3
    },
    titleId = {9246, 20232},
    tipsId = 20488,
    groupSeatMaxNum = 5,
    deleteFail = 773,
    messageBoxType = 5,
    messageBoxTips = 9176,
    unlockTips = 9184,
    lackCoin = 453,
    lackCoin2 = 456,
    lackBean = 4775,
    unlockSuccess = 4773,
    unlockConfirm = 3802
  }
  self.define.useBtn2 = {cancel = 3018, use = 186}
  self.define.saveBtn = {
    unOwnedTips1 = 21728,
    unOwnedTips2 = 21730,
    save = 9178,
    seatFull = 9183,
    sure = 9187,
    defaultScale = 1,
    defaultName = 9255,
    statisticsId = 20001,
    saveFail = 3941
  }
  self.define.friendGiftBtn = {
    unGiftTips1 = 30177,
    unGiftTips2 = 30177,
    unGiftTips3 = 30172,
    isEmpty = 30171,
    DefPart = {
      [1] = 2,
      [4] = 3,
      [6] = 4
    }
  }
  self.define.searchPartType = 12
  self.define.wishListFullTips = 9272
  self.define.wishListExist = 9281
  self.define.wishListAdded = 9282
  self.define.ARPicCheckState = {
    passAudit = 1,
    waitUpload = 2,
    inAudit = 3,
    violation = 4
  }
  self.define.ARUploadLimit = _G.ns_version.custom_skin_upload_oneday or 5
  self.define.ShopServiceInst = GetInst("ShopService")
end

function ShopCustomSkinLibCtrl:Start()
  self.view:UpdateBtnARFactory(not SdkManager:isCollapsableDevice())
end

function ShopCustomSkinLibCtrl:Refresh()
  self.define.tabs = GetInst("SkinShopRecommendConfig"):getTabData()
  if EnableShopCustomSkinLibClearARPic then
    self:ClearARPicture()
    EnableShopCustomSkinLibClearARPic = false
  end
  local incomingParam = self.model:GetIncomingParam()
  local tabType = self.model:GetCurTabType()
  if incomingParam and incomingParam.tabType then
    tabType = incomingParam.tabType
  end
  if tabType == self.define.tabs.customSkinLibv2.index then
    self:ChangeTab(tabType, true)
    return
  end
  self.model:OrganizeSkinSeatInfo()
  if incomingParam and incomingParam.needReport then
    self:ReportTabClickEvent(tabType)
  end
  self:FreshTab()
  self:ChangeTab(tabType, true)
  self.view:InitActor()
  self.view:UpdateByAvatarVIP()
  self:CheckIsLoading()
  self:ReportCustomSkinLibViewEvent()
end

function ShopCustomSkinLibCtrl:ReportTabClickEvent(tabType)
  if tabType == self.define.tabs.customSkinLib.index then
    standReportEvent("22", "SHOP_AVATAR_FRAME", "AvatarShop", "click")
  elseif tabType == self.define.tabs.ownedCustomSkinLib.index then
    standReportEvent("22", "SHOP_AVATAR_FRAME", "AvatarOwnedHouse", "click")
  elseif tabType == self.define.tabs.recommendSkinLib.index then
    standReportEvent("22", "SHOP_AVATAR_FRAME", "AvatarRecommendation", "click")
  end
end

function ShopCustomSkinLibCtrl:FreshTab()
  self.view:FreshTab(self.define.tabs)
end

function ShopCustomSkinLibCtrl:ReqRecommendedList()
  local url = g_http_common .. "miniw/business?"
  local reqParams = {
    act = "skinshop_customize"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ns_http.func.rpc(url, function(data, userData)
    print("ReqRecommendedList ret", data)
    if data and data.ret == 0 then
      self.model:SetRecommendedList(data.skin_list)
      if next(data.skin_list) then
        self:RandomBtnClicked()
      end
    end
  end, nil, nil, true, true)
end

function ShopCustomSkinLibCtrl:Reset()
end

function ShopCustomSkinLibCtrl:ClearCache()
  self.model:ClearTabOpenList()
  self.model:SetCurTabType(1)
  self.model:SetCurPartType(self.define.dress.partTypes[1].partType)
  self.model:SetCurPartIndex(0)
  self.model:SetCurPartSortType(self.define.sortType.default)
  self.model:SetCurSkinIndex(0, 0)
  self.view:ClearAllActor()
  local footPrint = UIActorBodyManager:getPointBody(1, false)
  footPrint:stopEffectParticle(true)
end

function ShopCustomSkinLibCtrl:Show(isBtnClick)
  self.view:AttachAllActor()
  self:CheckIsLoading()
  self.model.data.recommendIndex = 0
  local tabType = self.model:GetCurTabType()
  self:ChangeTab(tabType)
  self.model:RepAiRecommend()
  self:ReportCustomSkinLibViewEvent()
end

function ShopCustomSkinLibCtrl:Hide()
  local miniUIManager = GetInst("MiniUIManager")
  local ui = miniUIManager:GetUI("SkinShopRecommendCtrl")
  if ui then
    ui:HideView()
  end
  self.model.data.recommendIndex = 0
  miniUIManager:HideUI("ShopCustomSkinLibv2AutoGen")
  self.view:DetachAllActor()
end

function ShopCustomSkinLibCtrl:CheckIsLoading()
  local isFinish = self.define.ShopServiceInst:IsFinishDownLoadSkinPartRes()
  if isFinish then
    self.view:ShowLoading(false)
  else
    self.view:ShowLoading(true)
  end
end

function ShopCustomSkinLibCtrl:ChangeTab(tabType, isOpen, data)
  print("testShopCustomSkinLibCtrl ChangeTab tabType = ", tabType)
  local tabOpenList = self.model:GetTabOpenList()
  self.view:HidePage(self.define.tabs.customSkinLib.node)
  self.view:HidePage(self.define.tabs.ownedCustomSkinLib.node)
  local miniUIManager = GetInst("MiniUIManager")
  local ui = miniUIManager:GetUI("SkinShopRecommendCtrl")
  if ui then
    ui:HideView()
  end
  ui = miniUIManager:GetUI("ShopCustomSkinLibv2AutoGen")
  if ui then
    miniUIManager:HideUI("ShopCustomSkinLibv2AutoGen")
  end
  self.model:SetCurTabType(tabType)
  self.view:UpdateTab(tabType)
  if tabType ~= self.define.tabs.none then
    if not tabOpenList[tabType] then
      self.view:InitPage(tabType)
      if tabType == self.define.tabs.customSkinLib.index then
        self.view:ShowPage(tabType, self.define.tabs.customSkinLib.node)
        self.model:AddTabToOpenList(tabType)
        self:ChangePartType(self.define.dress.partTypes[1].partType, isOpen)
      elseif tabType == self.define.tabs.ownedCustomSkinLib.index then
        self.view:ShowPage(tabType, self.define.tabs.ownedCustomSkinLib.node)
        self.model:AddTabToOpenList(tabType)
      elseif tabType == self.define.tabs.recommendSkinLib.index then
        miniUIManager:AddPackage({
          "miniui/miniworld/common",
          "miniui/miniworld/common_universe"
        })
        miniUIManager:OpenUI("SkinShopRecommend", "miniui/miniworld/SkinShopRecommend", "SkinShopRecommendCtrl", data or {})
      elseif tabType == self.define.tabs.customSkinLibv2.index and IsUIFrameShown("Shop") then
        data = {openData = data}
        data.UpdateView = true
        data.fullScreen = {Type = "Normal"}
        data.fatherNodeName = "Shop"
        miniUIManager:AddPackage({
          "miniui/miniworld/common",
          "miniui/miniworld/common_universe",
          "miniui/miniworld/ShopCustomSkinLibv2"
        })
        miniUIManager:OpenUI("ShopCustomSkinLibv2", "miniui/miniworld/ShopCustomSkinLibv2", "ShopCustomSkinLibv2AutoGen", data)
      end
    else
      self.view:UpdateByAvatarVIP()
      self.model:OrganizeSkinSeatInfo()
      for key, value in pairs(self.define.tabs) do
        if tabType == value.index then
          self.view:ShowPage(value.index, value.node)
          break
        end
      end
    end
    statisticsInGameToStr(42040, -1, get_userset_lang(), tabType)
    self:ReportCustomSkinLibSubpageViewEvent(tabType)
  end
end

function ShopCustomSkinLibCtrl:TryOnCurSkinParts()
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  for k, v in pairs(tryOnSkinParts) do
    local shopCtrl = self.model:GetIncomingParam().shopCtrl
    shopCtrl:UseSkin(2, {
      id = v.ModelID,
      body = self.view:GetActor(),
      actorView = self.view:GetActorView(),
      isUse = true
    })
  end
end

function ShopCustomSkinLibCtrl:ReportCustomSkinLibSubpageViewEvent(tabType)
  if tabType == self.define.tabs.customSkinLib.index then
    standReportEvent("22", "SHOP_AVATAR_SHOP", "-", "view")
    standReportEvent("22", "SHOP_AVATAR_SHOP", "CleanUp", "view")
    standReportEvent("22", "SHOP_AVATAR_SHOP", "Preservation", "view")
    if getglobal("ShopCustomSkinLibPage1ActorFriendGiftBtn"):IsShown() then
      standReportEvent("22", "SHOP_AVATAR_SHOP", "GiftToFriend", "view")
    end
    standReportEvent("22", "SHOP_AVATAR_SHOP", "SwitchSet", "view")
    standReportEvent("22", "SHOP_AVATAR_SHOP", "WishList", "view")
    for key, value in pairs(self.define.dress.partTypes) do
      standReportEvent("22", "SHOP_AVATAR_SHOP", value.oID, "view")
    end
  elseif tabType == self.define.tabs.ownedCustomSkinLib.index then
    standReportEvent("22", "SHOP_AVATAR_OWNEDHOUSE", "-", "view")
  end
end

function ShopCustomSkinLibCtrl:JumpHistoryPartType(partIds)
  self:ChangeTab(self.define.tabs.customSkinLib.index)
  self:ChangePartType(self.define.dress.partTypes[2].partType)
  self:ClearBtnClicked()
  local customSkinDef = GetInst("ShopDataManager"):GetSkinPartDefById(partIds)
  for i = 1, #customSkinDef do
    self:TryOnSkinPart(customSkinDef[i])
  end
  for i = 1, #partIds do
    GetInst("ShopDataManager"):AddPartToHistory(partIds[i])
  end
  self.model:GetPartHistory()
  local curPartType = self.model:GetCurPartType()
  if curPartType == self.define.dress.partTypes[2].partType then
    self.view:UpdatePartListView(false)
  end
end

function ShopCustomSkinLibCtrl:TabBtnClicked(tab)
  local tabType = tab or this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  print("ShopCustomSkinLibCtrl:TabBtnClicked", tabType)
  if tabType ~= curTabType then
    self:ChangeTab(tabType)
    if tabType == self.define.tabs.customSkinLib.index then
      standReportEvent("22", "SHOP_AVATAR_FRAME", "AvatarShop", "click")
    elseif tabType == self.define.tabs.ownedCustomSkinLib.index then
      standReportEvent("22", "SHOP_AVATAR_FRAME", "AvatarOwnedHouse", "click")
    elseif tabType == self.define.tabs.recommendSkinLib.index then
      standReportEvent("22", "SHOP_AVATAR_FRAME", "AvatarRecommendation", "click")
    end
  end
end

function ShopCustomSkinLibCtrl:TestTool()
  getglobal("ShopCustomSkinTool"):Show()
end

function ShopCustomSkinLibCtrl:ARFactoryBtnClicked()
  if not if_open_ar_factory() then
    ShowGameTips(GetS(100264))
    return
  end
  if ns_data.IsGameFunctionProhibited("u", self.define.arFactory.breakRuleTips1, self.define.arFactory.breakRuleTips2) then
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(self.define.arFactory.inGameTips))
    return
  end
  statisticsGameEvent(self.define.arFactory.statisticsId, "%lls", "SkinARCameraBtn")
  statisticsGameEvent(self.define.arFactory.statisticsId, "%lls", "StartARCameraBtn")
  GetInst("UIManager"):Open("ShopARFactory", {entryType = 1})
  statisticsGameEventNew(50010, 2)
  standReportEvent("22", "SHOP_AVATAR_FRAME", "MiniStarWorkShop", "click")
end

function ShopCustomSkinLibCtrl:ChangePartType(partType, isOpen)
  self.model:SetCurPartType(partType)
  local index = self:PartTypeToTypeIndex(partType)
  self.view:UpdatePartTypeTab(index)
  local sortType = self.define.sortType.default
  if not isOpen then
    self.model:SetCurPartSortType(sortType)
    self.model:SortSkinPartDefs(sortType)
    self.view:SetSortText(sortType)
  end
  if isOpen then
    GetInst("MiniUIScheduler"):regGloabel(function()
      self.view:UpdatePartListView()
    end, 0, 0, 0.05, false)
  else
    self.view:UpdatePartListView()
  end
  local cellCount = self:GetPartCellCount()
  if 0 < cellCount or index and index == 2 then
    self.view:ShowNullTip(false)
  else
    self.view:ShowNullTip(true)
  end
  statisticsInGameToStr(42050, -1, get_userset_lang(), partType)
end

function ShopCustomSkinLibCtrl:PartTypeBtnClicked()
  local index = this:GetClientID()
  local partType = self:PartTypeIndexToType(index)
  local curPartType = self.model:GetCurPartType()
  if partType ~= curPartType then
    self:ChangePartType(partType)
    if self.define.dress.partTypes[index] then
      local oID = self.define.dress.partTypes[index].oID
      standReportEvent("22", "SHOP_AVATAR_SHOP", oID, "click")
    end
  end
end

function ShopCustomSkinLibCtrl:PartTypeIndexToType(index)
  local partTypesDef = self.define.dress.partTypes
  return partTypesDef[index].partType
end

function ShopCustomSkinLibCtrl:PartTypeToTypeIndex(partType)
  local partTypesDef = self.define.dress.partTypes
  for i = 1, #partTypesDef do
    local aPartTypeDef = partTypesDef[i]
    if aPartTypeDef.partType == partType then
      return aPartTypeDef.index
    end
  end
end

function ShopCustomSkinLibCtrl:RandomBtnClicked()
  self:ClearBtnClicked()
  local recommendPart = self.model:GetRecommendPart()
  local randomSkins, randomIndex, itemSkin, customSkinDef, str
  if next(recommendPart) then
    randomSkins = recommendPart
    local randomIndex = self.model.data.recommendIndex + 1
    local count = #randomSkins
    if randomIndex > count then
      randomIndex = 1
    end
    self.model.data.recommendIndex = randomIndex
    itemSkin = randomSkins[randomIndex]
    customSkinDef = GetInst("ShopDataManager"):GetSkinPartDefById(itemSkin.avatar_list)
    str = table.concat(itemSkin.avatar_list, ",")
    for i = 1, #itemSkin.avatar_list do
      local id = itemSkin.avatar_list[i]
      GetInst("ShopDataManager"):AddPartToHistory(id)
    end
  else
    randomSkins = GetInst("ShopConfig"):GetRandomSkins()
    randomIndex = math.random(1, #randomSkins)
    itemSkin = randomSkins[randomIndex]
    str = table.concat(itemSkin.id, ",")
    customSkinDef = GetInst("ShopDataManager"):GetSkinPartDefById(itemSkin.id)
    for i = 1, #itemSkin.id do
      local id = itemSkin.id[i]
      GetInst("ShopDataManager"):AddPartToHistory(id)
    end
  end
  print("recommendPart111", recommendPart)
  print("recommendPart111", itemSkin)
  print("recommendPart111", customSkinDef)
  for i = 1, #customSkinDef do
    self:TryOnSkinPart(customSkinDef[i], true)
  end
  local animId = self.define.dress.partAnims[4]
  local _actor = self.view:GetActor()
  if _actor and not tolua.isnull(_actor) then
    _actor:stopAllAnim()
    _actor:playAnimBySeqId(animId)
    _actor:playAnimBySeqId(self.define.actorView.actorAnimId)
  end
  self.model:GetPartHistory()
  local curPartType = self.model:GetCurPartType()
  if curPartType == self.define.dress.partTypes[2].partType then
    self.view:UpdatePartListView(false)
  end
  statisticsInGameToStr(42036, -1, get_userset_lang())
  standReportEvent("22", "SHOP_AVATAR_SHOP", "SwitchSet", "click", {standby1 = str, standby2 = randomIndex})
  standReportEvent("22", "SHOP_AVATAR_SHOP", "SwitchSet", "active", {standby1 = str, standby2 = randomIndex})
end

function ShopCustomSkinLibCtrl:TryOnSkinPart(partDef, ingoreAnim)
  if not partDef then
    return
  end
  local shieldIndexs = self.model:SetTryOnSkinPart(true, partDef.Part, partDef.ModelID)
  for i = 1, #shieldIndexs do
    local curPartIndex = shieldIndexs[i]
    local partListView = self.view:GetPartListView()
    local curPartCell = partListView:cellAtIndex(curPartIndex - 1)
    local curPartType = self.model:GetCurPartType()
    local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
    local tryOnSkinParts = self.model:GetTryOnSkinParts()
    if curPartCell then
      self.view:UpdatePartCellUI(curPartIndex, skinPartTypeDefs, tryOnSkinParts, curPartCell)
    end
  end
  local shopCtrl = self.model:GetIncomingParam().shopCtrl
  shopCtrl:UseSkin(2, {
    id = partDef.ModelID,
    body = self.view:GetActor(),
    actorView = self.view:GetActorView(),
    isUse = true
  })
  if not ingoreAnim then
    local animId = self.define.dress.partAnims[partDef.Part]
    if animId then
      self.view:GetActor():stopAllAnim()
      self.view:GetActor():playAnimBySeqId(animId)
      self.view:GetActor():playAnimBySeqId(self.define.actorView.actorAnimId)
    end
  end
  self:CheckSkinPartScale()
end

function ShopCustomSkinLibCtrl:TakeOffSkinPart(partDef)
  if not partDef then
    return
  end
  self.model:SetTryOnSkinPart(false, partDef.Part, partDef.ModelID)
  local shopCtrl = self.model:GetIncomingParam().shopCtrl
  shopCtrl:UseSkin(2, {
    type = partDef.Part,
    body = self.view:GetActor(),
    isUse = false
  })
  self:CheckSkinPartScale()
end

function ShopCustomSkinLibCtrl:GetPartDefByIndex(index)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local partDef
  if skinPartTypeDefs then
    partDef = skinPartTypeDefs[index]
  end
  return partDef
end

function ShopCustomSkinLibCtrl:ClearBtnClicked(needStatistics)
  self.model:SetTryOnSkinPart(false, nil, nil)
  local shopCtrl = self.model:GetIncomingParam().shopCtrl
  shopCtrl:UseSkin(2, {
    isAll = true,
    body = self.view:GetActor(),
    isUse = false
  })
  self:CheckSkinPartScale()
  if needStatistics then
    standReportEvent("22", "SHOP_AVATAR_SHOP", "CleanUp", "click")
  end
end

function ShopCustomSkinLibCtrl:CheckSkinPartScale()
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local scaleRatio = 1
  for k, v in pairs(tryOnSkinParts) do
    if v.Resize and tonumber(v.Resize) > 0 and scaleRatio > tonumber(v.Resize) then
      scaleRatio = v.Resize
    end
  end
  if self.view:GetActor() then
    self.view:GetActor():setScale(self.define.actorView.actorScale * scaleRatio)
  end
end

function ShopCustomSkinLibCtrl:SaveBtnClicked(needStatistics, skinid)
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  if GetInst("MiniUIManager"):IsShown("ShopCustomSkinLibv2AutoGen") then
    tryOnSkinParts = GetInst("MiniUIManager"):GetUI("ShopCustomSkinLibv2AutoGen").ctrl.model:GetTryOnSkinParts()
  end
  local isEmpty = true
  for k, v in pairs(tryOnSkinParts) do
    isEmpty = false
    break
  end
  if isEmpty then
    self.model:InitTryOnSkinParts()
  end
  local timeLimit = false
  local activityLimit = false
  local isOwnedAll = true
  for k, v in pairs(tryOnSkinParts) do
    local limitState = GetInst("ShopDataManager"):GetSkinPartLimitSaveState(v.ModelID)
    if limitState == GetInst("ShopDataManager").define.skinPartLimitSaleTag and v.ownedTime ~= -1 and (not (v.ownedTime > 0) or not (v.ownedTime > AccountManager:getSvrTime())) then
      timeLimit = true
    elseif limitState == GetInst("ShopDataManager").define.skinPartActivityGetTag and (v.ownedTime == 0 or GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(v.ModelID) ~= 0) then
      activityLimit = true
    end
    if not GetInst("ShopDataManager"):IsBasePart(v.ModelID) then
      if v.ownedTime == 0 then
        isOwnedAll = false
      elseif GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(v.ModelID) ~= 0 then
        isOwnedAll = false
      end
    end
  end
  if timeLimit then
    ShowGameTips(GetS(self.define.saveBtn.unOwnedTips1))
  end
  if activityLimit then
    ShowGameTips(GetS(self.define.saveBtn.unOwnedTips2))
  end
  if not timeLimit and not activityLimit then
    local useNum, openNum, maxNum = GetInst("ShopDataManager"):GetSkinSeatNum(1)
    if openNum <= useNum then
      local function callback(btnName)
        if btnName == "right" then
          self:ChangeTab(self.define.tabs.ownedCustomSkinLib.index)
          
          standReportEvent("22", "SHOP_AVATAR_PRESERVE_2", "Preserve", "click")
        elseif btnName == "left" then
          standReportEvent("22", "SHOP_AVATAR_PRESERVE_2", "Cancel", "click")
        end
      end
      
      StoreMsgBox(6, GetS(self.define.saveBtn.seatFull), GetS(self.define.saveBtn.save), -4, -1, 0, 0, callback)
      standReportEvent("22", "SHOP_AVATAR_PRESERVE_2", "-", "view")
      standReportEvent("22", "SHOP_AVATAR_PRESERVE_2", "Cancel", "view")
      standReportEvent("22", "SHOP_AVATAR_PRESERVE_2", "Preserve", "view")
    elseif isOwnedAll then
      local function callback(btnName)
        if btnName == "right" then
          self:SaveSkin()
          
          standReportEvent("22", "SHOP_AVATAR_PRESERVE_1", "Preserve", "click")
        elseif btnName == "left" then
          standReportEvent("22", "SHOP_AVATAR_PRESERVE_1", "Cancel", "click")
        end
      end
      
      MessageBox(24, GetS(self.define.saveBtn.sure), callback)
      standReportEvent("22", "SHOP_AVATAR_PRESERVE_1", "-", "view")
      standReportEvent("22", "SHOP_AVATAR_PRESERVE_1", "Cancel", "view")
      standReportEvent("22", "SHOP_AVATAR_PRESERVE_1", "Preserve", "view")
    else
      GetInst("UIManager"):Open("ShopCustomSkinSave", {
        entryType = 1,
        tryOnSkinParts = tryOnSkinParts,
        skinid = skinid
      })
    end
  end
  if needStatistics then
    self:ReportSaveBtnClickEvent(tryOnSkinParts)
  end
end

function ShopCustomSkinLibCtrl:ReportSaveBtnClickEvent(t_tryOnSkinParts)
  local standby1 = ""
  for key, value in pairs(t_tryOnSkinParts) do
    if standby1 ~= "" then
      standby1 = standby1 .. ","
    end
    standby1 = standby1 .. value.ModelID
  end
  standReportEvent("22", "SHOP_AVATAR_SHOP", "Preservation", "click", {standby1 = standby1})
  standReportEvent("22", "SHOP_AVATAR_SHOP", "Preservation", "active", {standby1 = standby1})
end

function ShopCustomSkinLibCtrl:WishListBtnClicked()
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local str = ""
  for key, value in pairs(tryOnSkinParts) do
    if str ~= "" then
      str = str .. ","
    end
    str = str .. value.ModelID
  end
  standReportEvent("22", "SHOP_AVATAR_SHOP", "WishList", "click", {standby1 = str})
  local wishList = GetInst("ShopDataManager"):GetWishList()
  if wishList and 0 < #wishList then
    standReportEvent("22", "SHOP_AVATAR_SHOP", "WishList", "active", {standby1 = str})
    GetInst("UIManager"):Open("ShopWishList")
  else
    ShowGameTips(GetS(self.define.wishListEmptyTips))
  end
end

function ShopCustomSkinLibCtrl:RotateBtnMouseDown()
  self.rotateAngle = self.view:GetActorView():getRotateAngle()
end

function ShopCustomSkinLibCtrl:RotateBtnMouseMove()
  local actorView = self.view:GetActorView()
  local actorViewDef = self.define.actorView
  local posX = actorView:getActorPosX()
  local posY = actorView:getActorPosY()
  if arg1 > posX - actorViewDef.actorComparePos1 and arg1 < posX + actorViewDef.actorComparePos1 and arg2 > posY - actorViewDef.actorComparePos2 and arg2 < posY + actorViewDef.actorComparePos3 then
    local angle = arg1 - arg3
    if angle > actorViewDef.actorCompareAngle then
      angle = angle - actorViewDef.actorCompareAngle
    end
    if angle < -actorViewDef.actorCompareAngle then
      angle = angle + actorViewDef.actorCompareAngle
    end
    angle = angle + self.rotateAngle
    actorView:setRotateAngle(angle)
  end
end

function ShopCustomSkinLibCtrl:PartSortBtnClicked()
  standReportEvent("22", "SHOP_AVATAR_SHOP", "SortOrder", "click")
  local sortType = self.model:GetCurPartSortType()
  self.view:ShowPartSortTypePanel(sortType)
end

function ShopCustomSkinLibCtrl:PartSortTypeBtnClicked()
  local sortType = this:GetClientID()
  if self.define.sortText[sortType] then
    standReportEvent("22", "SHOP_AVATAR_SHOP", "SortOrderList", "click", {
      standby1 = self.define.sortText[sortType]
    })
  end
  local curSortType = self.model:GetCurPartSortType()
  if sortType ~= curSortType then
    self.model:SetCurPartSortType(sortType)
    self.model:SortSkinPartDefs(sortType)
    self.view:UpdatePartListView()
    self.view:ShowPartSortTypePanel(sortType)
    local curPartSortType = self.model:GetCurPartSortType()
    self.view:SetSortText(curPartSortType)
  else
    self.view:ShowPartSortTypePanel()
  end
  statisticsInGameToStr(42022, -1, get_userset_lang(), sortType)
end

function ShopCustomSkinLibCtrl:PartSearchBtnClicked()
  local isShow = self.view:GetSearchPanelIsShow()
  if not isShow then
    standReportEvent("22", "SHOP_AVATAR_SHOP", "SearchButton", "click")
    self.view:ShowSearchPanel()
  else
    self:PartSearch()
  end
end

function ShopCustomSkinLibCtrl:PartSearchCancelBtnClicked()
  self.view:HideSearchPanel()
  self:ChangePartType(self.define.dress.partTypes[1].partType)
end

function ShopCustomSkinLibCtrl:PartSearchFocusLost()
  if GetClientInfo():isMobile() then
    self:PartSearch()
  end
end

function ShopCustomSkinLibCtrl:PartSearchEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
  self:PartSearch()
end

function ShopCustomSkinLibCtrl:PartSearchEditBtnClicked()
  standReportEvent("22", "SHOP_AVATAR_SHOP", "SearchBox", "click")
end

function ShopCustomSkinLibCtrl:PartSearch()
  local keyText = self.view:GetSearchKeyText()
  self.model:SetSearchKey(keyText)
  local curPartType = self.define.searchPartType
  self:ChangePartType(curPartType)
  statisticsInGameToStr(42020, -1, get_userset_lang())
  standReportEvent("22", "SHOP_AVATAR_SHOP", "KeyUpSearch", "search", {standby1 = keyText})
end

function ShopCustomSkinLibCtrl:UpdatePartCell(index)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local partTypeIndex = self:PartTypeToTypeIndex(curPartType)
  return self.view:UpdatePartCell(index, skinPartTypeDefs, tryOnSkinParts, partTypeIndex)
end

function ShopCustomSkinLibCtrl:GetPartCellCount()
  local customV2Ctrl = GetInst("MiniUIManager"):GetCtrl("ShopCustomSkinLibv2")
  if customV2Ctrl then
    local curPartType = customV2Ctrl.model:GetCurPartType()
    local skinPartTypeDefs = customV2Ctrl.model:GetSkinPartTypeDefs(curPartType)
    return #skinPartTypeDefs
  else
    local curPartType = self.model:GetCurPartType()
    local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
    return #skinPartTypeDefs
  end
end

function ShopCustomSkinLibCtrl:GetPartCellSize(index)
  local def = self.define.partListView
  local cellIndex = math.mod(index, def.cellCountOfRow)
  def.width = self.view:GetPartListView():GetRealWidth2()
  def.offsetX = math.modf(def.width / def.cellCountOfRow)
  def.startOffsetX = math.modf((def.width + def.offsetX - def.cellWidth - def.offsetX * def.cellCountOfRow) / 2)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end

function ShopCustomSkinLibCtrl:UseSkinPart(partIndex, cell)
  local skinSaveCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinSave", "uiCtrlOpenList")
  local wishListCtrl = GetInst("UIManager"):GetCtrl("ShopWishList", "uiCtrlOpenList")
  if not skinSaveCtrl and not wishListCtrl then
    self.model:SetCurPartIndex(partIndex)
    local curPartType = self.model:GetCurPartType()
    local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
    local skinPartDef = skinPartTypeDefs[partIndex]
    if skinPartDef then
      local isTryOn = true
      local tryOnSkinParts = self.model:GetTryOnSkinParts()
      for k, v in pairs(tryOnSkinParts) do
        if v.Part == skinPartDef.Part and v.ModelID == skinPartDef.ModelID then
          isTryOn = false
          break
        end
      end
      if isTryOn then
        self:TryOnSkinPart(skinPartDef)
      else
        self:TakeOffSkinPart(skinPartDef)
      end
      self:ReportUseSkinPartClickEvent(partIndex, cell, curPartType, skinPartDef, isTryOn)
    end
  end
end

function ShopCustomSkinLibCtrl:ReportUseSkinPartClickEvent(partIndex, cell, curPartType, skinPartDef, isTryOn)
  local standby3, oID
  if cell then
    local cellName = cell:GetName()
    if string.find(cellName, "UseBtn") then
      if isTryOn then
        standby3 = 2
      else
        standby3 = 3
      end
      if string.find(cellName, "VIPUseBtn") then
        oID = "VipAvatarTry"
      else
        oID = "AvatarButton"
      end
    else
      local buyLimitTips = self.view:GetChild("BuyLimit", cell)
      oID = "Avatar"
      standby3 = 0
      if buyLimitTips and buyLimitTips:IsShown() and GetInst("ShopDataManager") then
        local def = GetInst("ShopDataManager").define
        local saleState = GetInst("ShopDataManager"):GetSkinPartSaleState(skinPartDef.ModelID)
        if skinPartDef.Tag == def.skinPartLimitSaleTag and saleState ~= def.skinPartSaleState.inSale then
          standby3 = 2
        elseif skinPartDef.Tag == def.skinPartLimitBuyTag and saleState ~= def.skinPartSaleState.inSale then
          standby3 = 3
        elseif skinPartDef.Tag == def.skinPartActivityGetTag then
          standby3 = 1
        end
      end
    end
  end
  local partTypeIndex = self:PartTypeToTypeIndex(curPartType)
  if standby3 and self.define.dress.partTypes[partTypeIndex] then
    local partName = GetS(self.define.dress.partTypes[partTypeIndex].nameID)
    standReportEvent("22", "SHOP_AVATAR_SHOP", oID, "click", {
      slot = tostring(partIndex),
      standby1 = skinPartDef.ModelID,
      standby2 = partName,
      standby3 = standby3
    })
  end
end

function ShopCustomSkinLibCtrl:RefreshForUseSkin(param)
  local editCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit", "uiCtrlOpenList")
  if editCtrl then
    editCtrl:RefreshForUseSkin()
  else
    local curTabType = self.model:GetCurTabType()
    if curTabType == self.define.tabs.customSkinLib.index then
      local curPartIndex = self.model:GetCurPartIndex()
      if curPartIndex ~= 0 then
        local partListView = self.view:GetPartListView()
        self.view:UpdatePartListView(true)
        local curPartCell = partListView:cellAtIndex(curPartIndex - 1)
        local curPartType = self.model:GetCurPartType()
        local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
        local tryOnSkinParts = self.model:GetTryOnSkinParts()
        self.view:UpdatePartCellUI(curPartIndex, skinPartTypeDefs, tryOnSkinParts, curPartCell)
        if curPartType ~= self.define.dress.partTypes[2].partType then
          GetInst("ShopDataManager"):AddPartToHistory(skinPartTypeDefs[curPartIndex].ModelID)
          self.model:GetPartHistory()
        end
        self.model:SetCurPartIndex(0)
      else
        self.view:UpdatePartListView(true)
      end
    elseif curTabType == self.define.tabs.ownedCustomSkinLib.index and not param.isPart then
      self.model:OrganizeSkinSeatInfo()
      if param.seatId then
        self.view:DelApplySkinDef(param.seatId)
      end
      if param.isWear then
      end
      self.view:UpdateSkinListView(true)
      local shopSkinLib = GetInst("UIManager"):GetCtrl("ShopSkinLib")
      if shopSkinLib then
        shopSkinLib.view:UpdateSkinListView(true)
      end
    end
  end
end

function ShopCustomSkinLibCtrl:BuySkinPart(partIndex, parentIndex, cell)
  local skinSaveCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinSave", "uiCtrlOpenList")
  if skinSaveCtrl then
    skinSaveCtrl:BuySkinPart(partIndex - 1, parentIndex)
  end
  local wishListCtrl = GetInst("UIManager"):GetCtrl("ShopWishList", "uiCtrlOpenList")
  if wishListCtrl then
    wishListCtrl:BuySkinPart(partIndex - 1)
  end
  if not skinSaveCtrl and not wishListCtrl then
    self.model:SetCurPartIndex(partIndex)
    local curPartType = self.model:GetCurPartType()
    local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
    local skinPartDef = skinPartTypeDefs[partIndex]
    if skinPartDef then
      local shopCtrl = self.model:GetIncomingParam().shopCtrl
      shopCtrl:BuySkin(2, {
        skinPartDef.ModelID
      })
      local partTypeIndex = self:PartTypeToTypeIndex(curPartType)
      if self.define.dress.partTypes[partTypeIndex] then
        local partName = GetS(self.define.dress.partTypes[partTypeIndex].nameID)
        local oID = "AvatarButton"
        if cell and string.find(cell:GetName(), "VIPBuyBtn") then
          oID = "VipAvatarButton"
        end
        standReportEvent("22", "SHOP_AVATAR_SHOP", oID, "click", {
          slot = tostring(partIndex),
          standby1 = skinPartDef.ModelID,
          standby2 = partName,
          standby3 = 1
        })
      end
    end
  end
end

function ShopCustomSkinLibCtrl:RefreshForBuySkin()
  local skinSaveCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinSave", "uiCtrlOpenList")
  local wishListCtrl = GetInst("UIManager"):GetCtrl("ShopWishList", "uiCtrlOpenList")
  if skinSaveCtrl then
    skinSaveCtrl:RefreshForBuySkin()
  end
  if wishListCtrl then
    wishListCtrl:RefreshForBuySkin()
  end
  if not skinSaveCtrl and not wishListCtrl then
    self:RefreshForUseSkin()
  else
    self.view:UpdatePartListView(true)
  end
end

function ShopCustomSkinLibCtrl:DeleteSkinPart(partIndex, parentIndex)
  local skinSaveCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinSave", "uiCtrlOpenList")
  if skinSaveCtrl then
    local function callback(partDef, count)
      GetInst("eventMgr"):dispatch(EnumGameEvent.Shop_Skin_Take_Off, {partDef = partDef})
      
      if count == 0 then
        if GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit", "uiCtrlOpenList") then
          GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit"):TakeOffSkinPart(partDef)
          GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit"):SaveBtnClicked()
        else
          self:TakeOffSkinPart(partDef)
          self:SaveBtnClicked()
        end
      elseif GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit", "uiCtrlOpenList") then
        GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit"):TakeOffSkinPart(partDef)
      else
        self:TakeOffSkinPart(partDef)
      end
    end
    
    skinSaveCtrl:DeleteSkinPart(partIndex - 1, parentIndex, callback)
  end
  local wishListCtrl = GetInst("UIManager"):GetCtrl("ShopWishList", "uiCtrlOpenList")
  if wishListCtrl then
    wishListCtrl:DeleteSkinPart(partIndex - 1)
  end
end

function ShopCustomSkinLibCtrl:RefreshForAddWishList(param)
  local maxNum = GetInst("ShopDataManager"):GetWishListMaxNum()
  local curNum = GetInst("ShopDataManager"):GetWishListCurNum()
  local addNum = #param.partIds
  if addNum > maxNum - curNum then
    ShowGameTips(GetS(self.define.wishListFullTips))
  else
    local partIds = param.partIds
    local isExist = false
    for i = 1, #partIds do
      local partId = partIds[i]
      if not GetInst("ShopDataManager"):GetIsPartInWishList(partId) then
        GetInst("ShopDataManager"):AddPartToWishList(partId)
        ShowGameTips(GetS(self.define.wishListAdded))
      else
        isExist = true
      end
    end
    if isExist then
      ShowGameTips(GetS(self.define.wishListExist))
    end
  end
end

function ShopCustomSkinLibCtrl:UpdateSkinCell(index)
  local skinSeatInfo = self.model:GetSkinSeatInfo()
  return self.view:UpdateSkinCell(index, skinSeatInfo)
end

function ShopCustomSkinLibCtrl:GetSkinCellCount()
  local skinSeatInfo = self.model:GetSkinSeatInfo()
  return #skinSeatInfo
end

function ShopCustomSkinLibCtrl:GetSkinCellSize(index)
  local skinSeatInfo = self.model:GetSkinSeatInfo()
  local def = self.define.skinListView
  local index = index + 1
  if type(skinSeatInfo[index]) == "number" then
    return def.titleStartOffsetX, def.titleStartOffsetY, def.width, def.titleHeight
  else
    return def.itemStartOffsetX, def.itemStartOffsetY, def.width, def.itemHeight
  end
end

function ShopCustomSkinLibCtrl:UseSkin(cellIndex, itemIndex, noTips)
  local curSeatID = AccountManager:avatar_seat_current()
  local skinSeatInfo = self.model:GetSkinSeatInfo()
  local aSkinSeatInfo = skinSeatInfo[cellIndex][itemIndex]
  if aSkinSeatInfo.isEmpty and not aSkinSeatInfo.isUnOpen then
    if GetInst("ShopDataManager"):IsCurrentSeatInfoGotTexture() then
      ShowGameTips(GetS(55582))
      return
    end
    local ret = GetInst("ShopDataManager"):CopyWearSeatToSlot()
    if ret == 0 then
      self.model:OrganizeSkinSeatInfo()
      self.view:UpdateSkinListView(true)
    else
      print("ShopCustomSkinLibCtrl:UseSkin CopyWearSeatToSlot fail")
    end
    print("ShopCustomSkinLibCtrl:UseSkin", cellIndex, itemIndex)
    return
  end
  local seatType = GetInst("ShopDataManager"):GetSeatTypeById(aSkinSeatInfo.def.seatid)
  if seatType == self.define.seat.seatType.ar and aSkinSeatInfo.def.uploadState then
    local state = aSkinSeatInfo.def.uploadState
    if state == 1 then
    elseif state == 2 then
      ShowGameTips(GetS(20344), 3)
      return
    end
  end
  local tipStr = ""
  if aSkinSeatInfo.id == curSeatID then
    tipStr = GetS(55551)
  else
    tipStr = GetS(55550)
  end
  MessageBox(5, tipStr, function(btn)
    if btn and btn == "left" then
      self.model:SetCurSkinIndex(cellIndex, itemIndex)
      local shopCtrl = self.model:GetIncomingParam().shopCtrl
      shopCtrl:UseSkin(3, {skinSeatInfo = aSkinSeatInfo, noTips = noTips})
    end
  end)
end

function ShopCustomSkinLibCtrl:DeleteSkin(cellIndex, itemIndex)
  local skinSeatInfo = self.model:GetSkinSeatInfo()
  local aSkinSeatInfo = skinSeatInfo[cellIndex][itemIndex]
  local seatId = aSkinSeatInfo.def.seatid
  local isCurrentWearSeat = aSkinSeatInfo.currentWearSeat
  
  local function arCustomSkinCheck()
  end
  
  local boxStr = ""
  if isCurrentWearSeat then
    boxStr = GetS(55551)
  else
    boxStr = GetS(self.define.seat.messageBoxTips)
  end
  MessageBox(self.define.seat.messageBoxType, boxStr, function(btn)
    if btn == "left" then
      if isCurrentWearSeat then
        local retCode = AccountManager:avatar_wear_takeoff()
        print("ShopCustomSkinLibCtrl:DeleteSkin avatar_wear_takeoff ret =", retCode)
        if retCode == ErrorCode.OK then
          self:RefreshForUseSkin({isPart = false})
          GetInst("ShopDataManager"):SetAvatarWearIsChange(true)
        end
        GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
        local shopCtrl = self.model:GetIncomingParam().shopCtrl
        shopCtrl:UseCustomSkinInWorld(gb_currentWearSeatId)
        return
      end
      local isSameId = false
      if AccountManager:avatar_seat_current() == seatId then
        isSameId = true
      end
      if isSameId then
      end
      self.define.ShopServiceInst:UpARTextureInfo(AccountManager:getUin())
      local code = AccountManager:avatar_seat_reset(seatId)
      if code == ErrorCode.OK then
        local seatType = GetInst("ShopDataManager"):GetSeatTypeById(seatId)
        if seatType == self.define.seat.seatType.ar and aSkinSeatInfo and aSkinSeatInfo.def and aSkinSeatInfo.def.texture and aSkinSeatInfo.def.texture.Path then
          print("\229\136\160\233\153\164AR\229\155\190\231\137\135")
          local uin = AccountManager:getUin()
          local texInfo = self.define.ShopServiceInst:GetTextureInfo(uin, seatId)
          local texPath = aSkinSeatInfo.def.texture.Path
          if texInfo and not string.find(texPath, "entity/player/player12") then
            self.define.ShopServiceInst:DeleteServerTex(AccountManager:getUin(), seatId)
          else
            self.define.ShopServiceInst:UpARTextureInfo(AccountManager:getUin())
            self.define.ShopServiceInst:DeleteServerTex(AccountManager:getUin(), seatId)
          end
          self:DeleteLocalTexture(texPath)
        end
        GetInst("ShopDataManager"):ClearSkinSeatInfo(seatId)
        self.view:DelSkinDef(seatId)
        self.view:DelApplySkinDef(seatId)
        self.model:OrganizeSkinSeatInfo()
        self.view:UpdateSkinListView(true)
        if seatType == self.define.seat.seatType.ar then
          self.define.ShopServiceInst:SetARUploadState(seatId, nil)
        end
      else
        ShowGameTips(GetS(self.define.seat.deleteFail))
      end
    end
  end)
end

function ShopCustomSkinLibCtrl:SaveSkin()
  local ShopCustomSkinLibv2Ctrl = GetInst("MiniUIManager"):GetCtrl("ShopCustomSkinLibv2")
  if ShopCustomSkinLibv2Ctrl then
    ShopCustomSkinLibv2Ctrl:SaveSkin()
    return
  end
  local seatId = GetInst("ShopDataManager"):FindEmptySeatId(1)
  local code, seatInfo = AccountManager:avatar_seat_info(seatId)
  if code == ErrorCode.OK then
    seatInfo.scale = self.define.saveBtn.defaultScale
    seatInfo.name = GetS(self.define.saveBtn.defaultName)
    seatInfo.seatid = seatId
    local tryOnSkinParts = self.model:GetTryOnSkinParts()
    local index = 0
    for k, v in pairs(tryOnSkinParts) do
      if 0 < v.Part and 0 < v.ModelID then
        index = index + 1
        local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(v.ModelID)
        if partDef then
          seatInfo.skin[v.Part] = {
            cfg = partDef,
            skin = partDef.serverData
          }
        end
      end
    end
    if seatInfo.skin then
      for k, v in pairs(seatInfo.skin) do
        if next(v) then
          statisticsGameEvent(self.define.saveBtn.statisticsId, "%s", v.cfg.Part, "%s", v.cfg.ModelID)
        end
      end
    end
    local parts, color, style
    local skinEditCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit")
    if skinEditCtrl then
      parts, color, style = skinEditCtrl:isPartsChanged()
    end
    if parts then
      statisticsInGameToStr(42031, -1, get_userset_lang())
    end
    if color then
      statisticsInGameToStr(42032, -1, get_userset_lang())
    end
    if style then
      statisticsInGameToStr(42033, -1, get_userset_lang())
    end
    local saveCode = AccountManager:avatar_seat_save(seatId, seatInfo)
    if saveCode == ErrorCode.OK then
      if getglobal("ShopCustomSkinSave"):IsShown() then
        GetInst("UIManager"):Close("ShopCustomSkinSave")
      end
      self:ClearBtnClicked()
      GetInst("ShopDataManager"):AddSkinSeatInfo(seatId, seatInfo)
      self.model:OrganizeSkinSeatInfo()
      self:ChangeTab(self.define.tabs.ownedCustomSkinLib.index)
      self.view:UpdateSkinListView(true)
    else
      ShowGameTips(GetS(self.define.saveBtn.saveFail))
    end
  else
    ShowGameTips(GetS(self.define.saveBtn.saveFail))
  end
end

function ShopCustomSkinLibCtrl:DisplaySkin(cellIndex, itemIndex)
  local skinSeatInfo = self.model:GetSkinSeatInfo()
  local aSkinSeatInfo = skinSeatInfo[cellIndex][itemIndex]
  if aSkinSeatInfo.id then
    if aSkinSeatInfo.def and aSkinSeatInfo.def.uploadState == 2 then
      ShowGameTips(GetS(20344), 3)
      return
    end
    local seatType = GetInst("ShopDataManager"):GetSeatTypeById(aSkinSeatInfo.id)
    self:EditSkin(seatType, aSkinSeatInfo.id)
  elseif aSkinSeatInfo.currentWearSeat then
    if aSkinSeatInfo.def and aSkinSeatInfo.def.uploadState == 2 then
      ShowGameTips(GetS(20344), 3)
      return
    end
    local seatType = 5
    self:EditSkin(seatType)
  elseif aSkinSeatInfo.isUnOpen then
    self:UnlockSeat(aSkinSeatInfo.seatType, aSkinSeatInfo.unOpenIndex)
  elseif aSkinSeatInfo.isEmpty then
    local seatType = aSkinSeatInfo.seatType
    if seatType == self.define.seat.seatType.ar then
      local ShopARFactoryCtrl = GetInst("UIManager"):GetCtrl("ShopARFactory")
      if ShopARFactoryCtrl then
        ShopARFactoryCtrl:ImportAvatar()
      else
        GetInst("UIManager"):Open("ShopARFactory", {entryType = 1})
        GetInst("UIManager"):GetCtrl("ShopARFactory"):ImportAvatar()
      end
    else
      local seatId = GetInst("ShopDataManager"):FindEmptySeatId(seatType)
      self:EditSkin(seatType, seatId)
    end
  end
  self:ReportSkinGroupClickEvent(aSkinSeatInfo, cellIndex * 5 + itemIndex, aSkinSeatInfo.seatType == self.define.seat.seatType.ar)
end

function ShopCustomSkinLibCtrl:ReportSkinGroupClickEvent(aSeatInfo, index, isAr)
  if isAr then
  else
    local standby1 = ""
    local standby2 = 2
    local standby3 = 0
    if aSeatInfo.isUnOpen then
      standby1 = -1
    elseif aSeatInfo.def and type(aSeatInfo.def.skin) == "table" then
      for key, value in pairs(aSeatInfo.def.skin) do
        if standby1 ~= "" then
          standby1 = standby1 .. ","
        end
        standby1 = standby1 .. value.cfg.ModelID
        if standby2 ~= "" then
          standby2 = standby2 .. ","
        end
        if value.skin then
          standby2 = standby2 .. "1"
        else
          standby2 = standby2 .. "0"
        end
      end
      standby3 = aSeatInfo.def.name
    else
      standby1 = 0
    end
    standReportEvent("22", "SHOP_AVATAR_OWNEDHOUSE", "CombinaDressShow", "click", {
      slot = tostring(index),
      standby1 = standby1,
      standby2 = standby2,
      standby3 = standby3
    })
  end
end

function ShopCustomSkinLibCtrl:EditSkin(seatType, seatId)
  local function saveCallback(editType)
    self:RefreshForDisplaySkin(seatId, editType == 5)
  end
  
  GetInst("UIManager"):Open("ShopCustomSkinEdit", {
    editType = seatType,
    seatId = seatId,
    saveCallback = saveCallback
  })
end

function ShopCustomSkinLibCtrl:RefreshForDisplaySkin(seatId, isWear)
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabs.ownedCustomSkinLib.index then
    self.model:OrganizeSkinSeatInfo()
    self.view:UpdateSkinListView(true)
  end
  self:RefreshForUseSkin({
    isPart = false,
    seatId = seatId,
    isWear = isWear
  })
end

function ShopCustomSkinLibCtrl:UnlockSeat(seatType, seatIndex)
  local seatCfg = GetInst("ShopDataManager"):GetSkinSeatCfg(seatType, seatIndex)
  local seatId = GetInst("ShopDataManager"):GetUnlockSeatIndex()
  if seatCfg and seatId then
    local iconId = 0
    local costDesc = ""
    local costNum = seatCfg.Num
    local costType = seatCfg.CostType
    local boxDesc = ""
    if costType == self.define.seatCostType.none then
      costDesc = GetS(self.define.costTitleId.bean)
      iconId = self.define.costIconId.bean
    elseif costType == self.define.seatCostType.bean then
      costDesc = GetS(self.define.costTitleId.bean)
      iconId = self.define.costIconId.bean
    elseif costType == self.define.seatCostType.coin then
      costDesc = GetS(self.define.costTitleId.coin)
      iconId = self.define.costIconId.coin
    end
    boxDesc = GetS(self.define.seat.unlockTips, costDesc, costNum, seatId)
    
    local function tryUnlock(seatId)
      local code = AccountManager:avatar_seat_unlock(seatId)
      if code == ErrorCode.OK then
        ShowGameTips(GetS(self.define.seat.unlockSuccess))
        GetInst("ShopDataManager"):UnlockSeat(seatType, seatId)
        self.model:OrganizeSkinSeatInfo()
        self.view:UpdateSkinListView(true)
      end
      return code
    end
    
    local function callback(btnName, seatId)
      if btnName == "right" then
        local code = tryUnlock(seatId)
        if code ~= ErrorCode.OK then
          if costType == self.define.seatCostType.bean then
            local state = CheckMiniBean(costNum)
            if state == 0 then
              getglobal("BeanConvertFrame"):Show()
              ShowGameTips(GetS(self.define.seat.lackBean))
            elseif state == 2 then
            else
              tryUnlock(seatId)
            end
          elseif costType == self.define.seatCostType.coin then
            local state = CheckMiniCoin(costNum)
            if state == 0 then
              local cost, buyNum = GetPayRealCost(-1)
              local desc = GetS(self.define.seat.lackCoin, cost, buyNum)
              
              local function UnlockLackCoinCallback(btnName, cost)
                GetInst("UIManager"):GetCtrl("Shop"):BuySkinLackCoinCallback(btnName, cost)
              end
              
              StoreMsgBox(6, desc, GetS(self.define.seat.lackCoin2), -1, costNum, costNum, nil, UnlockLackCoinCallback, cost)
            else
            end
          end
        end
      end
    end
    
    if costType == self.define.seatCostType.bean then
      iconId = nil
    end
    if costType == self.define.seatCostType.bean then
      StoreMsgBox(11, boxDesc, GetS(self.define.seat.unlockConfirm), -4, costNum, costNum, iconId, callback, seatId)
    elseif costType == self.define.seatCostType.coin then
      StoreMsgBox(10, boxDesc, GetS(self.define.seat.unlockConfirm), -4, costNum, costNum, iconId, callback, seatId)
    end
  end
end

function ShopCustomSkinLibCtrl:JumpWithShare(seatInfo)
  if seatInfo and seatInfo.skin then
    self:ClearBtnClicked()
    for k, v in pairs(seatInfo.skin) do
      local aPartId = v.cfg.ModelID
      
      local function user_callback()
        local customSkinDef = GetInst("ShopDataManager"):GetSkinPartDefById(aPartId)
        self:TryOnSkinPart(customSkinDef)
        GetInst("ShopDataManager"):AddPartToHistory(aPartId)
      end
      
      local code = GetInst("ShopService"):CheckSkinPartRes(aPartId, nil, nil, nil, user_callback)
      if code == 0 then
        user_callback()
      end
    end
  end
end

function ShopCustomSkinLibCtrl:ARUpload(cellIndex, itemIndex, item)
  if self.define.ShopServiceInst:GetUpLoadArCount() >= self.define.ARUploadLimit then
    MessageBox(4, GetS(20469))
    return
  end
  local skinSeatInfo = self.model:GetSkinSeatInfo()
  local aSkinSeatInfo = skinSeatInfo[cellIndex][itemIndex]
  local seatId = aSkinSeatInfo.def.seatid
  local texturePath = aSkinSeatInfo.def.texture and aSkinSeatInfo.def.texture.Path and aSkinSeatInfo.def.texture.Path or ""
  MessageBox(5, GetS(20335), function(btn)
    if btn == "left" then
      self.view:SetARPicCheckState(item, self.define.ARPicCheckState.inAudit)
      self:UploadTexturePic(texturePath, seatId)
    end
  end, nil, nil, nil, nil, nil, GetS(20468))
end

function ShopCustomSkinLibCtrl:UploadTexturePic(path, seatID)
  print("UploadTex", path, seatID)
  if string.find(path, "entity/player/player12") then
    return
  end
  if not gFunc_isFileExist(path) then
    return
  end
  if asy_upload.photo then
    self.define.ShopServiceInst:SetUpLoadArCount(1, true)
    local code, ret = asy_upload:photo(path, "set_custom_skin", seatID)
    print("UploadTex2", code, ret)
    if code == 0 then
      self.define.ShopServiceInst:SetARUploadState(seatID, "2")
      if ret.cc then
        self.define.ShopServiceInst:SetUpLoadArCount(ret.cc)
      end
    else
      self.define.ShopServiceInst:SetUpLoadArCount(-1, true)
      ShowGameTips(GetS(3516))
    end
  end
end

function ShopCustomSkinLibCtrl:DeleteLocalTexture(clearList)
  if not clearList then
    return
  end
  if type(clearList) == "table" then
    for k, v in pairs(clearList) do
      local path = GetClientInfo():getDataDir() .. "data/arcamera/" .. v .. ".png_"
      print("DeleteLocalTex", path)
      if gFunc_isStdioFileExist(path) then
        gFunc_deleteStdioFile(path)
      end
    end
  elseif type(clearList) == "string" then
    if not string.find(clearList, "/") then
      clearList = GetClientInfo():getDataDir() .. "data/arcamera/" .. clearList .. ".png_"
    end
    if gFunc_isStdioFileExist(clearList) then
      gFunc_deleteStdioFile(clearList)
    end
  end
end

function ShopCustomSkinLibCtrl:ClearARPicture()
  local arPicStat = getkv("ar_pic_use_stat")
  arPicStat = arPicStat or {}
  local cameraFilePath = "data/arcamera"
  local fileNameTab = GetMiniDataFileManager():getARBlpFileNameList(cameraFilePath)
  print("ClaerARPicture1", fileNameTab)
  local rgbColourTable = JSON:decode(fileNameTab)
  local fileNum = 0
  for k, v in pairs(rgbColourTable) do
    if not arPicStat[v] then
      local tempTab = {}
      tempTab.useNum = 1
      tempTab.addTime = os.time()
      arPicStat[v] = tempTab
    end
    if string.find(tostring(v), tostring(AccountManager:getUin())) then
      arPicStat[v] = nil
    else
      fileNum = fileNum + 1
    end
  end
  print("ClaerARPicture2", arPicStat)
  local clearList = {}
  local arPicNum = 0
  if 30 < fileNum then
    local useNumStList = {}
    local useList = {}
    for k, v in pairs(arPicStat) do
      local path = GetClientInfo():getDataDir() .. "data/arcamera/" .. k .. ".png_"
      if not gFunc_isStdioFileExist(path) then
        v = nil
        arPicStat[k] = nil
      end
      if v and v.useNum then
        local useNum = v.useNum
        arPicNum = arPicNum + 1
        if not useNumStList[useNum] then
          useNumStList[useNum] = {}
          table.insert(useNumStList[useNum], k)
        else
          table.insert(useNumStList[useNum], k)
        end
      else
        v = nil
      end
    end
    print("ClaerARPicture3", useNumStList)
    local clearList = {}
    local delNum = 0
    for k, v in pairs(useNumStList) do
      for p, q in pairs(v) do
        print("ClaerARPicture5", q)
        print("ClaerARPicture6", arPicStat[q].addTime, os.time())
        if arPicStat[q] and tonumber(os.time()) - tonumber(arPicStat[q].addTime) > 60 then
          delNum = delNum + 1
          table.insert(clearList, q)
        end
        if 5 < delNum then
          break
        end
      end
      if 5 < delNum then
        break
      end
    end
    print("ClaerARPicture4", clearList)
    self:DeleteLocalTexture(clearList)
  end
  setkv("ar_pic_use_stat", arPicStat)
end

function ShopCustomSkinLibCtrl:FriendGiftBtnClicked()
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local str = ""
  for key, value in pairs(tryOnSkinParts) do
    if str ~= "" then
      str = str .. ","
    end
    str = str .. value.ModelID
  end
  standReportEvent("22", "SHOP_AVATAR_SHOP", "GiftToFriend", "click", {standby1 = str})
  if not AccountSafetyCheck:ShowSafetyBindCheck() then
    ShowGameTipsWithoutFilter(GetS(30174))
    return
  end
  local defPart = self.define.friendGiftBtn.DefPart
  local partModleList = {}
  print("ShopCustomSkinLibCtrl:FriendGiftBtnClicked0", tryOnSkinParts)
  for k, v in pairs(tryOnSkinParts) do
    if not defPart[k] or defPart[k] ~= v.ModelID then
      table.insert(partModleList, v.ModelID)
    end
  end
  print("ShopCustomSkinLibCtrl:FriendGiftBtnClicked0-1", partModleList)
  if not next(partModleList) then
    ShowGameTips(GetS(self.define.friendGiftBtn.isEmpty))
    return
  end
  local timeLimit = false
  local activityLimit = false
  local notMiniCoin = false
  for k, v in pairs(partModleList) do
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(v)
    if partDef then
      local limitState = GetInst("ShopDataManager"):GetSkinPartLimitSaveState(partDef.ModelID)
      if limitState == GetInst("ShopDataManager").define.skinPartLimitSaleTag then
        timeLimit = true
      elseif limitState == GetInst("ShopDataManager").define.skinPartActivityGetTag then
        activityLimit = true
      end
      print("ShopCustomSkinLibCtrl:FriendGiftBtnClicked1", partDef.CostType, self.define.seatCostType.coin, partDef.ModelID)
      if partDef.CostType ~= self.define.seatCostType.coin then
        notMiniCoin = true
      end
    end
  end
  if timeLimit then
    ShowGameTips(GetS(self.define.friendGiftBtn.unGiftTips1))
    return
  end
  if activityLimit then
    ShowGameTips(GetS(self.define.friendGiftBtn.unGiftTips2))
    return
  end
  if notMiniCoin then
    ShowGameTips(GetS(self.define.friendGiftBtn.unGiftTips3))
    return
  end
  if not timeLimit and not activityLimit and not notMiniCoin then
    standReportEvent("22", "SHOP_AVATAR_SHOP", "GiftToFriend", "active", {standby1 = str})
    local data = {PartModleList = partModleList}
    GetInst("UIManager"):Open("ShopFriendGift", {
      Data = data,
      giftType = g_enum_comm.FriendGiftType.CUSTOM_SKIN,
      frameType = 1
    })
  end
end

function ShopCustomSkinLibCtrl:RefreshForUseItemUnlock()
  self.model:OrganizeSkinSeatInfo()
  self.view:UpdateSkinListView(true)
end

function ShopCustomSkinLibCtrl:CloseAvatarRenewFrame()
  getglobal("ShopCustomSkinLibAvatarRenew"):Hide()
end

function ShopCustomSkinLibCtrl:RenewAvatarVIP()
  local needNum = GetInst("ShopConfig"):GetAvatarVIPRenewCost()
  local hasNum = AccountManager:getAccountData():getMiniCoin()
  if needNum <= hasNum then
    ShowNoTransparentLoadLoop()
    local code = AccountManager:getAccountData():notifyServerBuyItemID(24601, 1)
    if code == ErrorCode.OK then
      ShowGameTips(GetS(30260), 3)
      local itemDef = ItemDefCsv:get(24601)
      local name = "\232\180\173\228\185\176" .. itemDef.Name
      StatisticsTools:expenseMiniCoin(name, 1, needNum)
      if AccountManager.data_update and AccountManager:data_update() == 0 then
        GetInst("ShopDataManager"):InitAvatarVIP()
        GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):Refresh()
        getglobal("ShopCustomSkinLibAvatarRenew"):Hide()
      end
    else
      ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
    end
    HideNoTransparentLoadLoop()
  else
    local function callBack(btnName)
      if btnName == "right" then
        local shoptabDta = GetInst("ShopDataManager"):getTabData()
        
        ShopJumpTabView(shoptabDta.recharge)
      end
    end
    
    local lackNum = needNum - hasNum
    local text = GetS(3597, lackNum)
    StoreMsgBox(1, text, GetS(456), -1, lackNum, needNum, nil, callBack)
  end
end

function ShopCustomSkinLibCtrl:ShowAvatarRenewFrame()
  getglobal("ShopCustomSkinLibAvatarRenew"):Show()
end

function ShopCustomSkinLibCtrl:ReportCustomSkinLibViewEvent()
  standReportEvent("22", "SHOP_AVATAR_SHOP", "-", "view")
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local str = ""
  for key, value in pairs(tryOnSkinParts) do
    if str ~= "" then
      str = str .. ","
    end
    str = str .. value.ModelID
  end
  standReportEvent("22", "SHOP_AVATAR_FRAME", "-", "view", {standby1 = str})
  standReportEvent("22", "SHOP_AVATAR_FRAME", "AvatarShop", "view")
  standReportEvent("22", "SHOP_AVATAR_FRAME", "AvatarOwnedHouse", "view")
  if getglobal("ShopCustomSkinLibBtnARFactory"):IsShown() then
    standReportEvent("22", "SHOP_AVATAR_FRAME", "MiniStarWorkShop", "view")
  end
end

local t_TestToolActorView = {
  cameraWidthFov = 30,
  cameraLookAt = {
    0,
    220,
    -1200,
    0,
    128,
    0
  },
  actorPosition = {
    0,
    25,
    -320
  },
  actorScale = 1.5,
  actorPosition2 = {
    0,
    -10,
    -320
  },
  actorScale2 = 1.6,
  actorId = 4000,
  actorAnimType = 3,
  actorBodyType = 3,
  actorDefaultSkin = {
    {partId = 2, partType = 1},
    {partId = 3, partType = 4},
    {partId = 4, partType = 6}
  },
  actorRotateAngle = -25,
  actorAnimId = 100100,
  actorComparePos1 = 170,
  actorComparePos2 = 410,
  actorComparePos3 = 30,
  actorCompareAngle = 360
}
local ToolModelRotateAngle = 0

function ShopCustomSkinLibCtrl:ToolRotateBtnMouseDown()
  ToolModelRotateAngle = getglobal("ShopCustomSkinToolActorPanelView"):getRotateAngle()
end

function ShopCustomSkinLibCtrl:ToolRotateBtnMouseMove()
  local actorView = getglobal("ShopCustomSkinToolActorPanelView")
  local actorViewDef = t_TestToolActorView
  local posX = actorView:getActorPosX()
  local posY = actorView:getActorPosY()
  if arg1 > posX - actorViewDef.actorComparePos1 and arg1 < posX + actorViewDef.actorComparePos1 and arg2 > posY - actorViewDef.actorComparePos2 and arg2 < posY + actorViewDef.actorComparePos3 then
    local angle = arg1 - arg3
    if angle > actorViewDef.actorCompareAngle then
      angle = angle - actorViewDef.actorCompareAngle
    end
    if angle < -actorViewDef.actorCompareAngle then
      angle = angle + actorViewDef.actorCompareAngle
    end
    angle = angle + ToolModelRotateAngle
    actorView:setRotateAngle(angle)
  end
end

function ShopCustomSkinLibCtrl:ToolOKBtnClicked()
  t_skinPartType = {
    none = 0,
    head = 1,
    face = 2,
    mask = 3,
    coat = 4,
    glove = 5,
    pants = 6,
    shoes = 7,
    back = 8,
    footprint = 9
  }
  local view = getglobal("ShopCustomSkinToolActorPanelView")
  local body = view:getActorBody()
  body = tolua.cast(body, "ActorBody")
  if not body then
    return
  end
  local partIds = {}
  for i = 1, 9 do
    local edit = getglobal("ShopCustomSkinToolEdit" .. i .. "Edit")
    local id = tonumber(edit:GetText())
    if id then
      table.insert(partIds, id)
    end
    if i == t_skinPartType.face then
      body:exchangePartFace(0, i, false)
    elseif i == t_skinPartType.footprint then
      local footPrint = UIActorBodyManager:getPointBody(1, false)
      if footPrint then
        footPrint:stopEffectParticle(true)
      end
    else
      body:hideAvatarPartModel(i)
    end
  end
  print("kekeke ToolOKBtnClicked partIds", partIds)
  GetInst("AvatarBodyManager"):AddDefaultSkinPart(body)
  for i = 1, #partIds do
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partIds[i])
    if partDef then
      local partType = partDef.Part
      local partId = partDef.ModelID
      local shieldTypes = loadstring("return " .. partDef.ShieldID)()
      if shieldTypes and 0 < #shieldTypes then
        for j = 1, #shieldTypes do
          local aShieldType = shieldTypes[j]
          if aShieldType == self.define.skinPartType.face then
            body:exchangePartFace(0, aShieldType, false)
          elseif aShieldType == self.define.skinPartType.footprint then
          else
            body:hideAvatarPartModel(aShieldType)
          end
        end
      end
      if partType == self.define.skinPartType.face then
        local isSuccess = body:exchangePartFace(partId, partType, true)
        if isSuccess then
        end
      elseif partType == self.define.skinPartType.footprint then
        local footPrint = UIActorBodyManager:getPointBody(1, false)
        if footPrint then
          footPrint:stopEffectParticle(true)
        end
        if view then
          if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
            footPrint:playEffectParticle(3, partId)
            view:attachActorBodyToScene(footPrint, -70, 20, -320)
          else
            footPrint:playEffectParticle(3, partId, view, -70, 20, -320)
          end
        end
      else
        local isSuccess = body:addAvatarPartModel(partId, partType)
      end
    end
  end
end

function ShopCustomSkinLibCtrl:ToolClearBtnClicked()
  local view = getglobal("ShopCustomSkinToolActorPanelView")
  local body = view:getActorBody()
  body = tolua.cast(body, "ActorBody")
  if not body then
    return
  end
  for i = 1, 9 do
    local edit = getglobal("ShopCustomSkinToolEdit" .. i .. "Edit")
    edit:Clear()
    if i == t_skinPartType.face then
      body:exchangePartFace(0, i, false)
    elseif i == t_skinPartType.footprint then
      local footPrint = UIActorBodyManager:getPointBody(1, false)
      if footPrint then
        footPrint:stopEffectParticle(true)
      end
    else
      body:hideAvatarPartModel(i)
    end
  end
  GetInst("AvatarBodyManager"):AddDefaultSkinPart(body)
end

function ShopCustomSkinLibCtrl:ToolCloseBtnOnClick()
  getglobal("ShopCustomSkinTool"):Hide()
end

function ShopCustomSkinLibCtrl:ShopCustomSkinToolOnShow()
  ToolModelRotateAngle = 0
  local t_editNameSIds = {
    9235,
    9236,
    9237,
    9238,
    9278,
    9239,
    9240,
    9241,
    9279
  }
  for i = 1, #t_editNameSIds do
    local text = getglobal("ShopCustomSkinToolEdit" .. i .. "Text")
    text:SetText(GetS(t_editNameSIds[i]))
  end
  local actorView = getglobal("ShopCustomSkinToolActorPanelView")
  local actorViewDef = t_TestToolActorView
  self.actor = UIActorBodyManager:getTestAvatarBody(actorViewDef.actorId, false)
  self.actor:setBodyType(actorViewDef.actorBodyType)
  self.actor:setScale(actorViewDef.actorScale)
  self.actor:addAnimModel(actorViewDef.actorAnimType)
  self.actor:playAnimBySeqId(actorViewDef.actorAnimId)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[1].partId, actorViewDef.actorDefaultSkin[1].partType)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[2].partId, actorViewDef.actorDefaultSkin[2].partType)
  self.actor:addAvatarPartModel(actorViewDef.actorDefaultSkin[3].partId, actorViewDef.actorDefaultSkin[3].partType)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    actorView:attachActorBody(self.actor, 0, false)
  else
    self.actor:attachUIModelView(actorView, 0, false)
  end
  actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
  actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
  actorView:setRotateAngle(actorViewDef.actorRotateAngle)
end

function ShopCustomSkinLibCtrl:ShopCustomSkinToolOnHide()
  local footPrint = UIActorBodyManager:getPointBody(1, false)
  if footPrint then
    footPrint:stopEffectParticle(true)
  end
  local view = getglobal("ShopCustomSkinToolActorPanelView")
  local actorbody = view:getActorBody()
  actorbody = tolua.cast(actorbody, "ActorBody")
  if actorbody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      view:detachActorBody(actorbody)
    else
      actorbody:detachUIModelView(view)
    end
  end
  for i = 1, 9 do
    local edit = getglobal("ShopCustomSkinToolEdit" .. i .. "Edit")
    edit:Clear()
  end
end

function ShopCustomSkinLibCtrl:InitWeaponConfig()
  self.define.weapon = {
    weaponTypes = {
      {
        index = 1,
        weaponType = 10,
        nameID = 9277,
        icon = "icon_custom_all.png"
      },
      {
        index = 2,
        weaponType = 2,
        nameID = 4576,
        icon = "icon_custom_gun_s.png"
      },
      {
        index = 3,
        weaponType = 3,
        nameID = 4578,
        icon = "icon_custom_gun_hm.png"
      },
      {
        index = 4,
        weaponType = 4,
        nameID = 4577,
        icon = "icon_custom_gun_sn.png"
      },
      {
        index = 5,
        weaponType = 1,
        nameID = 4575,
        icon = "icon_custom_pistol.png"
      },
      {
        index = 6,
        weaponType = 5,
        nameID = 120233,
        icon = "icon_custom_knife.png"
      },
      {
        index = 7,
        weaponType = 6,
        nameID = 120284,
        icon = "icon_custom_gun_ld.png"
      },
      {
        index = 8,
        weaponType = 7,
        nameID = 120285,
        icon = "icon_custom_gun_ft.png"
      },
      {
        index = 9,
        weaponType = 8,
        nameID = 120286,
        icon = "icon_custom_gun_tc.png"
      }
    },
    offsetX = -15,
    offsetY = 12,
    tabHeight = 68
  }
  self.define.weaponSort = {
    text = {
      [1] = GetS(30031),
      [2] = GetS(30032),
      [3] = GetS(30033),
      [4] = GetS(30034)
    },
    iconPath = "ui/gunicons/%d.png",
    defaultIconPath = "ui/gunicons/weapon_default.png",
    sortBase1 = 1000000,
    sortBase2 = 10000,
    costType = {coin = 1, prop = 2},
    coinType = {bean = 0, coin = 2},
    sortType = {
      default = 1,
      time = 2,
      priceDrop = 3,
      priceRise = 4
    }
  }
  self.define.searchWeaponType = 11
  self.define.weaponTag = {
    default = 0,
    limit = 1,
    special = 2,
    hot = 3
  }
  self.define.weaponListView = {
    width = 450,
    height = 543,
    cellCountOfRow = 3,
    startOffsetX = 5,
    offsetX = 147,
    offsetY = 10,
    cellWidth = 132,
    cellHeight = 180
  }
  self.define.curWeaponIndex = 0
  self.define.dayStr = GetS(3118)
  self.define.foreverStr = GetS(611)
  self.define.buyTips1 = 3801
  self.define.lackBean = 4775
  self.define.lackCoin1 = 453
  self.define.lackCoin2 = 456
  self.define.lackProp = 609
  self.define.buyWeaponSkinType = {
    oneDay = 1,
    threeDay = 2,
    sevenDay = 3,
    thirtyDay = 4,
    forever = 5
  }
  self.define.weaponDays = {
    1,
    3,
    7,
    30
  }
  self.define.weaponCostName = {
    coin = GetS(74),
    bean = GetS(372)
  }
  self.define.weaponCostId = {coin = 10002, bean = 10000}
  self.define.MessageBoxType = {
    8,
    17,
    15,
    16
  }
  self.define.jumpType = {
    fruit = 1,
    gacha = 2,
    gift = 3,
    lottery = 4,
    detail = 5
  }
  self.define.weaponCellBg = {
    "img_icon_custom",
    "img_icon_custom_zs",
    "img_icon_custom_hs",
    "img_icon_custom_cs"
  }
  self.define.weaponTitleID = 120273
  self.define.useWeaponSuccess = 615
  self.define.cancelUseWeapon = 614
  self.define.weaponView = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      0,
      400
    },
    actorRotateAngle = 155,
    actorScale = 1,
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360,
    actorScale1 = 1.6,
    actorPosition1 = {
      0,
      -30,
      0
    },
    actorRotateAngle1 = -25,
    actorScale2 = 2.6
  }
  self.define.autoRotate = true
  self.define.defaultModelItemID = {
    [1] = 15000,
    [2] = 15005,
    [3] = 15004,
    [4] = 15002,
    [5] = 12005,
    [6] = 11015,
    [7] = 11005,
    [8] = 11024
  }
  self.define.weaponUseType = {
    [1] = 120276,
    [2] = 120277,
    [3] = 120279,
    [4] = 120278,
    [5] = 120280,
    [6] = 120281,
    [7] = 120282,
    [8] = 120283
  }
  self.define.weaponAnimID = {
    [1] = 100136,
    [2] = 100137,
    [3] = 100144,
    [4] = 100137,
    [5] = 100100,
    [6] = 100100,
    [7] = 100100,
    [8] = 100100
  }
end

function ShopCustomSkinLibCtrl:WeaponTypeIndexToType(index)
  local weaponTypesDef = self.define.weapon.weaponTypes
  return weaponTypesDef[index].weaponType
end

function ShopCustomSkinLibCtrl:WeaponTypeToTypeIndex(weaponType)
  local weaponTypesDef = self.define.weapon.weaponTypes
  for i = 1, #weaponTypesDef do
    local aWeaponTypeDef = weaponTypesDef[i]
    if aWeaponTypeDef.weaponType == weaponType then
      return aWeaponTypeDef.index
    end
  end
end

function ShopCustomSkinLibCtrl:ChangeWeaponType(weaponType)
  if not getkv("show_weapon_guide") then
    self:OpenWeaponUseDesc()
    setkv("show_weapon_guide", true)
  end
  self.model:SetCurWeaponType(weaponType)
  local index = self:WeaponTypeToTypeIndex(weaponType)
  self.view:UpdateWeaponTypeTab(index)
  local sortType = self.define.weaponSort.sortType.default
  self.model:SetCurWeaponSortType(sortType)
  self.model:SortWeaponDefs(sortType)
  self.view:SetWeaponSortText(sortType)
  self.define.curWeaponIndex = 1
  local skinWeaponTypeDefs = self.model:GetWeaponSkinTypeDefs(weaponType)
  if next(skinWeaponTypeDefs) then
    self:UpdateWeaponDisplayInfo(skinWeaponTypeDefs[self.define.curWeaponIndex])
  end
  self.view:UpdateWeaponListView()
  self.model:SetCurSelectWeapon(self.define.curWeaponIndex)
  local cellCount = self:GetWeaponCellCount()
  if 0 < cellCount then
    self.view:ShowWeaponNullTip(false)
  else
    self.view:ShowWeaponNullTip(true)
  end
  if weaponType == 10 then
    standReportEvent("22", "SHOP_GUN_CATION", "CollectionTab", "click")
  elseif weaponType == 2 then
    standReportEvent("22", "SHOP_GUN_CATION", "SubmachineGunTab", "click")
  elseif weaponType == 3 then
    standReportEvent("22", "SHOP_GUN_CATION", "HeavyMachineGunTab", "click")
  elseif weaponType == 4 then
    standReportEvent("22", "SHOP_GUN_CATION", "SniperRifleTab", "click")
  elseif weaponType == 1 then
    standReportEvent("22", "SHOP_GUN_CATION", "PistolTab", "click")
  elseif weaponType == 5 then
    standReportEvent("22", "SHOP_GUN_CATION", "SwordTab", "click")
  elseif weaponType == 6 then
    standReportEvent("22", "SHOP_GUN_CATION", "Pickaxe", "click")
  elseif weaponType == 7 then
    standReportEvent("22", "SHOP_GUN_CATION", "Axe", "click")
  elseif weaponType == 8 then
    standReportEvent("22", "SHOP_GUN_CATION", "Shovel", "click")
  end
end

function ShopCustomSkinLibCtrl:WeaponTypeBtnClicked()
  local index = this:GetClientID()
  local weaponType = self:WeaponTypeIndexToType(index)
  local curWeaponType = self.model:GetCurWeaponType()
  if weaponType ~= curWeaponType then
    self:ChangeWeaponType(weaponType)
  end
end

function ShopCustomSkinLibCtrl:UpdateWeaponCell(index)
  local curWeaponType = self.model:GetCurWeaponType()
  local skinWeaponTypeDefs = self.model:GetWeaponSkinTypeDefs(curWeaponType)
  return self.view:UpdateWeaponCell(index, skinWeaponTypeDefs)
end

function ShopCustomSkinLibCtrl:GetWeaponCellCount()
  local curWeaponType = self.model:GetCurWeaponType()
  local skinWeaponTypeDefs = self.model:GetWeaponSkinTypeDefs(curWeaponType)
  return #skinWeaponTypeDefs
end

function ShopCustomSkinLibCtrl:GetWeaponCellSize(index)
  local def = self.define.weaponListView
  local cellIndex = math.mod(index, def.cellCountOfRow)
  def.width = self.view:GetWeaponListView():GetRealWidth2()
  def.offsetX = math.modf(def.width / def.cellCountOfRow)
  def.startOffsetX = math.modf((def.width + def.offsetX - def.cellWidth - def.offsetX * def.cellCountOfRow) / 2)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end

function ShopCustomSkinLibCtrl:WeaponSortBtnClicked()
  local sortType = self.model:GetCurWeaponSortType()
  self.view:ShowWeaponSortTypePanel(sortType)
end

function ShopCustomSkinLibCtrl:WeaponSortTypeBtnClicked()
  local sortType = this:GetClientID()
  local curSortType = self.model:GetCurWeaponSortType()
  if sortType ~= curSortType then
    self.model:SetCurWeaponSortType(sortType)
    self.model:SortWeaponDefs(sortType)
    self.view:UpdateWeaponListView()
    self.view:ShowWeaponSortTypePanel(sortType)
    local curWenponSortType = self.model:GetCurWeaponSortType()
    self.view:SetWeaponSortText(curWenponSortType)
    local sortTbl = {
      "PositiveSort",
      "NegativeSort",
      "HighPrice",
      "LowPrice"
    }
    standReportEvent("22", "SHOP_GUN_SORT", sortTbl[sortType], "click")
  else
    self.view:ShowWeaponSortTypePanel()
  end
end

function ShopCustomSkinLibCtrl:WeaponSearchBtnClicked()
  local isShow = self.view:GetWeaponSearchPanelIsShow()
  if not isShow then
    self.view:ShowWeaponSearchPanel()
  else
    self:WeaponSearch()
  end
end

function ShopCustomSkinLibCtrl:WeaponSearch()
  local keyText = self.view:GetWeaponSearchKeyText()
  self.model:SetWeaponSearchKey(keyText)
  local curWeaponType = self.define.searchWeaponType
  self:ChangeWeaponType(curWeaponType)
end

function ShopCustomSkinLibCtrl:WeaponSearchCancelBtnClicked()
  self.view:HideWeaponSearchPanel()
  self:ChangeWeaponType(self.define.weapon.weaponTypes[1].weaponType)
end

function ShopCustomSkinLibCtrl:WeaponSearchFocusLost()
  if GetClientInfo():isMobile() then
    self:WeaponSearch()
  end
end

function ShopCustomSkinLibCtrl:WeaponSearchEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
  self:WeaponSearch()
end

function ShopCustomSkinLibCtrl:SelectWeapon(weaponIndex)
  self.define.curWeaponIndex = weaponIndex
  self.model:SetCurSelectWeapon(weaponIndex)
  local curWeaponDef = self.model:GetCurSelectWeapon()
  local weaponCount = self:GetWeaponCellCount()
  if next(curWeaponDef) then
    self.view:UpdateWeaponSelectCheck(weaponIndex, weaponCount)
    self:UpdateWeaponDisplayInfo(curWeaponDef)
  end
end

function ShopCustomSkinLibCtrl:SelectWeaponBySkinID(SkinID)
  local weaponIndex = self.model:GetWeaponIndex(SkinID)
  self:SelectWeapon(weaponIndex)
end

function ShopCustomSkinLibCtrl:WeaponSkinDetailBtnClicked()
  local weaponDef = self.model:GetCurSelectWeapon()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("weaponSkinDetail", "miniui/miniworld/weaponskinDetail", "weaponSkinDetailAutoGen", {weaponDef = weaponDef})
  standReportEvent("22", "SHOP_GUN_NEW", "DetailButton", "click")
end

function ShopCustomSkinLibCtrl:GetBuyWeaponData(weaponDef)
  local hasNum = 0
  local needNum = 0
  local costId = 0
  local costName = ""
  if weaponDef.CostType == self.define.weaponSort.costType.coin then
    needNum = weaponDef.Cost
    if weaponDef.CostID == self.define.weaponSort.coinType.bean then
      hasNum = AccountManager:getAccountData():getMiniBean()
      costName = self.define.weaponCostName.bean
      costId = self.define.weaponCostId.bean
    elseif weaponDef.CostID == self.define.weaponSort.coinType.coin then
      hasNum = AccountManager:getAccountData():getMiniCoin()
      costName = self.define.weaponCostName.coin
      costId = self.define.weaponCostId.coin
    end
  elseif weaponDef.CostType == self.define.weaponSort.costType.prop then
    needNum = weaponDef.Num
    hasNum = AccountManager:getAccountData():getAccountItemNum(weaponDef.ItemID)
    local itemDef = ItemDefCsv:get(weaponDef.ItemID)
    if itemDef == nil then
      return
    end
    costName = itemDef.Name
    costId = weaponDef.ItemID
  end
  return hasNum, needNum, costId, costName
end

function ShopCustomSkinLibCtrl:ShowBuyWeaponMsgBox(weaponDef, costName, needNum, costId)
  local tips = ""
  if weaponDef.ExpireTimeType == self.define.buyWeaponSkinType.oneDay or weaponDef.ExpireTimeType == self.define.buyWeaponSkinType.threeDay or weaponDef.ExpireTimeType == self.define.buyWeaponSkinType.sevenDay or weaponDef.ExpireTimeType == self.define.buyWeaponSkinType.thirtyDay then
    local days = self.define.weaponDays[weaponDef.ExpireTimeType]
  elseif weaponDef.ExpireTimeType == self.define.buyWeaponSkinType.forever then
    tips = "  (" .. self.define.foreverStr .. ")  "
  end
  local weaponSkinName = weaponDef.Name .. tips
  local content = GetS(self.define.buyTips1, costName, needNum, weaponSkinName)
  
  local function callback(btnName)
    if btnName == "right" then
      local function call_back()
        self:ShowWeaponModelAfterPurchase(weaponDef)
        
        self:UseWeapon(1, weaponDef)
        local curWeaponDef = self.model:GetCurSelectWeapon()
        if curWeaponDef and curWeaponDef.SkinID == weaponDef.SkinID then
          self:UpdateWeaponDisplayInfo(weaponDef)
        end
      end
      
      local buytype = 0
      if weaponDef.CostType == self.define.weaponSort.costType.coin then
        buytype = 1
      elseif weaponDef.CostType == self.define.weaponSort.costType.prop then
        buytype = 2
      end
      GetInst("ShopService"):ReqBuyWeaponSkin(buytype, weaponDef.ShopID, weaponDef.SkinID, call_back)
    else
      standReportEvent("22", "SHOP_GUN_BUTTON", "Cancel", "click", {
        standby1 = weaponDef.ShopID
      })
    end
  end
  
  StoreMsgBox(5, content, GetS(3802), -4, needNum, needNum, costId, callback, nil)
end

function ShopCustomSkinLibCtrl:ShowJumpMsgBox(weaponDef, hasNum, needNum, costId)
  local lackNum = needNum - hasNum
  local text = weaponDef.BuyTips
  local boxType = self.define.MessageBoxType[weaponDef.BuyTipsType] or 9
  
  local function callback(btnName)
    if btnName == "right" then
      if weaponDef.BuyTipsType == self.define.jumpType.fruit then
        global_jump_ui(6)
        standReportEvent("22", "SHOP_GUN_BUTTON", "Jump", "click", {
          standby1 = weaponDef.ShopID,
          standby2 = 1
        })
      elseif weaponDef.BuyTipsType == self.define.jumpType.gacha then
        global_jump_ui(32)
        standReportEvent("22", "SHOP_GUN_BUTTON", "Jump", "click", {
          standby1 = weaponDef.ShopID,
          standby2 = 2
        })
      elseif weaponDef.BuyTipsType == self.define.jumpType.gift then
        global_jump_ui(31)
        standReportEvent("22", "SHOP_GUN_BUTTON", "Jump", "click", {
          standby1 = weaponDef.ShopID,
          standby2 = 3
        })
      elseif weaponDef.BuyTipsType == self.define.jumpType.lottery then
        global_jump_ui(37)
        standReportEvent("22", "SHOP_GUN_BUTTON", "Jump", "click", {
          standby1 = weaponDef.ShopID,
          standby2 = 4
        })
      end
    end
  end
  
  StoreMsgBox(boxType, text, GetS(self.define.lackProp), costId, lackNum, needNum, nil, callback)
end

function ShopCustomSkinLibCtrl:ShowBuyCoinMsgBox(weaponDef, hasNum, needNum)
  if weaponDef.CostID == self.define.weaponSort.coinType.bean then
    getglobal("BeanConvertFrame"):Show()
    ShowGameTips(GetS(self.define.lackBean))
  elseif weaponDef.CostID == self.define.weaponSort.coinType.coin then
    local lackNum = needNum - hasNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(self.define.lackCoin1, cost, buyNum)
    
    local function callback(btnName, cost)
      if btnName == "right" then
        NotEnoughMiniCoinCharge(btnName, cost)
      end
    end
    
    StoreMsgBox(6, text, GetS(self.define.lackCoin2), -1, lackNum, weaponDef.Cost, nil, callback, cost)
  end
end

function ShopCustomSkinLibCtrl:BuyWeaponSkin(weaponIndex)
  local curWeaponType = self.model:GetCurWeaponType()
  local skinWeaponTypeDefs = self.model:GetWeaponSkinTypeDefs(curWeaponType)
  local curWeaponDef = skinWeaponTypeDefs[weaponIndex]
  if curWeaponDef then
    local hasNum = 0
    local needNum = 0
    local costId = 0
    local costName = ""
    hasNum, needNum, costId, costName = self:GetBuyWeaponData(curWeaponDef)
    if hasNum >= needNum then
      standReportEvent("22", "SHOP_GUN_NEW", "BuyButton", "click")
      self:ShowBuyWeaponMsgBox(curWeaponDef, costName, needNum, costId)
    elseif curWeaponDef.CostType == self.define.weaponSort.costType.coin then
      self:ShowBuyCoinMsgBox(curWeaponDef, hasNum, needNum)
      standReportEvent("22", "SHOP_GUN_BUTTON", "Jump", "click", {
        standby1 = curWeaponDef.ShopID,
        standby2 = 0
      })
    elseif curWeaponDef.CostType == self.define.weaponSort.costType.prop then
      self:ShowJumpMsgBox(curWeaponDef, hasNum, needNum, costId)
    end
    standReportEvent("22", "SHOP_GUN_BUTTON", "-", "view", {
      standby1 = curWeaponDef.ShopID
    })
  end
end

function ShopCustomSkinLibCtrl:WeaponDetailBtnClicked(weaponIndex)
  local curWeaponType = self.model:GetCurWeaponType()
  local skinWeaponTypeDefs = self.model:GetWeaponSkinTypeDefs(curWeaponType)
  local curWeaponDef = skinWeaponTypeDefs[weaponIndex]
  if curWeaponDef then
    StoreMsgBox(9, curWeaponDef.BuyTips, GetS(120259), -4)
    standReportEvent("22", "SHOP_GUN_BUTTON", "Jump", "click", {
      standby1 = curWeaponDef.ShopID,
      standby2 = 5
    })
  end
end

function ShopCustomSkinLibCtrl:WeaponUseBtnClicked(useType, weaponIndex)
  local curWeaponType = self.model:GetCurWeaponType()
  local skinWeaponTypeDefs = self.model:GetWeaponSkinTypeDefs(curWeaponType)
  local curWeaponDef = skinWeaponTypeDefs[weaponIndex]
  if curWeaponDef then
    self:UseWeapon(useType, curWeaponDef)
  end
end

function ShopCustomSkinLibCtrl:UseWeapon(useType, curWeaponDef)
  if curWeaponDef then
    local function call_back()
      if useType == 2 then
        ShowGameTipsWithoutFilter(GetS(self.define.cancelUseWeapon))
      elseif useType == 1 then
        ShowGameTipsWithoutFilter(GetS(self.define.useWeaponSuccess, curWeaponDef.Name))
      end
      self.model:OrganizeSkinSeatInfo()
      self.view:UpdateSkinListView(true)
      self.view:UpdateWeaponListView(true)
    end
    
    GetInst("ShopService"):ReqUseWeaponSkin(useType, curWeaponDef.SkinID, curWeaponDef.EffectType, call_back)
  end
end

function ShopCustomSkinLibCtrl:ShowOwnerWeaponSortTypePanel()
  local sortType = self.model:GetCurOwnerWeaponType()
  local index = self:WeaponTypeToTypeIndex(sortType)
  self.view:ShowOwnerWeaponSortTypePanel(index)
  self:UpdatepWeaponItemSortMaskLayer()
end

function ShopCustomSkinLibCtrl:OwnerWeaponSortTypeBtnClicked(index)
  local sortType = self:WeaponTypeIndexToType(index)
  local curSortType = self.model:GetCurOwnerWeaponType()
  if sortType ~= curSortType then
    self.model:SetCurOwnerWeaponType(sortType)
    self.model:OrganizeSkinSeatInfo()
    self.view:UpdateSkinListView(true)
    self.view:HideOwnerWeaponSortTypePanel()
    self.view:SetOwnerWeaponSortText(index)
  else
    self.view:HideOwnerWeaponSortTypePanel()
  end
  self:UpdatepWeaponItemSortMaskLayer()
end

function ShopCustomSkinLibCtrl:OwnerWeaponUseBtnClicked(useType, groupIndex, index)
  local skinSeatInfo = self.model:GetSkinSeatInfo()
  local groupData = skinSeatInfo[groupIndex]
  if groupData then
    local curWeaponDef = groupData[index]
    if curWeaponDef then
      self:UseWeapon(useType, curWeaponDef)
    end
  end
end

function ShopCustomSkinLibCtrl:UpdateWeaponListView()
  self.view:UpdateWeaponListView(true)
  self.model:OrganizeSkinSeatInfo()
  self.view:UpdateSkinListView(true)
end

function ShopCustomSkinLibCtrl:OpenWeaponUseDesc()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("weaponUseDesc", "miniui/miniworld/weaponUseDesc", "weaponUseDescAutoGen", {})
end

function ShopCustomSkinLibCtrl:ShowWeaponModelAfterPurchase(weaponDef)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/UIEditor"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/c_shop"
  })
  GetInst("MiniUIManager"):OpenUI("weaponGain", "miniui/miniworld/weaponGain", "weaponGainAutoGen", {weaponDef = weaponDef})
end

function ShopCustomSkinLibCtrl:WeaponRotateBtnMouseDown()
  if self.view:GetHandHeldSwitchState() then
    self.weaponRotateAngle1 = self.view:GetWeaponView():getRotateAngle(1)
  end
  self.modelAngle = self.view:GetWeaponView():getModelAngle(0)
  self.define.autoRotate = false
end

function ShopCustomSkinLibCtrl:WeaponRotateBtnMouseUp()
  self.define.autoRotate = true
end

function ShopCustomSkinLibCtrl:WeaponRotateBtnUpdate()
  if not self.define.autoRotate or self.view:GetHandHeldSwitchState() then
    return
  end
  local actorView = self.view:GetWeaponView()
  self.modelAngle = self.view:GetWeaponView():getModelAngle(0)
  if self.modelAngle then
    actorView:setModelAngle(true, self.modelAngle.xAngle - 1, 0, 0, 0)
  end
end

function ShopCustomSkinLibCtrl:WeaponRotateBtnMouseMove()
  local actorView = self.view:GetWeaponView()
  local actorViewDef = self.define.weaponView
  local posX = actorView:getActorPosX()
  local posY = actorView:getActorPosY()
  if arg1 > posX - actorViewDef.actorComparePos1 and arg1 < posX + actorViewDef.actorComparePos1 and arg2 > posY - actorViewDef.actorComparePos2 and arg2 < posY + actorViewDef.actorComparePos3 then
    local angle = arg1 - arg3
    if angle > actorViewDef.actorCompareAngle then
      angle = angle - actorViewDef.actorCompareAngle
    end
    if angle < -actorViewDef.actorCompareAngle then
      angle = angle + actorViewDef.actorCompareAngle
    end
    if self.view:GetHandHeldSwitchState() then
      local angle1 = arg1 - arg3
      if angle1 > actorViewDef.actorCompareAngle then
        angle1 = angle1 - actorViewDef.actorCompareAngle
      end
      if angle1 < -actorViewDef.actorCompareAngle then
        angle1 = angle1 + actorViewDef.actorCompareAngle
      end
      angle1 = angle1 + self.weaponRotateAngle1
      actorView:setRotateAngle(angle1, 1)
    end
    local weaponDef = self.model:GetCurSelectWeapon()
    if self.view:GetHandHeldSwitchState() and self.view:IsHandHeld(weaponDef) then
      if self.modelAngle then
        actorView:setModelAngle(true, self.modelAngle.xAngle + angle, -90, 0, 0)
      end
    elseif self.modelAngle then
      actorView:setModelAngle(true, self.modelAngle.xAngle + angle, 0, 0, 0)
    end
  end
end

function ShopCustomSkinLibCtrl:OwnerWeaponCellBtnClicked(groupIndex, index)
  local skinSeatInfo = self.model:GetSkinSeatInfo()
  local groupData = skinSeatInfo[groupIndex]
  if groupData then
    local weaponDef = groupData[index]
    if weaponDef then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/c_shop"
      })
      GetInst("MiniUIManager"):OpenUI("weaponSkinDetail", "miniui/miniworld/weaponskinDetail", "weaponSkinDetailAutoGen", {weaponDef = weaponDef})
    end
  end
  standReportEvent("22", "SHOP_GUN_HAVE", "Icon", "click")
end

function ShopCustomSkinLibCtrl:UpdatepWeaponItemSortMaskLayer()
  local sortTypePanel = self.view:GetChild("SelectPanel", self.view.ownerWeaponSortPanel)
  if self.model:GetCurTabType() == self.define.tabs.ownedCustomSkinLib.index and sortTypePanel and sortTypePanel:IsShown() then
    getglobal("ShopCustomSkinLibWeaponItemSortMaskLayer"):Show()
  else
    getglobal("ShopCustomSkinLibWeaponItemSortMaskLayer"):Hide()
  end
end

function ShopCustomSkinLibCtrl:Btn_emptyClick()
  self.view:HideOwnerWeaponSortTypePanel()
  self:UpdatepWeaponItemSortMaskLayer()
end

function ShopCustomSkinLibCtrl:CheckWeaponResIsLoading()
  local isFinish = self.define.ShopServiceInst:IsFinishDownLoadWeaponRes()
  if isFinish then
    self.view:ShowWeaponResLoading(false)
  else
    self.view:ShowWeaponResLoading(true)
  end
end

function ShopCustomSkinLibCtrl:WeaponGiftBtnClicked()
  if not AccountSafetyCheck:ShowSafetyBindCheck() then
    ShowGameTipsWithoutFilter(GetS(30174))
    return
  end
  local weaponDef = self.model:GetCurSelectWeapon()
  if weaponDef then
    local data = {
      weaponDef = weaponDef,
      weaponView = self.define.weaponView
    }
    GetInst("UIManager"):Open("ShopFriendGift", {
      Data = data,
      giftType = g_enum_comm.FriendGiftType.WEAPON_SKIN,
      frameType = 1
    })
  end
end

function ShopCustomSkinLibCtrl:HandheldBtnClicked()
  local weaponDef = self.model:GetCurSelectWeapon()
  if weaponDef then
    self.view:ShowWeaponModel(weaponDef)
  end
end

function ShopCustomSkinLibCtrl:WeaponFrameUpdate()
  local weapon = self.view:GetWeaponView():getActorBody(0)
  local player = self.view:GetWeaponView():getActorBody(1)
  if weapon and player then
    local posX, posY, posZ = player:getBindPointPos(101, 0, 0, 0)
    local offsetX = 0
    local offsetY = 0
    local offsetZ = 0
    self.view:GetWeaponView():setActorPosition(posX + offsetX, posY + offsetY, posZ + offsetZ, 0)
  end
end

function ShopCustomSkinLibCtrl:UpdateWeaponDisplayInfo(weaponDef)
  self.view:UpdateWeaponDisplayInfo(weaponDef)
end
