local CreateRoomInviteFriendMgr = Class("CreateRoomInviteFriendMgr")
local instance
local WaitInviteInfoResult = false
local InviteType = "single"
local Invite_Type = {
  None = 0,
  Friend = 1,
  Group = 2,
  Recently = 3
}
local InviteMsgQueue = {
  list = {},
  uins = {},
  groupids = {},
  inviteTargetIdQueue = "",
  inviteTabTypeQueue = ""
}
local SingleRoomInviteInfo = {
  type = 0,
  targetUin = 0,
  standby5 = "",
  isOffline = false,
  gruopData = nil
}

function CreateRoomInviteFriendMgr:GetInst()
  if not _G.CreateRoomInviteFriendMgr or not instance then
    instance = ClassList.CreateRoomInviteFriendMgr.instance()
    _G.CreateRoomInviteFriendMgr = instance
  end
  return _G.CreateRoomInviteFriendMgr
end

function CreateRoomInviteFriendMgr:loadSwitchConfig()
  if ns_version and ns_version.invite_friends then
    if ns_version.invite_friends.open == 2 then
      return true
    elseif check_apiid_ver_conditions(ns_version.invite_friends) and ns_version.invite_friends.open == 1 then
      return true
    end
  end
  return false
end

function CreateRoomInviteFriendMgr:clearAllCacheInfo()
  InviteMsgQueue = {
    list = {},
    uins = {},
    groupids = {},
    inviteTargetIdQueue = "",
    inviteTabTypeQueue = ""
  }
  print("CreateRoomInviteFriendMgr:clearAllCacheInfo \230\184\133\231\144\134..")
end

function CreateRoomInviteFriendMgr:saveOfflineInviteInfo(inviteType, uin)
  local singleInfo = deep_copy_table(SingleRoomInviteInfo)
  singleInfo.type = inviteType
  singleInfo.targetUin = uin
  singleInfo.isOffline = true
  if uin then
    if not self:checkDataExist(uin) then
      table.insert(InviteMsgQueue.list, singleInfo)
    end
    if not self:checkUinExist(uin) then
      table.insert(InviteMsgQueue.uins, uin)
    end
    if InviteMsgQueue.inviteTargetIdQueue ~= "" then
      InviteMsgQueue.inviteTargetIdQueue = InviteMsgQueue.inviteTargetIdQueue .. ","
    end
    InviteMsgQueue.inviteTargetIdQueue = InviteMsgQueue.inviteTargetIdQueue .. uin
    if InviteMsgQueue.inviteTabTypeQueue ~= "" then
      InviteMsgQueue.inviteTabTypeQueue = InviteMsgQueue.inviteTabTypeQueue .. ","
    end
    InviteMsgQueue.inviteTabTypeQueue = InviteMsgQueue.inviteTabTypeQueue .. inviteType
  end
end

function CreateRoomInviteFriendMgr:saveInviteFriendInfo(inviteType, uin, standby5)
  local singleInfo = deep_copy_table(SingleRoomInviteInfo)
  singleInfo.type = inviteType
  singleInfo.targetUin = uin
  singleInfo.standby5 = standby5
  if uin then
    if not self:checkDataExist(uin) then
      table.insert(InviteMsgQueue.list, singleInfo)
    end
    if not self:checkUinExist(uin) then
      table.insert(InviteMsgQueue.uins, uin)
    end
    if InviteMsgQueue.inviteTargetIdQueue ~= "" then
      InviteMsgQueue.inviteTargetIdQueue = InviteMsgQueue.inviteTargetIdQueue .. ","
    end
    InviteMsgQueue.inviteTargetIdQueue = InviteMsgQueue.inviteTargetIdQueue .. uin
    if InviteMsgQueue.inviteTabTypeQueue ~= "" then
      InviteMsgQueue.inviteTabTypeQueue = InviteMsgQueue.inviteTabTypeQueue .. ","
    end
    InviteMsgQueue.inviteTabTypeQueue = InviteMsgQueue.inviteTabTypeQueue .. inviteType
  end
end

function CreateRoomInviteFriendMgr:checkDataExist(uin)
  for k, v in pairs(InviteMsgQueue.list) do
    if v.targetUin == uin then
      return true
    end
  end
  return false
end

function CreateRoomInviteFriendMgr:checkUinExist(uin)
  for k, v in pairs(InviteMsgQueue.uins) do
    if v == uin then
      return true
    end
  end
  return false
end

function CreateRoomInviteFriendMgr:deleteInviteFriendInfo(uin)
  for k, v in pairs(InviteMsgQueue.list) do
    if v.targetUin == uin then
      table.remove(InviteMsgQueue.list, k)
      break
    end
  end
  for k, v in pairs(InviteMsgQueue.uins) do
    if v == uin then
      table.remove(InviteMsgQueue.uins, k)
      break
    end
  end
end

function CreateRoomInviteFriendMgr:saveInviteGroupInfo(inviteType, groupData)
  if groupData then
    local singleInfo = deep_copy_table(SingleRoomInviteInfo)
    singleInfo.type = inviteType
    singleInfo.gruopData = groupData
    table.insert(InviteMsgQueue.list, singleInfo)
    table.insert(InviteMsgQueue.groupids, groupData.groupid)
    if InviteMsgQueue.inviteTargetIdQueue ~= "" then
      InviteMsgQueue.inviteTargetIdQueue = InviteMsgQueue.inviteTargetIdQueue .. ","
    end
    InviteMsgQueue.inviteTargetIdQueue = InviteMsgQueue.inviteTargetIdQueue .. (groupData.groupid or "")
    if InviteMsgQueue.inviteTabTypeQueue ~= "" then
      InviteMsgQueue.inviteTabTypeQueue = InviteMsgQueue.inviteTabTypeQueue .. ","
    end
    InviteMsgQueue.inviteTabTypeQueue = InviteMsgQueue.inviteTabTypeQueue .. inviteType
  end
end

function CreateRoomInviteFriendMgr:sendOfflinInvite(uin)
  if not uin or uin == 0 then
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    local name = AccountManager:getNickName()
    local roomName = RoomInteractiveData.curRoomName
    inviteOfflinePlayerMobpush(uin, "", GetS(190004, name, roomName))
  end
end

function CreateRoomInviteFriendMgr:isUinInvited(uin)
  for k, v in pairs(InviteMsgQueue.uins) do
    if v == uin then
      return true
    end
  end
  return false
end

function CreateRoomInviteFriendMgr:isGroupIdInvited(groupId)
  for k, v in pairs(InviteMsgQueue.groupids) do
    if v == groupId then
      return true
    end
  end
  return false
end

function CreateRoomInviteFriendMgr:dealSendInviteFriend()
  MiniLog("CreateRoomInviteFriendMgr:dealSendInviteFriend")
  threadpool:work(function()
    local i = 0
    local hasSendInvite = false
    while i < 8 do
      if RoomManager.getIsHostReady then
        local isHostReady = RoomManager:getIsHostReady()
        MiniLog("testInviteFriend isHostReady=", i, isHostReady, os.clock())
        if isHostReady then
          self:excuteSendInviteFriend()
          hasSendInvite = true
          break
        end
      end
      threadpool:wait(1)
      i = i + 1
    end
    if not hasSendInvite then
      self:excuteSendInviteFriend()
      MiniLog("CreateRoomInviteFriendMgr:dealSendInviteFriend isHostReady = false,send")
    end
  end)
end

function CreateRoomInviteFriendMgr:excuteSendInviteFriend()
  MiniLog("CreateRoomInviteFriendMgr:excuteSendInviteFriend")
  local list = InviteMsgQueue.list
  if not list or #list == 0 then
    return
  end
  local groupInviteList = {}
  local standby5 = "1"
  for k, inviteData in pairs(list) do
    if inviteData.isOffline then
      self:sendOfflinInvite(inviteData.targetUin)
    elseif inviteData.type == Invite_Type.Friend then
      self:reqInviteFriendJoinRoom(inviteData.targetUin)
    elseif inviteData.type == Invite_Type.Group then
      table.insert(groupInviteList, inviteData.gruopData)
    elseif inviteData.type == Invite_Type.Recently then
      self:reqInviteFriendJoinRoom(inviteData.targetUin)
    end
  end
  local standby3 = self:getStandby3Data()
  print("dealSendInviteFriend standby3 = ", standby3)
  standReportEvent("1304", "ROOM_INVITE_POPUP", "Invite_execute", "active", {
    standby3 = standby3,
    standby4 = InviteMsgQueue.inviteTabTypeQueue,
    standby5 = standby5
  })
  if 0 < #groupInviteList then
    threadpool:work(function()
      for k, v in pairs(groupInviteList) do
        threadpool:wait(0.8)
        self:reqInviteGroup(v)
        if k == #groupInviteList then
          CreateRoomInviteFriendMgr:clearAllCacheInfo()
        end
      end
    end)
  else
    CreateRoomInviteFriendMgr:clearAllCacheInfo()
  end
end

function CreateRoomInviteFriendMgr:getStandby3Data()
  local reportData = ""
  for k, singleData in pairs(InviteMsgQueue.list) do
    if singleData.gruopData then
      if reportData ~= "" then
        reportData = reportData .. ","
      end
      local groupId = singleData.gruopData.groupid or ""
      reportData = reportData .. groupId
    elseif singleData.targetUin then
      if reportData ~= "" then
        reportData = reportData .. ","
      end
      reportData = reportData .. singleData.targetUin
    end
  end
  return reportData
end

function CreateRoomInviteFriendMgr:reqInviteFriendJoinRoom(frientUin)
  if not ClientCurGame:isInGame() then
    return
  end
  if not ClientCurGame.getHostUin then
    return
  end
  local url
  local src_uin = AccountManager:getUin()
  local fridData = GetFriendDataByUin(frientUin)
  print("kekeke ReqInviteFriendJoinRoom", fridData)
  local showType = friendservice.MSG_SHOW_TYPE and friendservice.MSG_SHOW_TYPE.except_self or 1
  if fridData and fridData.clt_ver and fridData.clt_ver <= 5888 then
    local text = GetS(1197, AccountManager:getNickName(), ClientCurGame:getHostUin())
    url = CreateFriendRequest("/server/friend"):addparam("apiid", GetClientInfo():getApiId()):addparam("cmd", "send_chat_msg"):addparam("country", get_game_country()):addparam("des_uin", frientUin):addparam("lang", get_game_lang()):addparam("msg", text, true):addparam("show_type", showType):addparam("src_uin", AccountManager:getUin()):addparam("ver", GetClientInfo():clientVersionStr()):addparam("pushchannel", get_push_chat_push_channel()):finish()
  else
    local text = GetS(1251)
    local t_extendData = {}
    t_extendData.InviterName = AccountManager:getNickName()
    t_extendData.RoomName = RoomInteractiveData.curRoomName or ""
    t_extendData.RoomUin = ClientCurGame:getHostUin()
    t_extendData.PlayerNum = ClientCurGame:getNumPlayerBriefInfo() + 1
    t_extendData.PlayerMaxNum = ClientCurGame:getMaxPlayerNum()
    t_extendData.RoomVer = GetClientInfo():clientVersion()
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
    url = CreateFriendRequest("/server/friend"):addparam("apiid", GetClientInfo():getApiId()):addparam("cmd", "send_chat_msg"):addparam("country", get_game_country()):addparam("des_uin", frientUin):addparam("extend_data", encode_jsonStr):addparam("lang", get_game_lang()):addparam("msg", text, true):addparam("show_type", showType):addparam("src_uin", AccountManager:getUin()):addparam("ver", GetClientInfo():clientVersionStr()):addparam("msgtype", 3):addparam("pushchannel", get_push_chat_push_channel()):finish()
  end
  local data = {
    des_uin = frientUin,
    _callback = self.respInviteFriendJoinRoom_UIHandle
  }
  ShowLoadLoopFrame(true, "file:interactive -- func:ReqInviteFriendJoinRoom")
  print("CreateRoomInviteFriendMgr:reqInviteFriendJoinRoom url=", url)
  print("CreateRoomInviteFriendMgr:reqInviteFriendJoinRoom data=", data)
  ns_http.func.rpc_string_raw(url, RespInviteFriendJoinRoomCb, data)
  WaitInviteInfoResult = true
  for i = 1, 10 do
    if WaitInviteInfoResult then
      print("kekeke WaitInviteInfoResult", i)
      threadpool:wait(0.1)
    end
  end
  WaitInviteInfoResult = false
end

function RespInviteFriendJoinRoomCb(retstr, data)
  print("CreateRoomInviteFriendMgr:respInviteFriendJoinRoom retstr,data=", retstr, data)
  WaitInviteInfoResult = false
  ShowLoadLoopFrame(false)
  local ret = JSON:decode(retstr)
  print("CreateRoomInviteFriendMgr:respInviteFriendJoinRoom ret = ", ret)
  if ret and ret.result == 0 then
    if data and data._callback then
      data._callback(data._userdata, data.des_uin)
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

function CreateRoomInviteFriendMgr:respInviteFriendJoinRoom_UIHandle(data, des_uin)
end

function CreateRoomInviteFriendMgr:reqInviteGroup(groupData)
  print("send invite time = ", os.clock())
  local groupId = groupData.groupid
  local shareData = {}
  shareData.InviterName = AccountManager:getNickName()
  shareData.RoomName = RoomInteractiveData.curRoomName or ""
  shareData.RoomUin = ClientCurGame:getHostUin()
  shareData.PlayerNum = ClientCurGame:getNumPlayerBriefInfo() + 1
  shareData.PlayerMaxNum = ClientCurGame:getMaxPlayerNum()
  shareData.RoomVer = GetClientInfo():clientVersion()
  shareData.Password = RoomInteractiveData.curRoomPW
  shareData.Type = "InviteJoinRoom"
  shareData.GuestInCollaborationMode = IsArchiveMapCollaborationMode()
  shareData.WorldID = WorldMgr:getWorldId()
  ReqSendGroupChatMessage(groupId, "", shareData)
  print("CreateRoomInviteFriendMgr:reqInviteGroup groupData=", groupData)
end

function CreateRoomInviteFriendMgr:isHasInvitedFriend()
  local inviteFriends = InviteMsgQueue.list
  if 0 < #inviteFriends then
    return true
  end
  return false
end

CreateRoomInviteFriendMgr:GetInst()
