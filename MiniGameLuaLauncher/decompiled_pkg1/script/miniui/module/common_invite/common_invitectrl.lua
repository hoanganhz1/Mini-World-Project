local common_inviteCtrl = Class("common_inviteCtrl", ClassList.UIBaseCtrl)

function common_inviteCtrl:Create(param)
  return ClassList.common_inviteCtrl.new(param)
end

function common_inviteCtrl:Init(param)
  self.super:Init(param)
  self.reportData = {
    uin = nil,
    from = nil,
    label_type = nil,
    label_id = nil,
    label = nil,
    showtime = nil
  }
  self.define.fiveMinute = 300
  self.define.defalutTime = 12
  self.define.inviteType = {
    teamInvite = "InviteJoinTeam",
    roomInvite = "InviteJoinRoom",
    applyFriend = "Applyfriend",
    homelandInivte = "InviteJoinHomeland"
  }
  self.define.nameLength = 7
end

function common_inviteCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:ShowFrame()
end

function common_inviteCtrl:Refresh()
  self.super:Refresh()
end

function common_inviteCtrl:Reset()
  self.super:Reset()
  self:KillThread()
  self.reportData = {
    uin = nil,
    from = nil,
    label_type = nil,
    label_id = nil,
    label = nil,
    showtime = nil
  }
end

function common_inviteCtrl:FGUIHandleEvent(eventName)
end

function common_inviteCtrl:ShowWord()
  local msgInfo = g_CommonInviteData.msg[1]
  if msgInfo and msgInfo.data and msgInfo.data.uin then
    local uin = msgInfo.data.uin
    self:SetReportData(msgInfo)
    if G_GetRecommendationsOpen() then
      ReqFriendWordMsg(function(data)
        local wordData = GetFriendWord(uin, data)
        self:SetWordReportData(wordData)
        if wordData and wordData.label then
          self.view:ShowWordText(wordData.label)
        end
      end, uin)
    else
      self:SetWordReportData()
    end
    self.delayReprot = threadpool:delay(1.5, function()
      if msgInfo.type == "Applyfriend" then
        local eventTb = {
          cid = tostring(G_GetFromMapid()),
          game_session_id = g_game_session_id,
          object_uin = self.reportData.uin
        }
        standReportEvent(1003, "FRIEND_REQUEST_POPUP", "-", "view", eventTb)
      else
        local eventTb = {
          standby1 = self.reportData.uin or 0,
          standby2 = self.reportData.from or 0,
          standby3 = self.reportData.label_type or nil,
          standby4 = self.reportData.label_id or nil,
          standby5 = self.reportData.label or nil
        }
        standReportEvent(2801, "INVITE_POP_UP", "-", "view", eventTb)
      end
    end)
  end
end

function common_inviteCtrl:SetReportData(msgInfo)
  if msgInfo and msgInfo.data then
    self.reportData.uin = msgInfo.data.uin
    if msgInfo.type == self.define.inviteType.roomInvite then
      self.reportData.from = 1
    elseif msgInfo.type == self.define.inviteType.teamInvite then
      self.reportData.from = 2
      if msgInfo.data.fromSocial then
        self.reportData.from = 5
      end
    elseif msgInfo.type == self.define.inviteType.applyFriend then
      self.reportData.from = 3
    elseif msgInfo.type == self.define.inviteType.homelandInivte then
      self.reportData.from = 4
    end
  end
end

function common_inviteCtrl:SetWordReportData(wordData)
  self.reportData.label_type = wordData and wordData.label_type or nil
  self.reportData.label_id = wordData and wordData.label_id or nil
  self.reportData.label = wordData and wordData.label or nil
end

function common_inviteCtrl:ShowFrame()
  self:KillThread()
  self:ShowWord()
  self.view:ShowFrameInfo()
  self:ShowDownTime()
end

function common_inviteCtrl:DoRoomInvite(msg)
  threadpool:work(function()
    if ClientCurGame and ClientCurGame:isInGame() then
      GetInst("MiniUIManager"):CloseUI("common_inviteAutoGen")
      local content = ""
      if IsInHomeLandMap() then
        content = GetS(9200224)
      else
        content = GetS(190008)
      end
      MessageBox(5, content, function(btn)
        if btn == "left" then
          local myVer = math.floor(GetClientInfo():clientVersion() / 256)
          local roomVer = math.floor(GetClientInfo():clientVersion() / 256)
          if msg.data and msg.data.RoomVer then
            roomVer = math.floor(msg.data.RoomVer / 256)
          end
          local diffResult = FriendMgr:DiffTwoVersionFunc(myVer, roomVer)
          if diffResult ~= 0 then
            ShowGameTips(GetS(diffResult), 3)
            self:DoNextInfo(msg)
            return
          end
          EnterMainMenuInfo.RoomInvite = {}
          EnterMainMenuInfo.RoomInvite.msg = msg
          
          function EnterMainMenuInfo.RoomInvite.func()
            self:DoNextInfo(msg)
          end
          
          HideUI2GoMainMenu()
          GetClientGameManagerPtr():gotoGame("MainMenuStage")
          return true
        end
      end)
    else
      CommonInviteFrame_RoomInvite(msg)
      self:DoNextInfo(msg)
    end
  end)
end

function common_inviteCtrl:DoTeamInvite(msg)
  local data = msg.data
  if data and data.uin then
    if GetInst("MiniUIManager"):GetCtrl("main_hall") then
      GetInst("MiniUIManager"):CloseUI("main_hallAutoGen", true)
    end
    local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
    local roomVer = math.floor(data.Version / 256)
    local diffResult = FriendMgr:DiffTwoVersionFunc(myVer, roomVer)
    if diffResult ~= 0 then
      ShowGameTips(GetS(diffResult), 3)
      self:DoNextInfo(msg, true)
      return
    end
    if ClientCurGame and ClientCurGame:isInGame() and not RoomInteractiveData:IsSocialHallRoom() then
      EnterMainMenuInfo.TeamupInvite = {}
      EnterMainMenuInfo.TeamupInvite.msg = msg
      GoToMainMenu()
    else
      threadpool:work(function()
        GetInst("TeamupService"):reqTeamInviteResp(data.uin, true)
        self:DoNextInfo(msg, true)
      end)
    end
  end
end

function common_inviteCtrl:DoHomelandInvite(msg)
  threadpool:work(function()
    local data = msg.data
    if data then
      local worldID = data.WorldID or 1
      local pw = data.Password
      local uin = data.RoomUin
      local homeWorldId = gFunc_GetHomeGardenWorldIDByUin(uin)
      if homeWorldId == worldID then
        if ClientCurGame and ClientCurGame:isInGame() then
          GetInst("MiniUIManager"):CloseUI("common_inviteAutoGen")
          local content = ""
          if IsInHomeLandMap() then
            content = GetS(9200225)
          else
            content = GetS(9200226)
          end
          MessageBox(5, content, function(btn)
            if btn == "left" then
              EnterMainMenuInfo.HomelandInvite = {}
              EnterMainMenuInfo.HomelandInvite.uin = uin
              EnterMainMenuInfo.HomelandInvite.pw = pw
              
              function EnterMainMenuInfo.HomelandInvite.func()
                self:DoNextInfo(msg)
              end
              
              HideUI2GoMainMenu()
              GetClientGameManagerPtr():gotoGame("MainMenuStage")
              return true
            end
          end)
        else
          EnterFriendHomeMap(uin, pw)
          self:DoNextInfo(msg)
        end
      end
    end
  end)
end

function common_inviteCtrl:DoFriendApply(msg)
  local data = msg.data
  if data and data.uin then
    local targetUin = data.uin or 0
    ReqAgreeAddFriend(targetUin)
    self:DoNextInfo(msg)
  end
end

function common_inviteCtrl:DoNextInfo(msg, isteamInvite)
  if isteamInvite then
    g_CommonInviteData.msg = {}
    GetInst("MiniUIManager"):CloseUI("common_inviteAutoGen")
    return
  end
  if #g_CommonInviteData.msg > 0 then
    table.remove(g_CommonInviteData.msg, 1)
  end
  if msg.type == self.define.inviteType.teamInvite then
    if 0 < g_CommonInviteData.teamInvite_notNotify_startTime and getServerTime() - g_CommonInviteData.teamInvite_notNotify_startTime < self.define.fiveMinute then
      GetInst("MiniUIManager"):CloseUI("common_inviteAutoGen")
      return
    end
  elseif msg.type == self.define.inviteType.roomInvite then
    if 0 < g_CommonInviteData.roomInivite_notNotify_startTime and getServerTime() - g_CommonInviteData.roomInivite_notNotify_startTime < self.define.fiveMinute then
      GetInst("MiniUIManager"):CloseUI("common_inviteAutoGen")
      return
    end
  elseif msg.type == self.define.inviteType.applyFriend then
    if 0 < g_CommonInviteData.applyFriend_notNotify_startTime and getServerTime() - g_CommonInviteData.applyFriend_notNotify_startTime < self.define.fiveMinute then
      GetInst("MiniUIManager"):CloseUI("common_inviteAutoGen")
      return
    end
  elseif msg.type == self.define.inviteType.homelandInivte and 0 < g_CommonInviteData.homelandInvite_notNotify_startTime and getServerTime() - g_CommonInviteData.homelandInvite_notNotify_startTime < self.define.fiveMinute then
    GetInst("MiniUIManager"):CloseUI("common_inviteAutoGen")
    return
  end
  if 0 == #g_CommonInviteData.msg then
    g_CommonInviteData.msg = {}
    GetInst("MiniUIManager"):CloseUI("common_inviteAutoGen")
  else
    self:ShowFrame()
  end
end

function common_inviteCtrl:RecordNoShowFrameTime(msg)
  if msg.type == self.define.inviteType.teamInvite then
    if self.view:GetCheckState() then
      g_CommonInviteData.teamInvite_notNotify_startTime = AccountManager:getSvrTime()
    else
      g_CommonInviteData.teamInvite_notNotify_startTime = 0
    end
  elseif msg.type == self.define.inviteType.roomInvite then
    if self.view:GetCheckState() then
      g_CommonInviteData.roomInivite_notNotify_startTime = AccountManager:getSvrTime()
    else
      g_CommonInviteData.roomInivite_notNotify_startTime = 0
    end
  elseif msg.type == self.define.inviteType.applyFriend then
    if self.view:GetCheckState() then
      g_CommonInviteData.applyFriend_notNotify_startTime = AccountManager:getSvrTime()
    else
      g_CommonInviteData.applyFriend_notNotify_startTime = 0
    end
  elseif msg.type == self.define.inviteType.homelandInivte then
    if self.view:GetCheckState() then
      g_CommonInviteData.homelandInvite_notNotify_startTime = AccountManager:getSvrTime()
    else
      g_CommonInviteData.homelandInvite_notNotify_startTime = 0
    end
  end
end

function common_inviteCtrl:Btn_agreeClick()
  local msgInfo = g_CommonInviteData.msg[1]
  if msgInfo and msgInfo.type == "Applyfriend" then
    local eventTb = {
      cid = tostring(G_GetFromMapid()),
      game_session_id = g_game_session_id,
      object_uin = self.reportData.uin
    }
    standReportEvent(1003, "FRIEND_REQUEST_POPUP", "Accept", "friend_accept", eventTb)
  else
    local eventTb = {
      standby1 = self.reportData.uin,
      standby2 = self.reportData.from,
      standby3 = self.reportData.label_type,
      standby4 = self.reportData.label_id,
      standby5 = self.reportData.label,
      standby6 = self.reportData.showtime
    }
    standReportEvent(2801, "INVITE_POP_UP", "Accept", "click", eventTb)
  end
  if msgInfo then
    if msgInfo.type == self.define.inviteType.teamInvite then
      self:DoTeamInvite(msgInfo)
    elseif msgInfo.type == self.define.inviteType.roomInvite then
      self:DoRoomInvite(msgInfo)
    elseif msgInfo.type == self.define.inviteType.applyFriend then
      self:DoFriendApply(msgInfo)
    elseif msgInfo.type == self.define.inviteType.homelandInivte then
      self:DoHomelandInvite(msgInfo)
    end
  end
end

function common_inviteCtrl:Btn_cancelClick()
  local msgInfo = g_CommonInviteData.msg[1]
  if msgInfo and msgInfo.type == "Applyfriend" then
    local eventTb = {
      cid = tostring(G_GetFromMapid()),
      game_session_id = g_game_session_id,
      object_uin = self.reportData.uin
    }
    standReportEvent(1003, "FRIEND_REQUEST_POPUP", "Accept", "friend_reject", eventTb)
  else
    local eventTb = {
      standby1 = self.reportData.uin,
      standby2 = self.reportData.from,
      standby3 = self.reportData.label_type,
      standby4 = self.reportData.label_id,
      standby5 = self.reportData.label,
      standby6 = self.reportData.showtime
    }
    standReportEvent(2801, "INVITE_POP_UP", "Ignore", "click", eventTb)
  end
  if msgInfo then
    self:DoNextInfo(msgInfo)
  end
end

function common_inviteCtrl:CheckClick()
  local eventTb = {
    standby1 = self.reportData.uin,
    standby2 = self.reportData.from,
    standby3 = self.reportData.label_type,
    standby4 = self.reportData.label_id,
    standby5 = self.reportData.label
  }
  standReportEvent(2801, "INVITE_POP_UP", "Mute", "click", eventTb)
  local msgInfo = g_CommonInviteData.msg[1]
  if msgInfo then
    self:RecordNoShowFrameTime(msgInfo)
  end
end

function common_inviteCtrl:KillThread()
  if self.showTimeThread then
    threadpool:kick(self.showTimeThread)
    self.showTimeThread = nil
  end
  if self.delayReprot then
    threadpool:kick(self.delayReprot)
    self.delayReprot = nil
  end
end

function common_inviteCtrl:ShowDownTime()
  local cfg = ns_version.common_invite_config
  if cfg == nil then
    return
  end
  local cd = self.define.defalutTime
  local msgInfo = g_CommonInviteData.msg[1]
  if msgInfo then
    if msgInfo.type == self.define.inviteType.teamInvite then
      cd = cfg.team.cd or self.define.defalutTime
    elseif msgInfo.type == self.define.inviteType.roomInvite then
      cd = cfg.room.cd or self.define.defalutTime
    elseif msgInfo.type == self.define.inviteType.applyFriend then
      cd = cfg.friend.cd or self.define.defalutTime
    elseif msgInfo.type == self.define.inviteType.homelandInivte then
      cd = cfg.homeland.cd or self.define.defalutTime
    end
    local curTime = getServerTime() + cd
    local leftTime = 0
    
    local function func()
      leftTime = curTime - getServerTime()
      self.view:ShowDownTimeText(leftTime)
      self.reportData.showtime = cd - leftTime
      if leftTime <= 0 then
        self:DoNextInfo(msgInfo)
      end
    end
    
    self.showTimeThread = threadpool:timer(cd + 1, 1, func, nil)
  end
end
