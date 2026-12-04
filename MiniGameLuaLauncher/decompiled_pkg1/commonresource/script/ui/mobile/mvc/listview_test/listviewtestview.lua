local listNum = 30
local row = 0
local column = 3

function ListViewTestPanel_tableCellAtIndex(tableview, idx)
  print("-------tableCellAtIndex------")
  local cell = tableview:dequeueCell()
  local template_name = "GiftPackItemBtnTemplate"
  local typename = "Button"
  local name = "item" .. idx
  if cell == nil then
    cell = UIFrameMgr:CreateFrameByTemplate(typename, name, template_name, tableview:GetName())
  end
  return cell
end

function ListViewTestPanel_numberOfCellsInTableView(tableview)
  return listNum
end

function ListViewTestPanel_tableCellSizeForIndex(tableview, idx)
  if math.mod(idx, column) == 0 then
    return 50, 10, 77, 79
  elseif math.mod(idx, column) == 1 then
    return 177, 10, 77, 79
  elseif math.mod(idx, column) == 2 then
    return 304, 10, 77, 79
  end
end

function ListViewTestPanel_tableCellHighlight(tableview, cell)
  print("=============ListViewTestPanel_tableCellHighlight========", cell:GetClientID())
end

function ListViewTestPanel_tableCellTouched(tableview, cell)
  local index = cell:GetClientID()
  print("=============ListViewTestPanel_tableCellTouched========", index)
end

local ListViewTestView = Class("ListViewTestView", ClassList.UIBaseView)

function ListViewTestView:Create(param)
  return ClassList.ListViewTestView.new(param)
end

function ListViewTestView:Init()
end

function ListViewTestView:freshList(listdata)
  local data_length = #listdata
  print("----data_length----", data_length)
  local ListViewHandle = self:GetChild("Panel", self.root)
  ListViewHandle:initData(400, 500, row, column)
end

function ListViewTestView:Close()
  self.root:Hide()
end
