if not class then
  return
end
return class.define("ApiPlayerGroup", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  createGroup = function(self, playerids)
    return self.Mini.playergroup2.createGroup(playerids)
  end,
  destroyGroup = function(self, pgroupid)
    return self.Mini.playergroup2.destroyGroup(pgroupid)
  end,
  createGroupForTemp = function(self, playerids)
    return self.Mini.playergroup2.createGroupForTemp(playerids)
  end,
  createGroupWithPlayerId = function(self, playerid, groupid)
    return ErrorCode.FAILED
  end,
  createGroupsWithPlayerId = function(self, playerid, groups)
    return ErrorCode.FAILED
  end,
  resetGroupData = function(self, owid, reset)
    return ErrorCode.FAILED
  end,
  loadArchive = function(self, owid, reset)
    return ErrorCode.FAILED
  end,
  addPlayerToGroup = function(self, playerid, pgroupid)
    return self.Mini.playergroup2.addObjToGroup(playerid, pgroupid)
  end,
  removePlayerFromGroup = function(self, playerid, pgroupid)
    return self.Mini.playergroup2.removeObjFromGroup(playerid, pgroupid)
  end,
  clearPlayerGroup = function(self, pgroupid)
    return self.Mini.playergroup2.clearObjGroup(pgroupid)
  end,
  execTriggerWithGroup = function(self, pgroupid, triggerid, isOff)
    return ErrorCode.FAILED
  end,
  getPlayerNum = function(self, pgroupid)
    return self.Mini.playergroup2.getObjNum(pgroupid)
  end,
  getPlayerIdx = function(self, pgroupid, playerid)
    return self.Mini.playergroup2.getObjIdx(pgroupid, playerid)
  end,
  getPlayerByIdx = function(self, pgroupid, index)
    return self.Mini.playergroup2.getObjByIdx(pgroupid, index)
  end,
  setPlayerByIdx = function(self, pgroupid, index, playerid)
    return self.Mini.playergroup2.setObjByIdx(pgroupid, index, playerid)
  end,
  isPlayerInGroup = function(self, playerid, cgroupid)
    return self.Mini.playergroup2.isObjInGroup(playerid, cgroupid)
  end,
  getAllPlayers = function(self, pgroupid)
    return self.Mini.playergroup2.getAllObjs(pgroupid)
  end,
  randomPlayer = function(self, pgroupid)
    return self.Mini.playergroup2.randomObj(pgroupid)
  end,
  changPlayerMoveType = function(self, objid, moveType)
    return self.Mini.player.changPlayerMoveType(objid, moveType)
  end
}, class.Base)
