function MapRoomBodyRightRoomBoxList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MapRoom"):UpdateRoomListCellInfo(tableView, index)
end

function MapRoomBodyRightRoomBoxList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MapRoom"):GetRoomListCellCount()
end

function MapRoomBodyRightRoomBoxList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MapRoom"):GetRoomListCellSize(index)
end

function MapRoomBodyRightRoomBoxList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("MapRoom"):RoomListRecycleCell(cell)
end
