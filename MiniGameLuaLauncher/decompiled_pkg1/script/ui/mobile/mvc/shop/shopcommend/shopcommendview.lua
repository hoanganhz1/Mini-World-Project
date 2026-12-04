local ShopCommendView = Class("ShopCommendView", ClassList.UIBaseView)

function ShopCommendView:Create(param)
  return ClassList.ShopCommendView.new(param)
end

function ShopCommendView:Init()
  self.area1 = getglobal("ShopCommendArea1")
  self.area2 = getglobal("ShopCommendArea2")
  self.area3 = getglobal("ShopCommendArea3")
  self.curGroupIndex = 0
  self.curSeatIndex = 0
  self.curActorIds = {}
  self.costTable = {}
  self.actors = {}
  if SdkManager:isCollapsableDevice() then
    self.area3:SetPoint("bottomright", "ShopCommendBg", "bottomright", -13, -25)
  end
end

function ShopCommendView:SetCurGroupIndex(groupIndex)
  self.curGroupIndex = groupIndex
end

function ShopCommendView:SetCurSeatIndex(seatIndex)
  self.curSeatIndex = seatIndex
end

function ShopCommendView:GetCurActorIsLoaded(actorId)
  return self.curActorIds[actorId]
end

function ShopCommendView:SetCurActorIsLoaded(actorId)
end

function ShopCommendView:ClearLoaded()
  self.curActorIds = {}
end

function ShopCommendView:SetCostTable(groupIndex, seatIndex, costType, cost, costId)
  if not self.costTable[groupIndex] then
    self.costTable[groupIndex] = {}
  end
  self.costTable[groupIndex][seatIndex] = {
    costType = costType,
    cost = cost,
    costId = costId
  }
end

function ShopCommendView:GetCostTable(groupIndex, seatIndex)
  return self.costTable[groupIndex][seatIndex]
end

function ShopCommendView:DetachAllActor()
  for k, v in pairs(self.actors) do
    if v and v.actor and v.actorView and v.actorType and v.actorId then
      v.actorView:detachActorBody()
    end
  end
  local actorView = self:GetChild("ActorPanelView", self.area1)
  self:DetachView(actorView)
  self.avatarActor = nil
end

function ShopCommendView:AttachAllActor()
  for k, v in pairs(self.actors) do
    if v and v.actor and v.actorView and v.actorType and v.actorId then
      local actor
      if v.actorType == self.define.skinType.skin then
        actor = UIActorBodyManager:getSkinBody(v.actorId, false)
      elseif v.actorType == self.define.skinType.customSkin then
        actor = UIActorBodyManager:getAvatarBody(v.actorId, false)
      else
        local skinDef = RoleSkinCsv:get(v.actorId)
        if skinDef and skinDef.ChangeContact and skinDef.ChangeContact[0] then
          actor = UIActorBodyManager:getHorseBody(skinDef.ChangeContact[0], false)
          actor:setScale(self.define.actorView.actorScale3)
        end
      end
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        v.actorView:attachActorBody(actor, 0, false)
      else
        actor:attachUIModelView(v.actorView, 0, false)
      end
    end
  end
end

function ShopCommendView:ShowGroupSkins(groupSkins, curGroupIndex)
  local title = groupSkins.title
  self:GetChild("Title", self.area3):SetText(title)
  for i = 1, #groupSkins.skins do
    local itemUI = self:GetChild("Item" .. i, self.area3)
    local skinCfg = groupSkins.skins[i]
    if skinCfg.type == self.define.skinType.skin then
      local skinDef = self:GetSkinDef(skinCfg.id)
      self:SetSkinCost(itemUI, skinDef, curGroupIndex, i)
      self:SetSkinTag(itemUI, skinCfg, skinDef.ID)
      self:SetSkinActor(itemUI, skinDef)
      standReportEvent("22", "SHOP_RECOMMEND", "SeriesDress", "view", {
        slot = tostring(i),
        standby1 = skinDef.ID,
        standby2 = title
      })
    elseif skinCfg.type == self.define.skinType.customSkin then
      local customSkinDef = self:GetCustomSkinDef(skinCfg.id)
      self:SetCustomSkinCost(itemUI, customSkinDef, curGroupIndex, i)
      self:SetCustomSkinTag(itemUI, skinCfg)
      self:SetCustomSkinActor(itemUI, customSkinDef, i, curGroupIndex)
    end
    statisticsInGameToStr(42015, -1, get_userset_lang(), curGroupIndex, i)
  end
end

function ShopCommendView:GetSkinDef(id)
  return RoleSkinCsv:get(id)
end

function ShopCommendView:GetCustomSkinDef(id)
  return GetInst("ShopDataManager"):GetSkinPartDefById(id)
end

function ShopCommendView:SetSkinCost(itemUI, skinDef, groupIndex, seatIndex)
  if skinDef then
    local ownedBg = self:GetChild("OwnedBg", itemUI)
    local owned = self:GetChild("Owned", itemUI)
    local priceBg = self:GetChild("PriceBg", itemUI)
    local priceIcon = self:GetChild("PriceIcon", itemUI)
    local price = self:GetChild("Price", itemUI)
    local detailBg = self:GetChild("DetailBg", itemUI)
    local detail = self:GetChild("Detail", itemUI)
    local costTypeDef = self.define.costType
    local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
    if skinTime == 0 then
      local isShowBuyBtn = true
      local isChangeSkin = GetInst("ShopDataManager"):GetPreSkinOrgSkin(skinDef.ID)
      if isChangeSkin then
        skinTime = AccountManager:getAccountData():getSkinTime(isChangeSkin)
        isShowBuyBtn = skinTime ~= 0
      end
      if isShowBuyBtn then
        ownedBg:Hide()
        owned:Hide()
        priceBg:Show()
        priceIcon:Show()
        price:Show()
        detailBg:Hide()
        detail:Hide()
      else
        ownedBg:Hide()
        owned:Hide()
        priceBg:Hide()
        priceIcon:Hide()
        price:Hide()
        detailBg:Show()
        detail:Show()
      end
      local costType = skinDef.MoneyType[self.define.costIndex]
      local costId = skinDef.ItemID[self.define.costIndex]
      local cost = skinDef.Price[self.define.costIndex]
      if costType == costTypeDef.prop_exCoin or costType == costTypeDef.prop or costType == costTypeDef.prop_exBean then
        SetItemIcon(priceIcon, costId)
      elseif costType == costTypeDef.coin then
        priceIcon:SetTexUV("icon_coin")
      elseif costType == costTypeDef.bean then
        priceIcon:SetTexUV("icon_minidou")
      end
      price:SetText(cost)
      self:SetCostTable(groupIndex, seatIndex, costType, cost, costId)
      local OriginalPrice = self:GetChild("Cost", itemUI)
      local OriginalPriceLine = self:GetChild("Line", itemUI)
      local discount = 0
      if MiniLobby_FindLimitSkinDiscount then
        discount = MiniLobby_FindLimitSkinDiscount(skinDef.ID)
      end
      if discount ~= 0 and costType == costTypeDef.coin then
        price:SetText(discount)
        OriginalPrice:SetText(cost)
        OriginalPrice:SetBlendAlpha(0.3)
        OriginalPriceLine:SetBlendAlpha(0.3)
        OriginalPrice:Show()
        OriginalPriceLine:Show()
        local buybtn = self:GetChild("PriceBtn", itemUI)
        price:SetPoint("center", buybtn:GetName(), "center", 0, 0)
      else
        OriginalPrice:Hide()
        OriginalPriceLine:Hide()
        local buybtn = self:GetChild("PriceBtn", itemUI)
        price:SetPoint("center", buybtn:GetName(), "center", 0, 0)
      end
    else
      ownedBg:Show()
      owned:Show()
      priceBg:Hide()
      priceIcon:Hide()
      price:Hide()
      detailBg:Hide()
      detail:Hide()
      local OriginalPrice = self:GetChild("Cost", itemUI)
      local OriginalPriceLine = self:GetChild("Line", itemUI)
      OriginalPrice:Hide()
      OriginalPriceLine:Hide()
      self:SetCostTable(groupIndex, seatIndex, costTypeDef.none, 0, 0)
    end
  end
end

function ShopCommendView:SetCustomSkinCost(itemUI, customSkinDef, groupIndex, seatIndex)
  if customSkinDef then
    local ownedBg = self:GetChild("OwnedBg", itemUI)
    local owned = self:GetChild("Owned", itemUI)
    local priceBg = self:GetChild("PriceBg", itemUI)
    local priceIcon = self:GetChild("PriceIcon", itemUI)
    local price = self:GetChild("Price", itemUI)
    local costBean = 0
    local costCoin = 0
    local ownedNum = 0
    for i = 1, #customSkinDef do
      if customSkinDef[i].ownedTime == -1 then
        ownedNum = ownedNum + 1
      elseif customSkinDef[i].CostType == self.define.costType.bean then
        costBean = costBean + customSkinDef[i].Num
      elseif customSkinDef[i].CostType == self.define.costType.coin then
        costCoin = costCoin + customSkinDef[i].Num
      end
    end
    if ownedNum ~= #customSkinDef then
      ownedBg:Hide()
      owned:Hide()
      priceBg:Show()
      priceIcon:Show()
      price:Show()
      if costCoin ~= 0 then
        priceIcon:SetTexUV("icon_coin")
        price:SetText(costCoin)
        self:SetCostTable(groupIndex, seatIndex, self.define.costType.coin, costCoin)
      elseif costBean ~= 0 then
        priceIcon:SetTexUV("icon_minidou")
        price:SetText(costBean)
        self:SetCostTable(groupIndex, seatIndex, self.define.costType.bean, costBean)
      end
      price:SetTextColor(55, 54, 51)
      local OriginalPrice = self:GetChild("Cost", itemUI)
      local OriginalPriceLine = self:GetChild("Line", itemUI)
      OriginalPrice:Hide()
      OriginalPriceLine:Hide()
      local buybtn = self:GetChild("PriceBtn", itemUI)
      price:SetPoint("center", buybtn:GetName(), "center", 0, 0)
    else
      ownedBg:Show()
      owned:Show()
      priceBg:Hide()
      priceIcon:Hide()
      price:Hide()
      price:SetTextColor(51, 55, 55)
      local OriginalPrice = self:GetChild("Cost", itemUI)
      local OriginalPriceLine = self:GetChild("Line", itemUI)
      OriginalPrice:Hide()
      OriginalPriceLine:Hide()
      self:SetCostTable(groupIndex, seatIndex, self.define.costType.none, 0)
    end
  end
end

function ShopCommendView:SetSkinTag(itemUI, skinCfg, skinID)
  if skinCfg then
    local tag = self:GetChild("Tag", itemUI)
    local tagBg = self:GetChild("Bg", tag)
    local tagName = self:GetChild("Name", tag)
    local limitTag = self:GetChild("LimitTag", itemUI)
    local limitName = self:GetChild("Name", limitTag)
    local discount = 0
    local days = 0
    local startTime = 0
    if MiniLobby_FindLimitSkinDiscount and skinID then
      discount, days, startTime = MiniLobby_FindLimitSkinDiscount(skinID)
    end
    if discount ~= 0 then
      limitTag:Show()
      self:ShowLimitDiscountDays(limitName, days, startTime)
      tag:Hide()
    else
      limitTag:Hide()
      if skinCfg.tag and skinCfg.tag ~= 0 then
        tag:Show()
        tagBg:SetTexUV(GetInst("ShopConfig").define.skinTagType[skinCfg.tag].pic)
        tagName:SetText(GetS(GetInst("ShopConfig").define.skinTagType[skinCfg.tag].nameId))
      else
        tag:Hide()
      end
    end
  end
end

function ShopCommendView:SetCustomSkinTag(itemUI, skinCfg)
  self:SetSkinTag(itemUI, skinCfg)
end

function ShopCommendView:SetSkinActor(itemUI, skinDef)
  if skinDef then
    local actorView = self:GetChild("View", itemUI)
    self:SetActorView(actorView, self.define.skinType.skin)
    local actor
    local type = self.define.skinType.skin
    if skinDef.ID == 74 or skinDef.ID == 75 or skinDef.ID == 76 then
      local skinDef = RoleSkinCsv:get(skinDef.ID)
      if skinDef and skinDef.ChangeContact and skinDef.ChangeContact[0] then
        actor = UIActorBodyManager:getHorseBody(skinDef.ChangeContact[0], false)
        actor:setScale(self.define.actorView.actorScale3)
      end
      type = self.define.skinType.horse
    else
      actor = UIActorBodyManager:getSkinBody(skinDef.ID, false)
      if skinDef.ID == 90 or skinDef.ID == 96 then
        actor:setScale(1.5)
      else
        actor:setScale(self.define.actorView.actorScale1)
      end
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(actor, 0, false)
    else
      actor:attachUIModelView(actorView, 0, false)
    end
    self.actors[actorView:GetName()] = {
      actor = actor,
      actorView = actorView,
      actorType = type,
      actorId = skinDef.ID
    }
  end
end

function ShopCommendView:SetCustomSkinActor(itemUI, customSkinDef, index, curGroupIndex)
  if customSkinDef then
    local actorView = self:GetChild("View", itemUI)
    self:SetActorView(actorView, self.define.skinType.customSkin)
    local actorId = (curGroupIndex - 1) * self.define.aGroupSkinCount + index + self.define.selectActorView.actorId
    local actor = UIActorBodyManager:getAvatarBody(actorId, false)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(actor, 0, false)
    else
      actor:attachUIModelView(actorView, 0, false)
    end
    actor:setScale(self.define.actorView.actorScale2)
    self.actors[actorView:GetName()] = {
      actor = actor,
      actorView = actorView,
      actorType = self.define.skinType.customSkin,
      actorId = actorId
    }
    if not self:GetCurActorIsLoaded(actorId) then
      self:SetCurActorIsLoaded(actorId)
      local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
      local ids = {}
      for i = 1, #customSkinDef do
        local aId = customSkinDef[i].ModelID
        table.insert(ids, aId)
      end
      shopCtrl:UseSkin(2, {
        isAll = true,
        body = actor,
        isUse = false
      })
      shopCtrl:UseSkin(2, {
        id = ids,
        body = actor,
        isAsyn = true,
        asynInterval = 0.2,
        isUse = true
      })
    end
  end
end

function ShopCommendView:SetActorView(actorView, skinType)
  self:DetachView(actorView)
  local actorViewDef = self.define.actorView
  local cameraWidthFov, cameraLookAt, actorPosition
  if skinType == self.define.skinType.skin then
    cameraWidthFov = actorViewDef.cameraWidthFov1
    cameraLookAt = actorViewDef.cameraLookAt1
    actorPosition = actorViewDef.actorPosition1
  elseif skinType == self.define.skinType.customSkin then
    cameraWidthFov = actorViewDef.cameraWidthFov2
    cameraLookAt = actorViewDef.cameraLookAt2
    actorPosition = actorViewDef.actorPosition2
  end
  actorView:setCameraWidthFov(cameraWidthFov)
  actorView:setCameraLookAt(cameraLookAt[1], cameraLookAt[2], cameraLookAt[3], cameraLookAt[4], cameraLookAt[5], cameraLookAt[6])
  actorView:setActorPosition(actorPosition[1], actorPosition[2], actorPosition[3])
end

function ShopCommendView:DetachView(actorView)
  actorView:detachActorBody()
end

function ShopCommendView:ShowSelectSkin(seatIndex)
  for i = 1, self.define.aGroupSkinCount do
    local itemUI = self:GetChild("Item" .. i, self.area3)
    local selected = self:GetChild("Selected", itemUI)
    if i == seatIndex then
      selected:Show()
    else
      selected:Hide()
    end
  end
end

function ShopCommendView:UpdateSelectSkin(itemSkin, groupIndex, seatIndex, isCurrent)
  local area1BuyBtn = self:GetChild("BuyBtn", self.area1)
  local area3BuyItem = self:GetChild("Item" .. seatIndex, self.area3)
  
  local function showOwned(isOwned, isShowDetail)
    if isOwned then
      if isCurrent then
        area1BuyBtn:Disable(false)
        self:GetChild("OwnedBg", area1BuyBtn):Show()
        self:GetChild("Owned", area1BuyBtn):Show()
        self:GetChild("Icon", area1BuyBtn):Hide()
        self:GetChild("Price", area1BuyBtn):Hide()
      end
      self:GetChild("DetailBg", area3BuyItem):Hide()
      self:GetChild("Detail", area3BuyItem):Hide()
      self:GetChild("OwnedBg", area3BuyItem):Show()
      self:GetChild("Owned", area3BuyItem):Show()
      self:GetChild("PriceBg", area3BuyItem):Hide()
      self:GetChild("PriceIcon", area3BuyItem):Hide()
      self:GetChild("Price", area3BuyItem):Hide()
      area1BuyBtn:Show()
    else
      if isCurrent then
        area1BuyBtn:Enable()
        self:GetChild("OwnedBg", area1BuyBtn):Hide()
        self:GetChild("Owned", area1BuyBtn):Hide()
        if isShowDetail then
          self:GetChild("Icon", area1BuyBtn):Hide()
          self:GetChild("Price", area1BuyBtn):Hide()
          area1BuyBtn:Hide()
        else
          self:GetChild("Icon", area1BuyBtn):Show()
          self:GetChild("Price", area1BuyBtn):Show()
          area1BuyBtn:Show()
        end
      end
      self:GetChild("OwnedBg", area3BuyItem):Hide()
      self:GetChild("Owned", area3BuyItem):Hide()
      if isShowDetail then
        self:GetChild("DetailBg", area3BuyItem):Show()
        self:GetChild("Detail", area3BuyItem):Show()
        self:GetChild("Price", area3BuyItem):Hide()
        self:GetChild("PriceIcon", area3BuyItem):Hide()
        self:GetChild("PriceBg", area3BuyItem):Hide()
      else
        self:GetChild("DetailBg", area3BuyItem):Hide()
        self:GetChild("Detail", area3BuyItem):Hide()
        self:GetChild("Price", area3BuyItem):Show()
        self:GetChild("PriceIcon", area3BuyItem):Show()
        self:GetChild("PriceBg", area3BuyItem):Show()
      end
    end
  end
  
  if itemSkin.type == self.define.skinType.skin then
    local skinTime = AccountManager:getAccountData():getSkinTime(itemSkin.id)
    local isChangeSkin = GetInst("ShopDataManager"):GetPreSkinOrgSkin(itemSkin.id)
    if isChangeSkin then
      local preSkinTime = AccountManager:getAccountData():getSkinTime(isChangeSkin)
      showOwned(skinTime ~= 0, preSkinTime == 0)
    else
      showOwned(skinTime ~= 0)
    end
  elseif itemSkin.type == self.define.skinType.customSkin then
    local ownedNum = 0
    local customSkinDef = self:GetCustomSkinDef(itemSkin.id)
    for i = 1, #customSkinDef do
      if customSkinDef[i].ownedTime == -1 then
        ownedNum = ownedNum + 1
      end
    end
    if ownedNum ~= #customSkinDef then
      showOwned(false)
    else
      showOwned(true)
    end
  end
end

function ShopCommendView:InitSelectActor()
  if self.avatarActor then
    return
  end
  local actorView = self:GetChild("ActorPanelView", self.area1)
  local actorViewDef = self.define.selectActorView
  self.normalActor = nil
  self.avatarActor = UIActorBodyManager:getAvatarBody(self.define.selectActorView.actorId, false)
  actorView:attachActorBody(self.avatarActor, 0, false)
  self.avatarActor:setBodyType(actorViewDef.actorBodyType)
  self.avatarActor:setScale(actorViewDef.actorScale2)
  self.avatarActor:addAnimModel(actorViewDef.actorAnimType)
  self.avatarActor:playAnimBySeqId(actorViewDef.actorAnimId)
  self.avatarActor:addAvatarPartModel(actorViewDef.actorDefaultSkin[1].partId, actorViewDef.actorDefaultSkin[1].partType)
  self.avatarActor:addAvatarPartModel(actorViewDef.actorDefaultSkin[2].partId, actorViewDef.actorDefaultSkin[2].partType)
  self.avatarActor:addAvatarPartModel(actorViewDef.actorDefaultSkin[3].partId, actorViewDef.actorDefaultSkin[3].partType)
  actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
  actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
end

function ShopCommendView:ShowSelectActor(itemSkin, groupIndex, seatIndex)
  local actorView = self:GetChild("ActorPanelView", self.area1)
  local footPrint = UIActorBodyManager:getPointBody(2, false)
  footPrint:stopEffectParticle(true)
  local actorViewDef = self.define.selectActorView
  self:DetachView(actorView)
  if self.normalActor then
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.normalActor)
    self.normalActor = nil
  end
  if itemSkin.type == self.define.skinType.skin then
    if itemSkin.id == 74 or itemSkin.id == 75 or itemSkin.id == 76 then
      local skinDef = RoleSkinCsv:get(itemSkin.id)
      if skinDef and skinDef.ChangeContact and skinDef.ChangeContact[0] then
        self.normalActor = UIActorBodyManager:getHorseBodyWithoutCache(skinDef.ChangeContact[0])
        self.normalActor:setScale(actorViewDef.actorScale2)
      end
    else
      self.normalActor = UIActorBodyManager:getSkinBodyWithoutCache(itemSkin.id)
      if itemSkin.id == 90 or itemSkin.id == 96 then
        self.normalActor:setScale(1.3)
      else
        self.normalActor:setScale(actorViewDef.actorScale1)
      end
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(self.normalActor, 0, false)
    else
      self.normalActor:attachUIModelView(actorView, 0, false)
    end
  else
    local actor = UIActorBodyManager:getAvatarBody(actorViewDef.actorId, false)
    self.avatarActor = actor
    actorView:attachActorBody(actor, 0, false)
    self.avatarActor:setScale(actorViewDef.actorScale2)
  end
  self:SetSelectSkinCost(itemSkin, groupIndex, seatIndex)
end

function ShopCommendView:ShowSelectActorPart(itemSkin, groupIndex, seatIndex)
  if itemSkin.type == self.define.skinType.customSkin then
    local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
    local actorView = self:GetChild("ActorPanelView", self.area1)
    shopCtrl:UseSkin(2, {
      actorView = actorView,
      pointBodyId = 2,
      id = itemSkin.id,
      body = self.avatarActor,
      isAsyn = false,
      asynInterval = 0.15,
      isUse = true,
      handleId = groupIndex * 10 + seatIndex
    })
  end
end

function ShopCommendView:SetSelectSkinCost(itemSkin, groupIndex, seatIndex)
  local buyBtn = self:GetChild("BuyBtn", self.area1)
  local bgOwned = self:GetChild("OwnedBg", buyBtn)
  local owned = self:GetChild("Owned", buyBtn)
  local icon = self:GetChild("Icon", buyBtn)
  local price = self:GetChild("Price", buyBtn)
  local costTypeDef = self.define.costType
  local info = self:GetCostTable(groupIndex, seatIndex)
  if itemSkin.type == self.define.skinType.skin then
    local skinTime = AccountManager:getAccountData():getSkinTime(itemSkin.id)
    if skinTime ~= 0 then
      info.costType = costTypeDef.none
    end
  elseif itemSkin.type == self.define.skinType.customSkin then
    local ownedNum = 0
    local customSkinDef = self:GetCustomSkinDef(itemSkin.id)
    for i = 1, #customSkinDef do
      if customSkinDef[i].ownedTime == -1 then
        ownedNum = ownedNum + 1
      end
    end
    if ownedNum == #customSkinDef then
      info.costType = costTypeDef.none
    end
  end
  if info.costType == costTypeDef.none then
    buyBtn:Disable(false)
    bgOwned:Show()
    owned:Show()
    icon:Hide()
    price:Hide()
  elseif info.costType == costTypeDef.prop_exCoin or info.costType == costTypeDef.prop or info.costType == costTypeDef.prop_exBean then
    buyBtn:Enable()
    bgOwned:Hide()
    owned:Hide()
    icon:Show()
    price:Show()
    SetItemIcon(icon, info.costId)
    price:SetText(info.cost)
  elseif info.costType == costTypeDef.coin then
    buyBtn:Enable()
    bgOwned:Hide()
    owned:Hide()
    icon:Show()
    price:Show()
    icon:SetTexUV("icon_coin")
    price:SetText(info.cost)
  elseif info.costType == costTypeDef.bean then
    buyBtn:Enable()
    bgOwned:Hide()
    owned:Hide()
    icon:Show()
    price:Show()
    icon:SetTexUV("icon_minidou")
    price:SetText(info.cost)
  end
  local OriginalPrice = self:GetChild("Cost", buyBtn)
  local OriginalPriceLine = self:GetChild("Line", buyBtn)
  local discount = 0
  if MiniLobby_FindLimitSkinDiscount then
    discount = MiniLobby_FindLimitSkinDiscount(itemSkin.id)
  end
  if discount ~= 0 and info.costType == costTypeDef.coin and itemSkin.type == self.define.skinType.skin then
    price:SetText(discount)
    OriginalPrice:SetText(info.cost)
    OriginalPrice:SetBlendAlpha(0.3)
    OriginalPriceLine:SetBlendAlpha(0.3)
    OriginalPrice:Show()
    OriginalPriceLine:Show()
  else
    OriginalPrice:Hide()
    OriginalPriceLine:Hide()
  end
  price:SetPoint("center", "ShopCommendArea1BuyBtn", "center", 0, 0)
  local isChangeSkin = GetInst("ShopDataManager"):GetPreSkinOrgSkin(itemSkin.id)
  if isChangeSkin then
    local skinTime = AccountManager:getAccountData():getSkinTime(isChangeSkin)
    if skinTime == 0 then
      buyBtn:Hide()
    else
      buyBtn:Show()
    end
  else
    buyBtn:Show()
  end
end

function ShopCommendView:GetSelectActorView()
  return self:GetChild("ActorPanelView", self.area1)
end

function ShopCommendView:SetPic(picIndex)
  local def = GetInst("ShopService"):GetDef()
  local picId, picUrl = GetInst("ShopConfig"):GetRollingPicIdByIndex(picIndex)
  local picPath = string.format(def.rollingPicPath, picId .. "_" .. trimUrlFile(picUrl))
  local texName = check_http_image_jpg(picPath)
  local tex = self:GetChild("Tex", self.area2)
  tex:ReleaseTexture(texName)
  tex:SetTexture(texName)
  standReportEvent("22", "SHOP_RECOMMEND", "Carousel", "view", {standby1 = picId})
end

function ShopCommendView:ShowLimitDiscountDays(limitName, days, startTime)
  local HOUR24 = 86400
  local endTime = startTime + days * HOUR24
  local curTime = AccountManager:getSvrTime()
  local leftTime = endTime - curTime
  local day = math.floor(leftTime / HOUR24)
  limitName:SetText(GetS(21615, day))
end

function ShopCommendView:onExhibitionAreaClickEventReport()
  if not self.curSeatIndex or not self.curGroupIndex then
    return
  end
  local itemSkin = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")[self.curGroupIndex].skins[self.curSeatIndex]
  if not itemSkin then
    return
  end
  local strIDs = ""
  if type(itemSkin.id) == "table" then
    strIDs = CommonArrToString(itemSkin.id)
  else
    strIDs = strIDs .. itemSkin.id
  end
  standReportEvent("22", "SHOP_RECOMMEND", "ExhibitionArea", "click", {
    slot = tostring(self.curSeatIndex),
    standby1 = strIDs,
    standby2 = self.curGroupIndex
  })
end
