if not class then
  return
end
class.define("TriggerTimer", {
  constructor = function(self)
  end,
  createTimer = function(self, name, owid, isprivate)
    return GameVM.MiniTimer:createTimer(name, owid, isprivate)
  end,
  deleteTimer = function(self, timerid)
    return GameVM.MiniTimer:deleteTimer(timerid)
  end,
  startBackwardTimer = function(self, timerid, intervalsec, repeated)
    return GameVM.MiniTimer:startBackwardTimer(timerid, intervalsec, repeated)
  end,
  startForwardTimer = function(self, timerid)
    return GameVM.MiniTimer:startForwardTimer(timerid)
  end,
  pauseTimer = function(self, timerid)
    return GameVM.MiniTimer:pauseTimer(timerid)
  end,
  resumeTimer = function(self, timerid)
    return GameVM.MiniTimer:resumeTimer(timerid)
  end,
  stopTimer = function(self, timerid)
    return GameVM.MiniTimer:stopTimer(timerid)
  end,
  changeTimerTime = function(self, timerid, interval)
    return GameVM.MiniTimer:changeTimerTime(timerid, interval)
  end,
  getTimerTime = function(self, timerid)
    local ret, value = GameVM.MiniTimer:getTimerTime(timerid)
    if ret == ErrorCode.OK then
      return value
    end
  end,
  showTimerTips = function(self, pgroupid, timerid, content)
    local arrplayers = GameVM.Trigger.PlayerGroup:getAllPlayers(pgroupid)
    if arrplayers then
      GameVM.MiniTimer:showTimerTips(arrplayers, timerid, content, true)
    end
  end,
  hideTimerTips = function(self, pgroupid, timerid)
    local arrplayers = GameVM.Trigger.PlayerGroup:getAllPlayers(pgroupid)
    if arrplayers then
      GameVM.MiniTimer:showTimerTips(arrplayers, timerid, "", false)
    end
  end
}, class.Base)
