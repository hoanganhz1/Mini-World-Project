local CloudArchiveBackupService = Class("CloudArchiveBackupService")
local instance

function CloudArchiveBackupService:GetInst()
  if instance == nil then
    instance = ClassList.CloudArchiveBackupService.instance()
  end
  return instance
end

function CloudArchiveBackupService:Init()
  self.CloudArchiveInterface = GetInst("CloudArchiveInterface")
  self.eventMgr = GetInst("eventMgr")
  self:ResetData()
  DebugCloudArchiveLog("CloudArchiveBackupService init finish")
end

function CloudArchiveBackupService:ResetData()
  self.asyncSaveBackUpStatus = {}
  self:ArchiveBackupInit()
  self.BackupQueryTimerOwnnerCount = 0
  self.backupQueryQueue = {}
  self.downloadBackupQueryQueue = {}
end

function CloudArchiveBackupService:setMainService(mains)
  self.mainService = mains
end

function CloudArchiveBackupService:ShowCommonErrorTips(callbackData)
  self.mainService:ShowCommonErrorTips(callbackData)
end

function CloudArchiveBackupService:GetBackupNodeList(inputParamList, userdata, callback)
  if not self.CloudArchiveInterface:CheckUrlParamIsEnough({"room_id"}, inputParamList) then
    return
  end
  self.CloudArchiveInterface:BackupOperation("get_backup_info_async", inputParamList, userdata, function(callbackData, userData)
    if callbackData and callbackData.ret == ErrorCode.OK then
      self:SetArchiveData(callbackData)
      DebugCloudArchiveToast("\232\142\183\229\143\150\228\186\145\229\173\152\230\161\163\231\154\132\229\164\135\228\187\189\232\138\130\231\130\185\230\136\144\229\138\159 ")
    else
      self:ShowCommonErrorTips(callbackData)
    end
    DebugCloudArchiveLog("GetBackupNodeList async callbakc callbackData =", table.tostring(callbackData))
    DebugCloudArchiveLog("GetBackupNodeList async callbakc userData =", userData)
    if callbackData and callbackData.Result and callbackData.Result.status then
      DebugCloudArchiveLog("GetBackupNodeList async callbakc Result.status =", table.tostring(callbackData.Result.status))
    end
    if callback then
      callback(callbackData, userData)
    end
  end)
end

function CloudArchiveBackupService:BackupRoomNode(inputParamList, userdata, callback)
  if not self.CloudArchiveInterface:CheckUrlParamIsEnough({"room_id", "room_name"}, inputParamList) then
    return
  end
  self.CloudArchiveInterface:BackupOperation("save_backup", inputParamList, userdata, function(callbackData, userData)
    if callbackData and callbackData.ret == ErrorCode.OK then
    elseif callbackData and callbackData.ret == 779 then
      ShowGameTips(GetS(4020))
    elseif callbackData and callbackData.ret == 55568 then
      ShowGameTips(GetS(55568))
    else
      self:ShowCommonErrorTips(callbackData)
    end
    if callback then
      callback(callbackData)
    end
    DebugCloudArchiveLog("BackupRoomNode callbakc callbackData =", table.tostring(callbackData))
    DebugCloudArchiveLog("BackupRoomNode callbakc userData =", table.tostring(userData))
  end)
end

function CloudArchiveBackupService:BackupRoomNodeV2(inputParamList, userdata, callback)
  if not self.CloudArchiveInterface:CheckUrlParamIsEnough({"room_id", "room_name"}, inputParamList) then
    return
  end
  self.CloudArchiveInterface:BackupOperation("save_backup_async", inputParamList, userdata, function(callbackData, userData)
    if callbackData and callbackData.ret == ErrorCode.OK then
      DebugCloudArchiveToast("\227\128\144\229\144\175\229\138\168\227\128\145\229\136\155\229\187\186\228\186\145\229\173\152\230\161\163\231\154\132\229\164\135\228\187\189\232\138\130\231\130\185\230\136\144\229\138\159 ")
    elseif callbackData and callbackData.ret == 779 then
      ShowGameTips(GetS(4020))
    elseif callbackData and callbackData.ret == 55568 then
      if userdata.for_download == 1 and callbackData.Shutdown == 1 then
      else
        ShowGameTips(GetS(55568))
      end
    elseif callbackData and callbackData.ret == 99 then
      ShowGameTips(GetS(55568))
    else
      self:ShowCommonErrorTips(callbackData)
    end
    if callback then
      callback(callbackData, userdata)
    end
    DebugCloudArchiveLog("BackupRoomNodeV2 callbakc callbackData =", table.tostring(callbackData))
    DebugCloudArchiveLog("BackupRoomNodeV2 callbakc userData =", table.tostring(userData))
  end)
  self.asyncSaveBackUpStatus[inputParamList.room_id] = Enum_CloudArchive.SaveBackupStatus.RUNNING
end

function CloudArchiveBackupService:DownloadBackupRoomNodeV2(userdata, backupFinishCallback)
  local function backupCallback(callbackData, userData)
    if callbackData.ret == ErrorCode.OK or callbackData.ret == 55568 and userdata.for_download == 1 and callbackData.Shutdown == 1 then
      local inputParamList = {
        room_id = userData.room_id,
        
        room_name = userData.room_name,
        query_op = 0
      }
      self:LaunchBackupQueryTimer(inputParamList, userData, function(retCode, tcallbackData, backUserData)
        local serviceStatus = tcallbackData.Status
        local packurl = tcallbackData.PackURL
        if retCode == ErrorCode.OK then
          if serviceStatus == Enum_CloudArchive.BackupServiceStatus.FINISH then
            DebugCloudArchiveLog("DownloadBackupRoomNodeV2 success finish, tcallbackData:", table.tostring(tcallbackData), "backUserData :", table.tostring(backUserData))
            local data = {
              ret = retCode,
              status = serviceStatus,
              packurl = packurl
            }
            backupFinishCallback(data, backUserData)
          elseif serviceStatus == Enum_CloudArchive.BackupServiceStatus.ERROR then
            local data = {
              ret = 1,
              status = serviceStatus,
              packurl = packurl
            }
            backupFinishCallback(data, backUserData)
          elseif serviceStatus == Enum_CloudArchive.BackupServiceStatus.RUNNING then
          end
        end
      end)
    else
      backupFinishCallback(callbackData, backUserData)
    end
  end
  
  userdata.for_download = 1
  self:BackupRoomNodeV2({
    room_id = userdata.room_id,
    for_download = 1
  }, userdata, backupCallback)
end

function CloudArchiveBackupService:QueryBackupNodeV2(inputParamList, userdata, callback)
  if not self.CloudArchiveInterface:CheckUrlParamIsEnough({
    "room_id",
    "room_name",
    "query_op"
  }, inputParamList) then
    return
  end
  self.CloudArchiveInterface:BackupOperation("query_backup_result", inputParamList, userdata, function(callbackData, userData)
    if callbackData.ret == 0 then
      DebugCloudArchiveLog("\227\128\144\230\159\165\232\175\162\227\128\145\228\186\145\229\173\152\230\161\163\231\154\132\229\164\135\228\187\189\232\138\130\231\130\185\230\136\144\229\138\159 Status=", callbackData.Status)
    else
      self:ShowCommonErrorTips(callbackData)
    end
    DebugCloudArchiveLog("QueryBackupNodeV2 callbakc callbackData =", table.tostring(callbackData))
    DebugCloudArchiveLog("QueryBackupNodeV2 callbakc userData =", table.tostring(userData))
    if callback then
      callback(callbackData, userData)
    end
  end)
  self.asyncSaveBackUpStatus[inputParamList.room_id] = Enum_CloudArchive.SaveBackupStatus.RUNNING
end

function CloudArchiveBackupService:LaunchBackupQueryTimer(inputParamList, userData, callback)
  DebugCloudArchiveLog("LaunchBackupQueryTimer start")
  self.backupQueryRunningTime = 0
  local queryData = {
    backupQueryReqStatus = Enum_CloudArchive.BackupQueryReqStatus.IDLE,
    backupQueryDelayTime = 0,
    inputParamList = deep_copy_table(inputParamList),
    callback = callback,
    userDataRecord = userData
  }
  if userData.for_download then
    DebugCloudArchiveLog("CloudArchiveBackupService:LaunchBackupQueryTimer for_download, room_id:", inputParamList.room_id)
    if self.downloadBackupQueryQueue[inputParamList.room_id] then
      DebugCloudArchiveLog("CloudArchiveBackupService:LaunchBackupQueryTimer room_id exist")
      return
    else
      self.downloadBackupQueryQueue[inputParamList.room_id] = queryData
      self.BackupQueryTimerOwnnerCount = self.BackupQueryTimerOwnnerCount + 1
    end
    if self.downloadBackupQueryTimer then
      return
    end
  else
    self.normalBackupQuery = queryData
    self:StopBackupQueryTimer(true)
  end
  
  local function queryTimerDeal(backupQueryData, downloadBackupQueryQueue)
    DebugCloudArchiveLog("backupQueryTimer timer~~ backupQueryReqStatus:", backupQueryData.backupQueryReqStatus)
    local inputParamListRecord = backupQueryData.inputParamList
    local userDataRecord = deep_copy_table(backupQueryData.userDataRecord)
    userDataRecord.callback = backupQueryData.callback
    if backupQueryData.backupQueryReqStatus == Enum_CloudArchive.BackupQueryReqStatus.IDLE then
      inputParamListRecord.query_op = inputParamListRecord.query_op or 0
      self:QueryBackupNodeV2(inputParamListRecord, userDataRecord, function(callbackData, userData)
        if callbackData.ret ~= 0 or callbackData.Status == Enum_CloudArchive.BackupServiceStatus.FINISH or callbackData.Status == Enum_CloudArchive.BackupServiceStatus.ERROR then
          if downloadBackupQueryQueue and type(downloadBackupQueryQueue) == "table" then
            downloadBackupQueryQueue[userData.room_id] = nil
            DebugCloudArchiveLog("TryStopBackupQueryTimer:", userData.room_id)
            self:TryStopBackupQueryTimer()
          else
            self:StopBackupQueryTimer()
          end
        else
          DebugCloudArchiveToast("\229\164\135\228\187\189\232\191\155\232\161\140\228\184\173 \231\173\137\229\190\133\231\187\167\231\187\173\230\159\165\232\175\162")
        end
        if userData.callback then
          if callbackData.Status == Enum_CloudArchive.BackupServiceStatus.FINISH then
            DebugCloudArchiveLog("backupQueryTimer success ok, launch callback~~")
            userData.callback(ErrorCode.OK, callbackData, userData)
          else
            if callbackData.ret ~= 0 or callbackData.Status == Enum_CloudArchive.BackupServiceStatus.ERROR then
              userData.callback(callbackData.ret, callbackData, userData)
            else
            end
          end
        end
        backupQueryData.backupQueryReqStatus = Enum_CloudArchive.BackupQueryReqStatus.FINISH
        backupQueryData.backupQueryDelayTime = 0
      end)
      backupQueryData.backupQueryReqStatus = Enum_CloudArchive.BackupQueryReqStatus.RUNNING
      self.backupQueryRunningTime = 0
    elseif backupQueryData.backupQueryReqStatus == Enum_CloudArchive.BackupQueryReqStatus.RUNNING then
      self.backupQueryRunningTime = self.backupQueryRunningTime + 1
    elseif backupQueryData.backupQueryReqStatus == Enum_CloudArchive.BackupQueryReqStatus.FINISH then
      backupQueryData.backupQueryDelayTime = backupQueryData.backupQueryDelayTime + 1
      if backupQueryData.backupQueryDelayTime >= 3 then
        backupQueryData.backupQueryReqStatus = Enum_CloudArchive.BackupQueryReqStatus.IDLE
        backupQueryData.backupQueryDelayTime = 0
      end
    end
  end
  
  if userData.for_download then
    local QueryTimer = GetInst("MiniUIScheduler"):regGloabel(function(dt)
      for room_id, backupQueryData in pairs(self.downloadBackupQueryQueue) do
        queryTimerDeal(backupQueryData, self.downloadBackupQueryQueue)
      end
    end, 1, 3600, 1, false)
    self.downloadBackupQueryTimer = QueryTimer
  else
    local QueryTimer = GetInst("MiniUIScheduler"):regGloabel(function(dt)
      queryTimerDeal(self.normalBackupQuery)
    end, 1, 3600, 1, false)
    self.backupQueryTimer = QueryTimer
  end
end

function CloudArchiveBackupService:StopBackupQueryTimer(frome_start)
  DebugCloudArchiveLog("CloudArchiveBackupService:StopBackupQueryTimer start frome_start:", frome_start)
  if self.backupQueryTimer then
    GetInst("MiniUIScheduler"):unreg(self.backupQueryTimer)
    self.backupQueryTimer = nil
  end
end

function CloudArchiveBackupService:TryStopBackupQueryTimer(frome_start)
  self.BackupQueryTimerOwnnerCount = self.BackupQueryTimerOwnnerCount - 1
  local tsize = GetTheTableSize(self.downloadBackupQueryQueue)
  DebugCloudArchiveLog("CloudArchiveBackupService:TryStopBackupQueryTimer start tsize:", tsize)
  if (tsize <= 0 or self.BackupQueryTimerOwnnerCount <= 0) and self.downloadBackupQueryTimer then
    GetInst("MiniUIScheduler"):unreg(self.downloadBackupQueryTimer)
    self.downloadBackupQueryTimer = nil
  end
end

function CloudArchiveBackupService:DeleteBackupNode(inputParamList, userdata, callback)
  if not self.CloudArchiveInterface:CheckUrlParamIsEnough({"room_id"}, inputParamList) then
    return
  end
  self.CloudArchiveInterface:BackupOperation("remove_backup", inputParamList, userdata, function(callbackData, userData)
    if callbackData and callbackData.ret == ErrorCode.OK then
    elseif callbackData and callbackData.ret == 55568 then
      ShowGameTips(GetS(55568))
    else
      self:ShowCommonErrorTips(callbackData)
    end
    DebugCloudArchiveLog("DeleteBackupNode callbakc callbackData =", table.tostring(callbackData))
    DebugCloudArchiveLog("DeleteBackupNode callbakc userData =", userData)
    if callback then
      callback(callbackData)
    end
  end)
end

function CloudArchiveBackupService:ResetBackupNode(inputParamList, userdata, callback)
  if not self.CloudArchiveInterface:CheckUrlParamIsEnough({"room_id"}, inputParamList) then
    return
  end
  self.CloudArchiveInterface:BackupOperation("load_backup", inputParamList, userdata, function(callbackData, userData)
    if callbackData and callbackData.ret == ErrorCode.OK then
    elseif callbackData and callbackData.ret == 55568 then
      ShowGameTips(GetS(55568))
    elseif callbackData and callbackData.ret == 21 then
      ShowGameTips(GetS(55669))
    else
      self:ShowCommonErrorTips(callbackData)
    end
    DebugCloudArchiveLog("ResetBackupNode callbakc callbackData =", table.tostring(callbackData))
    DebugCloudArchiveLog("ResetBackupNode callbakc userData =", userData)
    if callback then
      callback(callbackData)
    end
  end)
end

function CloudArchiveBackupService:ResetBackupNodeV2(inputParamList, userdata, callback)
  if not self.CloudArchiveInterface:CheckUrlParamIsEnough({"room_id"}, inputParamList) then
    return
  end
  self.CloudArchiveInterface:BackupOperation("load_backup_async", inputParamList, userdata, function(callbackData, userData)
    if callbackData and callbackData.ret == ErrorCode.OK then
    elseif callbackData and callbackData.ret == 55568 then
      ShowGameTips(GetS(55568))
    elseif callbackData and callbackData.ret == 21 then
      ShowGameTips(GetS(55669))
    else
      self:ShowCommonErrorTips(callbackData)
    end
    DebugCloudArchiveLog("ResetBackupNodeV2 callbakc callbackData =", table.tostring(callbackData))
    DebugCloudArchiveLog("ResetBackupNodeV2 callbakc userData =", userData)
    if callback then
      callback(callbackData, userdata)
    end
  end)
end

function CloudArchiveBackupService:BackupDownloadAbleRoomNode(inputParamList, userdata, callback)
  if not self.CloudArchiveInterface:CheckUrlParamIsEnough({"room_id"}, inputParamList) then
    return
  end
  self.CloudArchiveInterface:SaveCurrentCloudBackup_Post(inputParamList, userdata, function(callbackStr, userData)
    local callbackData = callbackStr
    if type(callbackStr) == "string" then
      callbackData = safe_string2table(callbackStr)
    end
    if callbackData and callbackData.ret == ErrorCode.OK then
    elseif callbackData and callbackData.ret == 779 then
      ShowGameTips(GetS(4020))
    else
      self:ShowCommonErrorTips(callbackData)
    end
    if callback then
      callback(callbackData, userData)
    end
    DebugCloudArchiveLog("BackupDownloadAbleRoomNode callbakc callbackData =", table.tostring(callbackData))
    DebugCloudArchiveLog("BackupDownloadAbleRoomNode callbakc userData =", userData)
  end)
end

function CloudArchiveBackupService:ArchiveBackupInit()
  self.backupData = {}
  self.backupData.archiveList = {}
  self.backupData.dir = {}
  self.backupData.indexToFileId = {}
  self.backupData.selectIndex = 1
  self.backupData.spaceData = {totalSpace = 1024, useSpace = 60}, self.backupData.room_id
  self.backupData.download = {
    downloading = false,
    progress = 0,
    download_data = {
      file_id = -1,
      index = -1,
      room_id = -1,
      key = -1
    }
  }
end

function CloudArchiveBackupService:GetCurrUserArchive()
  return self.backupData.dir
end

function CloudArchiveBackupService:GetArchiveList()
  return self.backupData.archiveList
end

function CloudArchiveBackupService:GetBackupRoomID()
  return self.backupData.curRoomID
end

function CloudArchiveBackupService:GetSelectIndex()
  return self.backupData.selectIndex
end

function CloudArchiveBackupService:SetSelectIndex(index)
  self.backupData.selectIndex = index
end

function CloudArchiveBackupService:GetCurrBackupFileId()
  local selectIndex = self:GetSelectIndex()
  if selectIndex == nil or selectIndex <= 0 then
    return
  end
  if self.backupData.indexToFileId == nil then
    return
  end
  local file_id = self.backupData.indexToFileId[selectIndex]
  return file_id
end

function CloudArchiveBackupService:GetSpaceData()
  return self.backupData.spaceData
end

function CloudArchiveBackupService:SetSpaceData(userdata, totalData)
  if userdata then
    self.backupData.spaceData.useSpace = userdata / 1048576 or 0
  end
  if totalData then
    self.backupData.spaceData.totalSpace = totalData or 1024
  end
end

function CloudArchiveBackupService:SetArchiveData(archiveFullData)
  if archiveFullData == nil then
    return
  end
  DebugCloudArchiveLog("CloudArchiveBackupService:SetArchiveData", archiveFullData.Roomid, archiveFullData.Aid)
  local archiveData = archiveFullData.data
  local index = 0
  local runningIndex = 0
  self.backupData.curRoomID = archiveData.Roomid
  self.backupData.archiveList = {}
  self.backupData.runningArchive = {}
  self.backupData.dir = nil
  local isUse = false
  local allSize = 0
  for i = 0, 3 do
    if archiveData[i] ~= nil and archiveData[i].file_id ~= 0 then
      local backupStatus = Enum_CloudArchive.BackupServiceStatus.FINISH
      if archiveData[i].status then
        for _, svalue in ipairs(archiveData[i].status) do
          if svalue.op == 0 and (svalue.status == Enum_CloudArchive.BackupServiceStatus.RUNNING or svalue.status == Enum_CloudArchive.BackupServiceStatus.ERROR) then
            backupStatus = svalue.status
            break
          end
        end
      end
      if backupStatus == Enum_CloudArchive.BackupServiceStatus.RUNNING then
        runningIndex = runningIndex + 1
        self.backupData.runningArchive[runningIndex] = archiveData[i]
      elseif backupStatus == Enum_CloudArchive.BackupServiceStatus.ERROR then
        DebugCloudArchiveLog("CloudArchiveBackupService:SetArchiveData BackupServiceStatus.ERROR", i)
      else
        index = index + 1
        self.backupData.archiveList[index] = archiveData[i]
        self.backupData.indexToFileId[index] = archiveData[i].file_id
        if isUse == false and archiveData[i].file_id == 0 then
          self.backupData.archiveList[index].isUse = true
        else
          self.backupData.archiveList[index].isUse = false
        end
        allSize = allSize + archiveData[i].size
      end
    end
  end
  table.sort(self.backupData.archiveList, function(first, second)
    local firstCreate = first.create_time or 0
    local secondCreate = second.create_time or 0
    return firstCreate < secondCreate
  end)
  self:SetSpaceData(allSize)
end

function CloudArchiveBackupService:GetBackupRunnigArchiveList()
  if self.backupData.runningArchive and #self.backupData.runningArchive > 0 then
    local statusList = (self.backupData.runningArchive[1] or {}).status
    local op
    if statusList then
      for index, value in ipairs(statusList) do
        if value.status == Enum_CloudArchive.BackupServiceStatus.RUNNING then
          op = value.op
        end
      end
    end
    print("GetBackupRunnigArchiveList find runningArchive", self.backupData.runningArchive[1].room_name, op)
    return true, self.backupData.runningArchive[1], op
  end
  return false
end

function CloudArchiveBackupService:ShowDoubleConfirmSize()
  return 100
end
