local eventMgr = Class("eventMgr")
local instance

function eventMgr:GetInst()
  if instance == nil then
    instance = ClassList.eventMgr.instance()
  end
  return instance
end

function eventMgr:Init()
  self.mObjHandlers = {}
  self.mDelayDispatchEvents = {}
  self.schedulerKey = nil
end

function eventMgr:register(eventName, callBack, target)
  local callBackInfo = {callBack = callBack, target = target}
  if not self.mObjHandlers[eventName] then
    self.mObjHandlers[eventName] = {}
  end
  table.insert(self.mObjHandlers[eventName], callBackInfo)
end

function eventMgr:unRegister(eventName, callBack, target)
  if not self.mObjHandlers[eventName] then
    return
  end
  for i = #self.mObjHandlers[eventName], 1, -1 do
    local callBackInfo = self.mObjHandlers[eventName][i]
    if callBack then
      if callBackInfo.callBack == callBack and callBackInfo.target == target then
        table.remove(self.mObjHandlers[eventName], i)
      end
    elseif callBackInfo.target == target then
      table.remove(self.mObjHandlers[eventName], i)
    end
  end
end

function eventMgr:dispatch(eventName, ...)
  if not self.mObjHandlers[eventName] then
    return
  end
  for key, callBackInfo in ipairs(self.mObjHandlers[eventName]) do
    local ok, msg = pcall(callBackInfo.callBack, callBackInfo.target, eventName, ...)
    if not ok then
      MiniLog("eventMgr:dispatch error:", msg)
    end
  end
end

function eventMgr:dispatchDelay(eventName, ...)
  if not self.mObjHandlers[eventName] then
    return
  end
  table.insert(self.mDelayDispatchEvents, {
    eventName,
    ...
  })
  self:_startScheduler()
end

function eventMgr:_startScheduler()
  if self.schedulerKey then
    return
  end
  local cdTime = 0.001
  local repeatCount = 1
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    for key, var in ipairs(self.mDelayDispatchEvents) do
      self:dispatch(var[1], var[2])
    end
    self.mDelayDispatchEvents = {}
    self:_stopScheduler()
  end, cdTime, repeatCount, nil, false)
end

function eventMgr:_stopScheduler(eventName, param)
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end
