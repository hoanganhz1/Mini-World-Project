local function GetTimeStr(time)
  time = time or 0
  
  local hour, min, sec = 0, 0, 0
  if 0 < time then
    hour = math.floor(time / 3600)
  end
  time = time - hour * 3600
  if 0 < time then
    min = math.floor(time / 60)
  end
  time = time - min * 60
  if 0 < time then
    sec = time
  end
  if 0 < hour then
    return string.format("%02d:%02d:%02d", hour, min, sec)
  else
    return string.format("%02d:%02d", min, sec)
  end
end

print(GetTimeStr(9999))
