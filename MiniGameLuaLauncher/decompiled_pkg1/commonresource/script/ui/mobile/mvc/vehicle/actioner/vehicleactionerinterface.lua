function VehicleActionerMainBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("VehicleActioner"):UpdatePartCell(index)
end

function VehicleActionerMainBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("VehicleActioner"):GetPartCellCount()
end

function VehicleActionerMainBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("VehicleActioner"):GetPartCellSize(index)
end

function VehicleActionerMainBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
