local model = ClassList.multiGameModel

function model:RefreshRankTopName()
  if self:GetIncomingParam().openIndex ~= self.define.rankIndex then
    return
  end
  if not self.RankTopNameInfo or self.rankTopNameInfoCountry ~= get_game_country() then
    self.RankTopNameInfo = self:GetRankTopNameInfo()
  end
  if #self.RankTopNameInfo == 0 then
    return
  end
  local RankTopName = {}
  for i, v in ipairs(self.RankTopNameInfo) do
    local tempName = {
      showName = GetS(55775),
      standbyName = "PopurlarContent",
      standCardId = "MINI_MUTIPLAYERLOBBY_LEADERBOARD_1"
    }
    tempName.showName = v.name
    tempName.standbyName = v.name
    table.insert(RankTopName, tempName)
  end
  self.define.topNameInfo[self.define.rankIndex] = RankTopName
end

function model:GetRankTopNameInfo()
  local baseSettingData = deep_copy_table(MultiGameRankLoader:GetBaseSettingData())
  local nameTable = {}
  local userCountry = get_game_country()
  self.rankTopNameInfoCountry = userCountry
  for i = #baseSettingData, 1, -1 do
    local data = baseSettingData[i]
    if data.country ~= userCountry then
      table.remove(baseSettingData, i)
    end
  end
  table.sort(baseSettingData, function(sortDataA, sortDataB)
    if sortDataB.position ~= sortDataA.position then
      return sortDataA.position < sortDataB.position
    end
    return sortDataA.ID < sortDataB.ID
  end)
  for i, v in ipairs(baseSettingData) do
    if nameTable[v.position] == nil then
      table.insert(nameTable, v)
    end
  end
  return nameTable
end

function model:GetMapSettingData()
  local currentSelectIndex = self.define.currentSelectIndex
  if self.RankMapSettingDef and self.RankMapSettingDef[currentSelectIndex] then
    return self.RankMapSettingDef[currentSelectIndex]
  end
  local baseSettingData = self:GetRankTopNameInfo()
  if not baseSettingData or #baseSettingData == 0 then
    return {}
  end
  local mapSetting = MultiGameRankLoader:GetMapSettingData()
  table.sort(mapSetting, function(mapSettingA, mapSettingB)
    return mapSettingA.mapnum < mapSettingB.mapnum
  end)
  local retTable = {}
  for i, v in ipairs(mapSetting) do
    local boardIdTable = string.split(v.leadboard_id, ",")
    local hasBoard = false
    for _, boardId in pairs(boardIdTable) do
      if tonumber(boardId) == baseSettingData[currentSelectIndex].ID then
        hasBoard = true
      end
    end
    if hasBoard then
      table.insert(retTable, v)
    end
  end
  mapSetting = retTable
  retTable = {}
  local positionTable = {}
  for i, v in ipairs(mapSetting) do
    if not positionTable[v.position] then
      positionTable[v.position] = v
      table.insert(retTable, v)
    end
  end
  mapSetting = retTable
  retTable = {}
  local mapIdTable = {}
  for i, v in ipairs(mapSetting) do
    if not mapIdTable[v.mapid] then
      mapIdTable[v.mapid] = v
      table.insert(retTable, v)
    end
  end
  mapSetting = retTable
  table.sort(mapSetting, function(mapSettingA, mapSettingB)
    return mapSettingA.position < mapSettingB.position
  end)
  self.RankMapSettingDef = self.RankMapSettingDef or {}
  self.RankMapSettingDef[currentSelectIndex] = mapSetting
  return mapSetting
end

function model:GetMapFilterData()
  local currentSelectIndex = self.define.currentSelectIndex
  if self.RankMapFilterDef and self.RankMapFilterDef[currentSelectIndex] then
    return self.RankMapFilterDef[currentSelectIndex]
  end
  local baseSettingData = self:GetRankTopNameInfo()
  if not baseSettingData or #baseSettingData == 0 then
    baseSettingData = {}
    baseSettingData[currentSelectIndex] = {ID = 0}
  end
  local retTable = {}
  local mapFilter = MultiGameRankLoader:GetMapFilterData()
  for i, v in ipairs(mapFilter) do
    local boardIdTable = string.split(v.leadboard_id, ",")
    local hasBoard = false
    for _, boardId in pairs(boardIdTable) do
      if tonumber(boardId) == baseSettingData[currentSelectIndex].ID or tonumber(boardId) == 0 then
        hasBoard = true
      end
    end
    if hasBoard then
      table.insert(retTable, v)
    end
  end
  self.RankMapFilterDef = self.RankMapFilterDef or {}
  self.RankMapFilterDef[currentSelectIndex] = retTable
  return retTable
end
