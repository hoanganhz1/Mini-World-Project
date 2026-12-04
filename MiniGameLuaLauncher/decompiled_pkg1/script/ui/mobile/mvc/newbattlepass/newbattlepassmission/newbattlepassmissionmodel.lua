local NewBattlePassMissionModel = Class("NewBattlePassMissionModel", ClassList.UIBaseModel)

function NewBattlePassMissionModel:Create(param)
  return ClassList.NewBattlePassMissionModel.new(param)
end

function NewBattlePassMissionModel:Init(param)
  self.bpMissionCfg = GetInst("BPMissionCfg")
  self.curGroupIdx = {
    [self.define.groupType.week] = 0,
    [self.define.groupType.challenge] = 0
  }
  self.groupType = self.define.groupType.week
  self:ResetData()
  self.data.AdInfo = {
    adPosition = 29,
    playAdNum = 0,
    playAdMaxNum = 0,
    canPlayAd = false,
    newAdPos = {
      {pos = 29, trigger_priority = 999999999}
    }
  }
  self.bShowMoreExpTip = true
end

function NewBattlePassMissionModel:getCurWeek()
  local curTime = AccountManager:getSvrTime()
  local nWeek = 1
  for i, v in ipairs(self.mapWeekMissionGroup) do
    if curTime >= v.openTime then
      nWeek = i
    end
  end
  return nWeek
end

function NewBattlePassMissionModel:ResetData()
  LogRedDot("BP\230\130\166\228\186\171\229\141\161-ResetData")
  self.mapMission = self.bpMissionCfg:GetMissionList()
  self.mapWeekMissionGroup = self.bpMissionCfg:GetWeekMissionGroups()
  self.mapChallengeMissionGroup = self.bpMissionCfg:GetChallengeMissionGroups()
  self.mapConditionMissions = self.bpMissionCfg:GetConditionMissions()
end

function NewBattlePassMissionModel:SetGroupType(groupType)
  self.groupType = groupType
end

function NewBattlePassMissionModel:GetGroupType()
  return self.groupType
end

function NewBattlePassMissionModel:IsWeekGroup()
  return self.groupType == self.define.groupType.week
end

function NewBattlePassMissionModel:IsChallengeGroup()
  return self.groupType == self.define.groupType.challenge
end

function NewBattlePassMissionModel:GetMissionGroups()
  if self:IsWeekGroup() then
    return self.mapWeekMissionGroup
  end
  if self:IsChallengeGroup() then
    return self.mapChallengeMissionGroup
  end
end

function NewBattlePassMissionModel:GetGroupData(groupIndex)
  local group = self:GetMissionGroups()
  return group[groupIndex]
end

function NewBattlePassMissionModel:GetGroupCount()
  local group = self:GetMissionGroups()
  local count = 0
  for k, v in pairs(group) do
    count = count + 1
  end
  return count
end

function NewBattlePassMissionModel:GetSelGroupIdx()
  return self.curGroupIdx[self.groupType]
end

function NewBattlePassMissionModel:SetSelGroupIdx(groupIndex)
  if self.curGroupIdx[self.groupType] then
    self.curGroupIdx[self.groupType] = groupIndex
  end
end

function NewBattlePassMissionModel:GetSelGroupData()
  return self:GetGroupData(self:GetSelGroupIdx())
end

function NewBattlePassMissionModel:GetGroupMission(missionIdx)
  local group = self:GetSelGroupData()
  if not group.missionList then
    print("error:GetGroupMission group.missionList is nil! , " .. missionIdx)
  end
  if not group.missionList[missionIdx] then
    print("error:GetGroupMission group.missionList[missionIdx] is nil! , " .. missionIdx)
  end
  local missionData = group.missionList[missionIdx]
  return missionData
end

function NewBattlePassMissionModel:GetGroupMissionCount(groupIndex)
  local group = self:GetMissionGroups()
  if not group[groupIndex] then
    print("error:GetGroupMissionCount group[groupIndex] is nil! , " .. groupIndex)
    return 0
  end
  if not group[groupIndex].missionList then
    print("error:GetGroupMissionCount group[groupIndex].missionList is nil! , " .. groupIndex)
    return 0
  end
  return #group[groupIndex].missionList
end

function NewBattlePassMissionModel:isGroupLock(groupIndex)
  local group = self:GetMissionGroups()
  if not group[groupIndex] then
    return false
  end
  local openTime = group[groupIndex].openTime
  return openTime >= getServerNow()
end

function NewBattlePassMissionModel:GetMissionList(groupIndex)
  local group = self:GetMissionGroups()
  if not group[groupIndex] then
    return
  end
  return group[groupIndex].missionList
end

function NewBattlePassMissionModel:GetAdInfo()
  return self.data.AdInfo
end

function NewBattlePassMissionModel:updateShowTipVisible(bl)
  self.bShowMoreExpTip = not bl
end

function NewBattlePassMissionModel:isNeedShowTip()
  return self.bShowMoreExpTip
end
