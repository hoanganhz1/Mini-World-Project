local MiniUIShopCommendView = Class("MiniUIShopCommendView", ClassList.UIBaseView)

function MiniUIShopCommendView:Create(param)
  return ClassList.MiniUIShopCommendView.new(param)
end

function MiniUIShopCommendView:Init(param)
  self.super:Init(param)
  self.curGroupIndex = 0
  self.curSeatIndex = 0
  self.curActorIds = {}
  self.costTable = {}
  self.actors = {}
  self.costTypePic = {
    minicoin = "ui://po0aytteoy17i",
    minibean = "ui://po0aytteoy17x"
  }
end

function MiniUIShopCommendView:SetPic(picIndex)
  local def = GetInst("ShopService"):GetDef()
  local picId, picUrl = GetInst("ShopConfig"):GetRollingPicIdByIndex(picIndex)
  local picPath = string.format(def.rollingPicPath, picId .. "_" .. trimUrlFile(picUrl))
  self.widgets.Tex:setIcon(picPath)
  standReportEvent("22", "SHOP_RECOMMEND", "Carousel", "view", {standby1 = picId})
end

function MiniUIShopCommendView:ShowSelectActorPart(itemSkin, groupIndex, seatIndex)
  if itemSkin.type == self.define.skinType.customSkin then
    local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
    shopCtrl:UseSkin(2, {
      actorView = self.widgets.Loader_SelectAvatar,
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

function MiniUIShopCommendView:InitSelectActor()
  if self.avatarActor then
    return
  end
  local actorView = self.widgets.Loader_SelectAvatar
  local actorViewDef = self.define.selectActorView
  self.avatarActor = UIActorBodyManager:getSkinBodyWithoutCache(1)
  local modelView = actorView:getOrInitModelView()
  modelView:attachActorBody(self.avatarActor, 0, false)
  self.avatarActor:setBodyType(actorViewDef.actorBodyType)
  self.avatarActor:setScale(actorViewDef.actorScale2)
  self.avatarActor:addAnimModel(actorViewDef.actorAnimType)
  self.avatarActor:playAnimBySeqId(actorViewDef.actorAnimId)
  self.avatarActor:addAvatarPartModel(actorViewDef.actorDefaultSkin[1].partId, actorViewDef.actorDefaultSkin[1].partType)
  self.avatarActor:addAvatarPartModel(actorViewDef.actorDefaultSkin[2].partId, actorViewDef.actorDefaultSkin[2].partType)
  self.avatarActor:addAvatarPartModel(actorViewDef.actorDefaultSkin[3].partId, actorViewDef.actorDefaultSkin[3].partType)
  modelView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  modelView:setCameraWidthFov(actorViewDef.cameraWidthFov)
  modelView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
end

function MiniUIShopCommendView:SetCurGroupIndex(groupIndex)
  self.curGroupIndex = groupIndex
end

function MiniUIShopCommendView:SetCurSeatIndex(seatIndex)
  self.curSeatIndex = seatIndex
end

function MiniUIShopCommendView:GetCurActorIsLoaded(actorId)
  return self.curActorIds[actorId]
end

function MiniUIShopCommendView:SetCurActorIsLoaded(actorId)
end

function MiniUIShopCommendView:ClearLoaded()
  self.curActorIds = {}
end

function MiniUIShopCommendView:GetSkinDef(id)
  return RoleSkinCsv:get(id)
end

function MiniUIShopCommendView:ShowGroupSkins(groupSkins, curGroupIndex)
  local title = groupSkins.title
  self.widgets.Title:setText(title)
  for i = 1, #groupSkins.skins do
    local itemUI = self.widgets.items[i]
    local skinCfg = groupSkins.skins[i]
    local isOwn = false
    local hasDef = false
    if skinCfg.type == self.define.skinType.skin then
      local skinDef = self:GetSkinDef(skinCfg.id)
      isOwn = self:SetSkinCost(itemUI, skinDef, curGroupIndex, i)
      hasDef = skinDef ~= nil
      self:SetSkinTag(itemUI, skinCfg, skinDef.ID)
      self:SetSkinActor(itemUI, skinDef)
      standReportEvent("22", "SHOP_RECOMMEND", "SeriesDress", "view", {
        slot = tostring(i),
        standby1 = skinDef.ID,
        standby2 = title
      })
    elseif skinCfg.type == self.define.skinType.customSkin then
      local customSkinDef = self:GetCustomSkinDef(skinCfg.id)
      isOwn = self:SetCustomSkinCost(itemUI, customSkinDef, curGroupIndex, i)
      hasDef = customSkinDef ~= nil
      self:SetCustomSkinTag(itemUI, skinCfg)
      self:SetCustomSkinActor(itemUI, customSkinDef, i, curGroupIndex)
    end
    statisticsInGameToStr(42015, -1, get_userset_lang(), curGroupIndex, i)
    if hasDef and not isOwn then
      self:SetJumpBtnShow(itemUI, skinCfg)
    end
  end
end

function MiniUIShopCommendView:SetSkinCost(itemUI, skinDef, groupIndex, seatIndex)
  if skinDef then
    local Btn_Owned = itemUI:getChild("Btn_Owned")
    local Btn_Detail = itemUI:getChild("Btn_Detail")
    local Btn_Buy = itemUI:getChild("Btn_Buy")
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
        Btn_Owned:setVisible(false)
        Btn_Buy:setVisible(true)
        Btn_Detail:setVisible(false)
      else
        Btn_Owned:setVisible(false)
        Btn_Buy:setVisible(false)
        Btn_Detail:setVisible(true)
      end
      local costType = skinDef.MoneyType[self.define.costIndex]
      local costId = skinDef.ItemID[self.define.costIndex]
      local cost = skinDef.Price[self.define.costIndex]
      local priceIcon = Btn_Buy:getChild("icon")
      local price = Btn_Buy:getChild("title")
      priceIcon:setVisible(true)
      if costType == costTypeDef.prop_exCoin or costType == costTypeDef.prop or costType == costTypeDef.prop_exBean then
        priceIcon:setTexture(MiniuiGetItemIconTexture(costId))
      elseif costType == costTypeDef.coin then
        priceIcon:setURL(self.costTypePic.minicoin)
      elseif costType == costTypeDef.bean then
        priceIcon:setURL(self.costTypePic.minibean)
      end
      price:setText(cost)
      self:SetCostTable(groupIndex, seatIndex, costType, cost, costId)
      local OriginalPrice = Btn_Buy:getChild("cost")
      local OriginalPriceLine = Btn_Buy:getChild("line")
      local discount = 0
      if MiniLobby_FindLimitSkinDiscount then
        discount = MiniLobby_FindLimitSkinDiscount(skinDef.ID)
      end
      if discount ~= 0 and costType == costTypeDef.coin then
        price:setText(discount)
        OriginalPrice:setText(cost)
        OriginalPrice:setVisible(true)
        OriginalPriceLine:setVisible(true)
      else
        OriginalPrice:setVisible(false)
        OriginalPriceLine:setVisible(false)
      end
    else
      Btn_Owned:setVisible(true)
      Btn_Detail:setVisible(false)
      Btn_Buy:setVisible(false)
      local OriginalPrice = Btn_Buy:getChild("cost")
      local OriginalPriceLine = Btn_Buy:getChild("line")
      OriginalPrice:setVisible(false)
      OriginalPriceLine:setVisible(false)
      self:SetCostTable(groupIndex, seatIndex, costTypeDef.none, 0, 0)
    end
    return skinTime ~= 0
  end
end

function MiniUIShopCommendView:SetCostTable(groupIndex, seatIndex, costType, cost, costId)
  if not self.costTable[groupIndex] then
    self.costTable[groupIndex] = {}
  end
  self.costTable[groupIndex][seatIndex] = {
    costType = costType,
    cost = cost,
    costId = costId
  }
end

function MiniUIShopCommendView:GetCostTable(groupIndex, seatIndex)
  return self.costTable[groupIndex][seatIndex]
end

function MiniUIShopCommendView:SetSkinTag(itemUI, skinCfg, skinID)
  if skinCfg then
    local tagBg = itemUI:getChild("Tag")
    local tagName = itemUI:getChild("TagName")
    local limitTag = itemUI:getChild("LimitTag")
    local limitName = itemUI:getChild("LimitTagName")
    local discount = 0
    local days = 0
    local startTime = 0
    if MiniLobby_FindLimitSkinDiscount and skinID then
      discount, days, startTime = MiniLobby_FindLimitSkinDiscount(skinID)
    end
    if discount ~= 0 then
      limitTag:setVisible(true)
      self:ShowLimitDiscountDays(limitName, days, startTime)
      tagBg:setVisible(false)
      tagName:setVisible(false)
    else
      limitTag:setVisible(false)
      if skinCfg.tag and skinCfg.tag ~= 0 then
        tagBg:setVisible(true)
        tagName:setVisible(true)
        local picName = GetInst("ShopConfig").define.skinTagType[skinCfg.tag].pic
        local picPath = string.format("ui://c_shop/shop0/%s", picName or "")
        tagBg:setURL(picPath)
        tagName:setText(GetS(GetInst("ShopConfig").define.skinTagType[skinCfg.tag].nameId))
      else
        tagBg:setVisible(false)
        tagName:setVisible(false)
      end
    end
  end
end

function MiniUIShopCommendView:ShowLimitDiscountDays(limitName, days, startTime)
  local HOUR24 = 86400
  local endTime = startTime + days * HOUR24
  local curTime = AccountManager:getSvrTime()
  local leftTime = endTime - curTime
  local day = math.floor(leftTime / HOUR24)
  limitName:setText(GetS(21615, day))
end

function MiniUIShopCommendView:SetSkinActor(itemUI, skinDef)
  if skinDef then
    local actorView = itemUI:getChild("Avatar")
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
      local modelView = actorView:getOrInitModelView()
      modelView:attachActorBody(actor, 0, false)
    else
      local modelView = actorView:getOrInitModelView()
      actor:attachUIModelView(modelView, 0, false)
    end
    self.actors[actorView:getName()] = {
      actor = actor,
      actorView = actorView,
      actorType = type,
      actorId = skinDef.ID
    }
  end
end

function MiniUIShopCommendView:SetActorView(actorView, skinType)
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
  local modelView = actorView:getOrInitModelView()
  modelView:setCameraWidthFov(cameraWidthFov)
  modelView:setCameraLookAt(cameraLookAt[1], cameraLookAt[2], cameraLookAt[3], cameraLookAt[4], cameraLookAt[5], cameraLookAt[6])
  modelView:setActorPosition(actorPosition[1], actorPosition[2], actorPosition[3])
end

function MiniUIShopCommendView:DetachView(actorView)
  local modelView = actorView:getOrInitModelView()
  modelView:detachActorBody()
end

function MiniUIShopCommendView:SetCustomSkinCost(itemUI, customSkinDef, groupIndex, seatIndex)
  if customSkinDef then
    local Btn_Owned = itemUI:getChild("Btn_Owned")
    local Btn_Buy = itemUI:getChild("Btn_Buy")
    local priceIcon = Btn_Buy:getChild("icon")
    local price = Btn_Buy:getChild("title")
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
      Btn_Owned:setVisible(false)
      Btn_Buy:setVisible(true)
      priceIcon:setVisible(true)
      if costCoin ~= 0 then
        priceIcon:setURL(self.costTypePic.minicoin)
        price:setText(costCoin)
        self:SetCostTable(groupIndex, seatIndex, self.define.costType.coin, costCoin)
      elseif costBean ~= 0 then
        priceIcon:setURL(self.costTypePic.minibean)
        price:setText(costBean)
        self:SetCostTable(groupIndex, seatIndex, self.define.costType.bean, costBean)
      end
      Btn_Buy:setTitleColor({
        r = 55,
        g = 54,
        b = 51
      })
      local OriginalPrice = Btn_Buy:getChild("cost")
      local OriginalPriceLine = Btn_Buy:getChild("line")
      OriginalPrice:setVisible(false)
      OriginalPriceLine:setVisible(false)
    else
      Btn_Owned:setVisible(true)
      Btn_Buy:setVisible(false)
      Btn_Buy:setTitleColor({
        r = 51,
        g = 55,
        b = 55
      })
      local OriginalPrice = Btn_Buy:getChild("cost")
      local OriginalPriceLine = Btn_Buy:getChild("line")
      OriginalPrice:setVisible(false)
      OriginalPriceLine:setVisible(false)
      self:SetCostTable(groupIndex, seatIndex, self.define.costType.none, 0)
    end
    return ownedNum == #customSkinDef
  end
end

function MiniUIShopCommendView:SetJumpBtnShow(itemUI, skinCfg)
  if not ShopJumpManager or not ShopJumpData then
    return
  end
  if type(skinCfg.id) ~= "number" then
    return
  end
  local stringId, jumpId = ShopJumpData:GetCfg(skinCfg.id, ShopJumpCfgType.Skin)
  if not stringId and not jumpId then
    return
  end
  local Btn_Buy = itemUI:getChild("Btn_Buy")
  local priceIcon = Btn_Buy:getChild("icon")
  local price = Btn_Buy:getChild("title")
  priceIcon:setVisible(false)
  if stringId then
    price:setVisible(true)
    price:setText(GetS(stringId))
  else
    price:setVisible(false)
  end
end

function MiniUIShopCommendView:SetCustomSkinTag(itemUI, skinCfg)
  self:SetSkinTag(itemUI, skinCfg)
end

function MiniUIShopCommendView:SetCustomSkinActor(itemUI, customSkinDef, index, curGroupIndex)
  if customSkinDef then
    local actorView = itemUI:getChild("Avatar")
    self:SetActorView(actorView, self.define.skinType.customSkin)
    local actorId = (curGroupIndex - 1) * self.define.aGroupSkinCount + index + self.define.selectActorView.actorId
    local actor = UIActorBodyManager:getAvatarBody(actorId, false)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      local modelView = actorView:getOrInitModelView()
      modelView:attachActorBody(actor, 0, false)
    else
      local modelView = actorView:getOrInitModelView()
      actor:attachUIModelView(modelView, 0, false)
    end
    actor:setScale(self.define.actorView.actorScale2)
    self.actors[actorView:getName()] = {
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

function MiniUIShopCommendView:ShowSelectSkin(seatIndex)
  for i = 1, self.define.aGroupSkinCount do
    local itemUI = self.widgets.items[i]
    local selected = itemUI:getChild("Selected")
    if i == seatIndex then
      selected:setVisible(true)
    else
      selected:setVisible(false)
    end
  end
end

function MiniUIShopCommendView:ShowSelectActor(itemSkin, groupIndex, seatIndex)
  local actorView = self.widgets.Loader_SelectAvatar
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
        self.normalActor:setScale(1)
      else
        self.normalActor:setScale(1)
      end
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      local modelView = actorView:getOrInitModelView()
      modelView:attachActorBody(self.normalActor, 0, false)
    else
      local modelView = actorView:getOrInitModelView()
      self.normalActor:attachUIModelView(modelView, 0, false)
    end
  else
    local actor = UIActorBodyManager:getAvatarBody(actorViewDef.actorId, false)
    self.avatarActor = actor
    local modelView = actorView:getOrInitModelView()
    modelView:attachActorBody(actor, 0, false)
    self.avatarActor:setScale(actorViewDef.actorScale2)
  end
  self:SetSelectSkinCost(itemSkin, groupIndex, seatIndex)
end

function MiniUIShopCommendView:SetSelectSkinCost(itemSkin, groupIndex, seatIndex)
  local buyBtn = self.widgets.Btn_Buy
  local ownAvatarBtn = self.widgets.Btn_OwnAvatar
  local owned = buyBtn:getChild("cost")
  local icon = buyBtn:getChild("icon")
  local price = buyBtn:getChild("title")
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
    buyBtn:setVisible(false)
    ownAvatarBtn:setVisible(true)
  elseif info.costType == costTypeDef.prop_exCoin or info.costType == costTypeDef.prop or info.costType == costTypeDef.prop_exBean then
    buyBtn:setVisible(true)
    ownAvatarBtn:setVisible(false)
    icon:setTexture(MiniuiGetItemIconTexture(info.costId))
    price:setText(info.cost)
  elseif info.costType == costTypeDef.coin then
    buyBtn:setVisible(true)
    ownAvatarBtn:setVisible(false)
    icon:setURL(self.costTypePic.minicoin)
    price:setText(info.cost)
  elseif info.costType == costTypeDef.bean then
    buyBtn:setVisible(true)
    ownAvatarBtn:setVisible(false)
    icon:setURL(self.costTypePic.minibean)
    price:setText(info.cost)
  else
    buyBtn:setVisible(true)
    ownAvatarBtn:setVisible(false)
    price:setText(info.cost)
  end
  local OriginalPrice = buyBtn:getChild("cost")
  local OriginalPriceLine = buyBtn:getChild("line")
  local discount = 0
  if MiniLobby_FindLimitSkinDiscount then
    discount = MiniLobby_FindLimitSkinDiscount(itemSkin.id)
  end
  if discount ~= 0 and info.costType == costTypeDef.coin and itemSkin.type == self.define.skinType.skin then
    price:setText(discount)
    OriginalPrice:setText(info.cost)
    OriginalPrice:setVisible(true)
    OriginalPriceLine:setVisible(true)
  else
    OriginalPrice:setVisible(false)
    OriginalPriceLine:setVisible(false)
  end
  local isChangeSkin = GetInst("ShopDataManager"):GetPreSkinOrgSkin(itemSkin.id)
  if isChangeSkin then
    local skinTime = AccountManager:getAccountData():getSkinTime(isChangeSkin)
    if skinTime == 0 then
      buyBtn:setVisible(false)
    else
      buyBtn:setVisible(true)
    end
  else
    buyBtn:setVisible(true)
  end
  if ShopJumpData and buyBtn:isVisible() then
    local stringId, jumpId = ShopJumpData:GetCfg(itemSkin.id, ShopJumpCfgType.Skin)
    if stringId or jumpId then
      if stringId then
        price:setText(GetS(stringId))
      else
        price:setText("")
      end
      icon:setVisible(false)
    else
      icon:setVisible(true)
    end
  end
end

function MiniUIShopCommendView:UpdateSelectSkin(itemSkin, groupIndex, seatIndex, isCurrent)
  local area1BuyBtn = self.widgets.Btn_Buy
  local area3BuyItem = self.widgets.items[seatIndex]
  
  local function showOwned(isOwned, isShowDetail)
    if isOwned then
      if isCurrent then
        self.widgets.Btn_OwnAvatar:setVisible(true)
        self.widgets.Btn_Buy:setVisible(false)
      end
      area3BuyItem:getChild("Btn_Detail"):setVisible(false)
      area3BuyItem:getChild("Btn_Buy"):setVisible(false)
      area3BuyItem:getChild("Btn_Owned"):setVisible(true)
    else
      if isCurrent then
        self.widgets.Btn_OwnAvatar:setVisible(false)
        self.widgets.Btn_Buy:setGray(false)
        if isShowDetail then
          self.widgets.Btn_Buy:setVisible(false)
        else
          self.widgets.Btn_Buy:setVisible(true)
        end
      end
      area3BuyItem:getChild("Btn_Owned"):setVisible(false)
      if isShowDetail then
        area3BuyItem:getChild("Btn_Detail"):setVisible(true)
        area3BuyItem:getChild("Btn_Buy"):setVisible(false)
      else
        area3BuyItem:getChild("Btn_Detail"):setVisible(false)
        area3BuyItem:getChild("Btn_Buy"):setVisible(true)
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

function MiniUIShopCommendView:GetCustomSkinDef(id)
  return GetInst("ShopDataManager"):GetSkinPartDefById(id)
end

function MiniUIShopCommendView:DetachAllActor()
  for k, v in pairs(self.actors) do
    if v and v.actor and v.actorView and v.actorType and v.actorId then
      local modelView = v.actorView:getOrInitModelView()
      modelView:detachActorBody()
    end
  end
  local actorView = self.widgets.Loader_SelectAvatar
  self:DetachView(actorView)
  self.avatarActor = nil
end

function MiniUIShopCommendView:AttachAllActor()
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
      local modelView = v.actorView:getOrInitModelView()
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modelView:attachActorBody(actor, 0, false)
      else
        actor:attachUIModelView(modelView, 0, false)
      end
    end
  end
end
