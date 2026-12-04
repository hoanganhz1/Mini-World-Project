function GetMapEditParam(editParam)
  GetInst("UIManager"):GetCtrl("MapEdit"):RefreshEditParam(editParam)
end

function GetMapEditMaxCmdDataSize()
  if not GetInst("UIManager"):GetCtrl("MapEdit") then
    GetInst("UIManager"):Open("MapEdit")
    GetInst("UIManager"):GetCtrl("MapEdit"):CloseBtnClicked()
  end
  return GetInst("UIManager"):GetCtrl("MapEdit"):GetMaxCmdDataSize()
end

function GetMapEditPreLimit(preLimit)
  GetInst("UIManager"):GetCtrl("MapEdit"):GetPreLimit(preLimit)
end

function MapEditAccelKeyHandle(key)
  GetInst("UIManager"):GetCtrl("MapEdit"):AccelKeyHandle(key)
end

function MapEditRefreshBtnState()
  GetInst("UIManager"):GetCtrl("MapEdit"):ResetFunctionBtnState()
end

function MapEditCleanBtnState()
  GetInst("UIManager"):GetCtrl("MapEdit"):CleanFunctionBtnState()
end

function MapEditExitAllState()
  if GetInst("UIManager"):GetCtrl("MapEdit", "uiCtrlOpenList") then
    GetInst("UIManager"):GetCtrl("MapEdit"):ClearAllState()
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
  GetInst("UIManager"):GetCtrl("MapEdit"):Reset()
  GetInst("UIManager"):GetCtrl("MapEdit"):CloseBtnClicked()
end
