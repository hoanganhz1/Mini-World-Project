local CreateRoomInviteFriendModel = Class("CreateRoomInviteFriendModel", ClassList.UIBaseModel)

function CreateRoomInviteFriendModel:Create(param)
  return ClassList.CreateRoomInviteFriendModel.new(param)
end

function CreateRoomInviteFriendModel:Init()
end

function CreateRoomInviteFriendModel:UpdateRecentPlayers(callback)
  local uins = {}
  for i, v in ipairs(recentPlaymate.playerUins) do
    if not recentPlaymate.playersData[v] then
      table.insert(uins, v)
    end
  end
  if 0 < #uins then
    ReqPlayerDatas(uins, function(...)
      respGetPlaymate(...)
      self:GetRecentPlayers(callback)
    end, uins, {usecache = false})
  else
    self:GetRecentPlayers(callback)
  end
end

function CreateRoomInviteFriendModel:GetRecentPlayers(callback)
  if not recentPlaymate.playerUins then
    if callback then
      callback()
    end
    return {}
  end
  local recentPlayer = {}
  local MaxRecentPlayer = 120
  if recentPlaymate.playersData then
    for k, v in pairs(recentPlaymate.playersData) do
      table.insert(recentPlayer, v)
    end
  end
  local uins = {}
  if 0 < #recentPlayer then
    for i, v in ipairs(recentPlayer) do
      table.insert(uins, v.uin)
    end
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
  local selfVer = GetClientInfo():clientVersion()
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
  if callback then
    callback(recentPlayer)
  end
  return recentPlayer
end

function CreateRoomInviteFriendModel:GetMyFriends()
  local myVer = math.floor(GetClientInfo():clientVersion() / 256)
  local t_OnLineFriends = {}
  for i = 1, #friendservice.myfriends do
    local fridData = friendservice.myfriends[i]
    if fridData.uin ~= 1000 and fridData.uin ~= 1000001000 then
      if isShouQPlatform() then
        if fridData.relation and not fridData.relation.is_qq then
          table.insert(t_OnLineFriends, fridData)
        end
      else
        table.insert(t_OnLineFriends, fridData)
      end
    end
  end
  local selfVer = GetClientInfo():clientVersion()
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
  return t_OnLineFriends
end

function CreateRoomInviteFriendModel:isCanInviteFriend()
  local friendList = self:GetMyFriends()
  for _, friendData in pairs(friendList) do
    if friendData.is_online then
      return true
    end
  end
  return false
end

return CreateRoomInviteFriendModel
