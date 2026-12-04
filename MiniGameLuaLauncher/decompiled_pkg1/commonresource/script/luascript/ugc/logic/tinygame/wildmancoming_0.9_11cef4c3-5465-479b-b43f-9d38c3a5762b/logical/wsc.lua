function human_win()
  ClientCurGame:sendChat(GetS(8023), 1)
  
  ClientCurGame:setTeamScore(2, 1)
  ClientCurGame:setTeamScore(1, 0)
  ClientCurGame:setTeamResults(1, 2)
  ClientCurGame:setTeamResults(2, 1)
  ClientCurGame:setPlayersResults(1, 2)
  ClientCurGame:setPlayersResults(2, 1)
end

function zombie_win()
  ClientCurGame:sendChat(GetS(8024), 1)
  ClientCurGame:setTeamScore(2, 0)
  ClientCurGame:setTeamScore(1, 1)
  ClientCurGame:setTeamResults(1, 1)
  ClientCurGame:setTeamResults(2, 2)
  ClientCurGame:setPlayersResults(1, 1)
  ClientCurGame:setPlayersResults(2, 2)
end

function wes_gamestart()
  local team2 = ClientCurGame:getNumPlayers(2)
  if team2 <= 1 then
    return 0
  end
  if 0 < team2 then
    ClientCurGame:setTeamScore(2, team2)
  end
  local player = ClientCurGame:getRandomPlayer(2)
  if player == nil then
    return 0
  end
  player:kill()
  local info = player:getNickname() .. GetS(8025)
  ClientCurGame:sendChat(info, 1)
  return 1
end

function wes_player_die(player, killedby)
  ClientCurGame:changePlayerTeam(player:getUin(), 1)
  if player:getUin() == AccountManager:getUin() then
    OnChangeTeam()
  end
  local info2 = player:getNickname() .. GetS(8026)
  ClientCurGame:sendChat(info2, 1)
  return 1
end

function wes_player_revive(player)
  local uin = player:getUin()
  threadpool:work(function()
    threadpool:wait(0.1)
    threadpool:work(function()
      local tplayer = WorldMgr:getPlayerByUin(uin)
      if tplayer then
        tplayer:getLivingAttrib():clearBuff()
        tplayer:getLivingAttrib():addBuff(1002, 1)
        tplayer:getLivingAttrib():addBuff(1010, 1)
      end
    end)
  end)
  return 1
end

function wes_gamerun()
  local team1 = ClientCurGame:getNumPlayers(1, 1)
  local team2 = ClientCurGame:getNumPlayers(2, 1)
  if 0 < team1 then
    ClientCurGame:setTeamScore(1, team1)
  end
  if 0 < team2 then
    ClientCurGame:setTeamScore(2, team2)
  end
  if 1 >= ClientCurGame:getNumPlayers(1) + ClientCurGame:getNumPlayers(2) then
    return 0
  end
  if team2 == 0 then
    zombie_win()
    return 1
  end
  if team1 + ClientCurGame:getNumPlayers(1, 0) == 0 then
    human_win()
    return 1
  end
  return 0
end

function wes_game_timeover()
  local sur = ClientCurGame:getNumPlayers(2, 1)
  if 0 < sur then
    human_win()
  else
    zombie_win()
  end
end

function wes_enter_teamid(player)
  return 2
end
