if not class then
  return
end
class.define("TriggerPlayerGroup", {
  constructor = function(self)
  end,
  makeObjGroupEx = function(self)
    local ins = {}
    setmetatable(ins, {
      __index = function(t, key)
        local objmgr = GameVM.Trigger.Player
        local objgroupins = GameVM.Trigger.PlayerGroupIns
        if not objmgr or not objgroupins then
          return nil
        end
        local func = objgroupins[key]
        if func then
          return function(t, ...)
            return func(objgroupins, ...)
          end
        end
        func = objmgr[key]
        if func then
          return function(t, groupid, ...)
            local arrobjs = objgroupins:getAllPlayers(groupid)
            if arrobjs then
              for _, objid in pairs(arrobjs) do
                func(objmgr, objid, ...)
              end
            end
          end
        end
      end
    })
    return ins
  end,
  createTempGroup = function(self, arr)
    arr = arr or {}
    local ret, pgroupid = GameVM.PlayerGroup:createGroupForTemp(arr)
    if ret == ErrorCode.OK then
      return pgroupid
    end
  end,
  addPlayerToGroup = function(self, playerid, pgroupid)
    local ret = GameVM.PlayerGroup:addPlayerToGroup(playerid, pgroupid)
    if ret == ErrorCode.OK then
      return true
    end
    return false
  end,
  removePlayerFromGroup = function(self, playerid, pgroupid)
    local ret = GameVM.PlayerGroup:removePlayerFromGroup(playerid, pgroupid)
    if ret == ErrorCode.OK then
      return true
    end
    return false
  end,
  clearPlayerGroup = function(self, pgroupid)
    local ret = GameVM.PlayerGroup:clearPlayerGroup(pgroupid)
    if ret == ErrorCode.OK then
      return true
    end
    return false
  end,
  execTriggerWithGroup = function(self, pgroupid, triggerid, toggle, data)
    local allPlayers = self:getAllPlayers(pgroupid)
    if allPlayers and 0 < #allPlayers then
      local newdata = data and copy_table(data) or {}
      newdata.curparams = newdata.curparams or {}
      for idx = 1, #allPlayers do
        local playerid = allPlayers[idx]
        newdata.curparams.TriggerByPlayer = playerid
        GameVM.Trigger:exeTrigger(triggerid, toggle, newdata)
      end
    end
  end,
  getPlayerNum = function(self, pgroupid)
    local ret, num = GameVM.PlayerGroup:getPlayerNum(pgroupid)
    if ret == ErrorCode.OK then
      return num
    end
    return 0
  end,
  getPlayerIdx = function(self, pgroupid, playerid)
    local ret, idx = GameVM.PlayerGroup:getPlayerIdx(pgroupid, playerid)
    if ret == ErrorCode.OK then
      return idx
    end
    return nil
  end,
  getPlayerByIdx = function(self, pgroupid, index)
    local ret, playerid = GameVM.PlayerGroup:getPlayerByIdx(pgroupid, index)
    if ret == ErrorCode.OK then
      return playerid
    end
    return nil
  end,
  setPlayerByIdx = function(self, pgroupid, index, playerid)
    local result = GameVM.PlayerGroup:setPlayerByIdx(pgroupid, index, playerid)
    if result == ErrorCode.OK then
      return true
    end
    return false
  end,
  IsPlayerInGroup = function(self, playerid, pgroupid)
    local ret = GameVM.PlayerGroup:isPlayerInGroup(playerid, pgroupid)
    if ret == ErrorCode.OK then
      return true
    end
    return false
  end,
  getAllPlayers = function(self, pgroupid)
    local ret, players = GameVM.PlayerGroup:getAllPlayers(pgroupid)
    if ret == ErrorCode.OK then
      return players
    end
    return nil
  end,
  randomPlayer = function(self, pgroupid)
    local ret, playerid = GameVM.PlayerGroup:randomPlayer(pgroupid)
    if ret == ErrorCode.OK then
      return playerid
    end
    return nil
  end
}, class.Base)
class.define("TriggerPGroupVar", {
  constructor = function(self, pgroupid, no)
    self.pgroupid = pgroupid
    self.no = no
  end,
  NOPlayer = {
    get = function(self)
      if self.pgroupid and self.no then
        return GameVM.Trigger.PlayerGroup:getPlayerByIdx(self.pgroupid, self.no)
      end
    end,
    set = function(self, val)
      if self.pgroupid and self.no then
        GameVM.Trigger.PlayerGroup:setPlayerByIdx(self.pgroupid, self.no, val)
      end
    end
  }
}, class.Base)
