local NewNewSkinShopView = Class("NewNewSkinShopView", ClassList.UIBaseView)

function NewNewSkinShopView:Create(param)
  return ClassList.NewNewSkinShopView.new(param)
end

function NewNewSkinShopView:Init(param)
  self.listview = getglobal("NewNewSkinShopList")
  self.curGroupIndex = 0
  self.curSeatIndex = 0
  self.curActorIds = {}
  self.costTable = {}
  self.actors = {}
  self.tempCells = {}
end

function NewNewSkinShopView:Refresh()
  self.costTable = {}
  self.actors = {}
  self.tempCells = {}
end

function NewNewSkinShopView:GetListRealSize()
  return self.listview:GetRealWidth2(), self.listview:GetRealHeight2()
end

function NewNewSkinShopView:GetList()
  return self.listview
end

function NewNewSkinShopView:ShowGroupSkins(groupSkins, curGroupIndex, node)
  local title = groupSkins.title
  self:GetChild("Title", node):SetText(title)
  for i = 1, #groupSkins.skins do
    local itemUI = self:GetChild("Item" .. i, node)
    local selected = self:GetChild("Selected", itemUI)
    local btnFrame = self:GetChild("BtnFrame", itemUI)
    selected:Hide()
    local skinCfg = groupSkins.skins[i]
    itemUI:SetClientUserData(0, curGroupIndex)
    itemUI:SetClientUserData(1, i)
    self.tempCells[itemUI:GetName()] = node
    if skinCfg.type == self.define.skinType.skin then
      local skinDef = self:GetSkinDef(skinCfg.id)
      self:SetSkinCost(itemUI, skinDef, curGroupIndex, i)
      self:SetSkinTag(itemUI, skinCfg)
      self:SetSkinActor(itemUI, skinDef)
    elseif skinCfg.type == self.define.skinType.customSkin then
      local customSkinDef = self:GetCustomSkinDef(skinCfg.id)
      self:SetCustomSkinCost(itemUI, customSkinDef, curGroupIndex, i)
      self:SetCustomSkinTag(itemUI, skinCfg)
      self:SetCustomSkinActor(itemUI, customSkinDef, i, curGroupIndex)
    end
  end
end

function NewNewSkinShopView:SetActorView(actorView, skinType)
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

function NewNewSkinShopView:DetachView(actorView)
  local actor = actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(actorView)
    end
  end
end

function NewNewSkinShopView:SetCurSeatIndex(seatIndex)
  self.curSeatIndex = seatIndex
end

function NewNewSkinShopView:GetCurActorIsLoaded(actorId)
  return self.curActorIds[actorId]
end

function NewNewSkinShopView:SetCurActorIsLoaded(actorId)
  self.curActorIds[actorId] = true
end

function NewNewSkinShopView:ClearLoaded()
  self.curActorIds = {}
end

function NewNewSkinShopView:UseCustomSkinPart(param)
  if param.isUse then
    GetInst("AvatarBodyManager"):AddSkinPart(param)
  else
    GetInst("AvatarBodyManager"):DelSkinPart(param)
  end
end

function NewNewSkinShopView:ReleaseAllShopSkinBody()
  for k, v in pairs(self.actors) do
    if v.actor then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        v.actorView:detachActorBody(v.actor)
      else
        v.actor:detachUIModelView(v.actorView)
      end
    end
    self:ReleaseShopSkinBody(k)
  end
end

function NewNewSkinShopView:ReleaseShopSkinBody(key)
  local info = self:GetCurActorInfo(key)
  if info then
    if info.actorType == self.define.skinType.skin then
      UIActorBodyManager:releaseSkinBodyWithoutCache(info.actor)
      info.actor = nil
    elseif info.actorType == self.define.skinType.customSkin then
    end
  end
end

function NewNewSkinShopView:GetCurActorInfo(key)
  return self.actors[key] or nil
end

function NewNewSkinShopView:SetCustomSkinActor(itemUI, customSkinDef, index, curGroupIndex)
  if customSkinDef then
    local actorView = self:GetChild("View", itemUI)
    local keyName = actorView:GetName()
    self:SetActorView(actorView, self.define.skinType.customSkin)
    self:ReleaseShopSkinBody(actorView:GetName())
    local actorId = (curGroupIndex - 1) * self.define.aGroupSkinCount + index + self.define.selectActorView.actorId
    local actor = UIActorBodyManager:getAvatarBody(actorId, false)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(actor, 0, false)
    else
      actor:attachUIModelView(actorView, 0, false)
    end
    actor:setScale(self.define.actorView.actorScale2)
    self.actors[keyName] = {
      actor = actor,
      actorView = actorView,
      actorType = self.define.skinType.customSkin,
      actorId = actorId
    }
    if not self:GetCurActorIsLoaded(actorId) then
      self:SetCurActorIsLoaded(actorId)
      local ids = {}
      for i = 1, #customSkinDef do
        local aId = customSkinDef[i].ModelID
        table.insert(ids, aId)
      end
      self:UseCustomSkinPart({
        isAll = true,
        body = actor,
        isUse = false
      })
      self:UseCustomSkinPart({
        id = ids,
        body = actor,
        isAsyn = true,
        asynInterval = 0.2,
        isUse = true
      })
    end
  end
end

function NewNewSkinShopView:SetCustomSkinTag(itemUI, skinCfg)
  self:SetSkinTag(itemUI, skinCfg)
end

function NewNewSkinShopView:SetCustomSkinCost(itemUI, customSkinDef, groupIndex, seatIndex)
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
    else
      ownedBg:Show()
      owned:Show()
      priceBg:Hide()
      priceIcon:Hide()
      price:Hide()
      price:SetTextColor(51, 55, 55)
      self:SetCostTable(groupIndex, seatIndex, self.define.costType.none, 0)
    end
  end
end

function NewNewSkinShopView:GetSkinDef(id)
  return RoleSkinCsv:get(id)
end

function NewNewSkinShopView:GetCustomSkinDef(id)
  return GetInst("ShopDataManager"):GetSkinPartDefById(id)
end

function NewNewSkinShopView:ShowSelectSkin(groupIndex, seatIndex)
  for k, v in pairs(self.tempCells) do
    local itemUI = getglobal(k)
    if itemUI then
      local selected = self:GetChild("Selected", itemUI)
      local tempGroupIndex = itemUI:GetClientUserData(0)
      local tempSeatIndex = itemUI:GetClientUserData(1)
      if groupIndex == tempGroupIndex and seatIndex == tempSeatIndex then
        selected:Show()
      else
        selected:Hide()
      end
    end
  end
end

function NewNewSkinShopView:SetSkinCost(itemUI, skinDef, groupIndex, seatIndex)
  if skinDef then
    local ownedBg = self:GetChild("OwnedBg", itemUI)
    local owned = self:GetChild("Owned", itemUI)
    local priceBg = self:GetChild("PriceBg", itemUI)
    local priceIcon = self:GetChild("PriceIcon", itemUI)
    local price = self:GetChild("Price", itemUI)
    local costTypeDef = self.define.costType
    local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
    if skinTime == 0 then
      ownedBg:Hide()
      owned:Hide()
      priceBg:Show()
      priceIcon:Show()
      price:Show()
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
    else
      ownedBg:Show()
      owned:Show()
      priceBg:Hide()
      priceIcon:Hide()
      price:Hide()
      self:SetCostTable(groupIndex, seatIndex, costTypeDef.none, 0, 0)
    end
  end
end

function NewNewSkinShopView:UpdateSelectSkin(groupSkins, index)
  local node
  for k, v in pairs(self.tempCells) do
    local itemUI = getglobal(k)
    if itemUI then
      local tempGroupIndex = itemUI:GetClientUserData(0)
      if tempGroupIndex == index then
        node = v
        break
      end
    end
  end
  if node == nil then
    return
  end
  for i = 1, #groupSkins.skins do
    local itemSkin = groupSkins.skins[i]
    local itemUI = self:GetChild("Item" .. i, node)
    
    local function showOwned(isOwned)
      if isOwned then
        self:GetChild("OwnedBg", itemUI):Show()
        self:GetChild("Owned", itemUI):Show()
        self:GetChild("PriceBg", itemUI):Hide()
        self:GetChild("PriceIcon", itemUI):Hide()
      else
        self:GetChild("OwnedBg", itemUI):Hide()
        self:GetChild("Owned", itemUI):Hide()
        self:GetChild("PriceBg", itemUI):Show()
        self:GetChild("PriceIcon", itemUI):Show()
      end
    end
    
    if itemSkin.type == self.define.skinType.skin then
      local skinTime = AccountManager:getAccountData():getSkinTime(itemSkin.id)
      if skinTime == 0 then
        showOwned(false)
      else
        showOwned(true)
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
end

function NewNewSkinShopView:SetCostTable(groupIndex, seatIndex, costType, cost, costId)
  if not self.costTable[groupIndex] then
    self.costTable[groupIndex] = {}
  end
  self.costTable[groupIndex][seatIndex] = {
    costType = costType,
    cost = cost,
    costId = costId
  }
end

function NewNewSkinShopView:GetCostTable(groupIndex, seatIndex)
  return self.costTable[groupIndex][seatIndex]
end

function NewNewSkinShopView:SetSkinTag(itemUI, skinCfg)
  if skinCfg then
    local tag = self:GetChild("Tag", itemUI)
    local tagBg = self:GetChild("Bg", tag)
    local tagName = self:GetChild("Name", tag)
    if skinCfg.tag and skinCfg.tag ~= 0 then
      tag:Show()
      tagBg:SetTexUV(GetInst("ShopConfig").define.skinTagType[skinCfg.tag].pic)
      tagName:SetText(GetS(GetInst("ShopConfig").define.skinTagType[skinCfg.tag].nameId))
    else
      tag:Hide()
    end
  end
end

function NewNewSkinShopView:SetSkinActor(itemUI, skinDef)
  if skinDef then
    local actorView = self:GetChild("View", itemUI)
    self:SetActorView(actorView, self.define.skinType.skin)
    local keyName = actorView:GetName()
    self:ReleaseShopSkinBody(keyName)
    local actor
    local type = self.define.skinType.skin
    if skinDef.ID == 74 or skinDef.ID == 75 or skinDef.ID == 76 then
      local skinDef = RoleSkinCsv:get(skinDef.ID)
      if skinDef and skinDef.ChangeContact and skinDef.ChangeContact[0] then
        actor = UIActorBodyManager:getHorseBodyWithoutCache(skinDef.ChangeContact[0])
        actor:setScale(self.define.actorView.actorScale3)
      end
      type = self.define.skinType.horse
    else
      actor = UIActorBodyManager:getSkinBodyWithoutCache(skinDef.ID)
      actor:setScale(self.define.actorView.actorScale1)
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:attachActorBody(actor, 0, false)
    else
      actor:attachUIModelView(actorView, 0, false)
    end
    self.actors[keyName] = {
      actor = actor,
      actorView = actorView,
      actorType = type,
      actorId = skinDef.ID
    }
  end
end

function NewNewSkinShopList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("NewNewSkinShop"):tableCellAtIndex(tableView, idx)
end

function NewNewSkinShopList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("NewNewSkinShop"):numberOfCellsInTableView(tableView)
end

function NewNewSkinShopList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("NewNewSkinShop"):tableCellSizeForIndex(tableView, idx)
end

function NewNewSkinShopList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("NewNewSkinShop"):tableCellWillRecycle(tableView, cell)
end
