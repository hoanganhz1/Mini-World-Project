local ResourceShopMineCtrl = Class("ResourceShopMineCtrl", ClassList.UIBaseCtrl)

function ResourceShopMineCtrl:Create(param)
  return ClassList.ResourceShopMineCtrl.new(param)
end

function ResourceShopMineCtrl:Init(param)
  self.define.listViews = {
    Sell = {
      index = 1,
      frameName = "ResourceShopMineSellList",
      goodsListValue = "selfSkuList",
      goodsMaxNumValue = "selfSkuMaxNum"
    },
    Buy = {
      index = 2,
      frameName = "ResourceShopMineBuyList",
      goodsListValue = "skuBuyList",
      goodsMaxNumValue = "selfSkuMaxNum",
      noneText = 16307
    },
    Collect = {
      index = 3,
      frameName = "ResourceShopMineCollectList",
      goodsListValue = "collectList",
      goodsMaxNumValue = "selfSkuMaxNum",
      noneText = 16308
    }
  }
  self.define.typeSelectList = {
    {type = 0, nameId = 16301},
    {type = 1, nameId = 16102},
    {type = 2, nameId = 4058},
    {type = 3, nameId = 6074}
  }
  self.define.selectType = {
    all = 0,
    model = 1,
    plugin = 2,
    devStore = 3
  }
  self.define.refreshDuration = 5
  self.define.curSelectType = self.define.selectType.all
  if not ResourceCenterPluginPackageSwitch() then
    self.define.typeSelectList = {
      {type = 0, nameId = 16301},
      {type = 1, nameId = 16102}
    }
    self.define.selectType = {all = 0, model = 1}
  end
end

function ResourceShopMineCtrl:Start()
  if not isAbroadEvn() then
    threadpool:work(function()
      GetInst("CreationCenterHomeService"):GetMyCreatorInfo()
    end)
  end
end

function ResourceShopMineCtrl:Refresh()
  local curTag = self.model:GetCurTag()
  self:RefreshBtnClick(curTag)
  self.view:LoadTypeSelectList()
end

function ResourceShopMineCtrl:Reset()
end

function ResourceShopMineCtrl:Show()
  local curTag = self.model:GetCurTag()
  self:RefreshBtnClick(curTag)
end

function ResourceShopMineCtrl:ChangeTab(index)
  local tag = self.model:IndexByListName(index)
  local curTag = self.model:GetCurTag()
  if tag ~= curTag then
    self.view:ChangeChildView(tag)
    self.model:SetCurTag(tag)
  end
  if self.define.curSelectType == self.define.selectType.devStore then
    self.define.curSelectType = self.define.selectType.all
  end
  self.view:CheckedTypeSelectBtn(self.define.curSelectType)
  self:RefreshListView(tag)
end

function ResourceShopMineCtrl:RefreshListView(tag, isStatic)
  local curTag = tag
  self.model:UpdateMineSeatInfo(curTag)
  self:UpdateGoodsCountDesc(curTag)
  local listViewData = self.model:GetListViewData(curTag)
  if listViewData.data then
    self.view:InitListView(curTag, isStatic)
  end
  local cellCount = self:GetCellCount(tag)
  self.view:UpdatePage({
    tag = tag,
    isShowNone = cellCount <= 0
  })
end

function ResourceShopMineCtrl:UpdateCurPageView(isStatic)
  local curTag = self.model:GetCurTag()
  self:RefreshListView(curTag, isStatic)
end

function ResourceShopMineCtrl:SelectUpdatePageView(tag)
  local curTag = self.model:GetCurTag()
  if curTag == tag then
    self:RefreshListView(curTag)
  end
end

function ResourceShopMineCtrl:DownListBtnClick()
  self.view:ShowOrHideDownList(self.model:GetCurTag())
end

function ResourceShopMineCtrl:TypeSelectClick()
  self.view:ShowDownList(false)
end

function ResourceShopMineCtrl:DownListItemOnClick()
  local index = this:GetClientID()
  self.define.curSelectType = index
  self.view:CheckedTypeSelectBtn(index)
  self.view:ShowOrHideDownList(self.model:GetCurTag())
  self:ShowCurPageView()
end

function ResourceShopMineCtrl:RefreshBtnClick(tag, isShowTips, needClean)
  if self.lastoptime == nil or needClean then
    self.lastoptime = 0
  end
  local nowtime = AccountManager:getSvrTime()
  local duration = nowtime - self.lastoptime
  if duration < self.define.refreshDuration then
    local lefttime = self.define.refreshDuration - duration
    if isShowTips then
      ShowGameTipsWithoutFilter(GetS(16350, lefttime))
    end
    return
  end
  self.lastoptime = nowtime
  local curTag = self.model:GetCurTag()
  if curTag == "Sell" or tag == "Sell" then
    GetInst("ResourceService"):ReqPlayerSkuData(true)
  end
  if curTag == "Buy" or tag == "Buy" then
    GetInst("ResourceService"):ReqPlayerBuyData(true)
  end
  if curTag == "Collect" or tag == "Collect" then
    GetInst("ResourceService"):ReqPlayerCollectData(true)
  end
end

function ResourceShopMineCtrl:UpdateGoodsCountDesc(tag)
  local curTag = tag
  if curTag == "Sell" then
    local listViewData = self.model:GetListViewData(curTag, true)
    local goodsCountText = GetS(16302)
    if listViewData and listViewData.data then
      local showCount = listViewData.data.showCount
      local maxUnlockCount = listViewData.maxUnlockCount
      if showCount and maxUnlockCount then
        showCount = showCount - 1
        if GetInst("ResourceDataManager"):EnableUploadMaxLimit() then
          goodsCountText = goodsCountText .. showCount .. "/" .. maxUnlockCount
        else
          goodsCountText = goodsCountText .. showCount
        end
        self.view:SetGoodsCount(goodsCountText)
      end
    end
  elseif curTag == "Buy" then
    self.view:SetGoodsCount(GetS(16277))
  elseif curTag == "Collect" then
    self.view:SetGoodsCount("")
  else
    self.view:SetGoodsCount("")
  end
end

function ResourceShopMineCtrl:UpdateCellInfo(tableview, idx, tag)
  local cell, uiidx = tableview:dequeueCell(0)
  cell = cell or UIFrameMgr:CreateFrameByTemplate("Button", self.define.listViews[tag].frameName .. "Item" .. uiidx, "ResourceShopItemBtn", self.define.listViews[tag].frameName)
  uiidx = idx + 1
  local listViewData = self.model:GetListViewData(tag)
  if listViewData.data and listViewData.data[uiidx] and listViewData.data[uiidx].id and listViewData.data[uiidx].isEmpty == false then
    cell:Show()
    if self.define.curSelectType == self.define.selectType.devStore and self.model:GetCurTag() == "Collect" and GetInst("NewDeveloperStoreSkinDataHelper"):IsChecker() then
      self.view:RefreshItem(cell, listViewData.data[uiidx])
    else
      GetInst("UIManager"):GetCtrl("ResourceShop"):RefreshItem(cell, listViewData.data[uiidx])
    end
  else
    cell:Hide()
  end
  return cell
end

function ResourceShopMineCtrl:GetCellCount(tag)
  local listViewData = self.model:GetListViewData(tag)
  if listViewData and listViewData.data then
    if self.define.curSelectType == self.define.selectType.all then
      if listViewData.data.showCount then
        return listViewData.data.showCount
      end
    elseif listViewData.showCount then
      return listViewData.showCount
    end
  end
  return 0
end

function ResourceShopMineCtrl:GetCellSize(idx)
  local curTag = self.model:GetCurTag()
  local listview = self.view:GetListView(curTag)
  local colidx = math.mod(idx, 6)
  if listview then
    local width = listview:GetRealWidth2()
    local offset_x = math.floor((width - 1056) / 2)
    return offset_x + 177 * colidx, 15, 174, 253
  end
  return 10 + 177 * colidx, 15, 253, 253
end

function ResourceShopMineCtrl:RecycleCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end

function ResourceShopMineCtrl:GetItemParam(index)
  local curTag = self.model:GetCurTag()
  local listViewData = self.model:GetListViewData(curTag)
  return listViewData.data[index]
end

function ResourceShopMineCtrl:AddItem()
  GetInst("UIManager"):GetCtrl("ResourceShop"):CreateGoodsOkBtnClicked()
end

function ResourceShopMineCtrl:AddItemCallback(ret)
  local curTag = self.model:GetCurTag()
  self:RefreshListView(curTag)
end

function ResourceShopMineCtrl:DeleteItem()
  local curTag = self.model:GetCurTag()
  self:RefreshListView(curTag)
end

function ResourceShopMineCtrl:GetListItemBySkuId(skuid)
  local tag = self.model:GetCurTag()
  local datalist = self.model:GetListViewData(tag).data
  local listview = self.view:GetListView(tag)
  if listview then
    local listSize = tag == "Sell" and #datalist - 1 or #datalist
    for i = 1, listSize do
      if datalist[i] and skuid == datalist[i].id then
        return listview:cellAtIndex(i - 1)
      end
    end
  end
  return nil
end

function ResourceShopMineCtrl:ShowCurPageView()
  self:UpdateCurPageView()
end

function ResourceShopMineSellList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceShopMine"):UpdateCellInfo(tableView, index, "Sell")
end

function ResourceShopMineSellList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceShopMine"):GetCellCount("Sell")
end

function ResourceShopMineSellList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceShopMine"):GetCellSize(index, "Sell")
end

function ResourceShopMineSellList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ResourceShopMine"):RecycleCell(cell, "Sell")
end

function ResourceShopMineBuyList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceShopMine"):UpdateCellInfo(tableView, index, "Buy")
end

function ResourceShopMineBuyList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceShopMine"):GetCellCount("Buy")
end

function ResourceShopMineBuyList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceShopMine"):GetCellSize(index, "Buy")
end

function ResourceShopMineBuyList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ResourceShopMine"):RecycleCell(cell, "Buy")
end

function ResourceShopMineCollectList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceShopMine"):UpdateCellInfo(tableView, index, "Collect")
end

function ResourceShopMineCollectList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceShopMine"):GetCellCount("Collect")
end

function ResourceShopMineCollectList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceShopMine"):GetCellSize(index, "Collect")
end

function ResourceShopMineCollectList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ResourceShopMine"):RecycleCell(cell, "Collect")
end
