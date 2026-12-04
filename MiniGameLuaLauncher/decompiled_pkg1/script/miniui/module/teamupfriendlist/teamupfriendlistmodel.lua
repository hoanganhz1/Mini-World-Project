local TeamupFriendlistModel = Class("TeamupFriendlistModel", ClassList.UIBaseModel)

function TeamupFriendlistModel:Create(param)
  return ClassList.TeamupFriendlistModel.new(param)
end

function TeamupFriendlistModel:Init(param)
  self.super:Init(param)
  self.data = {}
  self.data[self.define.tab.friend] = {}
  self.data[self.define.tab.lately] = {}
  self.data.tabType = self.define.tab.friend
  self.data.isExpand = true
  self.data.inviteCountDownTime = {}
  self.data.inviteTimeStamp = {}
end

function TeamupFriendlistModel:CommonSort(sort_table, rule_list)
  local function sort_func(first_info, second_info)
    for index, v in ipairs(rule_list) do
      local upSort = not v.revert
      
      local key = v.key
      local a = 0
      local b = 0
      if key then
        if "table" == type(first_info) then
          a = first_info[key] or v.default or 0
        end
        if "table" == type(second_info) then
          b = second_info[key] or v.default or 0
        end
      end
      if a > b then
        return not upSort
      elseif a < b then
        return upSort
      end
    end
    return false
  end
  
  table.sort(sort_table, sort_func)
end

function TeamupFriendlistModel:OrganizData()
  self.timestampDirty = true
  local tempFriends = {}
  local myver = math.floor(GetClientInfo():GetClientVersion() / 256)
  local tpver
  for index, value in ipairs(friendservice.myfriends) do
    if not GetInst("TeamupService"):IsInTeam(value.uin) then
      local newTb = copy_table(value)
      if newTb.is_online then
        newTb.is_online = 1
      else
        newTb.is_online = 0
      end
      newTb.is_ingame = newTb.is_ingame and 1 or 0
      if "number" == type(newTb.clt_ver) then
        tpver = math.floor(newTb.clt_ver / 256)
        value.version_match = myver == tpver and 1 or 0
      end
      if value.uin ~= GetMiniCaptainUin() then
        table.insert(tempFriends, newTb)
      else
        table.insert(tempFriends, 0, newTb)
      end
    end
  end
  local sortRule = {
    {key = "is_online", revert = true},
    {key = "is_ingame", revert = false},
    {
      key = "version_match",
      revert = true
    }
  }
  self:CommonSort(tempFriends, sortRule)
  self.data[self.define.tab.friend] = {}
  self.data[self.define.tab.friend][0] = tempFriends[0]
  for index = 1, #tempFriends do
    if tempFriends[index] then
      table.insert(self.data[self.define.tab.friend], tempFriends[index])
    end
  end
  local preOnline = {}
  for index, value in ipairs(self.data[self.define.tab.lately]) do
    if value.is_online == 1 and value.uin then
      preOnline[value.uin] = 1
    end
  end
  local tempLately = {}
  local uins = {}
  local myver = math.floor(GetClientInfo():GetClientVersion() / 256)
  for index, value in pairs(recentPlaymate.playersData) do
    if value.uin ~= GetMiniCaptainUin() and AccountManager:getUin() ~= value.uin and not GetInst("TeamupService"):IsInTeam(value.uin) then
      local newTb = copy_table(value)
      local tpver = myver
      if newTb.l_recentInfo then
        newTb.time = value.l_recentInfo.playTime
        if value.l_recentInfo.version then
          tpver = math.floor(value.l_recentInfo.version / 256)
        end
      else
        newTb.time = 0
      end
      newTb.is_online = 0
      if value.uin and preOnline[value.uin] == 1 then
        newTb.is_online = 1
      end
      newTb.version_match = myver == tpver and 1 or 0
      table.insert(tempLately, newTb)
      table.insert(uins, value.uin)
    end
  end
  self:SortLatelyDatas(tempLately)
  threadpool:work(function()
    self:AsyncQueryOnlineState(uins, tempLately)
  end)
end

function TeamupFriendlistModel:AsyncQueryOnlineState(uins, tempLately)
  local code, data = BuddyManager:chatpush_rpc("buddysvr", "onlineinfo", uins)
  if code == 0 then
    local myver = math.floor(GetClientInfo():GetClientVersion() / 256)
    for key, value in ipairs(tempLately) do
      local tmp = data[tostring(value.uin)]
      if tmp then
        value.is_online = tmp.status and 1 or 0
        value.is_ingame = tmp.gamestatus == "ingame" and 1 or 0
        if "number" == type(tmp.cltversion) then
          value.version_match = myver == math.floor(tmp.cltversion / 256) and 1 or 0
        end
      end
    end
  end
  self:SortLatelyDatas(tempLately, true)
end

function TeamupFriendlistModel:SortLatelyDatas(tempLately, notify)
  self.data[self.define.tab.lately] = {}
  local sortRule1 = {
    {key = "is_online", revert = true},
    {key = "is_ingame", revert = false},
    {
      key = "version_match",
      revert = true
    },
    {key = "time", revert = true}
  }
  self:CommonSort(tempLately, sortRule1)
  for index = 1, #tempLately do
    if tempLately[index] then
      table.insert(self.data[self.define.tab.lately], tempLately[index])
    end
  end
  if notify and GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist") then
    GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist"):LatelyFriendChanged()
  end
end

function TeamupFriendlistModel:GetData()
  return self.data
end

function TeamupFriendlistModel:GetDatas()
  local guideServer = GetInst("TeamupGuideService")
  if (guideServer:TryGuide(guideServer.def_Step.Step_Invite) or guideServer:IsGuideStep(guideServer.def_Step.Step_Start)) and #self.data[self.data.tabType] == 0 then
    self.data[self.data.tabType][1] = self.data[self.data.tabType][0]
  end
  local datas = copy_table(self.data[self.data.tabType])
  ListSortVip(datas)
  return datas
end

function TeamupFriendlistModel:GetType()
  return self.data.tabType
end

function TeamupFriendlistModel:SetType(type)
  self.data.tabType = type
end

function TeamupFriendlistModel:GetExpand()
  return self.data.isExpand
end

function TeamupFriendlistModel:SetExpand(type)
  local guideServer = GetInst("TeamupGuideService")
  if guideServer:TryGuide(guideServer.def_Step.Step_Invite, nil, true) then
    type = true
  end
  self.data.isExpand = type
end

function TeamupFriendlistModel:SetFriendInviteTickInfo(countDownTime, timeStamp)
  self.data.inviteCountDownTime = countDownTime
  self.data.inviteTimeStamp = timeStamp
end

function TeamupFriendlistModel:SetInvitedUin(uin)
  self.data.inviteCountDownTime[uin] = 60
  self.data.inviteTimeStamp[uin] = os.time() + 60
end

function TeamupFriendlistModel:ClearCountDown()
  self.data.inviteCountDownTime = {}
  self.data.inviteTimeStamp = {}
end

function TeamupFriendlistModel:UpdateCountDown()
  for key, value in pairs(self.data.inviteTimeStamp) do
    local lefttime = value - os.time()
    if lefttime <= 0 then
      self.data.inviteCountDownTime[key] = nil
      self.data.inviteTimeStamp[key] = nil
    else
      self.data.inviteCountDownTime[key] = lefttime
    end
  end
end

function TeamupFriendlistModel:GetInviteCountDownTime()
  return self.data.inviteCountDownTime
end
