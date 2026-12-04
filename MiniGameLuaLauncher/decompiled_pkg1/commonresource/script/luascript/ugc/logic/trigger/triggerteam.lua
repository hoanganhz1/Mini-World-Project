if not class then
  return
end
class.define("TriggerTeam", {
  attrGet = {
    [TEAMATTR.PLAYER_NUM] = {
      "Team",
      "getTeamPlayerNum"
    },
    [TEAMATTR.SCORE] = {
      "Team",
      "getTeamScore"
    }
  },
  attrSet = {
    [TEAMATTR.SCORE] = {
      "Team",
      "setTeamScore"
    }
  },
  constructor = function(self)
  end,
  getTeamAttr = function(self, teamid, attrtype)
    local servicename, funcname = unpack(self.attrGet[attrtype])
    local service = GameVM[servicename]
    if service then
      local func = service[funcname]
      if func then
        local ret, value = func(service, teamid)
        if ret == ErrorCode.OK then
          return value
        end
      end
    end
  end,
  setTeamAttr = function(self, teamid, attrtype, value)
    local servicename, funcname = unpack(self.attrSet[attrtype])
    local service = GameVM[servicename]
    if service then
      local func = service[funcname]
      if func then
        local ret = func(service, teamid, value)
        if ret == ErrorCode.OK then
          return true
        end
      end
    end
  end,
  getRankTeam = function(self, ranking)
  end,
  getTeamPlayers = function(self, teamid)
    local ret, num, arr = GameVM.Team:getTeamPlayers(teamid)
    if ret ~= ErrorCode.OK then
      return
    end
    return GameVM.Trigger.PlayerGroup:createTempGroup(arr)
  end,
  getTeamCreatures = function(self, teamid)
    local ret, arr = GameVM.Team:getTeamCreatures(teamid)
    if ret ~= ErrorCode.OK then
      return
    end
    return GameVM.Trigger.CreatureGroup:createTempGroup(arr)
  end
}, class.Base)
class.define("TriggerTeamVar", {
  constructor = function(self, teamid, attr)
    self.teamid = teamid
    self.attr = attr
  end,
  AttrData = {
    get = function(self)
      if self.teamid and self.attr then
        return GameVM.Trigger.Team:getTeamAttr(self.teamid, self.attr)
      end
    end,
    set = function(self, val)
      if self.teamid and self.attr then
        GameVM.Trigger.Team:setTeamAttr(self.teamid, self.attr, val)
      end
    end
  }
}, class.Base)
