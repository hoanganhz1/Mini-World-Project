local ShopWarehouseCtrl = Class("ShopWarehouseCtrl", ClassList.UIBaseCtrl)

function ShopWarehouseCtrl:Create(param)
  return ClassList.ShopWarehouseCtrl.new(param)
end

function ShopWarehouseCtrl:Init(param)
  self.define.itemMaxCount = 260
  self.define.itemW = 487
  self.define.itemH = 133
  self.define.offsetTop = 5
  self.define.offsetY = 10
  self.define.offsetX = 8
  self.define.offsetLeft = 10
  self.define.searchTitleH = 50
  self.define.retrieveItemMax = 120
  self.define.retrieveItemH = 50
  self.define.RightBoxListView = {
    width = 1000,
    height = 500,
    cellCountOfRow = 2,
    startOffsetX = 10,
    offsetX = 8,
    offsetY = 10,
    cellWidth = 487,
    cellHeight = 133
  }
  self.define.filterType = {
    {
      nameId = 7305,
      chipType = 10,
      reportEventName = "All"
    },
    {
      nameId = 7306,
      chipType = 0,
      reportEventName = "Function"
    },
    {
      nameId = 7307,
      chipType = 1,
      reportEventName = "Fragment"
    },
    {
      nameId = 7308,
      chipType = 2,
      reportEventName = "Extract"
    }
  }
  self.define.ChipTypeEnum = {}
  self.define.ChipTypeEnum.all = 10
  self.define.ChipTypeEnum.func = 0
  self.define.ChipTypeEnum.chip = 1
  self.define.ChipTypeEnum.extract = 2
end

function ShopWarehouseCtrl:Start()
end

function ShopWarehouseCtrl:Refresh()
  print("ShopWarehouseCtrl:Refresh:")
  self.model:SetByKey("filterIndex", 1)
  self.model:SetByKey("filterIsFolder", true)
  self.model:SetByKey("functionBtnIsFolder", true)
  self.model:OrganizeItemListData()
  local isFull = AccountManager.is_iteminfo_full and AccountManager:is_iteminfo_full() and 1 or 0
  standReportEvent(22, "SHOP_STOREHOUSE", "-", "view", {standby1 = isFull})
  standReportEvent(22, "SHOP_STOREHOUSE", "SearchButton", "view")
  standReportEvent(22, "SHOP_STOREHOUSE", "More", "view")
  standReportEvent(22, "SHOP_STOREHOUSE", "FilterBar", "view")
  self.view:UpdateRightBoxListView()
  self:UpdateFilterList()
  self:UpdateRetrieveBtn()
end

function ShopWarehouseCtrl:Show()
  self.model:OrganizeItemListData()
  self.view:UpdateRightBoxListView()
end

function ShopWarehouseCtrl:UpdateWarehouseCell(index)
  local searchState = self.model:GetByKey("searchState")
  if searchState then
    local searchResultData = self.model:GetSearchData()
    return self.view:UpdateWarehouseCell(index, searchResultData, true)
  else
    local itemIndex = self.model:GetByKey("filterIndex")
    local allItemData = self.model:GetItemListData()
    return self.view:UpdateWarehouseCell(index, allItemData, nil, itemIndex)
  end
end

function ShopWarehouseCtrl:GetWarehouseCellCount()
  local searchState = self.model:GetByKey("searchState")
  if searchState then
    local searchResultData = self.model:GetSearchData()
    if #searchResultData == 0 then
      self.view:ShowEmptyWarehouse(#searchResultData)
    end
    return #searchResultData
  else
    local allItemData = self.model:GetItemListData()
    return #allItemData
  end
end

function ShopWarehouseCtrl:GetWarehouseCellSize(index)
  local def = self.define.RightBoxListView
  local cellIndex = math.mod(index, def.cellCountOfRow)
  def.width = self.view:GetRightBoxListView():GetRealWidth2()
  def.offsetX = math.modf(def.width / def.cellCountOfRow)
  def.startOffsetX = math.modf((def.width + def.offsetX - def.cellWidth - def.offsetX * def.cellCountOfRow) / 2)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end

function ShopWarehouseCtrl:ItemOnClick()
  local itemIndex = this:GetClientID() + 1
  local searchState = self.model:GetByKey("searchState")
  local allItemData = self.model:GetItemListData()
  local searchResultData = self.model:GetSearchData()
  local param = {}
  
  local function callback()
    print("ShopWarehouseCtrl:ItemOnClick:callback:")
    if searchState then
      self:SearchBtnOnClick()
    else
      self.model:OrganizeItemListData()
      self.view:UpdateRightBoxListView()
    end
  end
  
  param.callback = callback
  param.itemData = nil
  param.disableOperateUI = true
  if searchState then
    param.itemData = searchResultData[itemIndex]
  else
    param.itemData = allItemData[itemIndex]
  end
  local accountItem = param.itemData and param.itemData.accountItem or {itemId = 0, num = 0}
  GetInst("UIManager"):Open("ShopWareInfo", param)
end

function ShopWarehouseCtrl:FilterBtnOnClick()
  local isFolder = self.model:GetByKey("filterIsFolder")
  self.model:SetByKey("filterIsFolder", not isFolder)
  self:UpdateFilterList()
  standReportEvent(22, "SHOP_STOREHOUSE", "FilterBar", "click")
  if isFolder then
    standReportEvent(22, "SHOP_STOREHOUSE_FILTERBAR", "-", "view")
    standReportEvent(22, "SHOP_STOREHOUSE_FILTERBAR", "All", "view")
    standReportEvent(22, "SHOP_STOREHOUSE_FILTERBAR", "Function", "view")
    standReportEvent(22, "SHOP_STOREHOUSE_FILTERBAR", "Fragment", "view")
  end
end

function ShopWarehouseCtrl:FilterItemOnClick()
  local itemIndex = this:GetClientID()
  standReportEvent(22, "SHOP_STOREHOUSE_FILTERBAR", self.define.filterType[itemIndex].reportEventName, "click")
  self.model:SetByKey("filterIsFolder", true)
  self.model:SetByKey("filterIndex", itemIndex)
  self.model:OrganizeItemListData()
  self.view:UpdateRightBoxListView()
  self:UpdateFilterList()
end

function ShopWarehouseCtrl:UpdateFilterList()
  local isFolder = self.model:GetByKey("filterIsFolder")
  local itemIndex = self.model:GetByKey("filterIndex")
  self.view:UpdateFilterList(isFolder, itemIndex)
end

function ShopWarehouseCtrl:SearchBtnOnClick()
  local editText = self.view:GetSearchEditText()
  standReportEvent(22, "SHOP_STOREHOUSE", "SearchButton", "click", {standby1 = editText})
  if editText == nil or editText == "" then
    ShowGameTips(GetS(21739), 3)
    return
  end
  self.model:OrganizeSearchResource()
  self.model:ExecuteSearch(editText)
  self.model:SetByKey("searchState", true)
  self.view:UpdateRightBoxListView()
end

function ShopWarehouseCtrl:BackBtnOnClick()
  self.model:SetByKey("searchState", false)
  self.view:ShowLayoutIsSearch(false)
  self.view:UpdateRightBoxListView()
end

function ShopWarehouseCtrl:FunctionBtnOnClick()
  local functionBtnIsFolder = self.model:GetByKey("functionBtnIsFolder")
  standReportEvent(22, "SHOP_STOREHOUSE", "More", "click")
  if functionBtnIsFolder then
    standReportEvent(22, "SHOP_STOREHOUSE_MORE", "-", "view")
    standReportEvent(22, "SHOP_STOREHOUSE_MORE", "AllRecovery", "view")
  end
  self.model:SetByKey("functionBtnIsFolder", not functionBtnIsFolder)
  self:UpdateRetrieveBtn()
end

function ShopWarehouseCtrl:RetrieveBtnOnClick()
  standReportEvent(22, "SHOP_STOREHOUSE_MORE", "AllRecovery", "click")
  self.model:SetByKey("functionBtnIsFolder", true)
  self:UpdateRetrieveBtn()
  self:OpenRetrieveFrame()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ShopWarehouseCtrlRetrieveFrame", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        self:CloseRetrieveFrame()
      end
    }, true, true)
  end
end

function ShopWarehouseCtrl:UpdateRetrieveBtn()
  local functionBtnIsFolder = self.model:GetByKey("functionBtnIsFolder")
  self.view:UpdateRetrieveBtn(functionBtnIsFolder)
end

function ShopWarehouseCtrl:OpenRetrieveFrame()
  local item_list = {}
  local item_value_list = {}
  if AccountManager.get_item_reclaim_onestep_list and AccountManager.get_item_reclaim_onestep_value then
    item_list = AccountManager:get_item_reclaim_onestep_list()
    item_value_list = AccountManager:get_item_reclaim_onestep_value()
    self.model:SetByKey("retrieve", {item_list = item_list, item_value_list = item_value_list})
  end
  local beanNum, expNum = self:GetTotalInfo()
  local eventTab = {standby1 = beanNum, standby2 = expNum}
  standReportEvent(22, "SHOP_STOREHOUSE_ALLRECOVERY", "-", "view", eventTab)
  standReportEvent(22, "SHOP_STOREHOUSE_ALLRECOVERY", "Cancel", "view")
  standReportEvent(22, "SHOP_STOREHOUSE_ALLRECOVERY", "Sure", "view")
  standReportEvent(22, "SHOP_STOREHOUSE_ALLRECOVERY", "Close", "view")
  self.view:UpdateRetrieveFrame(item_list, beanNum, expNum)
  self.view:OpenRetrieveFrame(true)
end

function ShopWarehouseCtrl:CloseRetrieveFrame(isClicked)
  if isClicked then
    standReportEvent(22, "SHOP_STOREHOUSE_ALLRECOVERY", "Close", "click")
  end
  self.view:OpenRetrieveFrame(false)
end

function ShopWarehouseCtrl:CancelBtnOnClick()
  standReportEvent(22, "SHOP_STOREHOUSE_ALLRECOVERY", "Cancel", "click")
  self:CloseRetrieveFrame()
end

function ShopWarehouseCtrl:OKBtnOnClick()
  standReportEvent(22, "SHOP_STOREHOUSE_ALLRECOVERY", "Sure", "click")
  local reward_item_list = {}
  local retrieveData = self.model:GetByKey("retrieve") or {}
  local item_value_list = self.model:GetByKey("retrieve").item_value_list
  if item_value_list and 0 < #item_value_list then
    AccountManager:item_reclaim_onestep()
    for i = 1, #item_value_list do
      table.insert(reward_item_list, {
        id = item_value_list[i][1],
        num = item_value_list[i][2]
      })
    end
    SetGameRewardFrameInfo(GetS(7314), reward_item_list, GetS(4891))
  end
  self:CloseRetrieveFrame()
  self.model:OrganizeItemListData()
  self.view:UpdateRightBoxListView()
end

function ShopWarehouseCtrl:GetTotalInfo()
  local list = self.model:GetByKey("retrieve")
  local item_list = list and list.item_list or {}
  local item_value_list = list and list.item_value_list or {}
  local beanNum, expNum = 0, 0
  local count = item_list and #item_list or 0
  if 0 < count then
    for i = 1, 2 do
      if item_value_list[i][1] == 10000 then
        beanNum = item_value_list[i][2]
      else
        expNum = item_value_list[i][2]
      end
    end
  end
  return beanNum, expNum
end
