local CloudVipKickoffDataMgr = Class("CloudVipKickoffDataMgr")
local instance

function CloudVipKickoffDataMgr:GetInst()
  if instance == nil then
    instance = ClassList.CloudVipKickoffDataMgr.instance()
  end
  return instance
end

function CloudVipKickoffDataMgr:Init()
  self.resultCode = {
    OK = 0,
    NOT_VIP = 1,
    TIMES_LIMIT = 2,
    VOTE_START = 3,
    NUM_LIMIT = 4,
    CD_LIMIT = 5,
    LEAVE = 6
  }
  self.minPlayerNum = 3
  self.countDownTime = 60
end

function CloudVipKickoffDataMgr:Reset()
end

function ReqCloudKickOffServerData()
  local bNeedWaiting = true
  local code = 0
  local ret
  local gid = gen_gid()
  local timeout = 6
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "kickout_get_data"
  }
  
  local function callback(_ret)
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, callback, nil, nil, true, true)
  if bNeedWaiting then
    code = threadpool:wait(gid, timeout)
  end
  return ret
end

function ReqCloudKickOffStartKickPlayer()
  local bNeedWaiting = true
  local code = 0
  local ret
  local gid = gen_gid()
  local timeout = 6
  local url = g_http_root .. "/miniw/business?"
  local reqParams = {
    act = "kickout_record_data"
  }
  
  local function callback(_ret)
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, callback, nil, nil, true, true)
  if bNeedWaiting then
    code = threadpool:wait(gid, timeout)
  end
  return ret
end

function CloudVipKickoffDataMgr:OnPlayerLeave(uin)
  self:CheckVoteEnd()
end

function CloudVipKickoffDataMgr:InitServerData(refresh)
  if not self.serverData or refresh then
    local ret = ReqCloudKickOffServerData()
    self.uin = AccountManager:getUin()
    if ret.ret == 0 then
      self.serverData = ret.data
    end
  end
end

function CloudVipKickoffDataMgr:GetBirefInfo(uin)
  local num = ClientCurGame:getNumPlayerBriefInfo()
  local info
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if uin == briefInfo.uin then
      info = briefInfo
    end
  end
  local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  if myBriefInfo and myBriefInfo.uin == uin then
    info = myBriefInfo
  end
  return info
end

function CloudVipKickoffDataMgr:findBirefInfo(uin)
  local info = ClientCurGame:findPlayerInfoByUin(uin)
  return info
end

function CloudVipKickoffDataMgr:CanVote(uin)
  local info = self:findBirefInfo(uin)
  if not info then
    return self.resultCode.LEAVE
  end
  local num = ClientCurGame:getNumPlayerBriefInfo() + 1
  if num < self.minPlayerNum then
    return self.resultCode.NUM_LIMIT
  end
  if self.start then
    return self.resultCode.VOTE_START
  end
  if not self.serverData then
    local ret = ReqCloudKickOffServerData()
    if ret.ret == 0 then
      self.serverData = ret.data
    else
      return -1
    end
  end
  if not GetInst("MembersSysMgr"):IsMember() then
    return self.resultCode.NOT_VIP
  end
  if self.lastStartVoteTime and getServerTime() - self.lastStartVoteTime < self.serverData.kick_CD then
    return self.resultCode.CD_LIMIT
  end
  if 0 >= self.serverData.left_times then
    return self.resultCode.TIMES_LIMIT
  end
  self.lastStartVoteTime = getServerTime()
  return self.resultCode.OK
end

function CloudVipKickoffDataMgr:GetMinVoteNum()
  return self.minVoteNum or 0
end

function CloudVipKickoffDataMgr:GetCurVoteNum()
  return self.curVoteNum or 0
end

function CloudVipKickoffDataMgr:RequestVote(voteResult)
  local content = {}
  content.voteResult = voteResult
  content.sender = AccountManager:getUin()
  self.haveVote = true
  SandboxLuaMsg.sendToHost(SANDBOX_LUAMSG_NAME.ROOM.VOTE_KICK_OFF_PLAYER_TOHOST, content)
  GetInst("MiniUIManager"):CloseUI("Comp_chat02AutoGen")
  GetInst("MiniUIManager"):CloseUI("Comp_Game01AutoGen")
end

function CloudVipKickoffDataMgr:RequestStartVote(uin)
  local ret = ReqCloudKickOffStartKickPlayer()
  if ret.ret == 0 then
    self.serverData = ret.data
  else
    ShowGameTipsWithoutFilter(GetS(ret.ret))
    return
  end
  local content = {}
  content.uin = uin
  content.sender = AccountManager:getUin()
  content.appid = AccountManager.account.Account.ApiID
  content.ip = AccountManager:get_outer_ip_and_delay() or "0.0.0.0"
  content.roomid = GetCurrentCSRoomId()
  SandboxLuaMsg.sendToHost(SANDBOX_LUAMSG_NAME.ROOM.VOTE_KICK_OFF_PLAYER_START_TOHOST, content)
end

function CloudVipKickoffDataMgr:End()
  self.start = false
end

function CloudVipKickoffDataMgr:CheckVoteEnd()
  local voteNum = #self.roomPlayer
  local num = ClientCurGame:getNumPlayerBriefInfo()
  if num < self.minPlayerNum then
    self:Report(false)
    self:End()
    return
  end
  local briefInfo = self:findBirefInfo(self.kickUin)
  if not briefInfo then
    self:Report(false)
    self:End()
    return
  end
  local cnt = 0
  for k, v in pairs(self.vote) do
    cnt = cnt + 1
  end
  if cnt >= math.ceil(#self.roomPlayer / 2) then
    self:BroastResult(true)
  end
end

function CloudVipKickoffDataMgr:OnRoomUIShow()
  if self.kickUin == AccountManager:getUin() then
    return
  end
  if self.start then
    if self.startUin == AccountManager:getUin() then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/MINI_Membership_privileges"
      })
      GetInst("MiniUIManager"):OpenUI("Comp_chat01", "miniui/miniworld/MINI_Membership_privileges", "Comp_chat01AutoGen", {
        kickUin = self.kickUin,
        startVoteUin = self.startUin
      })
    else
      if self.haveVote then
        return
      end
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/MINI_Membership_privileges"
      })
      GetInst("MiniUIManager"):OpenUI("Comp_chat02", "miniui/miniworld/MINI_Membership_privileges", "Comp_chat02AutoGen", {
        kickUin = self.kickUin,
        startVoteUin = self.startUin
      })
    end
  end
end

function CloudVipKickoffDataMgr:OnRoomUIHide()
  GetInst("MiniUIManager"):CloseUI("Comp_chat02AutoGen")
  GetInst("MiniUIManager"):CloseUI("Comp_chat01AutoGen")
end

function CloudVipKickoffDataMgr:OnClientReceiveVoteRequest(content)
  local num = ClientCurGame:getNumPlayerBriefInfo() + 1
  if num < self.minPlayerNum then
    return
  end
  local find = 0
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if briefInfo then
      if content.kickUin == briefInfo.uin then
        find = find + 1
      end
      if content.startVoteUin == briefInfo.uin then
        find = find + 1
      end
    end
  end
  local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  if myBriefInfo then
    if myBriefInfo.uin == content.kickUin then
      find = find + 1
    end
    if myBriefInfo.uin == content.startVoteUin then
      find = find + 1
    end
  end
  if find ~= 2 then
    return
  end
  self.start = true
  self.startUin = content.startVoteUin
  self.kickUin = content.kickUin
  self.restTime = self.countDownTime
  self.minVoteNum = content.minVoteNum
  self.curVoteNum = 1
  threadpool:work(function()
    while true do
      if self.restTime <= 0 then
        self.start = false
        return
      end
      threadpool:wait(1)
      if not self.start then
        return
      end
      self.restTime = self.restTime - 1
    end
  end)
  self.vote = {}
  self.vote[self.startUin] = 1
  if content.kickUin == AccountManager:getUin() then
    return
  end
  if getglobal("RoomUIFrame"):IsShown() then
    if content.startVoteUin == AccountManager:getUin() then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/MINI_Membership_privileges"
      })
      GetInst("MiniUIManager"):OpenUI("Comp_chat01", "miniui/miniworld/MINI_Membership_privileges", "Comp_chat01AutoGen", {
        kickUin = content.kickUin,
        startVoteUin = content.startVoteUin
      })
    else
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/MINI_Membership_privileges"
      })
      GetInst("MiniUIManager"):OpenUI("Comp_chat02", "miniui/miniworld/MINI_Membership_privileges", "Comp_chat02AutoGen", {
        kickUin = content.kickUin,
        startVoteUin = content.startVoteUin
      })
    end
  end
  if content.startVoteUin == AccountManager:getUin() then
    return
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/MINI_Membership_privileges"
    })
    GetInst("MiniUIManager"):OpenUI("Comp_Game01", "miniui/miniworld/MINI_Membership_privileges", "Comp_Game01AutoGen", {
      kickUin = content.kickUin,
      startVoteUin = content.startVoteUin,
      disableOperateUI = true
    })
  end
end

function CloudVipKickoffDataMgr:OnClientReceiveOtherVoteRequest(content)
  if not self.start then
    return
  end
  self.curVoteNum = content.curVoteNum
end

function CloudVipKickoffDataMgr:OnClientReceiveVoteEnd(content)
  self.start = false
  self.haveVote = false
  local kickInfo = self:GetBirefInfo(content.kickUin)
  GetInst("MiniUIManager"):CloseUI("Comp_chat01AutoGen")
  if not kickInfo then
    GetInst("MiniUIManager"):CloseUI("Comp_Game01AutoGen")
    GetInst("MiniUIManager"):CloseUI("Comp_chat02AutoGen")
    return
  end
  if content.voteResult then
    if AccountManager:getUin() == self.startUin then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/MINI_Membership_privileges"
      })
      GetInst("MiniUIManager"):OpenUI("Comp_chat01", "miniui/miniworld/MINI_Membership_privileges", "Comp_chat01AutoGen", {
        kickUin = self.kickUin,
        startVoteUin = self.startUin,
        voteResult = content.voteResult
      })
    end
    if AccountManager:getUin() == content.kickUin then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/MINI_Membership_privileges"
      })
      GetInst("MiniUIManager"):OpenUI("Comp_Game02", "miniui/miniworld/MINI_Membership_privileges", "Comp_Game02AutoGen", {disableOperateUI = true})
    else
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/MINI_Membership_privileges"
      })
      GetInst("MiniUIManager"):OpenUI("Comp_Game03", "miniui/miniworld/MINI_Membership_privileges", "Comp_Game03AutoGen", {
        disableOperateUI = true,
        kickName = kickInfo.nickname
      })
    end
  else
    GetInst("MiniUIManager"):CloseUI("Comp_Game01AutoGen")
    GetInst("MiniUIManager"):CloseUI("Comp_chat02AutoGen")
  end
end

function CloudVipKickoffDataMgr:OnReceiveStartVoteRequest(content)
  if self.start then
    return
  end
  self.roomPlayer = {}
  self.vote = {}
  self.abstain = {}
  self.kickUin = content.uin
  local num = ClientCurGame:getNumPlayerBriefInfo()
  if num < self.minPlayerNum then
    print(" CloudVipKickoffDataMgr:OnReceiveStartVoteRequest ", num)
    return
  end
  local find = false
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if briefInfo then
      table.insert(self.roomPlayer, briefInfo.uin)
      if content.uin == briefInfo.uin then
        find = true
      end
    end
  end
  if not find then
    return
  end
  self.start = true
  self.curVoteNum = 1
  self.vote[content.sender] = 1
  local sendContent = {}
  sendContent.kickUin = self.kickUin
  sendContent.startVoteUin = content.sender
  sendContent.minVoteNum = math.ceil(num / 2)
  self.startVoteUin = content.sender
  self.cnt = self.countDownTime
  SandboxLuaMsg.sendBroadCast(SANDBOX_LUAMSG_NAME.ROOM.VOTE_KICK_OFF_PLAYER_TOCLIENT, sendContent)
  threadpool:work(function()
    while true do
      threadpool:wait(1)
      local info = self:findBirefInfo(self.kickUin)
      if not self.start then
        return
      end
      if not info or self.cnt <= 0 then
        self:BroastResult(false)
        return
      end
      self.cnt = self.cnt - 1
    end
  end)
  self.reportInfo = {
    appid = content.appid,
    ip = content.ip,
    roomid = content.roomid
  }
end

function CloudVipKickoffDataMgr:OnReceiveVoteRequest(content)
  if not self.start then
    return
  end
  if self.vote[content.sender] then
    return
  end
  if content.voteResult == 1 then
    self.vote[content.sender] = 1
    self.curVoteNum = self.curVoteNum + 1
  end
  self:BroastOtherVote()
  self:CheckVoteEnd()
end

function CloudVipKickoffDataMgr:BroastResult(kick)
  self:Report(kick)
  local content = {}
  content.kickUin = self.kickUin
  content.voteResult = kick
  SandboxLuaMsg.sendBroadCast(SANDBOX_LUAMSG_NAME.ROOM.VOTE_KICK_OFF_PLAYER_END_TOCLIENT, content)
  if kick then
    local uin = self.kickUin
    threadpool:work(function()
      threadpool:wait(5)
      AccountManager:requestRoomKickPlayer(uin)
    end)
  end
  self:End()
end

function CloudVipKickoffDataMgr:BroastOtherVote()
  local content = {}
  content.curVoteNum = self.curVoteNum
  SandboxLuaMsg.sendBroadCast(SANDBOX_LUAMSG_NAME.ROOM.OTHER_VOTE_KICK_OFF_PLAYER_TOCLIENT, content)
end

function CloudVipKickoffDataMgr:Report(success)
  local info = self:findBirefInfo(self.startVoteUin)
  if not info then
    return
  end
  local t = {
    id = 0,
    uin = self.startVoteUin,
    ts = getServerTime(),
    language = info.lang,
    cltappid = info.apiid,
    appid = self.reportInfo.appid,
    ip = self.reportInfo.ip,
    mapid = WorldMgr:getFromWorldID(),
    roomid = self.reportInfo.roomid,
    success = success,
    version = LuaInterface:getCltVersion(),
    key = "cloudkickplayer"
  }
  ReportMgr:reportPostJson3(JSON:encode(t))
  ReportMgr:reportOnceImmediately()
end
