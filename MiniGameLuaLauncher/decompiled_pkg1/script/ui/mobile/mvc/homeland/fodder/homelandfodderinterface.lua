function HomelandFodderGrid_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandFodder"):HomelandFodderGrid_tableCellAtIndex(tableView, index)
end

function HomelandFodderGrid_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomelandFodder"):HomelandFodderGrid_numberOfCellsInTableView(tableView)
end

function HomelandFodderGrid_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("HomelandFodder"):HomelandFodderGrid_tableCellSizeForIndex(tableView, index)
end

function HomelandFodderGrid_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomelandFodder"):HomelandFodderGrid_tableCellWillRecycle(tableView, cell)
end
