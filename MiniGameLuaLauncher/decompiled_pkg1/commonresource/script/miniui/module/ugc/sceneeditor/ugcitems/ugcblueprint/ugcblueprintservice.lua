local UgcBluePrintService = Class("UgcBluePrintService")
local instance

function UgcBluePrintService:GetInst()
  if instance == nil then
    instance = ClassList.UgcBluePrintService.instance()
  end
  return instance
end

function UgcBluePrintService:Init()
  self.data = {}
  CUSTOM_BLUE_PRINT = 13
  self.data.uploadList = {}
  self.data.uploadQueue = {}
  self.data.uploading = false
  self.data.netDataInit = false
  self.data.isInitOffice = false
  self.data.officeList = {}
  self.data.reqOfficeTime = 0
  self.data.downloadList = {}
end

function UgcBluePrintService:GetUploadList()
  return self.data.uploadList or {}
end

function UgcBluePrintService:GetOfficeList()
  return self.data.officeList or {}
end

function UgcBluePrintService:IsInUploading(localId)
  print("self.data.uploadQueue")
  local queue = self.data.uploadQueue
  local num = #queue
  for i = 1, num do
    local item = queue[i]
    if item.localId == localId then
      return true
    end
  end
  return false
end

function UgcBluePrintService:ParseNetUploadedResListData(listData)
  if not listData then
    self.data.netDataInit = false
    return
  end
  self.data.uploadList = {}
  for _, value in ipairs(listData) do
    value.remoteid = value.id
    value.localId = value.id
    if value.desc then
      local desc = JSON:decode(value.desc)
      value.localId = desc.localId
      value.blueprintMd5 = desc.blueprintMd5
    end
    table.insert(self.data.uploadList, value)
    local brief = {
      bpname = value.name
    }
  end
  self.data.netDataInit = true
  self:ReqOfficeLib()
end

function UgcBluePrintService:ReqPreUpload(localId, transData)
  local pBluePrint, _ = GetInst("UgcBluePrintDataManager"):GetInfoFromResById(localId)
  local itemData = {
    time = 0,
    md5 = nil,
    resname = pBluePrint:GetName(),
    filepath = nil,
    localId = localId
  }
  
  function itemData.uploadCallBack(uploadRetVal, str, user_data, addPicRetVal, info)
    print("ReqPreUpload", uploadRetVal, str, user_data, addPicRetVal, info)
    if uploadRetVal == 200 and addPicRetVal == 0 and info and type(info) == "table" then
      table.insert(self.data.uploadList, info)
    end
    if gFunc_isStdioFileExist(itemData.filepath) then
      gFunc_deleteStdioFile(itemData.filepath)
    end
    threadpool:work(function()
      threadpool:wait(0)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_blueprint_status_update, transData)
    end)
  end
  
  self:AddUploadQueue(itemData)
end

function UgcBluePrintService:PrepareFile(itemData)
  local localId = itemData.localId
  local filedir = self:GetPublicLibPathById(localId)
  local dir = filedir
  local dest_file = dir .. "/upload.zip"
  if gFunc_isStdioFileExist(dest_file) then
    gFunc_deleteStdioFile(dest_file)
  end
  if CSOWorld.zipStdioDir2File then
    if CSOWorld:zipStdioDir2File(dir, dest_file) ~= 0 then
      return 1
    end
  else
    return 1
  end
  if not gFunc_isStdioFileExist(dest_file) then
    Log("error zip-file not exist: " .. dest_file)
    return 2
  end
  local md5 = gFunc_getBigFileMd5(dest_file)
  if not md5 or not (10 < #md5) then
    return 4
  end
  local vpb_file = dir .. "/" .. localId .. ".vbp"
  local blueprintMd5
  if gFunc_isStdioFileExist(vpb_file) then
    blueprintMd5 = gFunc_getBigFileMd5(vpb_file)
  end
  itemData.md5 = md5
  itemData.blueprintMd5 = blueprintMd5
  itemData.filepath = dest_file
  return 0
end

function UgcBluePrintService:AddUploadQueue(item)
  table.insert(self.data.uploadQueue, item)
  if self.data.uploading then
    return
  end
  if #self.data.uploadQueue > 0 then
    self.data.uploading = true
    self:UploadNextItem()
  end
end

function UgcBluePrintService:OnUploadFinishItem(user_data, uploadRetVal, str, isRemove, addPicRetVal, info)
  if isRemove then
    for index, value in ipairs(self.data.uploadQueue) do
      if value.filepath == user_data.filepath then
        value.uploadCallBack(uploadRetVal, str, user_data, addPicRetVal, info)
        table.remove(self.data.uploadQueue, index)
        break
      end
    end
  end
  self:UploadNextItem()
end

function UgcBluePrintService:UploadNextItem()
  if #self.data.uploadQueue == 0 then
    self.data.uploading = false
    return
  end
  local uploadItem = self.data.uploadQueue[1]
  if uploadItem == nil then
    self.data.uploading = false
    return
  end
  local ret = self:PrepareFile(uploadItem)
  if ret ~= 0 then
    print("PrepareFile fail " .. ret, uploadItem)
    ShowGameTips(GetS(16123))
    self:OnUploadFinishItem(uploadItem, -1, "", true)
    return
  end
  self:UploadBluePrintFile(uploadItem, function(uploadRetVal, str, user_data)
    user_data = user_data or uploadItem
    if "progress" == str then
    elseif uploadRetVal == 200 then
      if type(str) == "string" and string.sub(str, 1, 3) == "ok:" then
        local token_ret = string.sub(str, string.find(str, ":") + 1)
        token_ret = string.reverse(token_ret)
        token_ret = string.sub(token_ret, 2)
        token_ret = string.reverse(token_ret)
        self:AddToResourceService(user_data, token_ret, function(addPicRetVal, user_data, info)
          if addPicRetVal == 0 then
            self:OnUploadFinishItem(user_data, uploadRetVal, str, true, addPicRetVal, info)
          else
            self:OnUploadFinishItem(user_data, uploadRetVal, str, true, addPicRetVal)
          end
        end)
      else
        self:OnUploadFinishItem(user_data, uploadRetVal, str, true)
      end
    else
      if not user_data.time then
        user_data.time = 1
      else
        user_data.time = user_data.time + 1
      end
      local isRemove = 3 <= user_data.time
      self:OnUploadFinishItem(user_data, uploadRetVal, str, isRemove)
    end
  end)
end

function UgcBluePrintService:clearUploadQueue()
  self.data.uploadQueue = {}
end

function UgcBluePrintService:clearDownQueue()
  self.data.customPicDownloadQueue = {}
end

function UgcBluePrintService:AddToResourceService(user_data, token_ret, callback)
  local resourceService = GetInst("ResourceService")
  local resDescTab = {
    localId = user_data.localId,
    blueprintMd5 = user_data.blueprintMd5
  }
  local resDesc = JSON:encode(resDescTab)
  local resName = user_data.resname
  resName = resName or ""
  local md5_ = user_data.md5 or 0
  local url2 = resourceService:Getserver() .. "/miniw/cm?act=addCustomModel&md5=" .. md5_ .. "&type=" .. tostring(CUSTOM_BLUE_PRINT) .. "&" .. token_ret
  url2 = url2 .. "&name=" .. gFunc_urlEscape(resName) .. "&desc=" .. gFunc_urlEscape(resDesc)
  url2 = UrlAddAuth_Ex(url2)
  print(" [AddToResourceService] url2 = " .. url2)
  local pos = string.find(token_ret, "node")
  local nodev = resourceService:GetCdnNode(token_ret)
  pos = string.find(token_ret, "dir")
  local dirv = string.sub(token_ret, pos + 4)
  local info = {
    node = nodev,
    dir = dirv,
    md5 = md5_,
    type = CUSTOM_BLUE_PRINT,
    name = resName,
    open_svr = 0,
    localId = user_data.localId,
    blueprintMd5 = user_data.blueprintMd5
  }
  if type(url2) == "string" and url2 ~= "" then
    local function callback_(ret)
      print("[AddToResourceService] act=addCustomModel cb_=", ret)
      
      local val = -1
      if ret and ret.ret == 0 then
        info.remoteid = ret.id
        info.size = ret.size
        val = 0
      else
        if ret and ret.msg then
          ns_error_msg.show(ret.msg, 3)
        end
        if ret and ret.ret then
          val = ret.ret
        end
        if not ret then
          ShowGameTipsWithoutFilter(GetS(16165))
        end
      end
      if callback then
        callback(val, user_data, info)
      end
    end
    
    ns_http.func.rpc(url2, callback_, nil, nil, ns_http.SecurityTypeHigh)
  end
end

function UgcBluePrintService:UploadBluePrintFile(user_data, callback)
  local filepath = user_data.filepath
  GetInst("ResourceService"):ReqCustomAudioPreUploadCdnUrl(function(state, uploadurl, errMsg)
    print("UploadBluePrint ReqCustomAudioPreUploadCdnUrl=", state, errMsg)
    if state == 0 then
      ns_http.func.upload_md5_file(filepath, uploadurl, callback, user_data)
    else
      if errMsg and errMsg ~= "" then
        ns_error_msg.show(errMsg, 3)
      end
      if callback then
        callback(4, "", user_data)
      end
    end
  end)
end

function UgcBluePrintService:DownloadPublicLibById(localId, callBack)
  local info = self:GetUploadInfoById(localId)
  if info then
    local path = self:GetPublicLibPathById(localId)
    local url = GetInst("ResourceService"):GetResUrl(info.node, info.dir, info.md5)
    local downloadFolder = self:GetPublicLibPath()
    self:DownBluePrintFromUrl(url, downloadFolder, path, callBack)
  end
end

function UgcBluePrintService:GetUploadInfoById(localId)
  if not localId then
    return nil
  end
  for _, v in ipairs(self.data.uploadList) do
    if v.localId == localId then
      return v
    end
  end
  return nil
end

function UgcBluePrintService:GetFileDir(type)
  local dir = ""
  if type == OfficialBluePrint then
    dir = "data/ugcres/vbp/official/"
  elseif type == CustomBluePrint then
    local owid = ""
    if CurWorld and CurWorld:getOWID() then
      owid = CurWorld:getOWID()
    end
    dir = "data/w" .. tostring(owid) .. "/vbp/"
  elseif type == ResBluePrint then
    dir = "data/ugcres/vbp/res/" .. AccountManager:getUin() .. "/"
  end
  return dir
end

function UgcBluePrintService:GetPublicLibPath()
  return self:GetFileDir(ResBluePrint)
end

function UgcBluePrintService:GetPublicLibPathById(localId)
  return GetInst("UgcBluePrintService"):GetPublicLibPath() .. localId
end

function UgcBluePrintService:CancelUploadRemoteBluePrint(localId, transData)
  if not localId or localId == "" then
    Log("id can not equal zero when canceling upload task!!!")
    return
  end
  local info = self:GetUploadInfoById(localId)
  if not info then
    print("CancelUploadRemoteBluePrint ret:", info)
    return
  end
  local url = GetInst("ResourceService"):Getserver() .. "/miniw/cm?act=delCustomModel&id=" .. info.remoteid
  url = UrlAddAuth_Ex(url)
  
  local function callback_(ret)
    print("CancelUploadRemoteBluePrint ret:", ret)
    if type(ret) == "table" and ret.ret == 0 then
      self:DeleteFromUploadList(localId, transData)
    elseif ret and ret.msg then
      ns_error_msg.show(ret.msg, 3)
    end
  end
  
  ns_http.func.rpc(url, callback_, nil, nil, true)
end

function UgcBluePrintService:DeleteFromUploadList(localId, transData)
  if not localId then
    return nil
  end
  for i, v in ipairs(self.data.uploadList) do
    if v.localId == localId then
      table.remove(self.data.uploadList, i)
      break
    end
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_blueprint_status_update, transData)
end

function UgcBluePrintService:DownBluePrintFromUrl(url, downloadFolder, unzipFolder, callBack)
  local function downCallback(value, item)
    if value == 0 then
      local path = ""
      
      if item then
        path = tostring(item.path) .. tostring(item.fileName)
      end
      if not gFunc_isStdioDirExist(unzipFolder) then
        gFunc_makeStdioDir(unzipFolder)
      end
      local ret = value
      if CSOWorld.unzipFile2StdioDir then
        ret = CSOWorld:unzipFile2StdioDir(path, unzipFolder)
        print("UgcBluePrintService:DownBluePrintFromUrl", ret)
        if ret ~= 0 then
          print("unzipFile2StdioDir fail")
        end
      else
        ret = 99
      end
      if gFunc_isStdioFileExist(path) then
        gFunc_deleteStdioFile(path)
      end
      callBack(ret)
    else
      callBack(-1)
    end
  end
  
  if gFunc_isStdioDirExist(unzipFolder) then
    gFunc_deleteStdioDir(unzipFolder)
  end
  local md5 = gFunc_getmd5(url)
  GetInst("ResourceDataManager"):AddCommonDownloadQueue(downloadFolder, md5 .. ".zip", url, false, {}, downCallback)
end

function UgcBluePrintService:ReqOfficeLib()
  if self.data.isInitOffice then
    return
  end
  self.data.officeList = {}
  self.data.reqOfficeTime = self.data.reqOfficeTime or 0
  local switch = UGCGetInst("UGCRemoteConfig"):GetBluePrintManageSwitch()
  local ugcCfg = UGCGetInst("UGCRemoteConfig"):GetConfigByKey(UGCGetInst("UGCRemoteConfig").bluePrintOfficeTemplete)
  if (not ugcCfg or #ugcCfg == 0) and self.data.reqOfficeTime < 30 then
    threadpool:work(function()
      threadpool:wait(0.2)
      self.data.reqOfficeTime = self.data.reqOfficeTime + 1
      self:ReqOfficeLib()
    end)
    return
  end
  if ugcCfg then
    for i = 1, #ugcCfg do
      local cfg = ugcCfg[i]
      if switch or check_apiid_ver_conditions(cfg) and cfg.open == 1 then
        table.insert(self.data.officeList, cfg)
      end
    end
  end
  threadpool:work(function()
    threadpool:wait(0.2)
    self:AutoDownOfficeBluePrint()
  end)
  table.sort(self.data.officeList, function(a, b)
    if a.index and b.index and a.index < b.index then
      return true
    end
  end)
  self.data.isInitOffice = true
end

function UgcBluePrintService:GetMapPathById(localId)
  return self:GetFileDir(CustomBluePrint) .. localId
end

function UgcBluePrintService:GetOfficePathById(id)
  return self:GetOfficePath() .. (id or "")
end

function UgcBluePrintService:GetOfficePath()
  return self:GetFileDir(OfficialBluePrint)
end

function UgcBluePrintService:GetOfficeImgPathById(id)
  local info = self:GetOfficeInfo(id)
  if info and info.imageName then
    local path = self:GetOfficePathById(id) .. "/" .. info.imageName
    return path
  end
  return nil
end

function UgcBluePrintService:GetOfficeInfo(id)
  local num = #self.data.officeList
  for i = 1, num do
    local tempInfo = self.data.officeList[i]
    if tempInfo.id == id then
      return tempInfo
    end
  end
end

function UgcBluePrintService:DownOfficeBluePrintAndLoad(id)
  self:DownBluePrint(OfficialBluePrint, id, function()
    UGCBluePrintMgrIns:LoadCloudBluePrint(OfficialBluePrint, id)
  end)
end

function UgcBluePrintService:DownOfficeBluePrint(id, callBack)
  local info = self:GetOfficeInfo(id)
  if info then
    local path = self:GetOfficePathById(id)
    self:DownBluePrintFromUrl(info.url, self:GetOfficePath(), path, callBack)
  end
end

function UgcBluePrintService:AutoDownOfficeBluePrint()
  for i, v in ipairs(self.data.officeList) do
    self:DownBluePrint(OfficialBluePrint, v.id)
    break
  end
end

function UgcBluePrintService:DownBluePrint(byType, localId, callBack)
  if self:BluePrintIsDownloaded(byType, localId) then
    if callBack then
      callBack(0, localId)
    end
    return
  end
  self.data.downloadList[byType] = self.data.downloadList[byType] or {}
  local bpDownList = self.data.downloadList[byType]
  if bpDownList[localId] then
    if callBack then
      table.insert(bpDownList[localId], callBack)
    end
    print("DownBluePrint in downloadlist")
    return
  end
  print("DownBluePrint open new download quene", localId)
  bpDownList[localId] = bpDownList[localId] or {}
  if callBack then
    table.insert(bpDownList[localId], callBack)
  end
  
  local function downloadOk(value)
    for _, tmpCallback in pairs(bpDownList[localId]) do
      pcall(tmpCallback, value, localId)
    end
    self.data.downloadList[byType][localId] = nil
  end
  
  if byType == ResBluePrint then
    self:DownloadPublicLibById(localId, downloadOk)
  elseif byType == OfficialBluePrint then
    self:DownOfficeBluePrint(localId, downloadOk)
  end
end

function UgcBluePrintService:BluePrintIsDownloaded(byType, localId)
  local path = ""
  if byType == ResBluePrint then
    path = self:GetPublicLibPathById(localId)
  elseif byType == OfficialBluePrint then
    path = self:GetOfficePathById(localId)
  elseif byType == CustomBluePrint then
    path = self:GetMapPathById(localId)
  end
  local bpFile = path .. "/" .. localId .. ".vbp"
  if gFunc_isStdioFileExist(bpFile) then
    if byType == OfficialBluePrint then
      local image = self:GetOfficeImgPathById(localId)
      if image and gFunc_isStdioFileExist(image) then
        return true
      end
    else
      return true
    end
  end
  return false
end
