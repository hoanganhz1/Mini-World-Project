local CreateRoomInviteFriendView = Class("CreateRoomInviteFriendView", ClassList.UIBaseView)
local canInviteFriend = false
local MaxFriendNum = 120
local MaxRecentPlayer = 120
local InviteFriendFrameTab = {
  {
    tabName = "CreateRoomInviteFriendSwitchFriendBtn",
    box = "CreateRoomInviteFriendBox",
    reportName = "Friend_tab"
  },
  {
    tabName = "CreateRoomInviteFriendSwitchGroupBtn",
    box = "CreateRoomInviteGroupBox",
    reportName = "Group_tab"
  },
  {
    tabName = "CreateRoomInviteFriendSwitchRecentPlayerBtn",
    box = "CreateRoomInviteRecentPlayerBox",
    reportName = "Recent_tab"
  }
}

function CreateRoomInviteFriendView:Create(param)
  return ClassList.CreateRoomInviteFriendView.new(param)
end

function CreateRoomInviteFriendView:Init()
  self.btn_invite_all = getglobal("CreateRoomInviteFriendAllInviteBtn")
  self.btn_invite_all_normal = getglobal("CreateRoomInviteFriendShareInviteBtnNormal")
  self.btn_invite_other = getglobal("CreateRoomInviteFriendShareInviteBtn")
  self.empty_img = getglobal("CreateRoomInviteFriendNoPlayer")
  self.empty_text = getglobal("CreateRoomInviteFriendEmptyTxt")
end

function CreateRoomInviteFriendView:ShowTopTabView()
  if not friendservice.groupchat_switch then
    getglobal("CreateRoomInviteFriendSwitchGroupBtn"):Hide()
  end
  local showTab = 0
  for i = 1, #InviteFriendFrameTab do
    local tab = getglobal(InviteFriendFrameTab[i].tabName)
    if tab:IsShown() then
      showTab = showTab + 1
      tab:SetPoint("BOTTOMLEFT", "CreateRoomInviteFriendBkgMiddle", "TOPLEFT", 130 * (showTab - 1) + 20, -1)
    end
  end
end

function CreateRoomInviteFriendView:updateInviteFriendFrameTab(index, standby5Str)
  if index then
    for i = 1, #InviteFriendFrameTab do
      local tabName = InviteFriendFrameTab[i].tabName
      local tabBox = getglobal(InviteFriendFrameTab[i].box)
      local tabBtn = getglobal(tabName)
      local tabBtnName = getglobal(tabName .. "Name")
      local tabBtnPic = getglobal(tabName .. "Pic")
      if i == index then
        tabBtn:SetSize(120, 49)
        tabBtnName:SetTextColor(76, 76, 76)
        tabBtnPic:SetTexUV("tab_up_h")
        tabBox:Show()
      else
        tabBtn:SetSize(120, 46)
        tabBtnName:SetTextColor(191, 228, 227)
        tabBtnPic:SetTexUV("tab_up_n")
        tabBox:Hide()
      end
    end
  end
  if not index or not InviteFriendFrameTab[index].reportName then
    return
  end
  standReportEvent("1304", "ROOM_INVITE_POPUP", InviteFriendFrameTab[index].reportName, "click", {cid = 0, standby5 = standby5Str})
end

function CreateRoomInviteFriendView:initListView(maxLens)
  for i = 1, maxLens do
    local inviteFriend = getglobal("CreateRoomInviteFriend" .. i)
    inviteFriend:SetPoint("top", "CreateRoomInviteFriendBoxPlane", "top", 0, (i - 1) * 119)
    inviteFriend:Hide()
    local inviteGroup = getglobal("CreateRoomInviteGroup" .. i)
    inviteGroup:SetPoint("top", "CreateRoomInviteGroupBoxPlane", "top", 0, (i - 1) * 119)
    inviteGroup:Hide()
    local recentFriend = getglobal("CreateRoomInviteRecentPlayer" .. i)
    recentFriend:SetPoint("top", "CreateRoomInviteRecentPlayerBoxPlane", "top", 0, (i - 1) * 119)
    recentFriend:Hide()
  end
end

function CreateRoomInviteFriendView:ShowNoFriendView(bShow, string)
  if bShow then
    self.empty_img:Show()
    self.empty_text:Show()
  else
    self.empty_img:Hide()
    self.empty_text:Hide()
  end
  if string then
    self.empty_text:SetText(string)
  end
end

function CreateRoomInviteFriendView:showFriendListView(friendsData)
  if #friendsData ~= 0 then
    self:ShowNoFriendView(false)
  else
    self:ShowNoFriendView(true, GetS(50191))
  end
  canInviteFriend = false
  for i = 1, MaxFriendNum do
    local fridUi = getglobal("CreateRoomInviteFriend" .. i)
    if i <= #friendsData then
      local fridData = friendsData[i]
      print("showFriendListView data", fridData.is_online, fridData.needpull)
      fridUi:Show()
      fridUi:SetClientID(fridData.uin)
      getglobal(fridUi:GetName() .. "Invited"):Hide()
      getglobal(fridUi:GetName() .. "CancelInvite"):Hide()
      if fridData.needpull == 1 then
        getglobal(fridUi:GetName() .. "Name"):SetText("???")
        getglobal(fridUi:GetName() .. "HeadIcon"):SetTexture("items/hand.png")
        getglobal(fridUi:GetName() .. "InviteBtn"):Disable()
      else
        UpdateFriendHeadButton(fridUi:GetName() .. "Head", fridData)
        getglobal(fridUi:GetName() .. "Name"):SetText(fridData.name or "", 61, 69, 70)
        local briefInfo = ClientCurGame.findPlayerInfoByUin and ClientCurGame:findPlayerInfoByUin(fridData.uin) or nil
        local isInvited = CreateRoomInviteFriendMgr:isUinInvited(fridData.uin)
        if briefInfo or isInvited then
          getglobal(fridUi:GetName() .. "Invited"):Show()
          getglobal(fridUi:GetName() .. "InviteBtn"):Hide()
          getglobal(fridUi:GetName() .. "CancelInvite"):Show()
        else
          getglobal(fridUi:GetName() .. "InviteBtn"):Show()
          getglobal(fridUi:GetName() .. "Invited"):Hide()
          getglobal(fridUi:GetName() .. "CancelInvite"):Hide()
        end
      end
      getglobal(fridUi:GetName() .. "ClientVersion"):SetText(GetS(528) .. ":" .. GetClientInfo():clientVersionToStr(fridData.clt_ver))
      getglobal(fridUi:GetName() .. "Uin"):SetText(GetS(4714, getShortUin(fridData.uin or 0)))
      local selfVer = GetClientInfo():clientVersion()
      if math.floor(fridData.clt_ver / 256) ~= math.floor(selfVer / 256) then
        getglobal(fridUi:GetName() .. "NotSameVersion"):Show()
        getglobal(fridUi:GetName() .. "InviteBtn"):Hide()
      else
        getglobal(fridUi:GetName() .. "NotSameVersion"):Hide()
        getglobal(fridUi:GetName() .. "InviteBtn"):Enable()
        getglobal(fridUi:GetName() .. "InviteBtnNormal"):SetGray(false)
      end
      if not fridData.is_online then
        getglobal(fridUi:GetName() .. "HeadIcon"):SetGray(true)
        getglobal(fridUi:GetName() .. "HeadFrameNormal"):SetGray(true)
        getglobal(fridUi:GetName() .. "InviteBtn"):SetGray(true)
        getglobal(fridUi:GetName() .. "InviteBtn"):Disable()
      else
        getglobal(fridUi:GetName() .. "HeadIcon"):SetGray(false)
        getglobal(fridUi:GetName() .. "HeadFrameNormal"):SetGray(false)
        getglobal(fridUi:GetName() .. "InviteBtn"):SetGray(false)
        getglobal(fridUi:GetName() .. "InviteBtn"):Enable()
        if getglobal(fridUi:GetName() .. "InviteBtn"):IsShown() then
          canInviteFriend = true
        end
      end
    else
      fridUi:Hide()
    end
  end
  local planeHight = #friendsData * 119
  if planeHight < 380 then
    planeHight = 380
  end
  getglobal("CreateRoomInviteFriendBoxPlane"):SetSize(910, planeHight)
  self:refreshInviteAllBtnState(canInviteFriend)
end

function CreateRoomInviteFriendView:showRecentPlayerListView(recentPlayers)
  if #recentPlayers ~= 0 then
    self:ShowNoFriendView(false)
  else
    self:ShowNoFriendView(true, GetS(9322))
  end
  for i = 1, MaxRecentPlayer do
    local fridUi = getglobal("CreateRoomInviteRecentPlayer" .. i)
    if i <= #recentPlayers then
      local fridData = recentPlayers[i]
      if fridData then
        fridUi:Show()
        fridUi:SetClientID(fridData.uin)
        getglobal(fridUi:GetName() .. "Invited"):Hide()
        getglobal(fridUi:GetName() .. "CancelInvite"):Hide()
        if fridData.needpull == 1 then
          getglobal(fridUi:GetName() .. "Name"):SetText(FriendMgr:GetNullName())
          getglobal(fridUi:GetName() .. "HeadIcon"):SetTexture("items/hand.png")
          getglobal(fridUi:GetName() .. "InviteBtn"):Disable()
          getglobal(fridUi:GetName() .. "InviteBtnNormal"):SetGray(true)
        else
          UpdateFriendHeadButton(fridUi:GetName() .. "Head", fridData)
          local Name = getglobal(fridUi:GetName() .. "Name")
          G_VipNamePreFixEntrency(getglobal(fridUi:GetName() .. "Name"), fridData.uin, fridData.name or "", {
            r = 61,
            g = 69,
            b = 70
          })
          if fridData.is_online then
            getglobal(fridUi:GetName() .. "InviteBtn"):Show()
          else
            getglobal(fridUi:GetName() .. "InviteBtn"):Hide()
          end
          getglobal(fridUi:GetName() .. "ClientVersion"):SetText(GetS(528) .. ":" .. GetClientInfo():clientVersionToStr(fridData.l_recentInfo.version))
          getglobal(fridUi:GetName() .. "RecentInfo"):SetText(GetS(9321, fridData.l_recentInfo.roomName or ""))
        end
        local isInvited = CreateRoomInviteFriendMgr:isUinInvited(fridData.uin)
        if isInvited then
          getglobal(fridUi:GetName() .. "Invited"):Show()
          getglobal(fridUi:GetName() .. "CancelInvite"):Show()
          getglobal(fridUi:GetName() .. "InviteBtn"):Hide()
        else
          getglobal(fridUi:GetName() .. "InviteBtn"):Show()
          getglobal(fridUi:GetName() .. "Invited"):Hide()
          getglobal(fridUi:GetName() .. "CancelInvite"):Hide()
          getglobal(fridUi:GetName() .. "InviteBtn"):Enable()
          getglobal(fridUi:GetName() .. "InviteBtnNormal"):SetGray(false)
        end
        getglobal(fridUi:GetName() .. "Uin"):SetText(GetS(4714, getShortUin(fridData.uin or 0)))
      end
      if not fridData.is_online then
        getglobal(fridUi:GetName() .. "HeadIcon"):SetGray(true)
        getglobal(fridUi:GetName() .. "HeadFrameNormal"):SetGray(true)
        getglobal(fridUi:GetName() .. "InviteBtn"):Disable()
        getglobal(fridUi:GetName() .. "InviteBtn"):SetGray(true)
      else
        getglobal(fridUi:GetName() .. "HeadIcon"):SetGray(false)
        getglobal(fridUi:GetName() .. "HeadFrameNormal"):SetGray(false)
        getglobal(fridUi:GetName() .. "InviteBtn"):SetGray(false)
        getglobal(fridUi:GetName() .. "InviteBtn"):Enable()
      end
      local selfVer = GetClientInfo():clientVersion()
      if math.floor(fridData.l_recentInfo.version / 256) ~= math.floor(selfVer / 256) then
        getglobal(fridUi:GetName() .. "NotSameVersion"):Show()
        getglobal(fridUi:GetName() .. "InviteBtn"):Hide()
      else
        getglobal(fridUi:GetName() .. "NotSameVersion"):Hide()
      end
    else
      fridUi:Hide()
    end
  end
  local planeHight = #recentPlayers * 119
  if planeHight < 380 then
    planeHight = 380
  end
  getglobal("CreateRoomInviteRecentPlayerBoxPlane"):SetSize(910, planeHight)
end

function CreateRoomInviteFriendView:showGroupListView(groupData)
  if #groupData ~= 0 then
    self:ShowNoFriendView(false)
  else
    self:ShowNoFriendView(true, GetS(50195))
  end
  for i = 1, MaxFriendNum do
    local groupUi = getglobal("CreateRoomInviteGroup" .. i)
    local groupName = getglobal(groupUi:GetName() .. "Name")
    local groupNumber = getglobal(groupUi:GetName() .. "Number")
    local groupIcon = getglobal(groupUi:GetName() .. "HeadIcon")
    local inviteBtn = getglobal(groupUi:GetName() .. "InviteBtn")
    local inviteBtnNormal = getglobal(groupUi:GetName() .. "InviteBtnNormal")
    local inviteBtnPushed = getglobal(groupUi:GetName() .. "InviteBtnPushedBG")
    if i <= #groupData then
      local aData = groupData[i]
      groupUi:Show()
      groupUi:SetClientID(i)
      groupName:SetText(groupData[i].groupname)
      groupNumber:SetText(GetS(31025, #groupData[i].members or 0))
      groupIcon:SetTexture(groupChat_getHeadIconFullPath(groupData[i].lord))
      inviteBtn:Enable()
      inviteBtnNormal:SetGray(false)
      inviteBtnPushed:SetGray(false)
      if CreateRoomInviteFriendMgr:isGroupIdInvited(aData.groupid) then
        inviteBtn:Disable()
        inviteBtnNormal:SetGray(true)
        inviteBtnPushed:SetGray(true)
      end
    else
      groupUi:Hide()
    end
  end
  local groupHeight = #groupData * 120
  if groupHeight < 380 then
    groupHeight = 380
  end
  getglobal("CreateRoomInviteGroupBoxPlane"):SetSize(910, groupHeight)
end

function CreateRoomInviteFriendView:refreshInviteAllBtnState(isCanInvite)
  if isCanInvite == nil then
    local canInviteNum = 0
    for i = 1, MaxFriendNum do
      local fridUI = getglobal("CreateRoomInviteFriend" .. i)
      if fridUI:IsShown() then
        local inviteBtn = getglobal(fridUI:GetName() .. "InviteBtn")
        if inviteBtn:IsShown() and inviteBtn:IsEnable() then
          canInviteNum = canInviteNum + 1
        end
      else
        break
      end
    end
    if canInviteNum <= 0 then
      self.btn_invite_all:Disable()
      self.btn_invite_all_normal:SetGray(true)
    end
  elseif isCanInvite then
    self.btn_invite_all:Enable()
    self.btn_invite_all_normal:SetGray(false)
  else
    self.btn_invite_all:Disable()
    self.btn_invite_all_normal:SetGray(true)
  end
end

function CreateRoomInviteFriendView:ShowBottomInviteButton(bShow)
  if bShow then
    self.btn_invite_all:Show()
    self.btn_invite_other:Hide()
    self.btn_invite_all:SetPoint("bottom", "CreateRoomInviteFriendBkg", "bottom", 0, -23)
  else
    self.btn_invite_all:Hide()
    self.btn_invite_other:Hide()
  end
end

function CreateRoomInviteFriendView:RefreshInviteState(bCanInvite)
  bCanInvite = bCanInvite or canInviteFriend
  if bCanInvite then
    self.btn_invite_all:Enable()
    self.btn_invite_all_normal:SetGray(false)
  else
    self.btn_invite_all:Disable()
    self.btn_invite_all_normal:SetGray(true)
  end
end

return CreateRoomInviteFriendView
