local GameSettlementGData = Class("GameSettlementGData")
local instance

function GameSettlementGData:GetInst()
  if instance == nil then
    instance = ClassList.GameSettlementGData.instance()
    instance:AfterInit()
  end
  return instance
end

local function CreatePlayer(uin, teamid, score, nickname)
  return {
    uin = uin or 1000031780,
    model = 0,
    skinid = 97,
    frameid = 1,
    cgamevar = {
      [0] = score or 0,
      [1] = 1
    },
    teamid = teamid or 1,
    customjson = "",
    geniuslv = 0,
    nickname = nickname or "player:" .. uin,
    isHost = true
  }
end

local function getMyBriefDebugData()
  return CreatePlayer(1000031781, 1, 14, "me")
end

local function getDebugData(idx)
  local list = {}
  table.insert(list, CreatePlayer(1000031782, 2, 24, "p1"))
  table.insert(list, CreatePlayer(1000031783, 2, 6, "p2"))
  table.insert(list, CreatePlayer(1000031784, 3, 3, "p3"))
  table.insert(list, CreatePlayer(1000031785, 3, 15, "p4"))
  return list
end

function GameSettlementGData:AfterInit()
  self.uin_list = {}
  self.playmate_infos = {}
  self.playmate_infos_ex = {}
  self.t_WinPlayerInfo = {}
  self.t_DefeatPlayerInfo = {}
  self.AchieveDataList = {}
  self.giveMeLikeUin = {}
  self.autoGoToMainMenuTime = 0
  self.likeInfos = {}
  self.hasBeInvite = false
  AccountManager.service:listento("gamesettle.give_a_like", function(uin, data)
    print("qiwi service:listento", data)
    if not data then
      return
    end
    if getServerTime() - data.curGameEndTime > 60 then
      return
    end
    self:CacheGiveLikeData(data)
    SandboxLua.eventDispatcher:Emit(nil, "GAME_SETTLEMENT_GIVE_A_LIKE", MNSandbox.SandboxContext())
  end)
end

function GameSettlementGData:Reset()
  self.uin_list = {}
  self.playmate_infos = {}
  self.playmate_infos_ex = {}
  self.t_WinPlayerInfo = {}
  self.t_DefeatPlayerInfo = {}
  self.AchieveDataList = {}
  self.likeInfos = {}
  self.hasBeInvite = false
  self.autoGoToMainMenuTime = 0
end

function GameSettlementGData:SortPlaymateEXByTeamAndScore()
  local myBriefInfo = self.playmate_infos[#self.playmate_infos]
  if myBriefInfo then
    local myTeamList = {}
    local otherTeamList = {}
    for k, briefInfo in pairs(self.playmate_infos) do
      if briefInfo.uin ~= myBriefInfo.uin then
        if briefInfo.teamid == myBriefInfo.teamid then
          table.insert(myTeamList, briefInfo)
        else
          table.insert(otherTeamList, briefInfo)
        end
      end
    end
    table.sort(myTeamList, function(a, b)
      return LuaInterface:band(a.cgamevar[0], 16777215) > LuaInterface:band(b.cgamevar[0], 16777215)
    end)
    table.sort(otherTeamList, function(a, b)
      return LuaInterface:band(a.cgamevar[0], 16777215) > LuaInterface:band(b.cgamevar[0], 16777215)
    end)
    table.sort(otherTeamList, function(a, b)
      if a.teamid < b.teamid then
        return true
      end
    end)
    self.playmate_infos_ex = {}
    table.insert(self.playmate_infos_ex, myBriefInfo)
    for i = 1, #myTeamList do
      table.insert(self.playmate_infos_ex, myTeamList[i])
    end
    for i = 1, #otherTeamList do
      table.insert(self.playmate_infos_ex, otherTeamList[i])
    end
  end
end

function GameSettlementGData:SortPlaymateByScore()
  table.sort(self.playmate_infos, function(a, b)
    if GetClientInfo():GetClientVersion() < 5888 then
      return a.cgamevar[0] > b.cgamevar[0]
    else
      return LuaInterface:band(a.cgamevar[0], 16777215) > LuaInterface:band(b.cgamevar[0], 16777215)
    end
  end)
end

function GameSettlementGData:InitAllPlayerData(fast_run_flag)
  local teamNum = 0
  local num = 0
  local myBriefInfo
  if fast_run_flag then
    local debugCfg = {
      teamNum = 3,
      briefNum = #getDebugData(),
      isInGame = true
    }
    teamNum = debugCfg.teamNum
    num = debugCfg.briefNum
    for i = 1, num do
      local briefInfo = getDebugData()[i]
      if briefInfo ~= nil then
        table.insert(self.playmate_infos, briefInfo)
        table.insert(self.uin_list, briefInfo.uin)
      end
    end
    myBriefInfo = getMyBriefDebugData()
  else
    teamNum = ClientCurGame:getNumTeam()
    num = ClientCurGame:getNumPlayerBriefInfo()
    for i = 1, num do
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      if briefInfo ~= nil then
        table.insert(self.playmate_infos, briefInfo)
        table.insert(self.uin_list, briefInfo.uin)
      end
    end
    myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  end
  if myBriefInfo ~= nil then
    table.insert(self.playmate_infos, myBriefInfo)
    table.insert(self.uin_list, myBriefInfo.uin)
  end
  self:SortPlaymateEXByTeamAndScore()
  self:SortPlaymateByScore()
  if teamNum <= 1 then
    local totalNum = 0
    local t_Defeat = {}
    for i = 1, #self.playmate_infos do
      local result = GetPlayerGameResult(self.playmate_infos[i])
      if totalNum < 6 and result == 1 then
        table.insert(self.t_WinPlayerInfo, self.playmate_infos[i])
        totalNum = totalNum + 1
      end
      if result == 2 or result == 3 then
        table.insert(t_Defeat, self.playmate_infos[i])
      end
    end
    local showDefeatNum = 6 - totalNum
    for i = 1, showDefeatNum do
      table.insert(self.t_DefeatPlayerInfo, t_Defeat[i])
    end
    if #self.t_WinPlayerInfo == 0 and #self.t_DefeatPlayerInfo == 0 then
      for i = 1, 6 do
        if i <= #self.playmate_infos then
          table.insert(self.t_WinPlayerInfo, self.playmate_infos[i])
        end
      end
    end
  else
    local t_Defeat = {}
    for i = 1, #self.playmate_infos do
      local playmateInfo = self.playmate_infos[i]
      local result = GetPlayerGameResult(playmateInfo)
      if result == 1 then
        table.insert(self.t_WinPlayerInfo, playmateInfo)
      elseif result == 2 or result == 3 then
        table.insert(t_Defeat, playmateInfo)
      end
    end
    if num <= 6 then
      local showDefeatNum = 6 - #self.t_WinPlayerInfo
      for i = 1, showDefeatNum do
        table.insert(self.t_DefeatPlayerInfo, t_Defeat[i])
      end
      table.sort(self.t_DefeatPlayerInfo, function(a, b)
        return a.teamid < b.teamid
      end)
    end
  end
end

function GameSettlementGData:GetAchiveDataByUin(uin)
  return self.AchieveDataList[uin]
end

function GameSettlementGData:GetAllAchiveDatas()
  return self.AchieveDataList
end

function GameSettlementGData:RespUseAchieveByUinlist(ret)
  if not MiniUI_GameSettlement.IsShown() then
    return
  end
  print("PEC_EndBattleAchievePanel:RespUseAchieveByUinlist()", ret)
  if ret and ret.ret == 0 then
    for k, v in pairs(ret.data) do
      self.AchieveDataList[v.uin] = v.used_achieve
    end
    SandboxLua.eventDispatcher:Emit(nil, "MAIN_SETTLE_UPDATE_ACHIVEMENT", MNSandbox.SandboxContext())
  end
end

function GameSettlementGData:ReqUseAchieveByUinlist()
  local achieveCanShow = UIAchievementMgr:AchieveModuleCanShow()
  if achieveCanShow == false then
    return
  end
  if self.uin_list == nil or next(self.uin_list) == nil then
    return
  end
  local uinStr = ""
  local num = #self.uin_list
  for i = 1, num do
    if i == num then
      uinStr = uinStr .. self.uin_list[i]
    else
      uinStr = uinStr .. self.uin_list[i] .. ","
    end
  end
  local url_ = g_http_common .. "/miniw/achieve?act=query_others_achieve_task&op_uin=" .. uinStr .. "&" .. http_getS1()
  ns_http.func.rpc(url_, function(ret)
    self:RespUseAchieveByUinlist(ret)
  end, nil, nil, true)
end

function GameSettlementGData:SetAutoGoToMainMenuTime(time)
  self.autoGoToMainMenuTime = time
end

function GameSettlementGData:GetAutoGoToMainMenuTime()
  return self.autoGoToMainMenuTime
end

function GameSettlementGData:GetPlaymateInfo()
  return self.playmate_infos
end

function GameSettlementGData:GetWinPlayerInfo()
  return self.t_WinPlayerInfo
end

function GameSettlementGData:GetDefeatPlayerInfo()
  return self.t_DefeatPlayerInfo
end

function GameSettlementGData:GetBriefInfo(idx)
  return self.playmate_infos[idx]
end

function GameSettlementGData:GetBriefInfoEx(idx)
  return self.playmate_infos_ex[idx]
end

function GameSettlementGData:CacheGiveLikeData(params)
  for k, v in pairs(params) do
    self.likeInfos[k] = v
  end
  self:AddLikeCount(params.to_uin)
  if params.to_uin == AccountManager:getUin() then
    self.giveMeLikeUin[params.from_uin] = params.from_uin
  end
end

function GameSettlementGData:GetStrUins()
  local str = ""
  for index, uin in pairs(self.uin_list) do
    str = str .. uin
    if index + 1 <= #self.uin_list then
      str = str .. ","
    end
  end
  return str
end

function GameSettlementGData:ReqGiveALike(params)
  local strUins = self:GetStrUins()
  print("qiwi ", AccountManager:getUin(), "ReqGiveALike", strUins)
  AccountManager:routemore("gamesettle.give_a_like", strUins, params)
end

function GameSettlementGData:GetLikeCount(uin)
  if not self.likeInfos.mapLikeCount then
    self.likeInfos.mapLikeCount = {}
  end
  return self.likeInfos.mapLikeCount[uin] or 0
end

function GameSettlementGData:AddLikeCount(uin)
  if not self.likeInfos.mapLikeCount then
    self.likeInfos.mapLikeCount = {}
  end
  if not self.likeInfos.mapLikeCount[uin] then
    self.likeInfos.mapLikeCount[uin] = 0
  end
  self.likeInfos.mapLikeCount[uin] = self.likeInfos.mapLikeCount[uin] + 1
end

function GameSettlementGData:GetLikeDatas()
  return self.likeInfos
end

function GameSettlementGData:IsPlayerGiveLikeToMe(uin)
  return self.giveMeLikeUin[uin]
end

function GameSettlementGData:SetBeInvite(bInvite)
  self.hasBeInvite = bInvite
end

function GameSettlementGData:IsBeInvited()
  return self.hasBeInvite
end
