local BattleEndFriendListGData = Class("BattleEndFriendListGData")
local instance

function BattleEndFriendListGData:GetInst()
  if instance == nil then
    instance = ClassList.BattleEndFriendListGData.instance()
  end
  return instance
end

function BattleEndFriendListGData:Init()
  self:ClearCache()
end

function BattleEndFriendListGData:CacheGamePlayMatesWithSelf()
  self:CacheGamePlayMates()
  if not ClientCurGame or not ClientCurGame.getPlayerBriefInfo then
    return
  end
  local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  if myBriefInfo then
    local info = {
      uin = myBriefInfo.uin,
      nickname = myBriefInfo.nickname,
      model = myBriefInfo.model,
      skinid = myBriefInfo.skinid
    }
    table.insert(self.playMateUins, info.uin)
    table.insert(self.playMates, info)
  end
end

function BattleEndFriendListGData:CacheGamePlayMates()
  self:ClearCache()
  if not ClientCurGame or not ClientCurGame.getNumPlayerBriefInfo then
    return
  end
  local myFriendList = {}
  local notMyFriendList = {}
  local playernum = ClientCurGame and ClientCurGame:getNumPlayerBriefInfo() or 0
  for i = 1, playernum do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if briefInfo ~= nil and briefInfo.teamid ~= 999 and tonumber(briefInfo.uin) ~= 1000 and tonumber(briefInfo.uin) ~= tonumber(AccountManager:getUin()) then
      local info = {
        uin = briefInfo.uin,
        nickname = briefInfo.nickname,
        model = briefInfo.model,
        skinid = briefInfo.skinid
      }
      if IsMyFriend(briefInfo.uin) then
        table.insert(myFriendList, info)
      else
        table.insert(notMyFriendList, info)
        table.insert(self.notFriends, info)
      end
      table.insert(self.playMateUins, info.uin)
    end
  end
  for i = 1, #notMyFriendList do
    table.insert(self.playMates, notMyFriendList[i])
  end
  for i = 1, #myFriendList do
    table.insert(self.playMates, myFriendList[i])
  end
end

function BattleEndFriendListGData:GetPlayMates()
  return self.playMates
end

function BattleEndFriendListGData:GetPlayMateNum()
  return #self.playMates
end

function BattleEndFriendListGData:GetPlayMateUins()
  return self.playMateUins
end

function BattleEndFriendListGData:GetNotFriendNum()
  return #self.notFriends
end

function BattleEndFriendListGData:GetPlayMateInfo(idx)
  return self.playMates[idx]
end

function BattleEndFriendListGData:GetUinProfileData(uin)
  if not uin then
    return "0"
  end
  uin = uin .. ""
  return self.profileData[uin]
end

function BattleEndFriendListGData:SetUinProfileDatas(uin_datas)
  if not uin_datas then
    return
  end
  for k, info in pairs(uin_datas) do
    local uin = k .. ""
    if not self.profileData[uin] then
      self.profileData[uin] = {}
    end
    self.profileData[uin].model = info.headmodel
    self.profileData[uin].skinid = info.headskin
  end
end

function BattleEndFriendListGData:ClearCache()
  self.playMates = {}
  self.playMateUins = {}
  self.notFriends = {}
  self.profileData = {}
end

function BattleEndFriendListGData:GetGameMode()
  local mode = 0
  if AccountManager:getMultiPlayer() == 0 then
    mode = 1
  elseif ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    local roomid = GetCurrentCSRoomId()
    if 36 <= #roomid then
      mode = 4
    else
      mode = 3
    end
  else
    mode = 2
  end
  return mode
end

function BattleEndFriendListGData:AddFriend(uin)
  if not isShouQPlatform() and GetFriendDataByUin(uin) ~= nil then
    ShowGameTips(GetS(38), 3)
    return
  end
  if #friendservice.myfriends >= MaxFriends then
    ShowGameTips(GetS(39), 3)
    return
  end
  
  local function reqCallback()
    standReportEvent("9926", "GAME_PARTNER", "AddFriends", "friend_add", {
      object_uin = uin,
      cid = G_GetFromMapid(),
      game_session_id = get_game_session_id() or "nil",
      standby1 = 1
    })
  end
  
  if isShouQPlatform() then
    local fridData = GetFriendDataByUin(uin)
    if fridData and fridData.relation and fridData.relation.is_qq then
      ReqAddQQFriend(uin, reqCallback)
    else
      AddUinAsFriend(uin, reqCallback)
    end
  else
    AddUinAsFriend(uin, reqCallback)
  end
end
