local TeamAction = ClassEx("TeamAction", ClassList.TestCaseBase)

function TeamAction:setTeamAttr()
  local flag = GameVM.Trigger.Team:setTeamAttr(1, TEAMATTR.SCORE, 23)
  self:Log("setTeamAttrState ", tostring(flag))
  self:SetIsSuccessEx(flag)
  local data = GameVM.Trigger.Team:getTeamAttr(1, TEAMATTR.SCORE)
  if data == 23 then
    self:Log("setTeamAttrState true")
  else
    self:Log("setTeamAttrState false")
    self:SetIsSuccessEx(false)
  end
end

function TeamAction:getTeamPlayers()
  local data = GameVM.Trigger.Team:getTeamPlayers(1)
  if data then
    self:Log("getTeamPlayersState true")
  else
    self:Log("getTeamPlayersState false")
    self:SetIsSuccessEx(false)
  end
end

function TeamAction:getTeamCreatures()
  local data = GameVM.Trigger.Team:getTeamCreatures(1)
  if data then
    self:Log("getTeamCreaturesState false")
    self:SetIsSuccessEx(false)
  else
    self:Log("getTeamCreaturesState true")
  end
end

function TeamAction:getNumTeam()
  local ret, number = GameVM.Team:getNumTeam()
  if ret == ErrorCode.OK and number == 3 then
    self:Log("getNumTeamState true")
  else
    self:Log("getNumTeamState false\227\128\130 \229\164\135\230\179\168\239\188\154 \229\191\133\233\161\187\229\156\168\233\156\128\232\166\129\232\174\190\231\189\174\233\152\159\228\188\141\230\149\176\233\135\1433\230\137\141\232\131\189\230\136\144\229\138\159")
    self:SetIsSuccessEx(false)
  end
end

function TeamAction:getTeamPlayerNum()
  local ret, number = GameVM.Team:getTeamPlayerNum(1)
  if ret == ErrorCode.OK and number == 1 then
    self:Log("getTeamPlayerNumState true")
  else
    self:Log("getTeamPlayerNumState false")
    self:SetIsSuccessEx(false)
  end
end

function TeamAction:getTeamPlayers()
  local ret, number, arr = GameVM.Team:getTeamPlayers(1)
  if ret == ErrorCode.OK and number == 1 then
    self:Log("getTeamPlayersState true")
  else
    self:Log("getTeamPlayersState false")
    self:SetIsSuccessEx(false)
  end
end

function TeamAction:randomTeamPlayer()
  local ret, playerid = GameVM.Team:randomTeamPlayer(1)
  if ret == ErrorCode.OK and playerid == self.playerid then
    self:Log("randomTeamPlayerState true")
  else
    self:Log("randomTeamPlayerState false")
    self:SetIsSuccessEx(false)
  end
end

function TeamAction:TeamScore()
  local ret = GameVM.Team:setTeamScore(1, 30)
  if ret == ErrorCode.OK then
    self:Log("setTeamScoreState true")
  else
    self:Log("setTeamScoreState false")
    self:SetIsSuccessEx(false)
  end
  local ret, score = GameVM.Team:getTeamScore(1)
  if ret == ErrorCode.OK and score == 30 then
    self:Log("getTeamScoreState true")
  else
    self:Log("getTeamScoreState false")
    self:SetIsSuccessEx(false)
  end
  local ret = GameVM.Team:addTeamScore(1, 20)
  local ret2, score = GameVM.Team:getTeamScore(1)
  if ret == ErrorCode.OK and score == 50 then
    self:Log("addTeamScoreState true")
  else
    self:Log("addTeamScoreState false")
    self:SetIsSuccessEx(false)
  end
end

function TeamAction:TeamResults()
  local ret = GameVM.Team:setTeamResults(1, 1)
  if ret == ErrorCode.OK then
    self:Log("setTeamResultsState true")
  else
    self:Log("setTeamResultsState false")
    self:SetIsSuccessEx(false)
  end
  local ret, teamresult = GameVM.Team:getTeamResults(1)
  if ret == ErrorCode.OK and teamresult == 1 then
    self:Log("getTeamResultsState true")
  else
    self:Log("getTeamResultsState false")
    self:SetIsSuccessEx(false)
  end
end

function TeamAction:TeamDieTimes()
  local ret1 = GameVM.Team:setTeamDieTimes(1, 10)
  if ret1 == ErrorCode.OK then
    self:Log("setTeamDieTimesState true")
  else
    self:Log("setTeamDieTimesState false\227\128\130 \229\164\135\230\179\168\239\188\154 \229\191\133\233\161\187\229\156\168\231\188\150\232\190\145\230\168\161\229\188\143\228\184\139\230\137\139\229\138\168\232\174\190\231\189\174\229\164\154\233\152\159\228\188\141\239\188\140\230\137\141\232\131\189\230\181\139\232\175\149\230\136\144\229\138\159")
    self:SetIsSuccessEx(false)
  end
  local ret2, times1 = GameVM.Team:getTeamDieTimes(1)
  if ret2 == ErrorCode.OK and times1 == 10 then
    self:Log("getTeamDieTimesState true")
  else
    self:Log("getTeamDieTimesState false")
    self:SetIsSuccessEx(false)
  end
  local ret3 = GameVM.Team:addTeamDieTimes(1)
  local ret4, times2 = GameVM.Team:getTeamDieTimes(1)
  if ret3 == ErrorCode.OK and times2 == 11 then
    self:Log("addTeamDieTimesState true")
  else
    self:Log("addTeamDieTimesState false")
    self:SetIsSuccessEx(false)
  end
end

function TeamAction:ChangeTeam()
  local ret5 = GameVM.Team:changePlayerTeam(self.playerid, 2)
  local ret6, teamid = GameVM.Player:getTeam(self.playerid)
  if teamid == 2 and ret5 == ErrorCode.OK then
    self:Log("changePlayerTeamState true")
  else
    self:Log("changePlayerTeamState false\227\128\130 \229\164\135\230\179\168\239\188\154 \229\191\133\233\161\187\229\156\168\231\188\150\232\190\145\230\168\161\229\188\143\228\184\139\230\137\139\229\138\168\232\174\190\231\189\174\229\164\154\233\152\159\228\188\141\239\188\140\230\137\141\232\131\189\230\181\139\232\175\149\230\136\144\229\138\159", teamid, ret5)
    self:SetIsSuccessEx(false)
  end
end

function TeamAction:OnStart()
  self.playerid = GameVM.Trigger.Player:getHost()
  local data = GameVM.Player:setTeam(self.playerid, 1)
  if data == ErrorCode.OK then
    self:setTeamAttr()
    self:getTeamPlayers()
    self:getTeamCreatures()
    self:getNumTeam()
    self:getTeamPlayerNum()
    self:getTeamPlayers()
    self:randomTeamPlayer()
    self:TeamScore()
    self:TeamResults()
    self:ChangeTeam()
    self:TeamDieTimes()
  end
end
