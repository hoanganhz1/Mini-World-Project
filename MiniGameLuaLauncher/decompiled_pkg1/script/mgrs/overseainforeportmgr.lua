local OverseaInfoReportMgr = Class("OverseaInfoReportMgr")
local instance

function OverseaInfoReportMgr:GetInst()
  if not _G.OverseaInfoReportMgr or not instance then
    instance = ClassList.OverseaInfoReportMgr.instance()
    _G.OverseaInfoReportMgr = instance
    instance:Init()
  end
  return _G.OverseaInfoReportMgr
end

function OverseaInfoReportMgr:Init()
  self.initTime = os.time()
  self.device_collect = {}
  self.common_param = {}
  self.device_regiterinfo = {}
end

function OverseaInfoReportMgr:GetDeviceRegisterInfo()
  return self.device_regiterinfo
end

function OverseaInfoReportMgr:randomStr(len)
  local rankStr = ""
  local randNum = 0
  math.randomseed(os.time())
  for i = 1, len do
    if math.random(1, 3) == 1 then
      randNum = string.char(math.random(0, 25) + 65)
    elseif math.random(1, 3) == 2 then
      randNum = string.char(math.random(0, 25) + 97)
    else
      randNum = math.random(0, 9)
    end
    rankStr = rankStr .. randNum
  end
  return rankStr
end

function OverseaInfoReportMgr:StartScheduler()
  if GetClientInfo() and GetClientInfo():isPC() then
    local isFirstOpen = GetClientInfo():getGameData("first_open")
    if not isFirstOpen or isFirstOpen == 0 then
      GetClientInfo():setGameData("first_open", os.time())
    else
    end
    local sessionId = get_session_id()
    local deviceId = GetClientInfo():getDeviceID()
    local appVersion = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion())
    local channel = GetClientInfo():getApiId()
    local countryOS = get_game_country_os() or "nil"
    self.common_param.session_id = sessionId
    self.common_param.device_id = deviceId
    self.common_param.app_version = appVersion
    self.common_param.channel = channel
    self.common_param.country_os = countryOS
    self.device_collect.event_time = os.time()
    self.device_collect.event_timezone = GameZoneCsv:getTimeZone(string.upper(get_game_country()))
    self.device_collect.session_id = sessionId
    self.device_collect.device_id = deviceId
    self.device_collect.device_os_version = DevConfigurationInfo:GetSystemInfo()
    self.device_collect.app_version = appVersion
    self.device_collect.channel = channel
    self.device_collect.country_os = countryOS
    self.device_collect.lang_os = get_lang_os()
    self.device_collect.lang_app = get_game_lang_code()
    self.sendTimes = 0
    self.key = "8aa7c844f44dca9a0af98edc49759b01"
    self.device_collect.request_id = self:randomStr(32)
    
    function self.sendFunc()
      self.sendTimes = self.sendTimes + 1
      self.device_collect.send_seq = self.sendTimes
      local currentTime = os.time()
      self.device_collect.event_cost = currentTime - self.initTime
      if self.sendTimes == 1 then
        self.device_collect.event_create_cost = currentTime - self.initTime
      end
      local poststr = {}
      poststr.actions = {
        device_collect = self.device_collect
      }
      poststr.common_param = self.common_param
      local jsonstr = JSON:encode(poststr)
      local url = UrlPath:GetAddress(UrlPathConf.OverSeaInfoReport)
      
      local function callback(retStr, httpcode)
        if retStr then
          local ok, ret = pcall(JSON.decode, JSON, retStr)
          if ok and type(ret) == "table" and ret.code == ErrorCode.OK then
            self.device_regiterinfo = ret.data
            local str = JSON:encode(ret.data)
            gFunc_SetDeviceRegisterInfo(str)
            local serverTime = tonumber(ret.data.last_time)
            if serverTime ~= nil and 0 < serverTime then
              GetClientInfo():updateSvrTime(serverTime, false)
            end
          else
            threadpool:delay(1, self.sendFunc)
          end
        end
        if not httpcode == 200 then
          threadpool:delay(1, self.sendFunc)
        end
      end
      
      ns_http.func.rpc_sort_md5_do_post(url, callback, self.key, jsonstr, true)
    end
    
    threadpool:delay(1, self.sendFunc)
  end
end

OverseaInfoReportMgr:GetInst()
