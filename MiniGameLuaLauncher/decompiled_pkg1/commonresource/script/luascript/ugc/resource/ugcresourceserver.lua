local UGCResourceServer = UGCClass("UGCResourceServer")
local taskStatus = {
  None = -1,
  Succ = 0,
  Fail = 1
}
local instance

function UGCResourceServer:GetInst()
  if instance == nil then
    instance = UGCClassList.UGCResourceServer.instance()
  end
  return instance
end

function UGCResourceServer:Init()
  self._uploadErrorTab = {}
  self._downCount = 0
  self._batchDownloadMax = 3
  self._downloadTaskTab = {}
  self._downloadErrorTab = {}
  self._downloadQueue = {}
  self._uploadCount = 0
  self._batchUploadMax = 1
  self._uploadQueue = {}
  self._uploadTaskTab = {}
  self._cloudUrl = UGCAssetsUpload:GetCloudUrl()
  self._server = g_http_root_map
end

function UGCResourceServer:AddAuthV2(url)
  local s2, s2t = get_login_sign()
  local now = getServerTime()
  local uin = AccountManager:getUin() or get_default_uin()
  local md5 = gFunc_getmd5(now .. s2 .. uin)
  url = url .. "&uin=" .. uin .. s2t .. "&ct=" .. now .. "&from=10&auth=" .. md5
  return url
end

function UGCResourceServer:DownAssetByLogicid(logicId, callBack)
  local Mgr = UGCGetInst("UGCMapResourceMgr")
  local curMap = Mgr:GetCurMap()
  if not curMap then
    callBack(false)
    return
  end
  local info = curMap:GetResourceInfo(logicId)
  info = info or Mgr:CreateResourceInfo(logicId)
  if not info then
    return
  end
  self:DownloadAssets({info}, callBack)
end

function UGCResourceServer:DownloadAssets(infoList, callBack)
  local len = #infoList
  if len == 0 then
    if callBack then
      callBack(true)
    end
    return
  end
  local Mgr = UGCGetInst("UGCMapResourceMgr")
  local needReqUrlInfoList = {}
  for i = 1, len do
    local info = infoList[i]
    if not info:GetResUrl() then
      table.insert(needReqUrlInfoList, info)
    end
  end
  self:GetServerInfoByResInfos(needReqUrlInfoList, Mgr:localMapWorld(), function()
    for i = 1, len do
      self:DownAssetByResourceInfo(infoList[i], callBack)
    end
  end)
end

function UGCResourceServer:DownAssetByResourceInfo(info, downloadCallBack)
  local Mgr = UGCGetInst("UGCMapResourceMgr")
  if not info or not info:GetServerId() then
    if downloadCallBack then
      downloadCallBack(false)
    end
    return
  end
  local logicId = info.id
  local filePath = info:GetFilePath()
  if not filePath or gFunc_isStdioFileExist(filePath) then
    if downloadCallBack then
      downloadCallBack(true)
    end
    return
  end
  MiniLog("DownAssetByResourceInfo", info.id)
  if self._downloadTaskTab[logicId] then
    if downloadCallBack then
      table.insert(self._downloadTaskTab[logicId].completeCallbacks, downloadCallBack)
    end
    return
  end
  local task = self:CreateAssetDownloadTask(info, downloadCallBack)
  if not task or not task.filePath then
    if downloadCallBack then
      downloadCallBack(false)
    end
    return
  end
  self:AddDownloadQueue(task)
end

function UGCResourceServer:CreateAssetDownloadTask(info, downloadCallBack)
  local Mgr = UGCGetInst("UGCMapResourceMgr")
  local curMap = Mgr:GetCurMap()
  if not curMap then
    return
  end
  local task = {}
  local filePath = info:GetFilePath()
  local fileName = info:GetFileName()
  task.logicId = info.id
  task.fileName = fileName
  task.filePath = filePath
  task.owid = curMap and curMap:GetMapId()
  task.info = info
  task.downCount = 0
  task.isDowing = false
  task.isRelease = false
  task.urlStatus = taskStatus.None
  task.downFileStatus = taskStatus.None
  task.completeCallbacks = {downloadCallBack}
  return task
end

function UGCResourceServer:StopDownload(owid)
  self._downCount = 0
  self._downloadQueue = {}
  for logicId, task in pairs(self._downloadTaskTab or {}) do
    task.isRelease = true
  end
  self._downloadTaskTab = {}
end

function UGCResourceServer:AddDownloadQueue(task)
  MiniLog("UGCResourceServer:AddDownloadQueue ", task.logicId)
  self._downloadTaskTab[task.logicId] = task
  table.insert(self._downloadQueue, task.logicId)
  self:TryStartDownload()
end

function UGCResourceServer:TryStartDownload()
  if self._downCount >= self._batchDownloadMax then
    return
  end
  local task
  for _, logicId in ipairs(self._downloadQueue) do
    local tmpTask = self._downloadTaskTab[logicId]
    if tmpTask and not tmpTask.isDowing then
      task = tmpTask
      break
    end
  end
  if task then
    self:BeginDownloadTask(task)
  end
end

function UGCResourceServer:BeginDownloadTask(task)
  MiniLog("UGCResourceServer:BeginDownloadTask ", task.filePath)
  if gFunc_isStdioFileExist(task.filePath) then
    task.downFileStatus = taskStatus.Succ
    self:DownloadFinish(task)
    return
  end
  task.isDowing = true
  task.downCount = task.downCount + 1
  self._downCount = self._downCount + 1
  if not task.info:GetResUrl() then
    task.urlStatus = taskStatus.Fail
    self:DownloadFinish(task)
  else
    task.urlStatus = taskStatus.Succ
    self:DownloadResouceFile(task)
  end
end

function UGCResourceServer:GetCloudUrlFromServer(task)
  MiniLog("UGCResourceServer:GetCloudUrlFromServer ", task.logicId)
  local Mgr = UGCGetInst("UGCMapResourceMgr")
  self:GetServerInfoByResInfos({
    task.info
  }, Mgr:localMapWorld(), function()
    task.urlStatus = taskStatus.Succ
    self:DownloadResouceFile(task)
  end)
end

function UGCResourceServer:DownloadResouceFile(task)
  if task.urlStatus ~= taskStatus.Succ then
    task.downFileStatus = taskStatus.Fail
    self:DownloadFinish(task)
    return
  end
  MiniLog("UGCResourceServer:DownloadResouceFile ", task.logicId)
  local url = task.info:GetResUrl()
  if not url then
    MiniLog("Not find the url", task.info:GetServerId(), task.info:GetVersion())
    task.downFileStatus = taskStatus.Fail
    self:DownloadFinish(task)
    return
  end
  ns_http.func.downloadFile(url, task.filePath, "md5ForDeleteOldFile", function(userData, stateVal)
    if stateVal == 0 then
      task.downFileStatus = taskStatus.Succ
    else
      task.downFileStatus = taskStatus.Fail
    end
    self:DownloadFinish(task)
  end)
end

function UGCResourceServer:DownloadFinish(task)
  MiniLog("UGCResourceServer:DownloadFinish ", task.logicId, task.downFileStatus == taskStatus.Succ and "ok" or "fail")
  self._downCount = self._downCount - 1
  if task.isRelease then
    return
  end
  if task.downFileStatus == taskStatus.Succ or 1 <= task.downCount then
    for index = 1, #self._downloadQueue do
      local tmpId = self._downloadQueue[index]
      if tmpId == task.logicId then
        table.remove(self._downloadQueue, index)
        break
      end
    end
    local downSucc = task.downFileStatus == taskStatus.Succ
    local callBacks = self._downloadTaskTab[task.logicId].completeCallbacks or {}
    for _, callBack in ipairs(callBacks) do
      callBack(downSucc, task)
    end
    if not downSucc then
      self._downloadErrorTab[task.logicId] = true
    end
    self._downloadTaskTab[task.logicId] = nil
  else
    for index = 1, #self._downloadQueue do
      local tmpId = self._downloadQueue[index]
      if tmpId == task.logicId then
        table.remove(self._downloadQueue, index)
        table.insert(self._downloadQueue, task.logicId)
        break
      end
    end
    task.isDowing = false
    task.urlStatus = taskStatus.None
    task.downFileStatus = taskStatus.None
  end
  self:TryStartDownload()
end

function UGCResourceServer:UploadResources(infosList, owid, uploadCallBack)
  local len = #infosList
  for i = 1, len do
    self:UploadResource(infosList[i], owid, uploadCallBack)
  end
end

function UGCResourceServer:UploadResource(info, owid, uploadCallBack)
  local filePath = info:GetFilePath()
  if not gFunc_isStdioFileExist(filePath) then
    MiniLog("file not find", filePath, info.id)
    if uploadCallBack then
      uploadCallBack(false)
    end
    return
  end
  if self._uploadTaskTab[filePath] then
    MiniLog("file is uploading!", self._uploadTaskTab[filePath].owid)
    if uploadCallBack then
      uploadCallBack(false)
    end
    return
  end
  local task = self:CreateUploadTask(filePath, info, owid, uploadCallBack)
  self:AddUploadQueue(task)
end

function UGCResourceServer:CreateUploadTask(filePath, info, owid, uploadCallBack)
  local Mgr = UGCGetInst("UGCMapResourceMgr")
  local task = {}
  task.filePath = filePath
  task.isUploading = false
  task.getUrlStatus = taskStatus.None
  task.uploadFileStatus = taskStatus.None
  task.reportInfoStatus = taskStatus.None
  task.info = info
  task.owid = owid
  task.completeCallback = uploadCallBack
  return task
end

function UGCResourceServer:AddUploadQueue(task)
  MiniLog("UGCResourceServer:AddUploadQueue ", task.filePath)
  self._uploadTaskTab[task.filePath] = task
  table.insert(self._uploadQueue, task.filePath)
  self:TryStartUpload()
end

function UGCResourceServer:TryStartUpload()
  if self._uploadCount >= self._batchUploadMax then
    return
  end
  local task
  for _, filePath in ipairs(self._uploadQueue) do
    local tmpTask = self._uploadTaskTab[filePath]
    if tmpTask and not tmpTask.isUploading then
      task = tmpTask
      break
    end
  end
  if task then
    self:BeginUploadTask(task)
  end
end

function UGCResourceServer:BeginUploadTask(task)
  MiniLog("UGCResourceServer:BeginUploadTask ", task.filePath)
  if not gFunc_isStdioFileExist(task.filePath) then
    task.reportInfoStatus = taskStatus.Fail
    self:UploadFinsh(task)
    return
  end
  task.isUploading = true
  self._uploadCount = self._uploadCount + 1
  self:UploadResourceFile(task)
end

function UGCResourceServer:UploadResourceFile(task)
  MiniLog("UGCResourceServer:UploadResourceFile ", task.filePath)
  task.Uploader = UGCAssetsUpload:Create(task.filePath)
  task.Uploader:UploadResource()
end

function UGCResourceServer:UploadFileToCloudFinsh(succ, filePath, strCloudId)
  MiniLog("UploadFileToCloudFinsh", succ, filePath, strCloudId)
  local task = self._uploadTaskTab[filePath]
  if not task then
    MiniLog("not find the task", filePath)
    return
  end
  UGCAssetsUpload:DeleteSelf(task.Uploader)
  if succ then
    if not strCloudId then
      task.reportInfoStatus = taskStatus.Fail
      self:UploadFinsh(task)
      return
    end
    task.strCloudId = strCloudId
    if task.info:NeedUpload() == UGCResourceDef.ResUploadState.NeedUpdate then
      self:UpdateServerResource(task)
    else
      self:AddResToServer(task)
    end
  else
    task.reportInfoStatus = taskStatus.Fail
    self:UploadFinsh(task)
  end
end

function UGCResourceServer:AddResToServer(task)
  MiniLog("UGCResourceServer:UploadInfoToServer ", task.filePath, task.strCloudId)
  local url = self._server .. "miniw/res/?act=add_res_v2"
  local params = {}
  table.insert(params, "id=" .. task.strCloudId)
  table.insert(params, "type1=" .. task.info:ConverToResourceServerType1())
  table.insert(params, "type2=" .. task.info:ConverToResourceServerType2())
  table.insert(params, "type3=" .. task.info:ConverToResourceServerType3())
  table.insert(params, "name=" .. task.info.id)
  table.insert(params, "studio_id=0")
  table.insert(params, "folder=ugc/")
  local param = table.concat(params, "&")
  local endUrl = self:AddAuthV2(url) .. "&" .. param
  MiniLog("AddResToServer", endUrl)
  
  local function response(ret)
    print("UploadInfoToServer ret:", ret)
    local jret, dataTable = pcall(JSON.decode, JSON, ret)
    if jret and dataTable and dataTable.code == 0 then
      task.serverId = dataTable.data and dataTable.data.res_id
      if task.serverId then
        task.reportInfoStatus = taskStatus.Succ
      else
        task.reportInfoStatus = taskStatus.Fail
      end
      self:UploadFinsh(task)
    else
      print("UploadInfoToServer fail", task.filePath, dataTable)
      task.reportInfoStatus = taskStatus.Fail
      self:UploadFinsh(task)
    end
  end
  
  ns_http.func.rpc_string_raw(endUrl, response, nil, nil)
end

function UGCResourceServer:UpdateServerResource(task)
  MiniLog("UGCResourceServer:UpdateServerResource ", task.filePath, task.strCloudId)
  local url = self._server .. "miniw/res/?act=update_res_ver"
  local params = {}
  table.insert(params, "uin_name=" .. AccountManager:getNickName())
  table.insert(params, "id=" .. task.info:GetServerId())
  table.insert(params, "cloud_id=" .. task.strCloudId)
  table.insert(params, "txt=" .. task.info:GetName())
  local param = table.concat(params, "&")
  local endUrl = self:AddAuthV2(url) .. "&" .. param
  
  local function response(ret)
    print("UpdateServerResource ret:", ret)
    local jret, dataTable = pcall(JSON.decode, JSON, ret)
    if jret and dataTable and dataTable.code == 0 then
      task.version = dataTable.data and dataTable.data.res_ver
      if task.version then
        task.reportInfoStatus = taskStatus.Succ
      else
        task.reportInfoStatus = taskStatus.Fail
      end
      self:UploadFinsh(task)
    else
      print("UpdateServerResource fail", dataTable, task.filePath)
    end
  end
  
  ns_http.func.rpc_string_raw(endUrl, response, nil, nil)
end

function UGCResourceServer:UploadFinsh(task)
  MiniLog("UGCResourceServer:UploadFinsh ", task.filePath, task.reportInfoStatus == taskStatus.Succ and "succ" or "fail")
  self._uploadCount = self._uploadCount - 1
  for index = 1, #self._uploadQueue do
    local tmpFilePath = self._uploadQueue[index]
    if tmpFilePath == task.filePath then
      table.remove(self._uploadQueue, index)
      break
    end
  end
  local succ = task.reportInfoStatus == taskStatus.Succ
  local uploadTask = self._uploadTaskTab[task.filePath]
  if uploadTask then
    local info = uploadTask.info
    if info and succ then
      info:UploadEnd(task.serverId, task.version)
    end
    local callBack = uploadTask.completeCallback
    if callBack then
      callBack(succ, task)
    end
  end
  self._uploadTaskTab[task.filePath] = nil
  self:TryStartUpload()
end

function UGCResourceServer:CancelUploadMap(owid)
  local len = #self._uploadQueue
  for i = len, 1, -1 do
    local filePath = self._uploadQueue[i]
    local tmpTask = self._uploadTaskTab[filePath]
    if tmpTask.owid == owid then
      table.remove(self._uploadQueue, i)
    end
  end
end

function UGCResourceServer:GetServerResListByUin(op_uin, pass, endCall)
  MiniLog("UGCResourceServer:GetServerResListByUin ")
  local resList
  local pageSize = 200
  local pageIndex = 1
  local reqFunc
  
  function reqFunc(pageIdx)
    local url = self._server .. "miniw/res/?act=get_res_by_uin_v2"
    local params = {}
    table.insert(params, "page=" .. pageIdx)
    table.insert(params, "page_size=" .. pageSize)
    table.insert(params, "folder=ugc/")
    if op_uin then
      table.insert(params, "op_uin=" .. op_uin)
    end
    local param = table.concat(params, "&")
    local endUrl = self:AddAuthV2(url) .. "&" .. param
    
    local function response(ret)
      print("GetServerResListByUin ret:", ret)
      local jret, dataTable = pcall(JSON.decode, JSON, ret)
      if jret and dataTable and dataTable.code == 0 then
        local list = dataTable.data and dataTable.data.list or {}
        for _, value in ipairs(list) do
          if pass and value.state == 2 or not pass then
            table.inert(resList, {
              sId = value.id,
              name = value.name,
              time = value.update_time,
              resUrl = value.res_url
            })
          end
        end
        if 0 < #list then
          pageIndex = pageIndex + 1
          reqFunc(pageIndex)
        elseif endCall then
          endCall(resList)
        end
      end
    end
    
    ns_http.func.rpc_string(endUrl, response, nil, nil, true)
  end
  
  reqFunc(pageIndex)
end

function UGCResourceServer:GetServerInfoByResInfos(infos, justPass, callBack)
  if #infos == 0 then
    callBack()
    return
  end
  local serverIdTab = {}
  local idVersion = {}
  for _, info in ipairs(infos) do
    idVersion[info:GetServerId()] = info:GetVersion()
    serverIdTab[info:GetServerId()] = info
  end
  self:GetServerInfoByIdVersion(idVersion, justPass, function(retTable)
    local count = 0
    for serverId, serResInfo in pairs(retTable) do
      local info = serverIdTab[serverId]
      if info then
        info:UpdateWithServerInfo(serResInfo)
        count = count + 1
      end
    end
    MiniLog("GetServerInfoByResInfos reqNum, rspNum", #infos, count)
    callBack()
  end)
end

function UGCResourceServer:GetServerInfoByIdVersion(IdVersionTab, justPass, callBack)
  local id_ver_list = {}
  for id, version in pairs(IdVersionTab) do
    table.insert(id_ver_list, id .. "_" .. version)
  end
  local id_ver = table.concat(id_ver_list, ",")
  local url = self._server .. "miniw/res/?act=get_res_by_id_vers"
  local endUrl = self:AddAuthV2(url) .. "&id_vers=" .. id_ver
  MiniLog("GetServerInfoByIdVersion", endUrl)
  
  local function response(ret)
    print("GetServerInfoByIdVersion ret:", string.len(ret))
    local retTable = {}
    local jret, dataTable = pcall(JSON.decode, JSON, ret)
    if jret and dataTable and dataTable.code == 0 then
      local list = dataTable.data and dataTable.data.list or {}
      for _, value in ipairs(list) do
        value.state = UGCResourceDef.ServerResState.pass
        if not justPass or value.state == UGCResourceDef.ServerResState.pass then
          local tmpRet = {}
          tmpRet.sId = value.id .. ""
          tmpRet.name = value.name
          tmpRet.uin = value.uin
          tmpRet.resUrl = value.res_url
          tmpRet.modifyTime = value.update_time
          tmpRet.version = value.version
          tmpRet.Status = self:NewServerResouceStateToOld(value.state)
          tmpRet.type3 = value.type3
          retTable[tmpRet.sId] = tmpRet
        end
      end
    end
    callBack(retTable)
  end
  
  ns_http.func.rpc_string_raw(endUrl, response, nil, nil)
end

function UGCResourceServer:GetServerInfoByIds(idsList, callBack)
  local ids = table.concat(idsList, ",")
  local url = self._server .. "miniw/res/?act=get_res_by_ids_v2"
  local endUrl = self:AddAuthV2(url) .. "&ids" .. ids
  MiniLog("UGCResourceServer:GetServerResListByIds url", endUrl)
  
  local function response(ret)
    print("GetServerResListByIds ret:", ret)
    local retTable = {}
    local jret, dataTable = pcall(JSON.decode, JSON, ret)
    if jret and dataTable and dataTable.code == 0 then
      local list = dataTable.data and dataTable.data.list or {}
      for _, value in ipairs(list) do
        local tmpRet = {}
        tmpRet.sId = value.id
        tmpRet.name = value.name
        tmpRet.resUrl = value.res_url
        tmpRet.Status = self:NewServerResouceStateToOld(value.state)
        tmpRet.update_time = value.update_time
        tmpRet.verTable = {}
        for _, verInfo in ipairs(value.res_ver_list) do
          tmpRet.verTable[verInfo.res_ver] = {
            resUrl = verInfo.res_url,
            Status = self:NewServerResouceStateToOld(verInfo.state)
          }
        end
        tmpRet.vecList = deep_copy_table(value.res_ver_list)
        retTable[tmpRet.sId] = tmpRet
      end
    end
    callBack(retTable)
  end
  
  ns_http.func.rpc_string(endUrl, response, nil, nil, true)
end

function UGCResourceServer:NewServerResouceStateToOld(state)
  if state == 1 then
    return 0
  elseif state == 2 then
    return 91
  elseif state == 3 or state == 4 then
    return 93
  end
  return 0
end
