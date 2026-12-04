local LoginUploadMgr = ClassEx("LoginUploadMgr")
local instance

function LoginUploadMgr:GetInst()
  if instance == nil then
    instance = ClassList.LoginUploadMgr.instance()
  end
  return instance
end

function LoginUploadMgr:Init()
  self.define = {}
  self.data = {}
  self.define.local_undone_list_max = 5
  self.define.task_try_time_max = 2
  self.define.task_get_url_max = 2
  self.define.task_upload_max = 2
  self.define.upload_dir = "data/upload"
  self.define.dir_sem = "/"
  self.data.undone_tasks_list = {}
  self.data.cur_upload_task = nil
  self.data.task_pre_params = {time = 0, uin = 0}
  self:LoadUnUploadList()
  self:CorretTaskList()
  self:SetDoingTask()
end

function LoginUploadMgr:__Debug(str)
  if str then
    if self:IsDebug() then
      ShowGameTipsWithoutFilter(tostring(str))
    end
    self:Log(tostring(str))
  end
end

function LoginUploadMgr:Log(key, ...)
  if self:IsDebug() then
    self:WarnLog(_G.FormatPrint(3, self.className .. " " .. key, ...))
  end
end

function LoginUploadMgr:WarnLog(str)
  MiniLogWarning(str)
end

function LoginUploadMgr:IsDebug()
  local is_debug = LuaInterface and LuaInterface:isdebug() or false
  return is_debug
end

function LoginUploadMgr:Debug()
  if not self:IsDebug() or LuaPanda then
  end
end

function LoginUploadMgr:IsAndroid()
  return GetClientInfo():isAndroid()
end

function LoginUploadMgr:IsPC()
  return GetClientInfo():isPC()
end

function LoginUploadMgr:GetRunPath()
  if self:IsPC() and GetClientInfo().GetApplicationRunPath then
    return GetClientInfo():GetApplicationRunPath()
  end
  return ""
end

function LoginUploadMgr:GetDoingTask()
  return self.data.cur_upload_task
end

function LoginUploadMgr:SetDoingTask(task)
  self.data.cur_upload_task = task
end

function LoginUploadMgr:CanUpLoad(task)
  local ret, zipPath = self:GetZipPath(task)
  if not ret then
    return false
  end
  return self:IsFileExist(zipPath)
end

function LoginUploadMgr:GetZipPath(task)
  if not (task and next(task)) or not task.zip_name then
    return false
  end
  local zip_name = task.zip_name
  local upload_dir = self.define.upload_dir
  local dir_sem = self.define.dir_sem
  local zip_path = upload_dir .. dir_sem .. zip_name
  return true, zip_path
end

function LoginUploadMgr:GetUnUploadTaskList()
  return g_photo_root .. "file_unupload_list.lua"
end

function LoginUploadMgr:LoadUnUploadList()
  local datas = self:ReadFile(self:GetUnUploadTaskList())
  local ret, d_datas = self:CommonDecryt(datas)
  if ret then
    self.data.undone_tasks_list = d_datas or {}
    self:Log("LoadUnUploadList", d_datas)
  end
end

function LoginUploadMgr:CorretTaskList()
  self:CheckTaskList()
  local upload_dir = self.define.upload_dir
  local dir_sem = self.define.dir_sem
  local dirRoot = self:GetWritableRootPath()
  local fileList = self:ReadDirFileList(upload_dir, dirRoot)
  for k, v in pairs(fileList) do
    local vPath = upload_dir .. dir_sem .. v.name
    if v.isdir then
      self:DeleteDir(vPath)
    else
      local bFind = false
      for index, value in pairs(self.data.undone_tasks_list) do
        local ret, zipPath = self:GetZipPath(value)
        if ret and vPath == zipPath then
          bFind = true
          break
        end
      end
      if not bFind then
        self:Log("CorretTaskList del file vPath", vPath)
        self:DeleteFile(vPath)
      end
    end
  end
end

function LoginUploadMgr:CheckTaskList()
  if not self.data.undone_tasks_list then
    self.data.undone_tasks_list = {}
  end
end

function LoginUploadMgr:SaveUnUploadList()
  self:CheckTaskList()
  local ret, d_datas = self:CommonEncryt(self.data.undone_tasks_list)
  if ret then
    self:WriteFile(self:GetUnUploadTaskList(), d_datas)
  end
end

function LoginUploadMgr:GetUploadAddress()
  if self:Online() then
    return ClientUrl:GetUrlString("HttpPlayerArchive", "")
  else
    return ClientUrl:GetUrlString("HttpPlayerArchive", "")
  end
end

function LoginUploadMgr:CheckUploadTask(datas)
  return datas and next(datas) and datas.date and datas.rand and datas.key
end

function LoginUploadMgr:CheckUpSrcFileExist(datas)
  if datas and datas.file_src_path then
    local root = datas.file_real_path
    root = root or self:GetWritableRootPath()
    local file_src_path = datas.file_src_path
    return self:IsFileExist(root .. file_src_path)
  end
  return false
end

function LoginUploadMgr:ParseTask(datas, params)
  self:Debug()
  datas = datas or {}
  params = params or {}
  local file_format = params.file_format or ""
  local file_suffix = params.file_suffix or ""
  local file_src_path = params.file_src_path or ""
  local date = datas.date
  local rand = datas.rand
  local target_uin = datas.uin
  local upload_dir = self.define.upload_dir
  local dir_sem = self.define.dir_sem
  local task = {}
  task.file_src_path = file_src_path
  task.file_name = string.format(file_format, tostring(target_uin), tostring(rand))
  local pos = string.find(task.file_name, file_suffix)
  if pos then
    local file_prefix = string.sub(task.file_name, 1, pos - 1)
    task.file_dir = upload_dir .. dir_sem .. file_prefix .. "/"
    task.zip_name = file_prefix .. ".zip"
  else
    task.file_dir = upload_dir .. dir_sem .. task.file_name
    task.zip_name = task.file_name .. ".zip"
  end
  task.upload_time = 0
  task.date = date
  task.password = datas.key
  task.target_uin = target_uin
  task.create_time = getServerNow()
  task.file_real_path = params.file_real_path
  return task
end

function LoginUploadMgr:StartUploadFile(datas, params)
  self:Debug()
  local pre_params = self.data.task_pre_params
  if CommonUtil:getSystemTick() - pre_params.time <= 10 and pre_params.uin == AccountManager:getUin() then
    self:__Debug("StartUploadFile time close error")
    return
  end
  if not self:CheckUploadTask(datas) then
    self:__Debug("StartUploadFile datas error")
    return
  end
  if not params or not next(params) then
    self:__Debug("StartUploadFile params error")
    return
  end
  if not self:CheckUpSrcFileExist(params) then
    self:__Debug("StartUploadFile file not exist")
    return
  end
  local task = self:ParseTask(datas, params)
  pre_params.time = CommonUtil:getSystemTick()
  pre_params.uin = task.target_uin
  threadpool:work(function()
    self:Debug()
    
    local function get_url_cb(ret)
      if ret then
        self:AddTasks(task)
        self:SaveUnUploadList()
      end
      if not self:GetDoingTask() then
        self:StartUploadTask()
      end
    end
    
    local max_time = self.define.task_try_time_max
    self:AsyncReq({cur_time = 0, max_time = max_time}, function(cb)
      self:GetUploadUrl(task, cb)
    end, get_url_cb)
  end)
end

function LoginUploadMgr:GetSameTask(task)
  local index
  if not task or not next(task) then
    return index
  end
  self:CheckTaskList()
  for k, v in pairs(self.data.undone_tasks_list) do
    if v.target_uin == task.target_uin and v.rand == task.rand then
      index = k
      break
    end
  end
  return index
end

function LoginUploadMgr:AddTasks(task)
  self:CheckTaskList()
  if task and next(task) then
    local tasks_len = #self.data.undone_tasks_list
    if tasks_len < self.define.local_undone_list_max then
      if task.upload_time < self.define.task_upload_max then
        local idx = self:GetSameTask(task)
        if idx then
          self.data.undone_tasks_list[idx] = task
        else
          self.data.undone_tasks_list[tasks_len + 1] = task
        end
      else
        self:__Debug("AddTasks tasks upload_max:" .. tostring(task.upload_time))
      end
    else
      self:__Debug("AddTasks tasks full:" .. tostring(tasks_len))
    end
  end
end

function LoginUploadMgr:RemoveTask()
  self:CheckTaskList()
  local task = self.data.undone_tasks_list[1]
  if not task then
    self:__Debug("RemoveTask tasks empty")
    return nil
  else
    table.remove(self.data.undone_tasks_list, 1)
    self:__Debug("RemoveTask taskId success " .. tostring(task.file_name))
    return task
  end
end

function LoginUploadMgr:StartUploadTask()
  self:RunnInThread(function()
    self:Debug()
    if not self:GetDoingTask() then
      self:CheckTaskList()
      local task = self.data.undone_tasks_list[1]
      self:Log("StartUploadTask", task)
      if task then
        local file_dir = task.file_dir
        self:SetDoingTask(task)
        
        local function upload_cb(code, resp)
          self:RemoveTask()
          self:SetDoingTask()
          if code == 200 or code == 403 then
            self:DeleteDir(file_dir)
            local _, zipPath = self:GetZipPath(task)
            self:DeleteFile(zipPath)
          else
            task.upload_time = task.upload_time + 1
            self:AddTasks(task)
          end
          self:SaveUnUploadList()
          self:StartUploadTask()
        end
        
        local max_time = self.define.task_try_time_max
        self:AsyncReq({cur_time = 0, max_time = max_time}, function(cb)
          self:UploadBackFile(cb)
        end, upload_cb)
      end
    else
      self:__Debug("StartUploadTask task doingTask " .. tostring(self.data.cur_upload_task.file_name))
    end
  end)
end

function LoginUploadMgr:GetUploadUrl(task, cb)
  local url = self:GetUploadAddress()
  local s2_, _, pure_s2t_ = get_login_sign()
  local uin = task.target_uin
  url = url .. "api/csp/v1/get_hw_temp_put_url?"
  url = url .. "s2t=" .. tostring(pure_s2t_) .. "&"
  url = url .. "uin=" .. tostring(task.target_uin) .. "&"
  local time = getServerNow()
  local auth = gFunc_getmd5(time .. tostring(s2_) .. tostring(uin))
  url = url .. "auth=" .. auth .. "&"
  url = url .. "time=" .. time
  
  local function callback_(ret)
    local ret, datas = pcall(JSON.decode, JSON, ret)
    self:Log("GetUploadUrl ret", ret, datas)
    if ret and datas and datas.error_code == 0 then
      task.up_url = datas.url
      task.expire_at = datas.expire_at
      local headers = datas.actual_signed_request_headers
      task.header = ""
      if headers and type(headers) == "table" then
        local sem = ";"
        for k, v in pairs(headers) do
          local head = ""
          if type(v) == "table" and 0 < #v then
            head = tostring(k) .. ": " .. tostring(v[1])
          else
            head = tostring(k) .. ": " .. tostring(v)
          end
          task.header = task.header .. head .. sem
        end
        if task.header ~= "" then
          task.header = string.sub(task.header, 1, #task.header - 1)
        end
      end
      cb(true)
    else
      cb(false)
    end
  end
  
  local header = "Content-Type: application/json"
  local body = {
    project_id = "100001",
    object_key = "app_report/" .. tostring(task.date) .. "/" .. tostring(task.zip_name),
    bucket_name = "miniw-cloud-pod-log-obs-sh1"
  }
  self:Log("GetUploadUrl header", header, body)
  ns_http.func.rpc_do_http_post(url, callback_, nil, JSON:encode(body), header, true, 20)
end

function LoginUploadMgr:UploadBackFile(cb)
  local task = self:GetDoingTask()
  local up_url = task.up_url
  local header = task.header
  local password = task.password
  local _, zipPath = self:GetZipPath(task)
  local root = task.file_real_path
  root = root or self:GetWritableRootPath()
  local bCanload = self:CanUpLoad(task)
  local file_src_path = task.file_src_path
  self:Log("UploadBackFile task", task, bCanload)
  ns_http.func.upload_file_with_methon(up_url, zipPath, "PUT", function(nHttpCode, nProgress)
    self:Log("UploadBackFile onProgress", nHttpCode, nProgress)
  end, function(bSuccess, nHttpCode, sResponseString)
    self:Log("UploadBackFile onEnd", bSuccess, nHttpCode, sResponseString)
    if cb then
      cb(bSuccess and 200 or nHttpCode, sResponseString)
    end
  end, 0, false, nil, header, nil, bCanload and "" or root .. file_src_path, password)
end

function LoginUploadMgr:Online()
  local game_env = get_game_env()
  if game_env == 10 then
    return true
  end
  return false
end

function LoginUploadMgr:IsDirExist(dirPath)
  if not dirPath then
    return false
  end
  return gFunc_isStdioDirExist(dirPath)
end

function LoginUploadMgr:MakeDirExist(dirPath)
  if not dirPath then
    return false
  end
  gFunc_makeStdioDir(dirPath)
  return true
end

function LoginUploadMgr:IsFileExist(filePath)
  if not filePath then
    return false
  end
  return gFunc_isFileExist(filePath)
end

function LoginUploadMgr:DeleteFile(filePath)
  if not filePath then
    return false
  end
  if not self:IsFileExist(filePath) then
    return false
  end
  gFunc_deleteStdioFile(filePath)
  return true
end

function LoginUploadMgr:GetDataRootDir()
  return "data/"
end

function LoginUploadMgr:ReadFile(filePath)
  if not filePath or not self:IsFileExist(filePath) then
    return ""
  end
  return gFunc_readTxtFile(filePath)
end

function LoginUploadMgr:RawReadFile(filePath, mode)
  local ss = ""
  if not filePath or not self:IsFullPathFileExist(filePath) then
    return ss
  end
  mode = mode or "r"
  local f = io.open(filePath, mode)
  if f then
    ss = f:read("*a")
    f:close()
  end
  return ss
end

function LoginUploadMgr:WriteFile(filePath, content)
  if not filePath then
    return false
  end
  return gFunc_writeTxtFile(filePath, content)
end

function LoginUploadMgr:RawWriteFile(filePath, content, mode)
  if not filePath then
    return false
  end
  mode = mode or "w"
  local f = io.open(filePath, mode)
  if f then
    f:write(content)
    f:close()
  else
    return false
  end
  return true
end

function LoginUploadMgr:ReameFile(filePath, newFilePath)
  if not (filePath and newFilePath) or newFilePath == "" or filePath == newFilePath or not self:IsFileExist(filePath) then
    return false
  end
  gFunc_renameStdioPath(filePath, newFilePath)
  return true
end

function LoginUploadMgr:GetFileMd5(filePath, sec)
  if not filePath then
    return ""
  end
  return gFunc_getSmallFileMd5(filePath, sec)
end

function LoginUploadMgr:GetMsgPack()
  self.data.msgpack = client_M and client_M.msgpack
  if not self.data.msgpack then
    self.data.msgpack = loadwwwcache("MessagePack")
  end
  return self.data.msgpack
end

function LoginUploadMgr:CommonEncryt(datas)
  local bSuccess = false
  if not datas then
    return bSuccess, datas
  end
  local pkgdata = self:GetMsgPack().pack(datas)
  local b64string = xxtea.encrypt(pkgdata, string.len(pkgdata), "b64")
  if b64string then
    local md5 = g_recharge_md5_related.md5sum(b64string, #b64string) or ""
    bSuccess = true
    return bSuccess, md5 .. b64string
  end
  return bSuccess, datas
end

function LoginUploadMgr:CommonDecryt(datas)
  local bSuccess = false
  if not datas or type(datas) ~= "string" or #datas < 33 then
    return bSuccess, datas
  end
  local md5 = string.sub(datas, 1, 32)
  local b64 = string.sub(datas, 33)
  if 0 < #b64 and md5 == g_recharge_md5_related.md5sum(b64, #b64) then
    local pkgdata = xxtea.decrypt(b64, string.len(b64), "b64")
    if pkgdata then
      local data = self:GetMsgPack().unpack(pkgdata)
      bSuccess = true
      return bSuccess, data
    end
  end
  return bSuccess, datas
end

function LoginUploadMgr:GetCurVersionInt()
  return GetClientInfo():GetClientVersion()
end

function LoginUploadMgr:GetWritableRootPath()
  return LuaInterface:getStdioRoot()
end

function LoginUploadMgr:ReadDirFileList(dirPath, root)
  local fileList = {}
  if not dirPath then
    return fileList
  end
  root = root or self:GetWritableRootPath()
  if self:IsFullPathDirExist(root .. dirPath) then
    local size = gFunc_directoryParseCreate(dirPath, root)
    for i = 1, size do
      local ok, dirChild, isdir = gFunc_directoryParseGetResult(i - 1, "", true)
      if ok then
        table.insert(fileList, {name = dirChild, isdir = isdir})
      end
    end
  end
  return fileList
end

function LoginUploadMgr:IsFullPathDirExist(dirPath)
  if not dirPath then
    return false
  end
  return gFunc_allpath_isDirExist(dirPath)
end

function LoginUploadMgr:DeleteDir(dirPath)
  if not dirPath then
    return false
  end
  if not self:IsDirExist(dirPath) then
    return false
  end
  return gFunc_deleteStdioDir(dirPath)
end

function LoginUploadMgr:IsFullPathFileExist(filePath)
  if not filePath then
    return false
  end
  return gFunc_allpath_isFileExist(filePath)
end

function LoginUploadMgr:GetFullFileModifyTime(filePath)
  if not filePath or not self:IsFullPathFileExist(filePath) then
    return 0
  end
  local str_time = ReportMgr:getFileModifiedTime(filePath)
  return self:ConvertTimeStamp(str_time)
end

function LoginUploadMgr:SetCache(k, v)
  setkv(k, v, "login_cache", 101)
end

function LoginUploadMgr:GetCache(k)
  return getkv(k, "login_cache", 101)
end

function LoginUploadMgr:ProtectExcute(func, ...)
  if not func or type(func) ~= "function" then
    self:GetUploadMgr()("ProtectExcute func is invalid")
    return false, "func is invalid"
  end
  local result = {
    pcall(func, ...)
  }
  local ok = result[1]
  self:Log("ProtectExcute ok", ok)
  if not ok then
    self:Log("ProtectExcute result", result)
    local errMsg = tostring(result[2] or "none")
    self:Log("ProtectExcute errMsg", errMsg)
    if self:IsDebug() then
      ShowGameTipsWithoutFilter("ProtectExcute:" .. errMsg)
    end
  end
  return unpack(result)
end

function LoginUploadMgr:GetRootByDirType(typee)
  local dir_root
  if GetClientInfo():isAndroid() then
    local package_name = SdkManager:getPackageName()
    dir_root = {
      STORAGE_A = string.format("/data/user/0/%s/", package_name),
      STORAGE_B = string.format("/storage/emulated/0/Android/data/%s/files/miniplay/", package_name),
      STORAGE_C = string.format("/storage/emulated/0/miniplay/%s/", package_name)
    }
  else
    dir_root = {
      STORAGE_B = LuaInterface:getStdioRoot()
    }
  end
  return dir_root[typee]
end

function LoginUploadMgr:RunnInThread(func)
  if not func or type(func) ~= "function" then
    return
  end
  if threadpool.running then
    func()
  else
    threadpool:work(function()
      func()
    end)
  end
end

function LoginUploadMgr:AsyncReq(limitTb, invokFunc, cb)
  self:Debug()
  self:Log("AsyncReq limitTb", limitTb)
  if not limitTb or not invokFunc then
    cb(false, {})
    return
  end
  if limitTb.cur_time >= limitTb.max_time then
    cb(false, {})
    return
  end
  limitTb.cur_time = limitTb.cur_time + 1
  
  local function t_cb(ret, datas)
    if not ret then
      self:AsyncReq(limitTb, invokFunc, cb)
    else
      limitTb.cur_time = 0
      cb(ret, datas)
    end
  end
  
  invokFunc(t_cb)
end
