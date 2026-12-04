local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
if CltVersion < 4352 then
  return
end
_G.friendservice = {
  enabled = true,
  test = 4608 <= CltVersion,
  myfrienduins = {},
  myfriends = {},
  myfriendsPulled = false,
  myfriendsLastReadTimes = {},
  myfriendsUnreadUinSet = {},
  myfriendHomes = {},
  myfriendsBrief = {},
  myfriendsCount = 0,
  chatMessages = {},
  notsend_chatMsg = {},
  blacklist = {},
  askingAddFriendUsers = {},
  askingAddFriendUnreadUinSet = {},
  lastReportLocationTime = 0,
  mylongitude = 0,
  mylatitude = 0,
  phoneContactsAll = {},
  phoneContactsPulling = false,
  phoneContactsPulled = false,
  phonePlayers = {},
  phonePlayersPulling = false,
  nearbyFriends = {},
  nearbyFriendsPages = 0,
  pullingNearbyPlayers = false,
  followinguins = {},
  followingPlayers = {},
  fansuins = {},
  fansPlayers = {},
  flagIds = {},
  haveReadChatTips = false,
  last_is_in_game = false,
  myqrcode_generated = false,
  myqrcode_path = "data/http/thumbs/myqrcode.png_",
  myqrcodeshare_path = "data/http/thumbs/myqrcodeshare.png_",
  playerdataCache = {},
  downloadThumbnailRoot = "data/http/thumbs/",
  last_update_time1 = 0,
  last_update_time30 = 0,
  qq_authorize = {},
  unreadQQAuthorize = false,
  MSG_SHOW_TYPE = {except_self = 1},
  UserVersionList = {},
  groupchat_switch = false,
  groupchat_isForbbiden = false,
  groupchat_forbbidenTime = 0,
  group = {},
  groupmsg = {},
  groupmembers = {},
  groupUnreadIdSet = {},
  needReqForLastTenGroupChatMsg = true,
  allowInvitedToGroup = 0,
  isOpenAutoEnterGroup = GetClientInfo():getGameData("AutoAddGroup"),
  isOtherOpenAutoEnterGroup = 0,
  clientType = FriendMgr and FriendMgr.Add_Apply_Friends,
  groupApply = {},
  askingGroupRedFlag = false,
  addFriendUin = 0,
  popMsg = {},
  showAskAddFriend = false,
  myQQfriends = {},
  myQQfriendUins = {},
  myQQfriendsCfg = {
    nextIndex = 0,
    totalPlayFriendNum = 0,
    getMaxNum = 50,
    QQvip = {isNeedPull = true, isVip = 0},
    ret_code = {reqend = -1, openstringfailed = -2}
  },
  msgTag = {Chat = "chat", Group = "group"},
  offlineChatMsgList = {
    group = {},
    chat = {}
  },
  friendBubbleInfo = {
    0,
    0,
    0
  },
  friendBubbleDisplayFlag = {
    false,
    false,
    false
  },
  friendBubbleFirstTimeReqUnReadMsg = false,
  load = function()
    local data = container:load_from_file("friend_" .. AccountManager:getUin())
    print("friend load data", data)
    if data then
      friendservice.myfrienduins = data.myfrienduins or {}
      friendservice.myfriends = data.myfriends or {}
      friendservice.blacklist = data.blacklist or {}
      friendservice.myfriendsLastReadTimes = data.myfriendsLastReadTimes
      friendservice.chatMessages = data.chatMessages or {}
      friendservice.myfriendsUnreadUinSet = data.myfriendsUnreadUinSet or {}
      friendservice.groupUnreadIdSet = data.groupUnreadIdSet or {}
      friendservice.askingAddFriendUsers = data.askingAddFriendUsers or {}
      friendservice.followingPlayers = data.followingPlayers or {}
      friendservice.fanPlayers = data.fanPlayers or {}
      friendservice.haveReadChatTips = data.haveReadChatTips
      if data.qq_authorize then
        friendservice.qq_authorize = data.qq_authorize
        friendservice.unreadQQAuthorize = data.unreadQQAuthorize
      end
      FixChatMessage()
      CheckCltVerKeyMyfriends()
      return true
    else
      return false
    end
  end,
  save = function()
    RemoveMyFriend(0)
    RemoveGroupData(0)
    local data = {
      myfrienduins = friendservice.myfrienduins,
      myfriends = friendservice.myfriends,
      blacklist = friendservice.blacklist,
      myfriendsLastReadTimes = friendservice.myfriendsLastReadTimes,
      chatMessages = friendservice.chatMessages,
      myfriendsUnreadUinSet = friendservice.myfriendsUnreadUinSet,
      groupUnreadIdSet = friendservice.groupUnreadIdSet,
      askingAddFriendUsers = friendservice.askingAddFriendUsers,
      followingPlayers = friendservice.followingPlayers,
      fanPlayers = friendservice.fanPlayers or {},
      haveReadChatTips = friendservice.haveReadChatTips,
      qq_authorize = friendservice.qq_authorize
    }
    print("friendservice save", friendservice.qq_authorize, friendservice.unreadQQAuthorize)
    return container:save_to_file("friend_" .. AccountManager:getUin(), data)
  end,
  getserver = function()
    return ClientUrl:GetUrlString("HttpFriend")
  end,
  is_in_game = function()
    if ClientCurGame and AccountManager then
      local ret = ClientCurGame:isInGame() and not IsLanRoom
      if ret and GetClientInfo() then
        if AccountManager:getMultiPlayer() > 0 then
          if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
            if RentPermitCtrl:IsQuickUpRentDebugRoom() then
              return false
            end
            return ret, RentPermitCtrl:GetRentRoomID(), RoomInteractiveData.RoomInfoMgr:GetShareCurRoomParam()
          else
            local roomID = ClientCurGame:getHostUin()
            local extraData = RoomInteractiveData.RoomInfoMgr:GetShareCurRoomParam()
            if IsInHomeLandMap and IsInHomeLandMap() then
              roomID = gFunc_GetHomeGardenWorldIDByUin(roomID)
              if extraData and extraData.roomID then
                extraData.roomID = roomID
              end
            end
            return ret, tostring(roomID), extraData
          end
        else
          return ret, tostring(ClientCurGame:getHostUin()), {canFriendTrace = false}
        end
      else
        return ret
      end
    else
      return false
    end
  end,
  is_show_fujin = function()
    if GetClientInfo():isPC() or IsOverseasVer and IsOverseasVer() then
      return false
    else
      return true
    end
  end,
  is_show_cellphone = function()
    if GetClientInfo():isPC() or IsOverseasVer and IsOverseasVer() or if_show_cellphone and not if_show_cellphone() then
      return false
    else
      return true
    end
  end,
  getFriendIndex = function(uin)
    local nSelf = -1
    for i = 1, #friendservice.myfriends do
      if uin == friendservice.myfriends[i].uin then
        nSelf = i
        break
      end
    end
    return nSelf
  end,
  ret_code = {
    success = 0,
    param_error = 1,
    sign_error = 2,
    no_src_uin = 3,
    no_des_uin = 4,
    to_self = 5,
    is_friend = 6,
    has_apply = 7,
    friend_limit = 8,
    toapply_limit = 9,
    beapply_limit = 10,
    no_data = 11,
    no_apply = 12,
    msg_too_long = 13,
    proxy_error = 14,
    not_friend = 15,
    no_attention = 16,
    has_attention = 17,
    outof_limit = 18,
    page_error = 19,
    attention_limit = 20
  },
  friend_relation = {
    friend_toapply = 0,
    friend_beapply = 1,
    friend_oneway = 2,
    friend_eachother = 3,
    friend_toattention = 4,
    friend_beattention = 5,
    friend_black = 6,
    friend_qq = 7
  },
  loadgroup = function()
    friendservice.group = {}
    friendservice.groupmsg = {}
    friendservice.groupmembers = {}
    local data = container:load_from_file("groupchat_member_" .. AccountManager:getUin())
    print("friendservice-loadgroup", data)
    if data then
      friendservice.groupmembers = data.groupmembers or {}
    end
    local data = container:load_from_file("groupchat_msg_" .. AccountManager:getUin())
    if data then
      friendservice.groupmsg = data.groupmsg or {}
    end
    if not friendservice.groupmsg.msg then
      friendservice.groupmsg.msg = {}
    end
    friendservice.clientType = FriendMgr.Add_Apply_Friends
    GroupIconClass:InitMembersData()
    threadpool:work(function()
      threadpool:wait(0.2)
      ReqGroupChatList()
      ReqAddGroupList()
      ReqLeaveGroupList()
      UpdateGroupChatFrame()
    end)
  end,
  savegroup_member = function()
    local data = {
      groupmembers = friendservice.groupmembers
    }
    return container:save_to_file("groupchat_member_" .. AccountManager:getUin(), data)
  end,
  savegroup_msg = function()
    local data = {
      groupmsg = friendservice.groupmsg
    }
    if data then
      local needSave = false
      local groupmsg = friendservice.groupmsg
      if not groupmsg.lastSaveTime then
        groupmsg.lastSaveTime = groupmsg.lastMsgTime
        needSave = true
      elseif groupmsg.lastMsgTime - groupmsg.lastSaveTime >= 5 then
        groupmsg.lastSaveTime = groupmsg.lastMsgTime
        needSave = true
      end
    end
    if needSave then
      return container:save_to_file("groupchat_msg_" .. AccountManager:getUin(), data)
    end
  end,
  savegroup_msg_manual = function()
    local data = {
      groupmsg = friendservice.groupmsg
    }
    return container:save_to_file("groupchat_msg_" .. AccountManager:getUin(), data)
  end,
  getgroupserver = function()
    return ClientUrl:GetUrlString("HttpFriendGroup")
  end,
  commonReqInterface = function(self, url, raw_stirng)
    local timeout = 30
    local seq = gen_gid()
    raw_stirng = raw_stirng or false
    if raw_stirng then
      ns_http.func.rpc_string(url, function(ret)
        threadpool:notify(seq, ErrorCode.OK, ret)
      end, nil, nil, true)
    else
      ns_http.func.rpc(url, function(ret)
        threadpool:notify(seq, ErrorCode.OK, ret)
      end, nil, nil, true)
    end
    return threadpool:wait(seq, timeout)
  end,
  searchFuzzyFriend = function(self, searchTxt)
    local url = mapservice.getserver() .. "/miniw/map/?act=search_by_key&type=player&key=" .. searchTxt
    url = UrlAddAuth(url)
    local code, ret = friendservice:commonReqInterface(url)
    if code == ErrorCode.OK then
      if ret and ret.ret == 0 and ret.data.msg and type(ret.data.msg) == "table" then
        local uins = {}
        local maxUinNum = FriendMgr:GetSearchPullCfg().search_max_num
        for i = 1, #ret.data.msg do
          uins[#uins + 1] = tonumber(ret.data.msg[i].id)
          FriendMgr:SetFriendFlagId(uins[#uins], ret.data.msg[i].flagId)
          if maxUinNum <= #uins then
            break
          end
        end
        return code, uins
      else
        return ErrorCode.FAILED
      end
    else
      return code
    end
  end,
  respSearchFriendUins = function(self, uins)
    if uins then
      local code, ret = self:searchBatchFriends(uins)
      if code == ErrorCode.OK then
        local datas = {}
        if ret and next(ret) then
          for k, v in pairs(ret) do
            datas[#datas + 1] = v
          end
        end
        return code, datas
      else
        return code
      end
    else
      return ErrorCode.FAILED
    end
  end,
  searchBatchFriends = function(self, uins, isSimpe)
    uins = uins or {}
    local code, ret = BuddyManager:batch_friend_info(uins, isSimpe)
    print("searchBatchFriends code ", code)
    if code == ErrorCode.OK then
      return code, ret
    else
      return code
    end
  end,
  filterExistUins = function(self, uins)
    local existData
    local tempUins = {}
    for index = 1, #uins do
      existData = friendservice.playerdataCache[uins[index]]
      if not existData or not next(existData) then
        tempUins[#tempUins + 1] = uins[index]
      end
    end
    return tempUins
  end,
  filterValidFriends = function(self, uins)
    uins = uins or {}
    local searchUins = self:filterExistUins(uins)
    local code, datas = self:respSearchFriendUins(searchUins)
    local validDatas = {}
    if code == ErrorCode.OK then
      local tempRespData = {}
      local respData
      for index = 1, #datas do
        if datas[index].baseinfo and next(datas[index].baseinfo) then
          respData = ParseFriendData(datas[index])
          if respData and next(respData) and respData.uin then
            tempRespData[respData.uin] = respData
            FriendMgr:ReportFriendShowStandData(FriendMgr.DlgType_SearchFriendFrame, respData.uin)
          end
        end
      end
      local existData
      respData = nil
      for i = 1, #uins do
        existData = friendservice.playerdataCache[uins[i]]
        respData = tempRespData[uins[i]]
        if existData and next(existData) then
          validDatas[#validDatas + 1] = existData
        elseif respData and next(respData) then
          validDatas[#validDatas + 1] = respData
        end
      end
      return code, validDatas
    else
      return code, validDatas
    end
  end,
  reqRecommendFriend = function(self)
    local s2, s2t, s2tpure = get_login_sign()
    local now_ = os.time()
    local base_url = GePushUrl()
    if isAbroadEvn() then
      base_url = ClientUrl:GetUrlString("HttpCommon")
    end
    local url = base_url .. "/miniw/social_proxy?cmd=get_interested_user"
    local uin_ = AccountManager:getUin() or get_default_uin()
    local md5 = gFunc_getmd5(now_ .. s2 .. uin_)
    local token = gFunc_getmd5(now_ .. s2t .. uin_)
    local terminal_model = gFunc_getOnlyDeviceModel()
    local device_id = GetClientInfo():getDeviceID()
    local section = gFunc_getGameZone()
    url = url .. s2t .. "&time=" .. now_ .. "&token=" .. token .. "&auth=" .. md5 .. "&terminal_model=" .. terminal_model .. "&device_id=" .. device_id .. "&section=" .. section
    if GetInst("GameHallDataManager") then
      local section = GetInst("GameHallDataManager"):SyncGetRoomConfig()
      if section then
        url = url .. "&game_section=" .. tostring(section)
      end
    end
    local code, ret = friendservice:commonReqInterface(url, true)
    if code == ErrorCode.OK then
      ret = JSON:decode(ret)
      if ret and ret.result == 0 and ret.user_list and type(ret.user_list) == "table" then
        local uins = {}
        local maxUinNum = FriendMgr:GetSearchPullCfg().recommend_max_num
        for i = 1, #ret.user_list do
          uins[#uins + 1] = tonumber(ret.user_list[i].uin)
          FriendMgr:SetFriendFlagId(uins[#uins], ret.user_list[i].flagId)
          if maxUinNum <= #uins then
            break
          end
        end
        return code, uins
      else
        return ErrorCode.FAILED
      end
    else
      return code
    end
  end,
  getNativeFileName = function(self, tag)
    if tag == friendservice.msgTag.Group then
      return "newOfflineGroupMsg"
    end
    return "newOfflineMsg"
  end,
  saveOfflineMsgList = function(self, tag)
    if not self:isTagValid(tag) then
      return
    end
    local fileName = self:getNativeFileName(tag)
    setkv(fileName, self.offlineChatMsgList[tag])
  end,
  initOfflineMsgList = function(self, tag)
    if not self:isTagValid(tag) then
      return
    end
    local nativeMsg
    local fileName = self:getNativeFileName(tag)
    nativeMsg = getkv(fileName) or {}
    self.offlineChatMsgList[tag] = {}
    for uin, msgList in pairs(nativeMsg) do
      if not self.offlineChatMsgList[tag][uin] then
        self.offlineChatMsgList[tag][uin] = {}
      end
      for sendTime, msg in pairs(msgList) do
        self.offlineChatMsgList[tag][uin][tostring(sendTime)] = msg
      end
    end
    if tag == friendservice.msgTag.Group then
      LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\230\150\176\230\182\136\230\129\175-\232\175\187\229\143\150\231\188\147\229\173\152\229\136\157\229\167\139\229\140\150=", self.offlineChatMsgList[tag])
    elseif tag == friendservice.msgTag.Chat then
      LogRedDot("\229\165\189\229\143\139-\230\156\170\232\175\187\230\182\136\230\129\175-\232\175\187\229\143\150\231\188\147\229\173\152\229\136\157\229\167\139\229\140\150=", self.offlineChatMsgList[tag])
    end
  end,
  addOfflineMsgList = function(self, tag, uin, unreadList)
    if not self:isTagValid(tag) then
      LogRedDot("\229\165\189\229\143\139-\233\157\158\230\179\149tag=", tag)
      return
    end
    if not unreadList or type(unreadList) ~= "table" then
      return
    end
    if not self.offlineChatMsgList[tag][uin] then
      self.offlineChatMsgList[tag][uin] = {}
    end
    for idx, v in pairs(unreadList) do
      local isRead = v[6] or 0
      if isRead ~= 2 then
        local sendTime = v[2] or v.send_time
        self.offlineChatMsgList[tag][uin][tostring(sendTime)] = v
        if tag == friendservice.msgTag.Group then
          LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\230\150\176\230\182\136\230\129\175-\230\150\176\229\162\158\231\188\147\229\173\152 uin=", uin, ",sendTime=", sendTime)
        elseif tag == friendservice.msgTag.Chat then
          LogRedDot("\229\165\189\229\143\139-\230\150\176\230\182\136\230\129\175-\230\150\176\229\162\158\231\188\147\229\173\152 uin=", uin, ",sendTime=", sendTime)
        end
      end
    end
  end,
  clearOfflineMsgList = function(self, tag, opId)
    if not self:isTagValid(tag) then
      return
    end
    self.offlineChatMsgList[tag][opId] = nil
    if tag == friendservice.msgTag.Group then
      LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\230\184\133\231\144\134\230\182\136\230\129\175\231\188\147\229\173\152 gorupId=", opId)
    elseif tag == friendservice.msgTag.Chat then
      LogRedDot("\229\165\189\229\143\139-\230\150\176\230\182\136\230\129\175-\230\184\133\231\144\134\230\182\136\230\129\175\231\188\147\229\173\152 opId=", opId)
    end
  end,
  isExistOfflineMsg = function(self, tag, uin, uniqueId)
    local unReadMsgList = self:getOfflineMsgListByTag(tag)
    if not unReadMsgList or not unReadMsgList[uin] then
      return false
    end
    if unReadMsgList[uin][tostring(uniqueId)] then
      return true
    end
    return false
  end,
  getOfflineMsgList = function(self, tag, uin)
    return self:getOfflineMsgListByTag(tag)[uin] or {}
  end,
  getUnReadUinList = function(self, tag)
    local unReadMsgList = self:getOfflineMsgListByTag(tag)
    local uinList = {}
    for uin, v in pairs(unReadMsgList) do
      table.insert(uinList, uin)
    end
    return uinList
  end,
  getOfflineUnReadMsgCnt = function(self, tag, uin)
    local cacheMsgList = self:getOfflineMsgListByTag(tag)
    if not cacheMsgList or not cacheMsgList[uin] then
      return 0
    end
    local unReadCnt = 0
    for k, v in pairs(cacheMsgList[uin]) do
      unReadCnt = unReadCnt + 1
    end
    return unReadCnt
  end,
  getOfflineMsgListByTag = function(self, tag)
    return self.offlineChatMsgList[tag] or {}
  end,
  isTagValid = function(self, tag)
    if tag == friendservice.msgTag.Chat or tag == friendservice.msgTag.Group then
      return true
    end
    LogRedDot("\229\165\189\229\143\139-\233\157\158\230\179\149tag ", tag, gDebugTraceback())
    return false
  end,
  refreshOfflineRedDot = function(self, tag)
    if not self:isTagValid(tag) then
      return
    end
    local dataType = NewRedDotConst.E_DataType.FriendChat
    local TAG = "\229\165\189\229\143\139-\230\150\176\230\182\136\230\129\175-\231\166\187\231\186\191"
    if tag == friendservice.msgTag.Group then
      TAG = "\229\165\189\229\143\139-\231\190\164\231\187\132-\230\150\176\230\182\136\230\129\175-\231\166\187\231\186\191"
      dataType = NewRedDotConst.E_DataType.FriendGroupChat
    end
    local total = 0
    local unReadUinList = friendservice:getUnReadUinList(tag)
    if tag == friendservice.msgTag.Chat then
      for idx, uin in ipairs(unReadUinList) do
        if friendservice.myfrienduins[uin] then
          local unReadMsgCnt = friendservice:getOfflineUnReadMsgCnt(tag, uin)
          total = total + unReadMsgCnt
          LogRedDot(TAG .. "-uin=", uin, ",\230\156\170\232\175\187\230\128\187\230\149\176\233\135\143=", unReadMsgCnt)
          NewRedDotMgr:UpdateRedDotItem(dataType, uin, unReadMsgCnt)
          NewRedDotMgr:RefreshRedDot(dataType)
        end
      end
    elseif tag == friendservice.msgTag.Group then
      for idx, groupId in ipairs(unReadUinList) do
        for _, groupData in ipairs(friendservice.group) do
          if groupId == groupData.groupid then
            local unReadMsgCnt = friendservice:getOfflineUnReadMsgCnt(tag, groupId)
            total = total + unReadMsgCnt
            LogRedDot(TAG .. "-groupId=", groupId, ",\230\156\170\232\175\187\230\128\187\230\149\176\233\135\143=", unReadMsgCnt)
            NewRedDotMgr:UpdateRedDotItem(dataType, groupId, unReadMsgCnt)
            NewRedDotMgr:RefreshRedDot(dataType)
          end
        end
      end
    end
    LogRedDot(TAG .. "-\230\156\170\232\175\187\230\128\187\230\149\176\233\135\143=", total)
  end
}
ChatGroupConfig = {}

function GetGroupListData()
  return friendservice.group
end

function GetFriendList()
  local t_ShowFriendList = {}
  if not isShouQPlatform() and not isIOSShouQ() then
    t_ShowFriendList = friendservice.myfriends
  else
    for i = 1, #friendservice.myfriends do
      if friendservice.myfriends[i].relation then
        if not friendservice.myfriends[i].relation.is_qq then
          table.insert(t_ShowFriendList, friendservice.myfriends[i])
        end
      else
        table.insert(t_ShowFriendList, friendservice.myfriends[i])
      end
    end
  end
  return t_ShowFriendList
end

function CheckCltVerKeyMyfriends()
  for i = 1, #friendservice.myfriends do
    if friendservice.myfriends[i].clt_ver == nil then
      friendservice.myfriends[i].clt_ver = 0
    end
    friendservice.myfriends[i].ingame_exdata = nil
  end
end

function FriendServiceRefreshOnLogin()
  if not friendservice.enabled then
    return
  end
  print("FriendServiceRefreshOnLogin uin=" .. AccountManager:getUin())
  friendservice.load()
  RefreshMyLocation(true, true)
  ReqMyFriendList()
  ReloadRecentPlaymate()
  if isShouQPlatform and isShouQPlatform() then
    threadpool:work(function()
      local function req_callback(ret)
        if getglobal(FriendMgr.DlgType_MyQQFriends):IsShown() then
          UpdateMyQQFriendList(true)
        elseif GetInst("UIManager"):GetCtrl("MiniLobbyShouQFriends", "uiCtrlOpenList") then
          GetInst("UIManager"):GetCtrl("MiniLobbyShouQFriends"):Refresh()
        else
          NeedUpdateMyFriendList = true
        end
      end
      
      ReqMyQQFriendList({callback = req_callback})
      threadpool:wait(3)
      ReqMyQQFriendList({callback = req_callback})
    end)
  end
  InitGroupChatService()
  CheckAndInitFriendBubbleService()
end

function FriendServiceRefreshOnSwitchAccount()
  if not friendservice.enabled then
    return
  end
  print("FriendServiceRefreshOnSwitchAccount uin=" .. AccountManager:getUin())
  FriendMgr:SetListViewReset(FriendMgr.DlgType_MyFriends, true)
  friendservice.myfrienduins = {}
  friendservice.myfriends = {}
  friendservice.myfriendsLastReadTimes = {}
  friendservice.myfriendsUnreadUinSet = {}
  friendservice.groupUnreadIdSet = {}
  friendservice.myfriendsPulled = false
  friendservice.chatMessages = {}
  friendservice.blacklist = {}
  friendservice.askingAddFriendUsers = {}
  friendservice.askingAddFriendUnreadUinSet = {}
  friendservice.followinguins = {}
  friendservice.followingPlayers = {}
  friendservice.fansuins = {}
  friendservice.fansPlayers = {}
  friendservice.last_is_in_game = false
  friendservice.last_is_in_game_token = gFunc_getmd5(table_tostring({}))
  friendservice.myqrcode_generated = false
  friendservice.lastReportLocationTime = 0
  friendservice.phoneContactsPulling = false
  friendservice.phoneContactsPulled = false
  friendservice.phoneContactsAll = {}
  friendservice.phonePlayers = {}
  friendservice.phonePlayersPulling = false
  friendservice.haveReadChatTips = false
  friendservice.nearbyFriends = {}
  friendservice.nearbyFriendsPages = 0
  friendservice.pullingNearbyPlayers = false
  friendservice.addFriendUin = 0
  friendservice.popMsg = {}
  friendservice.showAskAddFriend = false
  friendservice.qq_authorize = {}
  friendservice.unreadQQAuthorize = false
  friendservice.playerdataCache = {}
  friendservice.flagIds = {}
  friendservice.clientType = FriendMgr.Add_Apply_Friends
  friendservice.offlineChatMsgList = {
    chat = {},
    group = {}
  }
  friendservice.load()
  if getglobal("FriendFrame") and getglobal("FriendFrame"):IsShown() then
    FriendSwitchTabs(1)
  end
  RefreshMyLocation(true, true)
  ReqMyFriendList()
  ReloadRecentPlaymate()
  UpdateMyFriendList()
  UpdateChatMessages(true)
  UpdateNearbyFriendList(0)
  UpdateFollowingPlayers()
  FriendMgr:UpdateAddingFriendListView()
  InitGroupChatService()
  friendservice.friendBubbleFirstTimeReqUnReadMsg = false
  if friendservice.friendBubbleHandle then
    threadpool:kick(friendservice.friendBubbleHandle)
    friendservice.friendBubbleHandle = nil
  end
  friendservice.friendBubbleInfo = {
    0,
    0,
    0
  }
  friendservice.friendBubbleDisplayFlag = {
    false,
    false,
    false
  }
  CheckFriendBubbleNotify()
  CheckAndInitFriendBubbleService()
end

function FriendServiceRefreshOnLogouAccount()
  if not friendservice.enabled then
    return
  end
  print("FriendServiceRefreshOnSwitchAccount uin=" .. AccountManager:getUin())
  friendservice.myfrienduins = {}
  friendservice.myfriends = {}
  friendservice.myfriendsLastReadTimes = {}
  friendservice.myfriendsUnreadUinSet = {}
  friendservice.groupUnreadIdSet = {}
  friendservice.myfriendsPulled = false
  friendservice.chatMessages = {}
  friendservice.blacklist = {}
  friendservice.askingAddFriendUsers = {}
  friendservice.askingAddFriendUnreadUinSet = {}
  friendservice.followinguins = {}
  friendservice.followingPlayers = {}
  friendservice.last_is_in_game = false
  friendservice.myqrcode_generated = false
  friendservice.lastReportLocationTime = 0
  friendservice.phoneContactsPulling = false
  friendservice.phoneContactsPulled = false
  friendservice.phoneContactsAll = {}
  friendservice.phonePlayers = {}
  friendservice.phonePlayersPulling = false
  friendservice.haveReadChatTips = false
  friendservice.nearbyFriends = {}
  friendservice.nearbyFriendsPages = 0
  friendservice.pullingNearbyPlayers = false
  friendservice.qq_authorize = {}
  friendservice.unreadQQAuthorize = false
end

function FriendServiceUpdate()
  if not friendservice.enabled then
    return
  end
  local time = os.time()
  if time - friendservice.last_update_time1 >= 1 then
    friendservice.last_update_time1 = time
    RefreshMyLocation(false, true)
    if AccountManager and AccountManager.oplog then
      local cur_in_game, roomId, exdata = friendservice.is_in_game()
      local exdataStr = table_tostring(exdata or {})
      local token = gFunc_getmd5(exdataStr)
      local tokenChanged = friendservice.last_is_in_game_token ~= token
      if cur_in_game and (tokenChanged or not friendservice.last_is_in_game) then
        friendservice.last_is_in_game_token = token
        exdata.curPlayer = GetCurRoomPlayerNum()
        exdataStr = table_tostring(exdata or {})
        print("<<<<<<<<<<<<<<<<<<<<<<<<<<exdata", exdata)
        threadpool:work(function()
          AccountManager:oplog("ingame", roomId, exdataStr)
          print("Harkey151 exdataStr: ", exdata)
        end)
      elseif not cur_in_game and friendservice.last_is_in_game then
        threadpool:work(function()
          AccountManager:oplog("outgame")
        end)
      end
      friendservice.last_is_in_game = cur_in_game
    end
  end
  if time - friendservice.last_update_time30 >= 30 then
    friendservice.last_update_time30 = time
    RefreshMyLocation(true, false)
  end
end

function MyFriendsBriefKVInsert(uin, key, value)
  if not uin or not key then
    return
  end
  if not friendservice.myfriendsBrief then
    friendservice.myfriendsBrief = {}
  end
  local index = 0
  local mfb = friendservice.myfriendsBrief
  for i = 1, #mfb do
    if uin == mfb[i].uin then
      index = i
      break
    end
  end
  if 0 == index then
    local temp = {}
    temp.uin = uin
    temp[key] = value
    table.insert(friendservice.myfriendsBrief, temp)
  else
    friendservice.myfriendsBrief[index][key] = value
  end
end

function UpMyFriendsBrief()
  local mfsuin = friendservice.myfrienduins
  local upTime = os.time()
  if mfsuin and next(mfsuin) then
    for k, v in pairs(mfsuin) do
      if k ~= GetMiniCaptainUin() then
        local info = GetFriendDataByUin(k)
        local mfb = UinGetMyFriendsBrief(k)
        if mfb then
          mfb.name = info.name
          mfb.headmodel = info.headmodel
          mfb.headmd5 = info.headmd5
          mfb.headskin = info.headskin
          mfb.HasAvatar = info.HasAvatar
          mfb.headurl = info.headurl
          mfb.headframe = info.headframe
          mfb.uptime = upTime
        end
      end
    end
    local mfbl = friendservice.myfriendsBrief
    local i = 1
    while i <= #mfbl do
      if not mfbl[i].uptime or mfbl[i].uptime ~= upTime then
        table.remove(mfbl, i)
      else
        i = i + 1
      end
    end
  end
end

function GetMyFriendsBrief()
  return friendservice.myfriendsBrief
end

function IndexGetMyFriendsBrief(index)
  return friendservice.myfriendsBrief[index]
end

function UinGetMyFriendsBrief(uin)
  uin = tonumber(uin)
  local mfb = friendservice.myfriendsBrief
  for i = 1, #mfb do
    if mfb[i].uin == uin then
      return mfb[i]
    end
  end
  return nil
end

function NickNameGetMyFriendsBrief(nickname)
  local mfb = friendservice.myfriendsBrief
  for i = 1, #mfb do
    print("NickNameGetMyFriendsBrief", mfb[i].name, nickname, mfb[i].name == nickname)
    if mfb[i].name == nickname then
      return mfb[i]
    end
  end
  return nil
end

function MyFrindsBriefCount()
  return #friendservice.myfriendsBrief
end

function CreateFriendRequest(_path)
  local _server = friendservice.getserver()
  local builder = {
    server = _server,
    path = _path,
    url = _server .. _path,
    authparams = "",
    isAddQuestionMark = false,
    addparam = function(self, name, value, url_escape, notAuth)
      if name == "pushchannel" and value == nil then
        return self
      end
      if value == nil then
        value = ""
      end
      if self.isAddQuestionMark == true then
        self.url = self.url .. "&"
        if not notAuth and #self.authparams > 0 then
          self.authparams = self.authparams .. "&"
        end
      else
        self.isAddQuestionMark = true
        self.url = self.url .. "?"
      end
      if url_escape then
        self.url = self.url .. name .. "=" .. gFunc_urlEscape(value)
      else
        self.url = self.url .. name .. "=" .. value
      end
      if not notAuth then
        self.authparams = self.authparams .. name .. "=" .. value
      end
      return self
    end,
    finish = function(self)
      print("friend authparams= ", self.authparams)
      local md5 = gFunc_getmd5(self.authparams .. "f5711eb1640712de051e5aedc35329c3")
      self.url = self.url .. "&auth=" .. md5
      print("friend req = " .. self.url)
      return self.url
    end
  }
  return builder
end

function GetFriendDataByUin(uin, canPull, hideTips)
  for i = 1, #friendservice.myfriends do
    local fridData = friendservice.myfriends[i]
    if fridData and fridData.uin == uin then
      if fridData.needpull and canPull then
        for i = 1, 3 do
          local code, ret = BuddyManager:query_friend_info(fridData.uin)
          MiniLog("kekeke GetFriendDataByUin code", code, ret)
          if code == ErrorCode.OK then
            local tempData = GroupIconClass:CreateMemberData(fridData.uin, ret)
            GroupIconClass:SetMemberData(uin, tempData)
            OnFriendInfo(ret)
            return GetFriendDataByUin(uin)
          end
          if not hideTips then
            ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
          end
        end
        return nil
      else
        return fridData
      end
    end
  end
  return nil
end

function IsMyFriend(uin)
  return friendservice.myfrienduins[uin] == true
end

function GetAddFriendTime(uin)
  local mfb = UinGetMyFriendsBrief(uin)
  if mfb then
    return mfb.mark
  end
  for i = 1, #friendservice.myfriends do
    local friendData = friendservice.myfriends[i]
    if friendData.uin == uin then
      return friendData.mark
    end
  end
  return nil
end

function CanAddUinAsFriend(uin)
  if isShouQPlatform() then
    if #friendservice.myfriends >= MaxFriends then
      return false
    end
    local fridData = GetFriendDataByUin(uin)
    if fridData and fridData.relation then
      if fridData.relation.is_eachother and fridData.relation.is_qq and friendservice.myQQfriendsCfg.nextIndex == -1 and not friendservice.myQQfriends[tonumber(uin)] then
        return true
      end
      return false
    else
      return true
    end
  else
    if #friendservice.myfriends >= MaxFriends then
      return false
    end
    local fridData = GetFriendDataByUin(uin)
    if fridData then
      return fridData.relation and not fridData.relation.is_eachother or false
    else
      return true
    end
  end
end

function CanFollowPlayer(uin)
  if not friendservice.test then
    return false
  end
  for i = 1, #friendservice.followingPlayers do
    if friendservice.followingPlayers[i].uin == uin then
      return false
    end
  end
  return true
end

function GetFlowingPlayerData(uin)
  if type(uin) ~= "number" then
    return nil
  end
  for i = 1, #friendservice.followingPlayers do
    local fridData = friendservice.followingPlayers[i]
    if fridData.uin == uin then
      return fridData
    end
  end
  return nil
end

function GetFansPlayerData(uin)
  if type(uin) ~= "number" then
    return nil
  end
  for i = 1, #friendservice.fansPlayers do
    local fridData = friendservice.fansPlayers[i]
    if fridData.uin == uin then
      return fridData
    end
  end
  return nil
end

function getFriendRelationReqStr(p_op_uin)
  local op_uin_ = tonumber(p_op_uin or 0) or 0
  local self_uin_ = AccountManager:getUin()
  Log("call getFriendRelationReqStr " .. op_uin_ .. " / " .. self_uin_)
  if op_uin_ == self_uin_ then
    return ""
  end
  local ret_ = ""
  if 1000 <= op_uin_ and 1000 <= self_uin_ then
    local function sec_relation(r_)
      return (op_uin_ % 1777 * 13 + self_uin_ % 2111 * 17) % 5107 + r_
    end
    
    if IsMyFriend(op_uin_) then
      ret_ = "&relation=" .. sec_relation(8)
    else
      if GetFlowingPlayerData(op_uin_) then
        ret_ = "&relation=" .. sec_relation(16)
      else
      end
    end
  end
  return ret_
end

function DecodeRelation(relation)
  relation = relation or 0
  local ret = {
    is_toapply = LuaInterface:band(relation, LuaInterface:lshift(1, friendservice.friend_relation.friend_toapply)) ~= 0,
    is_beapply = LuaInterface:band(relation, LuaInterface:lshift(1, friendservice.friend_relation.friend_beapply)) ~= 0,
    is_oneway = LuaInterface:band(relation, LuaInterface:lshift(1, friendservice.friend_relation.friend_oneway)) ~= 0,
    is_eachother = LuaInterface:band(relation, LuaInterface:lshift(1, friendservice.friend_relation.friend_eachother)) ~= 0,
    is_toattention = LuaInterface:band(relation, LuaInterface:lshift(1, friendservice.friend_relation.friend_toattention)) ~= 0,
    is_beattention = LuaInterface:band(relation, LuaInterface:lshift(1, friendservice.friend_relation.friend_beattention)) ~= 0,
    is_black = LuaInterface:band(relation, LuaInterface:lshift(1, friendservice.friend_relation.friend_black)) ~= 0,
    is_qq = LuaInterface:band(relation, LuaInterface:lshift(1, friendservice.friend_relation.friend_qq)) ~= 0
  }
  ret.is_myfriend = ret.is_oneway or ret.is_eachother
  return ret
end

function DecodePlayerLocData(str)
  local location_encoded, uin = string.match(str, "([%a%d]+)_([%d\\-]+)")
  uin = tonumber(uin)
  print("player " .. uin)
  local distance = GEOHASH_get_distance2(location_encoded, friendservice.mylongitude, friendservice.mylatitude)
  return uin, distance
end

function InitLastChat(uin)
  if not uin then
    return 0
  end
  local friendData = GetFriendDataByUin(uin)
  if friendData then
    return friendData.last_chat or 0
  else
    return 0
  end
end

function CreateFriendData(uin)
  local fridData = {
    name = "",
    uin = uin,
    gender = -1,
    is_online = false,
    is_ingame = false,
    headurl = nil,
    headmd5 = nil,
    headskin = 0,
    headmodel = 2,
    headframe = 0,
    relation = DecodeRelation(0),
    last_chat = InitLastChat(uin),
    clt_ver = 0,
    userVersion = 1
  }
  return fridData
end

function AddOrUpdateMyFriend(fridData)
  print("AddOrUpdateMyFriend " .. fridData.uin)
  friendservice.myfrienduins[fridData.uin] = true
  for i = 1, #friendservice.myfriends do
    local ff = friendservice.myfriends[i]
    if ff.uin == fridData.uin then
      table.merge(friendservice.myfriends[i], fridData)
      friendservice.myfriends[i].needpull = nil
      friendservice.myfriends[i].nopull = nil
      if not friendservice.myfriends[i].is_online then
        friendservice.myfriends[i].is_ingame = false
        friendservice.myfriends[i].ingame_exdata = nil
      end
      return
    end
  end
  fridData.mark = AccountManager:getSvrTime()
  fridData.needpull = 1
  table.insert(friendservice.myfriends, fridData)
  friendservice.myfriendsLastReadTimes[fridData.uin] = 0
  BpReportEventOnHold("myfriendnum", true)
end

function RemoveMyFriend(uin)
  print("RemoveMyFriend " .. uin)
  friendservice.myfrienduins[uin] = nil
  for i = 1, #friendservice.myfriends do
    local fridData = friendservice.myfriends[i]
    if fridData.uin == uin then
      friendservice.myfriendsLastReadTimes[fridData.uin] = nil
      friendservice.myfriendsUnreadUinSet[fridData.uin] = nil
      friendservice.chatMessages[fridData.uin] = nil
      table.remove(friendservice.myfriends, i)
      if ChattingFriendUin == uin then
        local fridData = {
          uin = GetMiniCaptainUin()
        }
        FriendChat_EnterChat(fridData)
      end
      return true
    end
  end
  return false
end

function AddOrUpdateAskingAddFriendUsers(fridData)
  print("AddOrUpdateAskingAddFriendUsers " .. fridData.uin)
  for i = 1, #friendservice.askingAddFriendUsers do
    local ff = friendservice.askingAddFriendUsers[i]
    if ff.uin == fridData.uin then
      table.merge(friendservice.askingAddFriendUsers[i], fridData)
      friendservice.askingAddFriendUsers[i].needpull = nil
      return
    end
  end
  table.insert(friendservice.askingAddFriendUsers, fridData)
end

function RemoveAskingAddFriendUsers(uin)
  print("RemoveAskingAddFriendUsers " .. uin)
  for i = 1, #friendservice.askingAddFriendUsers do
    local fridData = friendservice.askingAddFriendUsers[i]
    if fridData.uin == uin then
      friendservice.askingAddFriendUnreadUinSet[fridData.uin] = nil
      table.remove(friendservice.askingAddFriendUsers, i)
      friendservice.playerdataCache[fridData.uin] = nil
      print("RemoveAskingAddFriendUsers success")
      return true
    end
  end
  print("RemoveAskingAddFriendUsers fail")
  return false
end

function GetAskingAddFriendUserByUin(uin)
  for i = 1, #friendservice.askingAddFriendUsers do
    local fridData = friendservice.askingAddFriendUsers[i]
    if fridData.uin == uin then
      return fridData
    end
  end
  return nil
end

function AddOrUpdateMyFollowPlayer(fridData)
  print("AddOrUpdateMyFollowPlayer " .. fridData.uin)
  for i = 1, #friendservice.followingPlayers do
    local ff = friendservice.followingPlayers[i]
    if ff.uin == fridData.uin then
      table.merge(friendservice.followingPlayers[i], fridData)
      friendservice.followingPlayers[i].needpull = nil
      return
    end
  end
  table.insert(friendservice.followingPlayers, fridData)
end

function AddOrUpdateMyFansPlayer(fridData)
  print("AddOrUpdateMyFansPlayer " .. fridData.uin)
  for i = 1, #friendservice.fansPlayers do
    local ff = friendservice.fansPlayers[i]
    if ff.uin == fridData.uin then
      table.merge(friendservice.fansPlayers[i], fridData)
      friendservice.fansPlayers[i].needpull = nil
      return
    end
  end
  table.insert(friendservice.fansPlayers, fridData)
end

function RemoveMyFollowPlayer(uin)
  print("RemoveMyFollowPlayer " .. uin)
  for i = 1, #friendservice.followingPlayers do
    local fridData = friendservice.followingPlayers[i]
    if fridData.uin == uin then
      table.remove(friendservice.followingPlayers, i)
      return
    end
  end
end

function RemoveMyFansPlayer(uin)
  print("RemoveMyFansPlayer " .. uin)
  for i = 1, #friendservice.fansPlayers do
    local fridData = friendservice.fansPlayers[i]
    if fridData.uin == uin then
      table.remove(friendservice.fansPlayers, i)
      return
    end
  end
end

function SaveNotSendChatMessage(storage_uin, msg)
  print("ChangeChatMessage " .. storage_uin, msg)
  local uin = storage_uin
  if friendservice.chatMessages[uin] == nil then
    friendservice.chatMessages[uin] = {}
  end
  local msglist = friendservice.chatMessages[uin]
  for i = 1, #msglist do
    local m = msglist[i]
    if msg.is_success == false and m.uin == msg.uin and m.not_time == msg.not_time and m.text == msg.text then
      m.not_send = true
    end
  end
  friendservice.save()
end

local function inext_reverse(array, i)
  if not array then
    return nil
  end
  i = i and i or #array + 1
  if i <= 1 then
    return nil
  end
  return i - 1, array[i - 1]
end

local function ipairs_reverse(array)
  return inext_reverse, array
end

local function hasAntiFraudWord(text)
  return AntiFraudCsv and AntiFraudCsv:hasAntiFraudWord(text)
end

local function CheckAndAddAntiFraudMessage(storage_uin, data)
  local print = Android:Localize(Android.SITUATION.ANTIFRAUD)
  if not friendservice.chatMessages[storage_uin] then
    friendservice.chatMessages[storage_uin] = {}
  end
  local dataTime = data.time or os.time()
  local needCheckAntiFraud = true
  for _, msg in ipairs_reverse(friendservice.chatMessages[storage_uin]) do
    if msg.isAntiFraud then
      needCheckAntiFraud = dataTime - msg.time >= 900
      break
    end
  end
  if not needCheckAntiFraud then
    print("Not CD CheckAntiFraund")
    return
  end
  local dataText = data.text or ""
  local needAntiFraudMsg = hasAntiFraudWord(dataText)
  print("CheckAntiFraund", "\"" .. dataText .. "\"", needAntiFraudMsg)
  if needAntiFraudMsg then
    local msglist = friendservice.chatMessages[storage_uin]
    while 100 <= #msglist do
      table.remove(msglist, 1)
    end
    table.insert(msglist, {
      isSystemMsg = true,
      isAntiFraud = true,
      time = dataTime,
      uin = data.uin,
      text = GetS(100703),
      anti_uin = data.uin,
      anti_time = dataTime
    })
  end
end

local function CheckAndAddGroupAntiFraudMessage(data, groupData)
  local print = Android:Localize(Android.SITUATION.ANTIFRAUD)
  if not friendservice.groupmsg.msg[data.groupid] then
    friendservice.groupmsg.msg[data.groupid] = {}
  end
  if not friendservice.groupmsg.msg[data.groupid].list then
    friendservice.groupmsg.msg[data.groupid].list = {}
  end
  local dataTime = data.send_time or os.time()
  local needCheckAntiFraud = true
  for _, msg in ipairs_reverse(friendservice.groupmsg.msg[data.groupid].list) do
    if msg.isAntiFraud then
      needCheckAntiFraud = dataTime - msg.time >= 900
      break
    end
  end
  if not needCheckAntiFraud then
    print("Not CD CheckGroupAntiFraund")
    return
  end
  local dataText = data.text or ""
  local needAntiFraudMsg = hasAntiFraudWord(dataText)
  print("CheckGroupAntiFraund", "\"" .. dataText .. "\"", needAntiFraudMsg)
  if needAntiFraudMsg then
    local msglist = friendservice.groupmsg.msg[data.groupid].list
    while 50 <= #msglist do
      table.remove(msglist, 1)
    end
    table.insert(msglist, {
      isSystemMsg = true,
      isAntiFraud = true,
      time = dataTime,
      uin = 0,
      text = GetS(100703),
      anti_uin = data.uin,
      anti_time = dataTime
    })
  end
end

function AddChatMessage(storage_uin, msg)
  getglobal("FriendChatFrameMainChatQuestionTip"):Hide()
  print("AddChatMessage " .. storage_uin, msg, gDebugTraceback())
  if msg.text and string.match(msg.text, "$stringdef_%d+") then
    local strKey = string.match(msg.text, "$stringdef_(%d+)")
    msg.text = string.gsub(msg.text, "$stringdef_%d+", GetS(strKey))
  end
  local uin = storage_uin
  if friendservice.chatMessages[uin] == nil then
    friendservice.chatMessages[uin] = {}
  end
  local msglist = friendservice.chatMessages[uin]
  while 100 <= #msglist do
    table.remove(msglist, 1)
  end
  for i = 1, #msglist do
    local m = msglist[i]
    if msg.is_success ~= nil then
      if m.uin == msg.uin and m.not_time == msg.not_time and m.text == msg.text then
        if msg.is_success == true then
          for _, antiFraudMsg in ipairs_reverse(msglist) do
            if antiFraudMsg.isAntiFraud and antiFraudMsg.anti_uin == m.uin and antiFraudMsg.anti_time == m.time then
              antiFraudMsg.time = msg.time
              break
            end
          end
          m.is_success = nil
          m.time = msg.time
          m.not_send = nil
        end
        SandboxLua.eventDispatcher:Emit(nil, "ON_MSG_RECIVE", MNSandbox.SandboxContext():SetData_String("data", JSON:encode({
          channle = "FRIEND",
          targetUin = uin,
          msg = msg
        })))
        return false
      end
    elseif m and m.uin == msg.uin and m.time == msg.time and m.text == msg.text then
      print("Message duplicate")
      return false
    end
  end
  table.insert(msglist, msg)
  SandboxLua.eventDispatcher:Emit(nil, "ON_MSG_RECIVE", MNSandbox.SandboxContext():SetData_String("data", JSON:encode({
    channle = "FRIEND",
    targetUin = uin,
    msg = msg
  })))
  if OnSaveAvatarShareSeatInfo then
    OnSaveAvatarShareSeatInfo(uin, msg, #msglist)
  end
  if msg.uin ~= GetMiniCaptainUin() then
    CheckAndAddAntiFraudMessage(storage_uin, msg)
  end
  SortChatMessages(msglist)
  UpdateChatMessages(true)
  return true
end

function FriendService_CleanAskingAddFriendUsers()
  for uin, value in pairs(friendservice.askingAddFriendUnreadUinSet) do
    if IsMyFriend(uin) then
      table.remove(friendservice.askingAddFriendUnreadUinSet, uin)
      print("FriendService_CleanAskingAddFriendUsers", uin)
    end
  end
  for index, fridData in ipairs(friendservice.askingAddFriendUsers) do
    if IsMyFriend(fridData.uin) then
      RemoveAskingAddFriendUsers(fridData.uin)
      print("FriendService_CleanAskingAddFriendUsers", fridData.uin)
    end
  end
end

function SortChatMessages(msglist)
  for i = 1, #msglist do
    msglist[i]._order = i
  end
  table.sort(msglist, ChatMessageSorter)
end

function ChatMessageSorter(a, b)
  if a.time ~= b.time then
    return (a.time or 0) < (b.time or 0)
  else
    return a._order < b._order
  end
end

function isNewVersionSpam(msg)
  if msg and msg.extend_data and msg.uin == AccountManager:getUin() then
    local url_decode_jsonStr = ns_http.func.url_decode(msg.extend_data)
    if url_decode_jsonStr then
      local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
      if base64_decode_jsonStr then
        local tmpExtendData = JSON:decode(base64_decode_jsonStr)
        if tmpExtendData and tmpExtendData.src_user_version and tonumber(tmpExtendData.src_user_version) >= 2 then
          return true
        end
      end
    end
  end
  return false
end

function FixChatMessage()
  print("FixChatMessage begin")
  for index, friend_data in pairs(friendservice.myfriends) do
    friend_data.last_chat = friend_data.last_chat or 0
  end
  local chatMessages2 = {}
  for uin, msglist in pairs(friendservice.chatMessages) do
    local msglist2 = {}
    for i = 1, #msglist do
      local msg = msglist[i]
      if msg and not isNewVersionSpam(msg) then
        table.insert(msglist2, msg)
      end
    end
    if 0 < #msglist2 then
      chatMessages2[uin] = msglist2
    end
  end
  SortChatMessages(chatMessages2)
  friendservice.chatMessages = chatMessages2
  print("FixChatMessage end")
end

function SetChatMessageReaded(uin, dontUpdateRedTags)
  print("SetChatMessageReaded " .. uin)
  friendservice.myfriendsLastReadTimes[uin] = os.time()
  local wasUnread = false
  if friendservice.myfriendsUnreadUinSet[uin] then
    wasUnread = true
  end
  friendservice.myfriendsUnreadUinSet[uin] = nil
  if not dontUpdateRedTags then
    UpdateRedTags()
    if isShouQPlatform() then
      UpdateQQFriendRedTags()
    end
  end
  return wasUnread
end

function SetIgnoreStateUnreadUin(uin)
  if not uin then
    return
  end
  if FriendFrame_GetIgnoreState(uin) and friendservice.myfriendsUnreadUinSet[uin] then
    friendservice.myfriendsUnreadUinSet[uin] = nil
  end
end

function SetAddFriendMessagesReaded()
  print("SetAddFriendMessagesReaded")
  friendservice.askingAddFriendUnreadUinSet = {}
  UpdateRedTags()
end

function SetQQAuthorizeReaded()
  print("SetQQAuthorizeReaded")
  if friendservice.unreadQQAuthorize then
    for i = 1, #friendservice.qq_authorize do
      if AccountManager.mobileqq_delmsg then
        AccountManager:mobileqq_delmsg(friendservice.qq_authorize[i].msg.key)
      end
    end
  end
  friendservice.unreadQQAuthorize = false
  UpdateRedTags()
end

function ReqPlayerDatas(uins, callback, userdata, options)
  options = options or {usecache = true}
  local req_uins = {}
  local uin_datas = {}
  for i = 1, #uins do
    local uin = uins[i]
    if options.usecache and friendservice.playerdataCache[uin] then
      uin_datas[uin] = friendservice.playerdataCache[uin]
    else
      table.insert(req_uins, uin)
    end
  end
  if 0 < #req_uins then
    local uinlist = table.concat(uins, ",")
    local myuin = AccountManager:getUin()
    local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(myuin)
    ShowLoadLoopFrame(true, "file:friendservice -- func:ReqPlayerDatas")
    ns_http.func.rpc(url, RespPlayerDatas, {
      uins = uins,
      callback = callback,
      userdata = userdata,
      uin_datas = uin_datas
    }, nil)
  elseif callback then
    callback(uin_datas, userdata)
  end
end

friendservice_has_init_groupChatService = false

function func_fix_switch_group_chat()
  if not friendservice_has_init_groupChatService then
    return
  end
  if friendservice.groupchat_switch == if_open_group_chat() then
    return
  end
  FriendFrame_FirstShow = true
  friendservice.groupchat_switch = if_open_group_chat()
  StartGroupChatService()
end

function RespPlayerDatas(ret, data)
  ShowLoadLoopFrame(false)
  if not data then
    return
  end
  print("RespPlayerDatas")
  if CheckHttpRpcRet(ret) == false then
    if data.callback then
      data.callback({}, data.userdata)
    end
    return
  end
  local uin_datas = data.uin_datas
  for i = 1, #ret do
    local uin = ret[i].uin
    local profile = ret[i].profile
    local fridData = CreateFriendData(uin)
    fridData.is_online = true
    if profile then
      fridData.gender = profile.gender
      fridData.headframe = profile.head_frame_id or 0
      if profile.RoleInfo then
        fridData.name = profile.RoleInfo.NickName
        fridData.headskin = profile.RoleInfo.SkinID
        fridData.headmodel = profile.RoleInfo.Model
      end
      if profile.header then
        fridData.headurl = profile.header.url
        fridData.headmd5 = profile.header.md5
      end
      friendservice.UserVersionList[uin] = profile.user_version or 1
    end
    if fridData.name and fridData.name ~= "" then
      uin_datas[uin] = fridData
      friendservice.playerdataCache[uin] = fridData
    end
  end
  if data.callback then
    data.callback(uin_datas, data.userdata)
  end
end

function ReqAddFriend(des_uin, req_callback)
  ShowNoTransparentLoadLoop()
  print("ReqAddFriend: " .. des_uin)
  friendservice.addFriendUin = des_uin
  local url
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
  local lang = get_game_lang() or "nil"
  local apiid = GetClientInfo():getApiId() or "nil"
  local country = get_game_country() or "nil"
  local ver = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil"
  local userInfoCardstatisticID
  if friendStatisticID ~= nil and friendStatisticSrc ~= nil then
    statisticsGameEvent(friendStatisticID, "%s", friendStatisticSrc)
    local statisticfromID
    if friendStatisticID == 59 then
      userInfoCardstatisticID = friendStatisticID
    end
    if friendStatisticSrc == "QRScanedAddFriend" then
      statisticfromID = "0"
    elseif friendStatisticSrc == "MiniIDAddFriend" then
      statisticfromID = "1"
    elseif friendStatisticSrc == FriendMgr.DlgType_RecentPlaymate then
      statisticfromID = "2"
    elseif friendStatisticSrc == "NearbyFriend" then
      statisticfromID = "3"
    elseif friendStatisticSrc == "MiniWorksAddFriend" then
      statisticfromID = "4"
    else
      statisticfromID = "5"
    end
    if friendStatisticSrc == "FrindsPointsActivity" then
      statisticfromID = "6"
    end
    url = CreateFriendRequest("/server/friend"):addparam("apiid", apiid):addparam("cmd", "apply_friend"):addparam("country", country, nil, true):addparam("des_uin", des_uin):addparam("from", statisticfromID):addparam("lang", lang, nil, true):addparam("pushchannel", get_push_chat_push_channel()):addparam("s2t", pure_s2t_):addparam("src_uin", src_uin):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):addparam("ver", ver, nil, true):finish()
    friendStatisticID = nil
    friendStatisticSrc = nil
  else
    statisticsGameEvent(6000, "%s", "PlayCenterAddFriend")
    url = CreateFriendRequest("/server/friend"):addparam("apiid", apiid):addparam("cmd", "apply_friend"):addparam("country", country, nil, true):addparam("des_uin", des_uin):addparam("from", "5"):addparam("lang", lang, nil, true):addparam("pushchannel", get_push_chat_push_channel()):addparam("s2t", pure_s2t_):addparam("src_uin", src_uin):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):addparam("ver", ver, nil, true):finish()
    if friendStatisticID ~= nil then
      friendStatisticID = nil
    end
    if friendStatisticSrc ~= nil then
      friendStatisticSrc = nil
    end
  end
  if req_callback then
    req_callback()
  end
  ns_http.func.rpc_string_raw(url, RespAddFriend, userInfoCardstatisticID)
end

function RespAddFriend(retstr)
  HideNoTransparentLoadLoop()
  local ret = JSON:decode(retstr)
  print("RespAddFriend ", ret)
  if ret then
    if ret.result == 0 or ret.result == friendservice.ret_code.has_apply then
      GetInst("UserTaskInterface"):UserTaskEventReport("AddFriends", 1)
      ShowGameTips(GetS(4728), 3)
    elseif ret.result == friendservice.ret_code.is_friend then
      ShowGameTips(GetS(4740), 3)
    elseif ret.result == friendservice.ret_code.friend_limit then
      ShowGameTips(GetS(4741), 3)
    elseif ret.result == friendservice.ret_code.beapply_limit then
      ShowGameTips(GetS(5229), 3)
    elseif ret.result == friendservice.ret_code.toapply_limit then
      ShowGameTips(GetS(1171), 3)
    else
      ShowGameTips(GetS(4729) .. "(" .. tostring(ret.result) .. ")", 3)
    end
  else
    ShowGameTips(GetS(4729), 3)
    return
  end
  if ret.result and tonumber(ret.result) == 0 then
    TriggerAddFriendActivityTask()
  end
end

function TriggerAddFriendActivityTask()
  MAReportTask(EnumMATaskParam.AddFriend)
  ActivityManager:TriggerAddFriend()
end

function ReqAgreeAddFriend(des_uin, req_callback)
  print("ReqAgreeAddFriend: " .. des_uin)
  ShowNoTransparentLoadLoop()
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
  local lang = get_game_lang() or "nil"
  local apiid = GetClientInfo():getApiId() or "nil"
  local country = get_game_country() or "nil"
  local ver = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil"
  local url = CreateFriendRequest("/server/friend"):addparam("apiid", apiid):addparam("cmd", "accept_apply"):addparam("country", country):addparam("des_uin", des_uin):addparam("lang", lang):addparam("pushchannel", get_push_chat_push_channel()):addparam("s2t", pure_s2t_):addparam("src_uin", src_uin):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):addparam("ver", ver):finish()
  if req_callback then
    req_callback()
  end
  ns_http.func.rpc_string_raw(url, RespAgreeAddFriend, des_uin)
end

function RespAgreeAddFriend(retstr, uin)
  HideNoTransparentLoadLoop()
  print("RespAgreeAddFriend", uin)
  local ret = JSON:decode(retstr)
  if ret and ret.result == 0 or ret.msg == "is_friend" then
    local fridData = GetAskingAddFriendUserByUin(uin)
    local statisticfromSrc = "PlayCenterAddFriend"
    if ret.from ~= nil then
      if ret.from == "0" then
        statisticfromSrc = "QRScanedAddFriend"
      elseif ret.from == "1" then
        statisticfromSrc = "MiniIDAddFriend"
      elseif ret.from == "2" then
        statisticfromSrc = FriendMgr.DlgType_RecentPlaymate
      elseif ret.from == "3" then
        statisticfromSrc = "NearbyFriend"
      elseif ret.from == "4" then
        statisticfromSrc = "MiniWorksAddFriend"
      elseif ret.from == "5" then
        statisticfromSrc = "PlayCenterAddFriend"
      elseif ret.from == "6" then
        statisticfromSrc = "FrindsPointsActivity"
      end
      statisticsGameEvent(6001, "%s", statisticfromSrc)
    end
    if recentPlaymate then
      recentPlaymate.removePlayerByUin(uin)
    end
    if fridData and fridData.relation then
      fridData.relation.is_eachother = true
      AddOrUpdateMyFriend(fridData)
    end
    if RemoveAskingAddFriendUsers(uin) then
      NeedUpdateAddingFriends = true
      NeedUpdateMyFriendList = true
      NeedUpdateMyGroupList = true
      FriendMgr:SetListViewReset(FriendMgr.DlgType_MyFriends, true)
      UpdateFriendBubbleInfoForAddMsg()
    end
    ShowGameTips(GetS(4730), 3)
  elseif ret then
    if ret.result == 8 then
      if ret.s_result then
        ShowGameTipsWithoutFilter(GetS(1112927), 3)
      else
        ShowGameTipsWithoutFilter(GetS(1112928), 3)
      end
    elseif ret.result == 24 then
      ShowGameTipsWithoutFilter(GetS(31044), 3)
    else
      ShowGameTipsWithoutFilter(GetS(4729) .. "(" .. tostring(ret.result) .. ")", 3)
    end
  else
    ShowGameTipsWithoutFilter(GetS(4729), 3)
  end
  friendservice.save()
  if ret and ret.result == 0 or ret.msg == "is_friend" then
    local fridData = GetFriendDataByUin(uin)
    if GetInst("MiniUIManager"):GetCtrl("SocialHall") then
      GetInst("MiniUIManager"):GetCtrl("SocialHall"):UpdateFriends()
    end
    if GetInst("OnlineFriendDataMgr") then
      GetInst("OnlineFriendDataMgr"):DoOnFriendNotify(fridData, GetInst("OnlineFriendDataMgr"):GetFriendOperate().addFriend)
    end
  end
end

function ReqRejectAddFriend(uin, req_callback)
  ShowNoTransparentLoadLoop()
  print("ReqRejectAddFriend: " .. uin)
  local lang = get_game_lang() or "nil"
  local apiid = GetClientInfo():getApiId() or "nil"
  local country = get_game_country() or "nil"
  local ver = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil"
  local url = CreateFriendRequest("/server/friend"):addparam("apiid", apiid, nil, true):addparam("cmd", "reject_apply"):addparam("country", country, nil, true):addparam("des_uin", uin):addparam("lang", lang, nil, true):addparam("pushchannel", get_push_chat_push_channel()):addparam("src_uin", AccountManager:getUin()):addparam("ver", ver, nil, true):finish()
  if req_callback then
    req_callback()
  end
  ns_http.func.rpc_string_raw(url, RespRejectAddFriend, uin)
  Reporters.ApplyFrame_Friend_reject_report(uin)
end

function RespRejectAddFriend(retstr, uin)
  HideNoTransparentLoadLoop()
  print("RespRejectAddFriend")
  local ret = JSON:decode(retstr)
  if ret and RemoveAskingAddFriendUsers(uin) then
    NeedUpdateAddingFriends = true
    NeedUpdateMyFriendList = true
    NeedUpdateMyGroupList = true
    UpdateFriendBubbleInfoForAddMsg()
  else
  end
end

function ReqRejectAllAddFriend()
  ShowNoTransparentLoadLoop()
  print("ReqRejectAllAddFriend")
  local url = CreateFriendRequest("/server/friend"):addparam("cmd", "reject_apply_all"):addparam("pushchannel", get_push_chat_push_channel()):addparam("src_uin", AccountManager:getUin()):finish()
  ns_http.func.rpc_string_raw(url, RespRejectAllAddFriend)
end

function RespRejectAllAddFriend(retstr)
  HideNoTransparentLoadLoop()
  print("RespRejectAllAddFriend")
  local ret = JSON:decode(retstr)
  if ret then
    for k, v in pairs(friendservice.askingAddFriendUsers) do
      if v and v.uin then
        friendservice.playerdataCache[v.uin] = nil
      end
    end
    friendservice.askingAddFriendUsers = {}
    NeedUpdateAddingFriends = true
    NeedUpdateMyFriendList = true
    NeedUpdateMyGroupList = true
    standReportEvent("3101", "FRIENDAPPLY_FRIEND", "Clear", "active")
  else
  end
end

function ReqAddBlacklist(des_uin)
  print("ReqAddBlacklist")
  local lang = get_game_lang() or "nil"
  local apiid = GetClientInfo():getApiId() or "nil"
  local country = get_game_country() or "nil"
  local ver = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil"
  local url = CreateFriendRequest("/server/friend"):addparam("apiid", apiid, nil, true):addparam("cmd", "handle_black"):addparam("country", country, nil, true):addparam("des_uin", des_uin):addparam("lang", lang, nil, true):addparam("op_type", 1):addparam("src_uin", AccountManager:getUin()):addparam("ver", ver, nil, true):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqAddBlacklist")
  ns_http.func.rpc_string_raw(url, RespAddBlacklist, des_uin)
end

function ReqRemoveBlacklist(des_uin)
  print("ReqRemoveBlacklist")
  local url = CreateFriendRequest("/server/friend"):addparam("cmd", "handle_black"):addparam("des_uin", des_uin):addparam("op_type", 0):addparam("src_uin", AccountManager:getUin()):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqRemoveBlacklist")
  ns_http.func.rpc_string_raw(url, RespRemoveBlcakList, des_uin)
end

function ReqClearBlacklist()
  print("ReqClearBlacklist")
  local url = CreateFriendRequest("/server/friend"):addparam("cmd", "clear_black"):addparam("src_uin", AccountManager:getUin()):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqClearBlacklist")
  ns_http.func.rpc_string_raw(url, RespClearBlackList)
end

function RespAddBlacklist(retstr, des_uin)
  ShowLoadLoopFrame(false)
  local ret = JSON:decode(retstr)
  if ret.result == 0 then
    ShowGameTips(GetS(21838))
    local include = IncludeBlacklistByUin(des_uin)
    if not include then
      threadpool:work(function()
        local code, ret = BuddyManager:query_friend_info(des_uin, true)
        if code ~= ErrorCode.OK then
          return
        end
        local fridData = ParseFriendData(ret)
        if not fridData or not fridData.relation then
          return
        end
        local num = #friendservice.blacklist
        for i = 1, num do
          if friendservice.blacklist[i].uin == fridData.uin then
            return
          end
        end
        friendservice.blacklist[num + 1] = fridData
        NeedUpdateBlacklist = true
        friendservice.save()
      end)
    end
  elseif ret.result == 18 then
    ShowGameTips(GetS(9324))
    return
  else
    ShowGameTips(GetS(4729))
    Log(" The opreation of blacklist added is failed :RespAddBlacklist()")
  end
end

function RespRemoveBlcakList(retstr, des_uin)
  ShowLoadLoopFrame(false)
  local ret = JSON:decode(retstr)
  if ret.result == 0 then
    local include = IncludeBlacklistByUin(des_uin)
    if include and friendservice.blacklist then
      for i = 1, #friendservice.blacklist do
        local fridData = friendservice.blacklist[i]
        if fridData and fridData.uin == des_uin then
          friendservice.blacklist[i] = {}
          table.remove(friendservice.blacklist, i)
        end
      end
      NeedUpdateBlacklist = true
      friendservice.save()
    end
  else
    Log("The opreation of removing form blacklist is failed :RespRemoveBlcakList(retstr) ")
  end
end

function RespClearBlackList(retstr)
  ShowLoadLoopFrame(false)
  local ret = JSON:decode(retstr)
  if ret.result == 0 then
    if friendservice.blacklist then
      friendservice.blacklist = {}
      NeedUpdateBlacklist = true
      friendservice.save()
    end
  else
    Log("The opreation of clearing blacklist is failed :RespClearBlackList(retstr)")
  end
end

function IncludeBlacklistByUin(des_uin)
  if des_uin and friendservice.blacklist then
    for i = 1, #friendservice.blacklist do
      local fridData = friendservice.blacklist[i]
      if fridData and fridData.uin == des_uin then
        return true
      end
    end
  end
  return false
end

function AddOrUpdateBlacklist()
  local code, data = BuddyManager:query_friend_list()
  if code == 0 and data then
    for i = 1, #data do
      local fridData = data[i]
      local uin = fridData.uin
      local relation = DecodeRelation(fridData.relation or 0)
      if relation.is_black and not IncludeBlacklistByUin(uin) then
        local code, ret = BuddyManager:query_friend_info(uin, true)
        if code == ErrorCode.OK then
          local fridData = ParseFriendData(ret)
          table.insert(friendservice.blacklist, fridData)
        end
      end
    end
  end
  friendservice.save()
end

function EnsureHasMiniCaption()
  local uin = GetMiniCaptainUin()
  for i = 1, #friendservice.myfriends do
    local fridData = friendservice.myfriends[i]
    if (gameEnv == 10 or gameEnv == 12) and (fridData.uin == 1000 or fridData.uin == 1000001000) then
      table.remove(friendservice.myfriends, i)
    end
    if fridData.uin == uin then
      if i ~= 1 then
        table.remove(friendservice.myfriends, i)
        fridData.name = GetS(4735)
        table.insert(friendservice.myfriends, 1, fridData)
      end
      return
    end
  end
  local r = LuaInterface:lshift(1, friendservice.friend_relation.friend_eachother)
  local fridData = CreateFriendData(uin)
  fridData.name = GetS(4735)
  fridData.gender = 0
  fridData.is_online = true
  fridData.is_ingame = false
  fridData.is_inteam = false
  fridData.headurl = nil
  fridData.headskin = nil
  fridData.headmodel = 1000
  fridData.headframe = nil
  fridData.relation = DecodeRelation(r)
  fridData.needpull = 2
  table.insert(friendservice.myfriends, 1, fridData)
  friendservice.myfrienduins[uin] = true
end

function ReqDeleteFriend(des_uin)
  print("ReqDeleteFriend: " .. des_uin)
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
  local lang = get_game_lang() or "nil"
  local apiid = GetClientInfo():getApiId() or "nil"
  local country = get_game_country() or "nil"
  local ver = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil"
  local url = CreateFriendRequest("/server/friend"):addparam("apiid", apiid):addparam("cmd", "remove_friend"):addparam("country", country):addparam("des_uin", des_uin):addparam("lang", lang):addparam("pushchannel", get_push_chat_push_channel()):addparam("s2t", pure_s2t_):addparam("src_uin", src_uin):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):addparam("ver", ver):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqDeleteFriend")
  print("ReqDeleteFriend url = ", url)
  ns_http.func.rpc_string_raw(url, RespDeleteFriend, des_uin)
end

function RespDeleteFriend(retstr, uin)
  ShowLoadLoopFrame(false)
  print("RespDeleteFriend retstr = ", tostring(retstr))
  local ret = JSON:decode(retstr)
  if ret and ret.result == 0 then
    ShowGameTips(GetS(42), 3)
    if RemoveMyFriend(uin) then
      NeedUpdateMyFriendList = true
    end
    if GetInst("MiniUIManager"):GetCtrl("SocialHall") then
      GetInst("MiniUIManager"):GetCtrl("SocialHall"):UpdateFriends()
    end
    if GetInst("OnlineFriendDataMgr") then
      print("OnlineFriendDataMgr retstr = ", tostring(uin))
      print("OnlineFriendDataMgr type = ", type(uin))
      GetInst("OnlineFriendDataMgr"):DoOnFriendNotify(uin, GetInst("OnlineFriendDataMgr"):GetFriendOperate().removeFriend)
    end
  elseif ret then
    ShowGameTips(GetS(4729) .. "(" .. tostring(ret.result) .. ")", 3)
  else
    ShowGameTips(GetS(4729), 3)
  end
  friendservice.save()
end

local ReqSendChatTime = 0

function ReqSendChatMessage(src_uin, des_uin, text, showType, isNotifyMsg)
  print("newReqSendChatMessage:", showType)
  if ReqSendChatTime ~= 0 and AccountManager:getSvrTime() - ReqSendChatTime < 1 and AccountManager:getSvrTime() - ReqSendChatTime > -3 then
    ShowGameTips(GetS(1129), 3)
    return
  end
  ReqSendChatTime = AccountManager:getSvrTime()
  local cur_time = getServerTime()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
  local tShareParams = {}
  tShareParams.isNotifyMsg = isNotifyMsg and true or nil
  tShareParams.nickname = AccountManager:getNickName()
  tShareParams.shareType = t_share_data.ShareType.TEXT
  local jsonExtendData = JSON:encode(tShareParams)
  local base64_encode_jsonStr = ns_http.func.base64_encode(jsonExtendData)
  local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
  local url
  if showType then
    url = CreateFriendRequest("/server/friend"):addparam("apiid", GetClientInfo():getApiId()):addparam("cmd", "send_chat_msg"):addparam("country", get_game_country()):addparam("des_uin", des_uin):addparam("extend_data", encode_jsonStr):addparam("lang", get_game_lang()):addparam("msg", text, true):addparam("s2t", pure_s2t_):addparam("show_type", showType):addparam("src_uin", src_uin):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("msgtype", 3):addparam("pushchannel", get_push_chat_push_channel()):finish()
  else
    url = CreateFriendRequest("/server/friend"):addparam("apiid", GetClientInfo():getApiId()):addparam("cmd", "send_chat_msg"):addparam("country", get_game_country()):addparam("des_uin", des_uin):addparam("extend_data", encode_jsonStr):addparam("lang", get_game_lang()):addparam("msg", text, true):addparam("s2t", pure_s2t_):addparam("src_uin", src_uin):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("msgtype", 1):addparam("pushchannel", get_push_chat_push_channel()):finish()
  end
  url = url .. "&" .. http_getRealNameMobileSum(text)
  local data = {
    src_uin = src_uin,
    uin = src_uin,
    des_uin = des_uin,
    text = text,
    show_type = showType,
    is_success = false,
    not_time = cur_time,
    time = cur_time
  }
  if isNotifyMsg then
    data.extend_data = encode_jsonStr
  end
  AddChatMessage(data.des_uin, data)
  if HomeLandChatCall then
    HomeLandChatCall("DoRefresh", "req_send_msg", data)
  end
  ns_http.func.rpc_string_raw(url, RespSendChatMessage, data)
end

function RespSendChatMessage(retstr, data)
  print("RespSendChatMessage")
  local ret = JSON:decode(retstr)
  if ret and ret.result == 0 then
    if data.show_type and data.show_type == friendservice.MSG_SHOW_TYPE.except_self then
      data.text = GetS(55099) or "\228\189\160\230\139\146\231\187\157\228\186\134\229\175\185\230\150\185\231\154\132\233\130\128\232\175\183"
    end
    local msg = {
      uin = data.src_uin,
      text = data.text,
      time = tonumber(ret.send_time),
      is_success = true,
      not_time = data.not_time
    }
    friendservice.myfriendsLastReadTimes[data.des_uin] = msg.time
    AddChatMessage(data.des_uin, msg)
    SandboxLua.eventDispatcher:Emit(nil, "ON_CHANNLE_MSG_RECIVE", MNSandbox.SandboxContext())
    UpdateChatMessages(true)
    friendservice.save()
    GetInst("SocialHallDataMgr"):SendChatFinish(true)
    GetInst("SocialHallDataMgr"):ReqSyncInteractiveData({
      data.des_uin
    }, GetInst("SocialHallDataMgr").InteractiveType.lastChat)
    if HomeLandChatCall then
      HomeLandChatCall("DoRefresh", "resp_send_msg", msg)
    end
  elseif ret then
    if ret.result == 23 then
      ShowGameTips(GetS(121) .. "(" .. ret.result .. ")", 3)
    elseif ret.result == 25 then
      ShowGameTipsWithoutFilter(GetS(100218))
    elseif ret.result == 26 then
      ShowGameTipsWithoutFilter(GetS(22037))
    elseif ret.result == 27 then
      ShowGameTipsWithoutFilter(GetS(10643))
    elseif ret.result == 29 then
      ShowGameTipsWithoutFilter(GetS(100264))
    else
      ShowGameTips(GetS(4736) .. "(" .. ret.result .. ")", 3)
    end
  else
    ShowGameTips(GetS(4736), 3)
  end
end

local ReqSendInviteChatTime = 0

function ReqSendInviteChatMessage(src_uin, des_uin, text, showType, playerNum, playerMaxNum, shareType)
  print("newReqSendChatMessage:", showType)
  if ReqSendInviteChatTime ~= 0 and AccountManager:getSvrTime() - ReqSendInviteChatTime < 1 then
    ShowGameTips(GetS(1129), 3)
    return
  end
  ReqSendInviteChatTime = AccountManager:getSvrTime()
  local cur_time = getServerTime()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
  local bubble_id = 0
  local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
  local tShareParams = {
    nickname = AccountManager:getNickName(),
    shareType = shareType or t_share_data.ShareType.GREATEWALL_GUARD,
    bubble = bubble_id,
    inviteTime = getServerTime(),
    teamVer = CltVersion,
    playerNum = playerNum,
    playerMaxNum = playerMaxNum or 5
  }
  local jsonExtendData = JSON:encode(tShareParams)
  local base64_encode_jsonStr = ns_http.func.base64_encode(jsonExtendData)
  local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
  local url
  url = CreateFriendRequest("/server/friend"):addparam("apiid", GetClientInfo():getApiId()):addparam("cmd", "send_chat_msg"):addparam("country", get_game_country()):addparam("des_uin", des_uin):addparam("extend_data", encode_jsonStr):addparam("lang", get_game_lang()):addparam("msg", text, true):addparam("s2t", pure_s2t_):addparam("show_type", showType):addparam("src_uin", src_uin):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("msgtype", 4):addparam("issys", 1):addparam("pushchannel", get_push_chat_push_channel()):finish()
  url = url .. "&" .. http_getRealNameMobileSum(text)
  local data = {
    src_uin = src_uin,
    uin = src_uin,
    des_uin = des_uin,
    text = text,
    show_type = showType,
    is_success = false,
    not_time = cur_time,
    time = cur_time,
    extend_data = encode_jsonStr
  }
  ns_http.func.rpc_string_raw(url, RespSendInviteChatMessage, data)
end

function RespSendInviteChatMessage(retstr, data)
  print("RespSendInviteChatMessage")
  local ret = JSON:decode(retstr)
  if ret and ret.result == 0 then
    if data.show_type and data.show_type == friendservice.MSG_SHOW_TYPE.except_self then
      return
    end
  elseif ret then
    if ret.result == 23 then
      ShowGameTips(GetS(121) .. "(" .. ret.result .. ")", 3)
    elseif ret.result == 25 then
      ShowGameTipsWithoutFilter(GetS(100218))
    elseif ret.result == 26 then
      ShowGameTipsWithoutFilter(GetS(22037))
    elseif ret.result == 27 then
      ShowGameTipsWithoutFilter(GetS(10643))
    elseif ret.result == 29 then
      ShowGameTipsWithoutFilter(GetS(100264))
    else
      ShowGameTips(GetS(4736) .. "(" .. ret.result .. ")", 3)
    end
  else
    ShowGameTips(GetS(4736), 3)
  end
end

function ReqNearbyFriend(refresh)
  print("ReqNearbyFriend: refresh=" .. tostring(refresh))
  if not friendservice.pullingNearbyPlayers then
    friendservice.pullingNearbyPlayers = true
    local page = iif(refresh, 1, friendservice.nearbyFriendsPages + 1)
    local url = CreateFriendRequest("/server/friend"):addparam("cmd", "get_nearby"):addparam("cur_page", page):addparam("latitude", friendservice.mylatitude):addparam("longitude", friendservice.mylongitude):addparam("uin", AccountManager:getUin()):finish()
    ShowLoadLoopFrame(true, "file:friendservice -- func:ReqNearbyFriend")
    ns_http.func.rpc_string_raw(url, RespNearbyFriend, {page = page, refresh = refresh})
  end
end

function RespNearbyFriend(retstr, data)
  friendservice.pullingNearbyPlayers = false
  ShowLoadLoopFrame(false)
  print("RespNearbyFriend")
  local ret = JSON:decode(retstr)
  if ret and ret.result == 0 then
    if data.refresh then
      friendservice.nearbyFriends = {}
      friendservice.nearbyFriendsPages = 0
    end
    friendservice.nearbyFriendsPages = friendservice.nearbyFriendsPages + 1
    local playerdatas = {}
    for i = 1, #ret.nearby_users do
      local uin, distance = DecodePlayerLocData(ret.nearby_users[i])
      if uin ~= AccountManager:getUin() then
        local d = {uin = uin, distance = distance}
        table.insert(playerdatas, d)
      end
    end
    ReqNearbyFriendDetail(playerdatas)
  elseif ret then
    ShowGameTips(GetS(4729) .. "(" .. tostring(ret.result) .. ")", 3)
  else
    ShowGameTips(GetS(4729), 3)
  end
end

function ReqNearbyFriendDetail(playerdatas)
  print("ReqNearbyFriendDetail")
  local uins = {}
  for i = 1, #playerdatas do
    table.insert(uins, playerdatas[i].uin)
  end
  ReqPlayerDatas(uins, RespNearbyFriendDetail, {playerdatas = playerdatas})
end

function RespNearbyFriendDetail(uin_datas, data)
  print("RespNearbyFriendDetail")
  local count = 0
  for i = 1, #data.playerdatas do
    local d = data.playerdatas[i]
    if uin_datas[d.uin] then
      local fridData = uin_datas[d.uin]
      fridData.distance = d.distance
      table.insert(friendservice.nearbyFriends, fridData)
      count = count + 1
    end
  end
  UpdateNearbyFriendList(count)
end

function RefreshMyLocation(checkdist, checktime)
  local loc
  if GetClientInfo():isPC() or getglobal("LoginScreenFrame"):IsShown() or not GEOHASH_get_disance then
    return
  end
  local report = false
  if checktime then
    local t = os.time()
    if t > friendservice.lastReportLocationTime + 3600 then
      friendservice.lastReportLocationTime = t
      report = true
    end
  end
  if checkdist then
    if loc == nil then
      loc = SdkManager:getMachineLocation()
    end
    local distance = GEOHASH_get_disance(loc.latitude, loc.longitude, friendservice.mylatitude, friendservice.mylongitude)
    if 50 < distance then
      report = true
    end
  end
  if report and AccountManager:getUin() > 1000 then
    print("RefreshMyLocation")
    if loc == nil then
      loc = SdkManager:getMachineLocation()
    end
    if loc.latitude == 0 and loc.longitude == 0 then
      return
    end
    friendservice.mylongitude = loc.longitude
    friendservice.mylatitude = loc.latitude
    local url = CreateFriendRequest("/server/friend"):addparam("cmd", "report_location"):addparam("latitude", loc.latitude):addparam("longitude", loc.longitude):addparam("uin", AccountManager:getUin()):finish()
    ns_http.func.rpc_string_raw(url, RespReportLocation)
  end
end

function RespReportLocation(retstr, data)
  print("RespReportLocation: '" .. tostring(retstr) .. "'")
end

function ReqFollowPlayer(uin, follow, params)
  print("ReqFollowPlayer: " .. uin)
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
  local lang = get_game_lang() or "nil"
  local apiid = GetClientInfo():getApiId() or "nil"
  local country = get_game_country() or "nil"
  local ver = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil"
  local url = CreateFriendRequest("/server/friend"):addparam("apiid", apiid):addparam("cmd", "attention_friend"):addparam("country", country):addparam("des_uin", uin):addparam("lang", lang):addparam("op_type", iif(follow, 1, 0)):addparam("s2t", pure_s2t_):addparam("src_uin", src_uin):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):addparam("ver", ver):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqFollowPlayer")
  ns_http.func.rpc_string_raw(url, RespFollowPlayer, {
    uin = uin,
    follow = follow,
    params = params
  })
end

function RespFollowPlayer(retstr, data)
  ShowLoadLoopFrame(false)
  print("RespFollowPlayer")
  
  local function callback_(ret)
    if data.params and data.params.callback and "function" == type(data.params.callback) then
      data.params.callback(ret)
    end
  end
  
  local ret = JSON:decode(retstr)
  if ret then
    if data.follow then
      if ret.result == 0 or ret.result == 17 then
        threadpool:work(function()
          if RefreshDeveloper then
            RefreshDeveloper(true)
          end
          ShowGameTips(GetS(4752), 3)
          MiniworksUpdateTakeBtn(false)
          ReqMyFriendList(false)
          ReqPlayerDatas({
            data.uin
          }, function(uin_datas, uin)
            local fridData = uin_datas[uin]
            if fridData and fridData.relation then
              fridData.relation.is_toattention = true
              AddOrUpdateMyFollowPlayer(fridData)
              NeedUpdateFollowingPlayers = true
              if getglobal("PlayerExhibitionCenter"):IsShown() then
                PEC_UpdatePlayerCenterState()
              end
              friendservice.save()
            end
          end, data.uin, {usecache = false})
          if getglobal("PlayerCenterFrame"):IsShown() and ns_playercenter.op_uin == data.uin then
            getglobal("PlayerCenterFrameSubPage1FollowBtn"):Hide()
          end
          if UpdateAttentionConnoisseurOnChange then
            UpdateAttentionConnoisseurOnChange(data.uin, "add")
          end
          SandboxLua.eventDispatcher:Emit(nil, "UPDATE_FOLLOW", MNSandbox.SandboxContext():SetData_Bool("isFollow", true):SetData_String("uinStr", tostring(data.uin)))
        end)
        callback_(true)
      elseif ret.result == 20 then
        ShowGameTipsWithoutFilter(GetS(55798))
        callback_(false)
      else
        ShowGameTipsWithoutFilter(GetS(4729) .. "(" .. tostring(ret.result) .. ")", 3)
        callback_(false)
      end
    elseif ret.result == 0 or ret.result == 16 then
      if RefreshDeveloper then
        RefreshDeveloper(false)
      end
      ShowGameTips(GetS(4753), 3)
      RemoveMyFollowPlayer(data.uin)
      NeedUpdateFollowingPlayers = true
      if UpdateAttentionConnoisseurOnChange then
        UpdateAttentionConnoisseurOnChange(data.uin, "remove")
      end
      MiniworksUpdateTakeBtn(true)
      if getglobal("PlayerExhibitionCenter"):IsShown() then
        PEC_UpdatePlayerCenterState()
      end
      SandboxLua.eventDispatcher:Emit(nil, "UPDATE_FOLLOW", MNSandbox.SandboxContext():SetData_Bool("isFollow", false):SetData_String("uinStr", tostring(data.uin)))
      callback_(true)
    else
      ShowGameTipsWithoutFilter(GetS(4729) .. "(" .. tostring(ret.result) .. ")", 3)
      callback_(false)
    end
  else
    ShowGameTipsWithoutFilter(GetS(4729), 3)
    callback_(false)
  end
end

function HasMorePhonePlayerData()
  return #friendservice.phonePlayers < #friendservice.phoneContactsAll
end

function ReqPhonePlayerData()
  print("ReqPhonePlayerData")
  if friendservice.phoneContactsPulling then
    return
  end
  if not friendservice.phoneContactsPulled then
    friendservice.phoneContactsAll = {}
    friendservice.phonePlayers = {}
    friendservice.phoneContactsPulling = true
    SdkManager:QueryContactPersons()
    return
  end
  if #friendservice.phonePlayers < #friendservice.phoneContactsAll then
    local first = #friendservice.phonePlayers + 1
    local last = math.min(first + 10 - 1, #friendservice.phoneContactsAll)
    ReqPhonePlayerDetailData(first, last)
  end
end

function OnContactPersons(num)
  friendservice.phoneContactsPulling = false
  friendservice.phoneContactsPulled = true
  print("OnContactPersons:" .. num)
  for i = 0, num - 1 do
    local raw = SdkManager:GetContactPerson(i)
    local cp = {
      name = raw.name,
      phone = raw.phone
    }
    table.insert(friendservice.phoneContactsAll, cp)
  end
  threadpool:work(function()
    ReqPhonePlayerData()
  end)
end

function ReqPhonePlayerDetailData(first, last)
  if friendservice.phonePlayersPulling then
    return
  end
  print("ReqPhonePlayerDetailData: " .. first .. ", " .. last)
  friendservice.phonePlayersPulling = true
  local phonelist = {}
  for i = first, last do
    local cp = friendservice.phoneContactsAll[i]
    table.insert(phonelist, cp.phone)
  end
  print("phonelist2uinlist", phonelist)
  local code, data = BuddyManager:phonelist2uinlist(phonelist)
  print("phonelist2uinlist returns:", code, data)
  if code ~= 0 then
    data = {}
  end
  local uins = {}
  local phone_uins = {}
  for i = 1, #data do
    local t = data[i]
    table.insert(uins, t.Uin)
    phone_uins[tostring(t.Phone)] = t.Uin
  end
  ReqPlayerDatas(uins, RespPhonePlayerDetailData, {
    first = first,
    last = last,
    phone_uins = phone_uins
  })
end

function RespPhonePlayerDetailData(uin_datas, data)
  friendservice.phonePlayersPulling = false
  print("RespPhonePlayerDetailData")
  print("data.phone_uins = ", data.phone_uins)
  print("uin_datas = ", uin_datas)
  for i = data.first, data.last do
    local cp = friendservice.phoneContactsAll[i]
    print("cp = ", cp)
    local uin = data.phone_uins[cp.phone]
    if uin and uin_datas[uin] then
      local fridData = table.clone(uin_datas[uin])
      fridData.name = cp.name
      fridData.phone = cp.phone
      table.insert(friendservice.phonePlayers, fridData)
    else
      local fridData = CreateFriendData()
      fridData.name = cp.name
      fridData.phone = cp.phone
      table.insert(friendservice.phonePlayers, fridData)
    end
  end
  print("friendservice.phonePlayers = ", friendservice.phonePlayers)
  UpdatePhonePlayers()
end

function ParseFriendData(data)
  if not data or next(data) == nil then
    return nil
  end
  local fridData = CreateFriendData(data.baseinfo and data.baseinfo.Uin)
  fridData.is_online = data.online or false
  fridData.relation = DecodeRelation(data.relation or 0)
  if data.baseinfo then
    fridData.name = data.baseinfo.RoleInfo.NickName
    fridData.uin = data.baseinfo.Uin
    fridData.headskin = data.baseinfo.RoleInfo.SkinID
    fridData.headmodel = data.baseinfo.RoleInfo.Model
    fridData.clt_ver = data.baseinfo.CltVersion
    fridData.lastLoginTime = data.baseinfo.LastLoginTime or 0
  end
  if data.profile then
    fridData.gender = data.profile.gender
    fridData.headframe = data.profile.head_frame_id or 0
    if data.profile.header then
      fridData.headurl = data.profile.header.url
      fridData.headmd5 = data.profile.header.md5
    end
    if data.profile.RoleInfo then
      fridData.HasAvatar = data.profile.RoleInfo.HasAvatar
      if data.profile.RoleInfo.SkinID then
        fridData.headskin = data.profile.RoleInfo.SkinID
      end
      if data.profile.RoleInfo.Model then
        fridData.headmodel = data.profile.RoleInfo.Model
      end
    end
  end
  if not fridData.headmodel or 0 >= fridData.headmodel then
    fridData.headmodel = 2
  end
  fridData.is_ingame = false
  fridData.is_inteam = false
  if "table" == type(data.statusinfo) then
    if data.statusinfo[1] == "ingame" then
      fridData.is_ingame = true
      fridData.ingame_exdata = safe_string2table(data.statusinfo[3])
      if fridData.ingame_exdata then
        if data.roomstatus then
          fridData.ingame_exdata.canJoin = tonumber(data.roomstatus.joinable) == 1
          local uinlist = utils.split(data.roomstatus.uinlist, ",")
          fridData.ingame_exdata.curPlayer = uinlist and #uinlist or 1
          print("Harkey121 canjoin: ", fridData.ingame_exdata.canJoin)
        else
          fridData.ingame_exdata.canJoin = true
        end
      end
    elseif data.statusinfo[1] == "inteam" then
      fridData.is_inteam = true
      fridData.inteam_exdata = FriendMgr:UnpackFriendInteamExdata(data.statusinfo[2], data.statusinfo[3])
    end
  end
  if fridData.uin and 0 < fridData.uin then
    return fridData
  else
    return nil
  end
end

local cnt = 0

function OnFriendInfo(data, bNotRefreshVeiw)
  bNotRefreshVeiw = bNotRefreshVeiw or false
  print("OnFriendInfo:begin:")
  if data then
    local fridData = ParseFriendData(data)
    if fridData then
      cnt = cnt + 1
      print("\229\165\189\229\143\139>>OnFriendInfo \229\189\147\229\137\141\230\155\180\230\150\176\228\186\186\230\149\176=", cnt, ",Uin=", fridData.uin, ",Name=", fridData.name)
    end
    if fridData and fridData.relation then
      if fridData.relation.is_myfriend or fridData.uin == 1000 or fridData.uin == 1000001000 then
        print("enterif:111:")
        print(friendservice.myfriends)
        AddOrUpdateMyFriend(fridData)
        print("enterif:222:")
        print(friendservice.myfriends)
        if not bNotRefreshVeiw then
          NeedUpdateMyFriendList = true
        end
        if IsUIFrameShown("RoomInviteFriendBox") then
          UpdateRoomInviteFriendFrame()
        end
        if IsUIFrameShown("CreateRoomInviteFriendBox") then
          GetInst("UIManager"):GetCtrl("CreateRoomInviteFriend"):loadFriendList()
        end
        if IsUIFrameShown("FriendChestBox") then
          UpdateFriendChest()
        end
        if IsUIFrameShown("GroupChatInviteFriendScrollView") then
          UpdateGroupChatInviteFriendFrame()
        end
        if GetInst("TeamupInterface") then
          GetInst("TeamupInterface"):UpdateTeamupFriendList()
        end
      end
      if fridData.relation.is_beapply and not fridData.relation.is_myfriend then
        if GetAskingAddFriendUserByUin(fridData.uin) == nil then
          friendservice.askingAddFriendUnreadUinSet[fridData.uin] = true
          UpdateRedTags()
          if isShouQPlatform() then
            UpdateQQFriendRedTags()
          end
        end
        AddOrUpdateAskingAddFriendUsers(fridData)
        if not bNotRefreshVeiw then
          NeedUpdateAddingFriends = true
          NeedUpdateMyFriendList = true
          NeedUpdateMyGroupList = true
        end
        UpdateFriendBubbleInfoForAddMsg()
        CheckFriendBubbleNotify()
      end
      if fridData.relation.is_toattention then
        AddOrUpdateMyFollowPlayer(fridData)
        if not bNotRefreshVeiw then
          NeedUpdateFollowingPlayers = true
        end
        if HasUIFrame("AttentionConnoisseurBox") and getglobal("AttentionConnoisseurBox"):IsShown() and UpdateAttentionConnoisserurUI then
          UpdateAttentionConnoisserurUI()
        end
      end
      if fridData.relation.is_beattention then
        AddOrUpdateMyFansPlayer(fridData)
        if not bNotRefreshVeiw then
          NeedUpdateFansPlayers = true
        end
      end
      return fridData
    end
  end
  print("OnFriendInfo:end:")
end

function PackTeamInviteChatMsg(fromUin, inviteInfo)
  if fromUin and "table" == type(inviteInfo) then
    local data = {
      send_time = inviteInfo.InviteTime or getServerTime(),
      ts = inviteInfo.InviteTime or getServerTime(),
      show_type = 1,
      chat_msg = "\233\152\159\228\188\141\233\130\128\232\175\183\228\191\161\230\129\175",
      online = true,
      chat_from = 0,
      pushchannel = 0,
      des_uin = AccountManager:getUin(),
      cmd = "chat_notify",
      src_uin = fromUin
    }
    local t_extend = {
      Type = "InviteJoinTeam",
      InviteTime = inviteInfo.InviteTime,
      TeamVer = inviteInfo.Version,
      PlayerNum = inviteInfo.CurPlayerNum,
      PlayerMaxNum = inviteInfo.MaxPlayerNum,
      InviteRspUin = inviteInfo.InviteRspUin
    }
    local extend_data = JSON:encode(t_extend)
    extend_data = ns_http.func.base64_encode(extend_data)
    extend_data = ns_http.func.url_encode(extend_data)
    data.extend_data = extend_data
    return data
  else
    return nil
  end
end

function OnFriendMsg(data)
  if data then
    LogRedDot("\229\165\189\229\143\139-OnFriendMsg:", data.cmd)
    if data.cmd == "applyed_notify" then
      if friendservice.myfriendsPulled then
        local fridData = ParseFriendData(data)
        if fridData then
          AddOrUpdateAskingAddFriendUsers(fridData)
          friendservice.askingAddFriendUnreadUinSet[fridData.uin] = true
          LogRedDot("\229\165\189\229\143\139-\231\148\179\232\175\183\229\138\160\232\135\170\229\183\177\228\184\186\229\165\189\229\143\139-\230\142\168\233\128\129\231\154\132 from uin=:", fridData.uin)
          NewRedDotMgr:UpdateRedDotItem(NewRedDotConst.E_DataType.FriendApply, fridData.uin)
          NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendApply)
          UpdateRedTags()
          UpdateFriendBubbleInfoForAddMsg()
          CheckFriendBubbleNotify()
          AddApplyfriendMsg(fridData)
          NeedUpdateAddingFriends = true
          NeedUpdateMyFriendList = true
          NeedUpdateMyGroupList = true
        end
      else
        print("discard: applyed_notify")
      end
    elseif data.cmd == "accepted_notify" then
      if friendservice.myfriendsPulled then
        local fridData = ParseFriendData(data)
        if fridData and fridData.relation then
          LogRedDot("\229\165\189\229\143\139-\229\144\140\230\132\143\230\183\187\229\138\160\229\165\189\229\143\139-\230\142\168\233\128\129\231\154\132 from uin=", fridData.uin)
          NewRedDotMgr:UpdateRedDotItem(NewRedDotConst.E_DataType.FriendChat, fridData.uin)
          NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendChat)
          ShowGameTips(GetS(64, fridData.name), 3)
          fridData.relation.is_eachother = true
          AddOrUpdateMyFriend(fridData)
          NeedUpdateMyFriendList = true
          if recentPlaymate then
            recentPlaymate.removePlayerByUin(fridData.uin)
          end
          if getglobal("PlayerExhibitionCenter"):IsShown() then
            PEC_UpdatePlayerCenterState()
          end
          fridData = GetFriendDataByUin(fridData.uin)
          if fridData then
            if GetInst("MiniUIManager"):GetCtrl("SocialHall") then
              GetInst("MiniUIManager"):GetCtrl("SocialHall"):UpdateFriends()
            end
            if GetInst("OnlineFriendDataMgr") then
              GetInst("OnlineFriendDataMgr"):DoOnFriendNotify(fridData, GetInst("OnlineFriendDataMgr"):GetFriendOperate().addFriend)
            end
          end
        end
      else
        print("discard: accepted_notify")
      end
    elseif data.cmd == "removed_notify" then
      if data.des_uin and tonumber(data.des_uin) == AccountManager:getUin() and data.src_uin then
        LogRedDot("\229\165\189\229\143\139-\232\162\171\229\136\160\233\153\164-\230\142\168\233\128\129\231\154\132 \229\165\189\229\143\139uin=" .. data.src_uin, friendservice.myfriendsPulled)
        friendservice:clearOfflineMsgList(friendservice.msgTag.Chat, tonumber(data.src_uin))
        friendservice:saveOfflineMsgList(friendservice.msgTag.Chat)
        NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.FriendChat, data.src_uin)
        NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendChat, nil, {
          opId = data.src_uin,
          isCancel = true
        })
        NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.FriendApply, data.src_uin)
        NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendApply)
        if friendservice.req_chat_flag and friendservice.req_chat_flag[tonumber(data.des_uin)] then
          friendservice.req_chat_flag[tonumber(data.des_uin)][tonumber(data.src_uin)] = false
        end
      end
      if friendservice.myfriendsPulled then
        if tonumber(data.des_uin) == AccountManager:getUin() then
          local playeruin = tonumber(data.src_uin)
          if RemoveMyFriend(playeruin) then
            NeedUpdateMyFriendList = true
          end
          if getglobal("PlayerExhibitionCenter"):IsShown() then
            PEC_UpdatePlayerCenterState()
          end
          if GetInst("MiniUIManager"):GetCtrl("SocialHall") then
            GetInst("MiniUIManager"):GetCtrl("SocialHall"):UpdateFriends()
          end
          if GetInst("OnlineFriendDataMgr") then
            GetInst("OnlineFriendDataMgr"):DoOnFriendNotify(playeruin, GetInst("OnlineFriendDataMgr"):GetFriendOperate().removeFriend)
          end
        end
      else
        print("discard: removed_notify")
      end
    elseif data.cmd == "chat_notify" then
      if friendservice.myfriendsPulled then
        local from = tonumber(data.src_uin)
        local to = tonumber(data.des_uin)
        if to == AccountManager:getUin() then
          if CheckIngorExtendMsg(data.extend_data) then
            return
          end
          local msg = {
            uin = from,
            text = data.chat_msg,
            time = tonumber(data.send_time)
          }
          if data.extend_data then
            msg.extend_data = data.extend_data
            if ParseExtendMsg and type(ParseExtendMsg) == "function" then
              ParseExtendMsg(msg)
            end
          end
          friendservice.myfriendsUnreadUinSet[from] = true
          AddChatMessage(msg.uin, msg)
          local msgTag = friendservice.msgTag.Chat
          local readFlag = 1
          if not ChattingFriendUin or ChattingFriendUin ~= from then
            if not friendservice:isExistOfflineMsg(msgTag, from, data.send_time) then
              if data.chat_msg and not string.match(data.chat_msg, "$stringdef_%d+") then
                NewRedDotMgr:AddRedDotItem(NewRedDotConst.E_DataType.FriendChat, from, 1)
                LogRedDot("\229\165\189\229\143\139-\230\150\176\230\182\136\230\129\175-\230\142\168\233\128\129 uin=:", from, ",sendTime=", data.send_time, ",\232\175\165\230\142\168\233\128\129\229\156\168\231\188\147\229\173\152\228\184\173\239\188\140\230\150\176\229\162\158\231\186\162\231\130\185")
              end
            else
              LogRedDot("\229\165\189\229\143\139-\230\150\176\230\182\136\230\129\175-\230\142\168\233\128\129 uin=:", from, ",sendTime=", data.send_time, ",\232\175\165\230\142\168\233\128\129\228\184\141\229\156\168\231\188\147\229\173\152\228\184\173\239\188\140\228\184\141\230\150\176\229\162\158\231\186\162\231\130\185")
            end
            NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendChat)
          else
            readFlag = 2
            LogRedDot("\229\165\189\229\143\139-\230\150\176\230\182\136\230\129\175-\230\142\168\233\128\129 \229\189\147\229\137\141\232\129\138\229\164\169\231\148\168\230\136\183=\230\142\168\233\128\129\231\148\168\230\136\183,\228\184\141\230\150\176\229\162\158\231\186\162\231\130\185 ChattingFriendUin=", ChattingFriendUin)
          end
          friendservice:addOfflineMsgList(msgTag, from, {
            [1] = {
              [1] = from,
              [2] = data.send_time,
              [3] = data.chat_msg,
              [4] = data.extend_data,
              [5] = data.show_type,
              [6] = readFlag
            }
          })
          friendservice:saveOfflineMsgList(msgTag)
          UpdateChatMessages(true)
          local fridData = GetFriendDataByUin(from)
          if fridData then
            fridData.last_chat = tonumber(data.send_time)
            NeedUpdateMyFriendList = true
            local filterInfo = {
              time = data.send_time,
              src_uin = data.src_uin
            }
            ChatContentFrameEvent(nil, 3, fridData.name, data.chat_msg, false, filterInfo, data.extend_data)
          end
        end
        if data.online ~= nil then
          local fridData = GetFriendDataByUin(from)
          if fridData then
            fridData.is_online = data.online
            NeedUpdateMyFriendList = true
          end
        end
        UpdateRedTags()
        UpdateFriendBubbleInfoForIM()
        CheckFriendBubbleNotify()
        if isShouQPlatform() then
          UpdateQQFriendRedTags()
        end
        friendservice.save()
      else
        print("discard: chat_notify")
      end
    elseif data.cmd == "group_chat_notify" then
      print("group_chat_notify:\230\148\182\229\136\176\231\190\164\232\129\138\230\182\136\230\129\175:")
      if not data.extend_data then
        return
      end
      local url_decode_jsonStr = ns_http.func.url_decode(data.extend_data)
      local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
      local t_extend = JSON:decode(base64_decode_jsonStr)
      if not t_extend then
        return
      end
      print("group_chat_notify extend is", t_extend)
      print("old t_extend.send_time = ", t_extend.send_time)
      t_extend.send_time = Group_ChangeSendTimeToSecond(t_extend.send_time)
      print("new t_extend.send_time = ", t_extend.send_time)
      if t_extend.Type == "CreateGroup" then
        print("CreateGroup1")
        GroupChat_OnCreateGroup(t_extend)
        print("CreateGroup2")
        FrameChat_UpdateGroupChatList()
        if getglobal("GroupFriendFrame"):IsShown() then
          UpdateGroupDetailInfo()
        end
        UpdateGroupChatFrame()
      elseif t_extend.Type == "InviteGroup" then
        print("InviteGroup")
        LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\232\162\171\233\130\128\232\175\183\229\138\160\229\133\165-\230\142\168\233\128\129\231\154\132")
        NewRedDotMgr:UpdateRedDotItem(NewRedDotConst.E_DataType.FriendGroupApply)
        NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendGroupApply)
        GroupChat_OnInviteToGroup(t_extend)
        FrameChat_UpdateGroupChatList()
        UpdateGroupChatFrame()
      elseif t_extend.Type == "KickGroup" then
        local groupId = t_extend.GroupID
        DeleteGroupMember(t_extend.GroupID, t_extend.KickUins)
        LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\232\162\171\232\184\162\228\186\134-\230\142\168\233\128\129\231\154\132 groupId=", groupId)
        OnRemoveGroup(groupId)
        UpdateGroupChatFrame()
        if t_extend.KickUins and tonumber(t_extend.KickUins) == tonumber(AccountManager:getUin()) then
          table.insert(friendservice.groupApply, t_extend)
          friendservice.askingGroupRedFlag = true
          UpdateChatRequestListRedTag()
        end
      elseif t_extend.Type == "QuitGroup" then
        DeleteGroupMember(t_extend.GroupID, t_extend.KickUins)
        UpdateGroupChatFrame()
      elseif t_extend.Type == "UpdateGroupInfo" then
        GroupChat_OnChangeGroupName(t_extend)
        FrameChat_UpdateGroupChatList()
        UpdateGroupChatFrame()
      elseif t_extend.Type == "ChangGroupLord" then
        ChangeNewLordForGroup(t_extend)
      elseif t_extend.Type == "SetSilent" then
        GroupChat_OnSetSilent(t_extend)
      elseif t_extend.Type == "SendMsg" then
        if t_extend.uin == tonumber(AccountManager:getUin()) then
          return
        end
        local readFlag = 1
        local msgTag = friendservice.msgTag.Group
        if not ChattingFriendUin or ChattingFriendUin ~= t_extend.groupid then
          if not friendservice:isExistOfflineMsg(msgTag, t_extend.groupid, t_extend.send_time) then
            NewRedDotMgr:AddRedDotItem(NewRedDotConst.E_DataType.FriendGroupChat, t_extend.groupid, 1)
            LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\230\150\176\230\182\136\230\129\175-\230\142\168\233\128\129 groupId=:", t_extend.groupid, ",sendTime=", data.send_time, ",\232\175\165\230\142\168\233\128\129\229\156\168\231\188\147\229\173\152\228\184\173\239\188\140\230\150\176\229\162\158\231\186\162\231\130\185")
          else
            LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\230\150\176\230\182\136\230\129\175-\230\142\168\233\128\129 groupId=:", t_extend.groupid, ",sendTime=", data.send_time, ",\232\175\165\230\142\168\233\128\129\228\184\141\229\156\168\231\188\147\229\173\152\228\184\173\239\188\140\228\184\141\230\150\176\229\162\158\231\186\162\231\130\185")
          end
          NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendGroupChat)
        else
          readFlag = 2
          LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\230\150\176\230\182\136\230\129\175-\230\142\168\233\128\129 \229\189\147\229\137\141\232\129\138\229\164\169\231\148\168\230\136\183=\230\142\168\233\128\129\231\148\168\230\136\183,\228\184\141\230\150\176\229\162\158\231\186\162\231\130\185 ChattingFriendUin=", ChattingFriendUin)
        end
        friendservice:addOfflineMsgList(msgTag, t_extend.groupid, {
          [1] = {
            [1] = t_extend.groupid,
            [2] = t_extend.send_time,
            [3] = t_extend.text,
            [4] = data.extend_data,
            [5] = t_extend.Type,
            [6] = readFlag
          }
        })
        friendservice:saveOfflineMsgList(msgTag)
        SetGroupMessageUnReadedState(t_extend.groupid, true)
        t_extend.is_success = true
        local amcode = AddNewGroupChatMessage(t_extend)
        if amcode ~= -1 then
          FrameChat_UpdateGroupChatList()
          UpdateGroupChatFrame()
          UpdateGroupChatMessages(t_extend.groupid, true)
        end
        UpdateFriendBubbleInfoForIM()
        CheckFriendBubbleNotify()
      elseif t_extend.Type == "DissolveGroup" then
        local groupId = t_extend.GroupID
        DeleteGroupMember(groupId, t_extend.GroupCreator)
        LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\232\167\163\230\149\163-\230\142\168\233\128\129\231\154\132 groupId=", groupId)
        OnRemoveGroup(groupId)
        table.insert(friendservice.groupApply, t_extend)
        friendservice.askingGroupRedFlag = true
        UpdateGroupChatFrame()
      elseif t_extend.Type == "Invite" then
        if friendservice.isOpenAutoEnterGroup == 1 then
          ReqAgreeGroupApply(t_extend.GroupID)
        else
          GroupChat_OnUpdateList(t_extend)
          UpdateChatRequestListRedTag()
          UpdateFriendBubbleInfoForAddMsg()
          CheckFriendBubbleNotify()
        end
      elseif t_extend.Type == "AccceptInvite" then
        SetGroupMessageUnReadedState(t_extend.group_id, true)
        print("AccceptInvite1")
        GroupChat_OnInviteToGroup(t_extend)
        print("AccceptInvite2")
        UpdateGroupChatFrame()
      elseif t_extend.Type == "ShareMsg" then
        SetGroupMessageUnReadedState(t_extend.groupid, true)
        AddNewGroupChatMessage(t_extend)
        FrameChat_UpdateGroupChatList()
        UpdateGroupChatFrame()
        UpdateGroupChatMessages(t_extend.groupid, true)
      elseif t_extend.Type == "Report" then
        UpdateForbbidenInfo(t_extend)
      elseif t_extend.Type == "HeadIcon" then
        print("group_chat_notify HeadIcon", t_extend)
        SaveGroupChatHeadInfo(t_extend)
      end
    end
    if HomeLandChatCall then
      HomeLandChatCall("DoRefresh", "on_friend_msg", data)
    end
  end
end

function UpdateForbbidenInfo(data)
  if data.ReportType == 1 then
    friendservice.groupchat_isForbbiden = false
    friendservice.groupchat_forbbidenTime = 0
  elseif data.ReportType == 2 and 0 < data.ReportEndTime then
    friendservice.groupchat_isForbbiden = true
    friendservice.groupchat_forbbidenTime = data.ReportEndTime
  end
end

function CheckGroupChatForbbiden()
  if friendservice.groupchat_isForbbiden then
    local tiem = os.date("%Y-%m-%d", friendservice.groupchat_forbbidenTime)
    ShowGameTips(GetS(31033, tiem))
    return true
  end
end

function OnClientNotify(data)
  print("OnClientNotify", data)
  if data.msg.type and data.msg.type == "QQAuthorize" then
    OnQQAuthorizeMsg(data)
  end
end

function GetQQAuthorizeMsg(uin)
  print("GetQQAuthorizeMsg", friendservice.qq_authorize, uin)
  for i = 1, #friendservice.qq_authorize do
    if friendservice.qq_authorize[i].msg and friendservice.qq_authorize[i].msg.type == "QQAuthorize" and friendservice.qq_authorize[i].msg.uin == uin then
      return friendservice.qq_authorize[i]
    end
  end
  return nil
end

function OnQQAuthorizeMsg(data)
  print("OnQQAuthorizeMsg", friendservice.qq_authorize)
  local ret, baseInfo = AccountManager:other_baseinfo(AccountManager:getUin())
  if (ret ~= ErrorCode.OK or baseInfo.extra.openid == nil or baseInfo.extra.openid == "") and GetQQAuthorizeMsg(data.fromuin) == nil then
    table.insert(friendservice.qq_authorize, data)
    NeedUpdateQQAuthOrize = true
    friendservice.unreadQQAuthorize = true
    UpdateRedTags()
    friendservice.save()
  end
end

function OnFriendNotify(uin, msglist, extData)
  print("OnFriendNotify:" .. uin)
  print(msglist)
  print("Harkey131 extData: ", extData)
  local fridData = GetFriendDataByUin(uin)
  if fridData then
    local refreshFriend = false
    for i = 1, #msglist do
      local msg = msglist[i]
      local action = msg[1]
      if action == "online" then
        fridData.is_online = true
        refreshFriend = true
      elseif action == "offline" then
        if fridData.ingame_exdata and UinIsInRoomlockedList(fridData.ingame_exdata.roomID, uin) then
          ResetRoomLocked(fridData.ingame_exdata.roomID)
        end
        fridData.is_online = false
        fridData.ingame_exdata = nil
        fridData.is_ingame = false
        refreshFriend = true
      elseif action == "ingame" then
        fridData.is_ingame = true
        fridData.ingame_exdata = safe_string2table(msg[3])
        if extData and extData.roomstatus then
          fridData.ingame_exdata.canJoin = tonumber(extData.roomstatus.joinable) == 1
        end
        local roomlock = GetRoomLocked(fridData.ingame_exdata and fridData.ingame_exdata.roomID)
        fridData.ingame_exdata.canJoin = true
        if roomlock and roomlock.uinlist then
          local uinlist = utils.split(roomlock.uinlist, ",")
          local uinCounts = #uinlist
          for i = 1, uinCounts do
            if tonumber(uinlist[i]) == tonumber(uin) then
              fridData.ingame_exdata.canJoin = tonumber(roomlock.joinable) == 1
              break
            end
          end
        end
        for i = 1, #friendservice.myfriends do
          local friendData = friendservice.myfriends[i]
          if friendData.ingame_exdata and friendData.ingame_exdata.roomID == fridData.ingame_exdata.roomID then
            friendData.ingame_exdata.curPlayer = fridData.ingame_exdata.curPlayer
          end
        end
        refreshFriend = true
      elseif action == "outgame" then
        for i = 1, #friendservice.myfriends do
          local friendData = friendservice.myfriends[i]
          if friendData.ingame_exdata and friendData.ingame_exdata.roomID == fridData.ingame_exdata.roomID then
            friendData.ingame_exdata.curPlayer = fridData.ingame_exdata.curPlayer - 1
          end
        end
        if fridData.ingame_exdata and UinIsInRoomlockedList(fridData.ingame_exdata.roomID, uin) then
          ResetRoomLocked(fridData.ingame_exdata.roomID)
        end
        fridData.is_ingame = false
        fridData.ingame_exdata = nil
        refreshFriend = true
      elseif action == "inteam" then
        fridData.is_inteam = true
        fridData.inteam_exdata = FriendMgr:UnpackFriendInteamExdata(msg[2], msg[3])
        refreshFriend = true
      elseif action == "outteam" then
        fridData.is_inteam = false
        fridData.inteam_exdata = nil
        refreshFriend = true
      end
    end
    if refreshFriend then
      NeedUpdateMyFriendList = true
    end
    if HomeLandChatCall then
      HomeLandChatCall("DoRefresh", "on_friend_notify", fridData)
    end
    if GetInst("TeamupInterface") then
      GetInst("TeamupInterface"):UpdateTeamupFriendList()
    end
    if GetInst("SocialHallDataMgr") then
      GetInst("SocialHallDataMgr"):DoOnFriendNotify(fridData)
    end
    if GetInst("OnlineFriendDataMgr") then
      GetInst("OnlineFriendDataMgr"):DoOnFriendNotify(fridData)
    end
  end
end

local roomlocked = {}

function GetRoomLocked(roomid)
  return roomlocked[roomid]
end

function ResetRoomLocked(roomid)
  roomlocked[roomid] = {}
end

function UinIsInRoomlockedList(roomid, uin)
  if not (roomid and roomlocked[roomid]) or not roomlocked[roomid].uinlist then
    return false
  end
  local uinlist = utils.split(roomlocked[roomid].uinlist, ",")
  local nums = #uinlist
  for i = 1, nums do
    if tonumber(uin) == tonumber(uinlist[i]) then
      return true
    end
  end
  return false
end

function OnRoomlocked(data)
  print("Harkey131 data: ", data)
  if not data then
    return
  end
  local uinlist = utils.split(data.uinlist, ",")
  local uinCounts = #uinlist
  roomlocked[data.roomid] = data
  if 0 < uinCounts then
    for i = 1, uinCounts do
      local fridData = GetFriendDataByUin(tonumber(uinlist[i]))
      if fridData then
        if fridData.ingame_exdata then
          fridData.ingame_exdata.canJoin = tonumber(data.joinable) == 1
          fridData.ingame_exdata.curPlayer = uinCounts
        end
        local uin = uinlist[i]
        if string.len(data.roomid) >= 36 then
          local uinStr = string.sub(data.roomid, 1, 10)
          print("Harkey131 uinStr: ", uinStr, uin)
          uin = tonumber(uinStr)
        end
      end
    end
  else
  end
  if getglobal("GamePopUpsFrame"):IsShown() then
    UpdateGamePopUpsFrame()
  end
  NeedUpdateMyFriendList = true
end

function GetMyFriendHomeInfo(uin)
  if friendservice.myfriendHomes[uin] == nil then
    local info = {
      water = math.random(0, 3),
      worms = math.random(0, 1)
    }
    print("GetMyFriendHomeInfo ", uin, info)
    friendservice.myfriendHomes[uin] = info
  end
  return friendservice.myfriendHomes[uin]
end

function ReqMyFriendList(showLoadLoop)
  print("ReqMyFriendList showLoadLoop=", showLoadLoop, gDebugTraceback())
  if showLoadLoop then
    ShowLoadLoopFrame(true, "file:friendservice -- func:ReqMyFriendList")
  end
  friendservice.load()
  local requestId = gen_gid()
  TechRecordUtils.RecordReq("9999", ETechRecordType.Query_Friend_List, nil, {request_id = requestId})
  local code, data = BuddyManager:query_friend_list()
  TechRecordUtils.RecordResp("9999", ETechRecordType.Query_Friend_List, code, nil, {request_id = requestId})
  print("buddysvr friend_list1 returns")
  LogRedDot("\229\165\189\229\143\139 ReqMyFriendList code=", code, ",data=", data)
  LogRedDot("\229\165\189\229\143\139 \230\157\165\230\186\144=", gDebugTraceback())
  friendservice.myfrienduins = {}
  friendservice.myfriendHomes = {}
  friendservice.followinguins = {}
  friendservice.fansuins = {}
  local myfriendsCount = 0
  local applyFriendsCount = 0
  local followPlayersCount = 0
  local fansPlayersCount = 0
  local uinToOnline = {}
  if code == 0 and data then
    friendservice.myfriendsPulled = true
    local uinToRelation = {}
    friendservice.myfrienduins[GetMiniCaptainUin()] = true
    for i = 1, #data do
      local fridData = data[i]
      local uin = fridData.uin
      local relation = DecodeRelation(fridData.relation or 0)
      uinToRelation[uin] = relation
      uinToOnline[uin] = fridData.online
      if fridData.delete_time and fridData.make_time and fridData.delete_time > fridData.make_time then
        RemoveMyFriend(uin)
      else
        if relation.is_myfriend then
          friendservice.myfrienduins[uin] = true
          myfriendsCount = myfriendsCount + 1
          MyFriendsBriefKVInsert(uin, "mark", fridData.mark)
        end
        if relation.is_beapply and not relation.is_myfriend then
          applyFriendsCount = applyFriendsCount + 1
          friendservice.askingAddFriendUnreadUinSet[uin] = true
          LogRedDot("\229\165\189\229\143\139-\231\148\179\232\175\183\229\138\160\232\135\170\229\183\177\228\184\186\229\165\189\229\143\139-uin=", uin)
          NewRedDotMgr:UpdateRedDotItemOnce(NewRedDotConst.E_DataType.FriendApply, uin)
          NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendApply)
        end
        if relation.is_black and not IncludeBlacklistByUin(uin) then
          local code, ret = BuddyManager:query_friend_info(uin, true)
          if code == ErrorCode.OK then
            local fridData = ParseFriendData(ret)
            table.insert(friendservice.blacklist, fridData)
          end
        end
        if relation.is_toattention then
          followPlayersCount = followPlayersCount + 1
          friendservice.followinguins[uin] = true
          LogRedDot("\229\165\189\229\143\139-\232\135\170\229\183\177\229\133\179\230\179\168\231\154\132 uin=", uin)
        end
        if relation.is_beattention then
          fansPlayersCount = fansPlayersCount + 1
          friendservice.fansuins[uin] = true
          LogRedDot("\229\165\189\229\143\139 \229\133\179\230\179\168\232\135\170\229\183\177\231\154\132 uin=", uin)
        end
      end
    end
    FriendMgr:FriendRefreshWithRelation(uinToRelation)
  end
  local reqlist = {}
  for uin, _ in pairs(friendservice.myfrienduins) do
    local lastReadTime = friendservice.myfriendsLastReadTimes[uin]
    if lastReadTime then
      table.insert(reqlist, {uin, lastReadTime})
    else
      table.insert(reqlist, {uin, 0})
    end
  end
  print("BuddyManager:friend_check_newchat", reqlist)
  local code, uinlist = BuddyManager:friend_check_newchat(reqlist)
  print("BuddyManager:friend_check_newchat returns: " .. code)
  print(uinlist)
  friendservice.myfriendsUnreadUinSet = {}
  local msgTag = friendservice.msgTag.Chat
  if code == 0 and uinlist and 0 < #uinlist then
    for i, uin in ipairs(uinlist) do
      if uin ~= AccountManager:getUin() then
        local from = uin
        friendservice.myfriendsUnreadUinSet[from] = true
        local unreadCode, unreadList = BuddyManager:query_friend_offlinechat(from)
        if unreadCode == 0 then
          LogRedDot("\229\165\189\229\143\139-\230\150\176\230\182\136\230\129\175-\231\166\187\231\186\191-uin=", from, ",\230\156\141\229\138\161\229\153\168\232\191\148\229\155\158-\230\156\170\232\175\187\230\182\136\230\129\175\230\128\187\230\149\176=", #unreadList)
          friendservice:addOfflineMsgList(msgTag, from, unreadList)
          friendservice:saveOfflineMsgList(msgTag)
        end
      end
    end
  end
  friendservice:refreshOfflineRedDot(friendservice.msgTag.Chat)
  local _unReadUinList = friendservice:getUnReadUinList(friendservice.msgTag.Chat)
  for idx, uin in ipairs(_unReadUinList) do
    local unReadMsgCnt = friendservice:getOfflineUnReadMsgCnt(friendservice.msgTag.Chat, uin)
    friendservice.myfriendsUnreadUinSet[uin] = 0 < unReadMsgCnt
  end
  print("myfriendsUnreadUinSet=", friendservice.myfriendsUnreadUinSet)
  local _unReadGroupList = friendservice:getUnReadUinList(friendservice.msgTag.Group)
  for idx, groupId in ipairs(_unReadGroupList) do
    local unReadMsgCnt = friendservice:getOfflineUnReadMsgCnt(friendservice.msgTag.Group, groupId)
    friendservice.groupUnreadIdSet[groupId] = 0 < unReadMsgCnt
  end
  print("groupUnreadIdSet=", friendservice.groupUnreadIdSet)
  if MergeNoPullFriendsUinList then
    MergeNoPullFriendsUinList()
  end
  print("friendBubbleFirstTimeReqUnReadMsg", friendservice.friendBubbleFirstTimeReqUnReadMsg)
  if not friendservice.friendBubbleFirstTimeReqUnReadMsg then
    friendservice.friendBubbleFirstTimeReqUnReadMsg = true
    UpdateFriendBubbleInfoForIM()
    CheckFriendBubbleNotify()
  end
  if code == 0 and data then
    FriendMgr:FriendRefreshWithOnline(uinToOnline)
  end
  local apiId = GetClientInfo():getApiId()
  if IsShouQChannel and IsShouQChannel(apiId) then
    local ret, baseInfo = AccountManager:other_baseinfo(AccountManager:getUin())
    if (ret ~= ErrorCode.OK or baseInfo.extra.openid == nil or baseInfo.extra.openid == "") and AccountManager.mobileqq_msglist then
      local ret, data = AccountManager:mobileqq_msglist()
      print("mobileqq_msglist", ret, data)
      if ret == ErrorCode.OK then
        if next(data) ~= nil then
          friendservice.unreadQQAuthorize = true
        end
        for i = 1, #data do
          if GetQQAuthorizeMsg(data[i].fromuin) == nil then
            table.insert(friendservice.qq_authorize, data[i])
          end
        end
      end
    end
  end
  friendservice.save()
  UpdateRedTags()
  if showLoadLoop then
    ShowLoadLoopFrame(false)
  end
end

function FriendRefreshWithOnline(uinToOnline)
  print("FriendRefreshWithOnline", uinToOnline)
  if not uinToOnline then
    return
  end
  for i = #friendservice.myfriends, 1, -1 do
    local fridData = friendservice.myfriends[i]
    if uinToOnline[fridData.uin] ~= nil then
      fridData.is_online = uinToOnline[fridData.uin]
    end
  end
end

function ReqChatMessages(uin)
  print("ReqChatMessages \229\165\189\229\143\139-\230\159\165\232\175\162\232\129\138\229\164\169\228\191\161\230\129\175=" .. uin)
  print(gDebugTraceback())
  local loginUin = AccountManager:getUin()
  friendservice.req_chat_flag = friendservice.req_chat_flag or {}
  friendservice.req_chat_flag[loginUin] = friendservice.req_chat_flag[loginUin] or {}
  if not friendservice.req_chat_flag[loginUin][uin] then
    local code, msglist = BuddyManager:query_friend_offlinechat(uin)
    LogRedDot("\229\165\189\229\143\139-\230\159\165\232\175\162\232\129\138\229\164\169\228\191\161\230\129\175 code = " .. code, ",msglist=", msglist)
    if code == 0 and msglist and type(msglist) == "table" then
      friendservice.req_chat_flag[loginUin][uin] = true
      if #msglist == 0 then
        local cacheMsgList = friendservice:getOfflineMsgList(friendservice.msgTag.Chat, uin)
        for k, v in pairs(cacheMsgList) do
          if v[6] and (v[6] == 1 or v[6] == 2) then
            print("\229\165\189\229\143\139-\230\159\165\232\175\162\232\129\138\229\164\169\228\191\161\230\129\175 \232\191\135\230\187\164\229\142\159\230\142\168\233\128\129\230\182\136\230\129\175\239\188\140\233\129\191\229\133\141\229\134\178\231\170\129 v=", v)
          else
            table.insert(msglist, v)
          end
        end
        LogRedDot("\229\165\189\229\143\139-\230\159\165\232\175\162\232\129\138\229\164\169\228\191\161\230\129\175 \228\189\191\231\148\168\231\188\147\229\173\152\230\149\176\230\141\174 msglist=", msglist)
      end
      for i = 1, #msglist do
        local raw = msglist[i]
        local msg = {
          uin = raw[1],
          text = raw[3],
          time = raw[2]
        }
        local canAdd = true
        if raw[4] then
          msg.extend_data = raw[4]
          if ns_http.func.url_decode and ns_http.func.base64_decode then
            msg.extend_data = raw[4]
            local url_decode_jsonStr = ns_http.func.url_decode(raw[4])
            local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
            local t_extendData = JSON:decode(base64_decode_jsonStr)
            if t_extendData and (t_extendData.Type == "InviteJoinRoom" or t_extendData.Type == "InviteJoinRoomA" or t_extendData.Type == "FriendJoinRoom") and msg.uin == AccountManager:getUin() then
              canAdd = false
            end
          end
          if CheckIngorExtendMsg(msg.extend_data) then
            canAdd = false
          end
        end
        if raw[5] and tonumber(raw[5]) == friendservice.MSG_SHOW_TYPE.except_self and msg.uin == AccountManager:getUin() then
          canAdd = false
        else
        end
        if canAdd then
          AddChatMessage(uin, msg)
        end
      end
    end
  else
    LogRedDot("\229\165\189\229\143\139-\230\159\165\232\175\162\232\129\138\229\164\169\228\191\161\230\129\175-\232\183\179\232\191\135")
  end
  UpdateChatMessages(true)
  friendservice.save()
  if HomeLandChatCall then
    HomeLandChatCall("DoRefresh", "req_chat_msg")
  end
end

ErrorCode_GroupChat = {
  [1] = 759,
  [2] = 759,
  [3] = 759,
  [4] = 759,
  [5] = 20627,
  [6] = 20632,
  [7] = 20643,
  [8] = 759,
  [9] = 759,
  [10] = 31053,
  [11] = 759,
  [12] = 20629,
  [13] = 759,
  [14] = 20647,
  [15] = 10537,
  [16] = 20622,
  [17] = 31037,
  [23] = 121,
  [25] = 22037,
  [26] = 22037,
  [27] = 100218,
  [29] = 100272
}

function ClearGroupChatService(ignoreClearAskingUnread)
  if friendservice.groupchat_switch then
    friendservice.group = {}
    friendservice.groupmsg = {}
    friendservice.groupmembers = {}
    friendservice.groupApply = {}
    CurrentTabIndex = 1
    CurrentGroupIndex = 1
  end
end

function StartGroupChatService()
  if friendservice.groupchat_switch then
    getglobal("FriendChatFrameMainTab2"):Show()
    friendservice.needReqForLastTenGroupChatMsg = true
    friendservice.loadgroup()
    StartGroupMsgSavingThread()
  else
    getglobal("FriendChatFrameMainTab2"):Hide()
  end
end

function InitGroupChatService(ignoreClearAskingUnread)
  friendservice_has_init_groupChatService = true
  func_fix_switch_group_chat()
  friendservice.groupchat_switch = if_open_group_chat()
  ClearGroupChatService(ignoreClearAskingUnread)
  StartGroupChatService()
end

function StartGroupMsgSavingThread()
  local function save()
    friendservice.savegroup_msg()
  end
  
  threadpool:timer(2592000, 5, save, nil)
end

function GetUnreadAskingAddMsgCount()
  local cnt = 0
  for uin, value in pairs(friendservice.askingAddFriendUnreadUinSet or {}) do
    if value then
      cnt = cnt + 1
    end
  end
  if friendservice.groupApply and type(friendservice.groupApply) == "table" then
    cnt = cnt + #friendservice.groupApply
  end
  return cnt
end

function GetUnreadMsgCount()
  local cnt = 0
  for k, v in pairs(friendservice.myfriendsUnreadUinSet or {}) do
    if v then
      cnt = cnt + 1
    end
  end
  for k, v in pairs(friendservice.groupUnreadIdSet or {}) do
    if v then
      cnt = cnt + 1
    end
  end
  return cnt
end

function CheckAndInitFriendBubbleService()
  if friendservice.friendBubbleHandle then
    return
  end
  friendservice.friendBubbleInfo = friendservice.friendBubbleInfo or {
    0,
    0,
    0
  }
  friendservice.friendBubbleDisplayFlag = friendservice.friendBubbleDisplayFlag or {
    false,
    false,
    false
  }
  
  local function checkBubbleInfo()
    if not BuddyManager.chatstatuslist then
      return
    end
    threadpool:work(function()
      local code, ret = BuddyManager:chatstatuslist()
      print("lwtaoP chatstatuslist code = " .. tostring(code), ret or {})
      if code == ErrorCode.OK and ret and ret.friendInGame == 1 then
        UpdateFriendBubbleInfoForPlayingGame()
        CheckFriendBubbleNotify()
        if not friendservice.friendBubbleHandle then
          friendservice.friendBubbleHandle = threadpool:timer(2592000, 300, checkBubbleInfo, nil)
        end
      end
    end)
  end
  
  checkBubbleInfo()
end

function CreateGroupData(groupid, groupname, lorduin, GroupInfo)
  local groupData = {
    groupid = groupid,
    lord = lorduin,
    groupname = ns_http.func.url_decode(groupname),
    isAllowMemberInvite = GroupInfo and GroupInfo.join or 0,
    members = {},
    ignoreList = {},
    forbiddenList = {},
    banGroup = 0,
    iconID = GroupInfo and (GroupInfo.IconID or GroupInfo.group_iconid) or nil,
    iconType = GroupInfo and (GroupInfo.IconType or GroupInfo.group_icontype) or nil,
    top = 0
  }
  return groupData
end

function RemoveGroupData(groupid)
  if groupid == nil then
    return
  end
  for k, v in pairs(friendservice.group) do
    if v.groupid == groupid then
      table.remove(friendservice.group, k)
      return
    end
  end
end

function CreateGroupMemberData(uin, name, headidx)
  local memberData = {
    uin = uin,
    headidx = headidx,
    name = name
  }
  if not name or not headidx then
    memberData.needpull = 1
  end
  return memberData
end

function GetGroupMemberData(uin)
  return friendservice.groupmembers[uin]
end

function CreateGroupChatSystemMsg(type, groupid, name1, name2, time)
  local data = {}
  data.type = type
  data.groupid = groupid
  data.uin = 0
  data.time = time or os.time()
  data.isSystemMsg = true
  data.text = ""
  print("CreateGroupChatSystemMsg", type, groupid, name1, name2, time)
  if type == 1 then
    data.text = GetS(20634, name2) .. "\n" .. GetS(31050)
  elseif type == 2 then
    data.text = GetS(20635, name1, name2) .. "\n" .. GetS(31050)
  elseif type == 3 then
    data.text = GetS(20645, name1)
  elseif type == 4 then
    data.text = GetS(31033, name1)
  elseif type == 5 then
    data.text = GetS(31024, name1)
  elseif type == 6 then
    data.text = GetS(31035, name1)
  elseif type == 7 then
    data.text = GetS(31038, name1)
  end
  return data
end

function FindGroupChatIndex(groupid)
  for i = 1, #friendservice.group do
    if friendservice.group[i].groupid == groupid then
      return i
    end
  end
  return 0
end

function GetGroupDataByGroupId(groupid)
  for i = 1, #friendservice.group do
    if friendservice.group[i].groupid == groupid then
      return friendservice.group[i]
    end
  end
end

function AddOrUpdateGroupMemberData(uin)
  local name = ""
  local headurl
  local headidx = 1
  local needpull
  if uin == AccountManager:getUin() then
    name = AccountManager:getNickName()
    headidx = GetHeadIconIndex()
    needpull = nil
  elseif GetFriendDataByUin(uin) then
    local fridData = GetFriendDataByUin(uin)
    name = fridData.name
    headidx = GetFriendHeadIconIndex(fridData)
    needpull = nil
    if fridData.headurl then
      headurl = fridData.headurl
    end
  elseif GetGroupMemberData(uin) then
    local memberData = GetGroupMemberData(uin)
    name = memberData.name
    headidx = memberData.headidx
    needpull = memberData.needpull
    if memberData.headurl then
      headurl = memberData.headurl
    end
  else
    local code, ret = BuddyManager:query_friend_info(uin, true)
    if code == ErrorCode.OK then
      local fridData = ParseFriendData(ret)
      name = fridData.name
      headidx = GetFriendHeadIconIndex(fridData)
      needpull = nil
      if fridData.headurl then
        headurl = fridData.headurl
      end
    else
      name = FriendMgr:GetNullName()
      headidx = 0
      needpull = 1
      headurl = nil
    end
  end
  local mData = GetGroupMemberData(uin)
  mData = mData or {}
  mData.uin = uin
  mData.name = name
  mData.headurl = headurl
  mData.headidx = headidx
  mData.needpull = needpull
  friendservice.groupmembers[uin] = mData
end

function UpdateGroupMemberList(groupData, uin)
  if groupData then
    local isNeedInsert = true
    for i = 1, #groupData.members do
      if groupData.members[i] == uin then
        isNeedInsert = false
      end
    end
    if isNeedInsert then
      table.insert(groupData.members, uin)
    end
  end
end

function CreateGroupChatRequest(_path, playeruin, time)
  local _server = friendservice.getgroupserver()
  local builder = {
    server = _server,
    path = _path,
    url = _server .. _path,
    authparams = "",
    uin = playeruin,
    timestamp = time,
    addparam = function(self, name, value, url_escape)
      if name == "pushchannel" and value == nil then
        return self
      end
      local value = value == nil and "" or value
      if #self.authparams > 0 then
        self.url = self.url .. "&"
        self.authparams = self.authparams .. "&"
      else
        self.url = self.url .. "?"
      end
      if url_escape then
        self.url = self.url .. name .. "=" .. gFunc_urlEscape(value)
      else
        self.url = self.url .. name .. "=" .. value
      end
      self.authparams = self.authparams .. name .. "=" .. value
      return self
    end,
    finish = function(self)
      self.url = self.url .. "&" .. http_getS1()
      return self.url
    end
  }
  return builder
end

local function CheckAndAddGroupChatTimeMessage(data, groupData)
  local function getLastNonSysMsg(groupData)
    if not friendservice.groupmsg.msg[data.groupid] then
      friendservice.groupmsg.msg[data.groupid] = {}
      
      friendservice.groupmsg.msg[data.groupid].list = {}
      return true, nil
    else
      local list = friendservice.groupmsg.msg[data.groupid].list
      if #list == 0 then
        return true, nil
      else
        for i = #list, 1, -1 do
          if not list[i].isSystemMsg then
            return nil, list[i]
          end
        end
        return true, nil
      end
    end
  end
  
  local needInsertTime, lastMsgData = getLastNonSysMsg(groupData)
  if lastMsgData then
    if data.send_time - lastMsgData.time > 3600 then
      needInsertTime = true
    else
      needInsertTime = false
    end
  end
  if needInsertTime then
    local msg = {}
    msg.isSystemMsg = true
    msg.isTime = true
    msg.time = data.send_time
    msg.uin = 0
    local list = friendservice.groupmsg.msg[data.groupid].list
    while 50 <= #list do
      table.remove(list, 1)
    end
    table.insert(list, msg)
  end
end

function AddNewGroupChatMessage(data)
  local TAG = "AddNewGroupChatMessage-"
  print(TAG .. "step0 \230\183\187\229\138\160\230\150\176\231\154\132\231\190\164\232\129\138\230\182\136\230\129\175", data, gDebugTraceback())
  local groupidx = FindGroupChatIndex(data.groupid)
  if groupidx == 0 then
    return
  end
  local groupData = friendservice.group[groupidx]
  print(TAG .. "step1", groupData)
  if groupData.ignoreList[data.uin] then
    return -1
  end
  data.send_time = Group_ChangeSendTimeToSecond(data.send_time)
  if friendservice.groupmsg.msg[data.groupid] and friendservice.groupmsg.msg[data.groupid].list then
    for i = 1, #friendservice.groupmsg.msg[data.groupid].list do
      print(TAG .. "step2-1", data.send_time / 1000, friendservice.groupmsg.msg[data.groupid].list[i].time)
      local list_data = friendservice.groupmsg.msg[data.groupid].list[i]
      if list_data.is_success == false then
        if list_data.uin == data.uin and list_data.text == data.text and list_data.not_time == data.not_time then
          list_data.not_send = data.not_send
          if data.is_success == true then
            for _, antiFraudMsg in ipairs_reverse(friendservice.groupmsg.msg[data.groupid].list) do
              if antiFraudMsg.isAntiFraud and antiFraudMsg.anti_uin == list_data.uin and antiFraudMsg.anti_time == list_data.time then
                antiFraudMsg.time = data.send_time
                break
              end
            end
            list_data.is_success = true
            list_data.time = data.send_time
            list_data.not_send = nil
          end
          return
        end
      elseif data.send_time == list_data.time and data.uin == list_data.uin and data.text == list_data.text then
        return
      end
    end
  end
  print(TAG .. "step3")
  CheckAndAddGroupChatTimeMessage(data, groupData)
  local msgData = {
    uin = data.uin,
    text = data.text,
    time = data.send_time or os.time(),
    extend_data = data.shareData,
    is_success = data.is_success,
    not_time = data.not_time,
    src_user_version = data.src_user_version,
    bubble = data.bubble,
    interCode = data.interCode
  }
  friendservice.groupmsg.lastMsgTime = data.send_time
  print(TAG .. "step4", msgData)
  if not friendservice.groupmsg.msg[data.groupid] then
    friendservice.groupmsg.msg[data.groupid] = {}
    friendservice.groupmsg.msg[data.groupid].list = {}
  end
  local list = friendservice.groupmsg.msg[data.groupid].list
  while 50 <= #list do
    table.remove(list, 1)
  end
  table.insert(list, msgData)
  CheckAndAddGroupAntiFraudMessage(data, groupData)
  SortChatMessages(list)
  local groupIdx = FindGroupChatIndex(data.groupid)
  if getglobal("FriendChatFrameMain"):IsShown() and CurrentTabIndex == 2 and groupIdx == CurrentGroupIndex then
    friendservice.groupmsg.msg[data.groupid].lastReadTime = data.send_time
  end
end

function SaveNotSendGroupChatMessage(groupid, msg)
  print("GroupChangeChatMessage " .. groupid, msg)
  if not friendservice.groupmsg.msg[groupid] then
    friendservice.groupmsg.msg[groupid] = {}
    friendservice.groupmsg.msg[groupid].list = {}
  end
  local msglist = friendservice.groupmsg.msg[groupid].list
  for i = 1, #msglist do
    local m = msglist[i]
    if msg.is_success == false and m.uin == msg.uin and m.not_time == msg.not_time and m.text == msg.text then
      m.not_send = true
    end
  end
  friendservice.savegroup_msg_manual()
end

function AddNewGroupChatSystemMessage(msgdata)
  if not msgdata or not msgdata.groupid then
    return
  end
  local groupidx = FindGroupChatIndex(msgdata.groupid)
  if groupidx == 0 then
    return
  end
  local groupData = friendservice.group[groupidx]
  if groupData.ignoreAll then
    return
  end
  friendservice.groupmsg.lastMsgTime = msgdata.time
  if not friendservice.groupmsg.msg[msgdata.groupid] then
    friendservice.groupmsg.msg[msgdata.groupid] = {}
    friendservice.groupmsg.msg[msgdata.groupid].list = {}
  end
  local list = friendservice.groupmsg.msg[msgdata.groupid].list
  while 50 <= #list do
    table.remove(list, 1)
  end
  table.insert(list, msgdata)
end

function ReqCreateChatGroup(groupName, fridData, groupInfo)
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  print("ReqCreateChatGroup ", src_uin, cur_time)
  groupName = ns_http.func.url_encode(groupName)
  local t_extendData = {}
  t_extendData.Type = "CreateGroup"
  t_extendData.Lord = src_uin
  t_extendData.GroupName = groupName
  if groupInfo then
    t_extendData.IconID = groupInfo.iconID or 2
    t_extendData.IconType = groupInfo.iconType or 1
  end
  if fridData then
    if not fridData.uin and type(fridData) == "table" then
      t_extendData.MemberList = fridData[1]
      for i = 2, #fridData do
        t_extendData.MemberList = t_extendData.MemberList .. "," .. fridData[i]
      end
      if 1 < #fridData then
        ShowGameTips(GetS(31017), 3)
      end
    else
      t_extendData.MemberList = src_uin .. "," .. fridData.uin
    end
  else
    t_extendData.MemberList = src_uin
  end
  print("ReqCreateChatGroup2", t_extendData)
  local jsonStr = JSON:encode(t_extendData)
  local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
  local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
  print("ReqCreateChatGroup3", encode_jsonStr)
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "create_group"):addparam("members", t_extendData.MemberList):addparam("group_name", groupName):addparam("group_icontype", t_extendData.IconType):addparam("group_iconid", t_extendData.IconID):addparam("join", groupInfo.isAllowMemberInvite or 0):addparam("extend_data", encode_jsonStr):addparam("country", country):addparam("lang", lang):addparam("json", 1):addparam("pushchannel", get_push_chat_push_channel()):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqCreateChatGroup")
  ns_http.func.rpc_string_raw(url, RespCreateChatGroup, t_extendData)
end

function RespCreateChatGroup(retstr, data)
  ShowLoadLoopFrame(false)
  print("RespCreateChatGroup", retstr)
  local retvalue = JSON:decode(retstr)
  if retvalue then
    if retvalue.ret == ErrorCode.OK then
      callGlobalFuncByName("Reporters", "RespCreateChatGroup_success_report", retvalue.group_name)
    else
      local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
      if groupchat_errorcode then
        if retvalue.ret == 12 then
          local t_member = split(data.MemberList, ",")
          local uin = tonumber(t_member[2])
          local fridData = GetFriendDataByUin(uin)
          if fridData then
            ShowGameTips(GetS(groupchat_errorcode, fridData.name))
          end
        else
          ShowGameTips(GetS(groupchat_errorcode))
        end
      end
    end
  else
    return ShowGameTips(GetS(4729), 3)
  end
end

function ReqQueryChatGroup(groupID)
  print("ReqQueryChatGroup ")
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "query_group"):addparam("group_id", groupID):addparam("json", 1):addparam("country", country):addparam("lang", lang):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqQueryChatGroup")
  ns_http.func.rpc_string_raw(url, RespQueryChatGroup)
end

function RespQueryChatGroup(retstr)
  ShowLoadLoopFrame(false)
  print("RespQueryChatGroup")
  local retvalue = JSON:decode(retstr)
  if retvalue then
    if retvalue.ret == ErrorCode.OK then
      local groupid = retvalue.group_id
    else
      local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
      if groupchat_errorcode then
        ShowGameTips(GetS(groupchat_errorcode))
      end
    end
  else
    ShowGameTips(GetS(4729), 3)
  end
end

function ReqInviteToChatGroup(groupid, uin)
  print("ReqInviteToChatGroup")
  local src_uin = AccountManager:getUin()
  local des_uins
  if type(uin) == "table" then
    des_uins = uin[1]
    for i = 2, #uin do
      des_uins = des_uins .. "," .. uin[i]
    end
  else
    des_uins = uin
  end
  local cur_time = os.time()
  local groupData = GetChatModel():GetManageGroupInfo()
  if groupData then
    local t_extendData = {}
    t_extendData.Type = "InviteGroup"
    t_extendData.GroupID = groupData.groupid
    t_extendData.GroupName = groupData.groupname
    t_extendData.Lord = groupData.lord
    t_extendData.isAllowMemberInvite = groupData.isAllowMemberInvite or 0
    t_extendData.uin1 = src_uin
    t_extendData.uin2 = uin
    t_extendData.name1 = AccountManager:getNickName()
    t_extendData.MemberList = ""
    for i = 1, #groupData.members do
      if i == 1 then
        t_extendData.MemberList = groupData.members[i]
      else
        t_extendData.MemberList = t_extendData.MemberList .. "," .. groupData.members[i]
      end
    end
    local jsonStr = JSON:encode(t_extendData)
    local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
    local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
    local country = get_game_country() or "nil"
    local lang = get_game_lang() or "nil"
    local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "join_group"):addparam("group_id", groupid):addparam("op_uin", des_uins):addparam("extend_data", encode_jsonStr):addparam("json", 1):addparam("country", country):addparam("lang", lang):addparam("pushchannel", get_push_chat_push_channel()):finish()
    ShowLoadLoopFrame(true, "file:friendservice -- func:ReqInviteToChatGroup")
    ns_http.func.rpc_string_raw(url, RespInviteToChatGroup, t_extendData)
  end
end

function ReqSendGroupApplyChatGroup(groupid, uin)
  local src_uin = AccountManager:getUin()
  local des_uins = uin
  local cur_time = os.time()
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "send_group_apply"):addparam("group_id", groupid):addparam("des_uin", des_uins):addparam("extend_data", encode_jsonStr):addparam("json", 1):addparam("country", country):addparam("lang", lang):addparam("pushchannel", get_push_chat_push_channel()):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqSendGroupApplyChatGroup")
  ns_http.func.rpc_string_raw(url, RespSendGroupApplyChatGroup)
end

function ReqGroupChatAutoJoin(uin, notuse_cache)
  print("ReqGroupChatAutoJoin")
  if g_HttpMergeData.query_user_groups and g_HttpMergeData.query_user_groups[uin] and g_HttpMergeData.query_user_groups[uin].data and not notuse_cache then
    ResponseGroupChatAutoJoin(g_HttpMergeData.query_user_groups[uin].data, true)
  else
    local src_uin = uin
    local cur_time = os.time()
    local jsonStr = JSON:encode(t_extendData)
    local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
    local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
    local country = get_game_country() or "nil"
    local lang = get_game_lang() or "nil"
    local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "query_user_groups"):addparam("json", 1):addparam("country", country):addparam("lang", lang):finish()
    ShowLoadLoopFrame(true, "file:friendservice -- func:ReqGroupChatAutoJoin")
    ns_http.func.rpc_string_raw(url, ResponseGroupChatAutoJoin, uin)
  end
end

function RespInviteToChatGroup(retstr, data)
  ShowLoadLoopFrame(false)
  print("RespInviteToChatGroup")
  local retvalue = JSON:decode(retstr)
  if retvalue then
    if retvalue.ret == ErrorCode.OK then
      ShowGameTips(GetS(31017))
    else
      local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
      if groupchat_errorcode then
        if retvalue.ret == 12 then
          ShowGameTips(GetS(groupchat_errorcode, data.name2))
        else
          ShowGameTips(GetS(groupchat_errorcode))
        end
      end
    end
  else
    ShowGameTips(GetS(4729), 3)
  end
end

function ReqKickChatGroup(groupID, kick_uins)
  print("ReqKickChatGroup")
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local t_extendData = {}
  t_extendData.Type = "KickGroup"
  t_extendData.GroupID = groupID
  t_extendData.GroupCreator = friendservice.group[CurrentGroupIndex].GroupCreator
  t_extendData.KickUins = kick_uins == nil and src_uin or kick_uins
  t_extendData.group_name = friendservice.group[CurrentGroupIndex].groupname
  local jsonStr = JSON:encode(t_extendData)
  local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
  local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "quit_group"):addparam("group_id", groupID):addparam("op_uin", kick_uins):addparam("extend_data", encode_jsonStr):addparam("json", 1):addparam("country", country):addparam("lang", lang):addparam("pushchannel", get_push_chat_push_channel()):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqKickChatGroup")
  ns_http.func.rpc_string_raw(url, RespKickChatGroup, {
    groupid = groupID,
    kickuins = tonumber(t_extendData.KickUins)
  })
end

function RespKickChatGroup(retstr, data)
  ShowLoadLoopFrame(false)
  print("RespKickChatGroup")
  local retvalue = JSON:decode(retstr)
  if retvalue then
    if retvalue.ret == ErrorCode.OK then
      DeleteGroupMember(data.groupid, data.kickuins)
      if getglobal("FriendChatFrame"):IsShown() then
        FrameChat_UpdateGroupChatList()
        NeedUpdateMyGroupList = true
      end
      if getglobal("GroupFriendFrame"):IsShown() then
        print("RespKickChatGroup2")
        UpdateGroupDetailInfo()
      end
    else
      local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
      if groupchat_errorcode then
        ShowGameTips(GetS(groupchat_errorcode))
      end
    end
  else
    ShowGameTips(GetS(4729), 3)
  end
end

function ReqUpdateInfoChatGroup(groupInfo)
  print("ReqUpdateInfoChatGroup")
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local t_extendData = {}
  t_extendData.Type = "UpdateGroupInfo"
  t_extendData.GroupID = groupInfo.groupid
  t_extendData.GroupName = groupInfo.groupname
  t_extendData.iconType = groupInfo.iconType
  t_extendData.iconID = groupInfo.iconID
  local jsonStr = JSON:encode(t_extendData)
  local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
  local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "update_group"):addparam("group_id", groupInfo.groupid):addparam("group_name", groupInfo.groupname):addparam("group_icontype", groupInfo.iconType):addparam("group_iconid", groupInfo.iconID):addparam("extend_data", encode_jsonStr):addparam("json", 1):addparam("auto_join", 0):addparam("country", country):addparam("lang", lang):addparam("pushchannel", get_push_chat_push_channel()):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqUpdateInfoChatGroup")
  ns_http.func.rpc_string_raw(url, RespUpdateInfoChatGroup, t_extendData)
end

function RespUpdateInfoChatGroup(retstr, data)
  ShowLoadLoopFrame(false)
  print("RespUpdateInfoChatGroup retstr=", retstr)
  local retvalue = JSON:decode(retstr)
  if retvalue then
    if retvalue.ret == ErrorCode.OK then
      GroupChat_OnChangeGroupName(data)
    else
      local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
      if groupchat_errorcode then
        ShowGameTips(GetS(groupchat_errorcode))
      end
    end
  else
    ShowGameTips(GetS(4729), 3)
  end
end

function ReqDismissChatGroup(groupID)
  print("ReqDismissChatGroup")
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local t_extendData = {}
  t_extendData.Type = "DissolveGroup"
  t_extendData.GroupID = groupID
  t_extendData.KickUins = GetGroupDataByGroupId(groupID).lord
  print("ReqDismissChatGroup1", t_extendData)
  local jsonStr = JSON:encode(t_extendData)
  local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
  local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "dissolve_group"):addparam("group_id", groupID):addparam("extend_data", encode_jsonStr):addparam("json", 1):addparam("country", country):addparam("lang", lang):addparam("pushchannel", get_push_chat_push_channel()):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqDismissChatGroup")
  ns_http.func.rpc_string_raw(url, RespDismissChatGroup, {groupid = groupID})
end

function RespDismissChatGroup(retstr, data)
  ShowLoadLoopFrame(false)
  print("RespDismissChatGroup")
  local retvalue = JSON:decode(retstr)
  if retvalue then
    if retvalue.ret == ErrorCode.OK then
      DismissChatGroup(data.groupid)
      UpdateGroupChatFrame()
    else
      local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
      if groupchat_errorcode then
        ShowGameTips(GetS(groupchat_errorcode))
      end
    end
  else
    ShowGameTips(GetS(4729), 3)
  end
end

function ReqChangLordChatGroup(groupID, newLord)
  print("ReqChangLordChatGroup")
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local t_extendData = {}
  t_extendData.Type = "ChangGroupLord"
  t_extendData.GroupID = groupID
  t_extendData.Newlord = newLord
  t_extendData.NewlordName = ""
  local memberData = GetGroupMemberData(newLord)
  if memberData then
    t_extendData.NewlordName = memberData.name
  end
  local jsonStr = JSON:encode(t_extendData)
  local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
  local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "transfer_group"):addparam("group_id", groupID):addparam("op_uin", newLord):addparam("extend_data", encode_jsonStr):addparam("json", 1):addparam("country", country):addparam("lang", lang):addparam("pushchannel", get_push_chat_push_channel()):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqChangLordChatGroup")
  ns_http.func.rpc_string_raw(url, RespChangLordChatGroup, t_extendData)
end

function RespChangLordChatGroup(retstr, data)
  ShowLoadLoopFrame(false)
  print("RespChangLordChatGroup")
  local retvalue = JSON:decode(retstr)
  if retvalue then
    if retvalue.ret == ErrorCode.OK then
      ShowGameTips(GetS(20625))
      getglobal("GroupFriendFrameOperateBox"):Hide()
    else
      local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
      if groupchat_errorcode then
        ShowGameTips(GetS(groupchat_errorcode))
      end
    end
  else
    ShowGameTips(GetS(4729), 3)
  end
end

function ReqGroupChatSetSilent(groupID, forbiddenUin, forbiddenState)
  print("ReqGroupChatSetSilent")
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local t_extendData = {}
  t_extendData.Type = "SetSilent"
  t_extendData.GroupID = tonumber(groupID)
  t_extendData.ForbiddenUin = tonumber(forbiddenUin)
  t_extendData.ForbiddenState = tonumber(forbiddenState)
  local jsonStr = JSON:encode(t_extendData)
  local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
  local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "set_silent"):addparam("group_id", groupID):addparam("op_uin", forbiddenUin):addparam("status", forbiddenState):addparam("extend_data", encode_jsonStr):addparam("json", 1):addparam("country", country):addparam("lang", lang):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqGroupChatSetSilent")
  ns_http.func.rpc_string_raw(url, RespGroupChatSetSilent, t_extendData)
end

function RespGroupChatSetSilent(retstr, data)
  print("RespGroupChatSetSilent")
  local retvalue = JSON:decode(retstr)
  if retvalue then
    if retvalue.ret == ErrorCode.OK then
      GroupChat_OnSetSilent(data)
    else
      local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
      if groupchat_errorcode then
        if retvalue.ret == 14 then
          ShowGameTips(GetS(groupchat_errorcode, 10))
        else
          ShowGameTips(GetS(groupchat_errorcode))
        end
      end
    end
  else
    ShowGameTips(GetS(4729), 3)
  end
  ShowLoadLoopFrame(false)
end

function ReqAddGroupList(notuse_cache)
  if g_HttpMergeData.query_user_groups_apply_list and g_HttpMergeData.query_user_groups_apply_list.data and not notuse_cache then
    LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\232\175\183\230\177\130-\228\189\191\231\148\168\231\188\147\229\173\152\231\154\132", gDebugTraceback())
    ResponseAddGroupList(g_HttpMergeData.query_user_groups_apply_list.data, true)
  else
    LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\232\175\183\230\177\130", gDebugTraceback())
    if IsStandAloneMode("") then
      return
    end
    local src_uin = AccountManager:getUin()
    local cur_time = os.time()
    local jsonStr = JSON:encode(t_extendData)
    local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
    local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
    local country = get_game_country() or "nil"
    local lang = get_game_lang() or "nil"
    local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "query_user_groups_apply_list"):addparam("json", 1):addparam("country", country):addparam("lang", lang):finish()
    ShowLoadLoopFrame(true, "file:friendservice -- func:ReqAddGroupList")
    ns_http.func.rpc_string_raw(url, ResponseAddGroupList)
  end
end

function gResetAddGroupList()
  LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\230\184\133\231\144\134\231\188\147\229\173\152\230\149\176\230\141\174")
  if g_HttpMergeData.query_user_groups_apply_list then
    g_HttpMergeData.query_user_groups_apply_list = {}
  end
end

function ResponseAddGroupList(retstr, usecache)
  threadpool:work(function()
    if not usecache then
      if not g_HttpMergeData.query_user_groups_apply_list then
        g_HttpMergeData.query_user_groups_apply_list = {}
      end
      g_HttpMergeData.query_user_groups_apply_list.data = retstr
      g_HttpMergeData.query_user_groups_apply_list.time = os.time()
    end
    local retvalue = JSON:decode(retstr)
    print("ResponseAddGroupList", retvalue)
    if retvalue and retvalue.ret == ErrorCode.OK and retvalue.data then
      for i = 1, #retvalue.data do
        local oneData = retvalue.data[i]
        AddOrUpdateGroupMemberData(oneData.invitor)
        AddOrUpdateGroupMemberData(oneData.creator)
        table.insert(friendservice.groupApply, CreateGroupChatServersMsg(4, oneData))
        friendservice.askingGroupRedFlag = true
        if not usecache then
          LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\229\143\151\233\130\128-groupId=", oneData.group_id, ",creator=", oneData.creator, ",groupName=", oneData.group_name, ",usecache=", usecache)
          NewRedDotMgr:UpdateRedDotItem(NewRedDotConst.E_DataType.FriendGroupApply, oneData.group_id)
          NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendGroupApply)
        end
      end
      updateFriendBtnRedTag()
      UpdateFriendBubbleInfoForAddMsg()
      CheckFriendBubbleNotify()
    end
  end)
end

function ReqLeaveGroupList(notuse_cache)
  print("ReqLeaveGroupList")
  if IsStandAloneMode("") then
    return
  end
  if g_HttpMergeData.query_user_groups_quit_list and g_HttpMergeData.query_user_groups_quit_list.data and not notuse_cache then
    ResponseLeaveGroupList(g_HttpMergeData.query_user_groups_quit_list.data, true)
  else
    local src_uin = AccountManager:getUin()
    local cur_time = os.time()
    local jsonStr = JSON:encode(t_extendData)
    local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
    local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
    local country = get_game_country() or "nil"
    local lang = get_game_lang() or "nil"
    local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "query_user_groups_quit_list"):addparam("json", 1):addparam("country", country):addparam("lang", lang):finish()
    ShowLoadLoopFrame(true, "file:friendservice -- func:ReqLeaveGroupList")
    ns_http.func.rpc_string_raw(url, ResponseLeaveGroupList)
  end
end

function ResponseLeaveGroupList(retstr, usecache)
  if not usecache then
    if not g_HttpMergeData.query_user_groups_quit_list then
      g_HttpMergeData.query_user_groups_quit_list = {}
    end
    g_HttpMergeData.query_user_groups_quit_list.data = retstr
    g_HttpMergeData.query_user_groups_quit_list.time = os.time()
  end
  local retvalue = JSON:decode(retstr)
  print("ResponseLeaveGroupList", retvalue)
  if retvalue and retvalue.ret == ErrorCode.OK and retvalue.data then
    for i = 1, #retvalue.data do
      AddOrUpdateGroupMemberData(retvalue.data[i].creator)
      if retvalue.data[i].type ~= 1 then
        local data = CreateGroupChatServersMsg(retvalue.data[i].type, retvalue.data[i])
        print("ResponseLeaveGroupList2", retvalue.data[i].type, data)
        if data then
          table.insert(friendservice.groupApply, data)
          friendservice.askingGroupRedFlag = true
        end
      end
    end
    updateFriendBtnRedTag()
  end
end

function ResponseLeaveGroupListNew(retvalue)
  print("ResponseLeaveGroupList", retvalue)
  if retvalue and retvalue.ret == ErrorCode.OK and retvalue.data then
    for i = 1, #retvalue.data do
      AddOrUpdateGroupMemberData(retvalue.data[i].creator)
      if retvalue.data[i].type ~= 1 then
        local data = CreateGroupChatServersMsg(retvalue.data[i].type, retvalue.data[i])
        print("ResponseLeaveGroupList2", retvalue.data[i].type, data)
        if data then
          table.insert(friendservice.groupApply, data)
          friendservice.askingGroupRedFlag = true
        end
      end
    end
    updateFriendBtnRedTag()
  end
end

function ReqGroupChatList()
  if IsStandAloneMode("") then
    return
  end
  local src_uin = AccountManager:getUin()
  LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\232\175\183\230\177\130\231\190\164\232\129\138\229\136\151\232\161\168 req uin=", src_uin, gDebugTraceback())
  local cur_time = os.time()
  local jsonStr = JSON:encode(t_extendData)
  local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
  local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "query_user_groups"):addparam("json", 1):addparam("country", country):addparam("lang", lang):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqGroupChatList")
  ns_http.func.rpc_string_raw(url, ResponseGroupChatList)
end

function SaveGroupChatHeadInfo(data)
  if data then
    local memdata = {}
    memdata.RoleID = data.RoleID or 1
    memdata.SkinID = data.SkinID or 0
    memdata.Path = data.Path or nil
    memdata.AvtSeatInfo = nil
    if data.AvtSeatID and data.AvtSeatID ~= 0 then
      memdata.AvtSeatInfo = AccountManager:avatar_other_seat_info(data.Uin, data.AvtSeatID)
    end
    memdata.HeadFrame = data.HeadFrame or 1
    print("SaveGroupChatHeadInfo", data.Uin, memdata)
    GroupIconClass:SetMemberData(data.Uin, memdata)
    GroupIconClass:SaveMembersData()
  end
end

function SetGroupMembersIcon(uin, frameName)
  print("SetGroupMembersIcon0", uin, frameName)
  if not uin or not frameName then
    return
  end
  if uin == AccountManager:getUin() then
    HeadCtrl:CurrentHeadIcon(frameName .. "Icon")
    HeadFrameCtrl:CurrentHeadFrame(frameName .. "Normal")
    HeadFrameCtrl:CurrentHeadFrame(frameName .. "PushedBG")
  else
    local data = GroupIconClass:GetMembersData(uin)
    print("SetGroupMembersIcon", data)
    if data then
      if data.Path then
        HeadCtrl:SetPlayerHead(frameName .. "Icon", 1, data.Path)
      elseif data.SkinID and data.SkinID > 0 then
        local skinDef = RoleSkinCsv:get(data.SkinID)
        if skinDef ~= nil then
          HeadCtrl:SetPlayerHead(frameName .. "Icon", 2, skinDef.Head)
        end
      elseif data.AvtSeatInfo and type(data.AvtSeatInfo) == "table" then
        HeadCtrl:SetPlayerHead(frameName .. "Icon", 3, data.AvtSeatInfo)
      else
        HeadCtrl:SetPlayerHead(frameName .. "Icon", 2, data.RoleID)
      end
      HeadFrameCtrl:SetPlayerheadFrame(frameName, data.HeadFrame)
    else
      HeadCtrl:SetPlayerHead(frameName .. "Icon", 2, 1)
      GroupIconClass:AddUpGroupMembersIconList(uin, SetGroupMembersIcon, frameName)
      GroupIconClass:InsertUpList(uin)
    end
  end
  return
end

function GroupRadioHeadInfo(groupid)
  if not groupid then
    return
  end
  local groupData = GetGroupDataByGroupId(groupid)
  print("GroupRadioHeadInfo1", groupData)
  local opuin = ""
  local myuin = AccountManager:getUin()
  if groupData.members and type(groupData.members) == "table" then
    local mem = groupData.members
    local index = 1
    for i = 1, #mem do
      if myuin ~= mem[i] and not GetChatModel():ChackRadioedHeadUin(tonumber(mem[i])) then
        opuin = opuin .. "," .. mem[i]
        GetChatModel():IntoRadioedHeadUin(tonumber(mem[i]))
      end
    end
    if opuin and opuin ~= "" then
      opuin = string.sub(opuin, 2)
    end
  end
  print("GroupRadioHeadInfo2", opuin)
  local data = {}
  local head_path_ = getkv("head_pic_cache")
  local headIdx = GetHeadIconIndex()
  data.RoleID = AccountManager:getRoleModel()
  data.SkinID = AccountManager:getRoleSkinModel()
  local profile = WWW_get_self_profile()
  if profile and profile.uin == AccountManager:getUin() and profile.header and profile.header.url then
    profile.head_checked = profile.header.checked or 0
    if profile.header.checked ~= 2 then
      data.Path = profile.header.url
    end
  end
  data.AvtSeatID = AccountManager:avatar_seat_current() or 0
  data.HeadFrame = getkv("head_frame_id_cache") or 1
  data.Type = "HeadIcon"
  data.Uin = myuin
  print("GroupRadioHeadInfo3", data)
  if opuin and data then
    ReqSendGroupCustomMsg(groupid, opuin, data)
  end
end

function ReqSendGroupCustomMsg(groupid, uin, data)
  local src_uin = AccountManager:getUin()
  local des_uins = uin
  local cur_time = os.time()
  local jsonStr = JSON:encode(data)
  local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
  local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("act", "notify_group_member_custom"):addparam("group_id", groupid):addparam("op_uin", uin):addparam("extend_data", encode_jsonStr):addparam("json", 1):addparam("country", country):addparam("lang", lang):addparam("pushchannel", get_push_chat_push_channel()):finish()
  ns_http.func.rpc_string_raw(url)
end

function ResetHeadIconInformGroupChat()
end

function AddGroupItemToGroupList(groupItem)
  if groupItem == nil then
    return
  end
  for k, v in pairs(friendservice.group) do
    if v.groupid == groupItem.groupid then
      return
    end
  end
  table.insert(friendservice.group, groupItem)
end

function ResponseGroupChatList(retstr)
  threadpool:work(function()
    print("ResponseGroupChatList", retstr)
    local retvalue = JSON:decode(retstr)
    LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\232\175\183\230\177\130\231\190\164\232\129\138\229\136\151\232\161\168 resp", retvalue)
    if retvalue then
      if retvalue.ret == ErrorCode.OK then
        friendservice.group = {}
        if retvalue.setting.join then
          friendservice.allowInvitedToGroup = retvalue.setting.join
        else
          friendservice.allowInvitedToGroup = 0
        end
        print("ResponseGroupChatList>1", retvalue.report)
        if retvalue.report then
          if retvalue.report and retvalue.report.report_end_time and retvalue.report.report_end_time > AccountManager:getSvrTime() then
            friendservice.groupchat_isForbbiden = true
            friendservice.groupchat_forbbidenTime = retvalue.report.report_end_time
          else
            friendservice.groupchat_isForbbiden = false
            friendservice.groupchat_forbbidenTime = 0
          end
        end
        if retvalue.setting then
          friendservice.isOpenAutoEnterGroup = retvalue.setting.auto_join or 0
        end
        local groupList = retvalue.data
        for i = 1, #groupList do
          local groupid = groupList[i].group_id
          if groupid then
            local groupData = CreateGroupData(groupid, groupList[i].group_name, groupList[i].creator, groupList[i])
            if groupList[i].join then
              groupData.isAllowMemberInvite = groupList[i].join
            end
            if groupList[i].top == 1 then
              groupData.top = 1
            end
            LogRedDot("\229\165\189\229\143\139-\231\190\164\231\187\132-\229\183\178\230\156\137-groupId=", groupid, ",groupData=", groupData, friendservice.groupmsg)
            AddGroupItemToGroupList(groupData)
            local memberList = groupList[i].members
            local lord, invitor
            if memberList then
              for j = 1, #memberList do
                local uin = memberList[j].uin
                if uin ~= nil then
                  if memberList[j].identity == 1 then
                    lord = uin
                  end
                  table.insert(groupData.members, uin)
                  AddOrUpdateGroupMemberData(uin)
                end
                if uin == AccountManager:getUin() then
                  if memberList[j].bans then
                    for k = 1, #memberList[j].bans do
                      groupData.ignoreList[memberList[j].bans[k]] = true
                    end
                  end
                  if memberList[j].ban_group and memberList[j].ban_group == 1 then
                    groupData.ignoreAll = true
                  end
                  if memberList[j].inviter and memberList[j].inviter ~= uin then
                    invitor = memberList[j].inviter
                  end
                  if memberList[j].goto_top and memberList[j].goto_top == 1 then
                    groupData.top = true
                  end
                end
              end
            end
            groupData.lord = lord
            local forbidden_list = groupList[i].slients or {}
            for i = 1, #forbidden_list do
              local uin = forbidden_list[i]
              groupData.forbiddenList[uin] = true
            end
            resortGroupMembers(groupid)
            if friendservice.groupmsg and friendservice.groupmsg.msg and friendservice.groupmsg.msg[groupid] == nil and invitor then
              local fridData = GetFriendDataByUin(invitor)
              if fridData then
                if fridData.needpull then
                  threadpool:work(function()
                    local code, ret = BuddyManager:query_friend_info(invitor)
                    if code == ErrorCode.OK then
                      OnFriendInfo(ret)
                      OnGroupMemberInfo(ret)
                      local memberData = GetGroupMemberData(invitor)
                      AddNewGroupChatSystemMessage(CreateGroupChatSystemMsg(2, groupid, AccountManager:getNickName(), memberData.name, 0))
                    end
                  end)
                else
                  AddNewGroupChatSystemMessage(CreateGroupChatSystemMsg(2, groupid, AccountManager:getNickName(), fridData.name, 0))
                end
              end
            end
          end
        end
        friendservice.savegroup_member()
        friendservice:refreshOfflineRedDot(friendservice.msgTag.Group)
        updateFriendBtnRedTag()
      else
        local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
        if groupchat_errorcode then
          ShowGameTips(GetS(groupchat_errorcode))
        end
      end
    elseif LoginService:IsLoginStatus() then
      ShowGameTips(GetS(4729), 3)
    end
    ShowLoadLoopFrame(false)
  end)
end

function OnGroupMemberInfo(data)
  if data then
    local name = data.baseinfo.RoleInfo.NickName
    local uin = data.baseinfo.Uin
    local skinid = data.baseinfo.RoleInfo.SkinID
    local modelid = data.baseinfo.RoleInfo.Model
    local headidx
    if skinid and 0 < skinid then
      local skinDef = RoleSkinCsv:get(skinid)
      if skinDef ~= nil then
        headidx = skinDef.Head
      end
    elseif modelid and 0 < modelid then
      headidx = modelid
    else
      headidx = 1
    end
    local memberData = friendservice.groupmembers[uin]
    memberData = memberData or {}
    memberData.uin = uin
    memberData.name = name
    memberData.headidx = headidx
    memberData.needpull = nil
    friendservice.groupmembers[uin] = memberData
    if getglobal("FriendChatFrame"):IsShown() and CurrentTabIndex == 2 then
      FrameChat_UpdateGroupChatList()
      UpdateGroupMemberInfoInGroupChatFrame(friendservice.groupmembers[uin])
    end
    if getglobal("GroupFriendFrameMemberList"):IsShown() then
      UpdateGroupDetailInfo()
    end
    friendservice.savegroup_member()
  end
end

function GetGroupUinListStr()
  local desUinList = ""
  if friendservice.group[CurrentGroupIndex].uinListStr then
    desUinList = friendservice.group[CurrentGroupIndex].uinListStr
  else
    local t = friendservice.group[CurrentGroupIndex].members
    local num = #t
    for i = 1, num do
      desUinList = desUinList .. t[i]
      if i ~= num then
        desUinList = desUinList .. ","
      end
    end
  end
  return desUinList
end

local ReqSendGroupChatTime = 0

function ReqSendGroupChatMessage(groupid, text, shareData, extendType)
  print("hh ReqSendGroupChatMessage", groupid, text)
  if ReqSendGroupChatTime ~= 0 and AccountManager:getSvrTime() - ReqSendGroupChatTime < 1 then
    ShowGameTips(GetS(1129), 3)
    return
  end
  ReqSendGroupChatTime = AccountManager:getSvrTime()
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local jsdecodeText = JSON:decode(text)
  local interCode
  if jsdecodeText and type(jsdecodeText) == "table" then
    interCode = jsdecodeText.extend_data
    text = jsdecodeText.content
  end
  local t_extendData = {}
  t_extendData.Type = extendType or "SendMsg"
  t_extendData.uin = src_uin
  t_extendData.text = text
  t_extendData.groupid = groupid
  t_extendData.shareData = shareData
  t_extendData.bubble = GetInst("ChatBubbleMgr"):GetCurrentUsingBubble()
  t_extendData.interCode = interCode
  if shareData then
    local rent_data = RentPermitCtrl:GetGroupInviteExtendData(groupid, text, extendType)
    if rent_data ~= nil then
      t_extendData = rent_data
    end
  end
  local jsonStr = JSON:encode(t_extendData)
  local base64_encode_jsonStr = ns_http.func.base64_encode(jsonStr)
  local encode_jsonStr = ns_http.func.url_encode(base64_encode_jsonStr)
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local msgType = 1
  if shareData then
    if extendType == "ShareMsg" then
      msgType = 2
    else
      msgType = 3
    end
  end
  local desUinList = GetGroupUinListStr()
  if desUinList ~= "" and not friendservice.group[CurrentGroupIndex].uinListStr then
    friendservice.group[CurrentGroupIndex].uinListStr = desUinList
  end
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "send_msg"):addparam("group_id", groupid):addparam("extend_data", encode_jsonStr):addparam("json", 1):addparam("country", country):addparam("lang", lang):addparam("msgtype", msgType):addparam("des_uin", desUinList):addparam("pushchannel", get_push_chat_push_channel()):finish()
  t_extendData.not_time = cur_time
  t_extendData.send_time = cur_time
  t_extendData.is_success = false
  SetGroupMessageUnReadedState(t_extendData.groupid, true)
  local amcode = AddNewGroupChatMessage(t_extendData)
  if amcode ~= -1 then
    FrameChat_UpdateGroupChatList()
    UpdateGroupChatFrame()
    UpdateGroupChatMessages(t_extendData.groupid, true)
  end
  ns_http.func.rpc_string_raw(url, RespSendGroupChatMessage, t_extendData)
end

function RespSendGroupChatMessage(retstr, data)
  print("RespSendChatMessage")
  local retvalue = JSON:decode(retstr)
  local data = data or {}
  if retvalue and retvalue.ret == ErrorCode.OK then
    if data and data.shareData then
      ShowGameTips(GetS(1524), 3)
      if GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx") then
        GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx"):ShareSuccess()
      end
      if GetInst("MiniUIManager"):GetCtrl("ExitGameMenu") then
        GetInst("MiniUIManager"):GetCtrl("ExitGameMenu"):ShareSuccess()
      end
    end
    data.send_time = retvalue.send_time
    SetGroupMessageUnReadedState(data.groupid, true)
    data.is_success = true
    local amcode = AddNewGroupChatMessage(data)
    if amcode ~= -1 then
      FrameChat_UpdateGroupChatList()
      UpdateGroupChatFrame()
      UpdateGroupChatMessages(data.groupid, true)
    end
  elseif data and data.shareData then
    ShowGameTips(GetS(1525), 3)
  elseif retvalue and retvalue.ret then
    local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
    if groupchat_errorcode then
      if groupchat_errorcode == 100218 then
        ShowGameTipsWithoutFilter(GetS(groupchat_errorcode))
      else
        ShowGameTips(GetS(groupchat_errorcode))
      end
    end
  else
    ShowGameTips(GetS(4736), 3)
  end
end

local respLastTenGroupChatMessageTimes = 0

function ReqLastTenGroupChatMessage()
  respLastTenGroupChatMessageTimes = 0
  print("ReqSendGroupChatMessage")
  if #friendservice.group == 0 then
    return
  end
  for i = 1, #friendservice.group do
    local src_uin = AccountManager:getUin()
    local cur_time = os.time()
    local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "send_cache_msg"):addparam("group_id", friendservice.group[i].groupid):addparam("json", 1):finish()
    ShowLoadLoopFrame(true, "file:friendservice -- func:ReqLastTenGroupChatMessage")
    ns_http.func.rpc_string_raw(url, ResponseLastTenGroupChatMessage)
  end
end

function ResponseLastTenGroupChatMessage(retstr)
  print("ResponseLastTenGroupChatMessage")
  ShowLoadLoopFrame(false)
  respLastTenGroupChatMessageTimes = respLastTenGroupChatMessageTimes + 1
  local retvalue = JSON:decode(retstr)
  if not retvalue then
    return ShowGameTips(GetS(4729), 3)
  end
  if retvalue.ret == ErrorCode.OK and retvalue.data then
    for i = 1, #retvalue.data do
      local url_decode_jsonStr = ns_http.func.url_decode(retvalue.data[i])
      local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
      local t_extend = JSON:decode(base64_decode_jsonStr)
      AddNewGroupChatMessage(t_extend)
    end
    getglobal("MiniLobbyFrameBottomBuddyRedTag"):Show()
    GetInst("blackboardMgr"):write_cover(GameEnum.eBlackboardKey.eAnyRedPoint, true)
  elseif retvalue.ret then
    local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
    if groupchat_errorcode then
      ShowGameTips(GetS(groupchat_errorcode))
    end
  else
    ShowGameTips(GetS(4736), 3)
  end
  if respLastTenGroupChatMessageTimes == #friendservice.group and getglobal("FriendChatFrame"):IsShown() and CurrentTabIndex == 2 and CurrentGroupIndex == 1 then
    local groupid = friendservice.group[1].groupid
    UpdateGroupChatMessages(groupid, true)
  end
end

function ReqAllowGroupMemberInvite(groupid, allow)
  print("ReqAllowGroupMemberInvite")
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local data = {}
  data.groupid = groupid
  data.allow = allow
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "update_group"):addparam("group_id", groupid):addparam("join", allow):addparam("json", 1):addparam("country", country):addparam("lang", lang):addparam("pushchannel", get_push_chat_push_channel()):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqAllowGroupMemberInvite")
  ns_http.func.rpc_string_raw(url, RespAllowGroupMemberInvite, data)
end

function RespAllowGroupMemberInvite(retstr, data)
  print("RespAllowGroupMemberInvite")
  ShowLoadLoopFrame(false)
  local retvalue = JSON:decode(retstr)
  if not retvalue then
    return ShowGameTips(GetS(4729), 3)
  end
  if retvalue.ret == ErrorCode.OK then
    if data and data.allow then
      local groupdata = GetGroupDataByGroupId(data.groupid)
      if groupdata then
        groupdata.isAllowMemberInvite = data.allow
        local state
        if groupdata.isAllowMemberInvite == 0 then
          state = 1
        else
          state = 0
        end
        SetSwitchBtnState("GroupFriendFrame_AuthorityAuthoritySwitch", state)
      end
    end
  else
    local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
    if groupchat_errorcode then
      ShowGameTips(GetS(groupchat_errorcode))
    end
  end
end

function ReqOpenAutoEnterToGroup(isOpen)
  print("ReqOpenAutoEnterToGroup", isOpen)
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "update_user_groups"):addparam("json", 1):addparam("auto_join", isOpen):addparam("country", country):addparam("lang", lang):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqOpenAutoEnterToGroup")
  ns_http.func.rpc_string_raw(url, RespOpenAutoEnterToGroup, isOpen)
end

function RespOpenAutoEnterToGroup(retstr, data)
  print("RespOpenAutoEnterToGroup")
  ShowLoadLoopFrame(false)
  local retvalue = JSON:decode(retstr)
  print("RespOpenAutoEnterToGroup", retvalue, data)
  if not retvalue then
    return ShowGameTips(GetS(4729), 3)
  end
  if retvalue.ret == ErrorCode.OK and data then
    friendservice.isOpenAutoEnterGroup = data
  end
end

function ReqAllowInvitedToGroup(allow)
  print("ReqAllowInvitedToGroup")
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "update_user_groups"):addparam("join", allow):addparam("json", 1):addparam("country", country):addparam("lang", lang):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqAllowInvitedToGroup")
  ns_http.func.rpc_string_raw(url, RespAllowInvitedToGroup, allow)
end

function RespAllowInvitedToGroup(retstr, allow)
  print("RespAllowInvitedToGroup")
  ShowLoadLoopFrame(false)
  local retvalue = JSON:decode(retstr)
  if not retvalue then
    return ShowGameTips(GetS(4729), 3)
  end
  if retvalue.ret == ErrorCode.OK then
    if allow then
      friendservice.allowInvitedToGroup = allow
      local state
      if allow == 0 then
        state = 1
      else
        state = 0
      end
    end
  else
    local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
    if groupchat_errorcode then
      ShowGameTips(GetS(groupchat_errorcode))
    end
  end
end

function ReqIgnoreSomeGroupMember(uin, ignore)
  print("ReqIgnoreSomeGroupMember")
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local groupid = friendservice.group[CurrentGroupIndex].groupid
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "set_ban"):addparam("group_id", groupid):addparam("op_uin", uin):addparam("ban", ignore):addparam("json", 1):addparam("country", country):addparam("lang", lang):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqIgnoreSomeGroupMember")
  local data = {}
  data.ignore = ignore
  data.uin = uin
  ns_http.func.rpc_string_raw(url, RespIgnoreSomeGroupMember, data)
end

function RespIgnoreSomeGroupMember(retstr, data)
  print("RespIgnoreSomeGroupMember")
  ShowLoadLoopFrame(false)
  local retvalue = JSON:decode(retstr)
  if not retvalue then
    return ShowGameTips(GetS(4729), 3)
  end
  if retvalue.ret == ErrorCode.OK then
    if data.ignore == 0 then
      friendservice.group[CurrentGroupIndex].ignoreList[data.uin] = nil
    else
      friendservice.group[CurrentGroupIndex].ignoreList[data.uin] = true
    end
    if getglobal("GroupFriendFrameOperateBox"):IsShown() then
      updateGroupChatOperateBox(CurGroupMemberIndex)
    end
  else
    local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
    if groupchat_errorcode then
      ShowGameTips(GetS(groupchat_errorcode))
    end
  end
end

function ReqIgnoreGroup(groupid, ignore)
  print("ReqIgnoreGroup")
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local groupid = friendservice.group[CurrentGroupIndex].groupid
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "set_slient_group"):addparam("group_id", groupid):addparam("status", ignore):addparam("json", 1):addparam("country", country):addparam("lang", lang):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqIgnoreGroup")
  local data = {}
  data.ignore = ignore
  data.groupid = groupid
  ns_http.func.rpc_string_raw(url, RespIgnoreGroup, data)
end

function RespIgnoreGroup(retstr, data)
  print("RespIgnoreGroup")
  ShowLoadLoopFrame(false)
  local retvalue = JSON:decode(retstr)
  if not retvalue then
    return ShowGameTips(GetS(4729), 3)
  end
  if retvalue.ret == ErrorCode.OK then
    if data.ignore == 0 then
      ShowGameTips(GetS(9314))
      friendservice.group[CurrentGroupIndex].ignoreAll = nil
    else
      ShowGameTips(GetS(9313))
      friendservice.group[CurrentGroupIndex].ignoreAll = true
    end
    UpdateGroupChatFrame()
  else
    local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
    if groupchat_errorcode then
      ShowGameTips(GetS(groupchat_errorcode))
    end
  end
end

function ReqGotoTopGroup(groupid, isTop)
  print("ReqGotoTopGroup")
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local groupid = friendservice.group[CurrentGroupIndex].groupid
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("log", "null"):addparam("act", "set_group_top"):addparam("group_id", groupid):addparam("status", isTop):addparam("json", 1):addparam("country", country):addparam("lang", lang):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqGotoTopGroup")
  local data = {}
  data.isTop = isTop
  data.groupid = groupid
  ns_http.func.rpc_string_raw(url, RespGotoTopGroup, data)
end

function RespGotoTopGroup(retstr, data)
  print("RespGotoTopGroup1", retstr)
  ShowLoadLoopFrame(false)
  local retvalue = JSON:decode(retstr)
  if not retvalue then
    return ShowGameTips(GetS(4729), 3)
  end
  print("RespGotoTopGroup2", retvalue)
  if retvalue.ret == ErrorCode.OK then
    if data.isTop == 0 then
      ShowGameTips(GetS(31034))
    else
      ShowGameTips(GetS(31027))
    end
    for i = 1, #friendservice.group do
      if friendservice.group[i].groupid == data.groupid then
        friendservice.group[i].top = data.isTop
        break
      end
    end
    UpdateGroupChatFrame()
  else
    local groupchat_errorcode = ErrorCode_GroupChat[retvalue.ret]
    if groupchat_errorcode then
      ShowGameTips(GetS(groupchat_errorcode))
    end
  end
end

function ReqRejectAllAddGroup()
  print("ReqRejectAllAddGroup")
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("act", "reject_group_apply_all"):addparam("group_id", groupid):addparam("json", 1):addparam("country", country):addparam("lang", lang):finish()
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqRejectAllAddGroup")
  ns_http.func.rpc_string_raw(url, RespRejectAllAddGroup)
end

function RespRejectAllAddGroup(retstr)
  ShowLoadLoopFrame(false)
  print("RespRejectAllAddGroup")
  local ret = JSON:decode(retstr)
  if ret then
    friendservice.groupApply = {}
    NeedUpdateAddingFriends = true
    NeedUpdateMyFriendList = true
    NeedUpdateMyGroupList = true
    UpdateFriendBubbleInfoForAddMsg()
    updateFriendBtnRedTag()
    standReportEvent("3101", "FRIENDAPPLY_GROUP", "Clear", "active")
  else
  end
end

function ReqGroupChatReport(info)
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local country = get_game_country() or "nil"
  local lang = get_game_lang() or "nil"
  local url = CreateGroupChatRequest("/miniw/group", src_uin, cur_time):addparam("uin", src_uin):addparam("ver", GetClientInfo():GetClientVersionStr()):addparam("apiid", GetClientInfo():getApiId()):addparam("act", "report_group_user"):addparam("group_id", info.group_id):addparam("op_uin", info.op_uin):addparam("json", 1):addparam("country", country):addparam("lang", lang):addparam("pushchannel", get_push_chat_push_channel()):finish()
  ns_http.func.rpc_string_raw(url)
  GetChatModel():SetNowInformInfo()
end

function ReqMyQQFriendList(ret_params)
  if not iOSShouQConfig(1, true) then
    return
  end
  local apiId = GetClientInfo():getApiId()
  if friendservice.myQQfriendsCfg.nextIndex == -1 then
    print("friendservice.myQQfriendsCfg.ret_code.reqend")
    return friendservice.myQQfriendsCfg.ret_code.reqend
  end
  
  local function callback(ret)
    local tResult = JSON:decode(ret or "")
    print("ReqMyQQFriendList callback: ", ret)
    print("ReqMyQQFriendList callback: ", tResult)
    if tResult and tResult.ecode == 0 and tResult.rsp_param then
      OrganizeQQFriendParam(tResult.rsp_param, ret_params)
    else
      print("ReqMyQQFriendList callback failed !")
    end
  end
  
  local https_header = "Content-Type: text/plain;charset:utf-8"
  local curTime = AccountManager:getSvrTime()
  local openstring
  if isAndroidShouQ() then
    openstring = SdkManager:getTpLoginAccountParams()
  else
    openstring = MINIW__GetShouQParams()
  end
  if not openstring or openstring == "" then
    print("friendservice.myQQfriendsCfg.ret_code.openstringfailed")
    return friendservice.myQQfriendsCfg.ret_code.openstringfailed
  end
  local openid = string.sub(openstring, string.len("openid=") + 1, string.find(openstring, "&token=") - 1)
  local token = string.sub(openstring, string.find(openstring, "&token=") + string.len("&token="), string.len(openstring))
  local shouQAppid = "101891640"
  if apiId == 45 then
    shouQAppid = "1105786081"
  end
  local msgbody = {
    interfaceId = "queryPlayFriends",
    reqParam = {
      req = {
        openid = openid,
        loginTime = curTime,
        index = friendservice.myQQfriendsCfg.nextIndex,
        getNum = friendservice.myQQfriendsCfg.getMaxNum
      }
    },
    rand = math.random(0, 10000),
    appid = shouQAppid,
    openid = openid,
    accessToken = token
  }
  local postData = JSON:encode(msgbody)
  local sign
  if apiId == 56 then
    sign = InvocationBuilder():setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("GetSha512String"):setSignature("(Ljava/lang/String;)Ljava/lang/String;"):addString("f189c95b1f31d472bb0065ec0909017e" .. postData):build():invokeStatic():getString()
  end
  if apiId == 45 then
    sign = MINIW__GetSHA512String("b2b850658de2ee4eff1bf3439f5b394d" .. postData)
  end
  local url = ClientUrl:GetUrlString("HttpsQQOpenProxy", "appid=") .. shouQAppid .. "&signType=1&sign=" .. sign
  print("ReqMyQQFriendList msgbody:", msgbody)
  print("ReqMyQQFriendList postData:", postData)
  print("ReqMyQQFriendList openstring:", openstring)
  print("ReqMyQQFriendList url:", url)
  ns_http.func.rpc_string_raw_https(url, callback, nil, true, postData, https_header)
end

function OrganizeQQFriendParam(rspParam, ret_params)
  if rspParam and rspParam.rsp and rspParam.rsp.playFriendList and rspParam.rsp.nextIndex then
    local QQFriendList = rspParam.rsp.playFriendList
    local tmpUinList = {}
    for i = 1, #QQFriendList do
      if QQFriendList[i].uid and tonumber(QQFriendList[i].uid) then
        local uin = tonumber(QQFriendList[i].uid)
        friendservice.myQQfriends[uin] = {}
        friendservice.myQQfriends[uin].QQNickName = QQFriendList[i].nickName or ""
        friendservice.myQQfriends[uin].needpull = 1
        if not is_include(uin, friendservice.myQQfriendUins) then
          table.insert(friendservice.myQQfriendUins, uin)
        end
        table.insert(tmpUinList, uin)
      end
      friendservice.myQQfriendsCfg.nextIndex = rspParam.rsp.nextIndex or 0
      friendservice.myQQfriendsCfg.totalPlayFriendNum = rspParam.rsp.totalPlayFriendNum or 0
    end
    ReqRelationQQFriend(tmpUinList, function(jsonResult)
      if jsonResult then
        local tResult = JSON:decode(jsonResult)
        print("tResult:", jsonResult)
        if tResult and tResult.result == ErrorCode.OK and tResult.uin_list then
          local uinlist = JSON:decode(tResult.uin_list)
          if uinlist then
            threadpool:work(function()
              local code, data = BuddyManager:query_friend_list()
              if code == ErrorCode.OK then
                for i = 1, #uinlist do
                  local uin = uinlist[i]
                  local curcode, ret = BuddyManager:query_friend_info(uin)
                  if curcode == ErrorCode.OK then
                    OnFriendInfo(ret)
                  end
                end
                if ret_params and ret_params.callback then
                  ret_params.callback(1)
                end
              end
            end)
          end
        end
      end
    end)
    if ret_params and ret_params.callback and 0 < #QQFriendList then
      ret_params.callback(2)
    end
  end
end

function ReqRelationQQFriend(uins, callback)
  if not uins then
    return
  end
  local req_uins = {}
  local myuin = AccountManager:getUin()
  for i = 1, #uins do
    local tmpUin = uins[i]
    if not IsMyFriend(tmpUin) and tmpUin ~= myuin then
      table.insert(req_uins, tmpUin)
    end
  end
  if 0 < #req_uins then
    local uinlist = JSON:encode(req_uins) or ""
    local cur_time = os.time()
    local s2_, s2t_, pure_s2t_ = get_login_sign()
    local token = gFunc_getmd5("" .. cur_time .. s2_ .. myuin)
    local url = CreateFriendRequest("/server/friend"):addparam("apiid", GetClientInfo():getApiId()):addparam("cmd", "batch_friendlist"):addparam("country", get_game_country()):addparam("des_uin_list", uinlist):addparam("lang", get_game_lang()):addparam("s2t", pure_s2t_):addparam("src_uin", myuin):addparam("time", cur_time):addparam("token", token):addparam("uin", myuin):addparam("ver", GetClientInfo():GetClientVersionStr()):finish()
    ns_http.func.rpc_string_raw(url, callback)
  end
end

function ReqShouQvip(ret_params)
  if not friendservice.myQQfriendsCfg.QQvip.isNeedPull then
    return friendservice.myQQfriendsCfg.QQvip.isVip
  end
  
  local function callback(ret)
    local tResult = JSON:decode(ret or "")
    print("ReqShouQvip callback: ", ret)
    print("ReqShouQvip callback: ", tResult)
    if tResult and tResult.ecode == 0 and tResult.rsp_param and tResult.rsp_param.rsp then
      friendservice.myQQfriendsCfg.QQvip.isNeedPull = nil
      if tResult.rsp_param.rsp.isClub == 1 then
        friendservice.myQQfriendsCfg.QQvip.isVip = 1
      end
      if tResult.rsp_param.rsp.isSuperClub == 1 then
        friendservice.myQQfriendsCfg.QQvip.isVip = LuaInterface:bor(friendservice.myQQfriendsCfg.QQvip.isVip, 2)
      end
      if ret_params and ret_params.callback then
        ret_params.callback(friendservice.myQQfriendsCfg.QQvip.isVip)
      end
    else
      print("ReqShouQvip callback failed !")
    end
  end
  
  local https_header = "Content-Type: text/plain;charset:utf-8"
  local openstring
  if isAndroidShouQ() then
    openstring = SdkManager:getTpLoginAccountParams()
  else
    openstring = MINIW__GetShouQParams()
  end
  if not openstring or openstring == "" then
    print("friendservice.myQQfriendsCfg.ret_code.openstringfailed")
    return friendservice.myQQfriendsCfg.ret_code.openstringfailed
  end
  local openid = string.sub(openstring, string.len("openid=") + 1, string.find(openstring, "&token=") - 1)
  local token = string.sub(openstring, string.find(openstring, "&token=") + string.len("&token="), string.len(openstring))
  local shouQAppid = "101891640"
  if isIOSShouQ() then
    shouQAppid = "1105786081"
  end
  local msgbody = {
    interfaceId = "queryUserVipLevel",
    reqParam = {
      req = {isSuperClub = 1}
    },
    rand = math.random(0, 10000),
    appid = shouQAppid,
    openid = openid,
    accessToken = token
  }
  local postData = JSON:encode(msgbody)
  local sign
  if isAndroidShouQ() then
    sign = InvocationBuilder():setClassName("org/appplay/platformsdk/MobileSDK"):setMethodName("GetSha512String"):setSignature("(Ljava/lang/String;)Ljava/lang/String;"):addString("f189c95b1f31d472bb0065ec0909017e" .. postData):build():invokeStatic():getString()
  end
  if isIOSShouQ() then
    sign = MINIW__GetSHA512String("b2b850658de2ee4eff1bf3439f5b394d" .. postData)
  end
  local url = ClientUrl:GetUrlString("HttpsQQOpenProxy", "") .. "appid=" .. shouQAppid .. "&signType=1&sign=" .. sign
  ns_http.func.rpc_string_raw_https(url, callback, nil, true, postData, https_header)
  return 0
end

function ReqAddQQFriend(des_uin, reqcallback)
  print("ReqAddQQFriend: ", des_uin)
  local url
  local src_uin = AccountManager:getUin()
  local cur_time = os.time()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
  if friendStatisticID ~= nil and friendStatisticSrc ~= nil then
    statisticsGameEvent(friendStatisticID, "%s", friendStatisticSrc)
    local statisticfromID
    if friendStatisticSrc == "QRScanedAddFriend" then
      statisticfromID = "0"
    elseif friendStatisticSrc == "MiniIDAddFriend" then
      statisticfromID = "1"
    elseif friendStatisticSrc == FriendMgr.DlgType_RecentPlaymate then
      statisticfromID = "2"
    elseif friendStatisticSrc == "NearbyFriend" then
      statisticfromID = "3"
    elseif friendStatisticSrc == "MiniWorksAddFriend" then
      statisticfromID = "4"
    else
      statisticfromID = "5"
    end
    url = CreateFriendRequest("/server/friend"):addparam("apiid", GetClientInfo():getApiId()):addparam("cmd", "apply_qq_friend"):addparam("des_uin", des_uin):addparam("from", statisticfromID):addparam("pushchannel", get_push_chat_push_channel()):addparam("s2t", pure_s2t_):addparam("src_uin", src_uin):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):finish()
    friendStatisticID = nil
    friendStatisticSrc = nil
  else
    statisticsGameEvent(6000, "%s", "PlayCenterAddFriend")
    url = CreateFriendRequest("/server/friend"):addparam("apiid", GetClientInfo():getApiId()):addparam("cmd", "apply_qq_friend"):addparam("des_uin", des_uin):addparam("from", "5"):addparam("pushchannel", get_push_chat_push_channel()):addparam("s2t", pure_s2t_):addparam("src_uin", src_uin):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):finish()
    if friendStatisticID ~= nil then
      friendStatisticID = nil
    end
    if friendStatisticSrc ~= nil then
      friendStatisticSrc = nil
    end
  end
  ShowLoadLoopFrame(true, "file:friendservice -- func:ReqAddQQFriend")
  
  local function callback(retstr)
    ShowLoadLoopFrame(false)
    local ret = JSON:decode(retstr)
    print("apply_qq_friend ", ret)
    if ret then
      if ret.result == 0 or ret.result == friendservice.ret_code.has_apply then
        if RemoveMyFriend(des_uin) then
          NeedUpdateMyFriendList = true
        end
        ShowGameTips(GetS(4728), 3)
      elseif ret.result == friendservice.ret_code.is_friend then
        ShowGameTips(GetS(4740), 3)
      elseif ret.result == friendservice.ret_code.friend_limit then
        ShowGameTips(GetS(4741), 3)
      elseif ret.result == friendservice.ret_code.beapply_limit then
        ShowGameTips(GetS(5229), 3)
      elseif ret.result == friendservice.ret_code.toapply_limit then
        ShowGameTips(GetS(1171), 3)
      else
        ShowGameTips(GetS(4729) .. "(" .. tostring(ret.result) .. ")", 3)
      end
    else
      ShowGameTips(GetS(4729), 3)
    end
  end
  
  if reqcallback then
    reqcallback()
  end
  ns_http.func.rpc_string_raw(url, callback)
end

function GetQQFriendDataByUin(uin)
  local curUin = tonumber(uin)
  if not curUin then
    return
  end
  if IsMyFriend(curUin) then
    local playInfo = GetFriendDataByUin(curUin)
    if playInfo then
      if playInfo.needpull == 1 or playInfo.name == FriendMgr:GetNullName() then
        threadpool:work(function()
          for i = 1, #friendservice.myfriends do
            local fridData = friendservice.myfriends[i]
            if fridData.uin == curUin then
              if fridData.needpull then
                for i = 1, 3 do
                  local code, ret = BuddyManager:query_friend_info(fridData.uin)
                  if code == ErrorCode.OK then
                    OnFriendInfo(ret)
                  end
                end
                fridData = friendservice.myfriends[i]
                if fridData and fridData.name == FriendMgr:GetNullName() then
                  if RemoveMyFriend(fridData.uin) then
                    NeedUpdateMyFriendList = true
                  end
                  if HomeLandChatCall then
                    HomeLandChatCall("DoRefresh", "on_qq_friend_info")
                  end
                end
                return
              end
              return
            end
          end
        end)
      end
      return ParseQQFriendData(playInfo)
    elseif friendservice.myQQfriends[curUin] then
      return friendservice.myQQfriends[curUin]
    end
  end
  return nil
end

function ParseQQFriendData(data)
  if data and data.uin then
    local uin = tonumber(data.uin)
    if friendservice.myQQfriends[uin] then
      for k, v in pairs(data) do
        friendservice.myQQfriends[uin][k] = v
      end
      friendservice.myQQfriends[uin].needpull = nil
      return friendservice.myQQfriends[uin]
    end
  end
  return nil
end

function GetCurQQFriendNum()
  local friendUinList = GetQQFriendList()
  return friendUinList and #friendUinList or 0
end

function GetQQFriendList()
  local tmpList = {}
  for i = 1, #friendservice.myQQfriendUins do
    local uin = friendservice.myQQfriendUins[i]
    if IsMyFriend(uin) then
      local friendData = GetQQFriendDataByUin(uin)
      if friendData and friendData.name ~= FriendMgr:GetNullName() then
        if friendData.relation then
          if friendData.relation.is_qq then
            table.insert(tmpList, uin)
          end
        else
          table.insert(tmpList, uin)
        end
      end
    end
  end
  return tmpList
end

function GetQQFriendMaxNum()
  return friendservice.myQQfriendsCfg.totalPlayFriendNum
end

function GetQQFriendDataByIndex(index)
  local uin = GetQQFriendList()[index] or 0
  return GetQQFriendDataByUin(uin) or {}
end

function OnReconnectMsg(data)
  print("OnReconnectMsg: data", data)
  friendservice.myfriendsPulled = false
  friendservice.friendBubbleFirstTimeReqUnReadMsg = false
  FriendServiceRefreshOnLogin()
  NeedUpdateMyFriendList = true
  NeedUpdateFollowingPlayers = true
  NeedUpdateAddingFriends = true
  NeedUpdateQQAuthOrize = true
  NeedUpdateMyGroupList = true
end

function HasFriendNote(uin)
  if IsMyFriend(uin) and friendservice.friendNote and friendservice.friendNote[uin] then
    return true
  else
    return false
  end
end

function GetFriendNote(uin)
  if friendservice.friendNote then
    return friendservice.friendNote[uin] or nil
  else
    return nil
  end
end

function GetNewFriendNote(uin, org_name, isFGUI)
  local des_name = org_name or ""
  if uin and HasFriendNote(uin) then
    des_name = GetFriendNote(uin)
    if isFGUI then
      des_name = string.gsub(des_name, "<", "&lt;")
    end
  end
  return des_name
end

function OnRemoveGroup(groupId)
  friendservice:clearOfflineMsgList(friendservice.msgTag.Group, tonumber(groupId))
  friendservice:saveOfflineMsgList(friendservice.msgTag.Group)
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.FriendGroupAccept, groupId)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendGroupAccept)
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.FriendGroupChat, groupId)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.FriendGroupChat, nil, {opId = groupId, isCancel = true})
end
