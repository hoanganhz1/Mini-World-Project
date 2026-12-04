if not class then
  return
end
class.define("TriggerCloudSever", {
  constructor = function(self)
  end,
  playerid2string = function(self, playerid)
    if playerid then
      return tostring(playerid)
    end
    return ""
  end,
  string2playerid = function(self, str)
    if str and tonumber(str) then
      return tonumber(str)
    end
  end,
  getCloudValue = function(self, data)
    data = data or _G.CurEventParam
    if data and data.CloudValue then
      return data.CloudValue.value
    end
  end,
  getCloudNumber = function(self, data)
    data = data or _G.CurEventParam
    if data and data.CloudValue then
      return data.CloudValue.value and tonumber(data.CloudValue.value) or nil
    end
  end,
  getCloudString = function(self, data)
    data = data or _G.CurEventParam
    if data and data.CloudValue then
      return data.CloudValue.value and tostring(data.CloudValue.value) or nil
    end
  end,
  getCloudIndex = function(self, data)
    data = data or _G.CurEventParam
    if data and data.CloudValue then
      return data.CloudValue.index
    end
  end,
  getCloudKey = function(self, data)
    data = data or _G.CurEventParam
    if data and data.CloudValue then
      return data.CloudValue.key
    end
  end,
  getCloudPlayer = function(self, data)
    data = data or _G.CurEventParam
    if data and data.CloudValue then
      return tonumber(data.CloudValue.key)
    end
  end,
  setDataListValue = function(self, libvar, key, value)
    return GameVM.CloudSever:setDataListValue(libvar, key, value) == ErrorCode.OK
  end,
  setDataListAnyValue = function(self, libvar, key, anyvalue)
    local value
    if type(anyvalue) == "table" then
      value = anyvalue.val
    else
      value = anyvalue
    end
    if value then
      return self:setDataListValue(libvar, key, value)
    end
    return false
  end,
  removeDataListValue = function(self, libvar, key)
    return GameVM.CloudSever:removeDataListValue(libvar, key) == ErrorCode.OK
  end,
  getAnyValueByKey = function(self, libvar, key, triggerid, globaldata)
    globaldata = globaldata and globaldata.param or _G.CurEventParam
    local eventname = GameVM.Trigger:createNewEventName()
    local eventins = GameVM.Trigger:regOnceTrigger(eventname, triggerid, nil)
    if not eventins then
      return false
    end
    if GameVM.CloudSever:getAnyValueByKey(libvar, key, eventname, globaldata) ~= ErrorCode.OK then
      GameVM.Trigger:unregTrigger(eventname, eventins)
      return false
    end
    return true
  end,
  getAnyValueByPlayer = function(self, libvar, key, triggerid, globaldata)
    return self:getAnyValueByKey(libvar, key, triggerid, globaldata)
  end,
  getAnyValueByIndex = function(self, libvar, index, triggerid, sorttype, globaldata)
    if not globaldata and type(sorttype) == "table" then
      globaldata = sorttype
      sorttype = 0
    end
    if sorttype == 1 then
      index = -index
    end
    globaldata = globaldata and globaldata.param or _G.CurEventParam
    local eventname = GameVM.Trigger:createNewEventName()
    local eventins = GameVM.Trigger:regOnceTrigger(eventname, triggerid, nil)
    if not eventins then
      return false
    end
    if GameVM.CloudSever:getAnyValueByIndex(libvar, index, eventname, globaldata) ~= ErrorCode.OK then
      GameVM.Trigger:unregTrigger(eventname, eventins)
      return false
    end
    return true
  end,
  ClearList = function(self, libvar)
    return GameVM.CloudSever:ClearList(libvar) == ErrorCode.OK
  end,
  automaticByKey = function(self, libvar, key, value)
    return GameVM.CloudSever:automaticByKey(libvar, key, value)
  end,
  automaticByPlayer = function(self, libvar, playerid, value)
    return self:automaticByKey(libvar, playerid, value)
  end,
  TransmitToMap = function(self, playerid, mapid)
    return GameVM.CloudSever:TransmitToMap(playerid, mapid)
  end,
  TransmitToRoom = function(self, playerid, roomid)
    return GameVM.CloudSever:TransmitToRoom(playerid, roomid)
  end,
  TransmitOtherRoom = function(self, groupid)
    local ret, group = GameVM.PlayerGroup:getAllPlayers(groupid)
    if ret == ErrorCode.OK and group and next(group) then
      return GameVM.CloudSever:TransmitOtherRoom(group)
    end
  end,
  GetRoomID = function(self)
    local ret, roomid = GameVM.CloudSever:GetRoomID()
    return roomid or ""
  end,
  TransmitToCategoryRoom = function(self, playerid, roomtype)
    return GameVM.CloudSever:TransmitToCategoryRoom(playerid, roomtype)
  end,
  TransmitToMapIDCategoryRoom = function(self, playerid, mapId, roomtype)
    return GameVM.CloudSever:TransmitToCategoryRoom(playerid, roomtype, mapId)
  end
}, class.Base)
