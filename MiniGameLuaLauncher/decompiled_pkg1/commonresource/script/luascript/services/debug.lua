if not class then
  return
end
return class.define("SSDebug", {
  commitLog = function(self, logidx, logdata, errorFlag)
    if ScriptSupportDebug then
      ScriptSupportDebug:addLog(logidx, logdata, errorFlag)
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  BreakInfo = function(self, info)
    if VisualCodeDebugData then
      return VisualCodeDebugData:setCurTrigger(info)
    end
  end,
  BreakPoint = function(self, logdata)
    if VisualCodeDebugData then
      return VisualCodeDebugData:setBreakInfo(logdata)
    end
  end
}, class.ServiceBase)
