if not class then
  return
end
return class.define("SSCloudSever", {
  constructor = function(self)
  end,
  checkVarable = function(self, libvarid)
    local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
    if SSLibVar and libvarid ~= nil then
      local var = SSLibVar:GetByDef(0, libvarid)
      if var then
        return true
      end
    end
    return false
  end,
  getMgrGroup = function(self)
    return SSMgrValueList
  end,
  setDataListValue = function(self, libvarid, Key, value)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid and mgrGroup:setValueByKey(libvarid, Key, value) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  removeDataListValue = function(self, libvarid, key)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid and mgrGroup:setValueByKey(libvarid, key) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getValueForTrigger = function(self, libvarid, key, callbackevent)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid and mgrGroup:getValueByKey(libvarid, key, callbackevent) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getValueCallback = function(self, libvarid, key, eventname, bcode)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid and mgrGroup:getValueByKey(libvarid, key, eventname, bcode) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getIndexValueForTrigger = function(self, libvarid, index, callbackevent, bcode)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid and mgrGroup:getValueByIndex(libvarid, index, callbackevent, bcode) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getIndexValueCallback = function(self, libvarid, key, eventname, bcode)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid and mgrGroup:getValueByIndex(libvarid, key, eventname, bcode) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  ClearList = function(self, libvarid)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid and mgrGroup:ClearList(libvarid) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getIndexForTrigger = function(self, libvarid, key, callbackevent)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid and mgrGroup:getIndexByKey(libvarid, key, callbackevent) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getKeyForTrigger = function(self, libvarid, index, callbackevent)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid and mgrGroup:getKeyByIndex(libvarid, index, callbackevent) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  automaticByKey = function(self, libvarid, Key, value)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid and mgrGroup:automaticByKey(libvarid, Key, value) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getlistCache = function(self, libvarid)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid then
      local ret, cache = mgrGroup:getlistCache(libvarid)
      if ret then
        return ErrorCode.OK, cache
      end
    end
    return ErrorCode.FAILED
  end,
  getOrderDataIndexArea = function(self, libvarid, icount, callback, bcode)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid then
      local ret, cache = mgrGroup:getOrderDataIndexArea(libvarid, icount, callback, bcode)
      if ret then
        return ErrorCode.OK, cache
      end
    end
    return ErrorCode.FAILED
  end,
  getOrderDataValueArea = function(self, libvarid, icount, minvalue, maxvalue, callback, bcode)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid then
      minvalue = math.floor(minvalue)
      maxvalue = math.floor(maxvalue)
      if minvalue > maxvalue then
        local tm = maxvalue
        minvalue = maxvalue
        maxvalue = tm
      end
      local ret, cache = mgrGroup:getOrderDataValueArea(libvarid, icount, minvalue, maxvalue, callback, bcode)
      if ret then
        return ErrorCode.OK, cache
      end
    end
    return ErrorCode.FAILED
  end,
  UpdateAsync = function(self, libvarid, key, callbackname)
    local mgrGroup = self:getMgrGroup()
    if self:checkVarable(libvarid) and mgrGroup and libvarid and mgrGroup:UpdateAsync(libvarid, key, callbackname) then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  SendSeverMsg = function(self, msg, customdata)
    local off = false
    if ns_version then
      off = check_apiid_ver_conditions_in_cloudsever(ns_version.message_trigger, false)
    end
    if not off then
      return ErrorCode.FAILED
    end
    if customdata == nil then
      customdata = {}
    end
    local content = {}
    content.msgId = msg
    content.itype = 0
    content.content = table2json(customdata)
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      zmqMgr_:BroadcastMsgToMapRoom(0, table2json(content))
    else
      OnCloudMsgTriggerEvent(table2json(content))
    end
  end,
  TransmitToMap = function(self, playerid, mapid)
    if not playerid or type(playerid) == "number" and playerid == 0 or type(playerid) == "table" and not next(playerid) then
      return ErrorCode.FAILED
    end
    if type(playerid) ~= "table" then
      playerid = {playerid}
    end
    local tm = {}
    for k, v in pairs(playerid) do
      local _, player = _G.GameVmSeversList.player:getPlayerByUin(v)
      if player and not tm[v] then
        local data = {mapId = mapid}
        tm[v] = true
        ScriptSupportTask:sendTaskToPlayer(v, SSTASKID.PLAYER_TRANSMIT, data)
      end
    end
    return ErrorCode.OK
  end,
  TransmitToRoom = function(self, playerid, roomid)
    local off = false
    if ns_version then
      off = check_apiid_ver_conditions_in_cloudsever(ns_version.message_trigger, false)
    end
    if not off then
      return ErrorCode.FAILED
    end
    if not (playerid and roomid) or type(playerid) == "number" and playerid == 0 or type(playerid) == "table" and not next(playerid) then
      return ErrorCode.FAILED
    end
    local players = {}
    if type(playerid) ~= "table" then
      playerid = {playerid}
    end
    local tm = {}
    for k, v in pairs(playerid) do
      if type(v) == "number" and v ~= 0 then
        local _, player = _G.GameVmSeversList.player:getPlayerByUin(v)
        if player and not tm[v] then
          table.insert(players, v)
          tm[v] = true
        end
      end
    end
    print("ssss ", players)
    if next(players) then
      local ok, curroomid = self:GetRoomID()
      if curroomid == roomid then
        local tips = GetS(300428)
        for k, v in pairs(players) do
          _G.GameVmSeversList.player:notifyGameInfo2Self(v, tips)
        end
      else
        local tdata = {
          teammate = copy_table(players),
          roomid = roomid
        }
        GameVmSeversList.TriggerHttp:ReqPlayersSeat(tdata, function(ret)
          if ret then
            if ret.code and ret.code == 0 then
              for k, v in pairs(players) do
                ScriptSupportTask:sendTaskToPlayer(v, SSTASKID.PLAYER_TRANSMIT, ret)
              end
            else
              local tips = GetS(300429) .. "(" .. tostring(ret.code) .. ")"
              for k, v in pairs(players) do
                _G.GameVmSeversList.player:notifyGameInfo2Self(v, tips)
              end
            end
          end
        end)
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  GetRoomID = function(self)
    local acount = GetClientInfo():getEnterParam("account") or 0
    local roomid = GetClientInfo():getEnterParam("room_id") or ""
    if acount and roomid then
      return ErrorCode.OK, "" .. acount .. "_" .. roomid
    end
    return ErrorCode.FAILED
  end,
  TransmitToCategoryRoom = function(self, playerid, roomtype, mapid)
    local off = false
    if ns_version then
      off = check_apiid_ver_conditions_in_cloudsever(ns_version.message_trigger, false)
    end
    if not off then
      return ErrorCode.FAILED
    end
    if not roomtype or roomtype == "" or type(playerid) == "table" and not next(playerid) then
      return ErrorCode.FAILED
    end
    local players = {}
    if type(playerid) ~= "table" then
      playerid = {playerid}
    end
    local tm = {}
    for k, v in pairs(playerid) do
      if type(v) == "number" and v ~= 0 then
        local _, player = _G.GameVmSeversList.player:getPlayerByUin(v)
        if player and not tm[v] then
          table.insert(players, v)
          tm[v] = true
        end
      end
    end
    if next(players) then
      local tdata = {
        teammate = copy_table(players),
        roomtype = roomtype,
        mapid = mapid
      }
      local bcloudroom = false
      if AccountManager and AccountManager:getMultiPlayer() == 0 then
        bcloudroom = false
      elseif ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
        bcloudroom = true
      elseif IsRoomOwner() then
        bcloudroom = false
      end
      if not bcloudroom then
        GameVmSeversList.TriggerHttp:ReqPlayersSeat(tdata, function(ret)
          if ret then
            if ret.code and ret.code == 0 then
              ret.roomtype = roomtype
              for k, v in pairs(players) do
                ScriptSupportTask:sendTaskToPlayer(v, SSTASKID.PLAYER_TRANSMIT, ret)
              end
            else
              print(ret)
              local tips = GetS(300429) .. "(" .. tostring(ret.code) .. ")"
              for k, v in pairs(players) do
                _G.GameVmSeversList.player:notifyGameInfo2Self(v, tips)
              end
            end
          end
        end)
        return ErrorCode.OK
      elseif ScriptGameLogic then
        return ScriptGameLogic:ReqCategoryCloudRoom(tdata)
      end
    end
    return ErrorCode.FAILED
  end,
  SetUserData = function(self, playerid, key, value)
    if not (playerid and type(playerid) == "number" and playerid ~= 0 and key) or type(key) ~= "string" or key == "" then
      return ErrorCode.FAILED
    end
    if key == "varlibPlainText" then
      return ErrorCode.FAILED
    end
    if string.match(key, "[^%w_%-]") then
      return ErrorCode.FAILED
    end
    if GameVM.ScriptSupportListenMgr then
      return GameVM.ScriptSupportListenMgr:SetPlayerUserDataCache(playerid, key, value)
    end
    return ErrorCode.FAILED
  end,
  GetUserData = function(self, playerid, key)
    if not (playerid and type(playerid) == "number" and playerid ~= 0 and key) or type(key) ~= "string" or key == "" then
      return ErrorCode.FAILED
    end
    if string.match(key, "[^%w_%-]") then
      return ErrorCode.FAILED
    end
    if GameVM.ScriptSupportListenMgr then
      return GameVM.ScriptSupportListenMgr:GetPlayerUserDataCache(playerid, key)
    end
    return ErrorCode.FAILED
  end,
  HasUserData = function(self, playerid, key)
    if not (playerid and type(playerid) == "number" and playerid ~= 0 and key) or type(key) ~= "string" or key == "" then
      return ErrorCode.FAILED
    end
    if string.match(key, "[^%w_%-]") then
      return ErrorCode.FAILED
    end
    if GameVM.ScriptSupportListenMgr then
      return GameVM.ScriptSupportListenMgr:HasPlayerUserData(playerid, key)
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
