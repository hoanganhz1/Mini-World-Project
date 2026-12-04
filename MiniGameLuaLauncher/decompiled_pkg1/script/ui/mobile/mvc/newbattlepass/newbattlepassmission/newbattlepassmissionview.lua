local NewBattlePassMissionView = Class("NewBattlePassMissionView", ClassList.UIBaseView)

function NewBattlePassMissionView:Create(param)
  return ClassList.NewBattlePassMissionView.new(param)
end

function NewBattlePassMissionView:Init(param)
  self.battlepassMissionFrame = getglobal("NewBattlePassMission")
  self.battlepassMissionFrame:setUpdateTime(0.05)
  self.battlepassBg2 = self:GetChild("Bkg2", self.battlepassMissionFrame)
  self.countdownTime = self:GetChild("Time", self.battlepassMissionFrame)
  self.countdownTimeIcon = self:GetChild("IconClock", self.battlepassMissionFrame)
  self.lockIcon = self:GetChild("GroupLock", self.battlepassMissionFrame)
  self.lockDesc = self:GetChild("LockTips", self.battlepassMissionFrame)
  self.unlockTime = self:GetChild("UnLockTime", self.battlepassMissionFrame)
  self.missionListView = getglobal("NewBattlePassMissionMissionListView")
end

function NewBattlePassMissionView:Refresh(groupType, groupIndex)
  self.curGroupType = groupType
  self.curGroupIndex = groupIndex
  self.missionCell = {}
end

function NewBattlePassMissionView:GetMissionCountFormat(curNum, needNum)
  if type(curNum) == "number" and math.floor(curNum) ~= curNum then
    curNum = math.floor(curNum * 10) / 10
  end
  local curNumColor = "#cffea00"
  local needNumColor = "#cFFFFFF"
  repeat
    do break end -- pseudo-goto
    if 10000 <= needNum then
      if 0 < curNum and curNum <= 100 then
        curNum = 0.01
      else
        curNum = curNum / 10000
        curNum = curNum - curNum % 0.01
      end
      needNum = needNum / 10000
      needNum = needNum - needNum % 0.01
      curNum = curNum .. GetS(70448)
      needNum = needNum .. GetS(70448)
      return curNumColor .. curNum .. "/" .. needNumColor .. needNum
  until true
  else
    curNum = curNum - curNum % 0.01
    return curNumColor .. curNum .. "/" .. needNumColor .. needNum
  end
end

function NewBattlePassMissionView:UpdateMissionCell(cell, missionIndex, missionData)
  local missionNameTxt = self:GetChild("MissionDesc", cell)
  local missionNumTxt = self:GetChild("MissionRate", cell)
  local expBar = self:GetChild("ExpBar", cell)
  local expNumTxt = self:GetChild("ExpNum", cell)
  local alreadyGetIcon = self:GetChild("AlreadyGetTag", cell)
  local btnGet = self:GetChild("GetAward", cell)
  local btnGo = self:GetChild("GoToMission", cell)
  local unfinishTxt = self:GetChild("UnFinish", cell)
  missionNameTxt:SetText(missionData.desc)
  missionNumTxt:SetText(self:GetMissionCountFormat(missionData.currentNum, missionData.needNum))
  expNumTxt:SetText("X" .. missionData.exp)
  local currentNum = missionData.currentNum
  if currentNum > missionData.needNum then
    currentNum = missionData.needNum
  end
  local percent = math.floor(currentNum / missionData.needNum * 100)
  expBar:SetWidth(3.4 * percent)
  alreadyGetIcon:Hide()
  btnGet:Hide()
  btnGo:Hide()
  unfinishTxt:Hide()
  local standby_btnType = -1
  local groupData = GetInst("UIManager"):GetCtrl("NewBattlePassMission"):GetSelGroupData()
  if missionData.state == self.define.missionState.unfinish then
    if missionData.jumpID == 0 then
      unfinishTxt:Show()
      standby_btnType = 3
    else
      btnGo:Show()
      if groupData then
        btnGo:SetClientUserData(0, missionData.id)
        btnGo:SetClientUserData(1, missionData.exp)
        btnGo:SetClientUserData(2, missionIndex)
      end
      btnGo:SetClientUserData(3, missionData.jumpID)
      standby_btnType = 0
    end
  elseif missionData.state == self.define.missionState.finish then
    btnGet:Show()
    if groupData then
      btnGet:SetClientUserData(0, missionData.id)
      btnGet:SetClientUserData(1, groupData.groupID)
      btnGet:SetClientUserData(2, groupData.groupType)
      btnGet:SetClientUserData(3, missionData.exp)
      btnGet:SetClientUserData(4, self.curGroupIndex)
      btnGet:SetClientUserData(5, missionIndex)
    else
      print("error: groupData is nil! ")
    end
    standby_btnType = 1
  elseif missionData.state == self.define.missionState.received then
    alreadyGetIcon:Show()
    standby_btnType = 2
  end
  if self.curGroupType == self.define.groupType.week then
    standReportEvent("55", "NEW_BP_TASK", "Receive", "view", {
      standby1 = standby_btnType,
      standby2 = missionData.id,
      standby3 = groupData.endTime - getServerNow()
    })
  else
    standReportEvent("55", "NEW_BP_CHALLENGE", "Receive", "view", {
      standby1 = standby_btnType,
      standby2 = missionData.id,
      standby3 = groupData.endTime - getServerNow()
    })
  end
  if groupData then
    local redDotKey = groupData.groupType .. "_" .. groupData.groupID .. "_" .. missionData.id
    local redDotData = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.BPMission, redDotKey)
    print("")
  end
end

function NewBattlePassMissionView:SetTabSelect(tab, isSel)
  local normal = self:GetChild("Normal", tab)
  normal:SetTextureHuiresXml("ui/mobile/texture0/newbattlepass.xml")
  normal:SetTexUV(isSel and "btn_Selected_Cut page" or "btn_Unselected_Cut page")
  local desc = self:GetChild("Name", tab)
  if isSel then
    desc:SetTextColor(153, 75, 40)
  else
    desc:SetTextColor(199, 199, 199)
  end
end

function NewBattlePassMissionView:SelectGroup(groupIndex)
  self.curGroupIndex = groupIndex
  local ctrl = GetInst("UIManager"):GetCtrl("NewBattlePassMission")
  if ctrl:isGroupLock(groupIndex) then
    if self.missionListView then
      self.missionListView:Hide()
    end
  else
    self:InitMissionListView(groupIndex)
  end
  for index, tabBtn in pairs(self.topTabBtnList) do
    if index == groupIndex then
      self:SetTabSelect(tabBtn, true)
    else
      self:SetTabSelect(tabBtn, false)
    end
  end
  self:UpdateTopTabRedTag()
end

function NewBattlePassMissionView:UpdateMissionListViewItem(missionIdx, missionData)
  local cell = self.missionCell[missionIdx]
  if cell then
    self:UpdateMissionCell(cell, missionIdx, missionData)
  end
end

function NewBattlePassMissionView:InitTopTabListView()
  self.topTabBtnList = {}
  if not self.topTabListView then
    self.topTabListView = self:GetChild("TopTabListView", self.battlepassMissionFrame)
  end
  if not self.topTabListView then
    return
  end
  local count = GetInst("UIManager"):GetCtrl("NewBattlePassMission"):GetGroupCount()
  if count == 0 then
    print("error: InitTopTabListView weekCount is zero! ")
    return
  end
  local cellW = 0
  local cellH = 0
  local interval = 0
  if self.curGroupType == self.define.groupType.week then
    cellW = self.define.weekTabCell.width
    cellH = self.define.weekTabCell.height
    interval = self.define.weekTabCell.interval
  else
    cellW = self.define.challengeTabCell.width
    cellH = self.define.challengeTabCell.height
    interval = self.define.challengeTabCell.interval
  end
  local MAX_VIEW_WIDTH = 620
  local MAX_VIEW_HEIGHT = 50
  local totalWidth = count * (cellW + interval)
  local viewWidth = totalWidth
  if totalWidth < viewWidth then
    viewWidth = totalWidth
  elseif MAX_VIEW_WIDTH < totalWidth then
    viewWidth = MAX_VIEW_WIDTH
  end
  self.topTabListView:SetSize(viewWidth, MAX_VIEW_HEIGHT)
  self:GetChild("Plane", self.topTabListView):SetSize(viewWidth, MAX_VIEW_HEIGHT)
  self.topTabListView:initData(count * (cellW + interval), cellH, 1, count, false)
end

function NewBattlePassMissionView:UpdateTopTabRedTag()
  local ctrl = GetInst("UIManager"):GetCtrl("NewBattlePassMission")
  for tabIndex, cell in pairs(self.topTabBtnList) do
    cell.redTag = self:GetChild("RedTag", cell)
    local bLock = ctrl:isGroupLock(tabIndex)
    if GetInst("UIManager"):GetCtrl("NewBattlePassMission"):CheckGroupHasFinishedMission(tabIndex) and not bLock then
      cell.redTag:Show()
    else
      cell.redTag:Hide()
    end
  end
end

function NewBattlePassMissionView:TopTabListView_TableCellAtIndex(tableView, index, groupData)
  if not self.topTabBtnList then
    self.topTabBtnList = {}
  end
  local cell, uiidx = tableView:dequeueCell(0)
  local cellW = self.curGroupType == self.define.groupType.week and self.define.weekTabCell.width or self.define.challengeTabCell.width
  local cellH = self.curGroupType == self.define.groupType.week and self.define.weekTabCell.height or self.define.challengeTabCell.height
  if not cell then
    local typeName = "Button"
    local tableViewName = "NewBattlePassMissionTopTabListView"
    local itemName = tableViewName .. "Item" .. uiidx
    local templateName = "BPWeekTabTemplateBtn"
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  else
    cell:Show()
  end
  cell:SetSize(cellW, cellH)
  cell:SetClientID(index + 1)
  self.topTabBtnList[index + 1] = cell
  local groupName = self:GetChild("Name", cell)
  if groupName then
    groupName:SetText(groupData.desc)
  end
  local leftTime = groupData.endTime - getServerNow()
  if leftTime < 0 then
    leftTime = 0
  end
  if self.curGroupType == self.define.groupType.week then
    standReportEvent("55", "NEW_BP_TASK", "TaskWeeks", "view", {
      standby1 = groupData.groupID,
      standby2 = leftTime
    })
  else
    standReportEvent("55", "NEW_BP_CHALLENGE", "TaskType", "view", {
      standby1 = groupData.groupID,
      standby2 = leftTime
    })
  end
  cell:Show()
  return cell
end

function NewBattlePassMissionView:TopTabListView_TableCellSizeForIndex(groupType, index)
  if groupType == self.define.groupType.week then
    return index * (self.define.weekTabCell.width + self.define.weekTabCell.interval), 0, self.define.weekTabCell.width, self.define.weekTabCell.height
  else
    return index * (self.define.challengeTabCell.width + self.define.challengeTabCell.interval), 0, self.define.challengeTabCell.width, self.define.challengeTabCell.height
  end
end

function NewBattlePassMissionView:InitMissionListView(groupIndex)
  groupIndex = groupIndex or 1
  if not self.missionListView then
    return
  end
  self.missionListView:Show()
  self.missionCell = {}
  local count = GetInst("UIManager"):GetCtrl("NewBattlePassMission"):GetGroupMissionCount(groupIndex)
  if count == 0 then
    print("error: InitMissionListView count is zero! ")
    return
  end
  local MAX_VIEW_WIDTH = 647
  local MAX_VIEW_HEIGHT = 450
  local totalHeight = count * (self.define.missionCell.height + self.define.missionCell.interval)
  local viewHeight = totalHeight
  if totalHeight < viewHeight then
    viewHeight = totalHeight
  elseif MAX_VIEW_HEIGHT < totalHeight then
    viewHeight = MAX_VIEW_HEIGHT
  end
  self.missionListView:SetSize(MAX_VIEW_WIDTH, viewHeight)
  self:GetChild("Plane", self.missionListView):SetSize(MAX_VIEW_WIDTH, viewHeight)
  self.missionListView:initData(self.define.missionCell.width, totalHeight, count, 1, false)
end

function NewBattlePassMissionView:MissionListView_TableCellAtIndex(tableView, index, missionData)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local tableViewName = "NewBattlePassMissionMissionListView"
    local itemName = tableViewName .. "Item" .. uiidx
    local templateName = "BPMissionListViewItemTemplate"
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  else
    cell:Show()
  end
  cell:SetClientID(index + 1)
  self:UpdateMissionCell(cell, index + 1, missionData)
  cell:Show()
  self.missionCell[index + 1] = cell
  return cell
end

function NewBattlePassMissionView:MissionListView_TableCellSizeForIndex(index)
  return 0, 0, self.define.missionCell.width, self.define.missionCell.height
end

function NewBattlePassMissionView:OnUpdate(groupData)
  if not groupData then
    return
  end
  local leftTime = groupData.endTime - getServerNow()
  local color_num = "#cffeb97"
  local color_font = "#cFCECDF"
  local isLock = false
  local unlockLeftTime = groupData.openTime - getServerNow()
  if 0 < unlockLeftTime then
    isLock = true
  end
  if self.countdownTime then
    if 0 < leftTime and not isLock then
      self.countdownTime:Show()
      self.countdownTimeIcon:Show()
      local strTime = GetInst("TimerUtil"):GetDateFormatAutoFix(leftTime, {color_num = color_num, color_font = color_font})
      self.countdownTime:SetText(strTime)
    else
      self.countdownTime:Hide()
      self.countdownTimeIcon:Hide()
      local strTime = GetInst("TimerUtil"):GetDateFormatAutoFix(unlockLeftTime, {color_num = color_num, color_font = color_font})
      self.unlockTime:SetText(strTime)
    end
    if isLock then
      self.lockIcon:Show()
      self.unlockTime:Show()
      self.lockDesc:Show()
      self.lockDesc:SetText(GetS(70430))
      self.battlepassBg2:Hide()
    else
      self.lockDesc:Hide()
      self.lockIcon:Hide()
      self.unlockTime:Hide()
      self.battlepassBg2:Show()
    end
  end
end

function NewBattlePassMissionView:scrollToRight()
  local dis = self.topTabListView:getCanMoveRightDistance()
  self.topTabListView:setCurOffsetX(-dis - 500)
end

function NewBattlePassMissionView:setWeekTableClickShow(isClick, cell)
  local fontString = self:GetChild("Name", cell)
end
