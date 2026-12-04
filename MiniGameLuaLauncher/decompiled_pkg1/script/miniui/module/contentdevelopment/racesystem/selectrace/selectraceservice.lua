local SelectRaceService = ClassEx("SelectRaceService")
local instance

function SelectRaceService:GetInst()
  if instance == nil then
    instance = ClassList.SelectRaceService.instance()
  end
  return instance
end

function SelectRaceService:Init()
end

function SelectRaceService:ReqRaceList(callback)
  local function RespCb(retstr)
    if callback then
      local ret = json2table(retstr)
      
      if ret and ret.code == 0 and ret.data then
        callback(ret.data)
      else
        callback(nil)
      end
    end
  end
  
  local url = self:getRaceUrl("japi/micro/pu/game/eventList")
  ns_http.func.rpc_string(url, RespCb)
end

function SelectRaceService:ReqMapDetail(mapId, worldtype, callback)
  local function RespCb(retstr)
    if callback then
      local ret = json2table(retstr)
      
      if ret and ret.code == 0 and ret.data then
        callback(ret.data)
      else
        callback(nil)
      end
    end
  end
  
  local url = self:getRaceUrl("japi/micro/pu/game/mapWorksDetail", {mapId = mapId, worldtype = worldtype})
  ns_http.func.rpc_string(url, RespCb)
end

function SelectRaceService:SetMapRaceData(mapId, raceData)
  if not self.mapRaceData then
    self.mapRaceData = {}
  end
  if not mapId then
    return
  end
  self.mapRaceData[mapId] = raceData
end

function SelectRaceService:GetMapRaceData(mapId)
  if not self.mapRaceData then
    return nil
  end
  return self.mapRaceData[mapId]
end

function SelectRaceService:ReqMapRaceInfo(mapId, callback)
  local function RespCb(retstr)
    if callback then
      local ret = json2table(retstr)
      
      if ret and ret.code == 0 and ret.data then
        callback(ret.data)
      else
        callback(nil)
      end
    end
  end
  
  local url = self:getRaceUrl("japi/micro/pu/game/mapEventInfo", {mapId = mapId})
  ns_http.func.rpc_string(url, RespCb)
end

function SelectRaceService:SubTinyRace(param, callback)
  local function RespCb(retstr)
    if callback then
      local ret = json2table(retstr)
      
      if ret and ret.code == 0 and ret.data then
        callback(ret.data)
      else
        if ret.msg then
          ShowGameTipsWithoutFilter(ret.msg)
        end
        callback(nil)
      end
    end
  end
  
  local url = self:getRaceUrl("japi/micro/pu/game/event/works")
  local header = "Content-Type:application/x-www-form-urlencoded"
  local bodyTbl = {}
  bodyTbl.eventId = param.eventId
  bodyTbl.mapId = param.mapId
  bodyTbl.intro = param.intro
  bodyTbl.imgs = param.imgs
  bodyTbl.qq = param.qq
  local postdata = GetInst("RaceSystemServer"):GetBodyStr(bodyTbl)
  ns_http.func.rpc_do_http_post(url, RespCb, nil, postdata, header)
end

function SelectRaceService:CancelTinyRace(mapId, callback)
  local function RespCb(retstr)
    if callback then
      local ret = json2table(retstr)
      
      if ret and ret.code == 0 then
        callback(true)
      else
        callback(false)
      end
    end
  end
  
  local url = self:getRaceUrl("japi/micro/pu/game/works/cancel")
  local header = "Content-Type:application/x-www-form-urlencoded"
  local param = {}
  param.mapId = mapId
  local postdata = GetInst("RaceSystemServer"):GetBodyStr(param)
  ns_http.func.rpc_do_http_post(url, RespCb, nil, postdata, header)
end

function SelectRaceService:SubOfficialRace(param, callback)
  local function RespCb(retstr)
    if callback then
      local ret = json2table(retstr)
      
      if ret and ret.code == 0 and ret.data then
        callback(ret.data)
      else
        if ret.msg then
          ShowGameTipsWithoutFilter(ret.msg)
        end
        callback(nil)
      end
    end
  end
  
  local url = self:getRaceUrl("japi/oWorks/pu/game/event/works")
  local header = "Content-Type:application/x-www-form-urlencoded"
  local bodyTbl = {}
  bodyTbl.eventId = param.eventId
  bodyTbl.seasonId = param.seasonId
  bodyTbl.divisionId = param.divisionId
  bodyTbl.mapId = param.mapId
  bodyTbl.intro = param.intro
  bodyTbl.imgs = param.imgs
  bodyTbl.qq = param.qq
  local postdata = GetInst("RaceSystemServer"):GetBodyStr(bodyTbl)
  ns_http.func.rpc_do_http_post(url, RespCb, nil, postdata, header)
end

function SelectRaceService:CancelOfficialRace(mapId, callback)
  local function RespCb(retstr)
    if callback then
      local ret = json2table(retstr)
      
      if ret and ret.code == 0 then
        callback(true)
      else
        callback(false)
      end
    end
  end
  
  local url = self:getRaceUrl("japi/oWorks/pu/game/works/cancel")
  local header = "Content-Type:application/x-www-form-urlencoded"
  local param = {}
  param.mapId = mapId
  local postdata = GetInst("RaceSystemServer"):GetBodyStr(param)
  ns_http.func.rpc_do_http_post(url, RespCb, nil, postdata, header)
end

function SelectRaceService:getRaceUrl(act, param)
  local url = GetInst("RaceSystemServer"):UrlAddBaseInfo(act)
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. ns_http.func.url_encode(value)
    end
  end
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local channel_id = GetClientInfo():isEducationLiteGame() and (GetClientInfo():getChannelId() or 0) or 0
  url = url .. "&version=" .. ver_ .. "&channelId=" .. channel_id
  return url
end
