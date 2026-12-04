local WeekendPackagev2DataManager = Class("WeekendPackagev2DataManager")
local instance

function WeekendPackagev2DataManager:GetInst()
  if instance == nil then
    instance = ClassList.WeekendPackagev2DataManager.instance()
  end
  return instance
end

function WeekendPackagev2DataManager:Init()
  self.config = nil
end

function WeekendPackagev2DataManager:Reset()
  self:Init()
end

function WeekendPackagev2DataManager:OnDataCallback(data)
  self.prevData = self.data or {}
  self.data = data
end

function WeekendPackagev2DataManager:GetData()
  return self.data
end

function WeekendPackagev2DataManager:GetPrevData()
  return self.prevData
end

function WeekendPackagev2DataManager:CanShow()
  DebugWeekendGiftPrint(" ns_ma.weekend_packagev2 ", ns_ma.weekend_packagev2)
  if ns_ma.weekend_packagev2 == nil then
    if get_game_env() == 11 then
      ShowGameTipsWithoutFilter("weekend_packagev2 \233\133\141\231\189\174\228\184\186\231\169\186")
    end
    return
  end
  local checkParam = {
    version_min = ns_ma.weekend_packagev2.min_version,
    start_time = ns_ma.weekend_packagev2.start_time,
    end_time = ns_ma.weekend_packagev2.end_time,
    apiids_no = ns_ma.weekend_packagev2.apiids_no
  }
  if not check_apiid_ver_conditions(checkParam) then
    return false
  end
  return true
end

function WeekendPackagev2DataManager:GetServerTime()
  print("Time_limited WeekendPackagev2DataManager:GetServerTime")
  local now = getServerTime()
  local ServerNow = getServerNow()
  local country = get_game_country()
  print("Time_limited game country =", country)
  if activity_Time_limited_gift_zone then
    country = activity_Time_limited_gift_zone
  end
  print("Time_limited game country B =", country)
  local zoneTime = os.time(os.date("!*t", getServerNow())) + GameZoneCsv:getTimeZone(country) * 60
  print("Time_limited now", now)
  print("Time_limited ServerNow", ServerNow)
  print("Time_limited zoneTime", zoneTime)
  print("Time_limited timeZone = ", self:GetTimeZone())
  now = zoneTime
  if activity_Time_limited_gift_time then
    now = activity_Time_limited_gift_time
    if activity_Time_limited_gift_zone then
      now = os.time(os.date("!*t", activity_Time_limited_gift_time)) + activity_Time_limited_gift_zone * 60
    else
      now = os.time(os.date("!*t", activity_Time_limited_gift_time)) + GameZoneCsv:getTimeZone(country) * 60
    end
  end
  if ns_ma.weekend_packagev2.test_offset_time then
    local _, _, year, month, day, hour, min, sec = string.find(ns_ma.weekend_packagev2.test_offset_time, "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)")
    if year then
      now = os.time({
        year = tonumber(year),
        month = tonumber(month),
        day = tonumber(day),
        hour = tonumber(hour),
        min = tonumber(min),
        sec = tonumber(sec)
      })
    end
  end
  return now
end

function WeekendPackagev2DataManager:InOpenGiftTime()
  local now = self:GetServerTime()
  local today = tonumber(os.date("%w", now))
  if self:OpenGiftDayUseCfg() then
    for index, openDay in ipairs(ns_ma.weekend_packagev2.duration) do
      if today == openDay then
        return true
      end
    end
  elseif today == 5 or today == 6 or today == 0 then
    return true
  end
  return false
end

function WeekendPackagev2DataManager:GetCountDownTime()
  local serverTime = self:GetServerTime()
  local today = os.date("%w", serverTime)
  today = tonumber(today)
  local y = os.date("%Y", serverTime)
  local m = os.date("%m", serverTime)
  local d = os.date("%d", serverTime)
  local time = os.time({
    year = y,
    month = m,
    day = d,
    hour = 0,
    minute = 0,
    second = 0
  })
  local diff = 0
  if self:OpenGiftDayUseCfg() then
    local openTime = self:GetNextGiftOpenTime()
    diff = openTime - serverTime
  elseif 1 <= today and today <= 4 then
    local friday = time + 86400 * (5 - today)
    diff = friday - serverTime
  end
  local day = diff / 86400
  local hour = diff % 86400 / 3600
  local min = diff % 3600 / 60
  local sec = diff % 86400 % 60
  local str = string.format(GetS(1000246), day, hour, min)
  return str
end

function WeekendPackagev2DataManager:GetNextDay(day)
  if day == 0 then
    day = 7
  end
  local today = os.date("%w")
  today = tonumber(today)
  local y = os.date("%Y")
  local m = os.date("%m")
  local d = os.date("%d")
  local time = os.time({
    year = y,
    month = m,
    day = d,
    hour = 0,
    minute = 0,
    second = 0
  })
  local nextTime = time + 86400 * (day - today)
  return nextTime
end

function WeekendPackagev2DataManager:WeekendGiftReqGiftStatusV2(callback)
  ShowLoadLoopFrame2(true, "WeekendGiftReqGiftStatusV2")
  local url = GetInst("WeekendGiftService"):getRequireUrl("weekend_gift_status_v2")
  DebugWeekendGiftPrint("WeekendGiftService getRequireUrl weekend_gift_status_v2", url)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    ShowLoadLoopFrame2(false, "WeekendGiftReqGiftStatusV2")
    DebugWeekendGiftPrint(" weekend_gift_status_v2 ", retstr)
    if not retstr or type(retstr) ~= "string" or retstr == "" then
      ShowGameTips(GetS(t_ErrorCodeToString[ErrorCode.FAILED]), 3)
      return
    end
    local ret = safe_string2table(retstr)
    if not ret or type(ret) ~= "table" then
      ShowGameTips(GetS(t_ErrorCodeToString[ErrorCode.FAILED]), 3)
      return
    end
    if ret.ret == 0 then
      self:OnDataCallback(ret.msg)
    end
    if callback then
      callback(ret, ret.ret == 0)
    end
  end, nil, nil, true)
end

function WeekendGiftReqGiftSetOptionV2(push, calendar, callback)
  MiniLog("WeekendGiftReqGiftSetOptionV2", push, calendar)
  ShowLoadLoopFrame2(true, "WeekendGiftReqGiftSetOptionV2")
  local url = GetInst("WeekendGiftService"):getRequireUrl("weekend_gift_subscribe_v2", {push = push, calendar = calendar})
  DebugWeekendGiftPrint("WeekendGiftService getRequireUrl weekend_gift_subscribe_v2", url)
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    ShowLoadLoopFrame2(false, "WeekendGiftReqGiftSetOptionV2")
    DebugWeekendGiftPrint(" weekend_gift_subscribe_v2 ", retstr)
    local ret = safe_string2table(retstr)
    if callback then
      callback(ret)
    end
  end, nil, nil, true)
end

function WeekendGiftGiftRotateV2(callback)
  ShowLoadLoopFrame2(true, "WeekendGiftReqGiftSetOptionV2")
  local url = GetInst("WeekendGiftService"):getRequireUrl("weekend_gift_rotate_v2")
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    ShowLoadLoopFrame2(false, "WeekendGiftReqGiftSetOptionV2")
    local ret = safe_string2table(retstr)
    if ret.ret == 0 then
      local data = GetInst("WeekendPackagev2DataManager"):GetData()
      data.rotate_level = ret.msg.status.rotate_level
    else
      DebugWeekendGiftPrint("weekend_gift_rotate_v2 errr: ", ret.ret, ret.msg)
    end
    if callback then
      callback(ret)
    end
  end, nil, nil, true)
end

function WeekendPackagev2DataManager:GetTimeZone()
  if self.timeZone then
    return self.timeZone
  end
  local timeZone = tonumber(GameZoneCsv:getTimeZone(gFunc_getCountry()))
  self.timeZone = timeZone
  return timeZone
end

function WeekendPackagev2DataManager:OpenGiftDayUseCfg()
  if self.isOpenGiftDayUseCfg ~= nil then
    return self.isOpenGiftDayUseCfg
  end
  if ns_ma.weekend_packagev2.duration and type(ns_ma.weekend_packagev2.duration) == "table" and next(ns_ma.weekend_packagev2.duration) then
    for index, day in ipairs(ns_ma.weekend_packagev2.duration) do
      if 1 <= day and day <= 7 then
        self.isOpenGiftDayUseCfg = true
        return true
      end
    end
  end
  self.isOpenGiftDayUseCfg = false
  return false
end

function WeekendPackagev2DataManager:GetNextGiftOpenTime()
  local serverTime = self:GetServerTime()
  local today = os.date("%w", serverTime)
  today = tonumber(today)
  if self:InOpenGiftTime() then
    return os.time()
  end
  local nextDay = -1
  if ns_ma.weekend_packagev2.duration and type(ns_ma.weekend_packagev2.duration) == "table" and next(ns_ma.weekend_packagev2.duration) then
    for index, openDay in ipairs(ns_ma.weekend_packagev2.duration) do
      if openDay > today then
        nextDay = openDay
        break
      end
    end
  end
  local gapDay = 0
  if 0 < nextDay then
    gapDay = nextDay - today
  else
    for index, openDay in ipairs(ns_ma.weekend_packagev2.duration) do
      nextDay = openDay
      gapDay = nextDay + 7 - today
      break
    end
  end
  local y = os.date("%Y", serverTime)
  local m = os.date("%m", serverTime)
  local d = os.date("%d", serverTime)
  local time = os.time({
    year = y,
    month = m,
    day = d,
    hour = 0,
    minute = 0,
    second = 0
  })
  local nextTime = time + 86400 * gapDay
  local timeStr = os.date("%Y-%m-%d %H:%M:%S", nextTime)
  print(" nextTime ==", nextTime, timeStr)
  return nextTime
end

function DebugWeekendGiftPrint(text, ...)
  if get_game_env() ~= 11 then
    return
  end
  local m = ""
  local paramCount = select("#", ...)
  for i = 1, paramCount do
    local v = select(i, ...)
    if type(v) == "table" then
      local ss = table.tostring and table.tostring(v) or tostring(v)
      if 8000 < #ss then
        ss = string.sub(ss, 1, 8000)
      end
      m = m .. ss .. " "
    else
      local ss = tostring(v)
      if 8000 < #ss then
        ss = string.sub(ss, 1, 8000)
      end
      m = m .. ss .. " "
    end
  end
  print("debug_WeekendGift>> " .. text, m)
  if GetClientInfo():isAndroid() then
    g_ASLog("debug_WeekendGift>> " .. text, m)
  end
end
