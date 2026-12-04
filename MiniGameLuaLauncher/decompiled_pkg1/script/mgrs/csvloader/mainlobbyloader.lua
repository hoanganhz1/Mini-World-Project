local MainLobbyLoader = Class("MainLobbyLoader")
local titleLine = {
  "id",
  "version_min",
  "apiids",
  "country",
  "language",
  "gamehall_show",
  "abtest_key",
  "gamehall_show_exp",
  "gamehall_show_com"
}
local valueMask = {}
local fileName = "MainLobbyDef"

function MainLobbyLoader:LoadCsv()
  CsvLoader.RegisterCsv(fileName, cc.handler(self, self.OnPrase))
end

function MainLobbyLoader:OnPrase(csvData, dataTable)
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

function MainLobbyLoader:GetData()
  return CsvLoader.GetData(fileName)
end

function MainLobbyLoader:GetMatchData(ABTestKey)
  local version = math.floor(GetClientInfo():clientVersion())
  local apiId = GetClientInfo():getApiId()
  local country = get_game_country()
  local language = get_game_lang()
  local isMatch = false
  local dataTable = self:GetData()
  local dataLen = #dataTable
  LogMainLobby("\229\189\147\229\137\141\231\137\136\230\156\172=", GetClientInfo():clientVersionStr())
  LogMainLobby("\229\189\147\229\137\141ApiId=", apiId)
  LogMainLobby("\229\189\147\229\137\141\229\155\189\229\174\182=", country)
  LogMainLobby("\229\189\147\229\137\141\232\175\173\232\168\128=", language)
  
  local function checkConditions(config)
    if config.version_min ~= "" and version < GetClientInfo():clientVersionFromStr(config.version_min) then
      LogMainLobby("\231\137\136\230\156\172\229\143\183\228\184\141\229\140\185\233\133\141", config.version_min)
      return false
    end
    if config.apiids and config.apiids ~= "" then
      finder = "," .. apiId .. ","
      ret = string.find("," .. config.apiids .. ",", finder)
      if not ret then
        LogMainLobby("apiId\228\184\141\229\140\185\233\133\141", config.apiids)
        return false
      end
    end
    if config.country and config.country ~= "" then
      finder = "," .. country .. ","
      ret = string.find("," .. config.country .. ",", finder)
      if not ret then
        LogMainLobby("\229\155\189\229\174\182\228\184\141\229\140\185\233\133\141", config.country)
        return false
      end
    end
    if config.language and config.language ~= "" then
      finder = "," .. language .. ","
      ret = string.find("," .. config.language .. ",", finder)
      if not ret then
        LogMainLobby("\232\175\173\232\168\128\228\184\141\229\140\185\233\133\141", config.language)
        return false
      end
    end
    return true
  end
  
  while 0 < dataLen do
    local finder, ret
    local config = dataTable[dataLen]
    if checkConditions(config) then
      LogMainLobby("\229\145\189\228\184\173\233\133\141\231\189\174 config=", config)
      return config
    end
    dataLen = dataLen - 1
  end
  if not isMatch then
    local defaultCfg = self:GetDefault()
    LogMainLobby("\232\191\148\229\155\158\233\187\152\232\174\164\231\154\132 config=", defaultCfg)
    return defaultCfg
  end
end

function MainLobbyLoader:GetDefault()
  if self.DefaultData then
    return self.DefaultData
  end
  local dataTable = self:GetData()
  for i, v in ipairs(dataTable) do
    if v.country == "Default" then
      self.DefaultDat = dataTable[i]
      return self.DefaultDat
    end
  end
end

if not _G.MainLobbyLoader then
  _G.MainLobbyLoader = MainLobbyLoader.new()
  _G.MainLobbyLoader:LoadCsv()
end
