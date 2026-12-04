function NewPlayerCenterWardrobePartAvatarListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterWardrobe"):UpdatePartCell(index)
end

function NewPlayerCenterWardrobePartAvatarListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterWardrobe"):GetPartCellCount()
end

function NewPlayerCenterWardrobePartAvatarListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterWardrobe"):GetPartCellSize(index)
end

function NewPlayerCenterWardrobePartAvatarListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function NewPlayerCenterWardrobePartSkinListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterWardrobe"):UpdateSkinCell(index)
end

function NewPlayerCenterWardrobePartSkinListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterWardrobe"):GetSkinCellCount()
end

function NewPlayerCenterWardrobePartSkinListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterWardrobe"):GetSkinCellSize(index)
end

function NewPlayerCenterWardrobePartSkinListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function NewPlayerCenterMiniShowListView1_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):TableCellAtIndex(tableView, index)
end

function NewPlayerCenterMiniShowListView1_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):NumberOfCellsInTableView(tableView)
end

function NewPlayerCenterMiniShowListView1_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):TableCellSizeForIndex(tableView, index)
end

function NewPlayerCenterMiniShowListView1_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function NewPlayerCenterMiniShowListView2_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):TableCellAtIndex(tableView, index)
end

function NewPlayerCenterMiniShowListView2_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):NumberOfCellsInTableView(tableView)
end

function NewPlayerCenterMiniShowListView2_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):TableCellSizeForIndex(tableView, index)
end

function NewPlayerCenterMiniShowListView2_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function NewPlayerCenterMiniShowListView3_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):TableCellAtIndex(tableView, index)
end

function NewPlayerCenterMiniShowListView3_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):NumberOfCellsInTableView(tableView)
end

function NewPlayerCenterMiniShowListView3_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):TableCellSizeForIndex(tableView, index)
end

function NewPlayerCenterMiniShowListView3_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function NewPlayerCenterMiniShowListView4_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):TableCellAtIndex(tableView, index)
end

function NewPlayerCenterMiniShowListView4_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):NumberOfCellsInTableView(tableView)
end

function NewPlayerCenterMiniShowListView4_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):TableCellSizeForIndex(tableView, index)
end

function NewPlayerCenterMiniShowListView4_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function NewPlayerCenterMiniShowCustomTipFrameListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):UpdatePartCell(tableView, index)
end

function NewPlayerCenterMiniShowCustomTipFrameListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):GetPartCellCount()
end

function NewPlayerCenterMiniShowCustomTipFrameListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("NewPlayerCenterMiniShow"):GetPartCellSize(index)
end

function NewPlayerCenterMiniShowCustomTipFrameListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
