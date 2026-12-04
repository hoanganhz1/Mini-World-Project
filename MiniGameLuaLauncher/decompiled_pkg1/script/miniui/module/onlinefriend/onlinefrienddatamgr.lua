local OnlineFriendDataMgr = ClassEx("OnlineFriendDataMgr")
local instance

function OnlineFriendDataMgr:GetInst()
  if instance == nil then
    instance = ClassList.OnlineFriendDataMgr.instance()
  end
  return instance
end

function OnlineFriendDataMgr:Init()
  self.define = {}
  self.define.types = {
    togetherPlay = 1,
    sendGift = 2,
    lastChat = 3
  }
  self.define.friendOperate = {addFriend = 1, removeFriend = 2}
  self.define.friendDataOperate = {
    add = 1,
    remove = 2,
    update = 3,
    offline = 4
  }
  self.defineKey = "friendInteraction"
  self:InitData()
end

function OnlineFriendDataMgr:InitData()
  self.recordFriends = {}
  SandboxLua.eventDispatcher:CreateEvent(nil, g_ChatConfig.EVENT.CHAT_MODULE_ON_RECEIVE_FRIEND_MSG)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, g_ChatConfig.EVENT.CHAT_MODULE_ON_RECEIVE_FRIEND_MSG, function(context)
    local param = context:GetParamData()
    local extend_data = param.extent
    local url_decode_jsonStr = ns_http.func.url_decode(extend_data)
    local base64_decode_jsonStr = ns_http.func.base64_decode(url_decode_jsonStr)
    local t_extend = JSON:decode(base64_decode_jsonStr)
    if t_extend then
      local function callback()
        if GetInst("MiniUIManager"):GetCtrl("OnlineFriend") then
          GetInst("MiniUIManager"):GetCtrl("OnlineFriend"):RefreshView(true)
        end
      end
      
      if t_extend and t_extend.Type == "SendFriendGift" then
        self:UpdateFriendTimes(GetInst("OnlineFriendDataMgr"):GetTypes().sendGift, t_extend.src_uin, nil, callback)
      else
        self:UpdateFriendTimes(GetInst("OnlineFriendDataMgr"):GetTypes().lastChat, param.uin, param.time, callback)
      end
    end
  end)
end

function OnlineFriendDataMgr:GetFriends()
  local uins = friendservice.myfrienduins
  local sf = friendservice.myfriends
  local uinKeys, friends = {}, {}
  local friendNum = 0
  local friendTotalNum = 0
  self.recordFriends = {}
  for k, v in pairs(sf) do
    local uin = tonumber(v.uin)
    if uin ~= 1000 then
      friendTotalNum = friendTotalNum + 1
      local fridData = GetFriendDataByUin(uin)
      if fridData and fridData.is_online == true then
        friendNum = friendNum + 1
        uinKeys[tonumber(uin)] = fridData
        fridData.interactTime = self:GetInteractTime(fridData)
        table.insert(friends, deep_copy_table(fridData))
        self.recordFriends[uin] = deep_copy_table(fridData)
      end
    end
  end
  table.sort(friends, function(a, b)
    return a.interactTime > b.interactTime
  end)
  return friends, friendNum, friendTotalNum
end

function OnlineFriendDataMgr:GetInteractTime(v)
  local interactTime = 0
  self:UpdateFriendTimes(self.define.types.lastChat, v.uin, v.last_chat or 0)
  interactTime = self:GetFriendLocalDataTime(v.uin, self.define.types.lastChat)
  local arrFriendInteract = getkv(self.defineKey) or {}
  if arrFriendInteract[v.uin][self.define.types.togetherPlay] and interactTime < arrFriendInteract[v.uin][self.define.types.togetherPlay] then
    interactTime = arrFriendInteract[v.uin][self.define.types.togetherPlay]
  end
  if arrFriendInteract[v.uin][self.define.types.sendGift] and interactTime < arrFriendInteract[v.uin][self.define.types.sendGift] then
    interactTime = arrFriendInteract[v.uin][self.define.types.sendGift]
  end
  return interactTime
end

function OnlineFriendDataMgr:GetTypes()
  return self.define.types
end

function OnlineFriendDataMgr:GetFriendOperate()
  return self.define.friendOperate
end

function OnlineFriendDataMgr:GetFriendDataOperate()
  return self.define.friendDataOperate
end

function OnlineFriendDataMgr:UpdateFriendTimes(types, friendUin, interactTime, callback)
  local uins = friendservice.myfrienduins
  if uins[friendUin] then
    self:SetFriendLocalData(types, friendUin, interactTime, callback)
  end
end

function OnlineFriendDataMgr:SetFriendLocalData(types, uin, interactTime, callback)
  local nowtime = interactTime or getServerTime()
  local arrFriendInteract = getkv(self.defineKey) or {}
  if arrFriendInteract[uin] == nil then
    arrFriendInteract[uin] = {}
  end
  local bolUpdate = true
  if arrFriendInteract[uin][types] and nowtime < arrFriendInteract[uin][types] then
    bolUpdate = false
  end
  if bolUpdate then
    table.insert(arrFriendInteract[uin], types, nowtime)
    setkv(self.defineKey, arrFriendInteract)
  end
  if callback then
    callback()
  end
end

function OnlineFriendDataMgr:GetFriendLocalDataTime(uin, types)
  local arrFriendInteract = getkv(self.defineKey) or {}
  if arrFriendInteract[uin] == nil then
    arrFriendInteract[uin] = {}
  end
  if arrFriendInteract[uin][types] then
    return arrFriendInteract[uin][types]
  else
    return 0
  end
end

function OnlineFriendDataMgr:GetFriendTeamTraceCondition(fridData)
  local myVer = math.floor(GetClientInfo():clientVersion() / 256)
  local friendVer = math.floor(fridData.clt_ver / 256)
  local diffResult = FriendMgr:DiffTwoVersionFunc(myVer, friendVer)
  local curMembersNum = 1
  local teamNum = 4
  if fridData.inteam_exdata then
    curMembersNum = tonumber(fridData.inteam_exdata.curMembersNum)
    teamNum = tonumber(fridData.inteam_exdata.teamNum)
  end
  local tips = ""
  local info = ""
  local bolCanTeamup = true
  if diffResult ~= 0 then
    bolCanTeamup = false
    info = GetS(111359)
    tips = GetS(diffResult)
  elseif fridData.is_inteam and teamNum == curMembersNum then
    bolCanTeamup = false
    info = GetS(111360)
    tips = GetS(111353)
  end
  return bolCanTeamup, info, tips
end

function OnlineFriendDataMgr:IsInTeamupMode()
  if GetInst("TeamupService"):IsInTeam(AccountManager:getUin()) then
    return true
  end
  return false
end

function OnlineFriendDataMgr:DoOnFriendNotify(fridData, operateType)
  if GetInst("MiniUIManager"):IsShown("OnlineFriendAutoGen") then
    local bolUpdate = false
    local stateUpdateData = 0
    if operateType and operateType == self.define.friendOperate.removeFriend then
      if self.recordFriends[fridData] then
        self.recordFriends[fridData] = nil
        bolUpdate = true
        stateUpdateData = self.define.friendDataOperate.remove
      end
      GetInst("MiniUIManager"):GetCtrl("OnlineFriend"):UpdateFriendsItemData(fridData, stateUpdateData)
      GetInst("MiniUIManager"):GetCtrl("OnlineFriend"):RefreshView(true)
      return
    end
    if fridData.is_online then
      if self.recordFriends[fridData.uin] == nil then
        self.recordFriends[fridData.uin] = deep_copy_table(fridData)
        if operateType and operateType == self.define.friendOperate.addFriend then
          bolUpdate = true
          stateUpdateData = self.define.friendDataOperate.add
        else
          threadpool:work(function()
            if not fridData then
              print("DoOnFriendNotify not fridData")
              return
            end
            fridData = GetFriendDataByUin(fridData.uin, true, true)
            if not fridData then
              print("DoOnFriendNotify not fridData again")
              return
            end
            self.recordFriends[fridData.uin] = deep_copy_table(fridData)
            local tips = string.format(GetS(111390), tostring(fridData.name))
            stateUpdateData = self.define.friendDataOperate.add
            SandboxLua.eventDispatcher:Emit(nil, "OnlineFriend_RefreshFriendInfo", MNSandbox.SandboxContext():SetData_String("tips", tips))
            if GetInst("MiniUIManager"):GetCtrl("OnlineFriend") then
              GetInst("MiniUIManager"):GetCtrl("OnlineFriend"):UpdateFriendsItemData(fridData, stateUpdateData)
              GetInst("MiniUIManager"):GetCtrl("OnlineFriend"):RefreshView(true)
            end
            return
          end)
        end
      else
        if self.recordFriends[fridData.uin].is_ingame ~= fridData.is_ingame then
          bolUpdate = true
        end
        if self.recordFriends[fridData.uin].is_inteam ~= fridData.is_inteam then
          bolUpdate = true
        end
        if fridData.is_ingame and fridData.ingame_exdata and fridData.ingame_exdata.curPlayerNum and self.recordFriends[fridData.uin].ingame_exdata and self.recordFriends[fridData.uin].ingame_exdata.curPlayerNum and (fridData.ingame_exdata.curPlayerNum ~= self.recordFriends[fridData.uin].ingame_exdata.curPlayerNum or fridData.ingame_exdata.maxPlayerNum ~= self.recordFriends[fridData.uin].ingame_exdata.maxPlayerNum) then
          bolUpdate = true
        end
        if fridData.is_inteam and fridData.inteam_exdata and fridData.inteam_exdata.curMembersNum and self.recordFriends[fridData.uin].inteam_exdata and self.recordFriends[fridData.uin].inteam_exdata.curMembersNum and (fridData.inteam_exdata.curMembersNum ~= self.recordFriends[fridData.uin].inteam_exdata.curMembersNum or fridData.inteam_exdata.teamNum ~= self.recordFriends[fridData.uin].inteam_exdata.teamNum) then
          bolUpdate = true
        end
        self.recordFriends[fridData.uin] = deep_copy_table(fridData)
        stateUpdateData = self.define.friendDataOperate.update
      end
    else
      self.recordFriends[fridData.uin] = nil
      bolUpdate = true
      stateUpdateData = self.define.friendDataOperate.offline
    end
    if bolUpdate and GetInst("MiniUIManager"):GetCtrl("OnlineFriend") then
      GetInst("MiniUIManager"):GetCtrl("OnlineFriend"):UpdateFriendsItemData(fridData, stateUpdateData)
      GetInst("MiniUIManager"):GetCtrl("OnlineFriend"):RefreshView(true)
    end
  end
end
