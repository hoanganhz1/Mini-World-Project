RankDef = {
  fresh_rank_data = "fresh_rank_data"
}
local RankingMgr = UGCClass("RankingMgr")
local instance

function RankingMgr:GetInst()
  if not instance then
    instance = UGCClassList.RankingMgr.instance()
  end
  return instance
end

function RankingMgr:Init()
  self.isRuning = false
  self.isInitHos = false
  self.maxNum = 50
  self.m_StatisData = {
    [MapRankType.Kill] = {},
    [MapRankType.Die] = {}
  }
end

function RankingMgr:OnTick(sec)
  if self.tickTimeMs == nil then
    self.tickTimeMs = sec - 50
  end
  local detatime = sec - self.tickTimeMs
  self.tickTimeMs = sec
  if self.isRuning then
    self.runTime = self.runTime + detatime
    if self.runTime >= 300 then
      self.runTime = self.runTime - 300
      self:RefreshPlayerInfo()
    end
  end
end

function RankingMgr:Destroy()
  instance = nil
end

function RankingMgr:OnSecondTick()
  if not self.isInitHos then
    self:InitRuning()
  end
  if self.isRuning and self.isHasCouldRanking then
    self.couldRunTime = self.couldRunTime + 1
    if self.couldRunTime > 600 then
      self.couldRunTime = self.couldRunTime - 600
      self:RefreshMapRankingInfo()
    end
  end
end

function RankingMgr:ToggleGameMode(isRuning)
  if isRuning then
    self:OnEnterWorld()
  end
end

function RankingMgr:OnEnterWorld(wid)
  self.isInitHos = false
  self.isRuning = false
  self.isReceiveData = false
  self.rankingData = {}
  self.receData = {}
  self.wid = wid
  self.m_StatisData = {
    [MapRankType.Kill] = {},
    [MapRankType.Die] = {}
  }
end

function RankingMgr:InitRuning()
  self.runTime = 0
  self.couldRunTime = 0
  self.isInitHos = true
  RankSetData:OnLoadData(self.wid)
  if CurWorld and CurWorld:isGameMakerRunMode() and self:IsHost() then
    local roomDesc = AccountManager:getCurWorldDesc()
    if roomDesc and roomDesc.editorSceneSwitch and roomDesc.editorSceneSwitch == 1 then
      self:InitHostData()
    end
  end
end

function RankingMgr:IsHost()
  if AccountManager:getMultiPlayer() == 0 then
    return true
  elseif ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    if GetClientInfo():isPureServer() then
      return true
    end
  elseif IsRoomOwner() then
    return true
  end
  return false
end

function RankingMgr:OnLeaveWorld(wid)
  self.wid = nil
  self.isRuning = false
  self.isReceiveData = false
  self.m_StatisData = {
    [MapRankType.Kill] = {},
    [MapRankType.Die] = {}
  }
  self:Destroy()
end

function RankingMgr:InitHostData()
  if GetClientInfo():isPureServer() then
    self.uin = nil
  elseif CurMainPlayer ~= nil then
    self.uin = CurMainPlayer:getUin()
  end
  self.playersInfo = {}
  self.teamInfo = {}
  self.mapRankingInfo = nil
  self.updateVarid = {}
  self.mapVarid = {}
  self.isNeedTeamId = false
  self.isHasSingleRanking = false
  self.isNeedTeamScore = false
  self.isHasCouldRanking = false
  local settingInfo = RankSetData:GetRankInfo()
  if 0 < #settingInfo then
    for index, cfg in ipairs(settingInfo) do
      if cfg.scope == MapRankScope.Single then
        self.isHasSingleRanking = true
        if cfg.classify ~= MapRankClassify.Player then
          self.isNeedTeamId = true
        end
        if MapRankType.Score == cfg.content then
          self.isNeedTeamScore = true
        end
        table.insert(self.updateVarid, {
          content = cfg.content,
          varid = tostring(cfg.varid)
        })
      else
        self.isHasCouldRanking = true
        table.insert(self.mapVarid, {
          content = cfg.content,
          varid = tostring(cfg.varid),
          id = tostring(cfg.id),
          sorttype = cfg.sorttype
        })
      end
    end
  else
    self.isRuning = false
    return
  end
  local gameRule = WorldMgr:getGameMakerManager()
  if gameRule then
    table.insert(self.teamInfo, {
      id = 0,
      name = GetS(301116)
    })
    for i = 1, 6 do
      if gameRule:getTeamEnable(i) then
        local info = {id = i}
        info.name = gameRule:getTeamName(i)
        table.insert(self.teamInfo, info)
        if self.isNeedTeamScore and ClientCurGame then
          local score = ClientCurGame:getTeamScore(i)
          info.score = score
        end
      end
    end
  end
  local players = self:GetAllPlayers()
  for _, player in ipairs(players) do
    if not self:GetPlayerInfo(player:getUin()) then
      table.insert(self.playersInfo, self:InitPlayerInfo(player))
    end
  end
  self.isRuning = true
  self:SyscAllPlayerData()
  self:RefreshMapRankingInfo()
end

function RankingMgr:InitPlayerInfo(player)
  local playerData = {}
  playerData.uin = player:getUin()
  playerData.name = player:getNickname()
  playerData.value = {}
  self:UpdatePlayerInfo(player, playerData)
  return playerData
end

function RankingMgr:UpdatePlayerInfo(player, tb)
  local changeData
  if self.isNeedTeamId then
    local id = player:getTeam()
    if tb.teamId ~= id then
      changeData = changeData or {}
      changeData.teamId = id
      tb.teamId = id
    end
  end
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
  for i = 1, #self.updateVarid do
    local info = self.updateVarid[i]
    if info.content == MapRankType.Score then
      local score = player:getGameScore()
      if score and info.varid ~= nil and tb.value[info.varid] ~= score then
        tb.value[info.varid] = score
        changeData = changeData or {}
        changeData.value = changeData.value or {}
        changeData.value[info.varid] = score
      end
    elseif info.content == MapRankType.Kill or info.content == MapRankType.Die then
      local var = self:GetSpecialData(info.content, tb.uin)
      if tb.value[info.varid] ~= var then
        tb.value[info.varid] = var
        changeData = changeData or {}
        changeData.value = changeData.value or {}
        changeData.value[info.varid] = var
      end
    elseif SSLibVar and info.varid ~= nil then
      local var = SSLibVar:GetValue(tb.uin, tonumber(info.varid))
      if var and tb.value[info.varid] ~= var then
        tb.value[info.varid] = var
        changeData = changeData or {}
        changeData.value = changeData.value or {}
        changeData.value[info.varid] = var
      end
    end
  end
  if changeData then
    changeData.uin = tb.uin
  end
  return changeData
end

function RankingMgr:OnPlayerEnter(playerId)
  if not self.isRuning or playerId == nil or playerId == self.uin then
    return
  end
  if ClientCurGame then
    local player = ClientCurGame:getPlayerByUin(playerId)
    if player then
      local playerInfo = self:GetPlayerInfo(playerId)
      if playerInfo then
        self:SendAllData(playerInfo)
        return
      end
      playerInfo = self:InitPlayerInfo(player)
      table.insert(self.playersInfo, playerInfo)
      self:SendAllData(playerInfo)
      if self.isHasSingleRanking then
        local dif = {
          add = {playerInfo}
        }
        self:SyscAllPlayerData(dif, player:getUin())
      end
    end
  end
end

function RankingMgr:GetPlayerInfo(uin)
  if self.playersInfo then
    for i = 1, #self.playersInfo do
      if self.playersInfo[i].uin == uin then
        return self.playersInfo[i]
      end
    end
  end
end

function RankingMgr:OnPlayerLeave(playerId)
  if not self.isRuning or playerId == nil then
    return
  end
  if not self.isHasSingleRanking then
    return
  end
  if self.playersInfo then
    for i = 1, #self.playersInfo do
      if self.playersInfo[i].uin == playerId then
        table.remove(self.playersInfo, i)
        local dif = {
          remove = {playerId}
        }
        self:SyscAllPlayerData(dif)
        break
      end
    end
  end
end

function RankingMgr:RefreshPlayerInfo()
  local sysncData = {}
  if self.isNeedTeamScore and ClientCurGame then
    local isNeedRefresh = false
    for _, value in ipairs(self.teamInfo) do
      local score = ClientCurGame:getTeamScore(value.id)
      if score ~= value.score then
        isNeedRefresh = true
        value.score = score
      end
    end
    if isNeedRefresh then
      sysncData.teamInfo = self.teamInfo
    end
  end
  if self.playersInfo and ClientCurGame then
    local modify = {}
    for i = 1, #self.playersInfo do
      local player = ClientCurGame:getPlayerByUin(self.playersInfo[i].uin)
      local changeData = self:UpdatePlayerInfo(player, self.playersInfo[i])
      if changeData then
        table.insert(modify, changeData)
      end
    end
    if 0 < #modify then
      sysncData.modify = modify
    end
  end
  if sysncData.modify or sysncData.teamInfo then
    self:SyscAllPlayerData(sysncData)
  end
end

function RankingMgr:RefreshMapRankingInfo()
  if self.mapVarid and #self.mapVarid > 0 then
    self:LoadMapRankingInfo(function()
      if self.playersInfo then
        for i = 1, #self.playersInfo do
          local tmpData = self:GetMapRankingInfo(self.playersInfo[i])
          if tmpData then
            self:SendMsg(self.playersInfo[i].uin, {mapRankingInfo = tmpData})
          end
        end
      end
    end)
  end
end

function RankingMgr:LoadMapRankingInfo(fn)
  if self.mapVarid and #self.mapVarid > 0 then
    self.mapRankingInfo = {}
    local tasks = {}
    for i = 1, #self.mapVarid do
      tasks[self.mapVarid[i].id] = {
        varid = self.mapVarid[i].varid,
        id = self.mapVarid[i].id,
        testTime = 0,
        sorttype = self.mapVarid[i].sorttype
      }
    end
    self:RunTasksGetCloudRanking(tasks, fn)
  elseif fn then
    fn()
  end
end

function RankingMgr:GetMapRankingInfo(playerInfo)
  if self.mapRankingInfo and playerInfo then
    local sysncData = UgcDeepCopy(self.mapRankingInfo)
    local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
    for i = 1, #self.mapVarid do
      local tb = sysncData[self.mapVarid[i].id]
      if tb and tb.data then
        local info
        for index = 1, #tb.data do
          if tb.data[index].uin == playerInfo.uin then
            info = {
              index = index,
              uin = playerInfo.uin,
              name = tb.data[index].name,
              value = tb.data[index].value
            }
            break
          end
        end
        if info then
          tb.playerInfo = info
        else
          local var = SSLibVar:GetValue(playerInfo.uin, tonumber(self.mapVarid[i].varid))
          tb.playerInfo = {
            index = nil,
            uin = playerInfo.uin,
            name = playerInfo.name,
            value = var or 0
          }
        end
      end
    end
    return sysncData
  end
end

function RankingMgr:RunTasksGetCloudRanking(tasks, fn)
  self.runingTasks = tasks
  self.tasksCallback = fn
  local sfn
  
  function sfn(code, ret, varid, id)
    if code == ErrorCode.OK and ret and ret.data then
      if self.runingTasks[id] and ret.data.list then
        local data = {}
        for i = 1, #ret.data.list do
          data[i] = {
            uin = ret.data.list[i].uin,
            value = ret.data.list[i].value,
            name = ret.data.list[i].nickName
          }
        end
        self.mapRankingInfo[id] = {data = data}
        self.runingTasks[id] = nil
      end
      if next(self.runingTasks) == nil and self.tasksCallback then
        self.tasksCallback()
        self.tasksCallback = nil
      end
    elseif self.runingTasks[id] and self.runingTasks[id].testTime and self.runingTasks[id].testTime < 5 then
      self.runingTasks[id].testTime = self.runingTasks[id].testTime + 1
      self:GetCloudRanking(varid, sfn, self.runingTasks[id].sorttype, id)
    end
  end
  
  for id, cfg in pairs(tasks) do
    self:GetCloudRanking(cfg.varid, sfn, cfg.sorttype, id)
  end
end

function RankingMgr:GetCloudRanking(varid, fn, sorttype, id)
  if GameVmSeversList.TriggerHttp then
    local sort = 0
    if sorttype == MakRankSortType.Up then
      sort = 1
    end
    GameVmSeversList.TriggerHttp:BuiltinRank_GetRankData(tostring(varid), sort, 1, 50, function(code, ret)
      if fn then
        fn(code, ret, varid, id)
      end
    end)
  end
end

function RankingMgr:SyscAllPlayerData(difData, exceptUin)
  if self.playersInfo then
    for i = 1, #self.playersInfo do
      if self.playersInfo[i].uin ~= exceptUin then
        if difData then
          self:SendMsg(self.playersInfo[i].uin, difData)
        else
          self:SendAllData(self.playersInfo[i])
        end
      end
    end
  end
end

function RankingMgr:SendAllData(playerInfo)
  local data = {
    mapRankingInfo = self:GetMapRankingInfo(playerInfo),
    setting = {
      rankenable = RankSetData:GetRankEnable(),
      rankdata = RankSetData:GetRankInfo()
    }
  }
  if self.isHasSingleRanking then
    data.playersInfo = self.playersInfo
    data.teamInfo = self.teamInfo
  end
  self:SendMsg(playerInfo.uin, data)
end

function RankingMgr:SendMsg(playerId, data)
  if playerId == self.uin then
    if playerId ~= nil then
      self:ReceiveData(UgcDeepCopy(data))
    end
  else
    ScriptSupportTask:sendTaskToPlayer(playerId, SSTASKID.PLAYER_RANKING, data)
  end
end

function RankingMgr:GetAllPlayers()
  local array = {}
  if ClientCurGame then
    local size = ClientCurGame:requireArrayOfAllPlayers()
    local num = 0
    for i = 1, size do
      local player = ClientCurGame:getIthPlayerInArray(i - 1)
      if player then
        num = num + 1
        array[num] = player
      end
    end
  end
  return array
end

function RankingMgr:ReceiveData(data)
  self.isReceiveData = true
  if data.setting then
    self:ReceiveSettingData(data.setting)
  end
  if data.teamInfo then
    self:ReceiveTeamData(data.teamInfo)
  end
  if data.playersInfo then
    self:ReceiveRankingData(data.playersInfo)
  end
  if data.mapRankingInfo then
    self:ReceiveMapRankingData(data.mapRankingInfo)
  end
  local dif = {}
  dif.modify = data.modify
  dif.add = data.add
  dif.remove = data.remove
  self:ReceiveDifPlayerData(dif)
  self:ReBuildData()
  self:NotifyDataChange()
end

function RankingMgr:ReceiveSettingData(data)
  self.mapRankSet = data
end

function RankingMgr:ReceiveRankingData(data)
  self.receData.playersInfo = data
end

function RankingMgr:ReceiveMapRankingData(data)
  self.receData.mapRankingInfo = data
end

function RankingMgr:ReceiveTeamData(data)
  self.receData.teamInfo = data
end

function RankingMgr:GetUserInfo(uin)
  if self.receData.playersInfo then
    for i = 1, #self.receData.playersInfo do
      if self.receData.playersInfo[i].uin == uin then
        return self.receData.playersInfo[i]
      end
    end
  end
end

function RankingMgr:ReceiveDifPlayerData(data)
  if data.modify then
    for i = 1, #data.modify do
      local info = self:GetUserInfo(data.modify[i].uin)
      if info and info.value then
        for key, value in pairs(data.modify[i].value or {}) do
          info.value[key] = value
        end
      end
      if data.modify[i].teamId then
        info.teamId = data.modify[i].teamId
      end
    end
  end
  if data.add and self.receData.playersInfo then
    for index, value in ipairs(data.add) do
      table.insert(self.receData.playersInfo, value)
    end
  end
  if data.remove and self.receData.playersInfo then
    for j = 1, #data.remove do
      for i = 1, #self.receData.playersInfo do
        if self.receData.playersInfo[i].uin == data.remove[j] then
          table.remove(self.receData.playersInfo, i)
          break
        end
      end
    end
  end
end

function RankingMgr:ReBuildData()
  self.rankingData = {}
  local cfg = self:GetAllRankCfg()
  for _, value in ipairs(cfg) do
    local info = {}
    info.cfg = value
    if value.scope == MapRankScope.Cloud then
      if self.receData.mapRankingInfo and self.receData.mapRankingInfo[tostring(value.id)] then
        info.data = self.receData.mapRankingInfo[tostring(value.id)].data
        info.playerInfo = self.receData.mapRankingInfo[tostring(value.id)].playerInfo
      end
    elseif value.classify == MapRankClassify.Player then
      if self.receData.playersInfo then
        local data = {}
        for i = 1, #self.receData.playersInfo do
          local pd = {
            uin = self.receData.playersInfo[i].uin,
            name = self.receData.playersInfo[i].name,
            sortIndex = i
          }
          if self.receData.playersInfo[i].value then
            pd.value = self.receData.playersInfo[i].value[tostring(value.varid)] or 0
          end
          data[i] = pd
        end
        self:SortTab(data, value.sorttype)
        info.data = data
      end
    else
      local teamInfo = {}
      local data = {}
      local beginIndex = 1
      if self.receData.teamInfo and 1 < #self.receData.teamInfo and self.receData.teamInfo[1].id == 0 then
        beginIndex = 2
      end
      if value.content == MapRankType.Score then
        if self.receData.teamInfo then
          for i = beginIndex, #self.receData.teamInfo do
            local pd = {
              id = self.receData.teamInfo[i].id,
              name = self.receData.teamInfo[i].name,
              value = self.receData.teamInfo[i].score,
              sortIndex = i
            }
            table.insert(data, pd)
            teamInfo[pd.id] = pd
          end
        end
      elseif self.receData.teamInfo and self.receData.playersInfo then
        for i = beginIndex, #self.receData.teamInfo do
          local pd = {
            id = self.receData.teamInfo[i].id,
            name = self.receData.teamInfo[i].name,
            value = 0,
            sortIndex = i
          }
          teamInfo[pd.id] = pd
          table.insert(data, pd)
        end
        local teamId = 0
        for i = 1, #self.receData.playersInfo do
          if self.receData.playersInfo[i].value then
            teamId = self.receData.playersInfo[i].teamId
            if teamId and teamInfo[teamId] then
              teamInfo[teamId].value = teamInfo[teamId].value + (self.receData.playersInfo[i].value[tostring(value.varid)] or 0)
            end
          end
        end
      end
      self:SortTab(data, value.sorttype)
      if value.classify == MapRankClassify.All and self.receData.playersInfo then
        local teamId = 0
        for i = 1, #self.receData.playersInfo do
          local pd = {
            uin = self.receData.playersInfo[i].uin,
            name = self.receData.playersInfo[i].name,
            sortIndex = i
          }
          if self.receData.playersInfo[i].value then
            pd.value = self.receData.playersInfo[i].value[tostring(value.varid)] or 0
          end
          teamId = self.receData.playersInfo[i].teamId
          if teamId and teamInfo[teamId] then
            teamInfo[teamId].players = teamInfo[teamId].players or {}
            table.insert(teamInfo[teamId].players, pd)
          end
        end
        for _, tData in pairs(teamInfo) do
          if tData.players then
            self:SortTab(tData.players, value.sorttype)
          end
        end
      end
      info.data = data
    end
    table.insert(self.rankingData, info)
  end
end

function RankingMgr:SortTab(data, sortType)
  if data == nil or sortType == MakRankSortType.List then
    return
  end
  if sortType == MakRankSortType.Down then
    table.sort(data, function(a, b)
      if a and b then
        if a.value == b.value and a.sortIndex ~= nil and b.sortIndex ~= nil then
          return a.sortIndex < b.sortIndex
        end
        return a.value > b.value
      end
      return false
    end)
  elseif sortType == MakRankSortType.Up then
    table.sort(data, function(a, b)
      if a and b then
        if a.value == b.value and a.sortIndex ~= nil and b.sortIndex ~= nil then
          return a.sortIndex < b.sortIndex
        end
        return a.value < b.value
      end
      return false
    end)
  end
end

function RankingMgr:NotifyDataChange()
  local msgHandler = GetInst("UgcMsgHandler"):GetRank()
  msgHandler:dispatcher(RankDef.fresh_rank_data, {
    data = self:GetAllRankData(),
    rankenable = self:GetRankenable()
  })
end

function RankingMgr:GetAllRankData()
  return self.rankingData
end

function RankingMgr:GetAllRankCfg()
  if self.mapRankSet then
    return self.mapRankSet.rankdata
  else
    return RankSetData:GetRankInfo()
  end
end

function RankingMgr:GetRankenable()
  if self.mapRankSet then
    return self.mapRankSet.rankenable
  else
    return RankSetData:GetRankEnable()
  end
end

function RankingMgr:GetDatas()
  if self.isReceiveData then
    return {
      data = self:GetAllRankData(),
      rankenable = self:GetRankenable()
    }
  end
end

function RankingMgr:OnPlayerDefeatActor(param)
  if param.eventobjid then
    if not self.m_StatisData[MapRankType.Kill][param.eventobjid] then
      self.m_StatisData[MapRankType.Kill][param.eventobjid] = 0
    end
    self.m_StatisData[MapRankType.Kill][param.eventobjid] = self.m_StatisData[MapRankType.Kill][param.eventobjid] + 1
  end
end

function RankingMgr:OnPlayerDie(param)
  if param.eventobjid then
    if not self.m_StatisData[MapRankType.Die][param.eventobjid] then
      self.m_StatisData[MapRankType.Die][param.eventobjid] = 0
    end
    self.m_StatisData[MapRankType.Die][param.eventobjid] = self.m_StatisData[MapRankType.Die][param.eventobjid] + 1
  end
end

function RankingMgr:GetSpecialData(rType, playerid)
  if self.m_StatisData[rType] then
    return self.m_StatisData[rType][playerid] or 0
  end
end
