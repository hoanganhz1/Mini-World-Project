if not class then
  return
end
return class.define("ApiTeam", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  getNumTeam = function(self)
    return self.Mini.team.getNumTeam()
  end,
  getTeamPlayerNum = function(self, teamid, alive)
    return self.Mini.team.getTeamPlayerNum(teamid, alive)
  end,
  getTeamPlayers = function(self, teamid, alive)
    return self.Mini.team.getTeamPlayers(teamid, alive)
  end,
  randomTeamPlayer = function(self, teamid, alive)
    return self.Mini.team.randomTeamPlayer(teamid, alive)
  end,
  getTeamCreatures = function(self, teamid)
    return self.Mini.team.getTeamCreatures(teamid)
  end,
  setTeamScore = function(self, teamid, score)
    return self.Mini.team.setTeamScore(teamid, score)
  end,
  getTeamScore = function(self, teamid)
    return self.Mini.team.getTeamScore(teamid)
  end,
  addTeamScore = function(self, teamid, score)
    return self.Mini.team.addTeamScore(teamid, score)
  end,
  setTeamResults = function(self, teamid, result)
    return self.Mini.team.setTeamResults(teamid, result)
  end,
  getTeamResults = function(self, teamid)
    return self.Mini.team.getTeamResults(teamid)
  end,
  setTeamPlayersResults = function(self, teamid, result)
    return ErrorCode.FAILED
  end,
  setTeamDieTimes = function(self, teamid, times)
    return self.Mini.team.setTeamDieTimes(teamid, times)
  end,
  getTeamDieTimes = function(self, teamid)
    return self.Mini.team.getTeamDieTimes(teamid)
  end,
  addTeamDieTimes = function(self, teamid)
    return self.Mini.team.addTeamDieTimes(teamid)
  end,
  changePlayerTeam = function(self, playerid, teamid)
    return self.Mini.team.changePlayerTeam(playerid, teamid)
  end
}, class.Base)
