local CloudArchiveService = Class("CloudArchiveService")
local instance
local ArchiveCloudDownloadUrls = {}
local downloadStartPercent = 30

function DebugCloudArchiveLog(...)
  MiniLog("CloudArchive_debug", ...)
end

function ErrorCloudArchiveLog(...)
  MiniLog("CloudArchive_debug Err!!!", ...)
end

function DebugCloudArchiveToast(text)
  do return end
  ShowGameTips(text)
end

local function GetRoomUin_And_ID_By_k_(_k_)
  if not _k_ then
    DebugCloudArchiveLog("GetRoomIDBy_k_ _k_ == nil")
    return nil
  end
  local kList = split(_k_, "_")
  if #kList < 2 then
    DebugCloudArchiveLog("GetRoomIDBy_k_ _k_ not available, value =", _k_)
    return nil
  end
  return kList[1], kList[2]
end

function IsInCloudArchiveMap()
  local room_info = RentPermitCtrl.rentRoomInfo
  if room_info.isCloudArchive then
    return true
  end
  return false
end

function CheckIsCloudArchiveByRoom_K(_k_)
  if not _k_ then
    return false
  end
  local ouin, roomIndex = getRoomUinAndRoomID(_k_)
  if not ouin or not roomIndex then
    return false
  end
  if 0 < roomIndex and roomIndex < 1000000 then
    return true
  end
  return false
end

function CloudArchiveService:GetInst()
  if instance == nil then
    instance = ClassList.CloudArchiveService.instance()
  end
  return instance
end

function CloudArchiveService:Init()
  self.CloudArchiveInterface = GetInst("CloudArchiveInterface")
  self.localMyCloudArchiveDataKey = "LocalMyCloudArchiveDataKey"
  self.localUploadingArchiveDataKey = "LocalUploadingArchiveDataKey"
  self.localRemoteConfigDataKey = "LocalRemoteConfigDataKey"
  self.cloudArchivePWdKey = "CloudArchivePWdKey"
  self.cloudArchiveRecordKey = "CloudArchiveRecordKey"
  self.eventMgr = GetInst("eventMgr")
  self.backupService = GetInst("CloudArchiveBackupService")
  self.backupService:setMainService(self)
  self.cloudarchiveNeedReset = true
  self:ResetData()
  self:RegiestEvent()
  DebugCloudArchiveLog("CloudArchiveService init finish")
end

function CloudArchiveService:ResetData()
  DebugCloudArchiveLog("CloudArchiveService:ResetData", self.cloudarchiveNeedReset)
  if not self.cloudarchiveNeedReset then
    return
  end
  self.cloudarchiveNeedReset = false
  self.uploadMapRentResp = {}
  self.myCloudArchiveList = nil
  self.selfArchiveListGetOnce = false
  self.myCloudArchiveList = self:GetLocalMyCloudArchiveList()
  self.uploadArchiveRecord = self:GetLocalUploadingArchiveList()
  if self.backupService then
    self.backupService:ResetData()
  end
end

function CloudArchiveService:CheckIsCloudArchiveEnable()
  self.isCloudArchiveEnable = CheckIsOverseaCloudArchiveEnable()
  return self.isCloudArchiveEnable
end

function CloudArchiveService:CheckArchiveValid()
  if self.selfArchiveListGetOnce and not self.archiveRecoverFinish then
    do
      local MapArchiveListData = GetInst("lobbyDataManager"):GetArchiveListData()
      local archiveMapListNum = #MapArchiveListData
      for i = 1, archiveMapListNum do
        local mapid = MapArchiveListData[i].worldid
        local worldInfo = AccountManager:findWorldDesc(mapid)
        if worldInfo and (worldInfo.iCloudArchive == nil or worldInfo.iCloudArchive == 0 and self:IsMyCloudArchive(mapid)) then
          DebugCloudArchiveLog("\230\151\167\228\186\145\229\173\152\230\161\163 \230\160\135\229\191\151\228\189\141\229\188\130\229\184\184", mapid)
        end
      end
    end
    self.archiveRecoverFinish = true
  end
end

function CloudArchiveService:CheckHistoryRecordValid()
  if not self.selfArchiveListGetOnce then
    return
  end
  local cloudArchivePlayedRecently = self:GetPlayedRecently()
  local recentlyOpenedWorldList = AccountManager:getMyRecentlyOpenedWorldList()
  if recentlyOpenedWorldList and cloudArchivePlayedRecently and next(cloudArchivePlayedRecently) then
    local archiveMapListNum = #cloudArchivePlayedRecently
    for i = 1, archiveMapListNum do
      local cell = cloudArchivePlayedRecently[i]
      self:GetPlayerCloudArchiveList(cell.owner_uin, function(callbackData, ret)
        if callbackData and ret == ErrorCode.OK then
          local findedRecord = false
          for index, value in ipairs(callbackData) do
            if value._k_ == cell._k_ and value.wid == cell.wid then
              findedRecord = true
              break
            end
          end
          if findedRecord == false then
          end
        else
        end
      end)
    end
  end
end

function CloudArchiveService:ViewReport(componentID, event_code, standby1, standby2, standby3)
  DebugCloudArchiveLog("CreateRoleWithSkinMain:ViewReport", componentID, event_code, standby1, standby2, standby3)
  standReportEvent("4", "NEWPLAYER_ROLE_BUILD", componentID, event_code, {
    standby1 = standby1,
    standby2 = standby2,
    standby3 = standby3
  })
end

function CloudArchiveService:ShowCommonErrorTips(callbackData)
  if callbackData then
    ShowGameTips(GetS(16165) .. "(" .. tostring(callbackData.ret) .. ")")
  else
    ShowGameTips(GetS(30195))
  end
end

function CloudArchiveService:GetMyCloudArchiveList(callback, forceUpdate)
  if not forceUpdate and self.myCloudArchiveList ~= nil and callback then
    callback(self.myCloudArchiveList)
  end
  self:GetPlayerCloudArchiveList(AccountManager:getUin(), function(callbackData, ret)
    if ret == ErrorCode.OK then
      self.myCloudArchiveList = callbackData
      self.selfArchiveListGetOnce = true
      DebugCloudArchiveLog("\230\156\172\229\156\176\228\184\170\228\186\186\228\186\145\229\173\152\230\161\163\229\136\151\232\161\168\230\149\176\230\141\174\230\155\180\230\150\176\230\136\144\229\138\159")
      self:SaveLocalMyCloudArchiveList(callbackData)
      self:CheckActiveArchive(callbackData)
    else
    end
    if callback then
      callback(self.myCloudArchiveList, ret)
    end
  end)
end

function CloudArchiveService:SaveLocalMyCloudArchiveList(dataTable)
  local dataStr = table_tostring(dataTable or {})
  setkv(self.localMyCloudArchiveDataKey, dataStr, self.cloudArchiveRecordKey)
end

function CloudArchiveService:GetLocalMyCloudArchiveList()
  local dataStr = getkv(self.localMyCloudArchiveDataKey, self.cloudArchiveRecordKey)
  if dataStr then
    local dataTable = table_loadstring(dataStr)
    return dataTable
  end
  return {}
end

function CloudArchiveService:IsMyCloudArchive(worldid)
  if not self.myCloudArchiveList or #self.myCloudArchiveList <= 0 then
    return false
  end
  for index, value in ipairs(self.myCloudArchiveList) do
    if tonumber(value.wid) == tonumber(worldid) then
      return true, value, index
    end
  end
  return false
end

function CloudArchiveService:GetMyCloudArchiveInfo(worldid)
  if not worldid then
    return nil
  end
  if not self.myCloudArchiveList or #self.myCloudArchiveList <= 0 then
    return nil
  end
  for index, value in ipairs(self.myCloudArchiveList) do
    if value.wid and tonumber(value.wid) == tonumber(worldid) then
      return value, index
    end
  end
  return nil
end

function CloudArchiveService:GetPlayerCloudArchiveList(playerLongUin, callback)
  if string.len(playerLongUin) < 10 then
    DebugCloudArchiveLog("GetPlayerCloudArchiveList, input uin is wrong, value =", playerLongUin)
    return
  end
  local inputParam = {op_uin = playerLongUin}
  local inputUserData = {testUserdata = "userdata1"}
  self.CloudArchiveInterface:GetUinRoomList(inputParam, inputUserData, function(callbackData, userData)
    if callbackData and callbackData.ret == ErrorCode.OK and callbackData.data then
      local size = #callbackData.data
      self:SetMaxActiveNum(callbackData.activevalue)
      self:SaveOtherPlayerArchiveData(playerLongUin, callbackData.data)
      if callback then
        callback(callbackData.data, callbackData.ret)
      end
    else
      self:ShowCommonErrorTips(callbackData)
      if callback and callbackData then
        callback(callbackData.data, callbackData.ret)
      end
    end
    DebugCloudArchiveLog("GetUinRoomList callback callbackData =", table.tostring(callbackData))
    DebugCloudArchiveLog("GetUinRoomList callback userData =", table.tostring(userData))
  end)
end

function CloudArchiveService:GetArchiveMapInfo(worldid)
  return self.archiveMapInfo and self.archiveMapInfo[worldid]
end

function CloudArchiveService:SaveArchiveMapInfo(mapsData)
  if not self.archiveMapInfo then
    self.archiveMapInfo = {}
  end
  for idx, oneMap in ipairs(mapsData) do
    local oneMapInfo = {
      owid = oneMap.owid,
      size = oneMap.size,
      name = oneMap.name,
      memo = oneMap.memo
    }
    self.archiveMapInfo[oneMap.owid] = oneMapInfo
  end
end

function CloudArchiveService:AddParamToCloudList(mapsData)
  if type(self.myCloudArchiveList) ~= "table" then
    return
  end
  for index, oneRoom in ipairs(self.myCloudArchiveList) do
    for idx, oneMap in ipairs(mapsData) do
      if oneRoom.wid == oneMap.owid then
        oneRoom.size = oneMap.size
        break
      end
    end
  end
end

function CloudArchiveService:MakeAndStashNewWorldID()
  self.readyToUseCloudArchiveID = GetClientInfo():getOWlistUinOWID()
  DebugCloudArchiveLog("CloudArchiveService:MakeNewWorldID make new world id =", self.readyToUseCloudArchiveID)
  return self.readyToUseCloudArchiveID
end

function CloudArchiveService:OrganizeShareData(worldname, worldDes, callbackFn)
  local ShareParam = {}
  ShareParam.name = worldname
  ShareParam.desc = worldDes
  ShareParam.label = 2
  ShareParam.open = 2
  ShareParam.canrecord = 0
  ShareParam.templateType = 0
  ShareParam.priceType = 0
  ShareParam.price = 0
  ShareParam.worldname = worldname
  ShareParam.memo = worldDes
  ShareParam.callback = callbackFn
  return ShareParam
end

function CloudArchiveService:CheckVersionIsOK(roomInfo)
  local versionRange = 0
  if roomInfo.ver and 0 < string.len(roomInfo.ver) then
    local version_archive = GetClientInfo():clientVersionFromStr(roomInfo.ver)
    if version_archive then
      version_archive = math.floor(version_archive / 255)
      local version_now_ = GetClientInfo():GetClientVersion()
      version_now_ = math.floor(version_now_ / 255)
      versionRange = version_archive - version_now_
      DebugCloudArchiveLog("CloudArchiveService:CheckVersionIsOK version_archive:", version_archive, "version_now_:", version_now_)
    end
  end
  DebugCloudArchiveLog("CloudArchiveService:CheckVersionIsOK versionRange:", versionRange, "stat:", roomInfo.stat)
  local roomIsActive = roomInfo.stat or 0
  if self:IsMyCloudArchive(roomInfo.wid) then
    if roomIsActive == 1 then
      if 0 < versionRange then
        ShowUploadVersionMsg(55534)
        return false
      elseif versionRange < 0 then
        ShowGameTips(GetS(55538), 3)
        return false
      end
    elseif 0 < versionRange then
      ShowUploadVersionMsg(55534)
      return false
    end
  elseif 0 < versionRange then
    ShowUploadVersionMsg(55534)
    return false
  elseif versionRange < 0 then
    ShowGameTips(GetS(55535), 3)
    return false
  end
  return true
end

function CloudArchiveService:EnterCloudArchiveGame(roomInfo, roonIndex, password, enterCallback)
  if not roomInfo then
    DebugCloudArchiveLog("EnterCloudArchiveGame error roomInfo = nil")
    if enterCallback then
      enterCallback(false)
    end
    return
  end
  local serverid = roomInfo._k_
  if not serverid then
    DebugCloudArchiveLog("EnterCloudArchiveGame _k_ not available, roomInfo['_k_'] = nil")
    if enterCallback then
      enterCallback(false)
    end
    return
  end
  if not self:CheckVersionIsOK(roomInfo) then
    return
  end
  local room_wonner, roomID = GetRoomUin_And_ID_By_k_(roomInfo._k_)
  local tapInPassword = password ~= nil
  if self.isEntering == true then
    DebugCloudArchiveLog("EnterCloudArchiveGame isEntering")
    return
  end
  if self:IsMyCloudArchive(roomInfo.wid) then
    roomInfo.input_password = roomInfo.password
    password = roomInfo.password
  elseif roomInfo.password ~= "" and roomInfo.input_password == nil then
    local function passInputCallBack(password, isRemember)
      local newTable = deep_copy_table(roomInfo)
      
      newTable.input_password = password
      newTable.remember_password = isRemember
      self:EnterCloudArchiveGame(newTable, roonIndex, password, enterCallback)
    end
    
    GetInst("UIManager"):Open("RoomPassWordInput", {
      callBack = passInputCallBack,
      title = GetS(55184),
      defaultText = GetS(55185),
      popupCallfn = function()
        standReportEvent("9944", "Cloud_Password_Popup", "", "view", {
          cid = roomInfo.wid,
          standby3 = room_wonner
        })
      end,
      clickCallfn = function(isRemember)
        standReportEvent("9944", "CLOUD_PASSWORD_POPUP", "Enter", "click", {
          cid = roomInfo.wid,
          standby1 = isRemember and 1 or 2,
          standby3 = room_wonner
        })
      end,
      clickCheckBoxfn = function(isSel)
        if not isSel then
          clearkv(self.cloudArchivePWdKey .. roomInfo._k_, self.cloudArchiveRecordKey)
        end
      end
    })
    GetInst("UIManager"):GetCtrl("RoomPassWordInput"):ShowRememberPassword()
    local rememberPWD = getkv(self.cloudArchivePWdKey .. roomInfo._k_, self.cloudArchiveRecordKey)
    DebugCloudArchiveLog("rememberPWD get", roomInfo._k_, rememberPWD)
    GetInst("UIManager"):GetCtrl("RoomPassWordInput"):SetDefaultPassWord(rememberPWD)
    return
  end
  local inputParam = {
    room_uin = room_wonner,
    room_id = roomID,
    password = roomInfo.input_password
  }
  local inputUserData = {
    key = serverid,
    roomDesc = roomInfo,
    room_uin = room_wonner,
    password = password or "",
    tapInPassword = tapInPassword,
    remember_password = roomInfo.remember_password
  }
  self.isEntering = true
  DebugCloudArchiveToast("\230\173\163\229\156\168\229\135\134\229\164\135\232\191\155\229\133\165\230\136\191\233\151\180\239\188\140\230\139\137\229\143\150\230\136\191\233\151\180\229\156\176\229\157\128\228\184\173")
  ShowNoTransparentLoadLoop()
  local enterRoomOvertimeTimer = GetInst("MiniUIScheduler"):regGloabel(function(dt)
    HideNoTransparentLoadLoop()
  end, 60, 0, 0, false)
  self.CloudArchiveInterface:EnterRoom(inputParam, inputUserData, function(callbackData, userData)
    self.isEntering = false
    HideNoTransparentLoadLoop()
    GetInst("MiniUIScheduler"):unreg(enterRoomOvertimeTimer)
    if callbackData and callbackData.ret == ErrorCode.OK then
      if tapInPassword then
        standReportEvent("9944", "CLOUD_PASSWORD_POPUP", "Enter", "success", {
          cid = roomInfo.wid,
          standby1 = userData.remember_password and 1 or 2,
          standby3 = room_wonner
        })
      end
      GetInst("lobbyDataManager"):AddLastEditTime(roomInfo.wid, os.time())
      self:RespCloudServerEnterRoom(callbackData, userData, enterCallback)
    else
      if callbackData then
        if callbackData.msg == "error_password" then
          ShowGameTips(GetS(567))
          clearkv(self.cloudArchivePWdKey .. roomInfo._k_, self.cloudArchiveRecordKey)
        elseif callbackData.msg == "error_stat_not_RUNNING" then
          ShowGameTips(GetS(55269))
        elseif callbackData.msg == "black_list" then
          ShowGameTips(GetS(50221))
        elseif callbackData.msg == "client version not match with cloud room" then
          ShowGameTips(GetS(572))
        elseif callbackData.msg == "player_full" then
          ShowGameTips(GetS(55134))
        else
          self:ShowCommonErrorTips(callbackData)
        end
      end
      if tapInPassword then
        standReportEvent("9944", "Cloud_Password_Popup", "Enter", "failed", {
          cid = roomInfo.wid,
          standby2 = tostring(callbackData and callbackData.msg),
          standby3 = room_wonner
        })
      end
      if enterCallback then
        enterCallback(false)
      end
    end
    DebugCloudArchiveLog("EnterRoom callback callbackData =", table.tostring(callbackData))
    DebugCloudArchiveLog("EnterRoom callback userData =", table.tostring(userData))
  end)
end

function CloudArchiveService:RespCloudServerEnterRoom(result, userdata, enterCallback)
  print("RespCloudServerEnterRoom result=", result)
  print("RespCloudServerEnterRoom userdata=", userdata)
  if result and result.ret and result.ret == 0 then
    local roomDesc = userdata.roomDesc
    local auth = result.room_auth == nil and "" or result.room_auth
    AccountManager:setCloudServerAuth(auth)
    if roomDesc then
      roomDesc.ip = result.room_info.ip
      roomDesc.port = result.runtime.port or 0
      roomDesc.player_count = result.runtime.player_count
      print("RespCloudServerEnterRoom roomDesc=", roomDesc)
      if roomDesc.port == 0 then
        self.isEntering = false
        if enterCallback then
          enterCallback(false)
        end
        return ShowGameTips(GetS(12312))
      end
      if (roomDesc.roomMods == nil or roomDesc.roomMods == "") and result.room_info.roomMods then
        roomDesc.roomMods = result.room_info.roomMods
        print("RespCloudServerEnterRoom roomMods:", roomDesc.roomMods)
      end
      if (roomDesc.roomUILibs == nil or roomDesc.roomUILibs == "") and result.room_info.roomUILibs then
        roomDesc.roomUILibs = result.room_info.roomUILibs
      end
      if (roomDesc.roomAudioConfig == nil or roomDesc.roomAudioConfig == "") and result.room_info.roomAudioConfig then
        roomDesc.roomAudioConfig = result.room_info.roomAudioConfig
      end
      if (roomDesc.roomTranslate == nil or roomDesc.roomTranslate == "") and result.room_info.roomTranslate then
        roomDesc.roomTranslate = result.room_info.roomTranslate
      end
      AccountManager:addRentHostAddress(userdata.key, roomDesc.ip, roomDesc.port)
      SetCloudRoomModInfo(roomDesc)
      local player_max = result.runtime and result.runtime.player_max and result.runtime.player_max or 40
      CloudRoomEntranceCtrl:ClearRoomInfo()
      CloudRoomEntranceCtrl.maxplayers = player_max
      CloudRoomEntranceCtrl.roomName = roomDesc.room_name
      CloudRoomEntranceCtrl.playerNum = result.runtime.player_count
      CloudRoomEntranceCtrl._k_ = roomDesc._k_
      CloudRoomEntranceCtrl.isDoCloudServerProcess = true
      CloudRoomEntranceCtrl.curAid = roomDesc.wid
      CloudRoomEntranceCtrl.auth = roomDesc.auth
      CloudRoomEntranceCtrl.friend_interact = roomDesc.friend_interact
      CloudRoomEntranceCtrl.isCloudArchive = true
      CloudRoomEntranceCtrl.gameLabel = roomDesc.label
      CloudRoomEntranceCtrl.worldType = roomDesc.worldtype
      if AccountManager:requestConnectRentWorld(result.room_info.room_uin, userdata.password, 0, player_max, 0, userdata.key) then
        ShowLoadLoopFrame(true, "file:CloudServerLobbyCtrl -- func:RespCloudServerEnterRoom")
        if mComeBackInlineState ~= 0 then
          StatisticComeBackFastIn(AllRoomManager.RoomType.CloudServer, roomDesc, 9)
        end
        local worldListRecentlyOpened = AccountManager:getMyRecentlyOpenedWorldList()
        worldListRecentlyOpened:saveRecentlyPlayedMap(roomDesc._k_, roomDesc.wid, roomDesc.thumbnail, "", roomDesc.room_name, JOIN_ROOM)
        local o_uin, o_roomid = GetRoomUin_And_ID_By_k_(roomDesc._k_)
        worldListRecentlyOpened:saveLastJoinRoomInfo(result.room_info.room_uin, roomDesc._k_, o_roomid)
        if userdata.remember_password and userdata.password and string.len(userdata.password) then
          setkv(self.cloudArchivePWdKey .. roomDesc._k_, userdata.password, self.cloudArchiveRecordKey)
        else
          clearkv(self.cloudArchivePWdKey .. roomDesc._k_, self.cloudArchiveRecordKey)
        end
        if enterCallback then
          enterCallback(true)
        end
      else
        if enterCallback then
          enterCallback(false)
        end
        if userdata.tapInPassword then
          standReportEvent("4", "Cloud_Password_Popup", "Enter", "failed", {
            cid = userdata.roomDesc.wid,
            standby2 = "",
            standby3 = userdata.roomDesc.room_uin
          })
        end
        ShowGameTips(GetS(573), 3)
        self.isEntering = false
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
  else
    ns_error_msg.show(result, 3)
  end
  self.isEntering = false
end

function CloudArchiveService:ActivedAmountToTotal()
  if self.myCloudArchiveList == nil then
    DebugCloudArchiveLog("ActivedAmountToTotal error!, self.myCloudArchiveList == nil")
    return 0
  end
  local count = 0
  for index, info in pairs(self.myCloudArchiveList) do
    if info.stat == 1 then
      count = count + 1
    end
  end
  return count
end

function CloudArchiveService:GetMyArchiveRoomName(worldid)
  if not self.myCloudArchiveList or #self.myCloudArchiveList <= 0 then
    return nil
  end
  for index, value in ipairs(self.myCloudArchiveList) do
    if tonumber(value.wid) == tonumber(worldid) then
      return value.room_name or value.map_name or value.origin_name
    end
  end
  return nil
end

function CloudArchiveService:GetMyArchiveRoomDesc(worldid)
  if not self.myCloudArchiveList or #self.myCloudArchiveList <= 0 then
    return nil
  end
  for index, value in ipairs(self.myCloudArchiveList) do
    if tonumber(value.wid) == tonumber(worldid) then
      return value.room_memo
    end
  end
  return nil
end

function CloudArchiveService:TestEnter()
  WorldArchiveMgr:requestCopyExistWorld(13461427566749)
end

function CloudArchiveService:StashArchiveInfo(worldInfo, cloudID)
  if not self.cloudArchiveInfo then
    self.cloudArchiveInfo = {}
  end
  DebugCloudArchiveLog("StashArchiveInfo", cloudID)
  self.cloudArchiveInfo[cloudID] = worldInfo
end

function CloudArchiveService:GetCloudArchiveInfo(cloudID)
  local target = self.cloudArchiveInfo and self.cloudArchiveInfo[cloudID]
  DebugCloudArchiveLog("GetCloudArchiveInfo", cloudID, target ~= nil)
  return self.cloudArchiveInfo and self.cloudArchiveInfo[cloudID]
end

function CloudArchiveService:CreateNewArchive(worldInfo, settingInfo, uploadFinishCallback)
  DebugCloudArchiveLog("\229\136\155\229\187\186\228\186\145\229\173\152\230\161\163 \229\188\128\229\167\139 ")
  self.CreateNewArchiveParam = {worldBaseInfo = worldInfo, CurSettingInfo = settingInfo}
  self.uploadArchiveFinishCallbackFn = uploadFinishCallback
  local CreateWorldData = {
    CurGameMode = 2,
    onlyCreate = true,
    CreateMode = {
      TerrainModeIndex = 5,
      IsUseRandomTerrainSeed = false,
      FlatTerrainIndex = 1,
      AdvancedPhysics = true
    },
    worldName = settingInfo.room_name,
    room_memo = settingInfo.room_memo
  }
  if CreateWorldData.worldName == nil or CreateWorldData.worldName == "" then
    CreateWorldData.worldName = worldInfo.worldname
  end
  local worldType = 1
  SetCreateWorldData(CreateWorldData)
  DebugCloudArchiveLog("\229\136\155\229\187\186\228\186\145\229\173\152\230\161\163 \229\164\141\229\136\182\229\156\176\229\155\190 \229\143\130\230\149\176 ", table.tostring(CreateWorldData))
  if CreateWorldData.ShowConfig then
    local CreateWorldTempCID = CreateWorldData.CurGameMode == 1 and CreateWorldCID.AdvenModSet or CreateWorldCID.CreateModSet
    InsertStandReportGameOpenParamArg({cardid = CreateWorldTempCID})
  else
  end
  self.newWorldId = WorldArchiveMgr:requestCopyExistWorld(worldInfo.worldid)
  if self.newWorldId < 0 then
    DebugCloudArchiveLog("requestCopyExistWorld failed, code =", self.newWorldId)
    return
  end
  local addRet = AccountManager:requestChangeOWorldCloudArchive(self.newWorldId, 1)
  local worldDesc = AccountManager:findWorldDesc(self.newWorldId)
  DebugCloudArchiveLog("\228\186\145\229\173\152\230\161\163\229\164\141\229\136\182\230\136\144\229\138\159 worldDes", worldDesc.worldname, worldDesc.iCloudArchive, addRet)
  local ShareParam = self:OrganizeShareData(CreateWorldData.worldName, CreateWorldData.room_memo, function()
    DebugCloudArchiveLog("\228\186\145\229\173\152\230\161\163\229\144\175\229\138\168\228\184\138\228\188\160OK id =", self.newWorldId)
  end)
  ShareParam.label = GetLabel2Owtype(worldInfo.worldtype)
  ShowGameTips(GetS(55259))
  DebugCloudArchiveLog("\228\186\145\229\173\152\230\161\163\229\176\157\232\175\149\229\144\175\229\138\168\228\184\138\228\188\160 UploadMapMgr \230\181\129\231\168\139\229\188\128\229\167\139")
  self:AddMapUploadProcess(self.newWorldId)
  self:AddUploadArchiveRecord(worldInfo.worldid, self.newWorldId)
  GetInst("ShareArchiveInterface"):NewShareMap(self.newWorldId, ShareParam)
  return {
    newWorldId = self.newWorldId
  }
end

function CloudArchiveService:OnWorldChange(_worldId, _status, _param)
end

function CloudArchiveService:OnWorldChange_Upload(_worldId, _status, _param)
  local isUploadingArchive = self:CheckIsUploadingArchive(_worldId)
  DebugCloudArchiveLog("isUploadingArchive", isUploadingArchive, _status, _worldId)
  if not isUploadingArchive then
    return
  end
  local costTime = _param and _param.costTime or -1
  local t = {
    worldId = _worldId,
    status = _status,
    process = _param and _param.process or 0,
    mapName = _param and _param.mapName or "",
    isFinished = isFinished,
    costTime = costTime
  }
  if EUploadMapStatus.Finish == _status then
    self:RemoveMapUploadProcess(_worldId)
    local isMine = self:IsMyCloudArchive(_worldId)
    if isMine then
      DebugCloudArchiveLog("this archive is already add", _worldId)
      return
    end
    DebugCloudArchiveLog("CloudArchiveService:OnWorldChange", _worldId, _status, _param)
    DebugCloudArchiveLog("CloudArchiveService:OnWorldChange self.uploadMapRentResp", self.uploadMapRentResp)
    _param.rentRespStr = self.uploadMapRentResp[_worldId]
    if self.uploadArchiveFinishCallbackFn then
      self.uploadArchiveFinishCallbackFn(_worldId, _status, _param)
    end
  else
    DebugCloudArchiveLog("CloudArchiveService:OnWorldChange", _worldId, _status, t.process)
    GetInst("UIManager"):GetCtrl("MapDetailInfo"):refreshCloudArchiveUploadAndDownloadProgress()
  end
end

function CloudArchiveService:OnWorldChange_Download(owid)
  DebugCloudArchiveLog("CloudArchiveService:OnWorldChange_Download start")
  if self:CheckThisArchiveDownloading(owid) and ArchiveCloudDownloadUrls[owid] then
    local userData = ArchiveCloudDownloadUrls[owid].userData
    local roomInfo = userData.roomInfo
    local worldInfo = AccountManager:findWorldDesc(owid)
    if worldInfo ~= nil then
      local nPercent = worldInfo.openpushprocess
      DebugCloudArchiveLog("CloudArchiveService:OnWorldChange_Download progress_callback_  nPercent:", nPercent)
      DebugCloudArchiveLog("CloudArchiveService:OnWorldChange_Download openpushtype: ", worldInfo.openpushtype, " open:", worldInfo.open)
      if 1 < nPercent then
        nPercent = nPercent / 100
      end
      local displayPercent = downloadStartPercent + nPercent * (100 - downloadStartPercent)
      if worldInfo.openpushtype == OPENPUSH_DOWNLOADING then
        self:AddDownloadArchiveRecord(roomInfo.worldid, Enum_CloudArchive.DownloadStatus.Downloading, displayPercent)
      elseif worldInfo.openpushtype == OPENPUSH_UPLOAD_PAUSED then
      elseif worldInfo.openpushtype == OPENPUSH_CLEAR then
        local downloadFilePath = "data/w" .. tostring(roomInfo.worldid) .. "/download.zip"
        DebugCloudArchiveLog("CloudArchiveService:DownloadArchiveAndUnzip gFunc_isFileExist:", downloadFilePath, gFunc_isFileExist(downloadFilePath))
        if gFunc_isFileExist(downloadFilePath) then
          local newWorldName = roomInfo.room_name
          if newWorldName == nil or newWorldName == "" then
            newWorldName = roomInfo.map_name
          end
          local retWorldid = WorldArchiveMgr:makeDownloadedCloudArchiveValid(roomInfo.worldid, downloadFilePath, newWorldName, roomInfo.room_memo)
          DebugCloudArchiveLog("CloudArchiveService:DownloadArchiveAndUnzip makeDownloadCloudArchiveEnable", retWorldid)
          if 0 < retWorldid then
            self.eventMgr:dispatch(EnumGameEvent.ArchiveList_Charge, {show_worldid = retWorldid})
          else
            ErrorCloudArchiveLog("download failed." .. tostring(retWorldid))
          end
        else
          ErrorCloudArchiveLog("CloudArchiveService:DownloadArchiveAndUnzip download failed, code:", owid)
        end
        self:RemoveDownloadArchiveRecord(roomInfo.worldid)
      end
    end
  end
end

function CloudArchiveService:MakeAddCloudRoomReqData(worldInfo, settingInfo)
  DebugCloudArchiveLog("CloudArchiveService:MakeAddCloudRoomReqData", settingInfo)
  local isMine = self:IsMyCloudArchive(worldInfo.worldid)
  if isMine then
    DebugCloudArchiveLog("this archive is already add", worldInfo.worldid)
    return
  end
  local inputParam = {
    wid = worldInfo.worldid,
    fromowid = worldInfo.worldid,
    label = worldInfo.gameLabel,
    worldtype = worldInfo.worldtype,
    room_name = settingInfo.room_name,
    room_memo = settingInfo.room_memo,
    password = settingInfo.password,
    auth_friend = settingInfo.auth_friend,
    auth_white_list = settingInfo.auth_white_list,
    friend_interact = settingInfo.friend_interact,
    rent_section = GetCloudServerZone(),
    player_max = settingInfo.player_max or 6
  }
  self.CloudArchiveInterface:UrlEncodeParam(inputParam, "room_name")
  self.CloudArchiveInterface:UrlEncodeParam(inputParam, "room_memo")
  local inputStr = self.CloudArchiveInterface:LinkUrlParam(inputParam)
  DebugCloudArchiveLog("CloudArchiveService:MakeAddCloudRoomReqData ok full string is", inputStr)
  return inputParam
end

function CloudArchiveService:SaveAddCloudRoomReqData(data)
  self.addCloudRoomReqData = data
end

function CloudArchiveService:GetAddCloudRoomReqData()
  DebugCloudArchiveLog("CloudArchiveService:GetAddCloudRoomReqData is", table.tostring(self.addCloudRoomReqData))
  return self.addCloudRoomReqData
end

function CloudArchiveService:GetAddCloudRoomReqStr()
  local inputStr = "act=add_cloud_room&" .. self.CloudArchiveInterface:LinkUrlParam(self.addCloudRoomReqData)
  DebugCloudArchiveLog("CloudArchiveService:GetAddCloudRoomReqStr is", inputStr)
  return inputStr
end

function CloudArchiveService:RecordUploadMapRentResp(worldid, respStr)
  DebugCloudArchiveLog("CloudArchiveService:RecordUploadMapRentResp is", worldid, respStr)
  self.uploadMapRentResp[tonumber(worldid)] = respStr
end

function CloudArchiveService:TryAddCloudRoom(worldInfo, settingInfo, callback)
  DebugCloudArchiveLog("CloudArchiveService:TryAddCloudRoom", settingInfo)
  local isMine = self:IsMyCloudArchive(worldInfo.worldid)
  if isMine then
    DebugCloudArchiveLog("this archive is already add", worldInfo.worldid)
    return
  end
  local inputParam = {
    wid = worldInfo.worldid,
    fromowid = worldInfo.worldid,
    label = worldInfo.gameLabel,
    worldtype = worldInfo.worldtype,
    room_name = settingInfo.room_name,
    room_memo = settingInfo.room_memo,
    password = settingInfo.password,
    auth_friend = settingInfo.auth_friend,
    auth_white_list = settingInfo.auth_white_list,
    friend_interact = settingInfo.friend_interact
  }
  local inputUserData = {
    wid = worldInfo.worldid
  }
  DebugCloudArchiveLog("CloudArchiveService:TryAddCloudRoom data ok")
  self.CloudArchiveInterface:AddCloudRoom(inputParam, inputUserData, function(callbackData, userData, httpCode)
    if callback then
      callback(callbackData and callbackData.ret)
    end
    if callbackData and callbackData.ret == ErrorCode.OK then
      DebugCloudArchiveToast("\229\136\155\229\187\186\228\186\145\230\136\191\233\151\180\230\136\144\229\138\159 ")
      self:RemoveUploadArchiveRecord(worldInfo.worldid)
    else
      self:ShowCommonErrorTips(callbackData)
    end
    DebugCloudArchiveLog("AddCloudRoom callbakc callbackData =", callbackData)
    DebugCloudArchiveLog("AddCloudRoom callbakc userData =", userData)
    DebugCloudArchiveLog("AddCloudRoom callbakc httpCode =", httpCode)
  end)
end

function CloudArchiveService:DownloadArchive(worldid)
  if IsStandAloneMode("") then
    MessageBoxFrame:Hide()
    MessageBox(4, GetS(15))
    return
  end
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo.iCloudArchive ~= 1 then
    DebugCloudArchiveLog("CloudArchiveService:DownloadArchive err, \232\175\183\230\177\130\228\184\139\232\189\189\231\154\132\228\186\145\229\173\152\230\161\163\230\160\135\231\173\190\229\188\130\229\184\184, \230\151\160\230\179\149\230\173\163\229\184\184\228\184\139\232\189\189", worldid, worldInfo.iCloudArchive, self:IsMyCloudArchive(worldid))
  end
  
  local function backupFinishCallback(callbackData, userData)
    local backupList = self.backupService:GetArchiveList()
    local roomID = self.backupService:GetBackupRoomID()
    local archiveDownloadUrl
    if callbackData.ret == ErrorCode.OK then
      archiveDownloadUrl = callbackData.packurl
    end
    DebugCloudArchiveLog("CloudArchiveService:DownloadArchive GetBackupNodeList backupFinishCallback archiveDownloadUrl:", archiveDownloadUrl)
    if archiveDownloadUrl and archiveDownloadUrl ~= "" then
      self:DownloadArchiveAndUnzip(archiveDownloadUrl, userData.roomInfo)
    else
      ShowGameTips(GetS(55217))
      DebugCloudArchiveLog("no valid archive record, wid:" .. tostring(worldid))
      if callbackData.ret == ErrorCode.OK then
        DebugCloudArchiveLog("\233\148\153\232\175\175\239\188\140\228\186\145\230\156\141\232\191\148\229\155\158\230\136\144\229\138\159\239\188\140\228\189\134\230\178\161\230\156\137\228\184\139\232\189\189\229\156\176\229\157\128\239\188\129" .. tostring(worldid))
      end
      self:RemoveDownloadArchiveRecord(worldid)
    end
  end
  
  local roomInfo = self:GetMyCloudArchiveInfo(worldid)
  if not roomInfo then
    DebugCloudArchiveLog("CloudArchiveService:DownloadArchive no roomInfo", worldid)
    return
  end
  roomInfo.worldid = worldid
  local uin, roomIndex = getRoomUinAndRoomID(roomInfo._k_)
  roomIndex = tostring(roomIndex)
  self:AddDownloadArchiveRecord(roomInfo.worldid, Enum_CloudArchive.DownloadStatus.ReqBackup, 0)
  self.backupService:DownloadBackupRoomNodeV2({room_id = roomIndex, roomInfo = roomInfo}, backupFinishCallback)
end

function CloudArchiveService:DownloadArchiveAndUnzip(archiveUrl, roomInfo)
  local downloadPartPath = "data/http/archive/cloudarchive_%s.zip"
  local filePath = string.format(downloadPartPath, roomInfo._k_)
  DebugCloudArchiveLog("CloudArchiveService:DownloadArchiveAndUnzip try down archiveUrl:", archiveUrl)
  DebugCloudArchiveLog("CloudArchiveService:DownloadArchiveAndUnzip try down filePath:", filePath)
  self:AddDownloadArchiveRecord(roomInfo.worldid, Enum_CloudArchive.DownloadStatus.Downloading, downloadStartPercent)
  local MD5Str
  local userData = {roomInfo = roomInfo, filePath = filePath}
  local newDownloadFilePath = "data/w" .. tostring(roomInfo.worldid) .. "/download.zip"
  gFunc_deleteStdioFile(newDownloadFilePath)
  lua_SaveCloudArchiveDownloadUrl(roomInfo.worldid, archiveUrl, userData)
  AccountManager:requestDownWorld(roomInfo.worldid, 5)
end

function lua_SaveCloudArchiveDownloadUrl(wid, archiveUrl, userData)
  if ArchiveCloudDownloadUrls then
    ArchiveCloudDownloadUrls[wid] = {archiveUrl = archiveUrl, userData = userData}
  end
end

function lua_GetCloudArchiveDownloadUrl(wid)
  if ArchiveCloudDownloadUrls and ArchiveCloudDownloadUrls[wid] then
    return ArchiveCloudDownloadUrls[wid].archiveUrl
  end
  return ""
end

function lua_CanBeDownloadByCloudArchiveWay(wid)
  if GetInst("CloudArchiveService"):IsMyCloudArchive(wid) then
    return true
  end
  return false
end

function CloudArchiveService:GetArchiveStatus(worldid)
  local info = self:GetMyCloudArchiveInfo(worldid)
  return info and info.stat or 0
end

function CloudArchiveService:GetMyActiveArchiveList(callback, forceUpdate)
  self:GetMyCloudArchiveList(function(myAllArchiveList)
    local activedList = {}
    for index, info in ipairs(myAllArchiveList) do
      if info.stat == 1 then
        table.insert(activedList, info)
      end
    end
    if callback then
      callback(activedList)
    end
  end, forceUpdate)
end

function CloudArchiveService:ModifyArchiveActivedStatus(worldid, makeActive, callbackFn)
  local info, index = self:GetMyCloudArchiveInfo(worldid)
  if not info then
    DebugCloudArchiveLog("CloudArchiveService:GetArchiveStatus fail, info = null")
    return
  end
  local rommUin, roomID = GetRoomUin_And_ID_By_k_(info._k_)
  local inputParam = {room_id = roomID}
  local activeCompID = ""
  if makeActive then
    inputParam.stat = "1"
    activeCompID = "Active"
  else
    inputParam.stat = "0"
    activeCompID = "Unactive"
    DebugCloudArchiveLog("\229\134\187\231\187\147\230\136\191\233\151\180\239\188\154", roomID)
  end
  local inputUserData = {
    worldid = info.wid
  }
  local effectType = 3
  standReportEvent("4", "Cloud_Save", activeCompID, "active", {cid = worldid, standby1 = effectType})
  self.CloudArchiveInterface:SettingRoom(inputParam, inputUserData, function(callbackData, userData)
    if callbackData and callbackData.ret == ErrorCode.OK then
      standReportEvent("4", "Cloud_Save", activeCompID, "success", {cid = worldid, standby1 = effectType})
    else
      standReportEvent("4", "Cloud_Save", activeCompID, "failed", {
        cid = worldid,
        standby1 = effectType,
        standby3 = callbackData and callbackData.ret
      })
      if callbackData then
        if callbackData.msg == "room block_start fail" then
          ShowGameTips(GetS(55402))
        elseif callbackData.msg == "room in backup" then
          ShowGameTips(GetS(55568))
        else
          self:ShowCommonErrorTips(callbackData)
        end
      end
    end
    if callbackFn and callbackData then
      callbackFn(callbackData.ret)
    end
    DebugCloudArchiveLog("SettingRoom callback callbackData =", callbackData)
    DebugCloudArchiveLog("SettingRoom callback userData =", userData)
  end)
end

function CloudArchiveService:UnArchiveMultiArchive(worldidList, callbackFn)
  if type(worldidList) ~= "table" or #worldidList <= 0 then
    DebugCloudArchiveLog("UnArchiveMultiArchive error! worldidList empty")
    return
  end
  local indexList = ""
  local count = 0
  for _, worldid in ipairs(worldidList) do
    local info, index = self:GetMyCloudArchiveInfo(worldid)
    if info._k_ then
      if 1 <= count then
        indexList = indexList .. ","
      end
      count = count + 1
      local ouin, roomid = getRoomUinAndRoomID(info._k_)
      indexList = indexList .. tostring(roomid)
    end
    standReportEvent("4", "Cloud_Save", "Unactive", "active", {cid = worldid, standby1 = 1})
  end
  if indexList == "" then
    DebugCloudArchiveLog("CloudArchiveService:GetArchiveStatus fail, info = null")
    return
  end
  local inputParam = {room_list = indexList}
  inputParam.stat = "0"
  local inputUserData = {room_list = indexList}
  self.CloudArchiveInterface:SetMultiRoom(inputParam, inputUserData, function(callbackData, userData)
    if callbackFn then
      callbackFn(callbackData)
    end
    local count = 0
    if type(callbackData) == "table" then
      if callbackData.ret and callbackData.msg then
        self:ShowCommonErrorTips(callbackData)
      else
        for index, value in pairs(callbackData) do
          if value.ret == ErrorCode.OK then
            count = count + 1
            standReportEvent("4", "Cloud_Save", "Unactive", "success", {cid = worldid, standby1 = 1})
          else
            standReportEvent("4", "Cloud_Save", "Unactive", "failed", {
              cid = worldid,
              standby1 = 1,
              standby3 = value.ret
            })
          end
          DebugCloudArchiveLog("UnArchiveMultiArchive \229\134\187\231\187\147\230\136\191\233\151\180 [", index, "] \231\187\147\230\158\156 =", value.ret)
        end
      end
    end
    DebugCloudArchiveLog("UnArchiveMultiArchive callback callbackData =", callbackData)
    DebugCloudArchiveLog("UnArchiveMultiArchive callback userData =", userData)
  end)
end

function CloudArchiveService:DeleteOneCloudArchive()
  if not self.myCloudArchiveList or #self.myCloudArchiveList <= 0 then
    DebugCloudArchiveToast("\230\178\161\230\156\137\231\167\159\232\181\129\230\136\191\233\151\180\228\186\134 ")
    return false
  end
  for index = #self.myCloudArchiveList, 1, -1 do
    local value = self.myCloudArchiveList[index]
    if tonumber(value.wid) and value._k_ then
      if value.stat == 1 then
        self:ModifyArchiveActivedStatus(value.wid, false, function()
          self:GetMyActiveArchiveList(nil, true)
        end)
        DebugCloudArchiveToast("\230\136\191\233\151\180\228\184\186\230\191\128\230\180\187\230\128\129\239\188\140\229\133\136\232\191\155\232\161\140\229\134\187\231\187\147" .. tostring(value.wid))
        return
      end
      local rommUin, roomID = GetRoomUin_And_ID_By_k_(value._k_)
      if not roomID then
        DebugCloudArchiveLog("error roomid = nil")
        break
      end
      local inputParam = {
        room_id = roomID,
        wid = value.wid
      }
      local inputUserData = {}
      self.CloudArchiveInterface:ResetRoom(inputParam, inputUserData, function(callbackData, userData)
        if callbackData and callbackData.ret == ErrorCode.OK then
          DebugCloudArchiveToast("\229\136\160\233\153\164\228\184\128\228\184\170\231\167\159\232\181\129\230\136\191\233\151\180\230\136\144\229\138\159 ")
          self:GetMyActiveArchiveList(nil, true)
        else
          self:ShowCommonErrorTips(callbackData)
        end
        DebugCloudArchiveLog("DeleteMyCloudArchive callbackData", tostring(callbackData))
        DebugCloudArchiveLog("DeleteMyCloudArchive userData =", tostring(userData))
      end)
      return true
    end
  end
  return false
end

function CloudArchiveService:DeleteMyCloudArchive_test(worldid, callback)
  DebugCloudArchiveLog("CloudArchiveService:DeleteMyCloudArchive start")
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo ~= nil then
    local extenStr = GetInst("MapFileParseInterface"):MakeDeleteCloudArchiveParam(worldid)
    DebugCloudArchiveLog("CloudArchiveService:DeleteMyCloudArchive extenStr", extenStr)
    if AccountManager:requestOpenOWorld_DeleteCloudArchive(worldid, 0, extenStr) then
      ShareArchive_MapUploadFailed()
      if callback then
        callback()
      end
    end
  end
  self:DeleteLocalArchive(GetInst("lobbyDataManager"):GetCurSelectedArchiveData(), function(ret)
    DebugCloudArchiveToast("\230\156\172\229\156\176\229\156\176\229\156\150\230\149\184\230\147\154\229\136\170\233\153\164\230\136\144\229\138\159")
  end)
end

function CloudArchiveService:DeleteMyCloudArchive(worldid, callback)
  DebugCloudArchiveLog("CloudArchiveService:DeleteMyCloudArchive start")
  if not self.myCloudArchiveList or #self.myCloudArchiveList <= 0 then
    return false
  end
  standReportEvent("4", "Cloud_Save", "Delete", "active", {cid = worldid})
  for index, value in ipairs(self.myCloudArchiveList) do
    if tonumber(value.wid) == tonumber(worldid) then
      local room_wonner, roomID = GetRoomUin_And_ID_By_k_(value._k_)
      local inputParam = {
        fn = "w" .. tostring(worldid),
        rent_ver = 2
      }
      local reqStr = self:GetDeleteCloudRoomReqStr(worldid)
      if reqStr then
        local httpParamStr = http_getS1Map()
        local addParamStr, addParamsList = url_addParams("?")
        addParamStr = string.gsub(addParamStr, "?", "")
        local finalStr = reqStr .. "&" .. httpParamStr .. addParamStr
        inputParam.rent_reqdata = self.CloudArchiveInterface.urlEncode(finalStr)
        DebugCloudArchiveLog("CloudArchiveService:DeleteMyCloudArchive rent_reqdata urlEncode", inputParam.rent_reqdata)
      else
        DebugCloudArchiveLog("CloudArchiveService:DeleteMyCloudArchive reqStr = nil")
        return false
      end
      local inputUserData = {worldid = worldid}
      self.CloudArchiveInterface:DeleteRoomAndMap(inputParam, inputUserData, function(callbackData, userData, originalStr)
        DebugCloudArchiveLog("DeleteMyCloudArchive originalStr", originalStr)
        if not originalStr then
          return
        end
        local mapserviceDataList = string.split(originalStr, "[map_ret]")
        local rent_callbackData = mapserviceDataList[1]
        local map_callbackData = mapserviceDataList[2]
        if type(rent_callbackData) == "string" then
          rent_callbackData = safe_string2table(rent_callbackData)
        end
        if rent_callbackData and rent_callbackData.ret == ErrorCode.OK then
          if callback then
            callback()
          end
          self:AddUploadArchiveRecord(worldid)
          DebugCloudArchiveToast("\229\136\160\233\153\164\231\167\159\232\181\129\230\136\191\233\151\180\230\136\144\229\138\159 ")
          self:DeleteLocalArchive(GetInst("lobbyDataManager"):GetCurSelectedArchiveData(), function(ret)
            DebugCloudArchiveToast("\230\156\172\229\156\176\229\156\176\229\156\150\230\149\184\230\147\154\229\136\170\233\153\164\230\136\144\229\138\159")
          end)
          standReportEvent("4", "Cloud_Save", "Delete", "success", {cid = worldid})
        else
          standReportEvent("4", "Cloud_Save", "Delete", "failed", {
            cid = worldid,
            standby3 = rent_callbackData.ret
          })
          if rent_callbackData and rent_callbackData.msg == "game_is_online" then
            ShowGameTips(GetS(55254))
          else
            self:ShowCommonErrorTips(rent_callbackData)
          end
        end
      end)
      return true
    end
  end
  return false
end

function CloudArchiveService:GetDeleteCloudRoomReqStr(worldid)
  if not self.myCloudArchiveList or #self.myCloudArchiveList <= 0 then
    DebugCloudArchiveLog("CloudArchiveService:GetDeleteCloudRoomReqStr error #self.myCloudArchiveList <= 0")
    return ""
  end
  for index, value in ipairs(self.myCloudArchiveList) do
    if tonumber(value.wid) == tonumber(worldid) then
      local room_wonner, roomID = GetRoomUin_And_ID_By_k_(value._k_)
      local inputParam = {
        room_id = roomID,
        op = "cleanup_room",
        wid = worldid,
        allow_new_version = 1,
        rent_country = gFunc_getCountry()
      }
      local inputStr = "act=setting_room&" .. self.CloudArchiveInterface:LinkUrlParam(inputParam)
      return inputStr
    end
  end
  DebugCloudArchiveLog("CloudArchiveService:GetDeleteCloudRoomReqStr cannt find target worldid", worldid)
  return nil
end

function CloudArchiveService:DeleteLocalArchive(worldid, callback)
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo == nil then
    local viewCtrl = GetInst("UIManager"):GetCtrl("MapDetailInfo")
    if viewCtrl and viewCtrl.view.root:IsShown() then
      viewCtrl:DoDeleteCurMapArchive(callback)
    end
    return
  end
  DeleteMapIndex = n
  DeleteMapFormWid = worldInfo.fromowid
  print("kekeke del map DeleteMapFormWid", DeleteMapFormWid)
  local owid = worldInfo.worldid
  DebugCloudArchiveLog("requestDeleteWorld", owid)
  AccountManager:requestDeleteWorld(owid)
  GetInst("UploadMapMgr"):CancelUploadMap(owid)
  local downloadFilePath = "data/w" .. tostring(owid) .. "/"
  if gFunc_isFileExist(downloadFilePath) then
    DebugCloudArchiveLog("CloudArchiveService:DeleteLocalArchive gFunc_isFileExist record to delete:", downloadFilePath, true)
    self:AddUploadArchiveRecord(owid, owid)
  end
  local ctrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList", "uiCtrlOpenList")
  if ctrl then
    ctrl:RefreshArchiveMapList()
    if callback then
      callback()
    end
  end
end

function CloudArchiveService:GetMaxActiveNum()
  return self.maxArchiveActiveNum or 3
end

function CloudArchiveService:SetMaxActiveNum(num)
  self.maxArchiveActiveNum = num
end

function CloudArchiveService:GetCloudArchiveCfg()
  if ns_data and ns_data.room_topic and ns_data.room_topic.cloud_archive_config then
    self.remoteConfig = ns_data.room_topic.cloud_archive_config
    self:SaveLocalRemoteConfig(self.remoteConfig)
  else
    self.remoteConfig = self:GetLocalRemoteConfig()
  end
  return self.remoteConfig
end

function CloudArchiveService:SaveLocalRemoteConfig(dataTable)
  local dataStr = table_tostring(dataTable or {})
  setkv(self.localRemoteConfigDataKey, dataStr, self.cloudArchiveRecordKey)
end

function CloudArchiveService:GetLocalRemoteConfig()
  local dataStr = getkv(self.localRemoteConfigDataKey, self.cloudArchiveRecordKey)
  if dataStr then
    dataTable = table_loadstring(dataStr)
    return dataTable
  end
  return {}
end

function CloudArchiveService:CheckIsRemoteConfigEnable()
  local configs = self:GetCloudArchiveCfg()
  self.remoteCofigOpen = false
  if configs then
    if not self.remoteConfigPrintOnce then
      DebugCloudArchiveLog("CheckIsRemoteConfigEnable configs:", table.tostring(configs))
      self.remoteConfigPrintOnce = true
    end
    if configs.open == 1 and check_apiid_ver_conditions(configs) then
      self.remoteCofigOpen = true
    end
  end
  if self.preRemoteCofigOpen ~= self.remoteCofigOpen then
    DebugCloudArchiveLog("CheckIsRemoteConfigEnable config status is charge!!! self.remoteCofigOpen:", self.remoteCofigOpen)
    self.preRemoteCofigOpen = self.remoteCofigOpen
    if not self.remoteCofigOpen then
      DebugCloudArchiveLog("remote cfg:", table.tostring(configs))
      DebugCloudArchiveLog("CheckIsRemoteConfigEnable curStatus = ", get_game_env(), " lang =", get_game_lang(), "apiid =", GetClientInfo():getApiId())
    end
  end
  return self.remoteCofigOpen
end

function CloudArchiveService:GetPlayedRecently()
  local Temps = {}
  local recentlyOpenedWorldList = AccountManager:getMyRecentlyOpenedWorldList()
  if recentlyOpenedWorldList then
    local num = recentlyOpenedWorldList:GetWorldListRecentlyNum()
    if 0 < num then
      for i = 0, num - 1 do
        local worldInfo = recentlyOpenedWorldList:GetWorldListRecentlyByIndex(i)
        local cloudArchive_K_Index = string.find(worldInfo.m_mapType, "_")
        if cloudArchive_K_Index then
          local o_uin, o_roomid = getRoomUinAndRoomID(worldInfo.m_mapType)
          if o_uin and o_roomid then
            local item = {
              _k_ = worldInfo.m_mapType,
              owner_uin = o_uin,
              owner_roomid = o_roomid,
              thumbnail = worldInfo.m_thumbnailUrl,
              room_name = worldInfo.m_mapName,
              time = worldInfo.m_time,
              wid = worldInfo.m_worldid,
              m_worldid = worldInfo.m_worldid,
              m_mapType = worldInfo.m_mapType
            }
            table.insert(Temps, item)
          end
        end
      end
    end
  end
  return Temps
end

function CloudArchiveService:ReqLoadCloudArchiveInfo(uin, room_k, callfn)
  DebugCloudArchiveLog("ReqLoadCloudArchiveInfo start", uin, room_k)
  local fullData = self:GetOtherPlayerArchiveData(room_k, uin)
  if fullData then
    if callfn then
      callfn(fullData)
    end
  else
    self:GetPlayerCloudArchiveList(uin, function(roomList)
      local foundData = false
      if roomList and next(roomList) then
        for index, value in ipairs(roomList) do
          if value._k_ == room_k then
            DebugCloudArchiveLog("ReqLoadCloudArchiveInfo room=", value)
            if callfn then
              callfn(value)
            end
            foundData = true
            break
          end
        end
      end
      if not foundData and callfn then
        callfn(nil)
      end
    end)
  end
end

local LocalRoomDataValidTime = 5

function CloudArchiveService:SaveOtherPlayerArchiveData(uin, roomData)
  if not uin or not roomData then
    return
  end
  if not self.othersArchiveData then
    self.othersArchiveData = {}
  end
  self.othersArchiveData[uin] = deep_copy_table(roomData)
  self.othersArchiveData[uin].recordTime = os.time()
end

function CloudArchiveService:GetOtherPlayerArchiveData(room_k, uin, ignoreTime)
  if not self.othersArchiveData or not room_k then
    return nil
  end
  uin, _ = getRoomUinAndRoomID(room_k)
  if uin and self.othersArchiveData[uin] and (ignoreTime or math.abs(os.time() - self.othersArchiveData[uin].recordTime) < LocalRoomDataValidTime) then
    for index, value in ipairs(self.othersArchiveData[uin]) do
      if value._k_ == room_k then
        return value
      end
    end
  end
  return nil
end

function CloudArchiveService:GetOtherPlayerArchiveDataByWid(wid, uin, ignoreTime)
  if not self.othersArchiveData or not wid then
    return nil
  end
  if uin then
    if self.othersArchiveData[uin] and (ignoreTime or math.abs(os.time() - self.othersArchiveData[uin].recordTime) < LocalRoomDataValidTime) then
      for index, value in ipairs(self.othersArchiveData[uin]) do
        if value.wid == wid then
          return value
        end
      end
    end
  else
    for key, onePlayerValue in pairs(self.othersArchiveData) do
      if math.abs(os.time() - self.othersArchiveData[key].recordTime) < LocalRoomDataValidTime then
        for index, value in ipairs(onePlayerValue) do
          if value.wid == wid then
            return value
          end
        end
      end
    end
  end
  return nil
end

function CloudArchiveService:AddUploadArchiveRecord(source_worldid, uploadid)
  DebugCloudArchiveLog("AddUploadArchiveRecord", source_worldid, uploadid)
  if source_worldid ~= nil and uploadid == nil then
    uploadid = source_worldid
  end
  if not self.uploadArchiveRecord then
    self.uploadArchiveRecord = {}
  end
  table.insert(self.uploadArchiveRecord, {sourceid = source_worldid, uploadid = uploadid})
  self:SaveLocalUploadingArchiveList(self.uploadArchiveRecord)
end

function CloudArchiveService:RemoveUploadArchiveRecord(uploadid)
  DebugCloudArchiveLog("RemoveUploadArchiveRecord", uploadid)
  if not self.uploadArchiveRecord then
    DebugCloudArchiveLog("error! connt find targte worldid", uploadid)
    return false
  end
  for key, value in pairs(self.uploadArchiveRecord) do
    if value.uploadid == uploadid then
      DebugCloudArchiveLog("RemoveUploadArchiveRecord do remove", uploadid)
      table.remove(self.uploadArchiveRecord, key)
      self:SaveLocalUploadingArchiveList(self.uploadArchiveRecord)
      return true
    end
  end
end

function CloudArchiveService:CheckIsUploadingArchive(uploadid)
  if self.uploadArchiveRecord then
    for key, value in pairs(self.uploadArchiveRecord) do
      if value.uploadid == uploadid then
        local worldDesc = AccountManager:findWorldDesc(uploadid)
        local isMyCloud = self:IsMyCloudArchive(uploadid)
        if worldDesc and isMyCloud then
          self:RemoveUploadArchiveRecord(uploadid)
          return false
        else
          return true
        end
      end
    end
  end
  return false
end

function CloudArchiveService:CheckThisMapHasUploadingCopy(source_worldid)
  if self.uploadArchiveRecord then
    for index, value in ipairs(self.uploadArchiveRecord) do
      if source_worldid == value.sourceid then
        return true, value.uploadid
      end
    end
  end
  return false
end

function CloudArchiveService:AddUnactiveArchiveRecord(worldid)
  DebugCloudArchiveLog("AddDownloadArchiveRecord", worldid)
  if not self.unactiveArchiveRecord then
    self.unactiveArchiveRecord = {}
  end
  self.unactiveArchiveRecord[worldid] = true
  local Timer = GetInst("MiniUIScheduler"):regGloabel(function(dt)
    self.unactiveArchiveRecord[worldid] = false
    self.eventMgr:dispatch(EnumGameEvent.CloudArchive_UnactiveOK, {})
  end, 10, 0, 0, false)
  self.eventMgr:dispatch(EnumGameEvent.CloudArchive_UnactiveOK, {})
end

function CloudArchiveService:RemoveUnactiveArchiveRecord(worldid)
  DebugCloudArchiveLog("RemoveunactiveArchiveRecord", worldid)
  if not self.unactiveArchiveRecord then
    DebugCloudArchiveLog("error! connt find targte worldid", worldid)
    return false
  end
  if self.unactiveArchiveRecord[worldid] then
    self.unactiveArchiveRecord[worldid] = nil
  end
  self.eventMgr:dispatch(EnumGameEvent.CloudArchive_UnactiveOK, {})
  return true
end

function CloudArchiveService:GetArchiveUnactiveStatus(worldid)
  if self.unactiveArchiveRecord and self.unactiveArchiveRecord[worldid] then
    return self.unactiveArchiveRecord[worldid].download_Status, self.unactiveArchiveRecord[worldid].percent
  end
  return Enum_CloudArchive.DownloadStatus.Idle, 0
end

function CloudArchiveService:AddDownloadArchiveRecord(worldid, download_Status, percent)
  DebugCloudArchiveLog("AddDownloadArchiveRecord", worldid)
  if not self.downloadArchiveRecord then
    self.downloadArchiveRecord = {}
  end
  self.downloadArchiveRecord[worldid] = {download_Status = download_Status, percent = percent}
  self.eventMgr:dispatch(EnumGameEvent.CloudArchive_Download, {
    download_Status = download_Status,
    percent = percent,
    worldid = worldid
  })
end

function CloudArchiveService:RemoveDownloadArchiveRecord(worldid)
  DebugCloudArchiveLog("RemoveDownloadArchiveRecord", worldid)
  if not self.downloadArchiveRecord then
    DebugCloudArchiveLog("error! connt find targte worldid", worldid)
    return false
  end
  if self.downloadArchiveRecord[worldid] then
    self.downloadArchiveRecord[worldid] = nil
  end
  self.eventMgr:dispatch(EnumGameEvent.CloudArchive_Download, {
    download_Status = Enum_CloudArchive.DownloadStatus.Idle,
    percent = 0,
    worldid = worldid
  })
  return true
end

function CloudArchiveService:GetArchiveDownloadStatus(worldid)
  if self.downloadArchiveRecord and self.downloadArchiveRecord[worldid] then
    return self.downloadArchiveRecord[worldid].download_Status, self.downloadArchiveRecord[worldid].percent
  end
  return Enum_CloudArchive.DownloadStatus.Idle, 0
end

function CloudArchiveService:CheckThisArchiveDownloading(worldid)
  if self.downloadArchiveRecord and self.downloadArchiveRecord[worldid] then
    print("CloudArchiveService:CheckThisArchiveDownloading worldid:", worldid, self.downloadArchiveRecord[worldid].download_Status)
    return true
  end
  return false
end

function CloudArchiveService:SaveLocalUploadingArchiveList(dataTable)
  local dataStr = table_tostring(dataTable or {})
  setkv(self.localUploadingArchiveDataKey, dataStr, self.cloudArchiveRecordKey)
end

function CloudArchiveService:GetLocalUploadingArchiveList()
  local dataStr = getkv(self.localUploadingArchiveDataKey, self.cloudArchiveRecordKey)
  DebugCloudArchiveLog("GetLocalUploadingArchiveList dataStr", dataStr)
  if dataStr then
    dataTable = table_loadstring(dataStr)
    return dataTable
  end
  return {}
end

function CloudArchiveService:NoRoomAndUploadNotFinishMap_RollBackDelete()
  if self.noRoomAndUploadNotFinish_recoverFinish then
    return
  end
  if self.selfArchiveListGetOnce then
    DebugCloudArchiveLog("GetLocalUploadingArchiveList uploadArchiveRecord", self.uploadArchiveRecord and #self.uploadArchiveRecord)
    local deleteList = {}
    if self.uploadArchiveRecord and next(self.uploadArchiveRecord) then
      for index, value in pairs(self.uploadArchiveRecord) do
        if not self:IsMyCloudArchive(value.uploadid) then
          if AccountManager:requestOpenOWorld(value.uploadid, 0) then
          end
          DebugCloudArchiveLog("UploadArchiveRecord \230\163\128\230\181\139\229\136\176\230\156\170\229\174\140\230\136\144\228\184\138\228\188\160\231\154\132\228\186\145\229\173\152\230\161\163,\229\188\128\229\167\139\229\136\160\233\153\164", value.uploadid)
          self:DeleteLocalArchive(value.uploadid, function()
            DebugCloudArchiveLog("UploadArchiveRecord \230\163\128\230\181\139\229\136\176\230\156\170\229\174\140\230\136\144\228\184\138\228\188\160\231\154\132\228\186\145\229\173\152\230\161\163,\229\136\160\233\153\164\230\156\172\229\156\176\230\149\176\230\141\174\229\174\140\230\136\144", value.uploadid)
          end)
          table.insert(deleteList, value.uploadid)
        end
      end
    end
    for index, uploadid in ipairs(deleteList) do
      self:RemoveUploadArchiveRecord(uploadid)
    end
    self.noRoomAndUploadNotFinish_recoverFinish = true
  end
end

function CloudArchiveService:DeleteNotFinishMap_RollBackDelete()
  if self.DeleteNotFinish_recoverFinish then
    return
  end
  local deleteList = {}
  if self.uploadArchiveRecord and next(self.uploadArchiveRecord) then
    for index, value in pairs(self.uploadArchiveRecord) do
      if value.uploadid == value.sourceid then
        local worldInfo = AccountManager:findWorldDesc(value.uploadid)
        if worldInfo then
          if AccountManager:requestOpenOWorld(value.uploadid, 0) then
          end
          DebugCloudArchiveLog("\230\163\128\230\181\139\229\136\176\230\156\170\229\136\160\233\153\164\229\185\178\229\135\128\231\154\132\228\186\145\229\173\152\230\161\163,\229\188\128\229\167\139\229\136\160\233\153\164", value.uploadid)
          self:DeleteLocalArchive(value.uploadid, function()
            DebugCloudArchiveLog("\230\163\128\230\181\139\229\136\176\230\156\170\229\136\160\233\153\164\229\185\178\229\135\128\231\154\132\228\186\145\229\173\152\230\161\163,\229\136\160\233\153\164\230\156\172\229\156\176\230\149\176\230\141\174\229\174\140\230\136\144")
          end)
        else
          table.insert(deleteList, value.uploadid)
        end
      end
    end
  end
  for index, uploadid in ipairs(deleteList) do
    DebugCloudArchiveLog("try delete record", uploadid)
    self:RemoveUploadArchiveRecord(uploadid)
  end
  self.DeleteNotFinish_recoverFinish = true
end

function CloudArchiveService:Remake_CloudArchiveMark()
  DebugCloudArchiveLog("Remake_CloudArchiveMark start")
  local MapArchiveListData = GetInst("lobbyDataManager"):GetArchiveListData()
  if MapArchiveListData and next(MapArchiveListData) then
    local archiveMapListNum = #MapArchiveListData
    local r_index = 1
    for i = 1, archiveMapListNum do
      DebugCloudArchiveLog("Remake_CloudArchive amount", archiveMapListNum, i)
      local mapid = MapArchiveListData[i].worldid
      DebugCloudArchiveLog("Remake_CloudArchive trying check", mapid)
      if not self:CheckIsUploadingArchive(mapid) then
        local worldInfo = AccountManager:findWorldDesc(mapid)
        if not worldInfo or worldInfo._specialType == 1 or worldInfo.iCloudArchive == 1 then
        elseif self:IsMyCloudArchive(mapid) then
          AccountManager:requestChangeOWorldCloudArchive(mapid, 1)
          DebugCloudArchiveLog("Remake_CloudArchive add tag", mapid)
        end
      end
    end
  end
end

function CloudArchiveService:AddMapUploadProcess(uploadid)
  DebugCloudArchiveLog("AddMapUploadProcess", uploadid)
  if not self.mapUploadProcessRecord then
    self.mapUploadProcessRecord = {}
  end
  self.mapUploadProcessRecord[uploadid] = true
end

function CloudArchiveService:RemoveMapUploadProcess(uploadid)
  DebugCloudArchiveLog("RmoveMapUploadProcess", uploadid)
  if not self.mapUploadProcessRecord then
    return
  elseif self.mapUploadProcessRecord[uploadid] then
    self.mapUploadProcessRecord[uploadid] = nil
  end
end

function CloudArchiveService:IsMapInUploadProcess(uploadid)
  if self.mapUploadProcessRecord and self.mapUploadProcessRecord[uploadid] then
    return true
  end
  return false
end

function CloudArchiveService:RegiestUploadEvent()
  if self.worldChangeRegiestFinish then
    return
  end
  self.worldChangeRegiestFinish = true
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    local event = GameEventQue:getCurEvent()
    if not (event and event.body) or not event.body.worldchange then
      return
    end
    local worldId = event.body.worldchange.owid
    local isUploading = self.mapUploadProcessRecord and self.mapUploadProcessRecord[worldId]
    local worldDesc = AccountManager:findWorldDesc(worldId)
    if worldDesc then
    else
      DebugCloudArchiveLog("CloudArchive WorldChange\228\186\139\228\187\182- worldDesc=nil")
      return
    end
    if self:CheckIsUploadingArchive(worldId) then
      if worldDesc.openpushtype == OPENPUSH_CLEAR then
        if worldDesc.open ~= 0 and isUploading then
          DebugUploadMap("CloudArchive WorldChange\228\186\139\228\187\182-\228\184\138\228\188\160\229\174\140\230\136\144 worldId=", worldId, ",worldname=", worldDesc.worldname)
          self:OnWorldChange_Upload(worldId, EUploadMapStatus.Finish, {
            process = 100,
            mapName = worldDesc.worldname
          })
        elseif worldDesc.open == 0 then
          DebugUploadMap("CloudArchive WorldChange\228\186\139\228\187\182-\229\143\175\232\131\189\230\152\175\229\143\150\230\182\136\228\184\138\228\188\160 worldId=", worldId, ",worldname=", worldDesc.worldname)
        end
      elseif worldDesc.openpushtype == OPENPUSH_UPLOADING then
        self:OnWorldChange_Upload(worldId, EUploadMapStatus.Upload, {
          process = worldDesc.openpushprocess,
          mapName = worldDesc.worldname
        })
      elseif worldDesc.openpushtype == OPENPUSH_UPLOAD_PAUSED then
        self:OnWorldChange_Upload(worldId, EUploadMapStatus.Pause, {
          process = worldDesc.openpushprocess,
          mapName = worldDesc.worldname
        })
      else
        DebugUploadMap("CloudArchive WorldChange\228\186\139\228\187\182-\229\133\182\228\187\150\231\138\182\230\128\129 openpushtype=", worldDesc.openpushtype)
      end
    elseif self:CheckThisArchiveDownloading(worldId) then
      self:OnWorldChange_Download(worldId)
    end
  end)
end

function CloudArchiveService:RegiestEvent()
  self.eventMgr:register(EnumGameEvent.ReturnToLoginFrame_Logout, self.onLogout, self)
  self.eventMgr:register(EnumGameEvent.MiniLobby_On_Switch_Account, self.onLogout, self)
end

function CloudArchiveService:onLogout()
  self:CancelAllUploadingProcess()
  self.cloudarchiveNeedReset = true
end

function CloudArchiveService:CancelAllUploadingProcess()
  if self.uploadArchiveRecord then
    for index, value in ipairs(self.uploadArchiveRecord) do
      local copyid = value.uploadid
      local copyUploadInProcess = self:IsMapInUploadProcess(copyid)
      DebugCloudArchiveLog("CancelAllUploadingProcess", copyid, copyUploadInProcess)
      AccountManager:requestAbortOpenWorld(copyid)
      self:RemoveUploadArchiveRecord(copyid)
      self:DeleteLocalArchive(copyid)
    end
  end
  self.uploadArchiveRecord = nil
end

function CloudArchiveService:InitRoomServer()
  if is_open_optimize then
    if not lobby_request_id then
      lobby_request_id = "Do_Not_Open_Room_" .. tostring(gen_gid())
      TechRecordUtils.RecordReq(10, ETechRecordType.Multi_Lobby_ServerConfig, nil, {request_id = lobby_request_id})
    end
    AccountManager:loginRoomServer(false, 0, lobby_request_id)
  end
end

function CloudArchiveService:CheckActiveArchive(data)
  local statuOn = {}
  for index, value in ipairs(data) do
    if value.stat == 1 then
      local ouin, roomIndex = getRoomUinAndRoomID(value._k_)
      statuOn[#statuOn + 1] = tostring(roomIndex)
    end
  end
  DebugCloudArchiveLog("\229\189\147\229\137\141\230\191\128\230\180\187\231\154\132\230\136\191\233\151\180\229\143\183\239\188\154", table.concat(statuOn, ","))
end
