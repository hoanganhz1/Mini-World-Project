if not class then
  return
end
class.define("TriggerDebug", {
  constructor = function(self, param)
    self.debug = param and param.debugToggle and true or false
    self.StartTime = os.time()
    self.logDatas = {}
    self.logIdx = 0
  end,
  isDebug = function(self)
    return self.debug
  end,
  setDebug = function(self, enable)
    self.debug = enable and true or false
  end,
  getLogData = function(self, logidx)
    if not self.debug then
      return
    end
    return self.logDatas[logidx]
  end,
  logTriggerBegin = function(self)
    if not self.debug then
      return
    end
    local newidx = self.logIdx + 1
    local curTime = os.time() - self.StartTime
    self.logIdx = newidx
    local logdata = {
      logidx = newidx,
      exetime = curTime,
      triggerid = "",
      event = {
        index = 0,
        rundata = {},
        otherparams = {}
      },
      condition = {},
      action = {},
      paramid = 0
    }
    self.logDatas[newidx] = logdata
    return newidx
  end,
  logTriggerEnd = function(self, logidx, valid)
    if not self.debug then
      return
    end
    valid = valid == nil or valid
    if not self:checkTriggerLogValid(logidx) then
      self.logDatas[logidx] = nil
      return
    end
    local logdata = self.logDatas[logidx]
    if valid and logdata then
      GameVM.Debug:commitLog(logidx, logdata)
    end
    self.logDatas[logidx] = nil
  end,
  checkTriggerLogValid = function(self, logidx)
    local logdata = self:getLogData(logidx)
    if not logdata then
      print("-- <checkTriggerLogValid> error! not found log!", logidx)
      return false
    end
    if not logdata.triggerid then
      print("-- <checkTriggerLogValid> error! log triggerid is error!", logidx, logdata.triggerid)
      return false
    end
    return true
  end,
  setTriggerid = function(self, logidx, triggerid)
    local logdata = self:getLogData(logidx)
    if logdata then
      logdata.triggerid = triggerid
    end
  end,
  setTriggerEvent = function(self, logidx, index)
    local event = self:getTriggerEvent(logidx)
    if event then
      event.index = index or 0
    end
  end,
  setTriggerEventParams = function(self, logidx, rundata)
    local event = self:getTriggerEvent(logidx)
    if event then
      event.rundata = rundata or {}
    end
  end,
  setTriggerOtherParams = function(self, logidx, otherparams)
    local event = self:getTriggerEvent(logidx)
    if event then
      event.otherparams = otherparams or {}
    end
  end,
  setTriggerConditionResult = function(self, logidx, index, result)
    local cell = self:getTriggerCondition(logidx, index)
    if cell then
      cell.result = result == nil or result
    end
  end,
  setTriggerActionResult = function(self, logidx, index, result)
    local cell = self:getTriggerAction(logidx, index)
    if cell then
      cell.result = result == nil or result
    end
  end,
  getTriggerEvent = function(self, logidx)
    local logdata = self:getLogData(logidx)
    if logdata then
      local event = logdata.event or {}
      logdata.event = event
      return event
    end
  end,
  getTriggerCondition = function(self, logidx, index)
    local logdata = self:getLogData(logidx)
    if logdata then
      local condition = logdata.condition or {}
      logdata.condition = condition
      for i = 1, index do
        condition[i] = condition[i] or {}
      end
      return condition[index]
    end
  end,
  getTriggerAction = function(self, logidx, index)
    local logdata = self:getLogData(logidx)
    if logdata then
      local action = logdata.action or {}
      logdata.action = action
      for i = 1, index do
        action[i] = action[i] or {}
      end
      return action[index]
    end
  end,
  ReportCondtionRunData = function(self, logidx, index, paramidx, val)
    local cell = self:getTriggerCondition(logidx, index)
    self:ReportRunData(cell, paramidx, val)
  end,
  ReportActionRunData = function(self, logidx, index, paramidx, val)
    local cell = self:getTriggerAction(logidx, index)
    self:ReportRunData(cell, paramidx, val)
  end,
  ReportRunData = function(self, cell, paramidx, val)
    if not cell then
      return
    end
    local rundata = cell.rundata or {}
    local idxtype = type(paramidx)
    if idxtype == "number" then
      rundata[paramidx] = val
    end
    cell.rundata = rundata
  end,
  setEventDebugInfo = function(self, logidx, param)
    self:setTriggerid(logidx, param.vcsid)
    self:setTriggerEvent(logidx, param.eventidx)
    self:setTriggerEventParams(logidx, param.eventparams or {})
    self:setTriggerOtherParams(logidx, param.curparams)
    self.logDatas[logidx].vcgid = param.vcgid
    self.logDatas[logidx].event.paramid = param.paramid
    local event = self.logDatas[logidx].event
    self.logDatas[logidx].condition = nil
    self.logDatas[logidx].action = nil
    self.logDatas[logidx].items = {}
    table.insert(self.logDatas[logidx].items, event)
    self.logDatas[logidx].event = nil
    GameVM.Debug:BreakInfo(param)
  end,
  setConditionDebugInfo = function(self, logidx, param)
    local logdata = self:getLogData(logidx)
    if logdata then
      local condition = {
        rundata = {}
      }
      for i = 1, 10 do
        if param["v" .. i] ~= nil then
          condition.rundata[i] = param["v" .. i]
        end
      end
      condition.paramid = param.paramid
      condition.result = param.cond
      if self.logDatas[logidx].items then
        table.insert(self.logDatas[logidx].items, condition)
      end
    end
    GameVM.Debug:BreakPoint(param)
  end,
  SetActionDebugInfo = function(self, logidx, param)
    local logdata = self:getLogData(logidx)
    if logdata then
      local action = {
        rundata = {}
      }
      for i = 1, 10 do
        if param["v" .. i] ~= nil then
          action.rundata[i] = param["v" .. i]
        end
      end
      action.paramid = param.paramid
      action.result = param.cond
      if self.logDatas[logidx].items then
        table.insert(self.logDatas[logidx].items, action)
      end
    end
    GameVM.Debug:BreakPoint(param)
  end,
  SetCustomFuncDebugInfo = function(self, logidx, param)
    local logdata = self:getLogData(logidx)
    if logdata then
      local func = {
        rundata = {}
      }
      func.rundata = param.args
      func.func = true
      func.paramid = param.customid
      if self.logDatas[logidx].items then
        table.insert(self.logDatas[logidx].items, func)
      end
    end
    GameVM.Debug:BreakPoint(param)
  end
}, class.Base)
