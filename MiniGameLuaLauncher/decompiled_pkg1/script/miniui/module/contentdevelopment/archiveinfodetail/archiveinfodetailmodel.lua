local ArchiveInfoDetailModel = Class("ArchiveInfoDetailModel", ClassList.UIBaseModel)

function ArchiveInfoDetailModel:Create(param)
  return ClassList.ArchiveInfoDetailModel.new(param)
end

function ArchiveInfoDetailModel:Init(param)
  self.super:Init(param)
  self.rank_cfg = nil
  self.rank_select_index = nil
  self.reqRankData = {}
end

function ArchiveInfoDetailModel:GetRankCfg()
  if self.rank_cfg == nil or next(self.rank_cfg) == nil then
    self.rank_cfg = GetInst("VisualCfgMgr"):GetCfg("rank", true) or {}
  end
  return self.rank_cfg
end

function ArchiveInfoDetailModel:GetArchiveWorldDesc()
  local incomingParam = self:GetIncomingParam()
  return incomingParam.ArchiveWorldDesc or {}
end

function ArchiveInfoDetailModel:GetCurArchiveMap()
  local incomingParam = self:GetIncomingParam()
  return incomingParam.CurArchiveMap
end

function ArchiveInfoDetailModel:GetCurArchiveMapOptions()
  local incomingParam = self:GetIncomingParam()
  return incomingParam.CurArchiveMapOptions
end

function ArchiveInfoDetailModel:CheckIsCloudSupport(owid)
  return CheckSupportAllCloud_IsSupport(owid)
end

function ArchiveInfoDetailModel:GetRptCreatOID()
  local oID = "SinglePlayerButton"
  return oID
end

function ArchiveInfoDetailModel:GetReportAptTraceid()
  local incomingParam = self:GetIncomingParam()
  if incomingParam then
    local appendReportInfo = incomingParam.AppendReportInfo
    if "table" == type(appendReportInfo) then
      return appendReportInfo.trace_id
    end
  end
  return nil
end

function ArchiveInfoDetailModel:GetJumpId()
  local incomingParam = self:GetIncomingParam()
  if incomingParam then
    local appendReportInfo = incomingParam.AppendReportInfo
    if "table" == type(appendReportInfo) then
      return appendReportInfo.jump_id
    end
  end
  return nil
end

function ArchiveInfoDetailModel:SetDownAutoJumpCreate(value)
  self.downAutoJumpCreate = value
end

function ArchiveInfoDetailModel:GetDownAutoJumpCreate()
  return self.downAutoJumpCreate
end

function ArchiveInfoDetailModel:GetOwid()
  local curArchiveMap = self:GetCurArchiveMap()
  return curArchiveMap.owid
end

function ArchiveInfoDetailModel:GetCasual()
  local curArchiveMap = self:GetCurArchiveMap()
  return curArchiveMap.casual or 0
end

function ArchiveInfoDetailModel:ReqRoomList(call)
  local reqOwid = self:GetOwid()
  local apiId = GetClientInfo():GetAppId()
  local casual = self:GetCasual()
  MiniLog("lwtaoP ReqRoomList = ", reqOwid, apiId, casual)
  local genkey, gid = GetInst("UIEvtHook"):GenKeyWithPrefix("Get_Map_Room_List_Display")
  AccountManager:checkRoomServerLogin(genkey)
  local baseUrl = AccountManager:getRoomServerUrl()
  local frameValue = GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer)
  local url = baseUrl .. "/server/room?"
  local reqParams = {
    apiid = apiId,
    casual = casual,
    cmd = "get_map_room_list_display",
    map_type = reqOwid,
    frame = frameValue,
    page = 1,
    page_size = 50,
    rent = 1
  }
  local paramStr, md5 = http_getParamMD5_roomServer(reqParams)
  url = url .. paramStr .. "&auth=" .. md5
  ShowLoadLoopFrame(true, "ArchiveInfoDetailModel:ReqRoomList")
  
  local function callBack(ret)
    MiniLog("lwtaoP ReqRoomList ", ret)
    if reqOwid == self:GetOwid() then
      HideLoadLoopFrameByTag("ArchiveInfoDetailModel:ReqRoomList")
      local ok, data = pcall(JSON.decode, JSON, ret)
      if not ok then
        data = {}
      end
      local convertDatas, roomDescList = self:TransReqResultData(data)
      self:SetRoomList(convertDatas, roomDescList)
      if call then
        call(reqOwid)
      end
    end
  end
  
  MiniLog("LwtaoP ArchiveInfoDetailModel:ReqRoomList ", url)
  ns_http.func.rpc_string(url, callBack, nil, nil, true, true)
end

function ArchiveInfoDetailModel:TransReqResultData(data)
  local ret = {}
  local roomDescList = {}
  local hasCanUseRoom = false
  if data and data.roomlist then
    for index, value in ipairs(data.roomlist) do
      local formatData, canUse, roomDesc = self:ConvertFormatData(value)
      if formatData then
        table.insert(ret, formatData)
        hasCanUseRoom = hasCanUseRoom or canUse
      end
      if roomDesc then
        table.insert(roomDescList, roomDesc)
      end
    end
  end
  local curArchiveMap = self:GetCurArchiveMap()
  if curArchiveMap and curArchiveMap.casual == 1 then
    local allCloudABSwitch = self:AllCloudABSwitch(curArchiveMap.owid)
    if allCloudABSwitch or not hasCanUseRoom then
      local formatData = {
        hostName = GetS(28839),
        roomName = GetInst("PreinstallRoomNameMgrNew"):TransShowRoomName(GetS(28839), curArchiveMap.name, curArchiveMap.label),
        hostUin = 1000,
        roomType = AllRoomManager.RoomType.QuickupCloudServer,
        curPlayerNum = 0,
        maxPlayerNum = 6,
        passWord = 0,
        roomID = nil,
        isCaptain = true
      }
      table.insert(ret, 1, formatData)
    end
  end
  return ret, roomDescList
end

function ArchiveInfoDetailModel:SetRoomList(formatData, roomDescList)
  self.roomData = formatData or {}
  self.roomDescList = roomDescList or {}
end

function ArchiveInfoDetailModel:GetRoomList()
  local roomlist = self.roomData or {}
  return roomlist
end

function ArchiveInfoDetailModel:GetRoomDescList()
  return self.roomDescList or {}
end

function ArchiveInfoDetailModel:GetIndexRoomItem(index)
  local list = self:GetRoomList()
  return list[index]
end

function ArchiveInfoDetailModel:SetbCanFollow(bCanFollow)
  self.bCanFollow = bCanFollow
end

function ArchiveInfoDetailModel:GetbCanFollow()
  return self.bCanFollow
end

function ArchiveInfoDetailModel:SetLikeAndDislike(bLike, bDislike)
  if bLike ~= nil then
    self.bLike = bLike
  end
  if bDislike ~= nil then
    self.bDislike = bDislike
  end
end

function ArchiveInfoDetailModel:GetLikeAndDislike()
  self.bLike = self.bLike or false
  self.bDislike = self.bDislike or false
  return self.bLike, self.bDislike
end

function ArchiveInfoDetailModel:SetMapTagsCache(tags, cid)
  self.tagsCache = {}
  if "table" == type(tags) then
    local interface = GetInst("MapBindTagsInterface")
    for i, v in ipairs(tags or {}) do
      if interface:IsTagCanShow(v) then
        table.insert(self.tagsCache, v)
      end
    end
    table.sort(self.tagsCache, function(a, b)
      return interface:GetTagSortValue(a) > interface:GetTagSortValue(b)
    end)
  end
end

function ArchiveInfoDetailModel:GetMapTagsCache()
  return self.tagsCache or {}
end

function ArchiveInfoDetailModel:GetMapTagsCacheByIndex(idx)
  return self.tagsCache[idx]
end

function ArchiveInfoDetailModel:ConvertFormatData(originData)
  local curArchiveMap = self:GetCurArchiveMap() or {}
  local formatData
  local roomType = self:GetRoomType(originData)
  local filterCondition = {}
  filterCondition.ver = false
  filterCondition.freePlayer = false
  filterCondition.password = false
  filterCondition.locked = true
  filterCondition.connect_mode = true
  filterCondition.public_type = true
  local roomDesc
  if roomType == AllRoomManager.RoomType.Normal then
    roomDesc = AllRoomManager:TransHttpNormalRoomNotAdd(originData)
    if AllRoomManager:CheckRoomDescCondition(roomDesc, roomType, filterCondition) then
      formatData = {}
      formatData.roomID = tostring(roomDesc.owneruin)
      formatData.roomType = GetInst("RoomService"):GetRoomTypeByID(formatData.roomID)
      formatData.hostName = roomDesc.ownername or "\231\165\158\231\167\152\231\142\169\229\174\182"
      formatData.roomName = GetInst("PreinstallRoomNameMgrNew"):TransShowP2PRoomName(formatData.hostName, nil, curArchiveMap.label, roomDesc.extraData, roomDesc.roomname)
      formatData.hostUin = roomDesc.owneruin
      formatData.curPlayerNum = roomDesc.nplayers or 0
      formatData.maxPlayerNum = roomDesc.maxplayers or 6
      if type(roomDesc.password) == "number" then
        formatData.passWord = roomDesc.password
      elseif type(roomDesc.password) == "string" then
        formatData.passWord = #roomDesc.password > 0 and 1 or 0
      else
        formatData.passWord = 0
      end
    end
  elseif roomType == AllRoomManager.RoomType.CloudServer then
    roomDesc = originData
    if AllRoomManager:CheckRoomDescCondition(roomDesc, roomType, filterCondition) then
      formatData = {}
      formatData.roomID = tostring(roomDesc._k_)
      formatData.roomType = GetInst("RoomService"):GetRoomTypeByID(formatData.roomID)
      if GetInst("RoomService"):IsOfficialRoomByRoomID(formatData.roomID) then
        local randomName = GetInst("PreinstallRoomNameMgrNew"):GetRandomOfficalRole(formatData.roomID)
        formatData.hostName = randomName or roomDesc.nick_name
      else
        formatData.hostName = roomDesc.nick_name or "\231\165\158\231\167\152\231\142\169\229\174\182"
      end
      formatData.roomName = GetInst("PreinstallRoomNameMgrNew"):TransShowRoomName(formatData.hostName, roomDesc.map_name, curArchiveMap.label)
      local ruin, rid = getRoomUinAndRoomID(formatData.roomID)
      formatData.hostUin = ruin
      formatData.curPlayerNum = roomDesc.player_count or 0
      formatData.maxPlayerNum = roomDesc.player_max or 6
      if type(roomDesc.password) == "number" then
        formatData.passWord = roomDesc.password
      elseif type(roomDesc.password) == "string" then
        formatData.passWord = #roomDesc.password > 0 and 1 or 0
      else
        formatData.passWord = 0
      end
      formatData.roomType = GetInst("RoomService"):GetRoomTypeByID(formatData.roomID)
    end
  elseif roomType == AllRoomManager.RoomType.QuickupCloudServer then
    roomDesc = originData
    if AllRoomManager:CheckRoomDescCondition(roomDesc, roomType, filterCondition) then
      formatData = {}
      formatData.roomID = tostring(roomDesc.roomid)
      formatData.roomType = GetInst("RoomService"):GetRoomTypeByID(formatData.roomID)
      if GetInst("RoomService"):IsOfficialRoomByRoomID(formatData.roomID) then
        local randomName = GetInst("PreinstallRoomNameMgrNew"):GetRandomOfficalRole(formatData.roomID)
        formatData.hostName = randomName or randomName
      else
        formatData.hostName = roomDesc.nick_name or "\231\165\158\231\167\152\231\142\169\229\174\182"
      end
      formatData.roomName = GetInst("PreinstallRoomNameMgrNew"):TransShowRoomName(formatData.hostName, roomDesc.map_name, curArchiveMap.label)
      formatData.hostUin = roomDesc.uin
      formatData.curPlayerNum = roomDesc.player_num or 0
      formatData.maxPlayerNum = roomDesc.room_cap or 6
      if type(roomDesc.passwd) == "number" then
        formatData.passWord = roomDesc.passwd
      elseif type(roomDesc.passwd) == "string" then
        formatData.passWord = 0 < #roomDesc.passwd and 1 or 0
      else
        formatData.passWord = 0
      end
    end
  end
  if formatData and roomDesc then
    return formatData, AllRoomManager:CheckRoomDescCondition(roomDesc, roomType), roomDesc
  else
    return nil, false, roomDesc
  end
end

function ArchiveInfoDetailModel:AllCloudABSwitch(owid)
  local switch = GetInst("RoomService"):CheckMapSupportQuickupRent(owid)
  return switch
end

function ArchiveInfoDetailModel:GetRoomType(roomInfo)
  if roomInfo then
    if roomInfo.is_cloud then
      return AllRoomManager.RoomType.QuickupCloudServer
    elseif roomInfo._k_ then
      return AllRoomManager.RoomType.CloudServer
    else
      return AllRoomManager.RoomType.Normal
    end
  end
end

function ArchiveInfoDetailModel:SetMapTags(tag)
  self.taglist = self.taglist or {}
  table.insert(self.taglist, tag)
  if #self.taglist < 2 then
    return
  end
  table.sort(self.taglist, function(a, b)
    return a.idx < b.idx
  end)
end

function ArchiveInfoDetailModel:GetMapTags()
  return self.taglist or {}
end

function ArchiveInfoDetailModel:ToolFunc_IsAnnualSelectionMap(owid)
  local title = ""
  local isOk, ret = pcall(function()
    local tmp = ns_ma.annual_selection
    if "table" == type(tmp) and owid then
      for key, maplist in pairs(tmp) do
        if "table" == type(maplist) and maplist[owid] then
          title = key
          return true
        end
      end
    end
    return false
  end)
  return isOk and ret, title
end

function ArchiveInfoDetailModel:SetSinglePlayButtonUpdateStatus(bNotUpdate)
  if self.singleButtonNotUpdate == false then
    return
  end
  self.singleButtonNotUpdate = bNotUpdate
end

function ArchiveInfoDetailModel:GetSinglePlayButtonUpdateStatus()
  return self.singleButtonNotUpdate or false
end

function ArchiveInfoDetailModel:CheckMapIsUpdate(fromowid, share_version)
  local downloadList = GetInst("lobbyDataManager"):GetArchiveListData()
  local isUpdate = false
  for i, v in ipairs(downloadList or {}) do
    if v then
      local d_mapid = v.worldid
      local d_worldInfo = AccountManager:findWorldDesc(d_mapid)
      local d_fromowid = d_worldInfo.fromowid
      local d_share_version = d_worldInfo.shareVersion
      if fromowid == d_fromowid and share_version > d_share_version then
        isUpdate = true
      end
    end
  end
  return isUpdate
end

function ArchiveInfoDetailModel:GetCreatorMapData()
  local map_list = creator_data_config.map_list or {}
  local curArchiveMap = self:GetCurArchiveMap() or {}
  local owid = tostring(curArchiveMap.owid or 0)
  local creator_data = map_list[owid]
  return creator_data
end

function ArchiveInfoDetailModel:SetRankSelect(rank_select_index)
  self.rank_select_index = rank_select_index
end

function ArchiveInfoDetailModel:GetRankSelect()
  local rank_select_index = self.rank_select_index
  return rank_select_index
end

function ArchiveInfoDetailModel:SetRankList(data)
  self.rankData = data
end

function ArchiveInfoDetailModel:GetRankList()
  local reqRankData = self.reqRankData or {}
  local rank = reqRankData.rank or {}
  local ranklist = rank.rank or {}
  return ranklist
end

function ArchiveInfoDetailModel:GetRankMine()
  local reqRankData = self.reqRankData or {}
  local rank = reqRankData.rank or {}
  local mine = rank.mine or {}
  return mine
end

function ArchiveInfoDetailModel:GetRankSelectData()
  local rank = self:GetRankList()
  local select_idx = self:GetRankSelect()
  local itemData = {}
  if select_idx then
    itemData = rank[select_idx + 1] or {}
  else
    itemData = self:GetRankMine()
  end
  return itemData
end

function ArchiveInfoDetailModel:SetReqRankData(data)
  self.reqRankData = data or {}
end

function ArchiveInfoDetailModel:ReqRankList(action, call)
  local reqOwid = self:GetOwid()
  action = action or "day_rank"
  local server = ClientUrl:GetUrlString("HttpArchiveInfoDetailRank", "miniw/creator_data_rank/?")
  local url = server
  local myuin = AccountManager:getUin()
  url = url .. "act=" .. action .. "&wid=" .. reqOwid .. "&uin=" .. myuin
  url = UrlAddAuth(url)
  ShowLoadLoopFrame(true, "ArchiveInfoDetailModel:ReqRankList")
  
  local function callBack(ret)
    if reqOwid == self:GetOwid() then
      HideLoadLoopFrameByTag("ArchiveInfoDetailModel:ReqRankList")
      if ret and ret.ret == 0 then
        local data = ret or {}
        self:SetReqRankData(data)
        if call then
          call(reqOwid)
        end
      else
        local env = get_game_env()
        if env == 1 and ret then
          ShowGameTips(ret.msg or GetS(104029))
        else
          ShowGameTips(GetS(104029))
        end
      end
    end
  end
  
  ns_http.func.rpc(url, callBack, nil, nil, true, true)
end
