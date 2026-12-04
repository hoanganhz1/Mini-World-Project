local CloudServerArchiveCtrl = Class("CloudServerArchiveCtrl", ClassList.UIBaseCtrl)

function CloudServerArchiveCtrl:Create(param)
  return ClassList.CloudServerArchiveCtrl.new(param)
end

function CloudServerArchiveCtrl:Init(param)
  self.define.archiveCount = 10
  self.define.archiveOffsetX = 0
  self.define.archiveOffsetY = 10
  self.define.archiveHeight = 109
  self.define.archiveDefaultHeight = 414
  self.define.opServerType = {
    save_backup = "save_backup",
    load_backup = "load_backup",
    get_backup_info = "get_backup_info",
    remove_backup = "remove_backup"
  }
end

function CloudServerArchiveCtrl:Start()
end

function CloudServerArchiveCtrl:Refresh()
  self:ShowArchivePanel()
end

function CloudServerArchiveCtrl:Reset()
end

function CloudServerArchiveCtrl:ShowSpacePanel()
  local data = self.model:GetSpaceData()
  self.view:ShowDiskSpaceInfo(data)
end

function CloudServerArchiveCtrl:ShowArchiveList()
  local data = self.model:GetArchiveList()
  local select = self.model:GetSelectIndex()
  local dir = self.model:GetCurrUserArchive()
  self.view:ShowArchiveListData(data, dir)
  self.view:SetSelectArchive(select)
end

function CloudServerArchiveCtrl:ArchiveSetBtnClicked()
  local id = this:GetParentFrame():GetClientID()
  self.view:ShowOperatePanel(id)
  self.model:SetSelectIndex(id)
  self.view:SetSelectArchive(id)
end

function CloudServerArchiveCtrl:HideOperatePanel()
  self.view.operatePanel:Hide()
  self.view.curOperatePanel:Hide()
end

function CloudServerArchiveCtrl:GetReqParam(type)
  if type == nil then
    return
  end
  local typeStr = self.define.opServerType[type]
  if typeStr == nil then
    return
  end
  local param = "op=" .. typeStr
  return param
end

function CloudServerArchiveCtrl:ShowArchivePanel()
  local function callback(ret)
    self:RespCloudServerArchive(ret)
  end
  
  local room_id = GetInst("UIManager"):GetCtrl("CloudServerManagement"):GetRoomId()
  if room_id == nil then
    return
  end
  self.model:SetRoomId(room_id)
  CloudServerNetMgr:OperateCloudServerArchive(room_id, "&op=get_backup_info", callback)
end

function CloudServerArchiveCtrl:RespCloudServerArchive(ret)
  if ret == nil then
    return
  end
  if ret.ret == 0 then
    self.model:SetArchiveData(ret.data)
    self:ShowSpacePanel()
    self:ShowArchiveList()
  end
end

function CloudServerArchiveCtrl:ArchiveCellClicked()
  local index = this:GetClientID()
  self.model:SetSelectIndex(index)
  self.view:SetSelectArchive(index)
end

function CloudServerArchiveCtrl:SaveBackup()
  local function callback(ret)
    HideNoTransparentLoadLoop()
    
    self:RespSaveBackup(ret)
  end
  
  local ui_name = "CloudServerArchiveCurMapOperateCopyBtn"
  self.view:SetOperatePanelCheckState(ui_name)
  local room_id = self.model:GetRoomId()
  if room_id == nil then
    return
  end
  local data = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfoByRoomid(room_id)
  if data and data.stat == 1 then
    ShowGameTips(GetS(9592))
    return
  end
  
  local function callback2(btn, backName)
    if btn == "left" then
      backName = backName or ""
      ShowNoTransparentLoadLoop()
      CloudServerNetMgr:OperateCloudServerArchive(room_id, "&op=save_backup&room_name=" .. backName, callback)
    end
  end
  
  ShowBackupConfirm(data.wid, 4, GetS(9695), data.room_name, callback2)
end

function CloudServerArchiveCtrl:RespSaveBackup(ret)
  if ret == nil then
    return
  end
  if ret and ret.ret == 0 then
    ShowGameTips(GetS(4016))
    self:ShowArchivePanel()
    self:HideOperatePanel()
  else
    ns_error_msg.show(ret, 3)
  end
end

function CloudServerArchiveCtrl:DeleteBackup()
  local ui_name = "CloudServerArchiveMapOperateDeleteBtn"
  self.view:SetOperatePanelCheckState(ui_name)
  
  local function callback(ret, file_id)
    self:RespDeleteBackup(ret, file_id)
  end
  
  local file_id = self.model:GetCurrBackupFileId()
  if file_id == nil or file_id < 0 then
    return
  end
  local param = "&op=remove_backup&file_id=" .. file_id
  local room_id = self.model:GetRoomId()
  if room_id == nil then
    return
  end
  MessageBox(31, GetS(4014) .. "#n#r" .. GetS(4015), function(btn)
    if btn == "left" then
    else
      CloudServerNetMgr:OperateCloudServerArchive(room_id, param, callback, file_id)
    end
  end)
end

function CloudServerArchiveCtrl:RespDeleteBackup(ret, file_id)
  print(ret)
  if ret and ret.ret == 0 then
    self.model:RemoveArchiveByFileId(file_id)
    self:ShowArchiveList()
    self:HideOperatePanel()
  else
    ns_error_msg.show(ret, 3)
  end
end

function CloudServerArchiveCtrl:ReductionBackup()
  local stat = 0
  if GetInst("UIManager"):GetCtrl("CloudServerManagement") then
    stat = GetInst("UIManager"):GetCtrl("CloudServerManagement"):GetCloudServerStat()
  end
  if stat == 2 then
    return ShowGameTips(GetS(9749))
  end
  
  local function callback(ret, file_id)
    self:RespReductionBackup(ret, file_id)
  end
  
  local ui_name = "CloudServerArchiveMapOperateReductionBtn"
  self.view:SetOperatePanelCheckState(ui_name)
  local file_id = self.model:GetCurrBackupFileId()
  if file_id == nil or file_id < 0 then
    return
  end
  local param = "&op=load_backup&file_id=" .. file_id
  local room_id = self.model:GetRoomId()
  if room_id == nil then
    return
  end
  
  local function callback2(btn)
    print("CloudServerArchiveCtrl:ReductionBackup2", btn)
    if btn == "left" then
      CloudServerNetMgr:OperateCloudServerArchive(room_id, param, callback, file_id)
    end
  end
  
  local data = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfoByRoomid(room_id)
  print("CloudServerArchiveCtrl:ReductionBackup", file_id, data)
  local info = {}
  info.owid = data.wid
  info.name = data.file_bak_url_list[file_id].room_name
  ShowBackupRestoreConfirm(info, 4, callback2, 9702)
end

function CloudServerArchiveCtrl:RespReductionBackup(ret, file_id)
  print(ret)
  if ret and ret.ret == 0 then
    self.model:ReductionCurrMapByFileId(file_id)
    self:ShowArchiveList()
    self:HideOperatePanel()
    ShowGameTips(GetS(4018))
  else
    ns_error_msg.show(ret, 3)
  end
end

function CloudServerArchiveCtrl:RenameArchiveMap(new_name)
  local function callback(ret, data)
    self:RespRenameArchiveMap(ret, data)
  end
  
  if CheckFilterString(new_name) then
    ShowGameTips(GetS(121), 3)
    return
  end
  local file_id = self.model:GetCurrBackupFileId()
  if file_id == nil or file_id < 0 then
    return
  end
  local room_name = new_name
  local param = "&op=change_backup_info&file_id=" .. file_id .. "&room_name=" .. url_encode(room_name)
  local data = {file_id = file_id, room_name = room_name}
  local room_id = self.model:GetRoomId()
  if room_id == nil then
    return
  end
  CloudServerNetMgr:OperateCloudServerArchive(room_id, param, callback, data)
end

function CloudServerArchiveCtrl:RespRenameArchiveMap(ret, data)
  print(ret)
  if ret and ret.ret == 0 then
    self.model:RenameBackupMapName(data.file_id, data.room_name)
    self:ShowArchiveList()
    self:HideOperatePanel()
    self:CloseRenameBtnClicked()
  end
end

function CloudServerArchiveCtrl:CloseRenameBtnClicked()
  self.view:CloseRenamePanel()
end

function CloudServerArchiveCtrl:OpenRenamePanel()
  local ui_name = "CloudServerArchiveMapOperateRenameBtn"
  self.view:SetOperatePanelCheckState(ui_name)
  self.view:OpenRenamePanel()
end

function CloudServerArchiveCtrl:ConfirmBtnClicked()
  local new_name = self.view:GetBackupNewName()
  self:RenameArchiveMap(new_name)
end

function CloudServerArchiveCtrl:DownloadMap()
  local ui_name = "CloudServerArchiveMapOperateDownloadBtn"
  self.view:SetOperatePanelCheckState(ui_name)
  local room_id = self.model:GetRoomId()
  local data = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfoByRoomid(room_id)
  local wid = data.wid
  self.view:SetDownloadMapBtnState(true)
  ShowGameTips(GetS(12602))
  local desc = AccountManager:findWorldDesc(wid)
  print("CloudServerArchiveCtrl:DownloadMap", desc)
  if desc then
    local num = self:GetLobbyCloudServerBackupNum(wid)
    if 3 <= num then
      ShowGameTips(GetS(9711))
      return
    end
    self:DownloadCloudServerBackupZipFile()
  else
    self:DownloadCloudServerArchiveZipFile()
  end
  self:HideOperatePanel()
end

function CloudServerArchiveCtrl:DownloadCloudServerBackupZipFile()
  local backupData = self.model:GetCurrArchiveBackupData()
  if backupData == nil then
    return
  end
  local url = backupData.url_root .. backupData.zip_path
  local room_id = self.model:GetRoomId()
  local data = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfoByRoomid(room_id)
  local wid_ = data.wid
  local dir_ = "data/backups/w" .. wid_ .. "/"
  local temp_dir_ = "data/backups/w" .. wid_ .. "/temp/"
  local des_file_ = "data/backups/w" .. wid_ .. "/temp/w" .. wid_ .. ".zip"
  local userdata = {
    wid_ = wid_,
    room_id = room_id,
    room_name_ = data.room_name,
    dir_ = dir_,
    des_file_ = des_file_,
    temp_dir_ = temp_dir_
  }
  if not gFunc_isStdioDirExist(dir_) then
    gFunc_makeStdioDir(dir_)
  end
  if gFunc_isStdioDirExist(temp_dir_) then
    gFunc_deleteStdioDir(temp_dir_)
  end
  gFunc_makeStdioDir(temp_dir_)
  
  local function callback(ret)
    self:DownloadCloudServerBackupZipFileOK(ret)
  end
  
  local function progress_callback(progress)
    self:ShowDownloadMapProgress(progress)
  end
  
  local download_data = {
    file_id = self.model:GetCurrBackupFileId(),
    index = self.model:GetSelectIndex(),
    room_id = self.model:GetRoomId(),
    key = data._k_
  }
  self.model:SetDownloadMapData(download_data)
  self.model:SetDownloadMapState(true)
  self.model:SetDownloadMapProgress(1)
  ns_http.func.downloadFile(url, des_file_, nil, callback, userdata, progress_callback)
end

function CloudServerArchiveCtrl:ShowDownloadMapProgress(progress)
  local download_state = self.model:GetDownloadMapState()
  if self.view.main:IsShown() == false or download_state == false then
    return
  end
  local file_id = self.model:GetCurrBackupFileId()
  local index = self.model:GetSelectIndex()
  local room_id = self.model:GetRoomId()
  local data = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfoByRoomid(room_id)
  local key = data._k_
  local download_data = self.model:GetDownloadMapData()
  if download_data == nil then
    self.view:SetProgressText(false, 0, -1)
    return
  end
  if file_id ~= download_data.file_id or index ~= download_data.index or room_id ~= download_data.room_id or key ~= download_data.key then
    self.view:SetProgressText(false, 0, -1)
    return
  end
  self.model:SetDownloadMapProgress(progress)
  if 99 < progress then
    download_state = false
  end
  self.model:SetDownloadMapState(download_state)
  self.view:SetProgressText(download_state, progress, download_data.index)
end

function CloudServerArchiveCtrl:DownloadCloudServerBackupZipFileOK(ret)
  print("CloudServerArchiveCtrl:DownloadCloudServerBackupZipFileOK", ret)
  if ret == nil then
    return
  end
  self.view:SetProgressText(false, 0, -1)
  if CSOWorld.unzipFile2StdioDir then
    local ret_ = CSOWorld:unzipFile2StdioDir(ret.des_file_, ret.temp_dir_)
    if ret_ ~= 0 then
      return ret_
    else
      if gFunc_isStdioFileExist(ret.des_file_) then
        gFunc_deleteStdioFile(ret.des_file_)
      end
      self:HideOperatePanel()
      self.view:SetDownloadMapBtnState(false)
      if CSOWorld.createCloudServerBackup then
        local ret_create = WorldBackupMgr:createCloudServerBackup(ret.wid_, "data/backups/w" .. ret.wid_ .. "/temp", ret.room_name_, ret.room_id)
        if ret_create then
          print("\229\164\135\228\187\189\231\167\159\232\181\129\230\156\141\229\173\152\230\161\163\230\136\144\229\138\159\228\186\134")
          self.view:SetDownloadMapBtnState(false)
          MessageBox(37, GetS(9696), function(btn)
            if btn and btn == "right" then
              self:ToMapLobbyFrame(ret.wid_, 1)
            end
          end)
        else
          print("\230\137\147\229\140\133\229\164\135\228\187\189\229\164\177\232\180\165")
        end
      end
      if gFunc_isStdioDirExist(ret.temp_dir_) then
        gFunc_deleteStdioDir(ret.temp_dir_)
      end
    end
  else
    return 99
  end
end

function CloudServerArchiveCtrl:DownloadCloudServerArchiveZipFile()
  local backupData = self.model:GetCurrArchiveBackupData()
  if backupData == nil then
    return
  end
  local url = backupData.url_root .. backupData.zip_path
  local room_id = self.model:GetRoomId()
  local data = GetInst("UIManager"):GetCtrl("CloudServerLobby"):getCloudServerInfoByRoomid(room_id)
  local wid_ = data.wid
  local dir_ = "data/w" .. wid_ .. "/"
  local des_file_ = "data/w" .. wid_ .. "/w" .. wid_ .. ".zip"
  local userdata = {
    wid_ = wid_,
    room_id = room_id,
    dir_ = dir_,
    des_file_ = des_file_
  }
  if not gFunc_isStdioDirExist(dir_) then
    gFunc_deleteStdioDir(dir_)
  end
  gFunc_makeStdioDir(dir_)
  
  local function callback(ret)
    self:DownloadCloudServerArchiveZipFileOK(ret)
  end
  
  local function progress_callback(progress)
    self:ShowDownloadMapProgress(progress)
  end
  
  local download_data = {
    file_id = self.model:GetCurrBackupFileId(),
    index = self.model:GetSelectIndex(),
    room_id = self.model:GetRoomId(),
    key = data._k_
  }
  self.model:SetDownloadMapData(download_data)
  self.model:SetDownloadMapState(true)
  self.model:SetDownloadMapProgress(1)
  ns_http.func.downloadFile(url, des_file_, nil, callback, userdata, progress_callback)
end

function CloudServerArchiveCtrl:DownloadCloudServerArchiveZipFileOK(ret)
  print("CloudServerArchiveCtrl:DownloadCloudServerArchiveZipFileOK1", ret)
  local dir_ = ret.dir_
  local des_file_ = ret.des_file_
  if CSOWorld.unzipFile2StdioDir then
    local ret_ = CSOWorld:unzipFile2StdioDir(des_file_, dir_)
    print("CloudServerArchiveCtrl:DownloadCloudServerArchiveZipFileOK2", ret_)
    if ret_ ~= 0 then
      return ret_
    else
      if gFunc_isStdioFileExist(des_file_) then
        gFunc_deleteStdioFile(des_file_)
      end
      self:HideOperatePanel()
      OWorldList:getInstance():cloudServerReloadOwDesc(ret.wid_, ret.room_id)
      self.view:SetDownloadMapBtnState(false)
      MessageBox(37, GetS(9696), function(btn)
        if btn and btn == "right" then
          self:ToMapLobbyFrame(ret.wid_)
        end
      end)
    end
  else
    return 99
  end
end

function CloudServerArchiveCtrl:ToMapLobbyFrame(wid, type)
  GetInst("UIManager"):GetCtrl("CloudServerManagement"):CloseManagementPanel()
  GetInst("UIManager"):GetCtrl("CloudServerLobby"):CloseCloudServerLobby()
  JumpToLocalMap()
  local index = GetIndexForWorldId(wid)
  if index then
    SetDefaultArchiveBtn(index)
    threadpool:work(function()
      threadpool:wait(1)
      if wid and type == 1 then
        ShowWorldBackupFrame(wid)
        WorldBackupFrameCloudServerBackupBtn_OnClick()
      else
        ArchiveContent_OnClick(getglobal(getglobal("ArchiveBox"):cellAtIndex(index - 1):GetName() .. "SlidingFrameContent"))
      end
    end)
  end
end

function CloudServerArchiveCtrl:GetLobbyCloudServerBackupNum(wid)
  local num = 0
  WorldBackupMgr:loadWorldBackupInfos(wid)
  for i = 1, WorldBackupMgr:getWorldBackupInfoNum() do
    local info = WorldBackupMgr:getWorldBackupInfo(i - 1)
    if info.isCloudServerBackup then
      num = num + 1
    end
  end
  return num
end

function CloudServerArchiveCtrl:OpenDilatationView()
  ShowGameTips(GetS(3479))
  do return end
  GetInst("UIManager"):Open("CloudServerDilatation")
end

function CloudServerArchiveCtrl:OpenUploadView()
  ShowGameTips(GetS(3479))
  do return end
  GetInst("UIManager"):Open("CloudServerBackupsUpload")
end
