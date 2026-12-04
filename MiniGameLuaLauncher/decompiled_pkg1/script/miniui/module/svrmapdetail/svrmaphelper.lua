local function CreateRequest(_server, _path)
  local builder = {
    server = _server,
    
    path = _path,
    url = _server .. _path,
    authparams = ""
  }
  builder.__index = builder
  
  function builder:addparam(name, value, url_escape)
    if not value then
      return self
    end
    if #self.authparams > 0 then
      self.url = self.url .. "&"
      self.authparams = self.authparams .. "&"
    else
      self.url = self.url .. "?"
    end
    if url_escape then
      self.url = self.url .. name .. "=" .. gFunc_urlEscape(value)
    else
      self.url = self.url .. name .. "=" .. value
    end
    self.authparams = self.authparams .. name .. "=" .. value
    return self
  end
  
  function builder:finish()
    self.url = self.url .. "&" .. http_getS1Map()
    return self.url
  end
  
  function builder:finishwithoutauth()
    return self.url
  end
  
  return builder
end

local SvrMapHelper = {}

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function SvrMapHelper:Init()
  self.const = {}
  self.const.SWITCH_STATUS = {OPEN = 1, CLOSE = 0}
  self.svrDetails = {}
  self.curSvrID = 0
  self.curSvrInfo = nil
  self.hostUin = 0
  self.authorUin = 0
end

function SvrMapHelper:GetSvrWorldDesc()
  if self.curSvrInfo then
    return {
      worldname = self.curSvrInfo.mapName,
      realowneruin = self.curSvrInfo.ownerUin,
      fromowid = 0,
      worldid = self.curSvrInfo.worldid
    }
  end
end

function SvrMapHelper:SetSvrInfo(svrID, hostUin)
  self.curSvrID = svrID
  self.hostUin = hostUin
end

function SvrMapHelper:GetEnterRoomSvrID()
  return self.curSvrInfo and self.curSvrInfo.roomSvrID or 0
end

function SvrMapHelper:GetSvrID()
  return self.curSvrID
end

function SvrMapHelper:GetHostUin()
  return self.hostUin
end

function SvrMapHelper:GetOWID()
  return self.curSvrInfo and self.curSvrInfo.worldid or 0
end

function SvrMapHelper:GetPasswd()
  return self.curSvrInfo and self.curSvrInfo.passwd or ""
end

function SvrMapHelper:GetRoomName()
  return self.curSvrInfo and self.curSvrInfo.roomName or ""
end

function SvrMapHelper:GetCurSvrMapDetail()
  return self:GetSvrMapDetail(self.curSvrID)
end

function SvrMapHelper:GetSvrMapDetail(svrID)
  return self.svrDetails[svrID]
end

function SvrMapHelper:ReqSvrMapDetail(svrID)
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = CreateRequest(rent_server, "/miniw/rent_server"):addparam("act", "getRoomByListExt"):addparam("list", svrID):finish()
    ns_http.func.rpc(url, handler(self, self.RespSvrMapDetail), nil, nil, true)
  end
end

function SvrMapHelper:RespSvrMapDetail(ret)
  if not ret or not ret.list then
    print("RespSvrMapDetailCB ret is nil")
    return
  end
  for i = 1, #ret.list do
    local srcData = ret.list[i]
    local list = StringSplit(srcData._k_, "_")
    local roomSvrID = tonumber(list and list[2]) or 0
    local svrData = {
      svrID = srcData._k_ or "",
      roomSvrID = roomSvrID or 0,
      ownerUin = self.hostUin or 0,
      mapName = srcData.map_name or "",
      roomDesc = srcData.room_memo or "",
      roomName = srcData.room_name or "",
      RoomOwnerName = srcData.nick_name or "",
      mapAuthorName = srcData.map_owner or "",
      recvTime = getServerNow(),
      thumbnail = srcData.thumbnail or "",
      playerMax = srcData.player_max or "",
      playerCount = srcData.player_count or "",
      passwd = srcData.password or "",
      worldid = srcData.wid or "",
      auth = srcData.auth,
      bAllowFriend = srcData.auth and srcData.auth.af == self.const.SWITCH_STATUS.OPEN,
      bAllowWhiteList = srcData.auth and srcData.auth.awl == self.const.SWITCH_STATUS.OPEN,
      originData = srcData
    }
    self.svrDetails[svrData.svrID] = svrData
    self.curSvrInfo = svrData
  end
  SandboxLua.eventDispatcher:Emit(nil, "MessageCenter_SvrDetail_OnGetSvrDetail", MNSandbox.SandboxContext())
end

function SvrMapHelper:ReqEnterCloudServerRoom(roomSvrID, passwd)
  if not self.curSvrInfo then
    return
  end
  GetInst("RoomService"):EnterRoomByDesc(0, true, self.curSvrInfo.originData)
end

SvrMapHelper:Init()
g_SvrMapHelper = SvrMapHelper
