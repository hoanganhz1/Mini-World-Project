local ResourceShopItemDetailView = Class("ResourceShopItemDetailView", ClassList.UIBaseView)

function ResourceShopItemDetailView:Create(param)
  return ClassList.ResourceShopItemDetailView.new(param)
end

function ResourceShopItemDetailView:Init()
  self.topPanel = getglobal("ResourceShopItemDetailTop")
  self.centerPanel = getglobal("ResourceShopItemDetailCenter")
  self.bottomPanel = getglobal("ResourceShopItemDetailBottom")
  self.selectTagView = getglobal("ResourceShopItemDetailSelectTag")
  self.selectCostView = getglobal("ResourceShopItemDetailSelectCostType")
  self.downPanel = getglobal("ResourceShopItemDetailCenterSlidingDownPanel")
  self.selectCost = {}
  self.selectCost.isInitCostView = false
  self.templates = {}
  self.tagTitles = {}
  self.tags = {}
  self.posY = 0
  self.offsetY = 30
  self.pluginPosY = 0
  self.pluginItems = {}
end

function ResourceShopItemDetailView:CreateTemplates()
  for k, v in pairs(self.define.templateType) do
    if k ~= "none" then
      self:CreateCenterTemplate(k, v)
    end
  end
end

function ResourceShopItemDetailView:HideTemplates()
  for k, v in pairs(self.define.templateType) do
    if k ~= "none" then
      self:HideCenterTemplate(k, v)
    end
  end
end

function ResourceShopItemDetailView:CreateCenterTemplate(suffixName, suffixIndex)
  local typeName = "Frame"
  local templateName = "ResourceShopItemDetail_" .. suffixName
  local parentName = self.centerPanel:GetName() .. "Sliding"
  local name = parentName .. suffixName
  local template = UIFrameMgr:CreateFrameByTemplate(typeName, name, templateName, parentName)
  template:Hide()
  self.templates[suffixIndex] = template
end

function ResourceShopItemDetailView:HideCenterTemplate(suffixName, suffixIndex)
  local template = self.templates[suffixIndex]
  if template then
    template:Hide()
  end
end

function ResourceShopItemDetailView:InitPanel(showType, createType, itemInfo, otherData)
  self:UpdateTopPanel(showType, createType, itemInfo, otherData)
  self:UpdateCenterPanel(showType, createType, itemInfo)
  self:UpdateBottomPanel(showType, createType, itemInfo)
end

function ResourceShopItemDetailView:InitNamePanel(needInput, name)
  if needInput then
    self:GetChild("Name", self.topPanel):Hide()
    self:GetChild("FillNameBg", self.topPanel):Show()
    self:GetChild("FillNameIcon", self.topPanel):Show()
    self:GetChild("FillNameIcon", self.topPanel):SetBlendAlpha(0.5)
    self:GetChild("NameEditBox", self.topPanel):Show()
    self:GetChild("NameEditBox", self.topPanel):SetText(name)
  else
    self:GetChild("Name", self.topPanel):Show()
    self:GetChild("FillNameBg", self.topPanel):Hide()
    self:GetChild("FillNameIcon", self.topPanel):Hide()
    self:GetChild("NameEditBox", self.topPanel):Hide()
    DefMgr:filterStringDirect(name)
    self:GetChild("Name", self.topPanel):SetText(name)
  end
end

function ResourceShopItemDetailView:UpdateTopPanel(showType, createType, itemInfo, otherData)
  local icon = self:GetChild("Icon", self.topPanel)
  local addTips = self:GetChild("AddTips", self.topPanel)
  local changeIconBtn = self:GetChild("ChangeIconBtn", self.topPanel)
  local tag = self:GetChild("Tag", self.topPanel)
  local cover = self:GetChild("Cover", self.topPanel)
  if showType == self.define.showType.create then
    local resourceIds = utils.split(itemInfo.src_list, ",")
    local selectResIndex = tonumber(itemInfo.thumb_index)
    if resourceIds and 0 < #resourceIds and resourceIds[selectResIndex] then
      icon:Show()
      addTips:Hide()
      if #resourceIds < 2 then
        changeIconBtn:Hide()
      else
        changeIconBtn:Show()
      end
      tag:Hide()
      GetInst("ResourceDataManager"):SetSelectResIcon(icon, tostring(resourceIds[selectResIndex]))
    else
      icon:Hide()
      addTips:Show()
      changeIconBtn:Hide()
      tag:Hide()
    end
    if createType == self.define.createType.plugin then
      cover:Show()
      if otherData and otherData.rootDir and ModEditorMgr:checkFileExist(otherData.rootDir .. "/icon.png_") then
        cover:SetTexture(otherData.rootDir .. "/icon.png_")
      else
        cover:SetTexture("ui/mobile/texture0/bigtex/cjk_tydt02.png")
      end
      HandleCoverClipping(cover)
      local pluginName = otherData and otherData.name or ""
      self:InitNamePanel(false, pluginName)
    else
      cover:Hide()
      self:InitNamePanel(true, itemInfo.name)
    end
    self:GetChild("Time", self.topPanel):Hide()
    self:GetChild("CollectBtn", self.topPanel):Hide()
    self:GetChild("CollectNum", self.topPanel):Hide()
    self:GetChild("ItemIDBtnName", self.topPanel):SetText("")
    self:GetChild("ItemIDBtn", self.topPanel):Hide()
    if createType == self.define.createType.model then
      self:GetChild("KindIcon", self.topPanel):SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
      self:GetChild("KindIcon", self.topPanel):SetTexUV("icon_resource")
      self:GetChild("KindIcon", self.topPanel):SetSize(18, 21)
      self:GetChild("KindDesc", self.topPanel):SetText(GetS(self.define.createTypeName.model))
    elseif createType == self.define.createType.bluePrint then
      self:GetChild("KindIcon", self.topPanel):SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
      self:GetChild("KindIcon", self.topPanel):SetTexUV("icon_rule_set")
      self:GetChild("KindIcon", self.topPanel):SetSize(18, 21)
      self:GetChild("KindDesc", self.topPanel):SetText(GetS(self.define.createTypeName.plugin))
    elseif createType == self.define.createType.plugin then
      self:GetChild("KindIcon", self.topPanel):SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
      self:GetChild("KindIcon", self.topPanel):SetTexUV("icon_pluginpack")
      self:GetChild("KindIcon", self.topPanel):SetSize(24, 24)
      self:GetChild("KindDesc", self.topPanel):SetText(GetS(self.define.createTypeName.plugin))
    end
    local size = ""
    if createType == self.define.createType.plugin then
      local pluginSize = otherData and otherData.size or 0
      size = GetChangeM(pluginSize) .. "M"
    else
      size = GetInst("ResourceDataManager"):CalculateItemSize(itemInfo) .. ""
    end
    self:GetChild("SizeDesc", self.topPanel):SetText(size)
    self:GetChild("DownloadDesc", self.topPanel):SetText(0)
    local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
    if itemInfo.fee_type == selectCostTypeDef.miniCoin or itemInfo.fee_type == selectCostTypeDef.miniBean or itemInfo.fee_type == selectCostTypeDef.miniPoint then
      self:GetChild("PriceIcon", self.topPanel):Show()
      self:GetChild("PriceNum", self.topPanel):Show()
      self:GetChild("PriceFree", self.topPanel):Hide()
      local CostTypeCfg = selectCostTypeDef.cfg[itemInfo.fee_type or 0] or {}
      self:GetChild("PriceNum", self.topPanel):SetText(itemInfo.costNum or "0")
      self:GetChild("PriceIcon", self.topPanel):SetTexUV(CostTypeCfg.icon or "")
    else
      self:GetChild("PriceIcon", self.topPanel):Hide()
      self:GetChild("PriceNum", self.topPanel):Hide()
      self:GetChild("PriceFree", self.topPanel):Show()
    end
  else
    local itemId = itemInfo.uin .. "_" .. itemInfo.id or ""
    local iconUrls = GetInst("ResourceService"):GetSkuThumbnailUrl(itemId)
    local selectResIndex = itemInfo.thumb_index
    local selectIconUrl = iconUrls[selectResIndex]
    icon:Show()
    addTips:Hide()
    changeIconBtn:Hide()
    local itemState = tonumber(itemInfo.open)
    local itemStateDef = GetInst("ResourceDataManager").define.itemState
    local downloadState = GetSkuDownloadStatus(itemInfo.uin .. "_" .. itemInfo.id)
    local isOwner = GetInst("ResourceDataManager"):ItemOwnerIsSelf(itemInfo)
    local status = GetSkuStatus(itemInfo.uin .. "_" .. itemInfo.id)
    local shopDef = GetInst("UIManager"):GetCtrl("ResourceShop").define
    local tagBg = self:GetChild("TagBg", self.topPanel)
    local tagName = self:GetChild("TagName", self.topPanel)
    local updateState = GetInst("ResourceDataManager"):GetPluginPackageNeedUpdateState(itemInfo)
    if itemState == itemStateDef.hide then
      tag:Show()
      tagBg:SetGray(true)
      tagName:SetText(GetS(shopDef.hideTagId))
    elseif (status == SkuStatus.Review or status == SkuStatus.Updating) and isOwner then
      tag:Show()
      tagBg:SetGray(false)
      tagBg:SetTexUV("label_information_purple")
      tagName:SetText(GetS(shopDef.inReviewTagId))
    elseif status == SkuStatus.BeModified and (not itemInfo.black_stat or itemInfo.black_stat and itemInfo.black_stat == 3) and isOwner then
      tag:Show()
      tagBg:SetGray(false)
      tagBg:SetTexUV("label_information_purple")
      tagName:SetText(GetS(shopDef.beModifiedId))
    elseif status == SkuStatus.BreakRule then
      tag:Show()
      tagBg:SetGray(false)
      tagBg:SetTexUV("label_information_red")
      tagName:SetText(GetS(shopDef.breakRuleTagId))
    elseif status == SkuStatus.ReviewFail then
      tag:Show()
      tagBg:SetGray(false)
      tagBg:SetTexUV("label_information_download")
      tagName:SetText(GetS(shopDef.reviewFailedTagId))
    elseif updateState == PluginPackageLocalStatus.old and not isOwner then
      tag:Show()
      tagBg:SetGray(false)
      tagBg:SetTexUV("label_information_share")
      tagName:SetText(GetS(shopDef.toBeUpdatedId))
    else
      tagBg:SetGray(false)
      if itemInfo.rank and (itemInfo.rank == shopDef.goodsTagRankDef.selected or itemInfo.rank == shopDef.goodsTagRankDef.official) then
        tag:Show()
        tagBg:SetTexUV(shopDef.goodsTagRankDef[itemInfo.rank].texUV)
        tagName:SetText(GetS(shopDef.goodsTagRankDef[itemInfo.rank].textId))
      else
        tag:Hide()
      end
    end
    if createType == self.define.createType.plugin then
      cover:Show()
      GetInst("ResourceService"):GetResourceThumbnail(selectIconUrl, cover:GetName(), nil, nil, true)
      HandleCoverClipping(cover)
    else
      cover:Hide()
      GetInst("ResourceService"):GetResourceThumbnail(selectIconUrl, icon:GetName(), nil, nil, true)
    end
    local itemName = itemInfo.name
    local isUpdating = GetInst("ResourceDataManager"):IsSelfPluginPackageInUpdating(itemInfo)
    if isUpdating and itemInfo.name_update then
      itemName = itemInfo.name_update
    end
    self:InitNamePanel(false, itemName)
    self:GetChild("Time", self.topPanel):Show()
    local time = os.date("%Y-%m-%d    %H:%M:%S", itemInfo.id)
    self:GetChild("Time", self.topPanel):SetText(time)
    local text = "" .. itemInfo.uin .. "_" .. itemInfo.id
    self:GetChild("ItemIDBtnName", self.topPanel):SetText(text)
    self:GetChild("ItemIDBtn", self.topPanel):Show()
    self:GetChild("CollectBtn", self.topPanel):Show()
    self:GetChild("CollectNum", self.topPanel):Show()
    local isCollected = itemInfo.isCollected
    if isCollected then
      self:GetChild("CollectBtnIcon", self.topPanel):SetTexUV("icon_like_h")
    else
      self:GetChild("CollectBtnIcon", self.topPanel):SetTexUV("icon_like_n")
    end
    self:GetChild("CollectNum", self.topPanel):SetText(itemInfo.collect or 0)
    if createType == self.define.createType.model then
      self:GetChild("KindIcon", self.topPanel):SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
      self:GetChild("KindIcon", self.topPanel):SetTexUV("icon_resource")
      self:GetChild("KindIcon", self.topPanel):SetSize(18, 21)
      self:GetChild("KindDesc", self.topPanel):SetText(GetS(self.define.createTypeName.model))
    elseif createType == self.define.createType.bluePrint then
      self:GetChild("KindIcon", self.topPanel):SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
      self:GetChild("KindIcon", self.topPanel):SetTexUV("icon_rule_set")
      self:GetChild("KindIcon", self.topPanel):SetSize(18, 21)
      self:GetChild("KindDesc", self.topPanel):SetText(GetS(self.define.createTypeName.plugin))
    elseif createType == self.define.createType.plugin then
      self:GetChild("KindIcon", self.topPanel):SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
      self:GetChild("KindIcon", self.topPanel):SetTexUV("icon_pluginpack")
      self:GetChild("KindIcon", self.topPanel):SetSize(24, 24)
      self:GetChild("KindDesc", self.topPanel):SetText(GetS(self.define.createTypeName.plugin))
    end
    local size = GetInst("ResourceDataManager"):CalculateItemSize(itemInfo)
    self:GetChild("SizeDesc", self.topPanel):SetText(size)
    self:GetChild("DownloadDesc", self.topPanel):SetText(itemInfo.d1 or 0)
    local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
    if itemInfo.fee_type == selectCostTypeDef.miniCoin or itemInfo.fee_type == selectCostTypeDef.miniBean or itemInfo.fee_type == selectCostTypeDef.miniPoint then
      self:GetChild("PriceIcon", self.topPanel):Show()
      self:GetChild("PriceNum", self.topPanel):Show()
      self:GetChild("PriceFree", self.topPanel):Hide()
      local CostTypeCfg = selectCostTypeDef.cfg[itemInfo.fee_type or 0] or {}
      self:GetChild("PriceNum", self.topPanel):SetText(itemInfo.costNum or 0)
      self:GetChild("PriceIcon", self.topPanel):SetTexUV(CostTypeCfg.icon or "")
    else
      self:GetChild("PriceIcon", self.topPanel):Hide()
      self:GetChild("PriceNum", self.topPanel):Hide()
      self:GetChild("PriceFree", self.topPanel):Show()
    end
  end
end

function ResourceShopItemDetailView:UpdateCenterPanel(showType, createType, itemInfo)
  self:HideTemplates()
  self.posY = 0
  if showType == self.define.showType.create then
    self:UpdateResourceList(showType, createType, itemInfo)
    self:UpdateCostType(showType, createType, itemInfo)
    self:UpdateAdSwitch(showType, createType, itemInfo)
    self:UpdateTag(showType, createType, itemInfo)
    self:UpdateFillDesc(showType, createType, itemInfo)
    self:UpdateInPlugin(showType, createType)
  elseif showType == self.define.showType.edit then
    self:UpdateResourceList(showType, createType, itemInfo)
    self:UpdateAdSwitch(showType, createType, itemInfo)
    self:UpdateTag(showType, createType, itemInfo)
    self:UpdateFillDesc(showType, createType, itemInfo)
    self:UpdateInPlugin(showType, createType)
  else
    self:UpdateLikes(showType, createType, itemInfo)
    self:UpdateAuthorName(showType, createType, itemInfo)
    self:UpdateResourceList(showType, createType, itemInfo)
    self:UpdateTag(showType, createType, itemInfo)
    self:UpdateDesc(showType, createType, itemInfo)
    self:UpdateInPlugin(showType, createType)
  end
  self:GetChild("SlidingPlane", self.centerPanel):SetHeight(self.posY + self.offsetY)
end

function ResourceShopItemDetailView:UpdateLikes(showType, createType, itemInfo)
  local likesTemplate = self.templates[self.define.templateType.likes]
  local likeNum = itemInfo.ding or 0
  local unLikeNum = itemInfo.cai or 0
  if itemInfo.prizeStatus == self.define.prizeState.like then
    self:GetChild("LikeBtnIcon", likesTemplate):SetTexUV("icon_praise_h")
    self:GetChild("UnLikeBtnIcon", likesTemplate):SetTexUV("icon_praise_e")
  elseif itemInfo.prizeStatus == self.define.prizeState.unLike then
    self:GetChild("LikeBtnIcon", likesTemplate):SetTexUV("icon_praise_e")
    self:GetChild("UnLikeBtnIcon", likesTemplate):SetTexUV("icon_praise_b")
  else
    self:GetChild("LikeBtnIcon", likesTemplate):SetTexUV("icon_praise_e")
    self:GetChild("UnLikeBtnIcon", likesTemplate):SetTexUV("icon_praise_e")
  end
  local likePercent = 0
  if 0 < likeNum + unLikeNum then
    likePercent = math.floor(likeNum / (likeNum + unLikeNum) * 100)
    self:GetChild("LikeNum", likesTemplate):SetText(likeNum .. "(" .. likePercent .. "%)")
    self:GetChild("UnLikeNum", likesTemplate):SetText(unLikeNum)
    if 0 < likeNum then
      self:GetChild("Fg", likesTemplate):Show()
    else
      self:GetChild("Fg", likesTemplate):Hide()
    end
  else
    self:GetChild("LikeNum", likesTemplate):SetText(0)
    self:GetChild("UnLikeNum", likesTemplate):SetText(0)
    self:GetChild("Fg", likesTemplate):Hide()
  end
  self:GetChild("Fg", likesTemplate):SetWidth(likePercent * 481 / 100)
  for i = 1, #self.define.centerPanel.node[showType] do
    local aNode = self.define.centerPanel.node[showType][i]
    if aNode.typeIndex == self.define.templateType.likes then
      self:SetCenterTemplatePos(likesTemplate, self.posY)
      self.posY = self.posY + aNode.normalHeight
    end
  end
end

function ResourceShopItemDetailView:UpdateAuthorName(showType, createType, itemInfo)
  local authorNameTemplate = self.templates[self.define.templateType.authorName]
  local namelabel = self:GetChild("Name", authorNameTemplate)
  local SearchBtn = self:GetChild("SearchBtn", authorNameTemplate)
  local CopyIdBtn = self:GetChild("CopyIdBtn", authorNameTemplate)
  local Idlabel = self:GetChild("Id", authorNameTemplate)
  DefMgr:filterStringDirect(itemInfo.nickname)
  namelabel:SetText(itemInfo.nickname)
  local text_width = namelabel:GetTextExtentWidth(itemInfo.nickname)
  local id_width = Idlabel:GetTextExtentWidth(getShortUin(itemInfo.uin))
  local width = 0
  if text_width >= id_width then
    width = text_width
  else
    width = id_width
  end
  width = width + 80
  self:GetChild("Id", authorNameTemplate):SetText(getShortUin(itemInfo.uin))
  CopyIdBtn:SetPoint("left", SearchBtn:GetName(), "left", width, 0)
  if itemInfo.isConcerned then
    self:GetChild("ConcernBtnNormal", authorNameTemplate):SetGray(true)
    self:GetChild("ConcernBtnPushedBG", authorNameTemplate):SetGray(true)
  else
    self:GetChild("ConcernBtnNormal", authorNameTemplate):SetGray(false)
    self:GetChild("ConcernBtnPushedBG", authorNameTemplate):SetGray(false)
  end
  for i = 1, #self.define.centerPanel.node[showType] do
    local aNode = self.define.centerPanel.node[showType][i]
    if aNode.typeIndex == self.define.templateType.authorName then
      self:SetCenterTemplatePos(authorNameTemplate, self.posY)
      self.posY = self.posY + aNode.normalHeight
    end
  end
end

function ResourceShopItemDetailView:UpdateDesc(showType, createType, itemInfo)
  local descTemplate = self.templates[self.define.templateType.desc]
  DefMgr:filterStringDirect(itemInfo.desc)
  self:GetChild("Content", descTemplate):SetText(itemInfo.desc, 61, 69, 70)
  for i = 1, #self.define.centerPanel.node[showType] do
    local aNode = self.define.centerPanel.node[showType][i]
    if aNode.typeIndex == self.define.templateType.desc then
      self:SetCenterTemplatePos(descTemplate, self.posY)
      self.posY = self.posY + aNode.normalHeight
      local returnCount = CalculateStringReturnCount(itemInfo.desc)
      local row = math.ceil(string.len(itemInfo.desc) / 64)
      row = row + returnCount
      if 1 < row then
        self.posY = self.posY + aNode.extraHeight * (row - 1)
      end
    end
  end
end

function ResourceShopItemDetailView:UpdateResourceList(showType, createType, itemInfo)
  if createType == self.define.createType.plugin then
    return
  end
  local resourceListTemplate = self.templates[self.define.templateType.resourceList]
  local centerPanelDef = self.define.centerPanel
  local resourceIds = {}
  if showType == self.define.showType.create then
    resourceIds = utils.split(itemInfo.src_list, ",")
  elseif itemInfo.list_detail then
    for i = 1, #itemInfo.list_detail do
      local aResourceId = itemInfo.list_detail[i].id
      table.insert(resourceIds, aResourceId)
    end
  end
  self:GetChild("Title", resourceListTemplate):SetText(string.format(centerPanelDef.resourceListTitle, #resourceIds, centerPanelDef.resourceMaxNum))
  for i = 1, centerPanelDef.resourceMaxNum do
    local resourceBtn = self:GetChild("Btn" .. i, resourceListTemplate)
    local texWait = self:GetChild("TexWait", resourceBtn)
    texWait:SetAngle(90)
    texWait:Hide()
    if i > #resourceIds + 1 then
      resourceBtn:Hide()
    elseif i == #resourceIds + 1 then
      if showType == self.define.showType.create then
        resourceBtn:Show()
        self:GetChild("Icon", resourceBtn):Hide()
        self:GetChild("AddIcon", resourceBtn):Show()
        self:GetChild("DownloadIcon", resourceBtn):Hide()
        self:GetChild("DownloadingIcon", resourceBtn):Hide()
        self:GetChild("DownloadedIcon", resourceBtn):Hide()
        self:GetChild("Check", resourceBtn):Hide()
      else
        resourceBtn:Hide()
      end
    else
      resourceBtn:Show()
      self:GetChild("Icon", resourceBtn):Show()
      self:GetChild("Check", resourceBtn):Hide()
      if showType == self.define.showType.create then
        GetInst("ResourceDataManager"):SetSelectResIcon(self:GetChild("Icon", resourceBtn), tostring(resourceIds[i]))
      else
        local itemId = itemInfo.uin .. "_" .. itemInfo.id
        local iconUrls = GetInst("ResourceService"):GetSkuThumbnailUrl(itemId)
        GetInst("ResourceService"):GetResourceThumbnail(iconUrls[i], self:GetChild("Icon", resourceBtn):GetName(), nil, nil, true)
      end
      self:GetChild("AddIcon", resourceBtn):Hide()
      local resDownloadStates = itemInfo.resDownloadStates
      if resDownloadStates then
        local state = resDownloadStates[itemInfo.uin .. "_" .. resourceIds[i]]
        if state == SkuDownloadStatus.Download then
          self:GetChild("DownloadingIcon", resourceBtn):Hide()
          self:GetChild("DownloadedIcon", resourceBtn):Hide()
          local isHasRes = GetInst("ResourceService"):CheckSingleResIsBuy(itemInfo.uin .. "_" .. itemInfo.id, resourceIds[i])
          if isHasRes then
            self:GetChild("DownloadIcon", resourceBtn):Show()
          else
            self:GetChild("DownloadIcon", resourceBtn):Hide()
          end
        elseif state == SkuDownloadStatus.Downloading then
          self:GetChild("DownloadIcon", resourceBtn):Hide()
          self:GetChild("DownloadingIcon", resourceBtn):Show()
          self:GetChild("DownloadedIcon", resourceBtn):Hide()
        elseif state == SkuDownloadStatus.AlreadyDownload then
          self:GetChild("DownloadIcon", resourceBtn):Hide()
          self:GetChild("DownloadingIcon", resourceBtn):Hide()
          self:GetChild("DownloadedIcon", resourceBtn):Show()
        else
          self:GetChild("DownloadIcon", resourceBtn):Hide()
          self:GetChild("DownloadingIcon", resourceBtn):Hide()
          self:GetChild("DownloadedIcon", resourceBtn):Hide()
        end
      else
        self:GetChild("DownloadIcon", resourceBtn):Hide()
        self:GetChild("DownloadingIcon", resourceBtn):Hide()
        self:GetChild("DownloadedIcon", resourceBtn):Hide()
      end
    end
  end
  for i = 1, #self.define.centerPanel.node[showType] do
    local aNode = self.define.centerPanel.node[showType][i]
    if aNode.typeIndex == self.define.templateType.resourceList then
      self:SetCenterTemplatePos(resourceListTemplate, self.posY)
      self.posY = self.posY + aNode.normalHeight
      local compareNum = #resourceIds
      if compareNum < self.define.centerPanel.resourceMaxNum then
        compareNum = compareNum + 1
      end
      if compareNum > self.define.centerPanel.resourceRowNum then
        self.posY = self.posY + aNode.extraHeight
      end
    end
  end
end

function ResourceShopItemDetailView:UpdateCostType(showType, createType, itemInfo)
  local costTypeTemplate = self.templates[self.define.templateType.costType]
  if itemInfo then
    local InputBg = self:GetChild("InputBg", costTypeTemplate)
    local EditBox = self:GetChild("EditBox", costTypeTemplate)
    local Btn = self:GetChild("Btn", costTypeTemplate)
    local BtnIcon = self:GetChild("BtnIcon", costTypeTemplate)
    local BtnName = self:GetChild("BtnName", costTypeTemplate)
    local BtnFree = self:GetChild("BtnFree", costTypeTemplate)
    local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
    local CostTypeCfg = selectCostTypeDef.cfg[itemInfo.fee_type or 0] or {}
    if itemInfo.fee_type == selectCostTypeDef.miniCoin or itemInfo.fee_type == selectCostTypeDef.miniBean or itemInfo.fee_type == selectCostTypeDef.miniPoint then
      InputBg:Show()
      EditBox:Show()
      Btn:Show()
      BtnIcon:Show()
      BtnName:Show()
      BtnFree:Hide()
      BtnName:SetText(CostTypeCfg.text)
      BtnIcon:SetTexUV(CostTypeCfg.icon or "")
    else
      InputBg:Hide()
      EditBox:Hide()
      EditBox:SetText("")
      Btn:Show()
      BtnIcon:Hide()
      BtnName:Hide()
      BtnFree:Show()
    end
  end
  for i = 1, #self.define.centerPanel.node[showType] do
    local aNode = self.define.centerPanel.node[showType][i]
    if aNode.typeIndex == self.define.templateType.costType then
      self:SetCenterTemplatePos(costTypeTemplate, self.posY)
      self.posY = self.posY + aNode.normalHeight
    end
  end
end

function ResourceShopItemDetailView:IsInAdConfigUinList(uin)
  uin = uin or AccountManager:getUin()
  if ns_version.resource_shop_switch and ns_version.resource_shop_switch.ads_uin_list then
    local uinlist = utils.split(ns_version.resource_shop_switch.ads_uin_list, ",") or {}
    for i = 1, #uinlist do
      if uinlist[i] and tonumber(uinlist[i]) == tonumber(uin) then
        return true
      end
    end
  elseif loadDeveloperInfo then
    return g_DeveloperInfo and true or false
  end
  return false
end

function ResourceShopItemDetailView:UpdateAdSwitch(showType, createType, itemInfo)
  local isShow = self:IsInAdConfigUinList()
  local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
  if itemInfo.fee_type and itemInfo.fee_type ~= selectCostTypeDef.free and isShow then
    local costTypeTemplate = self.templates[self.define.templateType.adSwitch]
    if itemInfo then
      TemplateSwitchBtn_SetState("ResourceShopItemDetailCenterSlidingadSwitchSwitchBtn", itemInfo.ads, true)
    end
    self:GetChild("Title", costTypeTemplate):SetText(GetS(16374))
    for i = 1, #self.define.centerPanel.node[showType] do
      local aNode = self.define.centerPanel.node[showType][i]
      if aNode.typeIndex == self.define.templateType.adSwitch then
        self:SetCenterTemplatePos(costTypeTemplate, self.posY)
        self.posY = self.posY + aNode.normalHeight
      end
    end
  end
end

function ResourceShopItemDetailView:UpdateFillDesc(showType, createType, itemInfo)
  local fillDescTemplate = self.templates[self.define.templateType.fillDesc]
  self:GetChild("EditBox", fillDescTemplate):SetText(itemInfo.desc)
  for i = 1, #self.define.centerPanel.node[showType] do
    local aNode = self.define.centerPanel.node[showType][i]
    if aNode.typeIndex == self.define.templateType.fillDesc then
      self:SetCenterTemplatePos(fillDescTemplate, self.posY)
      self.posY = self.posY + aNode.normalHeight
    end
  end
end

function ResourceShopItemDetailView:UpdateTag(showType, createType, itemInfo)
  local tagListTemplate = self.templates[self.define.templateType.tagList]
  local selectTagIds = {}
  if itemInfo.bq1 and itemInfo.bq1 ~= "" and itemInfo.bq1 ~= "0" and itemInfo.bq1 ~= 0 then
    table.insert(selectTagIds, tonumber(itemInfo.bq1))
  end
  if itemInfo.bq2 and itemInfo.bq2 ~= "" and itemInfo.bq2 ~= "0" and itemInfo.bq2 ~= 0 then
    table.insert(selectTagIds, tonumber(itemInfo.bq2))
  end
  if itemInfo.bq3 and itemInfo.bq3 ~= "" and itemInfo.bq3 ~= "0" and itemInfo.bq3 ~= 0 then
    table.insert(selectTagIds, tonumber(itemInfo.bq3))
  end
  for i = 1, self.define.maxTagNum do
    local tagBtn = self:GetChild("Btn" .. i, tagListTemplate)
    if i > #selectTagIds + 1 then
      tagBtn:Hide()
    elseif i == #selectTagIds + 1 then
      if showType == self.define.showType.create then
        tagBtn:Show()
        self:GetChild("AddIcon", tagBtn):Show()
        self:GetChild("SelectIcon", tagBtn):Hide()
        self:GetChild("SelectIconCorner", tagBtn):Hide()
        self:GetChild("Name", tagBtn):Hide()
      else
        tagBtn:Hide()
      end
    else
      tagBtn:Show()
      self:GetChild("AddIcon", tagBtn):Hide()
      self:GetChild("SelectIcon", tagBtn):Hide()
      self:GetChild("SelectIconCorner", tagBtn):Hide()
      self:GetChild("Name", tagBtn):Show()
      self:GetChild("Name", tagBtn):SetText(GetInst("ResourceConfig"):GetTagNameById(selectTagIds[i]))
    end
  end
  for i = 1, #self.define.centerPanel.node[showType] do
    local aNode = self.define.centerPanel.node[showType][i]
    if aNode.typeIndex == self.define.templateType.tagList then
      self:SetCenterTemplatePos(tagListTemplate, self.posY)
      self.posY = self.posY + aNode.normalHeight
    end
  end
  if #selectTagIds == 0 and showType == self.define.showType.lookUp then
    tagListTemplate:Hide()
  end
end

function ResourceShopItemDetailView:SetGridItemIcon(itemIcon, data)
  if not itemIcon or not data then
    return
  end
  itemIcon:Show()
  if data.icon and data.icon ~= "" then
    local iconFile = GetInst("ResourceService"):GetPluginItemIcon(self.define.pluginUuid, data.icon)
    if iconFile == "items/hand.png" and self.define.curShowType ~= self.define.showType.create then
      local id = tonumber(data.icon)
      local iconUrls = GetInst("ResourceService"):GetSkuThumbnailUrl(self.define.curItemId)
      GetInst("ResourceService"):GetResourceThumbnail(iconUrls[id], itemIcon:GetName(), nil, nil, true)
    else
      itemIcon:SetTexture(iconFile, true)
    end
  elseif data.iconId then
    SetItemIcon(itemIcon, data.iconId)
  elseif data.iconName then
    itemIcon:SetTexture(data.iconName, true)
  else
    itemIcon:SetTexture("items/hand.png", true)
  end
end

function ResourceShopItemDetailView:UpdatePluginItems(data)
  local parentName = "ResourceShopItemDetailCenterSlidinginPluginPlane"
  self.m_pluginPlane = getglobal(parentName)
  if not data or #data == 0 then
    self.m_pluginPlane:Hide()
    return
  end
  self.m_pluginPlane:Show()
  local count = #data
  for _, v in pairs(self.pluginItems) do
    v:Hide()
  end
  local startX = 0
  local startY = 2
  local spaceX = 2
  local spaceY = 6
  if count > PluginResMaxCount + 1 then
    count = PluginResMaxCount + 1
  end
  for i = 1, count do
    local info = data[i]
    local item = self.pluginItems[i]
    if not item then
      local name = self.centerPanel:GetName() .. "SlidinginPluginItem" .. i
      item = UIFrameMgr:CreateFrameByTemplate("Button", name, "ResourceShopPluginGridTemplate", parentName)
      local w = item:GetWidth()
      local h = item:GetHeight()
      local col = math.modf((i - 1) / 6)
      local row = i % 6
      if row == 0 then
        row = 6
      end
      local x = startX + (w + spaceX) * (row - 1)
      local y = startY + (h + spaceY) * col
      item:SetPoint("topleft", parentName, "topleft", x, y)
      item:SetClientID(i)
      local ui_check = self:GetChild("Check", item)
      ui_check:Hide()
    end
    local itemIcon = getglobal(item:GetName() .. "Icon")
    if itemIcon then
      if i < PluginResMaxCount + 1 then
        self:SetGridItemIcon(itemIcon, info)
      else
        itemIcon:Show()
        itemIcon:SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
        itemIcon:SetTexUV("icon_more_b")
      end
    end
    self.pluginItems[i] = item
    self.pluginItems[i]:Show()
  end
  local height = self.pluginItems[1]:GetHeight()
  self.posY = self.pluginPosY
  self.posY = self.posY + startY + (height + spaceY) * math.ceil(count / 6)
  self:GetChild("SlidingPlane", self.centerPanel):SetHeight(self.posY + self.offsetY)
end

function ResourceShopItemDetailView:UpdatePluginItemCheck(itemID)
  if self.m_curItemID and self.pluginItems[self.m_curItemID] then
    self:GetChild("Check", self.pluginItems[self.m_curItemID]):Hide()
  end
  self:GetChild("Check", self.pluginItems[itemID]):Show()
  self.m_curItemID = itemID
end

function ResourceShopItemDetailView:SetDownPanelPos()
  if self.downPanel:IsShown() then
    local ui_bg = self:GetChild("Bg", self.downPanel)
    local count = 0
    local lastFilter
    for i = self.define.downTypeCount, 1, -1 do
      if self.define.pluginData[i] and 0 < #self.define.pluginData[i] then
        count = count + 1
      end
    end
    local isNotData = false
    if count == 0 then
      count = 1
      isNotData = true
    end
    ui_bg:SetHeight(42 * count)
    ui_bg:SetPoint("bottomleft", "ResourceShopItemDetailCenterSlidinginPlugin", "topleft", 0, 30)
    if isNotData then
      local filter = self:GetChild("Filter" .. 1, self.downPanel)
      filter:SetPoint("bottomleft", ui_bg:GetName(), "bottomleft", 0, 0)
    else
      local height = 0
      for i = self.define.downTypeCount, 1, -1 do
        local filter = self:GetChild("Filter" .. i, self.downPanel)
        if self.define.pluginData[i] and 0 < #self.define.pluginData[i] then
          filter:Show()
          filter:SetPoint("bottomleft", ui_bg:GetName(), "bottomleft", 0, height)
          height = height - filter:GetHeight()
        else
          filter:Hide()
        end
      end
    end
  end
end

function ResourceShopItemDetailView:UpdateDownPanel()
  for k, v in pairs(PluginPreviewType) do
    local btn = self:GetChild("Filter" .. v, self.downPanel)
    if btn and self.define.downTypeName[k] then
      local txt = self:GetChild("Font", btn)
      txt:SetText(GetS(self.define.downTypeName[k]))
    end
  end
  self.downPanel:Show()
  self:SetDownPanelPos()
  self:UpdateArrowBtn(false)
end

function ResourceShopItemDetailView:UpdateDownTypeBtn(index)
  self.define.curDownType = index
  local text = ""
  for k, v in pairs(PluginPreviewType) do
    local btn = self:GetChild("Filter" .. v, self.downPanel)
    if btn then
      local checked = self:GetChild("Checked", btn)
      if v == index then
        text = GetS(self.define.downTypeName[k])
        checked:Show()
      else
        checked:Hide()
      end
    end
  end
  getglobal("ResourceShopItemDetailCenterSlidinginPluginDownBtnName"):SetText(text)
  self:HideDownPanel()
  self:UpdatePluginPlane()
end

function ResourceShopItemDetailView:HideDownPanel()
  self.downPanel:Hide()
  self:UpdateArrowBtn(true)
end

function ResourceShopItemDetailView:UpdateArrowBtn(isUp)
  local up = getglobal("ResourceShopItemDetailCenterSlidinginPluginDownBtnArrowUp")
  local down = getglobal("ResourceShopItemDetailCenterSlidinginPluginDownBtnArrowDown")
  if isUp then
    up:Show()
    down:Hide()
  else
    up:Hide()
    down:Show()
  end
end

function ResourceShopItemDetailView:UpdatePluginPlane()
  local data = self.define.pluginData[self.define.curDownType]
  if data then
    self:UpdatePluginItems(data)
  end
end

function ResourceShopItemDetailView:GetDefaultDownType()
  local typeId = 1
  for i, v in ipairs(self.define.pluginData) do
    if 0 < #v then
      typeId = i
      break
    end
  end
  return typeId
end

function ResourceShopItemDetailView:UpdateInPlugin(showType, createType)
  if createType ~= self.define.createType.plugin then
    self:HideDownPanel()
    return
  end
  local inPluginTemplate = self.templates[self.define.templateType.inPlugin]
  for i = 1, #self.define.centerPanel.node[showType] do
    local aNode = self.define.centerPanel.node[showType][i]
    if aNode.typeIndex == self.define.templateType.tagList then
      self:SetCenterTemplatePos(inPluginTemplate, self.posY)
      self.posY = self.posY + aNode.normalHeight
      self.pluginPosY = self.posY
    end
  end
  self:UpdateDownTypeBtn(self:GetDefaultDownType())
end

function ResourceShopItemDetailView:UpdateBottomPanel(showType, createType, itemInfo)
  self:HideAllBottomBtns()
  if showType == self.define.showType.create then
    self:GetChild("EnableSaleBtn", self.bottomPanel):Show()
  elseif showType == self.define.showType.edit then
    self:GetChild("ConserveEditBtn", self.bottomPanel):Show()
    self:GetChild("BackBtn", self.bottomPanel):Show()
  elseif itemInfo then
    local itemState = tonumber(itemInfo.open)
    local isOwner = GetInst("ResourceDataManager"):ItemOwnerIsSelf(itemInfo)
    local itemStateDef = GetInst("ResourceDataManager").define.itemState
    local status = GetSkuStatus(itemInfo.uin .. "_" .. itemInfo.id or "")
    local updateState, isLatestUploaded = GetInst("ResourceDataManager"):GetPluginPackageNeedUpdateState(itemInfo)
    if itemState == itemStateDef.hide and itemInfo.uin and itemInfo.id and GetInst("ResourceService"):CheckIsInSkuBuyList(itemInfo.uin .. "_" .. itemInfo.id) then
      itemState = itemStateDef.onSale
    end
    if status ~= SkuStatus.BreakRule and updateState == PluginPackageLocalStatus.new and isLatestUploaded and getglobal("ResourceShopMineSellList"):IsShown() then
      if isOwner then
        self:GetChild("SmallUpdateSaleBtn", self.bottomPanel):Show()
        if itemState == itemStateDef.hide then
          self:GetChild("SmallReEnableSaleBtn", self.bottomPanel):Show()
        else
          self:GetChild("SmallDeleteBtn", self.bottomPanel):Show()
        end
        self:GetChild("MoreHandleBtn", self.bottomPanel):Show()
      end
    elseif status == SkuStatus.BeModified and (not itemInfo.black_stat or itemInfo.black_stat and itemInfo.black_stat == 3) and isOwner then
      self:GetChild("ReTryUploadBtn", self.bottomPanel):Show()
      self:GetChild("DiscardBtn", self.bottomPanel):Show()
    elseif itemState == itemStateDef.inReview then
      if isOwner then
        self:GetChild("DisableSaleBtn", self.bottomPanel):Show()
        self:GetChild("MoreHandleBtn", self.bottomPanel):Show()
      end
    elseif itemState == itemStateDef.onSale then
      local downloadState = GetSkuDownloadStatus(itemInfo.uin .. "_" .. itemInfo.id) or SkuDownloadStatus.AlreadyDownload
      if isOwner then
        if status == SkuStatus.Updating then
          self:GetChild("CancelUpdateBtn", self.bottomPanel):Show()
          self:GetChild("MoreHandleBtn", self.bottomPanel):Show()
        elseif status == SkuStatus.Review then
          self:GetChild("DisableSaleBtn", self.bottomPanel):Show()
          self:GetChild("MoreHandleBtn", self.bottomPanel):Show()
        elseif status == SkuStatus.BreakRule then
          self:GetChild("DeleteBtn", self.bottomPanel):Show()
          self:GetChild("MoreHandleBtn", self.bottomPanel):Show()
        elseif status == SkuStatus.ReviewFail then
          self:GetChild("ReTryBtn", self.bottomPanel):Show()
          self:GetChild("DiscardBtn", self.bottomPanel):Show()
        else
          self:GetChild("DisableSaleBtn", self.bottomPanel):Show()
          self:GetChild("MoreHandleBtn", self.bottomPanel):Show()
        end
      else
        local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
        if status == SkuStatus.BreakRule then
          self:GetChild("DeleteBtn", self.bottomPanel):Show()
        elseif status == SkuStatus.ReviewFail then
          self:GetChild("ReTryBtn", self.bottomPanel):Show()
        elseif updateState == PluginPackageLocalStatus.old then
          self:GetChild("UpdateBtn", self.bottomPanel):Show()
          self:GetChild("DownloadingBtn", self.bottomPanel):Hide()
          self:GetChild("DownloadedBtn", self.bottomPanel):Hide()
        elseif status == SkuStatus.Lock then
          local BtnName = ""
          local position_id = 104
          
          local function callBack(result)
            if itemInfo.ads == 1 and result then
              self:GetChild("ShowADBtn", self.bottomPanel):Show()
              if AD_StandReportEventShow then
                AD_StandReportEventShow("0", 104)
              end
              self:GetChild("SmallUnlockBtn", self.bottomPanel):Show()
              BtnName = "SmallUnlockBtn"
              if itemInfo.fee_type and selectCostTypeDef.cfg[itemInfo.fee_type] and selectCostTypeDef.cfg[itemInfo.fee_type].icon then
                self:GetChild(BtnName .. "Icon", self.bottomPanel):SetTexUV(selectCostTypeDef.cfg[itemInfo.fee_type].icon)
              end
              self:GetChild(BtnName .. "Desc", self.bottomPanel):SetText(itemInfo.costNum or "")
              if IsAdUseNewLogic(position_id) then
                StatisticsADNew("show", position_id)
                if AccountManager.ad_show then
                  AccountManager:ad_show(position_id)
                end
                GetInst("AdService"):Ad_Show(position_id)
              else
                StatisticsAD("show", position_id)
                if AccountManager.ad_show then
                  AccountManager:ad_show(position_id)
                end
              end
            else
              BtnName = "UnlockBtn"
              self:GetChild(BtnName, self.bottomPanel):Show()
              if itemInfo.fee_type and selectCostTypeDef.cfg[itemInfo.fee_type] and selectCostTypeDef.cfg[itemInfo.fee_type].icon then
                self:GetChild(BtnName .. "Icon", self.bottomPanel):SetTexUV(selectCostTypeDef.cfg[itemInfo.fee_type].icon)
              end
              self:GetChild(BtnName .. "Desc", self.bottomPanel):SetText(itemInfo.costNum or "")
            end
          end
          
          if IsAdUseNewLogic(position_id) then
            GetInst("AdService"):IsAdCanShow(position_id, callBack)
          else
            callBack(t_ad_data.canShow(position_id))
          end
        elseif downloadState == SkuDownloadStatus.Download then
          self:GetChild("DownloadBtn", self.bottomPanel):Show()
          self:GetChild("DownloadingBtn", self.bottomPanel):Hide()
          self:GetChild("DownloadedBtn", self.bottomPanel):Hide()
        elseif downloadState == SkuDownloadStatus.Downloading then
          self:GetChild("DownloadBtn", self.bottomPanel):Hide()
          self:GetChild("DownloadingBtn", self.bottomPanel):Show()
          local progress = GetInst("ResourceDataManager"):GetCurDownloadProgress(itemInfo)
          local percent = math.ceil(progress * 100)
          self:GetChild("DownloadingBtnFg", self.bottomPanel):SetWidth(self.define.downloadFgWidth * progress)
          self:GetChild("DownloadingBtnDesc", self.bottomPanel):SetText(GetS(self.define.downloadingTips) .. " " .. percent .. "%")
          self:GetChild("DownloadedBtn", self.bottomPanel):Hide()
        elseif downloadState == SkuDownloadStatus.AlreadyDownload then
          self:GetChild("DownloadBtn", self.bottomPanel):Hide()
          self:GetChild("DownloadingBtn", self.bottomPanel):Hide()
          self:GetChild("DownloadedBtn", self.bottomPanel):Show()
          local isFromLobby = GetInst("ResourceDataManager"):GetIsFromLobby()
          local allow = true
          if ClientCurGame and ClientCurGame:isInGame() and CurWorld then
            if CurWorld:isGameMakerMode() or CurWorld:isGameMakerRunMode() then
              allow = true
            else
              allow = false
            end
          end
          if itemInfo.type ~= SkuType.plugin or allow == false then
            self:GetChild("DownloadedBtn", self.bottomPanel):Show()
            self:GetChild("ImportBtn", self.bottomPanel):Hide()
          else
            self:GetChild("DownloadedBtn", self.bottomPanel):Hide()
            self:GetChild("ImportBtn", self.bottomPanel):Show()
          end
        end
        self:GetChild("MoreHandleBtn", self.bottomPanel):Show()
      end
    elseif itemState == itemStateDef.hide then
      if isOwner then
        if createType == self.define.createType.plugin then
          self:GetChild("ReEnableSaleBtn", self.bottomPanel):Show()
          self:GetChild("MoreHandleBtn", self.bottomPanel):Show()
        else
          self:GetChild("ReEnableSaleBtn", self.bottomPanel):Show()
          self:GetChild("DiscardBtn", self.bottomPanel):Show()
        end
      end
    elseif itemState == itemStateDef.reviewFailed and isOwner then
      self:GetChild("DeleteBtn", self.bottomPanel):Show()
      self:GetChild("MoreHandleBtn", self.bottomPanel):Show()
    end
  end
end

function ResourceShopItemDetailView:HideAllBottomBtns()
  self:GetChild("MoreHandlePanel", self.bottomPanel):Hide()
  self:GetChild("MoreHandleBtn", self.bottomPanel):Hide()
  self:GetChild("DeleteBtn", self.bottomPanel):Hide()
  self:GetChild("RemoveBtn", self.bottomPanel):Hide()
  self:GetChild("EnableSaleBtn", self.bottomPanel):Hide()
  self:GetChild("DisableSaleBtn", self.bottomPanel):Hide()
  self:GetChild("DiscardBtn", self.bottomPanel):Hide()
  self:GetChild("UnlockBtn", self.bottomPanel):Hide()
  self:GetChild("DownloadBtn", self.bottomPanel):Hide()
  self:GetChild("DownloadingBtn", self.bottomPanel):Hide()
  self:GetChild("DownloadedBtn", self.bottomPanel):Hide()
  self:GetChild("ReEnableSaleBtn", self.bottomPanel):Hide()
  self:GetChild("DownloadedBtn", self.bottomPanel):Disable()
  self:GetChild("ReTryBtn", self.bottomPanel):Hide()
  self:GetChild("ReTryUploadBtn", self.bottomPanel):Hide()
  self:GetChild("ShowADBtn", self.bottomPanel):Hide()
  self:GetChild("SmallUnlockBtn", self.bottomPanel):Hide()
  self:GetChild("BackBtn", self.bottomPanel):Hide()
  self:GetChild("ConserveEditBtn", self.bottomPanel):Hide()
  self:GetChild("SmallUpdateSaleBtn", self.bottomPanel):Hide()
  self:GetChild("SmallReEnableSaleBtn", self.bottomPanel):Hide()
  self:GetChild("SmallDeleteBtn", self.bottomPanel):Hide()
  self:GetChild("UpdateBtn", self.bottomPanel):Hide()
  self:GetChild("CancelUpdateBtn", self.bottomPanel):Hide()
  self:GetChild("ImportBtn", self.bottomPanel):Hide()
end

function ResourceShopItemDetailView:SetCenterTemplatePos(template, y)
  local parentName = self.centerPanel:GetName() .. "Sliding"
  template:SetPoint("top", parentName .. "Plane", "top", 0, y)
  template:Show()
end

function ResourceShopItemDetailView:ShowSelectTagView(tags, selectTagIds)
  local tagDef = self.define.selectTagView
  self.selectTagView:Show()
  self:GetChild("TitleName", self.selectTagView):SetText(tagDef.title)
  local count = 0
  for k, v in pairs(selectTagIds) do
    if 0 < v then
      count = count + 1
    end
  end
  self:UpdateSelectTagViewTips(count, self.define.maxTagNum)
  self:HideAllTags()
  
  local function getBeforeTagCount(groupIndex)
    local count = 0
    if 0 < groupIndex then
      for i = 1, groupIndex do
        count = count + #tags[i].tags
      end
    end
    return count
  end
  
  local function isSelectedTagId(tagId)
    for i = 1, #selectTagIds do
      if selectTagIds[i] == tagId then
        return true
      end
    end
    return false
  end
  
  local parentName = self:GetChild("Sliding", self.selectTagView):GetName()
  local tagTitleTypeName = "Frame"
  local tagTitleTemplateName = "ResourceShopItemDetail_tagTitle"
  local tagTypeName = "Button"
  local tagTemplateName = "ResourceShopItemDetail_tag"
  local x = tagDef.titleOffsetX
  local y = tagDef.titleOffsetY
  for i = 1, #tags do
    local tagTitle = self.tagTitles[i]
    if not tagTitle then
      local tagTitleName = parentName .. "TagTitle" .. i
      tagTitle = UIFrameMgr:CreateFrameByTemplate(tagTitleTypeName, tagTitleName, tagTitleTemplateName, parentName)
      self.tagTitles[i] = tagTitle
    end
    tagTitle:Show()
    self:GetChild("Text", tagTitle):SetText(tags[i].name)
    x = tagDef.titleOffsetX
    tagTitle:SetPoint("left", parentName .. "Plane", "topleft", x, y)
    x = x + tagDef.tagOffsetX
    local k = 1
    for j = 1, #tags[i].tags do
      local tagIndex = getBeforeTagCount(i - 1) + j
      local tag = self.tags[tagIndex]
      if not tag then
        local tagName = parentName .. "TagTitle" .. i .. "Tag" .. j
        tag = UIFrameMgr:CreateFrameByTemplate(tagTypeName, tagName, tagTemplateName, parentName)
        self.tags[tagIndex] = tag
      end
      tag:Show()
      local tagId = tags[i].tags[j].id
      tag:SetClientID(tagId)
      if isSelectedTagId(tagId) then
        self:GetChild("SelectIcon", tag):Show()
        self:GetChild("SelectIconCorner", tag):Show()
      else
        self:GetChild("SelectIcon", tag):Hide()
        self:GetChild("SelectIconCorner", tag):Hide()
      end
      self:GetChild("AddIcon", tag):Hide()
      self:GetChild("Name", tag):SetText(tags[i].tags[j].name)
      tag:SetPoint("left", parentName .. "Plane", "topleft", x + (k - 1) * tagDef.tagWidth, y)
      k = k + 1
      local remain = j % 8
      if remain == 0 or j == #tags[i].tags then
        k = 1
        y = y + tagDef.tagHeight
      end
    end
  end
  self:GetChild("SlidingPlane", self.selectTagView):SetHeight(y)
end

function ResourceShopItemDetailView:HideAllTags()
  for i = 1, #self.tagTitles do
    self.tagTitles[i]:Hide()
  end
  for i = 1, #self.tags do
    self.tags[i]:Hide()
  end
end

function ResourceShopItemDetailView:IsSelectTag()
  return self.selectTagView:IsShown()
end

function ResourceShopItemDetailView:HideSelectTagView()
  self.selectTagView:Hide()
end

function ResourceShopItemDetailView:UpdateSelectTagViewTips(curTagNum, maxTagNum)
  self:GetChild("Tips", self.selectTagView):SetText(string.format(self.define.selectTagView.tips, curTagNum, maxTagNum))
end

function ResourceShopItemDetailView:SelectTag(tag, isSelect, curTagNum)
  if isSelect then
    self:GetChild("SelectIcon", tag):Show()
    self:GetChild("SelectIconCorner", tag):Show()
  else
    self:GetChild("SelectIcon", tag):Hide()
    self:GetChild("SelectIconCorner", tag):Hide()
  end
  self:UpdateSelectTagViewTips(curTagNum, self.define.maxTagNum)
end

function ResourceShopItemDetailView:ShowMoreHandlePanel(isSelf, createType, open, status)
  local morehandlePanel = self:GetChild("MoreHandlePanel", self.bottomPanel)
  if morehandlePanel:IsShown() then
    morehandlePanel:Hide()
  else
    morehandlePanel:Show()
    self:GetChild("ReportBtn", morehandlePanel):Hide()
    self:GetChild("ShareBtn", morehandlePanel):Hide()
    self:GetChild("EditBtn", morehandlePanel):Hide()
    self:GetChild("CopyIdBtn", morehandlePanel):Hide()
    self:GetChild("DeleteBtn", morehandlePanel):Hide()
    if not isSelf then
      morehandlePanel:SetSize(226, 130)
      self:GetChild("ReportBtn", morehandlePanel):Show()
      self:GetChild("CopyIdBtn", morehandlePanel):Show()
      self:GetChild("CopyIdBtn", morehandlePanel):SetPoint("top", morehandlePanel:GetName(), "top", 0, 70)
      self:GetChild("ReportBtn", morehandlePanel):SetPoint("top", morehandlePanel:GetName(), "top", 0, 10)
    elseif createType == self.define.createType.plugin and status ~= SkuStatus.BreakRule and status ~= SkuStatus.Review and status ~= SkuStatus.Updating then
      morehandlePanel:SetSize(226, 130)
      local itemState = tonumber(open)
      local itemStateDef = GetInst("ResourceDataManager").define.itemState
      if itemState == itemStateDef.hide then
        self:GetChild("EditBtn", morehandlePanel):Show()
        self:GetChild("DeleteBtn", morehandlePanel):Show()
        self:GetChild("EditBtn", morehandlePanel):SetPoint("top", morehandlePanel:GetName(), "top", 0, 10)
        self:GetChild("DeleteBtn", morehandlePanel):SetPoint("top", morehandlePanel:GetName(), "top", 0, 70)
      else
        self:GetChild("EditBtn", morehandlePanel):Show()
        self:GetChild("CopyIdBtn", morehandlePanel):Show()
        self:GetChild("EditBtn", morehandlePanel):SetPoint("top", morehandlePanel:GetName(), "top", 0, 10)
        self:GetChild("CopyIdBtn", morehandlePanel):SetPoint("top", morehandlePanel:GetName(), "top", 0, 70)
      end
    else
      morehandlePanel:SetSize(226, 70)
      self:GetChild("CopyIdBtn", morehandlePanel):Show()
      self:GetChild("CopyIdBtn", morehandlePanel):SetPoint("top", morehandlePanel:GetName(), "top", 0, 10)
    end
  end
end

function ResourceShopItemDetailView:ShieldListView(isShield)
  local sliding = self:GetChild("Sliding", self.centerPanel)
  if isShield then
    sliding:setDealMsg(true)
    if getglobal("ResourceShopFirstPageList") then
      getglobal("ResourceShopFirstPageList"):setDealMsg(false)
    end
    if getglobal("ResourceShopKindList") then
      getglobal("ResourceShopKindList"):setDealMsg(false)
    end
    if getglobal("ResourceShopTopicList") then
      getglobal("ResourceShopTopicList"):setDealMsg(false)
    end
    if getglobal("ResourceShopMineSellList") then
      getglobal("ResourceShopMineSellList"):setDealMsg(false)
    end
    if getglobal("ResourceShopMineBuyList") then
      getglobal("ResourceShopMineBuyList"):setDealMsg(false)
    end
    if getglobal("ResourceShopMineCollectList") then
      getglobal("ResourceShopMineCollectList"):setDealMsg(false)
    end
  else
    sliding:setDealMsg(false)
    if getglobal("ResourceShopFirstPageList") then
      getglobal("ResourceShopFirstPageList"):setDealMsg(true)
    end
    if getglobal("ResourceShopKindList") then
      getglobal("ResourceShopKindList"):setDealMsg(true)
    end
    if getglobal("ResourceShopTopicList") then
      getglobal("ResourceShopTopicList"):setDealMsg(true)
    end
    if getglobal("ResourceShopMineSellList") then
      getglobal("ResourceShopMineSellList"):setDealMsg(true)
    end
    if getglobal("ResourceShopMineBuyList") then
      getglobal("ResourceShopMineBuyList"):setDealMsg(true)
    end
    if getglobal("ResourceShopMineCollectList") then
      getglobal("ResourceShopMineCollectList"):setDealMsg(true)
    end
  end
end

function ResourceShopItemDetailView:ShowAgreement(isShow, isShowAgree)
  local agreementTemplate = self.templates[self.define.templateType.agreement]
  if isShow then
    agreementTemplate:Show()
    if isAbroadEvn and isAbroadEvn() and getglobal("MessageBoxFrame") then
      agreementTemplate:SetPoint("bottomleft", "MessageBoxFrameLeftBtn", "topleft", 0, 0)
    else
      local leftBtn = GetInst("MessageBoxFrameMgr"):getWidgets("messageBoxFrameLeftBtn")
      if leftBtn then
        local x, y
        local rect = GetMiniUINodeToRootRect(leftBtn)
        y = rect.y - agreementTemplate:GetHeight()
        x = rect.x
        agreementTemplate:SetPoint("topleft", "UIClient", "topleft", x, y)
      end
    end
    self:GetChild("Tips", agreementTemplate):SetText(GetS(self.define.agreementTipsId))
    if isShowAgree then
      self:GetChild("Fg", agreementTemplate):Show()
    else
      self:GetChild("Fg", agreementTemplate):Hide()
    end
  else
    agreementTemplate:Hide()
  end
end

function ResourceShopItemDetailView:IsAgree()
  local agreementTemplate = self.templates[self.define.templateType.agreement]
  local fg = self:GetChild("Fg", agreementTemplate)
  return fg:IsShown()
end

function ResourceShopItemDetailView:ShowAgree()
  local agreementTemplate = self.templates[self.define.templateType.agreement]
  local fg = self:GetChild("Fg", agreementTemplate)
  if fg:IsShown() then
    fg:Hide()
  else
    fg:Show()
  end
end

function ResourceShopItemDetailView:loadResIcon(itemInfo, showType)
  local resourceListTemplate = self.templates[self.define.templateType.resourceList]
  local centerPanelDef = self.define.centerPanel
  local resourceIds = {}
  if showType == self.define.showType.create then
    resourceIds = utils.split(itemInfo.src_list, ",")
  else
    for i = 1, #itemInfo.list_detail do
      local aResourceId = itemInfo.list_detail[i].id
      table.insert(resourceIds, aResourceId)
    end
  end
  for i = 1, centerPanelDef.resourceMaxNum do
    local resourceBtn = self:GetChild("Btn" .. i, resourceListTemplate)
    if i < #resourceIds + 1 then
      local isShowResIcon = self:GetChild("Icon", resourceBtn):IsShown()
      if not isShowResIcon and showType ~= self.define.showType.create then
        local itemId = itemInfo.uin .. "_" .. itemInfo.id
        local iconUrls = GetInst("ResourceService"):GetSkuThumbnailUrl(itemId)
        GetInst("ResourceService"):GetResourceThumbnail(iconUrls[i], self:GetChild("Icon", resourceBtn):GetName(), nil, nil, true)
      end
    end
  end
end

function ResourceShopItemDetailView:UpdateChooseItem()
end

function ResourceShopItemDetailView:ShowChooseItem(index)
  local resourceListTemplate = self.templates[self.define.templateType.resourceList]
  local centerPanelDef = self.define.centerPanel
  local obj
  for i = 1, centerPanelDef.resourceMaxNum do
    local resourceBtn = self:GetChild("Btn" .. i, resourceListTemplate)
    if resourceBtn then
      if resourceBtn:GetClientID() == index then
        obj = resourceBtn
      end
      if resourceBtn:IsShown() then
        self:GetChild("Check", resourceBtn):Hide()
      end
    end
  end
  if obj then
    self:GetChild("Check", obj):Show()
  end
end

function ResourceShopItemDetailView:GetChooseItemIndex()
  local resourceListTemplate = self.templates[self.define.templateType.resourceList]
  local centerPanelDef = self.define.centerPanel
  for i = 1, centerPanelDef.resourceMaxNum do
    local resourceBtn = self:GetChild("Btn" .. i, resourceListTemplate)
    if resourceBtn and self:GetChild("Check", resourceBtn):IsShown() then
      return i
    end
  end
  return -1
end

function ResourceShopItemDetailView:GetChooseItemResId(showType, index, itemInfo)
  if showType == self.define.showType.lookUp then
    local resourceIds = {}
    for i = 1, #itemInfo.list_detail do
      local aResourceId = itemInfo.list_detail[i].id
      table.insert(resourceIds, aResourceId)
    end
    local resourceListTemplate = self.templates[self.define.templateType.resourceList]
    local centerPanelDef = self.define.centerPanel
    for i = 1, centerPanelDef.resourceMaxNum do
      local resourceBtn = self:GetChild("Btn" .. i, resourceListTemplate)
      if resourceBtn and resourceBtn:IsShown() and resourceBtn:GetClientID() == index then
        return tostring(itemInfo.uin .. "_" .. resourceIds[index])
      end
    end
  end
  return ""
end

function ResourceShopItemDetailView:UpdateUI_WaterMark_Plugin()
  if self.m_pluginPlane and self.m_pluginPlane:IsShown() then
    for _, v in pairs(self.pluginItems) do
      local tmpWait = self:GetChild("TexWait", v)
      if v:IsShown() then
        local icon = self:GetChild("Icon", v)
        local parentName = icon:GetName()
        if icon:IsShown() then
          tmpWait:Hide()
        else
          tmpWait:Show()
          local angle = tmpWait:GetAngle()
          angle = angle + 10
          if 360 < angle then
            angle = 0
          end
          tmpWait:SetAngle(angle)
        end
      else
        tmpWait:Hide()
      end
    end
  end
end

function ResourceShopItemDetailView:UpdateUI_BottomArrowIcon()
  local SlidingFrame = self:GetChild("Sliding", self.centerPanel)
  local curPlaneH = SlidingFrame:GetHeight()
  local curOffsetY = SlidingFrame:getCurOffsetY()
  local bottomArrowIcon = self:GetChild("BottomArrowIcon", self.bottomPanel)
  if self.posY + self.offsetY - curPlaneH + curOffsetY <= 10 then
    bottomArrowIcon:Hide()
  else
    bottomArrowIcon:Show()
  end
end

function ResourceShopItemDetailView:UpdateUI_WaterMark_UI(showType)
  if showType == self.define.showType.lookUp then
    local resourceListTemplate = self.templates[self.define.templateType.resourceList]
    local centerPanelDef = self.define.centerPanel
    for i = 1, centerPanelDef.resourceMaxNum do
      local resourceBtn = self:GetChild("Btn" .. i, resourceListTemplate)
      local tmpWait = self:GetChild("TexWait", resourceBtn)
      local downloaded = self:GetChild("DownloadedIcon", resourceBtn)
      if resourceBtn:IsShown() then
        local Icon = self:GetChild("Icon", resourceBtn)
        if Icon:IsShown() or downloaded:IsShown() then
          tmpWait:Hide()
        else
          tmpWait:Show()
          local angle = tmpWait:GetAngle()
          angle = angle + 10
          if 360 < angle then
            angle = 0
          end
          tmpWait:SetAngle(angle)
        end
      else
        tmpWait:Hide()
      end
    end
    self:UpdateUI_WaterMark_Plugin()
  end
  self:UpdateUI_BottomArrowIcon()
end

function ResourceShopItemDetailView:OpenSelectCostView(param)
  if not self.selectCost.isInitCostView then
    self.selectCost.isInitCostView = true
    
    local function buildView()
      local i, y = 1, 0
      local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
      for k, v in pairsByKeys(selectCostTypeDef.cfg) do
        if k and v then
          local op = self:GetChild("OptionBox" .. i, self.selectCostView)
          local Name = self:GetChild("OptionBox" .. i .. "Name", self.selectCostView)
          local Icon = self:GetChild("OptionBox" .. i .. "Icon", self.selectCostView)
          local Plane = self:GetChild("OptionBoxPlane", self.selectCostView)
          Name:SetText(v.text or "")
          if v.icon then
            Icon:SetTexUV(v.icon)
            Icon:Show()
          else
            Icon:Hide()
          end
          op:SetClientString(v.clientString)
          op:SetPoint("top", Plane:GetName(), "top", 0, (i - 1) * 69 + 10)
          op:Show()
          y = y + op:GetHeight() + 29
          Plane:SetHeight(y)
          i = i + 1
        end
      end
    end
    
    buildView()
  end
  self.selectCost.CloseCallBack = param.close_Callback
  self.selectCostView:Show()
end

function ResourceShopItemDetailView:CloseSelectCostView(ret)
  if type(self.selectCost.CloseCallBack) == "function" then
    self.selectCost.CloseCallBack(ret)
  end
  self.selectCostView:Hide()
end
