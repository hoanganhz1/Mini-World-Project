local MaterialLibCtrl = Class("MaterialLibCtrl", ClassList.UIBaseCtrl)

function MaterialLibCtrl:Create(param)
  return ClassList.MaterialLibCtrl.new(param)
end

function MaterialLibCtrl:Init(param)
  self.define.title = GetS(16200)
  self.define.kindName = {
    GetS(16203),
    GetS(4058)
  }
  local SearchService = GetInst("SearchPlatformService")
  if isAbroadEvn() then
    SearchService = GetInst("NSearchPlatformService")
  end
  self.define.tabs = {
    {
      index = 1,
      tag = "MaterialLibFirstPage",
      title = GetS(3816),
      xml = "ui/mobile/texture2/miniwork.xml",
      searchbar = "false",
      icon = "icon_home_tab",
      nColor = {
        186,
        210,
        210
      },
      cColor = {
        76,
        76,
        76
      },
      statisticsId = 1,
      childTabs = {}
    },
    {
      index = 2,
      tag = "MaterialLibKind",
      title = GetS(6660400),
      xml = "ui/mobile/texture2/shop.xml",
      searchbar = "false",
      icon = "icon_style",
      nColor = {
        186,
        210,
        210
      },
      cColor = {
        76,
        76,
        76
      },
      statisticsId = 2,
      childTabs = {
        {
          index = 1,
          title = self.define.kindName[1]
        },
        {
          index = 2,
          title = self.define.kindName[2]
        }
      }
    },
    {
      index = 3,
      tag = "MaterialLibTopic",
      title = GetS(16205),
      xml = "ui/mobile/texture2/miniwork.xml",
      searchbar = "false",
      icon = "icon_subject_tab",
      nColor = {
        186,
        210,
        210
      },
      cColor = {
        76,
        76,
        76
      },
      statisticsId = 8,
      childTabs = {}
    },
    {
      index = 4,
      tag = "MaterialLibMaterial",
      title = GetS(4777),
      xml = "ui/mobile/texture2/miniwork.xml",
      searchbar = "false",
      icon = "icon_search_tab",
      nColor = {
        186,
        210,
        210
      },
      cColor = {
        76,
        76,
        76
      },
      statisticsId = 7,
      replaceWidget = "MaterialLibNSearchBtn",
      replaceType = SearchService:ResourceABTestSwitch() and "search" or nil,
      childTabs = {}
    },
    {
      index = 5,
      tag = "MaterialLibMine",
      title = GetS(16206),
      xml = "ui/mobile/texture2/miniwork.xml",
      searchbar = "false",
      icon = "icon_mine_tab",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      statisticsId = 9,
      childTabs = {
        {
          index = 1,
          title = GetS(16207)
        },
        {
          index = 2,
          title = GetS(16208)
        },
        {
          index = 3,
          title = GetS(16209)
        }
      }
    },
    {
      index = 6,
      tag = "MaterialLibSearch",
      title = GetS(16204),
      xml = "ui/mobile/texture2/miniwork.xml",
      searchbar = "false",
      icon = "icon_search_tab",
      nColor = {
        186,
        210,
        210
      },
      cColor = {
        76,
        76,
        76
      },
      statisticsId = 7,
      replaceWidget = "MaterialLibNSearchBtn",
      replaceType = SearchService:ResourceABTestSwitch() and "search" or nil,
      childTabs = {}
    }
  }
  self.define.tabType = {
    none = 0,
    firstPage = 1,
    kind = 2,
    topic = 3,
    material = 4,
    mine = 5,
    search = 6
  }
  self.define.mineTabType = {
    none = 0,
    sale = 1,
    buy = 2,
    collection = 3
  }
  self.define.tabHeight = 64
  self.define.childTabHeight = 60
  self.define.rechargeTabIndex = 7
  self.define.help = {
    title = GetS(16311),
    content = GetS(16310),
    contentColor = {
      61,
      69,
      70
    },
    size = {890, 370},
    line = 14,
    offsetY = 30
  }
  self.define.specialItemId = {add = -1, unlock = -2}
  self.define.goodsTagRankDef = {
    selected = 2,
    official = 4,
    [2] = {
      textId = 3816,
      texUV = "label_information_share"
    },
    [4] = {
      textId = 6032,
      texUV = "label_information_green"
    }
  }
  self.define.downloadFgWidth = 168
  self.define.downloadingTips = 16224
  self.define.hideTagId = 16268
  self.define.inReviewTagId = 16264
  self.define.reviewFailedTagId = 16317
  self.define.breakRuleTagId = 16266
  self.define.reTryId = 16318
  self.define.beModifiedId = 9778
  self.define.downloadFinishId = 16226
  self.define.downloadFinishFailedId = 16362
  self.define.disableConfirmTipsId = 16271
  self.define.deleteConfirmTipsId = 16272
  self.define.gmCmd = {
    none = 0,
    setBlack = 1,
    cancelBlack = 2,
    setChosen = 3,
    cancelChosen = 4,
    copySkuid = 5
  }
  self.define.collectSelfItemTipsId = 16365
  self.define.toBeUpdatedId = 33201
  if not ResourceCenterPluginPackageSwitch() then
    self.define.tabs[self.define.tabType.kind].childTabs[SkuType.plugin] = nil
  end
  self.RefreshFlag = false
  self.isClickChildTab = false
end

function MaterialLibCtrl:Start()
  ResourceInit()
  
  local function callbackItemClick(index)
    GetInst("MaterialLibCommSearchToolbarCtrl"):DropListItemOnClick(index)
  end
  
  local param = {
    callbackItemClick = callbackItemClick,
    DropBtnUI = "MaterialLibSearchBarTypeSelect",
    list = {
      GetS(16234),
      GetS(16404)
    }
  }
  GetInst("CommDropDownListCtrl"):Register(param)
  GetInst("MaterialLibCommSearchToolbarCtrl"):updateSearchBarEditHintText()
end

function MaterialLibCtrl:Refresh()
  self.RefreshFlag = true
  self.view:ShowGoCenterBtn(isFromLobby)
  ResourceCenterInitResLib()
  local secoundIndex = self.model:GetIncomingParam().secoundIndex
  self:ChangeTab(secoundIndex or self.define.tabType.firstPage)
  local obj = getglobal("MaterialLibSearchBt")
  if obj and obj:IsShown() then
    standReportEvent("5", "MINI_CREATIONCENTER_SEARCH_1", "Search", "view")
  end
end

function MaterialLibCtrl:Reset()
  self.model:SetIncomingParam(nil)
end

function MaterialLibCtrl:OnHide()
end

function MaterialLibCtrl:Register()
  self:RegisterEvent("GIE_MINICOIN_CHANGE")
  self:RegisterEvent("GIE_MINIBEAN_CHANGE")
end

function MaterialLibCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if arg1 == "GIE_MINICOIN_CHANGE" then
    self.view:ShowMiniCoinAnim()
    self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  elseif arg1 == "GIE_MINIBEAN_CHANGE" then
    self.view:ShowMiniBeanAnim()
    self.view:SetMiniBeanText(AccountManager:getAccountData():getMiniBean())
  end
end

function MaterialLibCtrl:CloseBtnClicked()
  for i = 1, #self.define.tabs do
    local tabTag = self.define.tabs[i].tag
    local tabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
    if tabCtrl and tabCtrl.Hide then
      tabCtrl:Hide()
    end
    GetInst("UIManager"):Close(tabTag)
  end
  GetInst("UIManager"):Close("MaterialLibItemDetail")
  self:ClearCache()
  GetInst("UIManager"):Close(self.define.uiName)
end

function MaterialLibCtrl:ClearCache()
  self.model:SetTabIndex(self.define.tabType.none)
end

function MaterialLibCtrl:MiniCoinBtnClicked()
  ShopJumpTabView(self.define.rechargeTabIndex, 5)
end

function MaterialLibCtrl:MiniBeanBtnClicked()
  JumpToBeanConvertFrame()
end

function MaterialLibCtrl:NSearchBtnClicked()
  local tabIndex = this:GetClientID()
  self:TabBtnClicked(tabIndex)
end

function MaterialLibCtrl:TabBtnClicked(tabIndex)
  local tabIndex = tabIndex or this:GetClientID()
  local curTabIndex = self.model:GetTabIndex()
  if curTabIndex ~= tabIndex then
    self:ChangeTab(tabIndex)
  end
end

function MaterialLibCtrl:ChangeTab(tabIndex, childTabIndex)
  local isFromLobby = self.model:GetIncomingParam() and self.model:GetIncomingParam().isFromLobby
  local childTabIndex = self.model:GetChildTabIndex(tabIndex)
  if childTabIndex == nil then
    if tabIndex == self.define.tabType.mine and isFromLobby == ResourceCenterOpenFrom.FromLobby then
      childTabIndex = 2
    else
      childTabIndex = 1
    end
  end
  self.view:UpdateTabList(tabIndex, childTabIndex)
  local curTabIndex = self.model:GetTabIndex()
  if curTabIndex ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabIndex].tag
    GetInst("UIManager"):Close(curTabTag)
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabCtrl and curTabCtrl.Hide then
      curTabCtrl:Hide()
    end
  end
  if tabIndex ~= self.define.tabType.none then
    local tabTag = self.define.tabs[tabIndex].tag
    GetInst("UIManager"):Open(tabTag)
    local tabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
    if tabCtrl and tabCtrl.Show then
      tabCtrl:Show()
    end
    self.model:SetTabIndex(tabIndex)
  end
  self:ChangeChildTab(childTabIndex)
end

function MaterialLibCtrl:ChildTabBtnClicked(childTabIndex)
  local childTabIndex = childTabIndex or this:GetClientID()
  self.model:SetChildTabIndex(childTabIndex)
  self.isClickChildTab = true
  self:ChangeChildTab(childTabIndex)
end

function MaterialLibCtrl:ChangeChildTab(childTabIndex)
  local curTabIndex = self.model:GetTabIndex()
  self.view:UpdateTabList(curTabIndex, childTabIndex)
  if curTabIndex ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabIndex].tag
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabCtrl and curTabCtrl.ChangeTab then
      if curTabIndex == self.define.tabType.kind then
        local bRefresh = self.RefreshFlag and curTabIndex == self.define.tabType.kind
        curTabCtrl:SetRefreshFlag(bRefresh)
        self.RefreshFlag = false
      end
      curTabCtrl:ChangeTab(childTabIndex)
    end
  end
end

function MaterialLibCtrl:RefreshBtnOnClick()
  local curTabIndex = self.model:GetTabIndex()
  local tabs = self.define.tabs[curTabIndex]
  local curTabCtrl = GetInst("UIManager"):GetCtrl(tabs.tag)
  if curTabCtrl.RefreshBtnOnClick then
    curTabCtrl:RefreshBtnOnClick()
  else
    print("don`t have callback function:")
  end
end

function MaterialLibCtrl:ADFrameClicked()
end

function MaterialLibCtrl:GoCenterBtnClicked()
  GetInst("MiniUIManager"):GetCtrl("CreationCenterMain"):ReturnBtnClick()
  local openfrom = GetInst("ResourceDataManager"):GetIsFromLobby()
  if openfrom == ResourceCenterOpenFrom.FromLobby then
  elseif openfrom == ResourceCenterOpenFrom.FromArchive then
  elseif openfrom == ResourceCenterOpenFrom.FromMap then
  end
  GetInst("UIManager"):Open("ResourceCenter", {UpdateView = true, isClickFromMaterialLib = true})
  standReportEvent("5", "MINI_CREATIONCENTER_RESCENTER_1", "Button", "click")
end

function MaterialLibCtrl:HelpBtnClicked()
  self.view:OpenHelpView()
end

function MaterialLibCtrl:HelpCloseBtnClicked()
  self.view:CloseHelpView()
end

function MaterialLibCtrl:OpenCreateGoodsView()
  self.view:OpenCreateGoodsView()
end

function MaterialLibCtrl:CreateGoodsCloseBtnClicked()
  self.view:CloseCreateGoodsView()
end

function MaterialLibCtrl:CreateGoodsOkBtnClicked()
  local param = {
    showType = 1,
    createType = SkuType.model
  }
  GetInst("UIManager"):Open("MaterialLibItemDetail", param)
  self:CreateGoodsCloseBtnClicked()
end

function MaterialLibCtrl:CreateGoodsModelBtnClicked()
end

function MaterialLibCtrl:RefreshItem(item, param)
  if item and param then
    if param.id ~= self.define.specialItemId.add and param.id ~= self.define.specialItemId.unlock then
      local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
      local itemInfo = skuInfoCache[param.id]
      param.itemInfo = itemInfo
    end
    self.view:UpdateItem(item, param)
  end
end

function MaterialLibCtrl:ItemBtnClicked()
  local itemIndex = this:GetClientID() + 1
  local curTabIndex = self.model:GetTabIndex()
  if curTabIndex ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabIndex].tag
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabIndex == self.define.tabType.topic then
      curTabCtrl.view:GetDetailListView():setSlidingY(false)
    end
    if curTabCtrl and curTabCtrl.GetItemParam then
      local param = curTabCtrl:GetItemParam(itemIndex)
      if param then
        if param.id == self.define.specialItemId.add then
          if self:IsAccountTimeEnough() and self:IsAccountRealNameIdentifyed() then
            if ResourceCenterPluginPackageSwitch() then
              GetInst("UIManager"):Open("MaterialLibKindSelect")
            else
              curTabCtrl:AddItem()
            end
            standReportEvent("5", "MINI_CREATIONCENTER_MYRESOURCE_1", "Add", "click")
          end
        elseif param.id == self.define.specialItemId.unlock then
          curTabCtrl:UnlockItem()
        else
          self:LookUpItem(this, param.id)
          self:ItemBtnsStandReportEvent(param.id, "ResourceCard")
        end
      end
    end
  end
end

function MaterialLibCtrl:IsAccountTimeEnough()
  local isEnough = false
  if check_apiid_ver_conditions(ns_version.upload_limit) then
    local createAccountDayLimit = ns_version.upload_limit.acc_create_day
    local createAccountTimeLimit = tonumber(createAccountDayLimit) * 60 * 60 * 24
    local createAccountTime = BuddyManager:getAccountCreateTime()
    local passTime = AccountManager:getSvrTime() - createAccountTime
    if createAccountTimeLimit > passTime then
      ShowGameTips(GetS(16321))
      isEnough = false
    else
      isEnough = true
    end
  end
  return isEnough
end

function MaterialLibCtrl:IsAccountRealNameIdentifyed()
  if if_open_cmupload_autonymcheck() then
    local state = AccountSafetyCheck:MiniAutonymCheckState()
    if state then
      return true
    else
      MessageBoxFrame2:Open(3, GetS(100251), GetS(16322), function(btn)
        if btn == "left" then
          getglobal("RealNameAuthFrame"):Show()
        end
      end)
      return false
    end
  else
    return true
  end
end

function MaterialLibCtrl:LookUpItem(item, itemId)
  if self:HandleGmMaterialLibCommands(itemId) then
    return
  end
  local param = {}
  local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
  local itemInfo = skuInfoCache[itemId]
  param.itemInfo = itemInfo
  param.showType = 2
  param.createType = SkuType.model
  if itemInfo and itemInfo.type then
    param.createType = itemInfo.type
  end
  
  local function callback()
    self:RefreshItem(item, {id = itemId})
    local curTabIndex = self.model:GetTabIndex()
    if curTabIndex == self.define.tabType.topic then
      local ctrl = self:GetCurCtrl()
      ctrl.view:GetDetailListView():setSlidingY(true)
    end
    if curTabIndex == self.define.tabType.mine then
      local ctrl = self:GetCurCtrl()
      ctrl:UpdateCurPageView(true)
    end
  end
  
  param.callback = callback
  GetInst("UIManager"):Open("MaterialLibItemDetail", param)
end

function MaterialLibCtrl:ItemLookUpBtnClicked()
  local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID() + 1
  local curTabIndex = self.model:GetTabIndex()
  if curTabIndex ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabIndex].tag
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabCtrl and curTabCtrl.GetItemParam then
      local param = curTabCtrl:GetItemParam(itemIndex)
      if param then
        self:LookUpItem(this:GetParentFrame():GetParentFrame(), param.id)
        if IsUIFrameShown("MaterialLibMineTab") then
          self:ItemBtnsStandReportEvent(param.id, "Check")
        end
      end
    end
  end
end

function MaterialLibCtrl:ItemDeleteBtnClicked(itemId, callback)
  local btnDelete = this
  MessageBox(5, GetS(self.define.deleteConfirmTipsId), function(btn)
    if btn == "left" then
      local item
      local itemIndex = 0
      if itemId == nil then
        item = btnDelete:GetParentFrame():GetParentFrame()
        itemIndex = item:GetClientID() + 1
        itemId = self:GetItemIdByIndex(itemIndex)
      end
      
      local function rsp()
        if callback then
          callback()
        end
        for i = 1, #self.define.tabs do
          local aTabTag = self.define.tabs[i].tag
          if aTabTag then
            local ctrl = GetInst("UIManager"):GetCtrl(aTabTag)
            if ctrl and ctrl.DeleteItem then
              ctrl:DeleteItem(itemId)
            end
          end
        end
        GetInst("ResourceService"):reqPullUploadedResList(true)
      end
      
      GetInst("ResourceService"):ReqDelSku(itemId, rsp)
    end
  end)
end

function MaterialLibCtrl:ItemReEnableSaleBtnClicked(itemId, callback)
  local stateDef = GetInst("ResourceDataManager").define.itemState
  self:ItemChangeState(stateDef.onSale, this, itemId, callback)
  if IsUIFrameShown("MaterialLibMineTab") then
    local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID() + 1
    local itemId = self:GetItemIdByIndex(itemIndex)
    self:ItemBtnsStandReportEvent(itemId, "Republish")
  end
end

function MaterialLibCtrl:ItemReTryBtnClicked(itemId, callback)
  local item
  local itemIndex = 0
  if itemId == nil then
    item = this:GetParentFrame():GetParentFrame()
    itemIndex = item:GetClientID() + 1
    itemId = self:GetItemIdByIndex(itemIndex)
  end
  
  local function rsp()
    if callback then
      callback()
    end
    for i = 1, #self.define.tabs do
      local aTabTag = self.define.tabs[i].tag
      if aTabTag then
        local ctrl = GetInst("UIManager"):GetCtrl(aTabTag)
        if ctrl and ctrl.GetListItemBySkuId then
          local item = ctrl:GetListItemBySkuId(itemId)
          if item then
            self:RefreshItem(item, {id = itemId})
          end
        end
      end
    end
  end
  
  GetInst("ResourceService"):ReqReUploadSku(itemId, rsp)
end

function MaterialLibCtrl:ItemReTryUploadBtnClicked(itemId, callback)
  local item
  local itemIndex = 0
  if itemId == nil then
    item = this:GetParentFrame():GetParentFrame()
    itemIndex = item:GetClientID() + 1
    itemId = self:GetItemIdByIndex(itemIndex)
  end
  
  local function rsp()
    if callback then
      callback()
    end
    for i = 1, #self.define.tabs do
      local aTabTag = self.define.tabs[i].tag
      if aTabTag then
        local ctrl = GetInst("UIManager"):GetCtrl(aTabTag)
        if ctrl and ctrl.GetListItemBySkuId then
          local item = ctrl:GetListItemBySkuId(itemId)
          if item then
            self:RefreshItem(item, {id = itemId})
          end
        end
      end
    end
  end
  
  GetInst("ResourceService"):ReqRetryUploadSku(itemId, rsp)
end

function MaterialLibCtrl:IsFreeGoods(skuId)
  local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
  local skuInfo = GetInst("ResourceService"):GetSkuInfo(skuId)
  if skuInfo and skuInfo.fee_type and skuInfo.fee_type ~= selectCostTypeDef.free then
    return false
  end
  return true
end

function MaterialLibCtrl:ItemUpdateSaleBtnClicked(itemId, callback)
  if itemId == nil then
    local item = this:GetParentFrame():GetParentFrame()
    local itemIndex = item:GetClientID() + 1
    itemId = self:GetItemIdByIndex(itemIndex)
  end
  
  local function callback()
    local ctrl = GetInst("UIManager"):GetCtrl("MaterialLibMine")
    if ctrl and ctrl.RefreshBtnClick then
      ctrl:RefreshBtnClick("", nil, true)
    end
  end
  
  local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
  local itemInfo = skuInfoCache[itemId]
  local detailData = itemInfo.list_detail[1]
  if detailData and detailData.uuid then
    GetInst("ResourceService"):UpdatePluginPackageShopItemResource(detailData.uuid, callback)
  end
end

function MaterialLibCtrl:ItemUpdateBtnClicked(itemId, callback)
  self.downloadItemId = itemId
  self.downloadCallback = callback
  self.needUpdateState = true
  if itemId == nil then
    self.downloadItem = this:GetParentFrame():GetParentFrame()
  else
    self.downloadItem = nil
  end
  if if_open_cmdownload_autonymcheck() and not IsUserOuterChecker(AccountManager:getUin()) and self:IsFreeGoods(itemId or self:GetItemIdByIndex(self.downloadItem:GetClientID() + 1)) then
    local itemName = ""
    if self.downloadItemId then
      itemName = GetInst("ResourceService"):GetSkuInfo(self.downloadItemId).name
    else
      local item = this:GetParentFrame():GetParentFrame()
      local itemIndex = item:GetClientID() + 1
      local itemId = self:GetItemIdByIndex(itemIndex)
      itemName = GetInst("ResourceService"):GetSkuInfo(itemId).name
    end
    self.view:ShowItemDownloadView(true, itemName)
  else
    self:ConfirmDownloadBtnClicked()
  end
end

function MaterialLibCtrl:ItemDownloadBtnClicked(itemId, callback)
  self.downloadItemId = itemId
  self.downloadCallback = callback
  self.needUpdateState = false
  if itemId == nil then
    self.downloadItem = this:GetParentFrame():GetParentFrame()
  else
    self.downloadItem = nil
  end
  if if_open_cmdownload_autonymcheck() and not IsUserOuterChecker(AccountManager:getUin()) and self:IsFreeGoods(itemId or self:GetItemIdByIndex(self.downloadItem:GetClientID() + 1)) then
    local itemName = ""
    if self.downloadItemId then
      itemName = GetInst("ResourceService"):GetSkuInfo(self.downloadItemId).name
    else
      local item = this:GetParentFrame():GetParentFrame()
      local itemIndex = item:GetClientID() + 1
      local itemId = self:GetItemIdByIndex(itemIndex)
      itemName = GetInst("ResourceService"):GetSkuInfo(itemId).name
      self:ItemBtnsStandReportEvent(itemId, "DownloadButton")
    end
    self.view:ShowItemDownloadView(true, itemName)
  else
    self:ConfirmDownloadBtnClicked()
  end
end

function MaterialLibCtrl:ConfirmDownloadBtnClicked()
  local itemId = self.downloadItemId
  local callback = self.downloadCallback
  if itemId == nil then
    local itemIndex = self.downloadItem:GetClientID() + 1
    itemId = self:GetItemIdByIndex(itemIndex)
  end
  
  local function rsp(rspItemId, resData, isFinish)
    if itemId == rspItemId then
      if isFinish and isFinish.needRemove then
        if not isFinish.isloadall then
          ShowGameTips(GetS(self.define.downloadFinishFailedId))
        else
          ShowGameTips(GetS(self.define.downloadFinishId))
        end
      end
      if callback then
        callback(rspItemId, resData)
      else
        local itemDetailCtrl = GetInst("UIManager"):GetCtrl("MaterialLibItemDetail", "uiCtrlOpenList")
        if itemDetailCtrl and itemDetailCtrl.DownloadCallback then
          itemDetailCtrl:DownloadCallback(rspItemId, resData)
        end
        local curTabCtrl = self:GetCurCtrl()
        if curTabCtrl and curTabCtrl.GetListItemBySkuId then
          local item = curTabCtrl:GetListItemBySkuId(itemId)
          if item then
            self:RefreshItem(item, {id = itemId})
          end
        end
        local searchCtrl = GetInst("UIManager"):GetCtrl("MaterialLibSearch")
        if searchCtrl and searchCtrl.GetListItemBySkuId then
          local item = searchCtrl:GetListItemBySkuId(itemId)
          if item then
            self:RefreshItem(item, {id = itemId})
          end
        end
        reLoadBackPackDevDef = true
        OnChangeResourceData()
      end
    end
  end
  
  local isCollected = GetInst("ResourceService"):GoodsIsSelfCollection(itemId)
  local isCollect = self.view:IsShowDownloadCollectChecked() or IsUserOuterChecker(AccountManager:getUin())
  if not isCollected and isCollect then
    if callback then
      local itemDetailCtrl = GetInst("UIManager"):GetCtrl("MaterialLibItemDetail", "uiCtrlOpenList")
      if itemDetailCtrl and itemDetailCtrl.CollectBtnClicked then
        itemDetailCtrl:CollectBtnClicked()
      end
    else
      self:ItemCollectBtnClicked(nil, nil, nil, self.downloadItem)
    end
  end
  self.view:ShowItemDownloadView(false)
  DoDownloadSku(itemId, nil, rsp, self.needUpdateState)
end

function MaterialLibCtrl:CancelDownloadBtnClicked()
  self.view:ShowItemDownloadView(false)
end

function MaterialLibCtrl:DownloadSwitchBtnClicked()
  self.view:ShowDownloadCollectChecked()
end

function MaterialLibCtrl:ItemDisableSaleBtnClicked(itemId, callback)
  MessageBox(5, GetS(self.define.disableConfirmTipsId), function(btn)
    if btn == "left" then
      local stateDef = GetInst("ResourceDataManager").define.itemState
      self:ItemChangeState(stateDef.hide, this, itemId, callback)
    end
  end)
end

function MaterialLibCtrl:ItemBuyBtnClicked(skuid, buyType, callback)
  if not CheckUin() then
    return
  end
  if not skuid then
    self:ItemLookUpBtnClicked()
    local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID() + 1
    local itemId = self:GetItemIdByIndex(itemIndex)
    self:ItemBtnsStandReportEvent(itemId, "Purchase")
    return
  end
  local skuInfo = GetInst("ResourceService"):GetSkuInfo(skuid)
  if skuInfo and skuInfo.fee_type then
    local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
    local costNum = skuInfo.costNum or 0
    
    local function reqBuyGoods_callback(ret)
      if ret == "right" then
        GetInst("ResourceService"):reqBuyGoods(skuid, skuInfo, function(ret, userdata)
          local curTabCtrl = self:GetCurCtrl()
          if curTabCtrl and curTabCtrl.GetListItemBySkuId then
            local item = curTabCtrl:GetListItemBySkuId(skuid)
            if item then
              self:RefreshItem(item, {id = skuid})
            end
          end
          if callback then
            callback(ret, userdata)
          end
        end)
      end
    end
    
    if buyType == 1 then
      skuInfo.ads = 99
      skuInfo.adsID = 104
      reqBuyGoods_callback("right")
      return
    end
    local isHasRes = GetInst("ResourceService"):CheckSingleResIsBuy(skuid)
    if skuInfo.fee_type == selectCostTypeDef.miniBean then
      if not IsMiniBeanEnough(costNum) then
        return
      end
      local boxDesc = GetS(16373, GetS(372), costNum, skuInfo.name or "")
      if isHasRes then
        boxDesc = boxDesc .. "\n" .. GetS(16376)
      end
      StoreMsgBox(11, boxDesc, GetS(3802), -4, costNum, costNum, nil, reqBuyGoods_callback)
    elseif skuInfo.fee_type == selectCostTypeDef.miniCoin then
      if AccountGameModeClass:MiniCoinUseLimit() then
        ShowGameTips(GetS(22011))
        return
      end
      local hasNum = AccountManager:getAccountData():getMiniCoin()
      if costNum > hasNum then
        ShowGameTips(GetS(456), 3)
        ShopJumpTabView(7, 0)
        local itemDetailCtrl = GetInst("UIManager"):GetCtrl("MaterialLibItemDetail", "uiCtrlOpenList")
        if itemDetailCtrl then
          itemDetailCtrl:CloseBtnClicked()
        end
        return
      else
        local boxDesc = GetS(16373, GetS(74), costNum, skuInfo.name or "")
        if isHasRes then
          boxDesc = boxDesc .. "\n" .. GetS(16376)
        end
        StoreMsgBox(10, boxDesc, GetS(3802), -4, costNum, costNum, nil, reqBuyGoods_callback)
      end
    elseif skuInfo.fee_type == selectCostTypeDef.miniPoint then
      local miniPoint = AccountManager:getAccountData():getADPoint() or 0
      if costNum <= miniPoint then
        local boxDesc = GetS(16373, GetS(23042), costNum, skuInfo.name or "")
        if isHasRes then
          boxDesc = boxDesc .. "\n" .. GetS(16376)
        end
        StoreMsgBox(12, boxDesc, GetS(3802), -4, costNum, costNum, nil, reqBuyGoods_callback)
      else
        if GetClientInfo():isPC() then
          ShowGameTipsWithoutFilter(GetS(23045))
        else
          ShowGameTipsWithoutFilter(GetS(30113))
        end
        return
      end
    end
  end
end

function MaterialLibCtrl:ItemChangeState(state, btn, itemId, callback)
  if itemId == nil then
    local itemIndex = btn:GetParentFrame():GetParentFrame():GetClientID() + 1
    local curTabIndex = self.model:GetTabIndex()
    if curTabIndex ~= self.define.tabType.none then
      local curTabTag = self.define.tabs[curTabIndex].tag
      local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
      if curTabCtrl and curTabCtrl.GetItemParam then
        local param = curTabCtrl:GetItemParam(itemIndex)
        if param then
          itemId = param.id
        end
      end
    end
  end
  
  local function rsp()
    if callback then
      callback()
    else
      self:RefreshItem(btn:GetParentFrame():GetParentFrame(), {id = itemId})
    end
  end
  
  GetInst("ResourceService"):ReqChangeSkuStatus(itemId, state, rsp)
end

function MaterialLibCtrl:GetCurCtrl()
  local curTabIndex = self.model:GetTabIndex()
  if curTabIndex ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabIndex].tag
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    return curTabCtrl
  end
  return nil
end

function MaterialLibCtrl:ItemCollectBtnClicked(itemId, isCollect, callback, item)
  local item = item or this and this:GetParentFrame() or nil
  if itemId == nil then
    local itemIndex = item:GetClientID() + 1
    itemId = self:GetItemIdByIndex(itemIndex)
    isCollect = GetInst("ResourceService"):GoodsIsSelfCollection(itemId)
    isCollect = isCollect or nil
    self:ItemBtnsStandReportEvent(itemId, "Favorite")
  end
  
  local function rsp()
    if callback then
      callback()
    else
      self:RefreshItem(item, {id = itemId})
      for i = 1, #self.define.tabs do
        local aTabTag = self.define.tabs[i].tag
        if aTabTag then
          local ctrl = GetInst("UIManager"):GetCtrl(aTabTag)
          if ctrl and ctrl.GetListItemBySkuId then
            local item = ctrl:GetListItemBySkuId(itemId)
            if item then
              self:RefreshItem(item, {id = itemId})
            end
          end
        end
      end
    end
  end
  
  local isInSale = GetInst("ResourceService"):GoodsIsInList(itemId, "selfSkuList")
  if not isInSale then
    GetInst("ResourceService"):ReqAddCancelCollect(itemId, isCollect, rsp)
  else
    ShowGameTips(GetS(self.define.collectSelfItemTipsId))
  end
end

function MaterialLibCtrl:GetItemIdByIndex(itemIndex)
  local itemId
  local curTabIndex = self.model:GetTabIndex()
  if curTabIndex ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabIndex].tag
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabCtrl and curTabCtrl.GetItemParam then
      local param = curTabCtrl:GetItemParam(itemIndex)
      if param then
        itemId = param.id
      end
    end
  end
  return itemId
end

function MaterialLibCtrl:JumpToKindFixedLabel(labid, type)
  self:ChangeTab(2)
  self:ChildTabBtnClicked(type)
  GetInst("UIManager"):GetCtrl("MaterialLibKind"):JumpToFixedLab(labid)
end

function MaterialLibCtrl:GMBtnClick()
  local clientId = this:GetClientID()
  self.model:SetCurGMCmd(clientId)
end

function MaterialLibCtrl:HandleGmMaterialLibCommands(skuid)
  local curGMCmd = self.model:GetCurGMCmd()
  if curGMCmd == self.define.gmCmd.setChosen then
    self.model:SetCurGMCmd(self.define.gmCmd.none)
    GetInst("ResourceService"):SetGoodsChosen(skuid, true)
    return true
  elseif curGMCmd == self.define.gmCmd.cancelChosen then
    self.model:SetCurGMCmd(self.define.gmCmd.none)
    GetInst("ResourceService"):SetGoodsChosen(skuid, false)
    return true
  elseif curGMCmd == self.define.gmCmd.setBlack then
    self.model:SetCurGMCmd(self.define.gmCmd.none)
    GetInst("ResourceService"):SetGoodsBlack(skuid, true)
    return true
  elseif curGMCmd == self.define.gmCmd.cancelBlack then
    self.model:SetCurGMCmd(self.define.gmCmd.none)
    GetInst("ResourceService"):SetGoodsBlack(skuid, false)
    return true
  elseif curGMCmd == self.define.gmCmd.copySkuid then
    self.model:SetCurGMCmd(self.define.gmCmd.none)
    GetClientInfo():clickCopy(tostring(skuid))
    ShowGameTips("Copy: " .. skuid, 3)
    return true
  end
  return false
end

function MaterialLibCtrl:ShowViewStatistics()
end

function MaterialLibCtrl:TabBtnClickedStatistics()
  local curTabIndex = self.model:GetTabIndex()
  local statisticsId = 0
  local childTabIndex = 0
  local componentId = ""
  if curTabIndex ~= self.define.tabType.none then
    childTabIndex = self.model:GetChildTabIndex(curTabIndex) or 1
    statisticsId = self.define.tabs[curTabIndex].statisticsId + (childTabIndex - 1)
  end
  if statisticsId and childTabIndex then
    if statisticsId == self.define.tabType.firstPage then
      componentId = "Main"
    elseif 2 <= statisticsId and statisticsId <= 3 then
      if self.isClickChildTab then
        if childTabIndex == 1 then
          componentId = "Category_Model"
        elseif childTabIndex == 2 then
          componentId = "Category_Mod"
        end
        self.isClickChildTab = false
      else
        componentId = "Category"
      end
    elseif statisticsId == 7 then
      componentId = "Search"
    elseif statisticsId == 8 then
      componentId = "Topic"
    elseif 9 <= statisticsId and statisticsId <= 11 then
      if self.isClickChildTab then
        if childTabIndex == self.define.mineTabType.sale then
          componentId = "MySell"
        elseif childTabIndex == self.define.mineTabType.buy then
          componentId = "Mypurchase"
        elseif childTabIndex == self.define.mineTabType.collection then
          componentId = "MyCollection"
        end
        self.isClickChildTab = false
      else
        componentId = "MyResource"
      end
    end
  end
end

function MaterialLibCtrl:TabIsShow(tabIndex, childTabIndex)
  local curTabIndex = self.model:GetTabIndex()
  local childTab = self.model:GetChildTabIndex(curTabIndex) or 1
  if curTabIndex == tabIndex and childTab == childTabIndex then
    return true
  end
  return false
end

function MaterialLibCtrl:ImportMod(uuid)
  if ModMgr and uuid and WorldMgr then
    local curwid = WorldMgr:getWorldId()
    if curwid and ModMgr:copyModFromLibraryToWorld(uuid, curwid) == true then
      MessageBox(MessageBoxType.pluginForce, GetS(33153), function(btn)
        if ClientCurGame:isInGame() then
          if IsUIFrameShown("MaterialLibItemDetail") then
            GetInst("UIManager"):Close("MaterialLibItemDetail")
          end
          GetInst("UIManager"):GetCtrl("MaterialLib"):CloseBtnClicked()
          EnterMainMenuInfo.ReLoadGame = {}
          EnterMainMenuInfo.ReLoadGame.owid = CurWorld:getOWID()
          HideUI2GoMainMenu()
          GetClientGameManagerPtr():gotoGame("MainMenuStage")
          return
        end
      end)
    end
  else
    ShowGameTips(GetS(9708), 3)
  end
end

function MaterialLibCtrl:ItemImportBtnClicked(skuid)
  if not (ClientCurGame and ClientCurGame:isInGame() and CurWorld) or CurWorld:isGameMakerMode() or CurWorld:isGameMakerRunMode() or CurWorld:isGodMode() then
  else
    return
  end
  if skuid == nil then
    local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID() + 1
    local curTabIndex = self.model:GetTabIndex()
    if curTabIndex ~= self.define.tabType.none then
      local curTabTag = self.define.tabs[curTabIndex].tag
      local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
      if curTabCtrl and curTabCtrl.GetItemParam then
        local param = curTabCtrl:GetItemParam(itemIndex)
        if param and param.id and param.id ~= self.define.specialItemId.add and param.id ~= self.define.specialItemId.unlock then
          local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
          local itemInfo = skuInfoCache and skuInfoCache[param.id] or nil
          if itemInfo and itemInfo.list_detail and itemInfo.list_detail[1] then
            skuid = itemInfo.list_detail[1].uuid
          end
        end
      end
    end
    local itemId = self:GetItemIdByIndex(itemIndex)
    self:ItemBtnsStandReportEvent(itemId, "Import")
  end
  ResourceCenterImportPluginPkg(skuid)
end

function MaterialLibCtrl:UseBtnOnClick()
  self:GoCenterBtnClicked()
  GetInst("UIManager"):GetCtrl("ResourceCenter"):LabBtnClicked(2)
  GetInst("UIManager"):GetCtrl("ResourceCenter"):LabLabelBtnCLicked(1)
  local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID() + 1
  local itemId = self:GetItemIdByIndex(itemIndex)
  self:ItemBtnsStandReportEvent(itemId, "Use")
end

function MaterialLibCtrl:OpenSearchUI()
  self:TabBtnClicked(self.define.tabType.search)
  standReportEvent("5", "MINI_CREATIONCENTER_SEARCH_1", "Search", "click")
end

function MaterialLibCtrl:ItemBtnsStandReportEvent(id, oID)
  if id then
    local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
    if not skuInfoCache then
      return
    end
    local itemInfo = skuInfoCache[id]
    if not itemInfo then
      return
    end
    local cID = ""
    local exData = {
      standby1 = itemInfo.type
    }
    if IsUIFrameShown("MaterialLibFirstPage") then
      if oID == "Purchase" then
        exData.standby1 = itemInfo.fee_type
      end
      cID = "MINI_CREATIONCENTER_SELECTEDRESOURCE_1"
    elseif IsUIFrameShown("MaterialLibKind") then
      if oID == "Purchase" then
        exData.standby1 = itemInfo.fee_type
      end
      cID = "MINI_CREATIONCENTER_RESOURCEMARKET_1"
    elseif IsUIFrameShown("MaterialLibTopicDetailFrame") then
      local topicCtrl = GetInst("UIManager"):GetCtrl("MaterialLibTopic")
      if topicCtrl and topicCtrl.model then
        local idx = topicCtrl.model:GetSelectTopicIdx()
        local data = topicCtrl.model:GetTopicData()
        if idx and data and data[idx] then
          exData.standby2 = data[idx].id
        end
      end
      cID = "MINI_CREATIONCENTER_SUBJECT_2"
    elseif IsUIFrameShown("MaterialLibMineTab") then
      if oID == "Purchase" then
        exData.standby2 = itemInfo.fee_type
      end
      cID = "MINI_CREATIONCENTER_MYRESOURCE_1"
    elseif IsUIFrameShown("MaterialLibSearch") then
      local searchCtrl = GetInst("UIManager"):GetCtrl("MaterialLibSearch")
      if searchCtrl then
        exData.standby2 = searchCtrl.define.saveSearchType == 1 and 2 or 1
      end
      if oID == "Purchase" then
        exData.standby3 = itemInfo.fee_type
      end
      cID = "MINI_CREATIONCENTER_SEARCHRESULT_1"
    end
    standReportEvent("5", cID, oID, "click", exData)
  end
end
