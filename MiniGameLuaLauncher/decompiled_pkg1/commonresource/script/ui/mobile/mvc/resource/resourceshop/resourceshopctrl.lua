local ResourceShopCtrl = Class("ResourceShopCtrl", ClassList.UIBaseCtrl)

function ResourceShopCtrl:Create(param)
  return ClassList.ResourceShopCtrl.new(param)
end

function ResourceShopCtrl:Init(param)
  self.define.title = GetS(16200)
  self.define.kindName = {
    GetS(16203),
    GetS(4058),
    GetS(4770)
  }
  local SearchService = GetInst("SearchPlatformService")
  if isAbroadEvn() then
    SearchService = GetInst("NSearchPlatformService")
  end
  self.define.tabs = {
    {
      index = 1,
      tag = "ResourceShopFirstPage",
      title = GetS(16201),
      xml = "ui/mobile/texture2/miniwork.xml",
      searchbar = "true",
      icon = "icon_home_tab",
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
      statisticsId = 1,
      childTabs = {}
    },
    {
      index = 2,
      tag = "ResourceShopKind",
      title = GetS(16202),
      xml = "ui/mobile/texture2/shop.xml",
      searchbar = "true",
      icon = "icon_style",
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
      statisticsId = 2,
      childTabs = {
        {
          index = 1,
          title = self.define.kindName[1]
        },
        {
          index = 2,
          title = self.define.kindName[2]
        },
        {
          index = 3,
          title = self.define.kindName[3]
        }
      }
    },
    {
      index = 3,
      tag = "ResourceShopSearch",
      title = GetS(16204),
      xml = "ui/mobile/texture2/miniwork.xml",
      searchbar = "true",
      icon = "icon_search_tab",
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
      statisticsId = 7,
      replaceWidget = "ResourceShopNSearchBtn",
      replaceType = SearchService:ResourceABTestSwitch() and "search" or nil,
      childTabs = {}
    },
    {
      index = 4,
      tag = "ResourceShopTopic",
      title = GetS(16205),
      xml = "ui/mobile/texture2/miniwork.xml",
      searchbar = "true",
      icon = "icon_subject_tab",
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
      statisticsId = 8,
      childTabs = {}
    },
    {
      index = 5,
      tag = "ResourceShopMine",
      title = GetS(16206),
      xml = "ui/mobile/texture2/miniwork.xml",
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
    }
  }
  self.define.tabType = {
    none = 0,
    firstPage = 1,
    kind = 2,
    search = 3,
    topic = 4,
    mine = 5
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
  self.isClickDownLoad = false
  if isAbroadEvn() then
    self.define.tabs[self.define.tabType.kind].childTabs[3] = nil
  end
end

function ResourceShopCtrl:Start()
  ResourceInit()
  self.view:SetTitleText(self.define.title)
  UITemplateBaseFuncMgr:registerFunc("ResourceShopCloseBtn", function()
    self:CloseBtnClicked()
  end)
  UITemplateBaseFuncMgr:registerFunc("ResourceShopHelpBtn", function()
    self:HelpBtnClicked()
  end)
  self.view:InitTabList()
  self:Register()
  
  local function callbackItemClick(index)
    GetInst("CommSearchToolbarCtrl"):DropListItemOnClick(index)
  end
  
  local param = {
    callbackItemClick = callbackItemClick,
    DropBtnUI = "ResourceShopSearchBarTypeSelect",
    list = {
      GetS(16234),
      GetS(16404)
    }
  }
  GetInst("CommDropDownListCtrl"):Register(param)
  GetInst("CommSearchToolbarCtrl"):updateSearchBarEditHintText()
end

function ResourceShopCtrl:Refresh()
  self.RefreshFlag = true
  local isFromLobby = GetInst("ResourceDataManager"):GetIsFromLobby()
  self.view:ShowGoCenterBtn(isFromLobby)
  ResourceCenterInitResLib()
  self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  self.view:SetMiniBeanText(AccountManager:getAccountData():getMiniBean())
  self:ChangeTab(self.define.tabType.firstPage)
  self.view:SetGMBtnView()
  standReportEvent("35", "MINI_RESOURCESHOP_TOP_1", "-", "view")
  standReportEvent("35", "MINI_RESOURCESHOP_MAIN_1", "-", "view")
  standReportEvent("35", "MINI_RESOURCESHOP_CONTAINER_1", "-", "view")
  local obj = getglobal("ResourceShopNSearchBtn")
  if obj and obj:IsShown() then
    standReportEvent("54", "SEARCH_ENTRY_NEW", "SearchEntryNew", "view", {standby1 = 35})
  end
  threadpool:work(function()
    GetInst("ResourceService"):ReqDevelopCensorData(true)
  end)
end

function ResourceShopCtrl:Reset()
  self.model:SetIncomingParam(nil)
end

function ResourceShopCtrl:Register()
  self:AddGameEvent()
end

function ResourceShopCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MiniBeanChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniBeanChange, context)
    arg1 = GameEventType.MiniBeanChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    if arg1 == "GE_WORLD_CHANGE" and IsUserOuterChecker(AccountManager:getUin()) then
      local ge = GameEventQue:getCurEvent()
      local fromowid = ge.body.worldchange.fromowid
      local owid = ge.body.worldchange.owid
      GetInst("ResourceService"):SetDownloadMapWithoutCheck(fromowid, owid)
    end
  end)
end

function ResourceShopCtrl:HandleEvent()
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

function ResourceShopCtrl:CloseBtnClicked(isGotoResourceCenter)
  local tabOpenList = self.model:GetTabOpenList()
  for k, v in pairs(tabOpenList) do
    local tabTag = self.define.tabs[k].tag
    GetInst("UIManager"):Hide(tabTag)
    local tabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
    if tabCtrl and tabCtrl.Hide then
      tabCtrl:Hide()
    end
  end
  self:ClearCache()
  local isFromLobby = self.model:GetIncomingParam() and self.model:GetIncomingParam().isFromLobby
  if isFromLobby == ResourceCenterOpenFrom.FromLobby then
    RefreshMiniLobbyExRoleView()
  end
  GetInst("UIManager"):Close(self.define.uiName)
  local isInGame = ClientCurGame and ClientCurGame:isInGame()
  if not isInGame and not isGotoResourceCenter and (not isEnableNewLobby() or not IsLobbyShown()) then
    ShowMiniLobby()
  end
  if not isGotoResourceCenter and self.isClickDownLoad then
    self.isClickDownLoad = false
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
      libraryId = RES_MODEL_CLASS + 1,
      page = 3,
      firstClassify = 11
    })
  end
  if GetInst("MiniUIManager"):GetCtrl("mainWorksFrame") then
    GetInst("MiniUIManager"):ShowUI("mainWorksFrameAutoGen")
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.close_import_view)
end

function ResourceShopCtrl:ClearCache()
  self.model:ClearTabOpenList()
  self.model:SetTabIndex(self.define.tabType.none)
end

function ResourceShopCtrl:MiniCoinBtnClicked()
  ShopJumpTabView(self.define.rechargeTabIndex, 5)
end

function ResourceShopCtrl:MiniBeanBtnClicked()
  standReportEvent(35, "MINI_RESOURCESHOP_TOP_1", "MiniBeanTopUp", "click")
  JumpToBeanConvertFrame()
end

function ResourceShopCtrl:NSearchBtnClicked()
  standReportEvent("54", "SEARCH_ENTRY_NEW", "SearchEntryNew", "click", {standby1 = 35})
  local tabIndex = this:GetClientID()
  self:TabBtnClicked(tabIndex)
end

function ResourceShopCtrl:TabBtnClicked(tabIndex)
  local tabIndex = tabIndex or this:GetClientID()
  local curTabIndex = self.model:GetTabIndex()
  if curTabIndex ~= tabIndex then
    self:ChangeTab(tabIndex)
  end
end

function ResourceShopCtrl:ChangeTab(tabIndex, childTabIndex)
  local isFromLobby = self.model:GetIncomingParam() and self.model:GetIncomingParam().isFromLobby
  local childTabIndex = self.model:GetChildTabIndex(tabIndex)
  if childTabIndex == nil then
    if tabIndex == self.define.tabType.mine and isFromLobby == ResourceCenterOpenFrom.FromLobby then
      childTabIndex = 2
    else
      childTabIndex = 1
    end
  elseif tabIndex == self.define.tabType.mine and GetInst("NewDeveloperStoreSkinDataHelper"):IsChecker() then
    childTabIndex = 1
  end
  self.view:UpdateTabList(tabIndex, childTabIndex)
  self.view:ShowSearchBar(tabIndex)
  local tabOpenList = self.model:GetTabOpenList()
  local curTabIndex = self.model:GetTabIndex()
  if curTabIndex ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabIndex].tag
    GetInst("UIManager"):Hide(curTabTag)
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabCtrl and curTabCtrl.Hide then
      curTabCtrl:Hide()
    end
  end
  self.model:SetTabIndex(tabIndex)
  if tabIndex ~= self.define.tabType.none then
    local tabTag = self.define.tabs[tabIndex].tag
    if not tabOpenList[tabIndex] then
      GetInst("UIManager"):Open(tabTag)
      self.model:AddTabToOpenList(tabIndex)
    else
      GetInst("UIManager"):Show(tabTag)
      local tabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
      if tabCtrl and tabCtrl.Show then
        tabCtrl:Show()
      end
    end
  end
  self:ChangeChildTab(childTabIndex)
end

function ResourceShopCtrl:ChildTabBtnClicked(childTabIndex)
  local childTabIndex = childTabIndex or this:GetClientID()
  self.model:SetChildTabIndex(childTabIndex)
  self.isClickChildTab = true
  self:ChangeChildTab(childTabIndex)
end

function ResourceShopCtrl:ChangeChildTab(childTabIndex)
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
  self:ShowViewStatistics()
  self:TabBtnClickedStatistics()
end

function ResourceShopCtrl:RefreshBtnOnClick()
  local curTabIndex = self.model:GetTabIndex()
  local tabs = self.define.tabs[curTabIndex]
  local curTabCtrl = GetInst("UIManager"):GetCtrl(tabs.tag)
  if curTabCtrl.RefreshBtnOnClick then
    curTabCtrl:RefreshBtnOnClick()
  else
    print("don`t have callback function:")
  end
end

function ResourceShopCtrl:ADFrameClicked()
end

function ResourceShopCtrl:GoCenterBtnClicked()
  self:CloseBtnClicked(true)
  GetInst("UIManager"):Open("ResourceCenter", {UpdateView = true})
  standReportEvent("35", "MINI_RESOURCESHOP_CONTAINER_1", "ResourceCentre", "click")
end

function ResourceShopCtrl:HelpBtnClicked()
  self.view:OpenHelpView()
  standReportEvent("35", "MINI_RESOURCESHOP_TOP_1", "Help", "click")
end

function ResourceShopCtrl:HelpCloseBtnClicked()
  self.view:CloseHelpView()
  standReportEvent("35", "MINI_RESOURCESHOP_TOP_1", "Close", "click")
end

function ResourceShopCtrl:OpenCreateGoodsView()
  self.view:OpenCreateGoodsView()
end

function ResourceShopCtrl:CreateGoodsCloseBtnClicked()
  self.view:CloseCreateGoodsView()
end

function ResourceShopCtrl:CreateGoodsOkBtnClicked()
  local param = {
    showType = 1,
    createType = SkuType.model
  }
  GetInst("UIManager"):Open("ResourceShopItemDetail", param)
  self:CreateGoodsCloseBtnClicked()
end

function ResourceShopCtrl:CreateGoodsModelBtnClicked()
end

function ResourceShopCtrl:RefreshItem(item, param)
  if item and param then
    if param.id ~= self.define.specialItemId.add and param.id ~= self.define.specialItemId.unlock then
      local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
      local itemInfo = skuInfoCache[param.id]
      param.itemInfo = itemInfo
    end
    self.view:UpdateItem(item, param)
  end
end

function ResourceShopCtrl:ItemBtnClicked()
  local itemIndex = this:GetClientID() + 1
  local goodsstate = false
  if getglobal("ResourceShopSearchResultGoods"):IsShown() then
    goodsstate = true
  end
  local curTabIndex = self.model:GetTabIndex()
  if curTabIndex ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabIndex].tag
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabIndex == self.define.tabType.topic then
      curTabCtrl.view:GetDetailListView():setSlidingY(false)
    end
    if curTabCtrl and curTabCtrl.GetItemParam then
      local param = curTabCtrl:GetItemParam(itemIndex, goodsstate)
      if param then
        if param.id == self.define.specialItemId.add then
          if self:IsAccountTimeEnough() then
            if ResourceCenterPluginPackageSwitch() then
              GetInst("UIManager"):Open("ResourceShopKindSelect")
            else
              curTabCtrl:AddItem()
            end
          end
        elseif param.id == self.define.specialItemId.unlock then
          curTabCtrl:UnlockItem()
        else
          self:LookUpItem(this, param.id)
        end
      end
    end
  end
  standReportEvent("35", "MINI_RESOURCESHOP_MAIN_1", "ResourceCard", "click")
end

function ResourceShopCtrl:IsAccountTimeEnough()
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

function ResourceShopCtrl:IsAccountRealNameIdentifyed()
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

function ResourceShopCtrl:LookUpItem(item, itemId)
  if self:HandleGmResourceShopCommands(itemId) then
    return
  end
  local param = {}
  local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
  local itemInfo = skuInfoCache[itemId]
  if not itemInfo and GetInst("NewDeveloperStoreSkinDataHelper"):IsChecker() then
    skuInfoCache = GetInst("ResourceService"):GetData("shop", "devSkinProList")
    GetInst("ResourceService"):loadMapModelWithoutCheck(itemId, true)
    threadpool:work(function()
      threadpool:wait(0.5)
      GetInst("NewDeveloperStoreSkinUIHelper"):OpenSkinItemDetailFrame(skuInfoCache[itemId].consor_data)
      GetInst("MiniUIManager"):GetCtrl("SkinItemDetailFrame"):SetWidgetVisible("btn_buy_forever", false)
    end)
    return
  end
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
  GetInst("UIManager"):Open("ResourceShopItemDetail", param)
end

function ResourceShopCtrl:ItemLookUpBtnClicked()
  local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID() + 1
  local curTabIndex = self.model:GetTabIndex()
  if curTabIndex ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabIndex].tag
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabCtrl and curTabCtrl.GetItemParam then
      local param = curTabCtrl:GetItemParam(itemIndex)
      if param then
        self:LookUpItem(this:GetParentFrame():GetParentFrame(), param.id)
      end
    end
  end
end

function ResourceShopCtrl:ItemDeleteBtnClicked(itemId, callback)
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

function ResourceShopCtrl:ItemReEnableSaleBtnClicked(itemId, callback)
  local stateDef = GetInst("ResourceDataManager").define.itemState
  self:ItemChangeState(stateDef.onSale, this, itemId, callback)
end

function ResourceShopCtrl:ItemReTryBtnClicked(itemId, callback)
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

function ResourceShopCtrl:ItemReTryUploadBtnClicked(itemId, callback)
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

function ResourceShopCtrl:IsFreeGoods(skuId)
  local selectCostTypeDef = GetInst("ResourceDataManager").define.selectCostType
  local skuInfo = GetInst("ResourceService"):GetSkuInfo(skuId)
  if skuInfo and skuInfo.fee_type and skuInfo.fee_type ~= selectCostTypeDef.free then
    return false
  end
  return true
end

function ResourceShopCtrl:ItemUpdateSaleBtnClicked(itemId, callback)
  if itemId == nil then
    local item = this:GetParentFrame():GetParentFrame()
    local itemIndex = item:GetClientID() + 1
    itemId = self:GetItemIdByIndex(itemIndex)
  end
  
  local function callback()
    local ctrl = GetInst("UIManager"):GetCtrl("ResourceShopMine")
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

function ResourceShopCtrl:ItemUpdateBtnClicked(itemId, callback)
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

function ResourceShopCtrl:ItemDownloadBtnClicked(itemId, callback)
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
      local skuInfo = GetInst("ResourceService"):GetSkuInfo(self.downloadItemId)
      itemName = skuInfo and skuInfo.name or ""
    else
      local item = this:GetParentFrame():GetParentFrame()
      local itemIndex = item:GetClientID() + 1
      local itemId = self:GetItemIdByIndex(itemIndex)
      local skuInfo = GetInst("ResourceService"):GetSkuInfo(itemId)
      itemName = skuInfo and skuInfo.name or ""
    end
    self.view:ShowItemDownloadView(true, itemName)
  else
    self:ConfirmDownloadBtnClicked()
  end
  standReportEvent("35", "MINI_RESOURCESHOP_MAIN_1", "ResourceDownloadButton", "click")
end

function ResourceShopCtrl:ConfirmDownloadBtnClicked()
  self.isClickDownLoad = true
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
        local itemDetailCtrl = GetInst("UIManager"):GetCtrl("ResourceShopItemDetail", "uiCtrlOpenList")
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
        local searchCtrl = GetInst("UIManager"):GetCtrl("ResourceShopSearch")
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
      local itemDetailCtrl = GetInst("UIManager"):GetCtrl("ResourceShopItemDetail", "uiCtrlOpenList")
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

function ResourceShopCtrl:CancelDownloadBtnClicked()
  self.view:ShowItemDownloadView(false)
end

function ResourceShopCtrl:DownloadSwitchBtnClicked()
  self.view:ShowDownloadCollectChecked()
end

function ResourceShopCtrl:ItemDisableSaleBtnClicked(itemId, callback)
  MessageBox(5, GetS(self.define.disableConfirmTipsId), function(btn)
    if btn == "left" then
      local stateDef = GetInst("ResourceDataManager").define.itemState
      self:ItemChangeState(stateDef.hide, this, itemId, callback)
    end
  end)
end

function ResourceShopCtrl:ItemBuyBtnClicked(skuid, buyType, callback)
  if not CheckUin() then
    return
  end
  if not skuid then
    self:ItemLookUpBtnClicked()
    standReportEvent("35", "MINI_RESOURCESHOP_MAIN_1", "ResourceBuyButton", "click")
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
        ShopJumpTabView(7, 5)
        local itemDetailCtrl = GetInst("UIManager"):GetCtrl("ResourceShopItemDetail", "uiCtrlOpenList")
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

function ResourceShopCtrl:ItemChangeState(state, btn, itemId, callback)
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

function ResourceShopCtrl:GetCurCtrl()
  local curTabIndex = self.model:GetTabIndex()
  if curTabIndex ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabIndex].tag
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    return curTabCtrl
  end
  return nil
end

function ResourceShopCtrl:ItemCollectBtnClicked(itemId, isCollect, callback, item)
  local item = item or this and this:GetParentFrame() or nil
  if itemId == nil then
    local itemIndex = item:GetClientID() + 1
    itemId = self:GetItemIdByIndex(itemIndex)
    isCollect = GetInst("ResourceService"):GoodsIsSelfCollection(itemId)
    if not isCollect then
      isCollect = nil
      if GetInst("ResourceService"):ReqSkinAddCancelCollect(itemId) then
        return
      end
    end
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
  standReportEvent("35", "MINI_RESOURCESHOP_MAIN_1", "Collect", "click")
end

function ResourceShopCtrl:GetItemIdByIndex(itemIndex)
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

function ResourceShopCtrl:JumpToKindFixedLabel(labid, type)
  self:ChangeTab(2)
  self:ChildTabBtnClicked(type)
  GetInst("UIManager"):GetCtrl("ResourceShopKind"):JumpToFixedLab(labid)
end

function ResourceShopCtrl:GMBtnClick()
  local clientId = this:GetClientID()
  self.model:SetCurGMCmd(clientId)
end

function ResourceShopCtrl:HandleGmResourceShopCommands(skuid)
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

function ResourceShopCtrl:ShowViewStatistics()
end

function ResourceShopCtrl:TabBtnClickedStatistics()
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
    standReportEvent("35", "MINI_RESOURCESHOP_CONTAINER_1", componentId, "click")
  end
end

function ResourceShopCtrl:TabIsShow(tabIndex, childTabIndex)
  local curTabIndex = self.model:GetTabIndex()
  local childTab = self.model:GetChildTabIndex(curTabIndex) or 1
  if curTabIndex == tabIndex and childTab == childTabIndex then
    return true
  end
  return false
end

function ResourceShopCtrl:ImportMod(uuid)
  if ModMgr and uuid and WorldMgr then
    local curwid = WorldMgr:getWorldId()
    if curwid and ModMgr:copyModFromLibraryToWorld(uuid, curwid) == true then
      MessageBox(MessageBoxType.pluginForce, GetS(33153), function(btn)
        if ClientCurGame:isInGame() then
          if IsUIFrameShown("ResourceShopItemDetail") then
            GetInst("UIManager"):Close("ResourceShopItemDetail")
          end
          GetInst("UIManager"):GetCtrl("ResourceShop"):CloseBtnClicked()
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

function ResourceShopCtrl:ItemImportBtnClicked(skuid)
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
  end
  ResourceCenterImportPluginPkg(skuid)
end

function ResourceShopCtrl:UseBtnOnClick()
  if UGCModeMgr and UGCModeMgr:IsUGCMode() then
    local itemIndex = this:GetParentFrame():GetParentFrame():GetClientID() + 1
    local goodId = self:GetItemIdByIndex(itemIndex)
    local itemId
    if goodId then
      local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
      local itemInfo = skuInfoCache[goodId]
      if itemInfo and itemInfo.uin and itemInfo.list_detail and type(itemInfo.list_detail) == "table" and itemInfo.list_detail[1] and itemInfo.list_detail[1].id then
        itemId = tostring(itemInfo.uin) .. "_" .. tostring(itemInfo.list_detail[1].id)
      end
    end
    self:CloseBtnClicked(true)
    if GetInst("SceneEditorMsgHandler") then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_pool, {
        lib = 2,
        pageIndex = 1,
        firstClassifyID = 11,
        id = itemId
      })
    end
  else
    self:GoCenterBtnClicked()
    GetInst("UIManager"):GetCtrl("ResourceCenter"):LabBtnClicked(2)
    GetInst("UIManager"):GetCtrl("ResourceCenter"):LabLabelBtnCLicked(1)
    standReportEvent("35", "MINI_RESOURCESHOP_CONTAINER_1", "ResourceCentre", "click")
  end
end
