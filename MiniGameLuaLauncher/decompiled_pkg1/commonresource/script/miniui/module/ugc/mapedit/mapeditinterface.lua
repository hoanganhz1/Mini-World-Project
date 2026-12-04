function GetMapEditParam(editParam)
  local MapEditCtrl = GetInst("MiniUIManager"):GetCtrl("MapEdit")
  
  if MapEditCtrl and MapEditCtrl.RefreshEditParam then
    MapEditCtrl:RefreshEditParam(editParam)
  end
end

function GetMapEditMaxCmdDataSize()
  return 15
end

function GetMapEditPreLimit(preLimit)
  local MapEditCtrl = GetInst("MiniUIManager"):GetCtrl("MapEdit")
  if MapEditCtrl and MapEditCtrl.GetPreLimit then
    MapEditCtrl:GetPreLimit(preLimit)
  end
end

function MapEditAccelKeyHandle(key)
  local MapEditCtrl = GetInst("MiniUIManager"):GetCtrl("MapEdit")
  if MapEditCtrl and MapEditCtrl.AccelKeyHandle then
    MapEditCtrl:AccelKeyHandle(key)
  end
end

function MapEditRefreshBtnState()
  local MapEditCtrl = GetInst("MiniUIManager"):GetCtrl("MapEdit")
  if MapEditCtrl and MapEditCtrl.ResetFunctionBtnState then
    MapEditCtrl:ResetFunctionBtnState()
  end
end

function MapEditCleanBtnState()
  local MapEditCtrl = GetInst("MiniUIManager"):GetCtrl("MapEdit")
  if MapEditCtrl and MapEditCtrl.CleanFunctionBtnState then
    MapEditCtrl:CleanFunctionBtnState()
  end
end

function MapEditExitAllState()
  local MapEditCtrl = GetInst("MiniUIManager"):GetCtrl("MapEdit")
  if MapEditCtrl and MapEditCtrl.ClearAllState then
    MapEditCtrl:ClearAllState()
  end
  MapEditManager:CancelSelectArea()
  MapEditManager:ClearCmdDatas()
end

function MapEditBlockLibList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MapEditBlockLib"):UpdateBlockCell(index)
end

function MapEditBlockLibList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("MapEditBlockLib"):GetBlockCellCount()
end

function MapEditBlockLibList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("MapEditBlockLib"):GetBlockCellSize(index)
end

function MapEditBlockLibList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function MinicodeExitMapEdit()
  local MapEditCtrl = GetInst("MiniUIManager"):GetCtrl("MapEdit")
  if MapEditCtrl and MapEditCtrl.CloseUI then
    MapEditCtrl:CloseUI()
  end
end
