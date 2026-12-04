local timeReqMgr = Class("timeReqMgr")
local instance

function timeReqMgr:GetInst()
  if instance == nil then
    instance = ClassList.timeReqMgr.instance()
  end
  return instance
end

function timeReqMgr:Init()
  self.mScheduleKey = nil
  self.mCdTime = 1
  self.mRepeatCount = 9999999999999
  self.mMapReqObj = {}
end

function timeReqMgr:on(key, callback, callParam, callTime)
  local isEmpty_last = next(self.mMapReqObj)
  if not self.mMapReqObj[key] then
    local obj = ClassList.reqObj.new({
      key = key,
      callback = callback,
      callParam = callParam,
      callTime = callTime
    })
    self.mMapReqObj[key] = obj
  end
  if isEmpty_last == nil then
    self:start()
  end
end

function timeReqMgr:off(key)
  self.mMapReqObj[key] = nil
  if next(self.mMapReqObj) == nil then
    self:stop()
  end
end

function timeReqMgr:start()
  self:stop()
  self.mScheduleKey = GetInst("MiniUIScheduler"):regGloabel(bind(self.update, self), self.mCdTime, self.mRepeatCount, nil, false)
end

function timeReqMgr:stop()
  if self.mScheduleKey then
    GetInst("MiniUIScheduler"):unreg(self.mScheduleKey)
  end
end

function timeReqMgr:update()
  local dt = self.mCdTime
  for key, var in pairs(self.mMapReqObj) do
    var:update(dt)
  end
end
