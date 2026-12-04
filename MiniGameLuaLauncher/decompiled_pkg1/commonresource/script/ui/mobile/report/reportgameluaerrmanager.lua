local ReportGameLuaErrManager = Class("ReportGameLuaErrManager")
local instance

function ReportGameLuaErrManager:GetInst()
  if instance == nil then
    instance = ClassList.ReportGameLuaErrManager.instance()
  end
  return instance
end

local function GetCurTime()
  return getServerNow and getServerNow() or os.time()
end

function ReportGameLuaErrManager:Init()
  self.err_list = {}
  self.CONST_REPORT_INTERVAL = 2
  self.CONST_MAX_REPORT_ONCE = 10
  self.last_tick = 0
  self.bSwitchCanReport = nil
end

function ReportGameLuaErrManager:IsReleaseVer()
  if get_game_env() == 0 or get_game_env() == 10 then
    return true
  end
end

function ReportGameLuaErrManager:TryCatchErrAndReport(callfunc)
  if not callfunc then
    return
  end
  local ok, err = xpcall(callfunc, debug.traceback)
  if not ok and err then
    self:AddErrToCache(err)
    if LuaInterface and not self:IsReleaseVer() then
      LuaInterface:log("MessageBoxError:" .. err)
    else
      print("lua_pcall error", err)
    end
  end
end

function ReportGameLuaErrManager:GetReportInterval()
  return self.CONST_REPORT_INTERVAL
end

function ReportGameLuaErrManager:CheckCanUinReport()
  if not (ns_version and ns_version.lua_error_report_cfg) or not ns_version.lua_error_report_cfg.tailNums then
    return false
  end
  local strUin = AccountManager and AccountManager:getUin() .. ""
  local uinTail = string.sub(strUin, -1)
  local ret = string.find(ns_version.lua_error_report_cfg.tailNums, uinTail)
  return ret
end

function ReportGameLuaErrManager:CheckCanReport()
  if self.bSwitchCanReport == nil and ns_version and ns_version.lua_error_report_cfg then
    self.CONST_REPORT_INTERVAL = ns_version.lua_error_report_cfg.report_interval or self.CONST_REPORT_INTERVAL
    self.CONST_MAX_REPORT_ONCE = ns_version.lua_error_report_cfg.report_max_onece or self.CONST_MAX_REPORT_ONCE
    self.bSwitchCanReport = check_apiid_ver_conditions(ns_version.lua_error_report_cfg)
  end
  if not next(self.err_list) then
    return false
  end
  if GetCurTime() - self.last_tick <= self:GetReportInterval() then
    return false
  end
  return self.bSwitchCanReport and self:CheckCanUinReport()
end

function ReportGameLuaErrManager:AddErrToCache(strErr)
  if not self.err_list[strErr] then
    self.err_list[strErr] = 0
  end
  self.err_list[strErr] = self.err_list[strErr] + 1
end

function ReportGameLuaErrManager:ReportFromQueue(reportCount)
  local index = 0
  reportCount = reportCount or 0
  local report_list = {}
  for strErr, count in pairs(self.err_list) do
    if index <= reportCount then
      self:StartReport(strErr, count)
      report_list[#report_list + 1] = strErr
    end
  end
  for i = 1, #report_list do
    local key = report_list[i]
    self.err_list[key] = nil
  end
end

function ReportGameLuaErrManager:StartReport(strErr, count)
  local params = {standby1 = strErr, standby2 = count}
  standReportEvent("9201", "LUA_ERROR", "-", "lua_error", params)
end

function ReportGameLuaErrManager:TickCallFunc()
  if self:CheckCanReport() then
    self:ReportFromQueue(self.CONST_MAX_REPORT_ONCE)
    self.last_tick = GetCurTime()
  end
end
