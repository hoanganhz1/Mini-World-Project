local HomeEventRecordCtrl = Class("HomeEventRecordCtrl", ClassList.UIBaseCtrl)

function HomeEventRecordCtrl:Create(param)
  return ClassList.HomeEventRecordCtrl.new(param)
end

function HomeEventRecordCtrl:Init(param)
  self.define.ListDef = {
    [1] = {
      list_width = 714,
      list_height = 394,
      cell_rows = 1,
      cell_cols = 6,
      cell_width = 688,
      cell_height = 100,
      cell_tmpl = "RecordList_cellTemplate",
      view_name = "HomeEventRecordRecordList"
    },
    [2] = {
      list_width = 200,
      list_height = 430,
      cell_rows = 1,
      cell_cols = 5,
      cell_width = 170,
      cell_height = 100,
      cell_tmpl = "RemindList_cellTemplate",
      view_name = "HomeEventRecordRemindList"
    }
  }
  self.define.HomeEvent = {
    [1] = 41338,
    [2] = 41339,
    [3] = 41340,
    [4] = 41341,
    [5] = 41345,
    [6] = 41342,
    [7] = 41344,
    [8] = 41343
  }
  self.define.ReportEvent = {
    "-",
    "VisitorRelatedContent",
    "TipsContent",
    "Close"
  }
end

function HomeEventRecordCtrl:UpdateUI(visitorData)
  self.model:UpdateData(visitorData)
  self.view:UpdateUI(visitorData)
  for i = 1, #self.define.ReportEvent do
    Homeland_StandReportSingleEvent("EVENT_LOG", self.define.ReportEvent[i], "view")
  end
end

function HomeEventRecordCtrl:tableCellAtIndex(tableView, idx)
  local view_name = tableView:GetName()
  local curTabIndex = 1
  if self.define.ListDef[2].view_name == view_name then
    curTabIndex = 2
  end
  local listDef = self.define.ListDef[curTabIndex]
  local cell_tmpl = listDef.cell_tmpl
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = view_name .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, cell_tmpl, view_name)
  else
    cell:Show()
  end
  if curTabIndex == 1 then
    local datainfo = self.model:GetRecordDataByIdx(idx + 1)
    self.view:RecordList_ResetCellItemData(cell, idx + 1, datainfo)
  elseif curTabIndex == 2 then
    local datainfo = self.model:GetRemindDataByIdx(idx + 1)
    self.view:RemindList_ResetCellItemData(cell, idx + 1, datainfo)
  end
  return cell
end

function HomeEventRecordCtrl:numberOfCellsInTableView(tableView)
  local view_name = tableView:GetName()
  local curTabIndex = 1
  if self.define.ListDef[2].view_name == view_name then
    curTabIndex = 2
  end
  if curTabIndex == 1 then
    return self.model:GetRecordDataCount()
  elseif curTabIndex == 2 then
    return self.model:GetRemindDataCount()
  end
end

function HomeEventRecordCtrl:tableCellSizeForIndex(tableView, idx)
  local view_name = tableView:GetName()
  local curTabIndex = 1
  if self.define.ListDef[2].view_name == view_name then
    curTabIndex = 2
  end
  local listDef = self.define.ListDef[curTabIndex]
  if curTabIndex == 1 then
    return 15, 13, listDef.cell_width, listDef.cell_height
  elseif curTabIndex == 2 then
    local eventType = self.define.HomeEvent
    local Event = self.view.HomeEvent
    local datainfo = self.model:GetRemindDataByIdx(idx + 1)
    local name = ""
    if datainfo.param1 and tonumber(datainfo.param1) then
      print("datainfo.param1 = " .. datainfo.param1)
      if datainfo.event_id == 7 then
        local npcDef = MonsterCsv:get(tonumber(datainfo.param1))
        if npcDef and npcDef.Name then
          name = npcDef.Name
        end
        print("MonsterCsv:get, id = " .. datainfo.param1 .. ", name = " .. name)
      elseif datainfo.event_id == 8 then
        local petExploreDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("PetExploreDef", tonumber(datainfo.param1))
        if petExploreDef and petExploreDef.MapName then
          name = GetS(petExploreDef.MapName)
          print("DefMgr:getPetExploreDef, id = " .. datainfo.param1 .. ", petMap = " .. name)
        end
      end
    end
    Event:SetText(GetS(eventType[datainfo.event_id], name))
    local height = Event:GetTotalHeight()
    return 0, 10, listDef.cell_width, height + 20
  end
end

function HomeEventRecordCtrl:tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function HomeEventRecordRecordList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("HomeEventRecord"):tableCellAtIndex(tableView, idx)
end

function HomeEventRecordRecordList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomeEventRecord"):numberOfCellsInTableView(tableView)
end

function HomeEventRecordRecordList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("HomeEventRecord"):tableCellSizeForIndex(tableView, idx)
end

function HomeEventRecordRecordList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomeEventRecord"):tableCellWillRecycle(tableView, cell)
end

function HomeEventRecordRemindList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("HomeEventRecord"):tableCellAtIndex(tableView, idx)
end

function HomeEventRecordRemindList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("HomeEventRecord"):numberOfCellsInTableView(tableView)
end

function HomeEventRecordRemindList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("HomeEventRecord"):tableCellSizeForIndex(tableView, idx)
end

function HomeEventRecordRemindList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("HomeEventRecord"):tableCellWillRecycle(tableView, cell)
end

function HomeEventRecordCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close("HomeEventRecord")
  Homeland_StandReportSingleEvent("EVENT_LOG", "Close", "click")
end

function HomeEventRecordCtrl:EnterFriendHomeBtn_OnClick()
  local uin = this:GetClientID()
  self:CloseBtn_OnClick()
  if uin == AccountManager:getUin() then
    if IsInHomeLandMap() then
      GetInst("HomeLandDataManager"):SetCurVisiteHomeMapUin(nil)
      GetInst("HomeLandDataManager"):SetCurVisiteHomeMapData(nil)
      GetInst("UIManager"):Close("HomeMain")
      EnterOwnHomeLand()
    end
  else
    EnterFriendHomeMap(getLongUin(uin))
  end
end
