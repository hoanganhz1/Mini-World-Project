local VisualCodeService = Class("VisualCodeService")
local instance

function VisualCodeService:GetInst()
  if instance == nil then
    instance = ClassList.VisualCodeService.instance()
  end
  return instance
end

function VisualCodeService:Init()
  self.data = {}
  self.data.resource = {}
  self.data.resource.uploadedTriggerTemplateList = {}
  self.data.resource.upload_size_single = 3145728
  self.data.resource.upload_size = 1073741824
  self.data.resource.upload_num = 500
end

function VisualCodeService:Getserver()
  if not self.serverurl then
    self.serverurl = g_http_root_map
  end
  return self.serverurl
end

function VisualCodeService:GetCustomTemplateRootDir()
  return "data/codeBlockTmp/" .. AccountManager:getUin() .. "/"
end

function VisualCodeService:GetCustomTemplatePackageDir(id)
  local info = self:GetUploadInfoById(id)
  if info then
    return self:GetCustomTemplateRootDir() .. info.uuid .. "/"
  end
  return ""
end

function VisualCodeService:ParseNetUploadedResListData(listData, uploadConfig)
  if not listData then
    self.data.netDataInit = false
    return
  end
  self.data.resource.uploadedTriggerTemplateList = {}
  for _, value in ipairs(listData) do
    table.insert(self.data.resource.uploadedTriggerTemplateList, value)
  end
  self.data.netDataInit = true
  if uploadConfig and uploadConfig[CUSTOM_TRIGGER_TYPE] then
    self.data.resource.upload_size_single = uploadConfig[CUSTOM_MIDI_TYPE].upload_size_single
    self.data.resource.upload_size = uploadConfig[CUSTOM_MIDI_TYPE].upload_size
    self.data.resource.upload_num = uploadConfig[CUSTOM_MIDI_TYPE].upload_num
  end
end

function VisualCodeService:GetUploadList()
  return self.data.resource.uploadedTriggerTemplateList or {}
end

function VisualCodeService:GetUploadInfoById(id)
  for _, v in ipairs(self.data.resource.uploadedTriggerTemplateList) do
    if v.id == id then
      return v
    end
  end
  return nil
end

function VisualCodeService:ReqPreUploadCdnUrlForTriggerTemplate(filedir, transdata, callback)
  print("=====ReqPreUploadCdnUrlForTriggerTemplate====")
  local tempDir = filedir
  if not gFunc_isStdioDirExist(tempDir) then
    callback(-1)
    return
  end
  local url = self:Getserver() .. "/miniw/map/?act=upload_pre&src_type=custom_model"
  url = UrlAddAuth(url)
  Log("  url = " .. url)
  
  local function callback_(ret)
    if ret and string.find(ret, "ok") then
      local pos = string.find(ret, ":")
      local url = string.sub(ret, pos + 1)
      url = string.reverse(url)
      url = string.sub(url, 2)
      url = string.reverse(url)
      self:ReqUploadingTriggerTemplateRes(filedir, url, transdata, callback)
    else
      if ret and ret.msg then
        ns_error_msg.show(ret.msg, 3)
      end
      if callback and type(callback) == "function" then
        callback(PluginPackageErrorCode.GET_UPLOAD_URL_FAIL, transdata)
      end
    end
  end
  
  ns_http.func.rpc_string(url, callback_, nil, nil, true)
end

function VisualCodeService:ReqUploadingTriggerTemplateRes(filedir, upload_url, transdata, callback)
  local dir_ = filedir
  local dest_file = filedir .. "upload.zip"
  if gFunc_isStdioFileExist(dest_file) then
    gFunc_deleteStdioFile(dest_file)
  end
  if ResourceZipUserPasswd then
    if CSOWorld.zipStdioDir2FileAndEncrypt then
      local zip_passwd_part3 = "755"
      local zip_pwd = GetInst("ResourceDataManager").define.zip_passwd_part1 .. zip_passwd_part2 .. zip_passwd_part3
      local ret_ = CSOWorld:zipStdioDir2FileAndEncrypt(dir_, dest_file, zip_pwd)
      if ret_ ~= 0 then
        Log("zipStdioDir2File fail")
        if callback and type(callback) == "function" then
          callback(-1, transdata)
        end
        return
      end
    else
      Log("no zipStdioDir")
      if callback and type(callback) == "function" then
        callback(-1, transdata)
      end
      return
    end
  elseif CSOWorld.zipStdioDir2File then
    local ret_ = CSOWorld:zipStdioDir2File(dir_, dest_file)
    if ret_ ~= 0 then
      Log("zipStdioDir2File fail")
      if callback and type(callback) == "function" then
        callback(-1, transdata)
      end
      return
    end
  else
    Log("no zipStdioDir")
    if callback and type(callback) == "function" then
      callback(-1, transdata)
    end
    return
  end
  if not gFunc_isStdioFileExist(dest_file) then
    Log("error zip-file not exist: " .. dest_file)
    if callback and type(callback) == "function" then
      callback(-1, transdata)
    end
    return
  end
  local file_size = gFunc_getStdioFileSize(dest_file)
  local curStorageSize = self:getTriggerPackageUploadedSize()
  if self.data.resource.upload_size < curStorageSize + file_size then
    gFunc_deleteStdioFile(dest_file)
    callback(-1, transdata)
    return
  end
  if file_size > self.data.resource.upload_size_single then
    gFunc_deleteStdioFile(dest_file)
    callback(-1, transdata)
    return
  end
  if self.data.resource.upload_num < #self.data.resource.uploadedTriggerTemplateList + 1 then
    gFunc_deleteStdioFile(dest_file)
    callback(-1, transdata)
    return
  end
  local md5_ = gFunc_getBigFileMd5(dest_file)
  if not md5_ or not (10 < #md5_) then
    Log("uploadRentMap_setUploadRet md5 error")
    gFunc_deleteStdioFile(dest_file)
    if callback and type(callback) == "function" then
      callback(PluginPackageErrorCode.MD5_ERROR, transdata)
    end
    return
  end
  
  local function callback_up_(ret1_, ret2_)
    print("upload_md5_file, callback_up_=", ret1_, ret2_)
    if ret2_ == "progress" then
      if callback and type(callback) == "function" then
        callback(PluginPackageErrorCode.UPLOADING_PROGRESS, transdata, ret1_)
      end
    elseif ret1_ == 200 then
      if type(ret2_) == "string" and string.sub(ret2_, 1, 3) == "ok:" then
        local uuid = transdata.uuid or ""
        local savetime = 0
        local resName = transdata.name
        local resDesc = ""
        local version = transdata.clientVer
        local versionTable = string.split(version, ".")
        if type(versionTable) == "table" and #versionTable == 3 then
          savetime = versionTable[1] * 1000000 + versionTable[2] * 1000 + versionTable[3]
        end
        local token_ret = string.sub(ret2_, string.find(ret2_, ":") + 1)
        token_ret = string.reverse(token_ret)
        token_ret = string.sub(token_ret, 2)
        token_ret = string.reverse(token_ret)
        local url2 = self:Getserver() .. "/miniw/cm?act=addCustomModel&md5=" .. md5_ .. "&type=" .. tostring(transdata.resType) .. "&" .. token_ret
        url2 = url2 .. "&uuid=" .. uuid
        url2 = url2 .. "&savetime=" .. savetime
        url2 = url2 .. "&name=" .. gFunc_urlEscape(resName) .. "&desc=" .. gFunc_urlEscape(resDesc)
        url2 = url2 .. "&obj_type=" .. transdata.objType
        url2 = url2 .. "&floder=" .. transdata.floder
        url2 = UrlAddAuth(url2)
        Log("  url2 = " .. url2)
        local pos = string.find(token_ret, "node")
        local nodev = self:GetCdnNode(token_ret)
        pos = string.find(token_ret, "dir")
        local dirv = string.sub(token_ret, pos + 4)
        local info = {
          node = nodev,
          dir = dirv,
          md5 = md5_,
          type = transdata.resType,
          uuid = transdata.uuid,
          name = resName,
          desc = resDesc,
          savetime = savetime
        }
        self:AddUploadCompleteTriggerTemplateResToAuthor(url2, transdata, info, callback)
      end
      gFunc_deleteStdioFile(dest_file)
    else
      Log("Upload Res:" .. dest_file .. " Failed!!!")
      gFunc_deleteStdioFile(dest_file)
      if callback and type(callback) == "function" then
        callback(PluginPackageErrorCode.UPLOADING_ERROR, transdata)
      end
    end
  end
  
  ns_http.func.upload_md5_file(dest_file, upload_url, callback_up_)
end

function VisualCodeService:AddUploadCompleteTriggerTemplateResToAuthor(url, transdata, info, callback)
  if type(url) == "string" and url ~= "" then
    local function callback_(ret)
      if ret and ret.ret == 0 then
        info.id = ret.id
        
        info.size = ret.size
        self:AddOrUpdateUploadedTriggerPackageInfo(info)
        if callback and type(callback) == "function" then
          callback(0, transdata, info)
        end
      else
        if ret and ret.msg then
          ns_error_msg.show(ret.msg, 3)
        end
        if callback and type(callback) == "function" then
          callback(-1, transdata)
        end
      end
    end
    
    ns_http.func.rpc(url, callback_, nil, nil, true)
  end
end

function VisualCodeService:AddOrUpdateUploadedTriggerPackageInfo(info)
  local hasInfo = false
  for _, value in ipairs(self.data.resource.uploadedTriggerTemplateList) do
    if value.uuid == info.uuid then
      local shopItemId = value.use or info.use
      if value.id < info.id then
        table.remove(self.data.resource.uploadedTriggerTemplateList, _)
        info.use = shopItemId
        table.insert(self.data.resource.uploadedTriggerTemplateList, info)
      end
      hasInfo = true
      break
    end
  end
  if not hasInfo then
    table.insert(self.data.resource.uploadedTriggerTemplateList, info)
  end
end

function VisualCodeService:CancelUploadTriggerPackageTask(resid, transdata, callback)
  local localPath = self:GetCustomTemplatePackageDir(resid)
  if not resid or resid == "" or resid == 0 then
    if callback and type(callback) == "function" then
      callback(-1, transdata)
    end
    return
  end
  local uin_id = AccountManager:getUin() .. "_" .. resid
  local url = self:Getserver() .. "/miniw/cm?act=delCustomModel&uin_id=" .. uin_id
  url = url .. "&type=" .. CUSTOM_TRIGGER_TYPE
  url = UrlAddAuth(url)
  Log("  url = " .. url)
  
  local function callback_(ret)
    print("CancelUploadTask ret:", ret)
    if type(ret) == "table" and ret.ret == 0 then
      for index, value in ipairs(self.data.resource.uploadedTriggerTemplateList) do
        if ret.id == value.id then
          table.remove(self.data.resource.uploadedTriggerTemplateList, index)
          break
        end
      end
      if callback and type(callback) == "function" then
        callback(0, transdata)
      end
      if gFunc_isStdioDirExist(localPath) then
        gFunc_deleteStdioDir(localPath)
      end
    else
      if ret and ret.msg then
        print(ret.msg)
        ns_error_msg.show(ret.msg, 3)
      end
      if callback and type(callback) == "function" then
        callback(-1, transdata)
      end
    end
  end
  
  ns_http.func.rpc(url, callback_, nil, nil, true)
end

function VisualCodeService:GetCdnNode(token_ret)
  local pos = string.find(token_ret, "node")
  local posEnd = string.find(token_ret, "&", pos, true)
  if posEnd then
    return string.sub(token_ret, pos + 5, posEnd - 1)
  else
    return string.sub(token_ret, pos + 5)
  end
end

function VisualCodeService:getTriggerPackageUploadedSize()
  local filesize = 0
  for _, value in ipairs(self.data.resource.uploadedTriggerTemplateList) do
    filesize = filesize + value.size
  end
  return filesize
end

function VisualCodeService:DownloadTriggerPackageById(id, callBack)
  local info = self:GetUploadInfoById(id)
  if info then
    local downloadFolder = self:GetCustomTemplatePackageDir(id)
    local path = downloadFolder
    local url = GetInst("ResourceService"):GetResUrl(info.node, info.dir, info.md5)
    self:DownTriggerPackageFromUrl(url, downloadFolder, path, callBack, info)
  end
end

function VisualCodeService:DownTriggerPackageFromUrl(url, downloadFolder, unzipFolder, callBack)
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
      if ResourceZipUserPasswd then
        if CSOWorld and CSOWorld.unzipFile2StdioDirAndDecrypt then
          local zip_passwd_part3 = "755"
          local zip_pwd = GetInst("ResourceDataManager").define.zip_passwd_part1 .. zip_passwd_part2 .. zip_passwd_part3
          ret = CSOWorld:unzipFile2StdioDirAndDecrypt(path, unzipFolder, zip_pwd)
          if ret ~= 0 then
            print("unzipFile2StdioDir fail")
          end
        end
      elseif CSOWorld and CSOWorld.unzipFile2StdioDir then
        ret = CSOWorld:unzipFile2StdioDir(path, unzipFolder)
        if ret ~= 0 then
          print("unzipFile2StdioDir fail")
        end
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

function VisualCodeService:DownloadedTriggerPackage(id, callBack)
  local info = self:GetUploadInfoById(id)
  if info then
    local rootDir = self:GetCustomTemplateRootDir()
    if not gFunc_isStdioDirExist(rootDir) then
      gFunc_makeStdioDir(rootDir)
    end
    local tempfile = rootDir .. info.uuid .. "/upload"
    if gFunc_isStdioFileExist(tempfile) then
      callBack(tempfile, info)
    else
      self:DownloadTriggerPackageById(id, function(ret)
        if ret == 0 and gFunc_isStdioFileExist(tempfile) then
          callBack(tempfile, info)
        end
      end)
    end
  end
  return false
end
