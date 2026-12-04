function ShopGiftTableView_tableCellAtIndex(tableview, idx)
  if _G.GiftShopDynamicCtrl:IsUse() then
    return GiftShopDynamicCtrl:UpdateCellInfo(tableview, idx)
  else
    return GetInst("UIManager"):GetCtrl("ShopGift"):UpdateCellInfo(tableview, idx)
  end
end

function ShopGiftTableView_numberOfCellsInTableView(tableview)
  if _G.GiftShopDynamicCtrl:IsUse() then
    return GiftShopDynamicCtrl:GetCellCount()
  else
    return GetInst("UIManager"):GetCtrl("ShopGift"):GetCellCount()
  end
end

function ShopGiftTableView_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("ShopGift"):GetCellSize(idx)
end

function ShopGiftTableView_tableCellTouched(tableview, cell)
  if _G.GiftShopDynamicCtrl:IsUse() then
    GiftShopDynamicCtrl:OnGiftItemClicked(cell)
  else
    GetInst("UIManager"):GetCtrl("ShopGift"):OnGiftItemClicked(cell)
  end
end

function ShopGiftTableView_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("ShopGift"):RecycleCell(cell)
end

function ShopGiftLotteryGiftFramePrizeList_tableCellAtIndex(tableview, idx)
  if _G.GiftShopDynamicCtrl:IsUse() then
    return LotteryGiftDynamicCtrl:UpdatePrizeCellInfo(tableview, idx)
  else
    return GetInst("UIManager"):GetCtrl("ShopGift"):UpdatePrizeCellInfo(tableview, idx)
  end
end

function ShopGiftLotteryGiftFramePrizeList_numberOfCellsInTableView(tableview)
  if _G.GiftShopDynamicCtrl:IsUse() then
    return LotteryGiftDynamicCtrl:GetRenderNum(tableview)
  else
    return GetInst("UIManager"):GetCtrl("ShopGift"):GetPrizeCellNum()
  end
end

function ShopGiftLotteryGiftFramePrizeList_tableCellSizeForIndex(tableview, idx)
  return GetInst("UIManager"):GetCtrl("ShopGift"):GetPrizeCellSize(tableview, idx)
end

function ShopGiftLotteryGiftFramePrizeList_tableCellTouched(tableview, cell)
  if _G.GiftShopDynamicCtrl:IsUse() then
    LotteryGiftDynamicCtrl:OnItemClicked(tableview, cell)
  else
    GetInst("UIManager"):GetCtrl("ShopGift"):OnPrizeCellOnClicked(tableview, cell)
  end
end

function ShopGiftLotteryGiftFramePrizeList_tableCellWillRecycle(tableview, cell)
  return GetInst("UIManager"):GetCtrl("ShopGift"):RecyclePrizeCell(cell)
end

function ShopGiftSelBuyGiftFrameListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopGift"):UpdateSelGiftCell(tableView, index)
end

function ShopGiftSelBuyGiftFrameListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ShopGift"):GetSelGiftCellCount()
end

function ShopGiftSelBuyGiftFrameListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ShopGift"):GetSelGiftCellSize(tableView, index)
end

function ShopGiftSelBuyGiftFrameListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopGiftSelBuyGiftFrameListView_tableCellTouched(tableview, cell)
  GetInst("UIManager"):GetCtrl("ShopGift"):OnSelGiftItemClicked(cell)
end
