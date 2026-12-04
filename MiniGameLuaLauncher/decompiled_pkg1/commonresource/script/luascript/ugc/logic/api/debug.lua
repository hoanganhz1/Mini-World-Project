if not class then
  return
end
return class.define("ApiDebug", {
  constructor = function(self)
    self.Mini = wrapper.stub
  end,
  commitLog = function(self, logidx, logdata, errorFlag)
    return self.Mini.debug.commitLog(logidx, logdata, errorFlag)
  end,
  BreakInfo = function(self, info)
  end,
  BreakPoint = function(self, logdata)
  end,
  __Resume = function(self, co)
  end
}, class.Base)
