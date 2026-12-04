if not class then
  return
end
return class.define("SSMiniTimer2", {
  constructor = function(self)
  end,
  isExist = function(self, timerid)
    if SSMgrMiniTimer and timerid then
      local ok = SSMgrMiniTimer:IsExist(timerid)
      if ok then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  createTimer = function(self, name)
    if SSMgrMiniTimer and name then
      local timerinfo = {name = name}
      local timerid = SSMgrMiniTimer:NewTimer(timerinfo)
      if timerid then
        return ErrorCode.OK, timerid
      end
    end
    return ErrorCode.FAILED
  end,
  deleteTimer = function(self, timerid)
    if SSMgrMiniTimer and timerid then
      local ok = SSMgrMiniTimer:DelTimer(timerid)
      if ok then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  startBackwardTimer = function(self, timerid, intervalsec, repeated)
    if SSMgrMiniTimer then
      local ok = SSMgrMiniTimer:PlayBackward(timerid, intervalsec, repeated)
      if ok then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  startForwardTimer = function(self, timerid)
    if SSMgrMiniTimer and timerid then
      local ok = SSMgrMiniTimer:PlayForward(timerid)
      if ok then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  pauseTimer = function(self, timerid)
    if SSMgrMiniTimer and timerid then
      local ok = SSMgrMiniTimer:Pause(timerid)
      if ok then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  resumeTimer = function(self, timerid)
    if SSMgrMiniTimer and timerid then
      local ok = SSMgrMiniTimer:Resume(timerid)
      if ok then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  stopTimer = function(self, timerid)
    if SSMgrMiniTimer and timerid then
      local ok = SSMgrMiniTimer:Stop(timerid)
      if ok then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  changeTimerTime = function(self, timerid, second)
    if SSMgrMiniTimer and timerid then
      local ok = SSMgrMiniTimer:SetTimerSecond(timerid, second)
      if ok then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  getTimerTime = function(self, timerid)
    if SSMgrMiniTimer and timerid then
      local runtime = SSMgrMiniTimer:GetTimerTime(timerid)
      if runtime then
        return ErrorCode.OK, runtime
      end
    end
    return ErrorCode.FAILED
  end,
  showTimerTips = function(self, playersid, timerid, title, isShow)
    if SSMgrMiniTimer and type(playersid) == "table" and timerid then
      for _, playerid in ipairs(playersid) do
        if isShow then
          SSMgrMiniTimer:ShowTimerFrame(timerid, playerid, title)
        else
          SSMgrMiniTimer:HideTimerFrame(timerid, playerid)
        end
      end
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
