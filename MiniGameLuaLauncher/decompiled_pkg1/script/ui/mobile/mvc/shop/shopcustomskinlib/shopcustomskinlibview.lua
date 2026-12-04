local ShopCustomSkinLibView = Class("ShopCustomSkinLibView", ClassList.UIBaseView)

function ShopCustomSkinLibView:Create(param)
  return ClassList.ShopCustomSkinLibView.new(param)
end

function ShopCustomSkinLibView:Init()
  self.customPage = getglobal("ShopCustomSkinLibPage1")
  self.ownedCustomPage = getglobal("ShopCustomSkinLibPage2")
  self.partListView = getglobal("ShopCustomSkinLibPage1PartListView")
  self.skinListView = getglobal("ShopCustomSkinLibPage2SkinListView")
  self.sortPanel = getglobal("ShopCustomSkinLibPage1PartSort")
  self.searchPanel = getglobal("ShopCustomSkinLibPage1PartSearch")
  self.searchBtn = getglobal("ShopCustomSkinLibPage1PartSearchBtn")
  self.loadingPanel = getglobal("ShopCustomSkinLibPage1PartLoading")
  self.pageText = getglobal("ShopCustomSkinLibPage1PartPageText")
  self.nullTip = getglobal("ShopCustomSkinLibPage1PartNullTip")
  self.btnARFactory = getglobal("ShopCustomSkinLibBtnARFactory")
  self.friendGiftBtn = getglobal("ShopCustomSkinLibPage1ActorFriendGiftBtn")
  self.avatarVIPTime = getglobal("ShopCustomSkinLibPage1AvatarVIPTime")
  self.avatarVIPTimeText = self:GetChild("Text", self.avatarVIPTime)
  self.avatarVIPRenewPrice = getglobal("ShopCustomSkinLibAvatarRenewRenewBtnPrice")
  self.EntryBtnParticleView = getglobal("ShopCustomSkinLibBtnARFactoryParticle")
  local path = "particles/ui_jz_ar.ent"
  if gFunc_isFileExist(path) then
    self.EntryBtnParticleView:addBackgroundEffect(path, 0, 100, -410)
  end
  self.actors = {}
  self.applySkinActors = {}
end

function ShopCustomSkinLibView:UpdateBtnARFactory(visible)
  if not visible then
    self.btnARFactory:Hide()
  else
    self.btnARFactory:Show()
  end
end

function ShopCustomSkinLibView:InitPage(tabType)
  if tabType == self.define.tabs.customSkinLib.index then
    if if_open_friendgift() then
      self.friendGiftBtn:Show()
    else
      self.friendGiftBtn:Hide()
    end
    self:InitCustomSkinLibPage()
  elseif tabType == self.define.tabs.ownedCustomSkinLib.index then
    self:InitOwnedCustomSkinLibPage()
  end
end

function ShopCustomSkinLibView:FreshTab(tabs)
end

function ShopCustomSkinLibView:InitCustomSkinLibPage()
  local typeSliding = self:GetChild("TypeSliding", self.customPage)
  local y = self.define.dress.offsetY
  for i = 1, #self.define.dress.partTypes do
    local aPartType = self.define.dress.partTypes[i]
    local aPartBtn = self:GetChild("Btn" .. i, typeSliding)
    local aPartName = self:GetChild("Name", aPartBtn)
    local aPartIcon = self:GetChild("Icon", aPartBtn)
    local aPartCheckedIcon = self:GetChild("CheckedIcon", aPartBtn)
    aPartName:SetText(GetS(aPartType.nameID))
    aPartIcon:SetTexUV(aPartType.icon)
    aPartCheckedIcon:SetTexUV(aPartType.icon)
    aPartBtn:SetPoint("topright", "ShopCustomSkinLibPage1TypeSlidingPlane", "topright", self.define.dress.offsetX, y)
    y = y + self.define.dress.tabHeight
  end
end

function ShopCustomSkinLibView:UpdatePartListView(isStatic)
  local isStatic = isStatic or false
  local listViewDef = self.define.partListView
  listViewDef.width = self.partListView:GetRealWidth2()
  listViewDef.height = self.partListView:GetRealHeight2() + 24
  self.partListView:initData(listViewDef.width, listViewDef.height, 0, listViewDef.cellCountOfRow, isStatic)
end

function ShopCustomSkinLibView:GetPartListView()
  return self.partListView
end

function ShopCustomSkinLibView:InitOwnedCustomSkinLibPage()
  self:UpdateSkinListView()
end

function ShopCustomSkinLibView:UpdateSkinListView(isStatic)
  local isStatic = isStatic or false
  local listViewDef = self.define.skinListView
  self.skinListView:initData(listViewDef.width, listViewDef.height, 0, 1, isStatic)
end

function ShopCustomSkinLibView:GetSkinListView()
  return self.skinListView
end

function ShopCustomSkinLibView:ShowPage(tabType, node)
  if node then
    local child = self:GetChild(node, self.root)
    if child then
      child:Show()
    end
  end
  if tabType == self.define.tabs.customSkinLib.index then
    self:InitActor()
  elseif tabType == self.define.tabs.ownedCustomSkinLib.index then
    self:UpdateSkinListView(true)
  end
end

function ShopCustomSkinLibView:HidePage(node)
  if node then
    local child = self:GetChild(node, self.root)
    if child then
      child:Hide()
    end
    if tolua.isnull(self.actor) then
      self.actor = nil
    end
  end
end

function ShopCustomSkinLibView:InitActor()
  if self.actor then
    return
  end
  print("ShopCustomSkinLibView:InitActor", gDebugTraceback())
  local actorView = self:GetChild("ActorPanelView", self.customPage)
  local actorViewDef = self.define.actorView
  self.actor = UIActorBodyManager:getAvatarBody(actorViewDef.actorId, false)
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

function ShopCustomSkinLibView:GetActor()
  if tolua.isnull(self.actor) then
    print("ShopCustomSkinLibView:GetActor self.actor = null")
  end
  return self.actor
end

function ShopCustomSkinLibView:ClearAllActor()
  self.actors = {}
  self.applySkinActors = {}
  self.actor = nil
end

function ShopCustomSkinLibView:DetachAllActor()
  for k, v in pairs(self.actors) do
    if v and v.actor and v.actorView and v.seatId then
      v.actorView:detachActorBody(nil)
    end
  end
  self.actors = {}
  self:GetActorView():detachActorBody(nil, -1)
  self.actor = nil
end

function ShopCustomSkinLibView:AttachAllActor()
  for k, v in pairs(self.actors) do
    if v and v.actor and v.actorView and v.seatId then
      local actor = UIActorBodyManager:getAvatarBody(v.seatId, false)
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        v.actorView:attachActorBody(actor, 0, false)
      else
        actor:attachUIModelView(v.actorView, 0, false)
      end
    end
  end
  local actor = UIActorBodyManager:getAvatarBody(self.define.actorView.actorId, false)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self:GetActorView():attachActorBody(actor, 0, false)
  else
    actor:attachUIModelView(self:GetActorView(), 0, false)
  end
  self:GetActorView():setRotateAngle(self.define.actorView.actorRotateAngle)
end

function ShopCustomSkinLibView:GetActorView()
  return self:GetChild("ActorPanelView", self.customPage)
end

function ShopCustomSkinLibView:GetSearchPanelIsShow()
  return self.searchPanel:IsShown()
end

function ShopCustomSkinLibView:ShowSearchPanel()
  self.searchPanel:Show()
  self:GetChild("SelectPanel", self.sortPanel):Hide()
  self.sortPanel:Hide()
  self.pageText:Hide()
  standReportEvent("22", "SHOP_AVATAR_SHOP", "SearchBox", "view")
end

function ShopCustomSkinLibView:HideSearchPanel()
  self.searchPanel:Hide()
  self.sortPanel:Show()
  self.pageText:Show()
  standReportEvent("22", "SHOP_AVATAR_SHOP", "SortOrder", "view")
end

function ShopCustomSkinLibView:GetSearchKeyText()
  local editBox = self:GetChild("Edit", self.searchPanel)
  return editBox:GetText()
end

function ShopCustomSkinLibView:SetSortText(curPartSortType)
  local sortTitle = self.define.sortText[curPartSortType]
  self:GetChild("Text", self.sortPanel):SetText(sortTitle)
  for i = 1, #self.define.sortText do
    local sortTitle = self.define.sortText[i]
    self:GetChild("SelectPanelBtn" .. i .. "Text", self.sortPanel):SetText(sortTitle)
  end
end

function ShopCustomSkinLibView:ShowPartSortTypePanel(curPartSortType)
  local sortTypePanel = self:GetChild("SelectPanel", self.sortPanel)
  if sortTypePanel:IsShown() then
    sortTypePanel:Hide()
  else
    sortTypePanel:Show()
    standReportEvent("22", "SHOP_AVATAR_SHOP", "SortOrderList", "view")
  end
  self:UpdatePartSortType(curPartSortType)
end

function ShopCustomSkinLibView:UpdatePartSortType(curPartSortType)
  for i = 1, #self.define.sortText do
    local partBtnBkg = getglobal("ShopCustomSkinLibPage1PartSortSelectPanelBtn" .. i .. "Bkg")
    if i == curPartSortType then
      partBtnBkg:Show()
    else
      partBtnBkg:Hide()
    end
  end
end

function ShopCustomSkinLibView:UpdateTab(curTabType)
  for key, value in pairs(self.define.tabs) do
    local btn, name, normal, checked
    local i = value.index
    btn = self:GetChild("Btn" .. i, self.root)
    name = self:GetChild("Name", btn)
    normal = self:GetChild("Normal", btn)
    checked = self:GetChild("Checked", btn)
    name:SetText(GetS(value.nameID))
    if i == curTabType then
      normal:Hide()
      checked:Show()
      name:SetTextColor(value.cColor[1], value.cColor[2], value.cColor[3])
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(value.nColor[1], value.nColor[2], value.nColor[3])
    end
  end
end

function ShopCustomSkinLibView:UpdatePartTypeTab(curPartTabType)
  local typeSliding = self:GetChild("TypeSliding", self.customPage)
  for i = 1, #self.define.dress.partTypes do
    local aPartType = self.define.dress.partTypes[i]
    local aPartBtn = self:GetChild("Btn" .. i, typeSliding)
    local aPartName = self:GetChild("Name", aPartBtn)
    local aPartIcon = self:GetChild("Icon", aPartBtn)
    local aPartCheckedIcon = self:GetChild("CheckedIcon", aPartBtn)
    local aPartNormal = self:GetChild("Normal", aPartBtn)
    local aPartChecked = self:GetChild("Checked", aPartBtn)
    if i == curPartTabType then
      aPartName:Show()
      aPartIcon:Hide()
      aPartCheckedIcon:Show()
      aPartNormal:Hide()
      aPartChecked:Show()
    else
      aPartName:Hide()
      aPartIcon:Show()
      aPartCheckedIcon:Hide()
      aPartNormal:Show()
      aPartChecked:Hide()
    end
  end
end

function ShopCustomSkinLibView:UpdatePartCell(index, skinPartDefs, tryOnSkinParts, curPartType)
  local index = index + 1
  local cell, uiIndex = self.partListView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.partListView:GetName() .. "Item" .. uiIndex
    local templateName = "ShopCustomSkinItemTemplate"
    local tableViewName = self.partListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdatePartPageIndex(skinPartDefs)
  self:UpdatePartCellUI(index, skinPartDefs, tryOnSkinParts, cell, curPartType, uiIndex)
  return cell
end

function ShopCustomSkinLibView:UpdatePartPageIndex(skinPartDefs)
  local curPageIndex = self.partListView:GetCurPageIndex()
  local maxPageIndex = self.partListView:GetTotalPageIndex()
  self.pageText:SetText(curPageIndex .. "/" .. maxPageIndex)
end

function ShopCustomSkinLibView:UpdatePartCellUI(index, skinPartDefs, tryOnSkinParts, cell, curPartType, uiIndex)
  local customV2Ctrl = GetInst("MiniUIManager"):GetCtrl("ShopCustomSkinLibv2")
  if customV2Ctrl then
    return
  end
  local partDef = skinPartDefs[index]
  if partDef then
    self:UpdatePartCellIcon(cell, partDef)
    self:UpdatePartCellExperienceState(cell, partDef)
    self:UpdatePartCellTag(cell, partDef)
    self:UpdatePartCellBottomBtn(cell, partDef, tryOnSkinParts, curPartType, uiIndex)
    self:UpdatePartCellCheckState(cell, partDef, tryOnSkinParts)
    self:UpdatePartCellDeleteBtn(cell)
  end
end

function ShopCustomSkinLibView:UpdatePartCellIcon(cell, partDef)
  local icon = self:GetChild("Icon", cell)
  if GetInst("ShopService"):CheckSkinPartRes(partDef.ModelID, nil, icon) == 0 then
    icon:SetTexture(string.format(self.define.part.iconPath, partDef.ModelID))
  else
    icon:SetTexture(self.define.part.defaultIconPath)
  end
end

function ShopCustomSkinLibView:UpdatePartCellExperienceState(cell, partDef)
  if partDef.serverTag == GetInst("ShopDataManager").define.skinPartExperienceTag or partDef.ownedTime > 0 then
    local leftTime = partDef.ownedTime - AccountManager:getSvrTime()
    if partDef.ownedTime > 0 and 0 < leftTime then
      self:GetChild("ExperienceLimit", cell):Show()
    else
      self:GetChild("ExperienceLimit", cell):Hide()
    end
  else
    self:GetChild("ExperienceLimit", cell):Hide()
  end
end

function ShopCustomSkinLibView:UpdatePartCellTag(cell, partDef)
  local tag = self:GetChild("Tag", cell)
  if partDef.Tag == GetInst("ShopDataManager").define.skinPartLimitSaleTag then
    if GetInst("ShopDataManager"):GetSkinPartIsInLimitSale(partDef.ModelID) then
      local leftTime = partDef.EndTime - AccountManager:getSvrTime()
      local day = math.floor(leftTime / self.define.dayTimeBase)
      self:GetChild("Bg", tag):SetTexUV("label_shop_time")
      self:GetChild("Name", tag):SetText(GetS(self.define.leftDayTips, day))
      tag:Show()
    else
      tag:Hide()
    end
  elseif partDef.Tag == GetInst("ShopDataManager").define.skinPartSpecialPriceTag then
    self:GetChild("Bg", tag):SetTexUV("label_shop_sale")
    self:GetChild("Name", tag):SetText(GetS(self.define.specialPriceTips))
    tag:Show()
  elseif partDef.Tag == GetInst("ShopDataManager").define.skinPartHotSaleTag then
    self:GetChild("Bg", tag):SetTexUV("label_shop_hot")
    self:GetChild("Name", tag):SetText(GetS(self.define.hotSaleTips))
    tag:Show()
  else
    tag:Hide()
  end
end

function ShopCustomSkinLibView:UpdatePartCellBottomBtn(cell, partDef, tryOnSkinParts, curPartType, uiIndex)
  local useBtn = self:GetChild("UseBtn", cell)
  local buyBtn = self:GetChild("BuyBtn", cell)
  local vipUseBtn = self:GetChild("VIPUseBtn", cell)
  local vipBuyBtn = self:GetChild("VIPBuyBtn", cell)
  local buyLimitTips = self:GetChild("BuyLimit", cell)
  local def = GetInst("ShopDataManager").define
  local avatarVIP = GetInst("ShopDataManager"):GetAvatarVIP()
  local t_StatisticsFlag = {
    partType = curPartType,
    uiIndex = uiIndex,
    partDef = partDef,
    avatarViewStandby3 = 0,
    avatarButtonViewStandby3 = nil,
    vipAvatarButtonViewStandby3 = nil,
    vipAvatarTryViewStandby3 = nil
  }
  if partDef.ownedTime ~= -1 then
    if avatarVIP and GetInst("ShopConfig"):IsAvatarVIPUse(partDef.Tag, partDef.ModelID, partDef.CostType) then
      vipUseBtn:Show()
      vipBuyBtn:Show()
      buyBtn:Hide()
      useBtn:Hide()
      buyLimitTips:Hide()
      self:UpdatePartCellCost(vipBuyBtn, partDef)
      if tryOnSkinParts[partDef.Part] and tryOnSkinParts[partDef.Part].ModelID and tryOnSkinParts[partDef.Part].ModelID == partDef.ModelID then
        self:GetChild("Name", vipUseBtn):SetText(GetS(self.define.useBtn.cancel))
        self:GetChild("Name", vipUseBtn):SetTextColor(54, 53, 53)
        self:GetChild("Bg", vipUseBtn):SetTextureHuiresXml("ui/mobile/texture2/common.xml")
        self:GetChild("Bg", vipUseBtn):SetTexUV("btn_middle_empty")
        t_StatisticsFlag.vipAvatarTryViewStandby3 = 3
      else
        self:GetChild("Name", vipUseBtn):SetText(GetS(self.define.useBtn.tryOn))
        self:GetChild("Name", vipUseBtn):SetTextColor(51, 55, 55)
        self:GetChild("Bg", vipUseBtn):SetTextureHuiresXml("ui/mobile/texture2/common.xml")
        self:GetChild("Bg", vipUseBtn):SetTexUV("btn_middle_blue")
        t_StatisticsFlag.vipAvatarTryViewStandby3 = 2
      end
      t_StatisticsFlag.vipAvatarButtonViewStandby3 = 1
    else
      local saleState = GetInst("ShopDataManager"):GetSkinPartSaleState(partDef.ModelID)
      if partDef.Tag == def.skinPartLimitSaleTag and saleState ~= def.skinPartSaleState.inSale then
        vipUseBtn:Hide()
        vipBuyBtn:Hide()
        buyBtn:Hide()
        useBtn:Hide()
        buyLimitTips:SetText(GetS(self.define.limitSaleTips))
        buyLimitTips:Show()
        t_StatisticsFlag.avatarViewStandby3 = 2
      elseif partDef.Tag == def.skinPartLimitBuyTag and saleState ~= def.skinPartSaleState.inSale then
        vipUseBtn:Hide()
        vipBuyBtn:Hide()
        buyBtn:Hide()
        useBtn:Hide()
        buyLimitTips:SetText(GetS(self.define.limitBuyTips))
        buyLimitTips:Show()
        t_StatisticsFlag.avatarViewStandby3 = 3
      elseif partDef.Tag == def.skinPartActivityGetTag then
        vipUseBtn:Hide()
        vipBuyBtn:Hide()
        buyBtn:Hide()
        useBtn:Hide()
        buyLimitTips:SetText(GetS(self.define.activityGetTips))
        buyLimitTips:Show()
        t_StatisticsFlag.avatarViewStandby3 = 1
      else
        vipUseBtn:Hide()
        vipBuyBtn:Hide()
        buyBtn:Show()
        useBtn:Hide()
        buyLimitTips:Hide()
        self:UpdatePartCellCost(buyBtn, partDef)
        t_StatisticsFlag.avatarButtonViewStandby3 = 1
      end
    end
  else
    vipUseBtn:Hide()
    vipBuyBtn:Hide()
    buyBtn:Hide()
    useBtn:Show()
    buyLimitTips:Hide()
    if tryOnSkinParts[partDef.Part] and tryOnSkinParts[partDef.Part].ModelID and tryOnSkinParts[partDef.Part].ModelID == partDef.ModelID then
      self:GetChild("Name", useBtn):SetText(GetS(self.define.useBtn.cancel))
      self:GetChild("Name", useBtn):SetTextColor(54, 53, 53)
      self:GetChild("Bg", useBtn):SetTextureHuiresXml("ui/mobile/texture2/common.xml")
      self:GetChild("Bg", useBtn):SetTexUV("btn_middle_empty")
      if self:GetChild("PushedBg", useBtn) then
        self:GetChild("PushedBg", useBtn):SetTextureHuiresXml("ui/mobile/texture2/common.xml")
        self:GetChild("PushedBg", useBtn):SetTexUV("btn_middle_empty")
      end
      t_StatisticsFlag.avatarButtonViewStandby3 = 3
    else
      self:GetChild("Name", useBtn):SetText(GetS(self.define.useBtn.tryOn))
      self:GetChild("Name", useBtn):SetTextColor(51, 55, 55)
      self:GetChild("Bg", useBtn):SetTextureHuiresXml("ui/mobile/texture2/common.xml")
      self:GetChild("Bg", useBtn):SetTexUV("btn_middle_blue")
      if self:GetChild("PushedBg", useBtn) then
        self:GetChild("PushedBg", useBtn):SetTextureHuiresXml("ui/mobile/texture2/common.xml")
        self:GetChild("PushedBg", useBtn):SetTexUV("btn_middle_blue")
      end
      t_StatisticsFlag.avatarButtonViewStandby3 = 2
    end
  end
  self:ReportPartCellViewEvent(t_StatisticsFlag)
end

function ShopCustomSkinLibView:ReportPartCellViewEvent(t_StatisticsFlag)
  if t_StatisticsFlag.partType and self.define.dress.partTypes[t_StatisticsFlag.partType] then
    local partDef = t_StatisticsFlag.partDef
    local partName = GetS(self.define.dress.partTypes[t_StatisticsFlag.partType].nameID)
    standReportEvent("22", "SHOP_AVATAR_SHOP", "Avatar", "view", {
      slot = tostring(t_StatisticsFlag.uiIndex),
      standby1 = partDef.ModelID,
      standby2 = partName,
      standby3 = t_StatisticsFlag.avatarViewStandby3
    })
  end
end

function ShopCustomSkinLibView:UpdatePartCellCost(buyBtn, partDef)
  local icon = self:GetChild("Icon", buyBtn)
  icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
  if partDef.CostType == self.define.costType.bean then
    icon:SetTexUV("icon_bean")
  elseif partDef.CostType == self.define.costType.point then
    icon:SetTexUV("icon10009")
  else
    icon:SetTexUV("icon_coin")
  end
  local cost = self:GetChild("Cost", buyBtn)
  cost:SetText(partDef.Num)
  local text = self:GetChild("Text", buyBtn)
  if text then
    if get_game_env() >= 10 then
      text:Hide()
      icon:SetPoint("left", buyBtn:GetName(), "left", 8, 0)
    else
      text:Show()
      icon:SetPoint("bottomleft", buyBtn:GetName(), "bottomleft", 8, -8)
    end
  end
end

function ShopCustomSkinLibView:UpdatePartCellCheckState(cell, partDef, tryOnSkinParts)
  local check = self:GetChild("Check", cell)
  if tryOnSkinParts[partDef.Part] and tryOnSkinParts[partDef.Part].ModelID and tryOnSkinParts[partDef.Part].ModelID == partDef.ModelID then
    check:Show()
  else
    check:Hide()
  end
end

function ShopCustomSkinLibView:UpdatePartCellDeleteBtn(cell)
  local deleteBtn = self:GetChild("DeleteBtn", cell)
  deleteBtn:Hide()
end

function ShopCustomSkinLibView:UpdateSkinCell(index, skinSeatInfo)
  local index = index + 1
  local templateName = ""
  local typeName = "Frame"
  if type(skinSeatInfo[index]) == "number" then
    templateName = "ShopSkinGroupTitleTemplate"
  else
    templateName = "ShopSkinGroupItemTemplate"
  end
  local cell, uiIndex = self.skinListView:dequeueCell(0, templateName)
  if not cell then
    local itemName = self.skinListView:GetName() .. "Item" .. uiIndex
    local tableViewName = self.skinListView:GetName()
    local existCell = UIFrameMgr:FindLayoutFrame(itemName)
    if existCell then
      itemName = itemName .. 10
    end
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  if type(skinSeatInfo[index]) == "number" then
    self:UpdateSkinGroupTitle(cell, skinSeatInfo[index])
  else
    self:UpdateSkinGroupItem(cell, skinSeatInfo[index], uiIndex)
  end
  return cell
end

function ShopCustomSkinLibView:UpdateSkinGroupTitle(cell, titleId)
  local titleText = self:GetChild("Title", cell)
  local tipsText = self:GetChild("Tips", cell)
  local numText = self:GetChild("Num", cell)
  local switchBtn = self:GetChild("SwitchBtn", cell)
  titleText:Show()
  numText:Show()
  switchBtn:Hide()
  titleText:SetText(GetS(titleId))
  if titleId == self.define.seat.titleId[1] then
    tipsText:Hide()
    local useNum, openNum, maxNum = GetInst("ShopDataManager"):GetSkinSeatNum(1)
    numText:SetText("(" .. useNum .. "/" .. openNum .. ")")
  else
    tipsText:Show()
    local offsetX = titleText:GetTextExtentWidth(titleText:GetText()) + 10
    tipsText:SetPoint("left", titleText:GetName(), "left", offsetX, 0)
    local useNum, openNum, maxNum = GetInst("ShopDataManager"):GetSkinSeatNum(2)
    numText:SetText("(" .. useNum .. "/" .. openNum .. ")")
  end
end

function ShopCustomSkinLibView:UpdateSkinGroupItem(cell, groupSeatInfo, uiIndex)
  local function showGroupItem(i)
    local aSeatInfo = groupSeatInfo[i]
    
    local aSkinItem = self:GetChild("Btn" .. i, cell)
    local commonPanel = self:GetChild("Common", aSkinItem)
    local normalPanel = self:GetChild("Normal", aSkinItem)
    local customPanel = self:GetChild("Custom", aSkinItem)
    commonPanel:Show()
    normalPanel:Hide()
    customPanel:Show()
    if aSeatInfo then
      aSkinItem:Show()
      self:UpdateSkinActor(commonPanel, aSeatInfo)
      self:UpdateSkinName(commonPanel, aSeatInfo)
      self:UpdateSkinBottomBtn(aSkinItem, aSeatInfo)
      self:UpdateSkinSeatState(commonPanel, customPanel, aSeatInfo)
      self:UpdateSkinARState(customPanel, aSeatInfo)
      self:UpdateSkinDeleteBtn(customPanel, aSeatInfo)
      if self.UpdateSkinSeatBg then
        self:UpdateSkinSeatBg(aSkinItem, aSeatInfo)
      end
      if uiIndex then
        local isAr = aSeatInfo.seatType == self.define.seat.seatType.ar
        local delNum = isAr and 2 or 1
        local index = (uiIndex - delNum - 1) * 5 + i
        self:ReportSkinGroupViewEvent(aSeatInfo, index, isAr)
      end
    else
      aSkinItem:Hide()
      self:UpdateSkinActor(commonPanel, aSeatInfo)
    end
  end
  
  for i = 1, self.define.skinListView.cellCountOfRow do
    local preDownloadPartDefs = {}
    local aSeatInfo = groupSeatInfo[i]
    if aSeatInfo and aSeatInfo.def and type(aSeatInfo.def.skin) == "table" then
      for _, value in pairs(aSeatInfo.def.skin) do
        local partDef = value.cfg
        table.insert(preDownloadPartDefs, partDef.ModelID)
      end
    end
    if 0 < #preDownloadPartDefs then
      GetInst("ShopService"):DownloadPartRes(preDownloadPartDefs, showGroupItem, i)
    else
      showGroupItem(i)
    end
  end
end

function ShopCustomSkinLibView:ReportSkinGroupViewEvent(aSeatInfo, index, isAr)
  if isAr then
    return
  end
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
  standReportEvent("22", "SHOP_AVATAR_OWNEDHOUSE", "CombinaDressShow", "view", {
    slot = tostring(index),
    standby1 = standby1,
    standby2 = standby2,
    standby3 = standby3
  })
end

function ShopCustomSkinLibView:UpdateSkinActor(commonPanel, seatInfo)
  local actorViewDef = self.define.actorView
  local actorView = self:GetChild("ActorView", commonPanel)
  local actor = actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  actorView:detachActorBody(actor)
  self.actors[actorView:GetName()] = nil
  local actorId = commonPanel:GetClientID()
  if actorId then
    local footPrint = UIActorBodyManager:getPointBody(actorId or 1, false)
    if footPrint then
      footPrint:stopEffectParticle(true)
    end
  end
  if seatInfo then
    local skinDef = seatInfo.def
    if skinDef then
      actorView:setCameraWidthFov(actorViewDef.cameraWidthFov)
      actorView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
      actorView:setActorPosition(actorViewDef.actorPosition2[1], actorViewDef.actorPosition2[2], actorViewDef.actorPosition2[3])
      actorView:Show()
      local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(skinDef)
      local actor
      if 0 < skin_id then
        actor = UIActorBodyManager:getSkinBody(skin_id)
      else
        actor = UIActorBodyManager:getAvatarBody(actorViewDef.seatActorId + tonumber(skinDef.seatid), false)
        commonPanel:SetClientID(actorViewDef.seatActorId + tonumber(skinDef.seatid))
      end
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        actorView:attachActorBody(actor, 0, false)
      else
        actor:attachUIModelView(actorView, 0, false)
      end
      skinDef.scale = skinDef.scale or 1
      actor:setScale(skinDef.scale * actorViewDef.actorScale2)
      self.actors[actorView:GetName()] = {
        actor = actor,
        actorView = actorView,
        seatId = seatInfo.def.seatid
      }
      self:GetChild("ActorShadow", commonPanel):Show()
      self:ApplySkinDef(actor, actorView, skinDef)
    end
  end
end

function ShopCustomSkinLibView:DelSkinDef(seatId)
  for k, v in pairs(self.actors) do
    if v.seatId == seatId then
      local seatType = GetInst("ShopDataManager"):GetSeatTypeById(seatId)
      local actor = UIActorBodyManager:getAvatarBody(v.seatId, false)
      if seatType == 1 then
        GetInst("AvatarBodyManager"):DelSkinPart({isAll = true, body = actor})
      else
        GetInst("AvatarBodyManager"):DelSkinPart({isAllEmpty = true, body = actor})
      end
      self.actors[k] = nil
      break
    end
  end
end

function ShopCustomSkinLibView:DelApplySkinDef(seatId)
  for i = 1, #self.applySkinActors do
    if self.applySkinActors[i].seatId == seatId then
      table.remove(self.applySkinActors, i)
      break
    end
  end
end

function ShopCustomSkinLibView:ApplySkinDef(actor, actorView, skinDef)
  for i = 1, #self.applySkinActors do
    if self.applySkinActors[i].actor == actor then
      return
    end
  end
  local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
  table.insert(self.applySkinActors, {
    actor = actor,
    seatId = skinDef.seatid
  })
  local style = skinDef.texture
  local color = {}
  local id = {}
  local ShopDataManager = GetInst("ShopDataManager")
  for k, v in pairs(skinDef.skin) do
    local partId = v.cfg.ModelID
    if v.skin and v.skin.Data and v.skin.Data.DyeInfo then
      local colorInfo = {}
      colorInfo.color = v.skin.Data.DyeInfo
      colorInfo.partId = v.skin.ModelID
      colorInfo.partType = v.skin.Part
      table.insert(color, colorInfo)
    end
    local ExpireTime = v.skin and v.skin.ExpireTime
    if ExpireTime and ShopDataManager:GetSkinPartIsExpire(ExpireTime) == false then
      table.insert(id, partId)
    end
  end
  local styleParam
  if style then
    local param = {}
    param.styleInfo = style
    param.body = actor
    param.isAsyn = true
    param.asynInterval = 1
    styleParam = param
  end
  local colorParam
  if color then
    local param = {}
    param.colorInfo = color
    param.body = actor
    param.isAsyn = true
    param.asynInterval = 0.75
    colorParam = param
  end
  local seatID = skinDef.seatid
  local uin = AccountManager:getUin()
  local seatType = GetInst("ShopDataManager"):GetSeatTypeById(seatID)
  local code, texPath
  local texInfo = GetInst("ShopService"):GetTextureInfo(uin, seatID)
  if seatType == self.define.seat.seatType.ar and skinDef.texture and skinDef.texture.Path then
    local t_seatID = seatID
    if tostring(seatID) == gb_currentWearSeatId and seatInfo.texture and seatInfo.texture.seatid then
      t_seatID = seatInfo.texture.seatid
    end
    local checked = -1
    if texInfo then
      checked = GetInst("ShopService"):GetARTexCheckResult(texInfo, skinDef.texture.Path)
    end
    if checked == -1 then
      code = 1
      texPath = skinDef.texture.Path
    else
      code, texPath = GetInst("ShopService"):VerifyARTexture(uin, t_seatID, nil, function()
        print("ShopCustomSkinLibView:ApplySkinDef VerifyARTexture back skinDef.texture.Path:", skinDef.texture.Path)
        actor:setARTexPaht(skinDef.texture.Path)
        actor:resetAcotorTexture(false)
        actor:showSkin("part1", false)
      end)
    end
    GetInst("AvatarBodyManager"):SetARTexPaht({
      body = actor,
      code = code,
      uin = uin,
      path = texPath
    })
  end
  local isArAvatar = seatType == self.define.seat.seatType.ar or skinDef.texture and skinDef.texture.Path
  if isArAvatar then
    code = -1
    if texInfo then
      code = GetInst("ShopService"):GetARTexCheckResult(texInfo, skinDef.texture and skinDef.texture.Path or "")
    end
    if GetInst("ShopService"):IsAllDefaultPart(skinDef, texInfo, code) then
      GetInst("AvatarBodyManager"):DelSkinPart({body = actor, isAll = true})
    else
      GetInst("AvatarBodyManager"):DelSkinPart({body = actor, isAllEmpty = true})
    end
  else
    GetInst("AvatarBodyManager"):DelSkinPart({isAll = true, body = actor})
  end
  if #id ~= 0 then
    local bodyID = actor:getAvtBodyID()
    if isArAvatar then
      code = -1
      if texInfo then
        code = GetInst("ShopService"):GetARTexCheckResult(texInfo, skinDef.texture and skinDef.texture.Path or "")
      end
      if GetInst("ShopService"):IsAllDefaultPart(skinDef, texInfo, code) then
        shopCtrl:UseSkin(2, {
          id = id,
          body = actor,
          pointBodyId = bodyID,
          isAsyn = true,
          asynInterval = 0.2,
          actorView = actorView,
          isUse = true,
          style = styleParam,
          color = colorParam,
          footPrintPoint = footPrintPoint,
          isClearEmpty = true,
          deleyAddFoonPoint = true
        })
      else
        shopCtrl:UseSkin(2, {
          id = id,
          body = actor,
          pointBodyId = bodyID,
          isAsyn = true,
          asynInterval = 0.2,
          actorView = actorView,
          isUse = true,
          style = styleParam,
          color = colorParam,
          footPrintPoint = footPrintPoint,
          isClearEmpty = true,
          deleyAddFoonPoint = true
        })
      end
    else
      local footPrintPoint = {
        x = -80,
        y = -30,
        z = -320
      }
      shopCtrl:UseSkin(2, {
        id = id,
        body = actor,
        pointBodyId = bodyID,
        isAsyn = true,
        asynInterval = 0.2,
        actorView = actorView,
        isUse = true,
        style = styleParam,
        color = colorParam,
        footPrintPoint = footPrintPoint,
        deleyAddFoonPoint = true
      })
    end
  else
    if seatType == self.define.seat.seatType.ar then
      code = -1
      if texInfo then
        code = GetInst("ShopService"):GetARTexCheckResult(texInfo, skinDef.texture and skinDef.texture.Path or "")
      end
      if GetInst("ShopService"):IsAllDefaultPart(skinDef, texInfo, code) then
        GetInst("AvatarBodyManager"):DelSkinPart({body = actor, isAll = true})
      else
        GetInst("AvatarBodyManager"):DelSkinPart({body = actor, isAllEmpty = true})
      end
    end
    if styleParam then
      GetInst("AvatarBodyManager"):SetSkinStyle(styleParam)
    end
  end
end

function ShopCustomSkinLibView:UpdateSkinName(commonPanel, seatInfo)
  if seatInfo.def then
    self:GetChild("NameBg", commonPanel):Show()
    self:GetChild("Name", commonPanel):Show()
    if seatInfo.def.name == "default" then
      self:GetChild("Name", commonPanel):SetText(GetS(9255))
    else
      self:GetChild("Name", commonPanel):SetText(seatInfo.def.name)
    end
  else
    self:GetChild("NameBg", commonPanel):Hide()
    self:GetChild("Name", commonPanel):Hide()
  end
end

function ShopCustomSkinLibView:UpdateSkinBottomBtn(item, seatInfo)
  local useBtn = self:GetChild("CommonUseBtn", item)
  if seatInfo.def then
    useBtn:Show()
    useBtn:SetGray(false)
    local curSeatID = AccountManager:avatar_seat_current()
    if seatInfo.def.seatid == curSeatID then
      self:GetChild("Name", useBtn):SetText(GetS(self.define.useBtn2.cancel))
      self:GetChild("Name", useBtn):SetTextColor(54, 53, 53)
      self:GetChild("Bg", useBtn):SetTexUV("btn_middle_empty")
      if self:GetChild("PushedBg", useBtn) then
        self:GetChild("PushedBg", useBtn):SetTexUV("btn_middle_empty")
      end
    elseif seatInfo.def.isWearing or seatInfo.def.currentWearSeat then
      useBtn:Hide()
    else
      self:GetChild("Name", useBtn):SetText(GetS(self.define.useBtn2.use))
      self:GetChild("Name", useBtn):SetTextColor(51, 55, 55)
      self:GetChild("Bg", useBtn):SetTexUV("btn_middle_blue")
      if self:GetChild("PushedBg", useBtn) then
        self:GetChild("PushedBg", useBtn):SetTexUV("btn_middle_blue")
      end
    end
  else
    useBtn:Hide()
    if GetInst("ShopDataManager"):IsCurrentSeatInfoGotTexture() then
      useBtn:SetGray(true)
    else
      useBtn:SetGray(false)
    end
    if seatInfo.isUnOpen then
    elseif seatInfo.seatType == 1 then
      useBtn:Show()
      self:GetChild("Name", useBtn):SetText(GetS(55561))
      self:GetChild("Name", useBtn):SetTextColor(51, 55, 55)
      self:GetChild("Bg", useBtn):SetTexUV("btn_middle_blue")
      if self:GetChild("PushedBg", useBtn) then
        self:GetChild("PushedBg", useBtn):SetTexUV("btn_middle_blue")
      end
    elseif seatInfo.seatType == 2 then
    end
  end
end

function ShopCustomSkinLibView:UpdateSkinSeatBg(item, seatInfo)
  local bgTexture = self:GetChild("Bg", item)
  local pushBgTexture = self:GetChild("PushedBg", item)
  if seatInfo and seatInfo.def and (seatInfo.def.isWearing or seatInfo.def.currentWearSeat) then
    bgTexture:SetTexture("ui/mobile/texture0/bigtex/img_icon_man_v.png")
    pushBgTexture:SetTexture("ui/mobile/texture0/bigtex/img_icon_man_v.png")
  else
    bgTexture:SetTexture("ui/mobile/texture0/bigtex/img_icon_man.png")
    pushBgTexture:SetTexture("ui/mobile/texture0/bigtex/img_icon_man.png")
  end
end

function ShopCustomSkinLibView:UpdateSkinSeatState(commonPanel, customPanel, seatInfo)
  local lockIcon = self:GetChild("LockIcon", customPanel)
  local addSeatIcon = self:GetChild("AddSeatIcon", customPanel)
  local emptySeatNum = self:GetChild("EmptySeatNum", customPanel)
  if seatInfo.def then
    lockIcon:Hide()
    addSeatIcon:Hide()
    emptySeatNum:Hide()
    self:GetChild("ActorShadow", commonPanel):Show()
  else
    if seatInfo.isUnOpen then
      lockIcon:Show()
      addSeatIcon:Hide()
      emptySeatNum:Show()
      local cfg = GetInst("ShopDataManager"):GetSkinSeatCfg(1, seatInfo.unOpenIndex)
      if cfg then
        local needNumDesc = ""
        local needNum = cfg.Num
        if cfg.CostType == self.define.seatCostType.none then
          needNumDesc = GetS(self.define.costTitleId.bean)
        elseif cfg.CostType == self.define.seatCostType.bean then
          needNumDesc = GetS(self.define.costTitleId.bean)
        elseif cfg.CostType == self.define.seatCostType.coin then
          needNumDesc = GetS(self.define.costTitleId.coin)
        end
        emptySeatNum:SetText(GetS(self.define.costTitleId.unlock, needNumDesc, needNum))
      end
    elseif seatInfo.isEmpty then
      lockIcon:Hide()
      addSeatIcon:Show()
      emptySeatNum:Show()
      emptySeatNum:SetText(GetS(self.define.costTitleId.empty, seatInfo.emptyNum))
    end
    self:GetChild("ActorShadow", commonPanel):Hide()
  end
end

function ShopCustomSkinLibView:UpdateSkinARState(customPanel, seatInfo)
  if seatInfo and seatInfo.def then
    local seatType = GetInst("ShopDataManager"):GetSeatTypeById(seatInfo.def.seatid)
    if seatType == self.define.seat.seatType.ar and seatInfo.def.uploadState then
      local state = seatInfo.def.uploadState
      if state == 1 then
        self:SetARPicCheckState(customPanel, self.define.ARPicCheckState.passAudit)
      elseif state == 2 then
        self:SetARPicCheckState(customPanel, self.define.ARPicCheckState.violation)
      else
        local uploadState = GetInst("ShopService"):GetARUploadState(seatInfo.def.seatid)
        if uploadState then
          if tonumber(uploadState) == 1 then
            self:SetARPicCheckState(customPanel, self.define.ARPicCheckState.waitUpload)
          elseif tonumber(uploadState) == 2 then
            self:SetARPicCheckState(customPanel, self.define.ARPicCheckState.inAudit)
          else
            self:SetARPicCheckState(customPanel, self.define.ARPicCheckState.inAudit)
          end
        else
          self:SetARPicCheckState(customPanel, self.define.ARPicCheckState.inAudit)
        end
      end
    else
      self:SetARPicCheckState(customPanel, self.define.ARPicCheckState.passAudit)
    end
  else
    self:SetARPicCheckState(customPanel, self.define.ARPicCheckState.passAudit)
  end
end

function ShopCustomSkinLibView:SetARPicCheckState(item, type)
  local arTag = self:GetChild("ARTag", item)
  local arUploadBtn = self:GetChild("ARUploadBtn", item)
  local maskImage = self:GetChild("MaskImage", item)
  local breakLawIcon = self:GetChild("BreakLawIcon", item)
  local breakLawTag = self:GetChild("BreakLawTag", item)
  arTag:Hide()
  arUploadBtn:Hide()
  maskImage:Hide()
  breakLawIcon:Hide()
  breakLawTag:Hide()
  if type == self.define.ARPicCheckState.passAudit then
  elseif type == self.define.ARPicCheckState.waitUpload then
    arUploadBtn:Show()
  elseif type == self.define.ARPicCheckState.inAudit then
    arTag:SetText(GetS(20309))
    arTag:Show()
  elseif type == self.define.ARPicCheckState.violation then
    maskImage:Show()
    breakLawIcon:Show()
    breakLawTag:Show()
    breakLawTag:SetText(GetS(20310))
  end
end

function ShopCustomSkinLibView:UpdateSkinDeleteBtn(customPanel, seatInfo)
  local deleteBtn = self:GetChild("DeleteBtn", customPanel)
  if seatInfo.def then
    deleteBtn:Show()
  else
    deleteBtn:Hide()
  end
end

function ShopCustomSkinLibView:ShowNullTip(isShow)
  if isShow then
    if not self.nullTip:IsShown() then
      self.nullTip:Show()
    end
  elseif self.nullTip:IsShown() then
    self.nullTip:Hide()
  end
end

function ShopCustomSkinLibView:ShowLoading(isShow)
  if isShow then
    self.loadingPanel:Show()
    self.sortPanel:Hide()
    self.pageText:Hide()
    self.searchBtn:Hide()
  else
    self.loadingPanel:Hide()
    self.sortPanel:Show()
    self.pageText:Show()
    self.searchBtn:Show()
    standReportEvent("22", "SHOP_AVATAR_SHOP", "SortOrder", "view")
    standReportEvent("22", "SHOP_AVATAR_SHOP", "SearchButton", "view")
  end
end

function ShopCustomSkinLibView:UpdateByAvatarVIP()
  local avatarVIP = GetInst("ShopDataManager"):GetAvatarVIP()
  if avatarVIP then
    self.avatarVIPTime:Show()
    local endTime = avatarVIP or 0
    local curTime = AccountManager:getSvrTime()
    local HOUR24 = 86400
    if endTime and endTime > curTime then
      local day = GetInst("ShopDataManager"):GetAvatarVIPLeftDay()
      self.avatarVIPTimeText:SetText(GetS(30254, day))
      self.avatarVIPRenewPrice:SetText(GetInst("ShopConfig"):GetAvatarVIPRenewCost())
      standReportEvent("22", "SHOP_AVATAR_SHOP", "VipIcon", "view", {standby1 = day})
      local remainingTime = endTime - curTime
      if remainingTime <= 3 * HOUR24 and GetInst("ShopConfig"):IsShowAvatarVIPRenew() and getglobal("ShopCustomSkinLib"):IsShown() then
        setkv("AvatarVIPRenewTime", curTime)
        getglobal("ShopCustomSkinLibAvatarRenew"):Show()
      end
    end
  else
    self.avatarVIPTime:Hide()
  end
end

function ShopCustomSkinLibView:InitWeaponUI()
  self.weaponPage = getglobal("ShopCustomSkinLibPage3")
  self.weaponSortPanel = getglobal("ShopCustomSkinLibPage3PartSort")
  self.weaponSearchPanel = getglobal("ShopCustomSkinLibPage3PartSearch")
  self.weaponSearchBtn = getglobal("ShopCustomSkinLibPage3PartSearchBtn")
  self.weaponLoadingPanel = getglobal("ShopCustomSkinLibPage3PartLoading")
  self.weaponPageText = getglobal("ShopCustomSkinLibPage3PartPageText")
  self.weaponNullTip = getglobal("ShopCustomSkinLibPage3PartNullTip")
  self.weaponListView = getglobal("ShopCustomSkinLibPage3PartListView")
  self.weaponName = getglobal("ShopCustomSkinLibPage3ActorName")
  self.weaponTag = getglobal("ShopCustomSkinLibPage3ActorTag")
  self.weaponLimit = getglobal("ShopCustomSkinLibPage3ActorLimitTime")
  self.weaponLimitText = getglobal("ShopCustomSkinLibPage3ActorLimitTimeTime")
  self.actorRoleRotateBtn = getglobal("ShopCustomSkinLibPage3ActorRoleRotateBtn")
  self.ownerWeaponSortPanel = nil
  self.weaponModelview = getglobal("ShopCustomSkinLibPage3ActorPanelView")
  self.weaponUseType = getglobal("ShopCustomSkinLibPage3ActorUseType")
  self.weaponFriendGiftBtn = getglobal("ShopCustomSkinLibPage3ActorFriendGiftBtn")
  self:InitWeaponType()
end

function ShopCustomSkinLibView:InitWeaponType()
  local typeSliding = self:GetChild("TypeSliding", self.weaponPage)
  local y = self.define.weapon.offsetY
  for i = 1, #self.define.weapon.weaponTypes do
    local aPartType = self.define.weapon.weaponTypes[i]
    local aPartBtn = self:GetChild("Btn" .. i, typeSliding)
    local aPartName = self:GetChild("Name", aPartBtn)
    local aPartIcon = self:GetChild("Icon", aPartBtn)
    local aPartCheckedIcon = self:GetChild("CheckedIcon", aPartBtn)
    aPartName:SetText(GetS(aPartType.nameID))
    aPartIcon:SetTexUV(aPartType.icon)
    aPartCheckedIcon:SetTexUV(aPartType.icon)
    aPartBtn:SetPoint("topright", "ShopCustomSkinLibPage3TypeSlidingPlane", "topright", self.define.weapon.offsetX, y)
    y = y + self.define.weapon.tabHeight
    local weaponType = aPartType.weaponType
    if weaponType == 10 then
      standReportEvent("22", "SHOP_GUN_CATION", "CollectionTab", "view")
    elseif weaponType == 2 then
      standReportEvent("22", "SHOP_GUN_CATION", "SubmachineGunTab", "view")
    elseif weaponType == 3 then
      standReportEvent("22", "SHOP_GUN_CATION", "HeavyMachineGunTab", "view")
    elseif weaponType == 4 then
      standReportEvent("22", "SHOP_GUN_CATION", "SniperRifleTab", "view")
    elseif weaponType == 1 then
      standReportEvent("22", "SHOP_GUN_CATION", "PistolTab", "view")
    elseif weaponType == 5 then
      standReportEvent("22", "SHOP_GUN_CATION", "SwordTab", "view")
    elseif weaponType == 6 then
      standReportEvent("22", "SHOP_GUN_CATION", "Pickaxe", "view")
    elseif weaponType == 7 then
      standReportEvent("22", "SHOP_GUN_CATION", "Axe", "view")
    elseif weaponType == 8 then
      standReportEvent("22", "SHOP_GUN_CATION", "Shovel", "view")
    end
  end
end

function ShopCustomSkinLibView:UpdateWeaponTypeTab(curPartTabType)
  local typeSliding = self:GetChild("TypeSliding", self.weaponPage)
  for i = 1, #self.define.weapon.weaponTypes do
    local aPartBtn = self:GetChild("Btn" .. i, typeSliding)
    local aPartName = self:GetChild("Name", aPartBtn)
    local aPartIcon = self:GetChild("Icon", aPartBtn)
    local aPartCheckedIcon = self:GetChild("CheckedIcon", aPartBtn)
    local aPartNormal = self:GetChild("Normal", aPartBtn)
    local aPartChecked = self:GetChild("Checked", aPartBtn)
    if i == 1 then
      aPartIcon:SetSize(40, 40)
      aPartCheckedIcon:SetSize(40, 40)
      aPartCheckedIcon:SetPoint("top", aPartChecked:GetName(), "top", 0, 3)
      aPartName:SetPoint("top", aPartCheckedIcon:GetName(), "bottom", 0, 3)
    else
      aPartIcon:SetSize(60, 60)
      aPartCheckedIcon:SetSize(60, 60)
      aPartCheckedIcon:SetPoint("top", aPartChecked:GetName(), "top", 0, -7)
      aPartName:SetPoint("top", aPartCheckedIcon:GetName(), "bottom", 0, -10)
    end
    if i == curPartTabType then
      aPartName:Show()
      aPartIcon:Hide()
      aPartCheckedIcon:Show()
      aPartNormal:Hide()
      aPartChecked:Show()
    else
      aPartName:Hide()
      aPartIcon:Show()
      aPartCheckedIcon:Hide()
      aPartNormal:Show()
      aPartChecked:Hide()
    end
  end
end

function ShopCustomSkinLibView:SetWeaponSortText(curWeaponSortType)
  local sortTitle = self.define.weaponSort.text[curWeaponSortType]
  self:GetChild("Text", self.weaponSortPanel):SetText(sortTitle)
  for i = 1, #self.define.weaponSort.text do
    local sortTitle = self.define.weaponSort.text[i]
    self:GetChild("SelectPanelBtn" .. i .. "Text", self.weaponSortPanel):SetText(sortTitle)
  end
end

function ShopCustomSkinLibView:ShowWeaponNullTip(isShow)
  if isShow then
    if not self.weaponNullTip:IsShown() then
      self.weaponNullTip:Show()
    end
  elseif self.weaponNullTip:IsShown() then
    self.weaponNullTip:Hide()
  end
end

function ShopCustomSkinLibView:ShowWeaponSortTypePanel(curWeaponSortType)
  local sortTypePanel = self:GetChild("SelectPanel", self.weaponSortPanel)
  if sortTypePanel:IsShown() then
    sortTypePanel:Hide()
  else
    sortTypePanel:Show()
  end
  self:UpdateWeaponSortType(curWeaponSortType)
end

function ShopCustomSkinLibView:UpdateWeaponSortType(curWeaponSortType)
  for i = 1, #self.define.weaponSort.text do
    local partBtnBkg = getglobal("ShopCustomSkinLibPage3PartSortSelectPanelBtn" .. i .. "Bkg")
    if i == curWeaponSortType then
      partBtnBkg:Show()
    else
      partBtnBkg:Hide()
    end
  end
end

function ShopCustomSkinLibView:GetWeaponSearchPanelIsShow()
  return self.weaponSearchPanel:IsShown()
end

function ShopCustomSkinLibView:ShowWeaponSearchPanel()
  self.weaponSearchPanel:Show()
  self:GetChild("SelectPanel", self.weaponSortPanel):Hide()
  self.weaponSortPanel:Hide()
  self.weaponPageText:Hide()
end

function ShopCustomSkinLibView:HideWeaponSearchPanel()
  self.weaponSearchPanel:Hide()
  self.weaponSortPanel:Show()
  self.weaponPageText:Show()
end

function ShopCustomSkinLibView:GetWeaponSearchKeyText()
  local editBox = self:GetChild("Edit", self.weaponSearchPanel)
  return editBox:GetText()
end

function ShopCustomSkinLibView:UpdateWeaponPageIndex()
  local curPageIndex = self.weaponListView:GetCurPageIndex()
  local maxPageIndex = self.weaponListView:GetTotalPageIndex()
  self.weaponPageText:SetText(curPageIndex .. "/" .. maxPageIndex)
end

function ShopCustomSkinLibView:UpdateWeaponCell(index, skinWeaponDefs)
  local index = index + 1
  local cell, uiIndex = self.weaponListView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.weaponListView:GetName() .. "Item" .. uiIndex
    local templateName = "ShopWeaponSkinItemTemplate"
    local tableViewName = self.weaponListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateWeaponPageIndex()
  self:UpdateWeaponCellUI(cell, skinWeaponDefs[index], index)
  return cell
end

function ShopCustomSkinLibView:UpdateWeaponCellUI(cell, weaponDef, index)
  print("merci weaponDef ", index, weaponDef)
  if weaponDef then
    self:UpdateWeaponCellIcon(cell, weaponDef)
    self:UpdateWeaponCellTag(cell, weaponDef)
    self:UpdateWeaponCellBtn(cell, weaponDef)
    self:UpdateWeaponCellCheck(cell, index)
    self:UpdateWeaponCellQuality(cell, weaponDef)
    self:UpdateWeaponCellExperience(cell, weaponDef)
  end
end

function ShopCustomSkinLibView:UpdateWeaponListView(isStatic)
  local isStatic = isStatic or false
  local listViewDef = self.define.partListView
  listViewDef.width = self.partListView:GetRealWidth2()
  listViewDef.height = self.partListView:GetRealHeight2() + 24
  self.weaponListView:initData(listViewDef.width, listViewDef.height, 0, listViewDef.cellCountOfRow, isStatic)
end

function ShopCustomSkinLibView:GetWeaponListView()
  return self.weaponListView
end

function ShopCustomSkinLibView:UpdateWeaponCellIcon(cell, weaponDef)
  local icon = self:GetChild("Icon", cell)
  if GetInst("ShopService"):CheckSkinWeaponRes(weaponDef.SkinID, icon) == 0 then
    local path = string.format(self.define.weaponSort.iconPath, weaponDef.Photo)
    icon:SetTexture(path)
  else
    icon:SetTexture(self.define.weaponSort.defaultIconPath)
  end
end

function ShopCustomSkinLibView:GetWeaponSaleState(weaponDef)
  local saleState = false
  if weaponDef and weaponDef.SellBeginTime and weaponDef.SellEndTime then
    if weaponDef.SellBeginTime ~= 0 and weaponDef.SellEndTime ~= 0 then
      local serverTime = AccountManager:getSvrTime()
      if serverTime < weaponDef.SellBeginTime then
        saleState = false
      elseif serverTime > weaponDef.SellEndTime then
        saleState = false
      else
        saleState = true
      end
    else
      saleState = false
    end
  end
  return saleState
end

function ShopCustomSkinLibView:UpdateWeaponCellTag(cell, weaponDef)
  local tag = self:GetChild("Tag", cell)
  if weaponDef.Tag == self.define.weaponTag.limit then
    if self:GetWeaponSaleState(weaponDef) then
      local leftTime = weaponDef.SellEndTime - AccountManager:getSvrTime()
      local day = math.floor(leftTime / self.define.dayTimeBase)
      self:GetChild("Bg", tag):SetTexUV("label_shop_time")
      self:GetChild("Name", tag):SetText(GetS(self.define.leftDayTips, day))
      tag:Show()
    else
      tag:Hide()
    end
  elseif weaponDef.Tag == self.define.weaponTag.special then
    self:GetChild("Bg", tag):SetTexUV("label_shop_sale")
    self:GetChild("Name", tag):SetText(GetS(self.define.specialPriceTips))
    tag:Show()
  elseif weaponDef.Tag == self.define.weaponTag.hot then
    self:GetChild("Bg", tag):SetTexUV("label_shop_hot")
    self:GetChild("Name", tag):SetText(GetS(self.define.hotSaleTips))
    tag:Show()
  else
    tag:Hide()
  end
end

function ShopCustomSkinLibView:UpdateWeaponSelectCheck(index, cellCount)
  for i = 1, cellCount do
    local cell = self.weaponListView:cellAtIndex(i - 1)
    if cell then
      local check = self:GetChild("Check", cell)
      if index == i then
        check:Show()
      else
        check:Hide()
      end
    end
  end
end

function ShopCustomSkinLibView:UpdateWeaponCellCheck(cell, index)
  local check = self:GetChild("Check", cell)
  if index == self.define.curWeaponIndex then
    check:Show()
  else
    check:Hide()
  end
end

function ShopCustomSkinLibView:UpdateWeaponCellExperience(cell, weaponDef)
  local experienceLimit = self:GetChild("ExperienceLimit", cell)
  local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
  if 0 < weaponSkinTime then
    local leftTime = weaponSkinTime - AccountManager:getSvrTime()
    if 0 < leftTime then
      experienceLimit:Show()
    else
      experienceLimit:Hide()
    end
  else
    experienceLimit:Hide()
  end
end

function ShopCustomSkinLibView:UpdateWeaponCellBtn(cell, weaponDef)
  local useBtn = self:GetChild("UseBtn", cell)
  local buyBtn = self:GetChild("BuyBtn", cell)
  local detailBtn = self:GetChild("DetailBtn", cell)
  local cancelBtn = self:GetChild("CancelBtn", cell)
  local buyLimit = self:GetChild("BuyLimit", cell)
  local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
  if weaponSkinTime == -1 then
    buyLimit:Hide()
    buyBtn:Hide()
    detailBtn:Hide()
    local hasUseWeaponSkin = GetInst("ShopDataManager"):HasUseWeaponSkin(weaponDef.SkinID, weaponDef.EffectType)
    if hasUseWeaponSkin then
      cancelBtn:Show()
      useBtn:Hide()
    else
      useBtn:Show()
      cancelBtn:Hide()
    end
  else
    cancelBtn:Hide()
    useBtn:Hide()
    if weaponDef.BuyTipsType == self.define.jumpType.detail then
      detailBtn:Show()
      buyBtn:Hide()
    else
      detailBtn:Hide()
      if weaponDef.Tag == self.define.weaponTag.limit then
        local curTime = AccountManager:getSvrTime()
        if weaponDef.SellBeginTime and weaponDef.SellEndTime and weaponDef.SellBeginTime > 0 and weaponDef.SellEndTime > 0 then
          if curTime < weaponDef.SellBeginTime or curTime > weaponDef.SellEndTime then
            buyLimit:Show()
            buyBtn:Hide()
          else
            buyLimit:Hide()
            buyBtn:Show()
            self:UpdateBuyBtnInfo(buyBtn, weaponDef)
          end
        end
      else
        buyLimit:Hide()
        buyBtn:Show()
        self:UpdateBuyBtnInfo(buyBtn, weaponDef)
      end
    end
  end
end

function ShopCustomSkinLibView:UpdateBuyBtnInfo(cell, weaponDef)
  local icon = self:GetChild("Icon", cell)
  local cost = self:GetChild("Cost", cell)
  if weaponDef.CostType == self.define.weaponSort.costType.coin then
    if weaponDef.CostID == self.define.weaponSort.coinType.bean then
      cost:SetText(weaponDef.Cost)
      icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      icon:SetTexUV("icon_minidou")
    elseif weaponDef.CostID == self.define.weaponSort.coinType.coin then
      cost:SetText(weaponDef.Cost)
      icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      icon:SetTexUV("icon_coin")
    end
    cost:SetTextColor(55, 54, 49)
  elseif weaponDef.CostType == self.define.weaponSort.costType.prop then
    local hasNum = AccountManager:getAccountData():getAccountItemNum(weaponDef.ItemID)
    if hasNum >= weaponDef.Num then
      hasNum = weaponDef.Num
      cost:SetTextColor(10, 155, 47)
    else
      cost:SetTextColor(55, 54, 49)
    end
    cost:SetText(hasNum .. "/" .. weaponDef.Num)
    SetItemIcon(icon, weaponDef.ItemID)
  end
end

function ShopCustomSkinLibView:UpdateLimitBuyState(weaponDef)
  if weaponDef.Tag == self.define.weaponTag.limit then
    self.weaponLimit:Show()
    local curTime = AccountManager:getSvrTime()
    if weaponDef.SellBeginTime and weaponDef.SellEndTime and weaponDef.SellBeginTime > 0 and weaponDef.SellEndTime > 0 then
      if curTime < weaponDef.SellBeginTime or curTime > weaponDef.SellEndTime then
        self.weaponLimitText:SetText(GetS(3157))
        self.weaponLimit:SetPoint("top", "ShopCustomSkinLibPage3ActorName", "bottom", 48, 4)
      else
        local limitTime = weaponDef.SellEndTime - curTime
        local day, hour, minute = GetDayTime(limitTime)
        self.weaponLimitText:SetText(GetS(612, day, hour, minute))
        self.weaponLimit:SetPoint("top", "ShopCustomSkinLibPage3ActorName", "bottom", 0, 4)
      end
    end
  else
    self.weaponLimit:Hide()
  end
end

function ShopCustomSkinLibView:UpdateWeaponDisplayInfo(weaponDef)
  if not weaponDef then
    return
  end
  self.weaponName:SetText(weaponDef.Name)
  local width = self.weaponName:GetTextExtentWidth(weaponDef.Name)
  self.weaponName:SetSize(width, 30)
  local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
  if 0 < weaponSkinTime then
    local leftTime = weaponSkinTime - AccountManager:getSvrTime()
    if 0 < leftTime then
      self.weaponTag:Show()
      self.weaponTag:SetPoint("left", "ShopCustomSkinLibPage3ActorName", "right", 15, -4)
    else
      self.weaponTag:Hide()
    end
  else
    self.weaponTag:Hide()
  end
  self:UpdateLimitBuyState(weaponDef)
  self:ShowWeaponModel(weaponDef)
  self.weaponUseType:SetText(GetS(self.define.weaponUseType[weaponDef.EffectType]))
  if if_open_weapongift() and weaponDef.CostID == self.define.weaponSort.coinType.coin then
    self.weaponFriendGiftBtn:Show()
  else
    self.weaponFriendGiftBtn:Hide()
  end
end

function ShopCustomSkinLibView:UpdateWeaponCellQuality(cell, weaponDef)
  local bg = self:GetChild("Bg", cell)
  if self.define.weaponCellBg[weaponDef.Level] then
    bg:SetTexUV(self.define.weaponCellBg[weaponDef.Level])
  else
    bg:SetTexUV(self.define.weaponCellBg[1])
  end
end

function ShopCustomSkinLibView:CheckIsWeaponSkin(weaponData)
  if weaponData and type(weaponData) == "table" then
    for k, v in pairs(weaponData) do
      if v.seatType and v.seatType == 3 then
        return true
      end
    end
  end
  return false
end

function ShopCustomSkinLibView:UpdateWeaponSkinGroupItem(cell, groupSeatInfo)
  local allWeaponSkinData = GetInst("ShopDataManager"):GetAllWeaponSkinData()
  for i = 1, self.define.skinListView.cellCountOfRow do
    local weaponDef = groupSeatInfo[i]
    local aSkinItem = self:GetChild("Btn" .. i, cell)
    if weaponDef then
      aSkinItem:Show()
      local bg = self:GetChild("Bg", aSkinItem)
      if self.define.weaponCellBg[weaponDef.Level] then
        bg:SetTexUV(self.define.weaponCellBg[weaponDef.Level])
      else
        bg:SetTexUV(self.define.weaponCellBg[1])
      end
      local icon = self:GetChild("Icon", aSkinItem)
      local path = string.format(self.define.weaponSort.iconPath, weaponDef.Photo)
      icon:SetTexture(path)
      local useBtn = self:GetChild("UseBtn", aSkinItem)
      local cancelBtn = self:GetChild("CancelBtn", aSkinItem)
      local hasUseWeaponSkin = GetInst("ShopDataManager"):HasUseWeaponSkin(weaponDef.SkinID, weaponDef.EffectType)
      if hasUseWeaponSkin then
        cancelBtn:Show()
        useBtn:Hide()
      else
        useBtn:Show()
        cancelBtn:Hide()
      end
      local experienceLimit = self:GetChild("ExperienceLimit", aSkinItem)
      local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
      if 0 < weaponSkinTime then
        local leftTime = weaponSkinTime - AccountManager:getSvrTime()
        if 0 < leftTime then
          experienceLimit:Show()
        else
          experienceLimit:Hide()
        end
      else
        experienceLimit:Hide()
      end
    else
      aSkinItem:Hide()
    end
  end
end

function ShopCustomSkinLibView:ShowOwnerWeaponSortTypePanel(index)
  if self.ownerWeaponSortPanel then
    local sortTypePanel = self:GetChild("SelectPanel", self.ownerWeaponSortPanel)
    if sortTypePanel then
      self.bShowOwnerWeaponSortTypePanel = true
      sortTypePanel:Show()
      for i = 1, #self.define.weapon.weaponTypes do
        local partBtnBkg = self:GetChild("SelectPanelBtn" .. i .. "Bkg", self.ownerWeaponSortPanel)
        if partBtnBkg then
          if i == index then
            partBtnBkg:Show()
          else
            partBtnBkg:Hide()
          end
        end
      end
    end
  end
end

function ShopCustomSkinLibView:HideOwnerWeaponSortTypePanel()
  if if_show_weapon() and not if_show_shop_weaponStyle() and self.ownerWeaponSortPanel then
    local sortTypePanel = self:GetChild("SelectPanel", self.ownerWeaponSortPanel)
    if sortTypePanel then
      self.bShowOwnerWeaponSortTypePanel = false
      sortTypePanel:Hide()
    end
  end
end

function ShopCustomSkinLibView:SetOwnerWeaponSortText(index)
  if self.ownerWeaponSortPanel then
    local sortTitle = self.define.weapon.weaponTypes[index].nameID
    self:GetChild("Text", self.ownerWeaponSortPanel):SetText(GetS(sortTitle))
    local icon = self.define.weapon.weaponTypes[index].icon
    self:GetChild("Icon", self.ownerWeaponSortPanel):SetTexUV(icon)
  end
end

function ShopCustomSkinLibView:ShowWeaponSkinDisplaySwitchState(cell)
  if cell then
    local state = getkv("weaponskinswitch") or 1
    local switchName = cell:GetName()
    local point = getglobal(switchName .. "Point")
    local uiName = switchName .. "Name"
    if state == 1 then
      point:SetPoint("right", switchName, "right", 0, 0)
      getglobal(uiName):SetText(GetS(21742))
    else
      point:SetPoint("left", switchName, "left", 0, 0)
      getglobal(uiName):SetText(GetS(21743))
    end
    getglobal(uiName):SetPoint("center", switchName .. "Point", "center", 0, 0)
    setkv("weaponskinswitch", state)
  end
end

function ShopCustomSkinLibView:ShowWeaponModel(weaponDef)
  if weaponDef and weaponDef.SkinID then
    local zipPath = string.format("data/http/weapon/2000_%d.zip", weaponDef.SkinID)
    local omodPath = string.format("2000_%d/%d.omod", weaponDef.SkinID, weaponDef.SkinID)
    local texPath = string.format("2000_%d/%d.png_", weaponDef.SkinID, weaponDef.SkinID)
    local resPath = string.format("2000_%d/%d.ent", weaponDef.SkinID, weaponDef.SkinID)
    local actor = UIActorBodyManager:getItemsBody(GetClientInfo():getDataDir() .. zipPath, omodPath, texPath, "__key2")
    if not gFunc_isStdioFileExist(zipPath) then
      local itemId = self.define.defaultModelItemID[weaponDef.EffectType] or 0
      actor = UIActorBodyManager:getItemsBody(itemId)
    end
    if actor then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.weaponModelview:detachActorBody()
      else
        actor:detachUIModelView(self.weaponModelview)
      end
      local weaponViewDef = self.define.weaponView
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.weaponModelview:attachActorBody(actor, 0, false)
      else
        actor:attachUIModelView(self.weaponModelview, 0, false)
      end
      actor:playCustomMotion(GetClientInfo():getDataDir() .. zipPath, resPath, true)
      self.weaponModelview:setCameraWidthFov(weaponViewDef.cameraWidthFov)
      self.weaponModelview:setCameraLookAt(weaponViewDef.cameraLookAt[1], weaponViewDef.cameraLookAt[2], weaponViewDef.cameraLookAt[3], weaponViewDef.cameraLookAt[4], weaponViewDef.cameraLookAt[5], weaponViewDef.cameraLookAt[6])
      local posX = weaponViewDef.actorPosition[1] or 0
      if weaponDef.EffectType == 2 or weaponDef.EffectType == 3 then
        posX = -30
      end
      self.weaponModelview:setActorPosition(posX, weaponViewDef.actorPosition[2] + weaponDef.Highly, weaponViewDef.actorPosition[3])
      self.weaponModelview:setRotateAngle(weaponViewDef.actorRotateAngle)
      local modleScale = weaponDef.Resize == 0 and weaponViewDef.actorScale or weaponDef.Resize
      actor:setScale(modleScale)
    end
  end
end

function ShopCustomSkinLibView:GetWeaponView()
  return self.weaponModelview
end

function ShopCustomSkinLibView:DetachWeaponModle()
  if not self.weaponModelview then
    return
  end
  local body = self.weaponModelview:getActorBody()
  body = tolua.cast(body, "ActorBody")
  if body then
    self.weaponModelview:detachActorBody(body)
  end
end

function ShopCustomSkinLibView:ShowWeaponResLoading(isShow)
  if isShow then
    self.weaponLoadingPanel:Show()
    self.weaponSortPanel:Hide()
    self.weaponPageText:Hide()
    self.weaponSearchBtn:Hide()
  else
    self.weaponLoadingPanel:Hide()
    self.weaponSortPanel:Show()
    self.weaponPageText:Show()
    self.weaponSearchBtn:Show()
  end
end

return ShopCustomSkinLibView
