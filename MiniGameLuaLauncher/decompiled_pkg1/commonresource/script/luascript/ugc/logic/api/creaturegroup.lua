if not class then
  return
end
return class.define("ApiCreatureGroup", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  createGroup = function(self, creatureids)
    return self.Mini.creaturegroup2.createGroup(creatureids)
  end,
  destroyGroup = function(self, cgroupid)
    return self.Mini.creaturegroup2.destroyGroup(cgroupid)
  end,
  createGroupForTemp = function(self, creatureids)
    return self.Mini.creaturegroup2.createGroupForTemp(creatureids)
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
  addCreatureToGroup = function(self, cobjid, cgroupid)
    return self.Mini.creaturegroup2.addObjToGroup(cobjid, cgroupid)
  end,
  removeCreatureFromGroup = function(self, cobjid, cgroupid)
    return self.Mini.creaturegroup2.removeObjFromGroup(cobjid, cgroupid)
  end,
  clearCreatureGroup = function(self, cgroupid)
    return self.Mini.creaturegroup2.clearObjGroup(cgroupid)
  end,
  execTriggerWithGroup = function(self, cgroupid, trigger, isOff)
    return ErrorCode.FAILED
  end,
  getCreatureNum = function(self, cgroupid)
    return self.Mini.creaturegroup2.getObjNum(cgroupid)
  end,
  getCreatureIdx = function(self, cgroupid, cobjid)
    return self.Mini.creaturegroup2.getObjIdx(cgroupid, cobjid)
  end,
  getCreatureByIdx = function(self, cgroupid, index)
    return self.Mini.creaturegroup2.getObjByIdx(cgroupid, index)
  end,
  setCreatureByIdx = function(self, cgroupid, index, cobjid)
    return self.Mini.creaturegroup2.setObjByIdx(cgroupid, index, cobjid)
  end,
  isCreatureInGroup = function(self, cobjid, cgroupid)
    return self.Mini.creaturegroup2.isObjInGroup(cobjid, cgroupid)
  end,
  getAllCreatures = function(self, cgroupid)
    return self.Mini.creaturegroup2.getAllObjs(cgroupid)
  end,
  randomCreature = function(self, cgroupid)
    return self.Mini.creaturegroup2.randomObj(cgroupid)
  end
}, class.Base)
