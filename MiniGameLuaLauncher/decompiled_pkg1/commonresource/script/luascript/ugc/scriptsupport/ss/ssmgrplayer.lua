if not SSMgrClassBase then
  assert(false)
  return
end
_G.SSMgrClassPlayer = SSMgrClassBase:Class()
SSMgrClassPlayer.__index = SSMgrClassPlayer
SSMgrClassPlayer._version = "1.0"
SSMgrClassPlayer.datapool = nil
SSMgrClassPlayer.onlines = nil
SSMgrClassPlayer.syncpool = nil
SSMgrClassPlayer.SYNCTYPE = {
  ENTER = 1,
  LEAVE = 2,
  UPDATE = 3,
  JOINTEAM = 4
}
SSMgrClassPlayer.PLAYERTYPE = {GAMER = 1, JUDGE = 2}

function SSMgrClassPlayer:Instance()
  local ins = SSMgrClassBase.Instance(self, "players.data")
  return ins
end

function SSMgrClassPlayer:InitData()
  self.datapool = {}
  self.onlines = {}
  self.syncpool = {}
  SSMgrClassBase.InitData(self)
end

function SSMgrClassPlayer:UpdatePlayerInfo(playerid)
  local player
  if WorldMgr and WorldMgr.getPlayerByUin then
    player = WorldMgr:getPlayerByUin(playerid)
  elseif CurWorld and CurWorld:getActorMgr() then
    player = CurWorld:getActorMgr():findPlayerByUin(playerid)
  end
  if not player then
    print("SS ERROR! mgr player, can not get playerinfo! playerid=", playerid)
    return false
  end
  local playername = player:getNickname()
  if not playername then
    print("SS ERROR! mgr player, can not get playername! playerid=", playerid)
    return false
  end
  local playerinfo = {id = playerid, name = playername}
  self.datapool[playerid] = playerinfo
  return true
end

function SSMgrClassPlayer:GetPlayer(playerid)
  return self.datapool[playerid]
end

function SSMgrClassPlayer:GetPlayerName(playerid)
  local playerinfo = self.datapool[playerid]
  if playerinfo then
    return playerinfo.name
  end
end

function SSMgrClassPlayer:SetPlayerOnline(playerid)
  if not self:UpdatePlayerInfo(playerid) then
    return
  end
  self.onlines[playerid] = true
  if SSMainManager then
    SSMainManager:OnPlayerEnter(playerid)
  end
end

function SSMgrClassPlayer:SetPlayerOffline(playerid)
  self.onlines[playerid] = nil
  if SSMainManager then
    SSMainManager:OnPlayerLeave(playerid)
  end
end

function SSMgrClassPlayer:GetPlayerOnline(playerid)
  return self.onlines[playerid] or false
end

function SSMgrClassPlayer:Tick()
  if not next(self.syncpool) then
    return
  end
  for _, data in ipairs(self.syncpool) do
    local synctype = data.synctype
    local playerid = data.playerid
    if synctype == SSMgrClassPlayer.SYNCTYPE.ENTER then
      self:SetPlayerOnline(playerid)
    elseif synctype == SSMgrClassPlayer.SYNCTYPE.LEAVE then
      self:SetPlayerOffline(playerid)
    elseif synctype == SSMgrClassPlayer.SYNCTYPE.UPDATE then
      self:UpdatePlayerInfo(playerid)
    elseif synctype == SSMgrClassPlayer.SYNCTYPE.JOINTEAM then
    end
  end
  self.syncpool = {}
end

function SSMgrClassPlayer:OnPlayerEnter(playerid)
  playerid = tonumber(playerid)
  if playerid and 0 < playerid then
    local data = {
      synctype = SSMgrClassPlayer.SYNCTYPE.ENTER,
      playerid = playerid
    }
    table.insert(self.syncpool, data)
  end
end

function SSMgrClassPlayer:OnPlayerLeave(playerid)
  playerid = tonumber(playerid)
  if playerid and 0 < playerid then
    local data = {
      synctype = SSMgrClassPlayer.SYNCTYPE.LEAVE,
      playerid = playerid
    }
    table.insert(self.syncpool, data)
  end
end

function SSMgrClassPlayer:OnPlayerUpdate(playerid)
  playerid = tonumber(playerid)
  if playerid and 0 < playerid then
    local data = {
      synctype = SSMgrClassPlayer.SYNCTYPE.UPDATE,
      playerid = playerid
    }
    table.insert(self.syncpool, data)
  end
end

function SSMgrClassPlayer:OnPlayerJoinTeam(playerid, teamid)
  playerid = tonumber(playerid)
  if playerid and 0 < playerid then
    local data = {
      synctype = SSMgrClassPlayer.SYNCTYPE.JOINTEAM,
      playerid = playerid
    }
    table.insert(self.syncpool, data)
  end
end
