local MiniBaseManager = Class("MiniBaseManager")
_G.MiniBaseManager = nil

function MiniBaseManager:GetInst()
  if not _G.MiniBaseManager then
    _G.MiniBaseManager = ClassList.MiniBaseManager.instance()
  end
  return _G.MiniBaseManager
end

MiniBaseManager.APP_EngineInitFinished = 101
MiniBaseManager.APP_GameLaunchFinished = 103
MiniBaseManager.APP_GameLoginState = 104
MiniBaseManager.APP_CreateRoom = 108
MiniBaseManager.APP_JoinNormalRoom = 111
MiniBaseManager.APP_SyncActorData = 113
MiniBaseManager.APP_LeaveRoom = 114
MiniBaseManager.APP_DeveloperGame = 116
MiniBaseManager.APP_AdventureGame = 117
MiniBaseManager.APP_StandAloneGame = 118
MiniBaseManager.APP_EditDeveloperMap = 119
MiniBaseManager.APP_JoinUDPConnectEvent = 120
MiniBaseManager.APP_Authentication = 121
MiniBaseManager.APP_CreatorGame = 122
MiniBaseManager.APP_JoinCloudServerRoom = 123
MiniBaseManager.APP_JoinLuaUDP_ConnectEvent = 129
MiniBaseManager.APP_Assist_CreateRoom = 131
MiniBaseManager.APP_BindVerifyId = 132
MiniBaseManager.APP_OpenAppShop = 133
MiniBaseManager.APP_LogoutGame = 134
MiniBaseManager.APP_LoginRoomServer = 135
MiniBaseManager.APP_MinimizeGame = 136
MiniBaseManager.APP_PreLeaveRoom = 137
MiniBaseManager.APP_Obtain_LoginState = 138
MiniBaseManager.APP_JoinOneKeyCloudRoom = 139
MiniBaseManager.APP_JoinCommonEvent = 140
MiniBaseManager.ErrCode_unLogin = 201
MiniBaseManager.ErrCode_LoginExpired = 202
MiniBaseManager.ErrCode_LoginFailed = 203
MiniBaseManager.ErrCode_NullWorldInfo = 204
MiniBaseManager.ErrCode_SensitiveWords = 205
MiniBaseManager.ErrCode_UploadFail = 206
MiniBaseManager.ErrCode_EnterRoomFail = 207
MiniBaseManager.ErrCode_NullRoomDesc = 208
MiniBaseManager.ErrCode_JoinRoomIllegalParam = 209
MiniBaseManager.ErrCode_VersionMisMatch = 210
MiniBaseManager.ErrCode_PassCardExpired = 211
MiniBaseManager.ErrCode_JoinRoomFail = 212
MiniBaseManager.ErrCode_RoomNumberLimit = 213
MiniBaseManager.ErrCode_WrongPwd = 214
MiniBaseManager.ErrCode_RoomClosed = 215
MiniBaseManager.ErrCode_Inaccessible = 216
MiniBaseManager.ErrCode_ForbidHalfWay = 217
MiniBaseManager.ErrCode_ConnectFail = 218
MiniBaseManager.ErrCode_ConnectLose = 219
MiniBaseManager.ErrCode_MapViolation = 220
MiniBaseManager.ErrCode_SeverSensitiveWords = 221
MiniBaseManager.ErrCode_CloudRoomExpired = 222
MiniBaseManager.ErrCode_CloudRoomRenew = 223
MiniBaseManager.ErrCode_CloudRoomClosed = 224
MiniBaseManager.ErrCode_CloudRoomAppealing = 225
MiniBaseManager.ErrCode_CloudRoomCommitAppeal = 226
MiniBaseManager.ErrCode_NullProxyUrl = 227
MiniBaseManager.ErrCode_CloudRoomAuthorityFail = 228
MiniBaseManager.ErrCode_CloudRoomMaintaining = 229
MiniBaseManager.ErrCode_CloudRoomConnectFail = 230
MiniBaseManager.ErrCode_OpenFailByAppeal = 231
MiniBaseManager.ErrCode_CloudRoomStartFail = 232
MiniBaseManager.ErrCode_CloudRoomOtherCause = 233
MiniBaseManager.ErrCode_OneKeyCloudRoomOtherCause = 234
MiniBaseManager.ErrCode_NullRoomId = 235
MiniBaseManager.ErrCode_ServerRespIncorrectParam = 236

function MiniBaseManager:Init()
  print("=======MiniBaseManager:Init()=======")
  self.currPlayerInfo = {}
  self.cacheData = {}
  self.cacheData.currGameType = 0
  self.cacheData.resetMode = false
end

function MiniBaseManager:isMiniBaseGame()
  return MiniBase and true or false
end

function MiniBaseManager:basePrint(...)
  local print = Android:Localize(Android.SITUATION.CHANNEL_REWARD)
  print(...)
end

function MiniBaseManager:dispatchMiniBaseEvent(event, result, tips)
  self:basePrint("dispatchMiniBaseEvent ", event, result)
  local msg = tips or ""
  if event == MiniBaseManager.APP_EngineInitFinished then
  elseif event == MiniBaseManager.APP_GameLaunchFinished then
    resetFlag = true
    threadpool.work(function()
      threadpoll.wait(0.1)
      GetMusicManager():SetMusicPause(false)
    end)
    if result == 0 then
      self:AppReportMutilGameStateToServer("ingame")
    end
    self:notifyGameLaunchFinish()
    return
  elseif event == MiniBaseManager.APP_LeaveRoom then
    if self.cacheData.resetMode then
      return
    end
    HideLoadingMiniBase()
    GetMusicManager():SetMusicPause(true)
    self:AppReportMutilGameStateToServer("outgame")
    self:handleLeaveGame()
  elseif event == MiniBaseManager.APP_PreLeaveRoom then
    if self.cacheData.resetMode then
      return
    end
    ShowLoadingMiniBase()
    GetMusicManager():SetMusicPause(true)
  elseif event == MiniBaseManager.APP_LeaveRoom then
  elseif event == MiniBaseManager.APP_CreateRoom then
  elseif event == MiniBaseManager.APP_JoinCommonEvent then
    self:dispatchJonGameErr(result)
  elseif event == MiniBaseManager.APP_GameLoginState then
    if result == 0 then
      self:resetGameMode()
    end
    HideLoadingMiniBase()
    self:AppAyncRoleDataByLua()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/common_comp"
    })
  elseif event == MiniBaseManager.APP_Obtain_LoginState then
  elseif event == MiniBaseManager.APP_JoinLuaUDP_ConnectEvent then
  end
  self:callBackBaseEvent(event, result, msg)
end

function MiniBaseManager:notifyGameLaunchFinish()
  self:callBackBaseEvent(self.cacheData.currGameType, 0, "Launched Game")
  self:resetCacheData()
end

function MiniBaseManager:dispatchJonGameErr(result)
  local event = 0
  if self.cacheData.currGameType == MiniBaseManager.APP_JoinNormalRoom then
    event = MiniBaseManager.APP_JoinNormalRoo
  elseif self.cacheData.currGameType == MiniBaseManager.APP_JoinCloudServerRoom then
    event = MiniBaseManager.APP_JoinCloudServerRoom
  elseif self.cacheData.currGameType == MiniBaseManager.APP_JoinOneKeyCloudRoom then
    event = MiniBaseManager.APP_JoinOneKeyCloudRoom
  end
  self:callBackBaseEvent(event, result, "joinRoomError")
end

function MiniBaseManager:loginByAuthInfo(loginInfo)
  if GetClientInfo():isPC() then
    local autherInfo = {
      Uin = 1000048579,
      token = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJVaW4iOjEwMDAwNDg1NzksImVudiI6MSwiYXV0aCI6IndlYiIsInRzIjoxNjM4NzU4MjM0LCJpYXQiOjE2Mzg3NTgyMzR9.NbOEBHB6_tjxkaalsk4DZvIhE1XH_NpkFJAry9Hob7I",
      sign = "664c958f5711353945579c41248ae718_1638758234"
    }
    loginInfo = JSON:encode(autherInfo)
  end
  self:basePrint("loginByAuthInfo", loginInfo)
  threadpool:work(function()
    if loginInfo then
      local jsonInfo = JSON:decode(loginInfo)
      local authinfo = {
        Uin = jsonInfo.Uin,
        token = jsonInfo.token,
        sign = jsonInfo.sign
      }
      local currUin = AccountManager:getUin()
      local conn = _G.container.conn
      while true do
        conn = _G.container.conn
        if conn then
          break
        end
        threadpool:wait(0.1)
      end
      if currUin and conn and (authinfo.Uin == currUin or currUin == 1 or currUin == 0) then
        if conn.token and conn.sign and conn.token == authinfo.token and #conn.sign > 10 and conn.authed then
          self:basePrint("MiniBaseManager:loginByAuthInfo token is same miniPlus has logined")
          local uin = AccountManager:getUin()
          local nickName = AccountManager:getNickName()
          GetClientInfo():setAccount(uin, nickName)
          self.currPlayerInfo.lastUin = uin
          self:dispatchMiniBaseEvent(MiniBaseManager.APP_GameLoginState, 0, "hase logined")
        else
          self:basePrint("MiniBaseManager:loginByAuthInfo token isdiff miniPlus do login")
          if AccountManager.requestEnterGameWithAuthInfo and AccountManager:requestEnterGame2New() then
            local code, msg = AccountManager:requestEnterGameWithAuthInfo(authinfo)
            self:basePrint("MiniBaseManager:loginByAuthInfo  login : ", code)
            if code == 0 then
              local uin = AccountManager:getUin()
              local nickName = AccountManager:getNickName()
              GetClientInfo():setAccount(uin, nickName)
              AccountManager:enterGame2New()
              AccountManager:accountDirty()
              WWW_get_cf_info()
              FriendServiceRefreshOnLogin()
              RegisterServiceListeners()
              self.currPlayerInfo.lastUin = uin
              self:dispatchMiniBaseEvent(MiniBaseManager.APP_GameLoginState, 0, "login Ok")
            else
              self:dispatchMiniBaseEvent(MiniBaseManager.APP_GameLoginState, MiniBaseManager.ErrCode_LoginFailed, "login fail")
            end
          end
        end
      else
        self:basePrint("MiniBaseManager:loginByAuthInfo miniPlus need loginToGame by switchAccountInfo")
        ShowLoadLoopFrame(true, "file:AccountSysInterface -- func:NewLoginSystem_RequestLoginAccount")
        if NewLoginSystem_CheckMinihaoValid(authinfo.Uin) then
          mini = getLongUin(authinfo.Uin)
        end
        self.cacheData.loginRoomServer = nil
        if AccountManager.switchAccountByAuthInfo and AccountManager:requestEnterGame2New() then
          local result, code, msg = AccountManager:switchAccountByAuthInfo(authinfo)
          self:basePrint("MiniBaseManager:loginByAuthInfo switchAccountByAuthInfo:", result, code)
          if result and code == 0 then
            local uin = AccountManager:getUin()
            local nickName = AccountManager:getNickName()
            GetClientInfo():setAccount(uin, nickName)
            AccountManager:enterGame2New()
            AccountManager:accountDirty()
            if isIOSShouQ() then
              setIsShouQLogin(false)
              FriendFrame_FirstShow = true
            end
            FriendServiceRefreshOnLogin()
            WWW_get_cf_info()
            self.currPlayerInfo.lastUin = uin
            self:dispatchMiniBaseEvent(MiniBaseManager.APP_GameLoginState, 0, "switch account Ok")
          else
            self:dispatchMiniBaseEvent(MiniBaseManager.APP_GameLoginState, MiniBaseManager.ErrCode_LoginFailed, "switch account fail")
          end
        end
      end
    end
  end)
end

function MiniBaseManager:handleLeaveGame()
  threadpool:work(function()
    UIFrameMgr:hideAllFrame()
    if GetClientGameManagerPtr() and ClientCurGame:isInGame() and ClientCurGame:getName() ~= "MainMenuStage" then
      GetClientGameManagerPtr():gotoGame("none")
    end
  end)
end

function MiniBaseManager:resetGameMode()
  threadpool:work(function()
    UIFrameMgr:hideAllFrame()
    if GetClientGameManagerPtr() and ClientCurGame:isInGame() and ClientCurGame:getName() ~= "MainMenuStage" then
      self.cacheData.resetMode = true
      GoToMainMenu()
      GetClientGameManagerPtr():gotoGame("none")
      threadpool:wait(0.1)
      self.cacheData.resetMode = false
    end
  end)
end

function MiniBaseManager:opreateAppCommand(jsonParam)
end

function MiniBaseManager:obtianBaseLoginState(uin, minitoken)
  local currUin = AccountManager:getUin()
  local conn = _G.container.conn
  if uin == currUin and conn and conn.token == minitoken then
    if conn.authed then
      self:dispatchMiniBaseEvent(MiniBaseManager.APP_Obtain_LoginState, 0)
    else
      self:dispatchMiniBaseEvent(MiniBaseManager.APP_Obtain_LoginState, MiniBaseManager.ErrCode_LoginExpired)
    end
  else
    self:dispatchMiniBaseEvent(MiniBaseManager.APP_Obtain_LoginState, MiniBaseManager.ErrCode_UnLogin)
  end
end

function MiniBaseManager:showAdventureGameUI()
  self.cacheData.currGameType = MiniBaseManager.APP_AdventureGame
  CJSJ_CreateSurvival()
end

function MiniBaseManager:showCreatorGameUI()
  self.cacheData.currGameType = MiniBaseManager.APP_CreatorGame
  CJSJ_CreateCreator()
end

function MiniBaseManager:showDeveloperGameUI()
  self.cacheData.currGameType = MiniBaseManager.APP_DeveloperGame
  CJSJ_CreateDeveloper()
end

function MiniBaseManager:startStandGameByOwid(worldid)
  self.cacheData.currGameType = MiniBaseManager.APP_StandAloneGame
  AccountManager:performResumeUpdateMyWorldList()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo then
    if AccountManager:requestEnterWorld(worldid, false) then
    else
      self:dispatchMiniBaseEvent(MiniBaseManager.APP_StandAloneGame, MiniBaseManager.ErrCode_EnterRoomFail, "enter fail")
    end
  else
    self:dispatchMiniBaseEvent(MiniBaseManager.APP_StandAloneGame, MiniBaseManager.ErrCode_NullWorldInfo, "worldInfo null")
  end
end

function MiniBaseManager:startEditGameByOwid(worldid)
  self.cacheData.currGameType = MiniBaseManager.APP_EditDeveloperMap
  AccountManager:performResumeUpdateMyWorldList()
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo then
    if AccountManager.setForceOpenWorldType then
      AccountManager:setForceOpenWorldType(worldid, 4)
    end
    if AccountManager:requestEnterWorld(worldid, false) then
    else
      self:dispatchMiniBaseEvent(MiniBaseManager.APP_EditDeveloperMap, MiniBaseManager.ErrCode_EnterRoomFail, "enter fail")
    end
  else
    self:dispatchMiniBaseEvent(MiniBaseManager.APP_EditDeveloperMap, MiniBaseManager.ErrCode_NullWorldInfo, "worldInfo null")
  end
end

function MiniBaseManager:isAssistModeGame()
  if self.cacheData.currGameType == MiniBaseManager.APP_CreateRoom then
    if self.cacheData.createRoomInfo and self.cacheData.createRoomInfo.createExInfo and self.cacheData.createRoomInfo.createExInfo.connectMode == 1 then
      return true
    end
  elseif self.cacheData.currGameType == MiniBaseManager.APP_JoinNormalRoom and self.cacheData.joinRoomInfo and self.cacheData.joinRoomInfo.connect_mode == 1 then
    return true
  end
  return false
end

function MiniBaseManager:resetCacheData()
  if self.cacheData.createRoomInfo then
    self.cacheData.createRoomInfo = nil
  end
  self.cacheData.currGameType = 0
end

function MiniBaseManager:AppAyncRoleDataByLua(roleInfo)
  if roleInfo then
    self.currPlayerInfo.roleData = JSON:decode(roleInfo)
  end
  local uin = AccountManager:getUin()
  AccountManager:getAccountData():other_query_skin_all(uin)
end

function MiniBaseManager:getAuthOrPhoneBindState(param)
  if param == 1 then
    return self.currPlayerInfo.roleData and self.currPlayerInfo.roleData.authenticationState or 0
  else
    return self.currPlayerInfo.roleData and self.currPlayerInfo.roleData.bindInfoState or 0
  end
end

function MiniBaseManager:AppReportMutilGameStateToServer(action)
  if ns_version and ns_version.pushchat and ns_version.chatpushmsg and AccountManager.chatpushconn and AccountManager.chatpushconn.valid then
  elseif self.cacheData.currGameType == MiniBaseManager.APP_CreateRoom then
    AccounManager:chatpush_rpc("buddysvr", "report_status", {
      action,
      self.currPlayerInfo.lastUin
    })
  elseif self.cacheData.currGameType == MiniBaseManager.APP_JoinNormalRoom then
    AccounManager:chatpush_rpc("buddysvr", "report_status", {
      action,
      self.cacheData.joinNormalRoomUin
    })
  elseif self.cacheData.currGameType == MiniBaseManager.APP_JoinCloudServerRoom then
    AccounManager:chatpush_rpc("buddysvr", "report_status", {
      action,
      self.cacheData.joinCloudRoomKey
    })
  elseif self.cacheData.currGameType == MiniBaseManager.APP_JoinOneKeyCloudRoom then
    AccounManager:chatpush_rpc("buddysvr", "report_status", {
      action,
      self.cacheData.joinOneKeyCloudRoomId
    })
  end
end

function MiniBaseManager:getQueryExtraParam()
  local param = ""
  if self.cacheData.currGameType == MiniBaseManager.APP_JoinOneKeyCloudRoom then
    param = self.cacheData.joinRoomInfo and self.cacheData.joinRoomInfo.is_private and "&private=" .. self.cacheData.joinRoomInfo.is_private or ""
  end
  return param
end

function MiniBaseManager:callBackBaseEvent(event, result, msg)
  if GetClientInfo():isAndroid() then
    InvocationBuilder():setClassName("org/appplay/lib/CommonNatives"):setMethodName("onGameCallBack"):setSignature("(IILjava/lang/String;)V"):addInt(event):addInt(result):addString(tostring(msg)):build():invokeStatic()
  elseif GetClientInfo():isApple() then
    luaoc.callStaticMethod("MNGameManager", "onGameCallBack", {
      event = tonumber(event),
      result = tonumber(result),
      msg = tostring(msg)
    })
  end
end

function MiniBaseManager:AppCreateRoomByLua(createRoomData)
  if createRoomData then
    self:basePrint("AppCreateRoomByLua: ", createRoomData)
    self.cacheData.createRoomInfo = JSON:decode(createRoomData)
    self.cacheData.currGameType = MiniBaseManager.APP_CreateRoom
    if GetIWorldConfig():getGameData("game_env") == 1 then
      CSOWorld:addDownloadServer("http://indevelop.mini1.cn:8080/map/")
    elseif GetIWorldConfig():getGameData("game_env") == 0 then
      CSOWorld:addDownloadServer(string.format("http://map%d.mini1.cn/map/", 1))
    end
    AccountManager:performResumeUpdateMyWorldList()
    local worldInfo = AccountManager:findWorldDesc(self.cacheData.createRoomInfo.worldid)
    if not self.cacheData.loginRoomServer then
      self.cacheData.loginRoomServer = AccountManager:loginRoomServer(false)
    end
    if worldInfo and self.cacheData.loginRoomServer then
      if not self.cacheData.createRoomInfo.createExInfo then
        self.cacheData.createExInfo = {
          password = "123",
          name = "sanbox_room",
          RoomDescTex = "sanbox test test",
          connectMode = 0,
          maxPeople = 6,
          authority = 6,
          backUp = true
        }
      end
      OpenRoomOnPermissionChecked(self.cacheData.createRoomInfo.worldid, self.cacheData.createRoomInfo.createExInfo)
    else
      self:dispatchMiniBaseEvent(MiniBaseManager.APP_CreateRoom, MiniBaseManager.ErrCode_NullWorldInfo, "worldInfo null")
    end
  end
end

function MiniBaseManager:AppJoinRoomByLua(descInfo)
  if descInfo then
    self:basePrint("AppJoinRoomByLua: ", descInfo)
    roomInfo = JSON:decode(descInfo)
    self.cacheData.joinRoomInfo = roomInfo
    local roomType = GetInst("RoomService"):GetRoomType(roomInfo)
    if AllRoomManager.RoomType.CloudServer == roomType then
      self:basePrint("AppJoinRoomByLua: cloudroom", roomInfo._k_)
      self.cacheData.joinCloudRoomKey = roomInfo._k_
      self.cacheData.currGameType = MiniBaseManager.APP_JoinCloudServerRoom
    elseif AllRoomManager.RoomType.QuickupCloudServer == roomType then
      self:basePrint("AppJoinRoomByLua: onekeyroom", roomInfo.roomid)
      self.cacheData.joinOneKeyCloudRoomId = roomInfo.roomid
      self.cacheData.currGameType = MiniBaseManager.APP_JoinOneKeyCloudRoom
    else
      roomInfo = self:MappingNormalRoomInfo(roomInfo)
      local otherType = GetInst("RoomService"):GetRoomType(roomInfo)
      if AllRoomManager.RoomType.Normal == otherType then
        self.cacheData.joinRoomInfo = roomInfo
        self:basePrint("AppJoinRoomByLua: noremalRoom", roomInfo.owneruin)
        self.cacheData.joinNormalRoomUin = roomInfo.owneruin
        self.cacheData.currGameType = MiniBaseManager.APP_JoinNormalRoom
      else
        self:basePrint("AppJoinRoomByLua: Illegal params")
        return
      end
    end
    self:basePrint("AppJoinRoomByLua ", "preReady")
    if not self.cacheData.loginRoomServer then
      self.cacheData.loginRoomServer = AccountManager:loginRoomServer(false)
    end
    if self.cacheData.loginRoomServer then
      self:basePrint("AppJoinRoomByLua ", "coming")
      if self.cacheData.currGameType == MiniBaseManager.APP_JoinOneKeyCloudRoom then
        threadpool:work(function()
          threadpool:wait(0.1)
          GetInst("RoomService"):EnterRoomByDesc(1, false, roomInfo)
        end)
      else
        GetInst("RoomService"):EnterRoomByDesc(1, false, roomInfo)
      end
    else
      self:basePrint("AppJoinRoomByLua ", "loginRoomServer false")
    end
  end
end

function MiniBaseManager:MappingNormalRoomInfo(temp)
  local roomDesc = {}
  roomDesc.ApiID = temp.ApiID or 1
  roomDesc.connect_mode = temp.connect_mode or 0
  roomDesc.createtime = temp.create_time or 0
  roomDesc.desc = temp.desc or ""
  roomDesc.extraData = temp.extra_data or "{}"
  roomDesc.game_stage = temp.stage or 0
  roomDesc.gamelabel = temp.game_label or 1
  roomDesc.gametype = temp.room_type or 0
  roomDesc.hasAvatar = temp.has_avatar
  roomDesc.isServer = temp.server_ip ~= ""
  roomDesc.isp = temp.net_isp or 0
  roomDesc.locked = temp.locked or 0
  roomDesc.map_type = temp.map_type == "" and "0" or temp.map_type
  roomDesc.lastPing = temp.ping or 45
  roomDesc.nplayers = temp.cur_count or 1
  roomDesc.owid = temp.owid or 0
  roomDesc.owid_md5 = temp.map_id or ""
  roomDesc.ownericon = temp.uicon or 0
  roomDesc.ownericonframe = temp.uicon_box or 0
  roomDesc.ownername = temp.uname or ""
  roomDesc.owneruin = temp.uin or 0
  roomDesc.password = temp.password or ""
  roomDesc.roomIp = temp.room_ip or ""
  roomDesc.roomPort = temp.room_port or 0
  roomDesc.roomname = temp.room_name or ""
  roomDesc.serverIp = temp.server_ip or ""
  roomDesc.serverPort = temp.server_port or ""
  roomDesc.thumbnail_url = temp.thumbnail or ""
  roomDesc.use_proxy = temp.use_proxy or 0
  roomDesc.from_http = temp.from_http or false
  roomDesc.gotpic = temp.gotpic or false
  roomDesc.isCollect = temp.isCollect or false
  roomDesc.isnearby = temp.isnearby or 0
  roomDesc.maxplayers = temp.max_count or 6
  roomDesc.province = temp.province or 0
  roomDesc.regionIp = temp.regionIp or 0
  roomDesc.thumbnail_ext = temp.thumbnail_ext or ""
  roomDesc.thumbnail_md5 = temp.thumbnail_md5 or ""
  return roomDesc
end

function MiniBaseManager:AppSuspendGame()
  GetMusicManager():StopMusic()
end

function MiniBaseManager:testAcceptPcKey(index)
  if GetClientInfo():isPC() then
    if index == 1 then
      self:loginByAuthInfo()
    elseif index == 2 then
      self:createRoomByLua()
    elseif index == 3 then
      self:handleLeaveGame()
    elseif index == 4 then
    end
  end
end

function MiniBaseManager:createRoomByLua()
  if GetClientInfo():isPC() then
    self.cacheData.currGameType = MiniBaseManager.APP_CreateRoom
    if GetIWorldConfig():getGameData("game_env") == 1 then
      CSOWorld:addDownloadServer("http://indevelop.mini1.cn:8080/map/")
    elseif GetIWorldConfig():getGameData("game_env") == 0 then
      CSOWorld:addDownloadServer(string.format("http://map%d.mini1.cn/map/", 1))
    end
    AccountManager:performResumeUpdateMyWorldList()
    local currwoid = 99266284193731
    local worldInfo = AccountManager:findWorldDesc(currwoid)
    if not self.cacheData.loginRoomServer then
      self.cacheData.loginRoomServer = AccountManager:loginRoomServer(false)
    end
    if worldInfo and self.cacheData.loginRoomServer then
      self.cacheData.createExInfo = {
        password = "",
        name = "shenhe_123",
        backUp = false,
        maxPeople = 6,
        authority = 6
      }
      OpenRoomOnPermissionChecked(currwoid, self.cacheData.createExInfo)
    end
  end
end

function MiniBaseManager:isAdventureMode()
  return WorldMgr and WorldMgr.isAdventureMode and WorldMgr:isAdventureMode()
end

function MiniBaseManager:isGroupRent()
  local result = false
  if self:isMiniBaseGame() then
    if GetClientInfo():isAndroid() then
      result = InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("isGroupRent"):setSignature("()Z"):build():invokeStatic():getBoolean()
    elseif GetClientInfo():isApple() then
      local ok, ret = luaoc.callStaticMethod("MNGameViewModel", "isGroupRent", {})
      if ok then
        result = ret
      end
    end
  end
  return result
end

function MiniBaseManager:groupRentAdventureDefeatBoss(bossName)
  if self:isMiniBaseGame() then
    if not self:isAdventureMode() then
      self:basePrint("MiniBaseManager:groupRentAdventureDefeatBoss not adventure mode")
      return
    end
    if not self:isGroupRent() then
      self:basePrint("MiniBaseManager:groupRentAdventureDefeatBoss not group rent")
      return
    end
    self:basePrint("MiniBaseManager:groupRentAdventureDefeatBoss", tostring(bossName))
    if GetClientInfo():isAndroid() then
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("groupRentKillBoss"):setSignature("(Ljava/lang/String;)V"):addString(tostring(bossName)):build():invokeStatic()
    elseif GetClientInfo():isApple() then
      luaoc.callStaticMethod("MNGameViewModel", "groupRentKillBoss", {
        bossName = tostring(bossName)
      })
    end
  end
end

function MiniBaseManager:nativeSendFriendInvite(uin, nickName)
  if self:isMiniBaseGame() then
    if type(uin) ~= "number" or type(nickName) ~= "string" then
      self:basePrint(string.format("MiniBaseManager:nativeSendFriendInvite invalid param: [uin:%s], [nickName:%s]", tostring(uin), tostring(nickName)))
      return
    end
    self:basePrint(string.format("MiniBaseManager:nativeSendFriendInvite [uin:%s], [nickName:%s]", tostring(uin), tostring(nickName)))
    if GetClientInfo():isAndroid() then
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("sendFriendInvite"):setSignature("(JLjava/lang/String;)V"):addLong(tonumber(uin)):addString(tostring(nickName)):build():invokeStatic()
    elseif GetClientInfo():isApple() then
      luaoc.callStaticMethod("MNGameViewModel", "sendFriendInvite", {
        uin = tonumber(uin),
        nickName = tostring(nickName)
      })
    end
  end
end

function MiniBaseManager:sendFriendInvite(uin)
  if self:isMiniBaseGame() then
    local fridData = GetFriendDataByUin(uin)
    if not fridData then
      self:basePrint(string.format("MiniBaseManager:sendFriendInvite no friendData for invalid param: [uin:%s]", tostring(uin)))
      return
    end
    local nickName = fridData.name or "friendname"
    self:basePrint(string.format("MiniBaseManager:sendFriendInvite param: [uin:%s], [nickName:%s]", tostring(uin), tostring(nickName)))
    self:nativeSendFriendInvite(uin, nickName)
  end
end

function MiniBaseManager:sendFriendListInvite(uinlist)
  if self:isMiniBaseGame() then
    if not uinlist or type(uinlist) ~= "table" then
      self:basePrint(string.format("MiniBaseManager:sendFriendListInvite invalid or empty [uinlist:%s]", tostring(uinlist)))
      return
    end
    self:basePrint(string.format("MiniBaseManager:sendFriendListInvite [uinlist size:%s] begin", tostring(#uinlist)))
    for _, uin in ipairs(uinlist) do
      self:sendFriendInvite(uin)
    end
    self:basePrint(string.format("MiniBaseManager:sendFriendListInvite [uinlist size:%s] end", tostring(#uinlist)))
  end
end

local briefInfoOrder = (function()
  local resultOrder = setmetatable({
    [1] = -1,
    [3] = -2,
    [2] = -3
  }, {
    __index = function()
      return -4
    end
  })
  return function(a, b)
    local score_a, score_b
    if GetClientInfo():clientVersion() < 5888 then
      score_a, score_b = a.cgamevar[0], b.cgamevar[0]
    else
      score_a, score_b = LuaInterface:band(a.cgamevar[0], 16777215), LuaInterface:band(b.cgamevar[0], 16777215)
    end
    if score_a ~= score_b then
      return score_a > score_b
    end
    local order_a, order_b = resultOrder[a.cgamevar[1]], resultOrder[b.cgamevar[1]]
    if order_a ~= order_b then
      return order_a > order_b
    end
  end
end)()

function MiniBaseManager:groupRentAdventureTopRank(bCheckedIsTopRank)
  if self:isMiniBaseGame() then
    if not self:isAdventureMode() then
      self:basePrint("MiniBaseManager:groupRentAdventureTopRank not adventure mode")
      return
    end
    if not self:isGroupRent() then
      self:basePrint("MiniBaseManager:groupRentAdventureTopRank not group rent")
      return
    end
    if not bCheckedIsTopRank then
      local isTopRank, msg = false, ""
      if not ClientCurGame or not ClientCurGame.getPlayerBriefInfo then
        isTopRank, msg = false, "cannot get player info"
      else
        local playerBriefInfoList = {}
        local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
        if myBriefInfo then
          table.insert(playerBriefInfoList, myBriefInfo)
        end
        if ClientCurGame and ClientCurGame.getNumPlayerBriefInfo then
          for i = 1, ClientCurGame:getNumPlayerBriefInfo() do
            local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
            if briefInfo then
              table.insert(playerBriefInfoList, briefInfo)
            end
          end
        end
        table.sort(playerBriefInfoList, briefInfoOrder)
        if #playerBriefInfoList == 0 then
          isTopRank, msg = false, "not player info"
        elseif playerBriefInfoList[1].uin ~= AccountManager:getUin() then
          isTopRank, msg = false, "not top rank player"
        elseif 1 < #playerBriefInfoList and not briefInfoOrder(playerBriefInfoList[1], playerBriefInfoList[2]) then
          isTopRank, msg = false, "not the only one top rank player"
        else
          isTopRank, msg = true, ""
        end
      end
      if not isTopRank then
        self:basePrint(string.fromat("MiniBaseManager:groupRentAdventureTopRank check result: %s", tostring(msg)))
        return
      end
    end
    self:basePrint("MiniBaseManager:groupRentAdventureTopRank")
    if GetClientInfo():isAndroid() then
      result = InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("groupRentGetNumberOne"):setSignature("()V"):build():invokeStatic():getBoolean()
    elseif GetClientInfo():isApple() then
      luaoc.callStaticMethod("MNGameViewModel", "groupRentGetNumberOne", {})
    end
  end
end

MiniBaseManager:GetInst()
