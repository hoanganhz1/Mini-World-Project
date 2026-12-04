if not class then
  return
end
local MAX_GAME_TEAMS = 7
return class.define("Team", {
  getNumTeam = function(self)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED, 0
    end
    if ClientCurGame then
      local num = ClientCurGame:getNumTeam()
      return ErrorCode.OK, num
    end
    return ErrorCode.FAILED, 0
  end,
  getTeamPlayerNum = function(self, teamid, alive)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED
    end
    teamid = tonumber(teamid) or -1
    alive = tonumber(alive) or -1
    if teamid and (teamid < 0 or teamid >= MAX_GAME_TEAMS) then
      return ErrorCode.FAILED
    end
    if ClientCurGame then
      local size = ClientCurGame:requireArrayOfPlayers(teamid, alive)
      return ErrorCode.OK, size
    end
    return ErrorCode.FAILED
  end,
  getTeamPlayers = function(self, teamid, alive)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED
    end
    teamid = tonumber(teamid) or -1
    alive = tonumber(alive) or -1
    if teamid and (teamid < 0 or teamid >= MAX_GAME_TEAMS) then
      return ErrorCode.FAILED
    end
    if ClientCurGame then
      local size = ClientCurGame:requireArrayOfPlayers(teamid, alive)
      local array = {}
      local num = 0
      for i = 1, size do
        local player = ClientCurGame:getIthPlayerInArray(i - 1)
        if player then
          num = num + 1
          array[num] = player:getUin()
        end
      end
      return ErrorCode.OK, num, array
    end
    return ErrorCode.FAILED
  end,
  randomTeamPlayer = function(self, teamid, alive)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED
    end
    teamid = tonumber(teamid) or -1
    alive = tonumber(alive) or -1
    if teamid and (teamid < 0 or teamid >= MAX_GAME_TEAMS) then
      return ErrorCode.FAILED
    end
    if ClientCurGame then
      local player = ClientCurGame:getRandomPlayer(teamid, alive)
      if player then
        local uin = player:getUin()
        return ErrorCode.OK, uin
      end
    end
    return ErrorCode.FAILED
  end,
  setTeamScore = function(self, teamid, score)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED
    end
    teamid = tonumber(teamid)
    if teamid and (teamid < 0 or teamid >= MAX_GAME_TEAMS) then
      return ErrorCode.FAILED
    end
    score = tonumber(score)
    if score == nil then
      return ErrorCode.FAILED
    end
    if ClientCurGame then
      ClientCurGame:setTeamScore(teamid, score)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getTeamScore = function(self, teamid)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED
    end
    teamid = tonumber(teamid)
    if teamid and (teamid < 0 or teamid >= MAX_GAME_TEAMS) then
      return ErrorCode.FAILED
    end
    if ClientCurGame then
      local score = ClientCurGame:getTeamScore(teamid)
      return ErrorCode.OK, score
    end
    return ErrorCode.FAILED
  end,
  addTeamScore = function(self, teamid, score)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED
    end
    teamid = tonumber(teamid)
    if teamid < 0 or teamid >= MAX_GAME_TEAMS then
      return ErrorCode.FAILED
    end
    score = tonumber(score)
    if score == nil then
      return ErrorCode.FAILED
    end
    if WorldMgr then
      local GameMakerMgr = WorldMgr:getGameMakerManager()
      if GameMakerMgr then
        GameMakerMgr:addTeamScore(teamid, score)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  setTeamResults = function(self, teamid, result)
    teamid = tonumber(teamid)
    if teamid and (teamid < 0 or teamid >= MAX_GAME_TEAMS) then
      return ErrorCode.FAILED
    end
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED
    end
    local tdata = {
      teamid = teamid,
      result = result or 0
    }
    local ret = ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.TEAM_RESULTS, tdata)
    if ret then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getTeamResults = function(self, teamid)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED
    end
    teamid = tonumber(teamid)
    if teamid and (teamid < 0 or teamid >= MAX_GAME_TEAMS) then
      return ErrorCode.FAILED
    end
    if ClientCurGame then
      local teamresult = ClientCurGame:getTeamResults(teamid)
      return ErrorCode.OK, teamresult
    end
    return ErrorCode.FAILED
  end,
  setTeamPlayersResults = function(self, teamid, result)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED
    end
    teamid = tonumber(teamid)
    if teamid and (teamid < 0 or teamid >= MAX_GAME_TEAMS) then
      return ErrorCode.FAILED
    end
    result = tonumber(result)
    if result == nil then
      return ErrorCode.FAILED
    end
    if ClientCurGame then
      ClientCurGame:setPlayersResults(teamid, result)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  setTeamDieTimes = function(self, teamid, times)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED
    end
    teamid = tonumber(teamid)
    if teamid and (teamid < 0 or teamid >= MAX_GAME_TEAMS) then
      return ErrorCode.FAILED
    end
    times = tonumber(times)
    if times == nil then
      return ErrorCode.FAILED
    end
    if WorldMgr then
      local GameMakerMgr = WorldMgr:getGameMakerManager()
      if GameMakerMgr then
        GameMakerMgr:setTeamDieTimes(teamid, times)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getTeamDieTimes = function(self, teamid)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FALIED
    end
    local times = 0
    teamid = tonumber(teamid)
    if teamid and (teamid < 0 or teamid >= MAX_GAME_TEAMS) then
      return ErrorCode.FAILED
    end
    if WorldMgr then
      local GameMakerMgr = WorldMgr:getGameMakerManager()
      if GameMakerMgr then
        times = GameMakerMgr:getTeamDieTimes(teamid)
        return ErrorCode.OK, times
      end
    end
    return ErrorCode.FALIED
  end,
  addTeamDieTimes = function(self, teamid)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FAILED
    end
    teamid = tonumber(teamid)
    if teamid and (teamid < 0 or teamid >= MAX_GAME_TEAMS) then
      return ErrorCode.FAILED
    end
    if WorldMgr then
      local GameMakerMgr = WorldMgr:getGameMakerManager()
      if GameMakerMgr then
        GameMakerMgr:addTeamDieTimes(teamid)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  changePlayerTeam = function(self, uin, teamid)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FAILED
    end
    teamid = tonumber(teamid)
    uin = tonumber(uin)
    if teamid and (teamid <= 0 or teamid >= MAX_GAME_TEAMS) and teamid ~= 999 then
      return ErrorCode.FAILED
    end
    if ClientCurGame and uin and 0 < uin and ClientCurGame:changePlayerTeam(uin, teamid) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getTeamCreatures = function(self, teamid)
    if SSMgrGameMode and SSMgrGameMode:isAdventureMode() then
      return ErrorCode.FAILED, {}
    end
    teamid = tonumber(teamid)
    if teamid and (teamid < 0 or teamid >= MAX_GAME_TEAMS) then
      return ErrorCode.FAILED
    end
    if CurWorld and CurWorld:getActorMgr() then
      local num = CurWorld:getActorMgr():getTeamAllMobs(teamid)
      if 0 < num then
        local objid, list = -1, {}
        for i = 1, num do
          objid = CurWorld:getActorMgr():getTeamMobByIndex(i - 1)
          table.insert(list, objid)
        end
        return ErrorCode.OK, list
      end
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
