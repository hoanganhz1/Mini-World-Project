local PlayerGroupAction = ClassEx("PlayerGroupAction", ClassList.TestCaseBase)

function PlayerGroupAction:createGroup()
  local playerids = {}
  playerids[1] = self.playerid
  local ret, groupId = GameVM.PlayerGroup:createGroup(playerids)
  if ret == ErrorCode.OK and groupId then
    self:Log("createGroupState: true")
  else
    self:Log("createGroupState: false")
    self:SetIsSuccessEx(false)
  end
  GameVM.PlayerGroup:destroyGroup(groupId)
  threadpool:wait(1)
  local ret1 = GameVM.Trigger.PlayerGroupIns:addPlayerToGroup(self.playerid, groupId)
  if ret1 == false then
    self:Log("destroyGroupState: true")
  else
    self:Log("destroyGroupState: false\229\143\175\232\131\189\230\152\175\229\188\130\230\173\165\229\175\188\232\135\180")
    self:SetIsSuccessEx(false)
  end
  local ret3, groupId2 = GameVM.PlayerGroup:createGroupForTemp(playerids)
  local ret2 = GameVM.Trigger.PlayerGroupIns:addPlayerToGroup(self.playerid, groupId2)
  if ret2 == true then
    self:Log("createGroupForTempState: true")
  else
    self:Log("createGroupForTempState: false")
    self:SetIsSuccessEx(false)
  end
end

function PlayerGroupAction:addPlayerToGroup()
  local flag = GameVM.Trigger.PlayerGroupIns:addPlayerToGroup(self.playerid, self.pgroupid)
  if flag then
    if GameVM.Trigger.PlayerGroupIns:IsPlayerInGroup(self.playerid, self.pgroupid) then
      self:Log("addPlayerToGroupState: true")
    else
      self:Log("addPlayerToGroupState: false")
      self:SetIsSuccessEx(false)
    end
  end
  local flag2 = GameVM.Trigger.PlayerGroupIns:removePlayerFromGroup(self.playerid, self.pgroupid)
  if flag2 then
    if GameVM.Trigger.PlayerGroupIns:IsPlayerInGroup(self.playerid, self.pgroupid) then
      self:Log("removePlayerFromGroupState: false")
      self:SetIsSuccessEx(false)
    else
      self:Log("removePlayerFromGroupState: true")
    end
  end
end

function PlayerGroupAction:clearPlayerGroup()
  local flag = GameVM.Trigger.PlayerGroupIns:addPlayerToGroup(self.playerid, self.pgroupid)
  if flag then
    local flag2 = GameVM.Trigger.PlayerGroupIns:clearPlayerGroup(self.pgroupid)
    if flag2 then
      local num = GameVM.Trigger.PlayerGroupIns:getPlayerNum(self.pgroupid)
      if num == 0 then
        self:Log("clearPlayerGroupState: true")
      else
        self:Log("clearPlayerGroupState: false")
        self:SetIsSuccessEx(false)
      end
    end
  end
end

function PlayerGroupAction:execTriggerWithGroup()
end

function PlayerGroupAction:getPlayerNum()
  local num = GameVM.Trigger.PlayerGroupIns:getPlayerNum()
  if num == 0 then
    self:Log("getPlayerNumState: true")
  else
    self:Log("getPlayerNumState: false")
    self:SetIsSuccessEx(false)
  end
end

function PlayerGroupAction:getPlayerIdx()
  local flag = GameVM.Trigger.PlayerGroupIns:addPlayerToGroup(self.playerid, self.pgroupid)
  if flag then
    local index = GameVM.Trigger.PlayerGroupIns:getPlayerIdx(self.pgroupid, self.playerid)
    if index == nil then
      self:Log("getPlayerIdxState: false")
      self:SetIsSuccessEx(false)
    else
      self:Log("getPlayerIdxState: true")
    end
  end
end

function PlayerGroupAction:setPlayerByIdx()
  local flag = GameVM.Trigger.PlayerGroupIns:setPlayerByIdx(self.pgroupid, 1, self.playerid)
  self:Log("setPlayerByIdxState:", tostring(flag))
  self:SetIsSuccessEx(flag)
end

function PlayerGroupAction:getPlayerByIdx()
  local index = GameVM.Trigger.PlayerGroupIns:getPlayerIdx(self.pgroupid, self.playerid)
  if index then
    local playerid = GameVM.Trigger.PlayerGroupIns:getPlayerByIdx(self.pgroupid, index)
    if playerid == self.playerid then
      self:Log("getPlayerByIdxState: true")
    else
      self:Log("getPlayerByIdxState: false")
      self:SetIsSuccessEx(false)
    end
  end
end

function PlayerGroupAction:IsPlayerInGroup()
  local flag = GameVM.Trigger.PlayerGroupIns:IsPlayerInGroup(self.playerid, self.pgroupid)
  self:Log("IsPlayerInGroupState:", tostring(flag))
  self:SetIsSuccessEx(flag)
end

function PlayerGroupAction:getAllPlayers()
  local players = GameVM.Trigger.PlayerGroupIns:getAllPlayers(self.pgroupid)
  if players[1] == self.playerid then
    self:Log("getAllPlayersState: true")
  else
    self:Log("getAllPlayersState: false")
    self:SetIsSuccessEx(false)
  end
end

function PlayerGroupAction:randomPlayer()
  local players = GameVM.Trigger.PlayerGroupIns:randomPlayer(self.pgroupid)
  if players == self.playerid then
    self:Log("randomPlayerState: true")
  else
    self:Log("randomPlayerState: false")
    self:SetIsSuccessEx(false)
  end
end

function PlayerGroupAction:OnStart()
  self.playerid = GameVM.Trigger.Player:getHost()
  self.pgroupid = GameVM.Trigger.PlayerGroupIns:createTempGroup()
  if self.pgroupid then
    self:Log("createTempGroupState: true")
    self:addPlayerToGroup()
    self:clearPlayerGroup()
    self:getPlayerNum()
    self:getPlayerIdx()
    self:setPlayerByIdx()
    self:getPlayerByIdx()
    self:IsPlayerInGroup()
    self:getAllPlayers()
    self:randomPlayer()
    self:createGroup()
  else
    self:Log("createTempGroupState: false")
    self:SetIsSuccessEx(false)
  end
end
