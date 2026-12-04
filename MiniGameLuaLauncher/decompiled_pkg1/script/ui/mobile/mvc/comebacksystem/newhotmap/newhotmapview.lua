local NewHotMapView = Class("NewHotMapView", ClassList.UIBaseView)

function NewHotMapView:Create(param)
  return ClassList.NewHotMapView.new(param)
end

function NewHotMapView:Init(param)
  self.listview = getglobal("NewHotMapList")
end

function NewHotMapView:Refresh()
end

function NewHotMapView:GetListRealSize()
  return self.listview:GetRealWidth2(), self.listview:GetRealHeight2()
end

function NewHotMapView:GetList()
  return self.listview
end

function NewHotMapList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("NewHotMap"):tableCellAtIndex(tableView, idx)
end

function NewHotMapList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("NewHotMap"):numberOfCellsInTableView(tableView)
end

function NewHotMapList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("NewHotMap"):tableCellSizeForIndex(tableView, idx)
end

function NewHotMapList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("NewHotMap"):tableCellWillRecycle(tableView, cell)
end
