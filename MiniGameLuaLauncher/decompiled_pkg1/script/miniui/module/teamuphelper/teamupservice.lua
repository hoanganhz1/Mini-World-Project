local TeamupService = ClassEx("TeamupService")
local ONE_DAY_SECONDES = 300
local reqCmd = {
  team_get_detail = "team_get_detail",
  team_create = "team_create",
  team_invite = "team_invite",
  team_invite_resp = "team_invite_resp",
  team_kick = "team_kick",
  team_quit = "team_quit",
  team_chat = "team_chat",
  team_transfer_leader = "team_transfer_leader",
  team_set_map = "team_set_map",
  team_enter_map = "team_enter_map",
  team_unlock = "team_unlock",
  team_ready = "team_ready",
  team_invite_code = "team_invite_code",
  team_apply_invite_code = "team_apply_invite_code",
  team_recall = "team_recall",
  team_ping = "team_ping"
}
local pushCmd = {
  "team_invite",
  "team_invite_resp",
  "team_add",
  "team_kick",
  "team_quit",
  "team_sync",
  "team_chat",
  "team_transfer",
  "team_recall",
  "team_info_flush",
  "team_info_update"
}
local teamupData = {}
SandboxLua.eventDispatcher:CreateEvent(nil, "TeamUpService_DataChanged")
local uin2ActorBody = {}
local waitingInvitedUins = {}
local instance

function TeamupService:GetInst()
  if instance == nil then
    instance = ClassList.TeamupService:instance()
    instance:AfterInit()
  end
  instance:RegisterServiceListeners()
  return instance
end

function TeamupService:Init()
end

function TeamupService:AfterInit()
  self.define_msg = {}
  self.m_inviteCache = {}
  self.m_ServerPushMsgListener = {}
  self.data = {
    Profile = {}
  }
  self.def_teamMaxPlayer = 6
  self.m_cachePlayerProfiles = {}
  self.addteam_uin = 0
  self._lastOpAct = "outteam"
end

function TeamupService:OpenTeamupFrame(tips)
  local condition = not IsUIFrameShown("LoadingFrame")
  if not ClientCurGame then
    condition = false
  elseif ClientCurGame and ClientCurGame:isInGame() then
    if not (RoomInteractiveData and RoomInteractiveData.IsSocialHallRoom) or not RoomInteractiveData:IsSocialHallRoom() then
      condition = false
    elseif IsShowTakePhotoMode() then
      condition = false
    end
  end
  if condition and not GetInst("MiniUIManager"):IsShown("TeamupMain") then
    HideMiniLobby()
    HideLobby()
    if getglobal("Shop"):IsShown() then
      GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
    end
    if not ClientCurGame or not ClientCurGame:isInGame() then
      GetInst("UIManager"):HideAll()
      UIFrameMgr:hideAllFrame()
    end
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/Teamup",
      "miniui/miniworld/ChatBubble"
    })
    GetInst("MiniUIManager"):OpenUI("TeamupMain", "miniui/miniworld/Teamup", "TeamupMainAutoGen")
    ShowGameTips(tips)
  end
end

function TeamupService:GetNameFromUin(uin)
  for index, value in ipairs(friendservice.myfriends) do
    if value.uin == uin then
      return value.name
    end
  end
  if recentPlaymate and recentPlaymate.playersData then
    for index, value in pairs(recentPlaymate.playersData) do
      if value.uin == uin then
        return value.name
      end
    end
  end
  local profile = (self.m_cachePlayerProfiles[tostring(uin)] or {}).profile
  if profile and profile.RoleInfo then
    return profile.RoleInfo.NickName or "???"
  end
  profile = self:GetProfileByUin(uin)
  if profile and profile.RoleInfo then
    return profile.RoleInfo.NickName
  end
  return "???"
end

function TeamupService:IsLeader(uin)
  if self:IsInTeam(AccountManager:getUin()) then
    for _, data in ipairs(teamupData.members) do
      if uin == tonumber(data.uin) then
        if data.role == 1 then
          return true
        else
          return false
        end
      end
    end
  end
  return false
end

function TeamupService:IsFaceTeamup()
  if teamupData and teamupData.team_code and teamupData.team_code ~= "" then
    return true
  end
  return false
end

function TeamupService:IsInTeam(uin)
  if teamupData and teamupData.members and #teamupData.members > 0 then
    for _, data in ipairs(teamupData.members) do
      if uin == tonumber(data.uin) then
        return true
      end
    end
  end
end

function TeamupService:IsReady(uin)
  if teamupData and teamupData.members and #teamupData.members > 0 then
    for _, data in ipairs(teamupData.members) do
      if uin == tonumber(data.uin) then
        if data.state == 1 then
          return false
        else
          return true
        end
      end
    end
  end
end

function TeamupService:IsLock()
  if teamupData and teamupData.members and #teamupData.members > 0 then
    return teamupData.state == 2
  end
end

function TeamupService:IsTeamPlaying()
  if self:IsLock() then
    local playInfo = self:GetTeamMapInfo().playInfo
    if "table" == type(playInfo) and next(playInfo) then
      return true
    end
  end
  return false
end

function TeamupService:SetTeamPlaying(isPlaying, playInfo)
  local tmpRet = self:CheckTeamMapCanUse()
  if tmpRet then
    if isPlaying and playInfo then
      if playInfo.IsCloudServer then
        local mapInfo = {}
        self:SetSelectArchiveForCloudServer(self:GetTeamMapInfo().fromowid, playInfo, {})
      else
        self:SetSelectArchive(self:GetTeamMapInfo().worldid, playInfo)
      end
    elseif self:GetTeamMapInfo().playInfo ~= nil then
      if self:GetTeamMapInfo().IsCloudServer then
        self:SetSelectArchiveForCloudServer(self:GetTeamMapInfo().fromowid)
      else
        self:SetSelectArchive(self:GetTeamMapInfo().worldid)
      end
    end
  end
end

function TeamupService:IsMapReady()
  return teamupData and teamupData.map_id > 0
end

function TeamupService:GetMemberNum()
  if teamupData and teamupData.members then
    return #teamupData.members
  end
  return 0
end

function TeamupService:GetMembersUinList(exceptMe)
  local uinList = {}
  if teamupData and teamupData.members then
    for k, v in pairs(teamupData.members) do
      if not exceptMe or v.uin ~= AccountManager:getUin() then
        table.insert(uinList, v.uin)
      end
    end
  end
  return uinList
end

local curReqAct

function TeamupService:SetReqAct(act)
  curReqAct = act
end

function TeamupService:GetReqAct()
  return curReqAct
end

function TeamupService:GetTeamID()
  if teamupData and teamupData.id then
    return teamupData.id
  end
end

function TeamupService:GetLeaderUin()
  if teamupData and teamupData.members and type(teamupData.members) == "table" then
    for k, v in pairs(teamupData.members or {}) do
      if v.role == 1 then
        return v.uin
      end
    end
  end
  return 0
end

function TeamupService:GetTeamName()
  if teamupData then
    return teamupData.team_name or ""
  end
  return ""
end

function TeamupService:GetTeamMemberMaxNum()
  if teamupData then
    return tonumber(teamupData.member_max) or 6
  end
  return 6
end

function TeamupService:SetTeamMemberMaxNum(maxNum)
  if teamupData then
    teamupData.member_max = tonumber(maxNum) or 6
  end
end

function TeamupService:GetTeamMaxMemberIdx()
  local num = tonumber(self:GetTeamMemberMaxNum())
  local idx = num - 2
  if idx < 0 then
    idx = 0
  elseif 4 < idx then
    idx = 4
  end
  return idx
end

function TeamupService:GetRoleState(uin)
  if teamupData and teamupData.members and #teamupData.members > 0 then
    for _, data in ipairs(teamupData.members) do
      if uin == tonumber(data.uin) then
        return data.role, data.state
      end
    end
  end
  return nil
end

function TeamupService:GetTeamupMemersData()
  if teamupData and teamupData.members and #teamupData.members > 0 then
    return teamupData.members
  end
  return {}
end

function TeamupService:GetTeamupType()
  return teamupData.teamtype
end

function TeamupService:IsAllMemberReady()
  if self:IsInTeam(AccountManager:getUin()) then
    local allReady = true
    for _, data in ipairs(teamupData.members) do
      allReady = allReady and (data.role == 1 or data.state == 2)
    end
    return allReady
  end
  return false
end

function TeamupService:IsMemberReady(uin)
  if self:IsInTeam(AccountManager:getUin()) and uin and 0 < uin then
    local allReady = true
    for _, data in ipairs(teamupData.members) do
      if data.uin == uin then
        return data.state == 2
      end
    end
  end
  return false
end

function TeamupService:GetTeamMapInfo()
  if self:IsInTeam(AccountManager:getUin()) and teamupData.map_id and teamupData.map_id > 0 and teamupData.map_info and next(teamupData.map_info) then
    return self:GetTeamupData().map_info
  end
  return {}
end

local oldTeamData = {}

function TeamupService:SetTeamData(data)
  local oldIsInTeam = self:IsInTeam(AccountManager:getUin())
  teamupData = data
  local tips
  if "table" == type(teamupData) then
    local numKeysA = {
      id = 0,
      state = 0,
      map_id = 0
    }
    for key, _ in pairs(numKeysA) do
      if teamupData[key] then
        teamupData[key] = tonumber(teamupData[key])
      end
    end
    if "string" == type(teamupData.map_info) then
      local decodeTb = self:DecodeSelectMapInfo(teamupData.map_info)
      if 0 < teamupData.map_id then
        teamupData.map_info = decodeTb
      else
        teamupData.map_info = {
          gameTypeStr = decodeTb.gameTypeStr
        }
      end
    elseif "table" ~= type(teamupData.map_info) then
      teamupData.map_info = {}
    end
    if "string" == type(teamupData.members) then
      teamupData.members = JSON:decode(ns_http.func.base64_decode(teamupData.members))
    end
    teamupData.members = teamupData.members or {}
    local numKeysB = {
      uin = 0,
      role = 0,
      ts = 0,
      state = 0
    }
    for index, member in ipairs(teamupData.members) do
      for key, _ in pairs(member) do
        if member[key] then
          member[key] = tonumber(member[key])
        end
      end
    end
    local num = self.def_teamMaxPlayer
    if oldTeamData and oldTeamData.members then
      if num > #oldTeamData.members and num <= #teamupData.members then
        local context = MNSandbox.SandboxContext():SetData_Number("bopen", false)
        SandboxLua.eventDispatcher:Emit(nil, "teamup.friendlistexpand", context)
      elseif not (num <= #oldTeamData.members) or num > #teamupData.members then
      end
    end
    oldTeamData = teamupData
    if not oldIsInTeam and self:IsInTeam(AccountManager:getUin()) then
      if self:IsTeamPlaying() and not self:IsLeader(AccountManager:getUin()) then
        tips = GetS(26024)
      end
      SandboxLua.eventDispatcher:Emit(nil, "teamup.friendlistcleantime", MNSandbox.SandboxContext())
    end
  end
  if not self:IsInTeam(AccountManager:getUin()) then
    ReportTraceidMgr:popTraceid("team")
  else
    self:updateTeamNameData(data, true)
  end
  SafeCallFunc(function()
    SandboxLua.eventDispatcher:Emit(nil, "TeamUpService_DataChanged", MNSandbox.SandboxContext():SetData_Bool("oldIsInTeam", oldIsInTeam and true or false))
  end)
  self:doOplog(AccountManager:getUin())
  return tips
end

function TeamupService:RegisterServiceListeners()
  if self.__registed then
    return
  end
  if not AccountManager or type(AccountManager.service) ~= "table" then
    return
  end
  print("TeamupService RegisterServiceListeners")
  self.__registed = true
  local serviceSelf = self
  local lastLeaderUin, lastCmdType
  local teamAddIsSelf = false
  
  local function fnc(...)
    local ret = {
      ...
    }
    local data = ret[1]
    print("***teamup*** " .. AccountManager:getUin() .. " rev = " .. "data.type = " .. data.type, data, serviceSelf:GetReqAct())
    if data.type == "team_sync" then
      if data.members then
        data.members = JSON:decode(ns_http.func.base64_decode(data.members))
        if data.members then
          MiniLog("hx RegisterServiceListeners data ", TableToStr(data))
          local doOplogDelay
          if serviceSelf:GetReqAct() == reqCmd.team_create or serviceSelf:GetReqAct() == "team_join" or serviceSelf:GetReqAct() == "team_join" or lastCmdType == "team_add" and teamAddIsSelf then
            if data and data.team_name and data.team_name == "" then
              doOplogDelay = true
            else
              doOplogDelay = false
            end
          end
          local pre_team_name = serviceSelf:GetTeamName()
          local tips = serviceSelf:SetTeamData(data, doOplogDelay)
          print("***teamup*** ", tips)
          for _, v in ipairs(teamupData.members) do
            if v.role == 1 then
              lastLeaderUin = v.uin
              break
            end
          end
          serviceSelf:UpdateUinActorBody()
          if serviceSelf:GetReqAct() == reqCmd.team_create or serviceSelf:GetReqAct() == "team_code" or serviceSelf:GetReqAct() == "team_join" or lastCmdType == "team_add" and teamAddIsSelf then
            teamAddIsSelf = false
            if serviceSelf:GetReqAct() == reqCmd.team_create then
              serviceSelf:SetReqAct(nil)
              local uins = deep_copy_table(serviceSelf:GetInvitedUins())
              serviceSelf:ClearInvitedUins()
              if uins and 0 < #uins then
                for k, uin in pairs(uins) do
                  threadpool:work(function()
                    serviceSelf:reqTeamInvite(uin)
                    FriendMgr:SetFriendInvitedUin(uin)
                    if GetInst("MiniUIManager"):IsShown("TeamupFriendlist") then
                      GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist"):UpdateFriendInviteTickInfo()
                    end
                  end)
                end
              end
              local cbs = serviceSelf:GetCreateAfterCbs()
              serviceSelf:ClearCreateAfterCbs()
              if cbs and 0 < #cbs then
                for index, cb in ipairs(cbs) do
                  SafeCallFunc(cb, serviceSelf:GetTeamupData())
                end
              end
            end
            if not GetInst("MiniUIManager"):IsShown("TeamupMain") then
              serviceSelf:OpenTeamupFrame(tips)
            else
              ShowGameTips(tips)
            end
          else
            if GetInst("MiniUIManager"):IsShown("TeamupMain") then
              GetInst("MiniUIManager"):GetCtrl("TeamupMain"):UpdatePlayerMode()
            end
            if GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist") then
              GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist"):RefreshMap()
            end
          end
          if GetInst("MiniUIManager"):IsShown("TeamupMin") then
            GetInst("MiniUIManager"):GetCtrl("TeamupMin"):DoTeamupMinFrameUpdate()
          end
        end
        GetInst("TeamVocieManage"):SetCurentTeamSysn(data)
        if GetInst("MiniUIManager"):GetCtrl("OnlineFriend") then
          GetInst("MiniUIManager"):GetCtrl("OnlineFriend"):RefreshView(true)
        end
      end
      LuaGameEventTb.event(data.type, data)
    elseif data.type == "team_invite" then
      if 0 < g_CommonInviteData.teamInvite_notNotify_startTime and getServerTime() - g_CommonInviteData.teamInvite_notNotify_startTime < 300 then
        return
      end
      local friData = GetFriendDataByUin(tonumber(data.member), true)
      if friData and "string" == type(data.extra) and 0 < #data.extra then
        local str = self:DecryptStr(data.extra)
        local info = safe_string2table(str)
        if next(info) then
          local packageMsg = PackTeamInviteChatMsg(data.member, {
            InviteTime = info.time,
            Version = info.ver,
            CurPlayerNum = info.cpn,
            MaxPlayerNum = info.mpn,
            InviteRspUin = tonumber(data.member)
          })
          if packageMsg then
            OnFriendMsg(packageMsg)
          end
        end
      end
      t_exhibition:GetPlayerProfileByUin(tonumber(data.member), function(ret)
        if ret and ret.profile and next(ret.profile) then
          t_exhibition.setRetToPoolByUin(ret, uin)
          local profile = ret.profile
          if profile then
            local playerDesc = {
              nickName = "",
              frame = 1,
              model = 2,
              skinID = 0,
              hasAvatar = 0
            }
            playerDesc.frame = profile.head_frame_id or playerDesc.frame
            if profile.RoleInfo then
              playerDesc.model = profile.RoleInfo.Model or playerDesc.model
              playerDesc.skinID = profile.RoleInfo.SkinID or playerDesc.skinID
              playerDesc.hasAvatar = profile.RoleInfo.HasAvatar or playerDesc.hasAvatar
            end
            if playerDesc.model <= 0 then
              playerDesc.model = 2
            end
            if profile.RoleInfo then
              playerDesc.nickName = profile.RoleInfo.NickName or playerDesc.nickName
            end
            local actTeamInf = GetInst("ActTeamupInterface")
            local isActTeamupUIShow = false
            if data.teamtype and tonumber(data.teamtype) == 2 and actTeamInf then
              isActTeamupUIShow = actTeamInf:IsTeamupUIShow()
            end
            if not GetInst("MiniUIManager"):IsShown("TeamupMain") or not isActTeamupUIShow then
              local socialCondition = true
              if RoomInteractiveData:IsSocialHallRoom() and not GetInst("SocialHallDataMgr"):GetStrangeTeamInviteSwitch() and not IsMyFriend(tonumber(data.member)) then
                socialCondition = false
              end
              if not IsUIFrameShown("LoadingFrame") and socialCondition then
                local isShow = GetClientInfo():getGameData("InviteSwitch")
                if isShow == 1 then
                  local t_extend = {}
                  t_extend.uin = tonumber(data.member)
                  t_extend.teamid = data.id
                  local str = self:DecryptStr(data.extra)
                  local info = safe_string2table(str)
                  t_extend.PlayerNum = info.cpn
                  t_extend.PlayerMaxNum = info.mpn
                  t_extend.Version = info.ver
                  t_extend.playerDesc = playerDesc
                  t_extend.fromSocial = info.social
                  table.insert(g_CommonInviteData.msg, {
                    type = "InviteJoinTeam",
                    data = t_extend
                  })
                  if not GetInst("MiniUIManager"):IsShown("common_invite") then
                    GetInst("MiniUIManager"):AddPackage({
                      "miniui/miniworld/c_miniwork",
                      "miniui/miniworld/common_comp",
                      "miniui/miniworld/common"
                    })
                    GetInst("MiniUIManager"):OpenUI("common_invite", "miniui/miniworld/common_invite", "common_inviteAutoGen")
                  end
                end
              end
            end
          end
        end
      end, nil)
    elseif data.type == "team_add" then
      if data.member == tostring(AccountManager:getUin()) then
        if ClientCurGame and not ClientCurGame:isInGame() then
          teamAddIsSelf = true
        else
          teamAddIsSelf = true
        end
      end
      self.addteam_uin = tonumber(data.member)
      GetInst("TeamupChatDataManager"):TeamAdd(data.member)
      LuaGameEventTb.event(data.type, data)
    elseif data.type == "team_quit" then
      LuaGameEventTb.event(data.type, data)
      print("***teamup*** " .. "data.number= " .. tostring(data.number), data)
      if lastLeaderUin ~= data.leader and tonumber(data.leader) == AccountManager:getUin() then
        ShowGameTips(GetS(26029))
        if GetInst("MiniUIManager"):IsShown("TeamupMain") then
          GetInst("MiniUIManager"):GetCtrl("TeamupMain"):DoAfterBecomeLeader()
        end
      end
      GetInst("TeamupChatDataManager"):TeamQuit(data.member)
      self.addteam_uin = tonumber(data.member)
      if tonumber(data.member) == AccountManager:getUin() then
        serviceSelf:ClearInvitedUins()
      end
      if GetInst("MiniUIManager"):GetCtrl("OnlineFriend") then
        GetInst("MiniUIManager"):GetCtrl("OnlineFriend"):RefreshView(true)
      end
    elseif data.type == "team_transfer" then
      LuaGameEventTb.event(data.type, data)
      if tonumber(data.new_leader) == AccountManager:getUin() then
        ShowGameTips(GetS(26029))
        if GetInst("MiniUIManager"):IsShown("TeamupMain") then
          GetInst("MiniUIManager"):GetCtrl("TeamupMain"):DoAfterBecomeLeader()
        else
        end
      end
      GetInst("TeamupChatDataManager"):TeamTransfer(data.new_leader)
    elseif data.type == "team_kick" then
      if tonumber(data.member) == AccountManager:getUin() then
        GetInst("MiniUIManager"):CloseUI("TeamupMinAutoGen")
        GetInst("MiniUIManager"):CloseUI("TeamupMainAutoGen")
        MessageBox(4, GetS(26030), function(btn)
        end)
      end
      local context = MNSandbox.SandboxContext():SetData_Number("member", tonumber(data.member))
      SandboxLua.eventDispatcher:Emit(nil, "team_kick", context)
      if tonumber(data.member) == AccountManager:getUin() then
        local actTeamInf = GetInst("ActTeamupInterface")
        if not actTeamInf or not actTeamInf:IsInActTeam() then
          GetInst("TeamupPreSetService"):openTeamupPreSet()
        end
        serviceSelf:SetTeamData({})
      end
      GetInst("TeamupChatDataManager"):TeamKick(data.member)
    elseif data.type == "team_invite_resp" then
    elseif data.type == "team_chat" then
      local senderUin = tonumber(data.member)
      if not (senderUin and self:IsInTeam(senderUin)) or "string" ~= type(data.message) or 0 < #data.message then
      end
    elseif data.type == "team_recall" then
      if self:IsLeader(AccountManager:getUin()) then
        return
      end
      standReportEvent("1005", "RECALL_POPUP", "-", "view")
      standReportEvent("1005", "RECALL_POPUP", "Ignore", "view")
      standReportEvent("1005", "RECALL_POPUP", "Return", "view")
      local isMainShow = GetInst("MiniUIManager"):IsShown("TeamupMain")
      local actTeamInf = GetInst("ActTeamupInterface")
      if actTeamInf and data.teamtype and tonumber(data.teamtype) == 2 then
        isMainShow = actTeamInf:IsTeamupUIShow()
      end
      local str = isMainShow and GetS(26080) or GetS(26041)
      local boxtype = isMainShow and 59 or 57
      MessageBox(boxtype, str, function(btn)
        if btn == "right" then
          standReportEvent("1005", "RECALL_POPUP", "Return", "click")
          local teamServer = GetInst("TeamupService")
          if teamServer then
            teamServer:reqTeamDetail(function(bOk, ret)
              if bOk and ret.data then
                if isMainShow then
                  threadpool:work(function()
                    teamServer:reqTeamReadySync(true)
                    if actTeamInf and data.teamtype and tonumber(data.teamtype) == 2 then
                      actTeamInf:Ready(true, true)
                    end
                  end)
                end
                if GetInst("MiniUIManager"):IsShown("TeamupMain") then
                  GetInst("MiniUIManager"):CloseUI("TeamupArchiveSelectorAutoGen")
                elseif actTeamInf then
                  if not actTeamInf:IsTeamupUIShow() and not actTeamInf:OpenTeamupUI(data) then
                    teamServer:OpenTeamupFrame()
                  end
                else
                  teamServer:OpenTeamupFrame()
                end
              end
            end)
          end
        else
          standReportEvent("1005", "RECALL_POPUP", "Ignore", "click")
        end
      end)
    elseif data.type == "team_info_flush" then
      print("lwtaoP team_info_flush ", data)
      if teamupData and teamupData.id and teamupData.id == data.id and GetInst("MiniUIManager"):IsShown("TeamupMin") then
        GetInst("MiniUIManager"):GetCtrl("TeamupMin"):UpdateMemberDisplay()
      end
      local preSetService = GetInst("TeamupPreSetService")
      if preSetService then
        preSetService:UpdatePreSetTeamList(data)
      end
    elseif data.type == "team_info_update" then
      print("lwtaoP team_info_update ", data)
      serviceSelf:DoTeamInfoUpdate(data)
    end
    lastCmdType = data.type
  end
  
  for _, v in ipairs(pushCmd) do
    self:RegisterMsgListener(v, fnc)
  end
  AccountManager.service:listento("teamservice.notifyMember", function(...)
    self:SvrListenerNotifyMember(...)
  end)
end

function TeamupService:SvrListenerNotifyMember(_, info)
  if "table" == type(info) and next(info) then
    if "TeamInviteJoinRoom" == info.Type then
      self:DoMemberLinkRoom(info)
    elseif "TeamInviteJoinCloudRoom" == info.Type then
      self:DoMemberLinkCloudRoom(info)
    elseif "NotifyTips" == info.Type then
      local except = false
      if "table" == type(info.ExceptIds) then
        local myuin = AccountManager:getUin()
        for index, value in ipairs(info.ExceptIds) do
          if myuin == value then
            except = true
            break
          end
        end
      end
      if not except and info.Text then
        ShowGameTips(info.Text)
      end
    end
  end
end

function TeamupService:FuncHandler(obj, method, userData)
  if nil == userData then
    return function(...)
      return method(obj, ...)
    end
  else
    return function(...)
      return method(obj, userData, ...)
    end
  end
end

function TeamupService:RegisterMsgListener(msgCode, method, obj)
  if nil == msgCode then
  elseif "function" ~= type(method) then
  else
    if nil == self.m_ServerPushMsgListener[msgCode] then
      self.m_ServerPushMsgListener[msgCode] = {}
    end
    for index, value in ipairs(self.m_ServerPushMsgListener[msgCode]) do
      if value.method == method and value.obj == obj then
        return
      end
    end
    table.insert(self.m_ServerPushMsgListener[msgCode], {obj = obj, method = method})
  end
end

function TeamupService:UnRegisterMsgListener(msgCode, method, obj)
  if nil == msgCode then
  elseif "function" ~= type(method) then
  elseif nil == self.m_ServerPushMsgListener[msgCode] then
  else
    for index, value in ipairs(self.m_ServerPushMsgListener[msgCode]) do
      if value.method == method and value.obj == obj then
        table.remove(self.m_ServerPushMsgListener[msgCode], index)
        break
      end
    end
  end
end

function TeamupService:MsgHandler(msgCode, ...)
  if not self.m_ServerPushMsgListener[msgCode] then
    return
  end
  for index, value in ipairs(self.m_ServerPushMsgListener[msgCode]) do
    if value.method then
      if value.obj then
        value.method(value.obj, ...)
      else
        value.method(...)
      end
    end
  end
end

function TeamupService:EncryptStr(str)
  if "string" == type(str) and str ~= "" then
    return ns_http.func.base64_encode(XorEncrypt(ns_http.func.base64_encode(str)))
  end
  return ""
end

function TeamupService:HexStrToStr(hexStr)
  if "string" ~= type(hexStr) or hexStr == "" or hexStr:len() % 2 ~= 0 then
    return nil, "HexStrToStr invalid input type"
  end
  local str = ""
  for index = 1, hexStr:len(), 2 do
    local tmp = hexStr:sub(index, index + 1)
    local num = tonumber(tmp, 16)
    str = str .. string.format("%c", num)
  end
  return str
end

function TeamupService:DecryptStr(str)
  return ns_http.func.base64_decode(XorDecrypt(ns_http.func.base64_decode(str)))
end

function TeamupService:EncodeSelectMapInfo(mapInfoTab)
  return self:EncryptStr(table.tostring(mapInfoTab))
end

function TeamupService:DecodeSelectMapInfo(infoStr)
  local tab = {}
  if "string" == type(infoStr) then
    local decodeStr = self:DecryptStr(infoStr)
    if decodeStr and 0 < #decodeStr then
      tab = safe_string2table(decodeStr)
    end
  end
  return tab
end

function TeamupService:DoMemberLinkRoom(info)
  if self:IsInTeam(AccountManager:getUin()) then
    local teamupData = self:GetTeamupData()
    if teamupData.id == info.TeamID and self:IsLeader(info.RoomUin) and info.RoomUin ~= AccountManager:getUin() then
      local tryCount = 10
      local roomDesc
      threadpool:work(function()
        ShowNoTransparentLoadLoop()
        repeat
          threadpool:wait(1)
          local roomList = GetInst("RoomService"):ReqRoomListByUinSync(info.RoomUin, -1, true, {connect_mode = 2})
          if 0 < #roomList then
            roomDesc = roomList[1]
            break
          end
          tryCount = tryCount - 1
        until tryCount == 0
        if roomDesc then
          if ClientCurGame and ClientCurGame:isInGame() then
            EnterMainMenuInfo.TeamupMemberJoinRoom = {}
            EnterMainMenuInfo.TeamupMemberJoinRoom.roomDesc = roomDesc
            GoToMainMenu()
          else
            InsertStandReportGameJoinParamArg({
              sceneid = "1005",
              cardid = "TEAM_MATCH_CONTAINER",
              compid = "GameStart",
              standby3 = teamupData and teamupData.id,
              standby4 = GetInst("TeamVocieManage"):GetCurrentTeamHavePurviewID(),
              standby5 = tostring(GetInst("TeamVocieManage"):GetJoinTeamVocieTime())
            })
            GetInst("ReportGameDataManager"):NewGameJoinParam("1005", "TEAM_MATCH_CONTAINER", "GameStart")
            GetInst("RoomService"):EnterRoomByDesc(0, true, roomDesc, {
              teamMode = true,
              spData = {
                teamid = teamupData.id
              }
            })
            GetInst("UserTaskInterface"):UserTaskEventReport("OnlineMapWithFriend", 1)
            GetInst("SocialHallDataMgr"):EnterMapFinish(true)
          end
        end
        HideNoTransparentLoadLoop()
      end)
    end
  end
end

function TeamupService:DoMemberLinkCloudRoom(info)
  if not self:IsInTeam(AccountManager:getUin()) then
    return
  end
  local teamupData = self:GetTeamupData()
  if teamupData.id == info.TeamID and self:IsLeader(info.RoomLeaderUin) and info.RoomLeaderUin ~= AccountManager:getUin() then
    if ClientCurGame and ClientCurGame:isInGame() then
      EnterMainMenuInfo.TeamupMemberJoinRoom = {}
      EnterMainMenuInfo.TeamupMemberJoinRoom.roomDesc = info.RoomInfo
      GoToMainMenu()
    else
      threadpool:work(function()
        InsertStandReportGameJoinParamArg({
          sceneid = "1005",
          cardid = "TEAM_MATCH_CONTAINER",
          compid = "GameStart",
          standby3 = teamupData and teamupData.id,
          standby4 = GetInst("TeamVocieManage"):GetCurrentTeamHavePurviewID(),
          standby5 = tostring(GetInst("TeamVocieManage"):GetJoinTeamVocieTime())
        })
        GetInst("ReportGameDataManager"):NewGameJoinParam("1005", "TEAM_MATCH_CONTAINER", "GameStart")
        print("lwtaoP DoMemberLinkCloudRoom", info.RoomInfo)
        info.RoomInfo.lcl_outTime = os.time() + 1
        GetInst("RoomService"):EnterRoomByDesc(0, true, info.RoomInfo, {
          teamMode = true,
          spData = {
            teamid = teamupData.id
          }
        })
        GetInst("UserTaskInterface"):UserTaskEventReport("OnlineMapWithFriend", 1)
        GetInst("SocialHallDataMgr"):EnterMapFinish(true)
      end)
    end
  end
end

function TeamupService:ManualLinkTeamRoom()
  if self:IsTeamPlaying() then
    local playInfo = self:GetTeamMapInfo().playInfo
    if playInfo then
      if playInfo.IsCloudServer then
        self:DoMemberLinkCloudRoom(playInfo)
      else
        self:DoMemberLinkRoom(playInfo)
      end
    end
  end
end

function TeamupService:GetRecommendMapListSync(timeout, checkInGame, showLoadLoop)
  if checkInGame and ClientCurGame:isInGame() then
    return {}
  end
  local gid = gen_gid()
  local timeout = timeout or 15
  local bNeedWaiting = true
  local code = 0
  local ret
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  
  local function callback(_ret)
    print("TeamupService:GetRecommendMapListSync:callback:")
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local loopTag = "file:TeamupService - func:GetRecommendMapListSync " .. gid
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  WWW_file_map_teamup_map(callback)
  if bNeedWaiting then
    code, _ret = threadpool:wait(gid, timeout)
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  local mapIds = (ret or {}).recommend_map_list or {}
  if GetInst("SocialHallDataMgr") then
    for index = #mapIds, 1, -1 do
      if GetInst("SocialHallDataMgr"):IsSocialMap(mapIds[index]) then
        MiniLog("del social map " .. mapIds[index])
        table.remove(mapIds, index)
      end
    end
  end
  return mapIds
end

function TeamupService:OpenArchiveSelectorView()
  if not GetInst("MiniUIManager"):IsShown("TeamupMain") then
    return
  end
  if self:IsInTeam(AccountManager:getUin()) then
    threadpool:work(function()
      local mapids = self:GetRecommendMapListSync() or {}
      local maps = GetInst("NSearchPlatformService"):SyncReqMapInfo(mapids, nil, false, true)
      UIPackage:addPackage("miniui/miniworld/Teamup")
      GetInst("MiniUIManager"):OpenUI("TeamupArchiveSelector", "miniui/miniworld/Teamup", "TeamupArchiveSelectorAutoGen", {
        isLeader = self:IsLeader(AccountManager:getUin()),
        maps = maps
      })
    end)
  end
end

function TeamupService:ShareTeamInviteInfo()
  local myuin = AccountManager:getUin()
  if self:IsInTeam(myuin) then
    local ret, info = self:reqTeamInviteCodeSync()
    if ret then
      local inviteCode = info.invite_code
      local encryptStr = ns_http.func.base64_encode(XorEncrypt(inviteCode))
      local cpStr = GetS(26065, AccountManager:getNickName(), "[[" .. encryptStr .. "]]")
      GetClientInfo():clickCopy(cpStr)
      ShowGameTips(GetS(26038))
    elseif "string" == type(info) then
      ShowGameTips(info)
    end
  end
end

function TeamupService:DecodeTeamInviteInfo()
  self:getClipboard()
  threadpool:work(function()
    threadpool:wait(0.5)
    self:_IN_DecodeTeamInviteInfo()
  end)
end

function TeamupService:_IN_DecodeTeamInviteInfo()
  if not IsRunTeamupFun() then
    return
  end
  local clipInfo = GetClientInfo():getClipBoard()
  if clipInfo and clipInfo ~= "" then
    local clipInfo = string.match(clipInfo, "^[^%[]-%[%[([^%[%]]+)%]%][^%]]-$")
    if not clipInfo then
      return
    end
    local temp = ns_http.func.base64_decode(clipInfo)
    if not temp or temp == "" then
      return
    end
    local content = XorDecrypt(temp)
    local newStr = ns_http.func.base64_decode(content)
    print(newStr)
    if newStr then
      local resp = json2table(newStr)
      if resp and type(resp) == "table" then
        print(resp)
        if resp[1] and type(resp[1]) == "number" and AccountManager:getUin() ~= resp[1] then
          GetClientInfo():clickCopy("-")
          self:getClipboard()
          if self:IsInTeam(AccountManager:getUin()) then
            ShowGameTips(GetS(9312305))
            return
          end
          local ret, info = self:reqTeamApplyInviteCode(content)
          print(ret)
          if ret then
            ShowGameTips(GetS(9312306))
          elseif "string" == type(info) then
            ShowGameTips(info)
          end
          self:reqTeamDetail(function(bOk, data)
            if bOk and data.data then
              self:OpenTeamupFrame()
            end
          end)
        end
      end
    end
  end
end

function TeamupService:getClipboard()
  if GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("getClipboard"):setSignature("()V"):build():invokeStatic()
    end)
  end
end

function TeamupService:InviteOther(createExInfo, desUin)
end

function TeamupService:GetGameTypeStr()
  local retStr = ""
  if self:IsInTeam(AccountManager:getUin()) and teamupData.map_info and next(teamupData.map_info) then
    retStr = teamupData.map_info.gameTypeStr or teamupData.map_info.labelname or ""
  end
  if retStr == "" then
    retStr = GetS(427)
  end
  return retStr
end

function TeamupService:SetGameTypeStr(gameTypeStr)
  local tip = ""
  if "string" ~= type(gameTypeStr) then
    return false, tip
  end
  if not self:IsInTeam(AccountManager:getUin()) then
    tip = GetS(26066)
  elseif not self:IsLeader(AccountManager:getUin()) then
    tip = GetS(9312307)
  else
    teamupData.map_info.gameTypeStr = gameTypeStr
    local sendMapInfo = copy_table(teamupData.map_info)
    self:reqTeamSetMap(teamupData.map_id or 0, self:EncodeSelectMapInfo(sendMapInfo))
    return true
  end
  return false, tip
end

function TeamupService:SetSelectArchive(worldid, playInfo)
  local tip = ""
  if "table" ~= type(playInfo) then
    playInfo = nil
  end
  if not self:IsInTeam(AccountManager:getUin()) then
    tip = GetS(26066)
  elseif not self:IsLeader(AccountManager:getUin()) then
    tip = GetS(9312307)
  else
    local worldInfo
    if worldid then
      worldInfo = AccountManager:findWorldDesc(worldid)
    end
    if not worldInfo then
      tip = GetS(15)
    else
      teamupData.map_id = worldInfo.fromowid and worldInfo.fromowid > 0 and worldInfo.fromowid or worldInfo.worldid
      teamupData.map_info.worldid = worldInfo.worldid
      teamupData.map_info.fromowid = worldInfo.fromowid
      teamupData.map_info.worldname = worldInfo.worldname
      teamupData.map_info.islocal = IsArchiveMapCollaborationMode(worldInfo.worldid)
      teamupData.map_info.labelname = GetInst("MapKindMgr"):GetKindName(worldInfo.gameLabel, worldInfo.worldtype)
      teamupData.map_info.IsCloudServer = false
      if worldInfo.owneruin == worldInfo.realowneruin then
        if worldInfo.worldtype == 4 then
          teamupData.map_info.labelname = GetS(3807)
        elseif worldInfo.worldtype == 5 then
          teamupData.map_info.labelname = GetS(3806)
        end
      end
      local standby1 = "2"
      if worldInfo.realowneruin == AccountManager:getUin() then
        standby1 = "1"
      end
      standby1 = standby1 .. "4"
      standby1 = standby1 .. tostring(worldInfo.worldtype or worldInfo.gameLabel or 0)
      teamupData.map_info.standby1 = standby1
      if GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist") then
        GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist"):RefreshMap()
      end
      local sendMapInfo = copy_table(teamupData.map_info)
      sendMapInfo.playInfo = playInfo
      self:reqTeamSetMap(teamupData.map_id, self:EncodeSelectMapInfo(sendMapInfo))
      return true
    end
  end
  return false, tip
end

function TeamupService:SetSelectArchiveForCloudServer(owid, playInfo, mapInfo)
  local tip = ""
  if "table" ~= type(playInfo) then
    playInfo = nil
  end
  if not self:IsInTeam(AccountManager:getUin()) then
    tip = GetS(26066)
  elseif not self:IsLeader(AccountManager:getUin()) then
    tip = GetS(9312307)
  else
    mapInfo = mapInfo or {}
    teamupData.map_id = owid
    teamupData.map_info.worldid = 0
    teamupData.map_info.fromowid = owid
    teamupData.map_info.worldname = mapInfo.name or teamupData.map_info.worldname
    teamupData.map_info.islocal = false
    teamupData.map_info.label = mapInfo.label or teamupData.map_info.label
    teamupData.map_info.worldtype = mapInfo.worldtype or teamupData.map_info.worldtype
    teamupData.map_info.labelname = GetInst("MapKindMgr"):GetKindName(teamupData.map_info.label, teamupData.map_info.worldtype)
    teamupData.map_info.IsCloudServer = true
    local standby1 = "2"
    if mapInfo.author_uin == AccountManager:getUin() then
      standby1 = "1"
    end
    standby1 = standby1 .. "4"
    standby1 = standby1 .. tostring(teamupData.map_info.worldtype or teamupData.map_info.label or 0)
    teamupData.map_info.standby1 = standby1
    if GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist") then
      GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist"):RefreshMap()
    end
    local sendMapInfo = copy_table(teamupData.map_info)
    sendMapInfo.playInfo = playInfo
    self:reqTeamSetMap(teamupData.map_id, self:EncodeSelectMapInfo(sendMapInfo))
    return true
  end
  return false, tip
end

function TeamupService:CheckTeamMapCanUse()
  local selectMapInfo = self:GetTeamMapInfo()
  local tip = ""
  if selectMapInfo.IsCloudServer then
    return true, tip
  end
  if not selectMapInfo.worldid or not (selectMapInfo.worldid > 0) then
    tip = GetS(26022)
  elseif not AccountManager:findWorldDesc(selectMapInfo.worldid) then
    tip = GetS(15)
  else
    return true, tip
  end
  return false, tip
end

function TeamupService:CreateRoom()
  local tip
  local myuin = AccountManager:getUin()
  local locked = false
  do
    local tmpRet = false
    if not self:IsInTeam(myuin) then
      tip = GetS(26066)
    elseif not self:IsLeader(myuin) then
      tip = GetS(9312308)
    elseif not self:IsAllMemberReady() then
      tip = GetS(26046)
    else
      tmpRet, tip = self:CheckTeamMapCanUse()
      if not tmpRet then
      else
        local genkey = GetInst("UIEvtHook"):GenKeyWithPrefix("teamup")
        if not AccountManager:loginRoomServer(false, 0, genkey) then
          tip = GetS(9312309)
        else
          local reqServerRet
          if not self:IsMemberReady(myuin) then
            reqServerRet = self:reqTeamReadySync(true) or {}
            if reqServerRet.code ~= ErrorCode.OK then
              tip = GetS(9312309)
          end
          else
            reqServerRet = self:reqTeamLockSync() or {}
            if reqServerRet.code ~= ErrorCode.OK and reqServerRet.code ~= 1015 then
              tip = reqServerRet.msg or GetS(26046)
            else
              locked = true
              if not self:IsLeader(myuin) then
                tip = GetS(9312308)
              else
                tmpRet, tip = self:CheckTeamMapCanUse()
                if not tmpRet then
                else
                  local createInfo = self:GetTeamupData()
                  createInfo.teamid = createInfo.id or 1
                  createInfo.roomName = GetS(9312310, AccountManager:getNickName())
                  createInfo.maxPeople = self.def_teamMaxPlayer
                  createInfo.abortCallBack = self:FuncHandler(self, TeamupService.ObortCreateRoom)
                  local selectMapInfo = self:GetTeamMapInfo()
                  if selectMapInfo.worldid and selectMapInfo.worldid ~= 0 then
                    gCreateRoomWorldID = selectMapInfo.worldid
                  end
                  standReportGameOpenParam = {
                    sceneid = "1005",
                    cardid = "TEAM_MATCH_CONTAINER",
                    compid = "GameStart",
                    standby1 = selectMapInfo.standby1,
                    standby2 = teamupData and teamupData.id,
                    standby4 = GetInst("TeamVocieManage"):GetCurrentTeamHavePurviewID(),
                    standby5 = tostring(GetInst("TeamVocieManage"):GetJoinTeamVocieTime())
                  }
                  local hundredNum = tonumber(selectMapInfo.standby1) / 100 % 10
                  local tenNum = tonumber(selectMapInfo.standby1) / 10 % 10
                  local singleNum = tonumber(selectMapInfo.standby1) / 1 % 10
                  GetInst("ReportGameDataManager"):NewGameLoadParam("1005", "TEAM_MATCH_CONTAINER", "GameStart")
                  GetInst("ReportGameDataManager"):SetGameMapOwn(hundredNum)
                  GetInst("ReportGameDataManager"):SetGameNetType(tenNum)
                  GetInst("ReportGameDataManager"):SetGameMapMode(singleNum)
                  if selectMapInfo and selectMapInfo.IsCloudServer then
                    local spData = {}
                    spData.outtime = 15
                    spData.forceQuickUpCSRoom = true
                    spData.connect_mode = 2
                    spData.teamid = createInfo.teamid
                    if ClientCurGame and ClientCurGame:isInGame() then
                      local result, errorTips, _, roomDesc = GetInst("RoomService"):ReqCreatePersonalQuickupCSRoomNotEnter(selectMapInfo.fromowid, spData)
                      if result then
                        EnterMainMenuInfo.SwitchRoom = {roomDesc = roomDesc, spData = spData}
                        GoToMainMenu()
                        return true
                      else
                        if errorTips then
                          ShowGameTipsWithoutFilter(errorTips)
                        end
                        return false
                      end
                    else
                      local result, errorTips = GetInst("RoomService"):ReqCreatePersonalQuickupCSRoom(selectMapInfo.fromowid, spData)
                      if result then
                        return true
                      else
                        if errorTips then
                          ShowGameTipsWithoutFilter(errorTips)
                        end
                        return false
                      end
                    end
                  end
                  local worldInfo = AccountManager:findWorldDesc(selectMapInfo.worldid)
                  if worldInfo then
                    local isDown = IsDownloadMap(worldInfo)
                    if not isDown and worldInfo.open and (worldInfo.open == 0 or worldInfo.open == 2) then
                      SetCreateRoomInfo(createInfo)
                    end
                  end
                  return CreateRoomFrameSetStartGameBtn_OnClick2(selectMapInfo.worldid, createInfo)
                end
              end
            end
          end
        end
      end
    end
  end
  if tip then
    ShowGameTips(tip, 3)
  end
  if locked and self:IsLeader(myuin) then
    self:reqTeamUnlockSync(false)
  end
  return false
end

function TeamupService:ObortCreateRoom()
  local tip
  local myuin = AccountManager:getUin()
  if self:IsLeader(myuin) then
    local function func()
      self:reqTeamUnlockSync(false)
    end
    
    if not threadpool.running then
      threadpool:work(func)
    else
      func()
    end
  end
end

function TeamupService:GameQuit()
  local tip
  local myuin = AccountManager:getUin()
  if self:IsLeader(myuin) then
    local function func()
      self:reqTeamUnlockSync(true)
    end
    
    if not threadpool.running then
      threadpool:work(func)
    else
      func()
    end
  end
end

function TeamupService:SwitchReadyStatus()
  local myuin = AccountManager:getUin()
  local tip
  if not self:IsInTeam(myuin) then
    tip = GetS(26066)
  else
    local reqServerRet = self:reqTeamReadySync(not self:IsMemberReady(myuin)) or {}
    if reqServerRet.code ~= ErrorCode.OK then
      tip = reqServerRet.msg or "\230\156\141\229\138\161\229\153\168\229\191\153\239\188\140\232\175\183\231\168\141\229\144\142\233\135\141\232\175\149~"
    else
      return
    end
  end
  if tip then
    ShowGameTips(tip, 3)
  end
end

function TeamupService:GetProfileByUin(uin, callback)
  if uin and 0 < uin and tostring(uin) then
    local cache = self.m_cachePlayerProfiles[tostring(uin)] or {}
    if cache.time and os.time() - cache.time < 180 and cache.profile then
      if callback then
        callback(uin, cache.profile)
      end
    else
      GetInst("TeamupPreSetService"):AutoBatchReqProfile(uin, function(data)
        if "table" == type(data) and "table" == type(data.profile) then
          if data.profile.uin == uin and "table" == type(data.profile.RoleInfo) and next(data.profile.RoleInfo) then
            self.m_cachePlayerProfiles[tostring(uin)] = {
              profile = data.profile,
              time = os.time()
            }
          end
          if callback then
            callback(uin, data.profile)
          end
        end
      end, nil, true)
    end
  end
  return nil
end

function TeamupService:GetTeamupData()
  if teamupData then
    return copy_table(teamupData)
  end
end

function TeamupService:UpdateUinActorBody(bReset)
  if GetInst("MiniUIManager"):GetCtrl("TeamupMain") then
    GetInst("MiniUIManager"):GetCtrl("TeamupMain"):UpdatePlayerMode()
  end
end

local function getRequireUrl(act, param)
  local web = mapservice.getserver() .. "miniw/team/"
  local url = string.format("%s?act=%s&from=2&platform=%s", web, act or "", tostring(GetClientInfo():getPlatform()))
  local s2, s2t, s2tpure = get_login_sign()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local now_ = getServerTime()
  local md5 = gFunc_getmd5(now_ .. s2 .. uin_)
  url = url .. "&auth=" .. md5 .. "&st=" .. s2tpure .. "&ct=" .. now_
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. ns_http.func.url_encode(value)
    end
  end
  print("[Teamup:getRequireUrl] url:", url)
  return url
end

local function reqServer(act, paramTb, callback, showLoadLoop)
  GetInst("TeamupService"):SetReqAct(act)
  local gid = gen_gid()
  
  local function temCallback(ret)
    if ret then
      if callback then
        callback(ret)
      end
      if ret.code == 1001 and GetInst("MiniUIManager"):IsShown("TeamupMain") then
        GetInst("MiniUIManager"):CloseUI("TeamupMinAutoGen")
      end
    else
      ShowGameTips(GetS(37))
    end
    if showLoadLoop then
      threadpool:notify(gid)
    end
  end
  
  ns_http.func.rpc(getRequireUrl(act, paramTb), temCallback)
  if showLoadLoop then
    local waitTime = 15
    local loopTag = "file:TeamupService - func:reqServer " .. gid
    ShowLoadLoopFrame2(true, loopTag)
    threadpool:wait(gid, waitTime)
    ShowLoadLoopFrame2(false, loopTag)
  end
end

function TeamupService:SyncReqServer(act, paramTb, timeout, checkInGame, showLoadLoop)
  local gid = gen_gid()
  local timeout = timeout or 15
  local bNeedWaiting = true
  local code = 0
  local ret
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  
  local function callback(_ret)
    print("TeamupService:SyncReqServer:callback:")
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local loopTag = "file:TeamupService - func:SyncReqServer " .. gid
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  reqServer(act, paramTb, callback, true)
  if bNeedWaiting then
    code, _ret = threadpool:wait(gid, timeout)
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return ret
end

function TeamupService:reqTeamDetail(callback, noWait)
  reqServer(reqCmd.team_get_detail, nil, function(ret)
    if ret.code == ErrorCode.OK then
      GetInst("TeamVocieManage"):SetCurentTeamSysn(ret.data)
      self:SetTeamData(ret.data)
      self:UpdateUinActorBody()
    elseif ret.code ~= 3 then
      ShowGameTips(ret.msg)
    end
    if callback then
      callback(ret.code == ErrorCode.OK, ret)
    end
  end, not noWait)
end

function TeamupService:reqTeamCreate(callback, noWait, param)
  local function func()
    reqServer(reqCmd.team_create, param, function(ret)
      if ret.code == ErrorCode.OK then
      else
        ShowGameTips(ret.msg)
      end
      if callback then
        callback(ret.code == ErrorCode.OK, ret)
      end
    end, not noWait)
  end
  
  if not threadpool.running then
    threadpool:work(func)
  else
    func()
  end
end

function TeamupService:reqTeamInvite(uin, callback, noWait, forceMsg)
  local function func()
    local extra = {
      time = getServerTime(),
      
      ver = GetClientInfo():GetClientVersion(),
      cpn = teamupData.members and #teamupData.members or 1,
      mpn = self:GetTeamMemberMaxNum(),
      social = RoomInteractiveData:IsSocialHallRoom()
    }
    local packageMsg = PackTeamInviteChatMsg(uin, {
      InviteTime = extra.time,
      Version = extra.ver,
      CurPlayerNum = extra.cpn,
      MaxPlayerNum = extra.mpn,
      InviteRspUin = tonumber(uin)
    })
    if forceMsg then
      FriendMgr:AddSelfInviteMsg(packageMsg)
    end
    extra = self:EncryptStr(table.tostring(extra))
    reqServer(reqCmd.team_invite, {target = uin, extra = extra}, function(ret)
      if ret.code == ErrorCode.OK then
        if not forceMsg then
          FriendMgr:AddSelfInviteMsg(packageMsg)
        end
      elseif ret.code ~= 1006 and ret.code ~= 1029 then
        ShowGameTips(ret.msg)
      elseif ret.code == 1006 then
        ShowGameTipsWithoutFilter(ret.msg)
      end
      if callback then
        callback(ret.code == ErrorCode.OK, ret)
      end
    end, not noWait)
  end
  
  if not threadpool.running then
    threadpool:work(func)
  else
    func()
  end
end

function TeamupService:reqTeamInviteResp(uin, bAccept, callback, noWait)
  print("reqTeamInviteResp() inviter= " .. uin .. " accept= " .. (bAccept and 1 or 0))
  
  local function func()
    reqServer(reqCmd.team_invite_resp, {
      inviter = uin,
      accept = bAccept and 1 or 0,
      havepurview = GetInst("TeamVocieManage"):HavePurviewNum()
    }, function(ret)
      if ret.code == ErrorCode.OK then
        GetInst("SocialHallDataMgr"):JoinTeamFinish(true)
      else
        ShowGameTips(ret.msg)
      end
      if callback then
        callback(ret.code == ErrorCode.OK, ret)
      end
    end, not noWait)
  end
  
  if not threadpool.running then
    threadpool:work(func)
  else
    func()
  end
end

function TeamupService:reqTeamKick(uin, callback, noWait)
  local function func()
    reqServer(reqCmd.team_kick, {target = uin}, function(ret)
      if ret.code == ErrorCode.OK then
      else
        ShowGameTips(ret.msg)
      end
      if callback then
        callback(ret.code == ErrorCode.OK, ret)
      end
    end, not noWait)
  end
  
  if not threadpool.running then
    threadpool:work(func)
  else
    func()
  end
end

function TeamupService:reqTeamQuit(callback, noWait)
  threadpool:work(function()
    reqServer(reqCmd.team_quit, nil, function(ret)
      if ret.code == ErrorCode.OK then
        GetInst("TeamVocieManage"):VoiceOnQuitTeam()
        self:QuitTeamSuccessCallBack()
        self:SetTeamData({})
        self:ClearInvitedUins()
      else
        if ret.code == 1001 then
          self:SetTeamData({})
        end
        ShowGameTips(ret.msg)
      end
      if callback then
        callback(ret.code == ErrorCode.OK or ret.code == 1001, ret)
      end
    end, not noWait)
  end)
end

function TeamupService:reqTeamChat(param, callback, noWait)
  local function func()
    reqServer(reqCmd.team_chat, param, function(ret)
      if ret.code == ErrorCode.OK then
        GetInst("SocialHallDataMgr"):SendChatFinish(true)
      else
        ShowGameTips(ret.msg)
      end
      if callback then
        callback(ret.code == ErrorCode.OK, ret)
      end
    end, not noWait)
  end
  
  if not threadpool.running then
    threadpool:work(func)
  else
    func()
  end
end

function TeamupService:reqTeamTransferLeader(uin, callback, noWait)
  local function func()
    reqServer(reqCmd.team_transfer_leader, {target = uin}, function(ret)
      if ret.code == ErrorCode.OK then
      else
        ShowGameTips(ret.msg)
      end
      if callback then
        callback(ret.code == ErrorCode.OK, ret)
      end
    end, not noWait)
  end
  
  if not threadpool.running then
    threadpool:work(func)
  else
    func()
  end
end

function TeamupService:reqTeamSetMap(mapid, mapInfo, callback, noWait)
  reqServer(reqCmd.team_set_map, {map_id = mapid, map_info = mapInfo}, function(ret)
    if ret.code == ErrorCode.OK then
    else
      ShowGameTips(ret.msg)
    end
    if callback then
      callback(ret.code == ErrorCode.OK, ret)
    end
  end, not noWait)
end

function TeamupService:reqTeamReadySync(doReady)
  local ready = doReady and 1 or 0
  return self:SyncReqServer(reqCmd.team_ready, {ready = ready}, nil, true, true)
end

function TeamupService:reqTeamLockSync()
  return self:SyncReqServer(reqCmd.team_enter_map, {}, nil, true, true)
end

function TeamupService:reqTeamUnlockSync(doReset)
  local reset = doReset and 1 or 0
  local ret = self:SyncReqServer(reqCmd.team_unlock, {reset = reset}, nil, false, true)
  self:SetTeamPlaying(false)
  return ret
end

function TeamupService:reqTeamInviteCodeSync()
  local retData = self:SyncReqServer(reqCmd.team_invite_code, {}, nil, true, true)
  if retData and "table" == type(retData) then
    if retData.code == ErrorCode.OK and retData.data and retData.data.invite_code then
      return true, retData.data
    else
      return false, retData.msg or GetS(4729)
    end
  end
end

function TeamupService:reqTeamApplyInviteCode(code)
  local retData = self:SyncReqServer(reqCmd.team_apply_invite_code, {invite_code = code}, nil, true, true)
  if retData and "table" == type(retData) then
    if retData.code == ErrorCode.OK and retData.data and retData.data.invite_code then
      return true, retData.data
    else
      return false, retData.msg or GetS(4729)
    end
  end
end

function TeamupService:reqTeamRecall(code, noWait)
  reqServer(reqCmd.team_recall, nil, function(ret)
    if ret.code == ErrorCode.OK then
    else
      ShowGameTips(ret.msg)
    end
    if callback then
      callback(ret.code == ErrorCode.OK, ret)
    end
  end, not noWait)
end

function TeamupService:reqTeamPing(noWait)
  reqServer(reqCmd.team_ping, nil, nil, not noWait)
end

local starTimes = 0

function TeamupService:starTeamPing()
  starTimes = starTimes + 1
  local runTimes = starTimes
  threadpool:work(function()
    while true do
      threadpool:wait(60)
      print("while starTeamPing() 1 " .. runTimes)
      if runTimes ~= starTimes then
        break
      end
      print("while starTeamPing() 2 " .. runTimes)
      local teamupSer = GetInst("TeamupService")
      if teamupSer:IsInTeam(AccountManager:getUin()) then
        teamupSer:reqTeamPing(true)
      else
        break
      end
    end
  end)
end

function TeamupService:NotifyMemberDoJoinGame(roomName, passwd, delay)
  local function func()
    if ClientCurGame and ClientCurGame:isInGame() and IsRoomOwner() and self:IsLeader(AccountManager:getUin()) then
      local info = {
        InviterName = AccountManager:getNickName(),
        
        RoomName = roomName or "",
        RoomUin = ClientCurGame:getHostUin(),
        RoomVer = GetClientInfo():GetClientVersion(),
        Password = passwd,
        TeamID = self:GetTeamupData().id,
        IsCloudServer = false
      }
      self:SetTeamPlaying(true, info)
      info.Type = "TeamInviteJoinRoom"
      if delay then
        threadpool:wait(delay)
      end
      AccountManager:routemore("teamservice.notifyMember", table.concat(self:GetMembersUinList(true), ","), info)
      GetInst("UserTaskInterface"):UserTaskEventReport("OnlineMapWithFriend", 1)
    end
  end
  
  if not threadpool.running then
    threadpool:work(func)
  else
    func()
  end
end

function TeamupService:NotifyMemberDoJoinCloudGame(roomName, passwd, roomInfo)
  local function func()
    if not ClientCurGame or not ClientCurGame:isInGame() then
      return
    end
    if not self:IsLeader(AccountManager:getUin()) then
      return
    end
    local info = {
      InviterName = AccountManager:getNickName(),
      RoomName = roomName or "",
      RoomLeaderUin = self:GetLeaderUin(),
      RoomVer = GetClientInfo():GetClientVersion(),
      Password = passwd,
      TeamID = self:GetTeamupData().id,
      IsCloudServer = true,
      RoomInfo = roomInfo or {}
    }
    self:SetTeamPlaying(true, info)
    info.Type = "TeamInviteJoinCloudRoom"
    AccountManager:routemore("teamservice.notifyMember", table.concat(self:GetMembersUinList(true), ","), info)
    GetInst("UserTaskInterface"):UserTaskEventReport("OnlineMapWithFriend", 1)
  end
  
  if not threadpool.running then
    threadpool:work(func)
  else
    func()
  end
end

function TeamupService:NotifyMemberTips(str, exceptIds)
  if self:IsLeader(AccountManager:getUin()) and str then
    local info = {
      Text = str,
      Type = "NotifyTips",
      ExceptIds = exceptIds
    }
    AccountManager:routemore("teamservice.notifyMember", table.concat(self:GetMembersUinList(true), ","), info)
  end
end

function TeamupService:ClearAllActorBody()
  for key, val in pairs(uin2ActorBody) do
    if val and not tolua.isnull(val.actor) then
      UIActorBodyManager:releaseSkinBodyWithoutCache(val.actor)
    end
    uin2ActorBody[key] = nil
  end
end

function TeamupService:doOplog(opUin)
  if tonumber(opUin) ~= AccountManager:getUin() then
    return
  end
  print("lwtaoP doOplog begin ", gDebugTraceback())
  
  local function func()
    if self:IsInTeam(AccountManager:getUin()) then
      local data = {}
      data.leaderUin = self:GetLeaderUin()
      data.teamId = self:GetTeamID() or 0
      data.teamName = self:GetTeamName()
      data.teamNum = self:GetTeamMemberMaxNum()
      data.isPublicTeam = self:getIsPublicTeam()
      local exdataStr = table_tostring(data)
      local uinList = self:GetMembersUinList()
      local action = "inteam"
      if self._lastOpAct ~= action or self._lastOpStr ~= exdataStr or self._lastOpUinlist ~= table.concat(uinList, ",") then
        self._lastOpAct = action
        self._lastOpStr = exdataStr
        self._lastOpUinlist = table.concat(uinList, ",")
        print("lwtaoP doOplog act start", action, exdataStr, uinList)
        AccountManager:oplog(action, exdataStr, uinList)
        print("lwtaoP doOplog act end", action, exdataStr, uinList)
      end
    else
      local action = "outteam"
      local uinList2 = {}
      if self._lastOpAct ~= action then
        self._lastOpAct = action
        self._lastOpStr = nil
        self._lastOpUinlist = table.concat(uinList2, ",")
        print("lwtaoP doOplog act start", action, uinList2)
        AccountManager:oplog(action, uinList2)
        print("lwtaoP doOplog act end", action, uinList2)
      end
    end
  end
  
  threadpool:work(func)
end

function TeamupService:updateTeamNameData(data, doOplog)
  if data and data.team_name and data.team_name == "" and data.members and type(data.members) == "table" and #data.members > 0 then
    local teamLeaderUin
    for key, value in pairs(data.members) do
      if value.role == 1 then
        teamLeaderUin = value.uin
        break
      end
    end
    if teamLeaderUin then
      GetInst("TeamupPreSetService"):AutoBatchReqProfile(teamLeaderUin, function(ret, followData)
        if "table" == type(ret) and "table" == type(ret.profile) and ret.profile.uin == teamLeaderUin then
          local profile = ret.profile
          if profile and profile.RoleInfo and profile.RoleInfo.NickName then
            local nickName = profile.RoleInfo.NickName
            data.team_name = nickName .. GetS(26114)
            if GetInst("MiniUIManager"):IsShown("TeamupMain") then
              GetInst("MiniUIManager"):GetCtrl("TeamupMain"):setTeamName(data.team_name)
            end
            if teamupData and teamupData.team_name then
              teamupData.team_name = data.team_name
              GetInst("TeamupService"):doOplog(AccountManager:getUin())
            end
          end
        end
      end, {doOplog = doOplog})
    end
  end
end

function TeamupService:UnpackChatExtra(extraStr)
  local ret = {}
  if "string" == type(extraStr) and "" ~= extraStr then
    local str = self:DecryptStr(extraStr)
    local info = safe_string2table(str)
    ret = info or {}
  end
  return ret
end

function TeamupService:getIsPublicTeam()
  if teamupData and teamupData.is_private then
    return tostring(teamupData.is_private) == "0" and true or false
  end
  return false
end

function TeamupService:SetTeamIsPrivate(is_private)
  if teamupData then
    teamupData.is_private = is_private or "0"
  end
end

function TeamupService:backToTeam()
  self:reqTeamDetail(function(bOk, ret)
    if bOk and ret.data then
      local actTeamInf = GetInst("ActTeamupInterface")
      if not actTeamInf or not actTeamInf:OpenTeamupUI(ret.data) then
        self:OpenTeamupFrame()
        GetInst("MiniUIManager"):CloseUI("TeamupMinAutoGen")
        GetInst("TeamupPreSetService"):closeTeamupPreSet()
      else
        self:OpenTeamupFrame()
        GetInst("MiniUIManager"):CloseUI("TeamupMinAutoGen")
        GetInst("TeamupPreSetService"):closeTeamupPreSet()
      end
    end
  end)
end

function TeamupService:PushInvitedUin(uin)
  table.insert(waitingInvitedUins, uin)
end

function TeamupService:ClearInvitedUins()
  waitingInvitedUins = {}
end

function TeamupService:GetInvitedUins()
  return waitingInvitedUins
end

local waitingCreateAfterCbs = {}

function TeamupService:PushCreateAfterCb(cb)
  if "function" == type(cb) then
    table.insert(waitingCreateAfterCbs, cb)
  end
end

function TeamupService:ClearCreateAfterCbs()
  waitingCreateAfterCbs = {}
end

function TeamupService:GetCreateAfterCbs()
  return waitingCreateAfterCbs
end

function TeamupService:GetAddTeamUin()
  return self.addteam_uin
end

function TeamupService:ClearAddTeamUin()
  self.addteam_uin = 0
end

function TeamupService:DoTeamInfoUpdate(data)
  if not data then
    return
  end
  if teamupData and teamupData.id and tonumber(teamupData.id) == tonumber(data.id) then
    GetInst("TeamupService"):SetTeamMemberMaxNum(data.member_max)
    GetInst("TeamupService"):SetTeamIsPrivate(data.is_private)
    self:doOplog(AccountManager:getUin())
    if GetInst("MiniUIManager"):IsShown("TeamupMin") then
      GetInst("MiniUIManager"):GetCtrl("TeamupMin"):DoTeamupMinFrameUpdate()
    end
    if GetInst("MiniUIManager"):IsShown("TeamupMain") then
      GetInst("MiniUIManager"):GetCtrl("TeamupMain"):UpdateTeamStatus(data.is_private)
    end
  end
end

function TeamupService:TeamupLeaderLeave(uin)
  if not ClientCurGame or not ClientCurGame:isInGame() then
    return
  end
  if not self:IsInTeam(AccountManager:getUin()) then
    return
  end
  if not self:IsLeader(uin) or uin == AccountManager:getUin() then
    return
  end
  if RentPermitCtrl:IsPersonalQuickUpRentRoom(true, uin) then
    getglobal("MessageBoxFrame"):Hide()
    GetInst("MessageBoxInterface"):SlgBtnBox(GetS(26077), nil, function()
      GetInst("TeamVocieManage"):GameExitReport()
      RSConnectLostFrameConfirmBtn_OnClick()
      
      local function func()
        threadpool:wait(gen_gid(), 0.2, {
          tick = function()
            threadpool:notify("teamup.checkMinBtn")
          end
        })
      end
      
      if not threadpool.running then
        threadpool:work(func)
      else
        func()
      end
    end)
  end
end

function TeamupService:GetGameLabelname()
  local retStr = ""
  if self:IsInTeam(AccountManager:getUin()) and teamupData.map_info and next(teamupData.map_info) then
    retStr = teamupData.map_info.labelname or ""
  end
  if retStr == "" then
    retStr = GetS(427)
  end
  return retStr
end

function TeamupService:GetMyTeamDesc()
  local teamDesc = {}
  local myuin = AccountManager:getUin()
  if self:IsInTeam(myuin) then
    teamDesc = {
      id = self:GetTeamID(),
      name = self:IsLeader(myuin) and AccountManager:getNickName() .. GetS(26114) or self:GetTeamName(),
      leader = self:GetLeaderUin(),
      members = self:GetMembersUinList(),
      lableName = self:GetGameLabelname(),
      isPublicTeam = self:getIsPublicTeam(),
      cap = self:GetTeamMemberMaxNum()
    }
  end
  return teamDesc, self:IsLeader(myuin)
end

function TeamupService:SetTeamUpMainViewOnShowMin(value)
  self.bOnEnterMin = value
end

function TeamupService:GetTeamUpMainViewOnShowMin()
  return self.bOnEnterMin
end

function TeamupService:JoinTeamSuccessCallBack()
  SandboxLua.eventDispatcher:Emit(nil, "JOIN_TEAM", MNSandbox.SandboxContext())
end

function TeamupService:QuitTeamSuccessCallBack()
  SandboxLua.eventDispatcher:Emit(nil, "QUIT_TEAM", MNSandbox.SandboxContext())
end
