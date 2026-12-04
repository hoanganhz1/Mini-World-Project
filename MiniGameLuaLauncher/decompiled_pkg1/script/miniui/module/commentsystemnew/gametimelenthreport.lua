local GameTimeLenthReport = ClassEx("GameTimeLenthReport")
local instance

function GameTimeLenthReport:GetInst()
  if instance == nil then
    instance = ClassList.GameTimeLenthReport.instance()
  end
  return instance
end

function GameTimeLenthReport:Init()
  self.ingameTime = 0
  self.owid = 0
  self.isInit = false
  self.strUrl = ClientUrl:GetUrlString("HttpDevelopStore")
end

function GameTimeLenthReport:GetGameReportLenth()
  if ns_version and ns_version.commentConfig and ns_version.commentConfig.report_time then
    return ns_version.commentConfig.report_time * 60
  end
  return 120
end

function GameTimeLenthReport:InGame()
end

function GameTimeLenthReport:ReportTime(isEnd)
  if self.isInit then
    local param = {}
    if isEnd then
      param.flag = -1
    else
      param.flag = 0
    end
    param.wid = self.owid
    local url = self:GetReportUrl("report_map_play_time", param)
    ns_http.func.rpc_string_raw_ex(url, function(retstr, userData)
      local code = -1
      local msg = ""
      if retstr then
        local result = safe_string2table(retstr)
        if result then
        end
      end
    end)
  end
end

function GameTimeLenthReport:LeaveGame()
  self:ReportTime(true)
  self.ingameTime = 0
  self.isInit = false
  if self.gameReportTimer then
    GetInst("MiniUIScheduler"):unreg(self.gameReportTimer)
    self.gameReportTimer = nil
  end
end

function GameTimeLenthReport:GetReportUrl(action, param)
  local url = self.strUrl .. "miniw/map?act=" .. action
  local ostime = os.time()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local uin = AccountManager:getUin() or get_default_uin()
  local md5 = gFunc_getmd5(ostime .. s2_ .. uin)
  local apiid_ = GetClientInfo():getApiId() or "nil"
  url = url .. tostring(s2t_) .. "&time=" .. tostring(ostime) .. "&auth=" .. md5 .. "&apiid=" .. apiid_
  local param_s = ""
  for key, value in pairs(param) do
    if type(value) == "string" then
      value = gFunc_urlEscape(value)
    end
    local ptemp = string.format("%s=%s", key, tostring(value))
    param_s = param_s .. "&" .. ptemp
  end
  url = url .. ("&uin=" .. uin) .. param_s
  return url
end
