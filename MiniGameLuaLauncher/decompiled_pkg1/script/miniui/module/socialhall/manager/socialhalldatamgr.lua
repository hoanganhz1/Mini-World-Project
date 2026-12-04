local SocialHallDataMgr = ClassEx("SocialHallDataMgr")
local instance

function SocialHallDataMgr:GetInst()
  if instance == nil then
    instance = ClassList.SocialHallDataMgr.instance()
    instance:InitSystem()
  end
  return instance
end

SocialHallDataMgr.SandEvt = {
  WorldPlayerNum = "SocialHallDataMgr_WorldPlayerNum",
  FriendCreateTeam = "SocialHallDataMgr_FriendCreateTeam"
}
SocialHallDataMgr.InteractiveType = {
  togetherPlay = 1,
  sendGift = 2,
  lastChat = 3
}
for key, value in pairs(SocialHallDataMgr.SandEvt) do
  SandboxLua.eventDispatcher:CreateEvent(nil, value)
end
SocialHallDataMgr.BubbleSwType = {
  open = 0,
  close5m = 1,
  close30m = 2,
  close60m = 3
}

function SocialHallDataMgr:Init()
  self.channleKeys = {
    WORLD = "WORLD",
    HALL = "HALL",
    TEAM = "TEAM",
    FRIEND = "FRIEND",
    MINI = "MINI"
  }
  self.eventHandlers = {}
  self.event_list = {
    {
      eventName = "ON_MSG_RECIVE",
      handler = function(context)
        local paramData = context:GetParamData()
        local strdata = paramData.data
        local ret, data = pcall(JSON.decode, JSON, strdata)
        if ret then
          GetInst("SocialHallDataMgr"):OnReciveMsg(data)
        end
      end
    },
    {
      eventName = "TeamUpService_DataChanged",
      handler = function(context)
        SafeCallFunc(GetInst("SocialHallDataMgr").OnMyTeamDataChanged, GetInst("SocialHallDataMgr"), context:GetParamData())
      end
    }
  }
  AccountManager.service:listento("rcv_chat_msg_bychannel", function(msg)
    msg.uin = msg.src_uin
    local decodeContent = ns_http.func.url_decode(ns_http.func.base64_decode(msg.content))
    msg.content = decodeContent
    local formatData = {
      channle = self.channleKeys.WORLD,
      msg = msg
    }
    GetInst("SocialHallDataMgr"):OnReciveMsg(formatData)
  end)
  AccountManager.service:listento("SocialHallDataMgr.send_team_chat", function(fromUin, msg)
    threadpool:work(function()
      fromUin = tonumber(fromUin)
      if fromUin and IsMyFriend(fromUin) and msg and tonumber(msg.cltVer) and tonumber(msg.cltVer) / 256 == GetClientInfo():clientVersion() / 256 then
        local fridData = GetFriendDataByUin(fromUin, true, true)
        SandboxLua.eventDispatcher:Emit(nil, self.SandEvt.FriendCreateTeam, MNSandbox.SandboxContext():SetData_Number("uin", fridData.uin):SetData_String("name", fridData.name))
      end
    end)
  end)
  AccountManager.service:listento("SocialHallDataMgr.organize_team_req", function(fromUin, msg)
    threadpool:work(function()
      fromUin = tonumber(fromUin)
      if fromUin and msg.token == self.teamOrganize.token and RoomInteractiveData:IsSocialHallRoom() then
        self.teamOrganize.waitUins = self.teamOrganize.waitUins or {}
        table.insert(self.teamOrganize.waitUins, fromUin)
        local teamupSer = GetInst("TeamupService")
        if teamupSer:IsInTeam(AccountManager:getUin()) then
          local teamid = teamupSer:GetTeamupData().id
          self:OrganizeTeamNotify(teamid)
        elseif not GetInst("TeamupPreSetService"):IsCreateReqing() then
          local param = {
            member_max = self.teamOrganize.playerCount or 6,
            is_private = 0,
            gender = ns_playercenter.gender or 0,
            name = AccountManager:getNickName()
          }
          
          local function httpCb(teamid)
            self:OrganizeTeamNotify(teamid)
          end
          
          GetInst("TeamupPreSetService"):ReqCreateTeamSync(param, nil, nil, httpCb)
        end
      else
        local function func()
          AccountManager:route("SocialHallDataMgr.organize_team_resp", fromUin, {code = 1})
        end
        
        if not threadpool.running then
          threadpool:work(func)
        else
          func()
        end
      end
    end)
  end)
  AccountManager.service:listento("SocialHallDataMgr.organize_team_resp", function(fromUin, msg)
    threadpool:work(function()
      if RoomInteractiveData:IsSocialHallRoom() then
        if msg.code == 0 and msg.teamid then
          local param = {
            team_id = msg.teamid
          }
          GetInst("TeamupPreSetService"):ReqJoinTeamSync(param, 1, 3)
        else
          ShowGameTipsWithoutFilter(GetS(28814))
        end
      end
    end)
  end)
  self.historyRoomIds = {}
  if ns_data and "table" == type(ns_data.social_scene_maps) then
    for index, value in ipairs(ns_data.social_scene_maps) do
      self:RecordSocialRoom(value)
    end
  end
end

function SocialHallDataMgr:InitData()
  self.channlesMsg = {}
  self.sendColect = {
    [self.channleKeys.WORLD] = 0,
    [self.channleKeys.HALL] = 0,
    [self.channleKeys.TEAM] = 0,
    [self.channleKeys.FRIEND] = 0
  }
  self.memberTeamDescs = {}
  self.otherCache = {}
  self.profileCache = {}
end

function SocialHallDataMgr:SetOtherCache(k, v)
  if k then
    self.otherCache[k] = {}
  end
end

function SocialHallDataMgr:GetOtherCache(k)
  return self.otherCache[k]
end

function SocialHallDataMgr:InitSystem()
  self:ClearTeamOrganize()
  self:InitData()
  self:RegisterEvents()
end

function SocialHallDataMgr:ClearGameData()
  self:ClearTeamOrganize()
  self:InitData()
  self:UnregisterEvents()
end

function SocialHallDataMgr:RegisterEvents()
  self:UnregisterEvents()
  for k, v in pairs(self.event_list) do
    SandboxLua.eventDispatcher:CreateEvent(nil, v.eventName)
    local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, v.eventName, function(context)
      if v.handler then
        v.handler(context)
      end
    end)
    self.eventHandlers[v.eventName] = handler
  end
end

function SocialHallDataMgr:UnregisterEvents()
  for eventName, handler in pairs(self.eventHandlers) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
end

function SocialHallDataMgr:GetFriends()
  local uins = friendservice.myfrienduins
  local sf = friendservice.myfriends
  local uinKeys, friends = {}, {}
  for k, v in pairs(sf) do
    local uin = tonumber(v.uin)
    if uin ~= 1000 then
      uinKeys[tonumber(v.uin)] = v
      table.insert(friends, v)
    end
  end
  return uinKeys, friends
end

function SocialHallDataMgr:GetFriendsChatMsgs(uin)
  local sourcelist = friendservice.chatMessages[uin] or {}
  table.sort(sourcelist, function(a, b)
    return a.time < b.time
  end)
  return sourcelist
end

function SocialHallDataMgr:GetChannleKeys()
  return self.channleKeys
end

function SocialHallDataMgr:GetChannleMsgTemplate()
  local template = {
    news = 0,
    msg = {}
  }
  return template
end

function SocialHallDataMgr:GetChannlList(channle)
  if not self.channlesMsg[channle] then
    self.channlesMsg[channle] = self:GetChannleMsgTemplate()
    if channle == self.channleKeys.FRIEND then
      self.channlesMsg[channle] = {
        idxlist = {},
        uinlist = {}
      }
    end
  end
  return self.channlesMsg[channle]
end

function SocialHallDataMgr:GetChannleMsg(channle, uin, bClear, bNeedInsert)
  uin = tonumber(uin)
  local channledata = self:GetChannlList(channle)
  if channle == self.channleKeys.FRIEND then
    if bNeedInsert and not channledata.uinlist[uin] then
      table.insert(channledata.idxlist, uin)
      channledata.uinlist[uin] = self:GetChannleMsgTemplate()
    end
    if bClear and channledata.uinlist[uin] then
      channledata.uinlist[uin].news = 0
    end
    return channledata.uinlist[uin] or self:GetChannleMsgTemplate()
  else
    if bClear then
      channledata.news = 0
    end
    return channledata
  end
end

function SocialHallDataMgr:CheckMsgAdded(channle, list, msg)
  if channle == self.channleKeys.FRIEND then
    for i, v in ipairs(list.msg) do
      if msg.is_success ~= nil and v.uin == msg.uin and v.not_time == msg.not_time and v.text == msg.text and msg.is_success == true then
        v.is_success = nil
        v.time = msg.time
        v.not_send = nil
        return true
      end
    end
  else
    for i, v in ipairs(list.msg) do
      local vtime = v.time or v.ts
      local msgtime = msg.time or msg.ts
      if v.uin == msg.uin and vtime == msgtime then
        return true
      end
    end
  end
  return false
end

function SocialHallDataMgr:OnReciveMsg(data)
  local channle = data.channle
  local targetUin = data.targetUin
  local msg = data.msg
  if not msg.uin then
    print("sundy--OnReciveMsg--->>>", msg)
    return
  end
  local channleList
  local added = false
  if channle == self.channleKeys.FRIEND then
    channleList = self:GetChannleMsg(channle, targetUin, false, true)
  else
    channleList = self:GetChannleMsg(channle)
  end
  added = self:CheckMsgAdded(channle, channleList, msg)
  if not added then
    msg.time = msg.time or getServerTime()
    channleList.news = channleList.news + 1
    table.insert(channleList.msg, msg)
    if channle == self.channleKeys.HALL or channle == self.channleKeys.TEAM then
      local miniChannleList = self:GetChannleMsg(self.channleKeys.MINI)
      miniChannleList.news = miniChannleList.news + 1
      table.insert(miniChannleList.msg, data)
    end
  end
  SandboxLua.eventDispatcher:Emit(nil, "ON_CHANNLE_MSG_RECIVE", MNSandbox.SandboxContext())
end

function SocialHallDataMgr:SendChat(channle, content, targetUin, clearInputCall)
  if content == nil or type(content) ~= "string" or #content <= 0 then
    return
  end
  self.sendColect[channle] = self.sendColect[channle] + 1
  content = ReplaceFilterString(content)
  if channle == self.channleKeys.WORLD then
    content = ReplaceFilterString(content)
    local jsdecodeText = JSON:decode(content)
    local interCode
    if jsdecodeText and type(jsdecodeText) == "table" then
      interCode = jsdecodeText.extend_data
      content = jsdecodeText.content
    end
    local url = g_http_root .. "/miniw/imchat?"
    local bubble_id = GetInst("ChatBubbleMgr"):GetCurrentUsingBubble()
    local tShareParams = {
      nickname = AccountManager:getNickName(),
      shareType = t_share_data.ShareType.TEXT,
      bubble = bubble_id,
      interCode = interCode
    }
    local jsonExtendData = JSON:encode(tShareParams)
    local base64_encode_jsonStr = ns_http.func.base64_encode(jsonExtendData)
    local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
    local reqParams = {
      act = "send_chatmsg_bychannel",
      channel = 1,
      msg = ns_http.func.url_encode(ns_http.func.base64_encode(content)),
      extend_data = encode_jsonStr
    }
    local paramStr, md5 = http_getParamMD5V3(reqParams)
    url = url .. paramStr .. "&md5=" .. md5
    ns_http.func.rpc(url, function(ret)
      MiniLog([[


sundy---->>>
act = ]], reqParams.act, [[

url = ]], url, [[

ret = ]], table.tostring(ret))
      if ret and ret.ret == 0 then
        if clearInputCall then
          clearInputCall(ret.data)
        end
        self:SendChatFinish(true)
      else
        if ret and ret.ret == 9688 or ret.ret == 28628 then
          ShowGameTipsWithoutFilter(GetS(ret.ret))
        else
        end
      end
    end, nil, nil, true, true)
  elseif channle == self.channleKeys.HALL then
    SpamPreventionPresenter:requestSendChat(content)
    if clearInputCall then
      clearInputCall()
    end
  elseif channle == self.channleKeys.TEAM then
    local bubble_id = GetInst("ChatBubbleMgr"):GetCurrentUsingBubble()
    local senddata = {
      message = GetInst("TeamupService"):EncryptStr(content),
      extra = GetInst("TeamupChatDataManager"):PackChatBubbleExtra(bubble_id),
      is_sensitive = 0
    }
    GetInst("TeamupService"):reqTeamChat(senddata, function(state, ret)
      if state and clearInputCall then
        clearInputCall()
      else
      end
    end)
  elseif channle == self.channleKeys.FRIEND then
    ReqSendChatMessage(AccountManager:getUin(), targetUin, content)
    if clearInputCall then
      clearInputCall()
    end
  end
end

function SocialHallDataMgr:RecordSocialRoom(mapid, roomid)
  self._SoicalRoomCache = self._SoicalRoomCache or {}
  if mapid then
    mapid = tostring(mapid)
    self._SoicalRoomCache[mapid] = self._SoicalRoomCache[mapid] or {}
    setmetatable(self._SoicalRoomCache[mapid], {
      __index = function(k, v)
        return true
      end
    })
  end
end

function SocialHallDataMgr:AddJoinHistory(mapid, roomid)
  if self.__tkUin ~= AccountManager:getUin() then
    self.__tkUin = AccountManager:getUin()
    self.historyRoomIds = {}
  end
  if roomid and mapid then
    roomid = tostring(roomid)
    mapid = tostring(mapid)
    self.historyRoomIds[mapid] = self.historyRoomIds[mapid] or {}
    local curTime = os.time()
    for index = #self.historyRoomIds[mapid], 1, -1 do
      local value = self.historyRoomIds[mapid][index]
      if value.roomid == roomid or curTime - value.time > 300 then
        table.remove(self.historyRoomIds[mapid], index)
      end
    end
    table.insert(self.historyRoomIds[mapid], {
      roomid = roomid,
      time = os.time()
    })
  end
end

function SocialHallDataMgr:GetExcluedRooms(mapid, roomid)
  if self.__tkUin ~= AccountManager:getUin() then
    self.__tkUin = AccountManager:getUin()
    self.historyRoomIds = {}
  end
  local excludes = {}
  if roomid then
    table.insert(excludes, tostring(roomid))
  end
  if mapid then
    roomid = tostring(roomid)
    mapid = tostring(mapid)
    local curTime = os.time()
    for index = #self.historyRoomIds[mapid], 1, -1 do
      local value = self.historyRoomIds[mapid][index]
      if value.roomid ~= roomid and curTime - value.time <= 300 then
        table.insert(excludes, value.roomid)
      end
    end
  end
  return excludes
end

function SocialHallDataMgr:EnableSocialMapSearch()
  return true
end

function SocialHallDataMgr:IsSocialMap(mapid)
  if mapid and self._SoicalRoomCache then
    mapid = tostring(mapid)
    return self._SoicalRoomCache[mapid] ~= null
  end
  return false
end

function SocialHallDataMgr:IsInSocialGameModel(mapid, roomid)
  if mapid and self._SoicalRoomCache then
    mapid = tostring(mapid)
    if not roomid then
      return self._SoicalRoomCache[mapid] ~= null
    elseif self._SoicalRoomCache[mapid] then
      roomid = tostring(roomid)
      return self._SoicalRoomCache[mapid][roomid]
    end
  end
  return false
end

function SocialHallDataMgr:ShowSocialView()
  if not GetInst("MiniUIManager"):IsShown("SocialRoomSimple") then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_miniwork"
    })
    GetInst("MiniUIManager"):OpenUI("SocialRoomSimple", "miniui/miniworld/SocialRoomDetail", "SocialRoomSimpleAutoGen", {disableOperateUI = true, keep = true})
  end
  if GetInst("MiniUIManager"):IsShown("SocialRoomSimple") then
    local simpleRootNode = GetInst("MiniUIManager"):GetUI("SocialRoomSimpleAutoGen").rootNode
    if not GetInst("MiniUIManager"):IsShown("OnlineFriendAutoGen") then
      GetInst("MiniUIManager"):OpenUI("OnlineFriend", "miniui/miniworld/OnlineFriend", "OnlineFriendAutoGen", {
        rootNode = simpleRootNode,
        disableOperateUI = true,
        keep = true,
        sortingOrder = 1
      })
    end
    if not GetInst("MiniUIManager"):IsShown("SocialHall") then
      UIPackage:addPackage("miniui/miniworld/Chat")
      UIPackage:addPackage("miniui/miniworld/ChatBubble")
      GetInst("MiniUIManager"):OpenUI("SocialHall", "miniui/miniworld/SocialHall", "SocialHallAutoGen", {
        rootNode = simpleRootNode,
        disableOperateUI = true,
        keep = true,
        sortingOrder = 20
      })
      SandboxLua.eventDispatcher:Emit(nil, "ON_CHANNLE_MSG_RECIVE", MNSandbox.SandboxContext())
    end
    if NewbieGuideManagerExt and not NewbieGuideManagerExt:GetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_IN_SOCIAL_ROOM) then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_miniwork",
        "miniui/miniworld/common"
      })
      GetInst("MiniUIManager"):OpenUI("FullGuideTmmTip", "miniui/miniworld/Guide", "FullGuideTmmTipAutoGen", {
        keep = true,
        content = GetS(28618),
        clickHideCb = function()
          local ctrl = GetInst("MiniUIManager"):GetCtrl("SocialRoomSimple")
          if ctrl then
            ctrl:ShowTeamBtnBubble(GetS(28620), ctrl.define.bubbleType.guide)
          end
          NewbieGuideManagerExt:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_IN_SOCIAL_ROOM, true)
          NewbieGuideManagerExt:SetGuideFlagByPos(NewbieGuideManagerExt.GUIDE_IN_SOCIAL_ROOM)
        end
      })
    end
  end
end

function SocialHallDataMgr:QuitSocialView()
  GetInst("MiniUIManager"):CloseUI("SocialHallAutoGen")
  GetInst("MiniUIManager"):CloseUI("OnlineFriendAutoGen")
  GetInst("MiniUIManager"):CloseUI("SocialRoomDetailAutoGen")
  GetInst("MiniUIManager"):CloseUI("SocialRoomSimpleAutoGen")
end

function SocialHallDataMgr:DoOnFriendNotify(fridData)
  if fridData then
    self._cacheFriendTeamSt = self._cacheFriendTeamSt or {}
    if not fridData.is_inteam then
      self._cacheFriendTeamSt[fridData.uin] = nil
    elseif "table" == type(fridData.inteam_exdata) and not self._cacheFriendTeamSt[fridData.uin] and fridData.inteam_exdata.leaderUin == fridData.uin then
      self._cacheFriendTeamSt[fridData.uin] = true
      local myVer = math.floor(GetClientInfo():clientVersion() / 256)
      if fridData.inteam_exdata.isPublicTeam and myVer == math.floor(fridData.clt_ver / 256) then
        SandboxLua.eventDispatcher:Emit(nil, self.SandEvt.FriendCreateTeam, MNSandbox.SandboxContext():SetData_Number("uin", fridData.uin):SetData_String("name", fridData.name))
      end
    end
  end
end

function SocialHallDataMgr:ReqWorldPlayerNum()
  local url = ClientUrl:GetUrlString("HttpCommon", "miniw/adapt?")
  local reqParams = {
    act = "query_world_total"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  
  local function rpcCallBack(resp)
    local num = -1
    if "table" == type(resp) and 0 == resp.ret and "table" == type(resp.data) then
      num = tonumber(resp.data.world_total) or -1
    end
    SandboxLua.eventDispatcher:Emit(nil, self.SandEvt.WorldPlayerNum, MNSandbox.SandboxContext():SetData_Number("WorldPlayerNum", num))
  end
  
  ns_http.func.rpc(url, rpcCallBack, nil, nil, 2, true)
end

function SocialHallDataMgr:_InFunc_ExecuteJoinLogic(roomDesc, rptInfo)
  GetInst("SocialHallDataMgr"):RecordSocialRoom(roomDesc.aid, roomDesc.roomid)
  print("SocialHallDataMgr:_InFunc_ExecuteJoinLogic roomDesc:", table.tostring(roomDesc))
  local standby1 = 51
  local extraData
  if rptInfo and rptInfo.extraData then
    extraData = deep_copy_table(rptInfo.extraData)
    extraData.standby1 = standby1
  else
    extraData = {
      standby1 = standby1,
      standby2 = roomDesc.roomid,
      standby3 = roomDesc.player_num
    }
  end
  standReportEvent(rptInfo.sceneid, rptInfo.cardid, rptInfo.compid, "cloud_receive", extraData)
  GetInst("blackboardMgr"):write_cover(GameEnum.eBlackboardKey.eCachForGameJoinReport, rptInfo)
  local check, checkCode = AllRoomManager:CheckRoomDescCondition(roomDesc, AllRoomManager.RoomType.QuickupCloudServer)
  if not check then
    if 20 == checkCode then
      tips = GetS(572)
    elseif 10 == checkCode then
      tips = GetS(566)
    else
      tips = GetS(35888)
    end
    ShowGameTipsWithoutFilter(tips .. "(check" .. tostring(checkCode) .. ")")
    return true, "condition_break_" .. tostring(checkCode)
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    EnterMainMenuInfo.SwitchRoom = {
      roomDesc = roomDesc,
      rptInfo = rptInfo,
      isSocialHall = true
    }
    GoToMainMenu()
    return false
  else
    EnterMainMenuInfo.SocialHall = true
    self:SetReqingJoinSceneFinish()
    if rptInfo then
      GetInst("ReportGameDataManager"):NewGameJoinParam(rptInfo.sceneid, rptInfo.cardid, rptInfo.compid)
    end
    GetInst("ReportGameDataManager"):SetCId(roomDesc.aid)
    GetInst("RoomService"):EnterRoomByDesc(0, false, roomDesc, {notQuery = true})
    return false
  end
end

function SocialHallDataMgr:CloudRequestReport(rptInfo)
  local standby1 = 51
  local extraData
  if rptInfo.extraData then
    extraData = deep_copy_table(rptInfo.extraData)
    extraData.standby1 = standby1
  else
    extraData = {
      standby1 = standby1,
      standby2 = nil,
      standby3 = nil
    }
  end
  standReportEvent(rptInfo.sceneid, rptInfo.cardid, rptInfo.compid, "cloud_request", extraData)
end

function SocialHallDataMgr:ReqjoinSocialScene(exclude, rptInfo, callbackFunc)
  if "table" ~= type(exclude) then
    exclude = {}
  end
  local postStr = JSON:encode({adaptexclude = exclude})
  local https_header = "Content-Type: application/json;charset:utf-8"
  local url = ClientUrl:GetUrlString("HttpCommon", "miniw/adapt?")
  local reqParams = {
    act = "join_social_scene",
    country = string.upper(get_game_country())
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  
  local function rpcCallBack(retStr)
    ShowLoadLoopFrame2(false)
    GetInst("ReportGameDataManager"):ReSetBefJoinFailedParam(true)
    GetInst("ReportGameDataManager"):SetBefJoinFailedParamStandby1(GetInst("ReportGameDataManager"):GetGameJoinBeforeStageDefine().dealRoomInfoFail)
    local isFailed = true
    local faileReason = ""
    local cacheCid
    if getglobal("LoadingFrame"):IsShown() then
      faileReason = "other_game_loading"
    else
      repeat
        local resp = safe_string2table(retStr)
        if "table" ~= type(resp) then
          ShowGameTipsWithoutFilter(string.format("%s(%s)", GetS(28613), "notTable"))
          faileReason = "resp_notTable"
        elseif 0 ~= resp.ret then
          ShowGameTipsWithoutFilter(string.format("%s(%s)", GetS(28613), tostring(resp.ret)))
          faileReason = "resp_ret_is_" .. tostring(resp.ret)
        elseif "table" ~= type(resp.data) then
          ShowGameTipsWithoutFilter(string.format("%s(%s)", GetS(28613), "notData"))
          faileReason = "resp_data_not_table_" .. tostring(type(resp.data))
        elseif AllRoomManager.RoomType.QuickupCloudServer ~= GetInst("RoomService"):GetRoomType(resp.data) then
          ShowGameTipsWithoutFilter(string.format("%s(%s)", GetS(28613), "notCloud"))
          faileReason = "resp_data_not_cloud"
        else
          local roomDesc = resp.data
          if tonumber(roomDesc.player_num) and tonumber(roomDesc.room_cap) then
            GetInst("ReportGameDataManager"):SetBefJoinFailedParamByRoomNums(tonumber(roomDesc.room_cap), tonumber(roomDesc.player_num))
          end
          cacheCid = roomDesc.aid
          isFailed, faileReason = self:_InFunc_ExecuteJoinLogic(roomDesc, rptInfo)
          break -- pseudo-goto
        end
      until true
    end
    if isFailed then
      if rptInfo then
        GetInst("ReportGameDataManager"):NewGameJoinParam(rptInfo.sceneid, rptInfo.cardid, rptInfo.compid)
      end
      GetInst("ReportGameDataManager"):SetCId(cacheCid)
      ReportBeforeJoinFailedCall(faileReason)
    end
    if callbackFunc then
      callbackFunc(isFailed == false)
    end
  end
  
  ShowLoadLoopFrame2(true, "SocialHallDataMgr:ReqjoinSocialScene", 70)
  ns_http.func.rpc_do_http_post(url, rpcCallBack, nil, postStr, https_header, 0, 30)
  self:CloudRequestReport(rptInfo)
end

function SocialHallDataMgr:ReqjoinDesSocialScene(roomid, rptInfo)
  if "table" ~= type(exclude) then
    exclude = {}
  end
  local url = ClientUrl:GetUrlString("HttpCommon", "miniw/adapt?")
  local reqParams = {
    act = "join_appoint_scene",
    sceneid = roomid,
    country = string.upper(get_game_country())
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  
  local function rpcCallBack(resp)
    if getglobal("LoadingFrame"):IsShown() then
      return
    end
    ShowLoadLoopFrame2(false)
    if "table" ~= type(resp) then
      ShowGameTipsWithoutFilter(string.format("%s(%s)", GetS(28613), "notTable"))
      return
    end
    if 0 ~= resp.ret then
      if resp.ret == 120296 then
        ShowGameTipsWithoutFilter(string.format("%s(%s)", GetS(566), tostring(resp.ret)))
      else
        ShowGameTipsWithoutFilter(string.format("%s(%s)", GetS(28613), tostring(resp.ret)))
      end
      return
    end
    if "table" ~= type(resp.data) then
      ShowGameTipsWithoutFilter(string.format("%s(%s)", GetS(28613), "notData"))
      return
    end
    if AllRoomManager.RoomType.QuickupCloudServer ~= GetInst("RoomService"):GetRoomType(resp.data) then
      ShowGameTipsWithoutFilter(string.format("%s(%s)", GetS(28613), "notCloud"))
      return
    end
    local roomDesc = resp.data
    self:_InFunc_ExecuteJoinLogic(roomDesc, rptInfo)
  end
  
  ShowLoadLoopFrame2(true, "SocialHallDataMgr:ReqjoinSocialScene")
  ns_http.func.rpc(url, rpcCallBack, nil, nil, 2, true)
  self:CloudRequestReport(rptInfo)
end

function SocialHallDataMgr:ReqJoinRandomSocialScene(exclude, rptInfo)
  if "table" ~= type(exclude) then
    exclude = {}
  end
  local postStr = JSON:encode({adaptexclude = exclude})
  local https_header = "Content-Type: application/json;charset:utf-8"
  local url = ClientUrl:GetUrlString("HttpCommon", "miniw/adapt?")
  local reqParams = {
    act = "join_random_scene",
    country = string.upper(get_game_country())
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  
  local function rpcCallBack(retStr)
    if getglobal("LoadingFrame"):IsShown() then
      return
    end
    ShowLoadLoopFrame2(false)
    local resp = safe_string2table(retStr)
    if "table" ~= type(resp) then
      ShowGameTipsWithoutFilter(string.format("%s(%s)", GetS(28613), "notTable"))
      return
    end
    if 0 ~= resp.ret then
      ShowGameTipsWithoutFilter(string.format("%s(%s)", GetS(28613), tostring(resp.ret)))
      return
    end
    if "table" ~= type(resp.data) then
      ShowGameTipsWithoutFilter(string.format("%s(%s)", GetS(28613), "notData"))
      return
    end
    if AllRoomManager.RoomType.QuickupCloudServer ~= GetInst("RoomService"):GetRoomType(resp.data) then
      ShowGameTipsWithoutFilter(string.format("%s(%s)", GetS(28613), "notCloud"))
      return
    end
    local roomDesc = resp.data
    self:_InFunc_ExecuteJoinLogic(roomDesc, rptInfo)
  end
  
  ShowLoadLoopFrame2(true, "SocialHallDataMgr:ReqjoinSocialScene")
  ns_http.func.rpc_do_http_post(url, rpcCallBack, nil, postStr, https_header, 0, 30)
  self:CloudRequestReport(rptInfo)
end

function SocialHallDataMgr:ReqQuerySocialByUins(uins, callBack)
  uins = uins or {}
  callBack = callBack or function()
  end
  if not next(uins) then
    callBack({})
    return
  end
  local postBody = {uinlist = uins}
  local postStr = JSON:encode({adaptexclude = postBody})
  local https_header = "Content-Type: application/json;charset:utf-8"
  local url = ClientUrl:GetUrlString("HttpCommon", "miniw/adapt?")
  local reqParams = {
    act = "query_scenes_by_uins"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  
  local function rpcCallBack(retStr)
    local socialData = {}
    do
      local resp = safe_string2table(retStr)
      if "table" ~= type(resp) then
        TipsInDevEnv("rsp\230\160\188\229\188\143\233\148\153\232\175\175" .. tostring(retStr))
      elseif 0 ~= resp.ret then
        TipsInDevEnv("rsp.ret\228\184\141\228\184\1860 = " .. tostring(resp.ret))
      elseif "table" ~= type(resp.data) then
        TipsInDevEnv("rsp.data\228\184\141\230\152\175table, " .. tostring(resp.data))
      else
        local data = resp.data
        if next(data.scene_info) then
          for uin, uinInfo in pairs(data.uin_info or {}) do
            uin = tonumber(uin)
            local sceneInfo = data.scene_info[uinInfo.sceneid]
            if sceneInfo then
              sceneInfo.uins = sceneInfo.uins or {}
              table.insert(sceneInfo.uins, uin)
              sceneInfo.sortValue = math.max(sceneInfo.sortValue or 0, uinInfo.time or 0)
            end
          end
          local curVersion = GetClientInfo():clientVersion()
          local myVer = math.floor(curVersion / 256)
          for socialId, sceneInfo in pairs(data.scene_info) do
            if sceneInfo.uins and next(sceneInfo.uins) and "string" == type(sceneInfo.version) and sceneInfo.sortValue then
              local roomVer = math.floor(GetClientInfo():clientVersionFromStr(sceneInfo.version) / 256)
              if roomVer == myVer then
                sceneInfo.roomid = socialId
                table.insert(socialData, sceneInfo)
              end
            end
          end
        else
        end
      end
    end
    callBack(socialData)
  end
  
  ns_http.func.rpc_do_http_post(url, rpcCallBack, nil, postStr, https_header, 0, 30)
end

function SocialHallDataMgr:ReqQueryCitySocials(page, callBack)
  local url = ClientUrl:GetUrlString("HttpCommon", "miniw/adapt?")
  page = page or 0
  local reqParams = {
    act = "query_city_scenes",
    pageidx = page
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  local socials = {}
  
  local function rpcCallBack(resp)
    if "table" ~= type(resp) then
      TipsInDevEnv("rsp\230\160\188\229\188\143\233\148\153\232\175\175" .. tostring(retStr))
    elseif 0 ~= resp.ret then
      TipsInDevEnv("rsp.ret\228\184\141\228\184\1860 = " .. tostring(resp.ret))
    elseif "table" ~= type(resp.data) then
      TipsInDevEnv("rsp.data\228\184\141\230\152\175table, " .. tostring(resp.data))
    else
      repeat
        socials = resp.data or {}
        break -- pseudo-goto
      until true
    end
    callBack(socials)
  end
  
  ns_http.func.rpc(url, rpcCallBack, nil, nil, 2, true)
end

function SocialHallDataMgr:ReqSyncInteractiveData(uins, dataType)
  if "table" ~= type(uins) then
    uins = {}
  end
  if #uins == 0 then
    return
  end
  local postStr = JSON:encode({
    adaptexclude = {uinlist = uins, datatype = dataType}
  })
  local https_header = "Content-Type: application/json;charset:utf-8"
  local url = ClientUrl:GetUrlString("HttpCommon", "miniw/adapt?")
  local reqParams = {
    act = "sync_interactive_data"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  
  local function rpcCallBack(retStr)
  end
  
  ns_http.func.rpc_do_http_post(url, rpcCallBack, nil, postStr, https_header, 0, 30)
end

function SocialHallDataMgr:ReqSyncSvrSetting(data)
  local postStr = JSON:encode({adaptexclude = data})
  local https_header = "Content-Type: application/json;charset:utf-8"
  local url = ClientUrl:GetUrlString("HttpCommon", "miniw/adapt?")
  local reqParams = {
    act = "sync_setting"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  
  local function rpcCallBack(retStr)
    print("sync_setting restr:" .. tostring(retStr))
  end
  
  ns_http.func.rpc_do_http_post(url, rpcCallBack, nil, postStr, https_header, 0, 30)
end

function SocialHallDataMgr:ReqGetSvrSetting()
  local url = ClientUrl:GetUrlString("HttpCommon", "miniw/adapt?")
  local reqParams = {
    act = "get_setting"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  local socials = {}
  local myuin = AccountManager:getUin()
  
  local function rpcCallBack(resp)
    if myuin == AccountManager:getUin() then
      self.__lastSyncSvrSettingUin = myuin
      if "table" ~= type(resp) then
        TipsInDevEnv("rsp\230\160\188\229\188\143\233\148\153\232\175\175" .. tostring(retStr))
        return
      end
      if 0 ~= resp.ret then
        TipsInDevEnv("rsp.ret\228\184\141\228\184\1860 = " .. tostring(resp.ret))
        return
      end
      self:ResetSvrSettingCache(resp.data)
    end
  end
  
  ns_http.func.rpc(url, rpcCallBack, nil, nil, 2, true)
end

function SocialHallDataMgr:ResetSvrSettingCache(data)
  if "table" == type(data) and nil ~= data.IntraCityClose then
    self:SetLocUploadSwitch(not data.IntraCityClose, false)
  end
end

function SocialHallDataMgr:CheckNeedSyncSvrSetting()
  if self.__lastSyncSvrSettingUin ~= AccountManager:getUin() then
    self:ReqGetSvrSetting()
  end
end

function SocialHallDataMgr:ReqSwitchSocialScene(mapid, roomid, rptInfo)
  local exclude = self:GetExcluedRooms(mapid, roomid)
  self:ReqjoinSocialScene(exclude, rptInfo)
end

function SocialHallDataMgr:TryParseExtend(extend)
  local data = {}
  if extend then
    if type(extend) == "string" and 0 < #extend then
      local url_decode_jsonStr = url_decode(extend)
      local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
      data = JSON:decode(base64_decode_jsonStr)
    elseif type(extend) == "table" then
      data = extend
    end
  end
  return data
end

function SocialHallDataMgr:SendChannleHallTeamInvite(playerCount, gameType, teamid)
  local preContent = string.format(GetS(28622), playerCount, gameType)
  local content = preContent
  local extend = {
    shareType = "link_joinTeam",
    bubble = GetInst("ChatBubbleMgr"):GetCurrentUsingBubble(),
    inviteRspUins = AccountManager:getUin(),
    inviteTime = getServerNow(),
    teamVer = GetClientInfo():clientVersionStr(),
    team_id = teamid
  }
  local extendStr = JSON:encode(extend)
  ClientCurGame:sendChat(content, 0, 0, get_game_lang(), extendStr)
end

function SocialHallDataMgr:GenTeamOrganizeToken(playerCount, gameType)
  if not self.teamOrganize.token or playerCount and self.teamOrganize.playerCount ~= playerCount or gameType and self.teamOrganize.gameType ~= gameType then
    self.teamOrganize.token = gen_gid()
  end
  self.teamOrganize.playerCount = playerCount or 6
  self.teamOrganize.gameType = gameType or ""
  return self.teamOrganize.token
end

function SocialHallDataMgr:ClearTeamOrganize()
  self.teamOrganize = {}
end

function SocialHallDataMgr:SendChannleHallTeamOrganize(playerCount, gameType)
  local preContent = string.format(GetS(28622), playerCount, gameType)
  local content = preContent
  local extend = {
    shareType = "link_organizeTeam",
    bubble = GetInst("ChatBubbleMgr"):GetCurrentUsingBubble(),
    inviteRspUins = AccountManager:getUin(),
    inviteTime = getServerNow(),
    teamVer = GetClientInfo():clientVersionStr(),
    token = self:GenTeamOrganizeToken(playerCount, gameType)
  }
  local extendStr = JSON:encode(extend)
  ClientCurGame:sendChat(content, 0, 0, get_game_lang(), extendStr)
end

function SocialHallDataMgr:ReqOrganizeTeam(uin, token)
  if uin and token then
    local function func()
      AccountManager:route("SocialHallDataMgr.organize_team_req", uin, {token = token})
    end
    
    if not threadpool.running then
      threadpool:work(func)
    else
      func()
    end
  end
end

function SocialHallDataMgr:OrganizeTeamNotify(teamid)
  local waitUins = self.teamOrganize.waitUins or {}
  self.teamOrganize.waitUins = nil
  if 0 < #waitUins then
    local function func()
      if teamid then
        AccountManager:routemore("SocialHallDataMgr.organize_team_resp", table.concat(waitUins, ","), {code = 0, teamid = teamid})
      else
        AccountManager:routemore("SocialHallDataMgr.organize_team_resp", table.concat(waitUins, ","), {code = 1})
      end
    end
    
    if not threadpool.running then
      threadpool:work(func)
    else
      func()
    end
  end
end

function SocialHallDataMgr:ReqHttpWorldChatLeftCount(call)
  local reqParams = {
    act = "fetch_chatmsg_userdata"
  }
  local url = g_http_root .. "/miniw/imchat?"
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, function(ret)
    if ret and type(ret) == "table" and ret.ret == 0 then
      if call then
        call(ret.data)
      end
    elseif call then
      call(nil)
    end
  end, nil, nil, true, true)
end

function SocialHallDataMgr:ReportEvent(card_id, comp_id, event_code, extend)
  local scene_id = 1003
  standReportEvent(scene_id, card_id, comp_id, event_code, extend)
end

function SocialHallDataMgr:GetSendChatData()
  local list = self:GetChannlList(self.channleKeys.FRIEND)
  local uinKeys, friends = self:GetFriends()
  local currentList = {}
  for i, v in ipairs(list.idxlist) do
    if uinKeys[v] then
      table.insert(currentList, v)
    end
  end
  local channles = {
    "1_" .. self.sendColect[self.channleKeys.HALL],
    "2_" .. self.sendColect[self.channleKeys.WORLD],
    "3_" .. #currentList .. "_" .. self.sendColect[self.channleKeys.FRIEND],
    "4_" .. self.sendColect[self.channleKeys.TEAM]
  }
  local allCount = 0
  for k, v in pairs(self.sendColect) do
    allCount = allCount + v
  end
  return allCount, channles
end

function SocialHallDataMgr:OnMyTeamDataChanged(paramData)
  if RoomInteractiveData:IsSocialHallRoom() then
    RoomInteractiveData:NotifyMyTeamDesc()
    local teamService = GetInst("TeamupService")
    local myuin = AccountManager:getUin()
    if teamService:IsInTeam(myuin) and not teamService:IsLeader(myuin) then
      self:ClearTeamOrganize()
    elseif paramData.oldIsInTeam and not teamService:IsInTeam(myuin) then
      self:ClearTeamOrganize()
    end
  end
end

function SocialHallDataMgr:HandleRentCloudNotifyMemberTeamDesc(content)
  if not content.fromuin or content.fromuin <= 0 or content.fromuin == AccountManager:getUin() then
    return
  end
  if content.id then
    self.memberTeamDescs[content.fromuin] = content
  else
    self.memberTeamDescs[content.fromuin] = nil
  end
end

function SocialHallDataMgr:GetBubbleSwitch()
  local swType = tonumber(getkv("SocialSet_Bubble")) or 0
  local outTime = tonumber(getkv("SocialSet_BubbleOverTime")) or 0
  return outTime < os.time() or swType == self.BubbleSwType.open, swType
end

function SocialHallDataMgr:SetBubbleSwitch(swType)
  setkv("SocialSet_Bubble", swType)
  if swType == self.BubbleSwType.close5m then
    setkv("SocialSet_BubbleOverTime", os.time() + 300)
  elseif swType == self.BubbleSwType.close30m then
    setkv("SocialSet_BubbleOverTime", os.time() + 1800)
  elseif swType == self.BubbleSwType.close60m then
    setkv("SocialSet_BubbleOverTime", os.time() + 3600)
  end
end

function SocialHallDataMgr:GetStrangeTeamInviteSwitch()
  local value = getkv("SocialSet_StrangeTeamInvite")
  if nil == value then
    return true
  else
    return value and true or false
  end
end

function SocialHallDataMgr:SetStrangeTeamInviteSwitch(value)
  return setkv("SocialSet_StrangeTeamInvite", value)
end

function SocialHallDataMgr:GetMiniChatPosLockSwitch()
  local value = getkv("SocialSet_MiniChatPosLock")
  if nil == value then
    return true
  else
    return value and true or false
  end
end

function SocialHallDataMgr:SetMiniChatPosLockSwitch(value)
  return setkv("SocialSet_MiniChatPosLock", value)
end

function SocialHallDataMgr:SetMiniChatLastPos(x, y)
  return setkv("SocialSet_MiniChatLastPos", string.format("%s_%s", tostring(x), tostring(y)))
end

function SocialHallDataMgr:GetMiniChatLastPos()
  local value = getkv("SocialSet_MiniChatLastPos")
  local pos = string.split(tostring(value), "_") or {}
  local x, y = tonumber(pos[1]), tonumber(pos[2])
  if x and y then
    return x, y
  else
    return nil, nil
  end
end

function SocialHallDataMgr:GetLocUploadSwitch()
  local value = getkv("SocialSet_LocUpload")
  if nil == value then
    return true
  else
    return value and true or false
  end
end

function SocialHallDataMgr:SetLocUploadSwitch(value, syncToServer)
  if syncToServer then
    threadpool:work(function()
      self:ReqSyncSvrSetting({
        IntraCityClose = not value
      })
    end)
  end
  return setkv("SocialSet_LocUpload", value)
end

function SocialHallDataMgr:GetPlayerProfile(uin, call)
  if self.profileCache[tonumber(uin)] then
    if call then
      call(self.profileCache[tonumber(uin)])
    end
  else
    ns_playercenter.func.WWW_get_player_profile(uin, function(ret_)
      if ret_ and ret_.ret == 0 and ret_.profile and ret_.profile.RoleInfo then
        self.profileCache[tonumber(uin)] = ret_.profile
        if call then
          call(ret_.profile)
        end
      end
    end)
  end
end

function SocialHallDataMgr:JoinTeamFinish(isOk)
  print("SocialHallDataMgr:JoinTeamFinish", isOk)
  if isOk then
    local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
    taskMgr:TriggerUserTask(UserTaskReportType.SocialHallTask_JoinTeam, nil, 1)
  end
end

function SocialHallDataMgr:SendChatFinish(isOk)
  print("SocialHallDataMgr:SendChatFinish", isOk)
  if isOk then
    local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
    taskMgr:TriggerUserTask(UserTaskReportType.SocialHallTask_Talk, nil, 1)
  end
end

function SocialHallDataMgr:EnterMapFinish(isOk)
  print("SocialHallDataMgr:EnterMapFinish", isOk)
  if isOk then
    local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
    taskMgr:TriggerUserTask(UserTaskReportType.SocialHallTask_EnterMap, nil, 1)
  end
end

function SocialHallDataMgr:JumpToSocialScene(callbackFunc)
  self.isReqingJoinScene = true
  threadpool:work(function()
    xpcall(function()
      local rptInfo = {
        sceneid = 9999,
        cardid = "MINI_HOMEPAGE_MAINFUNCTION_1",
        compid = "SocialHallButton"
      }
      GetInst("SocialHallDataMgr"):ReqjoinSocialScene(nil, rptInfo, function(isOK)
        print("\232\183\179\232\189\172\231\164\190\228\186\164\229\164\167\229\142\133 isOK=", isOK)
        SetEnterMainMenuBy("socialhall")
        self:SetReqingJoinSceneFinish()
        if callbackFunc then
          callbackFunc(isOK)
        end
      end)
    end, function()
      print(gDebugTraceback())
    end)
  end)
end

function SocialHallDataMgr:SetReqingJoinSceneFinish()
  self.isReqingJoinScene = false
end

function SocialHallDataMgr:GetIsReqingJoinScene()
  return self.isReqingJoinScene
end

function SocialHallDataMgr:ResetChatMsgTranslateData(transText, itemMsg, idx, currentChannel)
  print("SocialHallDataMgr:ResetChatMsgTranslateData", transText, itemMsg, idx, currentChannel)
  local msgList = self:GetChannleMsg(currentChannel, itemMsg.uin, nil)
  if msgList and msgList.msg and msgList.msg[idx] then
    local targetMsg = msgList.msg[idx]
    targetMsg.translateContent = transText
  else
    print("SocialHallDataMgr:ResetChatMsgTranslateData msgList nil")
  end
end

function SocialHallDataMgr:GetDisplayMsgText(msgData)
  local contentText = msgData.usingTranslate and msgData.translateContent or msgData.text or msgData.content or ""
  return contentText
end
