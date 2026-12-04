local ResourceShopView = Class("ResourceShopView", ClassList.UIBaseView)

function ResourceShopView:Create(param)
  return ClassList.ResourceShopView.new(param)
end

function ResourceShopView:Init()
  self.titleText = getglobal("ResourceShopHeadTitle")
  self.miniCoinText = getglobal("ResourceShopTopPanelMyMiniCoinFont")
  self.miniCoinAnim = getglobal("ResourceShopTopPanelMyMiniCoinUvA")
  self.miniBeanText = getglobal("ResourceShopTopPanelMyMiniBeanFont")
  self.miniBeanAnim = getglobal("ResourceShopTopPanelMyMiniBeanUvA")
  self.tabList = getglobal("ResourceShopTabList")
  self.gMFrame = getglobal("ResourceShopGMFrame")
  self.downloadItemView = getglobal("ResourceShopItemDownload")
  self.goCenterBtn = getglobal("ResourceShopGoCenterBtn")
  self.searchTypeSelect = getglobal("ResourceShopSearchBarTypeSelect")
  local obj = getglobal("ResourceShopNSearchBtnDefault")
  if obj then
    obj:SetText(GetS(21866))
  end
end

function ResourceShopView:SetTitleText(text)
  self.titleText:SetText(text)
end

function ResourceShopView:SetMiniCoinText(coinNum)
  self.miniCoinText:SetText(coinNum)
end

function ResourceShopView:ShowMiniCoinAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.miniCoinText:GetText())
    local curNum = AccountManager:getAccountData():getMiniCoin()
    if lastNum < curNum then
      self.miniCoinAnim:SetUVAnimation(60, false)
    end
  end
end

function ResourceShopView:SetMiniBeanText(beanNum)
  self.miniBeanText:SetText(beanNum)
end

function ResourceShopView:ShowMiniBeanAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.miniBeanText:GetText())
    local curNum = AccountManager:getAccountData():getMiniBean()
    if lastNum < curNum then
      self.miniBeanAnim:SetUVAnimation(60, false)
    end
  end
end

function ResourceShopView:InitTabList()
  local typeName = "Button"
  local tabTemplateName = "ResourceShopTabBtn"
  local childTabTemplateName = "ResourceShopChildTabBtn"
  local tabListName = self.tabList:GetName()
  local tabListPlaneName = self.tabList:GetName() .. "Plane"
  local y = 0
  for i = 1, #self.define.tabs do
    local tabName = self.tabList:GetName() .. "Tab" .. i
    local tab = UIFrameMgr:CreateFrameByTemplate(typeName, tabName, tabTemplateName, tabListName)
    self:GetChild("Name", tab):SetText(self.define.tabs[i].title)
    tab:SetPoint("topleft", tabListPlaneName, "topleft", 0, y)
    tab:SetClientID(self.define.tabs[i].index)
    tab:Show()
    local dir = self:GetChild("Dir", tab)
    local open = self:GetChild("Open", dir)
    local close = self:GetChild("Close", dir)
    local replaceobj = self.define.tabs[i].replaceWidget and getglobal(self.define.tabs[i].replaceWidget)
    if self.define.tabs[i].replaceType and replaceobj then
      replaceobj:SetClientID(self.define.tabs[i].index)
      tab:Hide()
      if self.define.tabs[i].replaceType == "search" then
        self.searchTypeSelect:Hide()
        GetInst("CommSearchToolbarCtrl"):SetSearchTypeAutoJudge(true)
      end
    else
      y = y + self.define.tabHeight
      if replaceobj then
        replaceobj:Hide()
      end
    end
    for j = 1, #self.define.tabs[i].childTabs do
      close:Show()
      local childTabName = self.tabList:GetName() .. "Tab" .. i .. "Tab" .. j
      local childTab = UIFrameMgr:CreateFrameByTemplate(typeName, childTabName, childTabTemplateName, tabListName)
      self:GetChild("Name", childTab):SetText(self.define.tabs[i].childTabs[j].title)
      childTab:SetPoint("topleft", tabListPlaneName, "topleft", 5, y)
      childTab:SetClientID(self.define.tabs[i].childTabs[j].index)
      childTab:Show()
      y = y + self.define.childTabHeight
    end
  end
  getglobal(tabListPlaneName):SetHeight(y)
end

function ResourceShopView:UpdateTabList(tabIndex, childTabIndex)
  local tabListPlaneName = self.tabList:GetName() .. "Plane"
  local y = 0
  for i = 1, #self.define.tabs do
    local btn, name, normal, checked, icon
    local tab = self:GetChild("Tab" .. i, self.tabList)
    local name = self:GetChild("Name", tab)
    local normal = self:GetChild("Normal", tab)
    local checked = self:GetChild("Checked", tab)
    local icon = self:GetChild("Icon", tab)
    local dir = self:GetChild("Dir", tab)
    local open = self:GetChild("Open", dir)
    local close = self:GetChild("Close", dir)
    tab:SetPoint("topleft", tabListPlaneName, "topleft", 0, y)
    icon:SetTextureHuiresXml(self.define.tabs[i].xml)
    icon:SetTexUV(self.define.tabs[i].icon)
    local replaceobj = self.define.tabs[i].replaceWidget and getglobal(self.define.tabs[i].replaceWidget)
    if self.define.tabs[i].replaceType and replaceobj then
      replaceobj:SetClientID(self.define.tabs[i].index)
      tab:Hide()
    else
      y = y + self.define.tabHeight
      if replaceobj then
        replaceobj:Hide()
      end
    end
    if i == tabIndex then
      normal:Hide()
      checked:Show()
      checked:SetTexRelUV(0.8, 0.8)
      name:SetTextColor(self.define.tabs[i].cColor[1], self.define.tabs[i].cColor[2], self.define.tabs[i].cColor[3])
      if 0 < #self.define.tabs[i].childTabs then
        open:Show()
        close:Hide()
      end
      for j = 1, #self.define.tabs[i].childTabs do
        local tab = self:GetChild("Tab" .. i .. "Tab" .. j, self.tabList)
        local checked = self:GetChild("Checked", tab)
        tab:Show()
        tab:SetPoint("topleft", tabListPlaneName, "topleft", 5, y)
        y = y + self.define.childTabHeight
        if j == childTabIndex then
          checked:Show()
        else
          checked:Hide()
        end
      end
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(self.define.tabs[i].nColor[1], self.define.tabs[i].nColor[2], self.define.tabs[i].nColor[3])
      if 0 < #self.define.tabs[i].childTabs then
        open:Hide()
        close:Show()
      end
      for j = 1, #self.define.tabs[i].childTabs do
        local tab = self:GetChild("Tab" .. i .. "Tab" .. j, self.tabList)
        if tab then
          tab:Hide()
        end
      end
    end
  end
end

function ResourceShopView:ShowSearchBar(tabIndex)
  getglobal("ResourceShopSearchBar"):Hide()
  local searchReplaced = false
  for index, tab in ipairs(self.define.tabs) do
    local replaceobj = tab.replaceWidget and getglobal(tab.replaceWidget)
    if tab.replaceType == "search" and replaceobj then
      searchReplaced = true
      break
    end
  end
  local tabs = self.define.tabs[tabIndex]
  if searchReplaced then
    if tabs and tabs.searchbar then
      local replaceobj = tabs.replaceWidget and getglobal(tabs.replaceWidget)
      if tabs.replaceType == "search" and replaceobj then
        getglobal("ResourceShopSearchBar"):Show()
      end
    end
  elseif tabs and tabs.searchbar then
    getglobal("ResourceShopSearchBar"):Show()
  end
end

function ResourceShopView:OpenHelpView()
  getglobal("ResourceShopHelp"):Show()
  getglobal("ResourceShopHelpBoxContent"):SetText(self.define.help.content, self.define.help.contentColor[1], self.define.help.contentColor[2], self.define.help.contentColor[3])
  getglobal("ResourceShopHelpTitleName"):SetText(self.define.help.title)
  local lines = getglobal("ResourceShopHelpBoxContent"):GetTextLines()
  if lines <= self.define.help.line then
    getglobal("ResourceShopHelpBoxPlane"):SetSize(self.define.help.size[1], self.define.help.size[2])
    getglobal("ResourceShopHelpBoxContent"):SetSize(self.define.help.size[1], self.define.help.size[2])
  else
    getglobal("ResourceShopHelpBoxPlane"):SetSize(self.define.help.size[1], self.define.help.size[2] + (lines - self.define.help.line) * self.define.help.offsetY)
    getglobal("ResourceShopHelpBoxContent"):SetSize(self.define.help.size[1], self.define.help.size[2] + (lines - self.define.help.line) * self.define.help.offsetY)
  end
end

function ResourceShopView:CloseHelpView()
  getglobal("ResourceShopHelp"):Hide()
end

function ResourceShopView:OpenCreateGoodsView()
  getglobal("ResourceShopCreateGoods"):Show()
end

function ResourceShopView:CloseCreateGoodsView()
  getglobal("ResourceShopCreateGoods"):Hide()
end

function ResourceShopView:UpdateItem(item, param)
  if param.id == self.define.specialItemId.add then
    self:ShowItemIcon(item, false)
    self:ShowItemUnlockIcon(item, false)
    self:ShowItemAddIcon(item, true)
    self:ShowItemName(item, false)
    self:ShowItemAuthorName(item, false)
    self:ShowItemKindName(item, false)
    self:ShowItemTag(item, false)
    self:ShowItemCollectBtn(item, false)
    self:ShowItemBottomBtns(item, false)
  elseif param.id == self.define.specialItemId.unlock then
    self:ShowItemIcon(item, false)
    self:ShowItemAddIcon(item, false)
    self:ShowItemUnlockIcon(item, true)
    self:ShowItemName(item, false)
    self:ShowItemAuthorName(item, false)
    self:ShowItemKindName(item, false)
    self:ShowItemTag(item, false)
    self:ShowItemCollectBtn(item, false)
    self:ShowItemBottomBtns(item, false)
  else
    self:ShowItemIcon(item, true, param)
    self:ShowItemAddIcon(item, false)
    self:ShowItemUnlockIcon(item, false)
    self:ShowItemName(item, true, param)
    self:ShowItemAuthorName(item, true, param)
    self:ShowItemKindName(item, true, param)
    self:ShowItemTag(item, true, param)
    self:ShowItemCollectBtn(item, true, param)
    self:ShowItemBottomBtns(item, true, param)
  end
end

function ResourceShopView:ShowPluginCover(item, IsPlugin)
  if IsPlugin then
    self:GetChild("IconBg", item):Hide()
    self:GetChild("IconShadow", item):Hide()
    self:GetChild("Icon", item):Hide()
    self:GetChild("Cover", item):Show()
  else
    self:GetChild("IconBg", item):Show()
    self:GetChild("IconShadow", item):Show()
    self:GetChild("Icon", item):Show()
    self:GetChild("Cover", item):Hide()
  end
end

function ResourceShopView:CheckTexSetErr(item, IsPlugin)
  if item.SetPicIsErr and item:SetPicIsErr() then
    if IsPlugin then
      item:SetTexture(GetInst("ResourceService").define.pluginDefaultIconTex)
    else
      item:SetTexture(GetInst("ResourceService").define.thumbnailDefaultTex)
    end
    HandleCoverClipping(item)
  end
end

function ResourceShopView:ShowItemIcon(item, isShow, param)
  self:GetChild("Cover", item):Hide()
  if isShow then
    self:GetChild("Icon", item):Hide()
    local itemInfo = param.itemInfo
    if itemInfo then
      local itemId = itemInfo.uin .. "_" .. itemInfo.id
      local IsPlugin = false
      if itemInfo.type and itemInfo.type == SkuType.plugin then
        IsPlugin = true
      end
      if param.list and param.index then
        local function callback(index, path, isexist)
          self:ShowPluginCover(item, IsPlugin)
          
          if isexist then
            if IsPlugin then
              getglobal(item:GetName() .. "Cover"):SetTexture(path)
              self:CheckTexSetErr(getglobal(item:GetName() .. "Cover"), IsPlugin)
            else
              getglobal(item:GetName() .. "Icon"):SetTexture(path)
            end
          else
            local item = param.list:cellAtIndex(index - 1)
            if item then
              if IsPlugin then
                getglobal(item:GetName() .. "Cover"):SetTexture(path)
                self:CheckTexSetErr(getglobal(item:GetName() .. "Cover"))
              else
                getglobal(item:GetName() .. "Icon"):SetTexture(path)
              end
            end
          end
          if IsPlugin then
            HandleCoverClipping(self:GetChild("Cover", item))
          end
        end
        
        GetInst("ResourceService"):GetSkuCoverThumbnail(itemId, nil, param.index, callback)
      else
        self:ShowPluginCover(item, IsPlugin)
        local icon = self:GetChild("Icon", item)
        if IsPlugin then
          icon = self:GetChild("Cover", item)
        end
        GetInst("ResourceService"):GetSkuCoverThumbnail(itemId, icon:GetName(), nil, nil)
        if IsPlugin then
          HandleCoverClipping(self:GetChild("Cover", item))
        end
      end
    end
  else
    self:GetChild("IconBg", item):Hide()
    self:GetChild("IconShadow", item):Hide()
    self:GetChild("Icon", item):Hide()
  end
end

function ResourceShopView:ShowItemAddIcon(item, isShow)
  if isShow then
    self:GetChild("AddAndUnlockIconBg", item):Show()
    self:GetChild("AddIcon", item):Show()
    self:GetChild("AddIcon", item):SetBlendAlpha(0.5)
    if self:GetChild("PushedAddIcon", item) then
      self:GetChild("PushedAddIcon", item):Show()
      self:GetChild("PushedAddIcon", item):SetBlendAlpha(0.5)
    end
    self:GetChild("AddDesc", item):Show()
  else
    self:GetChild("AddAndUnlockIconBg", item):Hide()
    self:GetChild("AddIcon", item):Hide()
    if self:GetChild("PushedAddIcon", item) then
      self:GetChild("PushedAddIcon", item):Hide()
    end
    self:GetChild("AddDesc", item):Hide()
  end
end

function ResourceShopView:ShowItemUnlockIcon(item, isShow)
  if isShow then
    self:GetChild("AddAndUnlockIconBg", item):Show()
    self:GetChild("UnlockIcon", item):Show()
    self:GetChild("UnlockIcon", item):SetBlendAlpha(0.5)
    self:GetChild("UnlockDesc", item):Show()
  else
    self:GetChild("AddAndUnlockIconBg", item):Hide()
    self:GetChild("UnlockIcon", item):Hide()
    self:GetChild("UnlockDesc", item):Hide()
  end
end

function ResourceShopView:ShowItemName(item, isShow, param)
  if isShow then
    self:GetChild("NameBg", item):Show()
    self:GetChild("Name", item):Show()
    local itemInfo = param.itemInfo
    if itemInfo then
      local itemName = itemInfo.name
      local isUpdating = GetInst("ResourceDataManager"):IsSelfPluginPackageInUpdating(itemInfo)
      if isUpdating and itemInfo.name_update then
        itemName = itemInfo.name_update
      end
      DefMgr:filterStringDirect(itemName)
      self:GetChild("Name", item):SetText(itemName)
    end
  else
    self:GetChild("NameBg", item):Hide()
    self:GetChild("Name", item):Hide()
  end
end

function ResourceShopView:ShowItemAuthorName(item, isShow, param)
  if isShow then
    self:GetChild("AuthorIcon", item):Show()
    self:GetChild("AuthorName", item):Show()
    local itemInfo = param.itemInfo
    if itemInfo then
      DefMgr:filterStringDirect(itemInfo.nickname)
      self:GetChild("AuthorName", item):SetText(itemInfo.nickname)
    end
  else
    self:GetChild("AuthorIcon", item):Hide()
    self:GetChild("AuthorName", item):Hide()
  end
end

function ResourceShopView:ShowItemKindName(item, isShow, param)
  if isShow then
    self:GetChild("KindIcon", item):Show()
    self:GetChild("KindName", item):Show()
    local itemInfo = param.itemInfo
    if itemInfo then
      local itemKindName = self.define.kindName[itemInfo.type]
      if itemInfo.type and itemInfo.type == SkuType.plugin then
        self:GetChild("KindIcon", item):SetTextureHuiresXml("ui/mobile/texture0/common_icon.xml")
        self:GetChild("KindIcon", item):SetTexUV("icon_pluginpack")
        self:GetChild("KindIcon", item):SetSize(16, 16)
      else
        self:GetChild("KindIcon", item):SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
        self:GetChild("KindIcon", item):SetTexUV("icon_resource")
        self:GetChild("KindIcon", item):SetSize(12, 15)
      end
      if itemKindName then
        self:GetChild("KindName", item):SetText(itemKindName)
      end
    end
  else
    self:GetChild("KindIcon", item):Hide()
    self:GetChild("KindName", item):Hide()
  end
end

function ResourceShopView:ShowItemTag(item, isShow, param)
  if isShow then
    local itemInfo = param.itemInfo
    if itemInfo then
      local itemState = tonumber(itemInfo.open)
      local itemStateDef = GetInst("ResourceDataManager").define.itemState
      local isOwner = GetInst("ResourceDataManager"):ItemOwnerIsSelf(itemInfo)
      local downloadState = GetSkuDownloadStatus(itemInfo.uin .. "_" .. itemInfo.id)
      local status = GetSkuStatus(itemInfo.uin .. "_" .. itemInfo.id)
      local updateState = GetInst("ResourceDataManager"):GetPluginPackageNeedUpdateState(itemInfo)
      if itemState == itemStateDef.hide then
        self:GetChild("Tag", item):Show()
        self:GetChild("TagBg", item):SetGray(true)
        self:GetChild("TagName", item):SetText(GetS(self.define.hideTagId))
      elseif (status == SkuStatus.Review or status == SkuStatus.Updating) and isOwner then
        self:GetChild("Tag", item):Show()
        self:GetChild("TagBg", item):SetGray(false)
        self:GetChild("TagBg", item):SetTexUV("label_information_purple")
        self:GetChild("TagName", item):SetText(GetS(self.define.inReviewTagId))
      elseif status == SkuStatus.BeModified and (not itemInfo.black_stat or itemInfo.black_stat and itemInfo.black_stat == 3) and isOwner then
        self:GetChild("Tag", item):Show()
        self:GetChild("TagBg", item):SetGray(false)
        self:GetChild("TagBg", item):SetTexUV("label_information_purple")
        self:GetChild("TagName", item):SetText(GetS(self.define.beModifiedId))
      elseif status == SkuStatus.BreakRule then
        self:GetChild("Tag", item):Show()
        self:GetChild("TagBg", item):SetGray(false)
        self:GetChild("TagBg", item):SetTexUV("label_information_red")
        self:GetChild("TagName", item):SetText(GetS(self.define.breakRuleTagId))
      elseif status == SkuStatus.ReviewFail then
        self:GetChild("Tag", item):Show()
        self:GetChild("TagBg", item):SetGray(false)
        self:GetChild("TagBg", item):SetTexUV("label_information_download")
        self:GetChild("TagName", item):SetText(GetS(self.define.reviewFailedTagId))
      elseif updateState == PluginPackageLocalStatus.old and not isOwner then
        self:GetChild("Tag", item):Show()
        self:GetChild("TagBg", item):SetGray(false)
        self:GetChild("TagBg", item):SetTexUV("label_information_share")
        self:GetChild("TagName", item):SetText(GetS(self.define.toBeUpdatedId))
      else
        self:GetChild("TagBg", item):SetGray(false)
        if itemInfo.rank and (itemInfo.rank == self.define.goodsTagRankDef.selected or itemInfo.rank == self.define.goodsTagRankDef.official) then
          self:GetChild("Tag", item):Show()
          self:GetChild("TagBg", item):SetTexUV(self.define.goodsTagRankDef[itemInfo.rank].texUV)
          self:GetChild("TagName", item):SetText(GetS(self.define.goodsTagRankDef[itemInfo.rank].textId))
        else
          self:GetChild("Tag", item):Hide()
        end
      end
    end
  else
    self:GetChild("Tag", item):Hide()
  end
end

function ResourceShopView:ShowItemCollectBtn(item, isShow, param)
  if isShow and param.itemInfo then
    self:GetChild("CollectBtn", item):Show()
    local isCollected = GetInst("ResourceService"):GoodsIsSelfCollection(param.itemInfo.uin .. "_" .. param.itemInfo.id)
    if isCollected then
      self:GetChild("CollectBtnIcon", item):SetTexUV("icon_like_h")
    else
      self:GetChild("CollectBtnIcon", item):SetTexUV("icon_like_n")
    end
  else
    self:GetChild("CollectBtn", item):Hide()
  end
end

function ResourceShopView:ShowItemBottomBtns(item, isShow, param)
  if isShow then
    local bottomBtns = self:GetChild("BottomBtns", item)
    bottomBtns:Show()
    self:HideItemBottomBtns(item)
    local itemInfo = param.itemInfo
    local updateState, isLatestUploaded = GetInst("ResourceDataManager"):GetPluginPackageNeedUpdateState(itemInfo)
    if itemInfo then
      local itemState = tonumber(itemInfo.open)
      local isOwner = GetInst("ResourceDataManager"):ItemOwnerIsSelf(itemInfo)
      local itemStateDef = GetInst("ResourceDataManager").define.itemState
      local status = GetSkuStatus(itemInfo.uin .. "_" .. itemInfo.id)
      if itemState == itemStateDef.hide and itemInfo.uin and itemInfo.id and GetInst("ResourceService"):CheckIsInSkuBuyList(itemInfo.uin .. "_" .. itemInfo.id) then
        itemState = itemStateDef.onSale
      end
      if status ~= SkuStatus.BreakRule and updateState == PluginPackageLocalStatus.new and isLatestUploaded and getglobal("ResourceShopMineSellList"):IsShown() then
        if isOwner then
          self:GetChild("UpdateSaleBtn", bottomBtns):Show()
        end
      elseif status == SkuStatus.BeModified and (not itemInfo.black_stat or itemInfo.black_stat and itemInfo.black_stat == 3) and isOwner then
        self:GetChild("ReTryUploadBtn", bottomBtns):Show()
      elseif itemState == itemStateDef.inReview then
        if isOwner then
          self:GetChild("LookUpBtn", bottomBtns):Show()
        end
      elseif itemState == itemStateDef.onSale then
        local downloadState = GetSkuDownloadStatus(itemInfo.uin .. "_" .. itemInfo.id)
        if isOwner then
          if status == SkuStatus.Review then
            self:GetChild("LookUpBtn", bottomBtns):Show()
          elseif status == SkuStatus.BreakRule then
            self:GetChild("DeleteBtn", bottomBtns):Show()
          elseif status == SkuStatus.ReviewFail then
            self:GetChild("ReTryBtn", bottomBtns):Show()
          else
            self:GetChild("LookUpBtn", bottomBtns):Show()
          end
        else
          local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
          if status == SkuStatus.BreakRule then
            self:GetChild("DeleteBtn", bottomBtns):Show()
          elseif status == SkuStatus.ReviewFail then
            self:GetChild("ReTryBtn", bottomBtns):Show()
          elseif updateState == PluginPackageLocalStatus.old then
            self:GetChild("UpdateBtn", bottomBtns):Show()
            self:GetChild("DownloadingBtn", bottomBtns):Hide()
            self:GetChild("UseBtn", bottomBtns):Hide()
          elseif status == SkuStatus.Lock then
            self:GetChild("BuyBtn", bottomBtns):Show()
            self:GetChild("BuyBtnCost", bottomBtns):SetText(itemInfo.costNum or 999)
            if itemInfo.fee_type and selectCostTypeDef.cfg[itemInfo.fee_type] and selectCostTypeDef.cfg[itemInfo.fee_type].icon then
              self:GetChild("BuyBtnIcon", bottomBtns):SetTexUV(selectCostTypeDef.cfg[itemInfo.fee_type].icon)
            end
          elseif downloadState == SkuDownloadStatus.Download then
            self:GetChild("DownloadBtn", bottomBtns):Show()
            self:GetChild("DownloadingBtn", bottomBtns):Hide()
            self:GetChild("UseBtn", bottomBtns):Hide()
          elseif downloadState == SkuDownloadStatus.Downloading then
            self:GetChild("DownloadBtn", bottomBtns):Hide()
            self:GetChild("DownloadingBtn", bottomBtns):Show()
            self:GetChild("UseBtn", bottomBtns):Hide()
            local reslist = GetInst("ResourceService"):GetSkuResourceInfo(itemInfo.uin .. "_" .. itemInfo.id)
            local states = GetInst("ResourceDataManager"):CheckResLocalStatus(reslist)
            itemInfo.resDownloadStates = {}
            for i = 1, #itemInfo.list_detail do
              local aResourceId = itemInfo.list_detail[i].id
              if not string.find(aResourceId, "_") then
                itemInfo.resDownloadStates[itemInfo.uin .. "_" .. aResourceId] = SkuDownloadStatus.Download
              else
                itemInfo.resDownloadStates[aResourceId] = SkuDownloadStatus.Download
              end
            end
            for k, v in pairs(states) do
              if not string.find(k, "_") then
                itemInfo.resDownloadStates[itemInfo.uin .. "_" .. k] = SkuDownloadStatus.AlreadyDownload
              else
                itemInfo.resDownloadStates[k] = SkuDownloadStatus.AlreadyDownload
              end
            end
            local progress = GetInst("ResourceDataManager"):GetCurDownloadProgress(itemInfo)
            local percent = math.ceil(progress * 100)
            self:GetChild("DownloadingBtnFg", bottomBtns):SetWidth(self.define.downloadFgWidth * progress)
            self:GetChild("DownloadingBtnName", bottomBtns):SetText(GetS(self.define.downloadingTips) .. " " .. percent .. "%")
          elseif downloadState == SkuDownloadStatus.AlreadyDownload then
            self:GetChild("DownloadBtn", bottomBtns):Hide()
            self:GetChild("DownloadingBtn", bottomBtns):Hide()
            if itemInfo.type ~= SkuType.plugin then
              self:GetChild("UseBtn", bottomBtns):Show()
              self:GetChild("UseBtn", bottomBtns):Enable()
              self:GetChild("ImportBtn", bottomBtns):Hide()
            else
              self:GetChild("UseBtn", bottomBtns):Hide()
              self:GetChild("ImportBtn", bottomBtns):Show()
            end
          end
        end
      elseif itemState == itemStateDef.hide then
        if isOwner then
          self:GetChild("ReEnableSaleBtn", bottomBtns):Show()
        end
      elseif itemState == itemStateDef.reviewFailed then
        if isOwner then
          self:GetChild("DeleteBtn", bottomBtns):Show()
        end
      else
        self:GetChild("LookUpBtn", bottomBtns):Show()
      end
    end
  else
    self:GetChild("BottomBtns", item):Hide()
  end
end

function ResourceShopView:HideItemBottomBtns(item)
  local bottomBtns = self:GetChild("BottomBtns", item)
  self:GetChild("BuyBtn", bottomBtns):Hide()
  self:GetChild("EnableSaleBtn", bottomBtns):Hide()
  self:GetChild("ReEnableSaleBtn", bottomBtns):Hide()
  self:GetChild("LookUpBtn", bottomBtns):Hide()
  self:GetChild("DeleteBtn", bottomBtns):Hide()
  self:GetChild("RemoveBtn", bottomBtns):Hide()
  self:GetChild("UpdateSaleBtn", bottomBtns):Hide()
  self:GetChild("UpdateBtn", bottomBtns):Hide()
  self:GetChild("DownloadBtn", bottomBtns):Hide()
  self:GetChild("DownloadingBtn", bottomBtns):Hide()
  self:GetChild("UseBtn", bottomBtns):Hide()
  self:GetChild("UseBtn", bottomBtns):Disable()
  self:GetChild("ReTryBtn", bottomBtns):Hide()
  self:GetChild("ReTryUploadBtn", bottomBtns):Hide()
  self:GetChild("ImportBtn", bottomBtns):Hide()
end

function ResourceShopView:SetGMBtnView()
  if CSOWorld:isGmCommandsEnabled() then
    self.gMFrame:Show()
  else
    self.gMFrame:Hide()
  end
end

function ResourceShopView:ShowItemDownloadView(isShow, itemName)
  if isShow then
    self.downloadItemView:Show()
    local leftDownloadCount = GetInst("ResourceService"):GetData("shop", "down_count")
    local downloadingList = GetInst("ResourceService").data.skuDownloadTaskList
    local downloadCount = leftDownloadCount - #downloadingList
    if 0 < downloadCount then
      downloadCount = "#c008000" .. downloadCount .. "#n"
      self:GetChild("ConfirmBtn", self.downloadItemView):Enable()
    else
      downloadCount = "#cff0000" .. 0 .. "#n"
      self:GetChild("ConfirmBtn", self.downloadItemView):Disable()
    end
    self:GetChild("SwitchBtnTick", self.downloadItemView):Show()
    self:GetChild("TitleName", self.downloadItemView):SetText(GetS(16361))
    DefMgr:filterStringDirect(itemName and itemName or "")
    self:GetChild("ContentName1", self.downloadItemView):SetText(GetS(16227, itemName))
    self:GetChild("ContentName2", self.downloadItemView):SetText(GetS(16228, downloadCount))
    self:GetChild("ContentName3", self.downloadItemView):SetText(GetS(16229))
  else
    self.downloadItemView:Hide()
  end
end

function ResourceShopView:ShowDownloadCollectChecked()
  local isShown = self:GetChild("SwitchBtnTick", self.downloadItemView):IsShown()
  if isShown then
    self:GetChild("SwitchBtnTick", self.downloadItemView):Hide()
  else
    self:GetChild("SwitchBtnTick", self.downloadItemView):Show()
  end
end

function ResourceShopView:IsShowDownloadCollectChecked()
  local isShown = self:GetChild("SwitchBtnTick", self.downloadItemView):IsShown()
  return isShown
end

function ResourceShopView:ShowGoCenterBtn(isFromLobby)
  if isFromLobby == ResourceCenterOpenFrom.FromMap and UGCModeMgr and UGCModeMgr:IsEditing() then
    self.goCenterBtn:Hide()
  else
    self.goCenterBtn:Show()
  end
end
