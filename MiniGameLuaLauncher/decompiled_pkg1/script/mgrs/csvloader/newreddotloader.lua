local NewRedDotLoader = Class("NewRedDotLoader")
local titleLine = {
  "mode",
  "redcode",
  "version_min",
  "version_max",
  "apiids",
  "langs",
  "countrys"
}
local valueMask = {}
local dynamic_config_key = "redpoint_list"
local fileName = GetInst("DynamicConfigManager"):getPath(dynamic_config_key)
SandboxLua.eventDispatcher:SubscribeEvent(nil, "EVENT_DYNAMIC_CONFIG_UPDATE_" .. dynamic_config_key, function(context)
  local paramData = context:GetParamData()
  if paramData.isNewest == true then
    NewRedDotLoader:CheckFileChange(paramData.path)
  end
end)

local function _LogNewRedDot(...)
  LogRedDot("", ...)
end

function NewRedDotLoader:LoadCsv()
  if fileName then
    CsvLoader.RegisterCsv(fileName, cc.handler(self, self.OnPrase), false, true, true)
  end
end

function NewRedDotLoader:CheckFileChange(filePath)
  if filePath and fileName ~= filePath then
    CsvLoader.ClearData(fileName)
    fileName = filePath
    CsvLoader.RegisterCsv(fileName, function(csvData, dataTable)
      _G.NewRedDotLoader:OnPrase(csvData, dataTable)
    end, false, true, true)
  end
end

function NewRedDotLoader:OnPrase(csvData, dataTable)
  local lineNum = csvData:GetNumLines()
  if 0 < lineNum then
    for i = 1, lineNum do
      local data = {}
      for _, colName in ipairs(titleLine) do
        local str = csvData:GetString(i, colName)
        if str then
          data[colName] = str
        end
      end
      if next(data) then
        CsvLoader.TransSpecValueType(data, valueMask)
        table.insert(dataTable, data)
      end
    end
  end
end

function NewRedDotLoader:GetData()
  local path = GetInst("DynamicConfigManager"):getPath(dynamic_config_key)
  self:CheckFileChange(path)
  return CsvLoader.GetData(fileName)
end

function NewRedDotLoader:GetMatchData()
  local version = math.floor(GetClientInfo():clientVersion())
  local apiId = GetClientInfo():getApiId()
  local country = get_game_country()
  local language = get_game_lang()
  local isMatch = false
  local dataTable = self:GetData()
  if not dataTable then
    return {}
  end
  local dataLen = #dataTable
  _LogNewRedDot("\229\189\147\229\137\141\231\137\136\230\156\172=", GetClientInfo():clientVersionStr())
  _LogNewRedDot("\229\189\147\229\137\141ApiId=", apiId)
  _LogNewRedDot("\229\189\147\229\137\141\229\155\189\229\174\182=", country)
  _LogNewRedDot("\229\189\147\229\137\141\232\175\173\232\168\128=", language)
  local configList = {}
  
  local function checkConditions(config)
    if config.version_min ~= "" and version < GetClientInfo():clientVersionFromStr(config.version_min) then
      _LogNewRedDot("\230\156\128\229\176\143\231\137\136\230\156\172\229\143\183\228\184\141\229\140\185\233\133\141", config.version_min)
      return false
    end
    if config.version_max ~= "" and version > GetClientInfo():clientVersionFromStr(config.version_max) then
      _LogNewRedDot("\230\156\128\229\164\167\231\137\136\230\156\172\229\143\183\228\184\141\229\140\185\233\133\141", config.version_max)
      return false
    end
    if config.apiids and config.apiids ~= "" then
      finder = "," .. apiId .. ","
      ret = string.find("," .. config.apiids .. ",", finder)
      if not ret then
        _LogNewRedDot("apiId\228\184\141\229\140\185\233\133\141", config.apiids)
        return false
      end
    end
    if config.countrys and config.countrys ~= "" then
      finder = "," .. country .. ","
      ret = string.find("," .. config.countrys .. ",", finder)
      if not ret then
        _LogNewRedDot("\229\155\189\229\174\182\228\184\141\229\140\185\233\133\141", config.countrys)
        return false
      end
    end
    if config.langs and config.langs ~= "" then
      finder = "," .. language .. ","
      ret = string.find("," .. config.langs .. ",", finder)
      if not ret then
        _LogNewRedDot("\232\175\173\232\168\128\228\184\141\229\140\185\233\133\141", config.langs)
        return false
      end
    end
    return true
  end
  
  while 0 < dataLen do
    local finder, ret
    local config = dataTable[dataLen]
    if checkConditions(config) then
      configList[config.mode] = config
    end
    dataLen = dataLen - 1
  end
  _LogNewRedDot("\229\145\189\228\184\173\233\133\141\231\189\174 configList=", configList)
  return configList
end

if not _G.NewRedDotLoader then
  _G.NewRedDotLoader = NewRedDotLoader.new()
  _G.NewRedDotLoader:LoadCsv()
end
