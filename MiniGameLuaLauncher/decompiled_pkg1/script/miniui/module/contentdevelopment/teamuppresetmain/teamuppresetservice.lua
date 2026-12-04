local TeamupPreSetService = Class("TeamupPreSetService")
local instance

function TeamupPreSetService:GetInst()
  if instance == nil then
    instance = ClassList.TeamupPreSetService.instance()
  end
  return instance
end

function TeamupPreSetService:Init()
  self.teamListData = {}
  self.searchTeamData = nil
end

function TeamupPreSetService:ReqTeamupTeamList()
  local act = "team_list"
  self.teamListData = {}
  local gid = gen_gid()
  local loopTag = "file:TeamupPreSetService - func:ReqTeamupTeamList " .. gid
  print(loopTag)
  ShowLoadLoopFrame(true, loopTag)
  
  local function leaderInfosCallback(ret)
    print("file:TeamupPreSetService - func:ReqTeamupTeamList - leaderInfosCallback--", ret)
    if ret and 0 < #ret then
      for j, val in ipairs(self.teamListData) do
        local count = 0
        for i, value in ipairs(ret) do
          local uin = value.uin .. ""
          if uin == val.dataLeaderUin then
            if value.profile and value.profile.RoleInfo and value.profile.RoleInfo.NickName then
              val.dataLeaderName = value.profile.RoleInfo.NickName
              val.dataLeaderGender = value.profile.gender or 0
            else
              print("--TeamupPreSetService:leaderInfosCallback--\233\152\159\228\188\141\229\136\151\232\161\168--\233\152\159\233\149\191\228\191\161\230\129\175\230\156\170\230\137\190\229\136\176\239\188\140\230\149\176\230\141\174\229\176\134\232\162\171\229\137\148\233\153\164---", val.dataLeaderUin)
              table.remove(self.teamListData, j)
            end
            t_exhibition.setRetToPoolByUin(value, value.uin)
            break
          else
            count = count + 1
          end
        end
        if count >= #ret then
          print("--TeamupPreSetService:leaderInfosCallback--\233\152\159\228\188\141\229\136\151\232\161\168--\233\152\159\233\149\191\228\191\161\230\129\175\230\156\170\230\137\190\229\136\176\239\188\140\230\149\176\230\141\174\229\176\134\232\162\171\229\137\148\233\153\164---", val.dataLeaderUin)
          table.remove(self.teamListData, j)
        end
      end
    else
      self.teamListData = {}
    end
    HideLoadLoopFrameByTag(loopTag)
    if GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain") and GetInst("MiniUIManager"):IsShown("TeamupPreSetMain") then
      GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain"):refreshTeamList(self.teamListData)
    end
  end
  
  local function reqResultCallback(ret)
    print("file:TeamupPreSetService - func:ReqTeamupTeamList - reqResultCallback--", ret)
    if ret then
      if ret.code == ErrorCode.OK then
        local uins = {}
        if ret.data then
          if #ret.data == 0 then
            if GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain") and GetInst("MiniUIManager"):IsShown("TeamupPreSetMain") then
              GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain"):refreshTeamList(self.teamListData)
            end
            HideLoadLoopFrameByTag(loopTag)
          else
            for key, val in ipairs(ret.data) do
              local teamInfo = {
                dataTeamId = val.id,
                dataTeamName = val.team_name,
                dataLeaderUin = val.leader_uin,
                dataCurNum = val.team_number,
                dataAllNum = val.member_max,
                dataMemberUins = val.member_uins or {},
                dataLabelName = val.labelname,
                dataWorldType = val.worldtype,
                dataLabel = val.label,
                dataLeaderName = "",
                dataLeaderGender = 0
              }
              table.insert(self.teamListData, teamInfo)
              table.insert(uins, val.leader_uin)
            end
            self:ReqTeamupLeadersInfoList(uins, leaderInfosCallback)
          end
        end
      else
        ShowGameTips(ret.msg)
        HideLoadLoopFrameByTag(loopTag)
      end
    else
      if GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain") and GetInst("MiniUIManager"):IsShown("TeamupPreSetMain") then
        GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain"):refreshTeamList(self.teamListData)
      end
      HideLoadLoopFrameByTag(loopTag)
    end
  end
  
  ns_http.func.rpc(self:getRequireUrl(act, param), reqResultCallback)
end

function TeamupPreSetService:ReqSearchTeamList(param)
  local act = "team_search"
  self.searchTeamData = nil
  local gid = gen_gid()
  local loopTag = "file:TeamupPreSetService - func:ReqSearchTeamList " .. gid
  ShowLoadLoopFrame(true, loopTag)
  
  local function leaderInfosCallback(ret)
    if ret and #ret == 1 and self.searchTeamData then
      for i, value in ipairs(ret) do
        if value.uin == self.searchTeamData.dataLeaderUin then
          if value.profile and value.profile.RoleInfo and value.profile.RoleInfo.NickName then
            self.searchTeamData.dataLeaderName = value.profile.RoleInfo.NickName
            self.searchTeamData.dataLeaderGender = value.gender or 0
          else
            print("--TeamupPreSetService:ReqSearchTeamList--\230\144\156\231\180\162\229\136\151\232\161\168--\233\152\159\233\149\191\228\191\161\230\129\175\230\156\170\230\137\190\229\136\176\239\188\140\230\149\176\230\141\174\229\176\134\232\162\171\229\137\148\233\153\164---", val.dataLeaderUin)
          end
        end
      end
      if GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain") and GetInst("MiniUIManager"):IsShown("TeamupPreSetMain") then
        GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain"):refreshSearchTeamList(self.searchTeamData)
      end
    end
    HideLoadLoopFrameByTag(loopTag)
  end
  
  local function reqResultCallback(ret)
    if ret then
      if ret.code == ErrorCode.OK then
        local uins = {}
        if ret.data == nil then
          if GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain") and GetInst("MiniUIManager"):IsShown("TeamupPreSetMain") then
            GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain"):refreshSearchTeamList()
          end
          HideLoadLoopFrameByTag(loopTag)
        else
          local teamInfo = {
            dataTeamId = ret.data.id,
            dataTeamName = ret.data.team_name,
            dataLeaderUin = ret.data.leader_uin,
            dataCurNum = ret.data.team_number,
            dataAllNum = ret.data.member_max,
            dataMemberUins = ret.data.member_uins or {},
            dataLabelName = ret.data.labelname,
            dataWorldType = ret.data.worldtype,
            dataLabel = ret.data.label,
            dataLeaderName = "",
            dataLeaderGender = 0
          }
          self.searchTeamData = teamInfo
          table.insert(uins, ret.data.leader_uin)
          self:ReqTeamupLeadersInfoList(uins, leaderInfosCallback)
        end
      else
        ShowGameTips(ret.msg)
        HideLoadLoopFrameByTag(loopTag)
      end
    else
      if GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain") and GetInst("MiniUIManager"):IsShown("TeamupPreSetMain") then
        GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain"):refreshSearchTeamList()
      end
      HideLoadLoopFrameByTag(loopTag)
    end
  end
  
  ns_http.func.rpc(self:getRequireUrl(act, param), reqResultCallback)
end

function TeamupPreSetService:IsCreateReqing()
  if self.lastCreateReqTime then
    return os.time() - self.lastCreateReqTime < 3
  end
  return false
end

function TeamupPreSetService:ReqCreateTeamSync(param, inviteUin, afterCb, httpCb)
  local act = "team_create"
  local gid = gen_gid()
  local loopTag = "file:TeamupPreSetService - func:ReqCreateTeamSync " .. gid
  ShowLoadLoopFrame(true, loopTag)
  GetInst("TeamupService"):SetReqAct(act)
  
  local function callback(ret)
    self.lastCreateReqTime = nil
    local teamid
    if ret then
      local teamServer = GetInst("TeamupService")
      if ret.code == ErrorCode.OK then
        if ret.data and ret.data.id then
          local st2 = 2
          if inviteUin then
            st2 = 1
          end
          standReportEvent("1008", "TEAM_SETTINGS", "TeamCreatButton", "team_creat", {
            standby1 = ret.data.id,
            standby2 = st2,
            standby3 = inviteUin or 0
          })
          local teamupSer = GetInst("TeamupService")
          if teamupSer and inviteUin then
            teamupSer:ClearInvitedUins()
            teamupSer:PushInvitedUin(inviteUin)
          end
          if teamupSer then
            teamupSer:ClearCreateAfterCbs()
            teamupSer:PushCreateAfterCb(afterCb)
          end
          teamid = ret.data.id
          GetInst("SocialHallDataMgr"):JoinTeamFinish(true)
        end
      else
        ShowGameTipsWithoutFilter(ret.msg)
        if ret.code == 1035 and teamServer then
          teamServer:backToTeam()
        end
      end
      HideLoadLoopFrameByTag(loopTag)
    end
    if httpCb then
      httpCb(teamid)
    end
  end
  
  if param then
    param.havepurview = GetInst("TeamVocieManage"):HavePurviewNum()
  end
  self.lastCreateReqTime = os.time()
  ns_http.func.rpc(self:getRequireUrl(act, param), callback)
end

function TeamupPreSetService:ReqTeamInfoUpdate(param, cb)
  local act = "team_info_update"
  local gid = gen_gid()
  local loopTag = "file:TeamupPreSetService - func:ReqCreateTeamSync " .. gid
  ShowLoadLoopFrame(true, loopTag)
  GetInst("TeamupService"):SetReqAct(act)
  
  local function callback(ret, userData)
    if ret then
      print("lwtaoP ReqTeamInfoUpdate ", ret, userData)
      if ret.code == ErrorCode.OK then
        local teamupSer = GetInst("TeamupService")
        if teamupSer and userData then
          teamupSer:SetTeamMemberMaxNum(userData.member_max)
          teamupSer:SetTeamIsPrivate(userData.is_private)
        end
        if cb then
          cb()
        end
      else
        ShowGameTipsWithoutFilter(ret.msg)
      end
      HideLoadLoopFrameByTag(loopTag)
    end
  end
  
  ns_http.func.rpc(self:getRequireUrl(act, param), callback, param)
end

function TeamupPreSetService:ReqJoinTeamSync(param, type, from, call)
  local act = "team_join"
  local gid = gen_gid()
  local loopTag = "file:TeamupPreSetService - func:ReqJoinTeamSync " .. gid
  ShowLoadLoopFrame(true, loopTag)
  
  local function callback(ret, data)
    if ret then
      local teamServer = GetInst("TeamupService")
      if ret and ret.code == ErrorCode.OK then
        if ret.data and ret.data.leader_uin and ret.data.team_id then
          if type == 1 then
            standReportEvent("1007", "TEAM_LIST", "TeamCard", "team_join", {
              standby1 = ret.data.leader_uin,
              standby2 = ret.data.team_id
            })
          elseif type == 2 then
            standReportEvent("1007", "SEARCH_RESULT", "TeamCard", "team_join", {
              standby1 = ret.data.leader_uin,
              standby2 = ret.data.team_id
            })
          end
          if from and from == 1 then
            standReportEvent("31", "FRIEND_FRIEND_CONTENT", "TeamFollowButton", "success", {
              standby1 = "\229\165\189\229\143\139\231\187\132\233\152\159\232\183\159\233\154\143\230\136\144\229\138\159",
              standby2 = ret.data.team_id
            })
          end
        end
        if from and from == 3 and teamServer then
          teamServer:backToTeam()
        end
        GetInst("SocialHallDataMgr"):JoinTeamFinish(true)
      else
        ShowGameTipsWithoutFilter(ret.msg)
        if ret.code == 1035 and teamServer then
          teamServer:backToTeam()
        end
        if from and from == 1 and data and data.teamId then
          standReportEvent("31", "FRIEND_FRIEND_CONTENT", "TeamFollowButton", "failed", {
            standby1 = "\229\165\189\229\143\139\231\187\132\233\152\159\232\183\159\233\154\143\229\164\177\232\180\165",
            standby2 = data.teamId,
            standby3 = ret.msg
          })
        end
      end
      HideLoadLoopFrameByTag(loopTag)
    end
  end
  
  if param then
    param.havepurview = GetInst("TeamVocieManage"):HavePurviewNum()
  end
  MiniLog("hx data req", TableToStr(param))
  GetInst("TeamupService"):SetReqAct(act)
  ns_http.func.rpc(self:getRequireUrl(act, param), callback, {
    teamId = param.team_id
  })
end

function TeamupPreSetService:ReqTeamupLeadersInfoList(uins, callback)
  if uins == nil or type(uins) ~= "table" or #uins == 0 then
    return
  end
  local uinlist = table.concat(uins, ",")
  local myuin = AccountManager:getUin()
  local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(myuin)
  ns_http.func.rpc(url, callback)
end

function TeamupPreSetService:getRequireUrl(act, param)
  local web = g_http_root .. "miniw/team"
  local url = string.format("%s?act=%s&from=2", web, act or "")
  local s2, s2t, s2tpure = get_login_sign()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local now_ = os.time()
  local md5 = gFunc_getmd5(now_ .. s2 .. uin_)
  url = url .. "&auth=" .. md5 .. "&s2t=" .. s2tpure .. "&ct=" .. now_
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. ns_http.func.url_encode(value)
    end
  end
  print("[TeamupPreSetService:getRequireUrl] url:", url)
  return url
end

function TeamupPreSetService:openTeamupPreSet()
  UIPackage:addPackage("miniui/miniworld/common")
  GetInst("MiniUIManager"):OpenUI("TeamupPreSetMain", "miniui/miniworld/TeamupPreSet", "TeamupPreSetMainAutoGen")
end

function TeamupPreSetService:closeTeamupPreSet()
  GetInst("MiniUIManager"):CloseUI("TeamupPreSetMainAutoGen")
end

function TeamupPreSetService:ReqTeamCodeSync(param, click_callback)
  local act = "team_code"
  local gid = gen_gid()
  local loopTag = "file:TeamupPreSetService - func:ReqTeamCodeSync " .. gid
  ShowLoadLoopFrame(true, loopTag)
  GetInst("TeamupService"):SetReqAct(act)
  
  local function callback(ret)
    if ret then
      if ret.code == ErrorCode.OK then
        if click_callback then
          click_callback()
        end
        if ret.data and ret.data.resultact == "create" then
          standReportEvent("1007", "FACE_TO_FACE_TEAM", "InputCompleted", "success", {
            standby1 = param.teamcode
          })
          if ret.data and ret.data.id then
            standReportEvent("1007", "FACE_TO_FACE_TEAM", "InputCompleted", "team_creat", {
              standby1 = ret.data.id
            })
          end
        elseif ret.data and ret.data.resultact == "join" and ret.data and ret.data.team_id then
          standReportEvent("1007", "FACE_TO_FACE_TEAM", "InputCompleted", "team_join", {
            standby1 = ret.data.team_id
          })
        end
      else
        if ret.code then
          standReportEvent("1007", "FACE_TO_FACE_TEAM", "InputCompleted", "failed", {
            standby1 = ret.code
          })
        end
        ShowGameTipsWithoutFilter(ret.msg)
        if ret.code == 1035 then
          local teamServer = GetInst("TeamupService")
          if teamServer then
            if click_callback then
              click_callback()
            end
            teamServer:backToTeam()
          end
        end
      end
      HideLoadLoopFrameByTag(loopTag)
    end
  end
  
  ns_http.func.rpc(self:getRequireUrl(act, param), callback)
end

function TeamupPreSetService:ReqTeamReback()
  local act = "team_reback"
  GetInst("TeamupService"):SetReqAct(act)
  local url = self:getRequireUrl(act)
  print("lwtaoP ReqTeamReback = ", url)
  ns_http.func.rpc(url)
end

function TeamupPreSetService:UpdatePreSetTeamList(info)
  if not info then
    return
  end
  print("lwtaop UpdatePreSetTeamList = ", info)
  if GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain") and GetInst("MiniUIManager"):IsShown("TeamupPreSetMain") then
    GetInst("MiniUIManager"):GetCtrl("TeamupPreSetMain"):UpdateTeamList(info)
  end
end

TeamupPreSetService.autoBatchReqProfileCache = {
  nextTicker = nil,
  waitListNum = 0,
  waitList = {},
  workingList = {}
}

function TeamupPreSetService:AutoBatchReqProfile(uin, callBack, userdata, force)
  if not uin then
    return
  end
  if not force then
    local profile = t_exhibition.getRetFromPool(uin)
    if profile then
      callBack(profile, userdata)
      return
    end
  end
  local cbInfo = {callBack = callBack, userdata = userdata}
  if self.autoBatchReqProfileCache.workingList[uin] then
    table.insert(self.autoBatchReqProfileCache.workingList[uin], cbInfo)
    return
  end
  if not self.autoBatchReqProfileCache.waitList[uin] then
    self.autoBatchReqProfileCache.waitList[uin] = {}
    self.autoBatchReqProfileCache.waitListNum = self.autoBatchReqProfileCache.waitListNum + 1
  end
  table.insert(self.autoBatchReqProfileCache.waitList[uin], cbInfo)
  self:TickAutoBatchReqProfile()
end

function TeamupPreSetService:TickAutoBatchReqProfile()
  if self.autoBatchReqProfileCache.waitListNum <= 0 then
    return
  end
  if self.autoBatchReqProfileCache.waitListNum >= 20 then
    self:WorkBatchReqProfile()
  elseif not self.autoBatchReqProfileCache.nextTicker then
    self.autoBatchReqProfileCache.nextTicker = threadpool:delay(0.1, function()
      self.autoBatchReqProfileCache.nextTicker = nil
      self:WorkBatchReqProfile()
    end)
  end
end

function TeamupPreSetService:WorkBatchReqProfile()
  local waitList = self.autoBatchReqProfileCache.waitList
  local waitListNum = self.autoBatchReqProfileCache.waitListNum
  self.autoBatchReqProfileCache.waitList = {}
  self.autoBatchReqProfileCache.waitListNum = 0
  if waitListNum <= 0 then
    return
  end
  local uins = {}
  for k_uin, v_callbacks in pairs(waitList) do
    table.insert(uins, k_uin)
    self.autoBatchReqProfileCache.workingList[k_uin] = v_callbacks
  end
  
  local function func()
    print("lwtaoP req profile ", uins)
    self:ReqTeamupLeadersInfoList(uins, function(ret)
      if ret and 0 < #ret then
        for i, value in ipairs(ret) do
          t_exhibition.setRetToPoolByUin(value, value.uin)
        end
      end
      for index, uin in ipairs(uins) do
        local data = self.autoBatchReqProfileCache.workingList[uin]
        self.autoBatchReqProfileCache.workingList[uin] = nil
        if data then
          local profile = t_exhibition.getRetFromPool(uin)
          for index, cbInfo in ipairs(data) do
            if "function" == type(cbInfo.callBack) then
              SafeCallFunc(cbInfo.callBack, profile, cbInfo.userdata)
            end
          end
        end
      end
    end)
  end
  
  if threadpool.running then
    func()
  else
    threadpool:work(func)
  end
end

function TeamupPreSetService:SetAutoClickCreatTeam(bAuto)
  self.autoClick = bAuto
end

function TeamupPreSetService:GetAutoClickCreatTeam()
  local current = self.autoClick
  self:SetAutoClickCreatTeam(false)
  return current
end
