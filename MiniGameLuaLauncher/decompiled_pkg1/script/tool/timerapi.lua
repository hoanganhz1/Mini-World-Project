TimerApi = {}

local function changeTimeStrPos(str, pos1, pos2)
  local minValue = math.min(pos1, pos2)
  local maxValue = math.max(pos1, pos2)
  pos1 = minValue
  pos2 = maxValue
  local str2 = string.sub(str, pos2, pos2 + 1)
  local str1 = string.sub(str, pos1, pos1 + 1)
  local preStr = string.sub(str, 1, pos1 - 1)
  local middleStr = string.sub(str, pos1 + 2, pos2 - 1)
  local afterStr = string.sub(str, pos2 + 2)
  str = string.format("%s%s%s%s%s", preStr, str2, middleStr, str1, afterStr)
  return str
end

function TimerApi.getLocalTimeDefault(format, timestamp)
  return os.date(format, timestamp)
end

function TimerApi.getLocalTimeTha(format, timestamp)
  local yearStartPos = string.find(format, "%Y", 1, true) or string.find(format, "%y", 1, true)
  local monthStartPos = string.find(format, "%m", 1, true)
  local dayStartPos = string.find(format, "%d", 1, true)
  if yearStartPos and monthStartPos and not dayStartPos then
    format = changeTimeStrPos(format, yearStartPos, monthStartPos)
  end
  if dayStartPos and monthStartPos and not yearStartPos then
    format = changeTimeStrPos(format, dayStartPos, monthStartPos)
  end
  if yearStartPos and monthStartPos and dayStartPos then
    format = changeTimeStrPos(format, yearStartPos, dayStartPos)
  end
  local currentTime = os.date(format, timestamp)
  local currentYear = os.date("%Y", timestamp)
  local thaYear = currentYear + 543
  local retStr = string.gsub(currentTime, currentYear, thaYear)
  return retStr
end

function TimerApi.getLocalTimePtb(format, timestamp)
  local yearStartPos = string.find(format, "%Y", 1, true) or string.find(format, "%y", 1, true)
  local monthStartPos = string.find(format, "%m", 1, true)
  local dayStartPos = string.find(format, "%d", 1, true)
  if yearStartPos and monthStartPos and not dayStartPos then
    format = changeTimeStrPos(format, yearStartPos, monthStartPos)
  end
  if dayStartPos and monthStartPos and not yearStartPos then
    format = changeTimeStrPos(format, dayStartPos, monthStartPos)
  end
  if yearStartPos and monthStartPos and dayStartPos then
    format = changeTimeStrPos(format, yearStartPos, dayStartPos)
  end
  return os.date(format, timestamp)
end

function TimerApi.getLocalTime(format, timestamp)
  local getTimeFunc = TimerApi.getLocalTimeFunc[get_game_lang()] or TimerApi.getLocalTimeFunc.default
  local ret = getTimeFunc(format, timestamp)
  return ret
end

TimerApi.getLocalTimeFunc = {
  [gb_enumLang.LANGUAGE_THA] = TimerApi.getLocalTimeTha,
  [gb_enumLang.LANGUAGE_PTB] = TimerApi.getLocalTimePtb,
  [gb_enumLang.LANGUAGE_ESN] = TimerApi.getLocalTimePtb,
  default = TimerApi.getLocalTimeDefault
}
