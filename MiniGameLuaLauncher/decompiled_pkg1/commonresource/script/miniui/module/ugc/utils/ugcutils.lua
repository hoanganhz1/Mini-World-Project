local bit = require("bit")

function UgcDeepCopy(src)
  if type(src) == "table" then
    local temp = {}
    for k, v in pairs(src) do
      if not v then
        if type(v) == "boolean" then
          temp[k] = false
        else
          temp[k] = nil
        end
      else
        temp[k] = UgcDeepCopy(v)
      end
    end
    return temp
  elseif type(src) == "string" or type(src) == "number" or type(src) == "boolean" then
    return src
  end
end

function UgcDeepCopyEx(src)
  if type(src) == "table" then
    local temp = {}
    for k, v in pairs(src) do
      if not v then
        if type(v) == "boolean" then
          temp[k] = false
        else
          temp[k] = nil
        end
      else
        temp[k] = UgcDeepCopy(v)
      end
    end
    local meta = getmetatable(src)
    if meta then
      setmetatable(temp, meta)
    end
    return temp
  elseif type(src) == "string" or type(src) == "number" or type(src) == "boolean" then
    return src
  end
end

function UgcTableMerge(src, desc)
  if type(src) == "table" and type(desc) == "table" then
    for k, v in pairs(src) do
      if nil ~= v then
        if nil ~= desc[k] then
          if type(desc[k]) == "string" or type(desc[k]) == "number" or type(desc[k]) == "boolean" then
            desc[k] = src[k]
          else
            UgcTableMerge(src[k], desc[k])
          end
        else
          desc[k] = UgcDeepCopy(src[k])
        end
      end
    end
  else
    desc = UgcDeepCopy(src)
  end
end

function SplitStrWithType(src, split, isnumber)
  if type(src) ~= "string" or type(split) ~= "string" then
    return {}
  end
  local ret = string.split(src, split)
  if isnumber then
    for i = 1, #ret do
      ret[i] = tonumber(ret[i])
    end
  end
  return ret
end

function IntToColor(colorInt)
  if type(colorInt) ~= "number" then
    return cc.c3b(255, 255, 255)
  end
  local b = bit.band(colorInt, 255)
  local g = bit.band(colorInt, 65280)
  g = bit.rshift(g, 8)
  local r = bit.band(colorInt, 16711680)
  r = bit.rshift(r, 16)
  return cc.c3b(r, g, b)
end

function JustDoInDeveloperEnv()
  if utils and utils.env == 1 and GetClientInfo():isPC() and GetClientInfo():getApiId() == 999 then
    local writePath = gFunc_getStdioFilepath("www")
    if string.find(writePath, "MiniGame") or string.find(writePath, "minigame") then
      return true
    end
  end
end
