local HomelandBackpackView = Class("HomelandBackpackView", ClassList.UIBaseView)

function HomelandBackpackView:Create(param)
  return ClassList.HomelandBackpackView.new(param)
end

function HomelandBackpackView:Init()
  self.title = getglobal("HomelandBackpackBodyTitleName")
  self.top = getglobal("HomelandBackpackBody")
  self.miniCoin = self:GetChild("MyMiniCoin", self.top)
  self.miniCoinText = self:GetChild("Font", self.miniCoin)
  self.miniCoinAnim = self:GetChild("UvA", self.miniCoin)
  self.manorCoin = self:GetChild("MyManorCoin", self.top)
  self.manorCoinText = self:GetChild("Font", self.manorCoin)
  self.manorCoinAnim = self:GetChild("UvA", self.manorCoin)
  self.coinNumText = getglobal("HomelandBackpackBodyMiniCoinNum")
  self.shopBtn = getglobal("HomelandBackpackShopBtn")
  self.stashBtn = getglobal("HomelandBackpackStashBtn")
  self.sellBtn = getglobal("HomelandBackpackShortcutSellBtn")
  for i = 1, self.define.maxShortcutNum do
    self["shortcutGrid" .. i] = getglobal("HomelandBackpackShortcutGrid" .. i)
    self["shortcutGrid" .. i .. "Num"] = getglobal("HomelandBackpackShortcutGrid" .. i .. "Num")
    self["shortcutGrid" .. i .. "Check"] = getglobal("HomelandBackpackShortcutGrid" .. i .. "Check")
    self["shortcutGrid" .. i .. "Bkg"] = getglobal("HomelandBackpackShortcutGrid" .. i .. "Bkg")
    self["shortcutGrid" .. i .. "Icon"] = getglobal("HomelandBackpackShortcutGrid" .. i .. "Icon")
    self["shortcutGrid" .. i .. "Count"] = getglobal("HomelandBackpackShortcutGrid" .. i .. "Count")
    self["shortcutGrid" .. i .. "DurBkg"] = getglobal("HomelandBackpackShortcutGrid" .. i .. "DurBkg")
    self["shortcutGrid" .. i .. "Duration"] = getglobal("HomelandBackpackShortcutGrid" .. i .. "Duration")
    self["shortcutGrid" .. i .. "Ban"] = getglobal("HomelandBackpackShortcutGrid" .. i .. "Ban")
  end
  for i = 1, self.define.typeMaxNum do
    self["typeBtn" .. i] = getglobal("HomelandBackpackTypeBtn" .. i)
    self["typeBtn" .. i .. "Name"] = getglobal("HomelandBackpackTypeBtn" .. i .. "Name")
    self["typeBtn" .. i .. "CheckedName"] = getglobal("HomelandBackpackTypeBtn" .. i .. "CheckedName")
    self["typeBtn" .. i .. "CheckedBG"] = getglobal("HomelandBackpackTypeBtn" .. i .. "CheckedBG")
  end
  self.normalContent = getglobal("HomelandBackpackNormalContent")
  self.normalContentNull = getglobal("HomelandBackpackNormalContentNull")
  self.normalContentNullTitle = getglobal("HomelandBackpackNormalContentNullTitle")
  self.normalListview = getglobal("HomelandBackpackNormalBox")
  self.createTypeDetail = getglobal("HomelandBackpackNormalContentCreateTypeDetail")
  self.createTypeDetailPic = getglobal("HomelandBackpackNormalContentCreateTypeDetailPic")
  self.createTypeDetailPicBkg = getglobal("HomelandBackpackNormalContentCreateTypeDetailPicBkg")
  self.createTypeDetailScoreIcon = getglobal("HomelandBackpackNormalContentCreateTypeDetailScoreIcon")
  self.createTypeDetailScore = getglobal("HomelandBackpackNormalContentCreateTypeDetailScore")
  self.createTypeDetailBrand = getglobal("HomelandBackpackNormalContentCreateTypeDetailBrand")
  self.createTypeDetailSizeIcon = getglobal("HomelandBackpackNormalContentCreateTypeDetailSizeIcon")
  self.createTypeDetailSize = getglobal("HomelandBackpackNormalContentCreateTypeDetailSize")
  self.createTypeDetailBaseinfo1 = getglobal("HomelandBackpackNormalContentCreateTypeDetailBaseInfo1")
  self.createTypeDetailBaseinfo2 = getglobal("HomelandBackpackNormalContentCreateTypeDetailBaseInfo2")
  self.createTypeDetailBaseinfo3 = getglobal("HomelandBackpackNormalContentCreateTypeDetailBaseInfo3")
  self.createTypeDetailMemo = getglobal("HomelandBackpackNormalContentCreateTypeDetailMemo")
  self.createTypeDetailLine = getglobal("HomelandBackpackNormalContentCreateTypeDetailLine")
  self.createTypeDetailLottryFrame = getglobal("HomelandBackpackNormalContentCreateTypeDetailLotteryFrame")
  self.createTypeDetailUnlockFrame = getglobal("HomelandBackpackNormalContentCreateTypeDetailUnlockFrame")
  self.createTypeDetailBuyFrame = getglobal("HomelandBackpackNormalContentCreateTypeDetailBuyFrame")
  self.createTypeDetailBuyBtn = getglobal("HomelandBackpackNormalContentCreateTypeDetailBuyFrameBuyBtn")
  self.createTypeDetailBuyPriceIcon = getglobal("HomelandBackpackNormalContentCreateTypeDetailBuyFrameBuyBtnPriceIcon")
  self.createTypeDetailBuyPriceNum = getglobal("HomelandBackpackNormalContentCreateTypeDetailBuyFrameBuyBtnPriceNum")
  self.createTypeDetailBuyNum = getglobal("HomelandBackpackNormalContentCreateTypeDetailBuyFrameNumEdit")
  self.createTypeDetailBuyNumFont = getglobal("HomelandBackpackNormalContentCreateTypeDetailBuyFrameNumEditFont")
  self.createTypeDetailBuyNumDefault = getglobal("HomelandBackpackNormalContentCreateTypeDetailBuyFrameNumEditDefault")
  self.playTypeDetail = getglobal("HomelandBackpackNormalContentPlayTypeDetail")
  self.playTypeDetailPic = getglobal("HomelandBackpackNormalContentPlayTypeDetailPic")
  self.playTypeDetailLevel = getglobal("HomelandBackpackNormalContentPlayTypeDetailLevel")
  self.playTypeDetailItemName = getglobal("HomelandBackpackNormalContentPlayTypeDetailItemName")
  self.playTypeDetailQuality = getglobal("HomelandBackpackNormalContentPlayTypeDetailQuality")
  self.playTypeDetailPrice = getglobal("HomelandBackpackNormalContentPlayTypeDetailPrice")
  self.playTypeDetailPriceIcon = getglobal("HomelandBackpackNormalContentPlayTypeDetailPriceIcon")
  self.playTypeDetailPriceNum = getglobal("HomelandBackpackNormalContentPlayTypeDetailPriceNum")
  self.playTypeDetailMemo = getglobal("HomelandBackpackNormalContentPlayTypeDetailMemo")
  self.playTypeDetailUseFrame = getglobal("HomelandBackpackNormalContentPlayTypeDetailUseFrame")
  self.playTypeDetailUseFrameBtn = self:GetChild("UseBtn", self.playTypeDetailUseFrame)
  self.playTypeDetailUseFrameBtnName = self:GetChild("Name", self.playTypeDetailUseFrameBtn)
  for i = 1, self.define.subTypeMaxNum do
    self["subTypeBtn" .. i] = getglobal("HomelandBackpackNormalContentSubType" .. i)
    self["subTypeBtn" .. i .. "CheckedBG"] = getglobal("HomelandBackpackNormalContentSubType" .. i .. "CheckedBG")
    self["subTypeBtn" .. i .. "PushedBG"] = getglobal("HomelandBackpackNormalContentSubType" .. i .. "PushedBG")
    self["subTypeBtn" .. i .. "Title"] = getglobal("HomelandBackpackNormalContentSubType" .. i .. "Title")
  end
  self.blueprintContent = getglobal("HomelandBackpackBlueprintContent")
  self.blueprintContentNull = getglobal("HomelandBackpackBlueprintContentNull")
  self.blueprintContentNullTitle = getglobal("HomelandBackpackBlueprintContentNullTitle")
  self.blueprintListview = getglobal("HomelandBackpackBlueprintBox")
  self.blueprintDetail = getglobal("HomelandBackpackBlueprintContentDetail")
  self.blueprintDetailModelView = getglobal("HomelandBackpackBlueprintContentDetailModelView")
  self.blueprintDetailSize = getglobal("HomelandBackpackBlueprintContentDetailSize")
  self.blueprintDetailName = getglobal("HomelandBackpackBlueprintContentDetailName")
  self.blueprintDetailCount = getglobal("HomelandBackpackBlueprintContentDetailMaterialNum")
  self.detailMaterialListview = getglobal("HomelandBackpackBlueprintContentDetailMaterialBox")
  self.actorBody = nil
  self.playTypeDetailFreePetFrame = getglobal("HomelandBackpackNormalContentPlayTypeDetailFreePetFrame")
end

function HomelandBackpackView:InitViewShow()
  self.title:SetText(GetS(41480))
  for i = 1, self.define.maxShortcutNum do
    self["shortcutGrid" .. i]:SetPoint("topleft", "HomelandBackpackShortcut", "topleft", (i - 1) * 104 + 117, 8)
    self["shortcutGrid" .. i]:SetClientID(ClientBackpack:getShortcutStartIndex() + i)
    self["shortcutGrid" .. i .. "Num"]:SetText(i)
  end
end

function HomelandBackpackView:ShowMiniCoinAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.miniCoinText:GetText())
    local curNum = AccountManager:getAccountData():getMiniCoin()
    if lastNum < curNum then
      self.miniCoinAnim:SetUVAnimation(60, false)
    end
  end
end

function HomelandBackpackView:SetMiniCoinText(coinNum)
  self.miniCoinText:SetText(coinNum)
end

function HomelandBackpackView:ShowManorCoinAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.manorCoinText:GetText())
    local curNum = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    if lastNum < curNum then
      self.manorCoinAnim:SetUVAnimation(60, false)
    end
  end
end

function HomelandBackpackView:SetManorCoinText(manorCoinNum)
  self.manorCoinText:SetText(manorCoinNum)
end

function HomelandBackpackView:ChangeViewShow(backpackType, type, subType)
  self:UpdateTypeSelectState(backpackType, type)
  self:ShowContentType(backpackType, type)
  self:UpdateSubTypeSelectState(backpackType, type, subType)
end

function HomelandBackpackView:GetBackpackTypeDefineInfo(backpackType)
  local backpackTypeEnum = GetInst("HomeLandDataManager").define.backpackType
  if backpackType == backpackTypeEnum.CreateType then
    return self.define.BackpackCreateTypeInfo
  elseif backpackType == backpackTypeEnum.PlayType then
    return self.define.BackpackPlayTypeInfo
  end
  return {}
end

function HomelandBackpackView:ShowContentType(backpackType, type)
  local defineInfo = self:GetBackpackTypeDefineInfo(backpackType)
  if defineInfo.subTypeBtnNameList and #(defineInfo.subTypeBtnNameList[type] or {}) > 0 then
    self.normalContent:Show()
    self.blueprintContent:Hide()
  else
    self.normalContent:Hide()
    self.blueprintContent:Show()
  end
end

function HomelandBackpackView:checkCanShowSellBtn(backpackType, typeIndex)
  local backpackTypeEnum = GetInst("HomeLandDataManager").define.backpackType
  if backpackType ~= backpackTypeEnum.CreateType then
    return false
  end
  for k, v in pairs(self.define.ShowSellBtnTypeIndex or {}) do
    if v == typeIndex then
      return true
    end
  end
  return false
end

function HomelandBackpackView:UpdateExtEntryShow(backpackType, type)
  self.sellBtn:Hide()
  local backpackTypeEnum = GetInst("HomeLandDataManager").define.backpackType
  if backpackType == backpackTypeEnum.CreateType then
    self.shopBtn:Show()
    self.stashBtn:Hide()
    if self:checkCanShowSellBtn(backpackType, type) then
      self.sellBtn:Show()
    end
  elseif backpackType == backpackTypeEnum.PlayType then
    self.shopBtn:Hide()
    self.stashBtn:Show()
  end
end

function HomelandBackpackView:UpdateTypeSelectInfo(backpackType, type, subType, itemIdx, data, materialData)
  self:UpdateExtEntryShow(backpackType, type)
  self:UpdateSubTypeSelectInfo(backpackType, type, subType, itemIdx, data, materialData)
end

function HomelandBackpackView:UpdateSubTypeSelectInfo(backpackType, type, subType, itemIdx, data, materialData)
  data = data or {}
  local defineInfo = self:GetBackpackTypeDefineInfo(backpackType)
  if defineInfo.subTypeBtnNameList and #(defineInfo.subTypeBtnNameList[type] or {}) > 0 then
    self:UpdateNormalList(type, subType, data)
  else
    self:UpdateBlueprintList(type, subType, data)
  end
  local tmpData = data[itemIdx]
  self:UpdateSelectItem(backpackType, type, subType, itemIdx, tmpData, materialData)
end

function HomelandBackpackView:UpdateTypeSelectState(backpackType, type)
  local defineInfo = self:GetBackpackTypeDefineInfo(backpackType)
  for i = 1, self.define.typeMaxNum do
    if defineInfo.typeBtnNameList[i] then
      self["typeBtn" .. i]:Show()
      self["typeBtn" .. i .. "Name"]:SetText(defineInfo.typeBtnNameList[i])
      self["typeBtn" .. i .. "CheckedName"]:SetText(defineInfo.typeBtnNameList[i])
      if i == type then
        self["typeBtn" .. i .. "Name"]:Hide()
        self["typeBtn" .. i .. "CheckedName"]:Show()
        self["typeBtn" .. i .. "CheckedBG"]:Show()
      else
        self["typeBtn" .. i .. "Name"]:Show()
        self["typeBtn" .. i .. "CheckedName"]:Hide()
        self["typeBtn" .. i .. "CheckedBG"]:Hide()
      end
    else
      self["typeBtn" .. i]:Hide()
    end
  end
end

function HomelandBackpackView:HideAllSubTypeBtn(backpackType, type)
  local defineInfo = self:GetBackpackTypeDefineInfo(backpackType)
  if not defineInfo.subTypeBtnNameList or #(defineInfo.subTypeBtnNameList[type] or {}) <= 0 then
    return
  end
  for i = 1, self.define.subTypeMaxNum do
    self["subTypeBtn" .. i]:Hide()
  end
end

function HomelandBackpackView:UpdateSubTypeSelectState(backpackType, type, subType)
  local defineInfo = self:GetBackpackTypeDefineInfo(backpackType)
  if not defineInfo.subTypeBtnNameList or #(defineInfo.subTypeBtnNameList[type] or {}) <= 0 then
    return
  end
  for i = 1, self.define.subTypeMaxNum do
    if defineInfo.subTypeBtnNameList[type] and defineInfo.subTypeBtnNameList[type][i] then
      self["subTypeBtn" .. i]:Show()
      self["subTypeBtn" .. i .. "Title"]:SetText(defineInfo.subTypeBtnNameList[type][i])
      if i == subType then
        self["subTypeBtn" .. i .. "Title"]:SetTextColor(76, 76, 76)
        self["subTypeBtn" .. i .. "CheckedBG"]:Show()
        self["subTypeBtn" .. i .. "PushedBG"]:Hide()
      else
        self["subTypeBtn" .. i .. "Title"]:SetTextColor(191, 228, 227)
        self["subTypeBtn" .. i .. "CheckedBG"]:Hide()
        self["subTypeBtn" .. i .. "PushedBG"]:Show()
      end
    else
      self["subTypeBtn" .. i]:Hide()
    end
  end
end

function HomelandBackpackView:UpdateNormalList(type, subType, data)
  if not data or not next(data) then
    self.normalContentNull:Show()
    self.normalContentNullTitle:Show()
  else
    self.normalContentNull:Hide()
    self.normalContentNullTitle:Hide()
  end
  local row = math.ceil(#(data or {}) / self.define.NormalBoxColumn)
  local listWidth = self.normalListview:GetRealWidth2()
  local listHeight = self.normalListview:GetRealHeight2()
  self.normalListview:initData(listWidth, listHeight, row, self.define.NormalBoxColumn, false)
end

function HomelandBackpackView:UpdateBlueprintList(type, subType, data)
  if not data or not next(data) then
    self.blueprintContentNull:Show()
    self.blueprintContentNullTitle:Show()
  else
    self.blueprintContentNull:Hide()
    self.blueprintContentNullTitle:Hide()
  end
  local row = math.ceil(#(data or {}) / self.define.BlueprintBoxColumn)
  local listWidth = self.blueprintListview:GetRealWidth2()
  local listHeight = self.blueprintListview:GetRealHeight2()
  self.blueprintListview:initData(listWidth, listHeight, row, self.define.BlueprintBoxColumn, false)
end

function HomelandBackpackView:UpdateCreateTypeDetail(data)
  if not data or not next(data) then
    self.createTypeDetail:Hide()
    return
  end
  self.createTypeDetail:Show()
  self.playTypeDetail:Hide()
  SetItemIcon(self.createTypeDetailPic, data.id)
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", data.id)
  if homeItemDef then
    self.createTypeDetailPicBkg:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
    if homeItemDef.Quality == 3 then
      self.createTypeDetailPicBkg:SetTexUV("board_tips_icon_o")
    elseif homeItemDef.Quality == 2 then
      self.createTypeDetailPicBkg:SetTexUV("board_tips_icon_v")
    elseif homeItemDef.Quality == 1 then
      self.createTypeDetailPicBkg:SetTexUV("board_tips_icon_b")
    else
      self.createTypeDetailPicBkg:SetTexUV("board_tips_icon")
    end
    if homeItemDef.HomeScore and homeItemDef.HomeScore > 0 then
      self.createTypeDetailScoreIcon:Show()
      self.createTypeDetailScore:Show()
      self.createTypeDetailScore:SetText(homeItemDef.HomeScore)
    else
      self.createTypeDetailScoreIcon:Hide()
      self.createTypeDetailScore:Hide()
    end
    local find, v1, _, _ = GetInst("HomeLandConfig"):findFunctionInfoByHomeItemData(homeItemDef, GetInst("HomeLandConfig").define.functionIdCfg.Mineral)
    if find then
      self.createTypeDetailSizeIcon:Show()
      self.createTypeDetailSize:Show()
      self.createTypeDetailSize:SetText(v1)
    else
      self.createTypeDetailSizeIcon:Hide()
      self.createTypeDetailSize:Hide()
    end
    local itemDef = ItemDefCsv:get(data.id)
    itemDef = itemDef or ItemDefCsv:get(11328) or {}
    local infoList = {}
    table.insert(infoList, GetS(41082) .. "\t#c3d4546" .. (itemDef.Name or "") .. "#n")
    local qualityColor = GetInst("HomeLandConfig"):GetQualityColor(homeItemDef.Quality)
    local qualityName = GetInst("HomeLandConfig"):GetQualityName(homeItemDef.Quality)
    table.insert(infoList, GetS(41083) .. "\t" .. qualityColor .. qualityName .. "#n")
    if homeItemDef.Series ~= 0 then
      table.insert(infoList, GetS(41084) .. "\t#c3d4546" .. GetS(homeItemDef.Series) .. "#n")
    end
    for i = 1, 3 do
      if infoList[i] then
        self["createTypeDetailBaseinfo" .. i]:Show()
        self["createTypeDetailBaseinfo" .. i]:SetText(infoList[i], 77, 112, 117)
      else
        self["createTypeDetailBaseinfo" .. i]:Hide()
      end
    end
    if 0 < string.len(homeItemDef.Brand) then
      self.createTypeDetailBrand:Show()
      self.createTypeDetailBrand:SetTexture(getHomeLandRelTexturePath(homeItemDef.Brand))
    else
      self.createTypeDetailBrand:Hide()
    end
    local desc = itemDef.Desc or ""
    local ReplaceString = homeItemDef.ReplaceString
    if type(ReplaceString) == "string" and 0 < string.len(ReplaceString) then
      local strId = tonumber(ReplaceString)
      if strId then
        local text = GetS(strId)
        if text then
          desc = text
        end
      end
    end
    self.createTypeDetailMemo:SetText(desc, 101, 116, 118)
    self:ShowCreateTypeFuncDetail(data)
  end
end

function HomelandBackpackView:ShowCreateTypeFuncDetail(data)
  self.createTypeDetailLine:Show()
  local functionIdCfgEnum = GetInst("HomeLandConfig").define.functionIdCfg
  local find, v1, v2, v3, v4 = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.id, functionIdCfgEnum.Jump)
  if find then
    self.createTypeDetailLottryFrame:Show()
    self.createTypeDetailUnlockFrame:Hide()
    self.createTypeDetailBuyFrame:Hide()
    self.createTypeDetailLine:SetPoint("bottom", self.createTypeDetail:GetName(), "bottom", 0, -78)
    return
  end
  find, v1, v2, v3, v4 = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.id, functionIdCfgEnum.Unlock)
  if find then
    local isUnlock = isItemUnlockByItemId(data.id)
    if not isUnlock then
      self.createTypeDetailLottryFrame:Hide()
      self.createTypeDetailUnlockFrame:Show()
      self.createTypeDetailBuyFrame:Hide()
      self.createTypeDetailLine:SetPoint("bottom", self.createTypeDetail:GetName(), "bottom", 0, -78)
      local mIcon = self:GetChild("UnlockBtnMaterialIcon", self.createTypeDetailUnlockFrame)
      local mNum = self:GetChild("UnlockBtnMaterialNum", self.createTypeDetailUnlockFrame)
      local itemUnlockData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemUnlockDef", data.id) or {}
      local costId = itemUnlockData.CostItemID or 0
      local costNum = itemUnlockData.CostNum or 0
      local costType = itemUnlockData.CostType or 0
      local costPlace = itemUnlockData.CostPlace or 0
      homelandFrameCostIconDeal(mIcon, costType, costId)
      local hasNum = GetInst("HomeLandDataManager"):GetUnlockCostHasNum(costType, costId, costPlace)
      local numTxt = hasNum .. "/" .. costNum
      mNum:SetText(numTxt)
      return
    end
  end
  find, v1, v2, v3, v4 = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.id, functionIdCfgEnum.Buy)
  if find then
    self.createTypeDetailLottryFrame:Hide()
    self.createTypeDetailUnlockFrame:Hide()
    self.createTypeDetailBuyFrame:Show()
    self.createTypeDetailLine:SetPoint("bottom", self.createTypeDetail:GetName(), "bottom", 0, -110)
    self.createTypeDetailBuyNum:SetEditMethod(2)
    self.createTypeDetailBuyNumFont:Hide()
    self.createTypeDetailBuyNumDefault:Hide()
    self:SetCreateTypeDetailBuyFrameBuyNum(1)
    homelandFrameCostIconDeal(self.createTypeDetailBuyPriceIcon, tonumber(v1), tonumber(v2))
    local buyNum = tonumber(self:GetCreateTypeDetailBuyFrameBuyNum())
    self.createTypeDetailBuyPriceNum:SetText(tonumber(v3) * buyNum)
    local textw = self.createTypeDetailBuyPriceNum:GetTextExtentWidth(self.createTypeDetailBuyPriceNum:GetText())
    self.createTypeDetailBuyPriceIcon:SetPoint("center", self.createTypeDetailBuyBtn:GetName(), "center", -textw / 2 - 1, 0)
    self.createTypeDetailBuyPriceNum:SetPoint("left", self.createTypeDetailBuyPriceIcon:GetName(), "right", 2, 0)
    return
  end
  self.createTypeDetailLottryFrame:Hide()
  self.createTypeDetailUnlockFrame:Hide()
  self.createTypeDetailBuyFrame:Hide()
  self.createTypeDetailLine:Hide()
end

function HomelandBackpackView:GetCreateTypeDetailBuyFrameBuyNum()
  return self.createTypeDetailBuyNum:GetText()
end

function HomelandBackpackView:SetCreateTypeDetailBuyFrameBuyNum(num)
  self.createTypeDetailBuyNum:SetText(num)
end

function HomelandBackpackView:SetCreateTypeDetailBuyPriceNum(num)
  self.createTypeDetailBuyPriceNum:SetText(num)
  local textw = self.createTypeDetailBuyPriceNum:GetTextExtentWidth(self.createTypeDetailBuyPriceNum:GetText())
  self.createTypeDetailBuyPriceIcon:SetPoint("center", self.createTypeDetailBuyBtn:GetName(), "center", -textw / 2 - 1, 0)
  self.createTypeDetailBuyPriceNum:SetPoint("left", self.createTypeDetailBuyPriceIcon:GetName(), "right", 2, 0)
end

function HomelandBackpackView:UpdatePlayTypeDetail(data)
  self.createTypeDetail:Hide()
  self.playTypeDetail:Show()
  if not data or not next(data) then
    self.playTypeDetailPic:Hide()
    self.playTypeDetailItemName:Hide()
    self.playTypeDetailQuality:Hide()
    self.playTypeDetailPrice:Hide()
    self.playTypeDetailPriceIcon:Hide()
    self.playTypeDetailPriceNum:Hide()
    self.playTypeDetailMemo:Hide()
    self.playTypeDetailUseFrame:Hide()
    self.playTypeDetailFreePetFrame:Hide()
    return
  end
  self.playTypeDetailPic:Show()
  self.playTypeDetailItemName:Show()
  self.playTypeDetailQuality:Show()
  self.playTypeDetailPrice:Show()
  self.playTypeDetailPriceIcon:Show()
  self.playTypeDetailPriceNum:Show()
  self.playTypeDetailMemo:Show()
  local itemId = data.item_id or data.id
  SetItemIcon(self.playTypeDetailPic, itemId)
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
  if homeItemDef then
    local itemDef = ItemDefCsv:get(itemId)
    itemDef = itemDef or ItemDefCsv:get(11328) or {}
    self.playTypeDetailItemName:SetText(itemDef.Name or "")
    local qualityColor = GetInst("HomeLandConfig"):GetQualityColor(homeItemDef.Quality)
    local qualityName = GetInst("HomeLandConfig"):GetQualityName(homeItemDef.Quality)
    local qualityText = qualityColor .. qualityName .. "#n"
    self.playTypeDetailQuality:SetText(qualityText, 101, 116, 118)
    homelandFrameCostIconDeal(self.playTypeDetailPriceIcon, homeItemDef.SellType)
    self.playTypeDetailPriceNum:SetText(homeItemDef.SellNum)
    local desc = itemDef.Desc or ""
    local ReplaceString = homeItemDef.ReplaceString
    if type(ReplaceString) == "string" and string.len(ReplaceString) > 0 then
      local strId = tonumber(ReplaceString)
      if strId then
        local text = GetS(strId)
        if text then
          desc = text
        end
      end
    end
    self.playTypeDetailMemo:SetText(desc, 101, 116, 118)
    local functionIdCfgEnum = GetInst("HomeLandConfig").define.functionIdCfg
    if GetInst("HomeLandConfig"):findHomeItemFunctionInfo(itemId, functionIdCfgEnum.GetPet) then
      self.playTypeDetailUseFrameBtnName:SetText(GetS(186))
      self.playTypeDetailUseFrame:Show()
      self.playTypeDetailFreePetFrame:Show()
    elseif GetInst("HomeLandConfig"):findHomeItemFunctionInfo(itemId, functionIdCfgEnum.UnlockRecipe) or GetInst("HomeLandConfig"):findHomeItemFunctionInfo(itemId, functionIdCfgEnum.GetItem) then
      self.playTypeDetailUseFrameBtnName:SetText(GetS(41861))
      self.playTypeDetailUseFrame:Show()
      self.playTypeDetailFreePetFrame:Hide()
    else
      self.playTypeDetailUseFrame:Hide()
      self.playTypeDetailFreePetFrame:Hide()
    end
  end
end

function HomelandBackpackView:UpdateBlueprintDetail(data, materialData)
  if not (data and next(data)) or data.showAddFlag then
    return
  end
  if self.actorBody and self.blueprintDetailModelView then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.blueprintDetailModelView:detachActorBody(self.actorBody)
    else
      self.actorBody:detachUIModelView(self.blueprintDetailModelView)
    end
  end
  local find, filePath = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.id, GetInst("HomeLandConfig").define.functionIdCfg.Blueprint)
  if find and string.len(filePath) > 0 then
    self.actorBody = BluePrintMgr:getUIActorBody(filePath)
    if self.actorBody then
      self.blueprintDetailModelView:Show()
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.blueprintDetailModelView:attachActorBody(self.actorBody)
      else
        self.actorBody:attachUIModelView(self.blueprintDetailModelView)
      end
      self.actorBody:setScale(5)
    else
      self.blueprintDetailModelView:Hide()
    end
    local info = BluePrintMgr:getBluePrintInfo(filePath)
    local authname = info.authname
    local bpname = info.bpname
    local x = info.dimX
    local y = info.dimY
    local z = info.dimZ
    self.blueprintDetailSize:SetText(x .. "x" .. y .. "x" .. z)
    local hasNum = 0
    local material
    local functionIdCfg = GetInst("HomeLandConfig").define.functionIdCfg
    for k, v in pairs(materialData or {}) do
      if GetInst("HomeLandConfig"):findHomeItemFunctionInfo(v.id, functionIdCfg.UnLimitUse) then
        hasNum = hasNum + 1
      elseif not GetInst("HomeLandConfig"):findHomeItemFunctionInfo(v.id, functionIdCfg.Unlock) or isItemUnlockByItemId(v.id) then
        local num = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(v.id)
        if num >= v.num then
          hasNum = hasNum + 1
        end
      end
    end
    local totalNum = #(materialData or {})
    local countTxt = GetS(9303) .. "(#cef2d2d" .. hasNum .. "#n/" .. totalNum .. "):"
    self.blueprintDetailCount:SetText(countTxt, 77, 112, 117)
  else
    self.blueprintDetailModelView:Hide()
    self.blueprintDetailSize:SetText("0x0x0")
    local countTxt = GetS(9303) .. "(0/0):"
    self.blueprintDetailCount:SetText(countTxt, 77, 112, 117)
  end
  local itemDef = ItemDefCsv:get(data.id)
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", data.id)
  if itemDef and homeItemDef then
    self.blueprintDetailName:SetText(GetS(41082) .. "\t#c3d4546" .. itemDef.Name .. "#n", 77, 112, 117)
  else
    self.blueprintDetailName:SetText(GetS(41082) .. "\tnull", 77, 112, 117)
  end
end

function HomelandBackpackView:UpdateSelectNormalItem(backpackType, itemIdx, data)
  local backpackTypeEnum = GetInst("HomeLandDataManager").define.backpackType
  if backpackType == backpackTypeEnum.CreateType then
    self:UpdateCreateTypeDetail(data)
  elseif backpackType == backpackTypeEnum.PlayType then
    self:UpdatePlayTypeDetail(data)
  end
end

function HomelandBackpackView:UpdateSelectBlueprintItem(itemIdx, data, materialData)
  local row = math.ceil(#(materialData or {}) / self.define.MaterialBoxColumn)
  local listWidth = self.detailMaterialListview:GetRealWidth2()
  local listHeight = self.detailMaterialListview:GetRealHeight2()
  self.detailMaterialListview:initData(listWidth, listHeight, row, self.define.MaterialBoxColumn, false)
  self:UpdateBlueprintDetail(data, materialData)
end

function HomelandBackpackView:UpdateSelectItem(backpackType, type, subType, itemIdx, data, materialData)
  local defineInfo = self:GetBackpackTypeDefineInfo(backpackType)
  if defineInfo.subTypeBtnNameList and #(defineInfo.subTypeBtnNameList[type] or {}) > 0 then
    self:ShowSelectItem(backpackType, type, itemIdx, true)
    self:UpdateSelectNormalItem(backpackType, itemIdx, data)
  else
    self:ShowSelectItem(backpackType, type, itemIdx, true)
    self:UpdateSelectBlueprintItem(itemIdx, data, materialData)
  end
end

function HomelandBackpackView:ShowSelectItem(backpackType, type, itemIdx, show)
  local listView
  local defineInfo = self:GetBackpackTypeDefineInfo(backpackType)
  if defineInfo.subTypeBtnNameList and #(defineInfo.subTypeBtnNameList[type] or {}) > 0 then
    listView = self.normalListview
  else
    listView = self.blueprintListview
  end
  local cell = listView:cellAtIndex(itemIdx - 1)
  if cell then
    local check = self:GetChild("Check", cell)
    if show then
      check:Show()
    else
      check:Hide()
    end
  end
end

function HomelandBackpackView:UpdateShortcuts()
  for i = 1, self.define.maxShortcutNum do
    local index = ClientBackpack:getShortcutStartIndex() + i - 1
    self:UpdateOneShortcut(index)
  end
end

function HomelandBackpackView:UpdateOneShortcut(grid_index)
  local idx = grid_index + 1 - ClientBackpack:getShortcutStartIndex()
  local ShortcutGridBkg = self["shortcutGrid" .. idx .. "Bkg"]
  local ShortcutIcon = self["shortcutGrid" .. idx .. "Icon"]
  local ShortcutNum = self["shortcutGrid" .. idx .. "Count"]
  local ShortDurBkg = self["shortcutGrid" .. idx .. "DurBkg"]
  local ShortDur = self["shortcutGrid" .. idx .. "Duration"]
  local maxDuration = 0
  local itemId = ClientBackpack:getGridItem(grid_index)
  local itemSid = ClientBackpack:getGridSidStr(grid_index)
  if 0 < itemId then
    local itemData = GetInst("HomeLandDataManager"):GetBackpackItemByItemIdAndSid(itemId, itemSid) or {}
    local extData = itemData.goods_extend
    if extData and extData.max_durability_value and extData.now_durability_value then
      maxDuration = extData.max_durability_value
      if CurMainPlayer and ClientBackpack then
        local grid = CurMainPlayer:getBackPack():index2Grid(grid_index)
        if grid then
          grid:setDuration(extData.now_durability_value)
        end
      end
    end
  end
  UpdateGridContent(ShortcutIcon, ShortcutNum, ShortDurBkg, ShortDur, grid_index, maxDuration)
  local ban = self["shortcutGrid" .. idx .. "Ban"]
  CheckItemIsBan(grid_index, ban, ShortcutIcon)
end

function HomelandBackpackView:GetShortcutItemName(i)
  if self["shortcutGrid" .. i] then
    return self["shortcutGrid" .. i]:GetName()
  end
  return nil
end

function HomelandBackpackView:SetShortcutGridCheck(index)
  for i = 1, self.define.maxShortcutNum do
    if i == index then
      self["shortcutGrid" .. i .. "Check"]:Show()
    else
      self["shortcutGrid" .. i .. "Check"]:Hide()
    end
  end
end

function HomelandBackpackView:getSubTypeBtn(firstType, subType, backpackType)
  local defineInfo = self:GetBackpackTypeDefineInfo(backpackType)
  local subTypeId = 0
  if defineInfo.subTypeIdList[firstType] and defineInfo.subTypeIdList[firstType][subType] and defineInfo.subTypeIdList[firstType][subType][1] then
    subTypeId = defineInfo.subTypeIdList[firstType][subType][1]
  end
  return self["subTypeBtn" .. tostring(subType)], subTypeId
end

function HomelandBackpackView:UpdateNormalBoxPartCellInfo(index, data, itemIdx, cell)
  if not data or not next(data) then
    cell:Hide()
    return
  end
  cell:SetClientUserData(0, 0)
  local bkg = self:GetChild("Bkg", cell)
  local icon = self:GetChild("Icon", cell)
  local count = self:GetChild("Count", cell)
  local durBkg = self:GetChild("DurBkg", cell)
  local duration = self:GetChild("Duration", cell)
  local ban = self:GetChild("Ban", cell)
  local check = self:GetChild("Check", cell)
  local quality = self:GetChild("Quality", cell)
  local level = self:GetChild("Level", cell)
  local unlock = self:GetChild("Unlock", cell)
  local unlockPro = self:GetChild("Pro", unlock)
  local unlockLock = self:GetChild("Lock", unlock)
  local unlockCount = self:GetChild("Count", unlock)
  local id = data.id or data.item_id
  local num = data.num or data.goods_num
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", id)
  if homeItemDef then
    bkg:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
    if homeItemDef.Quality == 3 then
      bkg:SetTexUV("img_icon_lignt_o")
    elseif homeItemDef.Quality == 2 then
      bkg:SetTexUV("img_icon_lignt_v")
    elseif homeItemDef.Quality == 1 then
      bkg:SetTexUV("img_icon_lignt_b")
    else
      bkg:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
      bkg:SetTexUV("img_icon_lignt")
    end
  end
  if index == itemIdx then
    check:Show()
  else
    check:Hide()
  end
  cell:SetClientUserData(0, id)
  icon:SetGray(false)
  SetItemIcon(icon, id)
  local functionIdCfg = GetInst("HomeLandConfig").define.functionIdCfg
  local isUnlimit = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(id, functionIdCfg.UnLimitUse)
  if isUnlimit then
    count:SetText("\226\136\158")
  else
    count:SetText(num)
  end
  if num <= 0 or not isItemUnlockByItemId(id) then
    icon:SetGray(true)
  end
  level:Hide()
  local extData = data.goods_extend
  if extData and extData.max_durability_value and extData.now_durability_value then
    if extData.max_durability_value == extData.now_durability_value then
      durBkg:Hide()
      duration:Hide()
    else
      durBkg:Show()
      duration:Show()
      local durVal = extData.now_durability_value / extData.max_durability_value
      local fullWidth = 50
      if GetClientInfo():isMobile() then
        fullWidth = 73
      end
      durBkg:SetWidth(fullWidth)
      duration:SetWidth(fullWidth * durVal)
      if 0.8 < durVal then
        duration:SetColor(0, 255, 0)
      elseif 0.6 < durVal then
        duration:SetColor(0, 128, 0)
      elseif 0.4 < durVal then
        duration:SetColor(128, 128, 0)
      elseif 0.2 < durVal then
        duration:SetColor(255, 255, 0)
      else
        duration:SetColor(255, 0, 0)
      end
    end
  else
    durBkg:Hide()
    duration:Hide()
  end
end

function HomelandBackpackView:UpdateNormalBoxPartCell_UI(index, itemIdx, data)
  local index = index + 1
  local templateName = "HomelandNormalGridButtonTemplate"
  local cell, uiIndex = self.normalListview:dequeueCell(0)
  if cell == nil then
    local tableViewName = self.normalListview:GetName()
    local itemName = tableViewName .. "Btn" .. uiIndex
    cell = UIFrameMgr:CreateFrameByTemplate("Button", itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateNormalBoxPartCellInfo(index, data, itemIdx, cell)
  return cell
end

function HomelandBackpackView:UpdateBlueprintBoxPartCellInfo(index, data, itemIdx, cell)
  if not data or not next(data) then
    cell:Hide()
    return
  end
  local icon = self:GetChild("Icon", cell)
  local addFlag = self:GetChild("AddFlag", cell)
  local name = self:GetChild("Name", cell)
  local count = self:GetChild("Count", cell)
  local check = self:GetChild("Check", cell)
  local unlock = self:GetChild("Unlock", cell)
  local unlockPro = self:GetChild("Pro", unlock)
  local unlockLock = self:GetChild("Lock", unlock)
  local unlockCount = self:GetChild("Count", unlock)
  count:Hide()
  if data.showAddFlag then
    icon:Hide()
    addFlag:Show()
    check:Hide()
    name:Show()
    name:SetText(GetS(41477))
    return
  end
  icon:Show()
  addFlag:Hide()
  if index == itemIdx then
    check:Show()
  else
    check:Hide()
  end
  SetItemIcon(icon, data.id)
  local itemDef = ItemDefCsv:get(data.id)
  if itemDef then
    name:SetText(itemDef.Name)
  end
end

function HomelandBackpackView:UpdateBlueprintBoxPartCell_UI(index, itemIdx, data)
  local index = index + 1
  local templateName = "HomelandBlueprintGridButtonTemplate"
  local cell, uiIndex = self.blueprintListview:dequeueCell(0)
  if cell == nil then
    local tableViewName = self.blueprintListview:GetName()
    local itemName = tableViewName .. "Btn" .. uiIndex
    cell = UIFrameMgr:CreateFrameByTemplate("Button", itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateBlueprintBoxPartCellInfo(index, data, itemIdx, cell)
  return cell
end

function HomelandBackpackView:UpdateMaterialBoxPartCellInfo(index, data, cell)
  if not data or not next(data) then
    cell:Hide()
    return
  end
  local icon = self:GetChild("Icon", cell)
  local moreIcon = self:GetChild("MoreIcon", cell)
  local name = self:GetChild("Name", cell)
  local count = self:GetChild("Count", cell)
  if data.id == -1 then
    icon:Hide()
    count:Hide()
    moreIcon:Show()
  else
    icon:SetGray(false)
    icon:Show()
    count:Show()
    moreIcon:Hide()
    SetItemIcon(icon, data.id)
    local functionIdCfg = GetInst("HomeLandConfig").define.functionIdCfg
    local isUnlimit = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.id, functionIdCfg.UnLimitUse)
    if not isUnlimit then
      local hasNum = getStuffRealNumByHomeLandBackpack(data.id, data.num)
      if hasNum >= data.num then
        count:SetText("#cFFFFFF" .. tostring(hasNum) .. "#n/#cFFFFFF" .. tostring(data.num))
      else
        count:SetText("#cff3d2b" .. tostring(hasNum) .. "#n/#cFFFFFF" .. tostring(data.num))
      end
      if data.num <= 0 or not isItemUnlockByItemId(data.id) then
        icon:SetGray(true)
      end
    else
      count:SetText("")
    end
  end
end

function HomelandBackpackView:UpdateMaterialBoxPartCell_UI(index, data)
  local index = index + 1
  local templateName = "HomelandMaterialGridButtonTemplate"
  local cell, uiIndex = self.detailMaterialListview:dequeueCell(0)
  if cell == nil then
    local tableViewName = self.detailMaterialListview:GetName()
    local itemName = tableViewName .. "Btn" .. uiIndex
    cell = UIFrameMgr:CreateFrameByTemplate("Button", itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateMaterialBoxPartCellInfo(index, data, cell)
  return cell
end

function HomelandBackpackView:ListviewscrollTo(itemIdx)
  local cell = self.normalListview:cellAtIndex(itemIdx - 1)
  if cell then
    local OffsetY = cell:GetAnchorOffsetY()
    self.normalListview:scrollTo(-OffsetY + 10)
  else
    local Column = self.define.NormalBoxColumn
    local startIdx = (itemIdx - 1) / Column * Column
    local endIdx = startIdx + 44
    for i = startIdx, endIdx do
      self.normalListview:updateCellAtIndex(i)
    end
    local cell = self.normalListview:cellAtIndex(itemIdx - 1)
    if cell then
      local OffsetY = cell:GetAnchorOffsetY()
      self.normalListview:scrollTo(-OffsetY + 10)
    end
  end
end

function HomelandBackpackBlueprintContentDetailMaterialBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackBlueprintContentDetailMaterialBox_tableCellAtIndex(tableView, index)
end

function HomelandBackpackBlueprintContentDetailMaterialBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackBlueprintContentDetailMaterialBox_numberOfCellsInTableView(tableView)
end

function HomelandBackpackBlueprintContentDetailMaterialBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackBlueprintContentDetailMaterialBox_tableCellSizeForIndex(tableView, index)
end

function HomelandBackpackBlueprintContentDetailMaterialBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackBlueprintContentDetailMaterialBox_tableCellWillRecycle(tableView, cell)
end

function HomelandBackpackNormalBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackNormalBox_tableCellAtIndex(tableView, index)
end

function HomelandBackpackNormalBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackNormalBox_numberOfCellsInTableView(tableView)
end

function HomelandBackpackNormalBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackNormalBox_tableCellSizeForIndex(tableView, index)
end

function HomelandBackpackNormalBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackNormalBox_tableCellWillRecycle(tableView, cell)
end

function HomelandBackpackBlueprintBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackBlueprintBox_tableCellAtIndex(tableView, index)
end

function HomelandBackpackBlueprintBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackBlueprintBox_numberOfCellsInTableView(tableView)
end

function HomelandBackpackBlueprintBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackBlueprintBox_tableCellSizeForIndex(tableView, index)
end

function HomelandBackpackBlueprintBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackBlueprintBox_tableCellWillRecycle(tableView, cell)
end
