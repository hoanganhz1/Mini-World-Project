local CreateServerManager = Class("CreateServerManager")
local instance

function CreateServerManager:GetInst()
  if instance == nil then
    instance = ClassList.CreateServerManager.instance()
  end
  return instance
end

function CreateServerManager:Init()
  self:InitData()
end

function CreateServerManager:InitData()
  self.server_data = {}
  self.ReqState = false
  self.ReqQueue = {}
  self.EveryReqSum = 10
  self.ErrorCount = 0
  self.ErrorMax = 30
  self.Profile = {}
end

function CreateServerManager:SetServerData(val)
  self.server_data = val
end

function CreateServerManager:GetServerID()
  local serverid = ""
  local data = self:GetServerData()
  if data and data._k_ then
    serverid = data._k_
  end
  return serverid
end

function CreateServerManager:GetWorldID()
  local wid = 0
  local data = self:GetServerData()
  if data and data.wid then
    wid = data.wid
  end
  return wid
end

function CreateServerManager:GetServerData()
  return self.server_data
end

function CreateServerManager:GetROOMID()
  local roomId = 0
  local data = self:GetServerData()
  if data and data._k_ then
    local decode = string.split(data._k_, "_")
    roomId = decode[2] or 0
  end
  return roomId
end

function CreateServerManager:GetServerStat()
  local data = self:GetServerData()
  if data and data.stat then
    return data.stat == 1
  end
  return false
end

function CreateServerManager:SetServerName(val)
  if self.server_data.room_name then
    self.server_data.room_name = val
  end
end

function CreateServerManager:SetServerDesc(val)
  if self.server_data.room_memo then
    self.server_data.room_memo = val
  end
end

function CreateServerManager:SetPassword(val)
  if self.server_data.password then
    self.server_data.password = val
  end
end

function CreateServerManager:GetPassword()
  if self.server_data.password then
    return self.server_data.password
  end
  return ""
end

function CreateServerManager:SetAuthFriend(val)
  if self.server_data.auth and self.server_data.auth.af then
    self.server_data.auth.af = val
  end
end

function CreateServerManager:SetAuthWhiteList(val)
  if self.server_data.auth and self.server_data.auth.awl then
    self.server_data.auth.awl = val
  end
end

function CreateServerManager:SetServerStat(val)
  if self.server_data.stat then
    self.server_data.stat = val
  end
end

function CreateServerManager:SetMainTain(val)
  if self.server_data.maintain then
    self.server_data.maintain = val
  end
end

function CreateServerManager:SetNotice(val)
  if self.server_data.notice then
    self.server_data.notice = val
  end
end

function CreateServerManager:GetServerVersion()
  if self.server_data.ver then
    return self.server_data.ver
  end
  return ""
end

function CreateServerManager:ShowServerFrame()
  ShowLoadLoopFrame2(true, "ShowServerFrame")
  GetInst("CreateServer_Server"):ReqServerRoomList(function(ret)
    ShowLoadLoopFrame2(false)
    if ret and ret.ret == 0 and ret.data then
      if next(ret.data) then
        self:SetServerData(ret.data[1])
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/c_hpm_common",
          "miniui/miniworld/c_hpm_common_big0"
        })
        GetInst("MiniUIManager"):OpenUI("CreateServer_Management", "miniui/miniworld/Cloud_Server", "CreateServer_ManagementAutoGen")
      else
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/c_hpm_common",
          "miniui/miniworld/c_hpm_common_big0"
        })
        GetInst("MiniUIManager"):OpenUI("CreateServer_Default", "miniui/miniworld/Cloud_Server", "CreateServer_DefaultAutoGen")
      end
    end
  end)
end

function CreateServerManager:ReqEnterRoom()
  threadpool:work(function()
    local curVersion = GetClientInfo():GetClientVersion()
    local myVer = math.floor(curVersion / 256)
    local version_string = self:GetServerVersion()
    local roomVer = math.floor(GetClientInfo():clientVersionFromStr(version_string) / 256)
    if myVer ~= roomVer then
      ShowGameTips(GetS(572), 3)
      return
    end
    local roomInfo = self:GetServerData()
    self:standReportCloudServerEnterRoom(roomInfo)
    GetInst("RoomService"):EnterRoomByDesc(0, true, roomInfo)
  end)
end

function CreateServerManager:RespCloudServerEnterRoom(result, userdata)
  MiniLog("RespCloudServerEnterRoom result=", table_tostring(result))
  MiniLog("RespCloudServerEnterRoom userdata=", table_tostring(userdata))
  if result and result.ret and result.ret == 0 then
    local roomDesc = userdata.roomDesc
    local auth = result.room_auth == nil and "" or result.room_auth
    AccountManager:setCloudServerAuth(auth)
    if roomDesc then
      roomDesc.ip = result.room_info.ip
      roomDesc.port = result.runtime.port or 0
      roomDesc.player_count = result.runtime.player_count
      if roomDesc.port == 0 then
        return ShowGameTips(GetS(12312))
      end
      if (roomDesc.roomMods == nil or roomDesc.roomMods == "") and result.room_info.roomMods then
        roomDesc.roomMods = result.room_info.roomMods
      end
      if (roomDesc.roomUILibs == nil or roomDesc.roomUILibs == "") and result.room_info.roomUILibs then
        roomDesc.roomUILibs = result.room_info.roomUILibs
      end
      if (roomDesc.roomAudioConfig == nil or roomDesc.roomAudioConfig == "") and result.room_info.roomAudioConfig then
        roomDesc.roomAudioConfig = result.room_info.roomAudioConfig
      end
      AccountManager:addRentHostAddress(userdata.key, roomDesc.ip, roomDesc.port)
      SetCloudRoomModInfo(roomDesc)
      MiniLog("RespCloudServerEnterRoom roomDesc", table_tostring(roomDesc))
      local player_max = result.runtime and result.runtime.player_max and result.runtime.player_max or 6
      if AccountManager:requestConnectRentWorld(result.room_info.room_uin, userdata.password, 0, player_max, 0, userdata.key) then
        GetGameInfo():SetCurrentRentRoomId(userdata.key)
        GetGameInfo():SetCurrentRentRoomUin(result.room_info.room_uin)
        RentPermitCtrl:SetRentRoomInfo(roomDesc)
      else
        ShowGameTips(GetS(573), 3)
        return
      end
    end
  elseif result and result.msg == "error_expire_time" then
    ShowGameTips(GetS(9590) .. ":0", 3)
  elseif result and result.msg == "start_interval_limit" then
    ShowGameTips(GetS(9764), 3)
  elseif result and result.msg == "passcard_expire_time" then
    MessageBox(4, GetS(9800))
  elseif result and result.ret and result.ret == 10 then
    ShowGameTips(GetS(9807), 3)
  elseif result and result.ret and result.ret == 7 then
    ShowGameTips(GetS(500218))
  elseif result and result.ret and result.ret == 3 then
    ShowGameTips(GetS(500219))
  else
    ns_error_msg.show(result, 3)
  end
end

function CreateServerManager:standReportCloudServerEnterRoom()
  local cid = self:GetWorldID()
  local standby1 = "2#2#2#5"
  local worldDesc = AccountManager:findWorldDesc(tonumber(cid))
  if worldDesc then
    local mapMode = worldDesc.worldtype
    local mapState = 2
    local isOwn = worldDesc.realowneruin == AccountManager:getUin() and 1 or 2
    local standby2 = mapMode .. "#" .. mapState .. "#" .. isOwn
    standReportGameOpenParam = {
      sceneid = "6606",
      cardid = "CREATE_SERVER_DETAIL",
      compid = "StartGame",
      cid = self:GetWorldID(),
      standby1 = standby1,
      standby2 = standby2,
      standby3 = self:GetServerID()
    }
    GetInst("ReportGameDataManager"):NewGameLoadParam("6606", "CREATE_SERVER_DETAIL", "StartGame")
  end
end

function CreateServerManager:GetProfileUinAdd(uin)
  if uin and self.Profile[uin] then
    return deep_copy_table(self.Profile[uin])
  end
  self:AddReqQueue(uin)
  return nil
end

function CreateServerManager:GetProfileUin(uin)
  if uin and self.Profile[uin] then
    return deep_copy_table(self.Profile[uin])
  end
  return nil
end

function CreateServerManager:SetProfileUin(uin, info)
  uin = tonumber(uin)
  self.Profile[uin] = info
end

function CreateServerManager:AddReqQueue(uins)
  if type(uins) == "table" then
    for i = 1, #uins do
      table.insert(self.ReqQueue, uins[i])
    end
  else
    table.insert(self.ReqQueue, uins)
  end
  if self.ReqState == false then
    threadpool:work(function()
      self:StartReqQueuePlayerProfile()
    end)
  end
end

function CreateServerManager:ClearQueue()
  self.ReqQueue = nil
  self.ReqQueue = {}
end

function CreateServerManager:StartReqQueuePlayerProfile()
  self.ReqState = true
  while self.ReqState do
    local erq = {}
    local count = 0
    for i = 1, #self.ReqQueue do
      if self:GetProfileUin() then
        table.remove(self.ReqQueue, i)
      else
        count = count + 1
        table.insert(erq, self.ReqQueue[i])
        if count >= self.EveryReqSum then
          break
        end
      end
    end
    local code, ret = GetInst("CreateServer_Server"):ReqPlayerProfile(erq)
    if code == 0 and ret and type(ret) == "table" then
      for i = 1, #ret do
        for j = 1, self.EveryReqSum do
          if self.ReqQueue[j] == ret[i].uin then
            self:SetProfileUin(ret[i].uin, ret[i])
            table.remove(self.ReqQueue, j)
          end
        end
      end
      self.ErrorCount = self.ErrorCount + self.EveryReqSum - #ret
    else
      self.ErrorCount = self.ErrorCount + 5
    end
    if 0 >= #self.ReqQueue or self.ErrorCount > self.ErrorMax then
      self.ErrorCount = 0
      self.ReqState = false
      return
    end
    threadpool:wait(1)
  end
end

function CreateServerManager:GetReqState()
  return self.ReqState
end

function CreateServerManager:SetReqState(val)
  self.ReqState = val
end

function CreateServerManager:SetReqState(val)
  self.ReqState = val
end

function CreateServerManager:SubStringLength(str, numChar)
  local lenInByte = #str
  local count = 0
  local i = 1
  while true do
    local curByte = string.byte(str, i)
    if lenInByte < i then
      break
    end
    local byteCount = 1
    if 0 < curByte and curByte < 128 then
      byteCount = 1
    elseif 128 <= curByte and curByte < 224 then
      byteCount = 2
    elseif 224 <= curByte and curByte < 240 then
      byteCount = 3
    elseif 240 <= curByte and curByte <= 247 then
      byteCount = 4
    else
      break
    end
    i = i + byteCount
    if numChar < i - 1 then
      break
    end
    count = count + 1
  end
  return count
end

function CreateServerManager:CheckConditions()
  if ns_version and ns_version.newframe_serverMapconfig then
    local super_uin_list = ns_version.newframe_serverMapconfig.super_uin_list
    if super_uin_list then
      local uin = AccountManager:getUin()
      local pos_ = string.find("," .. super_uin_list .. ",", "," .. uin .. ",")
      if pos_ then
        return true
      end
    end
    local commonconfig = ns_version.newframe_serverMapconfig.commonconfig
    local swtich = ns_version.newframe_serverMapconfig.select_download_map
    if commonconfig and swtich then
      return check_apiid_ver_conditions(commonconfig, false) and swtich == 1
    end
  end
  return false
end
