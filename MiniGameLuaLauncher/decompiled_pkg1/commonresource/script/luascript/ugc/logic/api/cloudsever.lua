if not class then
  return
end
return class.define("ApiCloudSever", {
  constructor = function(self)
    self.Mini = wrapper.stub
    self.m_TransmitPlayer = {}
    self.m_TransmitTime = 30
    self.m_BoardTime = 0
  end,
  setDataListValue = function(self, libvar, Key, value)
    return self.Mini.CloudSever.setDataListValue(libvar, Key, value)
  end,
  removeDataListValue = function(self, libvar, key)
    return self.Mini.CloudSever.removeDataListValue(libvar, key)
  end,
  getAnyValueByKey = function(self, libvar, key, eventname, globaldata)
    local callbackevent = {
      name = eventname,
      params = {def = globaldata}
    }
    return self.Mini.CloudSever.getValueForTrigger(libvar, key, callbackevent)
  end,
  getAnyValueByIndex = function(self, libvar, index, eventname, globaldata)
    local callbackevent = {
      name = eventname,
      params = {def = globaldata}
    }
    return self.Mini.CloudSever.getIndexValueForTrigger(libvar, index, callbackevent)
  end,
  ClearList = function(self, libvar)
    return self.Mini.CloudSever.ClearList(libvar)
  end,
  setOrderDataBykey = function(self, libvarname, Key, value)
    return self:setDataListValue(libvarname, Key, value)
  end,
  removeOrderDataByKey = function(self, libvarname, key)
    return self:removeDataListValue(libvarname, key)
  end,
  getOrderDataByKey = function(self, libvarname, key, callback, bcode)
    local ret, newTaskName = GameVM.Task:createTaskName()
    if ret ~= ErrorCode.OK then
      return ErrorCode.FAILED
    end
    if bcode == nil then
      bcode = false
    end
    if GameVM.Task:regOnce(newTaskName, callback) == ErrorCode.OK then
      return self.Mini.CloudSever.getValueCallback(libvarname, key, newTaskName, bcode)
    end
    return ErrorCode.FAILED
  end,
  getOrderDataByKeyEx = function(self, libvarname, key, callback)
    self:getOrderDataByKey(libvarname, key, callback, true)
  end,
  getOrderDataIndexValue = function(self, libvarname, index, callback, bcode)
    if not libvarname or libvarname == "" then
      return ErrorCode.FAILED
    end
    local ret, newTaskName = GameVM.Task:createTaskName()
    if ret ~= ErrorCode.OK then
      return ErrorCode.FAILED
    end
    if bcode == nil then
      bcode = false
    end
    if GameVM.Task:regOnce(newTaskName, callback) == ErrorCode.OK then
      return self.Mini.CloudSever.getIndexValueCallback(libvarname, index, newTaskName, bcode)
    end
    return ErrorCode.FAILED
  end,
  getOrderDataIndexValueEx = function(self, libvarname, index, callback)
    self:getOrderDataIndexValue(libvarname, index, callback, true)
  end,
  ClearOrderData = function(self, libvarname)
    return self:ClearList(libvarname)
  end,
  automaticByKey = function(self, libvarname, key, value)
    return self.Mini.CloudSever.automaticByKey(libvarname, key, value)
  end,
  getOrderDataIndexArea = function(self, libvarname, icount, callback, bcode)
    if not libvarname or type(icount) ~= "number" then
      return ErrorCode.FAILED
    end
    local ret, newTaskName = GameVM.Task:createTaskName()
    if ret ~= ErrorCode.OK then
      return ErrorCode.FAILED
    end
    if bcode == nil then
      bcode = false
    end
    icount = math.floor(icount)
    if GameVM.Task:regOnce(newTaskName, callback) == ErrorCode.OK then
      return self.Mini.CloudSever.getOrderDataIndexArea(libvarname, icount, newTaskName, bcode)
    end
    return ErrorCode.FAILED
  end,
  getOrderDataIndexAreaEx = function(self, libvarname, icount, callback)
    self:getOrderDataIndexArea(libvarname, icount, callback, true)
  end,
  getOrderDataValueArea = function(self, libvarname, icount, minvalue, maxvalue, callback, bcode)
    if not libvarname or type(icount) ~= "number" or type(minvalue) ~= "number" or type(maxvalue) ~= "number" then
      return ErrorCode.FAILED
    end
    local ret, newTaskName = GameVM.Task:createTaskName()
    if ret ~= ErrorCode.OK then
      return ErrorCode.FAILED
    end
    if bcode == nil then
      bcode = false
    end
    icount = math.floor(icount)
    if GameVM.Task:regOnce(newTaskName, callback) == ErrorCode.OK then
      return self.Mini.CloudSever.getOrderDataValueArea(libvarname, icount, minvalue, maxvalue, newTaskName, bcode)
    end
    return ErrorCode.FAILED
  end,
  getOrderDataValueAreaEx = function(self, libvarname, icount, minvalue, maxvalue, callback)
    self:getOrderDataValueArea(libvarname, icount, minvalue, maxvalue, callback, true)
  end,
  setDataListBykey = function(self, libvarname, Key, value)
    return self:setDataListValue(libvarname, Key, value)
  end,
  removeDataListByKey = function(self, libvarname, key)
    return self:removeDataListValue(libvarname, key)
  end,
  getDataListByKey = function(self, libvarname, key, callback, bcode)
    if not GameVM.Task then
      return ErrorCode.FAILED
    end
    local ret, newTaskName = GameVM.Task:createTaskName()
    if ret ~= ErrorCode.OK then
      return ret
    end
    if GameVM.Task:regOnce(newTaskName, callback) == ErrorCode.OK then
      return self.Mini.CloudSever.getValueCallback(libvarname, key, newTaskName, bcode)
    end
    return ErrorCode.FAILED
  end,
  getDataListByKeyEx = function(self, libvarname, key, callback)
    return self:getDataListByKey(libvarname, key, callback, true)
  end,
  ClearDataList = function(self, libvarname)
    return self:ClearList(libvarname)
  end,
  getlistCache = function(self, libvarname)
    return self.Mini.CloudSever.getlistCache(libvarname)
  end,
  UpdateDataListByKey = function(self, libvarname, key, callback)
    if not GameVM.Task then
      return ErrorCode.FAILED
    end
    if not (libvarname and key) or tostring(key) == "" then
      return false
    end
    local tKey = tostring(libvarname) .. "&" .. key
    if GameVM.Task:reg(tKey, callback) == ErrorCode.OK then
      return self.Mini.CloudSever.UpdateAsync(libvarname, key, tKey)
    end
    return ErrorCode.FAILED
  end,
  SendSeverMsg = function(self, msg, customdata)
    if type(msg) ~= "string" or msg == "" then
      return ErrorCode.FAILED
    end
    local dttime = 15
    local otime = os.time()
    if self.m_BoardTime == 0 or dttime < otime - self.m_BoardTime then
      self.m_BoardTime = otime
      if customdata == nil then
        customdata = {}
      end
      return self.Mini.CloudSever.SendSeverMsg(msg, customdata)
    else
      local _, tips = GameVM.Game:getDefString(300430, dttime)
      if _G.CurEventParam and _G.CurEventParam.TriggerByPlayer then
        self.Mini.player.notifyGameInfo2Self(_G.CurEventParam.TriggerByPlayer, tips)
      end
      return ErrorCode.FAILED
    end
  end,
  TransmitToMap = function(self, playerid, mapid)
    local otime = os.time()
    local _, tips = GameVM.Game:getDefString(300430, self.m_TransmitTime)
    if type(playerid) == "number" and playerid ~= 0 then
      if not self.m_TransmitPlayer[playerid] or otime - self.m_TransmitPlayer[playerid] > self.m_TransmitTime then
        self.m_TransmitPlayer[playerid] = otime
        return self.Mini.CloudSever.TransmitToMap(playerid, mapid)
      else
        self.Mini.player.notifyGameInfo2Self(playerid, tips)
      end
    elseif type(playerid) == "table" then
      local playes = {}
      for i = 0, #playerid do
        local v = playerid[i]
        if type(v) == "number" and v ~= 0 then
          if not self.m_TransmitPlayer[v] or otime - self.m_TransmitPlayer[v] > self.m_TransmitTime then
            self.m_TransmitPlayer[v] = otime
            table.insert(playes, v)
          else
            self.Mini.player.notifyGameInfo2Self(playerid, tips)
          end
        end
      end
      return self.Mini.CloudSever.TransmitToMap(playes, mapid)
    end
    return ErrorCode.FAILED
  end,
  TransmitToRoom = function(self, playerid, roomid)
    if type(roomid) ~= "string" or roomid == "" then
      return ErrorCode.FAILED
    end
    local otime = os.time()
    local _, tips = GameVM.Game:getDefString(300430, self.m_TransmitTime)
    if type(playerid) == "number" and playerid ~= 0 then
      if not self.m_TransmitPlayer[playerid] or otime - self.m_TransmitPlayer[playerid] > self.m_TransmitTime then
        self.m_TransmitPlayer[playerid] = otime
        return self.Mini.CloudSever.TransmitToRoom(playerid, roomid)
      else
        self.Mini.player.notifyGameInfo2Self(playerid, tips)
      end
    elseif type(playerid) == "table" then
      local playes = {}
      for i = 0, #playerid do
        local v = playerid[i]
        if type(v) == "number" and v ~= 0 then
          if not self.m_TransmitPlayer[v] or otime - self.m_TransmitPlayer[v] > self.m_TransmitTime then
            self.m_TransmitPlayer[v] = otime
            table.insert(playes, v)
          else
            self.Mini.player.notifyGameInfo2Self(playerid, tips)
          end
        end
      end
      return self.Mini.CloudSever.TransmitToRoom(playes, roomid)
    end
    return ErrorCode.FAILED
  end,
  TransmitOtherRoom = function(self, playerid)
    return self.Mini.CloudSever.TransmitToRoom(playerid, "other")
  end,
  GetRoomID = function(self)
    return self.Mini.CloudSever.GetRoomID()
  end,
  TransmitToCategoryRoom = function(self, playerid, roomtype, mapid)
    if type(roomtype) ~= "string" or roomtype == "" then
      return ErrorCode.FAILED
    end
    local otime = os.time()
    local _, tips = GameVM.Game:getDefString(300430, self.m_TransmitTime)
    if type(playerid) == "number" and playerid ~= 0 then
      playerid = {playerid}
    end
    if type(playerid) == "table" then
      local playes = {}
      for i = 0, #playerid do
        local v = playerid[i]
        if type(v) == "number" and v ~= 0 then
          if not self.m_TransmitPlayer[v] or otime - self.m_TransmitPlayer[v] > self.m_TransmitTime then
            self.m_TransmitPlayer[v] = otime
            table.insert(playes, v)
          else
            self.Mini.player.notifyGameInfo2Self(playerid, tips)
          end
        end
      end
      return self.Mini.CloudSever.TransmitToCategoryRoom(playes, roomtype, mapid)
    end
    return ErrorCode.FAILED
  end,
  SetUserData = function(self, playerid, key, value)
    return self.Mini.CloudSever.SetUserData(playerid, key, value)
  end,
  GetUserData = function(self, playerid, key)
    return self.Mini.CloudSever.GetUserData(playerid, key)
  end,
  HasUserData = function(self, playerid, key)
    return self.Mini.CloudSever.HasUserData(playerid, key)
  end
}, class.Base)
