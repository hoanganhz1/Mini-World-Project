local BPMissionCfg = Class("BPMissionCfg")
local instance

function BPMissionCfg:GetInst()
  if instance == nil then
    instance = ClassList.BPMissionCfg.instance()
  end
  return instance
end

function BPMissionCfg:Init()
  self.define = {}
  self.define.groupType = {week = 1, challenge = 2}
  self.define.countType = {inc = 1, full = 2}
  self.define.missionState = {
    unfinish = 0,
    finish = 1,
    received = 2
  }
  self.isNewLoginAccount = true
  self.define.missionStep = {
    nopull = 0,
    pulling = 1,
    pulled = 2
  }
  self.pullMissionDataCurStep = self.define.missionStep.nopull
  self.waitReportMissionList = {}
  self.advertCfg = GetInst("ShopConfig"):GetCfgByKey("advertCfg")
  self:RebuildData()
end

function BPMissionCfg:EnableAdver()
  local enabled = true
  if self.advertCfg and self.advertCfg.advert == 0 then
    enabled = false
  end
  return enabled
end

function BPMissionCfg:SetPullMissionDataCurStep(step)
  self.pullMissionDataCurStep = step
end

function BPMissionCfg:GetPullMissionDataCurStep()
  return self.pullMissionDataCurStep
end

function BPMissionCfg:InSertReportMissionList(data)
  table.insert(self.waitReportMissionList, data)
end

function BPMissionCfg:GetReportMissionList()
  return self.waitReportMissionList
end

function BPMissionCfg:ClearReportMissionList()
  self.waitReportMissionList = {}
end

function BPMissionCfg:RebuildData()
  local data
  if ns_battle_pass_conf.battle_pass then
    data = nil
    data = table.clone(ns_battle_pass_conf.battle_pass)
  end
  self.seasons = {}
  self.mapMission = {}
  self.mapGroups = {}
  self.mapWeekMissionGroup = {}
  self.mapChallengeMissionGroup = {}
  self.mapConditionMissions = {}
  if not data then
    return
  end
  if not data.Setting then
    print("error: data.Setting is nil. ")
    return
  end
  for index, seasonData in pairs(data.Setting) do
    if type(seasonData.MissionGroupId) ~= "string" then
      seasonData.MissionGroupId = ""
    end
    local info = {
      id = seasonData.SeasonId or 0,
      name = seasonData.SeasonName or "",
      groupIDList = split(seasonData.MissionGroupId, ",") or {},
      openTime = seasonData.OpenTime or 0,
      endTime = seasonData.EndTime or 0,
      index = index
    }
    for k, strGroupID in pairs(info.groupIDList) do
      info.groupIDList[k] = tonumber(strGroupID)
    end
    self.seasons[info.id] = info
  end
  if not data.Mission then
    print("error: data.Mission is nil. ")
    return
  end
  for _, missionData in pairs(data.Mission) do
    local info = {
      desc = missionData.Des or "",
      id = missionData.MissionId or 0,
      jumpID = missionData.Jump or 0,
      exp = missionData.Exp or 0,
      conditionId = missionData.ConditionId or 0,
      needNum = missionData.ConditionIdCount or 999,
      currentNum = 0,
      state = 0,
      Push = missionData.Push or false,
      Sync = missionData.Sync or false
    }
    self.mapMission[info.id] = info
  end
  if not data.MissionGroup then
    print("error: data.MissionGroup is nil. ")
    return
  end
  for index, missionGroupData in pairs(data.MissionGroup) do
    if type(missionGroupData.MissionList) ~= "string" then
      missionGroupData.MissionList = ""
    end
    local info = {
      desc = missionGroupData.MissionGroupName or "",
      groupID = missionGroupData.MissionGroupId or 0,
      groupType = missionGroupData.MissionGroupType or 0,
      missionIDList = split(missionGroupData.MissionList, ",") or {},
      openTime = missionGroupData.OpenTime or 0,
      endTime = missionGroupData.EndTime or 0,
      index = index
    }
    for k, strMissionID in pairs(info.missionIDList) do
      local missionID = tonumber(strMissionID)
      info.missionIDList[k] = missionID
      if not info.missionList then
        info.missionList = {}
      end
      local missionData = copy_table(self.mapMission[missionID])
      if missionData then
        missionData.openTime = info.openTime
      end
      info.missionList[k] = missionData
    end
    if not self:EnableAdver() then
      local deleteIdxs = {}
      local missionList = info.missionList
      for i = 1, #missionList do
        if missionList[i].conditionId == 501 then
          table.insert(deleteIdxs, i)
        end
      end
      table.sort(deleteIdxs, function(a, b)
        return b < a
      end)
      if 0 < #deleteIdxs then
        for i = 1, #deleteIdxs do
          table.remove(missionList, deleteIdxs[i])
        end
      end
    end
    self.mapGroups[info.groupID] = info
  end
  self:InitCurSeasonGroups()
  self:SortGroupByOpenTime()
end

function BPMissionCfg:InitCurSeasonGroups()
  local curSeason = self:GetOpenSeason()
  if not curSeason then
    print("error: curSeason is nil. ")
    return
  end
  LogRedDot("BP\230\130\166\228\186\171\229\141\161-InitCurSeasonGroups \229\136\157\229\167\139\229\140\150\229\189\147\229\137\141\232\181\155\229\173\163\228\187\187\229\138\161\231\187\132")
  local groupList = curSeason.groupIDList
  for _, groupID in pairs(groupList) do
    local groupData = self.mapGroups[groupID]
    if groupData then
      if groupData.groupType == 1 then
        table.insert(self.mapWeekMissionGroup, groupData)
      elseif groupData.groupType == 2 then
        table.insert(self.mapChallengeMissionGroup, groupData)
      end
      for _, missionData in pairs(groupData.missionList) do
        if not self.mapConditionMissions[missionData.conditionId] then
          self.mapConditionMissions[missionData.conditionId] = {}
        end
        table.insert(self.mapConditionMissions[missionData.conditionId], missionData)
      end
    end
  end
end

function BPMissionCfg:SortGroupByOpenTime()
  table.sort(self.mapWeekMissionGroup, function(a, b)
    if a.openTime < b.openTime then
      return true
    elseif a.openTime == b.openTime then
      return a.index < b.index
    end
  end)
  table.sort(self.mapChallengeMissionGroup, function(a, b)
    if a.openTime < b.openTime then
      return true
    elseif a.openTime == b.openTime then
      return a.index < b.index
    end
  end)
end

function BPMissionCfg:GetMissionList()
  return self.mapMission
end

function BPMissionCfg:GetWeekMissionGroups()
  return self.mapWeekMissionGroup
end

function BPMissionCfg:GetChallengeMissionGroups()
  return self.mapChallengeMissionGroup
end

function BPMissionCfg:GetConditionMissions()
  return self.mapConditionMissions
end

function BPMissionCfg:GetOpenSeason()
  for _, season in pairs(self.seasons) do
    if getServerNow() >= season.openTime and getServerNow() < season.endTime then
      return season
    end
  end
  return nil
end

function BPMissionCfg:CheckCanReport(conditionID)
  if not self.mapConditionMissions then
    return false
  end
  local missionList = self.mapConditionMissions[conditionID]
  if missionList and 0 < #missionList then
    for _, missionData in pairs(missionList) do
      if missionData.state == 0 and missionData.openTime <= getServerNow() then
        return true
      end
    end
  end
  return false
end

function BPMissionCfg:CheckTaskIsRealTimeSync(conditionID)
  if not self.mapConditionMissions then
    return false
  end
  local missionList = self.mapConditionMissions[conditionID]
  if missionList and 0 < #missionList then
    for _, missionData in pairs(missionList) do
      if missionData.Sync == "true" and missionData.openTime <= getServerNow() then
        return true
      end
    end
  end
  return false
end

function BPMissionCfg:UpdateMissionCountByConditionID(conditionID, num, countType)
  local missionList = self.mapConditionMissions[conditionID]
  if not missionList or #missionList == 0 then
    return
  end
  local isOnLineTaskFinish = false
  local t_needPushList = {}
  for _, missionData in pairs(missionList) do
    if getServerNow() >= missionData.openTime then
      local oldNum = missionData.currentNum
      if countType == self.define.countType.inc then
        missionData.currentNum = missionData.currentNum + num
      else
        missionData.currentNum = num
      end
      if missionData.currentNum > missionData.needNum then
        missionData.currentNum = missionData.needNum
      end
      local oldState = missionData.state
      if missionData.currentNum >= missionData.needNum and missionData.state == 0 then
        missionData.state = self.define.missionState.finish
        if conditionID == 602 then
          isOnLineTaskFinish = true
        end
        NewMissionFinished = true
      end
      if oldState == 0 and oldNum < missionData.currentNum and self:CheckPushMission(missionData) then
        table.insert(t_needPushList, missionData)
      end
    end
  end
  if isOnLineTaskFinish then
    GetInst("MinilobbyPupTextMgr"):CheckBattlePassTextTip(2)
  end
  if 0 < #t_needPushList then
    if not getglobal("BPMissionPush"):IsShown() then
      GetInst("UIManager"):Open("BPMissionPush", {disableOperateUI = true, t_needPushList = t_needPushList})
    else
      local ctrl = GetInst("UIManager"):GetCtrl("BPMissionPush")
      if ctrl then
        ctrl:InsertPushMissionList(t_needPushList)
      end
    end
  end
  local eventMgr = GetInst("eventMgr")
  eventMgr:dispatch(EnumGameEvent.BattlePass_OnMissionChange)
  GetInst("NewBattlePassDataManager"):UpdateMissionRedDot()
end

function BPMissionCfg:getMissionPushRadioType(radio)
  if not radio then
    return 0
  end
  if radio < 0.1 then
    return 1
  elseif radio < 0.3 then
    return 2
  elseif radio < 0.5 then
    return 3
  elseif radio < 0.8 then
    return 4
  elseif radio < 1 then
    return 5
  else
    return 6
  end
end

function BPMissionCfg:CheckPushMission(missionData)
  if not missionData.Push or missionData.Push == "false" then
    return false
  end
  local curRadio = missionData.currentNum / missionData.needNum
  local curRadioType = self:getMissionPushRadioType(curRadio)
  local lastRadioType = self:getMissionPushRadioType(missionData.lastPushRadio)
  if 1 < curRadioType and curRadioType > lastRadioType then
    missionData.lastPushRadio = curRadio
    return true
  end
  return false
end

function BPMissionCfg:UpdateMissionData(task)
  if not task then
    print("error:UpdateMissionData task is nil! ")
    return
  end
  if not task.common then
    print("error:UpdateMissionData task.week is nil! ")
    return
  end
  if not task.challenge then
    print("error:UpdateMissionData task.challenge is nil! ")
    return
  end
  
  local function UpdateGroupMission(grouList, groupType)
    for _, data in pairs(grouList) do
      local task_list = data.task_list
      if task_list then
        for i = 1, #task_list do
          local taskData = task_list[i]
          self:UpdateMissionInfo(data.groupid, groupType, taskData.taskid, taskData.status, taskData.current)
        end
      end
      self:SortGroupMissionByState(data.groupid, groupType)
    end
  end
  
  UpdateGroupMission(task.common, self.define.groupType.week)
  UpdateGroupMission(task.challenge, self.define.groupType.challenge)
  GetInst("NewBattlePassDataManager"):UpdateMissionRedDot()
end

function BPMissionCfg:GetGroupByGroupID(groupID, groupType)
  if groupType == self.define.groupType.week then
    for _, v in pairs(self.mapWeekMissionGroup) do
      if v.groupID == groupID then
        return v
      end
    end
    return
  end
  if groupType == self.define.groupType.challenge then
    for _, v in pairs(self.mapChallengeMissionGroup) do
      if v.groupID == groupID then
        return v
      end
    end
    return
  end
end

function BPMissionCfg:GetMissionByID(groupID, groupType, missionID)
  local groupData = self:GetGroupByGroupID(groupID, groupType)
  if groupData then
    for _, missionData in pairs(groupData.missionList) do
      if missionData.id == missionID then
        return missionData
      end
    end
  end
end

function BPMissionCfg:UpdateMissionInfo(groupID, groupType, missionID, state, num, countType)
  local missionData = self:GetMissionByID(groupID, groupType, missionID)
  if missionData then
    missionData.state = state
    if num then
      if countType == self.define.countType.inc then
        missionData.currentNum = missionData.currentNum + num
      else
        missionData.currentNum = num
      end
      if missionData.currentNum > missionData.needNum then
        missionData.currentNum = missionData.needNum
      end
    end
  end
end

function BPMissionCfg:ConcateTable(srcTable, destTable)
  for _, v in pairs(destTable) do
    table.insert(srcTable, v)
  end
end

function BPMissionCfg:SortGroupMissionByState(groupID, groupType)
  local groupData = self:GetGroupByGroupID(groupID, groupType)
  local finishList = {}
  local unfinishList = {}
  local receivedList = {}
  if groupData then
    for _, missionData in pairs(groupData.missionList) do
      if missionData.state == self.define.missionState.finish then
        table.insert(finishList, missionData)
      elseif missionData.state == self.define.missionState.unfinish then
        table.insert(unfinishList, missionData)
      else
        table.insert(receivedList, missionData)
      end
    end
    groupData.missionList = {}
    self:ConcateTable(groupData.missionList, finishList)
    self:ConcateTable(groupData.missionList, unfinishList)
    self:ConcateTable(groupData.missionList, receivedList)
  end
end

function BPMissionCfg:CheckHasFinishedMission(groupType)
  if groupType == self.define.groupType.week then
    for _, group in pairs(self.mapWeekMissionGroup) do
      if group.openTime <= getServerNow() then
        for _, missionData in pairs(group.missionList) do
          if missionData.state == self.define.missionState.finish then
            return true
          end
        end
      end
    end
    return false
  end
  if groupType == self.define.groupType.challenge then
    for _, group in pairs(self.mapChallengeMissionGroup) do
      for _, missionData in pairs(group.missionList) do
        if missionData.state == self.define.missionState.finish then
          return true
        end
      end
    end
    return false
  end
  return false
end

function BPMissionCfg:GetTotalFinishedMisstion()
  local total, totalExp = 0, 0
  for _, group in pairs(self.mapWeekMissionGroup) do
    if group.missionList and next(group.missionList) then
      for _, missionData in pairs(group.missionList) do
        if missionData.state == self.define.missionState.finish then
          total = total + 1
          totalExp = missionData.exp + totalExp
        end
      end
    end
  end
  for _, group in pairs(self.mapChallengeMissionGroup) do
    if group.missionList and next(group.missionList) then
      for _, missionData in pairs(group.missionList) do
        if missionData.state == self.define.missionState.finish then
          total = total + 1
          totalExp = missionData.exp + totalExp
        end
      end
    end
  end
  return total, totalExp
end

function BPMissionCfg:CheckHasFinishedMissionAllType()
  for _, group in pairs(self.mapWeekMissionGroup) do
    if group.openTime <= getServerNow() then
      for _, missionData in pairs(group.missionList) do
        if missionData.state == self.define.missionState.finish then
          return true
        end
      end
    end
  end
  for _, group in pairs(self.mapChallengeMissionGroup) do
    for _, missionData in pairs(group.missionList) do
      if missionData.state == self.define.missionState.finish then
        return true
      end
    end
  end
  return false
end

function BPMissionCfg:SetNewLoginAccount(bNew)
  self.isNewLoginAccount = bNew
  self.pullMissionDataCurStep = self.define.missionStep.nopull
end

function BPMissionCfg:IsNewLoginAccount()
  return self.isNewLoginAccount
end

function BPMissionCfg:GetMissionListByConditionID(conditionID)
  return self.mapConditionMissions[conditionID] or {}
end

function BPMissionCfg:GetMissionCanUpGradeLevel()
  local finalLevel = 0
  local instance = GetInst("NewBattlePassDataManager")
  if instance and instance.BPPlayerInfo and instance.BPPlayerInfo.season_exp then
    local total, totalExp = self:GetTotalFinishedMisstion()
    local explist = GetInst("NewBattlePassDataManager"):GetCurSeasonBPConfExp()
    if not explist then
      return
    end
    totalExp = totalExp + instance.BPPlayerInfo.season_exp
    for index, value in ipairs(explist) do
      if totalExp >= value.Exp and finalLevel < value.Level then
        finalLevel = value.Level
      end
    end
  end
  return finalLevel
end
