local BTEventManager = ClassEx("BTEventManager")
local instance

function BTEventManager:GetInst()
  if instance == nil then
    instance = ClassList.BTEventManager.instance()
  end
  return instance
end

function BTEventManager:Init()
  self.EventData = {}
  self.EventParam = {}
end

function BTEventManager:clear()
  self.EventData = {}
  self.EventParam = {}
end

function BTEventManager:AddEvent(eventid, param)
  if not self.EventData[eventid] then
    self.EventData[eventid] = {}
  end
  self.EventData[eventid].param = deep_copy_table(param)
  if WorldMgr and WorldMgr.getWorldTime then
    self.EventData[eventid].time = WorldMgr:getWorldTime()
  end
end

function BTEventManager:checkEventisExit(eventid)
  if self.EventData[eventid] then
    return true
  else
    return false
  end
end

function BTEventManager:GetEventById(eventid)
  return self.EventData[eventid]
end

function BTEventManager:GetEventCustomParamNum(eventid)
  if self.EventData[eventid] and self.EventData[eventid].param and self.EventData[eventid].param.customdata then
    local customMsgdata = _G.json2table(self.EventData[eventid].param.customdata)
    local CurEventParam = customMsgdata.curparams or {}
    if customMsgdata.CustomEventParams then
      return #customMsgdata.CustomEventParams
    end
  end
  return 0
end

function BTEventManager:GetEventCustomParam(eventid)
  if self.EventData[eventid] and self.EventData[eventid].param and self.EventData[eventid].param.customdata then
    local customMsgdata = _G.json2table(self.EventData[eventid].param.customdata)
    local CurEventParam = customMsgdata.curparams or {}
    if customMsgdata.CustomEventParams then
      return customMsgdata.CustomEventParams
    end
  end
  return nil
end

function BTEventManager:GetEventTime(eventid)
  if self.EventData[eventid] then
    return self.EventData[eventid].time
  end
  return -1
end

function BTEventManager:AddEventParam(eventid, valid, val)
  if self.EventParam[eventid] and type(self.EventParam[eventid]) == "table" then
    self.EventParam[eventid][valid] = val
  else
    self.EventParam[eventid] = {}
    self.EventParam[eventid][valid] = val
  end
end

function BTEventManager:GetEventParam(eventid, valid)
  if self.EventParam[eventid] and self.EventParam[eventid][valid] then
    return self.EventParam[eventid][valid]
  end
  return nil
end

function BTEventManager:GetEventParamNum(eventid)
  if self.EventParam[eventid] then
    return #self.EventParam[eventid]
  end
  return 0
end

function BTEventManager:CheckVals(eventid, vals)
  if self.EventParam[eventid] and vals and #vals == #self.EventParam[eventid] then
    for index, value in ipairs(vals) do
      if value ~= self.EventParam[eventid][index] then
        return false
      end
    end
    return true
  end
  return false
end
