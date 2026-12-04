local this = Class("activity_whole_create_service")
local activityName = "quanming_creation_festival"

function this:ReqCurrentSeasonId()
  local reqAddPath = UrlPath:GetAddress(UrlPathConf.WholeCreateCurrentSeason)
  ns_http.func.rpc_string_raw(reqAddPath, function(...)
    self:OnGetCurrentSeasonId(...)
  end)
end

function this:OnGetCurrentSeasonId(retStr)
  print("OnGetCurrentSeasonId", retStr)
  local ret = json2table(retStr)
  if ret.code == ErrorCode.OK and ret.data and ret.data[1] then
    activity_whole_create_cfg.seasonId = ret.data[1].id
    self:ReqMapList()
    self:ReqRewardCfg()
    self:ReqVoteRank()
  else
    print("OnGetCurrentSeasonId error", retStr)
    ShowGameTips(retStr)
  end
end

function this:ReqMapList()
  local reqAddPath = UrlPath:GetAddress(UrlPathConf.WholeCreateMapList)
  local extParam = {
    division = activity_whole_create_cfg.division,
    seasonId = activity_whole_create_cfg.seasonId,
    uid = AccountManager:getUin()
  }
  reqAddPath = reqAddPath .. "?" .. httpServer:GetParamStrEncode(extParam)
  ns_http.func.rpc_string_raw(reqAddPath, function(...)
    self:OnGetMapList(...)
  end)
end

function this:OnGetMapList(retStr)
  print("invoke OnGetMapList", retStr)
  local ret = json2table(retStr)
  if ret.code == ErrorCode.OK then
    self:SortMapId(ret.data)
    local eventMgr = GetInst("eventMgr")
    eventMgr:dispatch(EnumGameEvent.WholeCreate_OnGetMapListId)
  else
    print("OnGetMapList error", retStr)
    ShowGameTips(retStr)
  end
end

function this:SortMapId(mapTable)
  local currentGetMapTable = mapTable
  local lastMapTable = activity_whole_create_cfg.mapIdInfo
  local currentMapInfo = {}
  local lastMapInfo = {}
  local retTable = {}
  for i, currentMap in ipairs(currentGetMapTable) do
    if tonumber(currentMap.mapId) == tonumber(activity_whole_create_cfg.tipMapId) then
      table.insert(retTable, currentMap)
    else
      table.insert(lastMapInfo, currentMap)
      currentMapInfo[currentMap.wid] = {
        map = currentMap,
        index = #lastMapInfo
      }
    end
  end
  for i, lastMap in ipairs(lastMapTable) do
    if currentMapInfo[lastMap.wid] then
      table.insert(retTable, currentMapInfo[lastMap.wid].map)
      table.remove(lastMapInfo, currentMapInfo[lastMap.wid].index)
    end
  end
  for i, v in ipairs(lastMapInfo) do
    table.insert(retTable, v)
  end
  activity_whole_create_cfg.mapIdInfo = retTable
end

function this:ReqRewardCfg()
  local reqAddPath = UrlPath:GetAddress(UrlPathConf.WholeCreateRewardCfg)
  local extParam = {
    activityId = activity_whole_create_cfg.seasonId
  }
  reqAddPath = reqAddPath .. "?" .. httpServer:GetParamStrEncode(extParam)
  ns_http.func.rpc_string_raw(reqAddPath, function(...)
    self:OnGetRewardCfg(...)
  end)
end

function this:OnGetRewardCfg(retStr)
  print("OnGetRewardCfg", retStr)
  local ret = json2table(retStr)
  if ret.code == ErrorCode.OK then
    activity_whole_create_cfg.rewardCfg = ret.data
    local eventMgr = GetInst("eventMgr")
    eventMgr:dispatch(EnumGameEvent.WholeCreate_OnGetRewardCfg)
  else
    print("OnGetRewardCfg error", retStr)
    ShowGameTips(retStr)
  end
end

function this:ReqVoteRank()
  local reqAddPath = UrlPath:GetAddress(UrlPathConf.WholeCreateVoteRank)
  local extParam = {
    division = activity_whole_create_cfg.division,
    seasonId = activity_whole_create_cfg.seasonId
  }
  reqAddPath = reqAddPath .. "?" .. httpServer:GetParamStrEncode(extParam)
  ns_http.func.rpc_string_raw(reqAddPath, function(...)
    self:OnGetVoteRank(...)
  end)
end

function this:OnGetVoteRank(retStr)
  print("OnGetVoteRank", retStr)
  local ret = json2table(retStr)
  if ret.code == ErrorCode.OK then
    local retInfo = {}
    for i = 1, 20 do
      if ret.data[i] then
        table.insert(retInfo, ret.data[i])
      else
        break
      end
    end
    ret.data = retInfo
    activity_whole_create_cfg.voteRank = ret.data
    local uins = {}
    for i, v in ipairs(ret.data) do
      table.insert(uins, v.uid)
    end
    self:GetPlayerInfo(uins)
  else
    print("OnGetRewardCfg error", retStr)
    ShowGameTips(retStr)
  end
end

function this:GetPlayerInfo(uins)
  self.reqPlayerUin = uins
  self.getPlayerInfo = {}
  self:OnGetPlayerInfo()
end

function this:ReqPlayerInfo(uin)
  t_exhibition:GetPlayerProfileByUin(uin, function(ret)
    self:OnGetPlayerInfo(ret)
  end)
end

function this:OnGetPlayerInfo(ret)
  print("OnGetPlayerInfo", ret)
  if ret and ret and ret.ret == 0 then
    local t_exhibition = _G.t_exhibition
    if ret.profile and ret.profile.black_stat == 2 then
      local reqIndex = #self.getPlayerInfo + 1
      table.remove(self.reqPlayerUin, reqIndex)
      table.remove(activity_whole_create_cfg.voteRank, reqIndex)
      self:ReqPlayerInfo(self.reqPlayerUin[reqIndex])
    end
    t_exhibition.uin = ret.profile.uin
    t_exhibition.setRetToPool(ret)
    if ret.profile then
      local RoleInfo = ret.profile
      local reqIndex = #self.getPlayerInfo + 1
      if tostring(RoleInfo.uin) == tostring(self.reqPlayerUin[reqIndex]) then
        table.insert(self.getPlayerInfo, RoleInfo)
      end
    end
  end
  if #self.getPlayerInfo >= #self.reqPlayerUin then
    print("get player info complete", self.getPlayerInfo)
    activity_whole_create_cfg.roleInfo = self.getPlayerInfo
    local eventMgr = GetInst("eventMgr")
    eventMgr:dispatch(EnumGameEvent.WholeCreate_OnGetVoteRank)
  else
    if #self.getPlayerInfo >= 3 then
      local eventMgr = GetInst("eventMgr")
      eventMgr:dispatch(EnumGameEvent.WholeCreate_OnGetVoteRank)
    end
    local reqIndex = #self.getPlayerInfo + 1
    self:ReqPlayerInfo(self.reqPlayerUin[reqIndex])
  end
end

function this:ReqUpVote(wid)
  local reqAddPath = UrlPath:GetAddress(UrlPathConf.WholeCreateUpVote)
  reqAddPath = string.format(reqAddPath, activity_whole_create_cfg.division)
  local extParam = {
    jsonStr = self:getUpVoteJson(wid)
  }
  reqAddPath = reqAddPath .. "?" .. httpServer:GetParamStrEncode(extParam)
  ns_http.func.rpc_string_raw(reqAddPath, function(...)
    self:OnGetUpVote(...)
  end)
end

function this:OnGetUpVote(retStr)
  print("OnGetUpVote", retStr)
  local ret = json2table(retStr)
  if ret.code == ErrorCode.OK then
    self:ReqMapList()
    self:ReqVoteRank()
    local taskMgr = GetInst("UserTaskTriggerManager")
    taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_WholeCreateVote, -1, 1, nil, nil, true)
  elseif ret.code == 140 then
    ShowGameTips(GetS(55247))
    taskService:RefreshTaskStatus(activityName)
  else
    ShowGameTips(retStr)
    taskService:RefreshTaskStatus(activityName)
  end
end

function this:getUpVoteJson(wid)
  local conn = AccountManager.conn
  local ret = {
    identity = {
      uid = AccountManager:getUin(),
      time = getServerNow(),
      sign = conn.sign
    },
    wid = wid,
    type = activity_whole_create_cfg.upVoteType,
    timestamp = getServerNow()
  }
  return table2json(ret)
end

function this:ReqCfg()
  local reqAddPath = UrlPath:GetAddress(UrlPathConf.WholeCreateGetCfg)
  ns_http.func.rpc_string_raw(reqAddPath, function(...)
    self:OnGetCfg(...)
  end)
end

function this:OnGetCfg(retStr)
  print("OnGetUpVote", retStr)
  local ret = json2table(retStr)
  if ret.code == ErrorCode.OK then
    local mgr = ClassList.activityWholeCreateMgr:GetInst()
    mgr:OnGetCfg(ret.data)
    mgr:DownLoadImg()
    local eventMgr = GetInst("eventMgr")
    eventMgr:dispatch(EnumGameEvent.WholeCreate_OnGetVoteCfg)
  else
    ShowGameTips(retStr)
  end
end

_G.activity_whole_create_service = this:new()
