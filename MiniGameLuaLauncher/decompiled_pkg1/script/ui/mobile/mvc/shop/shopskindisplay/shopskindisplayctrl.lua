local ShopSkinDisplayCtrl = Class("ShopSkinDisplayCtrl", ClassList.UIBaseCtrl)

function ShopSkinDisplayCtrl:Create(param)
  return ClassList.ShopSkinDisplayCtrl.new(param)
end

function ShopSkinDisplayCtrl:Init(param)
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
    actorAngleDifference = -8.5,
    splitAngleDifference = -8.5,
    actorPosition = {
      -180,
      0,
      -320
    },
    childActorPosition = {
      {
        -310,
        20,
        -300
      },
      {
        -80,
        20,
        -300
      },
      {
        -220,
        170,
        -380
      },
      {
        -110,
        140,
        -390
      }
    },
    childActorAngleDifference = {
      -8.5,
      -8.5,
      -8.5,
      -8.5
    },
    actorScale = 1.2,
    splitScale = 0.9,
    childActorScale = {
      0.8,
      0.8,
      0.6,
      0.6
    },
    actorAnim = 100108,
    actorEffect = 1038,
    summonSoundPath = "sounds/summon/%s.ogg",
    soundPath = "sounds/skin/%s.ogg",
    actSoundPath = "sounds/%s.ogg",
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360,
    actorChangeAnim = 100400,
    actorReChangeAnim = 100401,
    actorChangeEffect = "140050_1",
    actorHorseScale = 1
  }
  if SdkManager:isCollapsableDevice() then
    self.define.actorView.cameraLookAt = {
      0,
      220,
      -2200,
      0,
      128,
      0
    }
  end
  self.define.descBgBlendAlpha = 0.6
  self.define.bgDefaultPath = "ui/mobile/texture0/bigtex/dtxx_beijingtu.png"
  self.define.bgConfigPath = "ui/mobile/texture0/bigtex/%s.png"
  self.define.gifLogoPath = "ui/mobile/texture0/bigtex"
  self.define.actorViewBgDefaultPath = ""
  self.define.actorViewBgConfigPath = "ui/models/%s.omod"
  self.define.useBtn = {
    cancel = {
      3018,
      "btn_middle_empty"
    },
    use = {
      186,
      "btn_middle_blue"
    }
  }
  self.define.dayTime = {
    left = 3179,
    day = 3118,
    hour = 4088,
    minute = 4975,
    forever = 611
  }
  self.define.limit = {
    over = {
      textId = 3157,
      color = {
        62,
        70,
        71
      }
    },
    noStart = {
      textId = 3441,
      color = {
        62,
        70,
        71
      }
    },
    canBuy = {
      textId = 612,
      color = {
        62,
        70,
        71
      },
      baseTime = 86400
    }
  }
  self.define.buy = {
    type = {
      none = 0,
      sevenDay = 1,
      thirtyDay = 2,
      forever = 3
    },
    costTextColor = {
      55,
      51,
      51
    },
    foreverId = 3117,
    foreverId2 = 3119,
    dayId = 3598,
    specialMoneyType = 6,
    specialSkinId = 999
  }
  self.define.costType = {
    none = 0,
    prop_exCoin = 1,
    coin = 2,
    prop = 3,
    bean = 4,
    prop_exBean = 5
  }
  self.define.costName = {
    coin = GetS(74),
    bean = GetS(372)
  }
  self.define.costId = {coin = 10002, bean = 10000}
  self.define.days = {7, 30}
  self.define.jump = {
    pos1 = {-12, 0},
    pos2 = {-33, 10}
  }
  self.define.desc = {
    descColor = {
      61,
      69,
      70
    },
    maxFeatureNum = 6,
    featureOffset = 26,
    featureHeight = 34
  }
  self.define.tipsTime = 3
  self.define.IPSkinId1 = "_52_"
  self.define.IPSkinId2 = "_53_"
  self.define.IPSkinId3 = "_58_"
  self.define.enterType = {
    none = 0,
    playCenter = 1,
    noviceWelfare = 2
  }
  self.define.offline_skiniD = -1000
  self.define.KEY_QRCODE_PAY_GUIDE = "QRCODE_FIRST_DISPLAY"
  self.define.attachIdx = {
    default = 0,
    actor = 1,
    horse = 2
  }
  self.define.seqNameId = {
    [100100] = nil,
    [100101] = GetS(15261),
    [100107] = nil,
    [100130] = GetS(15257),
    [100155] = GetS(15255),
    [100102] = GetS(55735),
    [100109] = nil,
    [100104] = GetS(15264),
    [100131] = GetS(15256),
    [100140] = GetS(15250),
    [100859] = GetS(55733),
    [100860] = GetS(55734)
  }
end

function ShopSkinDisplayCtrl:Start()
  self.view:InitActorView()
  self.view:InitDescBgBlendAlpha()
  self:Register()
  self.view.BuyBtn3:setUpdateTime(1)
end

function ShopSkinDisplayCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  self.define.buyConfig = param.buyConfig
  self.define.groupCfg = param.groupCfg
  local skinId = self.model:GetIncomingParam().skinId
  local tempId = GetInst("ShopDataManager"):GetPreSkinOrgSkin(skinId)
  if tempId and GetInst("ShopDataManager"):GetSkinDefById(tempId) then
    skinId = tempId
    local param = self.model:GetIncomingParam()
    param.skinId = tempId
    self.model:SetIncomingParam(param)
  end
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
  local pointSkinDef = GetInst("ShopConfig"):GetPointSkinCfg(skinId)
  self.view:ChangeSkinViewState(true)
  self.view:SetChangeSkinBtnUI(false)
  self.view:SetCoinAndBean()
  self.view:SetMiniPoint(self.model:GetMiniPoint())
  self.view:SetBg(skinDef)
  self.view:SetLimitBuyState(skinDef)
  self.view:SetCommonBtnState(skinDef)
  self:ShowMiniPoint(pointSkinDef)
  self.view:SetUseBtnState(skinDef)
  local from = self.model:GetIncomingParam().from
  self.view:SetBeanAndCoinState(from ~= "MisraDiscountMall")
  self.view:SetBuyBtnState(skinDef, from == "MisraDiscountMall")
  self.view:SetJumpBtnState(skinDef)
  self.view:SetChangeBtnIconState(false)
  self.view:SetDesc(skinDef)
  self.view:SetParamFromBy(param.fromby)
  self.model:SetChanged(false)
  self.model:SetSplited(false)
  self:IntChangedHorse(skinDef)
  self.view:SetPointBuyBtnState(pointSkinDef, self.model:GetMiniPoint(), AccountManager:ad_position_info(26))
  local changeSkinList = GetInst("ShopDataManager"):GetChangeSkinListById(skinId)
  self.view:SetChangeSkinBtnState(changeSkinList)
  self.model:ResetChangeSkinData()
  self.model:SetChangeSkinList(changeSkinList)
  self.model:SetCurrentSummonIndex(0)
  if tempId and changeSkinList and changeSkinList[1] then
    self:ChangeSkinBtnClicked()
  else
    self.view:SetActorView(skinDef)
    self.view:UpdateTreasureSkinInfo(skinId)
  end
  self.model:ScanSkinVoice(skinDef)
  local standby3 = ""
  if self.view.jumpBtn:IsShown() then
    standby3 = "\229\164\150\233\147\190\230\146\173\230\148\190\230\140\137\233\146\174"
  end
  local standby2 = self:getParamFromBy()
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "-", "view", {
    standby1 = skinId,
    standby2 = standby2,
    standby3 = standby3
  })
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "MiniBean", "view", {standby1 = skinId})
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "MiniCoin", "view", {standby1 = skinId})
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "MiniPoint", "view", {standby1 = skinId})
  if changeSkinList and changeSkinList[1] then
    standReportEvent("2202", "SHOP_SKIN_DETAILS", "ExchanceSkin", "view", {standby1 = skinId})
  end
  local isMapShow, isShopShow = self.view:GetMapAndShopShowState()
  if tempId == nil and isMapShow then
    standReportEvent("2202", "SHOP_SKIN_DETAILS", "Map", "view", {standby1 = skinId})
  end
  if tempId == nil and isShopShow then
    standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShoppingCart", "view", {standby1 = skinId})
  end
  if self.model:GetIncomingParam().from == "mobpush" then
    standReportEvent("9923", "BACKFLOW", "Shop", "view", {standby1 = 1, standby2 = skinId})
  end
end

function ShopSkinDisplayCtrl:Reset()
  local index = self.model:GetCurentChangeSkinIndex()
  if 0 < index then
    local skinId = self.model:GetChangeSkinIdByIndex(index)
    self:ChangeSkin_Reset(skinId)
  end
  local callback = self.model:GetIncomingParam().callback
  local skinId = self.model:GetIncomingParam().skinId
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
  if skinDef then
    self.model:SetChangeId(0)
    self.view:ReleaseHoser()
    self.view:ReleaseActor()
    if callback then
      callback()
    end
  end
  if self.model:IsChanging() then
    self.model:SetChanging(false)
  end
  self.model:SetSpliting(false)
  GetMusicManager():PlayStoreSound2D("")
  self.seqId = 0
end

function ShopSkinDisplayCtrl:Register()
  self:AddGameEvent()
end

function ShopSkinDisplayCtrl:AddGameEvent()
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
end

function ShopSkinDisplayCtrl:HandleEvent()
  if arg1 == "GIE_MINICOIN_CHANGE" then
    self.view:SetCoinAndBean()
  elseif arg1 == "GIE_MINIBEAN_CHANGE" then
    self.view:SetCoinAndBean()
  end
end

function ShopSkinDisplayCtrl:ShowMiniPoint(pointSkinDef)
  local advertCfg = GetInst("ShopConfig"):GetCfgByKey("advertCfg")
  if advertCfg and advertCfg.advert and advertCfg.advert == 1 and pointSkinDef then
    self.view:SetShowMiniPoint(true)
  else
    self.view:SetShowMiniPoint(false)
  end
end

function ShopSkinDisplayCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  self.view:HideInviteActor()
  self.view:HideSummonActor()
  self:ShowLastView(self.model:GetIncomingParam().enterType)
  local inParams = self.model:GetIncomingParam().params or {}
  if inParams and inParams.skin_callback then
    inParams.skin_callback()
  end
end

function ShopSkinDisplayCtrl:ShowLastView(enterType)
  local needClose = false
  if enterType == self.define.enterType.playCenter then
    needClose = true
    getglobal("PlayerExhibitionCenter"):Show()
    ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabDynamic)
  elseif enterType == self.define.enterType.noviceWelfare then
    needClose = true
    if GetInst("UIManager"):GetCtrl("noviceWelfare") and getglobal("noviceWelfare"):IsShown() then
      GetInst("UIManager"):GetCtrl("noviceWelfare"):ShowUI()
    end
  end
  if GetInst("UIManager"):GetCtrl("Shop") and needClose then
    GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
  end
end

function ShopSkinDisplayCtrl:RotateBtnMouseDown()
  self.initActorViewAngle = self.view:GetActorView():getRotateAngle()
end

function ShopSkinDisplayCtrl:RotateBtnMouseMove()
  if self.view:isPlayingEnterAnim() then
    return
  end
  local posX = self.view:GetActorView():getActorPosX()
  local posY = self.view:GetActorView():getActorPosY()
  local def = self.define.actorView
  local angle = arg1 - arg3
  if angle > def.actorCompareAngle then
    angle = angle - def.actorCompareAngle
  end
  if angle < -def.actorCompareAngle then
    angle = angle + def.actorCompareAngle
  end
  angle = angle + self.initActorViewAngle
  local attachIdx = self.define.attachIdx.actor
  if self.model:IsChanged() then
    attachIdx = self.define.attachIdx.horse
  end
  self.view:GetActorView():setRotateAngle(angle, attachIdx)
  self.view:GetAvatarSummonView():setRotateAngle(angle, self.define.attachIdx.actor)
end

function ShopSkinDisplayCtrl:MiniCoinBtnClicked()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.recharge)
  GetInst("UIManager"):Close(self.define.uiName)
  local skinId = self.model:GetIncomingParam().skinId
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "MiniCoin", "click", {standby1 = skinId})
end

function ShopSkinDisplayCtrl:MiniBeanBtnClicked()
  getglobal("BeanConvertFrame"):Show()
  local skinId = self.model:GetIncomingParam().skinId
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "MiniBean", "click", {standby1 = skinId})
end

function ShopSkinDisplayCtrl:MiniPointBtnClicked()
  GetInst("UIManager"):GetCtrl("Shop"):MiniPointBtnClicked(self)
  local skinId = self.model:GetIncomingParam().skinId
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "MiniPoint", "click", {standby1 = skinId})
end

function ShopSkinDisplayCtrl:BuyDay7()
  self:BuyBtnClicked(1)
  local param = self.model:GetIncomingParam()
  local standby2 = self:getParamFromBy()
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "7DaysPurchase", "click", {
    standby1 = self.model:GetIncomingParam().skinId,
    standby2 = standby2
  })
end

function ShopSkinDisplayCtrl:BuyDay30()
  self:BuyBtnClicked(2)
  local param = self.model:GetIncomingParam()
  local standby2 = self:getParamFromBy()
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "30DaysPurchase", "click", {
    standby1 = self.model:GetIncomingParam().skinId,
    standby2 = standby2
  })
end

function ShopSkinDisplayCtrl:BuyForever()
  self:BuyBtnClicked(3)
  local param = self.model:GetIncomingParam()
  local standby2 = self:getParamFromBy()
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "PermanentPurchase", "click", {
    standby1 = self.model:GetIncomingParam().skinId,
    standby2 = standby2
  })
end

function ShopSkinDisplayCtrl:BuyBtnClicked(buyType)
  local buyConfig = self.model:GetIncomingParam().buyConfig
  local groupCfg = self.model:GetIncomingParam().groupCfg
  if buyConfig then
    convertTokenMallMgr:BuySkin(buyConfig, groupCfg)
    return
  end
  local skinId = self.model:GetIncomingParam().skinId
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  if skinTime < 0 then
    ShowGameTips(GetS(self.define.buy.foreverId2), self.define.tipsTime)
    return
  end
  if self:ShowBuyFrontSkinFrame(skinId) then
    return
  end
  local discount = 0
  if MiniLobby_FindLimitSkinDiscount then
    discount = MiniLobby_FindLimitSkinDiscount(skinId)
  end
  if discount ~= 0 then
    self:LimitDisCountBuySkin(discount, skinId)
  else
    local otherinfo = {
      tabType = self.model:GetIncomingParam().tabType,
      uploadType = 2,
      fromby = g_enum_comm.shop_standby_type1.from4
    }
    if otherinfo.tabType == 1 and self.model:GetIncomingParam().groupIndex ~= nil then
      otherinfo.groupIndex = self.model:GetIncomingParam().groupIndex
    end
    GetInst("UIManager"):GetCtrl("Shop"):BuySkin(1, skinId, buyType - 1, otherinfo)
  end
end

function ShopSkinDisplayCtrl:PointBuyBtnClicked()
  local skinId = self.model:GetIncomingParam().skinId
  GetInst("UIManager"):GetCtrl("Shop"):PointBuySkin(skinId, 45, 2)
end

function ShopSkinDisplayCtrl:RefreshForBuySkin()
  local skinId = self.model:GetIncomingParam().skinId
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
  local pointSkinDef = GetInst("ShopConfig"):GetPointSkinCfg(skinId)
  self.view:SetUseBtnState(skinDef)
  local from = self.model:GetIncomingParam().from
  self.view:SetBuyBtnState(skinDef, from == "MisraDiscountMall")
  self.view:SetPointBuyBtnState(pointSkinDef, self.model:GetMiniPoint(), AccountManager:ad_position_info(26))
end

function ShopSkinDisplayCtrl:UseBtnClicked()
  local skinId = self.model:GetIncomingParam().skinId
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
  if skinDef then
    local curUseSkinId = AccountManager:getRoleSkinModel()
    local from = self.model:GetIncomingParam().from
    if from == "MisraDiscountMall" then
      local curUseSkinId = AccountManager:getRoleSkinModel()
      local MiniUIManager = GetInst("MiniUIManager")
      if not MiniUIManager:IsShown("MisraDiscountMall") then
        return
      end
      local buyInfo = self.model:GetIncomingParam().buyInfo
      local index = buyInfo.group_index
      local ctrl = MiniUIManager:GetCtrl("MisraDiscountMall")
      ctrl.view:setBuyBtnText(index, curUseSkinId == skinDef.ID)
      ctrl:UseSkin(skinDef)
      self.view:SetUseBtnState(skinDef)
      return
    end
    if curUseSkinId == skinDef.ID then
      GetInst("UIManager"):GetCtrl("Shop"):UseSkin(1, {isUsed = true, skinDef = skinDef})
    else
      GetInst("UIManager"):GetCtrl("Shop"):UseSkin(1, {isUsed = false, skinDef = skinDef})
      standReportEvent("2202", "SHOP_SKIN_DETAILS", "Use", "click", {
        standby1 = skinDef.ID
      })
      ReportEventToAppsFlyer("2202", "SHOP_SKIN_DETAILS", "Use", "click")
    end
  end
end

function ShopSkinDisplayCtrl:IntChangedHorse(skinDef)
  if skinDef and (skinDef.ID == 74 or skinDef.ID == 75 or skinDef.ID == 76) then
    local changeRideId = self.view:GetSqlitMainActorID(skinDef)
    if changeRideId and changeRideId ~= 0 then
      self.model:SetChanged(true)
      self.model:SetChangeId(changeRideId)
    end
  end
end

function ShopSkinDisplayCtrl:RefreshForUseSkin()
  if self.model:GetCurentChangeSkinIndex() > 0 then
    return
  end
  local skinId = self.model:GetIncomingParam().skinId
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
  if self.model:IsChanged() then
    if skinDef.ID == 74 or skinDef.ID == 75 or skinDef.ID == 76 then
      local changeRideId = self.view:GetSqlitMainActorID(skinDef)
      if changeRideId and changeRideId ~= 0 then
        self.model:SetChanged(true)
        self.model:SetChangeId(changeRideId)
      end
    else
      self.view:ShowHorse(skinDef)
      self.model:SetChanged(false)
    end
  end
  self.view:SetUseBtnState(skinDef)
  if not self.model:IsSplited() then
    self.view:ReleaseActor()
    self.view:SetActorView(skinDef)
  end
  local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
  if skinTime ~= 0 then
    local from = self.model:GetIncomingParam().from
    if from == "MisraDiscountMall" then
      local buyInfo = self.model:GetIncomingParam().buyInfo
      local index = buyInfo.group_index
      local id = buyInfo.group_id
      local shopId = buyInfo.shop_id
      local mallData = GetInst("DiscountMallDataManager"):getDiscountMallData(shopId)
      local groupData = mallData.msl_data.card_group_list
      if mallData.msl_data.index ~= -1 then
        mallData.msl_data.index = id - 1
      end
      for key, value in ipairs(groupData[id].group_list) do
        if value.skin_id == groupData[id].group_list[index].skin_id then
          value.buy_fromShopSkin = true
        end
      end
      local context = MNSandbox.SandboxContext()
      context:SetData_Bool("buyItem", true)
      SandboxLua.eventDispatcher:Emit(nil, "get_discountmall_records", context)
      return
    end
  end
end

function ShopSkinDisplayCtrl:JumpBtnClicked()
  local skinId = self.model:GetIncomingParam().skinId
  GetInst("UIManager"):GetCtrl("Shop"):JumpUrl(skinId)
end

function ShopSkinDisplayCtrl:StopModelViewActorBodyAnim(idx)
  local actorbody = self.view:GetActorBody(idx)
  actorbody = tolua.cast(actorbody, "ActorBody")
  if actorbody then
    actorbody:stopAnim(SEQ_IDLEACTION)
  end
end

function ShopSkinDisplayCtrl:ChangeBtnClicked()
  local skinId = self.model:GetIncomingParam().skinId
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "Transform", "click", {standby1 = skinId})
  if self.view:IsChangeSkinPanelShow() then
    local curIndex = self.model:GetCurentChangeSkinIndex()
    skinId = self.model:GetChangeSkinIdByIndex(curIndex)
  end
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
  if skinDef then
    local changeRideId = self.view:GetSqlitMainActorID(skinDef)
    if changeRideId and changeRideId ~= 0 and skinDef.ChangeType and skinDef.ChangeType ~= 2 then
      self.view:setPlayingEnterAnim(false)
      self:StopModelViewActorBodyAnim(self.define.attachIdx.actor)
      self:StopModelViewActorBodyAnim(self.define.attachIdx.horse)
      if skinDef.ShowTimeEffect ~= nil then
        self.view:GetActorView():stopEffect(skinDef.ShowTimeEffect, self.define.attachIdx.actor)
        self.view:GetActorView():stopEffect(skinDef.ShowTimeEffect, self.define.attachIdx.horse)
      end
      if self.model:IsChanged() then
        self.view:HideHorser(skinDef)
        self.view:ShowActor()
        self.view:GetActorView():playActorAnim(self.define.actorView.actorReChangeAnim, self.define.attachIdx.actor)
        GetMusicManager():PlayStoreSound2D(string.format("sounds/ent/%d/change2.ogg", self.model:GetChangeId()))
      else
        self.view:GetActorView():playActorAnim(self.define.actorView.actorChangeAnim, self.define.attachIdx.actor)
        GetMusicManager():PlayStoreSound2D(string.format("sounds/ent/%d/change1.ogg", self.model:GetChangeId()))
      end
      self.view:ShowChangeEffect(self.model:IsChanged(), skinId, skinDef)
      self.model:SetChangeId(changeRideId)
      self.model:SetChanging(true)
      self.model:SetChangingTick(os.time())
      if skinDef.ID == 74 or skinDef.ID == 75 or skinDef.ID == 76 then
        self.view:SetChangeBtnIconState(self.model:IsChanged())
      else
        self.view:SetChangeBtnIconState(not self.model:IsChanged())
      end
    elseif skinDef.ChangeType == 2 then
      if not self.view.children or not self.view.children[1] then
        return
      end
      local actorBody = self.view:GetActorBody(self.define.attachIdx.actor)
      actorBody = tolua.cast(actorBody, "ActorBody")
      if actorBody then
        actorBody:stopAnim(SEQ_IDLEACTION)
      end
      if skinDef.ShowTimeEffect ~= nil then
        self.view:GetActorView():stopEffect(skinDef.ShowTimeEffect, self.define.attachIdx.actor)
        self.view:GetActorView():stopEffect(skinDef.ShowTimeEffect, self.define.attachIdx.horse)
      end
      if self.model:IsSplited() then
        self.view:SetChildHorseVisible(false)
        self.view:HideHorser(skinDef)
        self.view:ShowActor()
        self.view:GetActorView():playActorAnim(self.define.actorView.actorReChangeAnim, self.define.attachIdx.actor)
        GetMusicManager():PlayStoreSound2D(string.format("sounds/ent/%d/change2.ogg", self.model:GetChangeId()))
      else
        self.view:GetActorView():playActorAnim(self.define.actorView.actorChangeAnim, self.define.attachIdx.actor)
        GetMusicManager():PlayStoreSound2D(string.format("sounds/ent/%d/change1.ogg", self.model:GetChangeId()))
      end
      self.view:ShowChangeEffect(self.model:IsSplited(), skinId, skinDef)
      self.model:SetChangeId(self.view.children[1])
      self.model:SetSpliting(true)
      self.view:SetChangeBtnIconState(not self.model:IsSplited())
    end
  end
end

function ShopSkinDisplayCtrl:Update()
  local skinId = self.model:GetIncomingParam().skinId
  if self.view:IsChangeSkinPanelShow() then
    local curIndex = self.model:GetCurentChangeSkinIndex()
    skinId = self.model:GetChangeSkinIdByIndex(curIndex)
  end
  this:setUpdateTime(0.001)
  local actorBody = self.view:GetActorBody(self.define.attachIdx.actor)
  actorBody = tolua.cast(actorBody, "ActorBody")
  if self.model:IsChanging() and actorBody and not actorBody:hasAnimPlaying(SEQ_SHAPE_SHIFT) then
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
    self.model:SetChanging(false)
    if self.model:IsChanged() then
    else
      self.view:HideActor()
      self.view:ShowHorse(skinDef)
    end
    self.model:SetChanged(not self.model:IsChanged())
  end
  if self.model:IsSpliting() and actorBody and (not (actorBody:hasAnimPlaying(SEQ_SHAPE_SHIFT) or self.model:IsSplited()) or not actorBody:hasAnimPlaying(SEQ_RE_SHAPE_SHIFT) and self.model:IsSplited()) then
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
    self.model:SetSpliting(false)
    if self.model:IsSplited() then
    else
      self.view:HideActor()
      self.view:ShowHorse(skinDef)
      self.view:SetChildHorseVisible(true)
    end
    self.model:SetSplited(not self.model:IsSplited())
  end
end

function ShopSkinDisplayCtrl:FriendGiftBtnClicked()
  local skinId = self.model:GetIncomingParam().skinId
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "GiveAway", "click", {standby1 = skinId})
  if not AccountSafetyCheck:ShowSafetyBindCheck() then
    ShowGameTipsWithoutFilter(GetS(30174))
    return
  end
  if self:ShowBuyFrontSkinFrame(skinId) then
    return
  end
  local buyConfig = self.model:GetIncomingParam().buyConfig
  local groupCfg = self.model:GetIncomingParam().groupCfg
  GetInst("UIManager"):Open("ShopFriendGift", {
    Data = {ID = skinId},
    giftType = g_enum_comm.FriendGiftType.SKIN,
    frameType = 1,
    buyConfig = buyConfig,
    groupCfg = groupCfg
  })
end

function ShopSkinDisplayCtrl:ActorAnimComplete(animID)
  local skinId = self.model:GetIncomingParam().skinId
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
  local actorBody = self.view:GetActorBody(self.define.attachIdx.actor)
  if not actorBody then
    return
  end
  actorBody = tolua.cast(actorBody, "ActorBody")
  local changed = actorBody:hasAnimPlaying(SEQ_RE_SHAPE_SHIFT)
  self.view:ActorAnimComplete(skinDef, animID, changed)
end

function ShopSkinDisplayCtrl:ShopTimelinePlayEnd()
  local skinId = self.model:GetIncomingParam().skinId
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
  self.view:ShopTimelinePlayEnd(skinDef)
end

function ShopSkinDisplayCtrl:UpdateMiniPoint()
  self.view:SetMiniPoint(self.model:GetMiniPoint())
end

function ShopSkinDisplayCtrl:WantGiftBtnClicked()
  local skinId = self.model:GetIncomingParam().skinId
  if self:ShowBuyFrontSkinFrame(skinId) then
    return
  end
  GetInst("UIManager"):Open("ShopFriendGift", {
    Data = {ID = skinId},
    giftType = g_enum_comm.FriendGiftType.SKIN,
    frameType = 3
  })
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "Askfor", "click", {standby1 = skinId})
end

function ShopSkinDisplayCtrl:QRCodeWantGiftBtnClicked()
  if not self.model:GetIncomingParam() then
    return
  end
  local skinId = self.model:GetIncomingParam().skinId
  if self:ShowBuyFrontSkinFrame(skinId) then
    return
  end
  GetInst("UIManager"):Open("ShopAskForGift", {skinId = skinId})
  setkv(self.define.KEY_QRCODE_PAY_GUIDE, true)
  self.view:RefreshQRCodePayBtnRedTag()
  local standby2 = self:getParamFromBy()
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "SweepQRCode", "click", {standby1 = skinId, standby2 = standby2})
end

function ShopSkinDisplayCtrl:ChangeSkin_Reset(skinId)
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
  if skinDef then
    if self.model:IsChanged() or self.model:IsSplited() or skinDef.ChangeType and skinDef.ChangeType > 0 then
      self.view:ReleaseHoser()
      self.model:SetChangeId(0)
    end
    if self.model:IsSpliting() then
      self.view:SetChildHorseVisible(false)
    end
  end
  self.model:SetChanging(false)
  self.model:SetSpliting(false)
  self.model:SetChanged(false)
  self.model:SetSplited(false)
end

function ShopSkinDisplayCtrl:ChangeSkinBtnClicked(isClick)
  local index = self.model:GetCurentChangeSkinIndex()
  index = 0 < index and index or 1
  local skinId = self.model:GetChangeSkinIdByIndex(index)
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "ExchanceSkin", "click", {standby1 = skinId})
  if isClick and not getkv("ChangeSkinStep") then
    self.view:NewPlayerGuide(false)
    setkv("ChangeSkinStep", 1)
  end
  local isShowDesc = self.view:IsChangeSkinPanelShow()
  if isShowDesc then
    self:ChangeSkin_Reset(skinId)
    self:Refresh()
  else
    local skinId = self.model:GetIncomingParam().skinId
    self:ChangeSkin_Reset(skinId)
    local changeSkinList = self.model:GetChangeSkinList()
    if changeSkinList and changeSkinList[index] then
      self:RefreshChangeSkin(index)
    end
    self.view:SetChangeSkinBtnUI(true)
    local from = self.model:GetIncomingParam().from
    self.view:SetChangePanelBuyBtnState(from ~= "MisraDiscountMall")
    getglobal("ShopSkinDisplayTreasureSkinInfoLayer"):Hide()
  end
end

function ShopSkinDisplayCtrl:RefreshChangeSkin(index)
  self.view:ChangeSkinViewState(false)
  self.view:ResetChangeSkinUI()
  local count = self.model:GetChangeSkinListCount()
  local curUseId = self.model:GetChangeSkinIdByIndex(index)
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(curUseId)
  local isPreEnabled = index ~= 1
  local isNextEnabled = index ~= count
  self.view:SetNextChangeSkinBtnState(isNextEnabled)
  self.view:SetPreChangeSkinBtnState(isPreEnabled)
  self.model:SetCurrentSummonIndex(0)
  self.model:SetCurentChangeSkinIndex(index)
  self.model:SetCurentPlayFaceIndex(0)
  self.model:SetCurentExclusiveAnimIndex(0)
  self.view:SetBg(skinDef)
  self.view:SetActorView(skinDef)
  self.view:UpdateChangeSkinUI(skinDef)
  self.view:UpdateChangeSkinBtnState(skinDef)
  local limitDay = self.view:SetLimitBuyState(skinDef)
  self.view:SetUseTime(skinDef)
  self.view:SetCommonBtnState(skinDef)
  local standby3 = self:getParamFromBy()
  standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "-", "view", {
    standby1 = skinDef.ID,
    standby2 = limitDay,
    standby3 = standby3
  })
  if isPreEnabled then
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "TransformLeft", "view", {
      standby1 = skinDef.ID
    })
  end
  if isNextEnabled then
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "TransformRight", "view", {
      standby1 = skinDef.ID
    })
  end
  local isMapShow, isShopShow = self.view:GetMapAndShopShowState()
  if isMapShow then
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "Map", "view", {
      standby1 = skinDef.ID
    })
  end
  if isShopShow then
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "ShoppingCart", "view", {
      standby1 = skinDef.ID
    })
  end
end

function ShopSkinDisplayCtrl:ChangeSkin_PreChangeSkin_OnClick()
  local index = self.model:GetCurentChangeSkinIndex()
  local skinId = self.model:GetChangeSkinIdByIndex(index)
  if 1 < index then
    self:ChangeSkin_Reset(skinId)
    index = index - 1
    self:RefreshChangeSkin(index)
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "TransformLeft", "click", {standby1 = skinId})
  end
end

function ShopSkinDisplayCtrl:ChangeSkin_NextChangeSkin_OnClick()
  local count = self.model:GetChangeSkinListCount()
  local index = self.model:GetCurentChangeSkinIndex()
  local skinId = self.model:GetChangeSkinIdByIndex(index)
  if count > index then
    self:ChangeSkin_Reset(skinId)
    index = index + 1
    self:RefreshChangeSkin(index)
    standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "TransformRight", "click", {standby1 = skinId})
  end
end

function ShopSkinDisplayCtrl:ChangeSkin_PlayFace_OnClick()
  local curIndex = self.model:GetCurentChangeSkinIndex()
  local curUseId = self.model:GetChangeSkinIdByIndex(curIndex)
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(curUseId)
  local standby3 = self:getParamFromBy()
  standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "FunctionButton", "click", {
    standby1 = skinDef and skinDef.ID or -1,
    standby2 = "\232\161\168\230\131\133",
    standby3 = standby3
  })
  if skinDef and skinDef.Animact and skinDef.Animact ~= "" then
    local animactList = split(skinDef.Animact, ",")
    local index = self.model:GetCurentPlayFaceIndex() + 1
    index = index >= #animactList and 1 or index
    if animactList[index] and tonumber(animactList[index]) then
      self.view:PlayAnim(tonumber(animactList[index]))
      self.model:SetCurentPlayFaceIndex(index)
    end
  end
end

function ShopSkinDisplayCtrl:ChangeSkin_FootBtn_OnClick()
  local curIndex = self.model:GetCurentChangeSkinIndex()
  local curUseId = self.model:GetChangeSkinIdByIndex(curIndex)
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(curUseId)
  local actorView = self.view:GetActorView()
  if skinDef and actorView then
    if skinDef.EffectType and skinDef.EffectType == 1 then
      actorView:playEffect(skinDef.Effect, 0)
    elseif skinDef.EffectType2 and skinDef.EffectType2 == 1 then
      actorView:playEffect(skinDef.Effect2, 0)
    end
  end
  local standby3 = self:getParamFromBy()
  standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "FunctionButton", "click", {
    standby1 = skinDef.ID,
    standby2 = "\232\182\179\232\191\185",
    standby3 = standby3
  })
end

function ShopSkinDisplayCtrl:ChangeSkin_BuyChangeSkin_OnClick()
  local index = self.model:GetCurentChangeSkinIndex()
  local skinId = self.model:GetChangeSkinIdByIndex(index)
  local param = self.model:GetIncomingParam()
  local org_skinId = param.skinId
  local org_skinTime = AccountManager:getAccountData():getSkinTime(org_skinId)
  if org_skinTime < 0 then
    local otherinfo = {
      tabType = param.tabType,
      uploadType = 2,
      changeSkinTag = 1
    }
    if otherinfo.tabType == 1 and param.groupIndex ~= nil then
      otherinfo.groupIndex = param.groupIndex
    end
    GetInst("UIManager"):GetCtrl("Shop"):BuySkin(4, skinId, 2, otherinfo)
  else
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
    local org_skinDef = GetInst("ShopDataManager"):GetSkinDefById(org_skinId)
    self.view:SetBuyChangeSkinPanelState(true, skinDef, org_skinDef)
  end
  local standby2 = self:getParamFromBy()
  standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "PurchaseButton", "click", {standby1 = skinId, standby2 = standby2})
end

function ShopSkinDisplayCtrl:BuyChangeSkin_CloseBtn_OnClick()
  self.view:SetBuyChangeSkinPanelState(false)
  local org_skinId = self.model:GetIncomingParam().skinId
  local index = self.model:GetCurentChangeSkinIndex()
  local skinId = self.model:GetChangeSkinIdByIndex(index)
  standReportEvent("2202", "SHOP_SKIN_TRANSFORM_BUY", "Close", "click", {standby1 = org_skinId, standby2 = skinId})
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "ShopSkinDisplay"
  })
end

function ShopSkinDisplayCtrl:BuyChangeSkin_BuyBtn_OnClick()
  local index = self.model:GetCurentChangeSkinIndex()
  local skinId = self.model:GetChangeSkinIdByIndex(index)
  local param = self.model:GetIncomingParam()
  local org_skinId = param.skinId
  local fromby = self:getParamFromBy()
  standReportEvent("2202", "SHOP_SKIN_TRANSFORM_BUY", "Comfrim", "click", {
    standby1 = org_skinId,
    standby2 = skinId,
    standby3 = fromby
  })
  self.view:SetBuyChangeSkinPanelState(false)
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(org_skinId)
  if skinDef then
    local frontSkinID = skinDef.FrontID
    if frontSkinID and 0 < frontSkinID then
      local skinTime = AccountManager:getAccountData():getSkinTime(frontSkinID)
      if skinTime ~= -1 then
        GetInst("UIManager"):GetCtrl("Shop"):BuySkin(1, frontSkinID, 2, {tabType = 2, uploadType = 1})
        return
      end
    end
  end
  local org_skinTime = AccountManager:getAccountData():getSkinTime(org_skinId)
  if org_skinTime < 0 then
    local otherinfo = {
      tabType = param.tabType,
      uploadType = 2,
      changeSkinTag = 1
    }
    if otherinfo.tabType == 1 and param.groupIndex ~= nil then
      otherinfo.groupIndex = param.groupIndex
    end
    GetInst("UIManager"):GetCtrl("Shop"):BuySkin(4, skinId, 2, otherinfo)
  else
    self:BuyBtnClicked(3)
  end
end

function ShopSkinDisplayCtrl:ChangeSkin_Gift_OnClick()
  do return end
  if not AccountSafetyCheck:ShowSafetyBindCheck() then
    ShowGameTipsWithoutFilter(GetS(30174))
    return
  end
  local index = self.model:GetCurentChangeSkinIndex()
  local skinId = self.model:GetChangeSkinIdByIndex(index)
  GetInst("UIManager"):Open("ShopFriendGift", {
    Data = {ID = skinId},
    giftType = g_enum_comm.FriendGiftType.SKIN,
    frameType = 1
  })
end

function ShopSkinDisplayCtrl:ChangeSkin_UnLockBtn_OnClick()
  ShowGameTipsWithoutFilter("\232\167\163\233\148\129\232\163\133\230\137\174\230\141\162\232\163\133\231\154\174\232\130\164\239\188\140\233\128\187\232\190\145\229\144\140\228\187\147\229\186\147\233\135\140\228\189\191\231\148\168\233\129\147\229\133\183\228\184\128\230\160\183")
end

function ShopSkinDisplayCtrl:ChangeSkin_UseBtn_OnClick()
  local index = self.model:GetCurentChangeSkinIndex()
  local skinId = self.model:GetChangeSkinIdByIndex(index)
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
  if skinDef then
    local curUseSkinId = AccountManager:getRoleSkinModel()
    self.view:ResetUseBtnState(curUseSkinId ~= skinDef.ID)
    if curUseSkinId == skinDef.ID then
      GetInst("UIManager"):GetCtrl("Shop"):UseSkin(1, {
        isUsed = true,
        skinDef = skinDef,
        isChangeSkin = true
      })
      standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "UseButton", "click", {button_state = "\229\143\150\230\182\136"})
    else
      GetInst("UIManager"):GetCtrl("Shop"):UseSkin(1, {
        isUsed = false,
        skinDef = skinDef,
        isChangeSkin = true
      })
      standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "UseButton", "click", {button_state = "\228\189\191\231\148\168"})
      ReportEventToAppsFlyer("2202", "SHOP_SKIN_TRANSFORM", "UseButton", "click")
    end
  end
end

function ShopSkinDisplayCtrl:SkinMultiBtn_OnClick()
  local index = this:GetParentFrame() and this:GetParentFrame():GetClientID() or 1
  local skinId = self.model:GetIncomingParam().skinId
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
  local changeColorSkinID = this:GetClientID()
  local Animact = false
  if skinDef.Animact and skinDef.Animact ~= "" then
    Animact = true
  end
  local ft = this:GetClientUserData(0)
  if ft == 1 then
    self:ChangeBtnClicked()
  elseif ft == 2 then
    self.view:ReleaseActor(skinId)
    if 0 < skinDef.ActID then
      self.view:PlayActorInviteView(skinDef)
    elseif Animact then
      self.view:SetActorView(skinDef, tonumber(skinDef.Animact))
    end
  elseif ft == 3 then
    local param = {skinId = changeColorSkinID, tabType = 2}
    self.model:SetIncomingParam(param)
    self:Refresh()
    standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShopSkinChange", "click", {
      standby1 = skinId or 0
    })
  elseif ft == 4 then
    local path = self.model:GetSkinVoicePath()
    print("lwtaoP path = ", path)
    if path and path ~= "" then
      GetMusicManager():PlayStoreSound2D(path)
    end
    if not getkv("SkinSoundPlay" .. index) then
      self.view:PlayGuideClickAni(false, index)
      setkv("SkinSoundPlay" .. index, true)
    end
  elseif ft == 5 then
    standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShopSkinAnimation", "click", {standby1 = skinId})
    if skinDef and skinDef.ActOrder and skinDef.ActOrder ~= "" then
      local index = self.model:GetCurentExclusiveAnimIndex() + 1
      local animactList = split(skinDef.ActOrder, ",")
      self.view:GetActorBody(self.define.attachIdx.actor):stopAllAnim()
      self.view:GetActorBody(self.define.attachIdx.actor):stopEffectParticle(false)
      local actorViewDef = self.define.actorView
      index = index > #animactList and 1 or index
      self.model:SetCurentExclusiveAnimIndex(index)
      local seqId = animactList[index] and tonumber(animactList[index]) or nil
      if not seqId then
        return
      end
      self.seqId = seqId
      local csv = SkinActCsv:getBySeqIdAndSkinId(seqId, skinId)
      if not csv then
        return
      end
      self.view.actorView:setActorPosition(csv.Location, csv.PosY, actorViewDef.actorPosition[3])
      self.view:GetActorView():setRotateAngle(csv.Angle, self.define.attachIdx.actor)
      local displayTime = 0
      ShowGameTips(self.define.seqNameId[seqId] or csv.SeqName)
      threadpool:work(function()
        local curIndex = self.model:GetCurentExclusiveAnimIndex()
        for i = 1, csv.ShowTime do
          if curIndex ~= self.model:GetCurentExclusiveAnimIndex() then
            return
          end
          if not GetInst("UIManager"):GetOpenCtrl("ShopSkinDisplay") then
            return
          end
          self.view:GetActorBody(self.define.attachIdx.actor):playAnimBySeqId(self.seqId)
          threadpool:wait(csv.RestoreTime / csv.ShowTime)
        end
        if not GetInst("UIManager"):GetOpenCtrl("ShopSkinDisplay") then
          return
        end
        if curIndex ~= self.model:GetCurentExclusiveAnimIndex() then
          return
        end
        self.view:GetActorBody(self.define.attachIdx.actor):playAnimBySeqId(100100)
        self.view.actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
        self.view:GetActorView():setRotateAngle(0, self.define.attachIdx.actor)
      end)
      GetMusicManager():PlayStoreSound2D("")
    end
    setkv("SkinActGuide", getServerTime())
    self.view:PlayGuideClickAni(false, index)
  elseif ft == 6 then
    local param = {skinId = changeColorSkinID, tabType = 2}
    self.model:SetIncomingParam(param)
    self.view:GetActorView():stopEffect(skinDef.ShowTimeEffect, self.define.attachIdx.actor)
    self:Refresh()
    standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShopSkinIllusion", "click", {
      standby1 = skinDef.ID or 0
    })
  elseif ft == 7 then
    if skinDef.Specification == 1 then
      UIPackage:addPackage("miniui/miniworld/common")
      UIPackage:addPackage("miniui/miniworld/common_comp")
      GetInst("MiniUIManager"):OpenUI("SkinIllusionHelpTips", "miniui/miniworld/SkinIllusion", "SkinIllusionHelpTipsAutoGen")
      standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShopSkinExplain", "click", {
        standby1 = skinDef.ID or 0
      })
    end
  elseif ft == 8 then
    if skinDef and skinDef.SummonID and skinDef.SummonID ~= "" then
      local summonList = split(skinDef.SummonID, ",")
      local curIndex = self.model:GetCurrentSummonIndex() + 1
      curIndex = curIndex > #summonList and 0 or curIndex
      if 0 < curIndex then
        local summonID = summonList[curIndex]
        local def = SummonDefCsv:get(summonID)
        if def then
          self.view:ShowSummonView(def, skinDef)
        end
      else
        ShowGameTips(GetS(30516))
        self.view:HideSummonView()
      end
      self.model:SetCurrentSummonIndex(curIndex)
      setkv("SummonGuide", getServerTime())
      self.view:PlayGuideClickAni(false, index)
      standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShopSummon", "click", {standby1 = skinId})
    end
  elseif ft == 9 then
    if skinDef and skinDef.ChangeCondition and skinDef.ChangeCondition ~= "" then
      local splitData = split(skinDef.ChangeCondition, "_")
      local param = {
        skinId = tonumber(splitData[2]),
        tabType = 2
      }
      self.model:SetIncomingParam(param)
      self:Refresh()
      standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShopChangeSkin", "click", {
        standby1 = skinDef.ID or 0
      })
    end
  elseif ft == 11 and skinDef and skinDef.JumpScence and skinDef.JumpScence ~= "" then
    local jump_data = string.split(skinDef.JumpScence, "_")
    self:CloseBtnClicked()
    g_jump_ui_switch[tonumber(jump_data[1])](tonumber(jump_data[2]))
    setkv("CustomBindGuide", getServerTime())
    standReportEvent("2202", "SHOP_SKIN_DETAILS", "ShopCustomize", "click", {
      standby1 = skinDef.ID or 0
    })
  end
  if not getkv("ChangeInviteSkin" .. index) then
    self.view:PlayGuideClickAni(false, index)
    setkv("ChangeInviteSkin" .. index, true)
  end
end

function ShopSkinDisplayCtrl:ChangeSkin_ChangeBtnClicked()
  self:ChangeBtnClicked()
  local standby3 = self:getParamFromBy()
  standReportEvent("2202", "SHOP_SKIN_TRANSFORM", "FunctionButton", "click", {
    standby1 = self.model:GetIncomingParam().skinId,
    standby2 = "\229\143\152\229\189\162",
    standby3 = standby3
  })
end

function ShopSkinDisplayCtrl:ChangeSkin_GotoBtnClicked()
  self.view:SetBuyChangeSkinPanelState(false)
  GetInst("UIManager"):Close(self.define.uiName)
  global_jump_ui(32)
end

function ShopSkinDisplayCtrl:GetSkinId(reportName)
  local skinId = self.model:GetIncomingParam().skinId
  local isShowDesc = self.view:IsChangeSkinPanelShow()
  if isShowDesc then
    local index = self.model:GetCurentChangeSkinIndex()
    skinId = self.model:GetChangeSkinIdByIndex(index)
    if reportName then
      standReportEvent("2202", "SHOP_SKIN_TRANSFORM", reportName, "click", {standby1 = skinId})
    end
  elseif reportName then
    standReportEvent("2202", "SHOP_SKIN_DETAILS", reportName, "click", {standby1 = skinId})
  end
  return skinId
end

function ShopSkinDisplayCtrl:ShareBtnClicked()
  local skinId = self:GetSkinId()
  GetInst("UIManager"):GetCtrl("Shop"):PopShareView({
    shareType = "skin",
    model = skinId,
    index = skinId
  })
  standReportEvent("2202", "SHOP_SKIN_DETAILS", "Share", "click", {standby1 = skinId})
end

function ShopSkinDisplayCtrl:MapBtnClicked()
  local skinId = self:GetSkinId("Map")
  if ns_shop_config2.skin_self_map_config and check_apiid_ver_conditions(ns_shop_config2.skin_self_map_config) then
    local map_config = ns_shop_config2.skin_self_map_config.map_config
    if map_config and map_config[skinId] then
      local mapId = map_config[skinId].mapId
      ShowMiniWorksMapDetailByMapID(mapId)
    end
  end
end

function ShopSkinDisplayCtrl:ProductShopBtnClicked()
  local skinId = self:GetSkinId("ShoppingCart")
  if ns_shop_config2.skin_self_product and check_apiid_ver_conditions(ns_shop_config2.skin_self_product) then
    local product_config = ns_shop_config2.skin_self_product.product_config
    if product_config and product_config[skinId] and product_config[skinId].picUrl then
      local picName = GetInst("ShopService"):GetDef().skinProductShopPicName
      local picUrl = product_config[skinId].picUrl
      local aPicPath = string.format(picName, skinId .. "_" .. trimUrlFile(picUrl))
      local loadingDir = GetInst("ShopService"):GetDef().skinProductShopPath
      if not gFunc_isStdioDirExist(loadingDir) then
        gFunc_makeStdioDir(loadingDir)
      end
      if gFunc_isStdioFileExist(aPicPath) then
        local texName = check_http_image_jpg(aPicPath)
        self.view:SetProductShopPic(texName)
      else
        ns_http.func.downloadPng(picUrl, aPicPath, nil, nil, nil)
        self.view:SetProductShopPic()
      end
      local panel = self.view:GetProductShopPanel()
      if panel and not panel:IsShown() then
        panel:Show()
        local standby1 = self.view:IsChangeSkinPanelShow() and 1 or 0
        standReportEvent(2202, "SHOP_SKIN_SHOPPINGCART", "-", "view", {standby1 = standby1, standby2 = skinId})
        standReportEvent(2202, "SHOP_SKIN_SHOPPINGCART", "GoToBuy", "view", {standby1 = skinId})
        standReportEvent(2202, "SHOP_SKIN_SHOPPINGCART", "Close", "view")
      end
    end
  end
end

function ShopSkinDisplayCtrl:ProductShop_GotoBtnClicked()
  local skinId = self:GetSkinId()
  standReportEvent(2202, "SHOP_SKIN_SHOPPINGCART", "GoToBuy", "click", {standby1 = skinId})
  if ns_shop_config2.skin_self_product and check_apiid_ver_conditions(ns_shop_config2.skin_self_product) then
    local product_config = ns_shop_config2.skin_self_product.product_config
    if product_config and product_config[skinId] and product_config[skinId].productUrl then
      open_http_link(product_config[skinId].productUrl)
      local panel = self.view:GetProductShopPanel()
      if panel and panel:IsShown() then
        panel:Hide()
      end
    end
  end
end

function ShopSkinDisplayCtrl:ProductShop_CloseBtnClicked()
  standReportEvent(2202, "SHOP_SKIN_SHOPPINGCART", "Close", "click")
  local panel = self.view:GetProductShopPanel()
  if panel and panel:IsShown() then
    panel:Hide()
  end
end

function ShopSkinDisplayCtrl:LimitDisCountBuySkin(discount, skinId)
  local hasNum = AccountManager:getAccountData():getMiniCoin()
  local needNum = discount
  if hasNum >= needNum then
    local skinDef = RoleSkinCsv:get(skinId)
    if skinDef ~= nil then
      local text = GetS(3801, GetS(74), needNum, skinDef.Name)
      
      local function callBack(btnName, param)
        self:MiniCoinBuySkin(btnName, param)
      end
      
      StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, 10002, callBack, skinId)
    end
  else
    local lackNum = needNum - hasNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
  end
end

function ShopSkinDisplayCtrl:MiniCoinBuySkin(btnName, skinId)
  if btnName == "right" and skinId then
    local function call_back(ret)
      ShowLoadLoopFrame(false)
      
      if ret and ret.ret == 0 then
        threadpool:delay(1, function()
          self:RefreshForBuySkin()
          local noviceWelfareCtrl = GetInst("UIManager"):GetCtrl("noviceWelfare")
          if noviceWelfareCtrl then
            noviceWelfareCtrl:RefreshSkinItemState()
          end
          local shopSkinLibCtrl = GetInst("UIManager"):GetCtrl("ShopSkinLib")
          if shopSkinLibCtrl then
            shopSkinLibCtrl:RefreshForBuySkin()
          end
          GetInst("UIManager"):Open("ShopGain", {gainType = 3, id = skinId})
        end)
      else
        ns_error_msg.show(ret, 3, true)
      end
    end
    
    local url = g_http_common .. "miniw/php_cmd?act=buy_newbie_welfare&itype=skin_discount&itemid=" .. skinId .. "&" .. http_getS1()
    threadpool:work(function()
      ShowLoadLoopFrame(true)
      ns_http.func.rpc(url, call_back, nil, nil, true)
    end)
  end
end

function ShopSkinDisplayCtrl:BuyBtnOnUpdate()
  self:CheckNoviceWelfareIsExpire()
end

function ShopSkinDisplayCtrl:CheckNoviceWelfareIsExpire()
  local discountCost = getglobal("ShopSkinDisplayDescPanelBuyDay3BtnDiscountDiscountCost")
  if discountCost:IsShown() and ns_shop_config2 and ns_shop_config2.newplay_welfare then
    local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
    local now = getServerTime()
    local start_time = 0
    local end_time = 0
    local cDateCurrectTime = 0
    if createTime < MiniLobby_NoviceWelfare_GetStartTime() then
      cDateCurrectTime = os.date("*t", MiniLobby_NoviceWelfare_GetStartTime())
    elseif createTime >= MiniLobby_NoviceWelfare_GetStartTime() then
      cDateCurrectTime = os.date("*t", createTime)
    end
    start_time = os.time({
      year = cDateCurrectTime.year,
      month = cDateCurrectTime.month,
      day = cDateCurrectTime.day,
      hour = 0,
      min = 0,
      sec = 0
    })
    end_time = start_time + MiniLobby_NoviceWelfare_GetDays() * 86400
    if now > end_time then
      self:RefreshForBuySkin()
      if getglobal("StoreMsgboxFrame"):IsShown() then
        getglobal("StoreMsgboxFrame"):Hide()
      end
    end
  end
end

function ShopSkinDisplayCtrl:GlobalJumpBtnOnClick()
  local skinId = self.model:GetIncomingParam().skinId
  local jumpdata = GetRoleSkinDisplayJumpConfig(skinId)
  if skinId and jumpdata and jumpdata and jumpdata.action then
    GetInst("UIManager"):Close(self.define.uiName)
    if jumpdata.action and jumpdata.action == 35 and GetInst("UIManager"):GetCtrl("Shop") then
      GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
    end
    global_jump_ui(jumpdata.action, jumpdata.action_url)
  end
  if skinId then
    standReportEvent("2202", "SHOP_SKIN_DETAILS", "MoreGetWays", "click", {standby1 = skinId})
  end
end

function ShopSkinDisplayCtrl:JumpToPageBtnOnClick()
  standReportEvent("22", "SHOP_SKIN_DRESSHOUSE", "Detailsjump", "click")
  local skinId = self.model:GetIncomingParam().skinId
  local jumpdata = GetRoleSkinJumpConfig(skinId)
  if skinId and jumpdata and jumpdata and jumpdata.action then
    GetInst("UIManager"):Close(self.define.uiName)
    if jumpdata.action and jumpdata.action == 35 and GetInst("UIManager"):GetCtrl("Shop") then
      GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
    end
    global_jump_ui(jumpdata.action)
  end
end

function ShopSkinDisplayCtrl:getParamFromBy()
  local param = self.model:GetIncomingParam()
  local fromby = g_enum_comm.shop_standby_type2.from8
  if param.fromby then
    fromby = param.fromby
  end
  return fromby
end

function ShopSkinDisplayCtrl:ShowBuyFrontSkinFrame(skinId, isUse)
  local isShow = false
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
  if skinDef and skinDef.FrontID and skinDef.FrontID > 0 then
    local frontSkinID = skinDef.FrontID
    local skinTime = AccountManager:getAccountData():getSkinTime(frontSkinID)
    if skinTime ~= -1 then
      local org_skinDef = GetInst("ShopDataManager"):GetSkinDefById(frontSkinID)
      self.view:SetBuyChangeSkinPanelState(true, skinDef, org_skinDef, true, isUse)
      isShow = true
    end
  end
  return isShow
end

return ShopSkinDisplayCtrl
