WorldAuthorityMgr = {
  allAuthorityData = {},
  isRentalServer = true,
  isRentalPlayer = false,
  roomId = -1,
  Init = function(self)
    self.isRentalServer = GetGameInfo():GetRoomHostType() == 2 and true or false
    self.roomId = ns_SRR.room_id or -1
    self:GetRentRoomPlayerList()
  end,
  IsRentalServer = function(self)
    return self.isRentalServer
  end,
  IsRentalPlayer = function(self)
    return self.isRentalPlayer
  end,
  GetAuthorityFlagByUin = function(self, uin)
    if uin == nil then
      return
    end
    local authorityData = self:GetAuthorityByUin(uin)
    if authorityData == nil then
      return -1
    end
    local flag = 0
    for k, v in pairs(authorityData) do
      if v == true then
        flag = setbit(flag, tobit(k))
      end
    end
    return flag
  end,
  GetAuthorityFlagByType = function(self, type)
    if type == nil then
      return
    end
    local authorityData = WorldAuthorityConfig.AuthorityDescribe[type]
    if authorityData == nil then
      return 0
    end
    local flag = 0
    for k, v in pairs(authorityData) do
      if v == true then
        flag = setbit(flag, tobit(k))
      end
    end
    return flag
  end,
  GetAuthorityByUin = function(self, uin)
    if uin == nil then
      return
    end
    local authority = self.allAuthorityData[uin]
    if authority == nil then
      return
    end
    local desc = WorldAuthorityConfig.AuthorityDescribe[authority]
    if ClientCurGame and ClientCurGame.getGameLeaderUin and ClientCurGame and ClientCurGame:getGameLeaderUin() == uin then
      local tmp = desc
      desc = {}
      for k, v in pairs(tmp) do
        desc[k] = v or WorldAuthorityConfig.GameLeaderAuthorityDescribe[k]
      end
    end
    return desc
  end,
  GetAuthorityToPlayerBySelf = function(self, uin, myUin, type)
    if uin == nil then
      return
    end
    if myUin == nil then
      myUin = AccountManager:getUin()
    end
    local otherAuthority = self.allAuthorityData[uin]
    local myAuthority = self.allAuthorityData[myUin]
    if myAuthority == nil or otherAuthority == nil then
      return
    end
    local canOperate = false
    if otherAuthority < myAuthority then
      canOperate = true
    end
    if canOperate then
      local desc = WorldAuthorityMgr:GetSingleAuthority(myUin, type)
      return desc
    end
    return nil
  end,
  GetSingleAuthority = function(self, uin, type)
    if uin == nil or type == nil then
      return
    end
    local desc = self:GetAuthorityByUin(uin)
    if desc == nil then
      return
    end
    local singleType = desc[type]
    return singleType
  end,
  SetAuthorityByUin = function(self, uin, data, sync)
    if uin == nil then
      return
    end
    self.allAuthorityData[uin] = data
    print("SetAuthorityByUin", uin, data, sync)
    if sync and sync == true then
      local flag = self:GetAuthorityFlagByUin(uin)
      PermitsCallModuleScript("sendCSOneAuthorityToClient", uin, self.allAuthorityData[uin], flag)
    end
  end,
  SyncAuthorityByUin = function(self, uin)
    if uin == nil or uin == 0 then
      return
    end
    self.allAuthorityData[uin] = self.allAuthorityData[uin] or WorldAuthorityConfig.PlayerType.Normal
    local flag = self:GetAuthorityFlagByUin(uin)
    if flag and 0 <= flag then
      PermitsCallModuleScript("sendCSOneAuthorityToClient", uin, self.allAuthorityData[uin], flag)
    end
    if flag <= 0 and self.allAuthorityData[uin] == WorldAuthorityConfig.PlayerType.Normal then
      self.allAuthorityData[uin] = nil
    end
  end,
  ClearAllAuthorityData = function(self)
    local authority = {}
    local t_data = {}
    for k, v in pairs(self.allAuthorityData) do
      v = WorldAuthorityConfig.PlayerType.Normal
      local data = {}
      data.uin = k
      data.type = v
      data.flag = self:GetAuthorityFlagByUin(k)
      table.insert(authority, data)
    end
    if #authority <= 0 then
      return nil
    end
    t_data.authority = authority
    local jsonData = JSON:encode(t_data) or ""
    PermitsCallModuleScript("sendCSBatchOperate", jsonData)
    print("ClearAllAuthorityData\239\188\154", jsonData)
  end,
  ClearAuthorityDataByUin = function(self, uin)
    if uin == nil or type(uin) ~= "number" then
      return
    end
    if self.allAuthorityData[uin] then
      self.allAuthorityData[uin] = WorldAuthorityConfig.PlayerType.Normal
      local uin = uin
      local type = self.allAuthorityData[uin]
      local flag = self:GetAuthorityFlagByUin(uin)
      PermitsCallModuleScript("sendCSOneAuthorityToClient", uin, type, flag)
      print("ClearAuthorityDataByUin\239\188\154", flag)
    end
  end,
  ClearAuthorityDataByType = function(self, ctype)
    if ctype == nil or type(ctype) ~= "string" then
      return
    end
    local authorityType
    if ctype == "m1" then
      authorityType = WorldAuthorityConfig.PlayerType.SuperManagement
    elseif ctype == "m2" then
      authorityType = WorldAuthorityConfig.PlayerType.Management
    end
    if self.allAuthorityData == nil then
      return
    end
    local authority = {}
    local t_data = {}
    for k, v in pairs(self.allAuthorityData) do
      if v == authorityType then
        self.allAuthorityData[k] = WorldAuthorityConfig.PlayerType.Normal
        local data = {}
        data.uin = k
        data.type = self.allAuthorityData[k]
        data.flag = self:GetAuthorityFlagByUin(k)
        table.insert(authority, data)
      end
    end
    if #authority <= 0 then
      return nil
    end
    t_data.authority = authority
    local jsonData = JSON:encode(t_data) or ""
    PermitsCallModuleScript("sendCSBatchOperate", jsonData)
    print("ClearAuthorityDataByType\239\188\154", jsonData)
  end,
  GetRentRoomPlayerList = function(self)
    if self:IsRentalServer() == false then
      return
    end
    local roomId = self.roomId
    if roomId == -1 then
      return
    end
    
    local function callback(ret)
      self:RespRentRoomPlayerList(ret)
    end
    
    CloudServerNetMgr:GetAllPlayerList(roomId, callback)
  end,
  RespRentRoomPlayerList = function(self, ret)
    if ret.ret == 0 then
      local data = ret.data
      if data == nil then
        return
      end
      if data.master ~= nil then
        for k, v in pairs(data.master) do
          if v == "m1" then
            WorldAuthorityMgr:SetAuthorityByUin(k, WorldAuthorityConfig.PlayerType.SuperManagement)
          elseif v == "m2" then
            WorldAuthorityMgr:SetAuthorityByUin(k, WorldAuthorityConfig.PlayerType.Management)
          end
        end
      end
      local jsonData = WorldAuthorityMgr:GetAuthorityJson() or ""
      print("RespRentRoomPlayerList:", jsonData)
      PermitsCallModuleScript("onCSAuthorityReset", jsonData)
    end
  end,
  GetAuthorityJson = function(self)
    local authority = {}
    local t_data = {}
    if ns_SRR.uin ~= nil then
      local data = {}
      data.uin = ns_SRR.uin
      data.type = WorldAuthorityConfig.PlayerType.Owner
      data.flag = self:GetAuthorityFlagByType(WorldAuthorityConfig.PlayerType.Owner)
      table.insert(authority, data)
    end
    if self.allAuthorityData ~= nil then
      if ClientCurGame and ClientCurGame.getGameLeaderUin then
        local leaderUin = ClientCurGame:getGameLeaderUin()
        if leaderUin and 0 < leaderUin then
          self.allAuthorityData[leaderUin] = self.allAuthorityData[leaderUin] or WorldAuthorityConfig.PlayerType.Normal
        end
      end
      for k, v in pairs(self.allAuthorityData) do
        local data = {}
        data.uin = k
        data.type = v
        data.flag = self:GetAuthorityFlagByUin(k)
        table.insert(authority, data)
      end
    end
    t_data.authority = authority
    local jsonData = JSON:encode(t_data) or nil
    print("GetAuthorityJson\239\188\154", jsonData)
    return jsonData
  end
}
RentPermitsMgr = {
  callBacks = {},
  GetPermitCanShow = function(self, uin, pos)
    if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
      if PermitsCallModuleScript("isHost", uin) then
        return true
      else
        if pos == 14 then
          return true
        end
        return false
      end
    else
      local permits = PermitsCallModuleScript("getCSAuthority", uin)
      if permits == nil then
        return false
      end
      if PermitsCallModuleScript("getBits", permits.Flag, pos) == 1 then
        return true
      else
        if pos == 14 then
          return true
        end
        return false
      end
    end
  end,
  GetPermitValue = function(self, uin, pos)
    local op_uin = uin or 0
    if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() then
      return PermitsCallModuleScript("getPlayerPermits", op_uin, pos)
    else
      return PermitsCallModuleScript("getCSPlayerPermits", op_uin, pos)
    end
  end,
  SetPermitValue = function(self, uin, pos, value, callback, onlyCheckFlag)
    if pos == nil or value == nil then
      return
    end
    local op_uin = uin or 0
    if ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      if pos == 14 then
        local playerPermit = PermitsCallModuleScript("getCSPlayerPermit", uin)
        if playerPermit ~= nil then
          if playerPermit == 0 then
            PermitsCallModuleScript("setCSPlayerPermit", uin, 12862)
          end
          PermitsCallModuleScript("setCSPlayerPermits", uin, pos, value)
          UpdateRoomChatBubbleTitle()
        end
        return
      end
      local myAuthority = PermitsCallModuleScript("getCSAuthority", AccountManager:getUin())
      if op_uin == 0 then
        if onlyCheckFlag then
          if PermitsCallModuleScript("getBits", myAuthority.Flag, pos) == 0 then
            return
          end
        elseif CS_AUTHORITY_MANAGER < myAuthority.Type or PermitsCallModuleScript("getBits", myAuthority.Flag, pos) == 0 then
          return
        end
      else
        local authority = PermitsCallModuleScript("getCSAuthority", op_uin)
        if PermitsCallModuleScript("getBits", myAuthority.Flag, pos) == 0 then
          return
        end
        if op_uin == AccountManager:getUin() and myAuthority.Type > CS_AUTHORITY_SUPER_MANAGER or op_uin ~= AccountManager:getUin() and myAuthority.Type >= authority.Type or myAuthority.Type == CS_AUTHORITY_SUPER_MANAGER and authority.Type == CS_AUTHORITY_MANAGER then
          return
        end
      end
      self:SaveCallBack(uin, pos, value, callback)
      PermitsCallModuleScript("sendCSHostPermitMsg", op_uin, pos, value)
    else
      self:SaveCallBack(uin, pos, value, callback)
      PermitsCallModuleScript("setPlayerGamePermits", op_uin, 2, pos, value)
      if pos ~= 14 then
        PermitsCallModuleScript("sendPermitMsg", op_uin)
      end
      ExecuteCallback(op_uin, PermitsCallModuleScript("getPlayerPermits", op_uin))
      OnChangePermits(op_uin)
    end
  end,
  GetPermitType = function(self, uin)
    if uin == nil then
      return
    end
    local permits = PermitsCallModuleScript("getCSAuthority", uin)
    if permits == nil then
      return
    end
    return permits.Type
  end,
  SaveCallBack = function(self, uin, pos, value, callback)
    local data = {
      uin = uin or 0,
      pos = pos or 0,
      value = value or false,
      callback = callback or nil,
      time = os.time()
    }
    table.insert(self.callBacks, data)
  end,
  GetCallBack = function(self, uin, flag)
    print(uin, ":", flag)
    local data
    for k, v in pairs(self.callBacks) do
      local value = PermitsCallModuleScript("getBits", flag, v.pos)
      value = value == 1 and true or false
      if v.uin == uin and value == v.value then
        data = v
        table.remove(self.callBacks, k)
        if os.time() - v.time > 10 then
          return nil
        else
          return data
        end
      end
    end
    return nil
  end
}

function ReceiveSetPermitValue(uin, flag)
  ExecuteCallback(uin, flag)
  RentPermitCtrl:RoomOtherPermitShow(true)
  RentPermitCtrl:RoomSubPermitShow()
  local csAuthority = getglobal("RoomUIFrameFuncOptionCSAuthority")
  if csAuthority:IsShown() then
    local thisuin = csAuthority:GetClientUserData(0)
    print("ReceiveSetPermitValue", thisuin, uin)
    if 0 < uin and uin == thisuin and ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
      CLoudServerOptionUpdata(uin)
      UpdateCSAuthority(uin)
    end
  end
  RoomUIFrameSetLayout()
end

function ExecuteCallback(uin, flag)
  local data = RentPermitsMgr:GetCallBack(uin, flag)
  if data ~= nil and flag then
    data.callback(uin, data.pos, data.value)
  end
end

function ReceiveCSPermitDangerChange()
  ShortCutFrame_UpdateAllGrids()
end

function UpdateRentMasterPlayerList(data)
  if data == nil then
    return
  end
  local typeUin = type(data.op_uin)
  local typeM = type(data.m)
  if typeUin == "string" and data.m == 0 then
    if data.op_uin == "all" then
      WorldAuthorityMgr:ClearAllAuthorityData()
    elseif data.op_uin == "m1" or data.op_uin == "m2" then
      WorldAuthorityMgr:ClearAuthorityDataByType(data.op_uin)
    end
  elseif typeUin == "number" then
    if typeM == "string" and data.m == "m1" then
      WorldAuthorityMgr:SetAuthorityByUin(data.op_uin, WorldAuthorityConfig.PlayerType.SuperManagement, true)
    elseif typeM == "string" and data.m == "m2" then
      WorldAuthorityMgr:SetAuthorityByUin(data.op_uin, WorldAuthorityConfig.PlayerType.Management, true)
    elseif typeM == "number" and data.m == 0 then
      WorldAuthorityMgr:ClearAuthorityDataByUin(data.op_uin)
    end
  end
end

function GetRentServerAuthorityFlagByUin(uin)
  if uin == nil then
    return 0
  end
  WorldAuthorityMgr:GetAuthorityFlagByUin(uin)
end

function RentKickPlayer(uin, case, kickertype, force, srcUin)
  if uin == nil then
    return
  end
  if srcUin then
    local myAuthority = PermitsCallModuleScript("getCSAuthority", srcUin)
    if myAuthority.Type > CS_AUTHORITY_MANAGER or myAuthority.Type < CS_AUTHORITY_ROOM_OWNER then
      return
    end
  end
  kickertype = kickertype == nil and CS_AUTHORITY_ROOM_OWNER or kickertype
  threadpool:work(function()
    print("lua_master kick player:", uin, ":", case)
    if force then
      kickertype = 99
    end
    AccountManager:sendToRentClientKickInfo(case, uin, kickertype)
    threadpool:wait(0.5)
    print("lua_master kick player: start kick")
    AccountManager:requestRoomKickPlayer(uin)
    decrease_kicking_player_number(uin)
  end)
end

function RentGameLeaderSwitched(oldLeaderUin, newLeaderUin)
  if PlatformUtility:isPureServer() then
    WorldAuthorityMgr:SyncAuthorityByUin(oldLeaderUin)
    WorldAuthorityMgr:SyncAuthorityByUin(newLeaderUin)
  end
end

function RentChangePlayerTeam(op_uin, team_id)
  if ClientCurGame then
    ClientCurGame:changePlayerTeam(op_uin, team_id)
    local player = ClientCurGame:getPlayerByUin(op_uin)
    if player then
      player:GotoTeamPos(team_id)
    end
    local gameRule = WorldMgr:getGameMakerManager()
    if gameRule then
      gameRule:PlayerSelectTeam(op_uin, team_id)
    end
  end
end

function NoticePlayerStatusTime(status, time)
  if ClientCurGame and ClientCurGame:isInGame() then
    if 3 == status or 4 == status then
      local str = GetS(9846)
      if 4 == status then
        str = GetS(9847)
      end
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common_comp",
        "miniui/miniworld/common"
      })
      GetInst("MiniUIManager"):OpenUI("MessageBox", "miniui/miniworld/MessageBox", "MessageBoxAutoGen", {
        type = 1,
        ingorTitle = true,
        showClose = false,
        content = str,
        btnCfgs = {
          {
            name = GetS(9848),
            callBack = function()
              GoToMainMenu()
            end,
            timeout = true
          }
        },
        timeDown = time
      })
      return
    end
    local tipId = {
      9739,
      9740,
      9741
    }
    local stateTime = time
    local index = 1
    if status and 0 <= status and status < 3 then
      index = status + 1
    end
    local timeId = 9747
    if 1 < index then
      timeId = 9748
    end
    getglobal("CSStateNoticeFrame"):Show()
    getglobal("CSStateNoticeFrameTips"):SetText(GetS(tipId[index]))
    getglobal("CSStateNoticeFrameTimeTips"):SetText(GetS(timeId, stateTime))
    threadpool:work(function()
      while true do
        stateTime = stateTime - 1
        if stateTime < 0 then
          stateTime = 0
          break
        else
          getglobal("CSStateNoticeFrameTimeTips"):SetText(GetS(timeId, stateTime))
        end
        threadpool:wait(1)
      end
    end)
  end
end

function RentUpdateNotice(notice)
  print("RentUpdateNotice", notice, ClientCurGame)
  local myAuthority = PermitsCallModuleScript("getCSAuthority", srcUin)
  local AuthorityType = authority.Type <= CS_AUTHORITY_SUPER_MANAGER and authority.Type or CS_AUTHORITY_ROOM_OWNER
  local time = os.date("*t", notice.time)
  local stringtmp = string.format("%d/%d/%d", time.year, time.month, time.day)
  local szSystemMsg = GetS(9692, notice.room_name, notice.notice, GetS(WorldAuthorityConfig.PlayerString[AuthorityType]), notice.name, stringtmp)
  ClientCurGame:sendChat(szSystemMsg, 2)
end

function RentShowNoticePopup(type)
  if type == 1 then
    RentPermitCtrl:ShowRentNoticePopup()
  end
end

function UpdateRentBlacklist(data)
  print("UpdateRentBlacklist")
  local roomId = ns_SRR.room_id
  local room_uin = ns_SRR.uin
  
  local function callback(ret)
    print("UpdateRentBlacklist callback")
    RespUpdateBlacklist(ret)
  end
  
  CloudServerNetMgr:GetAllPlayerList(roomId, callback, nil, true, room_uin)
end

function RespUpdateBlacklist(ret)
  if ret and ret.ret == 0 and ret.data then
    local blacklist = ret.data.b
    if blacklist == nil then
      return
    end
    local num = ClientCurGame:getNumPlayerBriefInfo()
    for i = 1, num do
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      if briefInfo then
        for k, v in pairs(blacklist) do
          if tonumber(v) == tonumber(briefInfo.uin) then
            print("outside the rent room  update blacklist")
            RentKickPlayer(briefInfo.uin, 0)
            blacklist[k] = nil
            break
          end
        end
      end
    end
  else
    ns_error_msg.show(ret, 3)
  end
end

CSRoomNoticeMgr = {
  LoadedCache = false,
  NoticeOnce = false,
  NoticeOnceRoomList = {},
  NoticeOnceCacheChanged = false
}

function CSRoomNoticeMgr:LoadCache()
  if CSRoomNoticeMgr.LoadedCache then
    return
  end
  CSRoomNoticeMgr.NoticeOnceCacheChanged = false
  local data = container:load_from_file("csroomnotice")
  if data and data.notice_once_cache then
    CSRoomNoticeMgr.NoticeOnceRoomList = data.notice_once_cache
  end
  CSRoomNoticeMgr.LoadedCache = true
  print("CSRoomNoticeMgr:LoadCache", CSRoomNoticeMgr.NoticeOnceRoomList)
end

function CSRoomNoticeMgr:SaveCache()
  if CSRoomNoticeMgr.NoticeOnceCacheChanged then
    local data = {
      notice_once_cache = CSRoomNoticeMgr.NoticeOnceRoomList
    }
    if container:save_to_file("csroomnotice", data) then
      CSRoomNoticeMgr.NoticeOnceCacheChanged = true
    else
      CSRoomNoticeMgr.NoticeOnceCacheChanged = false
    end
  end
  print("CSRoomNoticeMgr:SaveCache", CSRoomNoticeMgr.NoticeOnceRoomList)
end

function CSRoomNoticeMgr:UpdateCSNoticeOnceRoomList(onedata)
  print("UpdateCSNoticeOnceRoomList", onedata)
  local exist, index = CSRoomNoticeMgr:IsNoticeOnceCache(onedata.key)
  CSRoomNoticeMgr.NoticeOnceCacheChanged = false
  if exist then
    if not onedata.notice_once then
      CSRoomNoticeMgr.NoticeOnceCacheChanged = true
      table.remove(CSRoomNoticeMgr.NoticeOnceRoomList, index)
    else
      if onedata.pub_time ~= CSRoomNoticeMgr.NoticeOnceRoomList[index].pub_time then
        CSRoomNoticeMgr.NoticeOnceCacheChanged = true
      end
      CSRoomNoticeMgr.NoticeOnceRoomList[index] = onedata
    end
  elseif onedata.notice_once then
    CSRoomNoticeMgr.NoticeOnceCacheChanged = true
    if #CSRoomNoticeMgr.NoticeOnceRoomList >= 20 then
      table.remove(CSRoomNoticeMgr.NoticeOnceRoomList, 1)
    end
    table.insert(CSRoomNoticeMgr.NoticeOnceRoomList, onedata)
  end
  CSRoomNoticeMgr:SaveCache()
end

function CSRoomNoticeMgr:IsNoticeOnceCache(key)
  for i, v in ipairs(CSRoomNoticeMgr.NoticeOnceRoomList) do
    if v.key == key then
      return true, i
    end
  end
  return false, 0
end

function CSRoomNoticeMgr:NeedNotice(key, pub_time)
  for _, v in ipairs(CSRoomNoticeMgr.NoticeOnceRoomList) do
    if v.key == key then
      if pub_time ~= v.pub_time then
        return true
      else
        return false
      end
    end
  end
  return true
end

local authority_stringid = {
  [0] = 21831,
  [1] = 9608,
  [2] = 9609,
  [3] = 9612,
  [4] = 9610,
  [5] = 9611,
  [6] = 20614,
  [9] = 1228,
  [13] = 9674
}

function notifyAuthorityGameInfo2Player(uin, tip_type, stringid, authority)
  local player = ClientCurGame:getPlayerByUin(uin)
  if player then
    local tipstring = GetS(stringid, GetS(authority_stringid[authority]))
    player:notifyGameInfo2Self(tip_type, 0, 0, tipstring)
  end
end

function GetCSRoomDefaultRoomPermits()
  local permits = {
    CS_PERMIT_DESTROY_BLOCK,
    CS_PERMIT_PLACE_BLOCK,
    CS_PERMIT_USE_ITEM,
    CS_PERMIT_PICK_ITEM,
    CS_PERMIT_ATTACK_TARGET,
    CS_PERMIT_OPERATE_CLEAR,
    CS_PERMIT_ATTACK_LIVES
  }
  local flag = 0
  for _, permit in ipairs(permits) do
    flag = flag + bit(permit + 1)
  end
  return flag
end

function CreateRentServerFriendRequest(_path)
  local _server = friendservice.getserver()
  local builder = {
    server = _server,
    path = _path,
    url = _server .. _path,
    authparams = {},
    ordered_auth_keys = {
      "act",
      "apiid",
      "country",
      "lang",
      "uin",
      "ver"
    },
    addparam = function(self, name, value)
      self.url = self.url .. (next(self.authparams) and "&" or "?") .. name .. "=" .. value
      self.authparams[name] = value
      return self
    end,
    finish = function(self)
      local str_base
      for _, key in ipairs(self.ordered_auth_keys) do
        local value = self.authparams[key]
        if value then
          str_base = (str_base and str_base .. "&" or "") .. key .. "=" .. value
        end
      end
      str_base = str_base .. "924dfb1038cf4dd996776a51008ab8ab"
      local md5 = gFunc_getmd5(str_base)
      self.url = self.url .. "&auth=" .. md5
      return self.url
    end
  }
  return builder
end

g_last_check_host_friend = {last_request = 0, last_succeed = 0}

function CheckRentServerHostFriend(host_uin)
  local now = os.time()
  if now < g_last_check_host_friend.last_request + 30 or now < g_last_check_host_friend.last_succeed + 120 then
    return
  end
  local url = CreateRentServerFriendRequest("/server/friend"):addparam("act", "query_friend_list"):addparam("uin", host_uin):addparam("apiid", GetClientInfo():getApiId()):finish()
  
  local function callback(ret_str)
    local ret = JSON:decode(ret_str)
    if ret then
      g_last_check_host_friend.last_succeed = now
      if ret.result ~= 0 then
        print("request friend list failed hostuin=" .. host_uin .. " url=" .. url)
        return
      end
      local lst = {}
      for _, tab in pairs(ret.friend_list or {}) do
        local relation = DecodeRelation(tab.relation)
        if relation.is_myfriend then
          table.insert(lst, tab.uin)
        end
      end
      PermitsCallModuleScript("setHostFriends", table2json(lst))
    end
  end
  
  g_last_check_host_friend.last_request = now
  ns_http.func.rpc_string_raw(url, callback)
end
