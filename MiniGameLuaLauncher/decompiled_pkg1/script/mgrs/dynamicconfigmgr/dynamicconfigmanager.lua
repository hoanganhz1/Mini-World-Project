local DynamicConfigManager = Class("DynamicConfigManager")

function DynamicConfigManager:GetInst()
  if not _G.DynamicConfigManager then
    _G.DynamicConfigManager = ClassList.DynamicConfigManager.instance()
  end
  return _G.DynamicConfigManager
end

local remoteConfigProjectName = "mini_client"
local remoteConfigFileRoot = "data/http/dynamic_configs"
local remoteConfigUpdateCdTime = 300
local preDynamicUpdateEvent = "EVENT_DYNAMIC_CONFIG_UPDATE_"
local cacheConfigKey = "dynamic_configs"
local cacheConfigPrefix = "dynamic_configs_" .. get_game_env()
local cacheConfigUin = 1000
local getConfigRetryTimes = 3
local downloadFileRetryTimes = 3
DynamicConfigManager.EDYNAMICCONFIGTYPE = require("mgrs.DynamicConfigMgr.ConfigType")

function DynamicConfigManager:Init()
  self:printMsg("Init")
  self.retryTimes = 0
  self.remoteConfigsData = {}
  self.isFirstPullRemoteConfig = true
  self.downloadingConfig = {}
  self:createConfigDir()
  self:startCheckScheduler()
end

function DynamicConfigManager:printMsg(...)
  do return end
  MiniLog("DynamicConfigManager:", ...)
end

function DynamicConfigManager:createConfigDir()
  if not gFunc_isStdioDirExist(remoteConfigFileRoot) then
    gFunc_makeStdioDir(remoteConfigFileRoot)
  else
    local fullpatch = gFunc_getStdioFilepath(remoteConfigFileRoot)
    self:printMsg("createConfigDir fullpatch: ", fullpatch)
  end
end

function DynamicConfigManager:getRemoteConfigs()
  self.retryTimes = self.retryTimes + 1
  local serverUrl = UrlPath:GetAddress(UrlPathConf.DynamicConfigManagermentInterf) .. "?project=" .. remoteConfigProjectName
  local key = IModuleConf:getString("", "CommonCompetitionActivity.ConvertKey")
  local token = getUrlSafeInfoWithSortMd5(serverUrl, key)
  serverUrl = serverUrl .. "&token=" .. token
  ns_http.func.rpc_string_raw(serverUrl, function(ret)
    self:responseRemoteConfigs(ret)
  end, nil, nil, false)
end

function DynamicConfigManager:responseRemoteConfigs(ret)
  self:printMsg("responseRemoteConfigs: ", ret)
  local ok, ret_msg = pcall(JSON.decode, JSON, ret)
  if ok and ret_msg and ret_msg.code == 0 then
    if self.isFirstPullRemoteConfig then
      self.isFirstPullRemoteConfig = false
      self:startCheckScheduler()
    end
    self.remoteConfigsData = ret_msg.data
    setkv(cacheConfigKey, self.remoteConfigsData, cacheConfigPrefix, cacheConfigUin)
    self:batchDownloadConfigFile()
  elseif self.retryTimes < getConfigRetryTimes then
    self:getRemoteConfigs()
  else
    if self.isFirstPullRemoteConfig then
      self.isFirstPullRemoteConfig = false
    end
    self.remoteConfigsData = getkv(cacheConfigKey, cacheConfigPrefix, cacheConfigUin) or self.remoteConfigsData
    self:batchDownloadConfigFile()
  end
end

function DynamicConfigManager:batchDownloadConfigFile()
  self:printMsg("batchDownloadConfigFile enter")
  if not self.remoteConfigsData or next(self.remoteConfigsData) == nil then
    self:printMsg("batchDownloadConfigFile self.remoteConfigsData is empty.")
    return
  end
  for key, _ in pairs(self.EDYNAMICCONFIGTYPE) do
    self:updateFile(key)
  end
end

function DynamicConfigManager:getDownloadPath(key)
  local configItem = self.remoteConfigsData[key]
  if not configItem then
    return nil
  end
  local configFileName = configItem.url:gsub(".*%/", "")
  return string.format("%s/%s", remoteConfigFileRoot, configFileName)
end

function DynamicConfigManager:updateFile(key)
  self:printMsg(" updatefile begin ", key)
  local configItem = self.remoteConfigsData[key]
  if not configItem then
    self:printMsg("there is no remote config:", key)
    return
  end
  if not self:isFirstLoadingUpdateConfig(key) then
    return
  end
  local configFilePath = self:getDownloadPath(key)
  if gFunc_isStdioFileExist(configFilePath) then
    local localFileMd5 = gFunc_getSmallFileMd5(configFilePath)
    if localFileMd5 ~= configItem.md5 then
      gFunc_deleteStdioFile(configFilePath)
    else
      self:printMsg("config file is updated.", key, configFilePath)
      return
    end
  end
  if self.downloadingConfig[key] then
    if self.downloadingConfig[key].try_times >= downloadFileRetryTimes then
      self:printMsg("download retry times:", key, self.downloadingConfig[key].try_times)
      self.downloadingConfig[key] = nil
      return
    end
    self.downloadingConfig[key].try_times = self.downloadingConfig[key].try_times + 1
  else
    self.downloadingConfig[key] = {try_times = 1}
  end
  
  local function downloadFinish(userdata)
    self:downloadResponse(userdata)
  end
  
  self:printMsg("begin download file:", configFilePath)
  ns_http.func.downloadFile(configItem.url, configFilePath, configItem.md5, downloadFinish, {filepath = configFilePath, key = key})
end

function DynamicConfigManager:downloadResponse(userdata)
  self:printMsg("downloadFinish userdata:", userdata)
  local eventKey = string.format("%s%s", preDynamicUpdateEvent, userdata.key)
  local configFilePath = userdata.filepath
  if gFunc_isStdioFileExist(configFilePath) then
    local configItem = self.remoteConfigsData[userdata.key]
    local localFileMd5 = gFunc_getSmallFileMd5(configFilePath)
    if localFileMd5 ~= configItem.md5 then
      gFunc_deleteStdioFile(configFilePath)
      self:updateFile(userdata.key)
      return
    end
  else
    self:updateFile(userdata.key)
    return
  end
  self.downloadingConfig[userdata.key] = nil
  SandboxLua.eventDispatcher:Emit(nil, eventKey, MNSandbox.SandboxContext():SetData_Bool("isNewest", true):SetData_String("path", configFilePath))
end

function DynamicConfigManager:startCheckScheduler()
  if not self.configUpdateHandler or self.configUpdateHandler <= 0 then
    self.configUpdateHandler = threadpool:timer(2592000, remoteConfigUpdateCdTime, function()
      self:printMsg("excute getRemoteConfigs ", os.time())
      self:getRemoteConfigs()
    end, nil)
  end
end

function DynamicConfigManager:stopCheckScheduler()
  if self.configUpdateHandler > 0 then
    threadpool:kick(self.configUpdateHandler)
    self.configUpdateHandler = 0
  end
end

function DynamicConfigManager:getPath(key)
  if not self.EDYNAMICCONFIGTYPE[key] then
    self:printMsg("there is no config for " .. key)
    return nil
  end
  if self.remoteConfigsData and next(self.remoteConfigsData) ~= nil then
    local configItem = self.remoteConfigsData[key]
    if configItem then
      local configFileName = configItem.url:gsub(".*%/", "")
      local configFilePath = string.format("%s/%s", remoteConfigFileRoot, configFileName)
      if gFunc_isStdioFileExist(configFilePath) then
        return configFilePath
      end
    end
  end
  if not self.EDYNAMICCONFIGTYPE[key].default_path then
    return ""
  end
  return self.EDYNAMICCONFIGTYPE[key].default_path
end

function DynamicConfigManager:isFirstCheckFinish()
  if self.isFirstPullRemoteConfig or next(self.downloadingConfig) then
    return false
  end
  return true
end

function DynamicConfigManager:isFirstLoadingUpdateConfig(key)
  if not isLoadFinish then
    if self.EDYNAMICCONFIGTYPE[key] and self.EDYNAMICCONFIGTYPE[key].loading_finish == false then
      return false
    else
      return true
    end
  else
    return self.EDYNAMICCONFIGTYPE[key]
  end
end

DynamicConfigManager:GetInst()
