local HotMapView = Class("HotMapView", ClassList.UIBaseView)

function HotMapView:Create(param)
  return ClassList.HotMapView.new(param)
end

function HotMapView:Init(param)
  self.listview = getglobal("HotMapList")
end

function HotMapView:Refresh()
end

function HotMapView:GetListRealSize()
  return self.listview:GetRealWidth2(), self.listview:GetRealHeight2()
end

function HotMapView:GetList()
  return self.listview
end

function HotMapList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("HotMap"):tableCellAtIndex(tableView, idx)
end

function HotMapList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HotMap"):numberOfCellsInTableView(tableView)
end

function HotMapList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("HotMap"):tableCellSizeForIndex(tableView, idx)
end

function HotMapList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HotMap"):tableCellWillRecycle(tableView, cell)
end
