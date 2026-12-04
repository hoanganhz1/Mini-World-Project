local ShopSkinLibView = Class("ShopSkinLibView", ClassList.UIBaseView)

function ShopSkinLibView:Create(param)
  return ClassList.ShopSkinLibView.new(param)
end

function ShopSkinLibView:Init()
  self.switchBtn = getglobal("ShopSkinLibPage1SwitchBtn")
  self.skinListView = getglobal("ShopSkinLibListView")
  self.skinLibPage2Null = getglobal("ShopSkinLibPage2Null")
  self.btnARFactory = getglobal("ShopSkinLibBtnARFactory")
  self.freeBagBtn = getglobal("ShopSkinLibFreeBagBtn")
  self.freeBagBtnRedTag = getglobal("ShopSkinLibFreeBagBtnRedTag")
  self.actors = {}
  self.EntryBtnParticleView = getglobal("ShopSkinLibBtnARFactoryParticle")
  local path = "particles/ui_jz_ar.ent"
  if gFunc_isFileExist(path) then
    self.EntryBtnParticleView:addBackgroundEffect(path, 0, 100, -410)
  end
end

function ShopSkinLibView:UpdateBtnARFactory(visible)
  if not visible then
    self.btnARFactory:Hide()
  else
    self.btnARFactory:Show()
  end
end

function ShopSkinLibView:InitPage(tabType)
  self:UpdateSkinListView()
end

function ShopSkinLibView:UpdateSkinListView(isStatic)
  local isStatic = isStatic or false
  local listWidth = self.skinListView:GetRealWidth2()
  local listHeight = self.skinListView:GetRealHeight2()
  self.skinListView:initData(listWidth, listHeight, 0, 1, isStatic)
end

function ShopSkinLibView:GetSkinListView()
  return self.skinListView
end

function ShopSkinLibView:ClearAllActor()
  self.actors = {}
end

function ShopSkinLibView:DetachAllActor()
  for k, v in pairs(self.actors) do
    if v and v.actor and v.actorView and v.actorId and MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      v.actorView:detachActorBody()
    else
    end
  end
end

function ShopSkinLibView:AttachAllActor()
  for k, v in pairs(self.actors) do
    if v and v.actor and v.actorView and v.actorId then
      if (v.actorId == 74 or v.actorId == 75 or v.actorId == 76) and v.rideId and v.rideId ~= 0 then
        local horse = UIActorBodyManager:getHorseBody(v.rideId, false)
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          v.actorView:attachActorBody(horse, 0, false)
        else
          horse:attachUIModelView(v.actorView, 0, false)
        end
      else
        local actor = UIActorBodyManager:getSkinBody(v.actorId, false)
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          v.actorView:attachActorBody(actor, 0, false)
        else
          actor:attachUIModelView(v.actorView, 0, false)
        end
      end
    end
  end
end

function ShopSkinLibView:ShowPage(tabType)
  self:GetChild("Page" .. tabType, self.root):Show()
  if tabType == self.define.tabType.skinLib then
    standReportEvent("22", "SHOP_SKIN_DRESSHOUSE", "-", "view")
  end
  if tabType == self.define.tabType.ownedSkinLib then
    standReportEvent("22", "SHOP_SKIN_OWENEDHOUSE", "-", "view")
  end
end

function ShopSkinLibView:HidePage(tabType)
  self:GetChild("Page" .. tabType, self.root):Hide()
end

function ShopSkinLibView:UpdateTab(curTabType)
  for i = 1, #self.define.tabs do
    local btn, name, normal, checked
    btn = self:GetChild("Btn" .. i, self.root)
    name = self:GetChild("Name", btn)
    normal = self:GetChild("Normal", btn)
    checked = self:GetChild("Checked", btn)
    name:SetText(GetS(self.define.tabs[i].nameID))
    if i == curTabType then
      normal:Hide()
      checked:Show()
      name:SetTextColor(self.define.tabs[i].cColor[1], self.define.tabs[i].cColor[2], self.define.tabs[i].cColor[3])
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(self.define.tabs[i].nColor[1], self.define.tabs[i].nColor[2], self.define.tabs[i].nColor[3])
    end
  end
end

function ShopSkinLibView:UpdateSwitchBtn(isShowAll)
  local checkImg = self:GetChild("Check", self.switchBtn)
  if isShowAll then
    checkImg:Hide()
  else
    checkImg:Show()
  end
end

function ShopSkinLibView:UpdateSkinLib(isShowAll)
end

function ShopSkinLibView:UpdateSkinCell(index, skinListData, pointSkinCfg, pointNum)
  local index = index + 1
  local templateName = ""
  local typeName = "Frame"
  self.pointSkinCfg = pointSkinCfg
  self.pointNum = pointNum
  if type(skinListData[index]) ~= "table" then
    templateName = "ShopSkinGroupTitleTemplate"
  else
    templateName = "ShopSkinGroupItemTemplate"
  end
  local cell, uiIndex = self.skinListView:dequeueCell(0, templateName)
  if not cell then
    local itemName = self.skinListView:GetName() .. "Item" .. uiIndex
    local tableViewName = self.skinListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  if type(skinListData[index]) ~= "table" then
    self:UpdateSkinGroupTitle(cell, skinListData[index])
  else
    self:UpdateSkinGroupItem(cell, skinListData[index])
  end
  return cell
end

function ShopSkinLibView:ToStringTitle(title)
  if type(title) == "number" then
    title = GetS(title)
  end
  return title
end

function ShopSkinLibView:UpdateSkinGroupTitle(cell, title)
  self:GetChild("Title", cell):SetText(self:ToStringTitle(title))
end

function ShopSkinLibView:UpdateSkinGroupItem(cell, skinGroupDefs)
  if skinGroupDefs == nil then
    return
  end
  for i = 1, self.define.skinListView.cellCountOfRow do
    local aSkinDef = skinGroupDefs[i]
    local aSkinItem = self:GetChild("Btn" .. i, cell)
    local commonPanel = self:GetChild("Common", aSkinItem)
    local normalPanel = self:GetChild("Normal", aSkinItem)
    local customPanel = self:GetChild("Custom", aSkinItem)
    commonPanel:Show()
    normalPanel:Show()
    customPanel:Hide()
    if aSkinDef then
      aSkinItem:Show()
      self:UpdateSkinActor(commonPanel, aSkinDef)
      self:UpdateSkinName(commonPanel, aSkinDef)
      self:UpdateSkinBottomBtn(aSkinItem, aSkinDef, i)
      self:UpdateSkinTag(normalPanel, aSkinDef)
      self:UpdateSkinJumpUrlBtn(normalPanel, aSkinDef)
      self:UpdateSkinChangeLogo(normalPanel, aSkinDef)
    else
      aSkinItem:Hide()
      self:UpdateSkinActor(commonPanel, aSkinDef)
    end
  end
end

function ShopSkinLibView:UpdateSkinActor(commonPanel, skinDef)
  local actorViewDef = self.define.actorView
  local actorView = self:GetChild("ActorView", commonPanel)
  local actor = actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(actorView)
    end
  end
  if skinDef then
    actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
    actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
    actorView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
    actorView:Show()
    local actor
    local changeRideId = skinDef.ChangeContact and skinDef.ChangeContact[0] or 0
    if (skinDef.ID == 74 or skinDef.ID == 75 or skinDef.ID == 76) and changeRideId and changeRideId ~= 0 then
      local horse = UIActorBodyManager:getHorseBody(changeRideId + 0, false)
      if horse then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          actorView:attachActorBody(horse, 0, false)
        else
          horse:attachUIModelView(actorView, 0, false)
        end
        actor = horse
      end
    else
      changeRideId = 0
      actor = UIActorBodyManager:getSkinBody(skinDef.ID, false)
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        actorView:attachActorBody(actor, 0, false)
      else
        actor:attachUIModelView(actorView, 0, false)
      end
    end
    if actor then
      if skinDef.WindowScale and 0 < skinDef.WindowScale then
        actor:setScale(skinDef.WindowScale)
      else
        actor:setScale(actorViewDef.actorScale)
      end
    end
    self.actors[actorView:GetName()] = {
      actor = actor,
      actorView = actorView,
      actorId = skinDef.ID,
      rideId = changeRideId
    }
    self:GetChild("ActorShadow", commonPanel):Show()
  end
end

function ShopSkinLibView:UpdateSkinName(commonPanel, skinDef)
  self:GetChild("NameBg", commonPanel):Show()
  self:GetChild("Name", commonPanel):Show()
  self:GetChild("Name", commonPanel):SetText(skinDef.Name)
end

function ShopSkinLibView:UpdateSkinBottomBtn(item, skinDef, slotIdx)
  local useBtn = self:GetChild("CommonUseBtn", item)
  local buyBtn = self:GetChild("NormalBuyBtn", item)
  local buyLimitTips = self:GetChild("NormalBuyLimit", item)
  local activityLimitTips = self:GetChild("NormalActivityLimit", item)
  local detailBtn = self:GetChild("NormalDetailBtn", item)
  local buyBtn2 = self:GetChild("NormalBuyBtn2", item)
  local pointBuyBtn = self:GetChild("NormalPointBuyBtn", item)
  local ctr = GetInst("UIManager"):GetCtrl("ShopSkinLib")
  local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
  if skinTime == 0 then
    local curTime = AccountManager:getSvrTime()
    if 0 < skinDef.LimitBeginTime and 0 < skinDef.LimitEndTime and (curTime < skinDef.LimitBeginTime or curTime > skinDef.LimitEndTime) then
      useBtn:Hide()
      buyBtn:Hide()
      buyLimitTips:Show()
      activityLimitTips:Hide()
      detailBtn:Hide()
      buyBtn2:Hide()
      pointBuyBtn:Hide()
    else
      local costTypeDef = GetInst("UIManager"):GetCtrl("Shop").define.costType
      if skinDef.MoneyType[0] == costTypeDef.exCode or skinDef.MoneyType[1] == costTypeDef.exCode or skinDef.MoneyType[2] == costTypeDef.exCode then
        useBtn:Hide()
        buyBtn:Hide()
        buyLimitTips:Hide()
        activityLimitTips:Hide()
        detailBtn:Show()
        buyBtn2:Hide()
        pointBuyBtn:Hide()
      elseif skinDef.MoneyType[0] == costTypeDef.activityLimit or skinDef.MoneyType[1] == costTypeDef.activityLimit or skinDef.MoneyType[2] == costTypeDef.activityLimit then
        useBtn:Hide()
        buyBtn:Hide()
        buyLimitTips:Hide()
        activityLimitTips:Show()
        detailBtn:Hide()
        buyBtn2:Hide()
        pointBuyBtn:Hide()
      else
        local isShowBuyBtn = true
        local isChangeSkin = GetInst("ShopDataManager"):GetPreSkinOrgSkin(skinDef.ID)
        if isChangeSkin then
          local skinTime = AccountManager:getAccountData():getSkinTime(isChangeSkin)
          isShowBuyBtn = skinTime < 0
        end
        useBtn:Hide()
        buyLimitTips:Hide()
        activityLimitTips:Hide()
        self:UpdateSkinCost(buyBtn, skinDef, true)
        self:UpdateSkinCost(buyBtn2, skinDef)
        if self.pointSkinCfg and self.pointSkinCfg[skinDef.ID] then
          if isShowBuyBtn then
            buyBtn2:Show()
            pointBuyBtn:Show()
            detailBtn:Hide()
          else
            buyBtn2:Hide()
            pointBuyBtn:Hide()
            detailBtn:Show()
          end
          buyBtn:Hide()
          self:UpdateSkinPointCost(pointBuyBtn, self.pointSkinCfg[skinDef.ID])
        else
          if isShowBuyBtn then
            buyBtn:Show()
            detailBtn:Hide()
          else
            buyBtn:Hide()
            detailBtn:Show()
          end
          buyBtn2:Hide()
          pointBuyBtn:Hide()
        end
      end
    end
  else
    useBtn:Show()
    buyBtn:Hide()
    buyLimitTips:Hide()
    activityLimitTips:Hide()
    detailBtn:Hide()
    buyBtn2:Hide()
    pointBuyBtn:Hide()
    local curUseSkinId = AccountManager:getRoleSkinModel()
    if curUseSkinId == skinDef.ID then
      self:GetChild("Name", useBtn):SetText(GetS(self.define.useBtn.cancel))
      self:GetChild("Name", useBtn):SetTextColor(54, 53, 53)
      self:GetChild("Bg", useBtn):SetTexUV("btn_middle_empty")
      self:GetChild("PushedBg", useBtn):SetTexUV("btn_middle_empty")
    else
      self:GetChild("Name", useBtn):SetText(GetS(self.define.useBtn.use))
      self:GetChild("Name", useBtn):SetTextColor(51, 55, 55)
      self:GetChild("Bg", useBtn):SetTexUV("btn_middle_blue")
      self:GetChild("PushedBg", useBtn):SetTexUV("btn_middle_blue")
    end
  end
  self:TryShowJumpPageBtn(item, skinDef.ID)
end

function ShopSkinLibView:TryShowJumpPageBtn(item, skinId)
  if not ShopJumpData or not ShopJumpManager then
    return
  end
  local jumpPgaeBtn = self:GetChild("NormalJumpPageBtn", item)
  local stringId, jumpId = ShopJumpData:GetCfg(skinId, ShopJumpCfgType.Skin)
  if not stringId and not jumpId then
    jumpPgaeBtn:Hide()
    return
  end
  local jumpPgaeBtnName = self:GetChild("NormalJumpPageBtnName", item)
  local useBtn = self:GetChild("CommonUseBtn", item)
  local buyBtn = self:GetChild("NormalBuyBtn", item)
  local buyLimitTips = self:GetChild("NormalBuyLimit", item)
  local activityLimitTips = self:GetChild("NormalActivityLimit", item)
  local detailBtn = self:GetChild("NormalDetailBtn", item)
  local buyBtn2 = self:GetChild("NormalBuyBtn2", item)
  local pointBuyBtn = self:GetChild("NormalPointBuyBtn", item)
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  if skinTime == 0 then
    useBtn:Hide()
    buyBtn:Hide()
    buyLimitTips:Hide()
    activityLimitTips:Hide()
    detailBtn:Hide()
    buyBtn2:Hide()
    pointBuyBtn:Hide()
    jumpPgaeBtn:Show()
    if stringId then
      jumpPgaeBtnName:SetText(GetS(stringId))
    else
      jumpPgaeBtnName:SetText("")
    end
  else
    jumpPgaeBtn:Hide()
  end
end

function ShopSkinLibView:UpdateSkinCost(buyBtn, skinDef, isOnlyMiniCoin)
  local costType = skinDef.MoneyType[2]
  local costId = skinDef.ItemID[2]
  local cost = skinDef.Price[2]
  local icon = self:GetChild("Icon", buyBtn)
  local costText = self:GetChild("Cost", buyBtn)
  local costTypeDef = GetInst("UIManager"):GetCtrl("Shop").define.costType
  if costType == costTypeDef.prop_exCoin or costType == costTypeDef.prop or costType == costTypeDef.prop_exBean then
    SetItemIcon(icon, costId)
  elseif costType == costTypeDef.coin then
    icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    icon:SetTexUV("icon_coin")
  elseif costType == costTypeDef.bean then
    icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    icon:SetTexUV("icon_minidou")
  end
  costText:SetText(cost)
  if isOnlyMiniCoin then
    local OriginalPrice = self:GetChild("OriginalPrice", buyBtn)
    local OriginalPriceLine = self:GetChild("Line", buyBtn)
    local discount = 0
    if MiniLobby_FindLimitSkinDiscount then
      discount = MiniLobby_FindLimitSkinDiscount(skinDef.ID)
    end
    if discount ~= 0 and costType == costTypeDef.coin then
      costText:SetText(discount)
      OriginalPrice:SetText(cost)
      OriginalPrice:SetBlendAlpha(0.3)
      OriginalPriceLine:SetBlendAlpha(0.3)
      OriginalPrice:Show()
      OriginalPriceLine:Show()
      costText:SetPoint("center", buyBtn:GetName(), "center", 2, 9)
    else
      OriginalPrice:Hide()
      OriginalPriceLine:Hide()
      if get_game_lang() == gb_enumLang.LANGUAGE_THA then
        return
      end
      costText:SetPoint("center", buyBtn:GetName(), "center", 2, 0)
    end
  end
end

function ShopSkinLibView:UpdateSkinPointCost(buyBtn, pointSkinDef)
  local costText = self:GetChild("Cost", buyBtn)
  local cost = pointSkinDef.cost
  costText:SetText(cost)
  if cost <= self.pointNum then
    buyBtn:Enable()
  else
    local adInfo = AccountManager:ad_position_info(26)
    if adInfo then
      if adInfo.finish and adInfo.num_total and adInfo.finish.count < adInfo.num_total and adInfo.num_total ~= 0 then
        buyBtn:Enable()
      else
        buyBtn:Disable()
      end
    else
      buyBtn:Disable()
    end
  end
end

function ShopSkinLibView:UpdateSkinTag(normalPanel, skinDef)
  local tag = self:GetChild("Tag", normalPanel)
  local tagDef = GetInst("ShopDataManager").define
  local tagTypeDef = GetInst("ShopConfig").define.skinTagType
  local limitTag = self:GetChild("LimitTag", normalPanel)
  local limitName = self:GetChild("Name", limitTag)
  local discount = 0
  local days = 0
  local startTime = 0
  if MiniLobby_FindLimitSkinDiscount then
    discount, days, startTime = MiniLobby_FindLimitSkinDiscount(skinDef.ID)
  end
  if discount ~= 0 then
    local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
    if skinTime == 0 then
      limitTag:Show()
    else
      limitTag:Hide()
    end
    self:ShowLimitDiscountDays(limitName, days, startTime)
    tag:Hide()
  else
    limitTag:Hide()
    if skinDef.Tag == tagDef.skinLimitSaleTag then
      local curTime = AccountManager:getSvrTime()
      if 0 < skinDef.LimitBeginTime and curTime < skinDef.LimitEndTime and curTime > skinDef.LimitBeginTime then
        tag:Show()
        local limitTime = skinDef.LimitEndTime - curTime
        local day = math.floor(limitTime / self.define.dayTimeBase)
        self:GetChild("Bg", tag):SetTexUV(tagTypeDef[skinDef.Tag].pic)
        self:GetChild("Name", tag):SetText(GetS(tagTypeDef[skinDef.Tag].nameId, day))
      else
        tag:Hide()
      end
    elseif skinDef.Tag == tagDef.skinHotSaleTag then
      tag:Show()
      self:GetChild("Bg", tag):SetTexUV(tagTypeDef[skinDef.Tag].pic)
      self:GetChild("Name", tag):SetText(GetS(tagTypeDef[skinDef.Tag].nameId))
    elseif skinDef.Tag == tagDef.skinSpecialPriceTag then
      tag:Show()
      self:GetChild("Bg", tag):SetTexUV(tagTypeDef[skinDef.Tag].pic)
      self:GetChild("Name", tag):SetText(GetS(tagTypeDef[skinDef.Tag].nameId))
    elseif skinDef.Tag == tagDef.skinCollectionTag then
      tag:Show()
      self:GetChild("Bg", tag):SetTexUV(tagTypeDef[skinDef.Tag].pic)
      self:GetChild("Name", tag):SetText(GetS(tagTypeDef[skinDef.Tag].nameId))
    else
      tag:Hide()
    end
  end
end

function ShopSkinLibView:UpdateSkinJumpUrlBtn(normalPanel, skinDef)
  local jumpBtn = self:GetChild("JumpUrlBtn", normalPanel)
  if ns_version.skinIDJumpUrlist ~= nil and skinDef and skinDef.ID ~= nil and check_apiid_ver_conditions(ns_version.skinIDJumpUrlist) and ns_version.skinIDJumpUrlist[skinDef.ID] then
    jumpBtn:Show()
  else
    jumpBtn:Hide()
  end
end

function ShopSkinLibView:CheckIsSpecialPicStr(picStr)
  if picStr == "icon_59" then
    return true
  else
    return false
  end
end

function ShopSkinLibView:UpdateSkinChangeLogo(normalPanel, skinDef)
  local changeLogo = self:GetChild("ChangeLogo", normalPanel)
  if skinDef.ChangeLogo and skinDef.ChangeLogo ~= "" then
    changeLogo:SetTexUV(skinDef.ChangeLogo)
    changeLogo:Show()
    if self:CheckIsSpecialPicStr(skinDef.ChangeLogo) then
      changeLogo:SetSize(87, 36)
    else
      changeLogo:SetSize(45, 45)
    end
  else
    changeLogo:Hide()
  end
end

function ShopSkinLibView:ShowNullPage(isShow)
  if isShow then
    self.skinLibPage2Null:Show()
  else
    self.skinLibPage2Null:Hide()
  end
end

function ShopSkinLibView:ShowLimitDiscountDays(limitName, days, startTime)
  local HOUR24 = 86400
  local endTime = startTime + days * HOUR24
  local curTime = AccountManager:getSvrTime()
  local leftTime = endTime - curTime
  local day = math.floor(leftTime / HOUR24)
  limitName:SetText(GetS(21615, day))
end

function ShopSkinLibView:ClearAllSwitchState()
  self:UpdateSwitchBtn(true)
end
