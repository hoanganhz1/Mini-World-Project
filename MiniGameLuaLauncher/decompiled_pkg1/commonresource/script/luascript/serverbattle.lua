IsCustomGameEnd = true
EnterSurviveGameInfo = {ReopenRoomInvitePlayers = nil}

function CloudVarDataRecover(playerid)
  MiniLog("lsj CloudVarDataRecover", playerid)
  local data = ScriptSupportSetting:readFile(tostring(playerid) .. ".var", true)
  local oldvalue = loadstring("return " .. data)()
  local libvarMgr = SSMgrResource and SSMgrResource:GetVarLibIns()
  local content = libvarMgr:PackContent(oldvalue, playerid) or ""
  local targetfile = tostring(playerid) .. ".pvar"
  zmqMgr_:SaveLibVarStrToFile(targetfile, content)
end

function StandaloneServer_InitOk()
  gFunc_SLOG("StandaloneServer_InitOk, client can connect now!")
  if zmqMgr_ and zmqMgr_.SetInitOk then
    zmqMgr_:SetInitOk()
  end
  if rentLuaEvent then
    rentLuaEvent("room_init_ok")
  end
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):EnterCloudServerWorld()
  end
end

function StandaloneServer_Enter()
  gFunc_SLOG("StandaloneServer_Enter 123")
  if CurWorld and CurWorld.isGameMakerRunMode and CurWorld:isGameMakerRunMode() and EnterSurviveGameInfo.NeedInvite and EnterSurviveGameInfo.ReopenRoomInvitePlayers then
    Log("call StandaloneServer_Enter 456")
    for i = 1, #EnterSurviveGameInfo.ReopenRoomInvitePlayers do
      local uin = EnterSurviveGameInfo.ReopenRoomInvitePlayers[i]
      Log("call StandaloneServer_Enter 789")
      ClientCurGame:InviteJoinRoom(uin, "load_end", "1238")
    end
    EnterSurviveGameInfo.ReopenRoomInvitePlayers = nil
    EnterSurviveGameInfo.NeedInvite = false
  end
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):EnterCloudServerWorld()
  end
end

function BattleFrameReopen()
  if EnterSurviveGameInfo.ReopenRoomInvitePlayers ~= nil then
    return
  end
  EnterSurviveGameInfo.NeedInvite = false
  EnterSurviveGameInfo.ReopenRoomInvitePlayers = {}
  local num = ClientCurGame:getNumPlayerBriefInfo()
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if briefInfo ~= nil then
      table.insert(EnterSurviveGameInfo.ReopenRoomInvitePlayers, briefInfo.uin)
    end
  end
  print("kekeke ReopenRoomInvitePlayers", EnterSurviveGameInfo.ReopenRoomInvitePlayers)
  for i = 1, #EnterSurviveGameInfo.ReopenRoomInvitePlayers do
    local uin = EnterSurviveGameInfo.ReopenRoomInvitePlayers[i]
    ClientCurGame:InviteJoinRoom(uin, "load_begin", "1238")
  end
  EnterSurviveGameInfo.NeedInvite = true
  if GetClientInfo():GetClientVersion() < 5888 then
    GetClientGameManagerPtr():gotoGame("StandaloneServer", true)
  else
    GetClientGameManagerPtr():gotoGame("StandaloneServer", MULTI_RELOAD)
  end
  IsCustomGameEnd = false
end

function UpdateBattleEndInfo(gametime)
  if gametime == 0 then
    if GetInst("BattleReportDataSys") then
      GetInst("BattleReportDataSys"):SysReportData()
    end
    IsCustomGameEnd = true
  end
end

function UpdateBattleInfo(stage, gametime)
  if (stage == 4 or IsCustomGameEnd) and gametime == 0 then
    BattleFrameReopen()
  end
end

function BattleFrame_OnEvent(arg1, stage_, gametime_)
  if arg1 == "GE_CUSTOMGAME_STAGE" and stage_ and gametime_ then
    if stage_ == 4 then
      threadpool:work(function()
        threadpool:wait(0.1)
        threadpool:wait(0.1)
        UpdateBattleEndInfo(gametime_)
      end)
    end
    return
  end
end
