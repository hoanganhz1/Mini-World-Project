local RecentlyDataManager = ClassEx("RecentlyDataManager")
local instance

function RecentlyDataManager:GetInst()
  if instance == nil then
    instance = ClassList.RecentlyDataManager.instance()
  end
  return instance
end

function RecentlyDataManager:Init()
  self.isLoadLocalHistoryData = false
  self.key1 = "rId_mId"
  self.key2 = "mId_t"
  self.localData_Kv_Key = "__Recently_Local_HistoryData__"
  self.recordTime = 0
  self.localHistoryData = {}
  self.allTabHistoryData = {}
  self.allTabServerData = {}
  self.allTabLittleGameData = {}
  self.eachPullDataCount = 20
  self.pullingTabHistoryData = false
  self.pullingTabServerData = false
  self.pullingTabLittleGameData = false
  self.joinGameRoomInfo = nil
end

function RecentlyDataManager:LoadLocalHistoryData()
  if not self.isLoadLocalHistoryData then
    local data = getkv(self.localData_Kv_Key)
    print("---RecentlyDataManager:LoadLocalHistoryData-data->", data)
    if data then
      self.recordTime = data.recordTime
      self.localHistoryData = data.localData
    end
    self.isLoadLocalHistoryData = true
  end
end

function RecentlyDataManager:SaveLocalHistoryData()
  print("---RecentlyDataManager:LoadLocalHistoryData-self.localHistoryData->", self.localHistoryData)
  local data = {}
  data.recordTime = self.recordTime
  data.localData = self.localHistoryData
  setkv(self.localData_Kv_Key, data)
end

function RecentlyDataManager:ReqHistoryData(callback)
  print("--RecentlyDataManager:ReqHistoryData--")
  if not CheckUin() then
    return
  end
  if not ifNetworkStateOK() then
    return
  end
  
  local function ReqHistoryDataCallback(ret)
    print("--RecentlyDataManager:ReqHistoryDataCallback-ret:", ret)
    if not (ret and ret.ret == ErrorCode.OK and ret.record) or type(ret.record) ~= "table" then
      return
    end
    if self.recordTime == 0 then
      self.localHistoryData = ret.record
    else
      for key, value1 in ipairs(ret.record) do
        local hasIndex = -1
        for index, value2 in ipairs(self.localHistoryData) do
          if value1.id == value2.id then
            hasIndex = index
            break
          end
        end
        if hasIndex ~= -1 then
          self.localHistoryData[hasIndex] = value1
        else
          table.insert(self.localHistoryData, value1)
        end
      end
    end
    table.sort(self.localHistoryData, function(a, b)
      return a.time > b.time
    end)
    local count = 200
    if count < #self.localHistoryData then
      local rmNum = #self.localHistoryData - count
      for i = 1, rmNum do
        table.remove(self.localHistoryData)
      end
    end
    if 0 < #self.localHistoryData then
      self.recordTime = self.localHistoryData[1].time
      print("-localHistoryData length->", #self.localHistoryData)
    end
    self:SaveLocalHistoryData()
    self.allTabLittleGameData = {}
    self.allTabServerData = {}
    self.allTabHistoryData = {}
    for key, value in ipairs(self.localHistoryData) do
      local tabData = copy_table(value)
      local roomId, createTime
      local pos = string.find(value.id, self.key1)
      if pos then
        roomId = string.sub(value.id, 1, pos - 1)
      end
      local pos1 = string.find(value.id, self.key2)
      if pos1 then
        createTime = string.sub(value.id, pos1 + #self.key2)
      end
      if roomId and roomId ~= "" then
        tabData.roomId = roomId
        tabData.createTime = createTime
        if value.casual_flag == 1 then
          local hasData = false
          for _, sml in ipairs(self.allTabLittleGameData) do
            if sml.wid == tabData.wid then
              hasData = true
              break
            end
          end
          if not hasData then
            table.insert(self.allTabLittleGameData, tabData)
          end
        elseif value.gtype == 2 then
          table.insert(self.allTabServerData, tabData)
        end
        table.insert(self.allTabHistoryData, tabData)
      end
    end
    print("-----self.allTabLittleGameData---length-->", #self.allTabLittleGameData)
    print("-----self.allTabServerData---length-->", #self.allTabServerData)
    print("-----self.allTabHistoryData---length-->", #self.allTabHistoryData)
    if callback then
      callback()
    end
  end
  
  local uin = AccountManager:getUin() or get_default_uin()
  local url = mapservice.getserver() .. "/miniw/profile/?act=game_history"
  url = UrlAddAuth(url)
  url = url .. "&scale=" .. self.recordTime
  ns_http.func.rpc(url, ReqHistoryDataCallback, nil, nil, true)
end

function RecentlyDataManager:ReqTabHistory(param)
  print("--RecentlyDataManager:ReqTabHistory--param: ", param)
  if not CheckUin() then
    return
  end
  if not ifNetworkStateOK() then
    return
  end
  if self.pullingTabHistoryData then
    return
  end
  self.pullingTabHistoryData = true
  local tabDataInfo = self.allTabHistoryData
  local len = #tabDataInfo
  local beginIndex = (param.page - 1) * self.eachPullDataCount + 1
  local pullDataEndIndex = beginIndex + self.eachPullDataCount - 1
  local endIndex = len > pullDataEndIndex and pullDataEndIndex or len
  if len == 0 or beginIndex > endIndex then
    self.pullingTabHistoryData = false
    if param.callback then
      param.callback()
    end
    return
  end
  ShowLoadLoopFrame(true, "RecentlyDataManager:ReqTabHistory")
  local mapIsReqFinish = false
  local roomIsReqFinish = false
  local owids = {}
  local roomIds = {}
  local gainDataInfo = {}
  for i = beginIndex, endIndex do
    local value = tabDataInfo[i]
    table.insert(gainDataInfo, value)
    local hasMapId = false
    for _, id in ipairs(owids) do
      if value.wid == id then
        hasMapId = true
        break
      end
    end
    if not hasMapId then
      table.insert(owids, value.wid)
    end
    local hasRoomId = false
    for _, id in ipairs(roomIds) do
      if value.roomId == id then
        hasRoomId = true
        break
      end
    end
    if not hasRoomId then
      table.insert(roomIds, value.roomId)
    end
  end
  
  local function rspMapsCallBack(maps)
    for i = 1, #maps do
      for j = 1, #gainDataInfo do
        if tostring(maps[i].owid) == tostring(gainDataInfo[j].wid) then
          gainDataInfo[j].mapInfo = maps[i]
        end
      end
    end
    mapIsReqFinish = true
    if mapIsReqFinish and roomIsReqFinish then
      HideLoadLoopFrameByTag("RecentlyDataManager:ReqTabHistory")
      self.pullingTabHistoryData = false
      if param.callback then
        param.callback(gainDataInfo, param.customData)
      end
    end
  end
  
  if 0 < #owids then
    self:ReqMapsDataInfo(owids, rspMapsCallBack)
  else
    mapIsReqFinish = true
  end
  
  local function rspRoomsCallBack(rooms)
    for i = 1, #rooms do
      for j = 1, #gainDataInfo do
        if tostring(rooms[i].room_id) == tostring(gainDataInfo[j].roomId) then
          gainDataInfo[j].roomInfo = rooms[i]
        end
      end
    end
    roomIsReqFinish = true
    if mapIsReqFinish and roomIsReqFinish then
      HideLoadLoopFrameByTag("RecentlyDataManager:ReqTabHistory")
      self.pullingTabHistoryData = false
      if param.callback then
        param.callback(gainDataInfo, param.customData)
      end
    end
  end
  
  if 0 < #roomIds then
    local roomList = self:ReqRoomsDataInfo(roomIds)
    rspRoomsCallBack(roomList)
  else
    roomIsReqFinish = true
  end
end

function RecentlyDataManager:ReqTabService(param)
  print("--RecentlyDataManager:ReqTabService--param: ", param)
  if not CheckUin() then
    return
  end
  if not ifNetworkStateOK() then
    return
  end
  if self.pullingTabServerData then
    return
  end
  self.pullingTabServerData = true
  local tabDataInfo = self.allTabServerData
  local len = #tabDataInfo
  local gainDataInfo = {}
  local beginIndex = (param.page - 1) * self.eachPullDataCount + 1
  local pullDataEndIndex = beginIndex + self.eachPullDataCount - 1
  local endIndex = len > pullDataEndIndex and pullDataEndIndex or len
  if len == 0 or beginIndex > endIndex then
    self.pullingTabServerData = false
    if param.callback then
      param.callback()
    end
    return
  end
  ShowLoadLoopFrame(true, "RecentlyDataManager:ReqTabService")
  local roomIds = {}
  for i = beginIndex, endIndex do
    local value = tabDataInfo[i]
    table.insert(gainDataInfo, value)
    local hasRoomId = false
    for _, id in ipairs(roomIds) do
      if value.roomId == id then
        hasRoomId = true
        break
      end
    end
    if not hasRoomId then
      table.insert(roomIds, value.roomId)
    end
  end
  
  local function rspRoomsCallBack(rooms)
    for i = 1, #rooms do
      for j = 1, #gainDataInfo do
        if tostring(rooms[i].roomId) == tostring(gainDataInfo[j].roomId) then
          gainDataInfo[j].roomInfo = rooms[i]
        end
      end
    end
    self.pullingTabServerData = false
    HideLoadLoopFrameByTag("RecentlyDataManager:ReqTabService")
    if param.callback then
      param.callback(gainDataInfo, param.customData)
    end
  end
  
  if 0 < #roomIds then
    local roomList = self:ReqRoomsDataInfo(roomIds)
    rspRoomsCallBack(roomList)
  end
end

function RecentlyDataManager:ReqTabLittleGame(param)
  print("--RecentlyDataManager:ReqTabLittleGame--param: ", param)
  if not CheckUin() then
    return
  end
  if not ifNetworkStateOK() then
    return
  end
  if self.pullingTabLittleGameData then
    return
  end
  self.pullingTabLittleGameData = true
  local tabDataInfo = self.allTabLittleGameData
  local len = #tabDataInfo
  local gainDataInfo = {}
  local beginIndex = (param.page - 1) * self.eachPullDataCount + 1
  local pullDataEndIndex = beginIndex + self.eachPullDataCount - 1
  local endIndex = len > pullDataEndIndex and pullDataEndIndex or len
  if len == 0 or beginIndex > endIndex then
    self.pullingTabLittleGameData = false
    if param.callback then
      param.callback()
    end
    return
  end
  ShowLoadLoopFrame(true, "RecentlyDataManager:ReqTabLittleGame")
  local owids = {}
  for i = beginIndex, endIndex do
    local value = tabDataInfo[i]
    table.insert(gainDataInfo, value)
    local hasMapId = false
    for _, id in ipairs(owids) do
      if value.wid == id then
        hasMapId = true
        break
      end
    end
    if not hasMapId then
      table.insert(owids, value.wid)
    end
  end
  
  local function rspMapsCallBack(maps)
    for i = 1, #maps do
      for j = 1, #gainDataInfo do
        if tostring(maps[i].owid) == tostring(gainDataInfo[j].wid) then
          gainDataInfo[j].mapInfo = maps[i]
        end
      end
    end
    HideLoadLoopFrameByTag("RecentlyDataManager:ReqTabLittleGame")
    self.pullingTabLittleGameData = false
    if param.callback then
      param.callback(gainDataInfo, param.customData)
    end
  end
  
  if 0 < #owids then
    self:ReqMapsDataInfo(owids, rspMapsCallBack)
  end
end

function RecentlyDataManager:ReqMapsDataInfo(owids, callback, bForceRequest)
  local function RespMapDataInfo(maps)
    if callback then
      callback(maps)
    end
  end
  
  ReqMapInfo(owids, RespMapDataInfo)
end

function RecentlyDataManager:ReqRoomsDataInfo(roomIds, callback, bForceRequest)
  print("---batch-ReqRoomsDataInfo-roomIds-->", roomIds)
  local roomList = GetInst("RoomService"):GetRoomListByRoomIds(roomIds, nil, nil)
  print("--batch-ReqRoomsDataInfo-roomList-->", roomList)
  return roomList
end

function RecentlyDataManager:PackRoomDesc(roomDesc)
  if not roomDesc then
    return
  end
  local cacheInfo
  local roomType = GetInst("RoomService"):GetRoomTypeByID(roomDesc.room_id)
  if roomType and AllRoomManager.RoomType.QuickupCloudServer ~= roomType then
    cacheInfo = {}
    cacheInfo.roomType = roomType
    cacheInfo.roomID = roomDesc.room_id
    cacheInfo.roomName = roomDesc.room_name
    cacheInfo.mapName = roomDesc.map_name or ""
    cacheInfo.thumbnail = roomDesc.thumbnail
    cacheInfo.mapowid = roomDesc.map_id
    cacheInfo.hostName = roomDesc.nick_name or ""
    cacheInfo.hostUin = roomDesc.uin
    cacheInfo.playerNum = roomDesc.player_num or 0
    cacheInfo.roomCap = roomDesc.room_cap or 6
    cacheInfo.hasPwd = roomDesc.has_password == 1
    cacheInfo.stageLocked = roomDesc.locked or 0
    cacheInfo.connect_mode = roomDesc.connect_mode or 0
    cacheInfo.public_type = roomDesc.public_type or 0
    cacheInfo.ver = roomDesc.room_ver
    cacheInfo.label = roomDesc.label
    cacheInfo.hostHead = {
      model = roomDesc.uicon or 1,
      isHeadAvt = roomDesc.has_avatar,
      iconFrame = roomDesc.uicon_box or 1
    }
    if not cacheInfo.roomName or cacheInfo.roomName == "" then
      cacheInfo.roomName = roomDesc.map_name
    end
    if GetInst("RoomService"):IsOfficialRoomByRoomID(cacheInfo.roomID) then
      cacheInfo.hostName, cacheInfo.hostHead.model = GetInst("PreinstallRoomNameMgrNew"):GetRandomOfficalRole(cacheInfo.roomID)
    end
  end
  return cacheInfo
end

function RecentlyDataManager:SetJoinRoomInfo(info)
  self.joinGameRoomInfo = info
end

function RecentlyDataManager:updatePlayRecordData()
  print("-----RecentlyDataManager:updatePlayRecordData-----")
  if not CheckUin() then
    return
  end
  if not ifNetworkStateOK() then
    return
  end
  if not ClientCurGame or not ClientCurGame:isInGame() then
    print("--RecentlyDataManager:updatePlayRecordData: not InGame")
    return
  end
  if AccountManager and AccountManager:getMultiPlayer() == 0 then
    print("--RecentlyDataManager:updatePlayRecordData: not MultiPlayer")
    return
  end
  if not RentPermitCtrl then
    print("--RecentlyDataManager:updatePlayRecordData: not RentPermitCtrl")
    return
  end
  if not RoomInteractiveData then
    print("--RecentlyDataManager:updatePlayRecordData: not RoomInteractiveData")
    return
  end
  local owid = WorldMgr:getFromWorldID()
  local map = mapservice.mapInfoCache[owid] or mapservice.selfMapInfoList[owid]
  if map then
    print("-----map.casual : ", map.casual)
  end
  local casual_flag = map and map.casual or 0
  local rentRoomId = RentPermitCtrl:GetRentRoomID()
  if rentRoomId then
    local roomType = GetInst("RoomService"):GetRoomTypeByID(rentRoomId)
    if casual_flag ~= 1 and roomType == AllRoomManager.RoomType.QuickupCloudServer then
      print("---is not casual, but QuickupCloudServer---casual_flag, rentRoomId-->", casual_flag, rentRoomId)
      return
    end
  end
  local roomDesc = IsRoomOwner() and AccountManager:getIthRoom(0) or AccountManager:getCurHostRoom()
  print("-----roomDesc : ", roomDesc)
  print("-----RentPermitCtrl.rentRoomInfo : ", RentPermitCtrl.rentRoomInfo)
  print("-----CurWorld:getOWID() : ", CurWorld:getOWID())
  print("-----WorldMgr:getFromWorldID : ", WorldMgr:getFromWorldID())
  print("-----ClientCurGame:getHostUin() : ", ClientCurGame:getHostUin())
  print("-----GetGameInfo():GetRoomHostType() : ", GetGameInfo():GetRoomHostType())
  print("-----GetGameInfo():GetCurrentRentRoomId() : ", GetGameInfo():GetCurrentRentRoomId())
  print("-----RentPermitCtrl:GetRentRoomID() : ", RentPermitCtrl:GetRentRoomID())
  print("-----GetGameInfo():GetCurrentRentRoomUin() : ", GetGameInfo():GetCurrentRentRoomUin())
  print("-----RoomInteractiveData.curInRoomName : ", RoomInteractiveData.curInRoomName)
  local roomId
  local createTime = ""
  local id = ""
  local master = ClientCurGame:getHostUin()
  local hostType = GetGameInfo():GetRoomHostType()
  if hostType == ROOM_SERVER_RENT then
    roomId = tostring(rentRoomId)
    id = rentRoomId or ""
    id = id .. self.key1
    if casual_flag == 1 then
      id = id .. owid
    end
  else
    roomId = tostring(ClientCurGame:getHostUin())
    createTime = roomDesc and tostring(roomDesc.createtime) or ""
    id = tostring(master) .. self.key1 .. owid .. self.key2 .. createTime
  end
  local roomName = RoomInteractiveData.curInRoomName or RentPermitCtrl.rentRoomInfo.room_name
  if not roomName or roomName == "" then
    roomName = roomDesc and (roomDesc.roomname or roomDesc.room_name)
  end
  local extinfo
  if self.joinGameRoomInfo then
    extinfo = {
      hostName = self.joinGameRoomInfo.hostName,
      headInfo = {
        hostUin = self.joinGameRoomInfo.hostUin,
        model = self.joinGameRoomInfo.hostHead.uicon or 1,
        isHeadAvt = self.joinGameRoomInfo.hostHead.has_avatar,
        iconFrame = self.joinGameRoomInfo.hostHead.uicon_box or 1,
        skinId = self.joinGameRoomInfo.hostHead.skinId
      },
      hasPwd = self.joinGameRoomInfo.hasPwd
    }
  elseif casual_flag ~= 1 then
    local roomInfo
    if roomId and roomId ~= "" then
      local roomList = self:ReqRoomsDataInfo({roomId})
      if roomList and roomList[1] then
        roomInfo = roomList[1]
      end
    end
    if roomInfo then
      local packRoom = self:PackRoomDesc(roomInfo)
      extinfo = {
        hostName = packRoom.hostName,
        headInfo = {
          hostUin = packRoom.hostUin,
          model = packRoom.hostHead.uicon or 1,
          isHeadAvt = packRoom.hostHead.has_avatar,
          iconFrame = packRoom.hostHead.uicon_box or 1,
          skinId = packRoom.hostHead.skinId
        },
        hasPwd = packRoom.hasPwd
      }
    else
      local briefInfo
      if master == AccountManager:getUin() then
        briefInfo = ClientCurGame.getPlayerBriefInfo and ClientCurGame:getPlayerBriefInfo(-1)
      else
        briefInfo = ClientCurGame.findPlayerInfoByUin and ClientCurGame:findPlayerInfoByUin(master)
      end
      if briefInfo then
        local isHeadAvt = HeadCtrl:CheckHadAvatarByCustomJson(briefInfo.customjson)
        extinfo = {
          hostName = briefInfo.nickname,
          headInfo = {
            hostUin = briefInfo.uin,
            model = briefInfo.model or 1,
            isHeadAvt = isHeadAvt,
            iconFrame = briefInfo.frameid or 1,
            skinId = briefInfo.accountSkinID
          }
        }
      else
        print("-----briefInfo is null---", briefInfo)
        return
      end
    end
  end
  local data = {
    id = id,
    time = getServerTime(),
    master = master or 0,
    gtype = hostType == ROOM_SERVER_RENT and 2 or 1,
    name = roomName or "",
    casual_flag = casual_flag,
    wid = owid or "0",
    player_count = ClientCurGame:getMaxPlayerNum(),
    extinfo = extinfo
  }
  local uin = AccountManager:getUin() or get_default_uin()
  local url = mapservice.getserver() .. "/miniw/profile/?act=history_record"
  url = UrlAddAuth(url) .. "&uin=" .. uin
  local postBody = {}
  table.insert(postBody, data)
  postBody = table.tostring(postBody)
  print("--RecentlyDataManager:updatePlayRecordData--url--postBody->", url, postBody)
  local retStr = GetInst("GameHallDataManager"):SyncRpcPost(url, postBody, nil, true, false)
  local ret = JSON:decode(retstr)
  print("---RecentlyDataManager:updatePlayRecordData--ret->", ret)
  self.joinGameRoomInfo = nil
end

function RecentlyDataManager:DelPlayRecordData(id)
  if not CheckUin() then
    return
  end
  if not ifNetworkStateOK() then
    return
  end
  local uin = AccountManager:getUin() or get_default_uin()
  local url = mapservice.getserver() .. "/miniw/profile/?act=history_del"
  url = UrlAddAuth(url) .. "&uin=" .. uin .. "&id=" .. id
  print("--RecentlyDataManager:DelPlayRecordData-url->", url)
  ns_http.func.rpc(url, function(ret)
    if ret and ret.ret == 2 then
      print("-RecentlyDataManager:delPlayRecordData not Record id, id=", id)
    end
  end, nil, nil, true)
end

function RecentlyDataManager:TestDelRecord()
  local record = self.localHistoryData[#self.localHistoryData]
  if record then
    self:DelPlayRecordData(record.id)
  end
end
