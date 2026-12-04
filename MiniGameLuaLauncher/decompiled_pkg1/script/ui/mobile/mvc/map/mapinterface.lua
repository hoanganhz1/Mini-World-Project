function PopularRecommendListView_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("PopularRecommend"):tableCellAtIndex(tableView, idx)
end

function PopularRecommendListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("PopularRecommend"):numberOfCellsInTableView(tableView)
end

function PopularRecommendListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("PopularRecommend"):tableCellSizeForIndex(tableView, index)
end

function PopularRecommendListView_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("PopularRecommend"):tableCellWillRecycle(tableView, idx)
end
