local main_hallCtrl = Class("main_hallCtrl", ClassList.UIBaseCtrl)

function main_hallCtrl:Create(param)
  return ClassList.main_hallCtrl.new(param)
end

function main_hallCtrl:Init(param)
  self.super:Init(param)
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function main_hallCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.config = GetInst("ActivityAnniversaryManager"):getGuardConfig()
  local now = getServerTime()
  self.config.voidAttackStartTime = GetInst("ActivityAnniversaryManager"):getVoidAttackConfig().startTime
  local startTimeT = GetInst("ActivityAnniversaryManager"):convertTimeToStamp(self.config.voidAttackStartTime)
  if now < startTimeT then
    self.view.widgets.tabMain:setSelectedIndex(1)
    self:UpdateTime()
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:UpdateTime()
    end, 1, nil, 0, false)
  else
    self.view.widgets.tabMain:setSelectedIndex(0)
    self.view.widgets.animBlackSmoke:setVisible(true)
  end
  if GetInst("ActivityAnniversaryManager"):GetOpenType() == 2 then
    GetInst("ActivityAnniversaryManager"):SetOpenType(1)
    self.view.widgets.animCloudDismiss:setVisible(true)
    local _trans = self.view.root:getTransition("zhounianqingdian")
    GetInst("MiniUIComponents"):run(_trans, "Transition.play")
  end
end

function main_hallCtrl:Refresh()
  self.super:Refresh()
  standReportEvent("9808", "ANNIVERSARY_MAP", "-", "view")
  self.model:SetGroupX(self.view.widgets.rightFriends:getX())
  self.model:SetGroupY(self.view.widgets.rightFriends:getY())
  self.view.widgets.rightFriends:setX(self.model:GetGroupX() + 462)
  self.view.widgets.btnTfBirthday:setText(GetS(102626))
  self.view.widgets.btnTfGreateWall:setText(GetS(102625))
  self.view.widgets.btnTfSavage:setText(GetS(102627))
  self.view.widgets.tfCreateMatch:setText(GetS(102628))
  self.view.widgets.tfSkin:setText(GetS(102629))
  self.view.widgets.tfWish:setText(GetS(102630))
  self.view.widgets.tfShop:setText(GetS(102631))
  self.view.widgets.tfpatry:setText(GetS(102632))
  self.view.widgets.tfTeamDesc:setText(GetS(102633))
  self.view.widgets.tfActivityTimeDesc:setText(GetS(102624))
  self.view.widgets.tfActivityTimeDesc2:setText(GetS(102624))
  self.view.widgets.tfintroductory_text1:setText(GetS(102641))
  self.view.widgets.tfintroductory_text2:setText(GetS(102642))
  self:SetBtnRightState()
  self:RefreshBtns()
  local _, _, _, m, d = string.find(GetInst("ActivityAnniversaryManager").startTime, "(%d+)-(%d+)-(%d+)")
  local _, _, _, m1, d1 = string.find(GetInst("ActivityAnniversaryManager").endTime, "(%d+)-(%d+)-(%d+)")
  self.view.widgets.tfActivityTime:setText(string.format("%s\230\156\136%s\230\151\165-%s\230\156\136%s\230\151\165", m, d, m1, d1))
  self.view.widgets.tfActivityTime2:setText(string.format("%s\230\156\136%s\230\151\165-%s\230\156\136%s\230\151\165", m, d, m1, d1))
  self.view.widgets.tabFriends:setSelectedIndex(0)
  local friendlist = GetFriendList()
  table.sort(friendlist, MyFriendListSorterByLine)
  local memberList = {}
  for key, value in pairs(friendlist) do
    local fridData
    if value.needpull and value.needpull == 1 then
      fridData = GetFriendDataByUin(value.uin, true)
    else
      fridData = value
    end
    if value.uin == 1000 or self:BolInMembers(value.uin) then
    else
      table.insert(self.model:GetTblFriends(), fridData)
    end
  end
  for index, value in pairs(recentPlaymate.playersData) do
    table.insert(self.model:GetRecentTblFriends(), value)
  end
  local len = #GetInst("ActivityAnniversaryManager"):GetMembers()
  local uin = AccountManager:getUin() or get_default_uin()
  for i = 1, len do
    if GetInst("ActivityAnniversaryManager"):GetMembers()[i] ~= 0 and GetInst("ActivityAnniversaryManager"):GetMembers()[i] ~= uin then
      table.insert(memberList, GetInst("ActivityAnniversaryManager"):GetMembers()[i])
    end
  end
  if 0 < #memberList and ReqPlayerDatas then
    ReqPlayerDatas(memberList, function(uin_datas, userdata)
      for key, value in pairs(uin_datas) do
        self.model:GetTblMembers()[key] = value
        self.model:GetTblMembers()[key].relation = DecodeRelation(0)
      end
      self:RefreshTeamList()
    end)
  else
    self:RefreshTeamList()
  end
  self.view.widgets.listFriends:setNumItems(#self.model:GetTblFriends())
  self:UpdateExchangeNum()
  self:RefreshAwards()
  self:GuideStepTwo()
  self.model:SetAddFriendUin(0)
end

function main_hallCtrl:Reset()
  self.super:Reset()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function main_hallCtrl:FGUIHandleEvent(eventName)
end

function main_hallCtrl:BolInMembers(uin)
  local len = #GetInst("ActivityAnniversaryManager"):GetMembers()
  for i = 1, len do
    if GetInst("ActivityAnniversaryManager"):GetMembers()[i] == uin then
      return true
    end
  end
  return false
end

function main_hallCtrl:RefreshTeamList()
  local len = #GetInst("ActivityAnniversaryManager"):GetMembers()
  self.view.widgets.listTeam:setNumItems(len)
  for i = 1, len do
    local itemObj = self.view.widgets.listTeam:getChildAt(i - 1)
    itemObj:setName(i)
    self:RenderTeamListItem(i, itemObj)
    GetInst("MiniUIEventDispatcher"):addEventListener(itemObj, UIEventType_Click, function(obj, context)
      local index = obj.index
      if index == self.model:GetTabTeamIndex() then
      else
        self.model:SetTabTeamIndex(index)
      end
      if #GetInst("ActivityAnniversaryManager"):GetMembers() > 0 then
        local uin = GetInst("ActivityAnniversaryManager"):GetMembers()[index]
        if uin == 0 then
          if self.model:GetBolFold() == 1 then
            self:BtnRightClick()
          end
        else
          SearchPlayerByUin(uin)
        end
      elseif self.model:GetBolFold() == 1 then
        self:BtnRightClick()
      end
    end)
  end
end

function main_hallCtrl:RefreshAwards()
  self.view.widgets.tfTotalMoney:setText(GetInst("ActivityAnniversaryManager"):GetAwardNum())
  local itemDef = DefMgr:getItemDef(GetInst("ActivityAnniversaryManager"):GetSpecialItemId())
  local url = "items/" .. itemDef.Icon .. ".png"
  self.view.widgets.iconMoney:setURL(url)
  self.view.widgets.iconMoneyGrey:setURL(url)
  self.view.widgets.iconTotalMoney:setURL(url)
  self:updateMoneyTask()
end

function main_hallCtrl:newGuide()
  if not getkv("anniversaryGuideStepOne") then
    self.model:SetBolInGuide(1)
    self.view.widgets.mask:setVisible(true)
    self.view.widgets.guide1:setVisible(true)
    self.view.widgets.iconMoneyController:SetFrameLevel(1006)
    return
  end
end

function main_hallCtrl:GuideStepTwo()
  if getkv("anniversaryGuideStepOne") and not getkv("anniversaryGuideStepTwo") then
    self.model:SetBolInGuide(1)
    self.view.widgets.mask:setVisible(true)
    self.view.widgets.guide2:setVisible(true)
  end
end

function main_hallCtrl:updateMoneyTask()
  local len = #GetInst("ActivityAnniversaryManager"):GetGuardTasks()
  local missionConfigs = GetInst("ActivityAnniversaryManager"):getGuardConfig().mission
  local task, mission
  self.taskIndex = 0
  local bolChange = 1
  for i = 1, len do
    task = GetInst("ActivityAnniversaryManager"):GetGuardTasks()[i]
    mission = missionConfigs[i]
    if task.status == 0 then
      if bolChange == 1 then
        bolChange = 0
        self.view.widgets.tfMoney:setText(mission.bonus[1].num)
        self.view.widgets.tfTeamNums:setText(mission.name)
        self.view.widgets.guardTaskController:setSelectedIndex(1)
      end
    elseif task.status == 1 then
      if bolChange == 1 then
        bolChange = 0
        self.view.widgets.tfMoney:setText(mission.bonus[1].num)
        self.view.widgets.tfTeamNums:setText(mission.name)
        self.view.widgets.guardTaskController:setSelectedIndex(0)
        self.taskIndex = i
        self.model:SetBolGetReward(1)
        self:newGuide()
      end
    elseif task.status == 2 and i == 3 and bolChange == 1 then
      bolChange = 0
      self.view.widgets.tfMoney:setText(mission.bonus[1].num)
      self.view.widgets.tfTeamNums:setText(mission.name)
      self.view.widgets.guardTaskController:setSelectedIndex(2)
    end
  end
end

function main_hallCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function main_hallCtrl:Masklick(obj, context)
end

function main_hallCtrl:BgArchitecturelick(obj, context)
  self.model:SetBolInGuide(0)
  setkv("anniversaryGuideStepTwo", 1)
  self.view.widgets.mask:setVisible(false)
  self.view.widgets.guide2:setVisible(false)
  self:FoldRightPanel()
  GetInst("ActivityAnniversaryManager"):OpenPartyActivityView()
end

function main_hallCtrl:IconMoneyClick(obj, context)
  if self.model:GetBolGetReward() == 1 then
    GetInst("ActivityAnniversaryManager"):reqMission(3, 1, {
      taskId = self.taskIndex
    }, self:handler(self, self.getRewardCalBack))
  end
end

function main_hallCtrl:getRewardCalBack(retstr)
  local ret = safe_string2table(retstr)
  if ret and ret.ret and ret.ret == 0 then
    self.model:SetBolGetReward(0)
    GetInst("ActivityAnniversaryManager"):SetGuardTasks(ret.msg.tasks)
    GetInst("ActivityAnniversaryManager"):SetAwardNum(ret.msg.exchange_num)
    self:updateMoneyTask()
    self:UpdateExchangeNum()
    if self.model:GetBolInGuide() == 1 then
      setkv("anniversaryGuideStepOne", 1)
      self.view.widgets.mask:setVisible(false)
      self.view.widgets.guide1:setVisible(false)
      self.view.widgets.iconMoneyController:SetFrameLevel(-1)
      self:GuideStepTwo()
    end
    if ret.msg and ret.msg.bonus and ret.msg.bonus.share and 0 < #ret.msg.bonus.share then
      GetInst("ActivityAnniversaryManager"):OpenAnniversaryReward(GetInst("ActivityAnniversaryManager"):GetSpecialItemId(), ret.msg.bonus.share[1].num)
    end
  elseif ret and ret.msg then
    ShowGameTips(ret.msg)
  end
end

function main_hallCtrl:SetHeadImg(headImg, friendInfo)
  pcall(function()
    HeadCtrl:SetPlayerHeadIcoByUin(headImg, friendInfo.uin, friendInfo.headmodel, friendInfo.headskin, friendInfo.HasAvatar)
  end)
end

function main_hallCtrl:RenderTeamListItem(index, itemObj)
  itemObj.index = index
  local headframe = itemObj:getChild("headframe")
  local headicon = itemObj:getChild("headicon")
  local iconAdd = itemObj:getChild("iconAdd")
  local uin = GetInst("ActivityAnniversaryManager"):GetMembers()[index]
  if uin == AccountManager:getUin() then
    iconAdd:setVisible(false)
    HeadCtrl:CurrentHeadIcon(headicon)
    HeadFrameCtrl:CurrentHeadFramePic(headframe)
    return
  end
  local friendData = self.model:GetTblMembers()[uin]
  if friendData ~= nil then
    iconAdd:setVisible(false)
    if friendData.headurl and friendData.headurl ~= "" then
      HeadCtrl:SetPlayerHead(headicon, 1, friendData.headurl)
    else
      self:SetHeadImg(headicon, friendData)
    end
    local frameFile = PEC_GetHeadFrameName(friendData.headframe)
    headframe:setIcon(frameFile)
  end
end

function main_hallCtrl:SetBtnRightState()
  if self.model:GetBolFold() == 1 then
    self.view.widgets.btnRightController:setSelectedIndex(0)
  else
    self.view.widgets.btnRightController:setSelectedIndex(1)
  end
end

function main_hallCtrl:RefreshBtns()
  if GetInst("ActivityAnniversaryManager").programmingstartTime ~= nil then
    local stateNum1 = GetInst("ActivityAnniversaryManager"):getActivityTimeState(GetInst("ActivityAnniversaryManager").programmingstartTime, GetInst("ActivityAnniversaryManager").programmingendTime)
    if stateNum1 ~= 1 then
      self.view.widgets.btnCreateMatch:setVisible(false)
      self.view.widgets.btnCreateMatchBg:setVisible(false)
      self.view.widgets.tfCreateMatch:setVisible(false)
    end
  end
  if GetInst("ActivityAnniversaryManager").skinstartTime ~= nil then
    local stateNum2 = GetInst("ActivityAnniversaryManager"):getActivityTimeState(GetInst("ActivityAnniversaryManager").skinstartTime, GetInst("ActivityAnniversaryManager").skinendTime)
    if stateNum2 ~= 1 then
      self.view.widgets.btnSkin:setVisible(false)
      self.view.widgets.btnSkinBg:setVisible(false)
      self.view.widgets.tfSkin:setVisible(false)
    end
  end
  if GetInst("ActivityAnniversaryManager").desirestartTime ~= nil then
    local stateNum3 = GetInst("ActivityAnniversaryManager"):getActivityTimeState(GetInst("ActivityAnniversaryManager").desirestartTime, GetInst("ActivityAnniversaryManager").desireendTime)
    if stateNum3 ~= 1 then
      self.view.widgets.btnWish:setVisible(false)
      self.view.widgets.btnWishBg:setVisible(false)
      self.view.widgets.tfWish:setVisible(false)
    end
  end
end

function main_hallCtrl:BtnRightClick(obj, context)
  if self.model:GetBolFold() == 1 then
    GTween:to({
      x = self.model:GetGroupX() + 462,
      y = self.model:GetGroupY()
    }, {
      x = self.model:GetGroupX(),
      y = self.model:GetGroupY()
    }, 0.5):setTarget(self.view.widgets.rightFriends, Position_TweenPropType)
    threadpool:work(function()
      threadpool:wait(0.5)
    end)
    self.model:SetBolFold(0)
  else
    GTween:to({
      x = self.model:GetGroupX(),
      y = self.model:GetGroupY()
    }, {
      x = self.model:GetGroupX() + 462,
      y = self.model:GetGroupY()
    }, 0.5):setTarget(self.view.widgets.rightFriends, Position_TweenPropType)
    threadpool:work(function()
      threadpool:wait(0.5)
    end)
    self.model:SetBolFold(1)
  end
  self:SetBtnRightState()
end

function main_hallCtrl:CloseButtonClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_hallAutoGen", true)
end

function main_hallCtrl:BtnBgHallClick(obj, context)
  self:FoldRightPanel()
end

function main_hallCtrl:BtnGreateWallClick(obj, context)
  self:FoldRightPanel()
  GetInst("ActivityAnniversaryManager"):OpenGreatWallActivityView()
end

function main_hallCtrl:BtnBirthdayClick(obj, context)
  self:FoldRightPanel()
  GetInst("ActivityAnniversaryManager"):OpenPartyActivityView()
end

function main_hallCtrl:BtnSavageClick(obj, context)
  self:FoldRightPanel()
  GetInst("ActivityAnniversaryManager"):OpenVoidAttackView()
end

function main_hallCtrl:BtnShopClick(obj, context)
  self:FoldRightPanel()
  GetInst("ActivityAnniversaryManager"):OpenActivityShopView()
end

function main_hallCtrl:BtnWishClick(obj, context)
  standReportEvent("9808", "ANNIVERSARY_MAP", "WishButton", "click")
  self:FoldRightPanel()
  open_http_link(GetInst("ActivityAnniversaryManager").urldesire)
end

function main_hallCtrl:BtnSkinClick(obj, context)
  standReportEvent("9808", "ANNIVERSARY_MAP", "OneButton", "click")
  self:FoldRightPanel()
  open_http_link(GetInst("ActivityAnniversaryManager").urlskin)
end

function main_hallCtrl:BtnCreateMatchClick(obj, context)
  standReportEvent("9808", "ANNIVERSARY_MAP", "MatchButton", "click")
  self:FoldRightPanel()
  open_http_link(GetInst("ActivityAnniversaryManager").urlprogramming)
end

function main_hallCtrl:BtnPartyClick(obj, context)
  standReportEvent("9808", "ANNIVERSARY_MAP", "PartyButton", "click")
  self:FoldRightPanel()
  GetInst("MatchPartyInterface"):OpenMatchUI()
end

function main_hallCtrl:SizeChange(obj, context)
  self.model:SetGroupX(self.view.widgets.rightFriends:getX())
  self.model:SetGroupY(self.view.widgets.rightFriends:getY())
end

function main_hallCtrl:FoldRightPanel()
  if self.model:GetBolFold() == 0 then
    self:BtnRightClick()
  end
end

function main_hallCtrl:ListFriendsItemRenderer(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local friendList
  local btnInvite = obj:getChildByPath("btnInvite")
  local tfTitle = btnInvite:getChild("title")
  if self.model:GetTabFriendIndex() == 0 then
    friendList = self.model:GetTblFriends()
    tfTitle:setText(GetS(102643))
  else
    friendList = self.model:GetRecentTblFriends()
    tfTitle:setText(GetS(102644))
  end
  local friendData = friendList[idx + 1]
  local objController = obj:getController("if")
  local tfName = obj:getChildByPath("tfName")
  local tfMiniUin = obj:getChildByPath("tfMiniUin")
  local iconAvtFrame = obj:getChildByPath("iconAvtFrame")
  local iconAvt = obj:getChildByPath("iconAvt")
  local MiniNickname = ReplaceFilterString(friendData.name) or ""
  tfName:setText(MiniNickname)
  tfMiniUin:setText(friendData.uin)
  if friendData.headurl and friendData.headurl ~= "" then
    HeadCtrl:SetPlayerHead(iconAvt, 1, friendData.headurl)
  else
    self:SetHeadImg(iconAvt, friendData)
  end
  local frameFile = PEC_GetHeadFrameName(friendData.headframe)
  iconAvtFrame:setIcon(frameFile)
  if friendData.is_online then
    objController:setSelectedIndex(0)
  else
    objController:setSelectedIndex(2)
  end
  local t = getkv("anniversary_invite_friends") or {}
  local bolInvite = true
  if self.model:GetTabFriendIndex() == 0 then
    for i = 1, #t do
      if t[i] == friendData.uin then
        bolInvite = false
      end
    end
  end
  self:RemoveListener(btnInvite)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btnInvite, UIEventType_Click, function(obj, context)
    if self.model:GetTabFriendIndex() == 0 then
      if bolInvite == true then
        if GetInst("ActivityAnniversaryManager"):GetMembersLen() == 5 then
          ShowGameTips(GetS(102650))
        else
          standReportEvent("9808", "FRIEND_LIST", "InviteButton", "click")
          ShowGameTips(GetS(102635))
          table.insert(t, friendData.uin)
          setkv("anniversary_invite_friends", t)
          local showType = friendservice.MSG_SHOW_TYPE and friendservice.MSG_SHOW_TYPE.except_self or 1
          ReqSendInviteChatMessage(AccountManager:getUin(), friendData.uin, GetS(102652), showType, GetInst("ActivityAnniversaryManager"):GetMembersLen())
        end
      else
        ShowGameTips(GetS(102636))
      end
    else
      standReportEvent("9808", "FRIEND_LIST", "AddButton", "click")
      self.model:SetAddFriendUin(friendData.uin)
      ReqAddFriend(friendData.uin)
    end
  end)
  btnInvite:setCustomData({
    key = tonumber(key)
  })
end

function main_hallCtrl:UpdateFriendList(desUin)
  if desUin == self.model:GetAddFriendUin() then
    self.model:SetAddFriendUin(0)
    local tbl = {}
    for index, value in pairs(self.model:GetRecentTblFriends()) do
      if value.uin == desUin then
        table.insert(self.model:GetTblFriends(), value)
      else
        table.insert(tbl, value)
      end
    end
    self.model:SetRecentTblFriends(tbl)
    self.view.widgets.listFriends:setNumItems(#self.model:GetRecentTblFriends())
  end
end

function main_hallCtrl:TabFriendsItemRenderer(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local txtTitle = obj:getChildByPath("title")
  if idx == 0 then
    txtTitle:setText(GetS(4710))
  elseif idx == 1 then
    txtTitle:setText(GetS(26049))
  end
end

function main_hallCtrl:TabFriendsClickItem(obj, context)
  local selectedIndex = self.view.widgets.tabFriends:getSelectedIndex()
  if selectedIndex == self.model:GetTabFriendIndex() then
    return
  end
  self.model:SetTabFriendIndex(selectedIndex)
  if selectedIndex == 0 then
    self.view.widgets.listFriends:setNumItems(#self.model:GetTblFriends())
  else
    self.view.widgets.listFriends:setNumItems(#self.model:GetRecentTblFriends())
  end
end

local function getTwoTimeDeff(timeStr)
  local now = getServerTime()
  local year = string.sub(timeStr, 1, 4)
  local month = string.sub(timeStr, 6, 7)
  local day = string.sub(timeStr, 9, 10)
  local hour = string.sub(timeStr, 12, 13)
  local min = string.sub(timeStr, 15, 16)
  local sec = string.sub(timeStr, 18, 19)
  local startTime = os.time({
    year = year,
    month = month,
    day = day,
    hour = hour,
    min = min,
    sec = sec
  })
  local diffTime = startTime - now
  if diffTime <= 0 then
    return "stop"
  end
  local seconds = math.mod(diffTime, 60)
  local min = math.floor(diffTime / 60)
  local hour = math.floor(min / 60)
  local day = math.floor(hour / 24)
  local str = ""
  if 0 < tonumber(seconds) and 60 > tonumber(seconds) then
    if 10 <= tonumber(seconds) then
      str = "" .. seconds .. str
    else
      str = "" .. "0" .. seconds .. str
    end
  else
    str = "" .. "00" .. str
  end
  if 0 < tonumber(min - hour * 60) and 60 > tonumber(min - hour * 60) then
    if 10 <= tonumber(min - hour * 60) then
      str = "" .. min - hour * 60 .. ":" .. str
    else
      str = "" .. "0" .. min - hour * 60 .. ":" .. str
    end
  else
    str = "" .. "00" .. ":" .. str
  end
  if 0 < tonumber(hour - day * 24) and 24 > tonumber(hour - day * 60) then
    if 10 <= tonumber(hour - day * 24) then
      str = hour - day * 24 .. ":" .. str
    else
      str = "0" .. hour - day * 24 .. ":" .. str
    end
  else
    str = "00" .. ":" .. str
  end
  if 0 < tonumber(day) then
    if 10 <= tonumber(day) then
      str = day .. GetS(102061) .. str
    else
      str = "0" .. day .. GetS(102061) .. str
    end
  else
    str = "00" .. GetS(102061) .. str
  end
  return "  " .. str
end

function main_hallCtrl:UpdateTime()
  local cTime = getTwoTimeDeff(self.config.voidAttackStartTime)
  if cTime == "stop" then
    if self.schedulerKey then
      GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
      self.schedulerKey = nil
    end
    self.view.widgets.tabMain:setSelectedIndex(0)
    self.view.widgets.animBlackSmoke:setVisible(true)
  else
    self.view.widgets.tfCountTime:setText(cTime)
  end
end

function main_hallCtrl:UpdateExchangeNum()
  local awardNum = GetInst("ActivityAnniversaryManager"):GetAwardNum()
  self.view.widgets.tfTotalMoney:setText(awardNum)
end

function main_hallCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
end
