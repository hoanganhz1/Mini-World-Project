_G.GameVmClassSnyc = {}
GameVmClassSnyc.__index = GameVmClassSnyc
GameVmClassSnyc.m_tick = 0
GameVmClassSnyc.m_coroutines = {}
GameVmClassSnyc.m_reciveData = {}
GameVmClassSnyc.m_listenPool = {}
local genid = 0

local function getGenID()
  genid = genid + 1
  return genid
end

local maxlentime = 10
local SnycUint = {
  new = function(self, o)
    o = o or {}
    setmetatable(o, self)
    self.__index = self
    self:clear()
    return o
  end,
  clear = function(self)
    if self.m_eventname then
      GameVmClassSnyc.m_listenPool[self.m_eventname] = nil
    end
    self.m_eventname = ""
  end,
  wait = function(self, eventname)
    self.m_eventname = eventname
    return GameVM.threadpool:wait(self.m_eventname, maxlentime)
  end,
  resume = function(self, param)
    if self.m_eventname ~= "" then
      GameVM.threadpool:notify(self.m_eventname, param)
    end
  end
}

function GameVmClassSnyc:ClearData()
  self.m_tick = 0
  self.m_coroutines = {}
  self.m_reciveData = {}
  self.m_listenPool = {}
end

function GameVmClassSnyc:Singleton()
  if not _G.GameVmSnyc then
    _G.GameVmSnyc = GameVmClassSnyc:Instance()
  end
  return _G.GameVmSnyc
end

function GameVmClassSnyc:Instance()
  local ins = {}
  setmetatable(ins, self)
  ins:Init()
  return ins
end

function GameVmClassSnyc:Init()
end

function GameVmClassSnyc:OnTick()
  if #self.m_reciveData > 0 then
    for i = 1, #self.m_reciveData do
      local param = self.m_reciveData[i]
      if self.m_listenPool[param[1]] then
        self.m_listenPool[param[1]]:resume(param[2])
        self.m_listenPool[param[1]] = nil
      end
    end
    self.m_reciveData = {}
    if not next(self.m_listenPool) then
      genid = 0
    end
  end
end

function GameVmClassSnyc:MethodsToID(severs, apiname)
  return severs .. "." .. apiname
end

function GameVmClassSnyc:IDToMethods(msgid)
  local tdata = utils.split(msgid, ".")
  return tdata[1], tdata[2]
end

function GameVmClassSnyc:ConfuseEventID(msgid, eventid)
  return msgid .. "|" .. eventid
end

function GameVmClassSnyc:ParseEventID(eventid)
  local tdata = utils.split(eventid, "|")
  return tdata[1], tdata[2]
end

function GameVmClassSnyc:IsRentServerHost(player)
  return WorldMgr:IsRentServerHost()
end

function GameVmClassSnyc:IsHost(playerid)
  return WorldMgr:getWorldOwnerUin() == playerid
end

function GameVmClassSnyc:ClientGetHost(playerid, tdata)
  return ErrorCode.FALIED
end

function GameVmClassSnyc:C2HGetData(severs, apiname, ...)
  local ret = ScriptSupportTask:Host_GetClient(SSTASKID.HOST_GETCLIENT, ...)
  if ret then
    return ErrorCode.OK
  end
end

function GameVmClassSnyc:runHostFunc(severs, apiname, ...)
end

function GameVmClassSnyc:HostGetClient(playerid, tdata)
  local eventid = tdata[1]
  local param = tdata[2]
  local method, genid = self:ParseEventID(eventid)
  local severs, apiname = self:IDToMethods(method)
  if GameVmSeversList and GameVmSeversList[severs] and GameVmSeversList[severs][apiname] then
    local result = {
      GameVmSeversList[severs][apiname](GameVmSeversList[severs], unpack(param))
    }
    local ret = {}
    table.insert(ret, genid)
    table.insert(ret, result)
    return ret
  end
  return {
    ErrorCode.FALIED
  }
end

function GameVmClassSnyc:H2CGetData(severs, apiname, playerid, ...)
  local eventid = getGenID()
  local tmp_id = self:MethodsToID(severs, apiname)
  tmp_id = self:ConfuseEventID(tmp_id, eventid)
  local tdata = {}
  table.insert(tdata, tmp_id)
  table.insert(tdata, {
    ...
  })
  local ret = ScriptSupportTask:sendTaskToPlayer(playerid, SSTASKID.HOST_GETCLIENT, tdata)
  if ret then
    local eventname = "Event_" .. eventid
    local unit = SnycUint:new()
    self.m_listenPool[eventname] = unit
    local retParam = unit:wait(eventname)
    if retParam and type(retParam) == "table" then
      return unpack(retParam)
    else
      return ErrorCode.FAILED
    end
  end
  return ErrorCode.FAILED
end

function GameVmClassSnyc:runClientFunc(severs, apiname, ...)
  local data = {
    ...
  }
  local uin = data[1]
  if type(uin) == "number" and 0 < uin then
    return self:H2CGetData(severs, apiname, data[1], ...)
  end
end

function GameVmClassSnyc:HostReceiveClient(playerid, data)
  table.insert(self.m_reciveData, data)
end

function GameVmClassSnyc:BoardCastMsg(severs, apiname, ...)
  local data = {
    [1] = severs,
    [2] = apiname,
    [3] = {
      ...
    }
  }
  return ScriptSupportTask:sendTaskToPlayer(0, SSTASKID.HOST_BordCast, data)
end

function GameVmClassSnyc:HostRunBlockFunc(severs, apiname, ...)
  if _G.GameVmSeversList[severs][apiname] then
    local eventid = getGenID()
    local tmp_id = self:MethodsToID(severs, apiname)
    tmp_id = self:ConfuseEventID(tmp_id, eventid)
    
    local function runcallback(ret)
      print("ssssss  ", ret)
      table.insert(self.m_reciveData, {tmp_id, ret})
    end
    
    local ret = _G.GameVmSeversList[severs][apiname](_G.GameVmSeversList[severs], runcallback, ...)
    if ret == ErrorCode.OK then
      local unit = SnycUint:new()
      self.m_listenPool[tmp_id] = unit
      local retParam = unit:wait(tmp_id)
      if retParam and type(retParam) == "table" then
        unit:clear()
        return unpack(retParam)
      end
    end
  end
  return ErrorCode.FAILED
end
