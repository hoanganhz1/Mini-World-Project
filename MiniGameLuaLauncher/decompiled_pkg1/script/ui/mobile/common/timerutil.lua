local TimerUtil = Class("TimerUtil")
local instance

function TimerUtil:GetInst()
  if instance == nil then
    instance = ClassList[self.className].instance()
  end
  return instance
end

function TimerUtil:GetDateFormatDHMS(timestamp, param)
  local day = math.floor(timestamp / 60 / 60 / 24)
  local hour = math.floor(timestamp / 60 / 60 % 24)
  local min = math.floor(timestamp / 60 % 60)
  local sec = math.floor(timestamp % 60)
  local dayFont = GetS(3118)
  local hourFont = GetS(558)
  local minFont = GetS(4975)
  local secFont = GetS(559)
  if param.color_num then
    day = param.color_num .. day
    hour = param.color_num .. hour
    min = param.color_num .. min
    sec = param.color_num .. sec
  end
  if param.color_font then
    dayFont = param.color_font .. dayFont
    hourFont = param.color_font .. hourFont
    minFont = param.color_font .. minFont
    secFont = param.color_font .. secFont
  end
  return day .. dayFont .. hour .. hourFont .. min .. minFont .. sec .. secFont
end

function TimerUtil:GetDateFormatAutoFix(timestamp, param)
  local day = math.floor(timestamp / 60 / 60 / 24)
  local hour = math.floor(timestamp / 60 / 60 % 24)
  local min = math.floor(timestamp / 60 % 60)
  local sec = math.floor(timestamp % 60)
  local dayFont = GetS(3118)
  local hourFont = GetS(558)
  local minFont = GetS(4975)
  local secFont = GetS(559)
  local strDay = day
  local strHour = hour
  local strMin = min
  local strSec = sec
  if param and param.color_num then
    strDay = param.color_num .. day
    strHour = param.color_num .. hour
    strMin = param.color_num .. min
    strSec = param.color_num .. sec
  end
  if param and param.color_font then
    dayFont = param.color_font .. dayFont
    hourFont = param.color_font .. hourFont
    minFont = param.color_font .. minFont
    secFont = param.color_font .. secFont
  end
  if get_game_lang() == 16 then
    strDay = " " .. strDay .. " "
    strHour = " " .. strHour .. " "
    strMin = " " .. strMin .. " "
    strSec = " " .. strSec .. " "
  end
  if 1 <= day then
    return strDay .. dayFont .. strHour .. hourFont
  end
  if 1 <= hour then
    return strHour .. hourFont .. strMin .. minFont
  end
  if 1 <= min then
    return strMin .. minFont .. strSec .. secFont
  end
  return strSec .. secFont
end

function TimerUtil:GetZeroTime(time)
  local zeroTime = {
    day = 0,
    week = 0,
    month = 0
  }
  local time = time or os.time()
  local date = os.date("*t", time)
  zeroTime.day = os.time({
    year = date.year,
    month = date.month,
    day = date.day,
    hour = 0,
    min = 0,
    sec = 0
  })
  local weekDay = os.date("%w", time)
  zeroTime.week = zeroTime.day - (weekDay - 1) * 86400
  zeroTime.month = os.time({
    year = date.year,
    month = date.month,
    day = 1,
    hour = 0,
    min = 0,
    sec = 0
  })
  return zeroTime
end

function TimerUtil:GetNextZeroTime(time)
  local zeroTime = {
    day = 0,
    week = 0,
    month = 0
  }
  local DAY_SEC = 86400
  local WEEK_SEC = 7 * DAY_SEC
  local time = time or os.time()
  local date = os.date("*t", time)
  zeroTime.day = os.time({
    year = date.year,
    month = date.month,
    day = date.day,
    hour = 0,
    min = 0,
    sec = 0
  }) + DAY_SEC
  local weekDay = os.date("%w", time)
  zeroTime.week = zeroTime.day - (weekDay - 1) * 86400 + WEEK_SEC
  local year = date.year
  local month = date.month + 1
  if 12 < month then
    year = year + 1
    month = 1
  end
  zeroTime.month = os.time({
    year = year,
    month = month,
    day = 1,
    hour = 0,
    min = 0,
    sec = 0
  })
  return zeroTime
end

function TimerUtil:TimeStr2TimeStamp(timeStr)
  if type(timeStr) == "string" then
    local function split(str, reps)
      local resultStrList = {}
      
      string.gsub(str, "[^" .. reps .. "]+", function(w)
        table.insert(resultStrList, w)
      end)
      return resultStrList
    end
    
    local arr = split(timeStr, " ")
    local YMD = split(arr[1], "-")
    local HMS = split(arr[2], ":")
    local timeStamp = os.time({
      year = YMD[1],
      month = YMD[2],
      day = YMD[3],
      hour = HMS[1],
      min = HMS[2],
      sec = HMS[3]
    })
    return timeStamp
  end
end

function TimerUtil:IsNowTimeInRange(startTimeStr, endTimeStr)
  local startTime = self:TimeStr2TimeStamp(startTimeStr)
  local endTime = self:TimeStr2TimeStamp(endTimeStr)
  local now = getServerTime()
  if startTime <= now and endTime >= now then
    return 1
  elseif endTime < now then
    return 2
  else
    return 0
  end
end
