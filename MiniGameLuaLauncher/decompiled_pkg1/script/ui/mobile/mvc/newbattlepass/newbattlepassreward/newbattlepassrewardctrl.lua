local NewBattlePassRewardCtrl = Class("NewBattlePassRewardCtrl", ClassList.UIBaseCtrl)

function NewBattlePassRewardCtrl:Create(param)
  return ClassList.NewBattlePassRewardCtrl.new(param)
end

function NewBattlePassRewardCtrl:Init(param)
  self.define.ListViewDefine = {
    cellWidth = 115,
    cellHeight = 250,
    width = 1100,
    height = 250,
    row = 1,
    column = 1,
    template = "NewBattlePass_ProgressItemTemplate",
    listName = "NewBattlePassRewardList"
  }
  self.define.ProgressDefine = {
    lightColor = {
      r = 84,
      g = 201,
      b = 255
    },
    darkColor = {
      r = 39,
      g = 89,
      b = 158
    },
    quality = {
      [1] = {
        width = 90,
        height = 84,
        icon = "green"
      },
      [2] = {
        width = 111,
        height = 97,
        icon = "bule"
      },
      [3] = {
        width = 90,
        height = 84,
        icon = "purple"
      },
      [4] = {
        width = 111,
        height = 97,
        icon = "golden"
      }
    }
  }
end

function NewBattlePassRewardCtrl:Start()
end

function NewBattlePassRewardCtrl:Refresh()
  self.model:Refresh()
  GetInst("NewBattlePassService"):GetBPPlayerSeasonRewardInfo()
end

function NewBattlePassRewardCtrl:Reset()
end

function NewBattlePassRewardCtrl:InitRewardListView()
  local def = self.define.ListViewDefine
  local listView = self.view:GetRewardListView()
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  local curLevel = BPDataMgr:GetBPPlayerCurLevel()
  local totalLevel = BPDataMgr:GetBPPlayerMaxLevel()
  local count = BPDataMgr:GetCurSeasonFirstRewardCount()
  local rewardData = BPDataMgr:GetBPConfRewardBySeasonId()
  local lastRewardInfo = self.model:GetSelectRewardInfo()
  if lastRewardInfo and lastRewardInfo.cell then
    local quality = 1
    if rewardData and rewardData[lastRewardInfo.level] then
      quality = rewardData[lastRewardInfo.level].Quality
    end
    self.view:UpdateCellSelectStatus(lastRewardInfo.cell, true, quality)
    self.model:SetSelectRewardInfo(0, 0, nil)
  end
  listView:setCurOffsetX(0)
  listView:initData(def.width, def.height, def.row, totalLevel)
  if rewardData then
    for level = 1, totalLevel do
      if not rewardData[level] and level > #rewardData then
        level = #rewardData
      end
      local standby3 = rewardData[level].IsPay == 1 and 0 or 1
      local LevelReward = rewardData[level].LevelReward
      if LevelReward and LevelReward.ItemId then
        standReportEvent(55, "NEW_BP_REWARD", "TopLevleReward", "view", {
          standby1 = LevelReward.ItemId,
          standby2 = level,
          standby3 = 1
        })
      end
      local AddedReward = rewardData[level].AddedReward
      if AddedReward and AddedReward[1] and AddedReward[1].ItemId then
        standReportEvent(55, "NEW_BP_REWARD", "BottomLevleReward", "view", {
          standby1 = AddedReward[1].ItemId,
          standby2 = level,
          standby3 = standby3
        })
      end
      if AddedReward and AddedReward[2] and AddedReward[2].ItemId then
        standReportEvent(55, "NEW_BP_REWARD", "BottomLevleReward", "view", {
          standby1 = AddedReward[2].ItemId,
          standby2 = level,
          standby3 = standby3
        })
      end
    end
  end
  self.view:UpdateGetAllRewardBtnState()
  local lastRewardInfo = self.model:GetSelectRewardInfo()
  if not lastRewardInfo or not lastRewardInfo.cell then
    local id = 1
    local level = curLevel + 1
    local cellChild = self.view:GetRewardCellByLevel(level, 1)
    if cellChild and not cellChild:IsShown() then
      cellChild = self.view:GetRewardCellByLevel(level, 2)
    end
    if cellChild and cellChild:IsShown() then
      self.view:UpdateRewardListPosition(level, totalLevel, count)
      local rewardData = BPDataMgr:GetBPConfRewardBySeasonId()
      if rewardData and rewardData[level] then
        local quality = rewardData[level].Quality
        self.model:SetSelectRewardInfo(level, id, cellChild)
        self.view:UpdateCellSelectStatus(cellChild, false, quality)
        NewBattlePass_ShowRewardInfo(4, rewardData[level], id)
      end
    end
  end
end

function NewBattlePassRewardList_tableCellAtIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("NewBattlePassReward")
  local def = ctrl.define.ListViewDefine
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  local count = BPDataMgr:GetCurSeasonFirstRewardCount()
  local templateName = def.template
  if index == 0 then
    templateName = templateName .. count
  else
    templateName = templateName .. "1"
  end
  local cell, uiidx = tableView:dequeueCell(0, templateName)
  if not cell then
    local itemName = table.concat({
      def.listName,
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, def.listName)
  end
  cell:Show()
  local level = index + 1
  local curLevel = BPDataMgr:GetBPPlayerCurLevel()
  local rewardData = BPDataMgr:GetBPConfRewardBySeasonId()
  if not rewardData then
    return
  end
  if not rewardData[level] and level > #rewardData then
    level = #rewardData
  end
  ctrl.view:ResetCellData(cell, rewardData[level], level, curLevel, count, true)
  ctrl.view:AddRewardCellToList(level, cell)
  local lastRewardInfo = ctrl.model:GetSelectRewardInfo()
  if not lastRewardInfo or not lastRewardInfo.cell then
    local id = 0
    if level == 1 and curLevel <= 5 then
      id = 1
    else
      id = BPDataMgr:GetBPPlayerRewardIdByLevel(level)
    end
    if id and 0 < id then
      local cellChild = ctrl.view:GetRewardCellByLevel(level, 1)
      if cellChild and not cellChild:IsShown() then
        cellChild = ctrl.view:GetRewardCellByLevel(level, 2)
      end
      if cellChild and cellChild:IsShown() then
        local totalLevel = BPDataMgr:GetBPPlayerMaxLevel()
        ctrl.view:UpdateRewardListPosition(level, totalLevel, count)
        local rewardData = BPDataMgr:GetBPConfRewardBySeasonId()
        if rewardData and rewardData[level] then
          local quality = rewardData[level].Quality
          ctrl.model:SetSelectRewardInfo(level, id, cellChild)
          ctrl.view:UpdateCellSelectStatus(cellChild, false, quality)
          NewBattlePass_ShowRewardInfo(4, rewardData[level], id)
        end
      end
    end
  end
  return cell
end

function NewBattlePassRewardList_numberOfCellsInTableView(tableView)
  return GetInst("NewBattlePassDataManager"):GetBPPlayerMaxLevel()
end

function NewBattlePassRewardList_tableCellSizeForIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("NewBattlePassReward")
  local def = ctrl.define.ListViewDefine
  local count = GetInst("NewBattlePassDataManager"):GetCurSeasonFirstRewardCount()
  local width = index == 0 and def.cellWidth * count or def.cellWidth
  local posX = 1 <= index and def.cellWidth * count + def.cellWidth * (index - 1) or 0
  return posX, 0, width, def.cellHeight
end

function NewBattlePassRewardList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function NewBattlePassRewardCtrl:RewardBtn_OnClick()
  local str = this:GetClientString() or ""
  local str = split(str, "_") or {}
  local level, id = str[1], str[2]
  if level and id and tonumber(level) and tonumber(id) then
    level, id = tonumber(level), tonumber(id)
    local BPDataMgr = GetInst("NewBattlePassDataManager")
    local curLevel = BPDataMgr:GetBPPlayerCurLevel()
    local totalLevel = BPDataMgr:GetBPPlayerMaxLevel()
    local count = BPDataMgr:GetCurSeasonFirstRewardCount()
    if 0 < id then
      local rewardData = BPDataMgr:GetBPConfRewardBySeasonId()
      self.view:UpdateRewardListPosition(level, totalLevel, count)
      local lastRewardInfo = self.model:GetSelectRewardInfo()
      if lastRewardInfo and lastRewardInfo.cell then
        local quality = 1
        if rewardData and rewardData[lastRewardInfo.level] then
          quality = rewardData[lastRewardInfo.level].Quality
        end
        self.view:UpdateCellSelectStatus(lastRewardInfo.cell, true, quality)
      end
      self.model:SetSelectRewardInfo(level, id, this)
      if rewardData and rewardData[level] then
        local quality = rewardData[level].Quality
        self.view:UpdateCellSelectStatus(this, false, quality)
        NewBattlePass_ShowRewardInfo(4, rewardData[level], id)
      end
      if rewardData[level].AddedReward and rewardData[level].AddedReward[id] then
        local reward = rewardData[level].AddedReward[id]
        standReportEvent(55, "NEW_BP_REWARD", "BottomLevleReward", "click", {
          standby1 = reward.ItemId,
          standby2 = curLevel,
          standby3 = level,
          standby4 = state and 1 or 0
        })
        local state = GetInst("NewBattlePassDataManager"):GetBPPlayerRewardStateByLevel(level, id)
        if state == 1 then
          self.model:SetReceiveRewardInfo(level, id, this, reward)
          GetInst("NewBattlePassService"):GetBPPlayerReward(level, 2, id, reward)
        end
      end
    else
      local rewardData = BPDataMgr:GetBPConfRewardBySeasonId()
      if rewardData and rewardData[level] and rewardData[level].LevelReward then
        local reward = rewardData[level].LevelReward
        local state = GetInst("NewBattlePassDataManager"):GetBPPlayerRewardStateByLevel(level, 0)
        standReportEvent(55, "NEW_BP_REWARD", "TopLevleReward", "click", {
          standby1 = reward.ItemId,
          standby2 = curLevel,
          standby3 = level,
          standby4 = state and 1 or 0
        })
        if state == 1 then
          self.model:SetReceiveRewardInfo(level, 0, this, reward)
          GetInst("NewBattlePassService"):GetBPPlayerReward(level, 1, 1, reward)
        end
      end
    end
  end
end

function NewBattlePassRewardCtrl:ReceivedSuccessCallBack()
  local exchangeData = self.model:GetReceiveRewardInfo()
  if exchangeData and exchangeData.cell then
    local level = exchangeData.level
    local BPDataMgr = GetInst("NewBattlePassDataManager")
    local curLevel = BPDataMgr:GetBPPlayerCurLevel()
    local count = BPDataMgr:GetCurSeasonFirstRewardCount()
    local rewardData = BPDataMgr:GetBPConfRewardBySeasonId()
    if rewardData and rewardData[level] then
      local selectUI = exchangeData.cell:GetParentFrame()
      self.view:ResetCellData(selectUI, rewardData[level], level, curLevel, count)
      local lastRewardInfo = self.model:GetSelectRewardInfo()
      if lastRewardInfo and lastRewardInfo.cell then
        local quality = 1
        if rewardData and rewardData[lastRewardInfo.level] then
          quality = rewardData[lastRewardInfo.level].Quality
        end
        self.view:UpdateCellSelectStatus(lastRewardInfo.cell, false, quality)
      end
    end
    local itemId = exchangeData.itemId
    local itemNum = exchangeData.itemNum
    local data = GetInst("NewBattlePassDataManager"):GetBPPlayerAllRewardData()
    data.LevelReward = {
      {ItemId = itemId, ItemNum = itemNum}
    }
    if #data.LevelReward == 0 and #data.AddedReward == 0 then
      return
    end
    GetInst("UIManager"):Open("NewBPAward", data)
  end
  self.view:UpdateGetAllRewardBtnState()
end

function NewBattlePassRewardCtrl:ReceivedAllSuccessCallBack()
  standReportEvent(55, "NEW_BP_REWARD", "AllReceive", "click")
  self.view:UpdateGetAllRewardBtnState()
  local data = GetInst("NewBattlePassDataManager"):GetBPPlayerAllRewardData()
  if #data.LevelReward == 0 and #data.AddedReward == 0 then
    return
  end
  GetInst("UIManager"):Open("NewBPAward", data)
end

function NewBattlePassRewardCtrl:BuyBPCardSuccessCallBack()
  local lastRewardInfo = self.model:GetSelectRewardInfo()
  if lastRewardInfo and lastRewardInfo.level > 0 then
    local level, id = lastRewardInfo.level, lastRewardInfo.id
    local lockList = {}
    local maxLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerMaxLevel()
    for i = 1, maxLevel do
      local rewardCell
      rewardCell = self.view:GetRewardCellByLevel(i, 1)
      if rewardCell and rewardCell:IsShown() then
        local parent = rewardCell:GetName()
        local lock = getglobal(parent .. "Lock")
        if lock and lock:IsShown() then
          table.insert(lockList, lock)
        end
      end
      rewardCell = self.view:GetRewardCellByLevel(i, 2)
      if rewardCell and rewardCell:IsShown() then
        local parent = rewardCell:GetName()
        local lock = getglobal(parent .. "Lock")
        if lock and lock:IsShown() then
          table.insert(lockList, lock)
        end
      end
      if i == 1 then
        rewardCell = self.view:GetRewardCellByLevel(i, 3)
        if rewardCell and rewardCell:IsShown() then
          local parent = rewardCell:GetName()
          local lock = getglobal(parent .. "Lock")
          if lock and lock:IsShown() then
            table.insert(lockList, lock)
          end
        end
      end
    end
    local BPDataMgr = GetInst("NewBattlePassDataManager")
    local totalLevel = BPDataMgr:GetBPPlayerMaxLevel()
    local count = BPDataMgr:GetCurSeasonFirstRewardCount()
    self.view:UpdateRewardListPosition(level, totalLevel, count)
    threadpool:work(function()
      local angle = 20
      local index = 1
      while true do
        angle = angle - 2
        if angle <= 0 then
          break
        end
        index = index + 1
        for i = 1, #lockList do
          lockList[i]:SetAngle(index % 2 == 1 and -1 * angle or angle)
        end
        threadpool:wait(0.05)
      end
      for i = 1, #lockList do
        lockList[i]:SetTexUV("icon_lock_small_k")
      end
      local width, heigh = 27, 29
      local value = 0
      while true do
        for i = 1, #lockList do
          lockList[i]:SetColor(255, 255, 255, 255 * (1 - value))
          lockList[i]:SetSize(width * (1 + value), heigh * (1 + value))
        end
        threadpool:wait(0.01)
        value = value + 0.1
        if 1 < value then
          break
        end
      end
      GetInst("NewBattlePassService"):GetBPPlayerSeasonRewardInfo()
    end)
  end
end
