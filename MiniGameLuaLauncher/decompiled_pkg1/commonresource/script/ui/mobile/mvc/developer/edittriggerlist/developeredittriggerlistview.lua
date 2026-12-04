local DeveloperEditTriggerListView = Class("DeveloperEditTriggerListView", ClassList.UIBaseView)

function DeveloperEditTriggerListView:Create(param)
  return ClassList.DeveloperEditTriggerListView.new(param)
end

function DeveloperEditTriggerListView:Init()
  self.tabtmpl_name = "DeveloperSelectTriggerTabBtnTemplate"
  self.ctmpl_name = "DeveloperSelectTriggerGroupListChildBtnTemplate"
  self.titleText = getglobal("DeveloperEditTriggerListName")
  self.tabList = getglobal("DeveloperEditTriggerListTabList")
  self.globalList = getglobal("DeveloperEditTriggerListGlobalList")
end

function DeveloperEditTriggerListView:UpdateTab(pTriggerData)
  local planeBaseWidth = 142
  local planeBaseHeight = 550
  local perHeight = 62
  local internalY = 2
  local totalHeight = 0
  totalHeight = #pTriggerData * (perHeight + internalY)
  if planeBaseHeight > totalHeight then
    totalHeight = planeBaseHeight
  end
  self.tabList:initData(planeBaseWidth, totalHeight, 10, 1, false)
  self.titleText:SetText("")
end

function DeveloperEditTriggerListView:UpdateTriggerList(triggerData)
  self.titleText:SetText(triggerData.groupname)
  local height = self.define.trggierChildHight * #triggerData
  height = height < 520 and 520 or height
  self.globalList:initData(self.define.trggierChildWidth, height, 10, 1, false)
  self.globalList:Show()
end

function DeveloperEditTriggerListView:setTriggerGroupChildData(cell, data)
  if not data then
    return
  end
  self:GetChild("Name", cell):SetText(data.title)
end

function DeveloperEditTriggerTabList_tableCellAtIndex(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  local listUI = tableview:GetName()
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", listUI .. "Option" .. idx, "DeveloperSelectTriggerTabBtnTemplate", listUI)
  else
    cell:Show()
  end
  cell:SetClientID(idx)
  local tabNormal = DeveloperEditTriggerListView:GetChild("Normal", cell)
  local tabChecked = DeveloperEditTriggerListView:GetChild("Checked", cell)
  local currentSelectedIndex = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerList"):getCurTabIndex()
  if currentSelectedIndex == idx + 1 then
    tabNormal:Hide()
    tabChecked:Show()
  else
    tabNormal:Show()
    tabChecked:Hide()
  end
  local name = DeveloperEditTriggerListView:GetChild("Name", cell)
  local data = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerList"):getTriggerData()
  name:SetText(data[idx + 1].groupname)
  return cell
end

function DeveloperEditTriggerTabList_numberOfCellsInTableView(tableview)
  local data = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerList"):getTriggerData()
  local num = #data
  if num == 1 and next(data[1]) == nil then
    num = 0
  end
  return num
end

function DeveloperEditTriggerTabList_tableCellSizeForIndex(tableview, idx)
  return 0, 0, 142, 64
end

function DeveloperEditTriggerTabList_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function DeveloperEditTriggerListGroupChild_tableCellAtIndex(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  local listUI = tableview:GetName()
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", listUI .. "Child" .. uiidx, "DeveloperSelectTriggerGroupListChildBtnTemplate", listUI)
  else
    cell:Show()
  end
  cell:SetClientID(idx)
  local data = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerList"):getCurrentShowTriggerData()
  if data and data[idx + 1] then
    DeveloperEditTriggerListView:setTriggerGroupChildData(cell, data[idx + 1])
  end
  return cell
end

function DeveloperEditTriggerListGroupChild_numberOfCellsInTableView(tableview)
  local allData = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerList"):getTriggerData()
  local numAll = #allData
  if numAll == 1 and next(allData[1]) == nil then
    return 0
  end
  local childData = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerList"):getCurrentShowTriggerData()
  if childData == nil then
    return 0
  end
  if childData and next(childData) == nil then
    return 0
  end
  return #childData
end

function DeveloperEditTriggerListGroupChild_tableCellSizeForIndex(tableview, idx)
  return 0, 0, DeveloperEditTriggerListView.define.trggierChildWidth, DeveloperEditTriggerListView.define.trggierChildHight
end

function DeveloperEditTriggerListGroupChild_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

function DeveloperEditTriggerListView:UpdateTabState(tabIndex)
  local data = GetInst("UIManager"):GetCtrl("DeveloperEditTriggerList"):getTriggerData()
  local num = #data
  if num == 1 and next(data[1]) == nil then
    num = 0
  end
  for i = 1, num do
    local tab = self.tabList:cellAtIndex(i - 1)
    if tab then
      local tabNormal = self:GetChild("Normal", tab)
      local tabChecked = self:GetChild("Checked", tab)
      if i == tabIndex then
        tabNormal:Hide()
        tabChecked:Show()
      else
        tabNormal:Show()
        tabChecked:Hide()
      end
    end
  end
end
