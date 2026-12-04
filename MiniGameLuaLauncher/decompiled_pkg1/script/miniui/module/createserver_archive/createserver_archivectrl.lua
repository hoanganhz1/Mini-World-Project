local CreateServer_ArchiveCtrl = Class("CreateServer_ArchiveCtrl", ClassList.UIBaseCtrl)

function CreateServer_ArchiveCtrl:Create(param)
  return ClassList.CreateServer_ArchiveCtrl.new(param)
end

function CreateServer_ArchiveCtrl:Init(param)
  self.super:Init(param)
  self.define.opServerType = {
    save_backup = "save_backup",
    load_backup = "load_backup",
    get_backup_info = "get_backup_info",
    remove_backup = "remove_backup"
  }
  self.backupError = {
    [1] = GetS(500200),
    [2] = GetS(500201),
    [3] = GetS(500202),
    [4] = GetS(500203),
    [5] = GetS(500204),
    [6] = GetS(500205),
    [7] = GetS(500206),
    [8] = GetS(500207),
    [9] = GetS(500208),
    [10] = GetS(500209),
    [11] = GetS(500210),
    [12] = GetS(500211),
    [13] = GetS(500212),
    [14] = GetS(500213),
    [15] = GetS(500214),
    [16] = GetS(500215),
    [17] = GetS(500216),
    [18] = GetS(500217)
  }
  self.define.op_control = "showbtn"
  self.define.backuoNum = 4
end

function CreateServer_ArchiveCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function CreateServer_ArchiveCtrl:Refresh()
  self.super:Refresh()
  self:ReqArchiveList()
end

function CreateServer_ArchiveCtrl:Reset()
  self.super:Reset()
  self.view:HideOperateFrame()
end

function CreateServer_ArchiveCtrl:HandleBackupError(ret)
  if ret and self.backupError[ret] then
    ShowGameTipsWithoutFilter(self.backupError[ret])
  end
end

function CreateServer_ArchiveCtrl:ReqArchiveList()
  local function callback(ret)
    ShowLoadLoopFrame2(false)
    
    if ret and ret.ret == 0 and ret.data then
      self:RespCloudServerArchive(ret.data)
    else
      self.view:ShowArchiveCount(0)
      self:HandleBackupError(ret.ret)
    end
  end
  
  ShowLoadLoopFrame2(true, "ReqArchiveList")
  local roomId = GetInst("CreateServerManager"):GetROOMID()
  local param = {
    op = self.define.opServerType.get_backup_info
  }
  GetInst("CreateServer_Server"):ReqCloudServerArchiveOperate(roomId, param, callback)
end

function CreateServer_ArchiveCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.eventKey)
  end
end

function CreateServer_ArchiveCtrl:RespCloudServerArchive(data)
  self.model:SetArchiveData(data)
  local count = self.model:GetArchiveCount()
  self.view:ShowArchiveCount(count)
end

function CreateServer_ArchiveCtrl:ArchivelistItemRenderer(comp, idx, obj)
  local archiveCount = self.model:GetArchiveCount()
  if 0 < archiveCount then
    obj = tolua.cast(obj, "miniui.GComponent")
    local data = self.model:GetArchiveList()
    local archivedata = data[idx]
    local btn_backup = obj:getChild("btn_archive")
    local btn_moreop = obj:getChild("btn_moreoperate")
    self:RemoveListener(btn_backup)
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_backup, UIEventType_Click, function(obj, context)
      if self.btn_backup_Click then
        self:btn_backup_Click()
      end
    end)
    btn_backup:setCustomData({
      eventKey = tonumber(key)
    })
    self:RemoveListener(btn_moreop)
    key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_moreop, UIEventType_Click, function(obj, context)
      if self.btn_moreop_Click then
        self:btn_moreop_Click(obj, idx + 1)
      end
    end)
    btn_moreop:setCustomData({
      eventKey = tonumber(key)
    })
    self.view:ShowArchiveListData(obj, archivedata, idx + 1)
  end
end

function CreateServer_ArchiveCtrl:btn_backup_Click(obj, context)
  local count = self.model:GetArchiveCount()
  if count >= self.define.backuoNum then
    ShowGameTips(GetS(500220))
    return
  end
  local stat = GetInst("CreateServerManager"):GetServerStat()
  if stat then
    ShowGameTips(GetS(9592))
    return
  end
  
  local function callback_success_func()
    self:ReqArchiveList()
  end
  
  local function callback_fail_func(ret)
    self:HandleBackupError(ret)
  end
  
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_hpm_common",
    "miniui/miniworld/createRoomNew"
  })
  GetInst("MiniUIManager"):OpenUI("CreateServer_Rename", "miniui/miniworld/Cloud_Server", "CreateServer_RenameAutoGen", {
    optype = 0,
    success_func = callback_success_func,
    fail_func = callback_fail_func
  })
end

function CreateServer_ArchiveCtrl:btn_moreop_Click(btn, index)
  self.model:SetSelectIndex(index)
  local incomingParam = self.model:GetIncomingParam()
  self.view:ShowOperateFrame(btn, incomingParam)
end

function CreateServer_ArchiveCtrl:Btn_reductionClick(obj, context)
  local stat = GetInst("CreateServerManager"):GetServerStat()
  if stat then
    ShowGameTips(GetS(9592))
    return
  end
  local curArchive = self.model:GetCurrArchiveBackupData()
  local name = ""
  if curArchive then
    name = curArchive.room_name
  end
  MessageBox(31, GetS(9702, name), function(btn)
    if btn == "right" then
      local roomId = GetInst("CreateServerManager"):GetROOMID()
      local fileid = self.model:GetCurrBackupFileId()
      local param = {
        op = "load_backup",
        file_id = fileid
      }
      
      local function callback(ret)
        ShowLoadLoopFrame2(false)
        self.view:HideOperateFrame()
        if ret and ret.ret == 0 then
          self:ReqArchiveList()
          ShowGameTips(GetS(4018))
        else
          self:HandleBackupError(ret.ret)
        end
      end
      
      ShowLoadLoopFrame2(true, "load_backup")
      GetInst("CreateServer_Server"):ReqCloudServerArchiveOperate(roomId, param, callback)
    end
  end)
end

function CreateServer_ArchiveCtrl:Btn_renameClick(obj, context)
  local fileid = self.model:GetCurrBackupFileId()
  if fileid == nil or fileid < 0 then
    return
  end
  
  local function callback_success_func()
    self.view:HideOperateFrame()
    self:ReqArchiveList()
  end
  
  local function callback_fail_func(ret)
    self.view:HideOperateFrame()
    self:HandleBackupError(ret)
  end
  
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/c_hpm_common",
    "miniui/miniworld/createRoomNew"
  })
  GetInst("MiniUIManager"):OpenUI("CreateServer_Rename", "miniui/miniworld/Cloud_Server", "CreateServer_RenameAutoGen", {
    optype = 1,
    fileid = fileid,
    success_func = callback_success_func,
    fail_func = callback_fail_func
  })
end

function CreateServer_ArchiveCtrl:Btn_deleteClick(obj, context)
  MessageBox(31, GetS(4014) .. "#n#r" .. GetS(4015), function(btn)
    if btn == "right" then
      local roomId = GetInst("CreateServerManager"):GetROOMID()
      local fileid = self.model:GetCurrBackupFileId()
      local param = {
        op = "remove_backup",
        file_id = fileid
      }
      
      local function callback(ret)
        ShowLoadLoopFrame2(false)
        self.view:HideOperateFrame()
        if ret and ret.ret == 0 then
          self:ReqArchiveList()
        else
          self:HandleBackupError(ret.ret)
        end
      end
      
      ShowLoadLoopFrame2(true, "remove_backup")
      GetInst("CreateServer_Server"):ReqCloudServerArchiveOperate(roomId, param, callback)
    end
  end)
end

function CreateServer_ArchiveCtrl:Btn_maskClick(obj, context)
  self.view:HideOperateFrame()
end

function CreateServer_ArchiveCtrl:Btn_downloadClick(obj, context)
  ShowGameTips(GetS(12602))
  local data = GetInst("CreateServerManager"):GetServerData()
  local wid = data.wid
  local desc = AccountManager:findWorldDesc(wid)
  if desc then
    local num = self:GetLobbyCloudServerBackupNum(wid)
    if 3 <= num then
      ShowGameTips(GetS(9711))
      self.view:HideOperateFrame()
      return
    end
    self:DownloadCloudServerBackupZipFile()
  else
    self:DownloadCloudServerArchiveZipFile()
  end
  self.view:HideOperateFrame()
end

function CreateServer_ArchiveCtrl:DownloadCloudServerBackupZipFile()
  local backupData = self.model:GetCurrArchiveBackupData()
  if backupData == nil then
    return
  end
  local url = backupData.url_root .. backupData.zip_path
  local room_id = GetInst("CreateServerManager"):GetROOMID()
  local data = GetInst("CreateServerManager"):GetServerData()
  local wid_ = data.wid
  local dir_ = "data/backups/w" .. wid_ .. "/"
  local temp_dir_ = "data/backups/w" .. wid_ .. "/temp/"
  local des_file_ = "data/backups/w" .. wid_ .. "/temp/w" .. wid_ .. ".zip"
  local userdata = {
    wid_ = wid_,
    room_id = room_id,
    room_name_ = backupData.room_name or data.room_name,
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
    room_id = room_id,
    key = data._k_
  }
  self.model:SetDownloadMapData(download_data)
  self.model:SetDownloadMapState(true)
  self.model:SetDownloadMapProgress(1)
  ns_http.func.downloadFile(url, des_file_, nil, callback, userdata, progress_callback)
end

function CreateServer_ArchiveCtrl:ShowDownloadMapProgress(progress)
  local download_state = self.model:GetDownloadMapState()
  if self.view.root:isVisible() == false or download_state == false then
    return
  end
  local file_id = self.model:GetCurrBackupFileId()
  local index = self.model:GetSelectIndex()
  local room_id = GetInst("CreateServerManager"):GetROOMID()
  local data = GetInst("CreateServerManager"):GetServerData()
  local key = data._k_
  local download_data = self.model:GetDownloadMapData()
  if download_data == nil then
    self.view:SetProgressText(false, 0, index)
    return
  end
  if file_id ~= download_data.file_id or index ~= download_data.index or room_id ~= download_data.room_id or key ~= download_data.key then
    self.view:SetProgressText(false, 0, index)
    return
  end
  self.model:SetDownloadMapProgress(progress)
  if 99 < progress then
    download_state = false
  end
  self.model:SetDownloadMapState(download_state)
  self.view:SetProgressText(download_state, progress, download_data.index)
end

function CreateServer_ArchiveCtrl:DownloadCloudServerBackupZipFileOK(ret)
  MiniLog("CloudServerArchiveCtrl:DownloadCloudServerBackupZipFileOK", ret)
  if ret == nil then
    return
  end
  local index = self.model:GetSelectIndex()
  self.view:SetProgressText(false, 0, index)
  if CSOWorld.unzipFile2StdioDir then
    local ret_ = CSOWorld:unzipFile2StdioDir(ret.des_file_, ret.temp_dir_)
    if ret_ ~= 0 then
      return ret_
    else
      if gFunc_isStdioFileExist(ret.des_file_) then
        gFunc_deleteStdioFile(ret.des_file_)
      end
      self.view:HideOperateFrame()
      if CSOWorld.createCloudServerBackup then
        local ret_create = WorldBackupMgr:createCloudServerBackup(ret.wid_, "data/backups/w" .. ret.wid_ .. "/temp", ret.room_name_, ret.room_id)
        if ret_create then
          MiniLog("\229\164\135\228\187\189\231\167\159\232\181\129\230\156\141\229\173\152\230\161\163\230\136\144\229\138\159\228\186\134")
          MessageBox(37, GetS(9696), function(btn)
            if btn and btn == "right" then
              self:ToMapLobbyFrame(ret.wid_, 1)
            end
          end)
        else
          MiniLog("\230\137\147\229\140\133\229\164\135\228\187\189\229\164\177\232\180\165")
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

function CreateServer_ArchiveCtrl:DownloadCloudServerArchiveZipFile()
  local backupData = self.model:GetCurrArchiveBackupData()
  if backupData == nil then
    return
  end
  local url = backupData.url_root .. backupData.zip_path
  local room_id = self.model:GetRoomId()
  local data = GetInst("CreateServerManager"):GetServerData()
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

function CreateServer_ArchiveCtrl:DownloadCloudServerArchiveZipFileOK(ret)
  MiniLog("CloudServerArchiveCtrl:DownloadCloudServerArchiveZipFileOK1", ret)
  local dir_ = ret.dir_
  local des_file_ = ret.des_file_
  if CSOWorld.unzipFile2StdioDir then
    local ret_ = CSOWorld:unzipFile2StdioDir(des_file_, dir_)
    MiniLog("CloudServerArchiveCtrl:DownloadCloudServerArchiveZipFileOK2", ret_)
    if ret_ ~= 0 then
      return ret_
    else
      if gFunc_isStdioFileExist(des_file_) then
        gFunc_deleteStdioFile(des_file_)
      end
      self.view:HideOperateFrame()
      CSMgr:cloudServerReloadOwDesc(ret.wid_, ret.room_id)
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

function CreateServer_ArchiveCtrl:ToMapLobbyFrame(wid, type)
  CloseRoomFrame()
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

function CreateServer_ArchiveCtrl:GetLobbyCloudServerBackupNum(wid)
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
