local IceFieldHomePageModel = Class("IceFieldHomePageModel", ClassList.UIBaseModel)

function IceFieldHomePageModel:Create(param)
  return ClassList.IceFieldHomePageModel.new(param)
end

function IceFieldHomePageModel:Init(param)
  self.super:Init(param)
  self.playerData = {}
  self.recordPlayerUinData = {}
  self.taskTagCfg = {
    {
      id = 1,
      name = GetS(9320004)
    },
    {
      id = 2,
      name = GetS(9320005)
    },
    {
      id = 3,
      name = GetS(9320006)
    }
  }
  self.curTaskListType = 1
end

function IceFieldHomePageModel:SetArchives(archives)
  self.archives = archives
end

function IceFieldHomePageModel:GetArchives()
  return self.archives or {}
end

function IceFieldHomePageModel:IsAdventureType(labelType)
  if labelType == g_WorldType.OWTYPE_SINGLE or labelType == g_WorldType.OWTYPE_EXTREMITY or labelType == g_WorldType.OWTYPE_FREEMODE or labelType == g_WorldType.OWTYPE_CREATE_RUNGAME then
    return true
  end
  return false
end

function IceFieldHomePageModel:GetOneArchiveData(index)
  if self.archives then
    local data = self.archives[index]
    local dataMgrInst = GetInst("NewArchiveLobbyDataManager")
    if data then
      if data.oriType == dataMgrInst.dataType.native_myself then
        if data.worldType == g_WorldType.OWTYPE_SINGLE or data.worldType == g_WorldType.OWTYPE_EXTREMITY or data.worldType == g_WorldType.OWTYPE_FREEMODE or data.worldType == g_WorldType.OWTYPE_CREATE_RUNGAME then
          data.labelName = GetS(6309)
        elseif data.worldType == g_WorldType.OWTYPE_CREATE then
          data.labelName = GetS(6310)
        elseif data.worldType == g_WorldType.OWTYPE_GAMEMAKER then
          if data.editorSceneSwitch == 1 then
            data.labelName = GetS(3807) .. "(" .. GetS(300360) .. ")"
          else
            data.labelName = GetS(3807)
          end
        elseif data.worldType == g_WorldType.OWTYPE_GAMEMAKER_RUN then
          if data.editorSceneSwitch == 1 then
            data.labelName = GetS(3806) .. "(" .. GetS(300360) .. ")"
          else
            data.labelName = GetS(3806)
          end
        elseif data.worldType == g_WorldType.OWTYPE_RECORD then
          data.labelName = GetS(7570)
        else
          data.labelName = GetS(4708)
        end
      end
      local lastTime = self:GetWorldLastTime(data)
      local str = self:GetPlayTimeLblStr(lastTime)
      data.lastPlayStr = str
    end
    return data
  end
end

function IceFieldHomePageModel:GetWorldLastTime(worldInfo)
  local toolInst = GetInst("lobbyDataManager")
  local lastTime = 0
  local downtime = toolInst:GetDownloadTime(worldInfo.worldid) or 0
  lastTime = math.max(downtime, lastTime)
  local worldDesc = AccountManager:findWorldDesc(worldInfo.worldid)
  if worldDesc then
    lastTime = math.max(worldDesc.createtime or 0, lastTime)
    lastTime = math.max(worldDesc.logintime or 0, lastTime)
    lastTime = math.max(worldDesc.nLastBlockChangeTime or 0, lastTime)
    lastTime = math.max(worldDesc.shareVersion or 0, lastTime)
  end
  return lastTime
end

function IceFieldHomePageModel:GetPlayTimeLblStr(lastPlayTime)
  local logintime = lastPlayTime or 0
  local textStr = ""
  if logintime == 0 then
    textStr = ""
  else
    local nowTime = os.time()
    local diffTime = nowTime - logintime
    if 86400 <= diffTime then
      local day = math.floor(diffTime / 86400)
      if day == 1 then
        textStr = GetS(28921)
      elseif 1 < day and day <= 7 then
        textStr = GetS(28922, tostring(day))
      else
        textStr = GetS(28923)
      end
    elseif diffTime < 3600 then
      textStr = GetS(28924)
    elseif diffTime < 86400 then
      local nowYMD = os.date("%Y%m%d", nowTime)
      local logYMD = os.date("%Y%m%d", logintime)
      if nowYMD == logYMD then
        textStr = GetS(28925)
      else
        textStr = GetS(28921)
      end
    end
  end
  return textStr
end

function IceFieldHomePageModel:ReqRoomList(curArchiveMap)
  local reqOwid = curArchiveMap.owid
  local gid = gen_gid()
  local bNeedWaiting = true
  local timeout = timeout or 10
  local url = AccountManager:getRoomServerUrl() .. "/server/room?"
  local reqParams = {
    cmd = "get_map_room_list_display",
    map_type = reqOwid,
    page = 1,
    page_size = 5,
    rent = 1
  }
  local paramStr, md5 = http_getParamMD5_roomServer(reqParams)
  url = url .. paramStr .. "&auth=" .. md5
  ShowLoadLoopFrame(true, "IceFieldHomePageModel:ReqRoomList")
  
  local function callBack(ret)
    HideLoadLoopFrameByTag("IceFieldHomePageModel:ReqRoomList")
    local ok, data = pcall(JSON.decode, JSON, ret)
    if not ok or ret == "" or type(data) ~= "table" then
      data = {}
    end
    local convertDatas = self:TransReqResultData(data, curArchiveMap)
    bNeedWaiting = false
    threadpool:notify(gid, ErrorCode.OK, convertDatas)
  end
  
  ns_http.func.rpc_string_raw(url, callBack, nil, nil, true, true)
  local code, convertDatas
  if bNeedWaiting then
    code, convertDatas = threadpool:wait(gid, timeout)
  end
  return convertDatas
end

function IceFieldHomePageModel:ReqSandBoxRoomList()
  local gid = gen_gid()
  local bNeedWaiting = true
  local timeout = timeout or 10
  local url = AccountManager:getRoomServerUrl() .. "/server/room?"
  local reqParams = {
    cmd = "get_room_list_by_label",
    count = 50,
    is_empty_night = 1,
    game_label = 2,
    uin = AccountManager:getUin() or get_default_uin(),
    country = get_game_country() or "nil",
    lang = get_game_lang() or "nil",
    time = os.time(),
    ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  }
  local s2, _, s2t = get_login_sign()
  reqParams.s2t = s2t
  local paramStr, md5 = http_getParamMD5_roomServer(reqParams)
  url = url .. paramStr .. "&auth=" .. md5
  ShowLoadLoopFrame(true, "IceFieldHomePageModel:ReqSandBoxRoomList")
  
  local function callBack(ret)
    HideLoadLoopFrameByTag("IceFieldHomePageModel:ReqSandBoxRoomList")
    local ok, data = pcall(JSON.decode, JSON, ret)
    if not ok or ret == "" or type(data) ~= "table" then
      data = {}
    end
    local convertDatas
    if data.code == 0 and data.data then
      convertDatas = self:TransReqResultDataNew(data.data)
    end
    bNeedWaiting = false
    threadpool:notify(gid, ErrorCode.OK, convertDatas)
  end
  
  ns_http.func.rpc_string_raw(url, callBack, nil, nil, true, true)
  local code, convertDatas
  if bNeedWaiting then
    code, convertDatas = threadpool:wait(gid, timeout)
  end
  return convertDatas
end

function IceFieldHomePageModel:TransReqResultData(data, curArchiveMap)
  local ret = {}
  local hasCanUseRoom = false
  if data and data.roomlist then
    for index, value in ipairs(data.roomlist) do
      local formatData, canUse = self:ConvertFormatData(value, curArchiveMap)
      if formatData then
        formatData.owid = curArchiveMap.owid
        table.insert(ret, formatData)
        hasCanUseRoom = hasCanUseRoom or canUse
        if formatData.hostUin and self.recordPlayerUinData[formatData.hostUin] == nil then
          self.recordPlayerUinData[formatData.hostUin] = 1
          GetInst("GameHallToolInterface"):AutoBatchReqProfile(formatData.hostUin, function(ret)
            if ret and ret.profile and next(ret.profile) then
              local profile = ret.profile
              if profile and profile.RoleInfo then
                local playerInfo = {
                  HostUin = formatData.hostUin,
                  NickName = profile.RoleInfo and profile.RoleInfo.NickName or "",
                  SkinID = profile.RoleInfo and profile.RoleInfo.SkinID or 0,
                  Model = profile.RoleInfo and profile.RoleInfo.Model or 0,
                  Frame = profile.head_frame_id and profile.head_frame_id or 1
                }
                if 0 >= playerInfo.Model then
                  playerInfo.Model = 2
                end
                self.playerData[formatData.hostUin] = playerInfo
                g_LuaEvent:dispatchEvent(ET.PROFILE_DATA_COMPLETE, playerInfo)
              end
            end
          end)
        end
      end
    end
  end
  local allCloudABSwitch = self:AllCloudABSwitch(curArchiveMap.owid)
  if allCloudABSwitch or not hasCanUseRoom then
    local formatData = {
      hostName = GetS(28839),
      roomName = GetInst("PreinstallRoomNameMgr"):TransShowRoomName(GetS(28839), curArchiveMap.name, curArchiveMap.label),
      hostUin = 1000,
      roomType = AllRoomManager.RoomType.QuickupCloudServer,
      curPlayerNum = 0,
      maxPlayerNum = 6,
      passWord = 0,
      roomID = nil,
      isCaptain = true,
      owid = curArchiveMap.owid
    }
    table.insert(ret, 1, formatData)
  end
  return ret
end

function IceFieldHomePageModel:TransReqResultDataNew(data)
  local ret = {}
  local hasCanUseRoom = false
  if data and data.roomlist then
    for index, value in ipairs(data.roomlist) do
      local formatData = deep_copy_table(value)
      formatData = {
        hostName = value.nick_name,
        roomName = value.room_name,
        hostUin = value.uin,
        roomType = value.connect_mode,
        owid = value.map_id,
        roomID = value.room_id,
        curPlayerNum = value.player_num,
        maxPlayerNum = value.room_cap
      }
      table.insert(ret, formatData)
    end
  end
  return ret
end

function IceFieldHomePageModel:AllCloudABSwitch(owid)
  local switch = GetInst("RoomService"):CheckMapSupportQuickupRent(owid)
  return switch
end

function IceFieldHomePageModel:ConvertFormatData(originData, curArchiveMap)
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
      formatData.roomName = GetInst("PreinstallRoomNameMgr"):TransShowP2PRoomName(formatData.hostName, nil, curArchiveMap.label, roomDesc.extraData, roomDesc.roomname)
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
        local randomName, headModel = GetInst("PreinstallRoomNameMgr"):GetRandomOfficalRole(formatData.roomID)
        formatData.hostName = randomName or roomDesc.nick_name
        formatData.officalHeadModel = headModel
      else
        formatData.hostName = roomDesc.nick_name or "\231\165\158\231\167\152\231\142\169\229\174\182"
      end
      formatData.roomName = GetInst("PreinstallRoomNameMgr"):TransShowRoomName(formatData.hostName, roomDesc.map_name, curArchiveMap.label)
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
        local randomName, headModel = GetInst("PreinstallRoomNameMgr"):GetRandomOfficalRole(formatData.roomID)
        formatData.hostName = randomName or randomName
        formatData.officalHeadModel = headModel
      else
        formatData.hostName = roomDesc.nick_name or "\231\165\158\231\167\152\231\142\169\229\174\182"
      end
      formatData.roomName = GetInst("PreinstallRoomNameMgr"):TransShowRoomName(formatData.hostName, roomDesc.map_name, curArchiveMap.label)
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
    return formatData, AllRoomManager:CheckRoomDescCondition(roomDesc, roomType)
  else
    return nil, false
  end
end

function IceFieldHomePageModel:GetRoomType(roomInfo)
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

function IceFieldHomePageModel:SetMulRoom(roomInfos)
  self.mulRooms = roomInfos
end

function IceFieldHomePageModel:GetMulRoom()
  return self.mulRooms or {}
end

function IceFieldHomePageModel:GetPlayerInfoByuin(uin)
  if self.playerData[uin] ~= nil then
    return self.playerData[uin]
  end
  return nil
end

function IceFieldHomePageModel:SetCurTaskListType(typeIdx)
  self.curTaskListType = typeIdx
end
