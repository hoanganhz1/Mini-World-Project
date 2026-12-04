local LoginCfgMgr = Class("LoginCfgMgr")
_G.LoginCfgMgr = nil

function LoginCfgMgr:GetInst()
  if _G.LoginCfgMgr == nil then
    _G.LoginCfgMgr = ClassList.LoginCfgMgr.instance()
  end
  return _G.LoginCfgMgr
end

function LoginCfgMgr:Init()
  self.data = {}
  self.data.cfgDowloads = {
    {
      name = "version",
      storeData = ns_version,
      isStoreTable = true,
      func = WWW_file_version_callback
    }
  }
  self.data.curFinishNum = 0
  self.data.totoalNum = #self.data.cfgDowloads
end

function LoginCfgMgr:Reset()
  self.data.curFinishNum = 0
end

function LoginCfgMgr:Log(key, value)
  print("LoginCfgMgr " .. key, value)
end

function LoginCfgMgr:GetCurFinishNum()
  return self.data.curFinishNum
end

function LoginCfgMgr:GetTotalNum()
  return self.data.totoalNum
end

function LoginCfgMgr:CheckAllDownloaded()
  for key, value in pairs(self.data.cfgDowloads) do
    if not self:IsSingleDownloaded(value) then
      return false
    end
  end
  return true
end

function LoginCfgMgr:StartAllDownload()
  self:Log("StartAllDownload")
  self:Reset()
  local tryTime = 3
  threadpool:work(function()
    for key, value in pairs(self.data.cfgDowloads) do
      tryTime = 3
      if value.func and type(value.func) == "function" and not self:IsSingleDownloaded(value) then
        while 0 < tryTime do
          local code, ret = self:StartSingleDownload(value)
          self:Log(value.name, code)
          if code == ErrorCode.OK then
            value.func(ret)
          end
          tryTime = tryTime - 1
          if self:IsSingleDownloaded(value) then
            tryTime = 0
            self.data.curFinishNum = self.data.curFinishNum + 1
          end
        end
      end
    end
    self.data.curFinishNum = self.data.totoalNum
  end)
end

function LoginCfgMgr:StartSingleDownload(value, timeout)
  timeout = timeout or 30
  local seq = gen_gid()
  local file_name_, download_ = getLuaConfigFileInfo(value.name)
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s[value.name], function(ret)
    threadpool:delay(0.01, function()
      threadpool:notify(seq, ErrorCode.OK, ret)
    end)
  end, "cdn")
  return threadpool:wait(seq, timeout)
end

function LoginCfgMgr:IsSingleDownloaded(value)
  if value and value.storeData and value.isStoreTable then
    return next(value.storeData) ~= nil
  end
  return false
end

LoginCfgMgr:GetInst()
