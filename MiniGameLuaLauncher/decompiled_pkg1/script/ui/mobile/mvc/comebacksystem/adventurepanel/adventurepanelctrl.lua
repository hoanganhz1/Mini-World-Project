local AdventurePanelCtrl = Class("AdventurePanelCtrl", ClassList.UIBaseCtrl)

function AdventurePanelCtrl:Create(param)
  return ClassList.AdventurePanelCtrl.new(param)
end

function AdventurePanelCtrl:Init(param)
  self.define.tabInfo = {
    [1] = {
      TabBtnStrId = 35860,
      UIName = "RewardPanelBtn"
    },
    [2] = {
      TabBtnStrId = 35861,
      UIName = "TaskPanelBtn"
    },
    [3] = {
      TabBtnStrId = 35862,
      UIName = "RecordPanelBtn"
    }
  }
  self.define.ListDef = {
    [1] = {
      list_width = 752,
      list_height = 340,
      cell_rows = 4,
      cell_cols = 3,
      cell_width = 94,
      cell_height = 155,
      cell_tmpl = "RewardPanel_cellTemplate",
      view_name = "AdventurePanelRewardList"
    },
    [2] = {
      list_width = 752,
      list_height = 340,
      cell_rows = 1,
      cell_cols = 5,
      cell_width = 720,
      cell_height = 88,
      cell_tmpl = "TaskPanel_cellTemplate",
      view_name = "AdventurePanelTaskList"
    },
    [3] = {
      list_width = 752,
      list_height = 290,
      cell_rows = 1,
      cell_cols = 5,
      cell_width = 752,
      cell_height = 70,
      cell_tmpl = "RecordPanel_cellTemplate",
      view_name = "AdventurePanelRecordList"
    },
    [4] = {
      list_width = 300,
      list_height = 310,
      cell_rows = 4,
      cell_cols = 5,
      cell_width = 68,
      cell_height = 68,
      cell_tmpl = "ProgressReward_cellTemplate1",
      view_name = "AdventurePanelSelectRewardFrameList"
    },
    [5] = {
      list_width = 540,
      list_height = 222,
      cell_rows = 5,
      cell_cols = 3,
      cell_width = 96,
      cell_height = 96,
      cell_tmpl = "ProgressReward_cellTemplate2",
      view_name = "GetRewardPanelList"
    }
  }
  local platform = GetClientInfo():getPlatform()
  local ver = GetClientInfo():GetClientVersionStr()
  local apiid = GetClientInfo():GetAppId()
  local country = get_game_country() or "nil"
  self.define.param = string.format("p=%s&a=%s&v=%s&c=%s", platform, apiid, ver, country)
end

function AdventurePanelCtrl:Refresh()
  self.model:SetCurTabIndex(1)
  self.view:UpdatePanelUI(1)
end

function AdventurePanelCtrl:AdventurePanel_OnShow()
  local status = GetInst("ComeBackSysConfig"):GetCfgByKey("adventurepanel_refresh")
  if status == nil or status == true then
    self:UpdateAdventurePanel()
  end
  self:RefreshRewardIconTimerCtrl()
end

function AdventurePanelCtrl:AdventurePanel_OnHide()
  self:StopRefreshRewardIconTimer()
end

function AdventurePanelCtrl:UpdateAdventurePanel()
  local function back_main_callback(ret)
    if ret and ret.ret == 0 then
      local msg = ret.msg
      
      self:StopMissionTimer()
      GetInst("ComeBackSysConfig"):InitComeBackShowDays(msg.showTime or 0)
      GetInst("ComeBackSysConfig"):InitComeBackStatus(msg.status or 0)
      GetInst("ComeBackSysConfig"):SetAdventurePanelRefreshState(false)
      local selfctrl = GetInst("UIManager"):GetCtrl("AdventurePanel")
      selfctrl.model:SetScoreInfo(msg.score or 0, msg.totalScore or 0)
      selfctrl.model:SetProgressInfo(msg.progress or {})
      selfctrl.model:SetBonusInfo(msg.bonus or {})
      selfctrl.model:SetMissionInfo(msg.mission or {})
      selfctrl.model:SetComeBackMissionTime(msg.missionTime or 0)
      local curTabIndex = selfctrl.model:GetCurTabIndex()
      if curTabIndex < 3 then
        if curTabIndex == 2 then
          self:MissionTimerCtrl()
        end
        local progress_config = selfctrl.model:GetStaticProgressInfo()
        selfctrl.view:UpdateMainUI(progress_config, msg, curTabIndex)
      end
    end
  end
  
  local s1 = http_getS1()
  local cf_url = string.format("%sminiw/mission?act=back_main&%s", g_http_root, s1)
  ns_http.func.rpc(cf_url, back_main_callback, nil, nil, true)
end

function AdventurePanelCtrl:RecordPanel_OnShow()
  local status = GetInst("ComeBackSysConfig"):GetCfgByKey("recordpanel_refresh")
  if status == nil or status == true then
    self:UpdateRecordPanel()
  end
end

function AdventurePanelCtrl:UpdateRecordPanel()
  local function back_record_callback(ret)
    if ret and ret.ret == 0 then
      local selfctrl = GetInst("UIManager"):GetCtrl("AdventurePanel")
      
      selfctrl.model:SetExchangeRecord(ret.msg)
      selfctrl.view:UpdateListView(3)
      GetInst("ComeBackSysConfig"):SetRecordPanelRefreshState(false)
    end
  end
  
  local s1 = http_getS1()
  local cf_url = string.format("%sminiw/mission?act=back_record&%s", g_http_root, s1)
  ns_http.func.rpc(cf_url, back_record_callback, nil, nil, true)
end

function AdventurePanelCtrl:ReqExchangeItem()
  local index = self.model:GetExchangeIndex(index)
  
  local function back_getbonus_callback(ret)
    if ret and ret.ret == 0 then
      GetInst("ComeBackSysConfig"):SetRecordPanelRefreshState(true)
      local selfctrl = GetInst("UIManager"):GetCtrl("AdventurePanel")
      local StaticBonusInfo = selfctrl.model:GetStaticBonusInfo()
      StaticBonusInfo = StaticBonusInfo[index]
      local CurScore = selfctrl.model:GetCurScore()
      CurScore = CurScore - StaticBonusInfo.price
      selfctrl.model:SetScoreInfo(CurScore)
      selfctrl.view:SetScoreInfoUI(CurScore)
      local info = selfctrl.model:GetBonusInfo()
      if info == nil then
        info = {
          [index] = {num = 0}
        }
      end
      if info[index] == nil then
        info[index] = {num = 0}
      end
      info[index].num = info[index].num + 1
      selfctrl.model:SetBonusInfo(info)
      local itemList = {
        {
          id = StaticBonusInfo.itemId,
          num = StaticBonusInfo.num
        }
      }
      SetGameRewardFrameInfo(GetS(3403), itemList, "")
      local cell = self.model:GetExchangeCell()
      if cell and 0 < index then
        selfctrl.view:RewardList_ResetCellItemData(cell, index, info, CurScore)
      end
    end
  end
  
  local s1 = http_getS1()
  local cf_url = string.format("%sminiw/mission?act=back_get_bonus&id=%d&%s&%s", g_http_root, index, s1, self.define.param)
  ns_http.func.rpc(cf_url, back_getbonus_callback, nil, nil, true)
end

function AdventurePanelCtrl:ScoreInfoBtn_OnClick()
  local ScoreInfoFrame = self.view:GetScoreInfoFrame()
  if ScoreInfoFrame:IsShown() then
    ScoreInfoFrame:Hide()
  else
    ScoreInfoFrame:Show()
  end
end

function AdventurePanelCtrl:TabBtn_OnClick()
  local index = this:GetClientID()
  self.model:SetCurTabIndex(index)
  self.view:UpdatePanelUI(index)
  if index == 2 and self.model:GetMissionTimerId() == 0 then
    self:MissionTimerCtrl()
  end
end

function AdventurePanelCtrl:ExchangeBtn_OnClick()
  local index = this:GetClientID()
  local BonusInfo = self.model:GetBonusInfo()
  local StaticBonusInfo = self.model:GetStaticBonusInfo()
  local CurScore = self.model:GetCurScore()
  local cell = this:GetParentFrame()
  local isCan = false
  if StaticBonusInfo and StaticBonusInfo[index] then
    StaticBonusInfo = StaticBonusInfo[index]
    if CurScore >= StaticBonusInfo.price then
      if BonusInfo and BonusInfo[index] then
        if BonusInfo[index].num < StaticBonusInfo.limit then
          isCan = true
        end
      else
        isCan = true
      end
    end
  end
  if not isCan then
    if cell and 0 < index then
      self.view:RewardList_ResetCellItemData(cell, index, BonusInfo, CurScore)
    end
    ShowGameTips(GetS(35884))
    return
  end
  local dataInfo = {
    itemId = StaticBonusInfo.itemId,
    num = StaticBonusInfo.num,
    price = StaticBonusInfo.price
  }
  self.view:UpdateGetRewardPanelUI(true, 3, dataInfo)
  self.model:SetExchangeIndex(index)
  self.model:SetExchangeCell(cell)
end

function AdventurePanelCtrl:RewardBtn_OnClick()
  local index = this:GetClientID()
  local MissionInfo = self.model:GetMissionInfo()
  local StaticMissionInfo = self.model:GetStaticMissionInfo()
  local cell = this:GetParentFrame()
  local idx = 0
  local isCan = false
  local score = 0
  if StaticMissionInfo and StaticMissionInfo[index] then
    StaticMissionInfo = StaticMissionInfo[index]
    score = StaticMissionInfo.score or 0
    if StaticMissionInfo.step_type then
      if MissionInfo and MissionInfo[index] then
        idx = MissionInfo[index].idx or 1
        score = StaticMissionInfo[idx].score or 0
        if MissionInfo[index].value >= StaticMissionInfo[idx].target and MissionInfo[index].status == 1 then
          isCan = true
        end
      end
    else
      if StaticMissionInfo[1] and StaticMissionInfo[1].score then
        score = StaticMissionInfo[1].score or 0
      end
      if MissionInfo and MissionInfo[index] and MissionInfo[index].status == 1 then
        isCan = true
      end
    end
  end
  if not isCan then
    if cell and 0 < index then
      self.view:TaskList_ResetCellItemData(cell, index, MissionInfo)
    end
    return
  end
  
  local function back_finish_callback(ret)
    if ret and ret.ret == 0 then
      local selfctrl = GetInst("UIManager"):GetCtrl("AdventurePanel")
      selfctrl:UpdateAdventurePanel()
      ShowGameTips(GetS(35886, score))
    end
  end
  
  local s1 = http_getS1()
  local cf_url = string.format("%sminiw/mission?act=back_finish&id=%d&%s", g_http_root, index, s1)
  if 0 < idx then
    cf_url = string.format("%s&idx=%d&%s", cf_url, idx, self.define.param)
  else
    cf_url = string.format("%s&%s", cf_url, self.define.param)
  end
  ns_http.func.rpc(cf_url, back_finish_callback, nil, nil, true)
end

function AdventurePanelCtrl:OnMouseEnter_PCShowReward()
  local index = this:GetClientID()
  local curselcet = self.model:GetViewRewordIndex()
  if index <= 2 then
    local progress = self.model:GetStaticProgressInfoByIndex(index)
    local itemId = progress.itemId
    SetMTipsInfo(-1, this:GetName(), true, itemId)
  elseif 2 < index and curselcet ~= index and self.model:GetCurRewardStatus(index) then
    self.model:SetViewRewordIndex(index)
    self.model:SetShowRewordList(4)
    self.view:UpdateSelectRewardFrame(true, index)
    self.view:UpdateListView(4)
  end
end

function AdventurePanelCtrl:OnMouseLeave_PCShowReward()
  local index = this:GetClientID()
  if index <= 2 then
    HideMTipsInfo()
  end
end

function AdventurePanelCtrl:OnMouseClick_PCShowReward()
  self.model:SetViewRewordIndex(0)
  self.view:UpdateSelectRewardFrame(false)
end

function AdventurePanelCtrl:ShowRewardPC_OnClick()
  local index = this:GetClientID()
  if self.model:GetCurRewardStatus(index) then
    return
  end
  self.model:SetViewRewordIndex(index)
  self:GetRewordList(index)
end

function AdventurePanelCtrl:ShowRewardMobile_OnClick()
  local index = this:GetClientID()
  if self.model:GetCurRewardStatus(index) and 2 < index then
    if index <= 2 then
      local progress = self.model:GetStaticProgressInfoByIndex(index)
      local itemId = progress.itemId
      SetMTipsInfo(-1, this:GetName(), true, itemId)
    elseif not self.view:GetSelectRewardFrame():IsShown() then
      self.model:SetViewRewordIndex(index)
      self.model:SetShowRewordList(4)
      self.view:UpdateSelectRewardFrame(true, index)
      self.view:UpdateListView(4)
    else
      self.model:SetViewRewordIndex(0)
      self.view:UpdateSelectRewardFrame(false)
    end
  else
    self.model:SetViewRewordIndex(index)
    self:GetRewordList(index)
  end
end

function AdventurePanelCtrl:OnMouseEnter_PCCheckReward()
  local index = self.model:GetViewRewordIndex()
  local progress = self.model:GetStaticProgressInfoByIndex(index)
  if progress then
    local option = progress.option
    local idx = this:GetClientID() + 1
    if option and option[idx] and option[idx].itemId then
      SetMTipsInfo(-1, this:GetName(), true, option[idx].itemId)
    end
  end
end

function AdventurePanelCtrl:OnMouseLeave_HideTipsInfo()
  HideMTipsInfo()
end

function AdventurePanelCtrl:OnMouseEnter_PCShowExchangeItem()
  local index = this:GetClientID()
  local StaticBonusInfo = self.model:GetStaticBonusInfo()
  if StaticBonusInfo and StaticBonusInfo[index] then
    local itemId = StaticBonusInfo[index].itemId
    if itemId then
      SetMTipsInfo(-1, this:GetName(), true, itemId)
    end
  end
end

function AdventurePanelCtrl:GetRewordList(index)
  if index < 3 then
    self:GetProgressReward(index)
  else
    self.view:UpdateGetRewardPanelUI(true, 1)
    self.model:SetShowRewordList(5)
    self.view:UpdateListView(5)
  end
end

function AdventurePanelCtrl:GetProgressReward(index)
  local progress = self.model:GetStaticProgressInfoByIndex(index)
  local itemId, num = progress.itemId, progress.num
  local cellIndex = self.model:GetSelectRewordCellIndex()
  if progress.option and progress.option[cellIndex] then
    itemId = progress.option[cellIndex].itemId
    num = progress.option[cellIndex].num
  end
  
  local function back_getprogress_callback(ret)
    if ret and ret.ret == 0 then
      local name = "AdventurePanelProgressReward"
      local cell = getglobal(name .. index)
      if cell and 0 < index then
        cell:Disable()
        getglobal(name .. index .. "Icon"):SetGray(true)
        if itemId and 0 < itemId then
          local itemList = {
            {id = itemId, num = num}
          }
          SetGameRewardFrameInfo(GetS(3403), itemList, "")
        end
        local info = self.model:GetProgressInfo()
        if info == nil then
          info = {}
        end
        info[index] = itemId
        self.model:SetProgressInfo(info)
        self.view:SetProgressRewardIcon(index, itemId)
      end
    else
      ShowGameTips(GetS(35885))
    end
  end
  
  local s1 = http_getS1()
  local cf_url = string.format("%sminiw/mission?act=back_get_progress&id=%d&%s", g_http_root, index, s1)
  if itemId and 0 < itemId then
    cf_url = string.format("%s&itemId=%d&%s", cf_url, itemId, self.define.param)
  else
    cf_url = string.format("%s&%s", cf_url, self.define.param)
  end
  ns_http.func.rpc(cf_url, back_getprogress_callback, nil, nil, true)
end

function AdventurePanelCtrl:CloseBtn_OnClick()
  self.view:UpdateGetRewardPanelUI(false)
  self.model:SetViewRewordIndex(0)
  self.model:SetSelectRewordCellIndex(0)
end

function AdventurePanelCtrl:GetRewardBtn_OnClick()
  local index = this:GetClientID()
  local lastIndex = self.model:GetSelectRewordCellIndex()
  self.view:ResetCellUI(index + 1, lastIndex)
  self.model:SetSelectRewordCellIndex(index + 1)
end

function AdventurePanelCtrl:OKBtn_OnClick()
  local index = this:GetClientID()
  if index == 1 then
    local viewIndex = self.model:GetViewRewordIndex()
    local progress = self.model:GetStaticProgressInfoByIndex(viewIndex)
    local cellIndex = self.model:GetSelectRewordCellIndex()
    if 0 < cellIndex and progress and progress.option and progress.option[cellIndex] then
      self.view:UpdateGetRewardPanelUI(true, 2, progress.option[cellIndex])
    else
      ShowGameTips(GetS(35873))
    end
  else
    self:ReqExchangeItem()
    self:CloseBtn_OnClick()
  end
end

function AdventurePanelCtrl:ReSetBtn_OnClick()
  self.view:UpdateGetRewardPanelUI(true, 1)
end

function AdventurePanelCtrl:SureBtn_OnClick()
  local index = self.model:GetViewRewordIndex()
  self:GetProgressReward(index)
  self:CloseBtn_OnClick()
end

function AdventurePanelCtrl:tableCellAtIndex(tableView, idx)
  local curTabIndex = self.model:GetCurTabIndex()
  local listDef = self.define.ListDef[curTabIndex]
  local view_name = listDef.view_name
  local cell_tmpl = listDef.cell_tmpl
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = view_name .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, cell_tmpl, view_name)
  else
    cell:Show()
  end
  if curTabIndex == 1 then
    local datainfo = self.model:GetBonusInfo()
    local CurScore = self.model:GetCurScore()
    self.view:RewardList_ResetCellItemData(cell, idx + 1, datainfo, CurScore)
  elseif curTabIndex == 2 then
    local datainfo = self.model:GetMissionInfo()
    local missionIndex = self.model:GetMissionIndex()
    self.view:TaskList_ResetCellItemData(cell, idx + 1, datainfo, missionIndex)
  elseif curTabIndex == 3 then
    local datainfo = self.model:GetExchangeRecord()
    self.view:RecordList_ResetCellItemData(cell, idx + 1, datainfo)
  end
  return cell
end

function AdventurePanelCtrl:numberOfCellsInTableView(tableView)
  local curTabIndex = self.model:GetCurTabIndex()
  if curTabIndex == 1 then
    return self.model:GetRewardPanelCellCount()
  elseif curTabIndex == 2 then
    return self.model:GetTaskPanelCellCount()
  elseif curTabIndex == 3 then
    return self.model:GetRecordPanelCellCount()
  end
end

function AdventurePanelCtrl:tableCellSizeForIndex(tableView, idx)
  local curTabIndex = self.model:GetCurTabIndex()
  local listDef = self.define.ListDef[curTabIndex]
  local colidx = math.mod(idx, listDef.cell_rows)
  if curTabIndex == 1 then
    return 89 + colidx * 162, 13, listDef.cell_width, listDef.cell_height
  elseif curTabIndex == 2 then
    return 15, 13, listDef.cell_width, listDef.cell_height
  elseif curTabIndex == 3 then
    return 2, 13, listDef.cell_width, listDef.cell_height
  end
end

function AdventurePanelCtrl:tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function AdventurePanelCtrl:tableCellAtIndex_Reward(tableView, idx)
  local index = self.model:GetShowRewordList()
  local listDef = self.define.ListDef[index]
  local view_name = listDef.view_name
  local cell_tmpl = listDef.cell_tmpl
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = view_name .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Button", cell_name, cell_tmpl, view_name)
  else
    cell:Show()
  end
  local selectRewordIndex = self.model:GetViewRewordIndex()
  local progress = self.model:GetStaticProgressInfoByIndex(selectRewordIndex)
  local progressInfo = progress.option
  self.view:ScoreReward_ResetCellItemData(cell, idx + 1, progressInfo)
  return cell
end

function AdventurePanelCtrl:numberOfCellsInTableView_Reward(tableView)
  local index = self.model:GetViewRewordIndex()
  return self.model:GetProgressCellCount(index)
end

function AdventurePanelCtrl:tableCellSizeForIndex_Reward(tableView, idx)
  local index = self.model:GetShowRewordList()
  local listDef = self.define.ListDef[index]
  local colidx = math.mod(idx, listDef.cell_rows)
  if index == 4 then
    return colidx * 78, 10, listDef.cell_width, listDef.cell_height
  elseif index == 5 then
    return colidx * 110, 10, listDef.cell_width, listDef.cell_height
  end
end

function AdventurePanelCtrl:MissionTimerCtrl()
  local HOUR24 = 86400
  local HOUR = 3600
  local MINUTE = 60
  local missionTime = self.model:GetComeBackMissionTime()
  if missionTime > HOUR24 + HOUR then
    local str = math.floor(missionTime / HOUR24)
    self.view:SetMissionTime(GetS(35864, str) .. GetS(35890))
  elseif 0 < missionTime then
    local timerId = threadpool:timer(missionTime, 1, function()
      missionTime = missionTime - 1
      if missionTime > HOUR24 then
        local str = math.floor(missionTime / HOUR24)
        self.view:SetMissionTime(GetS(35864, str) .. GetS(35890))
      elseif 0 < missionTime then
        local hh = math.floor(missionTime / HOUR)
        local mm = math.floor(missionTime % HOUR / MINUTE)
        local ss = missionTime % MINUTE
        local str = string.format("%02d:%02d:%02d", hh, mm, ss)
        self.view:SetMissionTime(GetS(35864, str))
      else
        self.view:SetMissionTime(GetS(35865))
        self:StopMissionTimer()
      end
    end, nil)
    self.model:SetMissionTimerId(timerId)
  else
    self.view:SetMissionTime(GetS(35865))
  end
end

function AdventurePanelCtrl:StopMissionTimer()
  local timerId = self.model:GetMissionTimerId()
  if timerId and 0 < timerId then
    threadpool:kick(timerId)
    self.model:SetMissionTimerId(0)
  end
end

function AdventurePanelCtrl:RefreshRewardIconTimerCtrl()
  local ProgressInfo = self.model:GetProgressInfo()
  if ProgressInfo and ProgressInfo[3] and ProgressInfo[4] and ProgressInfo[5] then
    return
  end
  local progress_config = self.model:GetStaticProgressInfo()
  local option3 = progress_config[3].option
  local option4 = progress_config[4].option
  local option5 = progress_config[5].option
  local count1, count2, count3 = #option3, #option4, #option5
  local id1, id2, id3 = 0, 0, 0
  local timerId = threadpool:timer(2592000, 3, function()
    local ProgressInfo = self.model:GetProgressInfo()
    if ProgressInfo == nil or ProgressInfo[3] == nil then
      id1 = id1 % count1 + 1
      self.view:SetProgressRewardIcon(3, option3[id1].itemId)
    end
    if ProgressInfo == nil or ProgressInfo[4] == nil then
      id2 = id2 % count2 + 1
      self.view:SetProgressRewardIcon(4, option4[id2].itemId)
    end
    if ProgressInfo == nil or ProgressInfo[5] == nil then
      id3 = id3 % count3 + 1
      self.view:SetProgressRewardIcon(5, option5[id3].itemId)
    end
    if ProgressInfo and ProgressInfo[3] and ProgressInfo[4] and ProgressInfo[5] then
      self:StopRefreshRewardIconTimer()
    end
  end, nil)
  self.model:SetRefreshRewardTimerId(timerId)
end

function AdventurePanelCtrl:StopRefreshRewardIconTimer()
  local timerId = self.model:GetRefreshRewardTimerId()
  if timerId and 0 < timerId then
    threadpool:kick(timerId)
    self.model:SetRefreshRewardTimerId(0)
  end
end
