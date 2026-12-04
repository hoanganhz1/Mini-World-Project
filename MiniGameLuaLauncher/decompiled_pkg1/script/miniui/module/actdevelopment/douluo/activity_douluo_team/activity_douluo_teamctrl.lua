local activity_douluo_teamCtrl = Class("activity_douluo_teamCtrl", ClassList.UIBaseCtrl)

function activity_douluo_teamCtrl:Create(param)
  return ClassList.activity_douluo_teamCtrl.new(param)
end

function activity_douluo_teamCtrl:Init(param)
  self.super:Init(param)
end

function activity_douluo_teamCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function activity_douluo_teamCtrl:Refresh()
  self.super:Refresh()
  self:getServerMsg()
  standReportEvent("9814", "MINI_DOULUO_BUILD_TEAM", "-", "view")
end

function activity_douluo_teamCtrl:sortTeamList()
  if not self.mainMsg.team then
    return
  end
  table.sort(self.mainMsg.team, function(a, b)
    if a.uin == AccountManager:getUin() then
      return true
    elseif b.uin == AccountManager:getUin() then
      return false
    else
      return a.uin < b.uin
    end
  end)
end

function activity_douluo_teamCtrl:getServerMsg()
  local skinModel = AccountManager:getRoleSkinModel()
  local skinId = 0
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      skinId = skinDef.ID
    end
  end
  local module = AccountManager:getRoleModel()
  local param = {
    role_module = tostring(module) .. "_" .. skinId,
    role_name = AccountManager:getNickName()
  }
  GetInst("ActivityDouluoService"):ReqMainDatas(param, self:handler(self, self.ReqMainDatasCallback))
end

function activity_douluo_teamCtrl:ReqMainDatasCallback(msg)
  self.mainMsg = msg
  if self.mainMsg and GetInst("MiniUIManager"):IsShown("activity_douluo_teamAutoGen") then
    if tolua.isnull(self.view.root) then
      return
    end
    self:sortTeamList()
    self:setSelfItem()
    self:setTeamListView()
    self.view:RefreshHuan()
  end
end

function activity_douluo_teamCtrl:Reset()
  self.view:ResetAllBodyView()
  self.super:Reset()
end

function activity_douluo_teamCtrl:FGUIHandleEvent(eventName)
end

function activity_douluo_teamCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("activity_douluo_teamAutoGen", true)
  local mainCtrl = GetInst("MiniUIManager"):GetCtrl("activity_douluo_main")
  if mainCtrl and mainCtrl.refreshAvatarView then
    mainCtrl:refreshAvatarView()
  end
end

function activity_douluo_teamCtrl:Btn_pullClick(obj, context)
  standReportEvent("9814", "MINI_DOULUO_BUILD_TEAM", "OpenButton", "click")
  if not self.rightSelIndex then
    self:switchTap(1)
  end
  local currentSel = self.view.widgets.ctrlC1:getSelectedIndex()
  if currentSel == 0 then
    self.view.widgets.ctrlC1:setSelectedIndex(1)
  else
    self.view.widgets.ctrlC1:setSelectedIndex(0)
  end
end

function activity_douluo_teamCtrl:Btn_tab_h01Click(obj, context)
  self.view.widgets.btn_tab_h01:getController("button"):setSelectedIndex(1)
  self.view.widgets.btn_tab_h02:getController("button"):setSelectedIndex(0)
  if self.rightSelIndex ~= 1 then
    self:switchTap(1)
  end
end

function activity_douluo_teamCtrl:Btn_tab_h02Click(obj, context)
  self.view.widgets.btn_tab_h01:getController("button"):setSelectedIndex(0)
  self.view.widgets.btn_tab_h02:getController("button"):setSelectedIndex(1)
  if self.rightSelIndex ~= 2 then
    self:switchTap(2)
  end
end

function activity_douluo_teamCtrl:checkInTeam(beCheckUin)
  if not self.mainMsg or not self.mainMsg.team then
    return false
  end
  local isInTeam = false
  for i = 1, #self.mainMsg.team do
    if self.mainMsg.team[i].uin == beCheckUin then
      isInTeam = true
      break
    end
  end
  return isInTeam
end

function activity_douluo_teamCtrl:PullUpFrientListData()
  if self.rightSelIndex ~= 1 or not self.canPullUp then
    return
  end
  if #self.allFriendList > self.currentPage * self.defailtNum then
    self.canPullUp = false
    self.currentPage = self.currentPage + 1
    local len
    if #self.allFriendList > self.currentPage * self.defailtNum then
      len = #self.showFriendList + self.defailtNum
    else
      len = #self.allFriendList
    end
    self.view.widgets.list_friends:setNumItems(len)
    local nodeItem
    for i = #self.showFriendList + 1, len do
      table.insert(self.showFriendList, self.allFriendList[i])
      nodeItem = self.view.widgets.list_friends:getChildAt(i - 1)
      if nodeItem then
        self:setListItemView(nodeItem, self.showFriendList[i])
      end
    end
    self.canPullUp = true
  elseif #self.allFriendList > #self.showFriendList then
    self.canPullUp = false
    self.view.widgets.list_friends:setNumItems(#self.allFriendList)
    local nodeItem
    for i = #self.showFriendList + 1, #self.allFriendList do
      table.insert(self.showFriendList, self.allFriendList[i])
      nodeItem = self.view.widgets.list_friends:getChildAt(i - 1)
      if nodeItem then
        self:setListItemView(nodeItem, self.showFriendList[i])
      end
    end
    self.canPullUp = true
  end
end

function activity_douluo_teamCtrl:switchTap(rightSelIndex)
  self.rightSelIndex = rightSelIndex
  if rightSelIndex == 1 then
    if not self.mainMsg then
      return
    end
    if not self.allFriendList then
      self.allFriendList = {}
      local curFriendList = GetFriendList()
      for i = 1, #curFriendList do
        if curFriendList[i].uin ~= 1000 and curFriendList[i].uin ~= 1000001000 and not self:checkInTeam(curFriendList[i].uin) then
          table.insert(self.allFriendList, curFriendList[i])
        end
      end
      table.sort(self.allFriendList, MyFriendListSorterByLine)
    end
    if not self.currentPage then
      self.currentPage = 1
      self.defailtNum = 10
    end
    if not self.showFriendList then
      self.showFriendList = {}
      for i = 1, #self.allFriendList do
        if i <= self.defailtNum then
          table.insert(self.showFriendList, self.allFriendList[i])
        else
          break
        end
      end
    end
    local len = #self.showFriendList
    self.view.widgets.list_friends:setNumItems(len)
    local nodeItem
    for i = 1, len do
      nodeItem = self.view.widgets.list_friends:getChildAt(i - 1)
      if nodeItem then
        self:setListItemView(nodeItem, self.showFriendList[i])
      end
    end
    self.canPullUp = true
  elseif rightSelIndex == 2 then
    if not self.recentlist then
      self.recentlist = {}
      for key, value in pairs(recentPlaymate.playersData) do
        if value.uin > 0 and not IsMyFriend(value.uin) then
          table.insert(self.recentlist, value)
        end
      end
      table.sort(self.recentlist, MyFriendListSorterByLine)
    end
    local len = #self.recentlist
    self.view.widgets.list_friends:setNumItems(len)
    local nodeItem
    for i = 1, len do
      nodeItem = self.view.widgets.list_friends:getChildAt(i - 1)
      self:setListItemView(nodeItem, self.recentlist[i])
    end
  end
end

function activity_douluo_teamCtrl:setListItemView(nodeItem, playerData)
  local label_name = nodeItem:getChild("n13")
  local label_uin = nodeItem:getChild("n14")
  local label_online = nodeItem:getChild("n15")
  local headicon = nodeItem:getChildByPath("n12.headicon")
  local headframe = nodeItem:getChildByPath("n12.headframe")
  local btn_invite = nodeItem:getChild("n5")
  local lable_invite = nodeItem:getChildByPath("n5.title")
  local online_ctrl = nodeItem:getController("c1")
  if self.rightSelIndex == 1 then
    lable_invite:setText(GetS(103356))
  elseif self.rightSelIndex == 2 then
    lable_invite:setText(GetS(103355))
  end
  setUIObjectHeadPic(headframe, playerData.headframe)
  HeadCtrl:SetPlayerHeadIcoByUin(headicon, playerData.uin, playerData.headmodel, playerData.headskin, playerData.HasAvatar)
  label_uin:setText(tostring(getShortUin(playerData.uin or 0)))
  if playerData.is_online then
    online_ctrl:setSelectedIndex(0)
    label_online:setText(GetS(4715))
  else
    online_ctrl:setSelectedIndex(1)
    label_online:setText(GetS(4716))
  end
  label_name:setText(ReplaceFilterString(playerData.name) or "")
  if not playerData.name or playerData.name == "???" then
    threadpool:work(function()
      local uins = {}
      table.insert(uins, playerData.uin)
      local code, ret = BuddyManager:batch_friend_info(uins)
      if code == ErrorCode.OK then
        playerData.name = ret[tostring(playerData.uin)].baseinfo.RoleInfo.NickName
        print("activity_douluo_teamCtrl:setListItemView->batch_friend_info successd!  uin==", playerData.uin, "NickName==", playerData.name)
        label_name:setText(ReplaceFilterString(playerData.name) or "")
      else
        print("activity_douluo_teamCtrl:setListItemView->batch_friend_info fail!  uin==", playerData.uin, "NickName==", playerData.name)
      end
    end)
  end
end

function activity_douluo_teamCtrl:List_friendsItemRenderer(comp, idx, obj)
  local nodeItem = tolua.cast(obj, "miniui.GComponent")
  local btn_invite = nodeItem:getChild("n5")
  self:RemoveListener(btn_invite)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_invite, UIEventType_Click, function(obj, context)
    local teamCtrl = GetInst("MiniUIManager"):GetCtrl("activity_douluo_team")
    if teamCtrl then
      local playerData
      if teamCtrl.rightSelIndex == 1 then
        playerData = self.showFriendList[idx + 1]
        standReportEvent("9814", "MINI_DOULUO_BUILD_TEAM", "InviteButton", "click")
        if playerData then
          if self.mainMsg and self.mainMsg.team then
            if #self.mainMsg.team >= 7 then
              ShowGameTips(GetS(103360))
            else
              ShowGameTips(GetS(103357))
              local tb = getkv("douluo_invite_friends") or {}
              table.insert(tb, playerData.uin)
              setkv("douluo_invite_friends", tb)
              local showType = friendservice.MSG_SHOW_TYPE and friendservice.MSG_SHOW_TYPE.except_self or 1
              ReqSendInviteChatMessage(AccountManager:getUin(), playerData.uin, AccountManager:getNickName() .. GetS(103359), showType, #self.mainMsg.team, 7, t_share_data.ShareType.DOULUO_TEAM)
            end
          else
            ShowGameTips(GetS(103357))
            local tb = getkv("douluo_invite_friends") or {}
            table.insert(tb, playerData.uin)
            setkv("douluo_invite_friends", tb)
            local showType = friendservice.MSG_SHOW_TYPE and friendservice.MSG_SHOW_TYPE.except_self or 1
            ReqSendInviteChatMessage(AccountManager:getUin(), playerData.uin, AccountManager:getNickName() .. GetS(103359), showType, 1, 7, t_share_data.ShareType.DOULUO_TEAM)
          end
        end
      elseif teamCtrl.rightSelIndex == 2 then
        playerData = self.recentlist[idx + 1]
        standReportEvent("9814", "MINI_DOULUO_BUILD_TEAM", "AddButton", "click")
        if playerData then
          local fridData = GetFriendDataByUin(playerData.uin)
          if fridData then
            ShowGameTips(GetS(103363))
          else
            AddUinAsFriend(playerData.uin)
          end
        end
      end
    end
  end)
  btn_invite:setCustomData({
    key = tonumber(key)
  })
end

function activity_douluo_teamCtrl:allreadyFriend(friendUin)
  local teamCtrl = GetInst("MiniUIManager"):GetCtrl("activity_douluo_team")
  if teamCtrl and self.rightSelIndex == 2 and self.recentlist and friendUin then
    local friendValue
    for key, value in pairs(self.recentlist) do
      if value.uin == friendUin then
        table.remove(self.recentlist, key)
        friendValue = value
      end
    end
    if friendValue then
      local isInFriendList
      for key, value in pairs(self.allFriendList) do
        if value.uin == friendUin then
          isInFriendList = true
        end
      end
      if not isInFriendList then
        table.insert(self.allFriendList, friendValue)
      end
    end
    local len = #self.recentlist
    self.view.widgets.list_friends:setNumItems(len)
    local nodeItem
    for i = 1, len do
      nodeItem = self.view.widgets.list_friends:getChildAt(i - 1)
      self:setListItemView(nodeItem, self.recentlist[i])
    end
  end
end

function activity_douluo_teamCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function activity_douluo_teamCtrl:setTeamListView()
  if not GetInst("MiniUIManager"):GetCtrl("activity_douluo_team") then
    return
  end
  for i = 2, 7 do
    local topInfoItem = self.view.root:getChild("comp_name0" .. tostring(i))
    local avatarItem = self.view.root:getChild("comp_0" .. tostring(i))
    if self.mainMsg.team and self.mainMsg.team[i] then
      topInfoItem:setVisible(true)
      self:setTopInfoItemView(topInfoItem, self.mainMsg.team[i])
      self:setAvatarItemView(avatarItem, self.mainMsg.team[i], 1)
      self.view:ShowOtherBodyView(self.mainMsg.team[i], i)
    elseif self.mainMsg.team and #self.mainMsg.team == i - 1 or not self.mainMsg.team and i == 2 then
      self:setAvatarItemView(avatarItem, nil, 2)
      topInfoItem:setVisible(false)
    else
      self:setAvatarItemView(avatarItem, nil, 3)
      topInfoItem:setVisible(false)
    end
  end
end

function activity_douluo_teamCtrl:setSelfItem()
  local topInfoItem = self.view.root:getChild("comp_name01")
  local avatarItem = self.view.root:getChild("comp_01")
  local titleC1 = topInfoItem:getController("c1")
  local title_name = topInfoItem:getChild("title_name")
  local title_info01 = topInfoItem:getChild("title_info01")
  local title_info02 = topInfoItem:getChild("title_info02")
  titleC1:setSelectedIndex(1)
  title_name:setText(AccountManager:getNickName())
  topInfoItem:setVisible(true)
  title_info01:setText(GetS(103307 + math.floor(self.mainMsg.level_info.level / 10)))
  title_info02:setText(self.mainMsg.level_info.level)
  local avatarC1 = avatarItem:getController("c1")
  local loader_avatar = avatarItem:getChild("loader_avatar")
  avatarC1:setSelectedIndex(1)
  self.view:ShowSelfBodyView()
  local key1 = GetInst("MiniUIEventDispatcher"):addEventListener(loader_avatar, UIEventType_TouchBegin, function(obj, context)
    if self.modelviewTouchBegin then
      self:modelviewTouchBegin(obj, context)
    end
  end)
  local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(loader_avatar, UIEventType_TouchMove, function(obj, context)
    if self.modelviewTouchMove then
      self:modelviewTouchMove(obj, context)
    end
  end)
end

function activity_douluo_teamCtrl:setTopInfoItemView(topInfoItem, teamData)
  local c1 = topInfoItem:getController("c1")
  local title_name = topInfoItem:getChild("title_name")
  local title_info01 = topInfoItem:getChild("title_info01")
  local title_info02 = topInfoItem:getChild("title_info02")
  c1:setSelectedIndex(0)
  title_name:setText(teamData.role_name)
  topInfoItem:setVisible(true)
  title_info01:setText(GetS(103307 + math.floor(teamData.level / 10)))
  title_info02:setText(tostring(teamData.level))
end

function activity_douluo_teamCtrl:setAvatarItemView(avatarItem, teamData, status)
  local c1 = avatarItem:getController("c1")
  local loader_avatar = avatarItem:getChild("loader_avatar")
  local btn_add = avatarItem:getChild("btn_add")
  self:RemoveListener1(loader_avatar)
  self:RemoveListener2(btn_add)
  if status == 1 then
    c1:setSelectedIndex(1)
    local key1 = GetInst("MiniUIEventDispatcher"):addEventListener(loader_avatar, UIEventType_TouchBegin, function(obj, context)
      if self.modelviewTouchBegin then
        self:modelviewTouchBegin(obj, context)
      end
    end)
    local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(loader_avatar, UIEventType_TouchMove, function(obj, context)
      if self.modelviewTouchMove then
        self:modelviewTouchMove(obj, context)
      end
    end)
    loader_avatar:setCustomData({
      key1 = tonumber(key1),
      key2 = tonumber(key2)
    })
  elseif status == 2 then
    c1:setSelectedIndex(2)
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_add, UIEventType_Click, function(obj, context)
      if self.Btn_pullClick then
        self:Btn_pullClick(obj, context)
      end
    end)
    btn_add:setCustomData({
      key = tonumber(key)
    })
  elseif status == 3 then
    c1:setSelectedIndex(0)
  end
end

function activity_douluo_teamCtrl:RemoveListener1(loader_avatar)
  local keydata = loader_avatar:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(loader_avatar, keydata.key1)
    GetInst("MiniUIEventDispatcher"):removeEventListener(loader_avatar, keydata.key2)
  end
end

function activity_douluo_teamCtrl:RemoveListener2(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end

function activity_douluo_teamCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

local start_angle = 0
local start_pos = {x = 0, y = 0}

function activity_douluo_teamCtrl:modelviewTouchBegin(obj, context)
  local loader_avatar = obj
  local viewUI = loader_avatar:getOrInitModelView()
  if viewUI then
    start_pos = context:getInput():getPosition()
    context:captureTouch()
    start_angle = viewUI:getRotateAngle(start_angle)
  end
end

function activity_douluo_teamCtrl:modelviewTouchMove(obj, context)
  local loader_avatar = obj
  local cur_pos = context:getInput():getPosition()
  local viewUI = loader_avatar:getOrInitModelView()
  if viewUI then
    local deltaX = cur_pos.x - start_pos.x
    local cur_angle = start_angle - deltaX
    viewUI:setRotateAngle(cur_angle)
  end
end
