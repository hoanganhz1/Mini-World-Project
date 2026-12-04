local AdventurePanelView = Class("AdventurePanelView", ClassList.UIBaseView)

function AdventurePanelView:Create(param)
  print("AdventurePanelView | Create")
  return ClassList.AdventurePanelView.new(param)
end

function AdventurePanelView:Init(param)
  self.AdventurePanel = getglobal("AdventurePanel")
  self.GetRewardPanel = getglobal("GetRewardPanel")
  self.GetRewardPanelTitle = self:GetChild("Title", self.GetRewardPanel)
  self.GetRewardPanelList = self:GetChild("List", self.GetRewardPanel)
  self.GetRewardPanelTips = self:GetChild("Tips", self.GetRewardPanel)
  self.GetRewardPanelOKBtn = self:GetChild("OKBtn", self.GetRewardPanel)
  self.GetRewardPanelSureBtn = self:GetChild("SureBtn", self.GetRewardPanel)
  self.GetRewardPanelReSetBtn = self:GetChild("ReSetBtn", self.GetRewardPanel)
  self.GetRewardPanelCellReward = self:GetChild("CellRewardBtn", self.GetRewardPanel)
  self.GetRewardPanelCellReward_Icon = self:GetChild("Icon", self.GetRewardPanelCellReward)
  self.GetRewardPanelCellReward_Count = self:GetChild("Count", self.GetRewardPanelCellReward)
  self.GetRewardPanelCellReward_Count:Show()
  self.Score = self:GetChild("Score", self.AdventurePanel)
  self.ScoreInfoFrame = self:GetChild("ScoreInfoFrame", self.AdventurePanel)
  self.CurScore = self:GetChild("CurScore", self.ScoreInfoFrame)
  self.TotalScore = self:GetChild("TotalScore", self.ScoreInfoFrame)
  self.ScoreProcessBar = self:GetChild("ProcessBar", self.AdventurePanel)
  self.ScoreProcessBarProcess = self:GetChild("Process", self.ScoreProcessBar)
  self.RecordTitle = self:GetChild("RecordTitle", self.AdventurePanel)
  self.MissionTime = self:GetChild("MissionTime", self.AdventurePanel)
  self.Tip = self:GetChild("Tips", self.AdventurePanel)
  self.SelectRewardFrame = self:GetChild("SelectRewardFrame", self.AdventurePanel)
  self.SelectRewardFrameBkg = self:GetChild("SelectRewardFrameBkg", self.AdventurePanel)
  self.SelectRewardFrameBkg:SetPoint("top", "AdventurePanelProgressReward4", "bottom", 0, 10)
  self.SelectRewardFrameArrow = self:GetChild("SelectRewardFrameArrow", self.AdventurePanel)
  self.SelectRewardFrameList = self:GetChild("SelectRewardFrameList", self.AdventurePanel)
  local length, value = 640, 0
  self.ProgressReward = {}
  for i = 1, 5 do
    self.ProgressReward[i] = {}
    self.ProgressReward[i].RewardBtn = self:GetChild("ProgressReward" .. i, self.AdventurePanel)
    self.ProgressReward[i].Score = self:GetChild("Score", self.ProgressReward[i].RewardBtn)
    self.ProgressReward[i].Icon = self:GetChild("Icon", self.ProgressReward[i].RewardBtn)
    value = math.ceil(i * 2 / 10 * length - 40)
    self.ProgressReward[i].RewardBtn:SetPoint("center", "AdventurePanelProcessBar", "left", value, 0)
  end
  local tabInfo = self.define.tabInfo
  self.tabGroup = {}
  for i = 1, 3 do
    local temp = {}
    temp.tabBtn = self:GetChild(tabInfo[i].UIName, self.AdventurePanel)
    temp.btnName = self:GetChild("Name", temp.tabBtn)
    temp.checked = self:GetChild("Checked", temp.tabBtn)
    temp.btnName:SetText(GetS(tabInfo[i].TabBtnStrId))
    temp.btnName:SetFontSize(20)
    temp.checked:Hide()
    temp.tabBtn:Show()
    temp.tabBtn:Enable(false)
    table.insert(self.tabGroup, temp)
  end
  self.RewardList = self:GetChild("RewardList", self.AdventurePanel)
  self.TaskList = self:GetChild("TaskList", self.AdventurePanel)
  self.RecordList = self:GetChild("RecordList", self.AdventurePanel)
end

function AdventurePanelView:Reset()
  self.RewardList:Hide()
  self.TaskList:Hide()
  self.RecordList:Hide()
  self.RecordTitle:Hide()
  self.MissionTime:Hide()
  self.Tip:Hide()
  self.ScoreInfoFrame:Hide()
  self.SelectRewardFrame:Hide()
end

function AdventurePanelView:UpdateMainUI(progress_config, dataInfo, curTabIndex)
  self:SetScoreInfoUI(dataInfo.score or 0, dataInfo.totalScore or 0)
  self:UpdateProgressUI(progress_config, dataInfo.progress, dataInfo.totalScore or 0)
  self:UpdateListView(curTabIndex)
end

function AdventurePanelView:UpdatePanelUI(index)
  self:Reset()
  self:SelectTabsByIndex(index)
  self:UpdateListView(index)
  if index == 1 then
    self.Tip:Show()
    self.RewardList:Show()
  elseif index == 2 then
    self.MissionTime:Show()
    self.TaskList:Show()
  elseif index == 3 then
    self.Tip:Show()
    self.RecordTitle:Show()
    self.RecordList:Show()
  end
end

function AdventurePanelView:SelectTabsByIndex(curTabIndex)
  for i = 1, #self.tabGroup do
    local tab = self.tabGroup[i].tabBtn
    local btnName = self.tabGroup[i].btnName
    local checked = self.tabGroup[i].checked
    if i == curTabIndex then
      checked:Show()
      tab:Enable(false)
    else
      checked:Hide()
      tab:Enable(true)
    end
  end
end

function AdventurePanelView:UpdateProgressUI(progress_config, progress, totalScore)
  local index = 0 < totalScore and 1 or 0
  for i = 1, #progress_config do
    if progress and progress[i] then
      self.ProgressReward[i].RewardBtn:Disable()
    else
      self.ProgressReward[i].RewardBtn:Enable()
    end
    local itemId = progress_config[i].itemId
    if itemId == nil and progress_config[i].option then
      if progress and progress[i] then
        itemId = progress[i]
      else
        itemId = progress_config[i].option[1].itemId
      end
    end
    self.ProgressReward[i].Score:SetText(progress_config[i].price)
    SetItemIcon(self.ProgressReward[i].Icon, itemId)
    if totalScore >= progress_config[i].price then
      index = i * 2
    elseif 1 < i and totalScore > progress_config[i - 1].price then
      index = i * 2 - 1
    end
  end
  local length = math.ceil(index / 10 * 628) - 40
  if length < 0 then
    length = 0
  end
  self.ScoreProcessBarProcess:ChangeTexUVWidth(length)
  self.ScoreProcessBarProcess:SetWidth(length)
end

function AdventurePanelView:UpdateGetRewardPanelUI(isShow, showType, dataInfo)
  if isShow then
    if not self.GetRewardPanel:IsShown() then
      self.GetRewardPanel:Show()
    end
  elseif self.GetRewardPanel:IsShown() then
    self.GetRewardPanel:Hide()
  end
  if showType then
    if showType == 1 then
      self.GetRewardPanelTitle:SetText(GetS(35873))
      self.GetRewardPanelList:Show()
      self.GetRewardPanelOKBtn:Show()
      self.GetRewardPanelOKBtn:SetClientID(1)
      self.GetRewardPanelTips:Hide()
      self.GetRewardPanelSureBtn:Hide()
      self.GetRewardPanelReSetBtn:Hide()
      self.GetRewardPanelCellReward:Hide()
    elseif showType == 2 then
      self.GetRewardPanelTitle:SetText(GetS(35874))
      self.GetRewardPanelList:Hide()
      self.GetRewardPanelOKBtn:Hide()
      self.GetRewardPanelTips:Show()
      self.GetRewardPanelSureBtn:Show()
      self.GetRewardPanelReSetBtn:Show()
      self.GetRewardPanelCellReward:Show()
      if dataInfo then
        SetItemIcon(self.GetRewardPanelCellReward_Icon, dataInfo.itemId)
        self.GetRewardPanelCellReward_Count:SetText(dataInfo.num)
        local itemDef = ItemDefCsv:get(dataInfo.itemId)
        if itemDef then
          local name = string.format("#cFA7A0F%sx%d#n", itemDef.Name, dataInfo.num)
          self.GetRewardPanelTips:SetText(GetS(35875, name))
        end
      end
    elseif showType == 3 then
      self.GetRewardPanelTitle:SetText(GetS(35874))
      self.GetRewardPanelList:Hide()
      self.GetRewardPanelSureBtn:Hide()
      self.GetRewardPanelReSetBtn:Hide()
      self.GetRewardPanelOKBtn:Show()
      self.GetRewardPanelTips:Show()
      self.GetRewardPanelCellReward:Show()
      self.GetRewardPanelOKBtn:SetClientID(3)
      if dataInfo then
        SetItemIcon(self.GetRewardPanelCellReward_Icon, dataInfo.itemId)
        self.GetRewardPanelCellReward_Count:SetText(dataInfo.num)
        local itemDef = ItemDefCsv:get(dataInfo.itemId)
        if itemDef then
          local price = string.format("#c0aaa1a%sx%d#n", GetS(35889), dataInfo.price)
          local name = string.format("#cFA7A0F%sx%d#n", itemDef.Name, dataInfo.num)
          self.GetRewardPanelTips:SetText(GetS(35887, price, name))
        end
      end
    end
  end
end

function AdventurePanelView:SetMissionTime(str)
  self.MissionTime:SetText(str)
end

function AdventurePanelView:SetScoreInfoUI(CurScore, TotalScore)
  if CurScore then
    self.Score:SetText(CurScore)
    self.CurScore:SetText(GetS(35858, CurScore))
  end
  if TotalScore then
    self.TotalScore:SetText(GetS(35859, TotalScore))
  end
end

function AdventurePanelView:GetScoreInfoFrame()
  return self.ScoreInfoFrame
end

function AdventurePanelView:GetSelectRewardFrame()
  return self.SelectRewardFrame
end

function AdventurePanelView:UpdateSelectRewardFrame(isShow, index)
  if isShow then
    self.SelectRewardFrame:Show()
    if index then
      local name = "AdventurePanelSelectRewardFrameBkg"
      local pointX = -125 + 125 * (index - 3)
      self.SelectRewardFrameArrow:SetPoint("bottom", name, "top", pointX, 3)
    end
  else
    self.SelectRewardFrame:Hide()
  end
end

function AdventurePanelView:SetProgressRewardIcon(index, itemId)
  if 2 < index and 0 < itemId then
    SetItemIcon(self.ProgressReward[index].Icon, itemId)
  end
end

function AdventurePanelView:UpdateListView(index)
  local listDef = self.define.ListDef[index]
  if index == 1 then
    self.RewardList:initData(listDef.list_width, listDef.list_height, listDef.cell_cols, listDef.cell_rows)
    self.RewardList:setCurOffsetY(0)
  elseif index == 2 then
    self.TaskList:initData(listDef.list_width, listDef.list_height, listDef.cell_cols, listDef.cell_rows)
    self.TaskList:setCurOffsetY(0)
  elseif index == 3 then
    self.RecordList:initData(listDef.list_width, listDef.list_height, listDef.cell_cols, listDef.cell_rows)
    self.RecordList:setCurOffsetY(0)
  elseif index == 4 then
    self.SelectRewardFrameList:initData(listDef.list_width, listDef.list_height, listDef.cell_cols, listDef.cell_rows)
    self.SelectRewardFrameList:setCurOffsetY(0)
  elseif index == 5 then
    self.GetRewardPanelList:initData(listDef.list_width, listDef.list_height, listDef.cell_cols, listDef.cell_rows)
    self.GetRewardPanelList:setCurOffsetY(0)
  end
end

function AdventurePanelRewardList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellAtIndex(tableView, idx)
end

function AdventurePanelRewardList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):numberOfCellsInTableView(tableView)
end

function AdventurePanelRewardList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellSizeForIndex(tableView, idx)
end

function AdventurePanelRewardList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellWillRecycle(tableView, cell)
end

function AdventurePanelView:RewardList_ResetCellItemData(cell, idx, dataInfo, CurScore)
  local staticInfo = comeback_config.bonus[idx]
  local num = 0
  if dataInfo and dataInfo[idx] then
    num = dataInfo[idx].num or 0
  end
  local itemIcon = self:GetChild("Icon", cell)
  SetItemIcon(itemIcon, staticInfo.itemId)
  local RewardCount = self:GetChild("RewardCount", cell)
  local text = string.format("#c0aaa1a%d#n/%d", num, staticInfo.limit)
  RewardCount:SetText(GetS(35868, text))
  local ShowDetail = self:GetChild("ShowDetail", cell)
  ShowDetail:SetClientID(idx)
  local ExchangeBtn = self:GetChild("ExchangeBtn", cell)
  local priceIcon = self:GetChild("PriceIcon", ExchangeBtn)
  ExchangeBtn:SetClientID(idx)
  if num >= staticInfo.limit or CurScore < staticInfo.price then
    ExchangeBtn:Disable(true)
    priceIcon:SetGray(true)
  else
    ExchangeBtn:Enable()
    priceIcon:SetGray(false)
  end
  local price = self:GetChild("Price", ExchangeBtn)
  price:SetText(staticInfo.price)
end

function AdventurePanelTaskList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellAtIndex(tableView, idx)
end

function AdventurePanelTaskList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):numberOfCellsInTableView(tableView)
end

function AdventurePanelTaskList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellSizeForIndex(tableView, idx)
end

function AdventurePanelTaskList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellWillRecycle(tableView, cell)
end

function AdventurePanelView:TaskList_ResetCellItemData(cell, index, dataInfo, missionIndex)
  if missionIndex == nil or missionIndex[index] == nil then
    return
  end
  local lang = get_game_lang()
  local idx = missionIndex[index]
  local staticInfo = comeback_config.mission[idx]
  local taskType = staticInfo.step_type
  local task = dataInfo[idx]
  local taskName = lang == 0 and staticInfo.name or staticInfo["name_" .. lang]
  taskName = taskName or staticInfo.name_x
  local tempName = taskName
  if taskType and task.idx then
    staticInfo = staticInfo[task.idx]
    if staticInfo and staticInfo.target then
      local str = string.gsub(taskName, "_", staticInfo.target)
      if taskType == 1 then
        taskName = string.format("%s#c0aaa1a(%d#n/%d)", str, task.value or 0, staticInfo.target)
        tempName = string.format("%s(%d/%d)", str, task.value or 0, staticInfo.target)
      elseif taskType == 2 then
        taskName = str
        tempName = str
      end
    end
  elseif staticInfo[1] then
    staticInfo = staticInfo[1]
    if staticInfo.target then
      taskName = string.gsub(taskName, "_", staticInfo.target)
      tempName = taskName
    end
  end
  local TaskName = self:GetChild("TaskName", cell)
  local width = TaskName:GetTextExtentWidth(tempName)
  local heigh = math.ceil(width / 300)
  TaskName:SetHeight(heigh * 24)
  TaskName:SetText(taskName, 61, 69, 70)
  local RewardValue = self:GetChild("RewardValue", cell)
  local text = string.format("#c0aaa1a%d#n", staticInfo.score or 0)
  RewardValue:SetText(GetS(35866, text))
  local TaskBtn = self:GetChild("TaskBtn", cell)
  TaskBtn:SetClientID(idx)
  if task.status == 1 then
    TaskBtn:Enable()
  else
    TaskBtn:Disable()
  end
  local Text = self:GetChild("Text", TaskBtn)
  Text:SetText(task.status == 2 and GetS(3029) or GetS(492))
end

function AdventurePanelRecordList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellAtIndex(tableView, idx)
end

function AdventurePanelRecordList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):numberOfCellsInTableView(tableView)
end

function AdventurePanelRecordList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellSizeForIndex(tableView, idx)
end

function AdventurePanelRecordList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellWillRecycle(tableView, cell)
end

function AdventurePanelView:RecordList_ResetCellItemData(cell, idx, dataInfo)
  if dataInfo and dataInfo[idx] then
    local itemIcon = self:GetChild("Icon", cell)
    SetItemIcon(itemIcon, dataInfo[idx].itemId)
    local UsedScore = self:GetChild("UsedScore", cell)
    UsedScore:SetText(dataInfo[idx].price)
    local ExchangeCount = self:GetChild("ExchangeCount", cell)
    ExchangeCount:SetText(dataInfo[idx].num)
    local ExchangeTime = self:GetChild("ExchangeTime", cell)
    ExchangeTime:SetText(os.date("%Y-%m-%d %H:%M:%S", dataInfo[idx].time))
  end
end

function GetRewardPanelList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellAtIndex_Reward(tableView, idx)
end

function GetRewardPanelList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):numberOfCellsInTableView_Reward(tableView)
end

function GetRewardPanelList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellSizeForIndex_Reward(tableView, idx)
end

function GetRewardPanelList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellWillRecycle(tableView, cell)
end

function AdventurePanelView:ScoreReward_ResetCellItemData(cell, idx, dataInfo)
  if dataInfo and dataInfo[idx] then
    local itemIcon = self:GetChild("Icon", cell)
    SetItemIcon(itemIcon, dataInfo[idx].itemId)
    local Count = self:GetChild("Count", cell)
    if Count then
      Count:SetText(dataInfo[idx].num)
      cell.rewardNum = dataInfo[idx].num
      cell:SetClientID(dataInfo[idx].itemId)
    end
    local PushedBG = self:GetChild("PushedBG", cell)
    if PushedBG then
      PushedBG:Hide()
    end
  end
end

function AdventurePanelView:ResetCellUI(curCellIndex, lastCellIndex)
  if lastCellIndex and 0 < lastCellIndex then
    local lastcell = self.GetRewardPanelList:cellAtIndex(lastCellIndex - 1)
    if lastcell then
      self:GetChild("PushedBG", lastcell):Hide()
    end
  end
  if curCellIndex and 0 < curCellIndex then
    local curcell = self.GetRewardPanelList:cellAtIndex(curCellIndex - 1)
    if curcell then
      self:GetChild("PushedBG", curcell):Show()
    end
  end
end

function AdventurePanelSelectRewardFrameList_tableCellAtIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellAtIndex_Reward(tableView, idx)
end

function AdventurePanelSelectRewardFrameList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):numberOfCellsInTableView_Reward(tableView)
end

function AdventurePanelSelectRewardFrameList_tableCellSizeForIndex(tableView, idx)
  return GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellSizeForIndex_Reward(tableView, idx)
end

function AdventurePanelSelectRewardFrameList_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("AdventurePanel"):tableCellWillRecycle(tableView, cell)
end
