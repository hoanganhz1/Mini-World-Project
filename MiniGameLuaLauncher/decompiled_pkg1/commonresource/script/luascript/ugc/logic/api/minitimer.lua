if not class then
  return
end
return class.define("ApiMiniTimer", {
  constructor = function(self)
    self.wrapper = wrapper
    self.Mini = self.wrapper.stub
  end,
  transPlayersid = function(self, playerids)
    if playerids == nil then
      if World then
        local ok, num, arr = GameVM.World:getAllPlayers(-1)
        if ok == ErrorCode.OK then
          playerids = arr
        end
      end
      if playerids == nil then
        return ErrorCode.FAILED
      end
    elseif type(playerids) ~= "table" then
      playerids = tonumber(playerids)
      if playerids then
        playerids = {playerids}
      else
        return ErrorCode.FAILED
      end
    end
    return ErrorCode.OK, playerids
  end,
  updateTick = function(self)
    return ErrorCode.FAILED
  end,
  loadTimerCache = function(self, owid, reset)
    return ErrorCode.FAILED
  end,
  saveTimerCache = function(self, owid)
    return ErrorCode.FAILED
  end,
  exitGame = function(self, owid)
    return ErrorCode.FAILED
  end,
  isExist = function(self, id)
    return self.Mini.minitimer2.isExist(id)
  end,
  createTimer = function(self, name)
    if not name then
      return ErrorCode.FAILED
    end
    name = tostring(name)
    return self.Mini.minitimer2.createTimer(name)
  end,
  createTimerWithParentID = function(self, id, owid)
    return ErrorCode.FAILED
  end,
  deleteTimer = function(self, id)
    return self.Mini.minitimer2.deleteTimer(id)
  end,
  startBackwardTimer = function(self, id, interval, repeated)
    return self.Mini.minitimer2.startBackwardTimer(id, interval, repeated)
  end,
  startForwardTimer = function(self, id)
    return self.Mini.minitimer2.startForwardTimer(id)
  end,
  pauseTimer = function(self, id)
    return self.Mini.minitimer2.pauseTimer(id)
  end,
  resumeTimer = function(self, id)
    return self.Mini.minitimer2.resumeTimer(id)
  end,
  stopTimer = function(self, id)
    return self.Mini.minitimer2.stopTimer(id)
  end,
  changeTimeInterval = function(self, id, interval)
    return ErrorCode.FAILED
  end,
  changeTimerTime = function(self, id, curtime)
    return self.Mini.minitimer2.changeTimerTime(id, curtime)
  end,
  getTimerTime = function(self, id)
    return self.Mini.minitimer2.getTimerTime(id)
  end,
  showTimerTips = function(self, playerids, timerid, text, show)
    return self.Mini.minitimer2.showTimerTips(playerids, timerid, text, show)
  end,
  showTimerWnd = function(self, playerids, timerid, title)
    local ok, playerids = self:transPlayersid(playerids)
    if ok ~= ErrorCode.OK then
      return ErrorCode.FAILED
    end
    return self:showTimerTips(playerids, timerid, title, true)
  end,
  hideTimerWnd = function(self, playerids, timerid)
    local ok, playerids = self:transPlayersid(playerids)
    if ok ~= ErrorCode.OK then
      return ErrorCode.FAILED
    end
    return self:showTimerTips(playerids, timerid, nil, false)
  end
}, class.Base)
