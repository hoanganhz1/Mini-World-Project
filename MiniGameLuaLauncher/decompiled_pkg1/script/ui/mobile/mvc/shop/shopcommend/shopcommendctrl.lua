local ShopCommendCtrl = Class("ShopCommendCtrl", ClassList.UIBaseCtrl)

function ShopCommendCtrl:Create(param)
  return ClassList.ShopCommendCtrl.new(param)
end

function ShopCommendCtrl:Init(param)
  self.define.selectActorView = {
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
    actorScale1 = 1.6,
    actorScale2 = 1.4,
    actorId = 3000,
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
  self.define.actorView = {
    cameraWidthFov1 = 30,
    cameraLookAt1 = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition1 = {
      0,
      0,
      -320
    },
    actorScale1 = 1.9,
    cameraWidthFov2 = 30,
    cameraLookAt2 = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition2 = {
      0,
      -10,
      -320
    },
    actorScale2 = 1.7,
    actorScale3 = 1.6
  }
  self.define.skinType = {
    none = 0,
    skin = 1,
    customSkin = 2,
    horse = 3
  }
  self.define.costIndex = 2
  self.define.costType = {
    none = 0,
    prop_exCoin = 1,
    coin = 2,
    prop = 3,
    bean = 4,
    prop_exBean = 5
  }
  self.define.skinTag = {
    [1] = {
      pic = "label_shop_time",
      nameId = 3156
    },
    [2] = {
      pic = "label_shop_hot",
      nameId = 9003
    },
    [3] = {
      pic = "label_shop_sale",
      nameId = 950
    },
    [4] = {
      pic = "label_shop_hot",
      nameId = 20299
    }
  }
  self.define.skinPartTypeNum = 9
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
  self.define.aGroupSkinCount = 4
  self.define.rollingPicInterval = 5
  self.define.rollingPicTime = 2592000
  self.define.rollingPicSeq = 0
  self.define.checkTryOnInterval = 0.1
  self.define.checkTryOnTime = 2592000
  self.noviceWelfareExpire = false
end

function ShopCommendCtrl:Start()
  self.view.root:setUpdateTime(1)
  self:StartPicRolling()
  self:StartCheckActorTryOn()
  self:SetActorViewSize()
end

function ShopCommendCtrl:SetActorViewSize()
  if SdkManager:isCollapsableDevice() then
    local screenWidth = GetScreenWidth()
    local screenHeight = GetScreenHeight()
    local actorView = self.view:GetChild("ActorPanelView", self.view.area1)
    if 2.5 < screenWidth / screenHeight then
      self.define.selectActorView.actorPosition = {
        0,
        0,
        -320
      }
      actorView:SetSize(444, 455)
    else
      actorView:SetSize(444, 500)
      self.define.selectActorView.actorPosition = {
        0,
        -10,
        -320
      }
    end
    self.view:InitSelectActor()
  end
end

function ShopCommendCtrl:Refresh()
  self.view:InitSelectActor()
  self:SelectPic(1)
  self:SelectGroupSkins(1)
  self:SelectSkin(1, nil, true)
  self:ReportExhibitionViewEvent()
  if IsShowLoadLoopFrame2 then
    ShowLoadLoopFrame2(false, "LobbyFrame")
  end
end

function ShopCommendCtrl:Reset()
  self.noviceWelfareExpire = false
end

function ShopCommendCtrl:ClearCache()
  self.model:SetCurGroupIndex(0)
  self.model:SetCurSeatIndex(0)
  self.model:SetCurPicIndex(0)
  self.view:ClearLoaded()
  local footPrint = UIActorBodyManager:getPointBody(2, false)
  footPrint:stopEffectParticle(true)
end

function ShopCommendCtrl:Show()
  local curGroupIndex = self.model:GetCurGroupIndex()
  if curGroupIndex == nil then
    curGroupIndex = 1
  end
  self:SelectGroupSkins(curGroupIndex, true)
  local curSeatIndex = self.model:GetCurSeatIndex()
  if curSeatIndex == nil then
    curSeatIndex = 1
  end
  self:SelectSkin(curSeatIndex, true)
end

function ShopCommendCtrl:Hide()
  self.view:DetachAllActor()
end

function ShopCommendCtrl:BuyBtnClicked()
  local allGroupSkins = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")
  local curGroupIndex = self.model:GetCurGroupIndex()
  local curSeatIndex = self.model:GetCurSeatIndex()
  local itemSkin = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")[curGroupIndex].skins[curSeatIndex]
  local isChangeSkin = GetInst("ShopDataManager"):GetPreSkinOrgSkin(itemSkin.id)
  if isChangeSkin then
    local skinTime = AccountManager:getAccountData():getSkinTime(isChangeSkin)
    if skinTime == 0 then
      GetInst("UIManager"):Open("ShopSkinDisplay", {
        skinId = itemSkin.id,
        tabType = 1
      })
    else
      GetInst("UIManager"):GetCtrl("Shop"):BuySkin(4, itemSkin.id, 2, {tabType = 1, uploadType = 1})
    end
  else
    local discount = 0
    if MiniLobby_FindLimitSkinDiscount then
      discount = MiniLobby_FindLimitSkinDiscount(itemSkin.id)
    end
    if discount ~= 0 then
      self:LimitDisCountBuySkin(discount, itemSkin.id)
    else
      local shopCtrl = self.model:GetIncomingParam().shopCtrl
      shopCtrl:BuySkin(itemSkin.type, itemSkin.id, shopCtrl.define.buySkinType.forever, {
        tabType = 1,
        uploadType = 1,
        groupIndex = curGroupIndex,
        seatIndex = curSeatIndex
      })
    end
  end
end

function ShopCommendCtrl:DetailBtnClicked()
  local allGroupSkins = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")
  local curGroupIndex = self.model:GetCurGroupIndex()
  local curSeatIndex = self.model:GetCurSeatIndex()
  local itemSkin = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")[curGroupIndex].skins[curSeatIndex]
  if itemSkin.action then
    global_jump_ui(itemSkin.action)
  elseif itemSkin.type == self.define.skinType.skin then
    print("\232\183\179\232\189\172\231\154\174\232\130\164\233\161\181")
    GetInst("UIManager"):Open("ShopSkinDisplay", {
      skinId = itemSkin.id,
      tabType = 1
    })
  elseif itemSkin.type == self.define.skinType.customSkin then
    print("\232\183\179\232\189\172\229\174\154\229\136\182\231\154\174\232\130\164\233\161\181")
    ShopJumpTabView(3, 0)
    GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):JumpHistoryPartType(itemSkin.id)
  end
  standReportEvent("22", "SHOP_RECOMMEND", "ExhibitionDetail", "click", {
    standby1 = self:GetItemSkinIDStr(itemSkin)
  })
end

function ShopCommendCtrl:RotateBtnMouseDown()
  self.rotateAngle = self.view:GetSelectActorView():getRotateAngle()
  self.view:onExhibitionAreaClickEventReport()
end

function ShopCommendCtrl:RotateBtnMouseMove()
  local actorView = self.view:GetSelectActorView()
  local actorViewDef = self.define.selectActorView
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

function ShopCommendCtrl:StartPicRolling()
  local function changePic()
    if GetInst("UIManager"):GetCtrl("ShopCommend", "uiCtrlOpenList") then
      self:TurnRightPic()
    end
  end
  
  threadpool:delay(self.define.rollingPicInterval + 2, function()
    self.define.rollingPicSeq = threadpool:timer(self.define.rollingPicTime, self.define.rollingPicInterval, changePic, nil)
  end)
end

function ShopCommendCtrl:PicLeftBtnClicked()
  local allRollingSkins = GetInst("ShopConfig"):GetCfgByKey("rollingCommendSkins")
  local curPicIndex = self.model:GetCurPicIndex()
  local selectPicIndex = curPicIndex - 1
  if selectPicIndex < 1 then
    selectPicIndex = #allRollingSkins
  end
  self:SelectPic(selectPicIndex)
  self:ResetTime()
  standReportEvent("22", "SHOP_RECOMMEND", "CarouselLeftButton", "click")
end

function ShopCommendCtrl:PicRightBtnClicked()
  self:TurnRightPic()
  self:ResetTime()
  standReportEvent("22", "SHOP_RECOMMEND", "CarouselRightButton", "click")
end

function ShopCommendCtrl:TurnRightPic()
  local allRollingSkins = GetInst("ShopConfig"):GetCfgByKey("rollingCommendSkins")
  local curPicIndex = self.model:GetCurPicIndex()
  local selectPicIndex = curPicIndex + 1
  if selectPicIndex > #allRollingSkins then
    selectPicIndex = 1
  end
  self:SelectPic(selectPicIndex)
end

function ShopCommendCtrl:ResetTime()
  if self.define.rollingPicSeq > 0 and threadpool.reset then
    threadpool:reset(self.define.rollingPicSeq)
  end
end

function ShopCommendCtrl:PicClicked()
  local allRollingSkins = GetInst("ShopConfig"):GetCfgByKey("rollingCommendSkins")
  local curPicIndex = self.model:GetCurPicIndex()
  local rollingSkin = allRollingSkins[curPicIndex]
  if rollingSkin.action then
    global_jump_ui(rollingSkin.action, rollingSkin.action_url)
  elseif rollingSkin.type == self.define.skinType.skin then
    print("\232\183\179\232\189\172\231\154\174\232\130\164\233\161\181")
    GetInst("UIManager"):Open("ShopSkinDisplay", {
      skinId = rollingSkin.id,
      tabType = 1,
      groupIndex = curPicIndex
    })
  elseif rollingSkin.type == self.define.skinType.customSkin then
    print("\232\183\179\232\189\172\229\174\154\229\136\182\231\154\174\232\130\164\233\161\181")
    ShopJumpTabView(3, 0)
    GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):JumpHistoryPartType(rollingSkin.id)
  end
  statisticsInGameToStr(42011, -1, get_userset_lang(), curPicIndex)
  local picId, picUrl = GetInst("ShopConfig"):GetRollingPicIdByIndex(curPicIndex)
  standReportEvent("22", "SHOP_RECOMMEND", "Carousel", "click", {standby1 = picId})
end

function ShopCommendCtrl:SelectPic(picIndex)
  self.model:SetCurPicIndex(picIndex)
  self.view:SetPic(picIndex)
  statisticsInGameToStr(42010, -1, get_userset_lang(), picIndex)
end

function ShopCommendCtrl:GroupLeftBtnClicked()
  local allGroupSkins = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")
  local curGroupIndex = self.model:GetCurGroupIndex()
  local selectGroupIndex = curGroupIndex - 1
  if selectGroupIndex < 1 then
    selectGroupIndex = #allGroupSkins
  end
  self:SelectGroupSkins(selectGroupIndex)
  self:SelectSkinByGroupChange()
  standReportEvent("22", "SHOP_RECOMMEND", "SeriesDressLeftButton", "click")
end

function ShopCommendCtrl:GroupRightBtnClicked()
  standReportEvent("22", "SHOP_RECOMMEND", "SeriesDressRightButton", "click")
  local allGroupSkins = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")
  local curGroupIndex = self.model:GetCurGroupIndex()
  local selectGroupIndex = curGroupIndex + 1
  if selectGroupIndex > #allGroupSkins then
    selectGroupIndex = 1
  end
  self:SelectGroupSkins(selectGroupIndex)
  self:SelectSkinByGroupChange()
end

function ShopCommendCtrl:SelectGroupSkins(groupIndex, notCheck)
  local curGroupIndex = self.model:GetCurGroupIndex()
  if groupIndex ~= curGroupIndex or notCheck then
    self.model:SetCurGroupIndex(groupIndex)
    self.view:SetCurGroupIndex(groupIndex)
    local groupSkins = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")[groupIndex]
    self.view:ShowGroupSkins(groupSkins, groupIndex)
  end
end

function ShopCommendCtrl:PriceBtnClicked()
  local seatIndex = this:GetParentFrame():GetClientID()
  self:SelectSkin(seatIndex)
  self:BuyBtnClicked()
  local curGroupIndex = self.model:GetCurGroupIndex()
  local curSeatIndex = self.model:GetCurSeatIndex()
  local itemSkin = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")[curGroupIndex].skins[curSeatIndex]
  local standby3 = 1
  local isChangeSkin = GetInst("ShopDataManager"):GetPreSkinOrgSkin(itemSkin.id)
  if isChangeSkin then
    local skinTime = AccountManager:getAccountData():getSkinTime(isChangeSkin)
    if skinTime == 0 then
      standby3 = 0
    end
  end
  local eventTb = {
    slot = tostring(curSeatIndex),
    standby1 = self:GetItemSkinIDStr(itemSkin),
    standby2 = curGroupIndex,
    standby3 = standby3
  }
  standReportEvent("22", "SHOP_RECOMMEND", "SeriesDressPurchase", "click", eventTb)
end

function ShopCommendCtrl:IconBtnClicked()
  local seatIndex = this:GetParentFrame():GetClientID()
  self:SelectSkin(seatIndex)
end

function ShopCommendCtrl:SelectSkin(seatIndex, notCheck, notClick)
  local curSeatIndex = self.model:GetCurSeatIndex()
  local groupIndex = self.model:GetCurGroupIndex()
  local itemSkin
  local commendSkins = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")
  if commendSkins and commendSkins[groupIndex] and commendSkins[groupIndex].skins then
    itemSkin = commendSkins[groupIndex].skins[seatIndex]
  end
  if (notCheck or not notCheck and seatIndex ~= curSeatIndex) and itemSkin then
    self.model:SetCurSeatIndex(seatIndex)
    self.view:SetCurSeatIndex(seatIndex)
    self.view:ShowSelectSkin(seatIndex)
    self.view:ShowSelectActor(itemSkin, groupIndex, seatIndex)
    self.isCheckTryOn = true
    statisticsInGameToStr(42016, -1, get_userset_lang(), groupIndex, seatIndex)
  end
  if not notClick and itemSkin and itemSkin.type == self.define.skinType.skin then
    local groupSkins = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")[groupIndex]
    local skinDef = RoleSkinCsv:get(itemSkin.id)
    standReportEvent("22", "SHOP_RECOMMEND", "SeriesDress", "click", {
      slot = tostring(curSeatIndex),
      standby1 = skinDef.ID,
      standby2 = groupSkins.title
    })
  end
end

function ShopCommendCtrl:SelectSkinByGroupChange()
  local seatIndex = 1
  self:SelectSkin(seatIndex, true)
end

function ShopCommendCtrl:RefreshForBuySkin()
  local curGroupIndex = self.model:GetCurGroupIndex()
  local curSeatIndex = self.model:GetCurSeatIndex()
  if curGroupIndex and curGroupIndex ~= 0 and curSeatIndex and curSeatIndex ~= 0 then
    for i = 1, self.define.aGroupSkinCount do
      local itemSkin = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")[curGroupIndex].skins[i]
      self.view:UpdateSelectSkin(itemSkin, curGroupIndex, i)
    end
    local itemSkin = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")[curGroupIndex].skins[curSeatIndex]
    self.view:UpdateSelectSkin(itemSkin, curGroupIndex, curSeatIndex, true)
  end
  GetInst("ShopConfig"):InitScreenSkinTags()
end

function ShopCommendCtrl:RefreshForUseSkin()
  local skinDisplayCtrl = GetInst("UIManager"):GetCtrl("ShopSkinDisplay", "uiCtrlOpenList")
  if skinDisplayCtrl then
    MiniLog("ShopSkinDisplay RefreshForUseSkin")
    GetInst("UIManager"):GetCtrl("ShopSkinDisplay"):RefreshForUseSkin()
  end
end

function ShopCommendCtrl:StartCheckActorTryOn()
  local function check()
    self:CheckSelectActorTryOn()
  end
  
  threadpool:delay(self.define.checkTryOnInterval, function()
    threadpool:timer(self.define.checkTryOnTime, self.define.checkTryOnInterval, check, nil)
  end)
end

function ShopCommendCtrl:CheckSelectActorTryOn()
  if self.isCheckTryOn then
    local curGroupIndex = self.model:GetCurGroupIndex()
    local curSeatIndex = self.model:GetCurSeatIndex()
    local itemSkin = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")[curGroupIndex].skins[curSeatIndex]
    if itemSkin.type == self.define.skinType.customSkin then
      local isAllExist = true
      for i = 1, #itemSkin.id do
        local aId = itemSkin.id[i]
        if not GetInst("ShopService"):GetLocalPartIsExist(aId) then
          isAllExist = false
          break
        end
      end
      if isAllExist then
        self.isCheckTryOn = false
        self.view:ShowSelectActorPart(itemSkin, curGroupIndex, curSeatIndex)
      end
    else
      local footPrint = UIActorBodyManager:getPointBody(2, false)
      footPrint:stopEffectParticle(true)
    end
  end
end

function ShopCommendCtrl:LimitDisCountBuySkin(discount, skinId)
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  if skinTime == 0 then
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
  else
    ShowGameTipsWithoutFilter(GetS(3119), 3)
  end
end

function ShopCommendCtrl:MiniCoinBuySkin(btnName, skinId)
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

function ShopCommendCtrl:OnUpdate()
  self:CheckNoviceWelfareIsExpire()
end

function ShopCommendCtrl:CheckNoviceWelfareIsExpire()
  if not self.noviceWelfareExpire and ns_shop_config2 and ns_shop_config2.newplay_welfare then
    local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
    local now = getServerTime()
    local start_time = 0
    local end_time = 0
    local cDateCurrectTime = 0
    if check_apiid_ver_conditions(ns_shop_config2.newplay_welfare) and MiniLobby_CheckNoviceWelfare_NewAppIDs() then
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
        self.noviceWelfareExpire = true
        local curSeatIndex = self.model:GetCurSeatIndex()
        local curGroupIndex = self.model:GetCurGroupIndex()
        if curGroupIndex ~= 0 and curSeatIndex ~= 0 then
          local itemSkin = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")[curGroupIndex].skins[curSeatIndex]
          self.view:SetSelectSkinCost(itemSkin, curGroupIndex, curSeatIndex)
          local groupSkins = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")[curGroupIndex]
          self.view:ShowGroupSkins(groupSkins, curGroupIndex)
        end
        if getglobal("StoreMsgboxFrame"):IsShown() then
          getglobal("StoreMsgboxFrame"):Hide()
        end
      end
    end
  end
end

function ShopCommendCtrl:ReportExhibitionViewEvent()
  standReportEvent("22", "SHOP_RECOMMEND", "-", "view")
  standReportEvent("22", "SHOP_RECOMMEND", "CarouselLeftButton", "view")
  standReportEvent("22", "SHOP_RECOMMEND", "CarouselRightButton", "view")
  standReportEvent("22", "SHOP_RECOMMEND", "SeriesDressLeftButton", "view")
  standReportEvent("22", "SHOP_RECOMMEND", "SeriesDressRightButton", "view")
  local curGroupIndex = self.model:GetCurGroupIndex()
  local curSeatIndex = self.model:GetCurSeatIndex()
  local itemSkin = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")[curGroupIndex].skins[curSeatIndex]
  local strIDs = self:GetItemSkinIDStr(itemSkin)
  local standby3 = 1
  local isChangeSkin = GetInst("ShopDataManager"):GetPreSkinOrgSkin(itemSkin.id)
  if isChangeSkin then
    local skinTime = AccountManager:getAccountData():getSkinTime(isChangeSkin)
    if skinTime == 0 then
      standby3 = 0
    end
  end
  local eventTb = {
    slot = tostring(curSeatIndex),
    standby1 = strIDs,
    standby2 = curGroupIndex,
    standby3 = standby3
  }
  standReportEvent("22", "SHOP_RECOMMEND", "SeriesDressPurchase", "view", eventTb)
  standReportEvent("22", "SHOP_RECOMMEND", "ExhibitionArea", "view", {standby1 = strIDs})
  standReportEvent("22", "SHOP_RECOMMEND", "ExhibitionDetail", "view", {standby1 = strIDs})
  standReportEvent("22", "SHOP_RECOMMEND", "ExhibitionPurchase", "view", {standby1 = strIDs})
end

function ShopCommendCtrl:ExhibitionAreaBuyBtnClicked()
  self:BuyBtnClicked()
  local curGroupIndex = self.model:GetCurGroupIndex()
  local curSeatIndex = self.model:GetCurSeatIndex()
  local itemSkin = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")[curGroupIndex].skins[curSeatIndex]
  if not itemSkin then
    return
  end
  standReportEvent("22", "SHOP_RECOMMEND", "ExhibitionPurchase", "click", {
    standby1 = self:GetItemSkinIDStr(itemSkin)
  })
end

function ShopCommendCtrl:GetItemSkinIDStr(itemSkin)
  local strIDs = ""
  if type(itemSkin.id) == "table" then
    strIDs = CommonArrToString(itemSkin.id)
  else
    strIDs = strIDs .. itemSkin.id
  end
  return strIDs
end
