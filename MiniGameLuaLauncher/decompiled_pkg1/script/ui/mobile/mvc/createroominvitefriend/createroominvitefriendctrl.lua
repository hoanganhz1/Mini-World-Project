local CreateRoomInviteFriendCtrl = Class("CreateRoomInviteFriendCtrl", ClassList.UIBaseCtrl)
local MaxFriends = 120

function CreateRoomInviteFriendCtrl:Create(param)
  return ClassList.CreateRoomInviteFriendCtrl.new(param)
end

function CreateRoomInviteFriendCtrl:Init(param)
  self.define.sceneid = param.sceneid
  self.define.closecb = param.closecb
end

function CreateRoomInviteFriendCtrl:Start()
  self.view:initListView(MaxFriends)
end

function CreateRoomInviteFriendCtrl:onShow()
  self:myOnlineFriendsRefreshUpdate()
end

function CreateRoomInviteFriendCtrl:loadFriendList()
  local allFriends = self.model:GetMyFriends()
  self.view:showFriendListView(allFriends)
  self.view:RefreshInviteState()
end

function CreateRoomInviteFriendCtrl:onAllInviteFriendClick()
  local friendsUinStr = ""
  local standby5 = self:getReportStandby5()
  for i = 1, MaxFriends do
    local inviteFriend = getglobal("CreateRoomInviteFriend" .. i)
    local inviteBtn = getglobal("CreateRoomInviteFriend" .. i .. "InviteBtn")
    local invited = getglobal("CreateRoomInviteFriend" .. i .. "Invited")
    local cancelInvite = getglobal("CreateRoomInviteFriend" .. i .. "CancelInvite")
    local uin = inviteFriend:GetClientID()
    local fridData = GetFriendDataByUin(uin)
    if 1 < uin and IsNotBlackUin(uin) and fridData.is_online then
      inviteBtn:Hide()
      invited:Show()
      cancelInvite:Show()
      CreateRoomInviteFriendMgr:saveInviteFriendInfo(1, uin, standby5)
      friendsUinStr = friendsUinStr .. uin .. ","
    end
  end
  self:reportEvents("All_user_invite", "click", {
    standby3 = friendsUinStr,
    standby5 = self:getReportStandby5()
  })
  GetInst("UIManager"):Close("CreateRoomInviteFriend")
  if self.define.closecb then
    self.define.closecb()
  end
end

function CreateRoomInviteFriendCtrl:onShareInviteBtnClick()
end

function CreateRoomInviteFriendCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  self.define.sceneid = incomingParam.sceneid
  self.view:ShowTopTabView()
  self.view:updateInviteFriendFrameTab(1)
  self.view:ShowBottomInviteButton(true)
  self:loadFriendList()
  self:reportEvents("popup", "view", {
    cid = 0,
    standby5 = self:getReportStandby5()
  })
end

function CreateRoomInviteFriendCtrl:onFriendTabClick()
  local standby5 = self:getReportStandby5()
  self.view:updateInviteFriendFrameTab(1, standby5)
  self:loadFriendList()
  self.view:ShowBottomInviteButton(true)
  self:reportEvents("Friend_tab", "click", {
    cid = 0,
    standby5 = self:getReportStandby5()
  })
end

function CreateRoomInviteFriendCtrl:onGroupTabClick()
  local standby5 = self:getReportStandby5()
  self.view:updateInviteFriendFrameTab(2, standby5)
  self.view:ShowBottomInviteButton(false)
  local groupData = GetGroupListData() or {}
  self.view:showGroupListView(groupData)
  self:reportEvents("Group_tab", "click", {
    cid = 0,
    standby5 = self:getReportStandby5()
  })
end

function CreateRoomInviteFriendCtrl:onRecentPlayerTabClick()
  local standby5 = self:getReportStandby5()
  self.view:updateInviteFriendFrameTab(3, standby5)
  self.view:ShowBottomInviteButton(false)
  self.model:UpdateRecentPlayers(function(recentPlayers)
    self.view:showRecentPlayerListView(recentPlayers)
  end)
  self:reportEvents("Recent_tab", "click", {
    cid = 0,
    standby5 = self:getReportStandby5()
  })
end

function CreateRoomInviteFriendCtrl:onGroupItemInviteBtnClick()
  local index = this:GetParentFrame():GetClientID()
  local group = getglobal("CreateRoomInviteGroup" .. index)
  local inviteBtn = getglobal("CreateRoomInviteGroup" .. index .. "InviteBtn")
  local inviteBtnNormal = getglobal("CreateRoomInviteGroup" .. index .. "InviteBtnNormal")
  local inviteBtnPushed = getglobal("CreateRoomInviteGroup" .. index .. "InviteBtnPushedBG")
  inviteBtn:Disable()
  inviteBtnNormal:SetGray(true)
  inviteBtnPushed:SetGray(true)
  local groupData = GetGroupListData()
  local aGroupData = groupData[index]
  CreateRoomInviteFriendMgr:saveInviteGroupInfo(2, aGroupData)
  print("groupData=", aGroupData)
  self:reportEvents("Group_invite", "click", {
    cid = 0,
    standby3 = aGroupData.lord,
    standby5 = self:getReportStandby5()
  })
end

function CreateRoomInviteFriendCtrl:OnCloseClick()
  GetInst("UIManager"):Close("CreateRoomInviteFriend")
  if self.define.closecb then
    self.define.closecb()
  end
end

function CreateRoomInviteFriendCtrl:onFriendItemInviteBtnClick()
  local uin = this:GetParentFrame():GetClientID()
  print("onFriendItemInviteBtnClick uin = ", uin)
  local parentName = this:GetParentFrame():GetName()
  this:Hide()
  getglobal(parentName .. "Invited"):Show()
  getglobal(parentName .. "CancelInvite"):Show()
  print("testAllInviteTime - 1 ", os.clock())
  local myVer = math.floor(GetClientInfo():clientVersion() / 256)
  local parentObj = this:GetParent()
  local fridData = GetFriendDataByUin(uin, true)
  if fridData and not fridData.is_online then
    if myVer ~= math.floor(fridData.clt_ver / 256) then
      ShowGameTips(GetS(26002))
      return
    end
    local standby5 = self:getReportStandby5()
    CreateRoomInviteFriendMgr:saveOfflineInviteInfo(1, uin, standby5)
  elseif fridData then
    if myVer ~= math.floor(fridData.clt_ver / 256) then
      ShowGameTips(GetS(26002))
      return
    end
    if 1 < uin then
      local standby5 = self:getReportStandby5()
      self:reportEvents("User_id", "click", {
        cid = 0,
        standby3 = uin,
        standby5 = standby5
      })
      CreateRoomInviteFriendMgr:saveInviteFriendInfo(1, uin, standby5)
    end
  else
    local recentPlayer = self.model:GetRecentPlayers()
    if not recentPlayer or #recentPlayer == 0 then
      return
    end
    local rplayer
    for i, v in ipairs(recentPlayer) do
      if v.uin == uin then
        rplayer = v
      end
      if v.is_online and v.uin == uin then
        if myVer ~= math.floor(v.l_recentInfo.version / 256) then
          ShowGameTips(GetS(26002))
          return
        end
        self:reportEvents("Recent_invite", "click", {
          standby3 = uin,
          standby5 = self:getReportStandby5()
        })
        local standby5 = self:getReportStandby5()
        CreateRoomInviteFriendMgr:saveInviteFriendInfo(3, uin, standby5)
        return
      end
    end
    if myVer ~= math.floor(rplayer.l_recentInfo.version / 256) then
      ShowGameTips(GetS(26002))
      return
    end
    local standby5 = self:getReportStandby5()
    CreateRoomInviteFriendMgr:saveOfflineInviteInfo(3, uin, standby5)
  end
  self.view:refreshInviteAllBtnState()
end

function CreateRoomInviteFriendCtrl:onFriendItemHeadBtnClick()
  local uin = this:GetParentFrame():GetClientID()
  print("merci uin ", uin)
  local fridData = GetFriendDataByUin(uin)
  if fridData == nil then
    if recentPlaymate.playersData[uin] then
      fridData = recentPlaymate.playersData[uin]
    else
      return
    end
  end
  local userinfo = {}
  userinfo.name = fridData.name
  userinfo.uin = fridData.uin
  userinfo.model = fridData.headmodel
  userinfo.skin = fridData.headskin
  userinfo.hasAvatar = fridData.HasAvatar
  userinfo.frameid = fridData.headframe
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/common",
    "iniui/miniworld/userInfoInteract"
  })
  GetInst("MiniUIManager"):OpenUI("main_userinfocard", "miniui/miniworld/userInfoInteract", "main_userinfocardAutoGen", userinfo)
end

function CreateRoomInviteFriendCtrl:myOnlineFriendsRefreshUpdate()
  local function doRefresh(box)
    for i = 1, MaxFriends do
      local fridUi = getglobal("CreateRoomInviteFriend" .. i)
      
      local top = fridUi:GetRealTop()
      local boxtop = box:GetRealTop()
      local offsetHeight = top - boxtop
      if fridUi:IsShown() and offsetHeight <= 410 then
        local uin = fridUi:GetClientID()
        local fridData = GetFriendDataByUin(uin)
        if fridData and fridData.needpull and fridData.needpull < 3 then
          print("\229\165\189\229\143\139>>\232\175\183\230\177\130Uin=", uin, ",Name=", fridData.name)
          fridData.needpull = fridData.needpull + 1
          local code, ret = BuddyManager:query_friend_info(fridData.uin)
          if not box:IsShown() then
            print("\229\165\189\229\143\139>>\232\175\183\230\177\130Uin=", uin, " box\230\156\170\230\152\190\231\164\186 ,Name=", fridData.name)
          end
          if code == ErrorCode.OK then
            OnFriendInfo(ret)
          else
            ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
          end
        else
        end
      end
    end
  end
  
  threadpool:work(function()
    print("\229\165\189\229\143\139>>\229\174\154\230\151\182\229\136\183\230\150\176\229\165\189\229\143\139\231\138\182\230\128\129-\229\188\128\229\144\175")
    local box = getglobal("CreateRoomInviteFriendBox")
    while box and box:IsShown() do
      threadpool:wait(2)
      doRefresh(box)
    end
    print("\229\165\189\229\143\139>>\229\174\154\230\151\182\229\136\183\230\150\176\229\165\189\229\143\139\231\138\182\230\128\129-\229\133\179\233\151\173")
  end)
end

function CreateRoomInviteFriendCtrl:getReportStandby5()
  if self.define.sceneid then
    if self.define.sceneid == 1303 then
      return 2
    elseif self.define.sceneid == 13 then
      return 3
    elseif self.define.sceneid == 1302 then
      return 4
    end
  end
  return 1
end

function CreateRoomInviteFriendCtrl:reportEvents(compId, eventCode, extendParam)
  standReportEvent("1304", "ROOM_INVITE_POPUP", compId, eventCode, extendParam)
  print("CreateRoomInviteFriend reportEvent:", "1304", "ROOM_INVITE_POPUP", compId, eventCode, extendParam)
end

function CreateRoomInviteFriendCtrl:onCancelInviteBtnClick()
  local uin = this:GetParentFrame():GetClientID()
  CreateRoomInviteFriendMgr:deleteInviteFriendInfo(uin)
  local parentName = this:GetParentFrame():GetName()
  local inviteBtn = getglobal(parentName .. "InviteBtn")
  local invited = getglobal(parentName .. "Invited")
  local cancelInvite = getglobal(parentName .. "CancelInvite")
  inviteBtn:Show()
  invited:Hide()
  cancelInvite:Hide()
  self.view:RefreshInviteState(true)
end

return CreateRoomInviteFriendCtrl
