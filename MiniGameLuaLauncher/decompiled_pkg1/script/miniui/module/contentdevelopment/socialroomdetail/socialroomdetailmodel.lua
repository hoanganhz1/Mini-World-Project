local SocialRoomDetailModel = Class("SocialRoomDetailModel", ClassList.UIBaseModel)

function SocialRoomDetailModel:Create(param)
  return ClassList.SocialRoomDetailModel.new(param)
end

function SocialRoomDetailModel:Init(param)
  self.super:Init(param)
  self._cacheAddFriendApply = {}
  self.playerList = {friendCnt = 0}
  self.playerListTk = ""
  self.teamList = {}
  self.teamListTk = ""
  self.constrastNumCache = {room = 0, world = 0}
  self.friendSocials = {}
  self.recommendSocials = {}
  self.recommendType = {recentlyPlay = 1, recommendFriend = 2}
  self.intraCitySocials = {}
end

function SocialRoomDetailModel:Refresh()
  self.playerList = {friendCnt = 0}
  self.playerListTk = ""
  self.teamList = {}
  self.teamListTk = ""
  self.friendSocials = {}
  self.recommendSocials = {}
  self.intraCitySocials = {}
end

function SocialRoomDetailModel:ParsePlayerDescFromProfile(profile)
  if profile and profile.RoleInfo then
    local userInfo = {
      name = "????",
      uin = tonumber(profile.uin) or 0,
      frameid = 1,
      model = 2,
      skin = 0,
      hasAvatar = 0
    }
    userInfo.frameid = profile.head_frame_id or userInfo.frame
    if profile.RoleInfo then
      userInfo.model = profile.RoleInfo.Model or userInfo.model
      userInfo.skin = profile.RoleInfo.SkinID or userInfo.skin
      userInfo.hasAvatar = profile.RoleInfo.hasAvatar or userInfo.hasAvatar
      userInfo.name = profile.RoleInfo.NickName or userInfo.name
    end
    if 0 >= userInfo.model then
      userInfo.model = 2
    end
    if userInfo.uin > 0 then
      return userInfo
    end
  end
  return nil
end

function SocialRoomDetailModel:ReloadPlayerList()
  local playerList = {}
  local tk = ""
  if ClientCurGame and ClientCurGame:isInGame() then
    local briefInfos = {}
    local num = ClientCurGame:getNumPlayerBriefInfo()
    for i = 1, num do
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      table.insert(briefInfos, briefInfo)
    end
    local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
    table.insert(briefInfos, myBriefInfo)
    local friendCnt = 0
    local selfUserInfo
    for _, v in pairs(briefInfos) do
      if tolua.type(v) == "PlayerBriefInfo" and v.uin then
        local userInfo = {}
        userInfo.name = v.nickname
        userInfo.uin = v.uin
        userInfo.model = v.model
        userInfo.skin = v.accountSkinID
        userInfo.frameid = v.frameid
        local isHeadAvt = 0
        if v.customjson ~= nil and 0 < #v.customjson then
          isHeadAvt = tonumber(v.customjson) or 0
        end
        userInfo.hasAvatar = isHeadAvt
        userInfo.isApplyAddFriend = os.time() < (tonumber(self._cacheAddFriendApply[v.uin]) or 0)
        userInfo.enterTime = v.enterTime or 0
        userInfo.isMyFriend = IsMyFriend(userInfo.uin)
        if userInfo.isMyFriend then
          friendCnt = friendCnt + 1
        end
        if v.uin == AccountManager:getUin() then
          tk = v.uin .. "|" .. tk
          selfUserInfo = userInfo
        else
          table.insert(playerList, userInfo)
          tk = tk .. string.format("%s-%s-%s", tostring(userInfo.uin), tostring(userInfo.isMyFriend), tostring(userInfo.isApplyAddFriend))
        end
      end
    end
    table.sort(playerList, function(a, b)
      if a.isMyFriend == b.isMyFriend then
        return a.enterTime < b.enterTime
      else
        return a.isMyFriend
      end
    end)
    table.insert(playerList, selfUserInfo)
    playerList.friendCnt = friendCnt
  end
  self.playerList = playerList
  self.playerListTk = tk
  return self:GetPlayerList()
end

function SocialRoomDetailModel:GetPlayerList()
  return self.playerList, self.playerListTk
end

function SocialRoomDetailModel:CacheApplyAddFriend(uin)
  if uin then
    self._cacheAddFriendApply[uin] = os.time() + 20
  end
end

function SocialRoomDetailModel:GetWholeWorldPlayerNum()
  local roomNum = #self:GetPlayerList()
  local worldNum = self.constrastNumCache.world
  worldNum = worldNum + (roomNum - self.constrastNumCache.room)
  return math.max(worldNum, roomNum)
end

function SocialRoomDetailModel:SetWholeWorldPlayerNum(number)
  self.constrastNumCache = {
    room = #self:GetPlayerList(),
    world = number
  }
end

function SocialRoomDetailModel:ReloadTeamList()
  local teamDescs = RoomInteractiveData.memberOutTeamDescs or {}
  local playerList = self:ReloadPlayerList()
  local teamList = {}
  local myuin = AccountManager:getUin()
  for index, value in ipairs(playerList) do
    if teamDescs[value.uin] and myuin ~= value.uin then
      local temp = deep_copy_table(teamDescs[value.uin])
      temp.leaderName = value.name
      table.insert(teamList, temp)
    end
  end
  local mydesc, isLeader = GetInst("TeamupService"):GetMyTeamDesc()
  if isLeader and mydesc.id then
    mydesc.leaderName = AccountManager:getNickName()
    table.insert(teamList, mydesc)
  end
  self.teamList = teamList
  self.teamListTk = gFunc_getmd5(JSON:encode(teamList) or "")
  return self.teamList, self.teamListTk
end

function SocialRoomDetailModel:GetTeamList()
  return self.teamList, self.teamListTk
end

function SocialRoomDetailModel:ReqFriendSocialInfo(interface, cb)
  if friendservice and type(friendservice.myfriends) == "table" then
    local uins = {}
    for i = 1, #friendservice.myfriends do
      local fridData = friendservice.myfriends[i]
      if fridData.is_online and fridData.uin ~= 1000 then
        table.insert(uins, fridData.uin)
      end
    end
    GetInst("SocialHallDataMgr"):ReqQuerySocialByUins(uins, function(socials)
      local curRoomid = RentPermitCtrl:GetRentRoomID()
      local curTime = os.time()
      for index = #socials, 1, -1 do
        local oneSocial = socials[index]
        local playerInfos = {}
        for _, uin in ipairs(oneSocial.uins) do
          local fridData = GetFriendDataByUin(uin, true, true)
          if fridData then
            local playerDesc = {
              name = fridData.name,
              uin = fridData.uin,
              model = fridData.headmodel,
              skin = fridData.headskin,
              frameid = fridData.headframe,
              hasAvatar = fridData.HasAvatar
            }
            table.insert(playerInfos, playerDesc)
          end
        end
        if 0 < #playerInfos then
          oneSocial.playerInfos = playerInfos
        else
          table.remove(socials, index)
        end
      end
      table.sort(socials, function(a, b)
        local aSort = a.roomid ~= curRoomid and a.sortValue or a.sortValue - curTime
        local bSort = b.roomid ~= curRoomid and b.sortValue or b.sortValue - curTime
        return aSort > bSort
      end)
      self.friendSocials = socials
      cb(interface)
    end)
  else
    self.friendSocials = {}
    cb(interface)
  end
end

function SocialRoomDetailModel:GetFriendSocialInfo()
  return self.friendSocials
end

function SocialRoomDetailModel:ReqRecommendSocialInfo(interface, cb)
  threadpool:work(function()
    local totalUin = {}
    local hasCahe = {}
    ReloadRecentPlaymate()
    local curTime = os.time()
    for index, uin in ipairs(recentPlaymate.playerUins) do
      uin = tonumber(uin)
      if uin and not hasCahe[uin] then
        table.insert(totalUin, uin)
        hasCahe[uin] = {
          dataType = self.recommendType.recentlyPlay,
          sortValue = curTime - #totalUin
        }
      end
    end
    local code, resultDatas = friendservice:reqRecommendFriend()
    if code == ErrorCode.OK and resultDatas then
      for index, uin in ipairs(resultDatas) do
        uin = tonumber(uin)
        if uin and not hasCahe[uin] then
          table.insert(totalUin, uin)
          hasCahe[uin] = {
            dataType = self.recommendType.recommendFriend,
            sortValue = curTime - #totalUin
          }
        end
      end
    end
    local newReqProfileUins = {}
    local reqSocialUins = {}
    for index, uin in ipairs(totalUin) do
      local cacheRet = t_exhibition.getRetFromPool(uin)
      if cacheRet then
        local playerDesc = self:ParsePlayerDescFromProfile(cacheRet.profile)
        if playerDesc and hasCahe[playerDesc.uin] then
          table.insert(reqSocialUins, playerDesc.uin)
          hasCahe[playerDesc.uin].playerDesc = playerDesc
        end
      else
        table.insert(newReqProfileUins, uin)
      end
    end
    if 0 < #newReqProfileUins then
      local gid = gen_gid()
      local timeout = 5
      local bNeedWaiting = true
      local uinlist = table.concat(newReqProfileUins, ",")
      local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(AccountManager:getUin())
      
      local function respCallback(ret)
        if ret and 0 < #ret then
          for i, value in ipairs(ret) do
            t_exhibition.setRetToPoolByUin(value, value.uin)
          end
        end
        bNeedWaiting = false
        threadpool:notify(gid, ErrorCode.OK)
      end
      
      ns_http.func.rpc(url, respCallback)
      if bNeedWaiting then
        threadpool:wait(gid, timeout)
      end
      for index, uin in ipairs(newReqProfileUins) do
        local cacheRet = t_exhibition.getRetFromPool(uin)
        if cacheRet then
          local playerDesc = self:ParsePlayerDescFromProfile(cacheRet.profile)
          if playerDesc and hasCahe[playerDesc.uin] then
            table.insert(reqSocialUins, playerDesc.uin)
            hasCahe[playerDesc.uin].playerDesc = playerDesc
          end
        end
      end
    end
    if 0 < #reqSocialUins then
      GetInst("SocialHallDataMgr"):ReqQuerySocialByUins(reqSocialUins, function(socials)
        local curRoomid = RentPermitCtrl:GetRentRoomID()
        local curTime = os.time()
        for index = #socials, 1, -1 do
          local oneSocial = socials[index]
          local playerInfos = {}
          oneSocial.sortValue = 0
          for _, uin in ipairs(oneSocial.uins) do
            if hasCahe[uin] and hasCahe[uin].playerDesc then
              table.insert(playerInfos, hasCahe[uin].playerDesc)
              oneSocial.sortValue = math.max(oneSocial.sortValue, hasCahe[uin].sortValue or oneSocial.sortValue)
              oneSocial.dataType = oneSocial.dataType or hasCahe[uin].dataType
            end
          end
          if 0 < #playerInfos then
            oneSocial.playerInfos = playerInfos
            oneSocial.dataType = oneSocial.dataType or self.recommendType.recommendFriend
          else
            table.remove(socials, index)
          end
        end
        table.sort(socials, function(a, b)
          local aSort = a.roomid ~= curRoomid and a.sortValue or a.sortValue - curTime
          local bSort = b.roomid ~= curRoomid and b.sortValue or b.sortValue - curTime
          if a.dataType == b.dataType then
            return aSort > bSort
          else
            return a.dataType == self.recommendType.recentlyPlay
          end
        end)
        self.recommendSocials = socials
        cb(interface)
      end)
    else
      self.recommendSocials = {}
      cb(interface)
    end
  end)
end

function SocialRoomDetailModel:GetRecommendSocialInfo()
  return self.recommendSocials
end

function SocialRoomDetailModel:ReqIntraCitySocialInfo(interface, cb)
  GetInst("SocialHallDataMgr"):ReqQueryCitySocials(0, function(scenes)
    local curRoomid = RentPermitCtrl:GetRentRoomID()
    local curTime = os.time()
    local curVersion = GetClientInfo():clientVersion()
    local myVer = math.floor(curVersion / 256)
    local curRoomid = RentPermitCtrl:GetRentRoomID()
    local socials = {}
    local totalUin = {}
    local playerDescCache = {}
    local myuin = AccountManager:getUin()
    for _, sceneInfo in ipairs(scenes) do
      local roomVer = math.floor(GetClientInfo():clientVersionFromStr(sceneInfo.version) / 256)
      if roomVer == myVer and sceneInfo.uinlist and #sceneInfo.uinlist > 0 then
        sceneInfo.roomid = sceneInfo.sceneid
        sceneInfo.uins = sceneInfo.uinlist
        sceneInfo.uins = {}
        local hasme = false
        for index, uin in ipairs(sceneInfo.uinlist) do
          uin = tonumber(uin)
          if myuin ~= uin then
            table.insert(totalUin, uin)
            table.insert(sceneInfo.uins, uin)
          else
            hasme = true
          end
        end
        sceneInfo.sceneid = nil
        sceneInfo.uinlist = nil
        if 0 < #sceneInfo.uins then
          if hasme then
            table.insert(totalUin, myuin)
            table.insert(sceneInfo.uins, myuin)
          end
          table.insert(socials, sceneInfo)
        end
      end
    end
    local newReqProfileUins = {}
    for index, uin in ipairs(totalUin) do
      local cacheRet = t_exhibition.getRetFromPool(uin)
      if cacheRet then
        local playerDesc = self:ParsePlayerDescFromProfile(cacheRet.profile)
        if playerDesc then
          playerDescCache[playerDesc.uin] = playerDesc
        end
      else
        table.insert(newReqProfileUins, uin)
      end
    end
    if 0 < #newReqProfileUins then
      local gid = gen_gid()
      local timeout = 5
      local bNeedWaiting = true
      local uinlist = table.concat(newReqProfileUins, ",")
      local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(AccountManager:getUin())
      
      local function respCallback(ret)
        if ret and 0 < #ret then
          for i, value in ipairs(ret) do
            t_exhibition.setRetToPoolByUin(value, value.uin)
          end
        end
        bNeedWaiting = false
        threadpool:notify(gid, ErrorCode.OK)
      end
      
      ns_http.func.rpc(url, respCallback)
      if bNeedWaiting then
        threadpool:wait(gid, timeout)
      end
      for index, uin in ipairs(newReqProfileUins) do
        local cacheRet = t_exhibition.getRetFromPool(uin)
        if cacheRet then
          local playerDesc = self:ParsePlayerDescFromProfile(cacheRet.profile)
          if playerDesc then
            playerDescCache[playerDesc.uin] = playerDesc
          end
        end
      end
    end
    for index = #socials, 1, -1 do
      local oneSocial = socials[index]
      local playerInfos = {}
      for _, uin in ipairs(oneSocial.uins) do
        if playerDescCache[uin] then
          table.insert(playerInfos, playerDescCache[uin])
        end
      end
      if 0 < #playerInfos then
        oneSocial.playerInfos = playerInfos
      else
        table.remove(socials, index)
      end
    end
    self.intraCitySocials = socials
    cb(interface)
  end)
end

function SocialRoomDetailModel:GetIntraCitySocialInfo()
  return self.intraCitySocials
end
