function Color_RGB2HSV(r, g, b)
  if not (r and g) or not b then
    return 0, 0, 0
  end
  local R = r / 255
  local G = g / 255
  local B = b / 255
  local min = math.min(R, G, B)
  local max = math.max(R, G, B)
  local diff = max - min
  local h, s, v = 0, 0, 0
  v = max
  if max == 0 then
    s = 0
  else
    s = 1 - min / max
  end
  if diff == 0 then
    h = 0
  elseif R == max and G >= B then
    h = 60 * (G - B) / diff
  elseif R == max and G < B then
    h = 60 * (G - B) / diff + 360
  elseif G == max then
    h = 60 * (B - R) / diff + 120
  elseif B == max then
    h = 60 * (R - G) / diff + 240
  end
  h = math.floor(h)
  h = h / 360
  s = math.floor(s * 100) / 100
  v = math.floor(v * 100) / 100
  return h, s, v
end

function Color_HSV2RGB(h, s, v)
  if not (h and s) or not v then
    return 0, 0, 0
  end
  local R, G, B = 0, 0, 0
  local H = h * 360
  local i = 0
  if s == 0 then
    R = v
    G = v
    B = v
  else
    H = H / 60
    i = math.modf(H)
  end
  local f = H - i
  local a = v * (1 - s)
  local b = v * (1 - s * f)
  local c = v * (1 - s * (1 - f))
  if i == 0 or i == 6 then
    R = v
    G = c
    B = a
  elseif i == 1 then
    R = b
    G = v
    B = a
  elseif i == 2 then
    R = a
    G = v
    B = c
  elseif i == 3 then
    R = a
    G = b
    B = v
  elseif i == 4 then
    R = c
    G = a
    B = v
  elseif i == 5 then
    R = v
    G = a
    B = b
  end
  R = math.floor(R * 255)
  G = math.floor(G * 255)
  B = math.floor(B * 255)
  return R, G, B
end

function ColorBoard_converRGB2Hex(color)
  local str = ""
  if string.len(string.sub(string.format("%#x", color.r), 3)) == 1 then
    str = str .. "0" .. string.sub(string.format("%#x", color.r), 3)
  elseif color.r <= 0 then
    str = str .. "00"
  else
    str = str .. string.sub(string.format("%#x", color.r), 3)
  end
  if string.len(string.sub(string.format("%#x", color.g), 3)) == 1 then
    str = str .. "0" .. string.sub(string.format("%#x", color.g), 3)
  elseif 0 >= color.g then
    str = str .. "00"
  else
    str = str .. string.sub(string.format("%#x", color.g), 3)
  end
  if string.len(string.sub(string.format("%#x", color.b), 3)) == 1 then
    str = str .. "0" .. string.sub(string.format("%#x", color.b), 3)
  elseif 0 >= color.b then
    str = str .. "00"
  else
    str = str .. string.sub(string.format("%#x", color.b), 3)
  end
  return str
end

function Color_Hex2RBG(hex)
  if not hex or string.len(hex) ~= 6 then
    return 255, 255, 255
  end
  return tonumber(string.sub(hex, 1, 1), 16) * 16 + tonumber(string.sub(hex, 2, 2), 16), tonumber(string.sub(hex, 3, 3), 16) * 16 + tonumber(string.sub(hex, 4, 4), 16), tonumber(string.sub(hex, 5, 5), 16) * 16 + tonumber(string.sub(hex, 6, 6), 16)
end

local ColorBoardData = {curBoardType = 1}

function GetUGCColorBoardData()
  return ColorBoardData
end
