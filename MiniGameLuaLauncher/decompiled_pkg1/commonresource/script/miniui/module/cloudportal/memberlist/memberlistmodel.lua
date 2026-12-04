local MemberListModel = Class("MemberListModel", ClassList.UIBaseModel)

function MemberListModel:Create(param)
  return ClassList.MemberListModel.new(param)
end

function MemberListModel:Init(param)
  self.super:Init(param)
end

function MemberListModel:RefreshData()
  if self.playerList then
    self.recoverList = copy_table(self.playerList)
  else
    self.recoverList = GetInst("CloudPortalInterface"):GetMemberInfos()
  end
  self.playerList = {}
  if not ClientCurGame then
    return
  end
  if not ClientCurGame:isInGame() then
    return
  end
  local num = ClientCurGame:getNumPlayerBriefInfo()
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    local newbfInfo = {
      uin = briefInfo.uin,
      nickName = briefInfo.nickname
    }
    newbfInfo.model = briefInfo.model
    newbfInfo.frameid = briefInfo.frameid
    newbfInfo.customjson = briefInfo.customjson
    newbfInfo.accountSkinID = briefInfo.accountSkinID
    newbfInfo.status = self.define.mstatus.notInit
    if self.recoverList then
      self:recoverInfo(newbfInfo)
    end
    local index = #self.playerList + 1
    self.playerList[index] = newbfInfo
  end
end

function MemberListModel:recoverInfo(newInfo)
  for key, value in pairs(self.recoverList) do
    if value.uin == newInfo.uin then
      newInfo.times = value.times
      newInfo.status = value.status
    end
  end
end

function MemberListModel:OnTickBySec()
  local needReload = false
  for idx = 1, #self.playerList do
    local player = self.playerList[idx]
    if player.times and player.times > 0 then
      player.times = player.times - 1
      if player.times <= 0 then
        player.times = nil
        player.status = self.define.mstatus.notInit
        needReload = true
      end
    end
  end
  return needReload
end

function MemberListModel:SetPlayerStatus(uin, status)
  for idx = 1, #self.playerList do
    if self.playerList[idx].uin == uin then
      self.playerList[idx].status = status
      if status == self.define.mstatus.hadInvited then
        self.playerList[idx].times = self.define.intervals
      end
    end
  end
end

function MemberListModel:GetPlayerInfo(index)
  if self.playerList then
    return self.playerList[index]
  end
end

function MemberListModel:GetPlayerSize()
  local result = 0
  if self.playerList then
    result = #self.playerList
  end
  return result
end
