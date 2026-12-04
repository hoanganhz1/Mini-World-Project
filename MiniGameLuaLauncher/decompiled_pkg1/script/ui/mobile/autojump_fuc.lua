t_autojump_service = {
  autotype = "",
  scheme_json = "",
  deeplink = {},
  play_together = {
    anchorUin = 0,
    password = "",
    type = "",
    csroomid = 0,
    clientVer = "",
    isLoginRoomServer = false,
    isRoomOwner = false,
    worldId = 1,
    GuestInCollaborationModeArr = {},
    LoginRoomServer = function()
      print("kekeke play_together LoginRoomServer")
      t_autojump_service.checkScheme()
      if GetClientInfo():isMobile() and CheckHasCrackTools() then
        if t_autojump_service.play_together.anchorUin > 0 then
          t_autojump_service.play_together.OnRespPlayTogether("has_crack_tools")
        end
        return
      end
      if AccountManager:isFreeze() then
        if t_autojump_service.play_together.anchorUin > 0 then
          t_autojump_service.play_together.OnRespPlayTogether("uin_is_freeze")
        end
        return
      end
      local homeWorldId = gFunc_GetHomeGardenWorldIDByUin(t_autojump_service.play_together.anchorUin or 0)
      if homeWorldId == t_autojump_service.play_together.worldId then
        EnterFriendHomeMap(t_autojump_service.play_together.anchorUin, t_autojump_service.play_together.password)
        return
      end
      if t_autojump_service.play_together.csroomid and 0 < t_autojump_service.play_together.csroomid then
        AccountManager:logoutRoomServer()
        local uin = t_autojump_service.play_together.anchorUin
        local room_id = t_autojump_service.play_together.csroomid
        local pw = t_autojump_service.play_together.password
        local roomVer = GetClientInfo():clientVersionFromStr(t_autojump_service.play_together.clientVer or "")
        AccountManager:loginRoomServer(false)
        roomVer = math.floor(roomVer / 256)
        if not t_autojump_service.play_together.isLoginRoomServer and RentPermitCtrl:EnterInviteRoom(uin, room_id, pw, roomVer) then
          t_autojump_service.play_together.isLoginRoomServer = true
        end
      else
        AccountManager:logoutRoomServer()
        RequestLoginRoomServer()
        MultiplayerLobbyFrameRoom()
      end
    end,
    OnRespLoginRoomServer = function(ret, detailreason)
      print("kekeke play_together OnRespLoginRoomServer")
      if ret == 3 then
        getglobal("LoadLoopFrame"):Hide()
        local homeWorldId = gFunc_GetHomeGardenWorldIDByUin(t_autojump_service.play_together.anchorUin or 0)
        if homeWorldId == t_autojump_service.play_together.worldId and EnterHomeLandInfo and HomeLandInterativeStep and EnterHomeLandInfo.step == HomeLandInterativeStep.CHECK_FOR_ROOM_CLIENT then
          EnterHomeLandInfo.step = HomeLandInterativeStep.GET_ROOM_DESC
          AccountManager:requestManorRoomInfoByUin(EnterHomeLandInfo.uin)
          return
        end
        t_autojump_service.play_together.SeachRoom()
      elseif ret == 5 then
        if not ClientCurGame:isInGame() then
          t_autojump_service.play_together.OnRespPlayTogether("rs_connect_fail")
        end
      elseif ret == 9 then
        local homeWorldId = gFunc_GetHomeGardenWorldIDByUin(t_autojump_service.play_together.anchorUin or 0)
        if homeWorldId == t_autojump_service.play_together.worldId and EnterHomeLandInfo and HomeLandInterativeStep and EnterHomeLandInfo.step == HomeLandInterativeStep.CONNECT_WORLD then
          if IsInHomeLandMap() then
            ExitHomeLandAndTurnToNextOperate()
          else
            HomeLandJoinWorld()
          end
          t_autojump_service.play_together.OnRespPlayTogether("success")
          return
        end
        if not AccountManager:requestJoinWorld() then
          t_autojump_service.play_together.OnRespPlayTogether("rs_connect_fail")
          return
        end
        t_autojump_service.play_together.OnRespPlayTogether("success")
        UIFrameMgr:hideAllFrame()
        ShowLoadingFrame()
        if EnterRoomType == GTSurviveGame then
          StatisticsTools:gameEvent("EnterSurviveWNum")
        elseif EnterRoomType == GTCreativeGame then
          StatisticsTools:gameEvent("EnterCreateWNum")
        elseif EnterRoomType == GTGameMakerGame then
          StatisticsTools:gameEvent("EnterGameMakerWNum")
        end
        StatisticsTools:gameEvent("EnterRoomNum")
        if GetInst("ComeBackSysConfig"):IsNeedReportEvent(4) then
          GetInst("ComeBackSysConfig"):RequestEvent(4)
        end
        local roomDesc = AccountManager:getIthRoom(CurChooseRoomIdx - 1)
        local gamelabel = roomDesc and roomDesc.gamelabel or 0
        local statisticsParam = GetRoomParamByRoomDesc(roomDesc)
        StatisticsTools:joinRoom(IsLanRoom, gamelabel, SAID_JoinRoomEx, statisticsParam.roomID, statisticsParam.roomType, statisticsParam.roomOwnner)
        reportGameJoinCall(1, roomDesc)
        ReportGameJoinLoadCall(1, roomDesc)
        if roomDesc and roomDesc.map_type then
          local cid = tostring(roomDesc.map_type)
          newlobby_SaveMapHistory(cid)
        end
      elseif ret == 10 then
        t_autojump_service.play_together.OnRespPlayTogether("rs_connect_full")
      elseif ret == 11 then
        t_autojump_service.play_together.OnRespPlayTogether("rs_pw_fail")
      elseif ret == 12 then
        t_autojump_service.play_together.OnRespPlayTogether("rs_connect_close")
      elseif ret == 13 then
        t_autojump_service.play_together.OnRespPlayTogether("rs_connect_other_fail", detailreason)
      elseif ret == 14 then
        t_autojump_service.play_together.OnRespPlayTogether("rs_connect_room_lock")
      else
        t_autojump_service.play_together.OnRespPlayTogether("rs_connect_fail")
      end
    end,
    SeachRoom = function()
      print("kekeke play_together SeachRoom")
      CancelAllDownloadingThumbnails()
      if not AccountManager:requestRoomListByUin(t_autojump_service.play_together.anchorUin) then
        t_autojump_service.play_together.OnRespPlayTogether("search_room_fail")
      else
        SetCurRoomListType("Search")
      end
    end,
    OnRespSeachRoom = function(ret, failReason, genid)
      LogGameEvent("OnRespSeachRoom ret=", ret, ",failReason=", failReason, ",genid=", genid)
      if ret == 1 then
        CurGetRoomNum = 0
        CurChooseRoomIdx = 1
        t_autojump_service.play_together.JoinRoom()
      elseif ret == 2 then
        t_autojump_service.play_together.OnRespPlayTogether("no_create_room")
      end
      if ret ~= 1 then
        RemoveReportParams()
      end
    end,
    JoinRoom = function()
      local curVersion = GetClientInfo():GetClientVersion()
      local roomDesc = AccountManager:getIthRoom(CurChooseRoomIdx - 1)
      if roomDesc == nil then
        t_autojump_service.play_together.OnRespPlayTogether("room_info_exception")
        return
      end
      local t_extra = JSON:decode(roomDesc.extraData)
      if t_extra then
        local myVer = math.floor(curVersion / 256)
        local roomVer = math.floor(GetClientInfo():clientVersionFromStr(t_extra.version) / 256)
        if myVer ~= roomVer then
          t_autojump_service.play_together.OnRespPlayTogether("version_mismatch")
          return
        end
      end
      if t_autojump_service.play_together.type == "scanedjoinroom" and not t_autojump_service.play_together.isRoomOwner and t_autojump_service.play_together.password ~= "" then
        getglobal("LoadLoopFrame3"):Hide()
        getglobal("LinkRoomPassWordFrame"):Show()
        ns_ma.ma_play_map_set_enter({where = "join_room3"})
      else
        StatisticsTools:joinRoom(IsLanRoom, roomDesc.gamelabel)
        DeveloperFromOwid = roomDesc.map_type
        g_ScreenshotShareRoomDesc = roomDesc
        if AccountManager:requestConnectWorld(roomDesc.owneruin, t_autojump_service.play_together.password, roomDesc.regionIp, roomDesc.maxplayers) then
          MapRewardClass:SetMapsReward(roomDesc.map_type)
          EnterRoomType = roomDesc.gametype
          LoginRoomClientIp = roomDesc.regionIp
          WWW_ma_multigame()
          if t_autojump_service.play_together.type == "scanedjoinroom" then
            ns_ma.ma_play_map_set_enter({where = "join_room3"})
          else
            ns_ma.ma_play_map_set_enter({where = "join_room2"})
          end
          if BattlePassEventReportB then
            BattlePassEventReportB("mulgame")
          end
          if GetInst("FPADataManager") and GetInst("FPADataManager").TaskAccomplishReported then
            GetInst("FPADataManager"):TaskAccomplishReported(GetInst("FPADataManager"):GetEnum("TASK_TYPE").JOIN_ONLINE)
          end
        else
          t_autojump_service.play_together.OnRespPlayTogether("connect_world_fail")
        end
      end
    end,
    OnRespPlayTogether = function(ret, detailreason)
      print("kekeke play_together OnRespPlayTogether", ret, t_autojump_service.play_together.type)
      getglobal("LoadLoopFrame3"):Hide()
      t_autojump_service.play_together.anchorUin = 0
      t_autojump_service.play_together.password = ""
      if ret == "success" then
        ClearGameTips()
      else
        if ret == "login_fail" then
          ShowGameTips(GetS(1073), 3)
        elseif ret == "frist_login" then
          ShowGameTips(GetS(1106), 3)
        elseif ret == "uin_is_freeze" then
          ShowGameTips(GetS(762), 3)
        elseif ret == "rs_connect_fail" then
          ShowGameTips(GetS(506), 3)
        elseif ret == "search_room_fail" then
          if t_autojump_service.play_together.type == "inviteroom" or t_autojump_service.play_together.type == "scanedjoinroom" then
            ShowGameTips(GetS(1299), 3)
          else
            ShowGameTips(GetS(1074), 3)
          end
        elseif ret == "no_create_room" then
          if t_autojump_service.play_together.type == "inviteroom" or t_autojump_service.play_together.type == "scanedjoinroom" then
            ShowGameTips(GetS(1300), 3)
          else
            ShowGameTips(GetS(1075), 3)
          end
        elseif ret == "room_info_exception" then
          if t_autojump_service.play_together.type == "inviteroom" or t_autojump_service.play_together.type == "scanedjoinroom" then
            ShowGameTips(GetS(1301), 3)
          else
            ShowGameTips(GetS(1076), 3)
          end
        elseif ret == "version_mismatch" then
          if t_autojump_service.play_together.type == "inviteroom" or t_autojump_service.play_together.type == "scanedjoinroom" then
            ShowGameTips(GetS(1302), 3)
          else
            ShowGameTips(GetS(1077), 3)
          end
        elseif ret == "connect_world_fail" then
          if t_autojump_service.play_together.type == "inviteroom" or t_autojump_service.play_together.type == "scanedjoinroom" then
            ShowGameTips(GetS(1303), 3)
          else
            ShowGameTips(GetS(1078), 3)
          end
        elseif ret == "rs_connect_full" then
          if t_autojump_service.play_together.type == "inviteroom" or t_autojump_service.play_together.type == "scanedjoinroom" then
            ShowGameTips(GetS(566), 3)
          else
            ShowGameTips(GetS(1079), 3)
          end
        elseif ret == "rs_connect_close" then
          if t_autojump_service.play_together.type == "inviteroom" or t_autojump_service.play_together.type == "scanedjoinroom" then
            ShowGameTips(GetS(568), 3)
          else
            ShowGameTips(GetS(1100), 3)
          end
        elseif ret == "rs_pw_fail" then
          ShowGameTips(GetS(567), 3)
        elseif ret == "rs_connect_room_lock" then
          getglobal("LoadLoopFrame"):Hide()
          ShowGameTips(GetS(8033), 3)
        elseif ret == "rs_connect_other_fail" and detailreason then
          if detailreason == -3 then
            if t_autojump_service.play_together.type == "inviteroom" or t_autojump_service.play_together.type == "scanedjoinroom" then
              ShowGameTips(GetS(1303), 3)
            else
              ShowGameTips(GetS(1101), 3)
            end
          elseif RoomErr_NetReqExecuteFail == detailreason then
            ShowGameTips(GetS(1101), 3)
          else
            ShowGameTips(GetS(4034, detailreason), 3)
          end
        elseif t_autojump_service.play_together.type == "inviteroom" or t_autojump_service.play_together.type == "scanedjoinroom" then
          ShowGameTips(GetS(1303), 3)
        else
          ShowGameTips(GetS(1102), 3)
        end
        if t_autojump_service.play_together.type == "invite_offline_friend" then
          if detailreason then
            statisticsGameEvent(1806, "%s", t_autojump_service.play_together.type, "%s", ret, "%d", detailreason)
          else
            statisticsGameEvent(1806, "%s", t_autojump_service.play_together.type, "%s", ret)
          end
        end
        t_autojump_service.play_together.type = ""
        if getglobal("RapidlyOnlineLoadingMask") then
          getglobal("RapidlyOnlineLoadingMask"):Hide()
        end
        tryReport_JoinByInvite_fail({errorCode = ret})
      end
    end
  },
  auz = {
    Login = function(needExit)
      getglobal("LoginAUZFrame"):Show()
      local code, msg = AccountManager:requestEnterGame()
      local ret = JSON:encode({code = "FAILED"})
      if code == ErrorCode.OK and AccountManager.get_token_for_app then
        ret = AccountManager:get_token_for_app()
        Log("kekeke get_token_for_app ret:" .. ret)
      end
      if GetClientInfo():pullTPApp("miniapp", ret) then
        if needExit then
          Log("kekeke auz Game exit")
          GetClientApp():GameExit()
        end
      else
        ShowGameTips(GetS(1255), 3)
      end
      getglobal("LoginAUZFrame"):Hide()
    end
  },
  checkScheme = function()
    if GameEnum.eModuleSwitch.eNewDeepLinkJump then
      return
    end
    local jsonstr = GetClientInfo():getSchemeJson()
    t_autojump_service.scheme_json = jsonstr
    Log("kekeke t_scheme:" .. jsonstr)
    local t_scheme = JSON:decode(jsonstr)
    if t_scheme then
      if t_scheme.type then
        t_autojump_service.autotype = t_scheme.type
      end
      if t_scheme.type == "join_room" or t_scheme.type == "invite_offline_friend" then
        statisticsGameEvent(1805, "%s", t_scheme.type)
        t_autojump_service.play_together.anchorUin = tonumber(t_scheme.uin)
        t_autojump_service.play_together.password = t_scheme.password or ""
        t_autojump_service.play_together.type = t_scheme.type or ""
        t_autojump_service.play_together.csroomid = tonumber(t_scheme.csroomid or 0)
        t_autojump_service.play_together.clientVer = t_scheme.ver or ""
        t_autojump_service.play_together.worldId = tonumber(t_scheme.owid or 0)
        if t_scheme.csroomid and tonumber(t_scheme.csroomid) > 0 then
          AllRoomManager.CSExtraRoom = {
            authorUin = tonumber(t_scheme.uin),
            password = t_scheme.password,
            csroomid = tonumber(t_scheme.csroomid or 0),
            clientVer = t_scheme.ver or ""
          }
        end
      elseif t_scheme.type == "auz" then
        Log("kekeke t_autojump_service.auz.Login")
      elseif t_scheme.type == "deeplink" then
        local origin = t_scheme.origin
        if origin and origin == "active" then
          if not t_autojump_service.deeplink.origin then
            t_autojump_service.deeplink.uploadMsg = t_scheme
            t_autojump_service.deeplink.origin = origin
          end
        else
          local cidStr = t_scheme.campaign
          local cid = t_scheme.cid
          local mapName = ""
          local campaign1 = ""
          if cidStr and type(cidStr) == "string" then
            local splitStr = split(cidStr, ",")
            if splitStr and type(splitStr) == "table" then
              if splitStr[1] then
                campaign1 = splitStr[1]
              end
              if splitStr[2] then
                cid = tonumber(splitStr[2])
              end
              if splitStr[3] then
                mapName = splitStr[3]
              end
            end
          end
          t_autojump_service.deeplink = t_scheme
          t_autojump_service.deeplink.cid = cid
          t_autojump_service.deeplink.campaign1 = campaign1
          t_autojump_service.deeplink.mapName = mapName
          t_autojump_service.deeplink.isReportMsg = false
          t_autojump_service.deeplink.standby1 = nil
          print("\232\175\187\229\143\150\229\136\176deeplink\230\149\176\230\141\174:", t_autojump_service.deeplink)
        end
      elseif t_scheme.type == "mobpush_open_maproom_desc" or t_scheme.type == "mobpush_open_novice_content" or t_scheme.type == "mobpush_open_bonus_content" then
        t_autojump_service.mobpushData = t_scheme
        print("\232\175\187\229\143\150\229\136\176 mobpush \230\149\176\230\141\174:", t_autojump_service.mobpushData)
      end
    end
  end
}
