function NewBattlePassMissionTopTabListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewBattlePassMission"):TopTabListView_TableCellAtIndex(tableView, index)
end

function NewBattlePassMissionTopTabListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("NewBattlePassMission"):TopTabListView_NumberOfCellsInTableView(tableView)
end

function NewBattlePassMissionTopTabListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewBattlePassMission"):TopTabListView_TableCellSizeForIndex(tableView, index)
end

function NewBattlePassMissionTopTabListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function NewBattlePassMissionTopTabListView_tableCellTouched(tableview, cell)
  GetInst("UIManager"):GetCtrl("NewBattlePassMission"):TopTabListView_TableCellTouched(cell)
end

function NewBattlePassMissionMissionListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewBattlePassMission"):MissionListView_TableCellAtIndex(tableView, index)
end

function NewBattlePassMissionMissionListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("NewBattlePassMission"):MissionListView_NumberOfCellsInTableView(tableView)
end

function NewBattlePassMissionMissionListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewBattlePassMission"):MissionListView_TableCellSizeForIndex(tableView, index)
end

function NewBattlePassMissionMissionListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
