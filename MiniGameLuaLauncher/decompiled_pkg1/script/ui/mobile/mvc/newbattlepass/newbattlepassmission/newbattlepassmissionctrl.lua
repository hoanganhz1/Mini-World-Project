local NewBattlePassMissionCtrl = Class("NewBattlePassMissionCtrl", ClassList.UIBaseCtrl)

function NewBattlePassMissionCtrl:Create(param)
  return ClassList.NewBattlePassMissionCtrl.new(param)
end

function NewBattlePassMissionCtrl:Init(param)
  self.define.weekTabCell = {
    width = 93,
    height = 31,
    interval = 3
  }
  self.define.challengeTabCell = {
    width = 125,
    height = 38,
    interval = 3
  }
  self.define.missionCell = {
    width = 649,
    height = 84,
    interval = 1
  }
  self.define.missionState = {
    unfinish = 0,
    finish = 1,
    received = 2
  }
  self.define.groupType = {week = 1, challenge = 2}
  self.define.countType = {inc = 1, full = 2}
  self.curGroupType = param and param.groupType or self.define.groupType.challenge
  self.enableEscapeClose = true
end

function NewBattlePassMissionCtrl:Refresh()
  self.model:ResetData()
  GetInst("AdService"):GetAdInfo(29)
  local param = self.model:GetIncomingParam()
  self.model:SetGroupType(param and param.groupType or self.curGroupType)
  self.view:Refresh(self.model:GetGroupType(), self.model:GetSelGroupIdx())
  self.view:InitTopTabListView()
  self:SelectGroup(1, true)
  local curBPLv = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  local curExp = GetInst("NewBattlePassDataManager"):GetBPPlayerExp()
  if self.model:GetGroupType() == self.define.groupType.week then
    standReportEvent("55", "NEW_BP_TASK", "-", "view", {standby1 = curBPLv, standby2 = curExp})
  else
    standReportEvent("55", "NEW_BP_CHALLENGE", "-", "view", {standby1 = curBPLv, standby2 = curExp})
  end
  if self.model:GetGroupType() == self.define.groupType.week then
    local nWeek = self.model:getCurWeek()
    self:SelectGroup(nWeek, true)
    if 6 < nWeek then
      self.view:scrollToRight()
    end
  end
end

function NewBattlePassMissionCtrl:updateCheckBox(bl)
  local buttonState = 0
  if bl then
    buttonState = 1
  else
    buttonState = 0
  end
  standReportEvent("55", "NEW_BP_TASK_ADVERTISE", "Tip", "click", {button_state = buttonState})
  if self.model then
    self.model:updateShowTipVisible(bl)
  end
end

function NewBattlePassMissionCtrl:ShowMoreExpTip(curBtn)
  standReportEvent("55", "NEW_BP_TASK_ADVERTISE", "-", "view")
  
  local function callback(btnName)
    if btnName == "left" then
      standReportEvent("55", "NEW_BP_TASK_ADVERTISE", "Receive", "click")
      self:MissionToGetAward(nil, curBtn)
    elseif btnName == "right" then
      standReportEvent("55", "NEW_BP_TASK_ADVERTISE", "Watch", "click")
      OnReqWatchADBPMission(nil, curBtn)
    end
  end
  
  local position_id = 29
  local curWatchADType, id
  if IsAdUseNewLogic(position_id) then
    curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
  else
    curWatchADType, id = t_ad_data.getWatchADIDAndType(position_id)
  end
  statisticsGameEventNew(1300, id or "", position_id)
  GetMoreExpMsgBox({
    note = GetS(70450),
    title = GetS(70449),
    callback = callback,
    checkBoxCallBack = function(bl)
      self:updateCheckBox(bl)
    end
  })
end

function NewBattlePassMissionCtrl:IsShowMoreExpTip(IgnoreTip)
  local isShowAd = false
  if not GetClientInfo():isPC() then
    local position_id = 29
    if IsAdUseNewLogic(position_id) then
      local ad_info = GetInst("AdService"):GetAdInfoByPosId(position_id)
      if ad_info then
        isShowAd = ad_data_new.canShow(position_id, ad_info)
      else
        isShowAd = false
      end
    else
      isShowAd = t_ad_data.canShow(position_id)
    end
  end
  local bShow = false
  if self.model and self.model:isNeedShowTip() then
    bShow = true
  else
    bShow = false
  end
  return (IgnoreTip or bShow) and isShowAd
end

function NewBattlePassMissionCtrl:MissionGetAward_OnClicked()
  local curBtn = this
  if self:IsShowMoreExpTip() and self.model:GetGroupType() == self.define.groupType.week then
    self:ShowMoreExpTip(curBtn)
  else
    self:MissionToGetAward(nil, curBtn)
  end
end

function NewBattlePassMissionCtrl:MissionToGetAward(isAdid, curBtn, data)
  if curBtn then
    this = curBtn
  end
  local taskid = this:GetClientUserData(0)
  local groupID = this:GetClientUserData(1)
  local groupType = this:GetClientUserData(2)
  local exp = this:GetClientUserData(3)
  local groupIndex = this:GetClientUserData(4)
  local missionIdx = this:GetClientUserData(5)
  if data then
    self:ReqGetMissionAwardCB(data, taskid, groupID, groupType, exp, groupIndex, isAdid)
  end
  self:ReqGetMissionAward(taskid, groupID, groupType, exp, groupIndex, isAdid)
  if self.model:GetGroupType() == self.define.groupType.week then
    standReportEvent("55", "NEW_BP_TASK", "Receive", "view", {
      slot = missionIdx,
      standby1 = 1,
      standby2 = taskid,
      standby3 = exp
    })
  else
    standReportEvent("55", "NEW_BP_CHALLENGE", "Receive", "view", {
      slot = missionIdx,
      standby1 = 1,
      standby2 = taskid,
      standby3 = exp
    })
  end
  local groupType = groupType
  local taskId = taskid
  local groupId = groupID
  local redDotKey = groupType .. "_" .. groupId .. "_" .. taskId
  if groupType == self.define.groupType.week then
    NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.BPMission, redDotKey)
  elseif groupType == self.define.groupType.challenge then
    NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.BpChallenge, redDotKey)
  end
end

function NewBattlePassMissionCtrl:GetWeekCount()
  return self.model:GetWeekCount()
end

function NewBattlePassMissionCtrl:CloseSelf()
  GetInst("UIManager"):DelCtrl("NewBattlePassMission")
end

function NewBattlePassMissionCtrl:GetGroupCount()
  return self.model:GetGroupCount()
end

function NewBattlePassMissionCtrl:SelectGroup(groupIndex, isForce)
  if self.model:GetSelGroupIdx() == groupIndex and not isForce then
    return
  end
  self.model:SetSelGroupIdx(groupIndex)
  local groupData = self.model:GetGroupData(groupIndex)
  GetInst("BPMissionCfg"):SortGroupMissionByState(groupData.groupID, self.model:GetGroupType())
  self.view:SelectGroup(groupIndex)
end

function NewBattlePassMissionCtrl:OnUpdate()
  self.view:OnUpdate(self.model:GetSelGroupData())
end

function NewBattlePassMissionCtrl:TopTabListView_TableCellAtIndex(tableView, index)
  local groupData = self.model:GetGroupData(index + 1)
  return self.view:TopTabListView_TableCellAtIndex(tableView, index, groupData)
end

function NewBattlePassMissionCtrl:TopTabListView_NumberOfCellsInTableView(tableView)
  return self.model:GetGroupCount()
end

function NewBattlePassMissionCtrl:TopTabListView_TableCellSizeForIndex(tableView, index)
  return self.view:TopTabListView_TableCellSizeForIndex(self.model:GetGroupType(), index)
end

function NewBattlePassMissionCtrl:TopTabListView_TableCellTouched(cell)
  self:SelectGroup(cell:GetClientID() + 1)
  local groupData = self.model:GetSelGroupData()
  local leftTime = groupData.endTime - getServerNow()
  if leftTime < 0 then
    leftTime = 0
  end
  if self.model:GetGroupType() == self.define.groupType.week then
    standReportEvent("55", "NEW_BP_TASK", "TaskWeeks", "click", {
      standby1 = groupData.groupID,
      standby2 = leftTime
    })
  else
    standReportEvent("55", "NEW_BP_CHALLENGE", "TaskType", "click", {
      standby1 = groupData.groupID,
      standby2 = leftTime
    })
  end
end

function NewBattlePassMissionCtrl:GoToMission_OnClicked(cell)
  local taskid = this:GetClientUserData(0)
  local exp = this:GetClientUserData(1)
  local missionIdx = this:GetClientUserData(2)
  local jumpID = this:GetClientUserData(3)
  GetInst("BPMissionNavigator"):GoTo(jumpID)
  if self.model:GetGroupType() == self.define.groupType.week then
    standReportEvent("55", "NEW_BP_TASK", "Receive", "click", {
      slot = missionIdx,
      standby1 = 0,
      standby2 = taskid,
      standby3 = exp
    })
  else
    standReportEvent("55", "NEW_BP_CHALLENGE", "Receive", "click", {
      slot = missionIdx,
      standby1 = 0,
      standby2 = taskid,
      standby3 = exp
    })
  end
end

function NewBattlePassMissionCtrl:CheckGroupHasFinishedMission(groupIndex)
  local group = self:GetGroupData(groupIndex)
  for _, missionData in pairs(group.missionList) do
    if missionData.state == self.define.missionState.finish then
      return true
    end
  end
  return false
end

function NewBattlePassMissionCtrl:MissionListView_TableCellAtIndex(tableView, index)
  return self.view:MissionListView_TableCellAtIndex(tableView, index, self.model:GetGroupMission(index + 1))
end

function NewBattlePassMissionCtrl:MissionListView_NumberOfCellsInTableView(tableView)
  return self.model:GetGroupMissionCount(self.model:GetSelGroupIdx())
end

function NewBattlePassMissionCtrl:MissionListView_TableCellSizeForIndex(tableView, index)
  return self.view:MissionListView_TableCellSizeForIndex(index)
end

function NewBattlePassMissionCtrl:GetGroupMissionCount(groupIndex)
  return self.model:GetGroupMissionCount(groupIndex)
end

function NewBattlePassMissionCtrl:ReqGetMissionAwardCB(data, taskid, groupID, groupType, exp, groupIndex, isAdid)
  print("RspGetMissionAward:", data)
  if not data then
    print("error:RspGetMissionAward ret or ret[1] is nil! ")
    return
  elseif data.ret == 0 then
    GetInst("BPMissionCfg"):UpdateMissionInfo(groupID, groupType, taskid, self.define.missionState.received)
    GetInst("BPMissionCfg"):SortGroupMissionByState(groupID, groupType)
    self:SelectGroup(groupIndex, true)
    if data.exp then
      exp = data.exp
    end
    ShowGameTips(GetS(70447, exp))
    GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
    NewBattlePass_AddExpSuccessCallBack(exp)
    GetInst("UIManager"):GetCtrl("NewBattlePass"):UpdateTaskRedTag()
    if GetNewBpABResult() then
      GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl"):UpdateTaskRedTag()
    end
  elseif data.ret ~= 0 then
    print(data.msg .. string.format("[%d]", data.ret))
  end
end

function NewBattlePassMissionCtrl:ReqGetMissionAward(taskid, groupID, groupType, exp, groupIndex, isAdid)
  local url = g_http_common .. "/miniw/battlepass?act=get_task_experience"
  url = url .. "&taskid=" .. taskid
  url = url .. "&groupid=" .. groupID
  url = url .. "&grouptype=" .. groupType
  url = url .. "&value=" .. exp
  url = url .. "&" .. http_getS1()
  if isAdid then
    url = url .. "&adid=1"
  end
  print("ReqGetMissionAward:", url)
  ShowLoadLoopFrame(true, "ReqGetMissionAward")
  ns_http.func.rpc(url, function(data)
    ShowLoadLoopFrame(false)
    self:ReqGetMissionAwardCB(data, taskid, groupID, groupType, exp, groupIndex, isAdid)
  end, nil, nil, true)
end

function NewBattlePassMissionCtrl:GetGroupData(groupIndex)
  return self.model:GetGroupData(groupIndex)
end

function NewBattlePassMissionCtrl:GetSelGroupData()
  return self.model:GetSelGroupData()
end

function NewBattlePassMissionCtrl:isGroupLock(groupIndex)
  return self.model:isGroupLock(groupIndex)
end

function NewBattlePassMissionCtrl:onEscapeClose()
  GetInst("UIManager"):GetCtrl("NewBattlePass"):CloseBtn_OnClick()
end
