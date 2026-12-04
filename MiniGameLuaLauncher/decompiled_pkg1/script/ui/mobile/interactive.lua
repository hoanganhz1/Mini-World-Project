SearchWatchUin = 0
FRIEND_NUM_MAX = 31
FANS_NUM_MAX = 30
CSAuthorityStringList = {
  9608,
  9609,
  9610,
  9611,
  9612,
  9674
}
local getglobal = _G.getglobal
_G.RoomInteractiveData = {
  maxMsg = 100,
  msgId = 0,
  chatMsg = {},
  m_aMaskedChatMsgs = {},
  lastMsgTime = 0,
  maxTeamNum = 6,
  teamData = {
    [1] = {
      uvName = "img_board_flag_red",
      bkgColor = {
        r = 225,
        g = 69,
        b = 83
      },
      textColor = {
        r = 225,
        g = 69,
        b = 83
      },
      nameSID = 713,
      iconUvName = "icon_team_red",
      num = 0
    },
    [2] = {
      uvName = "img_board_flag_blue",
      bkgColor = {
        r = 69,
        g = 120,
        b = 255
      },
      textColor = {
        r = 69,
        g = 120,
        b = 255
      },
      nameSID = 714,
      iconUvName = "icon_team_blue",
      num = 0
    },
    [3] = {
      uvName = "img_board_flag_green",
      bkgColor = {
        r = 69,
        g = 255,
        b = 84
      },
      textColor = {
        r = 10,
        g = 170,
        b = 26
      },
      nameSID = 715,
      iconUvName = "icon_team_green",
      num = 0
    },
    [4] = {
      uvName = "img_board_flag_yellow",
      bkgColor = {
        r = 225,
        g = 212,
        b = 69
      },
      textColor = {
        r = 243,
        g = 183,
        b = 1
      },
      nameSID = 717,
      iconUvName = "icon_team_yellow",
      num = 0
    },
    [5] = {
      uvName = "img_board_flag_orange",
      bkgColor = {
        r = 250,
        g = 90,
        b = 10
      },
      textColor = {
        r = 250,
        g = 90,
        b = 10
      },
      nameSID = 718,
      iconUvName = "icon_team_orange",
      num = 0
    },
    [6] = {
      uvName = "img_board_flag_purple",
      bkgColor = {
        r = 225,
        g = 69,
        b = 216
      },
      textColor = {
        r = 225,
        g = 69,
        b = 216
      },
      nameSID = 716,
      iconUvName = "icon_team_purple",
      num = 0
    },
    [998] = {
      uvName = "img_board_flag_orange",
      bkgColor = {
        r = 250,
        g = 255,
        b = 255
      },
      textColor = {
        r = 250,
        g = 255,
        b = 255
      },
      nameSID = 6033,
      iconUvName = "icon_team_red",
      num = 0
    },
    [999] = {
      uvName = "img_board_flag_orange",
      bkgColor = {
        r = 250,
        g = 255,
        b = 255
      },
      textColor = {
        r = 250,
        g = 255,
        b = 255
      },
      nameSID = 9089,
      iconUvName = "tlwrq_icon02",
      num = 0
    }
  },
  m_BriefInfos = {},
  curOptionFuncBriefInfo = {},
  curPlayerUIName = "",
  otherVoiceSwitch = {},
  voicingMap = {},
  curRoomName = "",
  curRoomPW = "",
  waitChangeRoleResult = false,
  waitGrabMicResult = false,
  waitSwitchVoiceRoom = false,
  t_KickInfo = {},
  alreadyInviteUins = {},
  canAllInvite = true,
  curInRoomName = "",
  isShowTip = false,
  memberOutTeamDescs = {},
  memberOutTeamTk = "",
  Init = function(self)
    print("RoomInteractiveData:Init:")
    self.initTk = os.time()
    self.msgId = 0
    self.lastMsgTime = 0
    self.curOptionFuncBriefInfo = {}
    self.otherVoiceSwitch = {}
    self.voicingMap = {}
    self.curPlayerUIName = ""
    self.waitChangeRoleResult = false
    self.waitGrabMicResult = false
    self.waitSwitchVoiceRoom = false
    self.canAllInvite = true
    self.t_KickInfo = {}
    self.alreadyInviteUins = {}
    self.memberOutTeamDescs = {}
    self.memberOutTeamTk = ""
    local length
    local aChatMsgs = self.chatMsg
    if not aChatMsgs then
      aChatMsgs = {}
      self.chatMsg = aChatMsgs
    else
      length = #aChatMsgs
      for i = 1, length do
        aChatMsgs[i] = nil
      end
    end
    local aMaskedChatMsgs = self.m_aMaskedChatMsgs
    if not aMaskedChatMsgs then
      aMaskedChatMsgs = {}
      self.m_aMaskedChatMsgs = aMaskedChatMsgs
    else
      length = #aMaskedChatMsgs
      for i = 1, length do
        aMaskedChatMsgs[i] = nil
      end
    end
    getglobal("RoomChatBox"):resetOffsetPos()
    self:UpdateRoomChat()
    self:InitOthers()
  end,
  InitOthers = function(self)
    self.RoomInfoMgr:ChangeRoomInfoParam("hostGameTk", 0, true)
    self.AcceptClientUins = {}
    if not WorldMgr or not WorldMgr:IsRentServerHost() then
      if ROOM_SERVER_RENT ~= GetClientInfo():getRoomHostType() and IsRoomOwner() then
      elseif RentPermitCtrl:IsSelfPersonalQuickUpRentRoom() then
        self.RoomInfoMgr:ChangeRoomInfoParam("publicType", 1, true)
        if IsInTeamupMode() then
          self.RoomInfoMgr:ChangeRoomInfoParam("canTrace", 0, false)
        end
      end
      local isSoical, mapid, roomid = self:IsSocialHallRoom()
      print(string.format("hrl xxxx %s %s %s", tostring(isSoical), tostring(mapid), tostring(roomid)))
      if isSoical then
        GetInst("SocialHallDataMgr"):AddJoinHistory(mapid, roomid)
        if not GetInst("TeamVocieManage"):isInTeamVocieRoom() and YouMeVoiceMgr:configIsOpen() then
          YouMeVoiceMgr:JoinVoiceRoom(false)
        end
        SafeCallFunc(GetInst("SocialHallDataMgr").CheckNeedSyncSvrSetting, GetInst("SocialHallDataMgr"))
        EnterMainMenuInfo.SocialHall = true
        if GetInst("MiniUIManager"):GetUI("DeveloperUIRoot") then
          GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("PlayerHPBar"), false)
          GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("PlayerHungerBar"), false)
          GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("PlayerStrengthBar"), false)
          GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("PlayerLevelBar"), false)
          GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("GongNengFrameMenuArrow"), false)
          GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("GongNengFrameDeveloperStoreBtn"), false)
          GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("MultiChatBtn"), false)
          GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("ArchiveGradeBtn"), false)
          GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("AdventureNoteBtn"), false)
          GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("InteractiveBtn"), false)
          GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("GVoiceJoinRoomBtn"), false)
          GetInst("MiniUIManager"):GetUI("DeveloperUIRoot"):ChangeBasicOldVisible(getglobal("AccSummonBtn"), false)
        end
      end
    end
    RoomInteractiveData.RoomInfoMgr:GetAllRoomInfoParam()
    local shareParam = RoomInteractiveData.RoomInfoMgr:GetShareCurRoomParam() or {}
    if shareParam.teamMode then
      SetEnterMainMenuBy("")
    end
  end,
  IsSocialHallRoom = function(self)
    local ClientCurGame = self.RoomInfoMgr:InFunc_GetMultGameObj()
    if ClientCurGame and ROOM_SERVER_RENT == GetClientInfo():getRoomHostType() and RentPermitCtrl:IsQuickUpRentRoom() and GetInst("SocialHallDataMgr") then
      local mapid = G_GetFromMapid()
      local roomid = RentPermitCtrl:GetRentRoomID()
      if GetInst("SocialHallDataMgr"):IsInSocialGameModel(mapid, roomid) then
        return true, mapid, roomid
      end
    end
    return false
  end,
  NotifyMyTeamDesc = function(self)
    local isSoical, mapid, roomid = self:IsSocialHallRoom()
    if isSoical then
      local desc, isLeader = GetInst("TeamupService"):GetMyTeamDesc()
      if isLeader and desc.id then
        desc.roomid = roomid
        SandboxLuaMsg.sendToHost(SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_CLOUD_NOTFIY_MEMBER_TEAM_DESC_TOHOST, desc)
      else
        SandboxLuaMsg.sendToHost(SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_CLOUD_NOTFIY_MEMBER_TEAM_DESC_TOHOST, {})
      end
    end
  end,
  OnPlayerLeave = function(self, uin)
    if RoomInteractiveData.memberOutTeamDescs[uin] then
      RoomInteractiveData.memberOutTeamDescs[uin] = nil
      self:CheckMemberOutTeamDescNotify()
    end
  end,
  CheckMemberOutTeamDescNotify = function(self)
    local tk = gFunc_getmd5(table_tostring(RoomInteractiveData.memberOutTeamDescs) or "")
    if RoomInteractiveData.memberOutTeamTk ~= tk then
      RoomInteractiveData.memberOutTeamTk = tk
      SandboxLua.eventDispatcher:Emit(nil, "OnRoom_Member_Out_Team_Changed", MNSandbox.SandboxContext())
    end
  end,
  FindMsgInfoById = function(msgId)
    for i = 1, #RoomInteractiveData.chatMsg do
      local msgInfo = RoomInteractiveData.chatMsg[i]
      if msgInfo.id == msgId then
        return msgInfo
      end
    end
    return nil
  end,
  FindPermitsMsgInfosByUin = function(uin)
    local t_msgInfos = {}
    for i = 1, #RoomInteractiveData.chatMsg do
      local msgInfo = RoomInteractiveData.chatMsg[i]
      if msgInfo.uin == uin and msgInfo.type == "permits_msg" and not msgInfo.result then
        table.insert(t_msgInfos, msgInfo)
      end
    end
    return t_msgInfos
  end,
  RoomInfoMgr = {
    CacheInfos = {},
    PropertyCfg = {
      maxPlayerNum = {
        methodNameRentSet = "setMaxPlayerNum",
        methodNameGet = "getMaxPlayerNum",
        methodNameSet = "setMaxPlayerNum",
        cbSet = function()
          OnChangeNumOfPlayers()
        end,
        valueType = "number",
        clientLuaCache = true
      },
      publicType = {
        methodNameGet = "getPublicType",
        methodNameSet = "setPublicType",
        valueType = "number",
        clientLuaCache = true
      },
      canTrace = {
        methodNameGet = "getCanTrace",
        methodNameSet = "setCanTrace",
        valueType = "number",
        cbSet = function()
          UpdateRoomSetInvitePermitObj()
        end,
        clientLuaCache = true
      },
      roomConnectMode = {
        methodNameGet = "getRoomConnectMode",
        valueType = "number",
        clientLuaCache = true
      },
      hostPassword = {
        methodNameRentSet = "setHostPassword",
        methodNameGet = "getHostPassword",
        methodNameSet = "setHostPassword",
        valueType = "string",
        clientLuaCache = true
      },
      maxPlayerSetLimit = {
        methodNameGet = "getCurGameMaxPlayerSetLimit",
        valueType = "number",
        clientLuaCache = true
      }
    },
    InFunc_GetMultGameObj = function(self)
      if not ClientGameMgr then
        return
      end
      local m_CurGame = ClientGameMgr:getCurGame()
      if not m_CurGame or not m_CurGame:isInGame() then
        m_CurGame = ClientGameMgr:getLoadingGame()
      end
      if not m_CurGame or not m_CurGame:isInGame() then
        return
      end
      local tt = m_CurGame:getTypeName()
      if tt ~= "MpGameSurvive" and tt ~= "UGCMpGame" then
        return
      end
      m_CurGame = tolua.cast(m_CurGame, m_CurGame:getTypeName())
      return m_CurGame
    end,
    NotifyRoomInfoParamChanged = function(self, chatMsgId)
      local ClientCurGame = self:InFunc_GetMultGameObj()
      if not ClientCurGame or ClientCurGame:getTypeName() ~= "MpGameSurvive" and ClientCurGame:getTypeName() ~= "UGCMpGame" then
        return
      end
      if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
        local isHost = GetIsHost(AccountManager:getUin())
        if isHost then
          Interactive_NotifyRoomInfoParam()
          if ClientCurGame.hostUpdateRoomInfoToServer then
            ClientCurGame:hostUpdateRoomInfoToServer()
          end
          if chatMsgId and GetS(chatMsgId) then
            GameEventQue:postChatEvent(1, nil, GetS(chatMsgId))
          end
        end
      elseif RentPermitCtrl:IsSelfPersonalQuickUpRentRoom() then
        local content = RoomInteractiveData.RoomInfoMgr:GetAllRoomInfoParam()
        content.chatMsgId = chatMsgId
        playerUin = tonumber(playerUin)
        SandboxLuaMsg.sendToHost(SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_CLOUD_ROOM_INFO_CHANGED_TOHOST, content)
      end
    end,
    ChangeRoomInfoParam = function(self, protoKey, value, notNotify)
      local ClientCurGame = self:InFunc_GetMultGameObj()
      if not ClientCurGame or ClientCurGame:getTypeName() ~= "MpGameSurvive" and ClientCurGame:getTypeName() ~= "UGCMpGame" then
        return
      end
      local propertyCfg = self.PropertyCfg[protoKey]
      if not propertyCfg or propertyCfg.valueType ~= type(value) then
        return
      end
      local isHost = GetIsHost(AccountManager:getUin())
      if propertyCfg then
        if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
          local rt = false
          if ClientCurGame[propertyCfg.methodNameSet] and ClientCurGame[propertyCfg.methodNameSet](ClientCurGame, value) then
            if isHost and not notNotify then
              self:NotifyRoomInfoParamChanged()
            end
            rt = true
          end
          if propertyCfg.clientLuaCache then
            self.CacheInfos[protoKey] = value
            rt = true
          end
          if rt and "function" == type(propertyCfg.cbSet) then
            pcall(propertyCfg.cbSet)
          end
          return rt
        else
          if ClientCurGame[propertyCfg.methodNameRentSet] and ClientCurGame[propertyCfg.methodNameRentSet](ClientCurGame, value) then
            rt = true
          end
          if propertyCfg.clientLuaCache then
            self.CacheInfos[protoKey] = value
            rt = true
          end
          if rt and "function" == type(propertyCfg.cbSet) then
            pcall(propertyCfg.cbSet)
          end
          if RentPermitCtrl:IsSelfPersonalQuickUpRentRoom() and not notNotify then
            self:NotifyRoomInfoParamChanged()
          end
          return rt
        end
      end
      return
    end,
    GetRoomInfoParam = function(self, protoKey, defaultValue)
      local ClientCurGame = self:InFunc_GetMultGameObj()
      if not ClientCurGame or ClientCurGame:getTypeName() ~= "MpGameSurvive" and ClientCurGame:getTypeName() ~= "UGCMpGame" then
        return defaultValue
      end
      local propertyCfg = self.PropertyCfg[protoKey]
      if propertyCfg then
        if GetIsHost(AccountManager:getUin()) or not propertyCfg.clientLuaCache then
          if ClientCurGame[propertyCfg.methodNameGet] then
            return ClientCurGame[propertyCfg.methodNameGet](ClientCurGame)
          else
            return self.CacheInfos[protoKey] or defaultValue
          end
        else
          if not defaultValue and not self.CacheInfos[protoKey] and ClientCurGame[propertyCfg.methodNameGet] then
            self.CacheInfos[protoKey] = ClientCurGame[propertyCfg.methodNameGet](ClientCurGame)
          end
          return self.CacheInfos[protoKey] or defaultValue
        end
      end
      return defaultValue
    end,
    GetAllRoomInfoParam = function(self)
      local ret = {}
      for key, _ in pairs(self.PropertyCfg) do
        ret[key] = self:GetRoomInfoParam(key)
      end
      return ret
    end,
    GameData_CanFriendTrace = function()
      return GetClientInfo():getGameData("cantrace") == 1
    end,
    GetShareCurRoomParam = function(self)
      local ClientCurGame = self:InFunc_GetMultGameObj()
      if ClientCurGame and AccountManager and AccountManager:getMultiPlayer() > 0 and ClientCurGame and ClientCurGame:isInGame() then
        local exdata = self:GetAllRoomInfoParam()
        exdata.hostType = GetGameInfo():GetRoomHostType()
        exdata.roomlabel = RoomInteractiveData.cur_gameLabel or 0
        exdata.roomtype = RoomInteractiveData.curMapwid or 0
        exdata.roomname = RoomInteractiveData.curRoomName or ""
        exdata.roomserverindex = GetRoomServerIndexFromCache and GetRoomServerIndexFromCache() or 0
        exdata.teamMode = false
        if not exdata.maxPlayerNum then
          exdata.maxPlayerNum = RoomInteractiveData.RoomInfoMgr:GetRoomInfoParam("maxPlayerNum")
        end
        exdata.curPlayerNum = ClientCurGame:getNumPlayerBriefInfo() + 1
        if ROOM_SERVER_RENT == exdata.hostType then
          if RentPermitCtrl:IsPersonalQuickUpRentRoom() then
            exdata.canFriendTrace = self:checkFridCanTraceRent(true, exdata.canTrace, exdata.publicType, 0)
            exdata.canSearch = self:checkCanSearch(exdata.hostType, exdata.canTrace, exdata.publicType, 0)
            if RentPermitCtrl:IsPersonalQuickUpRentRoom(true) then
              exdata.canFriendTrace = false
              exdata.teamMode = true
            end
          else
            exdata.canFriendTrace = self:GameData_CanFriendTrace()
            exdata.canSearch = true
            exdata.publicType = 0
          end
          local canTrace = GetIWorldConfig():getGameData("cantrace")
          exdata.canFriendTrace = exdata.canFriendTrace and canTrace ~= 0
          exdata.isHost = false
          exdata.roomID = RentPermitCtrl:GetRentRoomID()
          exdata.isSocialHallRoom = RoomInteractiveData:IsSocialHallRoom()
          exdata.roomConnectMode = 0
          local rentRoomInfo = RentPermitCtrl.rentRoomInfo
          if rentRoomInfo then
            if rentRoomInfo._k_ then
              exdata.isCloudArchive = true
            end
            exdata.auth_af = rentRoomInfo.auth and rentRoomInfo.auth.af
            exdata.auth_awl = rentRoomInfo.auth and rentRoomInfo.auth.awl
            exdata.friend_interact = rentRoomInfo.friend_interact
          end
        else
          if AccountManager:getMultiPlayer() > 0 then
            exdata.canFriendTrace = self:checkFridCanTraceP2P(exdata.canTrace, exdata.publicType, exdata.roomConnectMode, IsRoomOwner())
          else
            exdata.canFriendTrace = false
          end
          exdata.canSearch = self:checkCanSearch(exdata.hostType, exdata.canTrace, exdata.publicType, exdata.roomConnectMode)
          exdata.isHost = GetIsHost(AccountManager:getUin())
          exdata.roomID = tostring(ClientCurGame:getHostUin())
          exdata.teamMode = exdata.roomConnectMode == 2
          exdata.isSocialHallRoom = false
        end
        exdata.roomHostClientVer = math.floor(GetClientInfo():GetClientVersion() / 256)
        exdata.canTrace = nil
        return exdata
      end
      return {}
    end,
    parseRoomDescToShare = function(self, roomDesc, isOwner)
      local exdata
      local roomType = GetInst("RoomService"):GetRoomType(roomDesc)
      if roomType == AllRoomManager.RoomType.Normal then
        exdata = {}
        exdata.hostType = ROOM_BY_PLAYER
        exdata.canFriendTrace = self:checkFridCanTraceP2P(roomDesc.owner_can_trace, roomDesc.public_type, roomDesc.connect_mode, isOwner)
        exdata.canSearch = self:checkCanSearch(exdata.hostType, roomDesc.owner_can_trace, roomDesc.public_type, roomDesc.connect_mode)
        exdata.isHost = tonumber(roomDesc.owneruin) == AccountManager:getUin()
        exdata.roomID = tostring(roomDesc.owneruin)
        exdata.maxPlayerNum = tonumber(roomDesc.maxplayers) or 6
        exdata.publicType = roomDesc.public_type
        exdata.roomConnectMode = roomDesc.connect_mode
      elseif roomType == AllRoomManager.RoomType.CloudServer or roomType == AllRoomManager.RoomType.QuickupCloudServer then
        exdata = {}
        exdata.hostType = ROOM_SERVER_RENT
        if roomDesc.personal == 1 then
          exdata.canFriendTrace = self:checkFridCanTraceRent(true, roomDesc.can_trace, roomDesc.public_type, 0)
          exdata.canSearch = self:checkCanSearch(exdata.hostType, roomDesc.can_trace, roomDesc.public_type, 0)
          exdata.publicType = roomDesc.public_type or 0
        else
          exdata.canFriendTrace = true
          exdata.canSearch = true
          exdata.publicType = 0
        end
        exdata.isHost = false
        exdata.roomID = roomDesc._k_ or roomDesc.roomid
        exdata.maxPlayerNum = tonumber(roomDesc.player_max) or tonumber(roomDesc.room_cap) or 6
        exdata.roomConnectMode = 0
        exdata.canTrace = nil
      end
      return exdata
    end,
    checkFridCanTraceP2P = function(self, canTrace, publicType, roomConnectMode, isOwner)
      local canFriendTrace = false
      canTrace = canTrace or 0
      publicType = publicType or 0
      if 0 == publicType then
        canFriendTrace = canTrace and hasbit(canTrace, RoomInteractiveData.TraceBit.FridTrace) or true
        canFriendTrace = canFriendTrace and 2 ~= roomConnectMode
        canFriendTrace = canFriendTrace and self:GameData_CanFriendTrace()
      else
        canFriendTrace = false
      end
      return canFriendTrace
    end,
    checkFridCanTraceRent = function(self, isPersonal, canTrace, publicType, roomConnectMode)
      local canFriendTrace = false
      if isPersonal then
        canFriendTrace = canTrace and hasbit(canTrace, RoomInteractiveData.TraceBit.FridTrace) or true
        canFriendTrace = canFriendTrace and self:GameData_CanFriendTrace()
      else
        canFriendTrace = true
        canFriendTrace = canFriendTrace and self:GameData_CanFriendTrace()
      end
      return canFriendTrace
    end,
    checkCanSearch = function(self, hostType, canTrace, publicType, roomConnectMode)
      if ROOM_SERVER_RENT == hostType then
        canTrace = canTrace or 7
        publicType = publicType or 0
      else
        canTrace = canTrace or 0
        publicType = publicType or 0
      end
      local ret = hasbit(canTrace or 0, tobit(2))
      ret = ret or 0 == publicType
      ret = ret and 1 ~= roomConnectMode and 2 ~= roomConnectMode
      return ret
    end,
    getFridTraceVale = function(self, canTrace)
      return hasbit(canTrace or 0, tobit(1)) and 1 or 0
    end,
    Clean = function(self)
      self.CacheInfos = {}
    end
  },
  TraceBit = {
    FridTrace = tobit(1),
    Search = tobit(2),
    PerRentInvite = tobit(3),
    Undisturbed = tobit(4),
    SingleStartP2P = tobit(5)
  },
  SetUndisturbTraceValue = function(self, canTrace, value)
    canTrace = canTrace or 0
    if value then
      canTrace = setbit(canTrace, self.TraceBit.Undisturbed)
      canTrace = clearbit(canTrace, self.TraceBit.FridTrace)
      canTrace = clearbit(canTrace, self.TraceBit.Search)
    else
      canTrace = clearbit(canTrace, self.TraceBit.Undisturbed)
      canTrace = setbit(canTrace, self.TraceBit.FridTrace)
      canTrace = setbit(canTrace, self.TraceBit.Search)
    end
    return canTrace
  end,
  SetSingleStartP2P = function(self, canTrace, value)
    canTrace = canTrace or 0
    if value then
      canTrace = setbit(canTrace, self.TraceBit.SingleStartP2P)
    else
      canTrace = clearbit(canTrace, self.TraceBit.SingleStartP2P)
    end
    return canTrace
  end,
  IsP2pSingleRoom = function(self)
    local canTrace = self.RoomInfoMgr:GetRoomInfoParam("canTrace") or 0
    local connectMode = self.RoomInfoMgr:GetRoomInfoParam("roomConnectMode")
    local ret = hasbit(canTrace, self.TraceBit.SingleStartP2P) and connectMode ~= 2
    local isPublic = hasbit(canTrace, self.TraceBit.SingleStartP2P) and connectMode ~= 2
    return hasbit(canTrace, self.TraceBit.SingleStartP2P) and connectMode ~= 2
  end,
  IsPublic = function(self)
    return self.RoomInfoMgr:GetRoomInfoParam("publicType") == 0
  end,
  canOperatePublic = function(self)
    if RentPermitCtrl:IsRentRoom() then
      return false, not RentPermitCtrl:IsPersonalQuickUpRentRoom()
    elseif AccountManager:getMultiPlayer() > 0 then
      local connectMode = self.RoomInfoMgr:GetRoomInfoParam("roomConnectMode")
      local isP2pSingleRoom = self:IsP2pSingleRoom()
      if isP2pSingleRoom and 0 == connectMode then
        return IsRoomOwner(), true
      else
        return false, false
      end
    end
    return false, false
  end,
  AcceptClientUins = {},
  AddAcceptClientUin = function(self, uin, fromUin, outTime)
    if IsRoomOwner() and uin and outTime then
      local cacheTime = self.AcceptClientUins[uin]
      if cacheTime and cacheTime <= 0 then
        return 0
      end
      if fromUin == AccountManager:getUin() then
        self.AcceptClientUins[uin] = 0
      else
        self.AcceptClientUins[uin] = getServerTime() + outTime + 20
      end
      return self.AcceptClientUins[uin]
    end
    return nil
  end,
  SetFriendWordData = function(self, data)
    self.invitefriend_wordData = data
  end
}
SandboxLua.eventDispatcher:CreateEvent(nil, "OnRoom_Member_Out_Team_Changed")
local RoomInteractiveData = _G.RoomInteractiveData
g_RoomUIFrameFuncOptionFactory = nil

function if_open_translate_room(num)
  if isAbroadEvn() and gFunc_if_open_abroadenv_translate_room then
    return gFunc_if_open_abroadenv_translate_room(num)
  else
    return if_open_google_translate_room(num)
  end
end

function getSpectatorIconStr(uin)
  Log("getSpectatorIconStr")
  if ClientCurGame and ClientCurGame:isInGame() == false then
    Log("getSpectatorIconStr1")
    return ""
  else
    local briefInfo
    if uin ~= AccountManager:getUin() then
      briefInfo = ClientCurGame:findPlayerInfoByUin(uin)
    else
      briefInfo = ClientCurGame:getPlayerBriefInfo(-1)
    end
    if briefInfo ~= nil and briefInfo.teamid == 999 then
      return "#A214"
    elseif briefInfo ~= nil and briefInfo.inSpectator == 1 then
      return "#A213"
    else
      return ""
    end
  end
end

function RoomUIFrameHelpBtn_OnClick()
  local name = this:GetName()
  local title = getglobal("RoomUIHelpFrameHeadTitle")
  if name == "RoomUIFrameHelpBtn" then
    title:SetText(GetS(1172))
  else
    title:SetText(GetS(9690))
  end
  RoomUIHelpFrame_OnLoad(name)
  getglobal("RoomUIHelpFrame"):Show()
end

function RoomUIFrameLeftFriendBtn_OnClick()
  getglobal("RoomUIFrame"):Hide()
  getglobal("FriendUIFrame"):Show()
  getglobal("FriendUIFrameLeftAttention"):Show()
end

function RoomUIFrameLeftMailBtn_OnClick()
end

function RoomUIFrame_OnLoad()
  SetRoomUIBtn("RoomUIFrameLeftListBtn")
  SetRoomUIBtn("RoomUIFrameLeftSetBtn")
  SetRoomUIBtn("RoomUIFrameLeftQRBtn")
  RoomUIFrame_AddGameEvent()
  this:setUpdateTime(1)
  getglobal("RoomUIFrameHalfTilteBkg"):SetSize(712, 56)
  getglobal("RoomUIFrameHalfTilteBkg"):SetPoint("topleft", "RoomUIFrameHalfTilte", "topleft", -128, 0)
  getglobal("RoomUIFrameHalfTilteBkgLeft"):SetSize(431, 56)
  getglobal("RoomUIFrameHalfTilteBkgLeft"):SetPoint("topleft", "RoomUIFrameHalfTilte", "topleft", -128, 0)
end

function RoomUIFrame_OnUpdate()
end

function SetRoomUIBtn(btnName)
  local name = getglobal(btnName .. "Name")
  if string.find(btnName, "ListBtn") then
    name:SetText(GetS(1173))
  elseif string.find(btnName, "SetBtn") then
    name:SetText(GetS(3093))
  elseif string.find(btnName, "QRBtn") then
    name:SetText(GetS(3509))
  end
end

function RoomUIFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.OnClick, function(context)
    NewEventBridgeOldEvent(GameEventType.OnClick, context)
    arg1 = GameEventType.OnClick
    RoomUIFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.OnCheck, function(context)
    NewEventBridgeOldEvent(GameEventType.OnCheck, context)
    arg1 = GameEventType.OnCheck
    RoomUIFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.OnEnterPressed, function(context)
    NewEventBridgeOldEvent(GameEventType.OnEnterPressed, context)
    arg1 = GameEventType.OnEnterPressed
    RoomUIFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.OnMouseEnter, function(context)
    NewEventBridgeOldEvent(GameEventType.OnMouseEnter, context)
    arg1 = GameEventType.OnMouseEnter
    RoomUIFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.OnMouseLeave, function(context)
    NewEventBridgeOldEvent(GameEventType.OnMouseLeave, context)
    arg1 = GameEventType.OnMouseLeave
    RoomUIFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.OnMouseDownUpdate, function(context)
    NewEventBridgeOldEvent(GameEventType.OnMouseDownUpdate, context)
    arg1 = GameEventType.OnMouseDownUpdate
    RoomUIFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.OnMouseUp, function(context)
    NewEventBridgeOldEvent(GameEventType.OnMouseUp, context)
    arg1 = GameEventType.OnMouseUp
    RoomUIFrame_OnEvent()
  end)
end

function RoomUIFrame_OnEvent()
  SpamPreventionPresenter:onGameEvent(arg1)
end

function RoomUIFrame_OnShow()
  if ClientCurGame and ClientCurGame:isInGame() and ClientCurGame.setClickEffectEnabled then
    ClientCurGame:setClickEffectEnabled(true)
  end
  if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() or RoomInteractiveData.connect_mode == 2 then
    getglobal("RoomUIFrameLeftQRBtn"):Hide()
  else
    getglobal("RoomUIFrameLeftQRBtn"):Show()
  end
  local titleName = getglobal("RoomUIFrameTitleName")
  titleName:SetText(GetS(1172))
  local roomnameFrame = getglobal("RoomUIFrameRoomName")
  local roomnameFont = getglobal("RoomUIFrameRoomNameFont")
  if RoomInteractiveData.curInRoomName and RoomInteractiveData.curInRoomName ~= "" then
    local filteredName = DefMgr:filterString(RoomInteractiveData.curInRoomName)
    roomnameFont:SetText("( " .. filteredName .. " )")
    roomnameFrame:SetPoint("bottomleft", "RoomUIFrameTitleName", "bottomleft", titleName:GetTextExtentWidth(titleName:GetText()) + 15, 0)
  else
    roomnameFont:SetText("")
  end
  if IsQuickUpRentRoom() and IsInTeamupMode() then
    local teamName = DefMgr:filterString(GetInst("TeamupService"):GetTeamName())
    roomnameFont:SetText(teamName)
  end
  if not getglobal("RoomUIFrame"):IsReshow() and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
  RoomUIBtnFunc2BtnName("ListBtn")
  RoomInteractiveData:UpdateRoomChat()
  SetArchiveDealMsg(false)
  UpdateChatRedTag()
  if IsProtectMode() then
    getglobal("RoomUIFrameCenterProtectTipFrame"):Show()
  end
  if GetChannelConfig():getVersionParamInt("JoinRoomQREnabled", 0) == 0 then
    getglobal("RoomUIFrameLeftQRBtn"):Hide()
  end
  RoomUIFrame_ShowCloudMangeView()
  getglobal("RoomUIFrameCenterTipsTxt"):SetText(GetS(4718) .. "#n\n" .. GetS(31051))
  local isRoomOwner = IsRoomOwner() or AccountManager:getMultiPlayer() == 0
  local isInCollaborationMode = IsArchiveMapCollaborationMode()
  if isInCollaborationMode and RoomInteractiveData.connect_mode ~= 2 then
    getglobal("RoomUIFrameReportBtn"):Show()
    getglobal("RoomUIFrameCollaborationText"):Show()
    getglobal("RoomUIFrameCollaborationText"):SetText(GetS(25820), 255, 0, 0)
    if isRoomOwner then
      getglobal("RoomUIFrameReportBtn"):Disable()
      getglobal("RoomUIFrameReportBtn"):SetGray(true)
    else
      getglobal("RoomUIFrameReportBtn"):Enable()
      getglobal("RoomUIFrameReportBtn"):SetGray(false)
    end
  else
    getglobal("RoomUIFrameReportBtn"):Hide()
    getglobal("RoomUIFrameCollaborationText"):Hide()
  end
  if RentPermitCtrl:IsPersonalQuickUpRentRoom() and IsInTeamupMode() then
    getglobal("RoomUIFrameCollaborationText"):Hide()
  end
  if IsInHomeLandMap() then
    local titleName = getglobal("RoomUIFrameHalfTilteName")
    titleName:SetText(GetS(1172))
    getglobal("RoomUIFrameHalfCloseBtn"):Show()
    getglobal("RoomUIFrameHalfTilte"):Show()
    getglobal("RoomUIFrameHalfBkg"):Show()
    getglobal("RoomUIFrameCloseBtn"):Hide()
    getglobal("RoomUIFrameTitle"):Hide()
    getglobal("RoomUIFrameCenter"):Hide()
    getglobal("RoomUIFrameBkg"):Hide()
    getglobal("RoomUIFrameReportBtn"):Hide()
    getglobal("RoomUIFrameRoomName"):Hide()
    getglobal("RoomUIFrameLeftSetBtn"):Hide()
    getglobal("RoomUIFrameLeftQRBtn"):SetPoint("left", "RoomUIFrameLeftListBtn", "right", 3, 0)
    getglobal("RoomUIFrameLeftBkg"):SetPoint("topleft", "RoomUIFrameLeft", "topleft", -128, 0)
    getglobal("RoomUIFrameCollaborationText"):Hide()
    getglobal("RoomUIFrameFrameShadow"):Hide()
    getglobal("RoomUIFrameFrameShadow2"):Hide()
  else
    getglobal("RoomUIFrameHalfCloseBtn"):Hide()
    getglobal("RoomUIFrameHalfTilte"):Hide()
    getglobal("RoomUIFrameHalfBkg"):Hide()
    getglobal("RoomUIFrameCloseBtn"):Show()
    getglobal("RoomUIFrameTitle"):Show()
    getglobal("RoomUIFrameCenter"):Show()
    getglobal("RoomUIFrameBkg"):Show()
    getglobal("RoomUIFrameRoomName"):Show()
    getglobal("RoomUIFrameLeftSetBtn"):Show()
    getglobal("RoomUIFrameLeftQRBtn"):SetPoint("left", "RoomUIFrameLeftSetBtn", "right", 3, 0)
    getglobal("RoomUIFrameLeftBkg"):SetPoint("topleft", "RoomUIFrameLeft", "topleft", 0, 0)
    getglobal("RoomUIFrameFrameShadow"):Show()
    getglobal("RoomUIFrameFrameShadow2"):Show()
  end
  RoomInteractiveData.isShowTip = true
  standReportEvent("1003", "ROOM_INFORMATION", "-", "view")
  local room_info = RentPermitCtrl.rentRoomInfo
  if room_info and room_info.isCloudArchive then
    RoomUIFrame_RefreshCloudArchiveInfo(room_info._k_)
  end
end

function RoomUIFrame_OnHide()
  if not getglobal("RoomUIFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  if ClientCurGame and ClientCurGame:isInGame() and ClientCurGame.setClickEffectEnabled then
    ClientCurGame:setClickEffectEnabled(false)
  end
  getglobal("RoomUIFrameFuncOption"):Hide()
  getglobal("RoomUIFrameCenterFuncFrame"):Hide()
  getglobal("RoomUIFrameInviteFriendFrame"):Hide()
  SetArchiveDealMsg(true)
  getglobal("RoomUIHelpFrame"):Hide()
  if GetInst("UIManager"):GetCtrl("CloudServerManagement") then
    GetInst("UIManager"):GetCtrl("CloudServerManagement"):CloseManagementPanel()
  end
  getglobal("CloudServerNotice"):Hide()
  RestCacheGamePlayersData()
end

function RoomUIFrame_ShowCloudMangeView()
  if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() and GetIsHost(AccountManager:getUin()) then
    getglobal("RoomUIFrameSetOptionManage"):Show()
  else
    getglobal("RoomUIFrameSetOptionManage"):Hide()
  end
end

function RoomUIFrame_SetChatBubbleSwitchState()
  if not CurWorld then
    return
  end
  local openstatus = 0
  local owId = CurWorld:getOWID()
  local mapIdStr = tostring(owId)
  local isOpenB = GetInst("ShareArchiveInterface"):WDescChatBubbleValue(owId) or false
  local data = getkv("map_chatBubble_switchState")
  if isOpenB then
    openstatus = 1
    if data and data[mapIdStr] then
      openstatus = data[mapIdStr]
    end
  end
  SetSwitchBtnState("RoomUIFrameSetOptionChatBubbleSwitch", openstatus)
  RentPermitCtrl:SetChatBubbleSwitchState(openstatus)
end

function RoomUIBtn_OnClick()
  local btnName = this:GetName()
  if string.find(btnName, "ListBtn") then
    RoomUIBtnFunc2BtnName("ListBtn")
  elseif string.find(btnName, "SetBtn") then
    RoomUIBtnFunc2BtnName("SetBtn")
  elseif string.find(btnName, "QRBtn") then
    RoomUIBtnFunc2BtnName("QRBtn")
  end
end

function RoomUIBtnFunc2BtnName(btnName)
  HideAllRoomUIBtnCheck()
  if string.find(btnName, "ListBtn") then
    getglobal("RoomUIFrameLeftListBtnChecked"):Show()
    getglobal("RoomUIFrameSet"):Hide()
    getglobal("RoomUIFrameQR"):Hide()
    getglobal("RoomUIFramePlayer"):Show()
    getglobal("RoomUIFrameLeftListBtnName"):SetTextColor(76, 76, 76)
    getglobal("RoomUIFrameLeftSetBtnName"):SetTextColor(191, 228, 227)
    getglobal("RoomUIFrameLeftQRBtnName"):SetTextColor(191, 228, 227)
  elseif string.find(btnName, "SetBtn") then
    getglobal("RoomUIFrameLeftSetBtnChecked"):Show()
    getglobal("RoomUIFramePlayer"):Hide()
    getglobal("RoomUIFrameQR"):Hide()
    RentPermitCtrl:RoomPermissionShow()
    getglobal("RoomUIFrameSet"):Show()
    getglobal("RoomUIFrameLeftSetBtnName"):SetTextColor(76, 76, 76)
    getglobal("RoomUIFrameLeftListBtnName"):SetTextColor(191, 228, 227)
    getglobal("RoomUIFrameLeftQRBtnName"):SetTextColor(191, 228, 227)
  elseif string.find(btnName, "QRBtn") then
    getglobal("RoomUIFrameLeftQRBtnChecked"):Show()
    getglobal("RoomUIFramePlayer"):Hide()
    getglobal("RoomUIFrameSet"):Hide()
    getglobal("RoomUIFrameQR"):Show()
    getglobal("RoomUIFrameLeftQRBtnName"):SetTextColor(76, 76, 76)
    getglobal("RoomUIFrameLeftListBtnName"):SetTextColor(191, 228, 227)
    getglobal("RoomUIFrameLeftSetBtnName"):SetTextColor(191, 228, 227)
  end
  RoomUIFrameSetLayout()
end

function RoomUIFrameSetLayout()
  local objNames = {
    "RoomPermits",
    "RentSubPermits",
    "DisableItem",
    "RandSpawn",
    "RoomVoice",
    "Mic",
    "Speaker",
    "TeamMic",
    "TeamSpeaker",
    "Blacklist",
    "AllMute",
    "SpamPrevention",
    "MusicPlayer",
    "ChatBubble",
    "Notice",
    "Manage",
    "TeamAllVoice"
  }
  local preName = "RoomUIFrameSetOption"
  local planeName = preName .. "Plane"
  local spaceY = 10
  local offsetY = 0
  for _, name in ipairs(objNames) do
    local obj = getglobal(preName .. name)
    if obj and obj:IsShownSelf() then
      obj:SetPoint("top", planeName, "top", 0, offsetY)
      offsetY = offsetY + obj:GetHeight() + spaceY
    end
  end
  local slider_plane = getglobal(planeName)
  if offsetY < 884 then
    slider_plane:SetHeight(884)
  else
    slider_plane:SetHeight(offsetY + 20)
  end
end

function HideAllRoomUIBtnCheck()
  getglobal("RoomUIFrameLeftListBtnChecked"):Hide()
  getglobal("RoomUIFrameLeftSetBtnChecked"):Hide()
  getglobal("RoomUIFrameLeftQRBtnChecked"):Hide()
end

function RoomUIFrameLeftRoomChat()
end

function RoomUIFrameCloseBtn_OnClick()
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER", "Close", "click")
  getglobal("RoomUIFrame"):Hide()
  RoomInteractiveData.isShowTip = false
  if RoomInteractiveData.offsetY and RoomInteractiveData.offsetY < 0 then
    getglobal("RoomChatBox"):setCurOffsetY(RoomInteractiveData.offsetY)
    RoomInteractiveData.offsetY = 0
  end
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("FriendUIFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function RoomUIFramePlayer_OnLoad()
  this:setUpdateTime(0.1)
  for i = 1, RoomInteractiveData.maxTeamNum do
    local teamBtn = getglobal("AdjustTeamBtn" .. i)
    teamBtn:SetPoint("top", "RoomUIFrameFuncOptionAdjustTeamFrame", "top", 0, 14 + (i - 1) * 54)
    local teamIcon = getglobal("AdjustTeamBtn" .. i .. "Icon")
    teamIcon:SetTexUV(RoomInteractiveData.teamData[i].iconUvName)
  end
  local teamBtn = getglobal("AdjustTeamBtn998")
  teamBtn:SetPoint("top", "RoomUIFrameFuncOptionAdjustTeamFrame", "top", 0, 14 + RoomInteractiveData.maxTeamNum * 54)
  local teamIcon = getglobal("AdjustTeamBtn998Icon")
  teamIcon:SetTexUV(RoomInteractiveData.teamData[998].iconUvName)
  teamBtn = getglobal("AdjustTeamBtn999")
  teamBtn:SetPoint("top", "RoomUIFrameFuncOptionAdjustTeamFrame", "top", 0, 14 + RoomInteractiveData.maxTeamNum * 54 + 54)
  teamIcon = getglobal("AdjustTeamBtn999Icon")
  teamIcon:SetTexUV(RoomInteractiveData.teamData[999].iconUvName)
end

function RoomUIFramePlayer_OnShow()
  local hosticon = getglobal("RoomUIFramePlayerHostIcon")
  if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    hosticon:SetTextureHuiresXml("ui/mobile/texture0/room.xml")
    hosticon:SetTexUV("icon_cloud")
    if ClientCurGame then
      local roomId = GetGameInfo():GetCurrentRentRoomId()
      local room_uin = GetGameInfo():GetCurrentRentRoomUin()
      getglobal("RoomUIFramePlayerHostMini"):SetText(room_uin .. "_" .. roomId)
    end
  else
    hosticon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
    hosticon:SetTexUV("icon_home")
    if ClientCurGame then
      getglobal("RoomUIFramePlayerHostMini"):SetText(ClientCurGame:getHostUin())
    end
  end
  RoomUIFramePlayerInfo_OnUpdate()
end

function RoomUIFramePlayer_OnUpdate()
  if RoomInteractiveData.curOptionFuncBriefInfo.uin == nil and getglobal("RoomUIFrameFuncOption"):IsShown() then
    getglobal("RoomUIFrameFuncOption"):Hide()
  end
  for i = #RoomInteractiveData.t_KickInfo, 1, -1 do
    if RoomInteractiveData.t_KickInfo[i].time < 0 then
      if RentPermitCtrl:IsRentRoom() then
        local info = RoomInteractiveData.t_KickInfo[i]
        RentPermitCtrl:KickPlayer(info.uin, 1, info.name, info.kickername, info.kickertype)
      else
        AccountManager:requestRoomKickPlayer(RoomInteractiveData.t_KickInfo[i].uin)
        local text = GetS(500, RoomInteractiveData.t_KickInfo[i].name)
        ShowGameTips(text, 3)
        local msg = GetS(700, RoomInteractiveData.t_KickInfo[i].name)
        ClientCurGame:sendChat(msg, 1)
      end
      table.remove(RoomInteractiveData.t_KickInfo, i)
    else
      RoomInteractiveData.t_KickInfo[i].time = RoomInteractiveData.t_KickInfo[i].time - arg1
    end
  end
end

function RoomUIPlayer_OnClick()
  local briefInfo
  local uin = this:GetClientUserData(0)
  if uin == AccountManager:getUin() then
    briefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  else
    briefInfo = ClientCurGame:findPlayerInfoByUin(uin)
  end
  if briefInfo then
    if RoomInteractiveData.curOptionFuncBriefInfo.uin and RoomInteractiveData.curPlayerUIName ~= "" then
      local oldUI = getglobal(RoomInteractiveData.curPlayerUIName)
      if oldUI and oldUI:GetClientUserData(0) == RoomInteractiveData.curOptionFuncBriefInfo.uin then
        getglobal(RoomInteractiveData.curPlayerUIName .. "HightLight"):Hide()
      end
    end
    RoomInteractiveData.curOptionFuncBriefInfo = briefInfo
    RoomInteractiveData.curPlayerUIName = this:GetName()
    getglobal(RoomInteractiveData.curPlayerUIName .. "HightLight"):Show()
    UpdateFuncOptionFrame(briefInfo)
    local frameFuncOption = getglobal("RoomUIFrameFuncOption")
    if not frameFuncOption:IsShown() then
      frameFuncOption:Show()
    end
    frameFuncOption:SetClientID(briefInfo.uin)
    SpamPreventionPresenter:requestPlayersSpeakingMaskState(briefInfo.uin)
    SpamPreventionPresenter:requestPlayerMuteState(briefInfo.uin)
    UpdateFuncOptionFramePosAndShow()
    callGlobalFuncByName("Reporters", "RoomUIFramePlayerInfoFrame_OnShow_report")
  end
end

function RoomUIFramePlayerInviteFriendBtn_OnClick()
  callGlobalFuncByName("Reporters", "RoomUIFramePlayerInviteFriendBtn_OnClick_report")
  statisticsGameEvent(1801)
  getglobal("RoomUIFrameInviteFriendFrame"):Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("RoomUIFrameInviteFriendFrame", {enableEscapeClose = true, onAccelKey_Escape = RoomUIFrameInviteFriendFrameCloseBtn_OnClick}, true, true)
  end
  UpdateRoomInviteFriendFrame(true)
  MyOnlineFriendsRefreshUpdate()
  if get_game_env() < 10 then
    standReportEvent("1003", "ROOM_INFORMATION", "-", "view")
    standReportEvent("1003", "ROOM_INFORMATION", "Invite", "click")
  end
end

function RoomUIFramePlayerInfo_getOrderValue(briefInfo, myTeamId)
  if not briefInfo then
    return 9999
  end
  local type = 9
  local authority = PermitsCallModuleScript("getCSAuthority", briefInfo.uin)
  if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    type = authority.Type
  elseif GetIsHost(briefInfo.uin) then
    type = 1
  end
  if briefInfo.inSpectator == 1 and 3 < type then
    if briefInfo.teamid ~= 999 then
      type = 8
    else
      type = 7
    end
  end
  if type == 0 or type == 4 then
    type = 9
  end
  local preValue = briefInfo.teamid * 10
  if briefInfo.teamid == myTeamId then
    preValue = 0
  end
  if briefInfo.uin == AccountManager:getUin() then
    type = 0
  end
  type = preValue + type
  return type
end

function RoomUIFramePlayerInfo_OnLoad()
  this:setUpdateTime(1)
end

function RoomUIFramePlayerInfo_OnEvent()
end

function RoomUIFramePlayerInfo_tableCellAtIndex(tableView, index)
  print("RoomUIFramePlayerInfo_tableCellAtIndex", index)
  index = index + 1
  local briefInfo = RoomInteractiveData.m_BriefInfos[index]
  if not briefInfo then
    return
  end
  local teamMarkTemplate = "RoomTeamMarkTemplate"
  local playerTemPlate = "RoomUIPlayerTemplate"
  local emptyTemplate = "EmptyTemplate"
  local listViewName = "RoomUIFramePlayerInfo"
  local listView = getglobal(listViewName)
  if briefInfo.type_ == "teamMark" then
    local cell, uiIndex = listView:dequeueCell(0, teamMarkTemplate)
    if cell == nil then
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", listViewName .. "TeamMark" .. uiIndex, teamMarkTemplate, listViewName)
    end
    cell:Show()
    local cellName = cell:GetName()
    local teamIcon = getglobal(cellName .. "Icon")
    teamIcon:SetTexUV(RoomInteractiveData.teamData[briefInfo.teamid].uvName)
    teamIcon:SetGray(briefInfo.teamid == 999)
    local teamName = getglobal(cellName .. "Name")
    teamName:SetText(GetS(RoomInteractiveData.teamData[briefInfo.teamid].nameSID))
    return cell
  elseif briefInfo.type_ == "empty" then
    local cell, uiIndex = listView:dequeueCell(0, emptyTemplate)
    if cell == nil then
      local cellName = listViewName .. "Empty" .. uiIndex
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", cellName, emptyTemplate, listViewName)
    end
    cell:Hide()
    return cell
  else
    local cell, uiIndex = listView:dequeueCell(0, playerTemPlate)
    if cell == nil then
      cell = UIFrameMgr:CreateFrameByTemplate("Button", listViewName .. "Player" .. uiIndex, playerTemPlate, listViewName)
    end
    cell:Show()
    local cellName = cell:GetName()
    local curTeamId = briefInfo.teamid
    local name = getglobal(cellName .. "ContentName")
    local nameColor = RoomInteractiveData.teamData[curTeamId] and RoomInteractiveData.teamData[curTeamId].textColor or nil
    if not nameColor or curTeamId == 999 then
      name:SetTextColor(61, 69, 70)
    else
      name:SetTextColor(nameColor.r, nameColor.g, nameColor.b)
    end
    local content = getglobal(cellName .. "Content")
    local icon = getglobal(cellName .. "Icon")
    icon:Hide()
    content:Show()
    content:SetClientID(briefInfo.uin)
    cell:SetClientUserData(0, briefInfo.uin)
    local bkgSelf = getglobal(cellName .. "BkgSelf")
    local bkgMask = getglobal(cellName .. "BkgMask")
    local hightLight = getglobal(cellName .. "HightLight")
    local hostTag = getglobal(cellName .. "ContentHostTag")
    local otherTag = getglobal(cellName .. "ContentOtherTag")
    local head = getglobal(cellName .. "ContentHeadIcon")
    local headFrame = getglobal(cellName .. "ContentHeadFrame")
    local name = getglobal(cellName .. "ContentName")
    local permitPoint = getglobal(cellName .. "ContentPermitPoint")
    local forbidBtn = getglobal(cellName .. "ContentForbidSpeakerBtn")
    local forbidBtnIcon = getglobal(cellName .. "ContentForbidSpeakerBtnIcon")
    local countryFlag = getglobal(cellName .. "ContentCountry")
    if RoomInteractiveData.curOptionFuncBriefInfo.uin == briefInfo.uin then
      hightLight:Show()
      RoomInteractiveData.curPlayerUIName = cellName
    else
      hightLight:Hide()
    end
    if briefInfo.uin == AccountManager:getUin() then
      HeadCtrl:CurrentHeadIcon(head:GetName())
      HeadFrameCtrl:CurrentHeadFrame(headFrame:GetName())
    else
      local isHeadAvt = HeadCtrl:CheckHadAvatarByCustomJson(briefInfo.customjson)
      HeadCtrl:SetPlayerHeadByUin(head:GetName(), briefInfo.uin, briefInfo.model, briefInfo.accountSkinID, isHeadAvt)
      HeadFrameCtrl:SetPlayerheadFrameName(headFrame:GetName(), briefInfo.frameid)
    end
    local filteredName = DefMgr:filterString(briefInfo.nickname)
    name:SetText(filteredName)
    AreaFlagMgr:RefreshCountryFlag(briefInfo.uin, countryFlag)
    AreaFlagMgr:AdapterFlagPosition(filteredName, name, countryFlag)
    local uiVipIcon1 = getglobal(cellName .. "ContentVipIcon1")
    local uiVipIcon2 = getglobal(cellName .. "ContentVipIcon2")
    local vipDisp = UpdateVipIcons(briefInfo.vipinfo, uiVipIcon1, uiVipIcon2)
    name:SetPoint("left", cellName .. "Content", "left", 74 + vipDisp.nextUiOffsetX, -12)
    local hasAuthority = true
    local authority = PermitsCallModuleScript("getCSAuthority", briefInfo.uin)
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      if authority.Type == CS_AUTHORITY_ROOM_OWNER then
        SetHostIcon(hostTag, "icon_cloudowner")
      elseif authority.Type == CS_AUTHORITY_SUPER_MANAGER then
        SetHostIcon(hostTag, "icon_cloudadmin_super")
      elseif authority.Type == CS_AUTHORITY_MANAGER then
        SetHostIcon(hostTag, "icon_cloudadmin")
      elseif authority.Type == CS_AUTHORITY_NORMAL_MEMBER then
        hasAuthority = false
        if ClientCurGame.getGameLeaderUin then
          local gameLeaderUin = ClientCurGame:getGameLeaderUin() or 0
          if 0 < gameLeaderUin and gameLeaderUin == briefInfo.uin then
            SetHostIcon(hostTag, "icon_cloudhouseowner")
            hasAuthority = true
          end
        end
      end
    elseif ClientCurGame and ClientCurGame:isHost(briefInfo.uin) then
      SetHostIcon(hostTag, "icon_houseowner")
    else
      hasAuthority = false
    end
    local spectatorTag = hostTag
    if hasAuthority then
      spectatorTag = otherTag
    else
      otherTag:Hide()
    end
    if briefInfo.inSpectator == 1 then
      if briefInfo.teamid ~= 999 then
        head:SetGray(true)
        SetHostIcon(spectatorTag, "icon_watch")
      else
        head:SetGray(false)
        SetHostIcon(spectatorTag, "icon_referee")
      end
      spectatorTag:Show()
    else
      head:SetGray(false)
      spectatorTag:Hide()
    end
    local isOpenMic = false
    local memberrole = 2
    if briefInfo.YMmicswitch == 1 or briefInfo.uin == AccountManager:getUin() and GetIWorldConfig():getGameData("micswitch") == 1 then
      isOpenMic = true
    end
    if briefInfo.YMmemberrole == YOUME_USER_HOST or briefInfo.YMmemberrole == YOUME_USER_TALKER_FREE or briefInfo.uin == AccountManager:getUin() and YouMeVoiceMgr:getNationalUserRole() == 1 then
      memberrole = 1
    end
    local isShowSpeakerBtn = false
    if YouMeVoiceMgr:isJoinRoom() and GetChannelConfig():YouMeVocieEnable() then
      isShowSpeakerBtn = true
    end
    if isShowSpeakerBtn and isOpenMic then
      if IsNationalVoice() or briefInfo.uin ~= AccountManager:getUin() then
        forbidBtn:Show()
        forbidBtn:Enable()
        if briefInfo.uin == AccountManager:getUin() then
          forbidBtn:Disable()
        end
        if IsNationalVoice() and memberrole == 2 then
          getglobal(forbidBtn:GetName() .. "Icon"):Hide()
        end
      else
        forbidBtn:Hide()
      end
    else
      forbidBtn:Hide()
    end
    if RoomInteractiveData.otherVoiceSwitch[briefInfo.uin] == "icon_voice_close" then
      forbidBtn:Hide()
    end
    forbidBtnIcon:SetTexUV(RoomInteractiveData.otherVoiceSwitch[briefInfo.uin] or "icon_voice")
    local isPermit = false
    local account = PermitsCallModuleScript("getCSAuthority", AccountManager:getUin())
    if account.Type < CS_AUTHORITY_NORMAL_MEMBER then
      isPermit = true
    end
    if isPermit and IsShownPermitPoint(briefInfo, forbidBtn) then
      permitPoint:Show()
    else
      permitPoint:Hide()
    end
    if briefInfo.uin == AccountManager:getUin() then
      bkgSelf:Show()
      bkgMask:SetTextureHuiresXml("ui/mobile/texture2/room.xml")
      bkgMask:SetTexUV("img_borad_map_ray_self.png")
    else
      bkgSelf:Hide()
      bkgMask:SetTextureHuiresXml("ui/mobile/texture2/room.xml")
      bkgMask:SetTexUV("img_borad_map_ray.png")
    end
    return cell
  end
end

function RoomUIFramePlayerInfo_numberOfCellsInTableView(tableView)
  print("RoomUIFramePlayerInfo_numberOfCellsInTableView", #RoomInteractiveData.m_BriefInfos)
  return #RoomInteractiveData.m_BriefInfos
end

function RoomUIFramePlayerInfo_tableCellSizeForIndex(tableView, index)
  local item = RoomInteractiveData.m_BriefInfos[index + 1]
  print("RoomUIFramePlayerInfo_tableCellSizeForIndex", index, item.type_)
  local lastItem = RoomInteractiveData.m_BriefInfos[index]
  local height = lastItem and lastItem.height or 69
  height = height or 69
  if item.type_ == "teamMark" then
    return 0, 6, 546, height
  elseif item.type_ == "empty" then
    return 546, 6, 4, height
  else
    local left = index % 2 == 0 and 0 or 278
    return left, 15, 272, height
  end
end

function RoomUIFramePlayerInfo_tableCellWillRecycle(tableView, cell)
  print("RoomUIFramePlayerInfo_tableCellWillRecycle")
  if cell then
    cell:Hide()
  end
end

local inGamePlayersUin = {}
local inGamePlayersNum = -1
local inGamePlayersTeamNum = -1

function RoomUIFramePlayerInfo_OnUpdate()
  if not ClientCurGame:isInGame() then
    return
  end
  local isPermit = false
  local account = PermitsCallModuleScript("getCSAuthority", AccountManager:getUin())
  if account.Type < CS_AUTHORITY_NORMAL_MEMBER then
    isPermit = true
  end
  local tmpVoicingMap = {}
  local tmpOtherVoiceSwitch = {}
  local hasSelect = false
  RoomInteractiveData.m_BriefInfos = {}
  local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  local myTeamId = myBriefInfo.teamid
  myBriefInfo.orderType = RoomUIFramePlayerInfo_getOrderValue(myBriefInfo, myTeamId)
  table.insert(RoomInteractiveData.m_BriefInfos, myBriefInfo)
  if RoomInteractiveData.curOptionFuncBriefInfo.uin == myBriefInfo.uin then
    hasSelect = true
  end
  local num = ClientCurGame:getNumPlayerBriefInfo()
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    briefInfo.orderType = RoomUIFramePlayerInfo_getOrderValue(briefInfo, myTeamId)
    table.insert(RoomInteractiveData.m_BriefInfos, briefInfo)
    if RoomInteractiveData.otherVoiceSwitch[briefInfo.uin] ~= nil then
      tmpOtherVoiceSwitch[briefInfo.uin] = RoomInteractiveData.otherVoiceSwitch[briefInfo.uin]
    end
    if RoomInteractiveData.curOptionFuncBriefInfo.uin == briefInfo.uin then
      hasSelect = true
    end
    if briefInfo.YMmemberid and RoomInteractiveData.voicingMap[briefInfo.YMmemberid] then
      tmpVoicingMap[briefInfo.YMmemberid] = RoomInteractiveData.voicingMap[briefInfo.YMmemberid]
      if tmpVoicingMap[briefInfo.YMmemberid] > 0 then
        tmpOtherVoiceSwitch[briefInfo.uin] = "icon_voicing"
      end
    end
  end
  num = num + 1
  RoomInteractiveData.otherVoiceSwitch = tmpOtherVoiceSwitch
  RoomInteractiveData.voicingMap = tmpVoicingMap
  if not hasSelect then
    RoomInteractiveData.curOptionFuncBriefInfo = {}
  end
  table.sort(RoomInteractiveData.m_BriefInfos, function(a, b)
    return a.orderType < b.orderType
  end)
  local teamNum = ClientCurGame:getNumTeam()
  if 0 < teamNum then
    local i = 1
    local curTeamId = 0
    while i <= #RoomInteractiveData.m_BriefInfos do
      local briefInfo = RoomInteractiveData.m_BriefInfos[i]
      print("~~~briefInfo.teamid", i, briefInfo.teamid, briefInfo)
      if briefInfo.teamid ~= curTeamId and briefInfo.teamid ~= 0 then
        curTeamId = briefInfo.teamid
        if i % 2 == 0 then
          local item = {type_ = "empty", height = 69}
          table.insert(RoomInteractiveData.m_BriefInfos, i, item)
          i = i + 1
        end
        local item = {
          type_ = "teamMark",
          teamid = curTeamId,
          height = 24
        }
        table.insert(RoomInteractiveData.m_BriefInfos, i, item)
        i = i + 1
        local item = {type_ = "empty", height = 24}
        table.insert(RoomInteractiveData.m_BriefInfos, i, item)
        i = i + 1
      end
      i = i + 1
    end
  else
    for i = 1, #RoomInteractiveData.m_BriefInfos do
      local briefInfo = RoomInteractiveData.m_BriefInfos[i]
      if briefInfo.teamid == 999 then
        if i % 2 == 0 then
          local item = {type_ = "empty", height = 69}
          table.insert(RoomInteractiveData.m_BriefInfos, i, item)
          i = i + 1
        end
        local item = {
          type_ = "teamMark",
          teamid = briefInfo.teamid,
          height = 24
        }
        table.insert(RoomInteractiveData.m_BriefInfos, i, item)
        local item = {type_ = "empty", height = 24}
        table.insert(RoomInteractiveData.m_BriefInfos, i + 1, item)
        break
      end
    end
  end
  local canJoinHalfway = true
  if CurWorld:isGameMakerRunMode() and ClientCurGame:getRuleOptionVal(38) == 0 and ClientCurGame:getGameStage() >= 3 then
    canJoinHalfway = false
  end
  if RoomInteractiveData.connect_mode == 2 then
    canJoinHalfway = false
  end
  local cloudArchiveCanInvite = true
  if CloudRoomEntranceCtrl._k_ then
    local ouin, roomid = getRoomUinAndRoomID(CloudRoomEntranceCtrl._k_)
    if ouin == AccountManager:getUin() then
      cloudArchiveCanInvite = true
    elseif CloudRoomEntranceCtrl.auth.awl ~= 1 then
      cloudArchiveCanInvite = false
    else
      cloudArchiveCanInvite = true
    end
  end
  if ClientCurGame and num < ClientCurGame:getMaxPlayerNum() and canJoinHalfway and cloudArchiveCanInvite and not IsInTeamupMode() then
    getglobal("RoomUIFramePlayerInviteFriendBtn"):Enable()
    getglobal("RoomUIFramePlayerInviteFriendBtnNormal"):SetGray(false)
  else
    getglobal("RoomUIFramePlayerInviteFriendBtn"):Disable()
    getglobal("RoomUIFramePlayerInviteFriendBtnNormal"):SetGray(true)
  end
  local listView = getglobal("RoomUIFramePlayerInfo")
  local listWidth = listView:GetRealWidth2()
  local listHeight = listView:GetRealHeight2()
  local row = math.ceil(#RoomInteractiveData.m_BriefInfos / 2)
  if IsIngamePlayerChange(num, teamNum) then
    if 5 <= teamNum then
      listView:initData(listWidth, listHeight + 180, row, 2, true)
    else
      listView:initData(listWidth, listHeight, row, 2, true)
    end
    CacheGamePlayersData(num, teamNum)
  end
  if getglobal("RoomUIFrameFuncOptionAdjustTeamFrame"):IsShown() then
    UpdateAdjustTeamFrame()
  end
  getglobal("RoomUIFramePlayerNum"):SetText(num)
end

function IsIngamePlayerChange(num, teamNum)
  if inGamePlayersNum == -1 or inGamePlayersNum ~= num then
    return true
  end
  if inGamePlayersTeamNum == -1 or inGamePlayersTeamNum ~= teamNum then
    return true
  end
  for _, briefInfo in pairs(RoomInteractiveData.m_BriefInfos) do
    if not inGamePlayersUin[tostring(briefInfo.uin)] then
      return true
    end
  end
  return false
end

function CacheGamePlayersData(num, teamNum)
  inGamePlayersUin = {}
  inGamePlayersNum = num
  inGamePlayersTeamNum = teamNum
  for _, briefInfo in pairs(RoomInteractiveData.m_BriefInfos) do
    if not inGamePlayersUin[tostring(briefInfo.uin)] then
      inGamePlayersUin[tostring(briefInfo.uin)] = 1
    end
  end
end

function RestCacheGamePlayersData()
  inGamePlayersUin = {}
  inGamePlayersNum = -1
  inGamePlayersTeamNum = -1
end

function SetHostIcon(parent, textureName)
  parent:SetTexUV(textureName)
  parent:Show()
end

function IsShownPermitPoint(briefInfo, forbidBtn)
  if not PermitsCallModuleScript("HasSetPlayerPermit", briefInfo.uin) then
    return false
  end
  if RentPermitsMgr:GetPermitValue(briefInfo.uin, CS_PERMIT_OPERATE_CLEAR) == 0 then
    return true
  end
  if RentPermitsMgr:GetPermitValue(briefInfo.uin, CS_PERMIT_MUTE) == 1 then
    return true
  end
  if IsMaskPlayersSpeaking(briefInfo.uin) then
    return true
  end
  local voiceState = false
  voiceState = YouMeVoiceMgr:isJoinRoom() and GetChannelConfig():YouMeVocieEnable() and briefInfo.YMmicswitch == 1
  if not voiceState or briefInfo.uin == AccountManager:getUin() or forbidBtn:IsShown() then
  else
    return true
  end
  if not (IsRoomOwner() and IsNationalVoice() and 0 <= briefInfo.YMmemberid) or briefInfo.uin == AccountManager:getUin() or briefInfo and (briefInfo.YMmemberrole == YOUME_USER_TALKER_FREE or briefInfo.YMmemberrole == YOUME_USER_HOST) then
  else
    return true
  end
  return false
end

function SetSpeakerBtnIcon(uin, textureName)
  RoomInteractiveData.otherVoiceSwitch[uin] = textureName
end

function SetSpeakerBtnUvA(uin, status)
  if WorldMgr then
    RoomInteractiveData.voicingMap[uin] = status
    local player = WorldMgr:getPlayerByUin(uin)
    local distance = YouMeVoiceMgr:getPlayerDistance(uin)
    if player then
      local maxDistance = YouMeVoiceMgr:getMaxListenDistance() or 18
      local body = player:getBody()
      if RoomInteractiveData:IsSocialHallRoom() then
        if distance <= maxDistance and not YouMeVoiceMgr:IsBlackList(uin) then
          body:setVoiceIconVisible(status == 1 and true or false)
        else
          body:setVoiceIconVisible(false)
        end
      else
        body:setVoiceIconVisible(status == 1 and true or false)
      end
    end
  end
end

function SetAllForbidSpeakerBtnStatus()
end

function RoomUIPlayerHeadBtn_OnClick()
  callGlobalFuncByName("Reporters", "RoomUIPlayerHeadBtn_OnClick_report", this:GetParentFrame():GetClientID())
  standReportEvent("1003", "ROOM_INFORMATION\t", "Profile", "click")
  RoomUIPlayerHeadHL(this:GetName(), true)
  local uin = this:GetParentFrame():GetClientID()
  ShowUserInfoCardInRoom(uin)
end

local RoomUIPlayerHeadUIName

function RoomUIPlayerHeadHL(UIName, show)
  if UIName and show then
    RoomUIPlayerHeadUIName = UIName
    getglobal(RoomUIPlayerHeadUIName .. "HightLight"):Show()
  end
  if not show and (UIName or RoomUIPlayerHeadUIName) then
    getglobal(UIName or RoomUIPlayerHeadUIName .. "HightLight"):Hide()
    RoomUIPlayerHeadUIName = nil
  end
end

function RoomUIPlayerForbidSpeakerBtn_OnClick()
  local uin = this:GetParentFrame():GetClientID()
  local briefInfo = ClientCurGame:findPlayerInfoByUin(uin)
  if briefInfo == nil then
    return
  end
  if IsShowSpeakIcon(briefInfo) then
    if YouMeVoiceMgr:setListenOtherVoice(briefInfo.YMmemberid, false) == YOUME_SUCCESS then
      function voiceManager.UIForbidOtherMemberCallback()
        SetSpeakerBtnIcon(uin, "icon_voice_close")
      end
    end
  elseif YouMeVoiceMgr:setListenOtherVoice(briefInfo.YMmemberid, true) == YOUME_SUCCESS then
    function voiceManager.UIForbidOtherMemberCallback()
      SetSpeakerBtnIcon(uin, "icon_voice")
    end
  end
end

function RoomUIFrameFuncOption_OnLoad()
  g_RoomUIFrameFuncOptionFactory = LayoutManagerFactory:newLinearLayoutManager("interactiveLayoutManagerFactory"):setOffsetX(0):setOffsetY(8):setMarginX(8):setMarginY(8):setVertical(true):setPoint("top"):setRelativeTo("RoomUIFrameFuncOptionBkg"):setRelativePoint("top"):addIrregularUI("RoomUIFrameFuncOptionMaskTeamVoice"):addIrregularUI("RoomUIFrameFuncOptionTeamVoiceSwitchBtn"):addIrregularUI("RoomUIFrameFuncOptionFriendAddBtn"):addIrregularUI("RoomUIFrameFuncOptionVoicePermitBtn"):addIrregularUI("RoomUIFrameFuncOptionVoiceSwitchBtn"):addIrregularUI("RoomUIFrameFuncOptionMaskSpeakingBtn"):addIrregularUI("RoomUIFrameFuncOptionMuteBtn"):addIrregularUI("RoomUIFrameFuncOptionPermitSwitchBtn"):addIrregularUI("RoomUIFrameFuncOptionAdjustTeamBtn"):addIrregularUI("RoomUIFrameFuncOptionLine1"):addIrregularUI("RoomUIFrameFuncOptionAddBlackBtn"):addIrregularUI("RoomUIFrameFuncOptionKickBtn"):addIrregularUI("RoomUIFrameFuncOptionReportBtn"):layoutAll():resetPlaneSize():recycle()
end

function IsNationalVoice()
  return YouMeVoiceMgr:isNationalVoice()
end

function GVoiceInfoChange()
  if getglobal("RoomUIFrameFuncOption"):IsShown() and RoomInteractiveData.curOptionFuncBriefInfo.uin then
    UpdateFuncOptionFrame(RoomInteractiveData.curOptionFuncBriefInfo)
  end
end

function IsShowSpeakIcon(briefInfo)
  if briefInfo.uin and RoomInteractiveData.otherVoiceSwitch[briefInfo.uin] == "icon_voice_close" then
    return false
  end
  local shown = false
  local isOpenMic = false
  if briefInfo.YMmicswitch == 1 or briefInfo.uin == AccountManager:getUin() and GetIWorldConfig():getGameData("micswitch") == 1 then
    isOpenMic = true
  end
  local isShowSpeakerBtn = false
  if YouMeVoiceMgr:isJoinRoom() and GetChannelConfig():YouMeVocieEnable() then
    isShowSpeakerBtn = true
  end
  if isShowSpeakerBtn and isOpenMic and (IsNationalVoice() or briefInfo.uin ~= AccountManager:getUin()) then
    shown = true
  end
  return shown
end

function UpdateFuncOptionFrame(briefInfo)
  local voiceState = false
  voiceState = YouMeVoiceMgr:isJoinRoom() and GetChannelConfig():YouMeVocieEnable() and briefInfo.YMmicswitch == 1
  if voiceState and briefInfo.uin ~= AccountManager:getUin() then
    getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnNormal"):SetGray(false)
    getglobal("RoomUIFrameFuncOptionVoiceSwitchBtn"):Enable()
    if IsShowSpeakIcon(briefInfo) then
      getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnNormal"):ChangeTextureTemplate("TemplateBkg24")
      getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnPushedBG"):ChangeTextureTemplate("TemplateBkg24")
      getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnName"):SetText(GetS(1176))
      getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnName"):SetTextColor(51, 55, 55)
      getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnIcon"):SetTexUV("icon_sound")
    else
      getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnNormal"):ChangeTextureTemplate("TemplateBkg23")
      getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnPushedBG"):ChangeTextureTemplate("TemplateBkg23")
      getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnName"):SetText(GetS(9723))
      getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnName"):SetTextColor(55, 54, 51)
      getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnIcon"):SetTexUV("icon_sound_close")
    end
  else
    getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnName"):SetText(GetS(1176))
    getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnName"):SetTextColor(55, 54, 50)
    getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnIcon"):SetTexUV("icon_sound")
    getglobal("RoomUIFrameFuncOptionVoiceSwitchBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionVoiceSwitchBtn"):Disable()
  end
  print("kekeke briefInfo.YMmemberid", briefInfo.YMmemberid)
  if IsRoomOwner() and IsNationalVoice() and briefInfo.YMmemberid >= 0 and briefInfo.uin ~= AccountManager:getUin() then
    getglobal("RoomUIFrameFuncOptionVoicePermitBtnNormal"):SetGray(false)
    getglobal("RoomUIFrameFuncOptionVoicePermitBtn"):Enable()
    if briefInfo and (briefInfo.YMmemberrole == YOUME_USER_TALKER_FREE or briefInfo.YMmemberrole == YOUME_USER_HOST) then
      getglobal("RoomUIFrameFuncOptionVoicePermitBtnNormal"):ChangeTextureTemplate("TemplateBkg24")
      getglobal("RoomUIFrameFuncOptionVoicePermitBtnPushedBG"):ChangeTextureTemplate("TemplateBkg24")
      getglobal("RoomUIFrameFuncOptionVoicePermitBtnName"):SetText(GetS(9721))
      getglobal("RoomUIFrameFuncOptionVoicePermitBtnName"):SetTextColor(51, 55, 55)
      getglobal("RoomUIFrameFuncOptionVoicePermitBtnIcon"):SetTexUV("icon_voice")
    else
      getglobal("RoomUIFrameFuncOptionVoicePermitBtnNormal"):ChangeTextureTemplate("TemplateBkg23")
      getglobal("RoomUIFrameFuncOptionVoicePermitBtnPushedBG"):ChangeTextureTemplate("TemplateBkg23")
      getglobal("RoomUIFrameFuncOptionVoicePermitBtnName"):SetText(GetS(9722))
      getglobal("RoomUIFrameFuncOptionVoicePermitBtnName"):SetTextColor(55, 54, 51)
      getglobal("RoomUIFrameFuncOptionVoicePermitBtnIcon"):SetTexUV("icon_voice_close")
    end
  else
    getglobal("RoomUIFrameFuncOptionVoicePermitBtnName"):SetText(GetS(9721))
    getglobal("RoomUIFrameFuncOptionVoicePermitBtnIcon"):SetTexUV("icon_voice")
    getglobal("RoomUIFrameFuncOptionVoicePermitBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionVoicePermitBtn"):Disable()
    getglobal("RoomUIFrameFuncOptionVoicePermitBtnName"):SetTextColor(55, 54, 50)
  end
  for i, v in ipairs(RentPermitCtrl.t_btnConfig) do
    local btn = getglobal("RoomUIFrameFuncOptionCSAuthorityBtn" .. i)
    btn:SetClientUserData(0, v.bit)
    local font = getglobal("RoomUIFrameFuncOptionCSAuthorityBtn" .. i .. "Font")
    font:SetText(GetS(v.name))
  end
  RoomUIFrameFuncOptionTeamVoiceChange(briefInfo)
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    NormalWorldOptionUpdate(briefInfo.uin)
  else
    CLoudServerOptionUpdata(briefInfo.uin)
  end
  if CanAddUinAsFriend(briefInfo.uin) and briefInfo.uin ~= AccountManager:getUin() then
    getglobal("RoomUIFrameFuncOptionFriendAddBtnNormal"):SetGray(false)
    getglobal("RoomUIFrameFuncOptionFriendAddBtn"):Enable()
  else
    getglobal("RoomUIFrameFuncOptionFriendAddBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionFriendAddBtn"):Disable()
  end
end

function RoomUIFrameFuncOptionTeamVoiceChange(briefInfo)
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    getglobal("RoomUIFrameFuncOptionMaskTeamVoice"):Show()
    getglobal("RoomUIFrameFuncOptionTeamVoiceSwitchBtn"):Show()
    RoomUIFrameFuncOptionSetBtnEnable("RoomUIFrameFuncOptionVoiceSwitchBtn", false)
    RoomUIFrameFuncOptionSetBtnEnable("RoomUIFrameFuncOptionVoicePermitBtn", false)
    if briefInfo.uin == AccountManager:getUin() then
      RoomUIFrameFuncOptionSetBtnInfo("RoomUIFrameFuncOptionMaskTeamVoice", "icon_sound", "TemplateBkg24", GetS(111277), {
        r = 55,
        g = 54,
        b = 51
      })
      RoomUIFrameFuncOptionSetBtnInfo("RoomUIFrameFuncOptionTeamVoiceSwitchBtn", "icon_voice", "TemplateBkg24", GetS(111279), {
        r = 55,
        g = 54,
        b = 51
      })
      RoomUIFrameFuncOptionSetBtnEnable("RoomUIFrameFuncOptionMaskTeamVoice", false)
      RoomUIFrameFuncOptionSetBtnEnable("RoomUIFrameFuncOptionTeamVoiceSwitchBtn", false)
    else
      RoomUIFrameFuncOptionSetBtnEnable("RoomUIFrameFuncOptionMaskTeamVoice", true)
      if GetInst("TeamVocieManage"):GetTeamMaskVoicByUin(briefInfo.uin) then
        RoomUIFrameFuncOptionSetBtnInfo("RoomUIFrameFuncOptionMaskTeamVoice", "icon_sound", "TemplateBkg24", GetS(111277), {
          r = 55,
          g = 54,
          b = 51
        })
      else
        RoomUIFrameFuncOptionSetBtnInfo("RoomUIFrameFuncOptionMaskTeamVoice", "icon_sound_close", "TemplateBkg24", GetS(111278), {
          r = 55,
          g = 54,
          b = 51
        })
      end
      local haveVoiceSwitch = false
      if ROOM_SERVER_RENT ~= GetClientInfo():getRoomHostType() then
        if IsRoomOwner() then
          haveVoiceSwitch = true
        end
      else
        local myAuthority = PermitsCallModuleScript("getCSAuthority", AccountManager:getUin())
        if myAuthority.Type == CS_AUTHORITY_ROOM_OWNER then
          haveVoiceSwitch = true
        elseif ClientCurGame.getGameLeaderUin then
          local gameLeaderUin = ClientCurGame:getGameLeaderUin() or 0
          if 0 < gameLeaderUin and gameLeaderUin == AccountManager:getUin() then
            haveVoiceSwitch = true
          end
        end
      end
      if haveVoiceSwitch then
        RoomUIFrameFuncOptionSetBtnEnable("RoomUIFrameFuncOptionTeamVoiceSwitchBtn", true)
        if GetInst("TeamVocieManage"):GetTeamMiscByUin(briefInfo.uin) then
          RoomUIFrameFuncOptionSetBtnInfo("RoomUIFrameFuncOptionTeamVoiceSwitchBtn", "icon_voice", "TemplateBkg24", GetS(111279), {
            r = 55,
            g = 54,
            b = 51
          })
        else
          RoomUIFrameFuncOptionSetBtnInfo("RoomUIFrameFuncOptionTeamVoiceSwitchBtn", "icon_voice_close", "TemplateBkg24", GetS(111280), {
            r = 55,
            g = 54,
            b = 51
          })
        end
      else
        RoomUIFrameFuncOptionSetBtnInfo("RoomUIFrameFuncOptionTeamVoiceSwitchBtn", "icon_voice", "TemplateBkg24", GetS(111279), {
          r = 55,
          g = 54,
          b = 51
        })
        RoomUIFrameFuncOptionSetBtnEnable("RoomUIFrameFuncOptionTeamVoiceSwitchBtn", false)
      end
    end
  else
    RoomUIFrameFuncOptionSetBtnInfo("RoomUIFrameFuncOptionMaskTeamVoice", "icon_sound", "TemplateBkg24", GetS(111277), {
      r = 55,
      g = 54,
      b = 51
    })
    RoomUIFrameFuncOptionSetBtnInfo("RoomUIFrameFuncOptionTeamVoiceSwitchBtn", "icon_voice", "TemplateBkg24", GetS(111279), {
      r = 55,
      g = 54,
      b = 51
    })
    RoomUIFrameFuncOptionSetBtnEnable("RoomUIFrameFuncOptionMaskTeamVoice", false)
    RoomUIFrameFuncOptionSetBtnEnable("RoomUIFrameFuncOptionTeamVoiceSwitchBtn", false)
  end
end

function RoomUIFrameFuncOptionSetBtnInfo(name, icon, template, text, textcolor)
  getglobal(name .. "Normal"):ChangeTextureTemplate(template)
  getglobal(name .. "PushedBG"):ChangeTextureTemplate(template)
  getglobal(name .. "Icon"):SetTexUV(icon)
  getglobal(name .. "Name"):SetText(text)
  getglobal(name .. "Name"):SetTextColor(textcolor.r, textcolor.g, textcolor.b)
end

function RoomUIFrameFuncOptionSetBtnEnable(name, status)
  getglobal(name .. "Normal"):SetGray(not status)
  if status then
    getglobal(name):Enable()
  else
    getglobal(name):Disable()
  end
end

function RoomUIFrameFuncOption_OnHide()
  if RoomInteractiveData.curOptionFuncBriefInfo.uin and RoomInteractiveData.curPlayerUIName ~= "" then
    local oldUI = getglobal(RoomInteractiveData.curPlayerUIName)
    if oldUI and oldUI:GetClientUserData(0) == RoomInteractiveData.curOptionFuncBriefInfo.uin then
      getglobal(RoomInteractiveData.curPlayerUIName .. "HightLight"):Hide()
    end
  end
  RoomInteractiveData.curOptionFuncBriefInfo = {}
  getglobal("RoomUIFrameFuncOptionAdjustTeamFrame"):Hide()
  getglobal("RoomUIFrameFuncOptionCSAuthority"):Hide()
end

function RoomUIFrameFuncOption_OnClick()
  getglobal("RoomUIFrameFuncOption"):Hide()
  if RoomInteractiveData.curOptionFuncBriefInfo.uin then
    SearchPlayerByUin(RoomInteractiveData.curOptionFuncBriefInfo.uin)
  end
end

function RoomUIFrameFuncOptionVoiceSwitchBtn_OnClick()
  if RoomInteractiveData.curOptionFuncBriefInfo.uin then
    local uin = RoomInteractiveData.curOptionFuncBriefInfo.uin
    if IsShowSpeakIcon(RoomInteractiveData.curOptionFuncBriefInfo) then
      if YouMeVoiceMgr:setListenOtherVoice(RoomInteractiveData.curOptionFuncBriefInfo.YMmemberid, false) == YOUME_SUCCESS then
        function voiceManager.UIForbidOtherMemberCallback()
          SetSpeakerBtnIcon(uin, "icon_voice_close")
          
          UpdateFuncOptionFrame(RoomInteractiveData.curOptionFuncBriefInfo)
        end
      end
    elseif YouMeVoiceMgr:setListenOtherVoice(RoomInteractiveData.curOptionFuncBriefInfo.YMmemberid, true) == YOUME_SUCCESS then
      function voiceManager.UIForbidOtherMemberCallback()
        SetSpeakerBtnIcon(uin, "icon_voice")
        
        UpdateFuncOptionFrame(RoomInteractiveData.curOptionFuncBriefInfo)
      end
    end
  end
end

function RoomUIFrameFuncOptionTeamVoiceSwitchBtn_OnClick()
  if RoomInteractiveData.curOptionFuncBriefInfo.uin then
    GetInst("TeamVocieManage"):CloseOrOPenOtherMiscByUin(RoomInteractiveData.curOptionFuncBriefInfo.uin)
  end
end

function RoomUIFrameFuncOptionMaskTeamVoice_OnClick()
  if RoomInteractiveData.curOptionFuncBriefInfo.uin then
    GetInst("TeamVocieManage"):MaskVoiceByUin(RoomInteractiveData.curOptionFuncBriefInfo.uin)
  end
end

function RoomUIFrameFuncOptionFriendAddBtn_OnClick()
  callGlobalFuncByName("Reporters", "RoomUIFrameFuncOptionFriendAddBtn_OnClick_report", RoomInteractiveData.curOptionFuncBriefInfo.uin)
  if RoomInteractiveData.curOptionFuncBriefInfo.uin then
    addFriendLogic(RoomInteractiveData.curOptionFuncBriefInfo.uin, function()
      standReportEvent("1003", "ROOM_INFORMATION", "AddFriend", "friend_add", {
        object_uin = RoomInteractiveData.curOptionFuncBriefInfo.uin,
        cid = G_GetFromMapid(),
        game_session_id = get_game_session_id() or "nil",
        standby1 = 1
      })
    end)
  end
end

function RoomUIFrameFuncOptionVoicePermitBtn_OnClick()
  if RoomInteractiveData.curOptionFuncBriefInfo.uin then
    threadpool:work(function()
      ShowLoadLoopFrame3(true, "file:interactive -- func:RoomUIFrameFuncOptionVoicePermitBtn_OnClick")
      local voiceRole = 1
      voiceRole = RoomInteractiveData.curOptionFuncBriefInfo.YMmemberrole
      if voiceRole == YOUME_USER_TALKER_FREE or voiceRole == YOUME_USER_HOST then
        voiceRole = YOUME_USER_LISTENER
      elseif voiceRole == YOUME_USER_LISTENER then
        voiceRole = YOUME_USER_HOST
      end
      YouMeVoiceMgr:sendToClientChangeRole(RoomInteractiveData.curOptionFuncBriefInfo.uin, voiceRole)
      RoomInteractiveData.waitChangeRoleResult = true
      local index = 0
      for i = 1, 6 do
        if not RoomInteractiveData.waitChangeRoleResult then
          break
        end
        index = index + 1
        threadpool:wait(0.5)
      end
      ShowLoadLoopFrame3(false)
      if index == 6 then
        RoomInteractiveData.waitChangeRoleResult = false
        ShowGameTips(GetS(3752), 3)
      end
    end)
  end
end

function RoomUIFrameFuncOptionPermitSwitchBtn_OnClick()
  local CSAuthority = getglobal("RoomUIFrameFuncOptionCSAuthority")
  getglobal("RoomUIFrameFuncOptionAdjustTeamFrame"):Hide()
  if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    local uin = this:GetClientUserData(0)
    if CSAuthority:IsShown() then
      CSAuthority:Hide()
    else
      CSAuthority:Show()
      UpdateCSAuthority(uin)
    end
  elseif RoomInteractiveData.curOptionFuncBriefInfo.uin then
    local uin = RoomInteractiveData.curOptionFuncBriefInfo.uin
    if IsRoomOwner() or uin == AccountManager:getUin() then
      if CSAuthority:IsShown() then
        CSAuthority:Hide()
      else
        CSAuthority:Show()
        UpdateNormalRoomAuthority(uin)
      end
    else
      CSAuthority:Hide()
    end
  else
    CSAuthority:Hide()
  end
end

local function getPlayerWorldPermit(uin, bit)
  if CurWorld and CurWorld.isGameMakerRunMode and CurWorld:isGameMakerRunMode() and uin and 0 < uin and ClientCurGame then
    player = ClientCurGame:getPlayerByUin(uin)
    if player and WorldMgr and WorldMgr.getPlayerPermit then
      local teamId = player:getTeam()
      return WorldMgr:getPlayerPermit(bit, teamId)
    end
  end
  return true
end

function UpdateNormalRoomAuthority(uin)
  local tiptext = getglobal("RoomUIFrameFuncOptionCSAuthorityTipsText")
  tiptext:SetText(GetS(9657), 224, 220, 202)
  tiptext:SetLinkTextColor(224, 220, 202)
  for i, v in ipairs(RentPermitCtrl.t_btnConfig) do
    local btnname = "RoomUIFrameFuncOptionCSAuthorityBtn" .. i
    if not IsRoomOwner() then
      getglobal(btnname .. "Normal"):SetGray(true)
      getglobal(btnname):Disable()
    elseif getPlayerWorldPermit(uin, v.mapPermitId) then
      getglobal(btnname):Enable(true)
    else
      getglobal(btnname):Disable(true)
    end
    local tick = getglobal(btnname .. "Tick")
    if PermitsCallModuleScript("getPlayerPermits", uin, v.bit) == 1 and getPlayerWorldPermit(uin, v.mapPermitId) then
      tick:Show()
    else
      tick:Hide()
    end
  end
end

function RoomUIFrameFuncOptionAdjustTeamBtn_OnClick()
  UpdateAdjustTeamFrame()
  getglobal("RoomUIFrameFuncOptionAdjustTeamFrame"):Show()
  getglobal("RoomUIFrameFuncOptionCSAuthority"):Hide()
end

function RoomUIFrameFuncOptionKickBtn_OnClick()
  if (IsRoomOwner() or RentPermitCtrl:IsRentRoom()) and RoomInteractiveData.curOptionFuncBriefInfo.uin then
    local str = GetS(446, RoomInteractiveData.curOptionFuncBriefInfo.nickname)
    local todayKickCount = GetTodayKickPlayerCount()
    if GetKickPlayerCountWarnCount and todayKickCount >= GetKickPlayerCountWarnCount() then
      str = str .. "#r#r" .. GetS(26013, GetKickPlayerCountWarnCount())
    end
    MessageBox(5, str)
    getglobal("MessageBoxFrame"):SetClientUserData(0, RoomInteractiveData.curOptionFuncBriefInfo.uin)
    if RentPermitCtrl:IsRentRoom() then
      local myAuthority = PermitsCallModuleScript("getCSAuthority", AccountManager:getUin())
      getglobal("MessageBoxFrame"):SetClientUserData(1, myAuthority.Type)
    else
      getglobal("MessageBoxFrame"):SetClientUserData(1, 0)
    end
    getglobal("MessageBoxFrame"):SetClientString("\230\136\191\233\151\180\232\184\162\228\186\186")
    local extra = {
      cid = tostring(G_GetFromMapid())
    }
    standReportEvent("1003", "KICK_OUT_WARNNING", "-", "view", extra)
    standReportEvent("1003", "KICK_OUT_WARNNING", "ConfirmButton", "view", extra)
    standReportEvent("1003", "KICK_OUT_WARNNING", "CancleButton", "view", extra)
  else
    ShowGameTips(GetS(448), 3)
  end
end

ReportChatCon = {
  LocalUinList = {},
  AddUinIntoBlacklist = function(self, uin)
    self.LocalUinList[uin] = true
  end,
  ResetUinBlacklist = function(self)
    self.LocalUinList = nil
    self.LocalUinList = {}
  end,
  CheckUinBlacklist = function(self, uin)
    if self.LocalUinList[uin] then
      return true
    end
    return false
  end
}

function RoomUIFrameFuncOptionReport_OnClick()
  if RoomInteractiveData.curOptionFuncBriefInfo.uin == nil then
    return
  end
  local uin = RoomInteractiveData.curOptionFuncBriefInfo.uin
  local nickname = RoomInteractiveData.curOptionFuncBriefInfo.nickname
  ReportChatCon:AddUinIntoBlacklist(uin)
  local index = 0
  local content = ""
  for k, v in pairs(RoomInteractiveData.chatMsg) do
    index = index + 1
    if v.uin and v.uin == uin then
      content = content .. " " .. v.content
    end
    if 20 <= index then
      break
    end
  end
  InformControl:AddInformInfo(103, uin, nickname, 0, GetS(10517) .. "#c1ec832" .. nickname .. "(" .. uin .. ")", 1, ns_http.func.url_encode(content)):Enqueue()
end

function SelectMinutes_OnClick()
  local btnMute = getglobal("MuteInfinitely")
  if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    btnMute:Hide()
  else
    btnMute:Show()
  end
end

function CalcAllTeamPlayerNum()
  for i = 1, RoomInteractiveData.maxTeamNum do
    RoomInteractiveData.teamData[i].num = 0
  end
  RoomInteractiveData.teamData[999].num = 0
  local num = ClientCurGame:getNumPlayerBriefInfo()
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if briefInfo and 0 < briefInfo.teamid then
      RoomInteractiveData.teamData[briefInfo.teamid].num = RoomInteractiveData.teamData[briefInfo.teamid].num + 1
    end
  end
  local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  if myBriefInfo ~= nil and 0 < myBriefInfo.teamid then
    RoomInteractiveData.teamData[myBriefInfo.teamid].num = RoomInteractiveData.teamData[myBriefInfo.teamid].num + 1
  end
end

function UpdateAdjustTeamFrame()
  CalcAllTeamPlayerNum()
  local teamNum = ClientCurGame:getNumTeam()
  local maxTeamPlayerNum = math.ceil(ClientCurGame:getMaxPlayerNum() / teamNum)
  for i = 1, RoomInteractiveData.maxTeamNum do
    local teamUI = getglobal("AdjustTeamBtn" .. i)
    if i <= teamNum then
      teamUI:Show()
      if RoomInteractiveData.curOptionFuncBriefInfo.uin and RoomInteractiveData.curOptionFuncBriefInfo.teamid == i then
        getglobal("AdjustTeamBtn" .. i .. "Bkg"):SetColor(50, 220, 100, 180)
      else
        getglobal("AdjustTeamBtn" .. i .. "Bkg"):SetColor(255, 255, 255, 255)
      end
      local color = "#c46d441"
      local t_data = RoomInteractiveData.teamData[i]
      if t_data then
        if maxTeamPlayerNum <= t_data.num then
          color = "#cff523b"
        end
        local text = GetS(t_data.nameSID) .. color .. "  (" .. t_data.num .. ")#n"
        getglobal("AdjustTeamBtn" .. i .. "Name"):SetText(text)
      end
    else
      teamUI:Hide()
    end
  end
  Log("UpdateAdjustTeamFrame")
  if teamNum == 0 then
    local briefnum = ClientCurGame:getNumPlayerBriefInfo() + 1
    if ClientCurGame and ClientCurGame:getHaveJudge() then
      briefnum = briefnum - 1
    end
    local t_data = RoomInteractiveData.teamData[998]
    local teamUI = getglobal("AdjustTeamBtn998")
    teamUI:Show()
    getglobal("AdjustTeamBtn998Bkg"):SetColor(255, 255, 255, 255)
    local color = "#c46d441"
    local text = GetS(t_data.nameSID) .. color .. "  (" .. briefnum .. ")#n"
    getglobal("AdjustTeamBtn998Name"):SetText(text)
    teamUI:SetPoint("top", "RoomUIFrameFuncOptionAdjustTeamFrame", "top", 0, 14 + teamNum * 54)
    teamNum = 1
  else
    local teamUI = getglobal("AdjustTeamBtn998")
    teamUI:Hide()
  end
  local t_data = RoomInteractiveData.teamData[999]
  local teamUI = getglobal("AdjustTeamBtn999")
  teamUI:Show()
  local color = "#c46d441"
  local judge_num = t_data.num or 0
  if ClientCurGame and ClientCurGame:getHaveJudge() then
    getglobal("AdjustTeamBtn999Bkg"):SetColor(50, 220, 100, 180)
    judge_num = 1
    color = "#cff523b"
  else
    getglobal("AdjustTeamBtn999Bkg"):SetColor(255, 255, 255, 255)
  end
  local text = GetS(t_data.nameSID) .. color .. "  (" .. judge_num .. ")#n"
  getglobal("AdjustTeamBtn999Name"):SetText(text)
  teamUI:SetPoint("top", "RoomUIFrameFuncOptionAdjustTeamFrame", "top", 0, 14 + teamNum * 54)
end

function AdjustTeamBtn_OnClick()
  local teamId = this:GetClientID()
  if 0 < teamId and RoomInteractiveData.curOptionFuncBriefInfo.uin and ClientCurGame:getGameStage() == 1 then
    if teamId == 998 then
      teamId = 0
    end
    local setmgr = WorldMgr and WorldMgr:getBaseSettingManager()
    if setmgr and not setmgr:canAddTeam(teamId) then
      ShowGameTips(GetS(34246))
      return
    end
    local oldteam
    if WorldMgr and WorldMgr.getPlayerByUin then
      local player = WorldMgr:getPlayerByUin(RoomInteractiveData.curOptionFuncBriefInfo.uin)
      if player then
        oldteam = player:getTeam()
      end
    end
    if RentPermitCtrl:RentChangePlayerTeam(RoomInteractiveData.curOptionFuncBriefInfo.uin, teamId) then
      return
    end
    if not ClientCurGame or ClientCurGame:changePlayerTeam(RoomInteractiveData.curOptionFuncBriefInfo.uin, teamId) then
    end
    if teamId <= 6 and CurMainPlayer and AccountManager and RoomInteractiveData.curOptionFuncBriefInfo.uin == AccountManager:getUin() then
      CurMainPlayer:setFlying(false)
      if 6 < oldteam then
        local PlayMainFrameFlyDown = getglobal("PlayMainFrameFlyDown")
        local PlayMainFrameFlyUp = getglobal("PlayMainFrameFlyUp")
        local PlayMainFrameFly = getglobal("PlayMainFrameFly")
        if PlayMainFrameFlyDown:IsShown() then
          PlayMainFrameFlyDown:Hide()
        end
        if PlayMainFrameFlyUp:IsShown() then
          PlayMainFrameFlyUp:Hide()
        end
        if PlayMainFrameFly:IsShown() then
          PlayMainFrameFly:Hide()
        end
      end
    end
  end
end

function RoomUIFrameSet_OnShow()
  if RentPermitCtrl:IsRentRoom() then
    return
  end
  local disableItemSwitch = getglobal("RoomDisableItemSwitch")
  local RandSpawnModeSwitch = getglobal("RandSpawnModeSwitch")
  local RoomBlacklistView = getglobal("RoomBlacklistView")
  local randSpawnFrame = getglobal("RoomUIFrameSetOptionRandSpawn")
  local disableItmeFrame = getglobal("RoomUIFrameSetOptionDisableItem")
  local roomVoiceFrame = getglobal("RoomUIFrameSetOptionRoomVoice")
  local createMode = false
  if ClientCurGame and ClientCurGame:isInGame() and CurWorld:isGodMode() then
    createMode = true
  end
  if IsRoomOwner() then
    disableItemSwitch:Show()
    RandSpawnModeSwitch:Show()
    RoomBlacklistView:Show()
    UpdateOwnerDisableItemInfo()
    UpdateOwnerRandSpawnModeInfo()
  else
    disableItemSwitch:Hide()
    RandSpawnModeSwitch:Hide()
    RoomBlacklistView:Hide()
    UpdateOwnerRandSpawnModeInfo()
    UpdateMemberSetInfo()
  end
  UpdateOwnerPermissionModeInfo()
  if YouMeVoiceMgr:isInit() and GetChannelConfig():YouMeVocieEnable() then
    roomVoiceFrame:Show()
  else
    roomVoiceFrame:Hide()
  end
  if CurWorld:ignoreSave() then
    randSpawnFrame:Hide()
    disableItmeFrame:Hide()
  else
    randSpawnFrame:Show()
    disableItmeFrame:Show()
  end
  if createMode then
    print("kekeke randSpawnFrame Hide")
    disableItmeFrame:Show()
    randSpawnFrame:Hide()
  elseif not CurWorld:ignoreSave() then
    print("kekeke randSpawnFrame Show")
    randSpawnFrame:Show()
  end
  UpdateRoomSetVoiceInfo()
  SpamPreventionPresenter:requestSpamPreventionSettings()
  RoomUIPlayer_OnClick()
  RentPermitCtrl:MusicSettingShow()
end

function UpdateOwnerPermissionModeInfo()
  local permitType = PermitsCallModuleScript("getPlayerRoomCommonPermitsType")
  if ROOM_GAME_COMMON_SET_FREE == permitType then
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionRoomPermitsTitle", 9714)
  elseif ROOM_GAME_COMMON_SET_GUEST == permitType then
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionRoomPermitsTitle", 9715)
  elseif ROOM_GAME_COMMON_SET_WHOLE == permitType then
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionRoomPermitsTitle", 9660)
  end
end

function UpdateDisableItemSwitchState(state)
  if RentPermitCtrl:SetDisableItemSwitchState(state) then
    return
  end
  if state == 0 then
    PermitsCallModuleScript("setPlayerGamePermits", 0, 2, CS_PERMIT_DANGER, false)
  else
    PermitsCallModuleScript("setPlayerGamePermits", 0, 2, CS_PERMIT_DANGER, true)
  end
  UpdateOwnerDisableItemInfo()
  local isban = PermitsCallModuleScript("getPlayerPermits", 0, CS_PERMIT_DANGER) == 1 and true or false
  SetAllDisableItemPermits(isban)
  PermitsCallModuleScript("sendPermitMsg", 0)
  ShortCutFrame_UpdateAllGrids()
  if CurWorld:ignoreSave() then
    ShowGameTips(GetS(4969))
  end
end

function SetAllDisableItemPermits(state)
  for i = 1, #g_DangerItemsForBan do
    PermitsCallModuleScript("banItem", g_DangerItemsForBan[i], state)
  end
end

function UpdateOwnerDisableItemInfo()
  local state
  if PermitsCallModuleScript("getPlayerPermits", 0, CS_PERMIT_DANGER) == 0 then
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionDisableItemTitle", 873)
    state = 0
  else
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionDisableItemTitle", 874)
    state = 1
  end
  SetSwitchBtnState("RoomDisableItemSwitch", state)
end

function isguest(permit)
  return hasbit(permit, tobit(1))
end

function UpdateOwnerRandSpawnModeInfo()
  local state
  if not PermitsCallModuleScript("getRandSpawnMode") then
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionRandSpawnTitle", 6125)
    state = 0
  else
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionRandSpawnTitle", 6124)
    state = 1
  end
  SetSwitchBtnState("RandSpawnModeSwitch", state)
end

function UpdateOwnerRandSpawnModeState(state)
  if state == 0 then
    PermitsCallModuleScript("setRandSpawnMode", false)
  else
    PermitsCallModuleScript("setRandSpawnMode", true)
  end
  UpdateOwnerRandSpawnModeInfo()
  PermitsCallModuleScript("sendPermitMsg", 0)
  if CurWorld:ignoreSave() then
    ShowGameTips(GetS(4969))
  end
end

function UpdateRoomSetVoiceInfo()
  Log("kekeke UpdateRoomSetVoiceInfo")
  local voiceSwitch = getglobal("RoomVoiceSwitch")
  local voiceSwitchBkg = getglobal("RoomVoiceSwitchBkg")
  local voiceSwitchPoint = getglobal("RoomVoiceSwitchPoint")
  local voiceName = getglobal("RoomUIFrameSetOptionRoomVoiceName")
  local roomBlacklistFrame = getglobal("RoomUIFrameSetOptionBlacklist")
  local micFrame = getglobal("RoomUIFrameSetOptionMic")
  local speakerFrame = getglobal("RoomUIFrameSetOptionSpeaker")
  local teamMicFrame = getglobal("RoomUIFrameSetOptionTeamMic")
  local teamSpeakerFrame = getglobal("RoomUIFrameSetOptionTeamSpeaker")
  local teamAllVoiceFrame = getglobal("RoomUIFrameSetOptionTeamAllVoice")
  local state
  local isJoinVoiceRoom = false
  local isTeamVoiceRoom = false
  if GetInst("TeamVocieManage"):isInTeamVocieRoom() then
    isTeamVoiceRoom = true
  end
  if not isTeamVoiceRoom and YouMeVoiceMgr and YouMeVoiceMgr:isJoinRoom() and GetChannelConfig():YouMeVocieEnable() then
    isJoinVoiceRoom = true
  end
  if isJoinVoiceRoom then
    voiceSwitch:Disable()
    voiceSwitchBkg:SetGray(true)
    voiceSwitchPoint:SetGray(true)
    micFrame:Show()
    speakerFrame:Show()
    SetSwitchBtnState("MicSwitch", GetIWorldConfig():getGameData("micswitch"))
    SetSwitchBtnState("SpeakerSwitch", GetIWorldConfig():getGameData("speakerswitch"))
    state = 1
    if IsNationalVoice() then
      voiceName:SetText(GetS(1208))
    else
      voiceName:SetText(GetS(1188))
    end
    teamMicFrame:Hide()
    teamSpeakerFrame:Hide()
    teamAllVoiceFrame:Hide()
  else
    voiceName:SetText(GetS(1209))
    voiceSwitch:Enable()
    voiceSwitchBkg:SetGray(false)
    voiceSwitchPoint:SetGray(false)
    micFrame:Hide()
    speakerFrame:Hide()
    state = 0
    if teamMicFrame then
      teamMicFrame:Hide()
      teamSpeakerFrame:Hide()
      teamAllVoiceFrame:Hide()
    end
  end
  SetSwitchBtnState("RoomVoiceSwitch", state)
  if isTeamVoiceRoom then
    if teamMicFrame then
      teamMicFrame:Show()
      teamSpeakerFrame:Show()
      SetSwitchBtnState("MicTeamSwitch", GetClientInfo():getGameData("micswitch"))
      SetSwitchBtnState("SpeakerTeamSwitch", GetClientInfo():getGameData("speakerswitch"))
      local haveVoiceSwitch = false
      if ROOM_SERVER_RENT ~= GetClientInfo():getRoomHostType() then
        if IsRoomOwner() then
          haveVoiceSwitch = true
        end
      else
        local myAuthority = PermitsCallModuleScript("getCSAuthority", AccountManager:getUin())
        if myAuthority.Type == CS_AUTHORITY_ROOM_OWNER then
          haveVoiceSwitch = true
        elseif ClientCurGame.getGameLeaderUin then
          local gameLeaderUin = ClientCurGame:getGameLeaderUin() or 0
          if 0 < gameLeaderUin and gameLeaderUin == AccountManager:getUin() then
            haveVoiceSwitch = true
          end
        end
      end
      if haveVoiceSwitch then
        teamAllVoiceFrame:Show()
        if not GetInst("TeamVocieManage"):GetVocieAllOpen() then
          SetSwitchBtnState("TeamAllVoiceSwitch", 1)
        else
          SetSwitchBtnState("TeamAllVoiceSwitch", 0)
        end
        GetInst("TeamVocieManage"):GetCurrentAllVoiceResh()
      else
        teamAllVoiceFrame:Hide()
      end
    end
    voiceSwitch:Disable()
    voiceSwitchBkg:SetGray(true)
    voiceSwitchPoint:SetGray(true)
    voiceName:SetText(GetS(1188))
    SetSwitchBtnState("RoomVoiceSwitch", 1)
  end
  local MicSwitchBkg = getglobal("MicSwitchBkg")
  local MicSwitchPoint = getglobal("MicSwitchPoint")
  if IsProtectMode() then
    Log("ProtectMode: MicSwitch, SetGray!!!")
    MicSwitchBkg:SetGray(true)
    MicSwitchPoint:SetGray(true)
    SetSwitchBtnState("MicSwitch", false)
  else
    MicSwitchBkg:SetGray(false)
    MicSwitchPoint:SetGray(false)
  end
end

function UpdateRoomVoiceState(state)
  print("kekeke UpdateRoomVoiceState", state)
  if state == 1 then
    GVoiceJoinRoomBtn_OnClick()
  end
end

function UpdateRoomMicState(state)
  Log("UpdateRoomMicState:")
  if IsProtectMode() then
    Log("UpdateRoomMicState: MicSwitch, OnClick!!!")
    SetSwitchBtnState("MicSwitch", false)
    ShowGameTips(GetS(20211), 3)
    return
  end
  GVoiceMicSwitch()
end

function UpdateRoomSpeakerState(state)
  GVoiceSpeakerSwitch()
end

local l_RoomChatBubbleStateCache = {preState = 0}

function UpdateRoomChatBubbleTitle()
  local msgId = 111602
  if RentPermitsMgr:GetPermitValue(AccountManager:getUin(), CS_PERMIT_ChatBubble) == 0 then
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionChatBubbleTitle", 37206)
    msgId = 111602
  else
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionChatBubbleTitle", 37207)
    msgId = 111603
  end
  if ClientCurGame and ClientCurGame:isInGame() and RoomInteractiveData.isShowTip and l_RoomChatBubbleStateCache.preState ~= msgId then
    GameEventQue:postChatEvent(1, nil, GetS(msgId))
  end
  l_RoomChatBubbleStateCache.preState = msgId
end

function UpdateMemberSetInfo()
  local SpamPreventionPresenter = _G.SpamPreventionPresenter
  local permitType = PermitsCallModuleScript("getPlayerRoomCommonPermitsType")
  if ROOM_GAME_COMMON_SET_FREE == permitType then
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionRoomPermitsTitle", 9714)
  elseif ROOM_GAME_COMMON_SET_GUEST == permitType then
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionRoomPermitsTitle", 9715)
  elseif ROOM_GAME_COMMON_SET_WHOLE == permitType then
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionRoomPermitsTitle", 9660)
  end
  if PermitsCallModuleScript("getPlayerPermits", 0, CS_PERMIT_DANGER) == 0 then
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionDisableItemTitle", 873)
  else
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionDisableItemTitle", 874)
  end
  if not PermitsCallModuleScript("getRandSpawnMode") then
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionRandSpawnTitle", 6125)
  else
    SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionRandSpawnTitle", 6124)
  end
  UpdateRoomChatBubbleTitle()
end

function GetIsHost(uin)
  local ishost = false
  if ClientCurGame and ClientCurGame.isHost and ClientCurGame:isHost(uin) then
    ishost = true
  end
  return ishost
end

function RoomUIFrameSetTips(sId, btnName)
  getglobal("RoomUIFrameSetTipsText"):SetText(GetS(sId))
  getglobal("RoomUIFrameSetTips"):SetPoint("topright", btnName, "topleft", -20, 0)
  getglobal("RoomUIFrameSetTips"):Show()
end

function RoomUIFrameSetTips_OnClick()
  getglobal("RoomUIFrameSetTips"):Hide()
end

local RoomQR_Generated = false

function RoomUIFrameQR_OnShow()
  if ClientCurGame == nil or ClientCurGame.getHostUin == nil then
    getglobal("RoomUIFrameQR"):Hide()
  end
  local curTime = AccountManager:getSvrTime()
  local bRoomOwner = IsRoomOwner()
  local isRoomOwner = bRoomOwner and 1 or 0
  local worldID = WorldMgr:getWorldId()
  local collaborationMode = IsArchiveMapCollaborationMode()
  local t = {
    Type = "joinroom",
    Time = curTime,
    RoomUin = ClientCurGame:getHostUin(),
    IsRoomOwner = isRoomOwner,
    PW = RoomInteractiveData.curRoomPW,
    CollaborationMode = collaborationMode,
    WorldID = worldID
  }
  local jsonStr = JSON:encode(t)
  if QRCode:EncodeStringToPngFile(jsonStr, "data/http/thumbs/roomqrcode.png_", 8, LuaColorRGBA(73, 70, 63, 255), LuaColorRGBA(0, 0, 0, 0)) then
    getglobal("RoomUIFrameQRQRCode"):SetTexture("data/http/thumbs/roomqrcode.png_", true)
  end
end

function RoomUIFrameCenter_OnLoad()
  RoomUIFrameCenter_AddGameEvent()
end

function RoomUIFrameCenter_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.UpdateChatMsg, function(content)
    NewEventBridgeOldEvent(GameEventType.UpdateChatMsg, content)
    arg1 = GameEventType.UpdateChatMsg
    threadpool:work(function()
      RoomUIFrameCenter_OnEvent()
    end)
  end)
end

function RoomUIFrameCenter_OnEvent()
  if arg1 == "GE_UPDATE_CHATMSG" then
    Log("RoomUIFrameCenter_OnEvent")
    if checkSafetyIMRoomRef and not checkSafetyIMRoomRef() then
      return
    end
    local ge = GameEventQue:getCurEvent()
    print("GE_UPDATE_CHATMSG", ge.body.chat, ge.body.chat.content)
    local chattype = ge.body.chat.chattype
    local speaker = ge.body.chat.speaker
    local content = ge.body.chat.content
    local uin = ge.body.chat.uin
    local language = ge.body.chat.language
    local extend = JSON:decode(ge.body.chat.chatextend)
    local t_tanslate = {}
    local doNotFilter = false
    if content ~= "" then
      local env = get_game_env()
      local index = string.find(content, "#")
      if index and 0 < index then
        local str = string.sub(content, 1, index - 1)
        local inviteFriends = RoomInteractiveData.alreadyInviteUins
        for k, v in pairs(inviteFriends) do
          local player = WorldMgr and WorldMgr:getPlayerByUin(k)
          if player and player:getNickname() == str and GetInst("ComeBackSysConfig"):IsNeedReportEvent(6) then
            GetInst("ComeBackSysConfig"):RequestEvent(6)
          end
        end
      end
      if string.find(content, "&") == 1 then
        content = string.gsub(content, "&", "")
        if tonumber(content) == 10 then
          local player = WorldMgr and WorldMgr:getPlayerByUin(uin) or CurMainPlayer
          if not player then
            local x, y, z = 0, 0, 0
            content = GetS(PhraseList[tonumber(content)], x .. "," .. z, y)
          else
            local mapName = ""
            if CurWorld then
              mapName = GetMapNameByMapId(CurWorld:getCurMapID())
            end
            local x, y, z = player:getPosition(0, 0, 0)
            x, y, z = CoordDivBlock(x, y, z)
            content = GetS(PhraseList[tonumber(content)], mapName, x .. "," .. z, y)
          end
        else
          content = GetS(PhraseList[tonumber(content)])
        end
        doNotFilter = true
      elseif string.find(content, "OnSnapshotForPCFinished_") == 1 then
        content = string.sub(content, string.len("OnSnapshotForPCFinished_") + 1, string.len(content))
        doNotFilter = true
      end
    end
    if content ~= "" and (chattype == 0 or chattype == 1) then
      if IsIgnoreReplace(content, {CheckMiniUrl = true}) then
        doNotFilter = true
      end
      local BotConversationsMgr = GetInst("BotConversationsMgr") and GetInst("BotConversationsMgr"):GetInst()
      if BotConversationsMgr and BotConversationsMgr:GetBotConversationsFilter() then
        BotConversationsMgr:SetBotConversationsFilter(false)
        doNotFilter = true
      end
      if not doNotFilter then
        content = DefMgr:filterString(content)
      end
      if chattype == 0 then
        content = string.gsub(content, "#r", "")
        if speaker == "" or uin == AccountManager:getUin() then
          local nickName = AccountManager:getNickName()
          local sp = AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. nickName .. getSpectatorIconStr(uin)
          RoomInteractiveData:AddRoomChat({
            type = "own_msg",
            content = content,
            speaker = sp,
            uin = uin,
            id = RoomInteractiveData.msgId,
            extend = extend
          })
        else
          if string.sub(content, 1, 6) == "@audio" then
            return
          end
          local msgType = "other_msg"
          if AccountManager:getNickName() == speaker or uin == AccountManager:getUin() then
            msgType = "own_msg"
          end
          local sp = speaker
          if uin ~= 0 then
            sp = AccountManager:getBlueVipIconStr(uin) .. sp .. getSpectatorIconStr(uin)
          end
          RoomInteractiveData:AddRoomChat({
            type = msgType,
            content = content,
            speaker = sp,
            uin = uin,
            id = RoomInteractiveData.msgId,
            extend = extend
          })
        end
        SetBubConnont(uin, content)
      else
        local text = content
        RoomInteractiveData:AddRoomChat({
          type = "sys_msg",
          content = text,
          id = RoomInteractiveData.msgId,
          extend = extend
        })
      end
    end
    local filterInfo = {src_uin = uin}
    ChatContentFrameEvent(t_tanslate, chattype, speaker, content, doNotFilter, filterInfo, extend)
    if uin == AccountManager:getUin() and if_can_show_chat_bubble() then
      RoomInteractiveData:sendFaceTriggerAction(content)
    end
  end
end

function RoomInteractiveData:sendFaceTriggerAction(content)
  if CurMainPlayer == nil or type(content) ~= "string" or #content <= 0 or 5 < #content then
    return
  end
  local str = content
  local faceToIdList = {
    ["#A101"] = 1,
    ["#A105"] = 3,
    ["#A111"] = 3,
    ["#A103"] = 4,
    ["#A112"] = 6,
    ["#A106"] = 7,
    ["#A116"] = 9,
    ["#A109"] = 10
  }
  if faceToIdList[str] then
    CurMainPlayer:playAct(tonumber(faceToIdList[str]))
  end
end

function SetBubConnont(uin, content)
  local mode = GetInst("MiniClubPlayerManager"):GetGameMode()
  if 2 == mode or 3 == mode then
    local palye = MusicClubGetPlayer(uin)
    if palye then
      palye:tickNewChat(content)
    end
  end
end

function RoomInteractiveData:AddRoomChat(chatMsg)
  Log("add room chat ")
  self.msgsChanged = true
  local curTime = AccountManager:getSvrTime()
  local hour = os.date("%H", curTime)
  local minute = os.date("%M", curTime)
  local aChatMsgss = self.chatMsg
  if curTime - self.lastMsgTime > 60 then
    local text = hour .. ":" .. minute
    self.msgId = self.msgId + 1
    table.insert(aChatMsgss, {
      type = "sys_msg",
      content = text,
      id = self.msgId
    })
  end
  self.lastMsgTime = curTime
  self.msgId = self.msgId + 1
  table.insert(aChatMsgss, chatMsg)
  for i = self.maxMsg + 1, #aChatMsgss do
    table.remove(aChatMsgss, 1)
  end
  SpamPreventionPresenter:requestFilterMaskedChatMsgs()
  SandboxLua.eventDispatcher:Emit(nil, "ON_MSG_RECIVE", MNSandbox.SandboxContext():SetData_String("data", JSON:encode({channle = "HALL", msg = chatMsg})))
end

function RoomChatBox_OnLoad()
  this:setUpdateTime(1)
end

function RoomChatBox_OnUpdate()
  RoomInteractiveData:UpdateRoomChat(true)
end

function RoomInteractiveData:filterMaskedChatMsgs(mSpeakingMasked)
  local aMaskedChatMsgs = self.m_aMaskedChatMsgs
  local chatMsgs = self.chatMsg
  local index = 0
  local oldLength = #aMaskedChatMsgs
  local length = #chatMsgs
  if length <= 0 then
    for i = 1, oldLength do
      aMaskedChatMsgs[i] = nil
    end
    return
  end
  for i = 1, length do
    local msg = chatMsgs[i]
    if msg.type == "sys_msg" then
      index = index + 1
      aMaskedChatMsgs[index] = msg
    elseif not mSpeakingMasked[msg.uin] then
      index = index + 1
      aMaskedChatMsgs[index] = msg
    end
  end
  for i = index + 1, oldLength do
    aMaskedChatMsgs[i] = nil
  end
end

function RoomCharMsgTemplateHead_OnClick()
  local uin = this:GetClientID()
  ShowUserInfoCardInRoom(uin)
end

function RoomChatMsgTemplatePermitsRefuseBtn_OnClick()
  local uin = this:GetParentFrame():GetClientID()
  print("kekeke RoomCharMsgTemplatePermitsRefuseBtn_OnClick:", uin)
  if 1 < uin then
    ClientCurGame:replyApplyPermits(uin, 0)
    local t_msgInfos = RoomInteractiveData.FindPermitsMsgInfosByUin(uin)
    for i = 1, #t_msgInfos do
      t_msgInfos[i].result = "refuse"
    end
    if 0 < #t_msgInfos then
      RoomInteractiveData:UpdateRoomChat()
    end
  end
end

function RoomChatMsgTemplatePermitsAgreeBtn_OnClick()
  local uin = this:GetParentFrame():GetClientID()
  if 1 < uin then
    PermitsCallModuleScript("setPlayerGamePermits", uin, 1)
    PermitsCallModuleScript("sendPermitMsg", uin)
    ClientCurGame:replyApplyPermits(uin, 1)
    local t_msgInfos = RoomInteractiveData.FindPermitsMsgInfosByUin(uin)
    for i = 1, #t_msgInfos do
      t_msgInfos[i].result = "agree"
    end
    if 0 < #t_msgInfos then
      RoomInteractiveData:UpdateRoomChat()
    end
  end
end

function RoomInteractiveData:UpdateRoomChat(isUpdate)
  if not getglobal("RoomUIFrame"):IsShown() then
    return
  end
  if isUpdate == true and self.msgsChanged == false then
    return
  end
  self.msgsChanged = false
  local height = 0
  local getglobal = getglobal
  local ReportChatCon = ReportChatCon
  local ClientCurGame = ClientCurGame
  local GetHeadIconIndex = GetHeadIconIndex
  for i = 1, self.maxMsg do
    local msgUI = getglobal("RoomChatBoxMsg" .. i)
    local aMaskedChatMsgs = self.m_aMaskedChatMsgs
    if i <= #aMaskedChatMsgs then
      msgUI:Show()
      local sysMsgUI = getglobal("RoomChatBoxMsg" .. i .. "SystemMsg")
      local normalMsgUI = getglobal("RoomChatBoxMsg" .. i .. "NormalMsg")
      local textUI = getglobal(sysMsgUI:GetName() .. "Text")
      msgUI:SetPoint("topright", "RoomChatBoxPlane", "topright", 0, height)
      local msg = aMaskedChatMsgs[i]
      if msg and msg.uin and ReportChatCon:CheckUinBlacklist(msg.uin) then
        return
      end
      if msg.type == "sys_msg" then
        sysMsgUI:Show()
        normalMsgUI:Hide()
        local textWidth = textUI:GetTextExtentWidth(msg.content)
        local textHeight = textUI:GetTextExtentHeight(msg.content)
        local fontSize = 20
        local maxLineWidth = 665
        local scale = textHeight / fontSize
        local sizeWidth = textWidth / scale
        local lineCount = math.ceil(sizeWidth / maxLineWidth)
        local sizeHeight = lineCount * fontSize
        local width = textWidth / UIFrameMgr:GetScreenScaleX() + 30
        local scaleHeight = sizeHeight / UIFrameMgr:GetScreenScaleY()
        width = 665 < width and 665 or width
        sysMsgUI:SetSize(width, scaleHeight)
        textUI:SetText(msg.content)
        textUI:SetSize(665, scaleHeight)
        msgUI:SetSize(665, scaleHeight)
        height = height + scaleHeight + 10
        local icon = getglobal("RoomChatBoxMsg" .. i .. "SystemMsgIcon")
        icon:SetTexture("")
        if msg.extend then
          local uin = msg.extend.killer
          if msg.extend.msgtype ~= "killmsg" then
            return
          end
          SetPlayerWeaponSkinIcon(uin, msg, icon, false)
        end
      else
        sysMsgUI:Hide()
        normalMsgUI:Show()
        local headUI = getglobal(normalMsgUI:GetName() .. "Head")
        local headIcon = getglobal(normalMsgUI:GetName() .. "HeadIcon")
        local headFrame = getglobal(normalMsgUI:GetName() .. "HeadFrame")
        local bkg = getglobal(normalMsgUI:GetName() .. "Bkg")
        local textBtn = getglobal(normalMsgUI:GetName() .. "TextBtn")
        local arrow = getglobal(normalMsgUI:GetName() .. "Arrow")
        local textUI = getglobal(normalMsgUI:GetName() .. "Text")
        local speakerUI = getglobal(normalMsgUI:GetName() .. "Speaker")
        local permitsUI = getglobal(normalMsgUI:GetName() .. "Permits")
        local SpectatorIcon = getglobal(normalMsgUI:GetName() .. "HeadSpectatorIcon")
        local areaFlagUI = getglobal(normalMsgUI:GetName() .. "CountryFlag")
        local areaFlagFrame = getglobal(normalMsgUI:GetName() .. "Country")
        local speaker = getglobal(normalMsgUI:GetName() .. "Speaker")
        local translateBkgUI = getglobal(normalMsgUI:GetName() .. "TranslateBkg")
        translateBkgUI:Hide()
        local translateTextUI = getglobal(normalMsgUI:GetName() .. "TranslateText")
        translateTextUI:Hide()
        if msg.uin then
          local briefInfo
          if msg.type == "own_msg" then
            briefInfo = ClientCurGame.getPlayerBriefInfo and ClientCurGame:getPlayerBriefInfo(-1)
          else
            briefInfo = ClientCurGame.getPlayerBriefInfo and ClientCurGame:findPlayerInfoByUin(msg.uin)
          end
          if briefInfo and briefInfo.inSpectator == 1 then
            if briefInfo.teamid ~= 999 then
              headIcon:SetGray(true)
              SpectatorIcon:SetTexUV("tlwrq_icon01")
            else
              headIcon:SetGray(false)
              SpectatorIcon:SetTexUV("tlwrq_icon02")
            end
            SpectatorIcon:Show()
          else
            headIcon:SetGray(false)
            SpectatorIcon:Hide()
          end
          if msg.uin == AccountManager:getUin() then
            areaFlagUI:Hide()
          else
            AreaFlagMgr:RefreshCountryFlag(msg.uin, areaFlagUI)
            local absWdith = speaker:GetTextExtentWidth(msg.speaker)
            local scale = UIFrameMgr:GetScreenScale()
            local width = absWdith / scale + 10
            print("speaker-absWidth=", width)
            areaFlagFrame:SetPoint("left", speaker:GetName(), "left", width, -2)
          end
        end
        local msgUIHeight = 0
        if msg.type == "permits_msg" then
          permitsUI:SetClientID(msg.uin)
          permitsUI:Show()
          textUI:Hide()
          headUI:SetPoint("topleft", normalMsgUI:GetName(), "topleft", 5, 5)
          bkg:SetPoint("topleft", normalMsgUI:GetName(), "topleft", 105, 30)
          bkg:SetSize(500, 60)
          arrow:SetPoint("topleft", bkg:GetName(), "topleft", -16, 6)
          arrow:setUvType(4)
          speakerUI:SetText(msg.speaker, 111, 111, 111)
          speakerUI:Show()
          msgUIHeight = 100
          if msg.uin then
            local briefInfo = ClientCurGame:findPlayerInfoByUin(msg.uin)
            if briefInfo then
              headIcon:SetTexture("ui/roleicons/" .. GetHeadIconIndex(briefInfo.model, briefInfo.skinid) .. ".png")
            end
          end
          local permitsIcon = getglobal(permitsUI:GetName() .. "Icon")
          local agreeBtn = getglobal(permitsUI:GetName() .. "AgreeBtn")
          local refuseBtn = getglobal(permitsUI:GetName() .. "RefuseBtn")
          local resultText = getglobal(permitsUI:GetName() .. "Result")
          if msg.result then
            agreeBtn:Hide()
            refuseBtn:Hide()
            resultText:Show()
            if msg.result == "agree" then
              resultText:SetText("#c309d12" .. GetS(1185) .. "#n")
              permitsIcon:SetTexUV("fjxx_icon07")
            elseif msg.result == "refuse" then
              resultText:SetText("#ce33141" .. GetS(1186) .. "#n")
              permitsIcon:SetTexUV("fjxx_icon08")
            end
          else
            agreeBtn:Show()
            refuseBtn:Show()
            resultText:Hide()
            permitsIcon:SetTexUV("fjxx_icon06")
          end
        else
          textUI:Show()
          permitsUI:Hide()
          if msg.type == "own_msg" then
            headUI:SetPoint("topright", normalMsgUI:GetName(), "topright", -5, -5)
            bkg:SetPoint("topright", normalMsgUI:GetName(), "topright", -105, 10)
            arrow:SetPoint("topright", bkg:GetName(), "topright", 16, 6)
            arrow:setUvType(0)
            speakerUI:Hide()
            msgUIHeight = 10
          elseif msg.type == "other_msg" then
            headUI:SetPoint("topleft", normalMsgUI:GetName(), "topleft", 5, 5)
            bkg:SetPoint("topleft", normalMsgUI:GetName(), "topleft", 105, 30)
            arrow:SetPoint("topleft", bkg:GetName(), "topleft", -16, 6)
            arrow:setUvType(4)
            speakerUI:SetText(msg.speaker, 111, 111, 111)
            speakerUI:Show()
            msgUIHeight = 30
          end
          headUI:SetClientID(msg.uin)
          if msg.uin == AccountManager:getUin() then
            HeadCtrl:CurrentHeadIcon(headIcon:GetName())
            HeadFrameCtrl:CurrentHeadFrame(headFrame:GetName())
          elseif msg.uin and ClientCurGame.findPlayerInfoByUin then
            local briefInfo = ClientCurGame:findPlayerInfoByUin(msg.uin)
            if briefInfo then
              local isHeadAvt = HeadCtrl:CheckHadAvatarByCustomJson(briefInfo.customjson)
              HeadCtrl:SetPlayerHeadByUin(headIcon:GetName(), briefInfo.uin, briefInfo.model, briefInfo.accountSkinID, isHeadAvt)
              HeadFrameCtrl:SetPlayerheadFrameName(headFrame:GetName(), briefInfo.frameid)
            end
          end
          local textWidth = textUI:GetTextExtentWidth(msg.content) + 5
          textWidth = 470 <= textWidth and 470 or textWidth
          textUI:resizeRect(textWidth, 400)
          local translateTotalHeight = 0
          if ClientCurGame.getHostUin and ClientCurGame:getHostUin() then
            if if_open_translate_room(ClientCurGame:getHostUin()) and (msg.type == "other_msg" or msg.type == "own_msg" and isAbroadEvn()) then
              if isAbroadEvn() then
                textUI:SetText(ReplaceFilterString(msg.content), 118, 90, 62)
                if msg.translatedText and msg.translatedText ~= "" and msg.IsTranslated then
                  translateTextUI:resizeRect(textWidth, 400)
                  translateBkgUI:Show()
                  translateTextUI:Show()
                  local translatedText = msg.translatedText
                  local translateTextWidth = translateTextUI:GetTextExtentWidth(translatedText) + 5
                  translateTextWidth = 470 <= translateTextWidth and 470 or translateTextWidth
                  translateTextUI:resizeRect(translateTextWidth, 400)
                  translateTextUI:SetText(translatedText, 118, 90, 62)
                  local translateTextHeight = translateTextUI:GetTotalHeight()
                  translateTextHeight = translateTextHeight == 0 and 31 or translateTextHeight
                  translateTextHeight = translateTextHeight / UIFrameMgr:GetScreenScaleY()
                  translateTextUI:resizeRichHeight(translateTextHeight + 1)
                  local translateBkgWidth = translateTextWidth / UIFrameMgr:GetScreenScaleX() + 20
                  local translateBkgHeight = translateTextHeight + 16
                  translateBkgUI:SetSize(translateBkgWidth, translateBkgHeight)
                  translateTotalHeight = translateBkgHeight + 20
                end
              elseif msg.translatedText and msg.translatedText ~= "" and msg.IsTranslated then
                textWidth = textUI:GetTextExtentWidth(msg.translatedText) + 5
                textWidth = 470 <= textWidth and 470 or textWidth
                textUI:resizeRect(textWidth, 400)
                textUI:SetText(ReplaceFilterString(msg.translatedText), 118, 90, 62)
              else
                textUI:SetText(ReplaceFilterString(msg.content), 118, 90, 62)
              end
            else
              textUI:SetText(ReplaceFilterString(msg.content), 76, 76, 76)
            end
          else
            textUI:SetText(ReplaceFilterString(msg.content), 76, 76, 76)
          end
          local textHeight = textUI:GetTotalHeight() / UIFrameMgr:GetScreenScaleY()
          if textHeight == 0 then
            textHeight = 31
          end
          textUI:resizeRichHeight(textHeight + 1)
          local bkgWidth = textWidth / UIFrameMgr:GetScreenScaleX() + 20
          local bkgHeight = textHeight + 16
          bkg:SetSize(bkgWidth, bkgHeight)
          textBtn:SetSize(bkgWidth, bkgHeight)
          msgUIHeight = msgUIHeight + bkgHeight
          msgUIHeight = (msgUIHeight <= 91 and 91 or msgUIHeight) + translateTotalHeight
        end
        msgUI:SetSize(665, msgUIHeight)
        height = height + msgUIHeight + 5
      end
    else
      msgUI:Hide()
    end
  end
  getglobal("RoomChatBoxPlane"):SetSize(665, math.max(getglobal("RoomChatBox"):GetHeight(), height))
  getglobal("RoomChatBox"):setCurOffsetY(UIFrameMgr:GetScreenScaleY() * math.min(0, getglobal("RoomChatBox"):GetHeight() - height - 20))
end

function AutomaticTranslation(msgData)
  Log("---AutomaticTranslation-")
  if msgData.translate and next(msgData.translate) ~= nil and msgData.translate[1].translatedText ~= "" then
    return msgData.translate[1].translatedText
  else
    msgData.translate = {}
    local text, srcLang = Google_Language_Translate(msgData.content, get_game_lang_str())
    if text ~= "" then
      table.insert(msgData.translate, {
        translatedText = text,
        sourceLanguage = srcLang,
        isShow = true
      })
      return msgData.translate[1].translatedText
    else
      print("Translate Fail")
      return msgData.content
    end
  end
end

function RoomMessageTextBtn_OnClick()
  local index = this:GetParentFrame():GetParentFrame():GetClientID()
  local normalMsgUI = getglobal("RoomChatBoxMsg" .. index .. "NormalMsg")
  if not normalMsgUI then
    return
  end
  local msgData = RoomInteractiveData.chatMsg[index]
  if not msgData or not next(msgData) then
    return
  end
  local isOpenTranslateRoom = if_open_translate_room(ClientCurGame:getHostUin())
  for i = 1, RoomInteractiveData.maxMsg do
    if i <= #RoomInteractiveData.chatMsg then
      local parentName = "RoomChatBoxMsg" .. i .. "NormalMsg"
      local msgUi = getglobal(parentName .. "MessageFunction")
      local msg = RoomInteractiveData.chatMsg[i]
      if index == i then
        if msgUi:IsShown() then
          msgUi:Hide()
        else
          local bkg = getglobal(parentName .. "MessageFunctionBkg")
          local t_report = getglobal(parentName .. "MessageFunctionTextReport")
          local t_translate = getglobal(parentName .. "MessageFunctionTextTranslate")
          local btn_report = getglobal(parentName .. "MessageFunctionReport")
          local btn_translate = getglobal(parentName .. "MessageFunctionTranslate")
          local img_line = getglobal(parentName .. "MessageFunctionLine")
          local arrow = getglobal(parentName .. "MessageFunctionDownArrow")
          local bCanTranslate = isOpenTranslateRoom and (msgData.type == "other_msg" or msgData.type == "own_msg" and isAbroadEvn()) and (not gFunc_if_str_need_translate or gFunc_if_str_need_translate(msgData.content))
          if bCanTranslate and isAbroadEvn() then
            local isShown = msgData.IsTranslated
            local isEmpty = not msgData.translatedText or msgData.translatedText == ""
            local cid = DeveloperFromOwid and DeveloperFromOwid or standReportGameExitParam and standReportGameExitParam.cid or "0"
            standReportEvent("1003", "chat_room", "Translate", "view", {
              cid = tostring(cid),
              standby1 = not (not isEmpty and isShown) and 1 or 2
            })
          end
          local bCanReport = msgData.type == "other_msg"
          if bCanTranslate and bCanReport then
            msgUi:Show()
            img_line:Show()
            btn_report:Show()
            t_report:Show()
            btn_translate:Show()
            t_translate:Show()
            bkg:SetWidth(154)
            msgUi:SetWidth(154)
            arrow:SetPoint("topleft", parentName .. "MessageFunctionBkg", "bottomleft", 106, -6)
            t_report:SetPoint("topleft", parentName .. "MessageFunctionBkg", "topleft", 24, 39)
            t_translate:SetPoint("top", parentName .. "MessageFunctionBkg", "topright", -38, 39)
          elseif bCanTranslate then
            msgUi:Show()
            img_line:Hide()
            btn_report:Hide()
            t_report:Hide()
            btn_translate:Show()
            t_translate:Show()
            bkg:SetWidth(77)
            msgUi:SetWidth(77)
            arrow:SetPoint("topleft", parentName .. "MessageFunctionBkg", "bottomleft", 30, -6)
            t_translate:SetPoint("top", parentName .. "MessageFunctionBkg", "topright", -38, 39)
          elseif bCanReport then
            msgUi:Show()
            img_line:Hide()
            btn_report:Show()
            t_report:Show()
            btn_translate:Hide()
            t_translate:Hide()
            bkg:SetWidth(77)
            msgUi:SetWidth(77)
            arrow:SetPoint("topleft", parentName .. "MessageFunctionBkg", "bottomleft", 30, -6)
            t_report:SetPoint("topleft", parentName .. "MessageFunctionBkg", "topleft", 24, 39)
          else
            msgUi:Hide()
          end
        end
      else
        msgUi:Hide()
      end
    end
  end
end

function RoomMessageTextReportBtn_OnClick()
  local index = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID()
  local msgData = RoomInteractiveData.chatMsg[index]
  if not msgData or not next(msgData) then
    return
  end
  local normalMsgUI = getglobal("RoomChatBoxMsg" .. index .. "NormalMsg")
  local msgUi = getglobal(normalMsgUI:GetName() .. "MessageFunction")
  if msgUi:IsShown() then
    msgUi:Hide()
  end
  local msglist = RoomInteractiveData.chatMsg
  local firstMsgIndex = math.max(#msglist - RoomInteractiveData.maxMsg + 1, 1)
  local content = GetReportContent(msglist, index, firstMsgIndex)
  local nickName = msgData.speaker
  local titleStr = GetS(10517) .. "#c1ec832" .. nickName
  if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    if ClientCurGame then
      local roomId = GetGameInfo():GetCurrentRentRoomId()
      GetInst("UIManager"):Open("CloudServerReportingSys", {
        tid = 113,
        opUin = msgData.uin,
        nickname = nickName,
        chatType = 4,
        chatExt = roomId,
        content = content,
        title = titleStr,
        exitCleaning = true
      })
    end
  else
    GetInst("UIManager"):Open("CloudServerReportingSys", {
      tid = 113,
      opUin = msgData.uin,
      nickname = nickName,
      chatType = 3,
      content = content,
      title = titleStr,
      exitCleaning = true
    })
  end
end

function GetReportContent(msglist, index, firstMsgIndex)
  local content = {}
  content.index = 1
  content.list = {}
  local count = 0
  local maxCount = 6
  local contentList = {}
  for i = index, 1, -1 do
    local data = msglist[firstMsgIndex + i - 1]
    if data and not data.type ~= "sys_msg" and count < maxCount then
      count = count + 1
      table.insert(contentList, 1, {
        data.uin,
        data.content
      })
    end
  end
  content.index = count
  local count = 0
  local maxCount = 5
  for i = index + 1, index + 5 do
    local data = msglist[firstMsgIndex + i - 1]
    if data and not data.type ~= "sys_msg" and count < maxCount then
      count = count + 1
      table.insert(contentList, {
        data.uin,
        data.content
      })
    end
  end
  content.list = contentList
  return JSON:encode(content)
end

function RoomMessageTextTranslateBtn_OnClick()
  local index = this:GetParentFrame():GetParentFrame():GetParentFrame():GetClientID()
  for i = 1, RoomInteractiveData.maxMsg do
    local msgUI = getglobal("RoomChatBoxMsg" .. i)
    if i <= #RoomInteractiveData.chatMsg then
      local normalMsgUI = getglobal("RoomChatBoxMsg" .. i .. "NormalMsg")
      local msg = RoomInteractiveData.chatMsg[i]
      local translateUI = getglobal(normalMsgUI:GetName() .. "MessageFunction")
      if index == i then
        if isAbroadEvn() then
          local isShown = msg.IsTranslated
          local isEmpty = not msg.translatedText or msg.translatedText == ""
          local cid = DeveloperFromOwid and DeveloperFromOwid or standReportGameExitParam and standReportGameExitParam.cid or "0"
          standReportEvent("1003", "chat_room", "Translate", "click", {
            cid = tostring(cid),
            standby1 = not (not isEmpty and isShown) and 1 or 2
          })
        end
        if msg.translatedText and msg.translatedText ~= "" then
          msg.IsTranslated = not msg.IsTranslated
        else
          local transText, srcLang
          if isAbroadEvn() then
            transText, srcLang = gFunc_Language_Translate(msg.content, get_game_lang()), nil
          else
            transText, srcLang = Google_Language_Translate(msg.content, get_game_lang_str())
          end
          if transText and transText ~= "" then
            msg.translatedText = transText
            msg.IsTranslated = true
          else
            msg.translatedText = nil
            msg.IsTranslated = nil
            ShowGameTips(GetS(2037), 3)
          end
        end
        translateUI:Hide()
        break
      end
    end
  end
  RoomInteractiveData:UpdateRoomChat()
end

function RoomUIFrameCenterChatEdit_OnFocusGained()
end

function RoomUIFrameCenterChatEdit_OnClick()
  if FunctionLimitCtrl:IsNormalBtnClick(FunctionType.INMAP_CHAT_MSG) then
  else
    getglobal("RoomUIFrameCenterChatEdit"):enableEdit(false)
    return
  end
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.INMAP_CHAR, RoomUIFrameCenterChatEdit_OnClick) then
    getglobal("RoomUIFrameCenterChatEdit"):enableEdit(false)
    return
  end
  if ns_data.IsGameFunctionProhibitedByActTime("ch", 9789, 9802) then
    getglobal("RoomUIFrameCenterChatEdit"):enableEdit(false)
    return
  end
  getglobal("RoomUIFrameCenterChatEdit"):enableEdit(true)
end

function RoomUIFrameCenterFuncBtn_OnClick()
  if getglobal("RoomUIFrameCenterFuncFrame"):IsShown() then
    getglobal("RoomUIFrameCenterFuncFrame"):Hide()
  else
    getglobal("RoomUIFrameCenterFuncFrame"):Show()
  end
end

function RoomUIFrameCenterFuncFrame_OnShow()
  UpdateRoomUIFrameCenterFuncFrame()
end

function UpdateRoomUIFrameCenterFuncFrame()
  if IsRoomOwner() or PermitsCallModuleScript("getPlayerRoomCommonPermitsType") == ROOM_GAME_COMMON_SET_GUEST then
    getglobal("RoomUIFrameCenterFuncFrameApplyPermits"):Disable()
    getglobal("RoomUIFrameCenterFuncFrameApplyPermitsNormal"):SetGray(true)
  else
    getglobal("RoomUIFrameCenterFuncFrameApplyPermits"):Enable()
    getglobal("RoomUIFrameCenterFuncFrameApplyPermitsNormal"):SetGray(false)
  end
  if IsRoomOwner() or not IsNationalVoice() then
    getglobal("RoomUIFrameCenterFuncFrameGrabMic"):Disable()
    getglobal("RoomUIFrameCenterFuncFrameGrabMicNormal"):SetGray(true)
  else
    getglobal("RoomUIFrameCenterFuncFrameGrabMic"):Enable()
    getglobal("RoomUIFrameCenterFuncFrameGrabMicNormal"):SetGray(false)
  end
  if not GetClientInfo().YouMeVocieEnable or not GetClientInfo():YouMeVocieEnable() then
    getglobal("RoomUIFrameCenterFuncFrameGrabMic"):Hide()
    getglobal("RoomUIFrameCenterFuncFrameBkg"):SetHeight(90)
  else
    getglobal("RoomUIFrameCenterFuncFrameGrabMic"):Show()
    getglobal("RoomUIFrameCenterFuncFrameBkg"):SetHeight(160)
  end
end

function RoomUIFrameCenterFuncFrameApplyPermits_OnClick()
  MultiPlayerInfoApplyPermitsBtn_OnClick()
end

function GetHasVoicePermitNum()
  local num = ClientCurGame:getNumPlayerBriefInfo()
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if briefInfo and (briefInfo.YMmemberrole == YOUME_USER_HOST or briefInfo.YMmemberrole == YOUME_USER_TALKER_FREE) then
      num = num + 1
    end
  end
  if YouMeVoiceMgr:getNationalUserRole() == YOUME_USER_HOST then
    num = num + 1
  end
  return num
end

function RoomUIFrameCenterFuncFrameGrabMic_OnClick()
  if not YouMeVoiceMgr:isJoinRoom() then
    ShowGameTips(GetS(1213))
    return
  end
  if IsNationalVoice() then
    if YouMeVoiceMgr:getNationalUserRole() == YOUME_USER_HOST then
      ShowGameTips(GetS(1210))
      return
    end
    if GetHasVoicePermitNum() >= 5 then
      ShowGameTips(GetS(1211))
      return
    end
    threadpool:work(function()
      ShowLoadLoopFrame3(true, "file:interactive -- func:RoomUIFrameCenterFuncFrameGrabMic_OnClick")
      RoomInteractiveData.waitGrabMicResult = true
      local ret = YouMeVoiceMgr:changeNationalRole(YOUME_USER_HOST)
      if ret ~= YOUME_SUCCESS then
        ShowGameTips(GetS(1212, ret))
      else
        local index = 0
        for i = 1, 6 do
          if not RoomInteractiveData.waitGrabMicResult then
            break
          end
          index = index + 1
          threadpool:wait(0.5)
        end
        if index == 6 then
          RoomInteractiveData.waitGrabMicResult = false
          ShowGameTips(GetS(3752), 3)
        end
      end
      ShowLoadLoopFrame3(false)
    end)
  end
end

function RespGrabMic(result)
  if result == 0 then
    if RoomInteractiveData.waitGrabMicResult then
      ShowGameTips(GetS(1214), 3)
    end
  elseif RoomInteractiveData.waitGrabMicResult then
    ShowGameTips(GetS(1212, result), 3)
  end
  RoomInteractiveData.waitGrabMicResult = false
end

local m_emojis = {
  {code = "#A106", icon = "qinqin.png"},
  {
    code = "#A101",
    icon = "xieyanxiao.png"
  },
  {code = "#A104", icon = "xianqi.png"},
  {code = "#A102", icon = "baimu.png"},
  {
    code = "#A103",
    icon = "shengqi.png"
  },
  {code = "#A105", icon = "daku.png"},
  {code = "#A107", icon = "xihuan.png"},
  {
    code = "#A108",
    icon = "wabikong.png"
  },
  {
    code = "#A109",
    icon = "dianzan.png"
  },
  {code = "#A110", icon = "haixiu.png"},
  {code = "#A111", icon = "liulei.png"},
  {code = "#A112", icon = "keai.png"},
  {
    code = "#A113",
    icon = "shouqibao.png"
  },
  {code = "#A114", icon = "kun.png"},
  {code = "#A115", icon = "jingya.png"},
  {code = "#A116", icon = "yun.png"},
  {
    code = "#A117",
    icon = "shaojiao.png"
  },
  {code = "#A118", icon = "bye.png"}
}

function RoomEmojiBtnTemplate_OnClick()
  local index = this:GetClientID()
  local e = m_emojis[index]
  getglobal("RoomUIFrameCenterChatEdit"):AddText(e.code)
  getglobal("RoomUIFrameCenterEmojiFrame"):Hide()
end

function RoomUIFrameCenterEmojiBtn_OnClick()
  getglobal("RoomUIFrameCenterEmojiFrame"):Show()
end

function RoomUIFrameCenterEmojiFrame_OnClick()
  this:Hide()
end

function RoomUIFrameCenterEmojiFrame_OnShow()
  InitEmojis("RoomUIFrameCenterEmojiFrameDialogEmojiBtn", "RoomUIFrameCenterEmojiFrameDialogBkg")
end

local WaitInviteInfoResult = false
local InviteType = "single"

function RoomInviteFriendTemplateInviteBtn_OnClick()
  local uin = this:GetParentFrame():GetClientID()
  print("kekeke RoomInviteFriendTemplateInviteBtn_OnClick", uin)
  local curMapid = 0
  if CurWorld and CurWorld.getOWID then
    curMapid = CurWorld:getOWID()
  end
  statisticsGameEventNew(1803, uin, curMapid)
  local bState, timeOffset = IsCanInviteFriendByUin(uin)
  if bState then
    print("\229\143\175\228\187\165\233\130\128\232\175\183:")
  else
    print("\228\184\141\229\143\175\228\187\165\233\130\128\232\175\183")
    ShowGameTips(GetS(9333, 60 - timeOffset), 3)
    return
  end
  if ScriptSupportTask then
    local data = {
      event = "invatefriend",
      destUin = uin
    }
    ScriptSupportTask:reportTaskToHost(SSTASKID.REPORTTOHOST, data)
  end
  local parentName = this:GetParentFrame():GetName()
  this:Hide()
  getglobal(parentName .. "Invited"):Show()
  local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
  local parentObj = this:GetParent()
  local fridData = GetFriendDataByUin(uin, true)
  if fridData and not fridData.is_online then
    if myVer ~= math.floor(fridData.clt_ver / 256) then
      ShowGameTips(GetS(26002))
      standReportEvent("1003", "INVITE_FRIENDS", "InviteFriends", "click", {standby1 = 2, standby2 = 2})
      callGlobalFuncByName("Reporters", "RoomInviteFriendTemplateInviteBtn_OnClick_report", uin)
      return
    end
    inviteOfflinePlayerMobpush(uin, "", GetS(190004, AccountManager:getNickName(), RoomInteractiveData.curRoomName))
    standReportEvent("1003", "INVITE_FRIENDS", "InviteFriends", "click", {standby1 = 2, standby2 = 1})
    callGlobalFuncByName("Reporters", "RoomInviteFriendTemplateInviteBtn_OnClick_report", uin)
  elseif fridData then
    if myVer ~= math.floor(fridData.clt_ver / 256) then
      ShowGameTips(GetS(26002))
      standReportEvent("1003", "INVITE_FRIENDS", "InviteFriends", "click", {standby1 = 1, standby2 = 2})
      callGlobalFuncByName("Reporters", "RoomInviteFriendTemplateInviteBtn_OnClick_report", uin)
      return
    end
    if 1 < uin then
      InviteType = "single_invite"
      ReqInviteFriendJoinRoom(uin, parentObj)
      callGlobalFuncByName("Reporters", "RoomInviteFriendTemplateInviteBtn_OnClick_report", uin)
    end
    standReportEvent("1003", "INVITE_FRIENDS", "InviteFriends", "click", {standby1 = 1, standby2 = 1})
  else
    if not recentPlayer or #recentPlayer == 0 then
      return
    end
    local rplayer
    for i, v in ipairs(recentPlayer) do
      if v.uin == uin then
        rplayer = v
      end
      if v.is_online and v.uin == uin then
        if myVer ~= math.floor(v.l_recentInfo.version / 256) then
          ShowGameTips(GetS(26002))
          standReportEvent("1003", "INVITE_FRIENDS", "InvitePlaymates", "click", {standby1 = 1, standby2 = 2})
          return
        end
        ReqInviteFriendJoinRoom(uin, parentObj)
        standReportEvent("1003", "INVITE_FRIENDS", "InvitePlaymates", "click", {standby1 = 1, standby2 = 1})
        return
      end
    end
    if myVer ~= math.floor(rplayer.l_recentInfo.version / 256) then
      ShowGameTips(GetS(26002))
      standReportEvent("1003", "INVITE_FRIENDS", "InvitePlaymates", "click", {standby1 = 2, standby2 = 2})
      return
    end
    inviteOfflinePlayerMobpush(uin, "", GetS(190004, AccountManager:getNickName(), RoomInteractiveData.curRoomName))
    standReportEvent("1003", "INVITE_FRIENDS", "InvitePlaymates", "click", {standby1 = 2})
  end
end

function RoomUIFrameInviteFriendFrameShareInviteBtn_OnClick()
  g_ASLog("invoke RoomUIFrameInviteFriendFrameShareInviteBtn_OnClick ")
  statisticsGameEvent(1802)
  local shareUrl = ""
  if ns_version.share_game_invite_link and ns_version.share_game_invite_link.url then
    shareUrl = ns_version.share_game_invite_link.url
  else
    print("ns_version.share_game_invite_link.url is null")
  end
  local pw = RoomInteractiveData.curRoomPW
  local hostUin = ClientCurGame:getHostUin()
  local shareRoomUrl = ""
  local csuin, csroomid = getRoomUinAndRoomID(GetCurrentCSRoomId())
  csroomid = csroomid or ""
  g_ASLog("getRoomUinAndRoomID(GetCurrentCSRoomId()) ", csuin, csroomid)
  if csuin then
    g_ASLog("RentPermitCtrl.rentRoomInfo ", RentPermitCtrl.rentRoomInfo)
    hostUin = csuin
    shareRoomUrl = "&csroomid=" .. csroomid
    local room_info = RentPermitCtrl.rentRoomInfo
    if room_info.password == "" then
      pw = ""
    elseif tonumber(room_info.password) == 1 then
      pw = getglobal("CloudServerPassWordFramePasswordEdit"):GetText()
    else
      pw = room_info.password
    end
  elseif hostUin ~= AccountManager:getUin() then
    pw = ""
  end
  shareRoomUrl = "&hostuin=" .. hostUin .. shareRoomUrl
  g_ASLog("shareRoomUrl ", shareRoomUrl)
  local wid
  if CurWorld then
    local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
    if worldDesc and worldDesc.realowneruin ~= nil and worldDesc.realowneruin ~= AccountManager:getUin() then
      wid = worldDesc.fromowid
    else
      wid = CurWorld:getOWID()
    end
  end
  SetShareScene("InvitePlayers")
  if ns_version.share_game_invite_link and ns_version.share_game_invite_link.share_type and ns_version.share_game_invite_link.share_type.platform and check_apiid_ver_conditions(ns_version.share_game_invite_link.share_type) and ns_version.share_game_invite_link.share_type.platform == "miniProgram" then
    shareUrl = "pages/joinroom/joinRoom?type=invite_offline_friend" .. shareRoomUrl .. "&pw=" .. (pw or "") .. "&myuin=" .. AccountManager:getUin() .. "&lang=" .. (get_game_lang() or "nil") .. "&apiid=" .. (GetClientInfo():GetAppId() or "nil") .. "&country=" .. (get_game_country() or "nil") .. "&ver=" .. (GetClientInfo():GetClientVersionStr() or "nil") .. "&nickname=" .. gFunc_urlEscape(AccountManager:getNickName())
    local hostHeadId = 1
    local headId = GetHeadIconIndex()
    local uin = AccountManager:getUin()
    local name = AccountManager:getNickName()
    local hostName = name
    if hostUin == uin then
      hostHeadId = headId
    else
      local briefInfo = ClientCurGame:findPlayerInfoByUin(hostUin)
      if briefInfo then
        hostHeadId = GetHeadIconIndex(briefInfo.model, briefInfo.skinid)
        hostName = briefInfo.nickName
      end
    end
    shareUrl = shareUrl .. "&hostheadid=" .. hostHeadId .. "&myheadid=" .. headId .. "&hostname=" .. gFunc_urlEscape(hostName) .. "&miniProgram=1"
  else
    shareUrl = shareUrl .. "?type=invite_offline_friend" .. shareRoomUrl .. "&pw=" .. (pw or "") .. "&myuin=" .. AccountManager:getUin() .. "&lang=" .. (get_game_lang() or "nil") .. "&apiid=" .. (GetClientInfo():GetAppId() or "nil") .. "&country=" .. (get_game_country() or "nil") .. "&ver=" .. (GetClientInfo():GetClientVersionStr() or "nil") .. "&nickname=" .. gFunc_urlEscape(AccountManager:getNickName())
  end
  if wid then
    shareUrl = shareUrl .. "&owid=" .. wid
  end
  local params = {
    campaign = ShareScene.MapInvite,
    share_uin = AccountManager:getUin(),
    source = "QRcode"
  }
  if wid then
    params.map_id = wid
  end
  local map
  if mapservice.mapInfoCache and next(mapservice.mapInfoCache) then
    map = mapservice.mapInfoCache[wid]
  end
  g_ASLog(" mapservice.mapInfoCache[wid] ", wid)
  local pic_name = ""
  if map then
    pic_name = GetClientInfo():getDataDir() .. "data/http/thumbs/" .. map.download_thumb_md5 .. ".png_"
  end
  local mapName = map and map.name or ""
  local myNickName = AccountManager:getNickName() or ""
  local title = GetS(50207, myNickName)
  local text = GetS(50208, "", mapName)
  shareUrl = ShareInterface.getFullShareUrl(ShareScene.MapInvite, title, text, params)
  g_ASLog("open MiniwShare ", pic_name, shareUrl, title, text, "")
  MiniwShare(pic_name, shareUrl, title, text, "")
  t_share_data.longurl = shareUrl
  t_share_data.shareScene = ShareScene.MapInvite
  t_share_data.socialParams = params
  
  local function callback(tRet)
    if tRet.success and tRet.data and tRet.data.shortAddress then
      t_share_data.url = tRet.data.shortAddress
    end
  end
  
  ShareInterface.getShortLink(t_share_data.url, callback)
  standReportEvent("1003", "ROOM_INFO_POPUP", "ShareButton", "click")
end

function RoomUIFrameInviteFriendHead_OnClick()
  local uin = this:GetParentFrame():GetClientID()
  print("merci uin ", uin)
  local fridData = GetFriendDataByUin(uin)
  if fridData == nil then
    if recentPlaymate.playersData[uin] then
      fridData = recentPlaymate.playersData[uin]
    else
      return
    end
  end
  local userinfo = {}
  userinfo.name = fridData.name
  userinfo.uin = fridData.uin
  userinfo.model = fridData.headmodel
  userinfo.skin = fridData.headskin
  userinfo.hasAvatar = fridData.HasAvatar
  userinfo.frameid = fridData.headframe
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/common",
    "miniui/miniworld/userInfoInteract"
  })
  GetInst("MiniUIManager"):OpenUI("main_userinfocard", "miniui/miniworld/userInfoInteract", "main_userinfocardAutoGen", userinfo)
end

function RoomUIFrameInviteFriendFrameAllInviteBtn_OnClick()
  local t_InviteList = {}
  local statisticsUin = ""
  for i = 1, MaxFriends do
    local inviteFriend = getglobal("RoomInviteFriend" .. i)
    local inviteBtn = getglobal("RoomInviteFriend" .. i .. "InviteBtn")
    local uin = inviteFriend:GetClientID()
    local fridData = GetFriendDataByUin(uin)
    if 1 < uin and IsCanInviteFriendByUin(uin) and IsNotBlackUin(uin) and fridData.is_online then
      table.insert(t_InviteList, {
        uin = uin,
        uiName = inviteFriend:GetName()
      })
      if statisticsUin == "" then
        statisticsUin = uin
      else
        statisticsUin = statisticsUin .. "," .. uin
      end
      inviteBtn:Hide()
      getglobal("RoomInviteFriend" .. i .. "Invited"):Show()
    end
  end
  local curMapid = 0
  if CurWorld and CurWorld.getOWID then
    curMapid = CurWorld:getOWID()
  end
  statisticsGameEventNew(1804, statisticsUin, curMapid)
  callGlobalFuncByName("Reporters", "RoomUIFrameInviteFriendFrameAllInviteBtn_OnClick_report")
  print("t_InviteList = ", t_InviteList)
  for i = 1, #t_InviteList do
    InviteType = i == #t_InviteList and "all_invite_end" or "all_invite_begin"
    ReqInviteFriendJoinRoom(t_InviteList[i].uin, t_InviteList[i].uiName)
  end
  RoomInteractiveData.canAllInvite = false
end

function GetDoubleStandBy1()
  if not ClientCurGame or not ClientCurGame:isInGame() then
    return 0
  end
  local isCloudServer = GetGameInfo():GetRoomHostType() == ROOM_SERVER_RENT
  local standby1 = 0
  local tenNum = 0
  local singleNum = 0
  if isCloudServer then
    singleNum = 1
    tenNum = 1
  else
    local roomDesc
    if IsRoomOwner() then
      roomDesc = AccountManager:getIthRoom(0)
      if not roomDesc then
        tenNum = 2
        singleNum = 0
      end
    else
      roomDesc = AccountManager:getCurHostRoom()
    end
    if roomDesc then
      if roomDesc.connect_mode then
        tenNum = roomDesc.connect_mode + 1
      end
      if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
        singleNum = 4
      elseif roomDesc.extraData then
        local t_extra = JSON:decode(roomDesc.extraData)
        if t_extra and t_extra.platform then
          if t_extra.platform == 1 then
            singleNum = 3
          else
            singleNum = 2
          end
        end
      end
    end
  end
  standby1 = tenNum * 10 + singleNum
  return standby1
end

function ReqInviteFriendJoinRoom(frientUin, uiName)
  Log("ReqInviteFriendJoinRoom")
  if not ClientCurGame.getHostUin then
    return
  end
  local url
  local src_uin = AccountManager:getUin()
  local fridData = GetFriendDataByUin(frientUin)
  print("kekeke ReqInviteFriendJoinRoom", fridData)
  local s2, s2t, s2tpure = get_login_sign()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local time_ = getServerTime()
  local token = gFunc_getmd5(time_ .. s2 .. uin_)
  print("ReqInviteFriendJoinRoom token=", token)
  print("time_=", time_)
  print("uin=", uin_)
  print("s2=", s2)
  print("s2tpure=", s2tpure)
  local showType = friendservice.MSG_SHOW_TYPE and friendservice.MSG_SHOW_TYPE.except_self or 1
  if fridData and fridData.clt_ver and fridData.clt_ver <= 5888 then
    local text = GetS(1197, AccountManager:getNickName(), ClientCurGame:getHostUin())
    url = CreateFriendRequest("/server/friend"):addparam("apiid", GetClientInfo():GetAppId()):addparam("cmd", "send_chat_msg"):addparam("country", get_game_country()):addparam("des_uin", frientUin):addparam("lang", get_game_lang()):addparam("msg", text, true):addparam("show_type", showType):addparam("src_uin", AccountManager:getUin()):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("pushchannel", get_push_chat_push_channel()):finish()
  else
    local text = GetS(1251)
    local t_extendData = {}
    t_extendData.InviterName = AccountManager:getNickName()
    t_extendData.RoomName = RoomInteractiveData.curRoomName or ""
    t_extendData.RoomUin = ClientCurGame:getHostUin()
    t_extendData.PlayerNum = ClientCurGame:getNumPlayerBriefInfo() + 1
    t_extendData.PlayerMaxNum = ClientCurGame:getMaxPlayerNum()
    t_extendData.RoomVer = GetClientInfo():GetClientVersion()
    t_extendData.Password = RoomInteractiveData.curRoomPW
    t_extendData.Type = "InviteJoinRoom"
    t_extendData.WorldID = WorldMgr:getWorldId() or 1
    t_extendData.GuestInCollaborationMode = IsArchiveMapCollaborationMode()
    local rent_extend_data = RentPermitCtrl:GetInviteExtendData()
    if rent_extend_data ~= nil then
      t_extendData = rent_extend_data
    end
    t_extendData.Standby1 = GetDoubleStandBy1()
    local jsonStr = JSON:encode(t_extendData)
    local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
    local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
    url = CreateFriendRequest("/server/friend"):addparam("apiid", GetClientInfo():GetAppId()):addparam("cmd", "send_chat_msg"):addparam("country", get_game_country()):addparam("des_uin", frientUin):addparam("extend_data", encode_jsonStr):addparam("lang", get_game_lang()):addparam("msg", text, true):addparam("show_type", showType):addparam("src_uin", AccountManager:getUin()):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("msgtype", 3):addparam("pushchannel", get_push_chat_push_channel()):addparam("s2t", s2tpure):addparam("time", time_):addparam("uin", uin_):addparam("token", token):finish()
  end
  local data = {
    des_uin = frientUin,
    _callback = RespInviteFriendJoinRoom_UIHandle,
    _userdata = uiName
  }
  ShowLoadLoopFrame(true, "file:interactive -- func:ReqInviteFriendJoinRoom")
  ns_http.func.rpc_string_raw(url, RespInviteFriendJoinRoom, data)
  WaitInviteInfoResult = true
  for i = 1, 10 do
    if WaitInviteInfoResult then
      print("kekeke WaitInviteInfoResult", i)
      threadpool:wait(0.1)
    end
  end
  WaitInviteInfoResult = false
end

function RespInviteFriendJoinRoom(retstr, data)
  Log("RespInviteFriendJoinRoom")
  WaitInviteInfoResult = false
  ShowLoadLoopFrame(false)
  local ret = JSON:decode(retstr)
  if InviteType == "all_invite_end" then
    ShowGameTips(GetS(1312), 3)
    getglobal("RoomUIFrameInviteFriendFrame"):Hide()
  end
  if ret and ret.result == 0 then
    if data and data._callback and data._userdata then
      data._callback(data._userdata, data.des_uin)
      if InviteType == "single_invite" then
        ShowGameTips(GetS(1311), 3)
      end
    end
  elseif ret then
    if ret.result == 29 then
      ShowGameTips(GetS(100264), 3)
    else
      ShowGameTips(GetS(4736) .. "(" .. ret.result .. ")", 3)
    end
  else
    ShowGameTips(GetS(4736), 3)
  end
end

function RespInviteFriendJoinRoom_UIHandle(data, des_uin)
  Log("RespInviteFriendJoinRoom_UIHandle")
  print("RespInviteFriendJoinRoom_UIHandle", data, des_uin)
  if getglobal("RoomUIFrameInviteFriendFrame"):IsShown() then
    local inviteBtn = getglobal(data .. "InviteBtn")
    local inviteBtnNomal = getglobal(data .. "InviteBtnNormal")
  end
  RoomInteractiveData.alreadyInviteUins[des_uin] = os.time()
  UpdateAllInviteState()
end

function IsCanInviteFriendByUin(uin)
  print("IsCanInviteFriendByUin: uin = ", uin)
  if next(RoomInteractiveData.alreadyInviteUins) and RoomInteractiveData.alreadyInviteUins[uin] and RoomInteractiveData.alreadyInviteUins[uin] > 0 then
    local timeOffset = os.time() - RoomInteractiveData.alreadyInviteUins[uin]
    if 60 < timeOffset then
      print("\229\143\175\228\187\165\233\130\128\232\175\183:")
      return true
    else
      return false, timeOffset
    end
  end
  print("\229\143\175\228\187\165\233\130\128\232\175\183:")
  return true
end

function IsNotBlackUin(uin)
  print("IsCanInviteFriendByUin: uin = ", uin)
  for i = 1, #friendservice.blacklist do
    if friendservice.blacklist[i].uin == uin then
      return false
    end
  end
  return true
end

function UpdateAllInviteState()
  local canInviteNum = 0
  for i = 1, MaxFriends do
    local fridUi = getglobal("RoomInviteFriend" .. i)
    local inviteBtn = getglobal("RoomInviteFriend" .. i .. "InviteBtn")
    if fridUi:IsShown() and inviteBtn:IsEnable() then
      canInviteNum = canInviteNum + 1
    end
  end
  if canInviteNum <= 0 then
    getglobal("RoomUIFrameInviteFriendFrameAllInviteBtn"):Disable()
    getglobal("RoomUIFrameInviteFriendFrameAllInviteBtnNormal"):SetGray(true)
  end
end

function RoomUIFrameInviteFriendFrameCloseBtn_OnClick()
  getglobal("RoomUIFrameInviteFriendFrame"):Hide()
  SetTriggerInvateFlag(false)
end

function RoomUIFrameInviteFriendFrame_OnLoad()
  for i = 1, MaxFriends do
    local inviteFriend = getglobal("RoomInviteFriend" .. i)
    inviteFriend:SetPoint("top", "RoomInviteFriendBoxPlane", "top", 0, (i - 1) * 119)
    local inviteGroup = getglobal("RoomInviteGroup" .. i)
    inviteGroup:SetPoint("top", "RoomInviteGroupBoxPlane", "top", 0, (i - 1) * 119)
    local inviteQQFriend = getglobal("RoomInviteQQFriend" .. i)
    inviteQQFriend:SetPoint("top", "RoomInviteQQFriendBoxPlane", "top", 0, (i - 1) * 119)
    local recentFriend = getglobal("RoomInviteRecentPlayer" .. i)
    recentFriend:SetPoint("top", "RoomInviteRecentPlayerBoxPlane", "top", 0, (i - 1) * 119)
  end
end

function RoomUIFrameInviteFriendFrame_OnShow()
  callGlobalFuncByName("Reporters", "RoomUIFrameInviteFriendFrame_OnShow_report")
  getglobal("RoomUIFramePlayerInfo"):setDealMsg(false)
  getglobal("RoomChatBox"):setDealMsg(false)
end

function RoomUIFrameInviteFriendFrame_OnHide()
  getglobal("RoomUIFramePlayerInfo"):setDealMsg(true)
  getglobal("RoomChatBox"):setDealMsg(true)
end

function MyOnlineFriendsRefreshUpdate()
  threadpool:work(function()
    local box = getglobal("RoomInviteFriendBox")
    while box:IsShown() do
      for i = 1, MaxFriends do
        local fridUi = getglobal("RoomInviteFriend" .. i)
        local top = fridUi:GetRealTop()
        local boxtop = box:GetRealTop()
        if fridUi:IsShown() and top - boxtop <= 410 then
          local uin = fridUi:GetClientID()
          local fridData = GetFriendDataByUin(uin)
          if fridData and fridData.needpull and fridData.needpull < 3 then
            print("kekeke MyOnlineFriendsRefreshUpdate", fridData.uin)
            fridData.needpull = fridData.needpull + 1
            local code, ret = BuddyManager:query_friend_info(fridData.uin)
            if not box:IsShown() then
              return
            end
            if code == ErrorCode.OK then
              OnFriendInfo(ret)
            else
              ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
            end
          end
        end
      end
      threadpool:wait(2)
    end
  end)
end

function CheckFriendIsInRoom(friend_uin)
  local t_CurPlayers = {}
  local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  if myBriefInfo ~= nil then
    table.insert(t_CurPlayers, myBriefInfo)
  end
  local num = ClientCurGame:getNumPlayerBriefInfo()
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if briefInfo ~= nil then
      table.insert(t_CurPlayers, briefInfo)
    end
  end
  for k, v in pairs(t_CurPlayers) do
    local playerInfo = v
    if friend_uin == playerInfo.uin then
      return false
    end
  end
  return true
end

function UpdateRoomInviteFriendFrame(needReset)
  if needReset then
    getglobal("RoomInviteFriendBox"):resetOffsetPos()
  end
  t_OnLineFriends = {}
  local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
  for i = 1, #friendservice.myfriends do
    local fridData = friendservice.myfriends[i]
    if fridData.uin ~= 1000 and fridData.uin ~= 1000001000 and CheckFriendIsInRoom(fridData.uin) then
      if isShouQPlatform() then
        if fridData.relation and not fridData.relation.is_qq then
          table.insert(t_OnLineFriends, fridData)
        end
      else
        table.insert(t_OnLineFriends, fridData)
      end
    end
  end
  local selfVer = GetClientInfo():GetClientVersion()
  table.sort(t_OnLineFriends, function(a, b)
    if a.is_online and b.is_online then
      if selfVer == a.clt_ver and selfVer == b.clt_ver then
        return a.uin > b.uin
      end
      if selfVer == a.clt_ver then
        return true
      end
      if selfVer == b.clt_ver then
        return false
      end
      return a.uin > b.uin
    end
    if a.is_online then
      return true
    end
    if b.is_online then
      return false
    end
    return a.clt_ver > b.clt_ver
  end)
  local canInvite = false
  for i = 1, MaxFriends do
    local fridUi = getglobal("RoomInviteFriend" .. i)
    if i <= #t_OnLineFriends then
      local fridData = t_OnLineFriends[i]
      print("kekeke UpdateRoomInviteFriendFrame data", fridData.is_online, fridData.needpull)
      fridUi:Show()
      fridUi:SetClientID(fridData.uin)
      getglobal(fridUi:GetName() .. "Invited"):Hide()
      if fridData.needpull == 1 then
        getglobal(fridUi:GetName() .. "Name"):SetText("???")
        getglobal(fridUi:GetName() .. "HeadIcon"):SetTexture("items/hand.png")
        getglobal(fridUi:GetName() .. "InviteBtn"):Disable()
      else
        UpdateFriendHeadButton(fridUi:GetName() .. "Head", fridData)
        getglobal(fridUi:GetName() .. "Name"):SetText(fridData.name or "", 61, 69, 70)
        local briefInfo = ClientCurGame.findPlayerInfoByUin and ClientCurGame:findPlayerInfoByUin(fridData.uin) or nil
        local lastTime = RoomInteractiveData.alreadyInviteUins[fridData.uin] or 0
        if 0 < lastTime and os.time() - lastTime < 60 or briefInfo then
          getglobal(fridUi:GetName() .. "Invited"):Show()
          getglobal(fridUi:GetName() .. "InviteBtn"):Hide()
        else
          getglobal(fridUi:GetName() .. "InviteBtn"):Show()
          getglobal(fridUi:GetName() .. "Invited"):Hide()
          if fridData.is_online then
            canInvite = true
          end
        end
      end
      getglobal(fridUi:GetName() .. "ClientVersion"):SetText(GetS(528) .. ":" .. GetClientInfo():clientVersionToStr(fridData.clt_ver))
      getglobal(fridUi:GetName() .. "Uin"):SetText(GetS(4714, getShortUin(fridData.uin or 0)))
      if math.floor(fridData.clt_ver / 256) ~= math.floor(selfVer / 256) then
        getglobal(fridUi:GetName() .. "NotSameVersion"):Show()
        getglobal(fridUi:GetName() .. "InviteBtn"):Hide()
      else
        getglobal(fridUi:GetName() .. "NotSameVersion"):Hide()
      end
      if not fridData.is_online then
        getglobal(fridUi:GetName() .. "HeadIcon"):SetGray(true)
        getglobal(fridUi:GetName() .. "HeadFrameNormal"):SetGray(true)
        getglobal(fridUi:GetName() .. "InviteBtn"):SetGray(true)
        getglobal(fridUi:GetName() .. "InviteBtn"):Disable()
      else
        getglobal(fridUi:GetName() .. "HeadIcon"):SetGray(false)
        getglobal(fridUi:GetName() .. "HeadFrameNormal"):SetGray(false)
        getglobal(fridUi:GetName() .. "InviteBtn"):SetGray(false)
        getglobal(fridUi:GetName() .. "InviteBtn"):Enable()
      end
    else
      fridUi:Hide()
    end
  end
  local planeHight = #t_OnLineFriends * 114
  if planeHight < 380 then
    planeHight = 380
  end
  getglobal("RoomInviteFriendBoxPlane"):SetSize(910, planeHight)
  if canInvite and RoomInteractiveData.canAllInvite then
    getglobal("RoomUIFrameInviteFriendFrameAllInviteBtn"):Enable()
    getglobal("RoomUIFrameInviteFriendFrameAllInviteBtnNormal"):SetGray(false)
  else
    getglobal("RoomUIFrameInviteFriendFrameAllInviteBtn"):Disable()
    getglobal("RoomUIFrameInviteFriendFrameAllInviteBtnNormal"):SetGray(true)
  end
  if not GetClientInfo():isPC() and ns_version and ns_version.share_game_invite_link and check_apiid_ver_conditions(ns_version.share_game_invite_link) then
    getglobal("RoomUIFrameInviteFriendFrameShareInviteBtn"):Show()
    getglobal("RoomUIFrameInviteFriendFrameAllInviteBtn"):SetPoint("bottom", "RoomUIFrameInviteFriendFrameBkg", "bottom", -206, -23)
  else
    getglobal("RoomUIFrameInviteFriendFrameShareInviteBtn"):Hide()
    getglobal("RoomUIFrameInviteFriendFrameAllInviteBtn"):SetPoint("bottom", "RoomUIFrameInviteFriendFrameBkg", "bottom", 0, -23)
  end
  if t_OnLineFriends and #t_OnLineFriends > 0 then
    getglobal("RoomUIFrameInviteFriendFrameEmptyTxt"):Hide()
    getglobal("RoomUIFrameInviteFriendFrameNoPlayer"):Hide()
  else
    getglobal("RoomUIFrameInviteFriendFrameEmptyTxt"):Show()
    getglobal("RoomUIFrameInviteFriendFrameNoPlayer"):Show()
  end
  local groupData = GetGroupListData()
  t_groupData = groupData
  for i = 1, MaxFriends do
    local groupUi = getglobal("RoomInviteGroup" .. i)
    local groupName = getglobal("RoomInviteGroup" .. i .. "Name")
    local groupNumber = getglobal("RoomInviteGroup" .. i .. "Number")
    local groupIcon = getglobal("RoomInviteGroup" .. i .. "HeadIcon")
    local inviteBtn = getglobal("RoomInviteGroup" .. i .. "InviteBtn")
    local inviteBtnNormal = getglobal("RoomInviteGroup" .. i .. "InviteBtnNormal")
    local inviteBtnPushed = getglobal("RoomInviteGroup" .. i .. "InviteBtnPushedBG")
    if i <= #groupData then
      local aData = groupData[i]
      groupUi:Show()
      groupUi:SetClientID(i)
      groupName:SetText(groupData[i].groupname)
      groupNumber:SetText(GetS(31025, #groupData[i].members or 0))
      groupIcon:SetTexture(groupChat_getHeadIconFullPath(groupData[i].lord))
      inviteBtn:Enable()
      inviteBtnNormal:SetGray(false)
      inviteBtnPushed:SetGray(false)
    else
      groupUi:Hide()
    end
  end
  local groupHeight = #groupData * 120
  if groupHeight < 380 then
    groupHeight = 380
  end
  getglobal("RoomInviteGroupBoxPlane"):SetSize(910, groupHeight)
  RoomUIFrameInviteFriendFrameFriendBtn_OnClick(true)
  if not friendservice.groupchat_switch then
    getglobal("RoomUIFrameInviteFriendFrameSwitchGroupBtn"):Hide()
  end
  if isShouQPlatform() and iOSShouQConfig(4, true) then
    getglobal("RoomUIFrameInviteFriendFrameSwitchQQFriendBtn"):Show()
  end
  UpdateInviteFriendFrameTab(nil, true)
end

function RoomInviteGroupTemplateInviteBtn_OnClick()
  local index = this:GetParentFrame():GetClientID()
  local group = getglobal("RoomInviteGroup" .. index)
  local inviteBtn = getglobal("RoomInviteGroup" .. index .. "InviteBtn")
  local inviteBtnNormal = getglobal("RoomInviteGroup" .. index .. "InviteBtnNormal")
  local inviteBtnPushed = getglobal("RoomInviteGroup" .. index .. "InviteBtnPushedBG")
  inviteBtn:Disable()
  inviteBtnNormal:SetGray(true)
  inviteBtnPushed:SetGray(true)
  local groupData = GetGroupListData()
  local aGroupData = groupData[index]
  ReqInviteGroup(aGroupData)
  callGlobalFuncByName("Reporters", "RoomInviteGroupTemplateInviteBtn_OnClick_report", aGroupData.groupname)
  local curMapid = 0
  local uin = ""
  if CurWorld and CurWorld.getOWID then
    curMapid = CurWorld:getOWID()
  end
  if aGroupData and type(aGroupData.members) == "table" then
    for k, v in pairs(aGroupData.members) do
      if uin == "" then
        uin = v
      else
        uin = uin .. "," .. v
      end
    end
  end
  statisticsGameEventNew(1803, uin, curMapid)
end

function ReqInviteGroup(groupData)
  local groupId = groupData.groupid
  local shareData = {}
  shareData.InviterName = AccountManager:getNickName()
  shareData.RoomName = RoomInteractiveData.curRoomName or ""
  shareData.RoomUin = ClientCurGame:getHostUin()
  shareData.PlayerNum = ClientCurGame:getNumPlayerBriefInfo() + 1
  shareData.PlayerMaxNum = ClientCurGame:getMaxPlayerNum()
  shareData.RoomVer = GetClientInfo():GetClientVersion()
  shareData.Password = RoomInteractiveData.curRoomPW
  shareData.Type = "InviteJoinRoom"
  shareData.GuestInCollaborationMode = IsArchiveMapCollaborationMode()
  shareData.WorldID = WorldMgr:getWorldId()
  ReqSendGroupChatMessage(groupId, "", shareData)
end

local InviteFriendFrameTab = {
  {
    tabName = "RoomUIFrameInviteFriendFrameSwitchFriendBtn",
    box = "RoomInviteFriendBox"
  },
  {
    tabName = "RoomUIFrameInviteFriendFrameSwitchGroupBtn",
    box = "RoomInviteGroupBox",
    reportName = "GroupTab"
  },
  {
    tabName = "RoomUIFrameInviteFriendFrameSwitchQQFriendBtn",
    box = "RoomInviteQQFriendBox"
  },
  {
    tabName = "RoomUIFrameInviteFriendFrameSwitchRecentPlayerBtn",
    box = "RoomInviteRecentPlayerBox",
    reportName = "RecentPlaymates"
  }
}

function UpdateInviteFriendFrameTab(index, islayout)
  if index then
    for i = 1, #InviteFriendFrameTab do
      local tabName = InviteFriendFrameTab[i].tabName
      local tabBox = getglobal(InviteFriendFrameTab[i].box)
      local tabBtn = getglobal(tabName)
      local tabBtnName = getglobal(tabName .. "Name")
      local tabBtnPic = getglobal(tabName .. "Pic")
      if i == index then
        tabBtn:SetSize(120, 49)
        tabBtnName:SetTextColor(76, 76, 76)
        tabBtnPic:SetTexUV("tab_up_h")
        tabBox:Show()
      else
        tabBtn:SetSize(120, 46)
        tabBtnName:SetTextColor(191, 228, 227)
        tabBtnPic:SetTexUV("tab_up_n")
        tabBox:Hide()
      end
    end
  end
  local showTab = 0
  if islayout then
    for i = 1, #InviteFriendFrameTab do
      local tab = getglobal(InviteFriendFrameTab[i].tabName)
      if tab:IsShown() then
        showTab = showTab + 1
        tab:SetPoint("BOTTOMLEFT", "RoomUIFrameInviteFriendFrameBkgMiddle", "TOPLEFT", 130 * (showTab - 1) + 20, -1)
      end
    end
  end
  if not index or not InviteFriendFrameTab[index].reportName then
    return
  end
  standReportEvent("1003", "INVITE_FRIENDS", InviteFriendFrameTab[index].reportName, "click")
end

function RoomUIFrameInviteFriendFrameFriendBtn_OnClick(showCall)
  UpdateInviteFriendFrameTab(1)
  getglobal("RoomUIFrameInviteFriendFrameAllInviteBtn"):Show()
  if not GetClientInfo():isPC() and ns_version and ns_version.share_game_invite_link and check_apiid_ver_conditions(ns_version.share_game_invite_link) then
    getglobal("RoomUIFrameInviteFriendFrameShareInviteBtn"):Show()
    getglobal("RoomUIFrameInviteFriendFrameAllInviteBtn"):SetPoint("bottom", "RoomUIFrameInviteFriendFrameBkg", "bottom", -206, -23)
  else
    getglobal("RoomUIFrameInviteFriendFrameShareInviteBtn"):Hide()
    getglobal("RoomUIFrameInviteFriendFrameAllInviteBtn"):SetPoint("bottom", "RoomUIFrameInviteFriendFrameBkg", "bottom", 0, -23)
  end
  print("set RoomUIFrameInviteFriendFrameEmptyTxt is ", GetS(50191))
  getglobal("RoomUIFrameInviteFriendFrameEmptyTxt"):SetText(GetS(50191))
  if t_OnLineFriends and 0 < #t_OnLineFriends then
    getglobal("RoomUIFrameInviteFriendFrameEmptyTxt"):Hide()
    getglobal("RoomUIFrameInviteFriendFrameNoPlayer"):Hide()
  else
    getglobal("RoomUIFrameInviteFriendFrameEmptyTxt"):Show()
    getglobal("RoomUIFrameInviteFriendFrameNoPlayer"):Show()
  end
  if not showCall then
    standReportEvent("1003", "ROOM_INVITE_POPUP", "Friend_tab", "click")
  end
  standReportEvent("1003", "ROOM_INVITE_POPUP", "Friend_tab", "view")
end

function RoomUIFrameInviteFriendFrameGroupBtn_OnClick()
  UpdateInviteFriendFrameTab(2)
  getglobal("RoomUIFrameInviteFriendFrameAllInviteBtn"):Hide()
  getglobal("RoomUIFrameInviteFriendFrameShareInviteBtn"):Hide()
  local t_groupData = GetGroupListData()
  if t_groupData and 0 < #t_groupData then
    getglobal("RoomUIFrameInviteFriendFrameEmptyTxt"):Hide()
    getglobal("RoomUIFrameInviteFriendFrameNoPlayer"):Hide()
  else
    getglobal("RoomUIFrameInviteFriendFrameEmptyTxt"):SetText(GetS(50195))
    getglobal("RoomUIFrameInviteFriendFrameEmptyTxt"):Show()
    getglobal("RoomUIFrameInviteFriendFrameNoPlayer"):Show()
  end
  standReportEvent("1003", "ROOM_INVITE_POPUP", "Group_tab", "click")
  standReportEvent("1003", "ROOM_INVITE_POPUP", "Group_tab", "view")
end

function RoomUIFrameInviteQQFriendFrameGroupBtn_OnClick()
  UpdateInviteFriendFrameTab(3)
  UpdateRommQQFriendList()
  getglobal("RoomUIFrameInviteFriendFrameAllInviteBtn"):Hide()
  getglobal("RoomUIFrameInviteFriendFrameShareInviteBtn"):Hide()
  getglobal("RoomUIFrameInviteFriendFrameEmptyTxt"):SetText(GetS(50191))
end

function RoomUIFrameInviteFriendFrameRecentPlayerBtn_OnClick()
  UpdateInviteFriendFrameTab(4)
  UpdateRecentPlayMateInfo()
  getglobal("RoomUIFrameInviteFriendFrameAllInviteBtn"):Hide()
  getglobal("RoomUIFrameInviteFriendFrameShareInviteBtn"):Hide()
  standReportEvent("1003", "ROOM_INVITE_POPUP", "Recent_tab", "view")
end

function UpdateRecentPlayMateInfo()
  local uins = {}
  for i, v in ipairs(recentPlaymate.playerUins) do
    if not recentPlaymate.playersData[v] then
      table.insert(uins, v)
    end
  end
  if 0 < #uins then
    ReqPlayerDatas(uins, function(...)
      respGetPlaymate(...)
      UpdateRecentPlayerList()
    end, uins, {usecache = false})
  else
    UpdateRecentPlayerList()
  end
end

function UpdateRecentPlayerList()
  if not recentPlaymate.playerUins then
    return
  end
  recentPlayer = {}
  MaxRecentPlayer = 120
  if recentPlaymate.playersData then
    for k, v in pairs(recentPlaymate.playersData) do
      table.insert(recentPlayer, v)
    end
  end
  local uins = {}
  if #recentPlayer > 0 then
    for i, v in ipairs(recentPlayer) do
      table.insert(uins, v.uin)
    end
  end
  if #uins ~= 0 then
    getglobal("RoomUIFrameInviteFriendFrameEmptyTxt"):Hide()
    getglobal("RoomUIFrameInviteFriendFrameNoPlayer"):Hide()
  else
    getglobal("RoomUIFrameInviteFriendFrameEmptyTxt"):Show()
    getglobal("RoomUIFrameInviteFriendFrameNoPlayer"):Show()
    getglobal("RoomUIFrameInviteFriendFrameEmptyTxt"):SetText(GetS(9322))
  end
  local code, onlineData = BuddyManager:chatpush_rpc("buddysvr", "onlineinfo", uins)
  if onlineData then
    for i, v in ipairs(recentPlayer) do
      local data = onlineData[tostring(v.uin)]
      if data then
        v.is_online = data.status
        if data.cltversion then
          v.l_recentInfo.version = data.cltversion
        end
      end
    end
  end
  local selfVer = GetClientInfo():GetClientVersion()
  table.sort(recentPlayer, function(a, b)
    if a.is_online and b.is_online then
      if selfVer == a.l_recentInfo.version and selfVer == b.l_recentInfo.version then
        return a.uin > b.uin
      end
      if selfVer == a.l_recentInfo.version then
        return true
      end
      if selfVer == b.l_recentInfo.version then
        return false
      end
      return a.uin > b.uin
    end
    if a.is_online then
      return true
    end
    if b.is_online then
      return false
    end
    return a.l_recentInfo.version > b.l_recentInfo.version
  end)
  for i = 1, MaxRecentPlayer do
    local fridUi = getglobal("RoomInviteRecentPlayer" .. i)
    if i <= #recentPlayer then
      local fridData = recentPlayer[i]
      if fridData then
        fridUi:Show()
        fridUi:SetClientID(fridData.uin)
        getglobal(fridUi:GetName() .. "Invited"):Hide()
        if fridData.needpull == 1 then
          getglobal(fridUi:GetName() .. "Name"):SetText(FriendMgr:GetNullName())
          getglobal(fridUi:GetName() .. "HeadIcon"):SetTexture("items/hand.png")
          getglobal(fridUi:GetName() .. "InviteBtn"):Disable()
          getglobal(fridUi:GetName() .. "InviteBtnNormal"):SetGray(true)
        else
          UpdateFriendHeadButton(fridUi:GetName() .. "Head", fridData)
          local Name = getglobal(fridUi:GetName() .. "Name")
          G_VipNamePreFixEntrency(getglobal(fridUi:GetName() .. "Name"), fridData.uin, fridData.name or "", {
            r = 61,
            g = 69,
            b = 70
          })
          if fridData.is_online then
            getglobal(fridUi:GetName() .. "InviteBtn"):Show()
          else
            getglobal(fridUi:GetName() .. "InviteBtn"):Hide()
          end
          getglobal(fridUi:GetName() .. "ClientVersion"):SetText(GetS(528) .. ":" .. GetClientInfo():clientVersionToStr(fridData.l_recentInfo.version))
          getglobal(fridUi:GetName() .. "RecentInfo"):SetText(GetS(9321, fridData.l_recentInfo.roomName or ""))
        end
        local lastTime = RoomInteractiveData.alreadyInviteUins[fridData.uin] or 0
        if 0 < lastTime and os.time() - lastTime < 60 or briefInfo then
          getglobal(fridUi:GetName() .. "Invited"):Show()
          getglobal(fridUi:GetName() .. "InviteBtn"):Hide()
        else
          getglobal(fridUi:GetName() .. "InviteBtn"):Show()
          getglobal(fridUi:GetName() .. "Invited"):Hide()
          getglobal(fridUi:GetName() .. "InviteBtn"):Enable()
          getglobal(fridUi:GetName() .. "InviteBtnNormal"):SetGray(false)
        end
        getglobal(fridUi:GetName() .. "Uin"):SetText(GetS(4714, getShortUin(fridData.uin or 0)))
      end
      if not fridData.is_online then
        getglobal(fridUi:GetName() .. "HeadIcon"):SetGray(true)
        getglobal(fridUi:GetName() .. "HeadFrameNormal"):SetGray(true)
        getglobal(fridUi:GetName() .. "InviteBtn"):Disable()
        getglobal(fridUi:GetName() .. "InviteBtn"):SetGray(true)
      else
        getglobal(fridUi:GetName() .. "HeadIcon"):SetGray(false)
        getglobal(fridUi:GetName() .. "HeadFrameNormal"):SetGray(false)
        getglobal(fridUi:GetName() .. "InviteBtn"):Enable()
        getglobal(fridUi:GetName() .. "InviteBtn"):SetGray(false)
      end
      if math.floor(fridData.l_recentInfo.version / 256) ~= math.floor(selfVer / 256) then
        getglobal(fridUi:GetName() .. "NotSameVersion"):Show()
        getglobal(fridUi:GetName() .. "InviteBtn"):Hide()
      else
        getglobal(fridUi:GetName() .. "NotSameVersion"):Hide()
      end
    else
      fridUi:Hide()
    end
  end
  local planeHight = #recentPlayer * 114
  if planeHight < 380 then
    planeHight = 380
  end
  getglobal("RoomInviteRecentPlayerBoxPlane"):SetSize(910, planeHight)
end

function UpdateRommQQFriendList()
  local friendUinList = GetQQFriendList()
  local t_OnLineFriends = {}
  local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
  for i = 1, #friendUinList do
    local uin = friendUinList[i]
    local fridData = GetQQFriendDataByUin(uin)
    if fridData and fridData.uin ~= 1000 and CheckFriendIsInRoom(fridData.uin) then
      local friendVer = math.floor(fridData.clt_ver / 256)
      if fridData.needpull or fridData.clt_ver > 5888 and friendVer == myVer then
        table.insert(t_OnLineFriends, fridData)
      end
    end
  end
  for i = 1, MaxFriends do
    local fridUi = getglobal("RoomInviteQQFriend" .. i)
    if i <= #t_OnLineFriends then
      local fridData = t_OnLineFriends[i]
      if fridData then
        fridUi:Show()
        fridUi:SetClientID(fridData.uin)
        if fridData.needpull == 1 then
          getglobal(fridUi:GetName() .. "Name"):SetText(FriendMgr:GetNullName())
          getglobal(fridUi:GetName() .. "HeadIcon"):SetTexture("items/hand.png")
          getglobal(fridUi:GetName() .. "InviteBtn"):Disable()
          getglobal(fridUi:GetName() .. "InviteBtnNormal"):SetGray(true)
        else
          UpdateFriendHeadButton(fridUi:GetName() .. "Head", fridData)
          local Name = getglobal(fridUi:GetName() .. "Name")
          local MiniNickname = ReplaceFilterString(fridData.name) or ""
          local QQNickName = ReplaceFilterString(fridData.QQNickName) or ""
          local MiniNicknameWidth = Name:GetTextExtentWidth(MiniNickname)
          local QQNickNameWidth = Name:GetTextExtentWidth(QQNickName)
          local BasicInfoNameWidth = Name:GetWidth()
          if BasicInfoNameWidth < MiniNicknameWidth + QQNickNameWidth then
            local sublen = 15
            if QQNickNameWidth > BasicInfoNameWidth / 2 then
              QQNickName = string.sub(QQNickName, 1, sublen) .. "..."
            end
          end
          Name:SetText(MiniNickname .. "(" .. QQNickName .. ")")
          if fridData.is_online then
            getglobal(fridUi:GetName() .. "QQInviteBtn"):Hide()
            getglobal(fridUi:GetName() .. "InviteBtn"):Show()
          else
            getglobal(fridUi:GetName() .. "InviteBtn"):Hide()
            getglobal(fridUi:GetName() .. "QQInviteBtn"):Show()
          end
        end
        getglobal(fridUi:GetName() .. "Uin"):SetText(GetS(4714, getShortUin(fridData.uin or 0)))
      end
    else
      fridUi:Hide()
    end
  end
  local planeHight = #friendUinList * 121
  if planeHight < 380 then
    planeHight = 380
  end
  getglobal("RoomInviteQQFriendBoxPlane"):SetSize(910, planeHight)
end

function RoomQQInviteFriendTemplateInviteBtn_OnClick()
  statisticsGameEvent(1802)
  local shareUrl = ""
  if ns_version.share_game_invite_link and ns_version.share_game_invite_link.url then
    shareUrl = ns_version.share_game_invite_link.url
  else
    print("ns_version.share_game_invite_link.url is null")
  end
  local pw = RoomInteractiveData.curRoomPW
  local hostUin = ClientCurGame:getHostUin()
  local shareRoomUrl = ""
  local csuin, csroomid = getRoomUinAndRoomID(GetCurrentCSRoomId())
  if csuin then
    hostUin = csuin
    shareRoomUrl = "&csroomid=" .. csroomid
    local room_info = RentPermitCtrl.rentRoomInfo
    if room_info.password == "" then
      pw = ""
    elseif tonumber(room_info.password) == 1 then
      pw = getglobal("CloudServerPassWordFramePasswordEdit"):GetText()
    else
      pw = room_info.password
    end
  elseif hostUin ~= AccountManager:getUin() then
    pw = ""
  end
  shareRoomUrl = "&hostuin=" .. hostUin .. shareRoomUrl
  SetShareScene("InvitePlayers")
  local title = GetS(9336)
  local text = GetS(9337, AccountManager:getNickName(), AccountManager:getUin())
  local wid
  if CurWorld then
    local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
    if worldDesc and worldDesc.realowneruin ~= nil and worldDesc.realowneruin ~= AccountManager:getUin() then
      wid = worldDesc.fromowid
    else
      wid = CurWorld:getOWID()
    end
  end
  shareUrl = shareUrl .. "?type=invite_offline_friend" .. shareRoomUrl .. "&pw=" .. pw .. "&myuin=" .. AccountManager:getUin() .. "&lang=" .. (get_game_lang() or "nil") .. "&apiid=" .. (GetClientInfo():GetAppId() or "nil") .. "&country=" .. (get_game_country() or "nil") .. "&ver=" .. (GetClientInfo():GetClientVersionStr() or "nil") .. "&nickname=" .. gFunc_urlEscape(AccountManager:getNickName())
  if wid then
    shareUrl = shareUrl .. "&owid=" .. wid
  end
  if isAndroidShouQ() then
    SdkManager:startMiniwShare("fx_qq", "", shareUrl, title, text)
  else
    SdkManager:startOnlineShare("fx_qq", "", shareUrl, title, text)
  end
  statisticsGameEventNew(1810, 1)
end

function FriendUIFrame_OnShow()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("FriendUIFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  if IsLobbyShown() then
    local roleView = getglobal("LobbyFrameRoleView")
    local player = GetPlayer2Model()
    if player == nil then
      return
    end
    roleView:stopEffect(1038, 0)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      roleView:detachActorBody(player)
    else
      player:detachUIModelView(roleView)
    end
  end
  SetArchiveDealMsg(false)
  if getglobal("MiniWorksFrame"):IsShown() then
    SetMiniWorksBoxsDealMsg(false)
  end
  local roomBtnNormal = getglobal("FriendUIFrameLeftRoomBtnNormal")
  local roomBtnPushedBG = getglobal("FriendUIFrameLeftRoomBtnPushedBG")
  if ClientCurGame and ClientCurGame:isInGame() and AccountManager:getMultiPlayer() ~= 0 then
    roomBtnNormal:SetGray(false)
    roomBtnPushedBG:SetGray(false)
  else
    roomBtnNormal:SetGray(true)
    roomBtnPushedBG:SetGray(true)
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    HideAllFrame("FriendUIFrame", true)
  end
end

function FriendUIFrameCloseBtn_OnClick()
  getglobal("FriendUIFrame"):Hide()
end

function FriendUIFrame_OnHide()
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("FriendUIFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  SetArchiveDealMsg(true)
  if getglobal("MiniWorksFrame"):IsShown() then
    SetMiniWorksBoxsDealMsg(true)
  end
  getglobal("FriendUIFrameLeftAttention"):Hide()
  getglobal("FriendUIFrameLeftFans"):Hide()
  getglobal("FriendUIFrameLeftSearch"):Hide()
  getglobal("FriendUIFrameRightDownAchive"):Hide()
  if IsLobbyShown() then
    local roleView = getglobal("LobbyFrameRoleView")
    local player = GetPlayer2Model()
    if player == nil then
      return
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      roleView:attachActorBody(player, 0, false)
    else
      player:attachUIModelView(roleView, 0, false)
    end
    roleView:playEffect(1038, 0)
    player:setScale(1.2)
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowMainFrame()
  end
  HideFAQ()
end

function FriendUIFrameLeftRoomBtn_OnClick()
  if RoomInteractiveData and RoomInteractiveData:IsSocialHallRoom() then
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() and AccountManager:getMultiPlayer() ~= 0 then
    getglobal("FriendUIFrame"):Hide()
    getglobal("RoomUIFrame"):Show()
  else
    ShowGameTips(GetS(3136), 3)
  end
end

function FriendUIFrameLeftMailBtn_OnClick()
end

function FriendUIFrameLeftEditUin_OnEnterPressed()
  FriendUIFrameLeftSearchBtn_OnClick()
end

function FriendUIFrameLeftSearchBtn_OnClick()
  local edit = getglobal("FriendUIFrameLeftEditUin")
  local uin = tonumber(edit:GetText())
  if uin == nil then
    ShowGameTips(GetS(3132), 3)
    return
  end
  if IsBuddy(uin) then
    ShowGameTips(GetS(38), 3)
    return
  end
  if uin == AccountManager:getUin() then
    ShowGameTips(GetS(3766), 3)
    return
  end
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(762), 3)
    return
  end
  DetachSearchModelView()
  if BuddyManager:requestBuddyWatch(uin) then
    SearchWatchUin = uin
  end
  edit:Clear()
end

function FriendUIFrameLeftTitleLeftBtn_OnClick()
  if getglobal("FriendUIFrameLeftFans"):IsShown() then
    getglobal("FriendUIFrameLeftFans"):Hide()
  end
  if not getglobal("FriendUIFrameLeftAttention"):IsShown() then
    getglobal("FriendUIFrameLeftAttention"):Show()
  end
end

function FriendUIFrameLeftTitleRightBtn_OnClick()
  if getglobal("FriendUIFrameLeftAttention"):IsShown() then
    getglobal("FriendUIFrameLeftAttention"):Hide()
  end
  if not getglobal("FriendUIFrameLeftFans"):IsShown() then
    getglobal("FriendUIFrameLeftFans"):Show()
  end
end

function FriendUIFrameLeftTitleSearchBtn_OnClick()
  getglobal("FriendUIFrameLeftSearch"):Hide()
  getglobal("FriendUIFrameLeftAttention"):Show()
end

function FriendUITitleBtn_OnClick()
end

CurSelectAttentionUin = 0
DelAttentionUin = 0
t_DelAttentionInfo = {}

function GetAttentionNum()
  local num = BuddyManager:getBuddyNum()
  if not BuddyManager:isBuddy(1000) then
    num = num + 1
  end
  return num
end

function Attention_OnLoad()
  Attention_AddGameEvent()
  for i = 1, FRIEND_NUM_MAX do
    local attention = getglobal("Attention" .. i)
    attention:SetPoint("top", "AttentionBoxPlane", "top", 0, 110 * (i - 1))
  end
end

function Attention_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.AddBuddySuccess, function(context)
    NewEventBridgeOldEvent(GameEventType.AddBuddySuccess, context)
    arg1 = GameEventType.AddBuddySuccess
    Attention_OnEvent()
  end)
end

function Attention_OnEvent()
  if arg1 == "GE_ADDBUDDY_SUCCESS" then
    local ge = GameEventQue:getCurEvent()
    if getglobal("LoadLoopFrame"):IsShown() then
      ShowLoadLoopFrame(false)
    end
    if ge.body.addBuddy.nickName ~= "" then
      ShowGameTips(GetS(64, ge.body.addBuddy.nickName), 3)
      BuddyManager:getOfflineChat()
      if getglobal("FriendUIFrameLeftAttention"):IsShown() then
        UpdateFriendUIFrameLeftTitleRich(1)
        UpdateAttentionList()
        if CurSelectAttentionUin == 0 then
          AttentionInit()
        end
      elseif getglobal("FriendUIFrameLeftSearch"):IsShown() then
        UpdateSearchAddBtnState()
      elseif getglobal("FriendUIFrameLeftFans"):IsShown() then
        UpdateFans2AddFriend(ge.body.addBuddy.uin)
      end
    else
      if getglobal("FriendUIFrameLeftAttention"):IsShown() then
        DelAttentionHandle(ge.body.addBuddy.uin)
      else
        for i = 1, #t_DelAttentionInfo do
          if t_DelAttentionInfo[i].Uin == uin then
            table.remove(t_DelAttentionInfo, i)
            break
          end
        end
      end
      UpdateChatRedTag()
    end
  end
end

function UpdateAttentionState(uin, online)
  for i = 1, FRIEND_NUM_MAX do
    if getglobal("Attention" .. i):GetClientUserData(0) == uin then
      local head = getglobal("Attention" .. i .. "Head")
      head:SetGray(not online)
    end
  end
end

function Attention_OnShow()
  BuddyManager:getOfflineChat()
  getglobal("AttentionBox"):resetOffsetPos()
  UpdateFriendUIFrameLeftTitleRich(1)
  UpdateAttentionList()
  UpdateChatRedTag()
  AttentionInit()
end

function UpdateFriendUIFrameLeftTitleRich(titleType)
  local leftBtn = getglobal("FriendUIFrameLeftTitleLeftBtn")
  local rightBtn = getglobal("FriendUIFrameLeftTitleRightBtn")
  local searchBtn = getglobal("FriendUIFrameLeftTitleSearchBtn")
  local titleRich = getglobal("FriendUIFrameLeftTitleName")
  local scale = UIFrameMgr:GetScreenScaleY()
  if titleType == 1 or titleType == 3 then
    local num = GetAttentionNum()
    local text = GetS(209) .. "(" .. num .. "/" .. FRIEND_NUM_MAX .. ")"
    getglobal("FriendUIFrameLeftTitleLeftBtnName"):SetText(text)
    num = AccountManager:getFansNum()
    text = GetS(210) .. "(" .. num .. ")"
    getglobal("FriendUIFrameLeftTitleRightBtnName"):SetText(text)
    searchBtn:Hide()
    leftBtn:Show()
    rightBtn:Show()
    if titleType == 1 then
      getglobal("FriendUIFrameLeftTitleRightBtnChecked"):Hide()
      getglobal("FriendUIFrameLeftTitleLeftBtnChecked"):Show()
    else
      getglobal("FriendUIFrameLeftTitleLeftBtnChecked"):Hide()
      getglobal("FriendUIFrameLeftTitleRightBtnChecked"):Show()
    end
  elseif titleType == 2 then
    local text = GetS(3198)
    getglobal("FriendUIFrameLeftTitleSearchBtnName"):SetText(text)
    rightBtn:Hide()
    leftBtn:Hide()
    searchBtn:Show()
  end
end

function AttentionInit()
  local num = GetAttentionNum()
  if 0 < num then
    getglobal("Attention1Checked"):Show()
    CurSelectAttentionUin = 1000
    if getglobal("FriendUIFrameRightDownAchive"):IsShown() then
      getglobal("FriendUIFrameRightDownAchive"):Hide()
    end
    getglobal("FriendUIFrameRight"):Show()
    local apiId = GetClientInfo():GetAppId()
    if apiId ~= 122 then
      getglobal("FriendUIFrameRightFAQInput"):Show()
    else
      getglobal("FriendUIFrameRightFAQInput"):Hide()
    end
    getglobal("FriendUIFrameRightChatInput"):Hide()
    UpdateFriendChatInfo()
    UpdateCaptainNoticeRedTag()
  else
    CurSelectAttentionUin = 0
    getglobal("FriendUIFrameRight"):Hide()
  end
end

function Attention_OnHide()
  HideAllAttentionCheck()
  if CurSelectAttentionUin > 0 then
    local roleView = getglobal("FriendUIFrameCenterRoleView")
    local player = GetOtherPlayer2Uin(CurSelectAttentionUin, 1)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      roleView:detachActorBody(player)
    else
      player:detachUIModelView(roleView)
    end
  end
  CurSelectAttentionUin = 0
  HideFAQ()
end

function UpdateAttentionList()
  local t_AttentionInfo = {}
  table.insert(t_AttentionInfo, {
    uin = 1000,
    headIndex = 1000,
    name = "\232\191\183\228\189\160\233\152\159\233\149\191",
    online = true
  })
  local num = BuddyManager:getBuddyNum()
  for i = 1, num do
    local buddyDetail = BuddyManager:getBuddyDetail(i - 1)
    if buddyDetail ~= nil and buddyDetail.uin ~= 1000 then
      local index = buddyDetail.model
      local skinModel = buddyDetail.skinid
      if 0 < skinModel then
        local skinDef = RoleSkinCsv:get(skinModel)
        if skinDef ~= nil then
          index = skinDef.Head
        end
      end
      local nickName = buddyDetail.nickname
      local vipInfo = buddyDetail.vipinfo
      table.insert(t_AttentionInfo, {
        uin = buddyDetail.uin,
        headIndex = index,
        name = nickName,
        vipInfo = vipInfo,
        online = buddyDetail.isonline
      })
    end
  end
  local AttentionBoxPlane = getglobal("AttentionBoxPlane")
  num = #t_AttentionInfo
  if 0 < num - 4 then
    AttentionBoxPlane:SetSize(415, 110 * num)
  else
    AttentionBoxPlane:SetSize(415, 511)
  end
  local tips = getglobal("FriendUIFrameLeftAttentionTips")
  local netState = GetClientInfo():getNetworkState()
  if num <= 0 then
    tips:Show()
    if netState == 0 then
      tips:SetText(GetS(3099))
    else
      tips:SetText(GetS(3100))
    end
  else
    tips:Hide()
  end
  for i = 1, FRIEND_NUM_MAX do
    local attention = getglobal("Attention" .. i)
    if num >= i then
      attention:Show()
      local head = getglobal(attention:GetName() .. "Head")
      local name = getglobal(attention:GetName() .. "Name")
      local uinFont = getglobal(attention:GetName() .. "Uin")
      local delBtn = getglobal(attention:GetName() .. "DelBtn")
      local uin = t_AttentionInfo[i].uin
      if uin == 1000 then
        delBtn:Hide()
      else
        delBtn:Show()
      end
      local vipinfo = t_AttentionInfo[i].vipInfo
      local uiVipIcon1 = getglobal(attention:GetName() .. "VipIcon1")
      local uiVipIcon2 = getglobal(attention:GetName() .. "VipIcon2")
      local vipDisp = UpdateVipIcons(vipinfo, uiVipIcon1, uiVipIcon2)
      name:SetPoint("topleft", attention:GetName(), "topleft", 102 + vipDisp.nextUiOffsetX, 22)
      head:SetTexture("ui/roleicons/" .. t_AttentionInfo[i].headIndex .. ".png")
      if t_AttentionInfo[i].online then
        head:SetGray(false)
      else
        head:SetGray(true)
      end
      name:SetText(t_AttentionInfo[i].name)
      uinFont:SetText(t_AttentionInfo[i].uin)
      delBtn:SetClientUserData(0, uin)
      attention:SetClientUserData(0, uin)
    else
      attention:SetClientUserData(0, 0)
      attention:Hide()
    end
  end
end

function AttentionBtn_OnClick()
  HideAllAttentionCheck()
  getglobal(this:GetName() .. "Checked"):Show()
  local uin = this:GetClientUserData(0)
  local roleView = getglobal("FriendUIFrameCenterRoleView")
  local player = GetOtherPlayer2Uin(CurSelectAttentionUin, 1)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    roleView:detachActorBody(player)
  else
    player:detachUIModelView(roleView)
  end
  CurSelectAttentionUin = uin
  player = GetOtherPlayer2Uin(CurSelectAttentionUin, 1)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    roleView:attachActorBody(player)
  else
    player:attachUIModelView(roleView)
  end
  roleView:stopEffect(1038, 0)
  player:setScale(1)
  UpdateFriendChatInfo()
  if not getglobal("FriendUIFrameRight"):IsShown() then
    getglobal("FriendUIFrameRight"):Show()
  end
  if uin == 1000 then
    local apiId = GetClientInfo():GetAppId()
    if apiId ~= 122 then
      getglobal("FriendUIFrameRightFAQInput"):Show()
    else
      getglobal("FriendUIFrameRightFAQInput"):Hide()
    end
    getglobal("FriendUIFrameRightChatInput"):Hide()
    UpdateCaptainNoticeRedTag()
  else
    getglobal("FriendUIFrameRightFAQInput"):Hide()
    getglobal("FriendUIFrameRightChatInput"):Show()
  end
end

function UpdateCaptainNoticeRedTag()
  if GetCaptainNoticeMaxCode() > NoticeMgr:getCaptainCode() then
    NoticeMgr:setCaptainCode(GetCaptainNoticeMaxCode())
    UpdateChatRedTag()
  end
end

function AttentionDelBtn_OnClick()
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(762), 3)
    return
  end
  local uin = this:GetClientUserData(0)
  MessageBox(1, GetS(36))
  local MessageBoxFrame = getglobal("MessageBoxFrame")
  MessageBoxFrame:SetClientUserData(0, uin)
  MessageBoxFrame:SetClientString("\229\136\160\233\153\164\229\165\189\229\143\139")
end

function DelAttentionHandle(uin)
  DetachPlayer2DelUin(uin)
  SelectDefaultAttention(uin)
  UpdateFriendUIFrameLeftTitleRich(1)
end

function DetachPlayer2DelUin(uin)
  local roleView = getglobal("FriendUIFrameCenterRoleView")
  local delPlayer
  for i = 1, #t_DelAttentionInfo do
    if t_DelAttentionInfo[i].Uin == uin then
      delPlayer = t_DelAttentionInfo[i].Player
      table.remove(t_DelAttentionInfo, i)
      break
    end
  end
  if delPlayer ~= nil and CurSelectAttentionUin == uin then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      roleView:detachActorBody(delPlayer)
    else
      delPlayer:detachUIModelView(roleView)
    end
  end
end

function SelectDefaultAttention(uin)
  HideAllAttentionCheck()
  UpdateAttentionList()
  if CurSelectAttentionUin == uin then
    AttentionInit()
  else
    local num = GetAttentionNum()
    for i = 1, num do
      local attention = getglobal("Attention" .. i)
      if attention:GetClientUserData(0) == CurSelectAttentionUin then
        getglobal("Attention" .. i .. "Checked"):Show()
      end
    end
  end
end

function HideAllAttentionCheck()
  for i = 1, FRIEND_NUM_MAX do
    local checked = getglobal("Attention" .. i .. "Checked")
    local hightLight = getglobal("Attention" .. i .. "HightLight")
    checked:Hide()
  end
end

CurSelectFansUin = 0

function Fans_OnLoad()
  for i = 1, FANS_NUM_MAX do
    local fans = getglobal("Fans" .. i)
    fans:SetPoint("top", "FansBoxPlane", "top", 0, 110 * (i - 1))
  end
end

function HideAllFansCheck()
  for i = 1, FANS_NUM_MAX do
    local checked = getglobal("Fans" .. i .. "Checked")
    checked:Hide()
  end
end

function FansAddBtn_OnClick()
  local uin = this:GetParentFrame():GetClientUserData(0)
  if IsBuddy(tonumber(uin)) then
    ShowGameTips(GetS(38), 3)
    return
  end
  if BuddyManager:getBuddyNum() >= FRIEND_NUM_MAX - 1 then
    ShowGameTips(GetS(39), 3)
    return
  end
  if BuddyManager:requestBuddyAttention(tonumber(uin)) then
    ShowLoadLoopFrame(true, "file:interactive -- func:FansAddBtn_OnClick")
  end
end

function UpdateFans2AddFriend(uin)
  if CurSelectFansUin > 0 then
    if CurSelectFansUin == uin then
      local player = GetOtherPlayer2Uin(CurSelectFansUin, 3)
      local roleView = getglobal("FriendUIFrameCenterRoleView")
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        roleView:detachActorBody(player)
      else
        player:detachUIModelView(roleView)
      end
    end
    AccountManager:removeFans(uin)
    SelectDefaultFans(uin)
    UpdateFriendUIFrameLeftTitleRich(3)
  end
end

function SelectDefaultFans(uin)
  HideAllFansCheck()
  UpdateFansInfo()
  if CurSelectFansUin == uin then
    FansInit()
  else
    local num = AccountManager:getFansMsgNum()
    for i = 1, num do
      local fans = getglobal("Fans" .. i)
      if fans:GetClientUserData(0) == CurSelectFansUin then
        getglobal("Fans" .. i .. "Checked"):Show()
      end
    end
  end
end

function FansBtn_OnClick()
  HideAllFansCheck()
  local checked = getglobal(this:GetName() .. "Checked")
  checked:Show()
  local uin = this:GetClientUserData(0)
  local roleView = getglobal("FriendUIFrameCenterRoleView")
  local player = GetOtherPlayer2Uin(CurSelectFansUin, 3)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    roleView:detachActorBody(player)
  else
    player:detachUIModelView(roleView)
  end
  CurSelectFansUin = uin
  player = GetOtherPlayer2Uin(CurSelectFansUin, 3)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    roleView:attachActorBody(player)
  else
    player:attachUIModelView(roleView)
  end
  roleView:stopEffect(1038, 0)
  player:setScale(1)
  if not getglobal("FriendUIFrameRight"):IsShown() then
    getglobal("FriendUIFrameRight"):Show()
  end
  UpdateFriendChatInfo()
end

function Fans_OnShow()
  getglobal("FriendUIFrameRightFAQInput"):Hide()
  getglobal("FriendUIFrameRightChatInput"):Show()
  BuddyManager:getOfflineChat()
  getglobal("FansBox"):resetOffsetPos()
  UpdateFriendUIFrameLeftTitleRich(3)
  UpdateFansInfo()
  FansInit()
  UpdateChatRedTag()
end

function FansInit()
  local num = AccountManager:getFansMsgNum()
  if 0 < num then
    local checked = getglobal("Fans1Checked")
    checked:Show()
    CurSelectFansUin = getglobal("Fans1"):GetClientUserData(0)
    if getglobal("FriendUIFrameRightDownAchive"):IsShown() then
      getglobal("FriendUIFrameRightDownAchive"):Hide()
    end
    getglobal("FriendUIFrameRight"):Show()
    UpdateFriendChatInfo()
    local player = GetOtherPlayer2Uin(CurSelectFansUin, 3)
    local roleView = getglobal("FriendUIFrameCenterRoleView")
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      roleView:attachActorBody(player)
    else
      player:attachUIModelView(roleView)
    end
    roleView:stopEffect(1038, 0)
    player:setScale(1)
  else
    CurSelectFansUin = 0
    getglobal("FriendUIFrameRight"):Hide()
  end
end

function Fans_OnHide()
  HideAllFansCheck()
  if CurSelectFansUin > 0 then
    local roleView = getglobal("FriendUIFrameCenterRoleView")
    local player = GetOtherPlayer2Uin(CurSelectFansUin, 3)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      roleView:detachActorBody(player)
    else
      player:detachUIModelView(roleView)
    end
  end
  CurSelectFansUin = 0
end

function UpdateFansInfo()
  local plane = getglobal("FansBoxPlane")
  local num = AccountManager:getFansMsgNum()
  if num - 4 > 0 then
    plane:SetSize(415, 110 * num)
  else
    plane:SetSize(415, 511)
  end
  for i = 1, FANS_NUM_MAX do
    local fans = getglobal("Fans" .. i)
    if num >= i then
      fans:Show()
      local head = getglobal(fans:GetName() .. "Head")
      local name = getglobal(fans:GetName() .. "Name")
      local uinFont = getglobal(fans:GetName() .. "Uin")
      local fansInfo = AccountManager:getFansInfo(i - 1)
      if fansInfo ~= nil then
        local headIndex = fansInfo.model
        local skinModel = fansInfo.skin
        if 0 < skinModel then
          local skinDef = RoleSkinCsv:get(skinModel)
          if skinDef ~= nil then
            headIndex = skinDef.Head
          end
        end
        local uiVipIcon1 = getglobal(fans:GetName() .. "VipIcon1")
        local uiVipIcon2 = getglobal(fans:GetName() .. "VipIcon2")
        local vipDisp = UpdateVipIcons(fansInfo.vipinfo, uiVipIcon1, uiVipIcon2)
        name:SetPoint("topleft", fans:GetName(), "topleft", 102 + vipDisp.nextUiOffsetX, 22)
        head:SetTexture("ui/roleicons/" .. headIndex .. ".png")
        name:SetText(fansInfo.nickname)
        uinFont:SetText(fansInfo.uin)
        fans:SetClientUserData(0, fansInfo.uin)
      end
    else
      fans:Hide()
    end
  end
end

function Search_OnLoad()
end

function Search_OnEvent()
end

function Search_OnShow()
  UpdateFriendUIFrameLeftTitleRich(2)
  getglobal("FriendUIFrameRight"):Hide()
end

function UpdateSearchInfo()
  local buddyInfo = BuddyManager:getWatchBuddyInfo()
  if buddyInfo == nil then
    return
  end
  local headIcon = getglobal("FriendUIFrameLeftSearchResultBtnHead")
  local name = getglobal("FriendUIFrameLeftSearchResultBtnName")
  local uin = getglobal("FriendUIFrameLeftSearchResultBtnUin")
  local headIndex = buddyInfo:getModel()
  local skinModel = buddyInfo:getSkinMode()
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      headIndex = skinDef.Head
    end
  end
  headIcon:SetTexture("ui/roleicons/" .. headIndex .. ".png")
  name:SetText(buddyInfo:getNickName())
  uin:SetText(buddyInfo:getUin())
  local roleView = getglobal("FriendUIFrameCenterRoleView")
  local player = GetOtherPlayer2Uin(buddyInfo:getUin(), 2)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    roleView:attachActorBody(player)
  else
    player:attachUIModelView(roleView)
  end
  roleView:stopEffect(1038, 0)
  player:setScale(1)
  UpdateSearchAddBtnState()
end

function UpdateSearchAddBtnState()
  local buddyInfo = BuddyManager:getWatchBuddyInfo()
  if buddyInfo == nil then
    return
  end
  local uin = buddyInfo:getUin()
  if IsBuddy(tonumber(uin)) then
    getglobal("FriendUIFrameLeftSearchResultBtnAddBtn"):Disable()
    getglobal("FriendUIFrameLeftSearchResultBtnAddBtnNormal"):SetGray(true)
    AccountManager:removeFans(tonumber(uin))
  else
    getglobal("FriendUIFrameLeftSearchResultBtnAddBtn"):Enable()
    getglobal("FriendUIFrameLeftSearchResultBtnAddBtnNormal"):SetGray(false)
  end
end

function SearchAddBtn_OnClick()
  local buddyInfo = BuddyManager:getWatchBuddyInfo()
  if buddyInfo == nil then
    return
  end
  local uin = buddyInfo:getUin()
  if IsBuddy(tonumber(uin)) then
    ShowGameTips(GetS(38), 3)
    return
  end
  if BuddyManager:getBuddyNum() >= FRIEND_NUM_MAX - 1 then
    ShowGameTips(GetS(39), 3)
    return
  end
  if BuddyManager:requestBuddyAttention(tonumber(uin)) then
    ShowLoadLoopFrame(true, "file:interactive -- func:SearchAddBtn_OnClick")
  end
end

function Search_OnHide()
  DetachSearchModelView()
  ClearDownAchive()
end

function DetachSearchModelView()
  local buddyInfo = BuddyManager:getWatchBuddyInfo()
  if buddyInfo ~= nil then
    local roleView = getglobal("FriendUIFrameCenterRoleView")
    local player = GetOtherPlayer2Uin(buddyInfo:getUin(), 2)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      roleView:detachActorBody(player)
    else
      player:detachUIModelView(roleView)
    end
  end
end

function FriendUIFrameRight_OnLoad()
  local t_TypeSid = {
    3519,
    3520,
    3521
  }
  for i = 1, #t_TypeSid do
    local btn = getglobal("FriendUIFrameRightFAQInputTypeBtn" .. i)
    btn:SetPoint("left", "FriendUIFrameRightFAQInput", "left", 8 + (i - 1) * 226, 0)
    local name = getglobal(btn:GetName() .. "Name")
    name:SetText(GetS(t_TypeSid[i]))
  end
  for i = 1, 5 do
    for j = 1, 2 do
      local index = 2 * (i - 1) + j
      local btn = getglobal("FriendUIFrameRightFAQInputShortcutBtn" .. index)
      btn:SetPoint("topleft", "FriendUIFrameRightFAQInputShortcut", "topleft", (j - 1) * 306 + 20, (i - 1) * 56 + 19)
    end
  end
end

function FriendUIFrameRight_OnShow()
  local apiId = GetClientInfo():GetAppId()
  if apiId == 3 or apiId == 34 then
    getglobal("FriendUIFrameRightFAQInputTypeBtn2"):Hide()
  end
end

function FriendUIFrameRightChatEdit_OnFocusLost()
  if GetClientInfo():isMobile() then
    SendFriendUIFrameRightChat()
  end
end

function FriendUIFrameRightChatEdit_OnEnterPressed()
  SendFriendUIFrameRightChat()
end

function SendFriendUIFrameRightChat()
  local content = getglobal("FriendUIFrameRightChatInputChatEdit"):GetText()
  if content == nil or content == "" then
    return
  end
  if CheckFilterString(content) then
    return
  end
  getglobal("FriendUIFrameRightChatInputChatEdit"):Clear()
  local uin = 0
  if getglobal("FriendUIFrameLeftAttention"):IsShown() then
    uin = CurSelectAttentionUin
  elseif getglobal("FriendUIFrameLeftFans"):IsShown() then
    uin = CurSelectFansUin
  end
  if uin ~= 0 then
    content = content .. [[
#n

]]
    GamePrivateChat(content, uin)
    local time = "(" .. os.date("%Y", os.time()) .. "-" .. os.date("%m", os.time()) .. "-" .. os.date("%d", os.time()) .. " " .. os.date("%X", os.time()) .. ")"
    content = AccountManager:getBlueVipIconStr(AccountManager:getUin()) .. "#c00ff00" .. AccountManager:getNickName() .. time .. ":#n\n" .. content
    AccountManager:addMyChat(uin, content)
    UpdateFrientChatBox()
  end
end

function GamePrivateChat(content, uin)
  AccountManager:buddyNotifyChat(content, uin)
end

function UpdateFriendChatInfo()
  if getglobal("FriendUIFrameLeftAttention"):IsShown() and CurSelectAttentionUin ~= 0 then
    BuddyManager:removeNewChatUin(CurSelectAttentionUin)
    UpdateChatRedTag()
  end
  if getglobal("FriendUIFrameLeftFans"):IsShown() and CurSelectFansUin ~= 0 then
    BuddyManager:removeNewChatUin(CurSelectFansUin)
    UpdateChatRedTag()
  end
  UpdateFrientChatBox()
end

local FAQ_Type = 1

function FAQBtn_OnClick()
  getglobal("FriendUIFrameRightFAQInputShortcut"):Hide()
  local content = this:GetClientString() .. "#n#r\n"
  content = "#cf4b222" .. GetS(3522) .. ":#n " .. content
  AccountManager:addMyChat(1000, content)
  UpdateFrientChatBox()
end

function FAQTypeBtn_OnClick()
  local type = this:GetClientID()
  if getglobal("FriendUIFrameRightFAQInputShortcut"):IsShown() and type == FAQ_Type then
    getglobal("FriendUIFrameRightFAQInputShortcut"):Hide()
  else
    FAQ_Type = type
    if ns_advert.server_fqa then
      UpdateFAQ()
    else
      WWW_file_getFQA(UpdateFAQ)
      ShowLoadLoopFrame(true, "file:interactive -- func:FAQTypeBtn_OnClick")
    end
  end
end

function UpdateFAQ()
  if getglobal("LoadLoopFrame"):IsShown() then
    ShowLoadLoopFrame(false)
  end
  if getglobal("FriendUIFrameLeftAttention"):IsShown() and CurSelectAttentionUin == 1000 then
    if #ns_advert.server_fqa > 0 then
      local type = this:GetClientID()
      local t = ns_advert.server_fqa[FAQ_Type]
      for i = 1, 10 do
        local btn = getglobal("FriendUIFrameRightFAQInputShortcutBtn" .. i)
        if i <= #t then
          btn:Show()
          local name = getglobal(btn:GetName() .. "Name")
          name:SetText(t[i].q)
          btn:SetClientString(t[i].a)
        else
          btn:Hide()
        end
      end
      getglobal("FriendUIFrameRightFAQInputShortcut"):Show()
      getglobal("FriendUIFrameRightFAQInputShortcutArrow"):SetPoint("topleft", "FriendUIFrameRightFAQInputShortcut", "bottomleft", 45 + (FAQ_Type - 1) * 226, -3)
    else
      ShowGameTips("\230\139\137\229\143\150\233\148\153\232\175\175", 3)
    end
  end
end

function FriendUIFrameRightFAQInput_OnHide()
  HideFAQ()
end

function HideFAQ()
  if getglobal("LoadLoopFrame"):IsShown() then
    ShowLoadLoopFrame(false)
  end
  getglobal("FriendUIFrameRightFAQInputShortcut"):Hide()
end

function UpdateCaptainNotice()
  local code = NoticeMgr:getCaptainCode()
  if ns_advert.server_config and ns_advert.server_config.msg1000 then
    for i = 1, #ns_advert.server_config.msg1000 do
      if code < ns_advert.server_config.msg1000[i].id then
        local content = ns_advert.server_config.msg1000[i].txt .. "#n#r\n"
        content = "#cf4b222" .. GetS(3522) .. ":#n " .. content
        AccountManager:addMyChat(1000, content)
      end
    end
  end
end

function GetCaptainNoticeMaxCode()
  if ns_advert and ns_advert.server_config and ns_advert.server_config.msg1000 then
  else
    return 0
  end
  local noticeCode = 1
  for i = 1, #ns_advert.server_config.msg1000 do
    if noticeCode < ns_advert.server_config.msg1000[i].id then
      noticeCode = ns_advert.server_config.msg1000[i].id
    end
  end
  return noticeCode
end

function FriendUIFrameRightChat_OnLoad()
  this:setUpdateTime(3)
  FriendUIFrameRightChat_AddGameEvent()
end

function FriendUIFrameRightChat_OnUpdate()
  BuddyManager:getOfflineChat()
end

function FriendUIFrameRightChat_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.OfflineChat, function(context)
    NewEventBridgeOldEvent(GameEventType.OfflineChat, context)
    arg1 = GameEventType.OfflineChat
    FriendUIFrameRightChat_OnEvent()
  end)
end

function FriendUIFrameRightChat_OnEvent()
  if arg1 == "GE_OFFLINE_CHAT" then
    if getglobal("FriendUIFrameRightChat"):IsShown() then
      UpdateFrientChatBox()
      if getglobal("FriendUIFrameLeftAttention"):IsShown() and CurSelectAttentionUin ~= 0 then
        BuddyManager:removeNewChatUin(CurSelectAttentionUin)
      end
      if getglobal("FriendUIFrameLeftFans"):IsShown() and CurSelectFansUin ~= 0 then
        BuddyManager:removeNewChatUin(CurSelectFansUin)
      end
    end
    UpdateChatRedTag()
  end
end

function UpdateChatRedTag()
end

function FriendUIFrameRightChat_OnShow()
  local chatEditBkg = getglobal("FriendUIFrameRightChatInputChatEditBkg")
  local chatEdit = getglobal("FriendUIFrameRightChatInputChatEdit")
  local downAchiveTitle = getglobal("FriendUIFrameRightDownAchiveTitle")
  chatEditBkg:Show()
  chatEdit:Show()
  downAchiveTitle:Hide()
end

function UpdateFrientChatBox()
  local uin = 0
  if getglobal("FriendUIFrameLeftAttention"):IsShown() then
    uin = CurSelectAttentionUin
  elseif getglobal("FriendUIFrameLeftFans"):IsShown() then
    uin = CurSelectFansUin
  end
  local text = BuddyManager:getFriendChat(uin)
  local chatRich = getglobal("FriendChatBoxContent")
  chatRich:SetText(text, 255, 255, 255)
  local lines = chatRich:GetTextLines()
  if lines <= 16 then
    getglobal("FriendChatBoxPlane"):SetSize(640, 500)
    getglobal("FriendChatBoxContent"):SetSize(640, 500)
  else
    getglobal("FriendChatBoxPlane"):SetSize(640, 500 + (lines - 16) * 31)
    getglobal("FriendChatBoxContent"):SetSize(640, 500 + (lines - 16) * 31)
  end
  getglobal("FriendChatBoxPlane"):SetPoint("bottom", "FriendChatBox", "bottom", 0, 0)
  if lines <= 16 then
    getglobal("FriendChatBox"):setCurOffsetY(0)
  else
    getglobal("FriendChatBox"):setCurOffsetY(-(lines - 16) * 31)
  end
end

function FriendUIFrameRightChatFlowerBtn_OnClick()
end

function FriendUIFrameRightChatInviteBtn_OnClick()
end

local FRIEND_ACHIVE_MAX = 10
local CurSelectAchiveIndex = 0
local t_friendShareAchiveList = {}

function SetCurFriendAchiveInfo(uin)
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(762), 3)
    return
  end
  if BuddyManager:requestBuddyWatch(uin) and not getglobal("FriendUIFrameRightDownAchive"):IsShown() then
    getglobal("FriendUIFrameRightDownAchive"):Show()
  end
end

function FriendUIFrameRightDownAchive_OnLoad()
  FriendUIFrameRightDownAchive_AddGameEvent()
  for i = 1, FRIEND_ACHIVE_MAX do
    local attention = getglobal("Achive" .. i)
    attention:SetPoint("topleft", "DownAchiveBoxPlane", "topleft", 0, 8 + 100 * (i - 1))
  end
end

function FriendUIFrameRightDownAchive_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.WatchBuddySuccess, function(context)
    NewEventBridgeOldEvent(GameEventType.WatchBuddySuccess, context)
    arg1 = GameEventType.WatchBuddySuccess
    FriendUIFrameRightDownAchive_OnEvent()
  end)
end

function FriendUIFrameRightDownAchive_OnEvent()
  if arg1 == "GE_WATCHBUDDY_SUCCESS" then
    if getglobal("LoadLoopFrame"):IsShown() then
      ShowLoadLoopFrame(false)
    end
    UpdateFriendShareAchiveList()
    local tips = getglobal("FriendUIFrameRightDownAchiveTips")
    if #t_friendShareAchiveList <= 0 then
      tips:Show()
      tips:SetText(GetS(3125))
    else
      tips:Hide()
    end
    if CurSelectAchiveIndex == 0 then
      CurSelectAchiveIndex = 1
    end
    if not getglobal("FriendUIFrame"):IsShown() then
      getglobal("FriendUIFrame"):Show()
    end
    local buddyInfo = BuddyManager:getWatchBuddyInfo()
    print("kekeke GE_WATCHBUDDY_SUCCESS", buddyInfo, SearchWatchUin)
    if buddyInfo == nil then
      return
    end
    local searchFrame = getglobal("FriendUIFrameLeftSearch")
    if buddyInfo:getUin() == SearchWatchUin then
      SearchWatchUin = 0
      if not searchFrame:IsShown() then
        if getglobal("FriendUIFrameLeftAttention"):IsShown() then
          getglobal("FriendUIFrameLeftAttention"):Hide()
        elseif getglobal("FriendUIFrameLeftFans"):IsShown() then
          getglobal("FriendUIFrameLeftFans"):Hide()
        end
        searchFrame:Show()
      end
      UpdateSearchInfo()
    end
  end
end

function UpdateCheckAchive()
  for i = 1, FRIEND_ACHIVE_MAX do
    local check = getglobal("Achive" .. i .. "Checked")
    if i == CurSelectAchiveIndex then
      check:Show()
    else
      check:Hide()
    end
  end
end

function UpdateFriendShareAchiveList()
  t_friendShareAchiveList = {}
  local buddyInfo = BuddyManager:getWatchBuddyInfo()
  if buddyInfo == nil then
    return
  end
  for i = 1, buddyInfo:getWorldNum() do
    local worldDesc = buddyInfo:getWorldDesc(i - 1)
    if worldDesc ~= nil and worldDesc.open == 1 then
      table.insert(t_friendShareAchiveList, worldDesc)
    end
  end
end

function FriendUIFrameRightDownAchive_OnShow()
  local chatEditBkg = getglobal("FriendUIFrameRightChatInputChatEditBkg")
  local chatEdit = getglobal("FriendUIFrameRightChatInputChatEdit")
  local downAchiveTitle = getglobal("FriendUIFrameRightDownAchiveTitle")
  chatEditBkg:Hide()
  chatEdit:Hide()
  downAchiveTitle:Show()
  if not getglobal("FriendUIFrameRightDownAchiveChatBtn"):IsShown() then
    getglobal("FriendUIFrameRightDownAchiveChatBtn"):Show()
  end
  UpdateFriendShareAchiveList()
  getglobal("FriendUIFrameRightDownAchiveTips"):Hide()
  UpdateDownAchive()
end

function UpdateDownAchive()
  local DownAchiveBoxPlane = getglobal("DownAchiveBoxPlane")
  local achiveNum = #t_friendShareAchiveList
  if achiveNum - 3 > 0 then
    DownAchiveBoxPlane:SetSize(275, 303 + 100 * (achiveNum - 3))
  else
    DownAchiveBoxPlane:SetSize(344, 303)
  end
  for i = 1, FRIEND_ACHIVE_MAX do
    local achive = getglobal("Achive" .. i)
    if achiveNum >= i then
      achive:Show()
      local gameModel = getglobal(achive:GetName() .. "GameModel")
      local name = getglobal(achive:GetName() .. "Name")
      local worldDesc = t_friendShareAchiveList[i]
      if worldDesc.owtype == 0 then
        gameModel:SetTexUV(822, 84, 76, 76)
      elseif worldDesc.owtype == 1 then
        gameModel:SetTexUV(901, 84, 76, 76)
      end
      name:SetText(worldDesc.owname)
      achive:SetClientUserData(0, i)
    else
      achive:Hide()
    end
  end
  UpdateDownAchiveInfo()
end

function UpdateDownAchiveInfo()
  local achiveNum = #t_friendShareAchiveList
  local achiveInfo = getglobal("FriendUIFrameRightDownAchiveAchiveInfo")
  if achiveNum <= 0 then
    achiveInfo:Hide()
  elseif achiveNum >= CurSelectAchiveIndex then
    achiveInfo:Show()
    local gameModel = getglobal(achiveInfo:GetName() .. "GameModel")
    local fileSize = getglobal(achiveInfo:GetName() .. "FileSize")
    local downNum = getglobal(achiveInfo:GetName() .. "DownNum")
    local desc = getglobal(achiveInfo:GetName() .. "Desc")
    local version = getglobal(achiveInfo:GetName() .. "Version")
    local grade = getglobal(achiveInfo:GetName() .. "Grade")
    local tagIcon = getglobal(achiveInfo:GetName() .. "TagIcon")
    local tag = getglobal(achiveInfo:GetName() .. "Tag")
    local worldDesc = t_friendShareAchiveList[CurSelectAchiveIndex]
    if worldDesc == nil then
      return
    end
    SetGameModelIcon(gameModel, worldDesc.owtype)
    fileSize:SetText(string.format("%0.2f", worldDesc.fileSize / 1048576) .. "M")
    downNum:SetText(GetS(3123) .. "#cffff00" .. worldDesc.downloadNum .. "#n" .. GetS(502), 255, 255, 255)
    if worldDesc.memo ~= "" then
      desc:SetText(GetS(3015) .. worldDesc.memo, 255, 255, 255)
    else
      desc:SetText(GetS(178), 255, 255, 255)
    end
    if hasUpdate2ShareVersion(worldDesc.owid, worldDesc.shareVersion) then
      version:SetText(GetS(503), 255, 255, 255)
    else
      version:Clear()
    end
    SetArchiveGradeUI(grade, worldDesc.creditfloat)
    local gameLabel = worldDesc.gameLabel
    if gameLabel == 0 then
      gameLabel = GetLabel2Owtype(worldDesc.owtype)
    end
    SetRoomTag(tagIcon, tag, gameLabel)
  else
    achiveInfo:Hide()
  end
end

function FriendUIFrameRightDownAchive_OnHide()
  ShowLoadLoopFrame(false)
  ClearDownAchive()
end

function ClearDownAchive()
  getglobal("DownAchiveBox"):resetOffsetPos()
  getglobal("FriendUIFrameRightDownAchiveAchiveInfo"):Hide()
  for i = 1, FRIEND_ACHIVE_MAX do
    local achive = getglobal("Achive" .. i)
    achive:Hide()
  end
  t_friendShareAchiveList = {}
  BuddyManager:ClearWatchBuddy()
end

function FriendUIFrameRightDownChatBtn_OnClick()
  getglobal("FriendUIFrameRightDownAchive"):Hide()
  getglobal("FriendUIFrameRightChat"):Show()
end

function AchiveBtnTemplate_OnClick()
  CurSelectAchiveIndex = this:GetClientUserData(0)
  UpdateCheckAchive()
  UpdateDownAchiveInfo()
end

function RoomUIFrameAchiveInfoDownBtn_OnClick()
  if getglobal("LoadLoopFrame"):IsShown() then
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(43), 3)
    return
  end
  if GetDownArchiveNum() >= DownArchiveMaxNum() then
    MessageBox(5, GetS(28))
    getglobal("MessageBoxFrame"):SetClientString("\228\184\139\232\189\189\229\173\152\230\161\163\230\187\161")
    return
  end
  if map.worldtype == 9 and GetDownArchiveNum() >= DownArchiveMaxNum() then
    MessageBox(5, GetS(7571))
    getglobal("MessageBoxFrame"):SetClientString("\228\184\139\232\189\189\229\173\152\230\161\163\230\187\161")
    return
  end
  local netState = GetClientInfo():getNetworkState()
  if netState == 0 then
    ShowGameTips(GetS(19), 3)
  elseif netState == 2 then
    MessageBox(11, GetS(21))
    getglobal("MessageBoxFrame"):SetClientString("\228\184\139\232\189\189\229\156\176\229\155\190\231\189\145\231\187\156\230\143\144\231\164\186")
  else
    AttentionDownAchive()
  end
end

function AttentionDownAchive()
end

function RoomBlacklistView_OnClick()
  if RentPermitCtrl:ShowRentBlacklistPanel() then
    return
  end
  IsRoomBlacklistView = true
  getglobal("FriendFrame"):Show()
  getglobal("RoomUIFrame"):Hide()
  FriendSwitchTabs(6)
end

function RoomUIHelpFrame_OnLoad(name)
  if name == "RoomUIFrameHelpBtn" then
    getglobal("RoomUIHelpBoxContent"):SetText(GetS(1527), 61, 69, 70)
  elseif ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    getglobal("RoomUIHelpBoxContent"):SetText(GetS(9716), 61, 69, 70)
  else
    getglobal("RoomUIHelpBoxContent"):SetText(GetS(9658), 61, 69, 70)
  end
end

function RoomUIHelpFrame_OnShow()
  local lines = getglobal("RoomUIHelpBoxContent"):GetTextLines()
  if lines <= 16 then
    getglobal("RoomUIHelpBoxPlane"):SetSize(890, 417)
    getglobal("RoomUIHelpBoxContent"):SetSize(890, 417)
  else
    getglobal("RoomUIHelpBoxPlane"):SetSize(890, 417 + (lines - 16) * 30)
    getglobal("RoomUIHelpBoxContent"):SetSize(890, 417 + (lines - 16) * 30)
  end
end

function RoomUIHelpFrameClose_OnClick()
  getglobal("RoomUIHelpFrame"):Hide()
end

function ChangePermitSwitchBtn(uin, IsCS)
  local t_playerPermit = {
    CS_PERMIT_DESTROY_BLOCK,
    CS_PERMIT_PLACE_BLOCK,
    CS_PERMIT_USE_ITEM,
    CS_PERMIT_PICK_ITEM,
    CS_PERMIT_ATTACK_TARGET,
    CS_PERMIT_ATTACK_LIVES
  }
  local isChanged = false
  for _, v in ipairs(t_playerPermit) do
    if not IsCS and PermitsCallModuleScript("getPlayerPermits", uin, v) ~= PermitsCallModuleScript("getPlayerPermits", 0, v) then
      isChanged = true
      break
    end
    if IsCS and PermitsCallModuleScript("getCSPlayerPermits", uin, v) ~= PermitsCallModuleScript("getCSPlayerPermits", 0, v) then
      isChanged = true
      break
    end
  end
  if RentPermitsMgr:GetPermitValue(uin, CS_PERMIT_OPERATE_CLEAR) == 0 then
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtnNormal"):SetTextureTemplate("TemplateBkg23")
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtnPushedBG"):SetTextureTemplate("TemplateBkg23")
  else
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtnNormal"):SetTextureTemplate("TemplateBkg24")
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtnPushedBG"):SetTextureTemplate("TemplateBkg24")
  end
end

function CLoudServerOptionUpdata(uin)
  ChangePermitSwitchBtn(uin, true)
  local authority = PermitsCallModuleScript("getCSAuthority", uin)
  local myAuthority = PermitsCallModuleScript("getCSAuthority", AccountManager:getUin())
  getglobal("RoomUIFrameFuncOptionPermitSwitchBtn"):SetClientUserData(0, uin)
  getglobal("RoomUIFrameFuncOptionCSAuthority"):SetClientUserData(0, uin)
  getglobal("RoomUIFrameFuncOptionPermitSwitchBtnName"):SetText(GetS(9613))
  if uin ~= AccountManager:getUin() and authority.Type > CS_AUTHORITY_NULL and authority.Type < CS_AUTHORITY_NORMAL_MEMBER and myAuthority.Type ~= CS_AUTHORITY_ROOM_OWNER or uin == AccountManager:getUin() and myAuthority.Type == CS_AUTHORITY_NULL then
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtn"):Disable()
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtnName"):SetTextColor(55, 54, 50)
  else
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtnNormal"):SetGray(false)
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtn"):Enable()
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtnName"):SetTextColor(51, 55, 55)
  end
  if uin == AccountManager:getUin() and uin == GetGameInfo():GetCurrentRentRoomUin() or myAuthority.Type == CS_AUTHORITY_NORMAL_MEMBER or authority.Type > CS_AUTHORITY_NULL and authority.Type < CS_AUTHORITY_NORMAL_MEMBER and myAuthority.Type ~= CS_AUTHORITY_ROOM_OWNER or authority.Type == CS_AUTHORITY_ROOM_OWNER and uin ~= AccountManager:getUin() then
    getglobal("RoomUIFrameFuncOptionAdjustTeamBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionAdjustTeamBtn"):Disable()
    getglobal("RoomUIFrameFuncOptionAdjustTeamBtnName"):SetTextColor(55, 54, 50)
    getglobal("RoomUIFrameFuncOptionKickBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionKickBtn"):Disable()
    getglobal("RoomUIFrameFuncOptionKickBtnName"):SetTextColor(55, 54, 50)
    getglobal("RoomUIFrameFuncOptionAddBlackBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionAddBlackBtn"):Disable()
  else
    if PermitsCallModuleScript("getBits", myAuthority.Flag, WorldAuthorityConfig.AuthorityType.ChangeTeam) == 1 and ClientCurGame:getGameStage() == 1 then
      UpdateFunctionAdjustTeam()
    end
    if PermitsCallModuleScript("getBits", myAuthority.Flag, WorldAuthorityConfig.AuthorityType.KickOut) == 1 and uin ~= AccountManager:getUin() then
      getglobal("RoomUIFrameFuncOptionKickBtnNormal"):SetGray(false)
      getglobal("RoomUIFrameFuncOptionKickBtn"):Enable()
      getglobal("RoomUIFrameFuncOptionKickBtnName"):SetTextColor(55, 51, 51)
    end
    if PermitsCallModuleScript("getBits", myAuthority.Flag, WorldAuthorityConfig.AuthorityType.BlackList) == 1 and uin ~= AccountManager:getUin() then
      getglobal("RoomUIFrameFuncOptionAddBlackBtnNormal"):SetGray(false)
      getglobal("RoomUIFrameFuncOptionAddBlackBtn"):Enable()
      getglobal("RoomUIFrameFuncOptionAddBlackBtnName"):SetTextColor(55, 51, 51)
    end
  end
  if uin ~= AccountManager:getUin() then
    getglobal("RoomUIFrameFuncOptionReportBtnNormal"):SetGray(false)
    getglobal("RoomUIFrameFuncOptionReportBtn"):Enable()
    getglobal("RoomUIFrameFuncOptionReportBtnName"):SetTextColor(55, 51, 51)
  else
    getglobal("RoomUIFrameFuncOptionReportBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionReportBtn"):Disable()
    getglobal("RoomUIFrameFuncOptionReportBtnName"):SetTextColor(55, 54, 50)
  end
  return true
end

function NormalWorldOptionUpdate(uin)
  if not uin then
    return
  end
  getglobal("RoomUIFrameFuncOptionPermitSwitchBtn"):SetClientUserData(0, uin)
  getglobal("RoomUIFrameFuncOptionCSAuthority"):SetClientUserData(0, uin)
  getglobal("RoomUIFrameFuncOptionPermitSwitchBtnName"):SetText(GetS(9613))
  ChangePermitSwitchBtn(uin)
  if (uin == AccountManager:getUin() or IsRoomOwner()) and not IsInHomeLandMap() then
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtnNormal"):SetGray(false)
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtn"):Enable()
  else
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionPermitSwitchBtn"):Disable()
  end
  if IsRoomOwner() and ClientCurGame:getGameStage() == 1 then
    UpdateFunctionAdjustTeam()
  else
    getglobal("RoomUIFrameFuncOptionAdjustTeamBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionAdjustTeamBtn"):Disable()
  end
  if IsRoomOwner() and uin ~= AccountManager:getUin() then
    getglobal("RoomUIFrameFuncOptionKickBtnNormal"):SetGray(false)
    getglobal("RoomUIFrameFuncOptionKickBtn"):Enable()
  else
    getglobal("RoomUIFrameFuncOptionKickBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionKickBtn"):Disable()
  end
  if (IsRoomOwner() or IsInHomeLandMap()) and uin ~= AccountManager:getUin() then
    getglobal("RoomUIFrameFuncOptionAddBlackBtnNormal"):SetGray(false)
    getglobal("RoomUIFrameFuncOptionAddBlackBtn"):Enable()
  else
    getglobal("RoomUIFrameFuncOptionAddBlackBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionAddBlackBtn"):Disable()
  end
  if uin ~= AccountManager:getUin() then
    getglobal("RoomUIFrameFuncOptionReportBtnNormal"):SetGray(false)
    getglobal("RoomUIFrameFuncOptionReportBtn"):Enable()
  else
    getglobal("RoomUIFrameFuncOptionReportBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionReportBtn"):Disable()
  end
end

function UpdateFunctionAdjustTeam()
  local settermgr = WorldMgr and WorldMgr:getBaseSettingManager()
  local assignMode = settermgr and settermgr:getTeamAssignMode()
  if assignMode == TEAM_ASSIGN_BYFREE then
    getglobal("RoomUIFrameFuncOptionAdjustTeamBtnNormal"):SetGray(true)
    getglobal("RoomUIFrameFuncOptionAdjustTeamBtn"):Disable()
  else
    getglobal("RoomUIFrameFuncOptionAdjustTeamBtnNormal"):SetGray(false)
    getglobal("RoomUIFrameFuncOptionAdjustTeamBtn"):Enable()
  end
end

function UpdateCSAuthority(uin)
  local myAuthority = PermitsCallModuleScript("getCSAuthority", AccountManager:getUin())
  local tiptext = getglobal("RoomUIFrameFuncOptionCSAuthorityTipsText")
  tiptext:SetText(GetS(9657), 224, 220, 202)
  tiptext:SetLinkTextColor(224, 220, 202)
  for i, v in ipairs(RentPermitCtrl.t_btnConfig) do
    local btnname = "RoomUIFrameFuncOptionCSAuthorityBtn" .. i
    if uin == AccountManager:getUin() and CS_AUTHORITY_SUPER_MANAGER < myAuthority.Type then
      getglobal(btnname):Disable(true)
    elseif getPlayerWorldPermit(uin, v.mapPermitId) and PermitsCallModuleScript("getBits", myAuthority.Flag, v.bit) == 1 then
      getglobal(btnname):Enable(true)
    else
      getglobal(btnname):Disable(true)
    end
    local tick = getglobal(btnname .. "Tick")
    if PermitsCallModuleScript("getCSPlayerPermits", uin, v.bit) == 1 then
      tick:Show()
    else
      tick:Hide()
    end
  end
end

function CSAuthorityOptionTemplate_OnClick()
  local uin = this:GetParentFrame():GetClientUserData(0)
  local id = this:GetClientID()
  local position = RentPermitCtrl.t_btnConfig[id].bit
  local stringID = RentPermitCtrl.t_btnConfig[id].name
  local value = RentPermitsMgr:GetPermitValue(uin, position)
  value = value == 0 and true or false
  RentPermitsMgr:SetPermitValue(uin, position, value, function(uin, pos, value)
    print("\231\167\159\232\181\129\230\156\141\232\174\190\231\189\174\230\182\136\230\129\175\229\155\158\232\176\131")
    RentPermitCtrl:SetPlayerPermitUI(uin, pos, value)
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      if value then
        ClientCurGame:sendChat(GetS(9641, GetS(stringID)), 1, uin)
      else
        ClientCurGame:sendChat(GetS(9640, GetS(stringID)), 1, uin)
      end
    elseif value then
      ClientCurGame:sendChat(GetS(9719, GetS(stringID)), 1, uin)
    else
      ClientCurGame:sendChat(GetS(9718, GetS(stringID)), 1, uin)
    end
  end)
end

function RoomUIFrameFuncOptionCSAuthorityCleanBtn_OnClick()
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() and not IsRoomOwner() then
    return
  end
  local uin = getglobal("RoomUIFrameFuncOptionCSAuthority"):GetClientUserData(0)
  local permit_value = RentPermitsMgr:GetPermitValue(uin, CS_PERMIT_OPERATE_CLEAR)
  if permit_value == 1 then
    return
  end
  local value = permit_value == 0 and true or false
  RentPermitsMgr:SetPermitValue(uin, CS_PERMIT_OPERATE_CLEAR, value, function(uin, pos, value)
    RentPermitCtrl:SetPlayerPermitUI(uin, pos, value)
    if uin ~= AccountManager:getUin() then
      ClientCurGame:sendChat(GetS(9746), 1, uin)
    end
  end)
end

function IsCSDisableItemPermits(blockid)
  local CSItemForBan = {
    845,
    846,
    1055,
    1056
  }
  for _, v in pairs(CSItemForBan) do
    if blockid == v then
      return true
    end
  end
  return false
end

function OnChangePermits(uin)
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
    RentPermitCtrl:SubPermitPanelState(RentPermitCtrl.subRoomPanelShow)
    RentPermitCtrl:RoomSubPermitShow()
    RentPermitCtrl:RoomOtherPermitShow(true)
    local csAuthority = getglobal("RoomUIFrameFuncOptionCSAuthority")
    if csAuthority:IsShown() then
      print("elmer1213131413", csAuthority:GetClientUserData(0), uin)
      local thisuin = csAuthority:GetClientUserData(0)
      if 0 < uin and uin == thisuin then
        NormalWorldOptionUpdate(uin)
        UpdateNormalRoomAuthority(uin)
      else
        csAuthority:Hide()
      end
    end
    ShortCutFrame_UpdateAllGrids()
    RoomUIFrameSetLayout()
  end
  SpamPreventionPresenter:requestNotifySettingsChange()
  if HomeLandChatCall then
    HomeLandChatCall("DoRefresh", "permits_change")
  end
end

function RoomManageView_OnClick()
  local roomId = GetGameInfo():GetCurrentRentRoomId()
  local room_uin = GetGameInfo():GetCurrentRentRoomUin()
  local key = room_uin .. "_" .. roomId
  CloudServerRoomAuthorityMgr:ShowManagementView(roomId, 1, key, true)
end

function RoomUIFrameReportBtn_OnClick()
  if not getglobal("InformFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  local uin = 0
  local wid = 0
  local isRoomOwner = IsRoomOwner()
  local isInCollaborationMode = IsArchiveMapCollaborationMode()
  if isRoomOwner or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc == nil then
      return
    end
    uin = wdesc.realowneruin
    wid = wdesc.fromowid
    InformControl:AddInformInfo(101, uin, "", wid, GetS(10517) .. "#c1ec832" .. GetS(10556)):Enqueue()
  else
    local roomDesc = AccountManager:getCurHostRoom()
    if roomDesc and not roomDesc.isServer then
      local title1 = GetS(10517)
      local title2 = "#c1ec832" .. GetS(10569)
      local title = title1 .. title2
      InformControl:AddInformInfo(isInCollaborationMode and 111 or 106, roomDesc.owneruin, nil, roomDesc.map_type, title):Enqueue()
    end
    wid = DeveloperFromOwid
    uin = getFromOwid(wid)
    InformControl:AddInformInfo(101, uin, "", wid, GetS(10517) .. "#c1ec832" .. GetS(10569)):Enqueue()
  end
end

function RoomUIFrameCollaborationText_OnMouseDownUpdate()
  RoomUIFrame_ShowCollaborationTextTips()
end

function RoomUIFrameCollaborationText_OnMouseUp()
  RoomUIFrame_HideCollaborationTextTips()
end

function RoomUIFrameCollaborationText_OnMouseEnter()
  RoomUIFrame_ShowCollaborationTextTips()
end

function RoomUIFrameCollaborationText_OnMouseLeave()
  RoomUIFrame_HideCollaborationTextTips()
end

function RoomUIFrameCollaborationText_OnClick()
  RoomUIFrame_ShowCollaborationTextTips()
end

function RoomUIFrameCollaborationTips_OnClick()
  RoomUIFrame_HideCollaborationTextTips()
end

function RoomUIFrame_ShowCollaborationTextTips()
  getglobal("RoomUIFrameCollaborationTips"):SetSize(300, 120)
  getglobal("RoomUIFrameCollaborationTipsBkg"):SetSize(300, 120)
  getglobal("RoomUIFrameCollaborationTipsBkg2"):SetSize(280, 100)
  getglobal("RoomUIFrameCollaborationTipsText"):SetSize(260, 80)
  getglobal("RoomUIFrameCollaborationTipsBkg"):SetAnchorOffset(0, 0)
  getglobal("RoomUIFrameCollaborationTipsText"):SetText(GetS(25822) .. [[
#n
#cf7770f]] .. GetS(25823))
  getglobal("RoomUIFrameCollaborationTips"):SetPoint("right", "RoomUIFrameCollaborationText", "right", 0, 88)
  getglobal("RoomUIFrameCollaborationTips"):Show()
end

function RoomUIFrame_HideCollaborationTextTips()
  getglobal("RoomUIFrameCollaborationTips"):Hide()
end

function RoomUIFrameSet_AllowAddClick()
  if not GetInst("QQMusicPlayerManager"):IsShowInsertUI() then
    return
  end
  if not GetInst("QQMusicPlayerManager"):IsAllowChangeAuthAddMusic() then
    ShowGameTipsWithoutFilter(GetS(37031))
    return
  end
  if 1 ~= GetInst("QQMusicPlayerManager"):GetOpenStatus() then
    return
  end
  local isAllow = GetInst("QQMusicPlayerManager"):GetIsAllowAddMusic()
  GetInst("QQMusicPlayerManager"):OnClickAllowSetting(not isAllow)
  RoomUIFrameSet_CheckBoxViewUpdate(this, false, true)
end

function RoomUIFrameSet_CheckBoxViewUpdate(view, isCheck, isReversed)
  if view == nil then
    return
  end
  local selfName = view:GetName()
  local childFullName = selfName .. "Tick"
  local tick = getglobal(childFullName)
  if isReversed == true then
    isCheck = not tick:IsShown()
  end
  if tick then
    if isCheck then
      tick:Show()
    else
      tick:Hide()
    end
  end
end

function IsQuickUpRentRoom()
  return RentPermitCtrl:IsQuickUpRentRoom()
end

function CheckIsNeeModify()
  if G_CheckABTestSwitchOfAllCloud() and RentPermitCtrl:IsQuickUpRentRoom() then
    return true
  end
  return false
end

function IsInTeamupMode()
  if not GetInst("TeamupService"):IsInTeam(AccountManager:getUin()) then
    return false
  end
  if ClientCurGame then
    if ROOM_SERVER_RENT == GetClientInfo():getRoomHostType() then
      if RentPermitCtrl:IsPersonalQuickUpRentRoom(true) then
        return true
      end
    elseif RoomInteractiveData.connect_mode == 2 then
      return true
    end
  end
  return false
end

function UpdateFuncOptionFramePosAndShow()
  local needModify = true
  local lineItem = getglobal("RoomUIFrameFuncOptionLine1")
  local btnNames = {
    "RoomUIFrameFuncOptionMaskTeamVoice",
    "RoomUIFrameFuncOptionTeamVoiceSwitchBtn",
    "RoomUIFrameFuncOptionFriendAddBtn",
    "RoomUIFrameFuncOptionVoicePermitBtn",
    "RoomUIFrameFuncOptionVoiceSwitchBtn",
    "RoomUIFrameFuncOptionMaskSpeakingBtn",
    "RoomUIFrameFuncOptionMuteBtn",
    "RoomUIFrameFuncOptionPermitSwitchBtn",
    "RoomUIFrameFuncOptionAdjustTeamBtn",
    "RoomUIFrameFuncOptionAddBlackBtn",
    "RoomUIFrameFuncOptionKickBtn",
    "RoomUIFrameFuncOptionReportBtn"
  }
  local boundary = 7
  local btnPos = {
    p = "top",
    rFrame = "RoomUIFrameFuncOptionBkg",
    rP = "top",
    x = 0,
    y = 8
  }
  local btnYSpace = 58
  local isShowLine = false
  for index, btnName in ipairs(btnNames) do
    local btn = getglobal(btnName)
    if btn then
      if needModify then
        if btn:IsEnable() or index <= 3 then
          btn:Show()
        else
          btn:Hide()
        end
      else
        btn:Show()
      end
      if index > boundary and btn:IsShown() and not isShowLine then
        isShowLine = true
      end
    end
  end
  if isShowLine then
    lineItem:Show()
  else
    lineItem:Hide()
  end
  local n = 1
  for i = 1, #btnNames do
    local btn = getglobal(btnNames[i])
    if btn and btn:IsShown() then
      if i < boundary then
        btn:SetPoint(btnPos.p, btnPos.rFrame, btnPos.rP, btnPos.x, btnPos.y + btnYSpace * (n - 1))
      else
        btn:SetPoint(btnPos.p, btnPos.rFrame, btnPos.rP, btnPos.x, 8 + btnPos.y + btnYSpace * (n - 1))
      end
      n = n + 1
    end
  end
  standReportEvent("1003", "ROOM_INFORMATION\t", "AddFriendExposure ", "view")
end

function GePushUrl()
  local envid = get_game_env()
  local url = mapservice.getserver()
  return url
end

local triggerinvateflag = false

function SetTriggerInvateFlag(flag)
  triggerinvateflag = flag
end

function inviteOfflinePlayerMobpush(destUin, title, content)
  local s2, s2t, s2tpure = get_login_sign()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local now_ = os.time()
  local url = GePushUrl() .. "/miniw/social_proxy?cmd=game_invite_offline_push&des_uin=" .. destUin
  local md5 = gFunc_getmd5(now_ .. s2 .. uin_)
  local token = gFunc_getmd5(now_ .. s2t .. uin_)
  url = url .. s2t .. "&time=" .. now_ .. "&title=" .. title .. "&content=" .. content .. "&token=" .. token .. "&auth=" .. md5 .. "&uin=" .. uin_
  ns_http.func.rpc_string_raw(url, function(ret)
    print(" inviteOfflinePlayerMobpush ", ret)
    if triggerinvateflag then
      local data = {
        event = "invatefriend",
        destUin = destUin
      }
      ScriptSupportTask:reportTaskToHost(SSTASKID.REPORTTOHOST, data)
    end
  end, nil, nil, false)
end

function ShowUserInfoCardInRoom(uin)
  if next(RoomInteractiveData.m_BriefInfos) then
    local userinfo = {}
    for _, v in pairs(RoomInteractiveData.m_BriefInfos) do
      if v.uin == uin then
        userinfo.name = v.nickname
        userinfo.uin = v.uin
        userinfo.model = v.model
        userinfo.skin = v.accountSkinID
        userinfo.frameid = v.frameid
        local isHeadAvt = HeadCtrl:CheckHadAvatarByCustomJson(v.customjson)
        userinfo.hasAvatar = isHeadAvt
        break
      end
    end
    if next(userinfo) then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/userInfoInteract"
      })
      GetInst("MiniUIManager"):OpenUI("main_userinfocard", "miniui/miniworld/userInfoInteract", "main_userinfocardAutoGen", userinfo)
    end
  end
end

function GetRoomUserInfo(parm)
  local roomPlayerInfo = {}
  local userinfo = {}
  print("merci m_BriefInfos ", #RoomInteractiveData.m_BriefInfos, RoomInteractiveData.m_BriefInfos)
  if next(RoomInteractiveData.m_BriefInfos) then
    roomPlayerInfo = copy_table(RoomInteractiveData.m_BriefInfos)
  else
    local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
    table.insert(roomPlayerInfo, myBriefInfo)
    local num = ClientCurGame:getNumPlayerBriefInfo()
    for i = 1, num do
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      table.insert(roomPlayerInfo, briefInfo)
    end
  end
  print("merci roomPlayerInfo ", parm, #roomPlayerInfo, roomPlayerInfo)
  for _, v in pairs(roomPlayerInfo) do
    if type(parm) == "string" then
      if v.nickname == parm then
        userinfo.name = v.nickname
        userinfo.uin = v.uin
        userinfo.model = v.model
        userinfo.skin = v.accountSkinID
        userinfo.frameid = v.frameid
        local isHeadAvt = HeadCtrl:CheckHadAvatarByCustomJson(v.customjson)
        userinfo.hasAvatar = isHeadAvt
        break
      end
    elseif type(parm) == "number" and v.uin == parm then
      userinfo.name = v.nickname
      userinfo.uin = v.uin
      userinfo.model = v.model
      userinfo.skin = v.accountSkinID
      userinfo.frameid = v.frameid
      local isHeadAvt = HeadCtrl:CheckHadAvatarByCustomJson(v.customjson)
      userinfo.hasAvatar = isHeadAvt
      break
    end
  end
  return userinfo
end

function GetIsHost(uin)
  local ishost = false
  if ClientCurGame and ClientCurGame.isHost and ClientCurGame:isHost(uin) then
    ishost = true
  end
  return ishost
end

function Interactive_NotifyRoomInfoParam(playerUin, chatMsgId)
  if ClientCurGame and GetIsHost(AccountManager:getUin()) then
    local content = RoomInteractiveData.RoomInfoMgr:GetAllRoomInfoParam()
    content.chatMsgId = chatMsgId
    playerUin = tonumber(playerUin)
    if playerUin then
      SandboxLuaMsg.sendToClient(playerUin, SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_NOR_ROOM_INFO_CHANGED_TOCLIENT, content)
    else
      SandboxLuaMsg.sendBroadCast(SANDBOX_LUAMSG_NAME.GLOBAL.MULTII_NOR_ROOM_INFO_CHANGED_TOCLIENT, content)
    end
  end
end

function UpdateRoomSetInvitePermitObj()
  local nameFront = "RoomUIFrameSetOptionInvitePermit"
  if 2 == RoomInteractiveData.RoomInfoMgr:GetRoomInfoParam("roomConnectMode") then
    getglobal(nameFront):Hide()
    return
  end
  if IsQuickUpRentRoom() and IsInTeamupMode() then
    getglobal(nameFront):Hide()
    return
  end
  getglobal(nameFront):Show()
  SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth("RoomUIFrameSetOptionInvitePermit" .. "Title", 28800)
  local InviteCanShow = RentPermitsMgr:GetPermitValue(0, CS_PERMIT_FREIND_INVITE) == 1
  local permit_can_operate = RentPermitsMgr:GetPermitCanShow(AccountManager:getUin(), CS_PERMIT_FREIND_INVITE)
  local hostBtn = getglobal(nameFront .. "Host")
  local allBtn = getglobal(nameFront .. "All")
  local hostText = getglobal(nameFront .. "HostName")
  local allText = getglobal(nameFront .. "AllName")
  if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    permit_can_operate = false
    InviteCanShow = true
    if RentPermitCtrl:IsPersonalQuickUpRentRoom() then
      permit_can_operate = RentPermitCtrl:IsSelfPersonalQuickUpRentRoom()
    end
  end
  local wordStr = GetS(28801)
  hostText:SetText(wordStr)
  local width = hostText:GetTextExtentWidth(wordStr) * (20 / hostText:GetTextExtentHeight(wordStr))
  hostText:SetWidth(width)
  hostBtn:SetWidth(math.max(width + 32, 122))
  wordStr = GetS(28802)
  allText:SetText(wordStr)
  width = allText:GetTextExtentWidth(wordStr) * (20 / allText:GetTextExtentHeight(wordStr))
  allText:SetWidth(width)
  allBtn:SetWidth(math.max(width + 32, 122))
  if InviteCanShow then
    getglobal(nameFront .. "HostTick"):Hide()
    getglobal(nameFront .. "AllTick"):Show()
  else
    getglobal(nameFront .. "HostTick"):Show()
    getglobal(nameFront .. "AllTick"):Hide()
  end
  getglobal(nameFront .. "All"):Show()
  getglobal(nameFront .. "Host"):Show()
  getglobal(nameFront .. "Host"):Enable()
  getglobal(nameFront .. "All"):Enable()
  getglobal(nameFront .. "HostName"):SetTextColor(61, 69, 70)
  getglobal(nameFront .. "AllName"):SetTextColor(61, 69, 70)
  if not permit_can_operate then
    getglobal(nameFront .. "Host"):Hide()
    getglobal(nameFront .. "All"):Hide()
    if InviteCanShow then
      SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth(nameFront .. "Title", string.format("%s\239\188\136#c0aaa1a%s#n\239\188\137", GetS(28800), GetS(28802)))
    else
      SpamPreventionPresenter:displayRoomSettingsTitleTemplateWidth(nameFront .. "Title", string.format("%s\239\188\136#cef2d2d%s#n\239\188\137", GetS(28800), GetS(28801)))
    end
  end
  if getglobal("RoomUIFrameSet"):GetClientUserData(0) == 1 then
    standReportEvent("1003", "ROOM_INFORMATION", "InvitePermission", "view", {
      standby1 = InviteCanShow and 0 or 1
    })
  end
end

function handleClientCloudMemberTeamDescNotify(content)
  RoomInteractiveData.memberOutTeamDescs = {}
  content = content or {}
  for key, value in pairs(content.memberTeams or {}) do
    if content.leader ~= AccountManager:getUin() and tonumber(value.id) and tonumber(value.id) > 0 and value.isPublicTeam then
      RoomInteractiveData.memberOutTeamDescs[value.leader] = value
    end
  end
  RoomInteractiveData:CheckMemberOutTeamDescNotify()
end

function RoomUIFrame_RefreshCloudArchiveInfo(room_k)
  if not room_k then
    return
  end
  local own_uin, roomid = getRoomUinAndRoomID(room_k)
  GetInst("CloudArchiveService"):ReqLoadCloudArchiveInfo(own_uin, room_k, function(fullData)
    if fullData then
      setCurInRoomName(fullData.room_name)
      local titleName = getglobal("RoomUIFrameTitleName")
      titleName:SetText(GetS(1172))
      local roomnameFrame = getglobal("RoomUIFrameRoomName")
      local roomnameFont = getglobal("RoomUIFrameRoomNameFont")
      if RoomInteractiveData.curInRoomName and RoomInteractiveData.curInRoomName ~= "" then
        local filteredName = DefMgr:filterString(RoomInteractiveData.curInRoomName)
        roomnameFont:SetText("( " .. filteredName .. " )")
        roomnameFrame:SetPoint("bottomleft", "RoomUIFrameTitleName", "bottomleft", titleName:GetTextExtentWidth(titleName:GetText()) + 15, 0)
      else
        roomnameFont:SetText("")
      end
    end
  end)
end

function OnMyMicLevel(level)
  local uin = AccountManager:getUin()
  if WorldMgr then
    local player = WorldMgr:getPlayerByUin(uin)
    if player then
      local body = player:getBody()
      if body then
        body:setVoiceIconVisible(3 < level)
      end
    end
  end
end
