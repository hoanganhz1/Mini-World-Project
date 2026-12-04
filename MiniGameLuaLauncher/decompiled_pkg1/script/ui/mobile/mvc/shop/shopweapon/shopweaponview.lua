local ShopWeaponView = Class("ShopWeaponView", ClassList.UIBaseView)

function ShopWeaponView:Create(param)
  return ClassList.ShopWeaponView.new(param)
end

function ShopWeaponView:Init()
  self.weaponPage = getglobal("ShopWeaponPage1")
  self.weaponSortPanel = getglobal("ShopWeaponPage1PartSort")
  self.weaponSearchPanel = getglobal("ShopWeaponPage1PartSearch")
  self.weaponSearchBtn = getglobal("ShopWeaponPage1PartSearchBtn")
  self.weaponLoadingPanel = getglobal("ShopWeaponPage1PartLoading")
  self.weaponPageText = getglobal("ShopWeaponPage1PartPageText")
  self.weaponNullTip = getglobal("ShopWeaponPage1PartNullTip")
  self.weaponListView = getglobal("ShopWeaponPage1PartListView")
  self.weaponName = getglobal("ShopWeaponPage1ActorName")
  self.weaponTag = getglobal("ShopWeaponPage1ActorTag")
  self.weaponLimit = getglobal("ShopWeaponPage1ActorLimitTime")
  self.weaponLimitText = getglobal("ShopWeaponPage1ActorLimitTimeTime")
  self.actorRoleRotateBtn = getglobal("ShopWeaponPage1ActorRoleRotateBtn")
  self.actorDetailBtn = getglobal("ShopWeaponPage1ActorDetailBtn")
  self.ownedWeaponPage = getglobal("ShopWeaponPage2")
  self.ownerWeaponListView = getglobal("ShopWeaponPage2ListView")
  self.weaponSkinSwitch = getglobal("ShopWeaponPage2WeaponSkinSwitch")
  self.weaponModelview = getglobal("ShopWeaponPage1ActorPanelView")
  self.weaponUseType = getglobal("ShopWeaponPage1ActorUseType")
  self.emptyTips = getglobal("ShopWeaponPage2EmptyTips")
  getglobal("ShopWeaponPage1PartWeaponEffectsBtnIcon"):SetTexture("ui/mobile/texture0/bigtex/icon_killeffect.png")
end

function ShopWeaponView:InitWeaponPage(tableType)
  local typeSliding
  if tableType == self.define.tabType.weaponSkinLib then
    typeSliding = self:GetChild("TypeSliding", self.weaponPage)
  else
    typeSliding = self:GetChild("TypeSliding", self.ownedWeaponPage)
  end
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
    if tableType == self.define.tabType.weaponSkinLib then
      aPartBtn:SetPoint("topright", "ShopWeaponPage1TypeSlidingPlane", "topright", self.define.weapon.offsetX, y)
    else
      aPartBtn:SetPoint("topright", "ShopWeaponPage2TypeSlidingPlane", "topright", self.define.weapon.offsetX, y)
    end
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
    end
  end
end

function ShopWeaponView:InitPage(tabType)
  self:InitWeaponPage(tabType)
  if tabType == self.define.tabType.ownedWeaponSkinLib then
    self:UpdateOwndeWeaponListView()
  end
end

function ShopWeaponView:ShowPage(tabType)
  self:GetChild("Page" .. tabType, self.root):Show()
end

function ShopWeaponView:HidePage(tabType)
  self:GetChild("Page" .. tabType, self.root):Hide()
end

function ShopWeaponView:UpdateTab(curTabType)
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

function ShopWeaponView:UpdateWeaponTypeTab(curPartTabType, tableType)
  local typeSliding
  if tableType == self.define.tabType.weaponSkinLib then
    typeSliding = self:GetChild("TypeSliding", self.weaponPage)
  else
    typeSliding = self:GetChild("TypeSliding", self.ownedWeaponPage)
  end
  for i = 1, #self.define.weapon.weaponTypes do
    local aPartType = self.define.weapon.weaponTypes[i]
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
      aPartCheckedIcon:SetSize(40, 40)
    else
      aPartName:Hide()
      aPartIcon:Show()
      aPartCheckedIcon:Hide()
      aPartNormal:Show()
      aPartChecked:Hide()
      if i ~= 1 then
        aPartIcon:SetSize(60, 60)
      end
    end
  end
end

function ShopWeaponView:SetWeaponSortText(curWeaponSortType)
  local sortTitle = self.define.weaponSort.text[curWeaponSortType]
  self:GetChild("Text", self.weaponSortPanel):SetText(sortTitle)
  for i = 1, #self.define.weaponSort.text do
    local sortTitle = self.define.weaponSort.text[i]
    self:GetChild("SelectPanelBtn" .. i .. "Text", self.weaponSortPanel):SetText(sortTitle)
  end
end

function ShopWeaponView:ShowWeaponNullTip(isShow)
  if isShow then
    if not self.weaponNullTip:IsShown() then
      self.weaponNullTip:Show()
    end
  elseif self.weaponNullTip:IsShown() then
    self.weaponNullTip:Hide()
  end
end

function ShopWeaponView:ShowActorDetailBtn(isShow)
  if isShow then
    if not self.actorDetailBtn:IsShown() then
      self.actorDetailBtn:Show()
    end
  elseif self.actorDetailBtn:IsShown() then
    self.actorDetailBtn:Hide()
  end
end

function ShopWeaponView:ShowWeaponSortTypePanel(curWeaponSortType)
  local sortTypePanel = self:GetChild("SelectPanel", self.weaponSortPanel)
  if sortTypePanel:IsShown() then
    sortTypePanel:Hide()
  else
    sortTypePanel:Show()
  end
  self:UpdateWeaponSortType(curWeaponSortType)
end

function ShopWeaponView:UpdateWeaponSortType(curWeaponSortType)
  for i = 1, #self.define.weaponSort.text do
    local partBtnBkg = getglobal("ShopWeaponPage1PartSortSelectPanelBtn" .. i .. "Bkg")
    if i == curWeaponSortType then
      partBtnBkg:Show()
    else
      partBtnBkg:Hide()
    end
  end
end

function ShopWeaponView:GetWeaponSearchPanelIsShow()
  return self.weaponSearchPanel:IsShown()
end

function ShopWeaponView:ShowWeaponSearchPanel()
  self.weaponSearchPanel:Show()
  self:GetChild("SelectPanel", self.weaponSortPanel):Hide()
  self.weaponSortPanel:Hide()
  self.weaponPageText:Hide()
end

function ShopWeaponView:HideWeaponSearchPanel()
  self.weaponSearchPanel:Hide()
  self.weaponSortPanel:Show()
  self.weaponPageText:Show()
end

function ShopWeaponView:GetWeaponSearchKeyText()
  local editBox = self:GetChild("Edit", self.weaponSearchPanel)
  return editBox:GetText()
end

function ShopWeaponView:UpdateWeaponPageIndex()
  local curPageIndex = self.weaponListView:GetCurPageIndex()
  local maxPageIndex = self.weaponListView:GetTotalPageIndex()
  self.weaponPageText:SetText(curPageIndex .. "/" .. maxPageIndex)
end

function ShopWeaponView:UpdateWeaponCell(index, skinWeaponDefs)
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

function ShopWeaponView:UpdateWeaponCellUI(cell, weaponDef, index)
  if weaponDef then
    self:UpdateWeaponCellIcon(cell, weaponDef)
    self:UpdateWeaponCellTag(cell, weaponDef)
    self:UpdateWeaponCellBtn(cell, weaponDef)
    self:UpdateWeaponCellCheck(cell, index)
    self:UpdateWeaponCellQuality(cell, weaponDef)
    self:UpdateWeaponCellExperience(cell, weaponDef)
  end
end

function ShopWeaponView:UpdateWeaponListView(isStatic)
  local isStatic = isStatic or false
  local listViewDef = self.define.weaponListView
  listViewDef.width = self.weaponListView:GetRealWidth2()
  listViewDef.height = self.weaponListView:GetRealHeight2() + 24
  self.weaponListView:initData(listViewDef.width, listViewDef.height, 0, listViewDef.cellCountOfRow, isStatic)
end

function ShopWeaponView:GetWeaponListView()
  return self.weaponListView
end

function ShopWeaponView:UpdateWeaponCellIcon(cell, weaponDef)
  local icon = self:GetChild("Icon", cell)
  if GetInst("ShopService"):CheckSkinWeaponRes(weaponDef.SkinID, icon) == 0 then
    local path = string.format(self.define.weaponSort.iconPath, weaponDef.Photo)
    icon:SetTexture(path)
  else
    icon:SetTexture(self.define.weaponSort.defaultIconPath)
  end
end

function ShopWeaponView:GetWeaponSaleState(weaponDef)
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

function ShopWeaponView:UpdateWeaponCellTag(cell, weaponDef)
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

function ShopWeaponView:UpdateWeaponSelectCheck(index, cellCount)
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

function ShopWeaponView:UpdateWeaponCellCheck(cell, index)
  local check = self:GetChild("Check", cell)
  if index == self.define.curWeaponIndex then
    check:Show()
  else
    check:Hide()
  end
end

function ShopWeaponView:UpdateWeaponCellExperience(cell, weaponDef)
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

function ShopWeaponView:UpdateWeaponCellBtn(cell, weaponDef)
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

function ShopWeaponView:UpdateBuyBtnInfo(cell, weaponDef)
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

function ShopWeaponView:UpdateLimitBuyState(weaponDef)
  if weaponDef.Tag == self.define.weaponTag.limit then
    self.weaponLimit:Show()
    local curTime = AccountManager:getSvrTime()
    if weaponDef.SellBeginTime and weaponDef.SellEndTime and weaponDef.SellBeginTime > 0 and weaponDef.SellEndTime > 0 then
      if curTime < weaponDef.SellBeginTime or curTime > weaponDef.SellEndTime then
        self.weaponLimitText:SetText(GetS(3157))
        self.weaponLimit:SetPoint("top", "ShopWeaponPage1ActorName", "bottom", 48, 4)
      else
        local limitTime = weaponDef.SellEndTime - curTime
        local day, hour, minute = GetDayTime(limitTime)
        self.weaponLimitText:SetText(GetS(612, day, hour, minute))
        self.weaponLimit:SetPoint("top", "ShopWeaponPage1ActorName", "bottom", 0, 4)
      end
    end
  else
    self.weaponLimit:Hide()
  end
end

function ShopWeaponView:UpdateWeaponSelectInfo(weaponDef)
  self.weaponName:SetText(weaponDef.Name)
  local width = self.weaponName:GetTextExtentWidth(weaponDef.Name)
  local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
  if 0 < weaponSkinTime then
    local leftTime = weaponSkinTime - AccountManager:getSvrTime()
    if 0 < leftTime then
      self.weaponTag:Show()
      self.weaponTag:SetPoint("left", "ShopWeaponPage1ActorName", "right", 15, -4)
    else
      self.weaponTag:Hide()
    end
  else
    self.weaponTag:Hide()
  end
  self:UpdateLimitBuyState(weaponDef)
  self:ShowWeaponModel(weaponDef)
  local a = GetS(self.define.weaponUseType[weaponDef.EffectType])
  self.weaponUseType:SetText(GetS(self.define.weaponUseType[weaponDef.EffectType]))
end

function ShopWeaponView:UpdateWeaponDisplayInfo(weaponDef)
  if not weaponDef then
    return
  end
  self.weaponName:SetText(weaponDef.Name)
  local width = self.weaponName:GetTextExtentWidth(weaponDef.Name)
  local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
  if 0 < weaponSkinTime then
    local leftTime = weaponSkinTime - AccountManager:getSvrTime()
    if 0 < leftTime then
      self.weaponTag:Show()
      self.weaponTag:SetPoint("left", "ShopWeaponPage1ActorName", "right", 15, -4)
    else
      self.weaponTag:Hide()
    end
  else
    self.weaponTag:Hide()
  end
  self:UpdateLimitBuyState(weaponDef)
  self:ShowWeaponModel(weaponDef)
  self.weaponUseType:SetText(GetS(self.define.weaponUseType[weaponDef.EffectType]))
end

function ShopWeaponView:UpdateWeaponCellQuality(cell, weaponDef)
  local bg = self:GetChild("Bg", cell)
  if self.define.weaponCellBg[weaponDef.Level] then
    bg:SetTexUV(self.define.weaponCellBg[weaponDef.Level])
  else
    bg:SetTexUV(self.define.weaponCellBg[1])
  end
end

function ShopWeaponView:CheckIsWeaponSkin(weaponData)
  if weaponData and type(weaponData) == "table" then
    for k, v in pairs(weaponData) do
      if v.seatType and v.seatType == 3 then
        return true
      end
    end
  end
  return false
end

function ShopWeaponView:UpdateOwndeWeaponListView(isStatic)
  local isStatic = isStatic or false
  local listViewDef = self.define.ownedWeaponListView
  local width = self.ownerWeaponListView:GetRealWidth2()
  local height = self.ownerWeaponListView:GetRealHeight2()
  self.ownerWeaponListView:initData(width, height, 0, listViewDef.cellCountOfRow, isStatic)
end

function ShopWeaponView:UpdateOwnedWeaponCell(index, weaponData)
  local index = index + 1
  local cell, uiIndex = self.ownerWeaponListView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.ownerWeaponListView:GetName() .. "Item" .. uiIndex
    local templateName = "ShopWeaponItemTemplate"
    local tableViewName = self.ownerWeaponListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  cell:SetClientID(index)
  self:UpdateWeaponItem(cell, weaponData[index])
  return cell
end

function ShopWeaponView:UpdateWeaponItem(cell, weaponDef)
  if weaponDef then
    local bg = self:GetChild("Bg", cell)
    if self.define.weaponCellBg[weaponDef.Level] then
      bg:SetTexUV(self.define.weaponCellBg[weaponDef.Level])
    else
      bg:SetTexUV(self.define.weaponCellBg[1])
    end
    local icon = self:GetChild("Icon", cell)
    local path = string.format(self.define.weaponSort.iconPath, weaponDef.Photo)
    icon:SetTexture(path)
    local useBtn = self:GetChild("UseBtn", cell)
    local cancelBtn = self:GetChild("CancelBtn", cell)
    local hasUseWeaponSkin = GetInst("ShopDataManager"):HasUseWeaponSkin(weaponDef.SkinID, weaponDef.EffectType)
    if hasUseWeaponSkin then
      cancelBtn:Show()
      useBtn:Hide()
    else
      useBtn:Show()
      cancelBtn:Hide()
    end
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
end

function ShopWeaponView:GetWeaponSkinSwitch()
  return self.weaponSkinSwitch
end

function ShopWeaponView:ShowWeaponSkinDisplaySwitchState()
  local state = getkv("weaponskinswitch") or 1
  local switchName = self.weaponSkinSwitch:GetName()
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

function ShopWeaponView:ShowWeaponModel(weaponDef)
  if weaponDef then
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
        self.weaponModelview:detachActorBody(actor)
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
      local modleScale = weaponDef.Resize
      if weaponDef.Resize and weaponDef.Resize == 0 then
        modleScale = weaponViewDef.actorScale
      end
      actor:setScale(modleScale)
    end
  end
end

function ShopWeaponView:GetWeaponView()
  return self.weaponModelview
end

function ShopWeaponView:DetachWeaponModle()
  if not self.weaponModelview then
    return
  end
  self.weaponModelview:detachActorBody()
end

function ShopWeaponView:ShowWeaponResLoading(isShow)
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

function ShopWeaponView:ShowEmptyTips(isShow)
  if isShow then
    self.emptyTips:Show()
  else
    self.emptyTips:Hide()
  end
end
