function HomelandStoveGrid_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandStove"):HomelandStoveGrid_tableCellAtIndex(tableView, index)
end

function HomelandStoveGrid_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandStove"):HomelandStoveGrid_numberOfCellsInTableView(tableView)
end

function HomelandStoveGrid_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandStove"):HomelandStoveGrid_tableCellSizeForIndex(tableView, index)
end

function HomelandStoveGrid_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomelandStove"):HomelandStoveGrid_tableCellWillRecycle(tableView, cell)
end
