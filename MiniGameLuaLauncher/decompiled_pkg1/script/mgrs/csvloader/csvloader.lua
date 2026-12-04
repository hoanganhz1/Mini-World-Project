local CsvLoader = {
  registerMap = {},
  dataMap = {}
}

function CsvLoader.RegisterCsv(filename, callback_for_load, bLineReplace, bSpecifyPath, is_utf8)
  CsvLoader.registerMap[filename] = {
    callback = callback_for_load,
    lineReplace = bLineReplace or false,
    isSpecifyPath = bSpecifyPath or false,
    is_utf8 = is_utf8
  }
end

function CsvLoader.ReadOnly(t)
  local proxy = {}
  local mt = {
    __index = t,
    __newindex = function(t, k, v)
      MiniLog("attempt to update a read-only table")
    end
  }
  setmetatable(proxy, mt)
  return proxy
end

local LoadCsvErrorCode = {
  EMPTY = 0,
  NO_REGISTER = -1,
  OPEN_FILE_FAILED = -2,
  NO_PARSE_CALLBACK = -3,
  LOGIC_ERROR = -4
}

local function sizeoftable(v)
  local size_ = 0
  if type(v) == "table" then
    local k = next(v)
    while k do
      size_ = size_ + 1
      k = next(v, k)
    end
  end
  return size_
end

function CsvLoader.LoadCsv(filename)
  local registerInfo = CsvLoader.registerMap[filename]
  if not registerInfo then
    DebugCsvLoaderLog("\233\156\128\232\166\129\229\133\136\230\179\168\229\134\140", filename)
    return LoadCsvErrorCode.NO_REGISTER
  end
  local csvdata = OriginCsvData:new_local()
  if csvdata then
    local ret
    if registerInfo.isSpecifyPath then
      ret = csvdata:LoadCsvOnPath(filename, registerInfo.is_utf8)
    else
      ret = csvdata:LoadCsv(filename, registerInfo.lineReplace)
    end
    if not ret then
      DebugCsvLoaderLog("\232\175\187\229\143\150\233\133\141\231\189\174\232\161\168\229\164\177\232\180\165\239\188\154", filename)
      return LoadCsvErrorCode.OPEN_FILE_FAILED
    end
    if registerInfo.callback and "function" == type(registerInfo.callback) then
      local datatable = {}
      registerInfo.callback(csvdata, datatable)
      if next(datatable) then
        CsvLoader.dataMap[filename] = datatable
        return sizeoftable(datatable)
      else
        DebugCsvLoaderLog("\230\178\161\230\156\137\231\188\147\229\173\152\228\187\187\228\189\149\230\149\176\230\141\174\239\188\154", filename)
        return LoadCsvErrorCode.EMPTY
      end
    else
      DebugCsvLoaderLog("\233\156\128\232\166\129\229\174\158\231\142\176\229\175\185\229\186\148\231\154\132\229\138\160\232\189\189\229\155\158\232\176\131\239\188\154", filename)
      return LoadCsvErrorCode.NO_PARSE_CALLBACK
    end
  else
    DebugCsvLoaderLog("csv\232\167\163\230\158\144\231\168\139\229\186\143\229\135\186\233\148\153--lua")
    return LoadCsvErrorCode.LOGIC_ERROR
  end
end

function CsvLoader.GetData(filename)
  if not CsvLoader.dataMap[filename] then
    CsvLoader.LoadCsv(filename)
  end
  return CsvLoader.dataMap[filename]
end

function CsvLoader.ClearData(filename)
  if CsvLoader.dataMap[filename] then
    CsvLoader.dataMap[filename] = nil
  end
end

function CsvLoader.TransSpecValueType(data, valueTypeMark)
  for key, value in pairs(data) do
    local targetType = valueTypeMark[key]
    if targetType and value ~= "" and targetType == "number" then
      data[key] = tonumber(data[key])
      if data[key] == nil then
        DebugCsvLoaderLog("trans value type err", index, key)
      else
        DebugCsvLoaderLog("success trans value", data[key])
      end
    end
  end
end

function CsvLoader.SetEmptyStringValueToNil(data, EmptyIsNilKeyList)
  if EmptyIsNilKeyList and next(EmptyIsNilKeyList) then
    for _, NeedTransKey in ipairs(EmptyIsNilKeyList) do
      if data[NeedTransKey] == "" then
        data[NeedTransKey] = nil
      end
    end
  end
end

_G.CsvLoader = CsvLoader
