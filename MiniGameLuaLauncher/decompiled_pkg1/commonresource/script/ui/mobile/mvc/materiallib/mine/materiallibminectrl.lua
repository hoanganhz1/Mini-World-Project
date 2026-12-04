local MaterialLibMineCtrl = Class("MaterialLibMineCtrl", ClassList.UIBaseCtrl)

function MaterialLibMineCtrl:Create(param)
  return ClassList.MaterialLibMineCtrl.new(param)
end

function MaterialLibMineCtrl:Init(param)
  self.define.tabs = {
    GetS(538),
    GetS(3045),
    GetS(897)
  }
  self.define.listViews = {
    Sell = {
      index = 1,
      frameName = "MaterialLibMineSellList",
      goodsListValue = "selfSkuList",
      goodsMaxNumValue = "selfSkuMaxNum"
    },
    Buy = {
      index = 2,
      frameName = "MaterialLibMineBuyList",
      goodsListValue = "skuBuyList",
      goodsMaxNumValue = "selfSkuMaxNum",
      noneText = 16307
    },
    Collect = {
      index = 3,
      frameName = "MaterialLibMineCollectList",
      goodsListValue = "collectList",
      goodsMaxNumValue = "selfSkuMaxNum",
      noneText = 16308
    }
  }
  self.define.typeSelectList = {
    {type = 0, nameId = 16301},
    {type = 1, nameId = 16102},
    {type = 2, nameId = 4058}
  }
  self.define.selectType = {
    all = 0,
    model = 1,
    plugin = 2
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

function MaterialLibMineCtrl:Start()
  GetInst("ResourceService"):InitResShopMineData()
end

function MaterialLibMineCtrl:Refresh()
  local curTag = self.model:GetCurTag()
  self:RefreshBtnClick(curTag)
  self.view:LoadTypeSelectList()
  local index = self.model:ListNameByIndex(curTag)
  index = index or 1
  standReportEvent("5", "MINI_CREATIONCENTER_MYRESOURCE_1", "-", "view", {standby1 = index})
end

function MaterialLibMineCtrl:Reset()
end

function MaterialLibMineCtrl:Show()
  local curTag = self.model:GetCurTag()
  self:RefreshBtnClick(curTag)
end

function MaterialLibMineCtrl:ChangeTab(index)
  local index = index or this:GetClientID()
  local tag = self.model:IndexByListName(index)
  local curTag = self.model:GetCurTag()
  if tag ~= curTag then
    self.view:SetSelectTab(index)
    GetInst("UIManager"):GetCtrl("MaterialLib").model:SetChildTabIndex(index)
    self.view:ChangeChildView(tag)
    self.model:SetCurTag(tag)
    self:RefreshListView(tag)
    self.view:CheckedTypeSelectBtn(self.define.curSelectType)
    standReportEvent("5", "MINI_CREATIONCENTER_MYRESOURCE_1", "ResourceTab", "click", {standby1 = index})
  end
end

function MaterialLibMineCtrl:RefreshListView(tag, isStatic)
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

function MaterialLibMineCtrl:UpdateCurPageView(isStatic)
  local curTag = self.model:GetCurTag()
  self:RefreshListView(curTag, isStatic)
end

function MaterialLibMineCtrl:SelectUpdatePageView(tag)
  local curTag = self.model:GetCurTag()
  if curTag == tag then
    self:RefreshListView(curTag)
  end
end

function MaterialLibMineCtrl:DownListBtnClick()
  self.view:ShowOrHideDownList()
end

function MaterialLibMineCtrl:TypeSelectClick()
  self.view:ShowDownList(false)
end

function MaterialLibMineCtrl:DownListItemOnClick()
  local index = this:GetClientID()
  self.define.curSelectType = index
  self.view:CheckedTypeSelectBtn(index)
  self.view:ShowOrHideDownList()
  self:UpdateCurPageView()
end

function MaterialLibMineCtrl:RefreshBtnClick(tag, isShowTips, needClean)
  if self.lastoptime == nil or needClean then
    self.lastoptime = 0
  end
  local nowtime = AccountManager:getSvrTime()
  local duration = nowtime - self.lastoptime
  if duration < self.define.refreshDuration then
    local lefttime = self.define.refreshDuration - duration
    if isShowTips then
      ShowGameTips(GetS(16350, lefttime))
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

function MaterialLibMineCtrl:UpdateGoodsCountDesc(tag)
  local curTag = tag
  if curTag == "Sell" then
    local listViewData = self.model:GetListViewData(curTag, true)
    local goodsCountText = GetS(16302)
    if listViewData and listViewData.data then
      local showCount = listViewData.data.showCount
      local maxUnlockCount = listViewData.maxUnlockCount
      if showCount and maxUnlockCount then
        showCount = showCount - 1
        goodsCountText = goodsCountText .. showCount .. "/" .. maxUnlockCount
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

function MaterialLibMineCtrl:UpdateCellInfo(tableview, idx, tag)
  local cell, uiidx = tableview:dequeueCell(0)
  cell = cell or UIFrameMgr:CreateFrameByTemplate("Button", self.define.listViews[tag].frameName .. "Item" .. uiidx, "MaterialLibItemBtn", self.define.listViews[tag].frameName)
  uiidx = idx + 1
  local listViewData = self.model:GetListViewData(tag)
  if listViewData.data and listViewData.data[uiidx] and listViewData.data[uiidx].id and listViewData.data[uiidx].isEmpty == false then
    cell:Show()
    GetInst("UIManager"):GetCtrl("MaterialLib"):RefreshItem(cell, listViewData.data[uiidx])
  else
    cell:Hide()
  end
  return cell
end

function MaterialLibMineCtrl:GetCellCount(tag)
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

function MaterialLibMineCtrl:GetCellSize(idx)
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

function MaterialLibMineCtrl:RecycleCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end

function MaterialLibMineCtrl:GetItemParam(index)
  local curTag = self.model:GetCurTag()
  local listViewData = self.model:GetListViewData(curTag)
  return listViewData.data[index]
end

function MaterialLibMineCtrl:AddItem()
  GetInst("UIManager"):GetCtrl("MaterialLib"):CreateGoodsOkBtnClicked()
end

function MaterialLibMineCtrl:AddItemCallback(ret)
  local curTag = self.model:GetCurTag()
  self:RefreshListView(curTag)
end

function MaterialLibMineCtrl:DeleteItem()
  local curTag = self.model:GetCurTag()
  self:RefreshListView(curTag)
end

function MaterialLibMineCtrl:GetListItemBySkuId(skuid)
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

function MaterialLibMineSellList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MaterialLibMine"):UpdateCellInfo(tableView, index, "Sell")
end

function MaterialLibMineSellList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MaterialLibMine"):GetCellCount("Sell")
end

function MaterialLibMineSellList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MaterialLibMine"):GetCellSize(index, "Sell")
end

function MaterialLibMineSellList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("MaterialLibMine"):RecycleCell(cell, "Sell")
end

function MaterialLibMineBuyList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MaterialLibMine"):UpdateCellInfo(tableView, index, "Buy")
end

function MaterialLibMineBuyList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MaterialLibMine"):GetCellCount("Buy")
end

function MaterialLibMineBuyList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MaterialLibMine"):GetCellSize(index, "Buy")
end

function MaterialLibMineBuyList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("MaterialLibMine"):RecycleCell(cell, "Buy")
end

function MaterialLibMineCollectList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MaterialLibMine"):UpdateCellInfo(tableView, index, "Collect")
end

function MaterialLibMineCollectList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MaterialLibMine"):GetCellCount("Collect")
end

function MaterialLibMineCollectList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MaterialLibMine"):GetCellSize(index, "Collect")
end

function MaterialLibMineCollectList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("MaterialLibMine"):RecycleCell(cell, "Collect")
end
