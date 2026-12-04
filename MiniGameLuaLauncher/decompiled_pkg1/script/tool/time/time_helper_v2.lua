local math_floor = math.floor
local math_ceil = math.ceil
local math_modf = math.modf
local tonumber = tonumber
local string_match = string.match
local string_upper = string.upper

local function is_include(tab, value)
  for i, v in ipairs(tab) do
    if v == value then
      return true
    end
  end
  return false
end

TimerHelperV2 = Class("TimerHelperV2")
local this = TimerHelperV2
this.time_helper = {
  in_time_range = function(start_time, end_time, local_tz, utc_offset, country)
    if start_time == nil and end_time == nil then
      return true
    end
    start_time = this.time_helper.local_timestamp(start_time, local_tz, utc_offset, country)
    end_time = this.time_helper.local_timestamp(end_time, local_tz, utc_offset, country)
    local curr_time = this.time_helper.local_timestamp(getServerNow(), local_tz, utc_offset, country)
    return this.time_helper.in_time_range_r(start_time, end_time, curr_time)
  end,
  in_time_range_r = function(start_time, end_time, time)
    if start_time == nil and end_time == nil or time == nil then
      return true
    end
    return this.time_helper.diff_time_range_r(start_time, end_time, time) == 0
  end,
  diff_time_range = function(start_time, end_time, local_tz, utc_offset, country)
    if start_time == nil and end_time == nil then
      return 0
    end
    start_time = this.time_helper.local_timestamp(start_time, local_tz, utc_offset, country)
    end_time = this.time_helper.local_timestamp(end_time, local_tz, utc_offset, country)
    local curr_time = this.time_helper.local_timestamp(getServerNow(), local_tz, utc_offset, country)
    return this.time_helper.diff_time_range_r(start_time, end_time, curr_time)
  end,
  diff_time_range_r = function(start_time, end_time, time)
    if time == nil or start_time == nil and end_time == nil then
      return 0
    end
    if start_time ~= nil and time - start_time < 0 then
      return time - start_time
    elseif end_time ~= nil and 0 < time - end_time then
      return time - end_time
    else
      return 0
    end
  end,
  same_hour = function(time, local_tz, utc_offset, country)
    if time == nil then
      return true
    end
    time = this.time_helper.local_timestamp(time, local_tz, utc_offset, country)
    local curr_time = this.time_helper.local_timestamp(getServerNow(), local_tz, utc_offset, country)
    return this.time_helper.same_hour_r(curr_time, time)
  end,
  same_hour_r = function(time1, time2)
    if time1 == nil or time2 == nil then
      return true
    end
    local time_hour1 = os.date("%x%H", time1)
    local time_hour2 = os.date("%x%H", time2)
    return time_hour1 == time_hour2
  end,
  same_day = function(time, local_tz, utc_offset, country)
    if time == nil then
      return true
    end
    time = this.time_helper.local_timestamp(time, local_tz, utc_offset, country)
    local curr_time = this.time_helper.local_timestamp(getServerNow(), local_tz, utc_offset, country)
    return this.time_helper.same_day_r(curr_time, time)
  end,
  same_day_r = function(time1, time2)
    if time1 == nil or time2 == nil then
      return true
    end
    local time_day1 = os.date("%x", time1)
    local time_day2 = os.date("%x", time2)
    return time_day1 == time_day2
  end,
  same_week = function(time, local_tz, utc_offset, country, is_monday)
    if time == nil then
      return true
    end
    time = this.time_helper.local_timestamp(time, local_tz, utc_offset, country)
    local curr_time = this.time_helper.local_timestamp(getServerNow(), local_tz, utc_offset, country)
    return this.time_helper.same_week_r(curr_time, time, is_monday)
  end,
  same_week_r = function(time1, time2, is_monday)
    if time1 == nil or time2 == nil then
      return true
    end
    local weeks1 = this.time_helper.index_of_weeks_from_1970(time1, is_monday)
    local weeks2 = this.time_helper.index_of_weeks_from_1970(time2, is_monday)
    return weeks1 == weeks2
  end,
  same_month = function(time, local_tz, utc_offset, country)
    if time == nil then
      return true
    end
    time = this.time_helper.local_timestamp(time, local_tz, utc_offset, country)
    local curr_time = this.time_helper.local_timestamp(getServerNow(), local_tz, utc_offset, country)
    return this.time_helper.same_month_r(time, curr_time)
  end,
  same_month_r = function(time1, time2)
    if time1 == nil or time2 == nil then
      return true
    end
    local time_month1 = os.date("%Y%m", time1)
    local time_month2 = os.date("%Y%m", time2)
    return time_month1 == time_month2
  end,
  same_year = function(time, local_tz, utc_offset, country)
    if time == nil then
      return true
    end
    time = this.time_helper.local_timestamp(time, local_tz, utc_offset, country)
    local curr_time = this.time_helper.local_timestamp(getServerNow(), local_tz, utc_offset, country)
    return this.time_helper.same_year_r(time, curr_time)
  end,
  same_year_r = function(time1, time2)
    if time1 == nil or time2 == nil then
      return true
    end
    local time_year = tonumber(os.date("%Y", time1))
    local curr_year = tonumber(os.date("%Y", time2))
    return time_year == curr_year
  end,
  diff_min = function(time, local_tz, utc_offset, country)
    if time == nil then
      return true
    end
    time = this.time_helper.local_timestamp(time, local_tz, utc_offset, country)
    local curr_time = this.time_helper.local_timestamp(getServerNow(), local_tz, utc_offset, country)
    return this.time_helper.diff_min_r(time, curr_time)
  end,
  diff_min_r = function(time1, time2)
    if time1 == nil or time2 == nil then
      return 0
    end
    return math_floor(time1 / 60) - math_floor(time2 / 60)
  end,
  diff_hour = function(time, local_tz, utc_offset, country)
    if time == nil then
      return 0
    end
    time = this.time_helper.local_timestamp(time, local_tz, utc_offset, country)
    local curr_time = this.time_helper.local_timestamp(getServerNow(), local_tz, utc_offset, country)
    return this.time_helper.diff_hour_r(time, curr_time)
  end,
  diff_hour_r = function(time1, time2)
    if time1 == nil or time2 == nil then
      return 0
    end
    return math_floor(time1 / 3600) - math_floor(time2 / 3600)
  end,
  diff_day = function(time, local_tz, utc_offset, country)
    if time == nil then
      return 0
    end
    time = this.time_helper.local_timestamp(time, local_tz, utc_offset, country)
    local curr_time = this.time_helper.local_timestamp(getServerNow(), local_tz, utc_offset, country)
    return this.time_helper.diff_day_r(time, curr_time)
  end,
  diff_day_r = function(time1, time2)
    if time1 == nil or time2 == nil then
      return 0
    end
    return math_floor(time1 / 86400) - math_floor(time2 / 86400)
  end,
  diff_week = function(time, local_tz, utc_offset, country, is_monday)
    if time == nil then
      return 0
    end
    time = this.time_helper.local_timestamp(time, local_tz, utc_offset, country)
    local curr_time = this.time_helper.local_timestamp(getServerNow(), local_tz, utc_offset, country)
    return this.time_helper.diff_week_r(time, curr_time, is_monday)
  end,
  diff_week_r = function(time1, time2, is_monday)
    if time1 == nil or time2 == nil then
      return 0
    end
    local week1 = this.time_helper.index_of_weeks_from_1970(time1, is_monday)
    local week2 = this.time_helper.index_of_weeks_from_1970(time2, is_monday)
    return week1 - week2
  end,
  diff_month = function(time, local_tz, utc_offset, country)
    if time == nil then
      return 0
    end
    time = this.time_helper.local_timestamp(time, local_tz, utc_offset, country)
    local curr_time = this.time_helper.local_timestamp(getServerNow(), local_tz, utc_offset, country)
    return this.time_helper.diff_month_r(time, curr_time)
  end,
  diff_month_r = function(time1, time2)
    if time1 == nil or time2 == nil then
      return 0
    end
    time1 = os.date("*t", time1)
    time2 = os.date("*t", time2)
    return time1.year * 12 + time1.month - (time2.year * 12 + time2.month)
  end,
  diff_year = function(time, local_tz, utc_offset, country)
    if time == nil then
      return 0
    end
    time = this.time_helper.local_timestamp(time, local_tz, utc_offset, country)
    local curr_time = this.time_helper.local_timestamp(getServerNow(), local_tz, utc_offset, country)
    return this.time_helper.diff_year_r(time, curr_time)
  end,
  diff_year_r = function(time1, time2)
    if time1 == nil or time2 == nil then
      return 0
    end
    time1 = os.date("*t", time1)
    time2 = os.date("*t", time2)
    return time1.year - time2.year
  end,
  local_timestamp = function(time, local_tz, utc_offset, country)
    if nil == time or 0 == time then
      time = getServerNow()
    end
    if local_tz ~= true then
      if utc_offset == nil then
        utc_offset = GameZoneCsv:getTimeZone(string_upper(country))
      end
      time = time + (utc_offset and utc_offset * 60 or 0)
    end
    return time
  end,
  index_of_weeks_from_1970 = function(time, is_monday)
    if time == nil then
      return 0
    end
    local timeData = os.date("*t", time)
    timeData.hour = 0
    timeData.min = 0
    timeData.sec = 0
    local timestemp = os.time(timeData)
    local weekNum = 0
    local offsetTime = 345600
    if not is_monday then
      offsetTime = 259200
    end
    local oneWeekTime = 604800
    if timestemp < offsetTime then
      return 0
    end
    weekNum = math.modf((timestemp - offsetTime) / oneWeekTime) + 1
    return weekNum
  end,
  date_time_str_2_unix = function(s_time)
    local n_year, n_month, n_day, n_hour, n_min, n_sec = string_match(s_time, "(%d+)%p(%d+)%p(%d+)%p*%s*(%d*)%p*(%d*)%p*(%d*)")
    return os.time({
      year = tonumber(n_year) or 0,
      month = tonumber(n_month) or 0,
      day = tonumber(n_day) or 0,
      hour = tonumber(n_hour) or 0,
      min = tonumber(n_min) or 0,
      sec = tonumber(n_sec) or 0
    })
  end,
  unix_2_date_time_str = function(t_time)
    return os.date("%Y-%m-%d %H:%M:%S", t_time)
  end
}
this.lang_helper = {
  check_language = function(lang, enables, disables)
    if lang == 0 or (enables == nil or #enables == 0) and (disables == nil or #disables == 0) then
      return true
    end
    if is_include(disables, lang) then
      return false
    elseif is_include(enables, lang) then
      return true
    else
      return true
    end
  end
}
this.area_helper = {
  check_country_zone = function(country, zone, en_country, dis_country, en_zone, dis_zone)
    country = string_upper(country)
    if country == "CN" then
      return true
    end
    if (en_country == nil or #en_country == 0) and (dis_country == nil or #dis_country == 0) and (en_zone == nil or #en_zone == 0) and (dis_zone == nil or #dis_zone == 0) then
      return true
    end
    if is_include(dis_country, country) or is_include(dis_zone, zone) then
      return false
    end
    if is_include(en_country, country) and (zone == nil or #zone == 0) then
      return true
    end
    if is_include(en_country, country) and zone ~= nil and #zone ~= 0 and is_include(en_zone, zone) then
      return true
    end
    return true
  end
}

function TimerHelperV2:changeOsToUtcTime_Str(timeStr)
  local osTime = getTimeByString(timeStr)
  local utcTime = osTime - GameZoneCsv:getTimeZone(get_game_country()) * 60
  return os.date("%Y-%m-%d %H:%M:%S", utcTime)
end

function TimerHelperV2:changeUtcToOsTime_Str(timeStr)
  local utcTime = getTimeByString(timeStr)
  local osTime = utcTime + GameZoneCsv:getTimeZone(get_game_country()) * 60
  return os.date("%Y-%m-%d %H:%M:%S", osTime)
end

function TimerHelperV2:changeUtcToOsTime(utcTime)
  local osTime = utcTime + GameZoneCsv:getTimeZone(get_game_country()) * 60
  return osTime
end

function TimerHelperV2:changeOsToUtcTime(osTime)
  local utcTime = osTime - GameZoneCsv:getTimeZone(get_game_country()) * 60
  return utcTime
end

function TimerHelperV2:changeWebViewLocalToUtcTime(osTime)
  local utcTime = osTime - GameZoneCsv:getTimeZone("CN") * 60
  return utcTime
end

function TimerHelperV2:ChangeRemoteOsTime2LocalOsTime(timeStr)
  local now = os.time()
  local timeZone = now - os.time(os.date("!*t", now))
  local timeOffset = timeZone - GameZoneCsv:getTimeZone(get_game_country()) * 60
  local osTime = getTimeByString(timeStr)
  osTime = osTime + timeOffset
  return os.date("%Y-%m-%d %H:%M:%S", osTime)
end

return this
